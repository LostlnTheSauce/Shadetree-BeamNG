"""Off-site input, ray picks, shipping and save boundary. No Beam launch or profile writes."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
folder=Path("mod/lua/ge/extensions/shadetree")
actions=json.loads((folder.parent/"core/input/actions/shadetree800.json").read_text())
assert actions["stg800_use"]["actionMap"]=="STGFoot"
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for name in 'performance undercar running600 coach600 ownership600 service600 clock600 machine700 salvage700 parts120 delivery170 world700 controls800 installed finish firstfire270'.split():
    vm.globals()['shadetree_'+name]=vm.execute((folder/(name+'.lua')).read_text(encoding='utf8'),name=name)
for name in ['workshop','mode800']:
    vm.compile((folder/(name+'.lua')).read_text(encoding='utf8'))
for name in ['machineDesk700','yard700','town290','m4battery2','m4fuelFilter2','m4thermostat2','m4electricPump2','m4regulator2','m4electricFan2']:
    assert Path(f"mod/art/shapes/shadetree_grant/stg_{name}.dae").is_file()
vm.execute("""
local W,Y,A,B,D=shadetree_world700,shadetree_salvage700,shadetree_assembly,shadetree_bay1000,shadetree_delivery170
local d=A.new()
local b=shadetree_business.ensure(d);b.economy=true;b.cash=6000
shadetree_coach600.ensure(d);shadetree_running600.ensure(d);shadetree_undercar.ensure(d)
d.systems=shadetree_systems.new()
B.prepare(d)
assert(shadetree_parts120.reconcile(d,nil,true))
assert(A.valid(d))
local walking=false
local p,f=vec3(0,0,1),vec3(0,1,0)
gameplay_walk={isWalking=function()return walking end}
function getCurrentLevelIdentifier()return "west_coast_usa" end
function castRayStatic()return 2.6 end
local path
core_groundMarkers={setPath=function(v)path=v end}
core_camera={getPosition=function()return p end,getForward=function()return f end}
function ColorF()return {asLinear4F=function()end} end
function ColorI()end
debugDrawer={drawTextAdvanced=function()end,drawSphere=function()end}
local objects,n={},0
function createObject()
 n=n+1
 local o={id=n,setField=function()end,setPosRot=function()end}
 objects[n]=o
 function o:getID()return self.id end
 function o:getName()return self.name end
 function o:registerObject(name)self.name=name end
 function o:delete()objects[self.id]=nil end
 return o
end
scenetree={findObjectById=function(id)return objects[id]end,MissionGroup={addObject=function()end}}
be={getPlayerVehicleID=function()return -1 end}
function jsonReadFile()return {parts={}}end
core_vehicles={spawnNewVehicle=function(model,opt)
 local v=createObject()
 v:registerObject(opt.vehicleName)
 function v:getJBeamFilename()return model end
 function v:getPosition()return vec3(opt.pos)end
 function v:getDirectionVector()return vec3(0,1,0) end
 function v:getVelocity()return vec3(0,0,0) end
 function v:queueLuaCommand()end
 function v:setMeshAlpha()end
 return v
end}
core_vehicle_manager={getVehicleData=function()return {vdata={flexbodies={}}} end}
shadetree_systems.sound=function()end;shadetree_spark.sound=function()end
local function point(v,o) p=v+o;f=(v-p):normalized() end
local function read() W.road(d,3,false);return W.road(d,.025,false) end
local function write()assert(A.valid(d) and Y.valid(d) and D.valid(d));return true end
local function use()local ok,msg=W.useRoad(d,0,write);assert(ok,msg or "missing E");return msg end
for i=0,9 do path=nil;assert(W.gps(i) and path) end
assert(not W.gps(11))
local pin=vec3(100,200,300);W.bind({centre=pin});assert(W.gps(0) and (pin-path):length()<.001)
for _,key in ipairs({"under","liftBase","lifting","carry"}) do
 local item={}
 local shop={centre=pin,data=d,[key]=item}
 W.bind(shop)
 for _,idx in ipairs({2,4,6,8,10}) do path=nil;assert(W.buy(d,idx,1) and path) end
 for i=1,5 do
  path=nil
  local ok,msg=W.buy(d,i+5,2)
  assert(ok and path,tostring(msg))
  assert(not W.buy(d,i,2))
 end
 assert(not W.buy(d,3,1) and not W.buy(d,1,3))
 assert(shop[key]==item and not shop.relocate700)
end
W.bind({centre=pin})
W.clear() -- garage closes as driver departs
local store=vec3(-569.5,162.4,100.55)
local function aim(i)point(store+vec3((i-3.5)*.54,-.28,1.05),vec3(0,-1.05,.58))end
aim(1)
assert(not read() and W.useRoad(d,0,write)==nil)
walking=true
local title,body=read();assert(title=="ALDER AUTO PARTS" and body:find("155"),tostring(body))
assert(W.useRoad(d,1,write)==nil)
W.road(d,.1,true);assert(not W.useRoad(d,0,write));read()
-- Failures can't buy anything, including persistence failures after a valid sale.
b.cash=12;assert(not W.useRoad(d,0,write) and b.cash==12)
b.cash=6000;assert(not W.useRoad(d,0,function()return false end))
assert(d.business.cash==6000 and not d.systems.paid.battery)
-- Online shipment and same-day pickup coexist.
assert(shadetree_systems.buy(d,1))
local mail=d.delivery170.orders[#d.delivery170.orders];local eta=mail.at
local start=d.business.cash
for i,cost in ipairs({155,34,29,169,74,138}) do
 aim(i)
 local title,body=read();assert(body and body:find(tostring(cost)),tostring(body))
 if i==1 then
  shadetree_mode800={active=function()return true end,busy=function()return false end}
  shadetree_workshop={input800=function()return nil,nil end,releaseUse=function()end,
    action=function(v)return W.useRoad(d,v,write)end}
  assert(shadetree_controls800.input("use",1))
  shadetree_controls800.input("use",0)
 else use() end
 start=start-cost
 assert(d.business.cash==start and not W.useRoad(d,0,write))
end
assert(eta==mail.at and d.systems.fitted.battery==1)
W.leave()
d=reload_save(d);write()
local s={data=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,0),rear1000=true}
D.update(s)
local box
for _,o in ipairs(d.delivery170.orders) do
 if o.pieces[1].sku=="m4battery2" then box=o.box
 elseif o.pieces[1].sku=="m4radiator2" then assert(not o.box and o.at==eta) end
end
assert(box and D.act(s,box,"scroll",-1) and D.act(s,box,"use",0))
assert(s.grip10=="unit_m4battery2" and d.bay1000.items[s.grip10]);write()
print("PASS 10 route IDs, 6 counter rays and purchases, no driver/menu input, rollback, online ETA, reload and battery in hand")
s.grip10=nil
assert(W.gps(1))
local yard=vec3(379,1656,75)
p=yard+vec3(0,6,1.6)
for i=1,5 do read() end
local function lookAt(i,key)
 for _,a in ipairs(Y.points(d,i)) do
  if a.key==key then
   point(yard+vec3((i-2.5)*4.3+a.x,a.y,a.z),vec3(.22,1.1,.76))
   local title,body=read()
   assert(title:find("ROW 0"..i) and body:find(a.label),tostring(title).." "..tostring(body))
   return a
  end
 end
end
local before=d.business.cash
for i=1,4 do
 local hood=lookAt(i,"hood");use()
 assert(shadetree_tools1000.select(d,"combo","9/16"))
 for j=1,2 do
  point(yard+vec3((i-2.5)*4.3+(j==1 and -.56 or .56),hood.y-1.115,hood.z+.087),vec3(0,.22,.8))
  for tick=1,6 do assert(W.useRoad(d,-1,write)) end
 end
 point(yard+vec3((i-2.5)*4.3,hood.y,hood.z),vec3(0,.22,.8))
 local title,body=read();assert(body:find("E   Lift") and not body:find("%%"),body)
 use()
 if W.carry400() then W.input400(nil,{},"store",1) end
 -- Diagnosis and admission are free since 0.93, only parts cost money (salvage700 M.inspect).
 assert(Y.list(d)[i].pulled==1 and d.business.cash==before)
end
local tools=shadetree_tools1000
local function remove(i,key)
 local a=lookAt(i,key);use()
 local _,hint=read()
 assert(not hint:find("%%"))
 local cash=d.business.cash
 assert(not W.useRoad(d,0,write) and cash==d.business.cash,"E bypassed hardware")
 local count=a.fasteners[2]
 assert(tools.select(d,"combo","5/8"))
 for j=1,count do
  local pointAt=yard+vec3((i-2.5)*4.3+a.x+(j%2==1 and -.09 or .09),a.y+(count==4 and (j<=2 and -.082 or .082) or 0),a.z+(count==4 and -.095 or .012))
  point(pointAt,vec3(0,.22,.8))
  local _,h=read()
  assert(h:find("#"..j),h)
  if j==1 then
   assert(not W.useRoad(d,-1,write),"wrong size")
   assert(tools.select(d,"combo",a.fasteners[1]))
  end
  for tick=1,6 do local ok,why=W.useRoad(d,-1,write);assert(ok,tostring(why)) end
  if j<count then assert(not W.useRoad(d,0,write)) end
 end
 point(yard+vec3((i-2.5)*4.3+a.x,a.y,a.z),vec3(0,.2,.78))
 use()
 assert(W.carry400())
end
remove(2,"carb")
local _,r=Y.waiting(d)
assert(r and r.name:find("550"),"Missing Fresno repo 550")
point(yard+vec3(-10,0,1.2),vec3(1.65,0,.38))
local title,body=read()
assert(body and body:find("Pay"),tostring(body))
assert(not W.useRoad(d,0,function()return false end))
assert(W.carry400() and Y.waiting(d),"failed save lost ticket");use()
assert(d.business.cash==before-r.price and not Y.waiting(d))
assert(d.performance.owned.carb2)
remove(4,"fuelpump")
local _,pump=Y.waiting(d);assert(pump and pump.name:find("Street fuel pump"))
point(yard+vec3(-10,0,1.2),vec3(1.65,0,.38));read();use()
assert(d.aux.paid.auxFuel)
local order=d.delivery170.orders[#d.delivery170.orders]
assert(order.pieces[1].sku=="auxFuel" and order.at==shadetree_clock600.minutes(d))
for i=1,6 do D.update(s) end
assert(order.box and D.act(s,order.box,"scroll",-1) and D.act(s,order.box,"use",0))
assert(s.grip10=="unit_auxFuel")
print("PASS used physical fuel pump unpacked",pump.price)
write()
W.leave()
assert(not next(objects))
print("PASS yard donor ray, inspect, pull, free entry, gate receipt, cleanup",r.name,r.price)
-- MotorMart uses the installed package and sends engine commands to the
-- seller car. Provide the stock node, flexbody and capture syntax as well.
local spawn080=core_vehicles.spawnNewVehicle
local witness={}
core_vehicles.spawnNewVehicle=function(name,opt)
 assert(opt.config.parts.barstow_mod=="stg400_installed")
 local v=spawn080(name,opt)
 function v:getNodePosition()return vec3(0,1.25,.94) end
 function v:queueLuaCommand(src)
  assert(loadstring(src))
  if src:find("trunkCoupler",1,true) then witness.trunk=(witness.trunk or 0)+1 end
  if src:find("stgCarb.set",1,true) then witness.engine=true end
  if src:find("setIgnitionLevel(3)",1,true) then witness.ignition=true end
 end
 function v:setMeshAlpha(a,k) witness[k]=a end
 return v
end
core_vehicle_manager.getVehicleData=function()
 return {config={partsTree={}},vdata={nodes={{name="airb",cid=1}},
  flexbodies={{mesh="sg4_casting"},{mesh="sg4_carb"},{mesh="barstow_engine_v8_smallblock"}}}}
end
assert(W.gps(4))
local rig,loaded=false,false
shadetree_tow700={haulAt=function() return rig end,busy410=function() return loaded end}
local balance=d.business.cash
local O=shadetree_ownership600
local function inspect(x,y,z,dy)
 local origin=vec3(389,1710,75.15)
 point(origin+vec3(x,y,z),vec3(0,dy,.4))
 local _,hint=read()
 return hint or ""
end
assert(inspect(0,1.62,.88,1.35):find("Lift hood"));use()
assert(witness.engine and witness.sg4_carb==1 and witness.barstow_engine_v8_smallblock==0)
read()
local state=W.reading080()
assert(state.ready and state.id and state.serial~=d.serial and state.dip)
point(state.dip,vec3(-.68,.2,.46))
assert(select(2,read()):find("Pull dipstick"));use()
assert(select(2,read()):find("Seat dipstick"));use()
assert(inspect(0,.65,1.14,1.2):find("Try the key"));use()
assert(witness.ignition)
W.sellerVitals080(state.id+1,state.serial,620,25,70,75)
assert(not W.reading080().rpm)
W.sellerVitals080(state.id,state.serial,620,25,70,75)
assert(W.reading080().rpm==620)
assert(inspect(0,.65,1.14,1.2):find("Switch off"));use()
assert(inspect(.84,-.31,.82,-.56):find("clutch"));use()
assert(inspect(.84,-.31,.82,-.56):find("Stow"))
local free=W.reading080().dial
assert(free>0 and W.input400(nil,{},"cycle",1))
W.road(d,.3,false)
assert(W.reading080().dial>free and W.input400(nil,{},"cycle",-1))
W.road(d,.3,false)
assert(math.abs(W.reading080().dial-free)<.01)
use()
assert(not W.reading080().dial)
assert(inspect(.83,1.38,.36,.53):find("tread"));use()
W.road(d,.8,false)
local depth=W.reading080().dial
assert(depth>0 and W.input400(nil,{},"cycle",1))
W.road(d,.5,false)
assert(W.reading080().zone==1 and W.reading080().dial<=depth)
use()
assert(not W.reading080().dial)
assert(inspect(0,-1.96,.82,-1.05):find("trunk"))
assert(inspect(.84,.28,.91,1.15):find("Offer"))
-- A high enough offer at the mirror always closes at or below asking.
for i=1,24 do assert(W.input400(nil,{},"cycle",1)) end
use()
local deal=O.listing069(d,1)
assert(d.business.cash==balance and deal.step==2 and deal.seen==15)
-- Lack of funds must leave the actual running car and trunk open for inspection.
assert(inspect(0,-1.96,.82,-1.05):find("Open trunk"));use()
assert(inspect(0,.65,1.14,1.2):find("Try the key"));use()
W.sellerVitals080(state.id,state.serial,620,25,70,75)
assert(inspect(.84,.28,.91,1.15):find("Buy"));use()
d.business.cash=0
assert(not W.useRoad(d,0,write))
assert(W.reading080().rpm==620 and witness.trunk==1 and O.listing069(d,1))
d.business.cash=balance
assert(inspect(.84,.28,.91,1.15):find("Buy"));use()
assert(d.business.cash==balance and O.listing069(d,1))
rig=true
use()
assert(not W.reserved069(d),"reconfirm after changing transport")
use()
assert(W.reserved069(d) and W.target069(d))
assert(not O.buy(d,1,1) and not O.buy(d,2,1),"can't reroll or buy the reserved car twice")
local car=objects[W.target069(d)]
local origin=vec3(-210,-30,121)
function car:getPosition()return origin end
point(origin+vec3(0,-1.96,.82),vec3(0,-1.35,.32))
loaded=true
read()
assert(not W.useRoad(d,0,write) and d.business.cash==balance)
loaded=false
d.business.cash=0
assert(select(2,read()):find("Cancel collection"))
assert(W.reserved069(d) and W.target069(d))
d.business.cash=balance
read()
use()
assert(d.business.cash==balance-deal.ask and not W.reserved069(d) and not O.listing069(d,1))
W.leave()
print("PASS seller rays, evidence, negotiation, loading, reservation, handoff and payment")
assert(W.gps(2))
local M,C=shadetree_machine700,shadetree_clock600
d=assert(shadetree_scenarios.build(4))
local b=shadetree_business.ensure(d);b.cash=2000;b.economy=true
p=vec3(0,0,0)
local ok,msg=M.buy(d,2,1)
assert(ok,msg)
assert(C.skip(d,8))
p=vec3(-573,157.5,102)
local title,body=read()
assert(title=="BORE & STROKE",tostring(body))
local t=C.minutes(d)
use()
assert(C.minutes(d)==t and not M.busy(d))
W.leave()
print("PASS machine work booked remotely and collected with no extra travel charge")
""")
