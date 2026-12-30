"""Project the real running-gear, loose item and wet-engine paths without BeamNG."""
from pathlib import Path
from xml.etree import ElementTree as ET
exec(Path("tests/delivery170.py").read_text().split("local A,B,P,D,C=")[0].rsplit("vm.execute",1)[0])
vm.execute('package.path="mod/lua/common/?.lua;"..package.path; extensions={}; function quatFromEuler() return Q end; function quatFromAxisAngle() return Q end')
for key in ("bay1000","undercar","running600","parts120","systems","maintenance"):
    vm.globals()["shadetree_"+key]=vm.execute(Path("mod/lua/ge/extensions/shadetree",key+".lua").read_text())
vm.execute("""
local R,U,B=shadetree_running600,shadetree_undercar,shadetree_bay1000
local W=require("stgServiceWear513")
local d=shadetree_assembly.new()
d.business={cash=10000,journal={}}
d.service={stage="stand"}
local c,r=U.ensure(d),R.ensure(d)
local front=vec3(.13,1.51,.31)
local S={data=d,under={stands=true},centre=vec3(0,0,0),rot=Q,mount=vec3(1,1,1),bench=vec3(0,0,.9),objects={}}
local ctx={front=front,rear=vec3(.13,-1.25,.31),hubs={front+vec3(-.75,0,0),front+vec3(.75,0,0),
  vec3(-.62,-1.25,.31),vec3(.88,-1.25,.31)},t={}}
local drawn={}
ctx.place=function(k,m,p,q) drawn[k]={m,p,q} end
R.position(S,nil,nil,Q,ctx)
for k,v in pairs(drawn) do assert(not W.visual(v[1]),k) end
for _,s in ipairs({"lower1","upper1","tie1","caliper1","cylinder3","leaf3","spring1","disc1","pad1","drum3","shoe3","rearHub3","hub1","shock1","rearShock3","hose1","rearHose3"}) do
 r.wear[s..":1"]=85
end
S.data=reload_save(d)
d=S.data;r=d.vehicle600.running
drawn={}
R.position(S,nil,nil,Q,ctx)
for _,part in ipairs(R.parts) do
 if part.g.wear then
  local k=part.slot
  local a=assert(drawn["running_"..k],k)
  local b=drawn["wear513_"..k]
  if part.i%2==0 then assert(not b and not W.visual(a[1]),k)
  elseif b then assert(not a[1]:find("_c%d$") and W.visual(b[1]) and a[2]==b[2] and a[3]==b[3],k)
  else assert(W.visual(a[1]) or a[1]:find("_c[34]$"),k) end
 end
end
local locations={}
local function spawn(k,m) S.objects[k]=m end
local function move(k,p,q) locations[k]=p end
scenetree={findObjectById=function() return nil end}
local bag=B.bag120(d)
S.fixtures1000Targets={};S.benchTime10=1
local function put(model,key,id,k)
 local o=B.item120(model,k)
 o.run500,o.drive240=key,"run_"..k
 o.x,o.y,o.z,o.yaw=0,0,0,0
 bag.items[id]=o
end
r.parts.pad1=0
put("r6pad1","pad1",1,"pad1")
put("r50_disc","disc1",2,"disc1")
put("r6pad2","pad1",3,"pad2")
r.fresh["disc1:1"]=true
B.position(S,spawn,move)
assert(S.objects.part1_br90pad1W and S.objects.part1_br90pad2W and S.objects.part2=="r50_disc")
assert(S.objects.part3_br90pad1N2 and S.objects.part3_br90pad2N2)
assert(locations.part1_br90pad1W==locations.part1_br90pad2W)
assert(not S.objects.wear513_2_wear513Solid)
r.parts.disc1=0;r.fresh["disc1:1"]=nil
S.grip10=2;look(vec3(1,1,1))
B.position(S,spawn,move)
assert(S.objects.part2_r50_disc and S.objects.wear513_2_wear513Solid)
assert(locations.part2_r50_disc==locations.wear513_2_wear513Solid)
function quatFromDir() return Q end
local function near(k,n)
 assert(math.abs((locations[k]-eye):dot(f)-n)<.002,k)
end
S.inspect105=true
B.position(S,spawn,move)
near("part2_r50_disc",.45)
assert(locations.part2_r50_disc==locations.wear513_2_wear513Solid)
S.grip10=1
B.position(S,spawn,move)
near("part1_br90pad1W",.22)
near("part1_br90pad2W",.22)
S.grip10=2;S.inspect105=false
r.wear["disc1:1"]=0
B.position(S,spawn,move)
assert(not S.objects.wear513_2_wear513Solid and S.objects.part2=="r50_disc")
d.bottom={crank=true,pan=true,frontSeal=false,rearSeal=false,oil=0}
d.top={cover=true,seal=false}
W.seep(S,spawn,move,Q);assert(not S.objects.wear513Covered)
d.bottom.oil=3
W.seep(S,spawn,move,Q)
assert(locations.wear513Covered.z>0 and locations.wear513Rear.z>0 and locations.wear513Timing.z>0)
d.top.cover=false
W.seep(S,spawn,move,Q)
assert(locations.wear513Covered.z<0 and locations.wear513Front.z>0 and locations.wear513Timing.z<0)
d.bottom.rearSeal=true;d.bottom.frontSeal=true
W.seep(S,spawn,move,Q)
assert(locations.wear513Rear.z<0 and locations.wear513Front.z<0)
assert(not W.visual("wear513MadeUp"))
assert(W.filter(60)==nil and W.filter(61)=="wear513FilterDirty" and W.filter(86)=="wear513FilterBlocked")
local s=shadetree_systems.new();d.systems=s
s.values120={m4fuelFilter1=92,m4fuelFilter2=0}
s.clog=92
s.bentCore170={radiator1=80}
local function stock()
 local found={}
 W.service(d,s,{radiator=S.mount,fuelFilter=S.bench},Q,function(k,p,q,m) found[m]=p end)
 return found
end
assert(not stock().wear513Tank and stock().wear513FilterBlocked==S.bench)
s.fitted.fuelFilter=0;s.fitted.radiator=2
assert(not next(stock()))
local function looseFilter(n)
 local found={}
 shadetree_parts120.loose(d,44,{sku120="m4fuelFilter"..n},S.mount,Q,function(k,m,p,q) found[m]=p end)
 return found.wear513FilterBlocked
end
assert(looseFilter(1)==S.mount and not looseFilter(2))
local o=B.item120("m4fuelFilter1","Filter");o.sku120=o.model;o.x,o.y,o.z,o.yaw=0,0,0,0
bag.items[4]=o;S.inspect105=true;S.grip10=4
B.position(S,spawn,move)
assert(locations.part4==locations.wear513FilterBlocked_4)
near("part4",.205+f.z*.016)
s.values120.m4fuelFilter1=0
assert(not looseFilter(1))
S.job={faults={{id="battery"},{id="belt"},{id="radiator"},{id="ground"}}}
W.customer(S,spawn,move,Q,S.centre)
assert(locations.bay513_battery2b.x==.587 and locations.bay513_ground2a.x==.433)
assert(locations.bay513_belt.z==.750 and locations.bay513_radiator.z==0)
S.job.faults[1].done=true;S.job.task="belt";S.job.phase=2
W.customer(S,spawn,move,Q,S.centre)
assert(locations.bay513_battery2b.z<0 and locations.bay513_belt.z<0 and locations.bay513_ground2a.z>0)
W.customer(S,spawn,move)
assert(not S.evidence513 and locations.bay513_ground2a.z<0 and locations.bay513_radiator.z<0)
""")
art=Path("mod/art/shapes/shadetree_grant")
materials=json.loads((art/"main.materials.json").read_text())
models={p.stem[4:] for p in art.glob("stg_wear513*.dae")}
for model in models:
    doc=ET.parse(art/("stg_"+model+".dae"))
    assert doc.find(".//{*}triangles") is not None
    assert all(m.get("name") in materials for m in doc.findall(".//{*}material"))
    installed={"Covered","Rear","Front","Timing","Corrosion","crud","Belt","PumpBelt","Tank","TankStock"}
    assert model[7:] in installed or vm.eval('require("stgWear510").visual')(model),model
assert len(models)==37
print("PASS 34 corner states, fresh exchange, bench, held, cleanup, 3 missing seals, filters, impact radiator, Bay 2 and 37 assets")

