"""First person tool visibility, movement, reuse and mesh coverage."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from xml.etree import ElementTree
root=Path('mod/art/shapes/shadetree_grant')
tools='combo flat phillips spark torque ratchet cordless impact'.split()
for tool in tools:
    ElementTree.parse(root/('stg_held106'+tool+'.dae'))
vm=LuaRuntime()
vm.globals().tools=vm.table_from(tools)
source=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text()
assert 'M.dependencies={"core_camera"}' in source
assert source.count('.held106(')==1
vm.globals().render=source[source.index('function M.onPreRender'):source.index('local function clearMarker()')]
vm.execute("""
local m=dofile("mod/lua/ge/extensions/shadetree/wrench105.lua")
local s={objects={},id=1,centre={x=0,y=0,z=0},data={tool='combo'}}
local spawned=0
local v={__add=function(a,b)return b end,__mul=function(a,b)return b end}
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},v)end
function quatFromDir(a,b)return b end
local name="unicycle"
core_camera={getPosition=vec3,getQuat=vec3,getFovDeg=function()return 55 end,getActiveCamName=function()return name end}
gameplay_walk={isWalking=function()return true end}
shadetree_tools1000={current=function(d)return d end}
shadetree_direct1000={busy=function(x)return x.fluids1000 end}
scenetree={findObjectById=function(id)return id end}
local function spawn(k,model,literal)
 assert(literal and model==k)
 spawned=spawned+1
 s.objects[k]={setScale=function(o,r)o.scale=r.x end,setPosRot=function(o,x,y,z,q)o.z=z;o.roll=q end}
end
local function step(panel)
 m.held106(s,panel,spawn,.05)
 return s.objects[s.held106]
end
for _,tool in ipairs(tools) do
 s.data.tool=tool
 local o=step()
 assert(o.z> -1 and o.scale>0 and s.held106=="held106"..tool)
 local r=o.roll
 s.stroke106={age=0,delta=-1}
 assert(step().roll<r)
 step();step();assert(step().roll==r)
 assert(not step(true) and o.z< -100)
end
for _,field in ipairs({'inspect105','bare10','hand','carry','grip10','tools','computer','fluids1000','orbit','transfer'})do
 assert(step());s[field]=true;assert(not step());s[field]=nil
end
-- The stand is an ordinary work surface when parked. A transfer exists even
-- while the engine is bolted to it. The crane and suspended states are separate.
s.transfer={stage="stand"}
for _,tool in ipairs(tools) do
 s.data.tool=tool
 local obj=step()
 assert(obj.z> -1 and s.held106=="held106"..tool)
 s.hoist140={};assert(not step() and obj.z< -100);s.hoist140=nil
 assert(step()==obj)
 s.carry={};assert(not step());s.carry=nil
end
s.transfer.stage="hoist";assert(not step())
s.transfer=nil
name="orbit";assert(step()) -- walking in the live Daily Driver garage
name="free";assert(not step())
assert(spawned==8)
-- Move and turn the simulated eye between updates, including lean FOV changes.
-- Exercise the workshop render hook rather than calling the tool directly.
name="unicycle";s.rear1000=true;s.data.tool="combo"
M={};S=s;spawnProp=spawn;shadetree_wrench105=m
assert(loadstring(render))()
local o=s.objects.held106combo
local writes=0
o.setPosRot=function(self,x,y,z) writes=writes+1;self.x=x;self.y=y;self.z=z end
v.__add=function(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
local eye,angle,fov
local rot=setmetatable({}, {__mul=function(a,b)
 return vec3(math.cos(angle)*b.x-math.sin(angle)*b.y,math.sin(angle)*b.x+math.cos(angle)*b.y,b.z)
end})
core_camera.getPosition=function()return eye end
core_camera.getQuat=function()return rot end
core_camera.getFovDeg=function()return fov end
for i=1,240 do
 eye=vec3(-230+i*.015,602+math.cos(i*.1),42+.08*math.sin(i*.075))
 angle=i*.045;fov=55-23*math.sin(i*.04)^2
 M.onPreRender(1/60)
 local scale=math.tan(math.rad(fov)*.5)/.52057
 local dx,dy=o.x-eye.x,o.y-eye.y
 assert(math.abs(dx*math.cos(angle)+dy*math.sin(angle)-.19*scale)<1e-8)
 assert(math.abs(dy*math.cos(angle)-dx*math.sin(angle)-.36)<1e-8)
 assert(math.abs(o.z-eye.z+.178*scale)<1e-8)
end
assert(writes==240 and spawned==8)
""")
