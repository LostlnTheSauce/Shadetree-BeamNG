"""Headless Shadetree racing checks. Optional local BeamNG track layout smoke test."""
from pathlib import Path
import json
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
root=Path('mod/lua/ge/extensions/shadetree')
for name in ('business','racing','strip'):
    vm.globals()['shadetree_'+name]=vm.execute((root/(name+'.lua')).read_text())
# Test vectors and Freeroam lane mock match strip200.
mock=Path('tests/strip200.py').read_text().split('local V={}',1)[1].split('R.onUpdate(0,.3)',1)[0]
vm.execute('local V={}'+mock+"""
local C,R=shadetree_racing,shadetree_strip
v.queueLuaCommand=function(self,cmd) assert(loadstring(cmd)) end
local d={serial=1}
local b=shadetree_business.ensure(d)
b.economy=true
local saves=0
local disk=true
local function persist(dd)
 assert(dd==d and shadetree_business.valid(d) and C.valid(b.racing500))
 saves=saves+1;return disk
end
local function bind(build)
 C.bind(d,44,false,persist,build or "353  93%  /  2bbl",{psi=48,oilTemp=196,coolantTemp=180,wear=2})
end
bind()
assert(#C.rows(d)>=15)
assert(not C.buy(d,15))
assert(C.buy(d,11) and b.racing500.dial==16.3)
assert(C.buy(d,13) and b.racing500.dial==16.35)
assert(C.judge(14.1,.1,14,16.2,.12,16))
assert(not C.judge(14.1,.4,14,16.2,.12,16))
assert(not C.judge(13.99,.01,14,16.2,.5,16))
assert(C.judge(13.99,.5,14,15.9,.01,16))
assert(C.judge(15.6,.06,nil,15.5,.24,nil))
assert(not C.judge(15.5,.23,nil,15.6,.07,nil))
assert(not C.judge(14,.1,14,16,.1,16))
print("PASS heads up, handicap, single/double breakout, RT, ties and dial-in")
local function stage(event)
 racer.currentPhase=1;racer.timersStarted=false;racer.reactionTimeInvalid=false
 y=-5
 assert(C.buy(d,event))
 assert(R.toggle() and C.enabled())
 C.telemetry(44,155,4,30,.5,1,3000)
 R.onUpdate(0,.1);C.onUpdate(0,.1)
 assert(C.status().burn and C.status().burnTime>.09)
 y=-.02
 for i=1,5 do R.onUpdate(0,.1) end
 racer.currentPhase=2
 R.onUpdate(0,.1)
end
local function pass(event)
 stage(event)
 assert(R.status().state=="countdown" and not C.buy(d,1))
 racer.currentPhase=3;racer.timersStarted=true
 R.onUpdate(0,.1)
 for i=1,140 do
  y=y+(i==1 and 1.5 or 3);R.onUpdate(0,.1);C.onUpdate(0,.1)
 end
 assert(R.status().state=="results" and C.status().result)
 assert(R.toggle())
 local t=C.history(d)[1]
 assert(t.lineMph and t.mph60 and t.finishGear==1 and t.mph60<t.quarter)
 assert(t.valid and t.quarter==t.elapsed and t.ft330<t.eighth and t.ft1000>t.eighth and t.ft1000<t.quarter)
 assert(#t.samples>50 and t.samples[1].rpm==3000 and t.samples[1].psi==48 and t.samples[1].brake==155)
 return t
end
local tag=C.fingerprint160(d,"353  84%  /  2bbl")
shadetree_scale160={request=function(v,a) a.kg=1709.2 end}
shadetree_rollers={history=function() return {{setup160="other",peakHP=990},{setup160=tag,peakHP=194,date="today"}} end}
local t=pass(3)
assert(t.kg==1709.2 and t.whp==194 and t.pullDate=="today")
assert(t.win and t.payout==95 and b.rep500==3 and b.cash==6555 and saves==2)
local baseline=t.buildId
bind("353  91%  /  2bbl")
t=pass(8)
assert(not t.win and b.cash==5955 and t.previous==t.elapsed and t.buildId==baseline)
assert(C.buy(d,15) and b.racing500.dial>13)
d.tune={jet=7}
t=pass(2)
assert(t.kg==1709.2 and not t.whp and not t.pullDate)
assert(t.otherDial and t.otherRT and t.dial and t.buildId~=baseline)
local first,second=C.compare(d)
assert(first==t and second.opponent=="Local legend")
local cash=b.cash
stage(4)
racer.reactionTimeInvalid=true
R.onUpdate(0,.1)
assert(not C.history(d)[1].valid and b.cash==cash-70)
R.onVehicleResetted(44)
assert(not C.enabled())
stage(5);R.cancel()
assert(b.cash==cash-190)
disk=false;stage(3)
assert(b.cash==cash-190 and R.status().state=="foul")
disk=true;R.cancel()
print("PASS entries, economy, payouts, account journal, reputation, fouls, resets, persistence rollback")
b.economy=false
for i=1,27 do pass(1+i%8) end
assert(#C.history(d)==24 and #C.history(d)[7].samples==0 and #C.history(d)[6].samples>50)
assert(b.cash==cash-190 and C.valid(b.racing500))
print("PASS non-paying sandbox, PB grouping by build, sample retention and bounded history")
local resolve=jsonReadFile
local start={startNode=10,pathnodes={},segments={}}
for i=1,6 do
 local path={{0,0,1,0},{10,0,1,0},{20,10,0,1},{10,20,-1,0},{0,20,-1,0},{-10,10,0,-1}}
 local n=path[i]
 start.pathnodes[i]={oldId=9+i,pos={n[1],n[2],0},normal={n[3],n[4],0},radius=3}
 start.segments[i]={from=9+i,to=10+i%6}
end
function jsonReadFile(path)
 if path:find("race.race",1,true) then return actualTrack or start end
 return resolve(path)
end
local car=vec3(-1,0,0)
v.getPosition=function()return car end
v.getVelocity=function()return vec3(10,0,0) end
assert(C.buy(d,9) and R.toggle() and C.enabled() and not R.enabled())
C.telemetry(44,482,18,23,1,3,4924)
local function drive(x,y)
 local target=vec3(x,y,0)
 local diff=target-car
 local count=math.ceil(diff:length())
 for i=1,count do car=car+diff*(1/count);C.onUpdate(0,.1) end
end
drive(1,0)
local function lap(skip)
 drive(11,0)
 if not skip then drive(20,0);drive(20,20) end
 drive(-10,20);drive(-10,0);drive(1,0)
end
lap()
local best=C.history(d)[1]
assert(best.kind=="lap" and best.valid and best.pb and #best.splits==3)
assert(best.samples[1].fade==18)
lap();assert(C.history(d)[1].previous==best.elapsed and C.status().laps==2)
lap(true);assert(not C.history(d)[1].valid)
C.telemetry(44,482,18,23,1,3,4924,4);lap()
assert(C.history(d)[1].result=="Four wheels off")
C.telemetry(44,482,18,23,1,3,4924,2);lap()
assert(C.history(d)[1].valid)
drive(-1,0);drive(1,0)
assert(not C.history(d)[1].valid)
C.onVehicleResetted(44);assert(not C.enabled())
print("PASS continuous sectors, lap PB, telemetry, missing and reversed gates")
function checkCourse(layout,i)
 actualTrack=layout
 local gate=layout.pathnodes[1]
 local normal=vec3(unpack(gate.normal))
 car=vec3(unpack(gate.pos))-normal
 assert(C.buy(d,i) and R.toggle() and C.enabled())
 car=car+normal*2
 C.onUpdate(0,.2)
 assert(C.status().started and C.status().next==2 and C.status().count==#layout.pathnodes)
 assert(R.toggle() and not C.enabled())
end
""")
base=Path('C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/gameplay/missions/west_coast_usa/timeTrial')
if base.is_dir():
    for i,course in enumerate(['016-Short','013-Long'],9):
        data=json.loads((base/course/'race.race.json').read_text())
        vm.globals().checkCourse(vm.table_from(data,recursive=True),i)
        print('PASS real WCUSA',course,'start and layout')



