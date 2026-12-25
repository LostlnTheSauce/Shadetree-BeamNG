"""Oil filters move through freight, block, hand, loose media, returns and diagnostics."""
from pathlib import Path
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.globals().shadetree_dipstick130=vm.execute((src/"dipstick130.lua").read_text())
vm.execute(Path("tests/ana510.lua").read_text().split("local x=assert(K.project(d))")[0]+r"""
B.prepare(d);b.cash=60000
function getCurrentLevelIdentifier() return "west_coast_usa" end
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local S={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),rot=quatFromEuler(0,0,0),objects={},pos={},loft130=true,ready1000=true,rear1000=true}
local p,f=vec3(0,0,.6),vec3(0,0,-1)
local eye=p-f*.5
S.maintenanceTargets={drain=vec3(.2,0,.4),filter=p,petcock=vec3(0,.5,.45)}
local function check()
 assert(V.valid(d),"orders")
 assert(B.valid(d),"bay")
 assert(A.valid(d),"assembly")
 d=reload_save(d);S.data=d
end
local O=M.oil090
local scratch=assert(shadetree_scenarios.build(10))
local serial
for n=1,2 do
 B.prepare(scratch)
 local count=0
 for id,v in pairs(scratch.bay1000.items) do
  if v.model=="oilFilter" then
   count=count+1
   assert(not v.minor and v.part090.kind=="oilCan")
   assert(not serial or serial==v.part090.serial)
   serial=v.part090.serial
  end
 end
 assert(count==1 and scratch.bottom.filterGone090)
 assert(A.valid(scratch))
end
local spare=dofile("mod/lua/common/stgFreight090.lua")
local fluid=dofile("mod/lua/common/stgFluid057.lua")
local function remove()
 assert(not O.act(S,0))
 for i=1,3 do assert(O.act(S,-1)) end
 assert(not O.act(S,-1))
 assert(O.act(S,0))
 assert(S.grip10 and not d.bottom.filter and d.bottom.filterGone090)
 check()
 return d.bay1000.items[S.grip10]
end
local function install(o)
 assert(O.bay(S,o,eye,f,true))
 assert(not S.grip10 and d.bottom.filterTurns090==0)
 for i=1,3 do assert(O.act(S,1)) end
 assert(not O.act(S,1))
 check()
end
d.bottom.filter=true;d.bottom.oil=5
local st=fluid.sync(d)
st.t=.91;st.w=.8
local o=remove()
local serial=o.part090.serial
assert(o.part090.sample.t==.91 and not d.fluid057.used and d.bottom.oil==4.75)
assert(not O.act(S,0))
install(o)
assert(d.fluid057.t==.91 and d.bottom.oil090.serial==serial)
o=remove()
assert(d.bottom.oil==4.75 and o.part090.serial==serial)
local id=S.grip10
local k="pleats090_"..id
assert(not O.cut(S,k))
S.grip10=nil
assert(not O.act(S,0))
local t={}
O.targets(S,t)
assert(t[k] and O.cut(S,k))
assert(not O.cut(S,k))
check()
o=d.bay1000.items[id]
S.grip10=id
assert(not O.bay(S,o,eye,f,true))
local seen={}
assert(O.loose(id,o,p,S.rot,function(i,m) seen[m]=true end))
assert(seen.fluid057FilterCut and seen.fluid057PleatsCopper and seen.fluid057PleatsMilky)
local a=V.origin
local e=vec3(a.x,a.y,a.z+.7)
S.inspect105=true
assert(O.bay(S,o,e,f,true) and S.grip10)
assert(O.bay(S,o,e,f,true) and not S.grip10)
S.inspect105=nil
local cash=d.business.cash
for i,r in ipairs(spare.rows(d)) do
 if r.name=="Spin-on oil filter" then assert(spare.buy(d,i)) end
end
assert(d.business.cash==cash-8)
check()
local order=d.delivery170.orders[1]
assert(V.hold514(d,order.id));assert(V.load510(d,order.id))
assert(V.unload510(nil,d,order.box))
assert(V.act(S,order.box,"scroll",-1))
assert(V.act(S,order.box,"use",0))
local fresh=d.bay1000.items[S.grip10]
assert(fresh.part090.serial~=serial)
install(fresh)
assert(d.fluid057.t==0 and not d.bottom.oil090.refund)
fluid.run(d,2,900)
S.basinBase070=vec3(0,0,0)
o=remove()
assert(d.bottom.oil==4.5 and d.fluid057.pool and d.fluid057.pool.q==.25)
print("PASS physical oil can, wet and dry removal, idempotent cuts, media, order & pickup, spill versus basin")
""")
