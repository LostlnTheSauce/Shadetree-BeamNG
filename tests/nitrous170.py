"""0.17.0 nitrous D3: under-dash arming panel, manual or automatic WOT activation with the same limits, saved mode, legacy saves."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute('package.path="mod/lua/common/?.lua;"..package.path')
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance','diagnosis'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
for k in ('stgPerformance','stgCarb'):
    lua.globals()[k]=lua.execute(Path('mod/lua/vehicle/extensions',k+'.lua').read_text(encoding='utf-8-sig'))
lua.execute("""
local A,P,B,H,D,C,X=shadetree_assembly,shadetree_performance,shadetree_systems,shadetree_health,shadetree_diagnosis,stgCarb,require("power120")
local d=A.new()
local function use(k,n)
 local ok,msg=P.use(d,k,n or 0)
 assert(ok and P.valid(d),msg or k)
 return msg
end
-- Legacy save: no mode field, kit fitted the old way.
assert(P.buy(d,1))
d.loc.carb=25;use("plate");d.loc.carb=0
for _,k in ipairs({"bottle","blue","red","line","feedT","switch"}) do use(k) end
assert(d.performance.auto==nil and P.valid(d))
assert(P.indicator(d):match("SAFE") and P.indicator(d):match("Button"))
d.performance.auto=1;assert(not P.valid(d));d.performance.auto=nil

-- Laptop row is appended last and toggles the saved mode.
local rows=X.rows(d)
assert(rows[#rows].name==X.modeRow and rows[#rows].price==nil and #rows==11)
local ok,msg=X.buy(d,#rows);assert(ok and d.performance.auto==true and msg:match("automatic"),msg)
assert(X.rows(d)[#rows].spec:match("Automatic"))
assert(X.buy(d,#rows) and d.performance.auto==false and P.valid(d))
-- Panel K toggle, allowed while armed.
use("valve");use("arm")
assert(use("mode"):match("Auto WOT") and d.performance.auto==true)
assert(not P.use(d,"mode",1))
use("mode");assert(d.performance.auto==false)
use("arm");use("valve")

-- Geometry: panel moved under the dash, everything on it moved by the same offset.
vec3=function(x,y,z) return {x=x,y=y,z=z} end
local O={}
local function add(a,b) return setmetatable({x=a.x+b.x,y=a.y+b.y,z=a.z+b.z},getmetatable(a)) end
local V={__add=add,__sub=function(a,b) return setmetatable({x=a.x-b.x,y=a.y-b.y,z=a.z-b.z},getmetatable(a)) end,__mul=function(a,n) return setmetatable({x=a.x*n,y=a.y*n,z=a.z*n},getmetatable(a)) end}
quatFromEuler=function() return setmetatable({},{__mul=function(_,v) return v end}) end
vec3=function(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
local R={};setmetatable(R,{__mul=function(_,v) return v end})
local q={};setmetatable(q,{__mul=function(_,v) return v end})
local placed={}
local S={data=d,objects={},centre=vec3(0,0,0),rot=R,mount=vec3(0,1.33,.6)}
d.service.stage="vehicle"
shadetree_parts120={}
local function spawn(k,m) S.objects[k]=m end
local function move(k,p,r) placed[k]={p=p,r=r} end
D.position(S,spawn,move,q)
local t=S.diagnosisTargets
local c=X.cabin170
assert(math.abs(t.switch.x-c[1])<.06 and math.abs(t.switch.y-c[2])<.12,"switch target on dash panel")
assert(t.switch.y<.3 and t.switch.y>0 and t.switch.z>.5 and t.switch.z<.8 and t.switch.x<0,"below dash, driver side")
local m=placed.p5dash186.p
assert(math.abs(m.x-c[1])<1e-9 and math.abs(m.y-c[2])<1e-9 and math.abs(m.z-c[3])<1e-9)
assert(placed.p5dash186.r==R,"panel follows the body, not the engine mount")
-- Arm, retard and mode sit on the panel within reach of each other, separate enough to aim.
for _,k in ipairs({"arm","retard","mode"}) do
 local p=t[k];assert(p,k)
 assert(math.abs(p.x-t.switch.x)<.1 and math.abs(p.y-t.switch.y)<.12 and math.abs(p.z-t.switch.z)<.05,k)
end
local dx,dy=t.arm.x-t.mode.x,t.arm.z-t.mode.z
assert(math.sqrt(dx*dx+dy*dy)>.030)
-- Bay plumbing stays in the bay.
assert(t.feedT and t.line,"bay targets");assert(t.feedT.y>1 and t.line.y>1,t.feedT.y.." "..t.line.y)
assert(not placed.p17lamp)
use("valve");use("arm")
D.position(S,spawn,move,q)
assert(placed.p17lamp and placed.p17lamp.p.y<.3,"armed lamp on the panel")
use("arm");use("valve")
-- Placement prompt agrees.
shadetree_bounds1000={}
local parts=assert(loadfile("mod/lua/ge/extensions/shadetree/parts120.lua"))()
assert(P.wet186.carryTip(S,"switch"):match("dash"))

-- Vehicle: both modes keep the same limits.
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0,starterTorque=250,inertia=.2,
 nitrousOxideInjection={isExisting=false,updateGFX=function() end},thermals={exhaustEndNodes={}}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=0,ignitionLevel=2}}
obj={getID=function()return 50 end,queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end,addParticleByNodesRelative=function()end}
shadetree_workshop={vitals=function(...)
 local a={...};H.receive(d,a[10]);B.receive(d,a[11]);P.receive(d,a[12])
end}
local car={queueLuaCommand=function(_,cmd)assert(loadstring(cmd))()end}
scenetree={findObjectById=function(id) return id==50 and car or nil end}
be={getPlayerVehicle=function() return car end}
H.new(d)
local function unpacked(x)return assert(loadstring("return "..x))() end
local function sync() C.set(0,false,1,0,d.serial,5,100,0,0,unpacked(H.pack(d)),unpacked(B.packet(d)),unpacked(P.packet(d))) end
local function run(sec,rpm,load)
 e.outputAV1=rpm/9.549296586
 electrics.values.throttle_input=load
 for i=1,sec*50 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
  e.nitrousOxideTorque=0;e.engineVolumeCoef=1
  e.nitrousOxideInjection.updateGFX(.02)
 end
 return P.status(d)
end
-- First purchase while the car is already reporting an empty bottle.
do
 local previous=d
 d=A.new()
 d.service.stage="vehicle"
 H.new(d)
 sync()
 run(.4,0,0)
 assert(P.buy(d,1) and P.status(d).lb==10)
 run(.4,0,0)
 assert(P.status(d).lb==10,"a pre-purchase report erased the included charge")
 sync()
 run(.4,0,0)
 assert(P.status(d).lb==10,"the car kept the empty bottle after sync")
 assert(P.receive(d,d.performance.rev..",76543,740,99,875,0,0,8,0"))
 assert(P.buy(d,1) and P.status(d).lb==7.6543,"inspection must not refill the bottle")
 d=previous
end
use("valve")
sync()
-- Disarmed packet still hooks the plumbed kit so the cabin can arm later.
assert(run(.3,4100,1).reason=="Switch off" and electrics.values.stg170n2o==0)
-- Cabin arm from the seat, manual mode: needs the button.
assert(P.cabin(d,"arm",50) and d.performance.armed)
assert(run(.3,4100,1).reason=="Ready" and e.nitrousOxideTorque==0 and electrics.values.stg170n2o==1)
C.spray(true)
local v=run(.3,4100,1);assert(v.hp>40 and e.nitrousOxideTorque>0 and electrics.values.stg170n2o==2)
C.spray(false);assert(run(.3,4100,1).hp==0,"releases with the button")
-- Automatic mode from the seat: no button, sprays only at WOT inside the window.
local ok,msg=P.cabin(d,"mode",50);assert(ok and msg:match("ARMED") and msg:match("Auto"),msg)
assert(run(.3,4100,.5).reason=="Ready" and e.nitrousOxideTorque==0,"part throttle stays off")
assert(run(.3,2200,1).reason=="RPM window" and e.nitrousOxideTorque==0)
assert(run(.3,9000,1).reason=="RPM window","limiter margin kept")
v=run(.3,4100,1);assert(v.hp>40 and e.nitrousOxideTorque>0)
assert(run(.3,4100,.5).hp==0,"releases on lift")
-- Saved mode reaches the vehicle on a full resend too.
d.performance.lb=.0005;d.performance.rev=d.performance.rev+1;sync()
assert(run(.3,4100,1).reason=="Empty")
d.performance.lb=8;d.performance.rev=d.performance.rev+1;sync()
assert(run(.3,4100,1).hp>40)
assert(P.cabin(d,"arm",50) and not d.performance.armed)
assert(run(.3,4100,1).reason=="Switch off" and e.nitrousOxideTorque==0)
assert(not P.cabin(d,"bogus",50))
d.service.stage="stand";assert(not P.cabin(d,"arm",50));d.service.stage="vehicle"
assert(P.valid(d) and A.valid(d))
""")

# Automatic mode keeps the 0.12 activation safety latched until a lift.
lua.execute("""
local X=require("power120")
local n=X.configure(nil,"500,0,4,15,0,1,100")
local s={reason=8,held=false,a={[3]=2},psi=500,lb=5,lambda=.875,knock=0}
local _,_,r=X.nitrous(n,s,.02,4100,1,0);assert(r==14)
s.psi=900;s.reason=8
_,_,r=X.nitrous(n,s,.02,4100,1,0);assert(r==14,"stays tripped at WOT")
s.reason=5;X.nitrous(n,s,.02,4100,.3,0)
s.reason=8;_,_,r=X.nitrous(n,s,.02,4100,1,0);assert(r==8,"lift resets")
""")
print("PASS 0.17.0 under-dash panel, cabin arming, manual and automatic WOT, limits, indicator, saved mode, legacy save")
