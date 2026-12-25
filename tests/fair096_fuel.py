"""Ignition, fuel and charging faults: cause, something you notice, a second check, and a retest.
RPM and the pedal are inputs. Feel, loudness and the moving ammeter still need a look in game."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
L=LuaRuntime()
L.execute('package.path="mod/lua/common/?.lua;"..package.path')
L.execute('vec3=function(x,y,z)return {x=x,y=y,z=z}end;quatFromEuler=function()return {}end')
G=Path('mod/lua/ge/extensions/shadetree')
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','metering900','pulse806','audio700',
          'audio806','consequences1000','start155','phase260','firstfire270','instruments700','probe270','spark','service'):
 L.globals()['shadetree_'+k]=L.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
L.globals()['stgCarb']=L.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text(encoding='utf-8-sig'))
L.execute("""
A,B,C,H,F,P=shadetree_assembly,shadetree_systems,stgCarb,shadetree_health,shadetree_firstfire270,shadetree_phase260
I,Q,N,T,X=shadetree_instruments700,shadetree_probe270,shadetree_start155,shadetree_tune,shadetree_consequences1000
e={starterTorque=225,idleAV=70,idleAVOverwrite=0,starterEngagedCoef=0,ignitionCutTime=0,outputAV1=0,
 thermals={oilTemperature=88,coolantTemperature=88},engineMiscSounds={}}
function e:cutIgnition(n) self.ignitionCutTime=n;cuts=(cuts or 0)+1;longest=math.max(longest or 0,n) end
powertrain={getDevice=function()return e end}
electrics={values={ignitionLevel=2,throttle_input=0}}
local fuel={mesh="barstow_needle_fuel",rotation={x=0,y=90,z=0},min=0,max=1}
needle={mesh="barstow_needle_amps",rotation={x=0,y=0,z=0},min=0,max=1}
v={data={props={[0]=fuel,[1]=needle}}}
local pos=setmetatable({}, {__sub=function() return {length=function()return 1.5 end} end})
scenetree={findObjectById=function()return {getPosition=function()return pos end}end}
core_camera={getPosition=function()return pos end}
obj={getID=function()return 9 end,cutSFX=function()end,queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end}
Engine={Audio={playOnce=function(_,file) local k=file:match('stg_(%w+)%.wav');sound[k]=(sound[k] or 0)+1 end}}
said={}
ui_message=function(x) said[#said+1]=x end
sound={}
shadetree_workshop={vitals=function(...)
 last={...}
 if last[10] then H.receive(d,last[10]) end
 if last[11] then B.receive(d,last[11],9,last[3]) end
 H.listen(9,d,last[3],last[4],last[5],last[6])
 cues=N.step(9,d,last[3],last[4],last[5],last[6],.125);note=N.note(cues)
 shadetree_audio806.motor(9,d,last[3],last[4],last[5],last[6],{idle=650})
end}
function car(serial) d=A.new();d.serial=serial or 1;d.systems=B.new();H.new(d,3,100);C.set(0);sync();return d end
local function raw(x) return assert(loadstring("return "..x))() end
local tuned={idle=0,idleLambda=.963,pump=1,vacuum=10,lambda=.87,limit=6500}
stgPerformance={tuning=function()return tuned end}
function sync()
 local t=T.report(d)
 for _,k in ipairs({"idle","idleLambda","pump","lambda","knock"}) do tuned[k]=t[k] end
 d.systems.revision=d.systems.revision+1
 C.set((A.fault(d)),false,1,d.top.offset,d.serial,5,100,0,0,raw(H.pack(d)),raw(B.packet(d)),nil,nil,nil,nil,raw(F.packet(d,8.56)))
end
function run(sec,rpm,gas,key)
 e.outputAV1=rpm/9.549296586;e.starterEngagedCoef=key and 1 or 0
 electrics.values.ignitionLevel=key and 3 or 2
 for i=1,math.floor(sec*100+.5) do
  electrics.values.throttle_input=type(gas)=="function" and gas(i*.01) or gas or 0
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.01);C.updateGFX(.01)
 end
 return F.reading(d)
end
function read(tool,k,rpm) local ok,x=I.read(d,tool,k,{id=d.serial,rpm=rpm or 700});assert(ok,x);return x end
function vac() return (I.vacuum(d)) end
-- No sentence a player sees may name the part or the repair.
function plain(x)
 for _,w in ipairs({"battery","ground","coil","plug","distributor","rotor","filter","gasket","pump","valve","timing","compression","hose","lead","replace","tighten"}) do
  assert(not x:lower():find(w,1,true),x.." says "..w)
 end
 return x
end
""")
def case(name,code):
 L.execute(code,name=name);print("PASS",name)
case("loose plug","""
d=car();d.spark.seat={3,3,1,3,3,3,3,3};sync()
assert(P.state(d).miss[3] and P.state(d).dead==1)
sound={};run(2,750);assert(sound["155tick"] and plain(note))
local ok,x=Q.read({data=d},"sparkLamp","boot3",{rpm=700});assert(ok and x:find("Strong spark"),x)
assert(read("scope","lid3"):find("chuff") and not read("scope","lid2"):find("chuff"))
d.spark.seat[3]=3;sync();sound={};run(2,750)
assert(P.state(d).dead==0 and not sound["155tick"] and not read("scope","lid3"):find("chuff"))
-- A crossed pair is still told apart from a loose plug.
d.spark.wires[1],d.spark.wires[2]=2,1
ok,x=Q.read({data=d},"sparkLamp","boot1",{rpm=700});assert(x:find("out of sequence"),x)
assert(not shadetree_spark.label({data=d},"wire1"):find("Crossed"))
""")
case("accelerator pump","""
local R=shadetree_metering900.rebuild065
local function foot(t) return math.min(.9,.1+t/.22*.8) end
local function stab() run(2,1500,.1);cuts,longest=0,0;run(.6,1500,foot);return cuts,longest end
d=car();assert(stab()==0,"healthy pump stumbles")
R.seed(d,118,70);sync()
assert(T.report(d).pump<.2)
local n,length=stab();assert(n==1 and length>.15,n.." "..length)
-- Rolling gently into the throttle never shows it.
run(2,1500,.1);cuts=0;run(3,1500,function(t)return .1+.2*t end);assert(cuts==0)
R.seed(d,118,0);sync();assert(stab()==0)
""")
case("intake gasket","""
d=car();sound={};run(3,720);local good=vac()
assert(not sound.s5beat806hiss0 and A.fault(d)==0)
B.cool550.seed(d,"intake1",70);sync()
assert(A.fault(d)>0,"no hunting idle")
sound={};run(3,720);assert(sound.s5beat806hiss0)
assert(vac()<good-2 and read("scope","rail2"):find("gasket face") and not read("scope","rail6"):find("gasket face"))
B.cool550.seed(d,"intake1",0);sync();sound={};run(3,720)
assert(A.fault(d)==0 and vac()==good and not sound.s5beat806hiss0)
""")
case("fuel filter","""
d=car()
local function hours(h,liters) d.business.fuel210={liters=liters,grade=1,capacity=80};for i=1,h*60 do B.age096(d,2600,.3,60) end;return d.systems.clog end
d.business=d.business or {}
local normal=hours(2,50);assert(normal>25 and normal<70,normal)
d.systems.clog=0;local low=hours(1,5);assert(low>normal,"sediment "..low)
d.systems.clog=80;d.business.fuel210=nil;sync();sound={}
run(12,5400,1);assert(sound.starve)
local psi=select(3,B.readings(d));assert(psi<3,psi)
assert(not B.label(d,"fuelFilter"):find("clear"))
d.systems.clog=0;sync();run(4,1500);sound={};run(12,5400,1)
assert(select(3,B.readings(d))>5 and not sound.starve,select(3,B.readings(d)).." "..tostring(sound.starve).." "..d.systems.clog)
""")
case("idle mixture and retard on the vacuum gauge","""
d=car();d.tune=d.tune or T.new();local best=vac()
for _,mix in ipairs({1,2}) do d.tune.mix=mix;assert(vac()<best-.5,mix) end
d.tune.mix=1.5;assert(vac()==best)
d.spark.timing=0;assert(vac()<best-2);d.spark.timing=10;assert(vac()==best)
""")
case("flooding","""
d=car();d.systems.paid.regulator=true;d.systems.fitted.regulator=2;d.systems.pressure=5.5;sync();run(3,720);local best=vac()
d.systems.pressure=9;sync();sound,said={},{};run(8,720)
assert(sound.burble and not sound.starve)
assert(H.symptoms(d).black>.3,H.symptoms(d).black);assert(#said==1 and plain(said[1]):find("gas"),#said)
assert(vac()<best-1 and B.packet(d):find(",9,"))
d.systems.pressure=5.5;sync();sound,said={},{};run(8,720)
assert(not sound.burble and #said==0 and vac()==best and H.symptoms(d).black<.1)
""")
case("bowl gasket and carb age","""
local R=shadetree_metering900.rebuild065
d=car();R.seed(d,120,60);sync();sound,said={},{};run(6,720)
assert(sound["155drip"] and #said==1 and R.symptoms(d).seep)
R.seed(d,120,0);sync();sound,said={},{};run(6,720);assert(not sound["155drip"] and #said==0)
R.age(d,20000);assert(not R.symptom(d),"too soon");R.age(d,60000);assert(R.symptom(d))
""")
case("not charging","""
d=car();d.systems.charge=70;sync();run(3,1500)
assert(needle.rotation.y==90 and electrics.values.amps>.2)
d.systems.links.chargeCable=false;sync();run(3,1500)
assert(electrics.values.amps<-.05 and select(2,B.readings(d))<12.6)
assert(B.generator091(d,1500)>14,"stud reads charge, posts do not")
d.systems.charge=20;sync();local weak=run(.5,150,0,true);assert(weak.weak>.25 and plain(note):find("slowly"))
d.systems.links.chargeCable=true;d.systems.charge=90;sync();run(3,1500);assert(electrics.values.amps>0)
""")
case("messages","""
d=car()
for _,why in ipairs({"No battery power","Starter cable disconnected","Starter cannot engage   /   Flywheel or flexplate missing","Flywheel   /   4 of 6 secured","Bottom end seized","Loose head bolt 3"}) do plain(N.refused096(d,why)) end
d.systems.links.ground=false;assert(N.refused096(d,"No battery power"):find("No lights"));d.systems.links.ground=true
d.systems.links.starterCable=false;assert(N.refused096(d,"Starter cable disconnected"):find("lights come on"))
local f={cranking=true,weak=0,uneven=0,psi=9}
for _,x in ipairs({{weak=1},{weak=.5},{dry=true},{noFuel=true},{noFuel=true,efi=true},{priming=true},{uneven=.4},{blocked=true},{psi=1}}) do
 local q={};for k,v in pairs(f) do q[k]=v end;for k,v in pairs(x) do q[k]=v end;plain(N.note({fire=q,d=d}))
end
""")
w=(G/'workshop.lua').read_text(encoding='utf-8-sig')
assert 'note(reason)' not in w and 'S.reason or t.crankNote' not in w and 'S.blocked,S.reason=blocked,reason' in w
print("PASS bench keeps the exact reason, the screen does not")
