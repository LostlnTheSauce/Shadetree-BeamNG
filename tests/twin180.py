"""Check the tunnel ram castings, service connectors and workshop swap visibility."""
from pathlib import Path
import numpy as np
from xml.etree import ElementTree as ET

exec(Path("tests/market120.py").read_text().split('\nvm.execute("""')[0])
src=(d/"workshop.lua").read_text()
ports=src[src.index("  local twinPorts="):src.index("  for _,k in ipairs(fittings) do",src.index("  local twinPorts="))]
vm.execute(src[src.index("local ends="):].splitlines()[0]+"""
function points()
  local S={objects={},mount=vec3(.4,.7,1.5),rise120=0}
  local A=shadetree_assembly
  local d=A.new()
  d.catalog900=shadetree_catalog900.new()
  d.catalog900.intake=6
  d.loc.iron=12;d.loc.dual=0;d.loc.carb=6;d.loc.quad=0
  local hidden,q,up=vec3(0,0,-20),Q,vec3(0,0,1)
  local moves={}
  local function move(k,p) moves[k]=p end
  local function spawnProp(k,model,literal)
    assert(k=="twinPorts180" and k==model and literal and not S.objects[k])
    S.objects[k]=true
  end
  local function update()
    S.twin900=shadetree_catalog900.twin(d)
"""+ports+"""
  end
  update()
  assert(moves.twinPorts180.z==1.5 and moves.ports==hidden)
  d.loc.quad=-1
  update()
  assert(moves.twinPorts180==hidden and moves.ports==hidden)
  d.catalog900.intake=2
  d.loc.quad=0
  update()
  assert(moves.twinPorts180==hidden and moves.ports.z==1.5)
  d.catalog900.intake=6
  S.rise120=.019
  update()
  assert(math.abs(moves.twinPorts180.z-1.519)<.0001 and moves.ports==hidden)
  return ends
end
""")
def mesh(name):
 tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+name+'.dae')
 return np.fromstring(tree.find('.//{*}float_array').text,sep=' ').reshape(-1,3)*1000
ports=mesh("twinPorts180")
carbs=mesh("twins900")+[0,0,138]
plenum=mesh("inlet9006")-[0,0,108]
def close(vertices,pt,mm):
 distance=np.linalg.norm(vertices-pt,axis=1).min()
 assert distance<=mm,(pt,distance)
ends=vm.globals().points()
for k in ("throttle","vacuum","fuel"):
 p=ends[k]
 close(ports,np.array([p.x,p.y,p.z])*1000,3)
def triangles(name,v):
 tree=ET.parse("mod/art/shapes/shadetree_grant/stg_"+name+".dae")
 return v[np.concatenate([np.fromstring(a.text,sep=" ",dtype=int)[::2]
       for a in tree.findall(".//{*}triangles/{*}p")]).reshape(-1,3)]

def crossing(t,x,y,z):
 # Nearest wall crossing along z in millimeters, using projected barycentrics.
 a=t[:,0]
 b,c=t[:,1]-a,t[:,2]-a
 det=b[:,0]*c[:,1]-c[:,0]*b[:,1]
 with np.errstate(divide="ignore",invalid="ignore"):
  u=((x-a[:,0])*c[:,1]-(y-a[:,1])*c[:,0])/det
  w=((y-a[:,1])*b[:,0]-(x-a[:,0])*b[:,1])/det
  mask=(u>=-1e-5)&(w>=-1e-5)&(u+w<=1.00001)
  offsets=(a[:,2]+u*b[:,2]+w*c[:,2])[mask]-z
 assert len(offsets)>0,(x,y,z)
 return offsets[np.argmin(abs(offsets))]+z

pt=triangles("twinPorts180",ports)
body=triangles("twins900",carbs)
casting=triangles("inlet9006",plenum)
# Tee on existing riser, two lever links on the original common bar,
# manifold vacuum takeoff and both shaft supports on top of the plenum.
for y in (-139,139):
 assert 176<crossing(body,-87,y,177)<178
 close(ports,[-87,y,174],4)
close(carbs,[133,134,73],8)
close(ports,[133,134,73],3)
# The vacuum boss and bearings extend through real surfaces on the casting.
assert crossing(pt[:,:,[1,2,0]],-143,99,65)<crossing(casting[:,:,[1,2,0]],-143,99,75)<82
for x in (-65,65):
 assert crossing(pt,x,0,112)<crossing(casting,x,0,130)<147
print("Twin 450 workshop swaps, feed, throttle, vacuum, levers and supports OK")

import json
from collections import Counter
vehicle=Path("mod/vehicles/barstow")
groups=json.loads((vehicle/"stg400_installed.jbeam").read_text())["stg400_installed"]["flexbodies"]
meshes=Counter(g[0] for g in groups)
mats=json.loads((vehicle/"sg4.main.materials.json").read_text())
for key,shape,offset in (("Ports","twinPorts180",[0,0,0]),("Fuel","feed105",[132,134,72]),("Vac","vac105",[125,-143,52]),("Throttle","clip105",[166,0,47])):
 name="sg4_lineTwin"+key+"180"
 assert meshes[name]==1
 tree=ET.parse(vehicle/(name+".dae"))
 for t in tree.findall(".//{*}triangles"):
  assert t.get("material") in mats,t.get("material")
 pts=np.fromstring(tree.find(".//{*}float_array").text,sep=" ").reshape(-1,3)*1000
 expected=(mesh(shape)+offset)*[-1,-1,1]+[0,-1200,750]
 assert np.allclose(np.array([pts.min(0),pts.max(0)]),np.array([expected.min(0),expected.max(0)]),atol=.15)
vm.globals().shadetree_finish=vm.execute((d/"finish.lua").read_text(encoding="utf-8-sig"))
vm.execute("""
local I=shadetree_installed
local d=shadetree_assembly.new()
d.catalog900=shadetree_catalog900.new()
d.catalog900.intake=6
d.loc.iron=12;d.loc.dual=0;d.loc.carb=6;d.loc.quad=0
local v,alphas={},{}
function v:getID()return 10 end
function v:getJBeamFilename()return "barstow" end
function v:queueLuaCommand()end
function v:setMeshAlpha(alpha,k)alphas[k]=alpha end
local flex={}
for _,k in ipairs({"casting","line807","lineTwinPorts180","lineTwinFuel180","lineTwinThrottle180","lineTwinVac180"}) do
 flex[#flex+1]={mesh="sg4_"..k}
end
core_vehicle_manager={getVehicleData=function() return {config={partsTree={}},vdata={flexbodies=flex}} end}
for mask=0,15 do
  local l=d.links
  l.fuel=mask%2==1
  l.pump=math.floor(mask/2)%2==1
  l.throttle=math.floor(mask/4)%2==1
  l.vacuum=mask>=8
  local m=I.selection(d)
  assert(m.twins900 and not m.line807 and m.lineTwinPorts180)
  assert(m.lineTwinFuel180==(l.fuel and l.pump))
  assert(m.lineTwinThrottle180==l.throttle)
  assert(m.lineTwinVac180==l.vacuum)
  I.apply(v,d,false)
  assert(alphas.sg4_line807==0 and alphas.sg4_lineTwinPorts180==1)
  assert(alphas.sg4_lineTwinVac180==(l.vacuum and 1 or 0))
  assert(alphas.sg4_lineTwinThrottle180==(l.throttle and 1 or 0))
  assert(alphas.sg4_lineTwinFuel180==((l.fuel and l.pump) and 1 or 0))
  I.apply(v,d,true)
  for _,alpha in pairs(alphas) do assert(alpha==0) end
end
d.catalog900.intake=2
local stock=I.selection(d)
assert(stock.line807 and not stock.lineTwinPorts180 and not stock.lineTwinThrottle180 and not stock.lineTwinFuel180 and not stock.lineTwinVac180)
d.catalog900.intake=6
d.loc.quad=-1
local lifted=I.selection(d)
assert(not lifted.lineTwinPorts180)
""")
print("Driving flexbody IDs, materials, coordinates, single-carb fallback and 16 linkage states OK")
