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
local sale=trade.rows[1]
local cash=d.business.cash
buy(sale.key500)
for _,v in pairs(d.bay1000.items) do assert(v.wheel2302~="front1") end
assert(d.business.cash==cash+sale.sell500 and not c.owned.front1 and not U.wheelBuy500(d,sale.key500))
reload()
local new=unique({mode="Tires",side="Front",size="17x8",rim="Okudai PR02",finish="Gold",tire="225/40R17 Drift"})
r.edge068={["t1"..id]=-55}
buy(new.key500)
assert(#d.delivery170.orders==1 and #d.delivery170.orders[1].pieces==2 and not next(r.stock))
local chargeBefore=d.business.cash
assert(not U.wheelBuy500(d,new.key500) and d.business.cash==chargeBefore and #d.delivery170.orders==1)
reload()
assert(C.skip(d,40/60) and D.update(S) and #d.delivery170.orders==0)
local function bring()
 local x
 for k,v in pairs(d.bay1000.items) do
  if v.tire090 and v.tire090.wear==0 and v.y < -9 and (not x or v.z>x.z) then x=v end
 end
 assert(x)
 look(vec3(x.x,x.y,x.z+x.h))
 assert(B.act(S,"use",0,function()end) and S.grip10)
 look(vec3(2.9,-6.15,0))
 local ok,msg=B.act(S,"use",0,function()end)
 assert(ok and not S.grip10,tostring(msg))
 reload()
end
for i=1,2 do
 bring()
 for j=1,5 do turn("lug"..i.."_"..j,-1) end
 act("wheel"..i)
 if i==1 then
  fit("run_changer")
  act("run_changer");act("run_changer");act("run_balance");act("run_balance")
 else fit("run_counter") end
 assert(S.under.balanced==i)
 local old=0
 for _,v in pairs(d.bay1000.items) do if v.tire090 and v.tire090.wear==35 then old=old+1;if i==1 then assert(v.tire090.edge==-55) end end end
 assert(old==i,"missing old casing")
 local loose=d.bay1000.items[S.under.looseWheel]
 assert(loose.model==R.wheelModel(d,i,id) and loose.wear340==0 and loose.label:find("Drift"))
 reload()
 act("wheel"..i)
 assert(c.wear[i]==0)
 for j=1,5 do turn("lug"..i.."_"..j,1) end
 reload()
 assert(R.packet(d).compound[i]==3)
 if i==1 then assert(U.fault(d):find("tires must match")) end
end
assert(not U.fault(d))
local T=dofile("mod/lua/common/stgTire090.lua")
local a=r.rubber090["t1"..id]
local n={x=T.x+1.4,y=T.y,tire090={key=a.key,choice=a.choice,wear=0}}
local used={x=T.x,y=T.y,tire090={key=a.key,choice=a.choice,wear=36}}
assert(T.near({bay1000={items={near=used,new=n}}},a.key,a.choice)==n)
r.stock[a.key..a.choice]=1
assert(U.migrateWheels(d) and not next(r.stock) and #d.delivery170.orders==1 and #d.delivery170.orders[1].pieces==1)
reload()
r.fit["t1"..id]=999999999;assert(not R.valid(d))
print("PASS",count,"wheel/tire slots, native assignment, stock-size filters, four-wheel purchase, used wear, pallet, 4 hubs, 20 lugs, sale, changer, balance and paid service")
""")

