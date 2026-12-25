"""Installed drive follows live RPM. Stale telemetry and the stand cannot drive it."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local mt={}
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},mt)end
mt.__add=function(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
mt.__sub=function(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function quatFromEuler(x,y,z)return setmetatable({angle=y},{__mul=function(a,b)return b end})end
""")
vm.globals().m=vm.execute(Path("mod/lua/ge/extensions/shadetree/motion806.lua").read_text())
vm.execute("""
local d={service={stage="vehicle"},serial=123,top={belt=true,balancer=true},bottom={angle=75},aux={fitted={fan=1,pulley=1}}}
local s={data=d,centre=true,mount=vec3(0,0,0)}
local q=quatFromEuler(0,0,0)
local function run(n,live)
 for i=1,n do m.step(s,q,.02,live or {id=123,rpm=960,throttle806=.5}) end
end
run(80)
assert(s.angle806 and d.bottom.angle==75 and s.run806.fan>0 and s.run806.throttle>.49)
local f,p,r=s.run806.fan,s.run806.phase,s.run806.rotor
d.aux.belt230=false
local slide=s.run806.slide
run(4)
assert(s.run806.rotor==r and s.run806.fan~=f and s.run806.slide==slide)
d.aux.belt230=true
f=s.run806.fan
d.top.belt=false;run(6)
assert(s.run806.fan==f and s.run806.rotor==r and s.run806.phase~=p)
run(80,{id=123,rpm=950});assert(s.angle806==nil and s.run806.rpm==0)
run(10,{id=124,rpm=970});assert(s.run806.rpm==0)
d.service.stage="stand";run(8);assert(not s.run806 and d.bottom.angle==75)
""")
print("PASS live crank, belt removal, no stale rotation, serial and stand isolation")
