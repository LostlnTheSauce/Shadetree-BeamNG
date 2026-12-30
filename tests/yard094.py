"""Living Garage. Titles, used receipts, rollback, a full pickup and a transfer."""
import json
from pathlib import Path

# Same fixtures as the real physical-parts tests, with all donor-specific
# modules and the actual inventory reconciliation path enabled.
exec(Path("tests/yard052.py").read_text().split("vm.execute(src.")[0])
for name in ("parts120", "finish", "crash410", "career700"):
    path = Path("mod/lua/ge/extensions/shadetree", name + ".lua")
    vm.globals()["shadetree_" + name] = vm.execute(path.read_text(encoding="utf-8-sig"), name=str(path))

def plain(t):
    if not hasattr(t, "items"):
        return t
    row = dict(t.items())
    if row and set(row) == set(range(1, len(row)+1)):
        return [plain(t[i]) for i in range(1, len(row)+1)]
    return {k: plain(v) for k,v in row.items()}

vm.globals().reload_save = lambda t: vm.table_from(
    json.loads(json.dumps(plain(t), allow_nan=False)), recursive=True)
# A used pan and mount come home as themselves, dents and all.
def used_parts():
    vm.execute(src.split('\nvm.execute("""')[1].split("local function pick")[0]+"""
local V,K=shadetree_bay1000,dofile("mod/lua/common/stgCond180.lua")
local d=A.new();local b=B.ensure(d);b.economy=true;b.cash=9000;V.prepare(d);shadetree_coach600.ensure(d)
local got,levels={},{}
for w=1,12 do
 for i=1,4 do for _,key in ipairs({"oilpan","mountL","mountR"}) do
  take(d,i,key)
  local t=Y.ticket400(d,i,key)
  if t then
   local new=t.model=="sump" and 189 or 24
   assert(t.price<new,"cheaper than new")
   local n=0;for _ in pairs(d.bay1000.items) do n=n+1 end
   local cash=b.cash
   assert(Y.pay400(d,t,true));assert(b.cash==cash-t.price)
   assert(Y.unload400(d,1))
   local m=0;local item
   for _,v in pairs(d.bay1000.items) do m=m+1;if v.part090 and not got[v] then got[v]=true;item=v end end
   assert(m==n+1 and item and item.model==t.model,"physical part on the shelf")
   assert(item.part090.hurt180==K.yard(t.wear) and K.item(d,item)<=3 and not item.label:find("%%"))
   levels[K.item(d,item)]=true
   for id,v in pairs(d.bay1000.items) do if v==item then d.bay1000.items[id]=nil end end
   assert(Y.valid(d) and V.valid(d))
  end
 end end
 T.skip(d,168)
end
assert(levels[1] and levels[2] and levels[3],"rough and clean ones both turn up")
print("PASS used pans and mounts from the yard")
""")
used_parts()
vm.execute(src.split('\nvm.execute("""')[1].split("local function pick")[0]+"""
local O,V,P,H=shadetree_ownership600,shadetree_bay1000,shadetree_performance,shadetree_parts120
local function initial()
 local d=A.new()
 local b=B.ensure(d)
 b.economy=true;b.cash=27000
 shadetree_coach600.ensure(d)
 shadetree_running600.ensure(d)
 shadetree_undercar.ensure(d)
 V.prepare(d,true)
 assert(A.valid(d))
 return d
end
local function reload(d)
 local t=reload_save(d)
 assert(Y.valid(t) and O.valid(t) and A.valid(t),"corrupt save")
 return t
end
local trip=dofile("tests/trip095.inc")
for w=0,8 do
 local d=initial()
 for i=1,w do assert(T.skip(d,168)) end
 local r=trip.donor095(d)
 d=reload(d)
 local it=d.vehicle600.finds094.bumper_F2
 assert(d.vehicle600.used500.bumper_F2==100-r.wear and it.tag==r.tag and r.price==27000-d.business.cash)
end
print("PASS actual bumper purchase over nine starting weeks, preserved tag, price and wear")
local coach,sales=shadetree_coach600,0
for week=0,11 do
 for pool=1,8 do
  local d=initial()
  for j=1,week do assert(T.skip(d,168)) end
  assert(Y.inspect(d,1,"wheel_FL"))
  local y=d.business.yard700
  for i=1,4 do if y.roster[i]==pool then y.roster[i]=y.roster[1] end end
  y.roster[1]=pool;y.donors[1]={seen={},pulled={},sold={}}
  local t=Y.title094(d,1)
  for _,pt in ipairs(Y.points(d,1)) do
   for j,it in ipairs(coach.items) do if it.sku==t.parts[pt.key] then
    take(d,1,pt.key)
    local ticket=Y.ticket400(d,1,pt.key)
    if ticket then
     local before=d.business.cash
     assert(Y.pay400(d,ticket,false))
     local a=d.vehicle600
     assert(a.used500[it.sku]==100-ticket.wear)
     if coach.sell500(d,j) then
      sales=sales+1
      assert(d.business.cash<before and not a.finds094[it.sku] and not coach.sell500(d,j),"instant profit "..it.sku)
     end
    end
   end end
  end
 end
end
assert(sales>=100)
print("PASS",sales,"body sales across 12 weeks, no repeat payment or instant profit")
local names={}
for pool=1,8 do
 local d=initial()
 assert(Y.inspect(d,1,"hood"))
 local y=d.business.yard700
 for i=1,4 do if y.roster[i]==pool then y.roster[i]=y.roster[1] end end
 y.roster[1]=pool;y.donors[1]={seen={},pulled={},sold={}}
 local a=assert(Y.title094(d,1))
 assert(a.vin and not names[a.vin] and a.miles>=40000)
 names[a.vin]=true
 local parts={}
 Y.config094(parts,a)
 assert(parts.wheel_F_5 and parts.wheel_R_5)
 local function check(key)
  local t=Y.title094(d,1)
  local ok,msg=O.adopt094(d,t,t.price)
  assert(ok,msg)
  local v=d.business.motor600.cars[1]
  assert(O.valid(d) and A.valid(d),t.title.." invalid after "..key)
  local C=v.car500
  local E=v.engine
  for _,k in ipairs({"bumper_F","hood","grille","steer","seat_FL","spoiler"}) do
   local n=v.vehicle600.panels[k]
   if n>0 and t.wear[k] then assert(v.vehicle600.used500[k..n]==100-t.wear[k],"body condition") end
  end
  for _,k in ipairs({"clutch","gearbox","pressure","bearing","flywheel","bell","ratio","shaft","diff","converter"}) do
   for id in pairs(C.owned) do
    if id:match("^"..k.."%d+$") then 
     -- With the carrier gone its pinion is still in the axle, ring gear beside it.
     local n=k=="ratio" and C.ratio==0 and C.pinion186 or C[k]
     assert(id==k..n and n~=0,"free "..id)
 end
   end
  end
  for _,k in ipairs({"gearbox","diff","ratio"}) do
   if C[k]>0 then
    local rec=C.finds094[k..C[k]]
    assert(rec and rec.wear==t.wear[k] and rec.tag==t.refs[k])
   end
  end
  for _,sku in ipairs({"front","rear"}) do
   local at=sku=="front" and 1 or 3
   local n,m=C.wheels[at],C.wheels[at+1]
   for id in pairs(C.owned) do
    if id:match("^"..sku.."%d+$") then
     assert(id==sku..n or id==sku..m,"free "..id)
     assert((not not (C.single094 and C.single094[id]))==(m==0 or n==0))
    end
   end
  end
  for _,r in ipairs(shadetree_accessories.parts120(E)) do
   if r.variant and not r.installed then assert(not r.owned,"extra "..r.key) end
  end
  if t.missing094.cam then assert(E.parts.empty510["service:lifter16"]) end
  if t.missing094.head_L then assert(E.parts.empty510["surgery:valve1"]) end
  assert(V.hidden(E,"sport") and V.hidden(E,"iron"))
  if E.performance then
   local kits={}
   P.packages090(E.performance,kits)
   for _,r in ipairs(kits) do
    if r.id=="carb" or r.id=="runner" then assert(r.installed,"free "..r.key) end
   end
  end
  if t.missing094.carb then
   assert(E.loc.carb~=0 and not A.installed(E) and V.hidden(E,"quad") and V.hidden(E,"carb"))
  else assert(A.installed(E)=="quad" and V.hidden(E,"carb")) end
  if t.missing094.wheel_FL then assert(v.car500.wheels[1]==0) end
  if t.missing094.head_L then assert(v.engine.top.head[1]==0) end
  if t.missing094.intake then assert(not A.manifold(v.engine)) end
  if t.missing094.pump550 then assert(not v.engine.top.pump) end
  if t.missing094.beam056 then assert(not v.engine.bottom.piston[1]) end
  if t.missing094.hood then assert(v.vehicle600.panels.hood==0) end
  d.business.motor600.cars={}
  d.business.cash=27000
 end
 check("initial")
 for _,pt in ipairs(Y.points(d,1)) do take(d,1,pt.key);check(pt.key) end
end
print("PASS eight native configurations and every removal boundary")
local d=initial()
local a=Y.title094(d,2)
local b=d.business
b.cash=0
take(d,2,"carb")
local ticket=assert(Y.ticket400(d,2,"carb"))
assert(not Y.pay400(d,ticket,true))
assert(not Y.settle094(d,a,"recover"),"stale price")
a=Y.title094(d,2)
assert(not Y.settle094(d,a,"recover"))
assert(Y.place094(d,ticket,321,-190,23))
assert(not Y.place094(d,ticket,1/0,12,0))
assert(b.cash==0,"the gate billed for inspection")
d=reload(d);b=d.business;b.cash=27000
local t=Y.loose094(d)[1]
assert(t.x==3.21 and t.y==-1.9 and t.angle==23 and t.tag==ticket.tag)
assert(Y.settle094(d,a,"reserve"))
assert(not Y.pull(d,2,"wheel_FL") and not Y.settle094(d,a,"collect"))
assert(Y.settle094(d,a,"cancel") and b.cash==27000)
assert(Y.pay400(d,t,true))
assert(not Y.pay400(d,t,true) and #Y.loose094(d)==0)
assert(Y.settle094(d,a,"reserve"))
local old=Y.hold094(d)
old.secured=true
local cash=27000-t.price
assert(b.cash==cash)
T.skip(d,168)
d=reload(d);b=d.business
assert(Y.hold094(d).vin==a.vin and Y.title094(d,2).reserved)
local corrupt=reload(d)
local y=corrupt.business.yard700
local o=y.haul400[1]
o.w[1]=0
assert(not Y.valid(corrupt),"wear reset")
o.w[1]=ticket.wear
assert(Y.valid(corrupt))
o.price=o.price+100
assert(not Y.valid(corrupt),"forged refund")
o.price=ticket.price
y.donors[2].sold.carb=nil
assert(not Y.valid(corrupt),"unsold cargo")
y.donors[2].sold.carb=true
y.haul400[2]=o
assert(not Y.valid(corrupt),"duplicate cargo")
local h=Y.hold094(d)
h.arrived=true
h.blocks={fender_L='{}'}
assert(Y.settle094(d,a,"collect"))
assert(not Y.settle094(d,a,"collect"))
assert(b.cash==cash-a.price,"unexpected transport debit")
d=reload(d);b=d.business
local car=b.motor600.cars[1]
assert(car.vehicle600.yard094.vin==a.vin and car.vehicle600.damage420.fender_L)
assert(car.engine.systems.charge==0 and car.engine.loc.carb~=0 and car.vehicle600.panels.hood==0)
assert(car.vehicle600.yard094.missing.carb and not car.vehicle600.yard094.refs.carb)
local bad=reload(d)
bad.business.motor600.cars[1].vehicle600.yard094.missing.battery=true
assert(not O.valid(bad),"introduced unsupported metadata")
bad=reload(d)
local cpy=reload_save(car)
local m=bad.business.motor600
cpy.id,cpy.engine.serial=m.next,bad.nextSerial
m.next,bad.nextSerial=m.next+1,bad.nextSerial+1
m.cars[2]=cpy
assert(not O.valid(bad),"duplicate VIN")
local S={data=d,centre=vec3(0,0,0)}
assert(Y.unload400(d,1,S));assert(not Y.unload400(d,1,S))
assert(S.grip10=="unit_p9carb2" and d.bay1000.items[S.grip10].yard094.tag==ticket.tag)
local rows,kit={}
P.packages090(d.performance,rows)
for _,item in ipairs(rows) do if item.key=="p9carb2" then kit=item end end
assert(kit)
assert(not H.fit(S,kit),"bolted carb accepted replacement")
d.loc.carb,d.loc.base,d.loc.filter,d.loc.lid,d.loc.nut=1,3,4,5,6
d.bolts,d.wing={0,0,0,0},0
d.links.fuel,d.links.vacuum,d.links.throttle=false,false,false
assert(H.fit(S,kit))
assert(S.grip10=="unit_p9carb1")
assert(not H.fit(S,kit))
assert(d.carb065.quad.bodyWear080==ticket.wear and d.performance.fitted.carb==2)
d=reload(d)
local cash0=d.business.cash
local sel
for i,row in ipairs(O.rows(d,2)) do if row.action=="Sell" then sel=i end end
assert(O.buy(d,sel,2));assert(d.business.cash==cash0)
assert(O.buy(d,sel,2))
local sale=d.business.cash-cash0
assert(sale>0 and sale<a.price)
assert(not O.buy(d,sel,2))
d=reload(d)
assert(d.business.cash==27000-a.price-ticket.price+sale and #d.business.motor600.cars==0)
assert(d.carb065.quad.bodyWear080==ticket.wear and d.performance.fitted.carb==2)
print("PASS",ticket.tag,"wear",ticket.wear,"title",a.price,"part",ticket.price,"sale",sale,"cash",d.business.cash)
local f=initial()
local n=0
for _,key in ipairs({"push530","beam056","pump550","chain","oilpump","cam","head_L"}) do
 take(f,1,key)
 local lot=Y.ticket400(f,1,key)
 if lot then
  local balance=f.business.cash
  if n==4 then
   assert(not Y.pay400(f,lot,true) and balance==f.business.cash)
   assert(Y.place094(f,lot,-345,165,10))
   break
  end
  assert(Y.pay400(f,lot,true));n=n+1
 end
end
assert(n==4 and #Y.loose094(f)==1)
local title=Y.title094(f,1)
assert(Y.settle094(f,title,"recover"))
local price=title.price+title.freight
local prior=f.business.cash
assert(not Y.settle094(f,title,"recover"))
assert(f.business.motor600.cars[1].price==price and f.business.cash==prior)
assert(#Y.loose094(f)==1)
assert(not Y.inspect(f,1,"steer"))
T.skip(f,168)
f=reload(f)
assert(#Y.loose094(f)==0 and #f.business.yard700.haul400==4)
print("PASS no abandoned charge, full truck, paid recovery, forgotten part, rollover and saved cargo")

local donor=initial()
donor.business.careerSlot=9
assert(shadetree_career700.start(donor,9,1))
assert(Y.settle094(donor,Y.title094(donor,2),"recover"))
assert(H.reconcile(donor,nil,true))
for _,name in ipairs({"carb","runner"}) do
 local id="p9"..name.."1"
 assert(not donor.bay1000.items["unit_"..id])
 assert(not P.install090(donor,{package090=true,id=name,variant=1}))
 local bought
 for j,row in ipairs(P.rows(donor)) do
  if row.part120==id then
   local cash=donor.business.cash
   assert(row.price and row.price>0 and row.action=="Deliver")
   assert(P.buy(donor,j))
   assert(donor.business.cash==cash-row.price and donor.performance.receipts090[id]==row.price)
   assert(P.buy(donor,j) and donor.business.cash==cash-row.price)
   donor=reload(donor)
   bought=true
   break
  end
 end
 assert(bought)
end
local g=initial()
for _,key in ipairs({"gearbox","diff","ratio"}) do
 take(g,2,key)
 local row=assert(Y.ticket400(g,2,key))
 assert(Y.pay400(g,row,false))
 local p=Y.title094(g,2).parts[key]
 g=reload(g)
 local rec=g.business.car500.finds094[p]
 assert(rec.tag==row.tag and rec.wear==row.wear)
end
local truck=initial()
local K=shadetree_career700
local U=shadetree_undercar
local X=shadetree_accessories
truck.business.careerSlot=9
assert(K.start(truck,9,1) and K.truckOnly(truck))
take(truck,2,"carb")
local part=assert(Y.ticket400(truck,2,"carb"))
assert(Y.pay400(truck,part,true))
take(truck,2,"wheel_FL")
take(truck,2,"fan")
take(truck,2,"gearbox")
local t=assert(Y.title094(truck,2))
assert(Y.settle094(truck,t,"recover"))
assert(not K.truckOnly(truck),"title not acquired")
truck=reload(truck)
local chassis=truck.business.car500
assert(chassis.wheels[1]==0 and chassis.wheels[2]~=0 and chassis.gearbox==0)
assert(H.reconcile(truck,nil,true))
assert(not truck.bay1000.items.unit_auxFan)
local ax,wheel
for i,row in ipairs(X.rows(truck)) do if row.part120=="auxFan" then ax=i end end
assert(ax and X.rows(truck)[ax].action=="Order")
local before=truck.business.cash
local cost=X.rows(truck)[ax].price
assert(X.action(truck,ax))
assert(truck.business.cash==before-cost)
assert(X.action(truck,ax) and truck.business.cash==before-cost)
local wheel
for i,row in ipairs(U.rows(truck)) do
 assert(not row.sell500,"unexpected free spare "..row.name)
 if row.action=="Order one" then wheel=i end
end
assert(wheel,"missing single wheel row")
local old=truck.business.cash
local fee=U.rows(truck)[wheel].price
assert(U.buy(truck,wheel))
assert(truck.business.cash==old-fee and U.rows(truck)[wheel].action~="Order one")
assert(#truck.delivery170.orders[#truck.delivery170.orders].pieces==1)
truck=reload(truck)
local hand={data=truck,centre=vec3(0,0,0)}
assert(Y.unload400(truck,1,hand))
assert(hand.grip10=="unit_p9carb2" and truck.bay1000.items[hand.grip10].yard094.tag==part.tag)
print("PASS from truck only, missing factory fan, no driveline spares, replace one wheel, unload into empty hands")
""")
