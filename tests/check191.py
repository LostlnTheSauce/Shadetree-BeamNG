"""Fuel delivery and cooling isolation. Run from the Shadetree root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.globals().E=lua.execute(Path('mod/lua/common/stgEfi120.lua').read_text())
lua.execute("""
local a={1,60,408,408,3,3,1,1,1,.96,1,.875,10,44,34,0,0,0}
local s={a=a,trims={0,0,0}}
local function close(x,y) assert(math.abs(x-y)<.00001, x.." vs "..y) end
local function step(rpm,boost,power,shot)
 return E.step(s,rpm,1,true,power~=false,0,shot or 0,boost)
end
local na=step(2200,0)
close(step(2200,10),na)
close(s.psi,70);close(s.differential,60)
assert(s.learning and not s.pumpLimited)
step(2200,10,false)
assert(s.psi==0 and not s.learning)
step(6000,14)
assert(s.pumpLimited and s.duty==100 and s.lambda>.875 and not s.learning)
local pressure=s.psi
close(1550-pressure*9,1140*math.sqrt(s.differential/60))
step(6900,14)
close(pressure,s.psi)
local lean=s.lambda
a[2]=75
step(6900,14)
close(pressure,s.psi);close(lean,s.lambda)
step(6900,14,true,100)
assert(s.psi<pressure and s.lambda>lean)
a[2]=60
a[9]=1.42
step(6000,0)
assert(s.duty>80)
for _,fuel in ipairs({1,1.42}) do
 a[9]=fuel
 for psi=40,75,5 do
  a[2]=psi
  for boost=0,16,2 do
   local prev=0
   for rpm=800,7500,100 do
    local l=step(rpm,boost)
    assert(l>=.55 and l<=1.65 and s.duty>=prev and s.duty<=100)
    assert(s.psi<=psi+boost and s.differential>0)
    close(s.psi-boost,s.differential)
    if s.pumpLimited then close(1550-s.psi*9,s.duty/100*1140*math.sqrt(s.differential/60)) end
    prev=s.duty
   end
  end
 end
end
print('PASS 9,792 EFI combinations, pressure balance, regulator ceiling, supply loss and wet plate')
""")
# Exercise real vehicle tick, system packet, measured gauge and cooling changes.
fixture=Path('tests/systems400.py').read_text().split('sync();run(3,800,0)')[0]
exec(fixture+"""
local speed=50
obj.getEnvTemperature=function() return 293.15 end
obj.getFrontAirflowSpeed=function() return speed end
local info={coolantMass=14,coolantLeakRateRadiator=0}
local t={additionalCoolantEnergyPerStep=0,coolantTemperature=102,oilTemperature=93,debugData={engineThermalData=info}}
e.thermals=t
local rad={radiatorArea=.37,radiatorEffectiveness=9000,thermostatTemperature=90}
v={data={mainEngine=rad}}
local function tick(core,stat,fan)
 local r=d.systems.fitted
 r.radiator,r.thermostat,r.electricFan=core,stat,fan
 sync()
 t.additionalCoolantEnergyPerStep=123
 run(1,5500,1)
 assert(math.abs(last[6]-(t.coolantTemperature*1.8+32))<.1)
 return t.additionalCoolantEnergyPerStep
end
assert(tick(1,1,0)==123)
assert(tick(2,1,0)<123)
rad.radiatorEffectiveness=15000
assert(tick(2,1,0)==123,'native core doubled')
assert(tick(2,2,2)==123,'extra cooling at highway speed')
local fast=tick(4,2,2)
assert(fast<123,'competition heat rejection missing')
speed=0
assert(fast<tick(4,2,2) and tick(2,2,2)<123)
info.coolantLeakRateRadiator=1
assert(tick(2,2,2)==123 and tick(4,2,2)==123)
info.coolantLeakRateRadiator=0
t.coolantTemperature=85
assert(tick(2,1,0)==123 and tick(2,2,0)<123)
t.coolantTemperature=78
assert(tick(2,2,0)==123)
print('PASS stock, upgraded and in-bay radiators, fan, thermostat, gauge and leak')
\"\"\")""")
