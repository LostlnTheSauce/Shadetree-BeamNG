-- Exercise normal market quoting, checkout, parcel arrival and unpacking.
return function(S,old,sponsored)
 local x=S.data
 local C,L,D=shadetree_career500,shadetree_desk500,shadetree_delivery170
 local cash=x.business.cash
 assert(not S.grip10 and C.sponsor510(x)==sponsored)
 local r
 for _,offering in ipairs(L.market(x)) do
  if offering.name=="Spark plug" then r=offering;break end
 end
 assert(r and r.department=="electric" and r.price==(sponsored and 0 or 6),"Check plug quote")
 local ok,why=L.order(x,r)
 assert(ok,why)
 assert(not C.sponsor510(x))
 if sponsored then
  assert(not L.order(x,r),"Cannot reuse sponsored listing")
  assert(C.guide290(x).objective:find("on order"))
  local west=getCurrentLevelIdentifier
  getCurrentLevelIdentifier=function()return "west_coast_usa" end
  local hold
  for i,row in ipairs(D.rows(x)) do if row.canHold514 then hold=row.id end end
  assert(hold and D.hold514(x,hold))
  assert(C.guide290(x).objective:find("Alder"))
  assert(D.buy(x,1))
  assert(C.guide290(x).objective:find("on order"))
  getCurrentLevelIdentifier=west
 end
 assert(x.business.cash==cash-r.price)
 local box=assert(x.delivery170.orders[#x.delivery170.orders])
 assert(not box.box and not S.grip10)
 assert(shadetree_clock600.skip(x,D.minutes/60))
 assert(D.update(S) and box.box)
 if sponsored then assert(C.guide290(x).looseKey==box.box) end
 assert(D.act(S,box.box,"scroll",-1))
 assert(D.act(S,box.box,"use",0))
 assert(S.grip10 and S.grip10~=old)
 local before=x.bay1000.items[old].repair510
 local after=x.bay1000.items[S.grip10].repair510
 assert(before.sku==6 and before.w>55 and after.sku==6 and after.w==0 and before.tag~=after.tag)
end
