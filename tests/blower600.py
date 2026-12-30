"""Roots kit installation, body clearance, native callback, stand parity and belt damage."""
from pathlib import Path
import json, wave
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute('package.path="mod/lua/common/?.lua;"..package.path')
lua.execute(Path('tests/surgery11.py').read_text().split('"""')[3])
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance','diagnosis','finish','installed','stand'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
lua.globals().C=lua.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text())
j=json.loads(Path("mod/vehicles/barstow/stg400_installed.jbeam").read_text())["stg400_installed"]
lua.globals().mesh=lua.table_from({k[0][4:]:True for k in j["flexbodies"][1:] if k[0].startswith('sg4_r6')})
for k in ('blowFuelRail','blowFuelRear','blowFuel177','blowThrottle','blowThrottle177','blowVac','blowVac177','blowPorts','blowPorts177'):
    assert ['sg4_'+k,['barstow_engine']] in j['flexbodies'] and Path('mod/vehicles/barstow/sg4_'+k+'.dae').exists(),k
    assert 'Ports' in k or Path('mod/art/shapes/shadetree_grant/stg_'+k+'.dae').exists(),k
for k in ['whine','slip','snap']:
    with wave.open('mod/art/shapes/shadetree_grant/stg_r6'+k+'.wav') as w: assert w.getnframes()>26000
lua.execute("""
local A,H,D,P,B=shadetree_assembly,shadetree_health,shadetree_dyno,shadetree_performance,shadetree_systems
local I=shadetree_installed
local hood=1
shadetree_coach600={hood=function(d)return hood end}
local d=A.new()
d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
d.wing=0;d.bolts={0,0,0,0}
d.tune=shadetree_tune.new()
local h=H.new(d)
assert(A.valid(d))
assert(#P.rows(d)==34)
assert(not P.buy(d,31))
assert(P.buy(d,28))
local b=d.performance.roots
local function use(k,n)
 local ok,msg=P.use(d,"r6"..k,n or 0)
 assert(ok,msg or k)
 assert(A.valid(d),"invalid after "..k)
end
use("base")
assert(not P.use(d,"r6size",0))
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
use("size")
assert(not P.use(d,"r6belt",0))
assert(not A.lift(d,"dual"))
d.loc.quad=-1
assert(not A.fit(d,"quad"))
d.loc.quad=9
for _,k in ipairs({"crank","idler","upper","belt","adapter"}) do use(k) end
local ok,why=shadetree_top.act(d,"balancer",0)
assert(not ok and why:match("blower") and d.top.balancer)
use("idler",1);use("idler",1)
d.loc.quad=-1
assert(A.fit(d,"quad"))
d.loc.ratchet=-1;d.socket=2
for i=1,4 do for j=1,3 do assert(A.turn(d,i,1)) end end
d.loc.ratchet=2
assert(A.connect(d,"vacuum") and A.connect(d,"throttle"))
assert(not A.fit(d,"base"))
assert(not D.pull(d))
use("second");use("rail");use("scoop")
assert(not P.use(d,"r6belt",0))
assert(not P.use(d,"r6size",0))
assert(not A.lift(d,"quad"))
local F=shadetree_fleet
assert(F.buy(d,1));assert(F.swap(d,1))
assert(not P.raised(d) and not I.selection(d).r6Rear)
assert(F.swap(d,1))
assert(P.raised(d) and I.selection(d).r6Rear and d.performance.roots==b and A.valid(d))
-- 1.9.2: lines of their own, far ends on the pump line, firewall and distributor.
do
 local function lines(want)
  local m=I.selection(d)
  for _,k in ipairs({"blowFuelRail","blowFuelRear","blowFuel177","blowThrottle","blowThrottle177","blowVac","blowVac177","blowPorts","blowPorts177"}) do
   assert(((m[k] and true) or false)==(want[k] or false),k)
  end
  assert(not m.line807)
 end
 local fuel=d.links.fuel
 d.links.fuel=true
 lines({blowFuelRail=true,blowThrottle=true,blowVac=true,blowPorts=true})
 b.rail=false;lines({blowFuelRear=true,blowThrottle=true,blowVac=true,blowPorts=true});b.rail=true
 local size=b.size
 b.size=3;lines({blowFuel177=true,blowThrottle177=true,blowVac177=true,blowPorts177=true});b.size=size
 d.links.throttle=false;lines({blowFuelRail=true,blowVac=true,blowPorts=true});d.links.throttle=true
 d.loc.quad=9;assert(not I.lines192(d));d.loc.quad=0
 d.links.fuel=fuel
 local far=I.lines192(d)
 assert(far.fuel.far.z==.030 and far.vacuum.far.y==-.315 and far.throttle.far.y==-.409)
end
local stand=S or {}
stand.data=d;stand.centre=vec3(0,0,0);stand.transfer={stage="stand"}
local car={getVelocity=function()return vec3(0,0,0) end}
local ok,msg=shadetree_stand.toggle(stand,car)
assert(not ok and msg:match("hood"),msg)
hood=3
local plot,why=D.pull(d)
assert(plot,why)
assert(plot.peakHP>260 and plot.points[15].boost>4 and plot.points[15].iat>110)
local report=P.rootEstimate(d,4500)
assert(report.knock<.06 and report.shaftHP>3)
local lower=report.psi
print("PASS complete stand 6-71",lower,report.iat,plot.peakHP)
assert(#shadetree_engineering.rows(d)==18)
local function checkMesh()
 local m=I.selection(d)
 assert(not m.dual and not m.quad and m.r6Rear and m.r6Front and m.r6Scoop)
 for k,on in pairs(m) do if on and k:match("^r6") then assert(mesh[k],k) end end
end
checkMesh()
local seen={}
local p=vec3(0,0,0)
local S={mount=p,data=d,objects={},bench=p,pos={quad=p,bolt4=p}}
I.work(S,function(k) S.objects[k]=true end,function(k,pos)seen[k]=pos end,quatFromEuler(0,0,0))
assert(seen.r6Front and seen.r6Case1 and seen.r6Belt11 and seen.r6Scoop)
assert(math.abs(S.pos.quad.z-.185)<.0001 and math.abs(S.pos.bolt4.y+.116)<.0001)
assert(shadetree_stand.toggle(stand,car))
for k in pairs(d.service.links) do d.service.links[k]=true end
d.service.mounts={3,3};assert(A.connect(d,"fuel"))
assert(A.valid(d) and A.fault(d)==0)
d.systems=B.new();assert(B.buy(d,7));assert(B.act(d,"feed",0));assert(B.act(d,"electricPump",0));assert(B.act(d,"feed",0))
local function original() end
local e={idleAV=70,idleAVOverwrite=0,outputAV1=450,ignitionCutTime=0,starterTorque=270,inertia=.2,
 supercharger={isExisting=false,updateFixedStep=original},thermals={}}
function e:cutIgnition(x) self.ignitionCutTime=x end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=1,ignitionLevel=2}}
obj={getID=function()return 45 end,queueGameEngineLua=function(_,msg)assert(loadstring(msg))()end}
local cues={}
Engine={Audio={playOnce=function(_,path) cues[path:match("r6(%a+).wav") or "other"]=true end}}
shadetree_workshop={vitals=function(...)
 local a={...}
 assert(#a==12)
 H.receive(d,a[10]);B.receive(d,a[11]);P.receive(d,a[12])
end}
local function parse(s) return assert(loadstring("return "..s))() end
local function sync()
 C.set(0,false,1,0,d.serial,5,100,0,0,parse(H.pack(d)),parse(B.packet(d)),parse(P.packet(d)))
end
local function run(n,rpm,throttle)
 e.outputAV1=rpm/9.549296586
 electrics.values.throttle_input=throttle
 for i=1,math.ceil(n*60) do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-1/60)
  C.updateGFX(1/60)
  e.forcedInductionCoef=1
  e.supercharger.updateFixedStep(.001)
 end
 return P.status(d)
end
sync()
local a=run(.25,4500,1)
assert(e.supercharger.updateFixedStep~=original)
local n=0
scenetree={findObjectById=function(id)
 assert(id==45)
 return {queueLuaCommand=function(_,s) if s:find('stg6',1,true) then n=n+1 end;assert(loadstring(s))() end}
end}
local r={rpm=4500,kit=a,psi=60,coolantTemp=195,oilTemp=240,volts=14,fuelPsi=5.5,rolling={clutchTemp=100}}
P.needles(45,d,r);assert(n==0)
d.vehicle600={panels={cluster=1}}
P.needles(45,d,r);assert(n==1)
local v=electrics.values
assert(v.stg6oil==.6 and v.stg6water==.65 and v.stg6temp==.8 and v.stg6volt==.7 and v.stg6trans==.7067)
assert(math.abs(v.stg6boost-a.boost/20)<.001 and v.stg6fuel==.3667 and math.abs(v.stg6afr-.875*14.7/20)<.001)
P.needles(45,d,{rpm=0,kit={boost=-9},psi=300});assert(v.stg6afr==0 and v.stg6boost==0 and v.stg6oil==1)
d.vehicle600=nil
assert(math.abs(e.forcedInductionCoef-report.ratio)<.01 and a.boost>4 and a.driveRPM>3000 and cues.whine)
assert(run(.5,820,0).boost==0)
C.onReset();assert(run(1,3800,1).boost>3)
use("idler",-1);use("idler",-1)
sync()
local loose=run(3,4200,1)
assert(loose.boost<lower and loose.slip>.2 and cues.slip)
use("belt")
assert(P.buy(d,31) and P.buy(d,33))
use("crank");use("crank");use("upper");use("upper")
use("belt");use("idler",1);use("idler",1)
checkMesh()
local fast=P.rootEstimate(d,4500)
assert(fast.psi>lower+4 and fast.iat>report.iat)
local fastCFM=fast.psi
local function config(n)
 local a=P.rootPacket(d)
 a[14]=n
 return require("stgRoots600").solve(a,4500,1,5.5,.875,0,0)
end
assert(config(2).psi>config(1).psi)
local packet=P.rootPacket(d)
packet[14]=2
local solver=require("stgRoots600")
local healthy=solver.solve(packet,4500,1,5.5,.875,0,0)
local tired=solver.solve(packet,4500,1,5.5,.875,95,0)
local starved=solver.solve(packet,4500,1,2,.875,0,0)
local hot=solver.solve(packet,4500,1,5.5,.875,0,30)
assert(tired.slip>healthy.slip and tired.psi<healthy.psi and hot.ratio<healthy.ratio)
assert(starved.lambda>healthy.lambda and starved.ratio<healthy.ratio)
b.owned.s1=1;assert(not P.valid(d))
b.owned.s1=true;assert(P.valid(d))
-- Too much timing under boost, now that the pump cannot be the cause.
d.spark.timing=d.spark.timing+8
sync();local bad=run(5,4700,1)
assert(bad.knock>.6 and h.damage[79]>0 and h.damage[75]>0 and h.damage[15]>0)
local damaged=h.damage[15]
use("idler",1);use("idler",1)
b.wear=99.92
sync()
local broken=run(2,4900,1)
assert(b.wear==100 and broken.boost==0 and cues.snap and e.forcedInductionCoef<1)
C.onReset();assert(run(.5,4500,1).boost==0)
assert(P.buy(d,34))
for i=1,4 do use("idler",-1) end
use("belt");use("belt");use("idler",1);use("idler",1)
assert(b.wear==0 and h.damage[15]>=damaged)
sync()
assert(run(.5,4000,1).boost>6)
assert(not P.receive(d,"2,5,1,4,3,2,4,5,1,300,1000,2000,4,8,4,0"))
C.onExtensionUnloaded()
assert(e.supercharger.updateFixedStep==original)
local voices,volume,pitch=0
sounds={createSoundObj=function(event,kind,name,node)
 assert(event:match("Supercharger_01") and kind=="AudioDefaultLoop3D" and node==42)
 voices=voices+1
 return {obj=1,setVolumePitch=function(_,a,b) volume,pitch=a,b end}
end}
local nextEngine={}
for k,v in pairs(e) do nextEngine[k]=v end
e=nextEngine
e.engineNodeID=42
sync();run(.5,3800,1);sync();run(.5,4000,1)
assert(voices==1 and volume>0 and pitch>0)
C.onExtensionUnloaded();assert(volume==0)
e.supercharger.isExisting=true;sync()
assert(e.supercharger.updateFixedStep==original)
C.onExtensionUnloaded()
print("PASS hood interlock, native and stand groups, vehicle/bench agreement, slip, damage, belt replacement and callback restore")
""")
