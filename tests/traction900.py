"""Track pit laptop, sway bars, brake wear, traction bars, line lock and two-step. Run from root.

GE side: running600.trackRows / trackBuy rows, gates, cash, save validity,
native config (front bar slot, $arb_spring_R) and the packet sent to the car.
Vehicle side: stgChassis consumes running.track with the rolling500 mocks.
"""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length()return math.sqrt(self:dot(self)) end
function V:normalized()return self*(1/self:length())end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end})end
quatFromDir=quatFromEuler
function castRayStatic()return 3 end
core_camera={getPosition=function()return vec3(0,0,1)end,getForward=function()return vec3(1,0,0)end}
debugDrawer={drawSphere=function() end}
function ColorF()return {}end
shadetree_workshop={hint=function()end}
shadetree_chassis={lift=function()return true,"OK" end,hubs=function()return {} end}
""")
for k in ['business','service','undercar','running600']:
    vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text())
vm.execute("""
local M,U,B=shadetree_running600,shadetree_undercar,shadetree_business
local d={service={stage='stand'}}
local c=U.ensure(d)
local r=M.ensure(d)
local K=4
local function ok(...) local a=select(1,...);assert(a,select(2,...));return ... end
assert(M.valid(d) and r.track==nil)
local rows=M.trackRows(d)
assert(#rows==K+#M.pit and #M.pit==33)
assert(rows[1].action=="Order" and rows[K+13].action=="Locked" and rows[K+14].action=="Locked")
local p=M.packet(d)
assert(p.track.lock==false and p.track.launch==0 and p.track.preload==0 and p.track.valve==0 and p.rotor[1]==0)
-- Pit air sets both sides of an axle.
ok(M.trackBuy(d,K+1,-1));assert(c.psi[1]==31 and c.psi[2]==31)
ok(M.trackBuy(d,K+2,1));assert(c.psi[3]==33 and c.psi[4]==33)
assert(U.valid(d))
-- Hardware: cash, plumbing, single purchase.
local b=B.ensure(d);b.economy=true;b.cash=100
assert(not M.trackBuy(d,1) and not M.trackBuy(d,K+13))
b.cash=1000
ok(M.trackBuy(d,1));assert(b.cash==811 and r.air[1] and r.air[2] and M.fault(d))
assert(not M.trackBuy(d,1))
assert(U.fault(d) and not U.fault(d,"ignition"))
assert(M.trackRows(d)[1].spec=="Bleed both front brakes")
assert(not M.trackBuy(d,K+13) and not M.packet(d).track.lock)
local shop={data=d,under={stands=true}}
for i=1,2 do
 local prior=c.wheels[i]
 c.wheels[i]=0
 ok(M.before(shop,"run_bleed"..i,0))
 c.wheels[i]=prior
 if i==1 then assert(M.trackRows(d)[1].spec=="Bleed front right" and U.fault(d)) end
end
assert(M.trackRows(d)[1].spec=="Ready for burnouts" and not U.fault(d))
ok(M.trackBuy(d,2));ok(M.trackBuy(d,3));ok(M.trackBuy(d,4))
assert(not r.air[1] and not r.air[2])
assert(b.cash==811-249-279-72 and not M.fault(d))
-- Settings step, clamp and wrap.
ok(M.trackBuy(d,K+13));assert(r.track.lock==true)
ok(M.trackBuy(d,K+14,1));assert(r.track.launch==4750)
for j=1,20 do M.trackBuy(d,K+14,1) end;assert(r.track.launch==6500)
ok(M.trackBuy(d,K+14));assert(r.track.launch==2500)
for j=1,8 do M.trackBuy(d,K+12,1) end;assert(r.track.preload==6)
for j=1,15 do M.trackBuy(d,K+11,-1) end;assert(r.track.valve==-10)
ok(M.trackBuy(d,K+3));assert(r.track.barOff)
assert(M.trackRows(d)[K+3].spec=="Disconnected")
assert(not M.trackBuy(d,K+4),"OE bar has no rate adjuster")
assert(not M.trackBuy(d,K+5),"leaf rear has no rear bar")
assert(not M.trackBuy(d,K+6) and not M.trackBuy(d,K+10))
assert(not M.trackBuy(d,0) and not M.trackBuy(d,K+15) and not M.trackBuy(d,1.5))
assert(M.valid(d))
p=M.packet(d)
assert(p.track.lock==true and p.track.launch==2500 and p.track.preload==6 and p.track.valve==-10)
-- Native config: disconnected front bar is an empty slot.
local cfg={partsTree={children={}}}
for _,k in ipairs({"barstow_suspension_F","barstow_suspension_R","barstow_steering"}) do cfg.partsTree.children[k]={id=k} end
assert(M.configure(cfg,d));assert(not M.configure(cfg,d))
local bar=cfg.partsTree.children.barstow_suspension_F.children.barstow_swaybar_F
assert(bar.chosenPartName=="" and cfg.vars["$arb_spring_R"]==nil)
ok(M.trackBuy(d,K+3));assert(not r.track.barOff)
assert(M.configure(cfg,d) and bar.chosenPartName=="barstow_swaybar_F" and not M.configure(cfg,d))
-- Four-link with race coilovers: rear bar rate, traction bars inert.
local function buy(sku) for i,row in ipairs(M.catalog) do if row.sku==sku then ok(M.buy(d,i,1));return end end error(sku) end
b.cash=10000
buy("leaf3");buy("rearShock4")
r.parts.leaf3=3;r.parts.leaf4=3;r.parts.rearShock3=4;r.parts.rearShock4=4
assert(M.valid(d) and not M.fault(d))
assert(not M.trackBuy(d,K+12) and M.packet(d).track.preload==0)
ok(M.trackBuy(d,K+5,1));assert(r.track.rearBar==6)
assert(M.configure(cfg,d) and cfg.vars["$arb_spring_R"]==6000 and not M.configure(cfg,d))
r.parts.leaf3=1;r.parts.leaf4=1;r.parts.rearShock3=1;r.parts.rearShock4=1
assert(M.configure(cfg,d) and cfg.vars["$arb_spring_R"]==nil)
-- Rotor wear returns from the car and asks for a fresh set.
p=M.packet(d)
assert(M.receive(d,{running={revision=p.revision,rotor={50,0,0,3}}}))
assert(r.wear["disc1:1"]==50 and r.wear["drum4:1"]==3 and M.packet(d).rotor[1]==50)
for i,row in ipairs(M.catalog) do if row.sku=="disc1" then assert(M.rows(d,1)[i].action=="Replace") end end
-- Save validity.
assert(M.valid(d))
for k,bad in pairs({valve=11,launch=2600,preload=-1,rearBar=21,lock="yes",stray=1}) do
 local old=r.track[k];r.track[k]=bad;assert(not M.valid(d),k);r.track[k]=old
end
r.track.own.bogus=true;assert(not M.valid(d));r.track.own.bogus=nil
r.track.own.valve=1;assert(not M.valid(d));r.track.own.valve=true
assert(M.valid(d))
-- Legacy saves without running600 data stay valid.
assert(M.valid({}) and M.valid({vehicle600={}}))
print("PASS pit laptop rows, hardware, settings, native bar config, rotor wear and validity")
""")
fixture=Path("tests/rolling500.py").read_text().split('l.execute("""\n-- Highway cruise')[0]
exec(fixture)
l.execute("""
for i=0,3 do local w=wheels.wheels[i];w.brakeTorque=1400;w.brakingTorque=0;w.brakeSurfaceTemperature=20 end
engine.setTempRevLimiter=function(self,av,o) self.temp=av end
engine.resetTempRevLimiter=function(self) self.temp=nil end
local function pack(t)
 local a={revision=1,compound={4,4,4,4},brake={0,0,0,0},bearing={0,0,0,0},damper={0,0,0,0},line={0,0,0,0},
  rotor={0,0,0,0},air={false,false,false,false},scrub=0,track={lock=false,launch=0,preload=0,valve=0}}
 for k,x in pairs(t or {}) do a.track[k]=x end
 return a
end
local ev=electrics.values
local function idle() ev.throttle_input,ev.brake_input,ev.clutch_input,ev.steering_input=0,0,0,0 end
-- Line lock needs the armed solenoid.
S.set(config({wheels={4,4,4,4},running=pack()}))
roll(0);spin(60);ev.throttle_input,ev.brake_input=1,1
run(.1)
for i=0,3 do wheels.wheels[i].coreData.brakingTorque=1500 end
S.onPhysicsStep(.0005)
assert(wheels.wheels[2].coreData.brakingTorque==1500 and wheels.wheels[0].coreData.brakingTorque==1500)
S.set(config({wheels={4,4,4,4},running=pack({lock=true})}))
run(.1)
S.onPhysicsStep(.0005)
assert(wheels.wheels[2].coreData.brakingTorque<=40 and wheels.wheels[0].coreData.brakingTorque>=4000)
print("PASS line lock gated by pit solenoid")
-- Two-step: clutch on a manual, brake on an automatic, released when unstaged.
idle();spin(0)
S.set(config({running=pack({launch=4000})}))
ev.throttle_input,ev.clutch_input=1,1
run(.1);assert(near(engine.temp,4000*math.pi/30))
ev.clutch_input=0
run(.1);assert(engine.temp==nil)
S.set(config({gearbox=4,clutch=0,pressure=0,running=pack({launch=3500})}))
ev.brake_input=1
run(.1);assert(near(engine.temp,3500*math.pi/30))
roll(3);run(.1);assert(engine.temp==nil)
roll(0);run(.1);assert(engine.temp)
S.set(nil);assert(engine.temp==nil)
S.set(config({gearbox=4,clutch=0,pressure=0,running=pack()}))
run(.1);assert(engine.temp==nil)
S.set(nil);idle()
print("PASS two-step temporary rev limiter staging and release")
-- Rear valve trims rear torque, a worn rotor fades its corner, rotor wear reports.
local a=pack({valve=-10});a.rotor={100,0,0,0}
S.set(config({running=a}))
roll(10);run(.5)
-- A worn rotor grabs and lets go once per turn, below the faded average.
local lo,hi=1e9,0
for i=1,120 do run(.013);local x=wheels.wheels[0].brakeTorque;lo,hi=math.min(lo,x),math.max(hi,x) end
assert(hi<=980.01 and hi>940 and lo<780 and lo>700 and near(wheels.wheels[1].brakeTorque,1400))
assert(near(wheels.wheels[2].brakeTorque,1120) and near(wheels.wheels[3].brakeTorque,1120))
for i=0,3 do wheels.wheels[i].brakingTorque=900;wheels.wheels[i].brakeSurfaceTemperature=600 end
run(2)
local rep=report.running
assert(rep.rotor[1]==100 and rep.rotor[2]>0 and rep.rotor[2]<1 and rep.rotor[3]>0,rep.rotor[2])
for i=0,3 do wheels.wheels[i].brakingTorque=0;wheels.wheels[i].brakeSurfaceTemperature=20 end
S.set(nil)
assert(near(wheels.wheels[0].brakeTorque,1400) and near(wheels.wheels[2].brakeTorque,1400))
print("PASS proportioning valve, rotor fade, rotor wear report and restoration")
-- Traction bars: more rear bite at launch, bound axle in corners.
roll(5);ev.throttle_input=1
S.set(config({running=pack()}));run(.2)
local base=nodes[31][1]
S.set(config({running=pack({preload=6})}));run(.2)
assert(nodes[31][1]>base*1.04 and nodes[11][1]>0,nodes[31][1]/base)
idle();roll(15);ev.steering_input=.5
S.set(config({running=pack()}));run(.2)
local flat=nodes[31][1]
S.set(config({running=pack({preload=6})}));run(.2)
assert(nodes[31][1]<flat*.97,nodes[31][1]/flat)
S.set(nil);idle()
assert(nodes[31][1]==1.1)
print("PASS traction bar launch bite and cornering bind")
""")
