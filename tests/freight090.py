"""Shared physical inventory, active stand, checkout, pickup, ownership and refunds."""
from pathlib import Path

exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute(Path("tests/ana510.lua").read_text().split("local x=assert(K.project(d))")[0]+r"""
local F=dofile("mod/lua/common/stgFreight090.lua")
local E=dofile("mod/lua/common/stgBayEngine090.lua")
local R=shadetree_running600
local P=shadetree_parts120
B.prepare(d)
R.ensure(d)
b.cash=5000
function getCurrentLevelIdentifier() return "west_coast_usa" end
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local S={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),rot=quatFromEuler(0,0,0),objects={},pos={}}
local rows={}
for _,r in ipairs(L.market(d)) do
 if r.spare090 then
  assert(r.alder510 and r.price>0,r.name)
  rows[#rows+1]=r
 end
end
assert(#rows==34,#rows)
local function count(x)
 local total,tags=0,{}
 for id,v in pairs(x.bay1000.items) do
  local p=v.part090 or v.repair510
  if p then
   assert(not tags[p.tag],p.tag)
   tags[p.tag]=true
   total=total+1
  end
 end
 return total
end
local function check(x)
 assert(V.valid(x),"orders")
 assert(B.valid(x),"bay")
 assert(R.valid(x),"running")
 assert(A.valid(x),"assembly")
end
local baseline=reload_save(d)
local function unpack(r)
 local cash=d.business.cash
 assert(L.order(d,r))
 assert(d.business.cash==cash-r.price,r.name)
 assert(#d.delivery170.orders==1)
 local o=d.delivery170.orders[1]
 assert(V.hold514(d,o.id))
 assert(V.load510(d,o.id))
 check(d)
 d=reload_save(d)
 S.data=d
 o=d.delivery170.orders[1]
 assert(V.unload510(nil,d,o.box))
 assert(V.act(S,o.box,"scroll",-1))
 if r.part120=="p9collector2" then
  local key="unit_"..r.part120
  local clone={sku120=r.part120}
  d.bay1000.items[key]=clone
  assert(not V.act(S,o.box,"use",0))
  assert(not S.grip10 and #o.pieces==1 and d.bay1000.items[key]==clone)
  d.bay1000.items[key]=nil
 end
 assert(V.act(S,o.box,"use",0))
 return d.bay1000.items[S.grip10]
end
for _,r in ipairs(rows) do
 d=reload_save(baseline)
 S.data,S.grip10=d,nil
 local v=assert(unpack(r))
 local k=r.slot501
 local p=v.part090 or v.repair510
 local i=k=="plug" and 1 or p.corner
 assert(p and p.tag,r.name)
 assert((p.refund or p.refund090)==(k=="plug" and 3 or r.price))
 assert(not F.match(S,k,i))
 d.business.service600={job={n=104}}
 S.job={ticket=103}
 assert(not F.install(S,k,i))
 S.job.ticket=104
 if p.corner then assert(not F.install(S,k,p.corner%2==1 and p.corner+1 or p.corner-1)) end
 assert(F.match(S,k,i))
 local ok,installed=F.install(S,k,i)
 assert(ok,installed)
 assert(v==installed and not S.grip10)
 assert(not p.refund and not p.refund090)
 assert(v.part090.invoice090==(k=="plug" and 3 or r.price))
 if k=="plug" then
  local job={engine090={installed={bayPlug1=v}}}
  assert(E.allowance(job,"plugs",24)==3/24)
 end
 assert(not F.install(S,k,i))
 assert(F.take(S,k,i,0,v))
 assert(F.wear(v)==0 and v.part090.tag==p.tag)
 assert(not F.take(S,k,i,0,v))
 assert(F.install(S,k,i))
 assert(v.part090.invoice090==(k=="plug" and 3 or r.price))
 assert(F.take(S,k,i,0,v))
 d.business.service600=nil
 S.job=nil
 check(d)
end
d=reload_save(baseline)
S.data,S.grip10=d,nil
local v=unpack(rows[1])
local a=V.origin
local eye,f=vec3(a.x,a.y,a.z+1.15),vec3(0,0,-1)
local function refund(item)
 S.inspect105=true
 assert(F.refund(S,item,eye,f,true))
 assert(F.refund(S,item,eye,f,true))
 assert(not S.grip10 and not F.refund(S,item,eye,f,true))
 S.inspect105=nil
end
assert(select(2,F.refund(S,v,eye,f,false)):find("Alt I"))
assert(not F.refund(S,v,eye,f,true))
S.inspect105=true
assert(F.refund(S,v,eye,f,true))
assert(S.grip10 and d.business.cash<5000)
assert(F.refund(S,v,eye,f,true))
assert(not S.grip10 and d.business.cash==5000 and not F.refund(S,v,eye,f,true))
S.inspect105=nil
assert(count(d)==0)
for _,row in ipairs(rows) do
 d=reload_save(baseline)
 S.data,S.grip10=d,nil
 local v=unpack(row)
 if row.slot501=="carb" then assert(v.key=="carb") end
 refund(v)
 if row.slot501=="plug" then
  for i=2,8 do
   local box=d.delivery170.orders[1].box
   assert(V.act(S,box,"use",0))
   refund(d.bay1000.items[S.grip10])
  end
 end
 assert(d.business.cash==5000 and #d.delivery170.orders==0 and count(d)==0,row.name)
 check(d)
end
-- A changed supplier price invalidates an outstanding quote before checkout.
for _,row in ipairs(rows) do if row.slot501=="carb" then
 local original=B.stock090
 B.stock090=function(key) local n,i=original(key);return n+5,i end
 assert(not L.order(d,row))
 B.stock090=original
 assert(d.business.cash==5000 and #d.delivery170.orders==0)
end end
local stale=reload_save(rows[1])
stale.price=0
assert(not L.order(d,stale))
d.business.service600={job={n=105}}
local ok,drum=F.take(S,"drum",4,83)
assert(ok,drum)
assert(F.wear(drum)==83 and not drum.run500 and not drum.drive240)
assert(not F.project(S,drum,eye,f,true))
local id=S.grip10
S.grip10=nil
assert(not F.take(S,"drum",4,83),"same customer seat issued twice")
assert(F.take(S,"plug",2,75))
local plug=d.bay1000.items[S.grip10]
assert(H.loosePlug512(d,plug))
assert(not plug.repair510 and not plug.minor)
S.grip10=nil
local active=d.business.service600
d.business.service600=nil
assert(not V.valid(d),"orphan customer parts accepted")
d.business.service600=active
assert(count(d)==2)
assert(L.order(d,rows[3]))
local x=assert(K.project(d))
B.prepare(x)
assert(count(x)==2 and #x.delivery170.orders==1)
assert(K.commit(d,x))
assert(K.commit(d,x))
d=reload_save(d)
assert(count(d)==2 and #d.delivery170.orders==1)
check(d)
x=assert(K.project(d))
B.prepare(x)
F.finish(x,{n=104})
assert(count(x)==2)
F.finish(x,{n=105})
assert(count(x)==0)
assert(K.commit(d,x))
d=reload_save(d)
assert(count(d)==0 and #d.delivery170.orders==1)
check(d)
d=reload_save(baseline)
S.data,S.grip10=d,nil
d.business.service600={job={n=107}}
local ok,original=F.take(S,"disc",1,22)
assert(ok,original)
local seat=d.business.service600.job
seat.running090={FL={parts={disc=reload_save(original)}}}
assert(not V.valid(d),"seat duplicated on floor")
seat.running090=nil
F.finish(d,seat,S)
assert(not S.grip10,"stuck holding surrendered part")
local ordered
for _,r in ipairs(rows) do if r.name=="Rear left brake drum" then ordered=unpack(r) end end
assert(F.install(S,"drum",3))
seat=d.business.service600.job
seat.running090={RL={parts={drum=ordered}}}
V.ship(d,reload_save(ordered))
assert(not V.valid(d),"seat duplicated in parcel")
d=reload_save(baseline)
S.data,S.grip10=d,nil
d.systems=shadetree_systems.new()
d.systems.charge=5
d.systems.links.positive,d.systems.links.ground=false,false
local function nuts() for i=1,2 do while P.level(d,"fixbayhold"..i)>0 do assert(P.turn(d,"fixbayhold"..i,-1)) end end end
assert(not P.act(S,"maintenance","battery",0));nuts()
assert(P.act(S,"maintenance","battery",0))
local unit=S.grip10
assert(unit=="unit_m4battery1")
d.business.service600={job={n=108}}
local ok,charged=F.install(S,"battery")
assert(ok,charged)
assert(charged.part090.charge==5 and not charged.sku120)
assert(not charged.part090.invoice090)
assert(P.reconcile(d,S) and not d.bay1000.items[unit])
assert(not V.pending or not V.pending(d,"m4battery1"))
d.business.service600=nil
check(d)
d=reload_save(d)
S.data=d
assert(P.reconcile(d,S) and not d.bay1000.items[unit])
local battery
for _,r in ipairs(rows) do if r.slot501=="battery" then battery=r end end
local spare=unpack(battery)
S.maintenanceTargets={battery=eye+f}
assert(F.project(S,spare,eye,f,true))
assert(d.systems.charge==100 and d.systems.fitted.battery==1 and not S.grip10)
local serial=spare.part090.serial
nuts()
assert(P.act(S,"maintenance","battery",0))
local removed=d.bay1000.items[S.grip10]
assert(removed.part090.serial==serial and not removed.part090.refund)
check(d)
d=reload_save(baseline)
S.data,S.grip10=d,nil
d.systems=shadetree_systems.new()
d.systems.links.upperHose,d.systems.links.lowerHose=false,false
shadetree_systems.cool550.seed(d,"radiator",89,1)
for i=1,2 do for _=1,3 do assert(P.turn(d,"fixradiator"..i,-1)) end end
assert(P.act(S,"maintenance","radiator",0))
d.business.service600={job={n=109}}
local ok,rad=F.install(S,"radiator")
assert(ok and F.wear(rad)==89)
assert(E.allowance({engine090={installed={radiator=rad}}},"radiator",189)==0)
-- A two-barrel originating on the player car can be transferred. The
-- empty source must not show a second body on the floor after reload.
d=reload_save(baseline)
S.data,S.grip10=d,nil
local forward=vec3(0,1,0)
shadetree_finish=shadetree_finish or dofile("mod/lua/ge/extensions/shadetree/finish.lua")
shadetree_installed=shadetree_installed or dofile("mod/lua/ge/extensions/shadetree/installed.lua")
core_camera={getPosition=function()return vec3(0,0,1) end,getForward=function()return forward end}
S.mount,S.hand=vec3(0,1,1),"carb"
d.loc.base,d.loc.filter,d.loc.lid,d.loc.nut=12,13,14,15
d.loc.carb,d.owned.carb.condition=-1,62
d.tune=shadetree_tune.new()
d.tune.mix=4
assert(B.act(S,"drop",0,function() end))
local v
for id,u in pairs(d.bay1000.items) do if u.source=="carb" then S.grip10=id;v=u end end
assert(v and F.wear(v)==38 and v.info.tune.mix==4)
d.business.service600={job={n=108}}
assert(F.install(S,"carb"))
assert(B.hidden(d,"carb") and not v.source)
assert(F.take(S,"carb",nil,0,v))
assert(B.act(S,"use",0,function() end))
assert(d.loc.carb==0 and d.bay1000.carb090.serial==v.part090.serial and not d.bay1000.issuedCarb090)
assert(d.owned.carb.condition==62 and d.tune.mix==4)
-- A fresh fuel element ships instead of incrementing the legacy credit.
d=reload_save(baseline)
S.data,S.grip10=d,nil
d.systems=shadetree_systems.new()
d.systems.clog=92
local element
for _,r in ipairs(L.market(d)) do if r.element090 then element=r end end
local paper=unpack(assert(element))
assert(paper.part090.kind=="fuelElement" and not d.systems.element)
S.maintenanceTargets={fuelFilter=eye+f}
assert(not F.project(S,paper,eye,f,true))
local fresh=S.grip10
S.grip10=nil
d.systems.links.feed=false
assert(not P.act(S,"maintenance","fuelFilter",0)) -- still screwed on
for i=1,3 do assert(shadetree_systems.act(d,"fuelFilter",-1)) end
assert(P.act(S,"maintenance","fuelFilter",0))
local house=S.grip10
S.grip10=nil
assert(not P.act(S,"maintenance","fuelFilter",0))
S.grip10=fresh
assert(F.project(S,paper,eye,f,true))
assert(d.bay1000.items[S.grip10].part090.wear==92 and d.systems.clog==0)
local spent=d.bay1000.items[S.grip10]
S.inspect105=true
assert(F.refund(S,spent,eye,f,true))
assert(F.refund(S,spent,eye,f,true))
assert(not S.grip10)
S.inspect105=nil
S.grip10=house
local _,_,filter=P.target(S,d.bay1000.items[house],eye,f)
assert(P.fit(S,filter))
check(d)
local upgrades=0
local packages={}
for _,r in ipairs(L.market(baseline)) do
 if r.part120 and r.part120:match("^p9") and r.price then packages[#packages+1]=r end
end
assert(#packages==17,#packages)
for _,r in ipairs(packages) do
 d=reload_save(baseline)
 S.data,S.grip10=d,nil
 local set=assert(unpack(r))
 assert(set.sku120==r.part120,r.name)
 local k=r.family
 if r.part120=="p9collector2" then
  local source=d
  d=reload_save(source)
  local perf=d.performance
  perf.receipts090[r.part120]=87
  d.business.cash=5000-87
  assert(shadetree_performance.valid(d))
  S.data=d
  local grip=S.grip10
  refund(d.bay1000.items[grip])
  assert(d.business.cash==5000 and shadetree_performance.valid(d))
  d=reload_save(source)
  local old=shadetree_delivery170
  shadetree_delivery170=nil
  assert(shadetree_performance.buy(d,r.slot))
  assert(shadetree_performance.use(d,k,0))
  assert(not d.performance.receipts090[r.part120] and shadetree_performance.valid(d))
  shadetree_delivery170=old
  d=source
  S.data,S.grip10=d,grip
 end
 if k=="spring" then
  local copy=reload_save(d)
  S.inspect105=true
  local id=S.grip10
  assert(F.refund(S,set,eye,f,true))
  assert(F.refund(S,set,eye,f,true))
  assert(not S.grip10 and d.business.cash==5000 and P.reconcile(d))
  assert(not d.bay1000.items[id] and #d.delivery170.orders==0)
  d=copy
  S.data,S.grip10,S.inspect105=d,id,nil
  set=d.bay1000.items[id]
 end
 S.diagnosisTargets={[k]=eye+f}
 local p=d.performance
 assert(p.fitted[k]==1 and not shadetree_performance.use(d,k,0))
 local point,why,row=P.target(S,set,eye,f)
 assert(point and not why and row.package090,r.name)
 assert(not P.target(S,set,eye,-f))
 if k=="spring" then
  d.service.covers[1]=true
  assert(not P.fit(S,row) and d.bay1000.items[S.grip10]==set)
 end
 d.service.covers={false,false}
 d.bottom.piston={false,false,false,false,false,false,false,false}
 d.top.gasket={false,false}
 for _,key in ipairs({"carb","quad"}) do d.loc[key]=1 end
 assert(P.fit(S,row))
 assert(p.fitted[k]==row.variant and S.grip10=="unit_p9"..k.."1")
 local original=d.bay1000.items[S.grip10]
 local _,_,back=P.target(S,original,eye,f)
 assert(P.fit(S,back))
 assert(p.fitted[k]==1 and d.bay1000.items[S.grip10].sku120==r.part120)
 assert(not F.refund(S,d.bay1000.items[S.grip10],eye,f,false))
 assert(P.valid(d) and V.valid(d))
 upgrades=upgrades+1
end
d=reload_save(baseline)
S.data,S.grip10=d,nil
local perf=shadetree_performance.new()
d.performance=perf
for _,k in ipairs(shadetree_performance.items) do perf[k]=true end
perf.kit,perf.lb,perf.free230=true,1,true
local exchange
for _,r in ipairs(L.market(d)) do if r.name=="Bottle exchange" then exchange=r end end
local full=unpack(exchange)
assert(full.sku120=="p9exchange" and d.performance.lb==1)
do
 local source,grip=d,S.grip10
 d=reload_save(source)
 d.performance.exchangePaid090=37
 d.business.cash=5000-37
 assert(shadetree_performance.valid(d))
 S.data=d
 refund(d.bay1000.items[grip])
 assert(d.business.cash==5000 and not d.performance.refill and shadetree_performance.valid(d))
 d=source
 S.data,S.grip10=d,grip
end
assert(not L.order(d,exchange))
-- Bent over the open trunk, looking at the cradle.
S.diagnosisTargets={}
S.rot,S.centre=S.rot or Q,S.centre or vec3(0,0,0)
local trunk186=shadetree_performance.wet186.frames(S).trunk
local eye186=trunk186+S.rot*vec3(.1,-1.0,.95)
local f186=(trunk186+S.rot*vec3(0,0,.111)-eye186):normalized()
local _,why=P.target(S,full,eye186,f186)
assert(why)
S.grip10=nil
assert(not P.act(S,"performance","bottle",0),"the clamps do not hold it")
d.bay1000.stops120={fixbottle1=0,fixbottle2=0}
assert(P.act(S,"performance","bottle",0))
local old=d.bay1000.items[S.grip10]
local _,_,row=P.target(S,old,eye186,f186)
assert(P.fit(S,row))
assert(d.performance.lb==1 and d.performance.refill,"magic refill")
assert(P.act(S,"performance","bottle",0))
old=d.bay1000.items[S.grip10]
S.inspect105=true
assert(F.refund(S,old,eye,f,true))
assert(F.refund(S,old,eye,f,true))
assert(not S.grip10 and d.performance.exchange090=="returned")
assert(P.reconcile(d,S) and not d.bay1000.items.unit_p5bottle)
d=reload_save(d)
S.data,S.inspect105,S.grip10=d,nil,"unit_p9exchange"
assert(P.valid(d) and shadetree_performance.valid(d))
local _,why,row=P.target(S,d.bay1000.items[S.grip10],eye186,f186)
assert(not why and P.fit(S,row))
assert(d.performance.lb==10 and d.performance.bottle and not d.performance.refill)
assert(P.reconcile(d,S) and #d.delivery170.orders==0)
check(d)
shadetree_coach600=shadetree_coach600 or dofile("mod/lua/ge/extensions/shadetree/coach600.lua")
shadetree_battery130=shadetree_battery130 or dofile("mod/lua/ge/extensions/shadetree/battery130.lua")
d=reload_save(baseline)
d.vehicle600=nil
shadetree_coach600.ensure(d)
S.data,S.grip10=d,nil
d.systems=shadetree_systems.new()
local relocation
for _,r in ipairs(L.market(d)) do if r.tray090 then relocation=r end end
local main=reload_save(d)
local active=assert(K.project(main))
B.prepare(active)
assert(L.order(active,relocation))
assert(L.order(active,element))
assert(K.commit(main,active))
main=reload_save(main)
assert(main.vehicle600.trayOrder090 and #main.delivery170.orders==2)
check(main)
local tray=unpack(assert(relocation))
do
 local copy,grip=reload_save(d),S.grip10
 S.data=copy
 refund(copy.bay1000.items[grip])
 assert(copy.business.cash==5000 and not copy.vehicle600.owned.cell160)
 S.data,S.grip10=d,grip
end
assert(not L.order(d,relocation))
S.batteryAccess160={point=eye+f}
local station=shadetree_battery130.stationAction
assert(not station(S,eye,f,true))
local trayId=S.grip10
S.grip10=nil
d.systems.links.ground,d.systems.links.positive=false,false
nuts()
assert(P.act(S,"maintenance","battery",0))
assert(not station(S,eye,f,true))
S.grip10=trayId
assert(station(S,eye,f,true) and d.vehicle600.rear160)
assert(not d.vehicle600.tray090.refund)
assert(P.turn(d,"fixbaytray2",1) and not station(S,eye,f,true)) -- one bolt holds it
assert(P.turn(d,"fixbaytray2",-1))
assert(station(S,eye,f,true) and not d.vehicle600.rear160)
assert(d.bay1000.items[S.grip10].part090.serial==tray.part090.serial)
check(d)
print("freight090 PASS | 28 SKUs | Alder | refit | refund | stale tickets | stand/snapshot isolation | battery and N2O exchanges | upgrade packages",upgrades)
""",name="freight090")
