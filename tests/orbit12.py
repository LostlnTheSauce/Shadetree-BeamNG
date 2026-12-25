"""Precision inspection controls in a simulated walking camera. Run from project root with lupa."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute("""
local v={}
v.__index=v
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},v) end
function v.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function v.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function v.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function v:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function v:length() return math.sqrt(self:dot(self)) end
function v:normalized() return self*(1/self:length()) end
local q={}
function quatFromEuler(x,y,z) return setmetatable({angle=y},q) end
function q.__mul(a,b)
 if b.angle then return quatFromEuler(0,a.angle+b.angle,0) end
 local s,c=math.sin(a.angle),math.cos(a.angle)
 return vec3(b.x*c+b.z*s,b.y,b.z*c-b.x*s)
end
function castRayStatic() return wall or 3 end
ColorF=function(...)return {...} end
ColorI=ColorF
debugDrawer={drawSphere=function() end,drawTextAdvanced=function(self,p,s)assert(#s>0) end}
""")
folder=Path('mod/lua/ge/extensions/shadetree')
lua.globals().M=lua.execute((folder/'orbit.lua').read_text())
lua.execute('''
local active,walk,zoom=false,false,true
local eye=vec3(0,1,1.7)
local f=vec3(0,-1,0)
gameplay_walk={isWalking=function() return walk end}
commands={setFreeCamera=function() assert(not active);active=true end,setGameCamera=function() assert(active);active=false end}
function quatFromDir(dir,z)
 f=dir:normalized()
 return {x=0,y=0,z=0,w=1}
end
core_camera={getForward=function() return f end,getPosition=function() return eye end,
 unicycleZoomToggle=function() zoom=not zoom end,
 setPosRot=function(n,x,y,z) assert(n==0 and active);eye=vec3(x,y,z) end}
local S={mount=vec3(0,0,1),centre=vec3(0,0,0),rot=quatFromEuler(0,0,0),zoom=true,hold={}}
assert(not M.toggle(S));walk=true
S.hand="nut";assert(not M.toggle(S));S.hand=nil
S.mount=vec3(0,5,1);assert(not M.toggle(S))
S.mount=vec3(0,0,1)
assert(M.toggle(S) and active and not zoom and not S.hold)
assert(math.abs((eye-S.mount):length()-.98)<1e-5)
for i=1,30 do assert(M.adjust(S,'yaw',1)) end
assert(math.abs(eye.x)<1e-5)
S.shortblock=true;S.transfer={rot=S.rot}
M.tick(S,.03)
local p=eye+f*.8
S.bottomTargets={oil=p}
assert(M.adjust(S,"focus",0))
assert((eye+f*.60-p):length()<1e-5)
for _,k in ipairs({"pan","slide","pitch","yaw","zoom"}) do
 for _,sign in ipairs({1,-1}) do
   for i=1,70 do
     assert(M.adjust(S,k,sign))
     assert(S.orbit.distance>=.28 and S.orbit.distance<=1.72 and S.orbit.offset:length()<.801 and eye.z>=.12)
   end
 end
end
assert(M.adjust(S,"reset",0) and S.orbit.offset:length()==0)
assert(M.toggle(S) and not active)
assert(M.toggle(S))
walk=false;M.tick(S,.1);assert(not active and not S.orbit)
M.stop(S)
print("PASS orbit entry, focus, 730 adjustments, limits, walking exit and cleanup")
''')
