"""Host and vehicle VM parity, wet kit safety gates, endurance and revision handling."""
from pathlib import Path
import wave, json
from xml.etree import ElementTree
folder=Path('mod/art/shapes/shadetree_grant')
for f in ('slip','bang','spray','air','lift','exhaust'):
    with wave.open(str(folder/f'stg_s5{f}.wav')) as w:
        assert w.getframerate()==44100 and w.getnchannels()==1 and w.getsampwidth()==2
for f in ('tray','compression','leak','timing','plug','magnet','filter','plate','red','blue','line','feedT','bottle','switch'):
    assert ElementTree.parse(folder/f'stg_p5{f}.dae').getroot().tag.endswith('COLLADA')
from lupa.lua51 import LuaRuntime
bindings=json.loads(Path('mod/settings/inputmaps/keyboard_shadetree_grant.json').read_text(encoding='utf8'))['bindings']
assert [b['action'] for b in bindings if b['control']=='alt b']==['stg353_spray']
action=json.loads(Path('mod/lua/ge/extensions/core/input/actions/shadetree_grant.json').read_text(encoding='utf8'))['stg353_spray']
lua=LuaRuntime()
lua.globals().press=action['onDown']
lua.globals().release=action['onUp']
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance','diagnosis','sound500'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
for k in ('stgPerformance','stgCarb'):
    lua.globals()[k]=lua.execute(Path('mod/lua/vehicle/extensions',k+'.lua').read_text(encoding='utf-8-sig'))
lua.execute("""
local A,P,B,H,D,C=shadetree_assembly,shadetree_performance,shadetree_systems,shadetree_health,shadetree_diagnosis,stgCarb
local E,T,Y=shadetree_engineering,shadetree_tune,shadetree_dyno
local d=A.new()
local sounds={}
Engine={Audio={playOnce=function(_,name,x)
 assert(x.volume and x.pitch)
 sounds[name:match("stg_s5(%a+).wav") or "other"]=true
end}}
assert(not shadetree_sound500.play("unknown"))
for _,k in ipairs({"slip","bang","lift","air"}) do assert(shadetree_sound500.play(k)) end
assert(P.valid(d) and #D.rows(d)>=27)
local base=T.packet(d)
local stock=Y.spec(d)
d.business={economy=true,cash=694,journal={}}
assert(not D.buy(d,1) and not D.buy(d,2))
d.business.cash=695
assert(D.buy(d,1) and d.business.cash==0 and D.buy(d,1) and #d.business.journal==1)
assert(T.packet(d)==base)
assert(not P.use(d,"plate",0))
local function use(k,n)
 local ok,msg=P.use(d,k,n or 0)
 assert(ok and P.valid(d),msg or k)
end
d.loc.carb=25
use("plate")
d.loc.carb=0
for _,k in ipairs({"bottle","blue","red","line","feedT","switch"}) do use(k) end
assert(not P.use(d,"blue",0) and not P.use(d,"bottle",0))
use("valve")
assert(not P.use(d,"jet",1))
use("arm")
assert(not P.use(d,"valve",0))
d.business=nil
assert(P.buy(d,4) and not P.use(d,"rocker",0))
d.service.covers={false,false}
use("rocker")
assert(E.report(d).floatRPM<5800 and E.report(d).cam.il>410)
assert(P.buy(d,7));use("spring")
assert(E.report(d).floatRPM>5800)
d.service.covers={true,true}
assert(P.buy(d,16) and not P.use(d,"gasket",0))
d.top.gasket={false,false}
use("gasket")
d.top.gasket={true,true}
assert(Y.spec(d).cr>stock.cr and Y.spec(d).clearance<stock.clearance)
assert(P.buy(d,11) and not P.use(d,"rod",0))
for i=1,8 do d.bottom.piston[i]=false end
use("rod");assert(not d.bottom.balanced)
for i=1,8 do d.bottom.piston[i]=true end
d.bottom.balanced=true
assert(P.buy(d,20) and not P.use(d,"runner",0))
d.loc.carb=25;use("runner");d.loc.carb=0
assert(T.packet(d)~=base)
assert(P.buy(d,24))
d.loc.carb=25;use("carb");d.loc.quad=0
assert(T.report(d).capacity==850)
d.loc.carb=0;d.loc.quad=9
local h=H.new(d)
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0,starterTorque=250,inertia=.2,
 nitrousOxideInjection={isExisting=false,updateGFX=function() end},thermals={exhaustEndNodes={{start=4,finish=3}}}}
local oldHook=e.nitrousOxideInjection.updateGFX
local cuts,smoke=0,0
function e:cutIgnition(n) self.ignitionCutTime=n;cuts=cuts+1 end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=0,ignitionLevel=2}}
obj={getID=function()return 50 end,queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end,
 addParticleByNodesRelative=function()smoke=smoke+1 end}
shadetree_workshop={vitals=function(...)
 local args={...};assert(#args==12)
 H.receive(d,args[10]);B.receive(d,args[11]);P.receive(d,args[12])
end}
be={getPlayerVehicle=function() return {queueLuaCommand=function(_,cmd)assert(loadstring(cmd))()end} end}
local function unpacked(x)return assert(loadstring("return "..x))() end
local function sync()
 C.set(0,false,1,0,d.serial,5,100,0,0,unpacked(H.pack(d)),unpacked(B.packet(d)),unpacked(P.packet(d)))
end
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
sync()
assert(e.inertia<.2)
assert(run(.5,3800,1).reason=="Ready")
assert(loadstring(press))()
assert(run(.5,2200,1).reason=="RPM window" and e.nitrousOxideTorque==0)
assert(run(.5,4100,.5).reason=="Throttle")
electrics.values.transbrake=true
assert(run(.5,4100,1).reason=="Launch hold" and e.nitrousOxideTorque==0)
electrics.values.transbrake=false
stgRace120={staged=function()return true end}
assert(run(.5,4100,1).lb==10 and e.nitrousOxideTorque==0)
stgRace120=nil
local v=run(.5,4100,1)
assert(v.hp>=48 and v.hp<=50 and v.lb<10 and e.nitrousOxideTorque>81)
local left=v.lb
assert(loadstring(release))();assert(run(.5,4100,1).hp==0 and e.nitrousOxideTorque==0)
C.spray(true);C.onReset()
assert(run(.5,4100,1).hp==0 and P.status(d).lb<=left)
use("arm");use("valve")
use("jet",1);use("jet",1);use("jet",1);use("retard",-1);use("retard",-1)
use("valve");use("arm")
sync();C.spray(true)
assert(run(.5,3400,1).knock>.85 and h.damage[15]<1)
run(12,3400,1)
assert(h.damage[15]>85 and H.diagnostic(d,7).bore=="Cracked crown" and smoke>0)
C.spray(false);assert(run(.5,7200,1).float>.7 and cuts>0)
use("arm");use("valve");use("line");use("bottle")
assert(D.buy(d,2));use("bottle")
assert(P.status(d).lb==10 and not d.performance.refill)
use("line");use("valve");use("arm")
e.nitrousOxideInjection.isExisting=true;sync()
assert(e.nitrousOxideInjection.updateGFX==oldHook)
C.spray(true)
assert(run(.5,3800,1).reason=="Native kit active")
C.onExtensionUnloaded()
assert(e.inertia==.2 and sounds.spray and sounds.exhaust)
-- Stub only aiming and the parked vehicle readout. Use actual workshop keys.
local rpm,target=0,nil
shadetree_service={aim=function() return target end}
shadetree_workshop.lastVitals=function()return {rpm=rpm}end
local S={centre={},data=d}
assert(D.toggle(S))
local function point(k)
 target=k
 return D.act(S,nil,nil,0)
end
assert(point("compression"))
assert(not point("plug7"))
assert(A.sparkAction(d,"wire7",0))
for _=1,3 do assert(A.sparkAction(d,"plug7",-1)) end
assert(A.sparkAction(d,"plug7",0))
local ok,msg=point("plug7");assert(ok and msg:match("psi"))
assert(point("plug"))
ok,msg=point("plug7");assert(ok and msg:match("Cracked"))
assert(point("leak"))
ok,msg=point("plug7");assert(ok and msg:match("Oil filler"))
assert(point("timing") and not point("pointer"))
rpm=1100
ok,msg=point("pointer");assert(ok and msg:match("BTDC"))
rpm=0
assert(point("magnet") and not point("drain"))
d.bottom.drainOpen=true
assert(point("drain"))
assert(point("filter") and not point("pleats"))
d.bottom.filter=false
h.damage[31]=80
ok,msg=point("pleats");assert(ok and msg:match("Copper"))
assert(h.damage[31]==80 and h.damage[15]>85)
assert(D.toggle(S) and not S.diagnosis)
assert(not P.receive(d,"1,2,bad"))
d.performance.lb=-1;assert(not P.valid(d) and not A.valid(d))
local x=A.new()
local F=shadetree_fleet
assert(P.buy(x,1))
local function store()
 x.service.stage="stand";x.service.mounts={0,0}
 x.links.fuel=false
 for k in pairs(x.service.links) do x.service.links[k]=false end
end
store()
assert(A.valid(x))
assert(F.buy(x,4))
assert(P.receive(x,x.performance.rev..",76543,740,99,875,0,0,8,0"))
assert(P.status(x).hp==99)
assert(F.swap(x,1) and x.performance==nil and x.rack[1].performance.lb==7.6543)
assert(P.status(x).hp==0 and A.valid(x))
x.rack[1].performance.fitted.rocker=42
assert(not A.valid(x))
x.rack[1].performance.fitted.rocker=1
assert(F.swap(x,1) and x.performance.kit and x.performance.lb==7.6543 and A.valid(x))
local f=A.new()
assert(P.buy(f,16))
f.performance.fitted.gasket=2
local deck=f.bottom.deck
f.bottom.deck=f.bottom.rod+f.bottom.stroke/2+f.bottom.pin-.029
assert(P.fault(f) and A.testFault(f))
f.bottom.deck=deck
assert(not P.fault(f) and not A.testFault(f))
print("PASS 500 speed shop, legacy rows, constraints, geometry and float, wet torque, reset, rapid abuse, smoke, native coexistence")
""")
