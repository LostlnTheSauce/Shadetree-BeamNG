"""All legacy rebuild SKUs, carrier transfers, worn ID, old stock and stale checks."""
from pathlib import Path
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute(Path("tests/ana510.lua").read_text().split('local x=assert(K.project(d))')[0]+"""
local P,R=shadetree_parts,shadetree_parts.repair510
local function check(d)
 assert(P.valid(d.parts),"parts")
 assert(V.valid(d),"delivery")
 assert(B.valid(d),"bay")
 assert(A.valid(d),"assembly")
end
B.prepare(d)
local b=d.business
b.cash=5000
local aliases={}
for _,r in ipairs(L.market(d)) do
 if r.repair510 then aliases[r.slot]=r end
end
local count=P.productCount
assert(count>=25)
-- 22 was a loose radiator core. Radiators are sold complete now.
assert(not aliases[22] and not L.order(d,{repair510=true,slot=22}))
for i=1,count do assert(i==22 or aliases[i],i) end
local paid=0
local n=0
for i=1,count do if i~=22 then
 n=n+1
 local r=aliases[i]
 assert(r.action=='Order',r.action)
 assert(L.order(d,r))
 paid=paid+r.price
 local o=d.delivery170.orders[n]
 assert(o and #o.pieces==((i==5 or i==7) and 2 or 1),i)
 for _,v in ipairs(o.pieces) do
  assert(v.item.repair510.sku==i and v.item.repair510.w==0 and shadetree_bounds1000[v.item.model],v.item.model)
 end
 assert((d.parts.stock["s"..i] or 0)==0)
 assert(not P.before(d,({"piston","rodCap","valve","valve","spring","plug","lifter","chain","crank","pump","gasket"})[i],1))
end end
count=n
assert(b.cash==5000-paid)
check(d)
local x=assert(K.project(d))
B.prepare(x)
assert(#x.delivery170.orders==count)
assert(L.order(d,aliases[2]))
assert(K.commit(d,x))
assert(#d.delivery170.orders==count+1)
assert(K.commit(d,x))
assert(#d.delivery170.orders==count+1)
check(d)
d=reload_save(d)
local p=d.parts
p.stock.s7=1
p.used[1]={sku=3,slot=35,tag="old-intake",w=88}
p.selected.s3=1
d.bins={stock={s6=1},used={},selected={},tags={},next=1}
B.prepare(d)
assert(#d.delivery170.orders==count+4 and #p.used==0 and p.stock.s7==0 and d.bins.stock.s6==0)
B.prepare(d)
assert(#d.delivery170.orders==count+4)
check(d)
local o=d.delivery170.orders[count+3]
assert(o.pieces[1].item.repair510.tag=="old-intake")
local S={data=d,rear1000=true,centre=vec3(0,0,0),rot=quatFromEuler(0,0,0)}
for _,v in ipairs(d.delivery170.orders) do v.at=0 end
V.update(S);check(d)
assert(V.act(S,o.box,"scroll",-1))
assert(V.act(S,o.box,"use",0))
local item=d.bay1000.items[S.grip10]
assert(item.repair510.used and item.repair510.w==88)
assert(R.recycle(S,item) and S.grip10)
assert(R.recycle(S,item) and not S.grip10)
check(d)
local stand=assert(K.project(d))
check(stand)
local newkey=B.key170(stand.bay1000)
assert(not stand.bay1000.items[newkey])
assert(K.commit(d,stand));check(d)
local good=d.delivery170.orders[1].pieces[1].item.repair510
good.w=101
assert(not V.valid(d))
good.w=0
check(d)
print('PASS '..count..' SKUs, $'..paid..', stand orders, partial legacy stock and tag migration, pallet, scrap, bay key stability and save validation')
""")
