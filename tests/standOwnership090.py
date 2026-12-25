"""Physical takeoffs stay with their own ticket. Spare stock follows the shop."""
from pathlib import Path
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute(Path("tests/ana510.lua").read_text().split("local function checkCylinder(z)")[0]+r"""
local R=shadetree_parts.repair510
local F=dofile("mod/lua/common/stgFreight090.lua")
local O=M.oil090
local serial=x.serial
hit("spark","wire3")
assert(T.select(x,"spark"))
for i=1,3 do hit("spark","plug3",-1) end
local customer=remove("spark","plug3")
assert(R.owner090(x,customer)==serial)
assert(not R.recycle(S,customer))
checkpoint("original plug on floor")
S.maintenanceTargets={filter=vec3(0,0,.5)}
S.bare10=true
for n=1,3 do assert(O.act(S,-1)) end
assert(O.act(S,0))
local filter=x.bay1000.items[S.grip10]
assert(R.owner090(x,filter)==serial)
eye=S.rot*vec3(1.9,.35,1.35)
f=vec3(0,0,-1)
assert(use())
checkpoint("original oil can")
function getCurrentLevelIdentifier() return "west_coast_usa" end
local paid
for _,r in ipairs(L.market(x)) do
 if r.spare090 and r.name:find("Spark plug") then
  local cash=x.business.cash
  assert(L.order(x,r))
  assert(x.business.cash==cash-r.price)
  local order=x.delivery170.orders[1]
  assert(V.hold514(x,order.id))
  assert(V.load510(x,order.id))
  assert(V.unload510(nil,x,order.box))
  assert(V.act(S,order.box,"scroll",-1))
  assert(V.act(S,order.box,"use",0))
  paid=x.bay1000.items[S.grip10].repair510.tag
  assert(not R.owner090(x,x.bay1000.items[S.grip10]))
  eye=S.rot*vec3(2.48,.35,1.35)
  assert(use())
  break
 end
end
assert(paid)
checkpoint("paid plug and open freight")
local function find(x,tag)
 for id,v in pairs(x.bay1000.items) do
  local p=v.repair510 or v.part090
  if p and p.tag==tag then return id,v end
 end
end
for _,holding in ipairs({"customer","paid"}) do
 local base=reload_save(d)
 local id,v=find(base,customer.repair510.tag)
 local spare,w=find(base,paid)
 assert(id and spare and find(base,filter.part090.tag))
 local scene={data=base,grip10=id,core510=v}
 assert(not R.fit(scene,v,{kind="spark",id="plug3"}))
 local svc=base.business.service600
 base.business.service600={job={n=17}}
 assert(not F.match(scene,"plug",3))
 scene.grip10=spare
 assert(F.match(scene,"plug",3))
 base.business.service600=svc
 scene.grip10=holding=="customer" and id or spare
 assert(shadetree_parts.releaseCustomer(base,base.rack[1],scene))
 assert(not find(base,customer.repair510.tag) and not find(base,filter.part090.tag))
 assert(find(base,paid)==spare and base.bay1000.items[spare]==w)
 assert(not scene.core510 and scene.dirtyBench1000)
 assert(holding=="customer" and not scene.grip10 or holding=="paid" and scene.grip10==spare)
 assert(#base.delivery170.orders[1].pieces==7)
 assert(A.valid(base) and A.valid(reload_save(base)))
end
print("PASS stand isolation / customer plug and oil filter collected / paid hand and seven boxed plugs retained")
""")
