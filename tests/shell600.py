"""Slot 7 stock assembly using workshop targets and no laptop purchases."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()

def plain(t):
    if not hasattr(t, "items"):
        return t
    vals = dict(t.items())
    if vals and set(vals)==set(range(1,len(vals)+1)):
        return [plain(vals[i]) for i in range(1,len(vals)+1)]
    assert all(isinstance(key,str) for key in vals), tuple(vals)
    return {k: plain(v) for k,v in vals.items()}

def save_load(t):
    return vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)

vm.globals().jsonRoundTrip=save_load
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','tools1000','ownership600','scenarios','stand','maintenance','finish','installed','clock600','service600'):
    vm.globals()['shadetree_'+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf-8-sig'))
vm.globals().road=vm.execute(Path('mod/lua/ge/extensions/shadetree/chassis.lua').read_text())
vm.execute("""
local M,U,A,C=shadetree_running600,shadetree_undercar,shadetree_assembly,shadetree_coach600
local d=assert(shadetree_scenarios.build(7))
local S={id=1,data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={}}
local function spawn(k,m)assert(not S.objects[k]);S.objects[k]=true end
local function move(k,p,r)assert(S.objects[k] and p.x and r) end
local count=0
local function hit(k,delta)
 U.position(S,spawn,move,S.rot)
 local e,f=look(assert(S.underTargets[k],"Missing "..k))
 assert(U.target(S,e,f)==k,"Blocked "..k)
 local ok,msg=U.act(S,e,f,delta or 0)
 assert(ok,k.." "..tostring(msg))
 assert(A.valid(d),"invalid after "..k)
 count=count+1
end
assert(U.toggle(S));hit("post")
for _,p in ipairs(M.parts) do
 if p.slot=="hub1" then for j=1,4 do hit("run_press") end end
 hit("run_"..p.slot)
 if p.g.bolts then
  local tools=shadetree_tools1000
  local spec=assert(tools.spec("under",p.slot))
  if tools.critical105("under",p.slot) then
   assert(tools.select(d,"torque",spec.size,spec.torque))
  else
   assert(tools.select(d,"combo",spec.size))
  end
  for j=1,p.g.bolts do hit("run_"..p.slot.."_"..j,1) end
 end
end
hit("transJack")
assert(shadetree_tools1000.select(d,"combo","9/16"))
for _,k in ipairs({"flywheel","clutch","pressure","bearing","bell","gearbox","ratio","diff","shaft"}) do
 hit("rack_"..k);hit(k)
 if k=="flywheel" or k=="pressure" then
  for j=1,6 do hit((k=="flywheel" and "crank" or "clamp").."Bolt"..j,1) end
 elseif k=="shaft" then
  assert(shadetree_tools1000.select(d,"combo","1/2"))
  for j=1,4 do hit("strapBolt"..j,1) end
 end
 if k=="bell" then hit("housingBolt1",1);hit("housingBolt2",1) end
 if k=="gearbox" then hit("caseBolt1",1);hit("caseBolt2",1);hit("cross");hit("crossBolt1",1);hit("crossBolt2",1) end
end
hit("transJack")
hit("run_fill")
for i=1,4 do
 hit("run_bleed"..i)
 hit(i<=2 and "rack_front" or "rack_rear")
 hit("wheel"..i)
 for j=1,5 do hit("lug"..i.."_"..j) end
end
assert(not U.fault(d) and not M.fault(d))
hit("post");assert(U.toggle(S))
core_vehicle_manager={getVehicleData=function()return {config={partsTree={}}} end}

assert(C.toggle(S))
for _,field in ipairs(C.fields) do
 if field.stock==1 then
  local function bodyHit(key,delta)
   C.position(S,{},spawn,move)
   local e,f=look(assert(S.coachTargets[key],key))
   local ok,msg=C.act(S,e,f,delta or 0)
   assert(ok,msg)
  end
  if field.parts[1].model then bodyHit("rack6_"..field.k) end
  bodyHit(field.k)
  for i=1,4 do
   local id="pin120_"..field.k..i
   local spec=C.spec120(id)
   if spec then
    assert(shadetree_tools1000.select(d,"combo",spec.size))
    for j=1,6 do bodyHit(id,1) end
   end
  end
  assert(d.vehicle600.panels[field.k]==1,field.k)
  assert(A.valid(d))
  count=count+1
 end
end
assert(not C.fault(d))
assert(C.toggle(S))
local B,T,V,G,L=shadetree_bottom,shadetree_top,shadetree_stand,shadetree_maintenance,shadetree_scenarios
FS={fileExists=function()return false end}
assert(L.select(7))
local name=L.paths()
assert(name=="settings/shadetree_400_slot_7.json")
local function reload()
 assert(A.valid(d) and L.matches(d,name))
 local read=jsonRoundTrip(d)
 assert(read~=d and A.valid(read) and L.matches(read,name))
 d=read;S.data=d
end
reload()
local function doAction(fn,k,delta)
 local ok,why=fn(d,k,delta or 0)
 assert(ok,tostring(k).." / "..tostring(why))
 count=count+1
 assert(A.valid(d),"invalid after "..tostring(k))
end
local function many(fn,k,n,torque)
 for i=1,n do for j=1,torque and 3 or 1 do doAction(fn,k..i,torque and 1 or 0) end end
end
local function parts(fn,names)for k in names:gmatch("%S+") do doAction(fn,k) end end
local function flip()assert(V.rotate(S,4))end
assert(V.resume(S))
flip()
doAction(B.act,"crank")
many(B.act,"main",5);many(B.act,"mainBolt",10,true)
flip()
many(B.act,"piston",8)
flip()
many(B.act,"rodCap",8);many(B.act,"rodBolt",16,true)
doAction(B.machine,5)
parts(B.act,"rearSeal flywheel frontSeal filter pump pickup panSeal pan")
many(B.act,"panBolt",8,true)
flip()
reload()
d.top.selected=1
parts(T.act,"cam crankgear camgear chain seal cover balancer pump belt")
d.top.selected=6
for bank=1,2 do
 doAction(T.act,"gasket"..bank);doAction(T.act,"head"..bank)
 for j=1,8 do
  local index=assert(T.nextBolt(d.top,bank))
  for t=1,3 do doAction(T.act,"bolt"..index,1) end
 end
 assert(d.top.head[bank]==1)
 doAction(T.act,"exhaust"..bank)
end
for i=1,16 do
 doAction(A.serviceAction,"lifter"..i);doAction(A.serviceAction,"rod"..i)
 doAction(A.serviceAction,"rocker"..i)
 for j=1,3 do doAction(A.serviceAction,"rocker"..i,1) end
end
many(A.serviceAction,"cover",2)
many(A.serviceAction,"bolt",8,true)
parts(A.serviceAction,"auxstarter auxpump auxalt auxpulley auxfan")
parts(A.sparkAction,"coil dist rotor cap")
many(A.sparkAction,"plug",8);many(A.sparkAction,"plug",8,true);many(A.sparkAction,"wire",8)
reload()
local function take(k)
 assert(d.loc[k]>0)
 d.loc[k]=-1;count=count+1
end
local function fit(k)
 take(k);assert(A.fit(d,k));count=count+1;assert(A.valid(d))
end
local function tighten(fn,socket,n)
 take("ratchet")
 d.socket=socket
 for i=1,n do for j=1,3 do doAction(fn,i,1) end end
 d.loc.ratchet=2
end
fit("newL");fit("newR");fit("iron")
tighten(A.turnRail,3,8)
fit("carb");tighten(A.turn,2,4)
parts(A.connect,"vacuum throttle")
fit("base");fit("filter");fit("lid");fit("nut")
for j=1,3 do doAction(A.turn,0,1) end
local function pour(k)
 assert(G.toggle(S))
 assert(G.use(S,k.."Jug",0))
 assert(G.use(S,k.."Fill",0))
 for j=1,40 do G.advance(S,.1) end
 assert(S.maintenance.held==k and not S.maintenance.pouring)
 assert(G.use(S,k.."Jug",0))
 count=count+2
 assert(G.toggle(S))
end
pour("oil");pour("coolant")
local plot,msg=shadetree_dyno.pull(d)
assert(plot,msg)
assert(plot.peakHP>100)
reload()
local car={getVelocity=function()return vec3(0,0,0) end}
assert(V.toggle(S,car))
many(A.serviceAction,"mount",2,true)
parts(A.serviceAction,"coolant harness gearbox")
doAction(A.connect,"pump")
doAction(A.serviceAction,"fuel")
assert(A.fault(d)==-1)
assert(G.toggle(S))
for k in ("radiator thermostat battery fuelFilter regulator upperHose lowerHose positive ground starterCable chargeCable feed"):gmatch("%S+") do
 assert(G.use(S,k,0));count=count+1
end
assert(G.toggle(S))
local function ready()
 local code,link,why=A.fault(d)
 assert(code==0 and not link,why)
 assert(not U.fault(d) and not M.fault(d) and not C.fault(d))
 assert(not shadetree_systems.fault(d))
 assert(A.valid(d) and #d.business.journal==0 and not d.business.economy)
 assert(d.service.stage=="vehicle" and d.bottom.oil==5 and d.bottom.coolant==100 and d.bottom.balanced)
 local mesh=shadetree_installed.selection(d)
 assert(mesh.sump and mesh.dist and mesh.feed and mesh.carb and mesh.iron)
end
ready();reload();ready()
local nodes={}
for _,k in ipairs({"barstow_differential_R","barstow_transmission","wheel_F_5","wheel_R_5"}) do nodes[k]={id=k,children={}} end
for _,f in ipairs(C.fields) do nodes[f.id]={id=f.id,children={}} end
local cfg={partsTree={children=nodes}}
assert(road.configure(cfg,d.business.car500,d))
assert(nodes.barstow_transmission.chosenPartName=="barstow_transmission_4M")
assert(nodes.barstow_differential_R.chosenPartName=="barstow_differential_R")
assert(nodes.wheel_F_5.chosenPartName and nodes.wheel_R_5.chosenPartName)
assert(C.configure(cfg,d))
assert(nodes.barstow_hood.chosenPartName=="barstow_hood" and nodes.barstow_steer.chosenPartName=="barstow_steer")
assert(not road.configure(cfg,d.business.car500,d))
serialize=function(t)return t end
local packet=road.packet(d)
assert(packet.gearbox==1 and packet.shaft==1 and packet.running)
for i=1,4 do assert(packet.wheels[i]==1 and packet.psi[i]==32) end
-- Reuse the finished build as a cash customer's MotorMart project.
local O=shadetree_ownership600
local shop=A.new()
local wallet=shadetree_business.ensure(shop)
wallet.cash,wallet.economy=60000,true
assert(O.buy(shop,10,1))
local parked=wallet.motor600.cars[1]
local function quote()
 local row=assert(O.rows(shop,2)[3])
 return tonumber(row.spec:match("%$(%d+)"))
end
local before=assert(quote())
local copy=jsonRoundTrip(d)
for _,k in ipairs({"bins","business","parcel","garage","eta","rack","nextSerial","tool","ship","scrap","vehicle600"}) do copy[k]=nil end
copy.serial=parked.engine.serial
parked.engine=copy
assert(O.valid(shop) and quote()==before)
parked.vehicle600=d.vehicle600
assert(quote()==before)
parked.car500=d.business.car500
local full=assert(quote())
assert(full>3*before and not O.list(shop)[1].bare)
local function missing(tbl,key,value)
 local orig=tbl[key]
 tbl[key]=value
 assert(quote()<full/3 and O.list(shop)[1].bare,tostring(key))
 tbl[key]=orig
 assert(quote()==full)
end
missing(parked.vehicle600.panels,"doorpanel_R",0)
missing(parked.vehicle600.running.air,3,true)
missing(parked.car500,"shaft",0)
missing(copy.systems.links,"chargeCable",false)
missing(copy.systems.links,"upperHose",false)
missing(copy.service.mounts,1,1)
missing(copy.bottom,"oil",0)
missing(copy,"wing",2)
local initial=wallet.cash
assert(O.buy(shop,3,2) and wallet.cash==initial)
assert(O.buy(shop,3,2) and wallet.cash==initial+full)
print("PASS MotorMart shell",before,"restored",full,"and eight incomplete-build checks")
print("PASS File 07 bare shell to driving readiness", count, "actions, five JSON round trips, stock hp",plot.peakHP)
""")
