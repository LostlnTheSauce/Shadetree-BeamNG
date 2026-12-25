from pathlib import Path
from lupa.lua51 import LuaRuntime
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
function v:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
core_camera={getPosition=function()return vec3(0,0,0)end,getForward=function()return vec3(0,1,0)end}
function ColorF(...)return {...} end
local n=0
debugDrawer={drawSphere=function(_,p,r,c)n=n+1;assert(r>0 and p.y>.45 and p.y<.46 and c[1]>0)end}
function count()return n end
function castRayStatic()return 3 end
""")
d=Path("mod/lua/ge/extensions/shadetree")
lua.globals().M=lua.execute((d/"feel805.lua").read_text())
lua.execute("""
local s={}
local p=vec3(0,1,0)
M.tick(nil,.016)
M.tick(s,.016)
assert(M.grip(s,"x",p)==p)
M.tick(s,.016)
local x=M.grip(s,"x",p+vec3(.1,0,0)).x
assert(x>.061 and x<.1)
M.tick(s,.016)
assert(M.grip(s,"x",p+vec3(.1,0,0)).x>x)
local nextP=vec3(1,0,1)
assert(M.grip(s,"x",nextP)==nextP)
assert(M.grip(s,"y",p)==p)
for _,dir in ipairs({1,-1}) do
 local c=count()
 M.turn(s,p,dir);M.draw(s)
 assert(count()==c+5)
 M.tick(s,.1);M.tick(s,.1);M.draw(s)
 assert(count()==c+5 and not s.turn805)
end
M.turn(s,p,0)
assert(not s.turn805)
""")
if 'radius+.005' in (d/'service.lua').read_text():
 lua.globals().V=lua.execute((d/'service.lua').read_text())
 lua.execute("""
 local s={}
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 assert(V.aim(s,eye,f,{a=vec3(.033,1,0)},.029)=='a')
 assert(V.aim(s,eye,f,{a=vec3(.033,2.8,0)},.029)==nil)
 assert(V.aim(s,eye,f,{a=vec3(.003,1,0),b=vec3(.004,1,0)},.029,{a=3,b=4})=='a')
 """)
print("PASS grip lag limit, camera reset, turn confirmation and expiry")
