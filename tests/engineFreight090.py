"""Physical engine orders. Validate pending freight, pickup, ownership and use."""
from pathlib import Path
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute(Path("tests/ana510.lua").read_text().split("local x=assert(K.project(d))")[0]+r"""
local M,C=shadetree_motor700,shadetree_catalog900
B.prepare(d);b.cash=60000
function getCurrentLevelIdentifier() return "west_coast_usa" end
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local S={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),rot=quatFromEuler(0,0,0),objects={},pos={}}
local function check()
 assert(V.valid(d),"orders")
 assert(B.valid(d),"bay")
 assert(A.valid(d),"assembly")
end
local baseline=reload_save(d)
for _,page in ipairs({1,2,6,4,5}) do
 for i,r in ipairs(M.rows(baseline,page)) do
  d=reload_save(baseline);S.data=d;S.grip10=nil;S.carry=nil
  local top,bottom=reload_save(d.top.stock),reload_save(d.bottom.stock)
  local cash=d.business.cash
  local ok,msg=M.buy(d,i,page)
  if page>=4 and page<=5 and i==1 then
   assert(not ok and d.business.cash==cash)
  else
   assert(ok,msg.." "..r.name)
   assert(d.business.cash==cash-r.price,r.name)
   assert(#d.delivery170.orders==1)
   local o=d.delivery170.orders[1]
   assert(not o.box and o.at>0)
   for k,n in ipairs(top) do assert(d.top.stock[k]==n) end
   for k,n in ipairs(bottom) do assert(d.bottom.stock[k]==n) end
   if page==4 or page==5 then
    assert(not C.sync(d) and d.catalog900.carb==1 and d.catalog900.intake==1)
    assert(not M.buy(d,i,page),"duplicate catalog shipment")
    assert(d.business.cash==cash-r.price and #d.delivery170.orders==1)
   end
   assert(#o.pieces==(page==6 and 9 or page==2 and 2 or 1))
   assert(V.hold514(d,o.id));assert(V.load510(d,o.id));check()
   d=reload_save(d);S.data=d;o=d.delivery170.orders[1]
   assert(V.unload510(nil,d,o.box))
   assert(V.act(S,o.box,"scroll",-1))
   local n=#o.pieces
   for j=1,n do
    local u=o.pieces[1].item
    if u.cargo then
     S.hand="busy";assert(not V.act(S,o.box,"use",0));S.hand=nil
     assert(#o.pieces==n-j+1)
    end
    assert(V.act(S,o.box,"use",0));check()
    if page==4 or page==5 then
     assert(u.info.variant==i and d.bay1000.items[S.grip10]==u)
     assert(u.key==(page==4 and "quad" or "dual"))
    else
     assert(S.carry and S.carry.id==u.cargo.sku)
     if page<3 then assert(S.carry.kind==page and d.top.orders[1].blueprint.motor700==i) end
     if page==6 then assert(S.carry.kind==(j==1 and 3 or 4)) end
     S.carry=nil
    end
   end
   assert(#d.delivery170.orders==0)
  end
 end
end
-- Independent freight review. Check both the old business caller and
-- the direct engine API so neither can charge twice or issue free parts.
for i=10,11 do
 local E=shadetree_engineering
 d=reload_save(baseline)
 local price=E.rows(d)[i].price
 d.business.cash=price-1
 local old=d.carry1000
 assert(not E.change(d,i,1) and d.carry1000==old and not (d.delivery170 and d.delivery170.orders[1]))
 d.business.cash=price
 assert(E.change(d,i,1) and d.business.cash==0)
 assert(d.delivery170.orders[1].pieces[1].item.cargo.order.u.blueprint)
 check()
 d=reload_save(baseline)
 local b=d.business
 b.cash=price+50
 assert(shadetree_business.act({tab=18,i=i,d=d},"use",nil,nil,function(ok,msg)return ok,msg end))
 assert(b.cash==50 and #d.delivery170.orders==1)
 check()
end
d=reload_save(baseline)
local rec={{k="cam",sku=1},{k="invalid"}}
assert(not shadetree_carry1000.ship090(d,"Bad",rec))
assert(not rec[1].uid and not rec[2].uid)
local C=shadetree_catalog900
for _,kind in ipairs({"quad","dual"}) do
 d=reload_save(baseline)
 local i=kind=="quad" and 1 or 11
 assert(C.buy(d,i+1))
 local part=d.delivery170.orders[1].pieces[1].item
 local other=reload_save(baseline)
 other.catalog900=nil
 assert(not C.seat090(other,kind,{variant=2}))
 assert(C.seat090(other,kind,part.info,true))
 assert(C.valid(other))
 other.catalog900[kind=="quad" and "carb" or "intake"]=2
 local row=C.rows(other)[i]
 assert(row.price==(kind=="quad" and 350 or 245))
 local cash=other.business.cash
 assert(C.buy(other,i) and other.business.cash==cash-row.price)
 d.delivery170.orders={}
 local paid=C.rows(d)[i+1]
 assert(paid.price and paid.action=="Order")
 d.catalog900.issued090=nil
 local legacy=C.rows(d)[i+1]
 assert(not legacy.price and legacy.action=="Send paid part")
 local old=d.business.cash
 assert(C.buy(d,i+1) and d.business.cash==old)
 d.delivery170.orders={}
 assert(C.rows(d)[i+1].price==paid.price)
 check()
end
print("PASS custom blueprint billing, carry validation, compatibility, legacy claims and stock price")
print("PASS complete engine catalog, cash, duplicate orders, pickup, reload, handoff and blueprints")
""")
