"""Run with lupa from project root. Geometry-independent cursor checks."""
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute("""
local v={}
v.__index=v
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},v) end
function v.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function v.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function v:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function v:length() return math.sqrt(self:dot(self)) end
function castRayStatic() return wall or 3 end
local function module(name)
 return dofile("mod/lua/ge/extensions/shadetree/"..name..".lua")
end
shadetree_service=module("service")
local B,T,I=module("shortblock"),module("surgery"),module("spark")
local eye,f=vec3(0,0,0),vec3(0,1,0)
local S={data={service={stage="stand",lifters={}}}}
S.bottomTargets={main1=vec3(.012,.6,0),main2=vec3(.018,2,0)}
S.bottomColors={main1=3,main2=3}
local k,err=B.target(S,eye,f)
assert(k=="main2" and math.abs(err-.009)<1e-8)
S.bottomTargets={piston1=vec3(0,1,0),piston2=vec3(.03,1,0),main1=vec3(.001,1,0)}
S.bottomColors={piston1=3,piston2=0,main1=0}
assert(B.target(S,eye,f)=="piston1")
S.carry={kind=4}
-- The occupied bore can now be selected to explain that it is occupied.
assert(B.target(S,eye,f)=="piston1")
S.bottomTargets.piston1.x=.06
assert(B.target(S,eye,f)=="piston2")
wall=.2
assert(not B.target(S,eye,f))
wall=nil
S.carry={kind=2}
S.surgeryTargets={head1=vec3(.015,1,0),head2=vec3(0,1,0),cam=vec3(0,1,0)}
S.surgeryColors={head1=0,head2=3,cam=0}
assert(T.target(S,eye,f)=="head1")
S.carry.kind=1
assert(T.target(S,eye,f)=="cam")
S.carry=nil
S.serviceTargets={lifter15=vec3(.02,2,0),rod1=vec3(.019,2,0)}
assert(shadetree_service.target(S,eye,f)=="lifter15")
S.sparkTargets={cap=vec3(0,1,0)}
assert(I.target(S,eye,f)=="cap")
for i=1,8 do
 local a=i*math.pi/4
 S.surgeryTargets={valve16=vec3(.0436*math.sin(a),2.5,.0436*math.cos(a))}
 assert(T.target(S,eye,f)=="valve16")
end
local H=module("handling")
shadetree_surgery=T
S.surgery,S.transfer=true,{}
S.surgeryTargets={spring7=vec3(0,1,0)}
S.cartTargets={centre=vec3(0,1.7,0)}
assert(H.overEngine(S,eye,f),"cart intercepted spring 7")
S.surgeryTargets.spring7.x=.17
assert(not H.overEngine(S,eye,f),"empty ray locked out cart")
print("PASS angular targeting, reach, carried assemblies, empty slots and one-degree valve probes")
""")
