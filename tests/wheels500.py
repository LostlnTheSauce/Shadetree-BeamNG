"""Shadetree 0.50 wheel slots, store pagination, delivery, used sets, service and rack trade."""
from pathlib import Path
exec(Path("tests/delivery170.py").read_text().split("local A,B,P,D,C=")[0].rsplit("vm.execute",1)[0])
for name in ["service","undercar","running600","chassis"]:
    vm.globals()["shadetree_"+name]=vm.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text(encoding="utf8"))
vm.execute("""
local A,B,D,C,U,R,H=shadetree_assembly,shadetree_bay1000,shadetree_delivery170,shadetree_clock600,shadetree_undercar,shadetree_running600,shadetree_chassis
local P=dofile("mod/lua/common/shadetreeBarstow240.lua")
local d=A.new()
d.business={cash=25000,economy=true,journal={},time600={minute=1000,pace=1}}
d.service={stage="vehicle"}
local S={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={},underTargets={},objects={},loft130=true,rear1000=true}
assert(not S.inspect105)
shadetree_workshop={input800=function() return S end}
function quatFromEuler() return Q end
quatFromDir=quatFromEuler
H.hubs=function()return {} end
local c=U.ensure(d)
local r=R.ensure(d)
B.bag120(d)
local function reload()
 d=reload_save(d);S.data=d;c=d.business.car500;r=d.vehicle600.running
 assert(U.valid(d),"wheel inventory invalid")
 assert(R.valid(d),"tire inventory invalid")
 assert(D.valid(d),"delivery invalid")
 assert(B.valid(d),"bay invalid")
end
local function act(k,n) local ok,m=U.use(S,k,n);assert(ok,tostring(k).." "..tostring(m)) end
local function turn(k,n)
 local t=shadetree_tools1000
 assert(t.select(d,"combo","3/4"))
 for tick=1,(n<0 and 6 or 4) do act(k,n) end
 if n>0 then assert(t.select(d,"torque","3/4",110));act(k,n) end
end
local function position()
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
end
local function fit(k)
 position()
 look(assert(S.underTargets[k]))
 local ok,m=B.act(S,"use",0,function()end)
 assert(ok,k.." "..tostring(m))
end
local function buy(key,trade)
 local ok,msg=U.wheelBuy500(d,key,trade)
 assert(ok,msg)
end
local function page(f) return U.wheelPage500(d,f) end
local function unique(f)
 local q=page(f)
 assert(q.total==1,tostring(q.total))
 return q.rows[1]
end
local seen,count,options={},0,{}
local data=dofile("mod/lua/common/shadetreeWheelData500.lua")
for _,v in ipairs(data.tires) do options[v[2]]=v[3] end
local root={children={barstow_transmission={},barstow_differential_R={},wheel_F_5={},wheel_R_5={}}}
local config={partsTree=root}
-- Parked whitewalls, two completed drag wheels and a loose driveshaft.
do
 local project=reload_save(d)
 local car=project.business.car500
 local live=reload_save(config)
 assert(H.configure(live,car,project))
 local stock=live.partsTree.children
 local front,diff=stock.wheel_F_5.chosenPartName,stock.barstow_differential_R.chosenPartName
 car.managed,car.shaft,car.diff,car.ratio=true,0,4,390
 car.wheels={1,1,4,4}
 project.vehicle600.running.fit={t34=1,t44=1}
 local speed,spawns,cut=0,0,false
 local copy,encode,ready,manager=deepcopy,serialize,shadetree_installed.ready,core_vehicle_manager
 deepcopy=reload_save
 serialize=function(t)
  if t.partsTree then return t end
  assert(t.shaft==0 and t.wheels[3]==4 and t.wheels[4]==4)
  return "{shaft=0}"
 end
 shadetree_installed.ready=function()return true end
 core_vehicle_manager={getVehicleData=function() return {config=live} end}
 local v={getID=function()return 42 end,getVelocity=function()return vec3(speed,0,0) end}
 function v:respawn(t) live=t;spawns=spawns+1 end
 function v:queueLuaCommand(cmd) cut=cmd:find("stgChassis.set({shaft=0})",1,true) end
 assert(U.blocked(project) and not U.blocked(project,"ignition"))
 speed=1;assert(not H.fit(v,project));speed=0
 car.lugs[3]=4;assert(not H.fit(v,project));car.lugs[3]=5
 car.wheels[4]=1;assert(not H.fit(v,project));car.wheels[4]=4
 car.gearbox=0;assert(not H.fit(v,project));car.gearbox=1
 assert(H.fit(v,project) and cut and spawns==1)
 local now=live.partsTree.children
 local spec=P.parts(project,3,4)
 assert(now.wheel_R_5.chosenPartName==spec.wheel and now.wheel_R_5.children[spec.tireSlot].chosenPartName==spec.tire)
 assert(now.wheel_F_5.chosenPartName==front and now.barstow_differential_R.chosenPartName==diff)
 assert(not H.fit(v,project) and spawns==1 and U.blocked(project))
 car.shaft=1
 assert(not U.blocked(project) and H.fit(v,project) and spawns==2)
 assert(live.partsTree.children.barstow_differential_R.chosenPartName~=diff)
 assert(not H.fit(v,project) and spawns==2)
 deepcopy,serialize,shadetree_installed.ready,core_vehicle_manager=copy,encode,ready,manager
end
for _,a in ipairs(P.rims) do
 local i=a.corner
 assert(not seen[a.part] and a.dae and a.scale[1])
 seen[a.part]=true
 for _,t in ipairs(a.options) do
  count=count+1
  assert(P.service500[t.service] and t.dae and t.radius>0 and t.halfWidth>0)
  assert(a.byId[t.id]==t and options[t.part]==a.slot)
  r.fit[P.wheel(i,a.id)]=t.id
  c.wheels[i]=a.id
  local spec=P.parts(d,i,a.id)
  assert(spec.wheel==a.part and spec.tire==t.part and spec.tireSlot==a.slot)
  assert(R.wheelModel(d,i,a.id)==t.service)
  r.fit[P.wheel(i+1,a.id)]=t.id
  local rhs=R.wheelModel(d,i+1,a.id)
  local service=assert(P.service500[rhs])
  assert(service.rim.mesh==a.right and service.tire.tread==t.right)
  assert(B.validWheel500({model=rhs,wheel2302=(i==1 and "front" or "rear")..a.id}))
  r.fit[P.wheel(i+1,a.id)]=nil
  assert(H.configure(config,c,d))
  local w=root.children[spec.wheelSlot]
  assert(w.chosenPartName==a.part and w.children[spec.tireSlot].chosenPartName==t.part)
  assert(not H.configure(config,c,d))
 end
 c.wheels[i]=1
 r.fit[P.wheel(i,a.id)]=nil
end
assert(count==7879 and #P.rims==886 and page({showAll=true}).total==count)
local restricted=page({})
local mounted=U.wheelBuy500(d,"Pair_2_front1_1",nil,true)
-- The pair on the car cannot be ordered twice. It says what to do instead.
assert(mounted and mounted.wheel500.mode=="Pair" and mounted.price==0 and not mounted.used500 and mounted.tip:find("take both off the car",1,true))
do
 local had=d.business.cash
 U.wheelBuy500(d,"Pair_2_front1_1");U.wheelBuy500(d,"Pair_2_front1_2")
 assert(d.business.cash==had and not (d.delivery170 and #d.delivery170.orders>0) and c.owned.front1)
 assert(not U.wheelBuy500(d,"Tires_2_front1_1",nil,true) and page({mode="Tires"}).rows[1].wheel500.mode=="Pair")
end
assert(restricted.total<count and #restricted.rows==18 and #restricted.filterOptions.rim>80)
local final=page({showAll=true,limit=100,page=9999})
assert(final.page==final.pages and #final.rows==count%100)
local large=page({showAll=true,query="crawler"})
assert(large.total>0 and large.rows[1].wheel500.oversize and large.rows[1].tip:find("clearance"))
assert(not U.wheelBuy500(d,"Pair_2_front123456_1"))
local all={side="Both",rim="Okudai PR02",size="17x8",finish="Gold",tire="225/45R17 Race"}
local row=unique(all)
assert(row.used500 and row.wheel500.side=="Both")
local grouped=page({side="Both",grouped=true,rim="Okudai PR02",size="17x8",finish="Gold"})
assert(grouped.total==1 and #grouped.rows[1].tires500>1)
local before=d.business.cash
local ship=D.shipWheels
local attempts=0
D.shipWheels=function(...)
 attempts=attempts+1
 if attempts==2 then error("simulate rear delivery failure") end
 return ship(...)
end
assert(not U.wheelBuy500(d,row.key500,"used") and d.business.cash==before and not d.delivery170 and attempts==2)
D.shipWheels=ship
d.business.cash=0
assert(not U.wheelBuy500(d,row.key500) and not d.delivery170)
d.business.cash=before
buy(row.key500,"used")
assert(#d.delivery170.orders==2 and d.business.cash==before-row.used500)
assert(not U.wheelBuy500(d,row.key500))
local charged=d.business.cash
assert(not U.wheelBuy500(d,row.key500,"used") and #d.delivery170.orders==2 and d.business.cash==charged)
local id=c.staged.front
assert(id>6 and c.staged.rear==id)
reload()
assert(C.skip(d,40/60) and D.update(S) and #d.delivery170.orders==0)
reload()
assert(U.toggle(S));S.under.lift="jack";S.under.stands=true
local function take(sku)
 local id
 for key,v in pairs(d.bay1000.items) do
  if v.wheel2302==sku and (not id or v.z>d.bay1000.items[id].z) then id=key end
 end
 local obj=d.bay1000.items[assert(id)]
 assert(obj.w>.60 and obj.h>.18 and obj.model:match("^r6mountX"))
 position()
 look(vec3(obj.x,obj.y,obj.z+obj.h))
 act(U.target(S,eye,f))
 assert(S.grip10==id)
end
for i=1,4 do
 local k=i<=2 and "front" or "rear"
 for j=1,5 do turn("lug"..i.."_"..j,-1) end
 act("wheel"..i)
 -- No rack comes out for a wheel in the hands. It goes on the floor.
 position();assert(not S.underTargets["rack_"..k] and not S.objects.shelf)
 -- The delivered pair could go back. The pair with a wheel in hand, or on the car, cannot.
 local n=page({mode="Sell",side=i<=2 and "Front" or "Rear"}).total;assert(n==i%2,i.." "..n)
 -- Any clear stretch of floor will do.
 local down,why
 for y=-6.5,4,.5 do for _,x in ipairs({-2.9,2.9}) do
  if not down then look(vec3(x,y,0));down,why=B.act(S,"use",0,function()end) end
 end end
 assert(down and not S.grip10,tostring(why))
 take(k..id)
 fit("wheel"..i)
 assert(c.wheels[i]==id and c.wear[i]==35)
 for j=1,5 do turn("lug"..i.."_"..j,1) end
 reload()
end
assert(not U.fault(d))
for i=1,4 do assert(R.packet(d).compound[i]==6) end
local trade=page({mode="Sell",side="Front"})
assert(trade.total==1)
-- One folded rim drops its half of the pair to the scrap price. Two bring
-- scrap money only. Scrapped by hand, the good mate still sells alone.
do
 local whole,pieces=trade.rows[1].sell500,{}
 for _,v in pairs(d.bay1000.items) do if v.wheel2302=="front1" then pieces[#pieces+1]=v end end
 assert(#pieces==2)
 pieces[1].hurt180=80
 local one=page({mode="Sell",side="Front"}).rows[1].sell500
 assert(one==math.floor(whole/2)+6,one)
 pieces[2].hurt180=70;assert(page({mode="Sell",side="Front"}).rows[1].sell500==12)
 pieces[2].hurt180=nil
 local before=reload_save(d)
 local bad;for id,v in pairs(d.bay1000.items) do if v==pieces[1] then bad=id end end
 assert(U.scrapWheel170(d,pieces[1],true)==6);d.bay1000.items[bad]=nil
 local left=page({mode="Sell",side="Front"})
 assert(left.total==1 and left.rows[1].sell500>0 and left.rows[1].sell500<=whole/2+1)
 local had=d.business.cash
 buy(left.rows[1].key500)
 assert(d.business.cash==had+left.rows[1].sell500 and not c.owned.front1 and not (c.single094 and c.single094.front1))
 for _,v in pairs(d.bay1000.items) do assert(v.wheel2302~="front1") end
 d=before;for _,v in pairs(d.bay1000.items) do v.hurt180=nil end
 reload()
 trade=page({mode="Sell",side="Front"})
end
-- Fresh tires on a rim the player has: the old pair goes back in the same
-- order. A failed delivery leaves the old pair, its wear and the cash alone.
do
 local before=reload_save(d)
 local own=c.owned.front1 and trade.rows[1].sell500
 local new=U.wheelBuy500(d,"Pair_2_front1_2",nil,true)
 local list=U.wheelBuy500(before,"Pair_2_front1_2",nil,true)
 assert(new.price>0 and new.price==list.price and new.tip:find("$"..own,1,true) and not new.sell500,new.tip)
 local both=U.wheelBuy500(d,"Pair_4_front1_1",nil,true)
 assert(both and both.price>new.price,both and both.tip)
 r.edge068=r.edge068 or {};r.edge068.t11=-20;c.used.t11=60
 local worn=U.wheelBuy500(d,"Pair_2_front1_2",nil,true)
 assert(worn.price>new.price)
 local cash=d.business.cash
 local function loose() local n=0;for _,v in pairs(d.bay1000.items) do if v.wheel2302=="front1" then n=n+1 end end;return n end
 assert(loose()==2)
 D.shipWheels=function() error("simulate delivery failure") end
 assert(not U.wheelBuy500(d,"Pair_2_front1_2"))
 D.shipWheels=ship
 assert(d.business.cash==cash and loose()==2 and c.owned.front1 and c.used.t11==60 and r.edge068.t11==-20 and r.fit.t11~=2)
 buy("Pair_2_front1_2")
 assert(d.business.cash==cash-worn.price and loose()==0 and c.owned.front1 and r.fit.t11==2 and r.fit.t21==2 and not c.used.t11 and not r.edge068.t11)
 assert(#d.delivery170.orders==1 and #d.delivery170.orders[1].pieces==2)
 -- Nothing to hand over while the new pair is on the way.
 assert(U.wheelBuy500(d,"Pair_2_front1_1",nil,true).price==0)
 reload()
 d.business.cash=d.business.cash+1;assert(C.skip(d,40/60) and D.update(S));reload()
 assert(loose()==2 and U.wheelBuy500(d,"Pair_2_front1_1",nil,true).price>0)
 -- Used wheels take the old pair in as well.
 local used=U.wheelBuy500(d,"Pair_2_front1_1",nil,true).used500
 if used then local had=d.business.cash;buy("Pair_2_front1_1","used");assert(d.business.cash==had-used and c.used.t11==35) end
 d=before;reload()
 trade=page({mode="Sell",side="Front"})
end
local sale=trade.rows[1]
local cash=d.business.cash
buy(sale.key500)
for _,v in pairs(d.bay1000.items) do assert(v.wheel2302~="front1") end
assert(d.business.cash==cash+sale.sell500 and not c.owned.front1 and not U.wheelBuy500(d,sale.key500))
reload()
r.edge068={["t1"..id]=-55}
-- Loose tires are gone. New ones an older save still holds are paid back once,
-- worn ones stay to be scrapped.
local T=dofile("mod/lua/common/stgTire090.lua")
local key=P.rubber500(1,id);local first=P.rim500(1,id).options[1].id
local function tire(wear,tag) local v=B.item120("r6tire","Front / test");v.material,v.tire090="rubber",{key=key,choice=first,wear=wear,tag=tag};v.x,v.y,v.z=2,-9,.3;return v end
d.bay1000.items.newTire,d.bay1000.items.oldTire=tire(0,"new-1"),tire(36,"old-1")
r.stock[key..first]=2
d.business.economy=true
local had=d.business.cash
assert(U.migrateWheels(d) and not next(r.stock) and #d.delivery170.orders==0)
assert(not d.bay1000.items.newTire and d.bay1000.items.oldTire and d.business.cash>had+60 and d.business.cash<had+400)
assert(d.business.journal[1].name=="Loose tires returned (3)")
had=d.business.cash;U.migrateWheels(d);assert(d.business.cash==had,"paid twice")
d.bay1000.items.oldTire=nil
r.fit["t1"..id]=999999999;assert(not R.valid(d))
print("PASS",count,"wheel/tire slots, native assignment, stock-size filters, four-wheel purchase, used wear, pallet, 4 hubs, 20 lugs, sale and loose tire refund")
""")

