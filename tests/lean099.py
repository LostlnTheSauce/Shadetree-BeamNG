"""0.99 clogged filter: rattle, then flat, then only repeated pulls burn a piston. The notebook
writes down only what was experienced.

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

for k in ("engineering","performance"):
 L.globals()["source_"+k]=(G/(k+".lua")).read_text(encoding="utf-8-sig")
L.execute("""
shadetree_engineering=assert(loadstring(source_engineering))()
shadetree_performance=assert(loadstring(source_performance))()
local tuned=stgPerformance.tuning()
function sync()
 local t=T.report(d)
 for _,k in ipairs({"idle","idleLambda","pump","lambda","knock"}) do tuned[k]=t[k] end
 d.systems.revision=d.systems.revision+1
 local function raw(x) return assert(loadstring("return "..x))() end
 local perf=raw(shadetree_performance.packet(d))
 assert(perf,"the engine wear code needs this")
 C.set((A.fault(d)),false,1,d.top.offset,d.serial,5,100,0,0,raw(H.pack(d)),raw(B.packet(d)),perf,nil,nil,nil,raw(F.packet(d,8.56)))
end
""")
case("clogged filter on a long pull","""
-- On its own two feet: a clean filter never leans out.
function pull(clog,sec,rpm)
 d.systems.clog=clog;sync();run(6,900,0)
 sound={};local ping,flat
 for i=1,sec*10 do run(.1,rpm or 5200,1)
  if not ping and sound.ping then ping=i*.1 end
  if not flat and sound.s4starve or not flat and sound.starve then flat=i*.1 end
 end
 return ping,flat
end
function crown() local n=0;for i=9,16 do n=math.max(n,d.health.damage[i]) end return n end
d=car();run(2,750)
local p,f=pull(0,9);assert(not p and not f,"clean filter rattled");local clean=crown();assert(clean<2,clean)
-- A four barrel at the redline outruns the stock pump by a hair.
d=car();d.loc.quad=0;run(2,750);p,f=pull(0,12,6200);assert(not p,"clean four barrel rattled");assert(crown()<2,crown())
for _,clog in ipairs({45,60,75}) do
 d=car();run(2,750)
 local p,f=pull(clog,9)
 local first=crown()
 local n=1
 while crown()<85 and n<40 do pull(clog,9);n=n+1 end
 print("clog",clog,"rattle",p,"flat",f,"one pull",string.format("%.1f",first),"pulls to burn",n)
 assert(p and f and p<f,"rattle must come first "..tostring(p).." "..tostring(f))
 assert(first<12 and n>=8 and n<=25,"harshness")
end
""")
case("notebook symptoms","""
d=car();run(2,750);assert(not N.felt099(d),N.felt099(d))
d.systems.clog=60;sync();assert(not N.felt099(d),"told before it happened")
shadetree_throttle=1
local old=shadetree_workshop.vitals
shadetree_workshop.vitals=function(...)
 last={...}
 if last[10] then H.receive(d,last[10]) end
 if last[11] then B.receive(d,last[11],9,last[3]) end
 H.listen(9,d,last[3],last[4],last[5],last[6])
 cues=N.step(9,d,last[3],last[4],last[5],last[6],.125,electrics.values.throttle_input)
end
run(9,5200,1)
local t=N.felt099(d);print(t);assert(t and t:find("Falls flat") and t:find("rattle"),t);plain(t)
assert(H.valid(d.health))
-- Idling proves nothing about full throttle.
run(200,900,0);assert(N.felt099(d):find("Falls flat"))
d.systems.clog=0;sync();run(5,900,0);run(35,3000,1)
assert(not (N.felt099(d) or ""):find("Falls flat"),N.felt099(d))
d.health.felt099={nonsense=1};assert(not H.valid(d.health))
""")
