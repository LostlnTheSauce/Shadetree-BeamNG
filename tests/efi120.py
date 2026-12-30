"""0.12.0. Physical 4V conversion, game/vehicle VM packet, wizard, maps and learning.
No inspection or service button. Uses an in-memory garage and synthetic camera positions."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime

vm=LuaRuntime()
def plain(x):
    if not hasattr(x,"items"):
        return x
    t={k:plain(v) for k,v in x.items()}
    if t and set(t)==set(range(1,len(t)+1)):
        return [t[i+1] for i in range(len(t))]
    return t
vm.globals().reload_save=lambda d:vm.table_from(json.loads(json.dumps(plain(d),allow_nan=False)),recursive=True)
vm.execute(Path("tests/restore1100.py").read_text(encoding="utf8").split('"""')[3])
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for name in ("top bottom fleet shop assembly tune dyno engineering performance catalog900 metering900 systems accessories "
             "maintenance business tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 "
             "carry1000 bundle1000 direct1000 bay1000 service finish installed parts120 efi120").split():
    vm.globals()["shadetree_"+name]=vm.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text(encoding="utf-8-sig"))
vm.globals().stgCarb=vm.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text(encoding="utf-8-sig"))
vm.execute("""
A,E,P,B,T,D,C,Y=shadetree_assembly,shadetree_efi120,shadetree_parts120,shadetree_bay1000,shadetree_tune,shadetree_dyno,shadetree_catalog900,shadetree_systems
d=assert(A.new())
d.loc.iron,d.loc.dual,d.loc.carb,d.loc.quad=8,0,9,0
d.tune=T.new()
assert(A.valid(d))
local before=assert(D.pull(d))
baseline=before.peakHP
assert(not E.installed(d) and E.packet(d)=="nil" and not E.fault(d))
local wallet=shadetree_business.ensure(d)
wallet.economy=true
local cash=wallet.cash
for i,r in ipairs(E.rows(d)) do
 if r.alternative then break end
 cash=cash-r.price
 assert(E.buy(d,i))
 assert(not E.buy(d,i))
 assert(wallet.cash==cash)
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
assert(C.spec(d).carbId==1 and D.pull(d).peakHP==baseline)
d=reload_save(d)
assert(A.valid(d))
S={data=d,objects={},rot=Q,centre=vec3(0,0,0),mount=vec3(0,0,1),bench=vec3(2,1,.85),pos={},rear1000=true}
function lift(k,slot)
 assert(A.lift(d,k))
 d.loc[k]=slot
end
for _=1,3 do assert(A.turn(d,0,-1)) end
lift("nut",1);lift("lid",3);lift("filter",4);lift("base",5)
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k)) end
for i=1,4 do for _=1,3 do assert(A.turn(d,i,-1,"1/2")) end end
lift("quad",6)
S.pos.quad=S.bench
for id,v in pairs(d.bay1000.items) do if v.model=="efiBody120" then S.grip10=id end end
assert(S.grip10)
look(S.mount)
assert(B.act(S,"use",0))
assert(E.installed(d) and C.spec(d).secondary=="electronic")
assert(not shadetree_metering900.open(d))
assert(not T.change(d,2,1))
for i=1,4 do for _=1,3 do assert(A.turn(d,i,1,"1/2")) end end
assert(not E.adjust(d,"setup"))
function bay(id,delta) for _=1,3 do assert(P.turn(d,"fixbay"..id,delta)) end end
assert(not Y.act(d,"feed",0));bay("feed1",-1)
assert(Y.act(d,"feed",0))
function unbolt(id,delta)
 for i=1,2 do for _=1,3 do assert(P.turn(d,"fix"..id..i,delta)) end end
end
unbolt("auxpump",-1)
assert(P.act(S,"service","auxpump",0))
S.grip10=nil
for _,k in ipairs({"fuelFilter","regulator"}) do
 if k=="fuelFilter" then d.systems.links.feed=false;for i=1,3 do assert(shadetree_systems.act(d,k,-1)) end end
 if k=="regulator" then assert(not P.act(S,"maintenance",k,0));bay("reg1",-1);bay("reg2",-1) end
 assert(P.act(S,"maintenance",k,0))
 S.grip10=nil
end
for i,row in ipairs(E.parts120(d)) do
 if row.key~=row.id then break end
 S.serviceTargets={}
 S.service=true
 S.grip10="unit_"..row.key
 E.position120(S,Q,function() end,function(...)return S.mount+vec3(...) end,vec3(0,0,-50))
 S.service=false
 look(S.serviceTargets[row.id])
 assert(B.act(S,"use",0))
 assert(E.replaces(d,row.id))
 if row.bolts then assert(P.fault(d));unbolt(row.id,1) end
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
assert(not P.fault(d))
-- Inspection off. Confirm that the fitted parts win an actual ray pick
-- against neighboring service targets and the vacated mechanical seats.
local direct=shadetree_direct1000
S.standStage="vehicle";S.pos.quad=S.mount
gameplay_walk={isWalking=function()return true end}
assert(direct.prepare(S))
local function spawn(k,m) S.objects[k]=m end
local function move() end
shadetree_service.position(S,spawn,move,Q)
shadetree_maintenance.position(S,spawn,move,Q)
direct.finish(S)
local rays=0
for id,p in pairs(S.serviceTargets) do
 if id:match("^efi") or id:match("^fixefi") then
  look(p)
  local h=direct.pick(S,eye,f)
  assert(h and h.id==id,id.." covered by "..tostring(h and h.id))
  rays=rays+1
 end
end
assert(rays==10, rays)
print("Direct service ray selection passed for all six EFI parts and four mounting bolts")
assert(Y.act(d,"feed",0))
-- Hand tight everywhere: runs rich and low on pressure until the wrench has been round.
do local a=E.config(d,1).a
 for _,k in ipairs({"feed1","filter1","oxygen1"}) do assert(P.level(d,"fixbay"..k)==0);bay(k,1) end
 local b=E.config(d,1).a;assert(a[2]<b[2] and a[12]<b[12] and not d.bay1000.stops120) end
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k)) end
assert(E.fault(d)=="Run setup")
assert(E.adjust(d,"setup"))
assert(not E.fault(d))
assert(A.fault(d)==0,select(3,A.fault(d)))
d=reload_save(d);S.data=d
assert(A.valid(d) and B.valid(d) and C.valid(d))
assert(shadetree_installed.selection(d).efiBody120)
assert(not T.baseline(d))
assert(not E.adjust(d,"spark3",1))
local base=assert(D.pull(d))
local practice=reload_save(d)
local P5=shadetree_performance
local boost=P5.newRoots()
practice.performance=P5.new()
practice.performance.roots=boost
boost.owned.s3=true;boost.staged=3;boost.size=3;boost.base=true;boost.adapter=true
boost.crank=1;boost.upper=3;boost.idler=true;boost.belt=true;boost.tension=3
assert(P5.valid(practice) and E.canMount(practice) and not E.fault(practice))
local hp=P5.rootPacket(practice)
assert(hp[18]==800)
local estimate=P5.rootEstimate(practice,4500)
assert(estimate.psi>0 and estimate.lambda>.75 and estimate.lambda<.98)
local ports=shadetree_installed.selection(practice)
assert(ports.r6Efi177 and not ports.efiBody120 and not ports.r6Rear)
local engine={data=practice,objects={},service=true,serviceTargets={}}
E.position120(engine,Q,function() end,vec3,vec3(0,0,-100))
assert(math.abs(engine.serviceTargets.efiHarness.z-.231)<1e-6)
boost.size=1
assert(not E.canMount(practice) and E.fault(practice))
print(string.format("Single 177 EFI at 4500 rpm  %.2f psi  %.3f lambda. Twin adapter rejected.",estimate.psi,estimate.lambda))
print(string.format("4V %.1f hp / EFI %.1f hp",baseline,base.peakHP))
assert(math.abs(base.peakHP/baseline-1)<.05)
assert(E.adjust(d,"timing"))
for _=1,8 do assert(E.adjust(d,"spark3",1)) end
assert(T.report(d).advance==42 and D.pull(d).peakHP<base.peakHP)
assert(E.adjust(d,"timing"))
assert(T.report(d).advance==34)
for _=1,20 do assert(E.adjust(d,"pressure",-1)) end
assert(not E.adjust(d,"pressure",-1))
assert(T.report(d).lambda>1 and D.pull(d).peakHP<base.peakHP)
print("Physical conversion, billing, JSON round trip, setup and calibration passed")
""")
vm.execute("""
local engine={starterTorque=120,outputAV1=3750/9.549296586,ignitionCutTime=0,
 thermals={oilTemperature=87,coolantTemperature=58},cutIgnition=function(self,t)self.ignitionCutTime=t end}
powertrain={getDevice=function()return engine end}
electrics={values={throttle_input=1,ignitionLevel=2}}
local latest
shadetree_workshop={vitals=function(id,serial,rpm,psi,ot,wt,oil,coolant,wear,health,sys,perf,efi)
 assert(efi and id==123 and serial==d.serial)
 Y.receive(d,sys)
 if perf then shadetree_performance.receive(d,perf) end
 E.receive(d,efi)
 latest=efi
end}
obj={getID=function()return 123 end,queueGameEngineLua=function(self,s)assert(loadstring(s))()end}
local function sync()
 local function unpackConfig(s)return assert(loadstring("return "..s))() end
 stgCarb.set(0,false,1,0,d.serial,4.8,100,0,0,nil,unpackConfig(Y.packet(d)),unpackConfig(shadetree_performance.packet(d)),nil,unpackConfig(E.packet(d)))
end
local function drive(seconds)
 for i=1,seconds*60 do
  engine.ignitionCutTime=math.max(0,engine.ignitionCutTime-1/60)
  stgCarb.updateGFX(1/60)
 end
end
sync()
drive(2)
local v=E.view(d)
assert(v.live and not v.live.learning and v.live.zone==3)
assert(v.live.psi==40 and v.live.lambda>1 and v.trims[3]==0)
assert(select(3,Y.readings(d))==40)
engine.thermals.coolantTemperature=85
assert(E.adjust(d,"pressure",1))
assert(not E.receive(d,latest))
sync()
drive(4)
local warm=E.view(d)
assert(warm.live.learning and warm.trims[3]>10 and warm.live.lambda<v.live.lambda)
local trim=warm.trims[3]
stgCarb.onReset()
drive(14)
assert(E.view(d).trims[3]>trim and E.view(d).live.zone==3)
assert(#E.view(d).log==32)
assert(E.view(d).trims[1]==0 and E.view(d).trims[2]==0)
electrics.values.throttle_input=.3
drive(4)
assert(E.view(d).live.zone==2 and E.view(d).trims[2]>0)
electrics.values.throttle_input=0;engine.outputAV1=780/9.549296586
drive(4)
assert(E.view(d).live.zone==1 and E.view(d).trims[1]>0)
local t=E.view(d).trims[1]
assert(E.adjust(d,"learn"))
sync()
drive(4)
assert(E.view(d).trims[1]==t and not E.view(d).live.learning)
local e=reload_save(d)
assert(C.valid(e) and E.view(e).trims[1]==t and #E.view(e).log==0)
e.catalog900.efi.trims[1]=1e30
assert(not C.valid(e))
assert(not E.receive(d,"1,1,1"))
assert(E.adjust(d,"reset") and E.view(d).trims[1]==0)
-- A wet plate sees reduced fuel pressure. A direct 60/5.5 psi ratio would
-- drown the engine. Learning should pause for a shot and resume after.
local sp=shadetree_performance
d.performance=sp.new()
local kit=d.performance
kit.lb=10;kit.rev=2
for _,key in ipairs({"kit","bottle","plate","blue","red","line","feedT","switch","armed","open"}) do kit[key]=true end
assert(sp.valid(d))
engine.nitrousOxideInjection={isExisting=false,updateGFX=function()end}
engine.outputAV1=3900/9.549296586
electrics.values.throttle_input=1
assert(E.adjust(d,"learn"))
for i=1,19 do assert(E.adjust(d,"pressure",1)) end
sync()
stgCarb.spray(true)
drive(1)
local pulse=sp.status(d)
print("spray",pulse.hp,pulse.reason,pulse.lambda)
assert(pulse.hp>40 and pulse.lambda>.8 and pulse.lambda<.95)
assert(not E.view(d).live.learning)
stgCarb.spray(false)
drive(1)
assert(E.view(d).live.learning and sp.status(d).hp==0)
d.performance=nil
print("Wet plate fuel reducer and temporary learn pause passed")
assert(E.adjust(d,"fuel3",1))
assert(E.adjust(d,"ci",-1))
assert(E.adjust(d,"cam",1))
assert(E.adjust(d,"idle",1))
assert(T.report(d).idle==125)
assert(P.act(S,"service","efiScreen",0))
assert(not E.fault(d) and not E.adjust(d,"setup"))
S.grip10=nil
assert(P.act(S,"service","efiHarness",0))
assert(A.fault(d)==-1 and E.packet(d)=="nil")
print("Vehicle pressure, key-on, dynamic zones, cold/warm learning, reset, stale packets, log, detached handset and harness interlock passed")
""")
vm.execute("""
-- Reverse the conversion. Support parts stay loose, both bodies keep identity.
S.grip10=nil
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k)) end
for i=1,4 do for _=1,3 do assert(A.turn(d,i,-1,"1/2")) end end
lift("quad",7)
local carbid
for id,o in pairs(d.bay1000.items) do if o.key=="quad" and o.info.variant==1 then carbid=id end end
assert(carbid)
S.grip10=carbid
look(S.mount)
assert(B.act(S,"use",0))
assert(C.spec(d).carbId==1 and E.rows(d)[1].location=="Back shelves")
for i=1,4 do for _=1,3 do assert(A.turn(d,i,1,"1/2")) end end
bay("feed1",-1)
assert(Y.act(d,"feed",0))
assert(not P.act(S,"service","efiO2",0) and not P.act(S,"service","efiFilter",0))
bay("filter1",-1);bay("oxygen1",-1)
unbolt("efiPump",-1)
unbolt("efiReg",-1)
for _,id in ipairs({"efiPump","efiReg","efiFilter","efiO2"}) do
 assert(P.act(S,"service",id,0))
 S.grip10=nil
end
for _,t in ipairs({{"auxPump","auxpump"},{"m4fuelFilter1","fuelFilter"},{"m4regulator1","regulator"}}) do
 local k,id=unpack(t)
 S.grip10="unit_"..k
 S.serviceTargets={[id]=S.mount}
 S.maintenanceTargets={[id]=S.mount}
 look(S.mount)
 assert(B.act(S,"use",0))
end
unbolt("auxpump",1)
for i=1,3 do assert(Y.act(d,"fuelFilter",1)) end
assert(Y.act(d,"feed",0))
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k)) end
assert(A.fault(d)==0,select(3,A.fault(d)))
assert(E.packet(d)=="nil" and not E.installed(d))
assert(shadetree_metering900.open(d))
assert(math.abs(D.pull(d).peakHP-baseline)<.01)
assert(A.valid(reload_save(d)))
print("Back to mechanical fuel and original 4V. Original output restored.")
""")
