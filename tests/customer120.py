"""Customer cars act on cooling, brake and wheel faults while driving."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
L=LuaRuntime();L.execute('''
shadetree_running600={}
local E=dofile("mod/lua/common/stgBayEngine090.lua")
local R=dofile("mod/lua/common/stgBayRunning090.lua")
local bad={};local function is(k) return bad[k]==true end
local function bay(off,cool) return {n=1,state={},engine090={off=off or {},turns={},installed={},replaced={},coolant=cool or 100}} end
assert(E.heat120({n=1,state={}},is)==0 and E.heat120(bay(),is)==0)
assert(E.heat120(bay{pumpBelt=true},is)==2 and E.heat120(bay({},10),is)==2 and E.heat120(bay({},60),is)==1 and E.heat120(bay{pumpFan=true},is)==1)
bad.radiator=true;assert(E.heat120(bay(),is)==1);bad.radiator=nil
bad.pumpBelt=true;assert(E.heat120({n=1,state={}},is)==1);bad.pumpBelt=nil
local function road(j,a,b,c,d) local r=R.road120(j,is);for i,n in ipairs{a,b,c,d} do assert(math.abs(r[i]-n)<.001,i.." "..r[i]) end end
road({},1,1,1,1)
bad.rollFL=true;road({},.38,1,1,1);bad.rollFL=nil
bad.brakeRR=true;road({},1,1,1,.55);bad.brakeRR=nil
local function corner(front) local c={parts={},turn={},wear={},adjust=2};for _,k in ipairs(front and {"disc","pad","hub","shock","caliper","hose","tie"} or {"drum","shoe","rearShock"}) do c.wear[k]=14 end;return c end
local c=corner(true);road({running090={FL=c}},1,1,1,1)
c.wear.pad=90;road({running090={FL=c}},.55,1,1,1);c.parts.pad={part090={wear=0}};road({running090={FL=c}},1,1,1,1)
c.parts.pad=false;road({running090={FL=c}},0,1,1,1);c.parts.pad=nil;c.wear.pad=14
c.parts.hose=false;road({running090={FL=c}},0,.35,.35,.35);c.parts.hose=nil
c.wheelOff=true;road({running090={FL=c}},-1,1,1,1)
-- The car itself.
local w={};for i,n in ipairs{"FL","FR","RL","RR"} do w[i]={name=n,initialBrakeTorque=1000,brakeTorque=1000,frictionTorque=3} end
wheels={wheels=w};electrics={values={airspeed=0}}
local e={outputAV1=80,thermals={coolantTemperature=88}};local shaft={RL={wheel=w[3],friction=3},RR={wheel=w[4],friction=3},prop={friction=9}};powertrain={getDevice=function() return e end,getDevices=function() return shaft end}
local V=dofile("mod/lua/vehicle/extensions/stgCustomer120.lua")
V.set(0,1,.38,1,1);assert(w[2].brakeTorque==380 and w[1].brakeTorque==1000)
V.set(0,-1,1,1,1);assert(shaft.RL.friction==6000 and shaft.prop.friction==9);V.set(0,-1,1,1,1);V.set(0,1,1,1,1);assert(shaft.RL.friction==3 and shaft.RR.friction==3 and w[2].brakeTorque==1000)
local function run(h,sec,speed,rpm) e.thermals.coolantTemperature=88;electrics.values.airspeed=speed;e.outputAV1=rpm/9.5493;V.set(0);V.updateGFX(.02);V.set(h)
 for i=1,sec*50 do e.thermals.coolantTemperature=e.thermals.coolantTemperature+(88-e.thermals.coolantTemperature)*.001;V.updateGFX(.02) end;return e.thermals.coolantTemperature end
assert(math.abs(run(0,60,0,800)-88)<.1)
local idle,go,none=run(1,120,0,800),run(1,120,25,2000),run(2,120,25,2000)
print(idle,go,none);assert(idle>98 and idle<115 and go<95 and none>125)
''');print('PASS')
