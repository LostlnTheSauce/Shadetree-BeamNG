"""Engine mileage: driven distance, persistence cadence and rejected motion."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals()['shadetree_distance806']=vm.execute(Path('mod/lua/ge/extensions/shadetree/distance806.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local D=shadetree_distance806
local function car(id)
 local c={id=id,p={x=0,y=0,z=0},vel={x=0,y=0,z=0}}
 function c:getID() return self.id end
 function c:getPosition() return {x=self.p.x,y=self.p.y,z=self.p.z} end
 function c:getVelocity() return self.vel end
 return c
end
local function drive(d,c,speed,seconds,dt)
 dt=dt or 1/60
 c.vel={x=speed,y=0,z=0}
 local saves=0
 for _=1,math.floor(seconds/dt+.5) do
  c.p.x=c.p.x+speed*dt
  if D.tick(d,c,dt) then saves=saves+1 end
 end
 return saves
end
local function near(a,b,e) return math.abs(a-b)<=(e or .5) end
-- Legacy save without the field starts at zero; corrupt values are cleaned.
local d={serial=7,service={stage="vehicle"}}
local a=car(1)
assert(D.tick(d,a,1/60)==false and d.meters806==0)
-- 20 m/s for 30 s is 600 m with saves at 250 and 500.
assert(drive(d,a,20,30)==2)
assert(near(d.meters806,600),d.meters806)
-- Existing saves keep counting from their mileage.
local old={serial=8,service={stage="vehicle"},meters806=1240}
local b=car(2)
D.tick(old,b,1/60)
assert(drive(old,b,10,2)==1 and near(old.meters806,1260))
for _,bad in ipairs({-5,0/0,1/0,"12",{}}) do
 local x={serial=9,service={stage="vehicle"},meters806=bad}
 D.tick(x,car(3),1/60);assert(x.meters806==0)
end
-- Teleport: a 500 m hop in one frame is not counted.
D.reset();D.tick(d,a,1/60)
local m=d.meters806
a.p.x=a.p.x+500;D.tick(d,a,1/60)
assert(d.meters806==m)
-- Plausible speed but position disagrees with velocity (recovery reset).
a.vel={x=0,y=0,z=0};a.p.x=a.p.x+1;D.tick(d,a,1/60)
assert(d.meters806==m)
-- Jump: large vertical change rejected.
a.vel={x=20,y=0,z=0};a.p.x=a.p.x+.3;a.p.z=a.p.z+3;D.tick(d,a,1/60)
assert(d.meters806==m)
-- Cross vehicle: switching cars never counts the gap between them.
local c=car(4);c.p={x=a.p.x+0.2,y=0,z=a.p.z};c.vel={x=20,y=0,z=0}
D.tick(d,c,1/60);assert(d.meters806==m)
-- Engine swap on the same car (new serial) is a fresh anchor.
d.serial=70;a.p.x=a.p.x+.3;D.tick(d,a,1/60);assert(d.meters806==m)
d.serial=7
-- Stand work does not count and re-anchors on return.
d.service.stage="stand";drive(d,a,20,1);assert(d.meters806==m)
d.service.stage="vehicle"
a.p.x=a.p.x+5;D.tick(d,a,1/60);assert(d.meters806==m)
drive(d,a,20,1);assert(near(d.meters806,m+20))
-- Towing: coupled vehicles do not count.
m=d.meters806
core_trailerRespawn={getTrailerData=function() return {[9]={trailerId=1}} end}
drive(d,a,20,5);assert(d.meters806==m)
core_trailerRespawn={getTrailerData=function() error("boom") end}
D.tick(d,a,1/60);drive(d,a,20,1);assert(near(d.meters806,m+20))
core_trailerRespawn=nil
-- Paused, long frames and nil caller input are rejected without error.
m=d.meters806
a.p.x=a.p.x+1;assert(D.tick(d,a,0)==false)
a.p.x=a.p.x+1;assert(D.tick(d,a,1)==false)
assert(D.tick(nil,a,1/60)==false and D.tick(d,nil,1/60)==false)
assert(D.tick(d,{},1/60)==false and d.meters806==m)
-- Parked: no velocity, no movement, no mileage.
D.tick(d,a,1/60);a.vel={x=0,y=0,z=0}
for _=1,600 do D.tick(d,a,1/60) end
assert(d.meters806==m)
assert(type(d.meters806)=="number" and d.meters806>=0)
print(string.format("Passed engine mileage %.1f m",d.meters806))
""")
