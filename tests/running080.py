"""0.80 press, partial bleeding and independent alignment adjustments."""
from pathlib import Path
import json,xml.etree.ElementTree as ET
src=Path('tests/drives240.py').read_text().split('local legacy=')[0]
exec(src+'''
S.under={lift="post"}
S.rear1000=true
function quatFromEuler() return Q end
local T=shadetree_tools1000
local function r() return R.ensure(d) end
local function check()
 assert(R.valid(d) and U.valid(d) and B.valid(d))
 reload()
 assert(R.valid(d))
end
local function pack(model,slot,k)
 local a=B.item120(model,slot)
 a.run500,a.drive240=slot,"run_"..k.."1"
 a.x,a.y,a.z=0,0,0
 local id="test"..slot
 d.bay1000.items[id]=a
 S.grip10=id
 return id
end
local function atRam()
 look(vec3(6.67,-1.95,.954))
end
local function insert(id)
 S.grip10=id
 atRam()
 local ok,msg=bay()
 assert(ok,tostring(msg))
 assert(not S.grip10)
end
local function buy(model)
 local n
 for i,x in ipairs(R.rows(d,1)) do if x.mesh==model then n=i end end
 assert(n and R.buy(d,n));wait()
 assert(D.take(S,d.delivery170.orders[1].box));S.grip10=nil
 for id,o in pairs(d.bay1000.items) do if o.model==model then return id end end
 error("ordered kit missing")
end
local function cycle()
 atRam()
 act('run_press',1)
 assert(not U.use(S,'run_press',0),"die engaged")
 check()
 act('run_press',-1)
 act('run_press',1)
 act('run_press',1)
 check()
end
local cash=d.business.cash
local armKit=buy("r80pivots")
local bearing=buy("r80bearing")
assert(d.business.cash==cash-62)
local arm=pack("r6lower1","lower1","lower")
local removed={"sway","spring1","shock1","knuckle1","tie1","hub1","disc1","pad1","hose1","caliper1","lower1"}
for _,k in ipairs(removed) do r().parts[k]=0 end
r().wear["lower1:1"]=89
insert(arm)
assert(not U.use(S,"run_press",1),"kit required")
S.grip10=bearing;assert(not bay(),"wrong kit")
insert(armKit)
-- A loaded piece belongs to the press until the die is released.
for _,x in ipairs(B.rows(d)) do assert(x.id~=arm,"generic recovery bypass") end
assert(B.looseAt240(S,core_camera.getPosition(),core_camera.getForward())~=arm,"generic pickup bypass")
cycle()
assert(r().wear["lower1:1"]==89)
act("run_press")
assert(S.grip10==arm)
check()
insert(arm)
cycle()
assert(r().wear["lower1:1"]==89)
cycle()
assert(r().wear["lower1:1"]==0)
act("run_press")
assert(S.grip10==arm)
local id=pack("r6hub1","hub1","hub")
r().parts.hub1=0
r().pressed[1]=false
r().wear["hub1:1"]=86
insert(id)
insert(bearing)
cycle()
assert(r().wear["hub1:1"]==0 and r().pressed[1])
act("run_press")
assert(S.grip10==id)
S.grip10=nil
assert(not U.use(S,"run_press"),"empty press")
for _,k in ipairs(removed) do r().parts[k]=1 end
d.bay1000.items[id]=nil;d.bay1000.items[arm]=nil
r().air[1]=true
assert(T.select(d,"combo","3/4"))
assert(not U.use(S,"run_bleed1",-1))
assert(T.current(d).size=="3/4" and r().air[1] and not r().bleed068)
assert(T.select(d,"combo","3/8"))
act("run_bleed1",-1)
act("run_bleed1")
act("run_bleed1")
check()
assert(r().bubbles080.bleed1==2)
act("run_bleed1",1)
assert(not r().bubbles080 and r().air[1],"closed too soon")
act("run_bleed1",-1)
for i=1,3 do act("run_bleed1") end
act("run_bleed1",1)
assert(not r().air[1] and not r().bubbles080)
local start=r().align.toe
c.wheels[1],c.mask[1],c.lugs[1]=0,0,0
c.wheels[2],c.mask[2],c.lugs[2]=0,0,0
assert(not U.use(S,"run_sleeve1",1))
assert(T.current(d).size=="3/8" and r().align.toe==start)
S.under.ttl=0
S.inspect105=false;S.contact111=nil
local secured=R.label(S,"run_tie1_2")
assert(secured:find("inner nut   3/3",1,true) and secured:find("Needs 11/16 in",1,true) and S.contact111=="mismatch",secured)
S.inspect105=true
assert(R.label(S,"run_tie1_2"):find("3/3   /   11/16 in",1,true))
S.inspect105=false
assert(T.select(d,"combo","11/16"))
act("run_sleeve1",1)
act("run_sleeve2",-1)
check()
assert(r().align.toe==start and r().crossToe080==4 and R.packet(d).crossToe080>.02)
act("run_sleeve2",1)
act("run_sleeve1",-1)
check()
assert(r().align.toe==start and not r().crossToe080)
-- Earlier bare builds own four unseated hubs with no loose item.
for _,k in ipairs(removed) do r().parts[k]=0 end
r().pressed[1]=false
local oldWear=r().wear["hub1:1"]
act("run_press")
assert(not S.grip10 and not R.bench080.unboxed(d,r()))
cycle();act("run_press")
assert(S.grip10 and r().pressed[1] and r().wear["hub1:1"]==oldWear)
check()
local face=vec3(-.72,1.4,.35)
local eye=face+vec3(-.65,0,0)
local f=vec3(1,0,0)
S.frontHubs080={face}
r().parts.disc1=1
S.underTargets.run_tie1_2=face+vec3(.55,0,0)
assert(not R.exposed(S,eye,f,"run_tie1_2",0),"behind rotor")
assert(not R.exposed(S,eye,f,"run_tie1_2",.055),"wide angle")
local offset=vec3(0,.21,0)
S.underTargets.run_tie1_2=S.underTargets.run_tie1_2+offset
assert(R.exposed(S,eye+offset,f,"run_tie1_2",0),"clear under rotor")
print("PASS independent sleeve trim, bearing and arm rebuild, die interlock, wrong kit, bleed interruption and reload")
""")''')
path=Path('mod/art/shapes/shadetree_grant')
materials={}
for f in path.glob('*.materials.json'):materials|=json.loads(f.read_text(encoding='utf8'))
meshes=list(path.glob('stg_r80*.dae'))
assert len(meshes)>25
for f in meshes:
    doc=ET.parse(f)
    assert doc.find('.//{*}triangles') is not None
    assert all(x.get("name") in materials for x in doc.findall('.//{*}material'))
print("PASS",len(meshes),"auxiliary mesh exports")
