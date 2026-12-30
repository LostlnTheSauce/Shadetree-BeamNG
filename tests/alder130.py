"""Inspection-off automated replay using real Alder timing and AI test fixtures."""
from pathlib import Path
import xml.etree.ElementTree as ET
import subprocess
for n in ('pit130','burnout130'):
    mesh=ET.parse(f'mod/art/shapes/shadetree_grant/stg_{n}.dae')
    assert sum(int(i.attrib['count']) for i in mesh.findall('.//{*}triangles'))>2000
# Real Lua entry points exercised via the older 500 fixture's fake car and timer.
source=Path('tests/racing500.py').read_text(encoding='utf8').split("local t=pass(3)")[0]
source=source.replace("44,155,4,30,.5,1,3000","44,155,4,110,.5,1,3000")
exec(source+'''
assert(C.valid(b.racing500) and #C.awards130(d)==8 and not C.pinned130(d))
assert(not C.pin130(d,1) and not C.pin130(d,1.5))
local cash=b.cash
local old=b.racing500
-- An unsuccessful write cannot award cash, store a slip, or mark cards earned.
disk=false
stage(1);racer.currentPhase=3;racer.timersStarted=true
R.onUpdate(0,.1)
for i=1,140 do
 y=y+(i==1 and 1.5 or 3);R.onUpdate(0,.1);C.onUpdate(0,.1)
end
assert(C.status().result=="Save failed" and not C.status().milestones)
assert(R.toggle() and b.racing500==old and b.cash==cash and #C.history(d)==0)
disk=true
local t=pass(1)
assert(t.award130==400 and t.payout==400 and b.cash==cash+400)
assert(t.personalBest and t.launchSlip>8 and t.advice[1]:find("Wheel speed"))
assert(t.launchRPM==3000 and t.setup130.street)
assert(#t.milestones==3 and C.awards130(d)[3].earned and not C.awards130(d)[4].earned)
assert(t.setup130.boost=="NA" and t.setup130.ratio=="2.83")
assert(C.pin130(d,1))
local pin=C.pinned130(d)
assert(pin and pin.elapsed==t.elapsed and pin.samples==nil and pin.finishGear==1 and pin.mph60==t.mph60)
local t2=pass(1)
assert(not t2.milestones and t2.payout==0 and b.cash==cash+400 and not t2.personalBest)
assert(C.valid(b.racing500))
assert(C.pinned130(d)==pin)
local remain=b.cash
stage(3);R.cancel()
assert(C.pinned130(d)==pin and b.cash==remain-40)
stage(1);racer.reactionTimeInvalid=true;R.onUpdate(0,.1)
assert(not C.history(d)[1].valid and not C.pin130(d,1) and C.pinned130(d)==pin)
R.cancel()
shadetree_turbo130={size=function()return 76 end,target=function()return 10 end}
assert(not C.class(d,20) and not C.class(d,23) and C.class(d,24))
local hot=pass(1)
assert(hot.setup130.boost=="76 mm turbo" and hot.buildId~=t.buildId)
assert(not hot.milestones)
d.catalog900={carb=11,intake=1,efi={pressure=60,trims={1,2,3}}}
C.bind(d,44,false,persist,"353 EFI",{psi=48,fuelPsi=5.5,kit={psi=900,lambda=.9}})
d.loc={quad=0}
shadetree_efi120={reading130=function()return {psi=59.44,lambda=.879} end}
shadetree_turbo130.reading=function()return {psi=9.63,iat=114.1} end
local efi=pass(1)
local sample=efi.samples[1]
assert(sample.psi==48 and sample.fuelPsi==59.44 and sample.lambda==.879 and sample.boost==9.63 and sample.iat==114.1)
shadetree_efi120.reading130=function()return nil end
assert(pass(1).samples[1].fuelPsi==nil)
d.loc.quad=9;shadetree_turbo130.reading=nil
C.bind(d,44,false,persist,"353 EFI",{psi=48,fuelPsi=5.5,kit={psi=900,roots=true,boost=5.2,iat=143.5,lambda=.9}})
local carb=pass(1).samples[1]
assert(carb.fuelPsi==5.5 and carb.boost==5.2 and carb.iat==143.5 and carb.lambda==.9)
d.loc.quad=0
d.catalog900.efi.trims={2,3,5}
assert(efi.buildId~=hot.buildId and pass(1).buildId==efi.buildId)
b.car500={wheels={1,1,4,4},psi={32,32,32,32},ratio=410,gearbox=1}
local over=pass(1)
assert(over.advice[1]:find("16 psi cold") and over.setup130.rearCold==16)
b.car500.psi[3],b.car500.psi[4]=16,16
assert(not table.concat(pass(1).advice):find("16 psi cold"))
b.car500=nil
for i=1,23 do pass(1) end
assert(#C.history(d)==24 and C.pinned130(d)==pin)
assert(C.valid(b.racing500) and C.pin130(d,0) and not C.pinned130(d))
local book=b.racing500.alder130
book.earned.invalid="invalid";assert(not C.valid(b.racing500));book.earned.invalid=nil
book.drivers.Who={};assert(not C.valid(b.racing500));book.drivers.Who=nil
b.economy=false
b.racing500.alder130=nil
local now=b.cash
assert(pass(1).award130==0 and b.cash==now and C.awards130(d)[1].earned)
-- The pit stop is passive, it must leave the car and engine alone.
local pos=v.getPosition
v.getPosition=function()return vec3(23,-31,.1) end
racer.currentPhase=1;racer.timersStarted=false
y=-31
assert(R.toggle() and C.enabled())
C.onUpdate(0,.1)
assert(C.status().pit and C.status().pit.last and C.status().pit.goal and b.cash==now)
v.getPosition=pos
y=-5;R.onUpdate(0,.1);C.onUpdate(0,.1)
assert(C.status().align and not C.status().pit and C.status().burn)
R.cancel()
local sign=dofile('mod/lua/ge/extensions/shadetree/timing900.lua')
debugDrawer={drawSphere=function()end,drawCylinder=function()end}
createObject=true;ColorF=function()return {} end
local right={origin=vec3(9,0,0),name="Right",f=vec3(0,1,0),right=vec3(1,0,0)}
local a={lanes={{name="Left"},right},s={panel={lane="Right",staged=true,light=2}}}
local moves={}
local function add(k,pos) moves[k]=pos end
sign.show(a,v,add)
assert(moves.pit130.x==23 and moves.pit130.y==-31 and moves.burnout130.x==9)
a.s.panel.lane="Left";sign.show(a,v,add)
-- The strip's own tree is the only one standing.
assert(not moves.tree900 and moves.leftTower130.x<0)
local left,rightCount=0,0
debugDrawer.drawCylinder=function(_,p)
 if p.x<0 then left=left+1 else rightCount=rightCount+1 end
end
y=420;a.other={et=12.21,mph=116}
a.s.panel.state="results";a.s.panel.quarter=12.345;a.s.panel.quarterSpeed=123.9
sign.show(a,v,add)
assert(left>0 and rightCount==0)
a.physical=true;sign.show(a,v,add);assert(rightCount>0)
print("PASS Alder sponsors, pit stop, telemetry, setup hashes, asset anchors, lane change and persistence")
""")''')
suite=Path("tests/racing700.py").read_text(encoding="utf8")
suite=suite.replace("local prevEntries=b.racing500.entries","""
assert(C.awards130(d)[7].earned and C.awards130(d)[8].earned)
assert(not C.awards130(d)[6].earned and b.racing500.alder130.drivers.Dale.w==1)
local before=b.racing500.alder130.drivers.Dale
before.won=false;before.l=1
local replay=livePass(21)
assert(replay.award130==175 and replay.payout==265+175 and replay.rivalRecord:find("Dale"))
assert(C.awards130(d)[6].earned and livePass(21).payout==265)
cash=b.cash
local prevEntries=b.racing500.entries""")
exec(compile(suite,"tests/racing700.py","exec"))
subprocess.run(['node','tests/race500.cjs'],check=True)

