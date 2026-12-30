"""Supporting equipment, startup, load behavior and GE-Vehicle Lua transport."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import wave
lua=LuaRuntime()
lua.globals().B=lua.execute(Path("mod/lua/ge/extensions/shadetree/systems.lua").read_text(encoding='utf8'))
lua.globals().C=lua.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text(encoding='utf8'))
lua.execute("""
local d={serial=4,service={stage="vehicle"},bottom={stroke=3.51},top={belt=true,pump=true},loc={quad=5},business={cash=275,economy=true,journal={}}}
assert(B.valid(d) and not B.fault(d))
assert(#B.rows(d)==14 and B.rows(d)[14].mesh=="m4radiator4")
assert(B.buy(d,1) and d.business.cash==0 and d.systems.fitted.radiator==1)
assert(B.buy(d,1) and #d.business.journal==1 and not B.buy(d,2))
d.business.economy=false
for i=1,14 do assert(B.buy(d,i)) end
assert(not B.buy(d,15))
local function act(k,n)
 local ok,msg=B.act(d,k,n)
 assert(ok and B.valid(d),msg)
end
assert(not B.act(d,"radiator"))
act("upperHose");act("lowerHose")
act("radiator");assert(B.buy(d,1));act("radiator")
assert(d.systems.fitted.radiator==2)
act("upperHose");act("lowerHose")
act("positive");assert(B.fault(d));act("positive")
assert(not B.act(d,"fuelFilter",-1)) -- inlet still on
act("feed");assert(B.fault(d))
assert(not B.act(d,"fuelFilter"))
for i=1,3 do act("fuelFilter",-1) end
assert(not B.act(d,"fuelFilter",-1));act("fuelFilter")
d.systems.clog=95
act("fuelFilter");assert(d.systems.clog==0)
act("fuelFilter");act("feed")
-- Started by hand but not screwed on, it draws air.
assert(d.systems.twist183==0 and B.fault(d)=="No fuel pressure")
for i=1,3 do act("fuelFilter",1) end
assert(not B.act(d,"fuelFilter",1) and d.systems.twist183==nil)
assert(not B.fault(d))
d.systems=B.new()
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0,starterTorque=250}
local cuts=0
function e:cutIgnition(n) self.ignitionCutTime=n;cuts=cuts+1 end
powertrain={getDevice=function() return e end}
electrics={values={throttle_input=0,ignitionLevel=2}}
obj={getID=function()return 50 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end}
local last
shadetree_workshop={vitals=function(...)
 last={...}
 assert(last[2]==d.serial and #last==11)
 B.receive(d,last[11])
end}
local function sync()
 C.set(0,false,1,0,d.serial,5,100,0,0,nil,assert(loadstring("return "..B.packet(d)))())
end
local function run(sec,rpm,load)
 e.outputAV1=rpm/9.549296586
 electrics.values.throttle_input=load
 for i=1,sec*50 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
 end
end
sync();run(3,800,0)
local q,v,p=B.readings(d)
assert(q==100 and v>14 and p==5.5 and cuts==0)
act("chargeCable");sync();run(9,800,0)
assert(d.systems.charge<100)
d.systems.charge=4;act("ground");act("ground")
e.starterEngagedCoef=1;sync();run(2,100,0)
assert(cuts>0 and e.starterTorque==0)
act("charger");sync();run(1,100,0)
assert(e.starterTorque>0 and e.starterTorque<250)
local stale=last[11]
act("charger");act("charger");assert(not B.receive(d,stale))
sync();assert(e.starterTorque==250)
act("ground");sync();assert(e.starterTorque==0)
C.set(0);assert(e.starterTorque==250)
e.starterEngagedCoef=0
d.systems=B.new();d.serial=5;d.loc.quad=0;d.bottom.stroke=3.75
cuts=0;sync();run(10,5800,1)
local _,_,weak=B.readings(d)
assert(cuts>0 and weak<5.5)
assert(B.buy(d,7));act("feed");act("electricPump");act("feed")
sync();run(3,1000,.2);cuts=0;run(10,5800,1)
assert(select(3,B.readings(d))==5.5 and cuts==0)
act("upperHose");sync();run(25,4500,.7)
assert(last[8]==0 and last[6]>240)
d.service.stage="stand";assert(B.packet(d)=="nil")
assert(not B.receive(d,"junk"))
d.systems.fitted.radiator=3;assert(not B.valid(d))
print("PASS staged systems, startup torque, charge, flow, coolant loss and stale telemetry")
""")
for name in "impact metal pour paint socket switch lift hose charge relay starve blower induction squeal".split():
    with wave.open("mod/art/shapes/shadetree_grant/stg_"+name+".wav") as f:
        assert f.getframerate()==44100 and f.getnframes()>3000 and f.getnchannels()==1
print("PASS 14 generated workshop, load and fault sound clips")

