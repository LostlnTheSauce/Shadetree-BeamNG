"""1.0.0 loose minor parts. M.part maps service, surgery, shortblock and spark ids to a bounds mesh,
label, fitted state and scene keys; excluded and malformed ids return nil, state flips across an
act, and M.valid rejects fitted, unknown or duplicate minors. Run from the project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
for k in ('bounds1000','bottom','minors1000'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local B,N,G=shadetree_bottom,shadetree_minors1000,shadetree_bounds1000
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local function engine()
 return {bottom=B.new("353"),
  top={head={1,1},cam=1,offset=0,belt=true,pump=true,balancer=true,cover=true,seal=true,chain=true,camgear=true,crankgear=true,
   gasket={true,true},exhaust={true,true},valve=fill(16,true),spring=fill(16,true),bolt=fill(16,3),stock={}},
  service={stage="stand",index=0,covers={true,true},rockers=fill(16,true),rods=fill(16,true),lifters=fill(16,true),
   bolts=fill(8,3),torque=fill(16,3),mounts={3,3},links={}},
  spark={dist=true,cap=true,rotor=true,coil=true,timing=10,plugs=fill(8,true),wires={1,2,3,4,5,6,7,8}}}
end
local function has(t,x) for _,v in ipairs(t) do if v==x then return true end end return false end
local d=engine()
local ids={
 service={"cover1","cover2","rocker1","rocker16","rod5","lifter9"},
 surgery={"belt","pump","balancer","cover","seal","chain","camgear","crankgear","gasket1","gasket2","exhaust1","exhaust2","valve1","valve16","spring8"},
 shortblock={"pan","panSeal","filter","pump","pickup","flywheel","frontSeal","rearSeal","main1","main5","rodCap1","rodCap8"},
 spark={"dist","cap","rotor","coil","plug1","plug8"}}
for kind,list in pairs(ids) do
 for _,id in ipairs(list) do
  local p=N.part(d,kind,id)
  assert(p and p.on==true,kind.." "..id)
  assert(G[p.model],"bounds for "..p.model)
  assert(type(p.label)=="string" and #p.label>0 and type(p.hide)=="table" and #p.hide>0)
 end
end
-- Scene keys follow each module's spawn names.
assert(N.part(d,"service","rocker3").hide[1]=="svc_rocker3" and has(N.part(d,"service","rocker3").hide,"svc_pivot3"))
local c=N.part(d,"service","cover2").hide
assert(c[1]=="svc_cover2" and has(c,"svc_bolt5") and has(c,"svc_bolt8") and not has(c,"svc_bolt4"))
assert(N.part(d,"surgery","spring4").hide[1]=="svc_spring4" and N.part(d,"surgery","valve4").hide[1]=="top_valve4")
assert(N.part(d,"surgery","pump").model=="waterPump" and N.part(d,"shortblock","pump").model=="oilPump")
assert(has(N.part(d,"surgery","exhaust1").hide,"top_auxIron1") and N.part(d,"surgery","exhaust1").model=="header")
assert(N.part(d,"shortblock","main2").hide[1]=="bt_main2" and N.part(d,"shortblock","rodCap3").model=="rodCap")
assert(N.part(d,"spark","plug2").hide[1]=="plug2" and N.part(d,"spark","cap").model=="cap")
-- Accessory headers pick the banked mesh.
shadetree_accessories={header=function(e,i) return "auxLong","Long tube" end}
assert(N.part(d,"surgery","exhaust1").model=="auxLongLeft" and N.part(d,"surgery","exhaust2").model=="auxLong")
assert(N.part(d,"surgery","exhaust2").label=="Long tube bank 2")
shadetree_accessories=nil
-- Handled elsewhere or malformed.
for _,q in ipairs({{"surgery","cam"},{"surgery","head1"},{"shortblock","crank"},{"shortblock","piston1"},{"spark","wire1"},
 {"spark","timing"},{"service","bolt1"},{"service","mount1"},{"shortblock","panBolt1"},{"shortblock","rodBolt1"},
 {"service","rocker17"},{"service","rocker0"},{"service","rocker03"},{"service","cover3"},{"shortblock","main6"},
 {"spark","plug9"},{"surgery","gasket3"},{"bogus","cover1"},{"service",7}}) do
 assert(N.part(d,q[1],q[2])==nil,tostring(q[1]).." "..tostring(q[2]))
end
assert(N.part(nil,"spark","dist")==nil and N.part({},"spark","dist")==nil and N.part({},"shortblock","pan")==nil)
-- Before / after a real act.
assert(N.part(d,"shortblock","filter").on)
assert(B.act(d,"filter",0))
assert(N.part(d,"shortblock","filter").on==false)
-- valid: old saves, off parts, fitted parts, duplicates, unknown.
assert(N.valid(d) and N.valid({}))
d.bay1000={items={},next=1,equipped={},turned={}}
assert(N.valid(d))
d.bay1000.items.a={model="oilFilter",minor={kind="shortblock",id="filter"}}
d.bay1000.items.b={model="carb"}
assert(N.valid(d))
d.bay1000.items.c={model="oilFilter",minor={kind="shortblock",id="filter"}}
assert(not N.valid(d),"duplicate")
d.bay1000.items.c=nil
d.bay1000.items.e={model="plug",minor={kind="spark",id="plug1"}}
assert(not N.valid(d),"fitted part")
d.spark.plugs[1]=false
assert(N.valid(d))
d.bay1000.items.f={model="camshaft",minor={kind="surgery",id="cam"}}
assert(not N.valid(d),"unhandled")
d.bay1000.items.f={minor="filter"}
assert(not N.valid(d),"malformed")
print("PASS minors1000 lookup, scene keys, act comparison and validation")
""")
