"""Physical fluid, hardware, and in-car access regression checks."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from xml.etree import ElementTree
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:length()return math.sqrt(self:dot(self))end
function V:normalized()return self*(1/self:length()) end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end}) end
quatFromDir=quatFromEuler
function castRayStatic()return 3 end
core_camera={getPosition=function()return vec3(0,0,1.55)end,getForward=function()return vec3(1,0,0)end}
models={}
""")
for name in 'top bottom fleet accessories assembly service surgery systems maintenance'.split():
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf8'))
vm.execute("""
local M,A=shadetree_maintenance,shadetree_assembly
local d=A.new()
local S={data=d,objects={},rot=quatFromDir(),centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1.22,.78)}
local function spawn(k,model)assert(not S.objects[k],k);S.objects[k]=true;models[model]=true end
local function move(k,p,r)assert(S.objects[k] and r and p.x,k)end
local function refresh()
 assert(A.valid(d))
 M.position(S,spawn,move,S.rot)
end
local function use(k,expect)
 refresh()
 local p=assert(S.maintenanceTargets[k],k)
 local dir=vec3(.6,.68,-.53):normalized()
 local eye=p-dir*.92
 assert(M.target(S,eye,dir)==k,k)
 local ok,msg=M.act(S,eye,dir,0)
 assert(ok==(expect~=false),k..tostring(msg))
 refresh()
end
assert(M.toggle(S))
use("drain",false);use("filter",false)
use("pan");use("drain");assert(d.bottom.oil==0 and d.bottom.drainOpen)
use("filter");use("filter");use("drain");use("oilJug");use("oilFill")
assert(not M.advance(S,1.6) and d.bottom.oil==2.5)
use("oilFill");assert(not S.maintenance.pouring)
use("oilFill");assert(M.advance(S,1.6) and d.bottom.oil==5)
assert(S.maintenance.held=="oil" and M.use(S,"oilJug",0))
use("dipstick");use("dipstick")
use("petcock");use("coolantJug");use("coolantFill",false)
assert(M.use(S,"coolantJug",0));use("petcock");use("coolantJug");use("coolantFill");assert(M.advance(S,4) and d.bottom.coolant==100)
assert(S.maintenance.held=="coolant" and M.use(S,"coolantJug",0))
use("battery",false);use("ground");assert(A.fault(d)==-1);use("positive");use("battery")
use("battery");use("positive");use("ground");assert(A.fault(d)==0)
use("upperHose");use("lowerHose");use("radiator");assert(d.bottom.coolant==0)
use("radiator");use("lowerHose");use("upperHose")
use("feed");use("fuelFilter",false)
for i=1,3 do assert(M.use(S,"fuelFilter",-1)) end
use("fuelFilter");use("fuelFilter")
for i=1,3 do assert(M.use(S,"fuelFilter",1)) end
use("feed")
use("coolantJug");use("coolantFill");assert(M.advance(S,4))
assert(M.toggle(S))
S.service=true
local function service(k,delta)
 shadetree_service.position(S,spawn,move,S.rot)
 assert(S.serviceTargets[k],k)
 assert(A.serviceAction(d,k,delta or 0))
 assert(A.valid(d))
end
for i=1,4 do for j=1,3 do service("bolt"..i,-1) end end
service("cover1")
for i=1,3 do service("rocker1",-1)end
service("rocker1");service("rod1");service("lifter1")
service("lifter1");service("rod1");service("rocker1")
for i=1,3 do service("rocker1",1)end
service("cover1")
for i=1,4 do for j=1,3 do service("bolt"..i,1) end end
for _,k in ipairs({"auxalt","auxfan","auxstarter","auxpulley","auxpump"})do service(k);service(k) end
S.service=false;S.surgery=true
for _,k in ipairs({"exhaust1","exhaust1","belt","belt"})do
 shadetree_surgery.position(S,spawn,move,S.rot)
 assert(S.surgeryTargets[k],k)
 assert(shadetree_top.act(d,k,0))
 assert(A.valid(d))
end
if not d.links.fuel then assert(A.connect(d,"fuel")) end -- the pump took its line along
assert(A.fault(d)==0,select(3,A.fault(d)))
""")
for name in vm.globals().models:
    p=Path(f'mod/art/shapes/shadetree_grant/stg_{name}.dae')
    assert p.exists(), name
    if name.startswith('m4'):
        assert ElementTree.parse(p).find('.//{*}triangles') is not None
print("PASS physical oil & coolant, battery/radiator/filter, in-car rocker service, five accessories, exhaust & belt")
