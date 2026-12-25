"""Exercise the real vehicle-side support with a small, deterministic frame."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x or 0,y=y or 0,z=z or 0},V) end
function V:set(x,y,z) self.x,self.y,self.z=x,y,z end
function enablePhysicsStepHook() end
local parts={{cid=1,name="fx1l"},{cid=2,name="fx1r"}}
v={data={nodes=parts}}
obj={}
local z=.2
local stale=0
local speed=0
local push=0
function obj:getNodePosition(id) return vec3(id==1 and -.35 or .35,0,z+stale) end
function obj:getNodeVelocityVector(id)return vec3(0,0,speed) end
function obj:getPosition()return vec3()end
function obj:applyForceVector(id,f)
 assert(f.x==0 and f.y==0 and f.z>=0 and f.z<=15600)
 push=push+f.z
end
local report
function serialize(t) report=t return "{}" end
function obj:getId()return 1 end
function obj:queueGameEngineLua()end
local M=dofile('mod/lua/vehicle/extensions/stgSupport430.lua')
local function sim(n)
 for i=1,n do
  push=0
  M.onPhysicsStep(.0005)
  speed=speed+.0005*(push/800-9.81)
  z=z+speed*.0005
  if z<.2 then z=.2;speed=0 end
 end
 M.updateGFX(.1)
end
local function set(h,stand)M.configure(1,{{0,0,0,h},{.22,0,0,stand}})end
M.configure(1,{{0,.3,0,.55}})
sim(9000);assert(z==.2 and push==0)
set(.54,0);sim(10000);assert(z>.52 and z<.54)
set(.54,.4);sim(5000)
set(.1,.4);sim(9000)
assert(z>.38 and z<.41 and report[2][2]>7000)
local stable=z
for _,gap in ipairs({0,1.2,60,.07,8,120}) do
 stable=z;M.updateGFX(gap)
 assert(z==stable and report[2][1]==.40)
 set(.1,.4);sim(200)
 assert(math.abs(z-stable)<.00001 and math.abs(speed)<.00001)
end
-- A transient stale height of either sign must not release the post or launch the frame.
for _,error in ipairs({-.15,.18}) do
 stale=error;sim(110);stale=0
 assert(math.abs(z-stable)<.004 and math.abs(speed)<.065)
 sim(2000)
 assert(math.abs(z-stable)<.001)
end
set(.54,.4);sim(9000);assert(z>.52 and report[2][2]<10)
set(.1,0);sim(9500);assert(z==.2)
M.onReset();sim(100);assert(push==0)
""")
print("PASS missed frame, lift, transfer, frame gaps, unload, lower, reset")


