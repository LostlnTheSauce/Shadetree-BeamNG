"""Direct work targets without mode switching."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:cross(b)return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length()return math.sqrt(self:dot(self))end
function V:normalized()return self*(1/self:length()) end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end}) end
quatFromDir=quatFromEuler
function castRayStatic()return 3 end
core_camera={getPosition=function()return vec3(0,0,1.55)end,getForward=function()return vec3(1,0,0)end}
""")
for name in 'top bottom fleet accessories assembly service surgery shortblock spark systems maintenance direct1000 stand'.split():
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf8'))
vm.execute("""
local D,A=shadetree_direct1000,shadetree_assembly
local d=A.new()
local S={data=d,objects={},pos={},rot=quatFromDir(),centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1.22,.78),equipment901=false}
local function spawn(k)assert(not S.objects[k],k);S.objects[k]=true end
local function move(k,p,r)assert(S.objects[k] and r and p.x,k)end
local function frame()
 local ready=D.prepare(S)
 shadetree_service.position(S,spawn,move,S.rot)
 shadetree_surgery.position(S,spawn,move,S.rot)
 shadetree_shortblock.position(S,spawn,move,S.rot)
 shadetree_maintenance.position(S,spawn,move,S.rot)
 D.finish(S)
 assert(not S.service and not S.surgery and not S.shortblock and not S.ignition and S.maintenance==nil)
 assert(S.equipment901==false and S.saved1000==nil)
 return ready
end
local dir=vec3(.6,.68,-.53):normalized()
local function at(p,dist) return p-dir*(dist or .7),dir end
local function hit(kind,id,dist)
 local p=assert(S[({service="serviceTargets",surgery="surgeryTargets",shortblock="bottomTargets",spark="sparkTargets",maintenance="maintenanceTargets"})[kind]][id],id)
 local h=D.pick(S,at(p,dist))
 assert(h and h.kind==kind and h.id==id,kind..id..tostring(h and h.kind..h.id))
 assert(h.pos==p and type(h.label)=="string" and math.abs(h.distance-(dist or .7))<1e-6)
 return h
end
-- In the car the crane cache must exist before service targets appear.
assert(frame() and not S.serviceTargets.mount1)
S.standStage="vehicle"
assert(frame() and S.serviceTargets.mount1 and S.serviceTargets.bolt1 and S.surgeryTargets.exhaust1)
local old=d.systems
d.systems=d.systems or shadetree_systems.new()
local rad=assert(S.maintenanceTargets.radiator)
local from=rad+vec3(.215,.65,.06)
local back=vec3(0,-1,0)
local body=D.pick(S,from,back)
assert(body and body.id=="radiator" and body.distance<.65)
d.systems.fitted.radiator=0
body=D.pick(S,from,back)
assert(not body or body.id~="radiator")
d.systems.fitted.radiator=1;d.systems=old
local h=hit("service","bolt1")
assert(h.fastener and h.level==3)
local ok,msg=D.act(S,h,nil,nil,-1)
assert(ok and d.service.bolts[1]==2,msg)
assert(not S.service and S.maintenance==nil)
assert(not D.act(S,h,nil,nil,0))
h=hit("service","mount1");assert(h.fastener and h.level==3)
-- Reach and intake shadowing.
assert(D.pick(S,at(S.serviceTargets.bolt1,2.5))==nil)
S.pos.pump=S.serviceTargets.bolt1-dir*.3-vec3(0,0,.01)
assert(D.pick(S,at(S.serviceTargets.bolt1)),"the fixed fuel line end is not a target")
S.pos.throttle,S.pos.pump=S.pos.pump,nil
do local top=A.top;A.top=function() return 1 end
assert(D.pick(S,at(S.serviceTargets.bolt1))==nil);A.top=top end
S.pos.throttle=nil
-- An active mode keeps direct idle.
S.surgery=true
assert(not D.prepare(S) and D.pick(S,at(S.serviceTargets.bolt1))==nil)
D.finish(S);assert(S.surgery==true);S.surgery=false
-- Ignition borrows its mode only for the call.
assert(frame())
S.sparkTargets={plug1=S.mount+vec3(-.25,-.2,-.16)}
h=hit("spark","plug1")
ok,msg=D.act(S,h,nil,nil,0)
assert(not ok and msg=="Release wire 1 first" and not S.ignition)
S.sparkTargets={}
-- Fluids persist in a session table, never in S.maintenance.
local function fluid(id,expect)
 assert(frame())
 local h=hit("maintenance",id)
 local ok,msg=D.act(S,h,nil,nil,0)
 assert(ok==(expect~=false),id..tostring(msg))
 assert(S.maintenance==nil)
end
fluid("pan");assert(S.fluids1000.pan)
fluid("drain");assert(d.bottom.drainOpen and d.bottom.oil==0)
fluid("drain");fluid("oilJug");assert(D.busy(S))
assert(frame() and S.serviceTargets.bolt1)
assert(D.pick(S,at(S.serviceTargets.bolt1))==nil or D.pick(S,at(S.serviceTargets.bolt1)).kind=="maintenance")
fluid("oilFill");assert(S.fluids1000.pouring)
assert(not D.update(S,2) and D.update(S,2) and d.bottom.oil==5 and S.fluids1000.held=="oil" and not S.fluids1000.pouring)
assert(D.act(S,{kind="maintenance",id="oilJug"},nil,nil,0) and not D.busy(S))
-- Engine stand: bottom end fasteners, instant fills stay with the jug.
d.service.stage="stand";S.transfer={stage="stand"}
assert(frame() and S.bottomTargets.panBolt1 and S.bottomTargets.oil)
h=hit("shortblock","panBolt1");assert(h.fastener and h.level==3)
ok,msg=D.act(S,h,nil,nil,-1)
assert(ok and d.bottom.panBolt[1]==2 and not S.shortblock,msg)
h=D.pick(S,at(S.bottomTargets.oil))
assert(not h or h.kind~="shortblock" or h.id~="oil")
assert(d.bottom.oil==5)
-- 0.99: the pan is solid. Any bare spot on it picks the pan, and the flywheel
-- and crossbar behind it cannot be reached through it.
for i=1,8 do d.bottom.panBolt[i]=0 end
assert(frame())
local side=vec3(1,0,0)
for _,y in ipairs({-.25,-.1,0,.1,.25}) do
 h=D.pick(S,S.mount+vec3(-.9,y,-.56),side)
 assert(h and h.id=="pan" and h.label,"pan side "..y.." "..tostring(h and h.id))
end
local fly=S.bottomTargets.flywheel
local below=S.mount+vec3(.05,.05,-1.1)
local through=(fly-below):normalized()
assert(shadetree_shortblock.panDepth099(S,below,through))
h=D.pick(S,below,through);assert(h and h.id=="pan",h and h.id)
S.rear1000=true;S.transfer={stage="stand"}
local bar=S.centre+S.rot*(vec3(3.74,4.62,1.18)+vec3(.232,-.63,-.34))
local eye=bar-side*1.5
assert(shadetree_stand.handle130(S,eye,side)==24)
local keep=S.pan099
S.pan099={origin=bar-side*.6,vec3(1,0,0),vec3(0,1,0),vec3(0,0,1),half={.185,.322,.0645}}
assert(shadetree_stand.handle130(S,eye,side)==nil)
S.pan099=keep;S.rear1000=nil
h=hit("shortblock","panBolt1");assert(h.fastener and h.level==0)
h=D.pick(S,S.mount+vec3(-.9,0,-.56),side)
ok,msg=D.act(S,h,nil,nil,0);assert(ok and not d.bottom.pan,msg)
assert(frame() and not S.pan099)
h=D.pick(S,below,through);assert(not h or h.id~="pan")
-- Hoist and busy hands disable direct work and drop a held jug.
S.fluids1000.held="oil";S.hand="ratchet"
assert(not D.prepare(S) and not D.busy(S));S.hand=nil
d.service.stage="hoist";assert(not D.prepare(S))
print("direct1000 ok")
""")
