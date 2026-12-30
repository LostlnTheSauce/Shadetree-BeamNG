"""Run real 500 fixtures with additional schedule, sponsor and native rival coverage."""
from pathlib import Path
source=Path("tests/racing500.py").read_text()
suite="""
assert(#C.rows(d)>=19)
shadetree_clock600=dofile("mod/lua/ge/extensions/shadetree/clock600.lua")
b.time600={minute=3*1440+19*60,pace=1}
local message
function ui_message(s) message=s end
assert(C.buy(d,16) and R.toggle() and not R.enabled() and message:find("Friday"))
b.time600.minute=4*1440+18*60-1
assert(R.toggle() and not R.enabled())
b.time600.minute=4*1440+18*60
assert(C.buy(d,13) and b.racing500.mode==16)
b.economy=true
local cash=b.cash
b.racing500.dial=13.45
local friday=pass(16)
assert(friday.valid and friday.entry==125 and friday.bonus==80 and friday.payout>=80)
assert(b.cash==cash-125+friday.payout)
b.time600.minute=5*1440
assert(R.toggle() and not R.enabled())
print("PASS Friday gate, carried dial, sponsor bonus, open event access")
-- Simulate the lifecycle of an additional Beam vehicle. In the fixture the
-- second vehicle advances under its own clock after receiving the AI script.
gas=0
local aiY,launched,deleted,occupied=0,false,false,false
local aiCar={
 getID=function() return 56 end,
 getWheelCount=v.getWheelCount,getWheelAxisNodes=v.getWheelAxisNodes,getDirectionVector=v.getDirectionVector,
 getNodePosition=v.getNodePosition,getPosition=function() return vec3(9,aiY,.3) end,
 getVelocity=function() return vec3(0,aiY>0 and 26 or 0,0) end,
 getField=function() return "STG600_Lane_44" end,
 queueLuaCommand=function(self,cmd)
  assert(loadstring(cmd))
  if cmd:find("electrics.setIgnitionLevel(3)",1,true) then
   assert(cmd:find("shiftToGearIndex(0)",1,true))
   assert(cmd:find("input.event('parkingbrake',1,1)",1,true))
   assert(cmd:find("input.event('brake',0,1)",1,true))
  end
  if cmd:find("ai.setMode",1,true) then launched=true end
  gas=tonumber(cmd:match("'throttle',([%d%.]+),FILTER_DIRECT")) or gas
 end,
 delete=function() deleted=true end
}
be.getPlayerVehicleID=function() return 44 end
function quatFromDir(dir,up) return {} end
scenetree={findObjectById=function(id) if id==56 and not deleted then return aiCar end end}
core_vehicles={spawnNewVehicle=function(name,opt)
 assert(opt.autoEnterVehicle==false and opt.pos.x==9)
 deleted,launched,aiY=false,false,0
 return aiCar
end}
function activeVehiclesIterator()
 local list=occupied and {v,aiCar} or {v}
 local i=0
 return function() i=i+1;if list[i] then return i,list[i] end end
end
local function livePass()
 racer.currentPhase=1;racer.timersStarted=false;racer.reactionTimeInvalid=false
 y=-5
 assert(C.buy(d,19) and R.toggle() and not launched)
 y=-.02
 -- One tree: nobody leaves until the strip itself goes green.
 for i=1,30 do R.onUpdate(0,.1);C.onUpdate(0,.1) end
 assert(not launched)
 racer.currentPhase=3;racer.timersStarted=true
 R.onUpdate(0,.1)
 local gone=0
 for i=1,180 do
  y=y+(i==1 and 1.5 or 3)
  if launched then gone=gone+1;if gone>5 then aiY=aiY+2.6 end end
  if i==12 then assert(launched) end
  R.onUpdate(0,.1);C.onUpdate(0,.1)
  if i==141 then assert(C.status().waiting) end
 end
 assert(R.toggle() and deleted)
 return C.history(d)[1]
end
cash=b.cash
local boxed098,keep098=0,{shadetree_carry1000,shadetree_bay1000,shadetree_delivery170,d.bay1000}
shadetree_carry1000={ship090=function() boxed098=boxed098+1;return true end}
shadetree_bay1000,shadetree_delivery170,d.bay1000=shadetree_bay1000 or {},shadetree_delivery170 or {},d.bay1000 or {}
local aiRun=livePass()
local q=aiRun.otherSplits
assert(q.feet60>0 and q.feet60<q.ft330 and q.ft330<q.eighth and q.eighth<q.ft1000 and q.ft1000<aiRun.otherET and q.eighthSpeed>0 and aiRun.otherMPH>q.eighthSpeed)
assert(aiRun.physical and aiRun.win and aiRun.otherET>15 and aiRun.otherET<16 and aiRun.otherRT>.4)
assert(aiRun.payout==175 and b.cash==cash+175)
assert(boxed098==1 and aiRun.prize098=="Street 268 camshaft","first win pays one part "..boxed098)
local again098=livePass()
assert(again098.win and again098.payout==0 and b.cash==cash+175)
assert(boxed098==1 and not again098.prize098,"a second win paid another part")
shadetree_carry1000,shadetree_bay1000,shadetree_delivery170,d.bay1000=keep098[1],keep098[2],keep098[3],keep098[4]
occupied=true
racer.currentPhase=1;racer.timersStarted=false
y=-5
assert(C.buy(d,19) and R.toggle() and R.status().state=='foul' and not C.enabled() and deleted)
R.cancel()
print("PASS Beam AI spawn, timing interpolation, waiting, occupied lane veto, cleanup, first-win award")
"""
source=source.replace("local resolve=jsonReadFile",suite+"\nlocal resolve=jsonReadFile")
suite="""
cash=b.cash
local function cup(event,dirty1,dirty2)
 car=vec3(-1,0,0)
 assert(C.buy(d,event) and R.toggle())
 drive(1,0)
 local paid=b.cash
 lap(dirty1);assert(not C.status().final)
 lap(dirty2)
 local final=assert(C.status().final)
 assert(final.payout==b.cash-paid)
 local count=#C.history(d)
 lap();assert(b.cash==paid+final.payout and #C.history(d)==count)
 R.toggle()
 return final
end
local win=cup(17,false,false)
assert(win.rank==1 and win.bonus==60 and b.cash==cash-75+325+60)
local board=C.board(d,"016-Short")
assert(#board==8 and board[1].player)
local dirty=cup(17,true,false)
assert(dirty.rank and not dirty.bonus)
local dq=cup(18,true,true)
assert(not dq.rank and dq.payout==0 and #C.board(d,"013-Long")==7)
assert(C.valid(b.racing500))
print("PASS qualifying entry, two attempts, podium, sponsor, invalid laps and board")
"""
source=source.replace('function checkCourse(layout,i)',suite+'\nfunction checkCourse(layout,i)')
fullCourse="""
function checkLap(route,layout,event)
 actualTrack=layout
 car=vec3(443,-252,145.3)
 v.getVelocity=function() return vec3(25,0,0) end
 assert(C.buy(d,event) and R.toggle())
 for _,wp in ipairs(route) do
  local point=vec3(wp[1],wp[2],wp[3])
  local delta=point-car
  local n=math.ceil(delta:length()/2.5)
  for j=1,n do
   car=car+delta*(1/n)
   C.onUpdate(0,delta:length()/25/n)
  end
 end
 C.onUpdate(0,.11)
 local last=C.history(d)[1]
 assert(C.status().laps==1 and last.valid and #last.splits==3 and C.status().map)
 assert(last.elapsed>90 and last.elapsed<185)
 R.toggle()
 return last.elapsed
end
"""
source=source.replace('function checkCourse(layout,i)',fullCourse+'function checkCourse(layout,i)')
exec(compile(source,"tests/racing500.py","exec"))




# Verify the optional mini-map against live road records when BeamNG is installed.
from zipfile import ZipFile
import json
wcu=base.parents[3]/"content/levels/west_coast_usa.zip"
if wcu.exists():
 with ZipFile(wcu) as z:
  path="levels/west_coast_usa/main/MissionGroup/AIWaypointsGroup/items.level.json"
  lines=z.read(path).decode()
 vm.globals().readFile=lambda _:lines
 vm.globals().jsonDecode=lambda text:vm.table_from(json.loads(text),recursive=True)
 groups={len(a["nodes"]):a["nodes"] for a in [json.loads(k) for k in lines.splitlines() if '"road_invisible"' in k] if "nodes" in a and len(a["nodes"]) in (84,170)}
 for i,course in enumerate(["016-Short","013-Long"],9):
  layout=vm.table_from(json.loads((base/course/"race.race.json").read_text()),recursive=True)
  vm.execute("observed=nil;guihooks.trigger=function(name,p) if name=='ShadetreeRace500' and p and p.map then observed=p.map end end")
  vm.globals().checkCourse(layout,i)
  assert vm.globals().observed and len(vm.globals().observed.points.split())>120
  print("PASS real racing minimap",course)

  route=groups[170][:7]+groups[84]+groups[170][126:] if i==9 else groups[170]
  seconds=vm.globals().checkLap(vm.table_from(route,recursive=True),layout,i)
  print("PASS complete native centerline crossing",course,seconds,"s")


# Run the live lane controller in a wheelbase bicycle model with steering
# delays, launch misalignment, asymmetric pull and varying update rates.
from math import sin, cos, tan, radians, degrees
drive=vm.globals().shadetree_racing.driver
for step in (.04,.07,.12):
 for offset,angle in ((.38,3),(-.5,-2),(.1,-.7)):
  speed,position,steer,heading=0,0,0,radians(angle)
  for _ in range(1000):
   command,throttle,brake=drive(offset,degrees(heading),speed,_*step,position>=402.336)
   assert 0<=throttle<=1 and 0<=brake<=1
   steer+=(command-steer)*min(1,step/.11)
   speed=max(0,speed+step*(throttle*4.5-brake*8-.001*speed**2))
   heading+=step*(speed*tan(steer*.43)/2.9-.007)
   position+=step*speed*cos(heading)
   offset+=step*speed*sin(heading)
   assert abs(offset)<1.35,(step,offset,speed)
   if position>=402.336 and speed<.1:break
  assert 402.336<position<765 and speed<.1
print('PASS lane controller with initial yaw, steering lag, asymmetric pull, shutdown braking')

