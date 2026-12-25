"""Measure actual DAE journals in production BeamNG transforms. No game or save writes."""
from pathlib import Path
import numpy as np, xml.etree.ElementTree as E
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
for name in ('story800','stand','handling','dipstick130'):
 vm.globals()["shadetree_"+name]=vm.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text())
if len(sys.argv)>1:vm.globals().sample=vm.table_from(json.loads(Path(sys.argv[1]).read_text()),recursive=True)
def mesh(name):
 root=E.parse(Path("mod/art/shapes/shadetree_grant")/("stg_"+name+".dae"))
 return np.fromstring(root.find(".//{*}float_array").text,sep=" ").reshape(-1,3)
journal={}
for name,stroke in (("crankshaft",3.51),("crankshaft325",3.25),("crankshaft375",3.75),("crankshaft400",4)):
 v=mesh(name)
 centers=[]
 for j in range(4):
  y=(j-1.5)*.137
  edge=v[np.abs(v[:,1]-y-.028)<1e-7]
  c=(edge.max(0)+edge.min(0))/2
  assert abs(np.linalg.norm(c[[0,2]])-.0127*stroke)<1e-7
  radii=np.linalg.norm(edge-c,axis=1)
  assert abs(radii.max()-.025)<1e-7
  centers.append([float(c[0]),y,float(c[2])])
 journal[name]=centers
vm.globals().journals=vm.table_from(journal,recursive=True)
for name in ("conrod","conrod600","rodCapWork1100"):
 a=mesh(name)
 edge=a[np.abs(np.hypot(a[:,0],a[:,2])-.025)<1e-6]
 assert np.ptp(edge[:,0])>.049 and np.max(abs(edge[:,1]))<.013
# Front and rear coverage sampled inside the gear rim with backface culling.
v=mesh("flywheel").reshape(-1,3,3)
n=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0])
for sign in [-1,1]:
 a=v[n[:,1]*sign>1e-10][:,:,[0,2]]
 for angle in np.arange(0,360,10)+.27:
  p=np.arange(.0004,.146,.001)[:,None]*[np.cos(np.radians(angle)),np.sin(np.radians(angle))]
  u=np.roll(a,-1,axis=1)-a
  w=p[:,None,None,:]-a
  side=u[:,:,0]*w[:,:,:,1]-u[:,:,1]*w[:,:,:,0]
  assert ((side.min(2)>=-1e-11)|(side.max(2)<=1e-11)).any(1).all()
print("Both sides solid at 10,512 sampled points")
vm.execute("""
local d=sample or shadetree_scenarios.build(10)
local b=d.bottom
local S={centre=vec3(-209.88,-28.46,120.89),rot=quatFromEuler(0,0,.67),bench=vec3(0,0,1),objects={},data=d,shortblock=true}
local parts,models={},{}
local function spawn(k,m)S.objects[k]=k;models[k]=m end
local function move(k,p,q)parts[k]={p=p,q=q} end
d.service.stage="stand"
b.crank=true
for i=1,8 do b.piston[i]=true;b.rodCap[i]=true end
b.flywheel=true;b.filter=true;b.pan=false;b.panSeal=false
local worst,count=0,0
for _,index in ipairs({4,0,2,6}) do
 local q=quatFromEuler(0,index*math.pi/4,0)*S.rot
 S.mount=S.centre+S.rot*vec3(3.74,4.62,.84)+q*vec3(0,0,.34)
 for _,stroke in ipairs({3.51,3.25,3.75,4}) do
  b.stroke=stroke;b.rod=index==6 and 6 or 5.7
  for angle=0,719,5 do
   b.angle=angle
   shadetree_shortblock.position(S,spawn,move,q)
   assert(not S.bottomTargets.pan)
   local c=parts[S.crankModel]
   local pins=journals[models[S.crankModel]]
   for i=1,8 do
    local center=pins[(i-1)%4+1]
    local pin=c.p+c.q*vec3(center[1],center[2]+(i>4 and .013 or -.013),center[3])
    local cap=parts["bt_rodCap"..i]
    local rod=parts[(b.rod==6 and "bt_longRod" or "bt_rod")..i]
    worst=math.max(worst,(pin-cap.p):length(),(pin-rod.p):length())
    assert((cap.q*vec3(0,1,0)-c.q*vec3(0,1,0)):length()<1e-6)
    local _,wrist=shadetree_shortblock.slider(b,i)
    assert(((S.mount+q*wrist-pin):normalized()-rod.q*vec3(0,0,1)):length()<1e-5)
    count=count+1
   end
  end
 end
end
assert(worst<1e-7,worst)
print(count,"journal and bearing checks, worst error (mm)",worst*1000)
b.stroke=3.51;b.angle=45;b.panSeal=true
shadetree_shortblock.position(S,spawn,move,S.rot)
assert(S.bottomTargets.pan)
shadetree_maintenance.position(S,spawn,move,S.rot)
assert((parts.bt_filter.p-parts.maintenance_oilAdapter143.p):length()<1e-7)
if sample then
 local function guide()return shadetree_story800.guide(d).objective end
 d.service.index=4;b.panSeal=false;b.filter=false;b.frontSeal=true;b.rearSeal=true
 assert(guide():find("oil pump"),guide())
 b.pump=true
 assert(guide():find("oil pickup"),guide())
 b.pickup=true
 assert(guide():find("pan gasket"),guide())
 b.panSeal=true;b.pan=true
 for i=1,8 do b.panBolt[i]=3 end
 assert(guide():find("oil filter"),guide())
 b.filter=true
 assert(guide():find("upright"),guide())
 print("Guide passed with filter installed early and late")
end
""")
