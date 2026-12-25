"""Blender 5 BMesh carb castings. Run via ../render143/runtime/python.exe."""
import sys,os,random
from pathlib import Path
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy,bmesh
from mathutils import Matrix, Vector
exec(Path("models.py").read_text().split("box('alloy'")[0].replace("(out/'main.materials.json').write_text(json.dumps(materials,indent=2))","materials=json.loads((out/'main.materials.json').read_text())"))
bpy.ops.wm.read_factory_settings(use_empty=True)
used=[]; bm=bmesh.new()
def shape(k,p,s,r=0,n=0,axis="Z"):
 t=Matrix.Translation(p) @ Matrix.Rotation(1.57079633 if axis!="Z" else 0,4,axis) @ Matrix.Diagonal(Vector((*s,1)))
 if n: v=bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=n,radius1=.5,radius2=.5,depth=1,matrix=t)["verts"]
 else:v=bmesh.ops.create_cube(bm,size=1,matrix=t)["verts"]
 if k not in used:used.append(k)
 edges=set(e for a in v for e in a.link_edges)
 for a in edges:
  for face in a.link_faces:face.material_index=used.index(k)
 if r:bmesh.ops.bevel(bm,geom=list(edges),offset=r,segments=2,affect='EDGES',material=used.index(k))
def end(k):
 global bm
 bmesh.ops.triangulate(bm,faces=list(bm.faces))
 bm.normal_update()
 bmesh.ops.scale(bm,vec=(.001,)*3,verts=list(bm.verts))
 for f in bm.faces:tri(used[f.material_index],*[tuple(v.co) for v in f.verts])
 name="cb065"+k
 mesh=bpy.data.meshes.new(name)
 for mat in used:mesh.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
 bm.to_mesh(mesh)
 ob=bpy.data.objects.new(name,mesh)
 bpy.context.collection.objects.link(ob)
 ob.location.x=len(bpy.context.scene.objects)*.18
 mn,mx=np.min(verts,axis=0),np.max(verts,axis=0)
 if k in ("Bowl","Bright"):
  # Compound loose bounds include captive bolt heads and the pump cassette.
  mn[2]=-.01925;mn[1]=-.0585
 g=(mn+mx)*.5
 print("  "+name+"={x=%.6f,y=%.6f,z=%.6f,w=%.6f,l=%.6f,h=%.6f},"%(g[0],g[1],mn[2],*(mx-mn)))
 save(name);bm.free();bm=bmesh.new()
def pin(k,x,y,z,w,h,n=18,axis='Z'):shape(k,(x,y,z),(w,w,h),0,n,axis)
# Geometry in millimetres. Positive Z looks into the loose bowl.
def face(k,pts):
 if k not in used:used.append(k)
 f=bm.faces.new([bm.verts.new(v) for v in pts])
 f.material_index=used.index(k)
def radial(k,x,y,pr,n=16,axis="Z",ang=0):
 def v(i,u):
  r,z=u;t=i*2*pi/n+ang
  a,b=x+r*cos(t),y+r*sin(t)
  return (a,b,z) if axis=="Z" else (z,a,b) if axis=="X" else (b,z,a)
 for i in range(n):
  for a,b in zip(pr,pr[1:]):face(k,[v(i,a),v(i+1,a),v(i+1,b),v(i,b)])
def bridge(k,a,b):
 assert len(a)==len(b)
 for i in range(len(a)):face(k,[a[i-1],a[i],b[i],b[i-1]])
def ring(k,x,y,inside,outside,z,top,n=16,axis="Z"):
 radial(k,x,y,[(inside,z),(outside,z),(outside,top),(inside,top),(inside,z)],n,axis)
def rim(w,h,r,z):
 return [(i*(w-r)+r*cos(pi*.5*(a+b/4)),j*(h-r)+r*sin(pi*.5*(a+b/4)),z) for a,(i,j) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for b in range(5)]
def boxrim(k,sections):
 loops=[rim(*i) for i in sections]
 for a,b in zip(loops,loops[1:]):bridge(k,a,b)
def line(k,a,b,w,y):
 p,q=Vector(a),Vector(b);d=q-p
 v=bmesh.ops.create_cube(bm,size=1,matrix=Matrix.Translation((p+q)/2) @ d.to_track_quat("Z","Y").to_matrix().to_4x4() @ Matrix.Diagonal(Vector((w,y,d.length,1))))["verts"]
 if k not in used: used.append(k)
 for f in {f for a in v for f in a.link_faces}:f.material_index=used.index(k)
def stud(k,x,y,z,r,n=16):
 ring(k,x,y,r*.65,r,z,z+.7,n);pin('phosphate',x,y,z+.07,1.32*r,.5,n)
def patch(k,x,y,z,w,h,n=14):
 pts=[(x+w*cos(a*2*pi/n)*random.uniform(.65,1.1),y+h*sin(a*2*pi/n)*random.uniform(.65,1.1),z) for a in range(n)]
 for i in range(n):face(k,[pts[i-1],pts[i],(x,y,z+.14)])
random.seed(4150)
for k,m in [('Bowl','dichromate'),('Bright','zinc')]:
 # Raised seam, recessed cavity and tapered die-cast walls.
 base=(56,24,8,-1)
 boxrim(m,[base,(62,28,9,1),(65,30,9,6),(66,30.5,9,42),(68,32,9,45),(68,32,9,48),(62,26,6,48),(59,24,6,12),(56,21,7,7)])
 face(m,list(reversed(rim(*base))))
 face(m,rim(56,21,7,7))
 boxrim("alloy",[(68,32,9,48),(68,32,9,49),(62,26,6,49),(62,26,6,48)])
 # End bosses, sight window rings, machining marks.
 for a in [-1,1]:
  for b in [-1,1]:
   x,y=54*a,20*b
   ring(m,x,y,3.9,9,-2.4,49)
   ring("zinc",x,y,3.9,7,-2.9,-2.4)
  for j in range(3):
   line(m,(a*(12+10*j),-18,-2),(a*(13+10*j),17,-1),3.1,4)
  pin(m,a*64,0,26,22,9,16,"Y")
  z1,z2=sorted([a*68,a*71])
  ring("plated",0,26,7.6,10,z1,z2,16,"X")
  pin("glass",a*69.8,0,26,15,1,16,"Y")
  pin(m,a*58,15,13,19,24,16,"Y")
  pin("brass",a*70,15,13,18,8,6,"Y")
  z1,z2=sorted([a*73.9,a*75])
  ring("nickel",15,13,5,8,z1,z2,12,"X")
  pin("oil",a*74,15,13,10,1,12,"Y")
  for b in range(4):
   x=14*a+b*9*a
   shape(m,(x,-30,24),(2.5,4,35),.55)
 # Needle and seat, adjuster nut, slotted cap, float mount.
 pin(m,0,25,20,25,24,18,'X')
 pin("phosphate",0,37,20,22,1,16,'X')
 pin("plated",0,40,20,21,5,6,'X')
 pin("steel807",0,44,20,15,3,18,'X')
 shape("dark",(0,45.5,20),(13,.8,2))
 for x in [-18,18]:shape(m,(x,21,24),(5,9,17),1)
 for x in [-37,37]:
  pin("zinc",x,-15,8,13,5)
  stud("plated",x,-15,10.55,4)
 end(k)
pin("epdm",0,0,.1,15,1.1);pin("plated",0,0,1.1,15,1);pin("steel807",0,0,4,12,5.7,6)
pin("zinc",0,0,7,8,.45,12)
pin("steel807",0,0,-23,5,46,8)
for i in range(5):pin("plated",0,0,-45+i*1.35,6,.65,10)
end("Screw")
# Brass pontoon with visible solder join and hinge tabs.
boxrim("brass",[(33,4,3,0),(38,8,5,2),(40,10,7,6),(40,10,7,10),(38,8,5,14),(33,4,3,16)])
face("brass",list(reversed(rim(33,4,3,0))));face("brass",rim(33,4,3,16))
boxrim("plated",[(40,10,7,7),(41,11,7,7.5),(41,11,7,8.5),(40,10,7,9)])
for x in [-13,13]:
 shape("plated",(x,12,13),(7,18,1.7))
 ring("brass",19,10,2,4,x-3,x+3,14,"X")
pin("steel807",0,19,10,4,43,12,"Y")
shape("plated",(0,15,12),(26,5,1.5))
end("Float")
# Cast metering face in local X (across) and Y (down), bores track jet centres.
for m,name in [('dichromate','Plate'),('zinc','PlateBright')]:
 shape(m,(0,0,-2.2),(133,61,3.2),1.4)
 for xx in [-1,1]:
  for yy in [-1,1]:
   pin(m,xx*54,yy*20,-.2,15,1.1)
   pin("phosphate",xx*54,yy*20,.38,8,.18)
 for a in [-1,1]:
  for x in [15,33,50]:
   shape(m,(a*x,0,.25),(3,46,2.5),.48)
  line(m,(a*34,25,.35),(0,-6,.35),3.5,2.9)
  for y in [13,-14]:
   shape(m,(a*22,y,-.1),(16,17,1.5),.4)
  for x,y,w in [(22,13,8.5),(11,18,3.7),(40,13,6),(40,-17,5),(25,-17,4),(15,-18,2.3),(50,2,2.4),(60,3,2.5),(23,-4,3.5)]:
   stud("plated" if x==22 else m,x*a,y,.8,w)
  for x in [16,32,48]:pin("steel807",a*x,-26,1,3,2,10)
 shape(m,(0,-6,.15),(112,3.4,2.9),.6)
 stud(m,0,-6,1.4,13)
 shape("ivory",(0,-21,3),(22,5,5),.8)
 shape("dark",(0,-21,5.6),(18,2,.4))
 end(name)
# Hollow jet with thread ridges, driver-slot and a clear visible orifice.
def jet(x,bad):
 radial("brass",x,0,[(1.9,0),(4,0),(4.6,1),(4.6,8),(6.8,8),(7,9),(7,12),(6,13),(2.45,13),(1.9,11),(1.9,0)],20)
 for i in range(5):ring("plated",x,0,4.58,5,.8+i*1.45,1.35+i*1.45,14)
 for side in [-1,1]:
  shape("patina",(x+side*4.2,0,13.09),(4,1.7,.28))
  shape("plated",(x+side*4.2,.96,13.05),(3.6,.24,.3))
 if bad:
  pin("oil",x,0,12,4.4,2.1)
  patch("512_oil",x,0,13.08,3.4,3)
  for i in range(24):
   xx,yy=x+random.uniform(-3.1,3.1),random.uniform(-2.7,2.7)
   patch(random.choice(["patina","512_oil","512_varnish","512_ash","kraft"]),xx,yy,13.13+i*.025,random.uniform(.4,1.5),random.uniform(.4,1.6),8)
for bad in [False,True]:
 jet(0,bad);end("Clog" if bad else "Jet")
 jet(-22,bad);jet(22,False);end("Blocked" if bad else "Jets") # legacy pairs in transit
 pin("brass",0,0,7,17,14)
 for z in range(1,10,2):ring('plated',0,0,8,9,z,z+.65,12)
 pin("plated",0,0,13,29.33,6,6)
 ring("steel807",0,0,8.6,10,16,17)
 pin("epdm",0,0,17,17,2)
 pin("plated",0,0,19,7,4)
 pin("steel807",0,0,21,4,.7)
 if bad:
  for a,b in [((-8,0,18.25),(-6,2,18.25)),((-6,2,18.25),(-4,-1,18.25)),((-4,-1,18.25),(-3,-.3,18.25))]:line("512_varnish",a,b,1.05,.86)
 end("Split" if bad else "Valve")
 shape("epdm",(0,0,1.4),(33,33,2.8),1)
 # A split folds back the rim and exposes the reinforcement along the fold.
 def lip(i,outer_lip):
  t=(i-2)*pi/16
  lift=max(0,1-abs(i-2)/6) if bad else 0
  ridge=1.4*lift*(1 if outer_lip else -1)
  if outer_lip:section=[(12,2.6),(12,4),(10.5,5.7+lift),(9.5+lift,5.7+2.6*lift),(8.5+ridge,4.7+2*lift)]
  else:section=[(8.5+ridge,4.7),(7.5-lift*.8,5.7),(6.5,6.6),(4,6.6)]
  return [(r*cos(t),r*sin(t),z) for r,z in section]
 for i in range(-13,19):
  for outer_lip in (True,False):
   a=lip(i,outer_lip);b=lip(i+1,outer_lip)
   for j in range(len(a)-1):
    face('rubber',[a[j],b[j],b[j+1],a[j+1]])
   if bad and -4<=i<8:
    j=-1 if outer_lip else 0
    wall=[a[j],b[j],(*b[j][:2],3),(*a[j][:2],3)]
    face('kraft' if outer_lip else 'patina',wall if outer_lip else wall[::-1])
 pin("plated",0,0,7,10,2)
 pin("steel807",0,0,8,4,1)
 for x in [-12,12]:
  for y in [-12,12]:stud("rubber",x,y,2.81,3.6)
 if bad:
  for i in [-2,0,1,3,5]:
   t=i*pi/16
   line("kraft",(9.7*cos(t),9.7*sin(t),5.2),(8*cos(t+.02),8*sin(t+.02),4.15),.28,.26)
 end("Crack" if bad else "Pump")

# Die-cut bowl gasket with a continuous opening and genuine bolt holes.
from mathutils.geometry import delaunay_2d_cdt
for torn in [False,True]:
 outer=[(x,y) for x,y,z in rim(68,32,9,0)]
 inner=[(0,23),(5,25),(29,25),(33,22),(39,22),(42,25),(45,25),(45,14),(53,10),(59,9),(60,5),(60,-6),(48,-12),(45,-23),(41,-25),(33,-25),(29,-21),(18,-21),(13,-25),(0,-25)]
 inner+= [(-x,y) for x,y in inner[-2:0:-1]]
 if torn:
  outer=outer[10:]+outer[:10]
  # Lower edge break, stretched fibers.
  outer[5:5]=[(5,-32),(4,-30),(9,-29),(3,-28),(7,-26),(3,-24.65),(-12,-24.65),(-8,-28),(-15,-30),(-11,-32)][::-1]
 loops=[outer,inner]
 for a in (-1,1):
  for x,y,r in [(54,20,4),(54,-20,4),(61,-12,2),(63,11,2),(20,-26,1.8),(35,26,1.7)]:
   loops.append([(a*x+r*cos(j*pi/6),y+r*sin(j*pi/6)) for j in range(12)])
 def inside(pt,loop):
  x,y=pt;res=False
  for i,(a,b) in enumerate(loop):
   c,d=loop[i-1]
   if (b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a:res=not res
  return res
 vv=[];ee=[]
 for loop in loops:
  off=len(vv);vv.extend(loop)
  ee.extend([(off+j,off+(j+1)%len(loop)) for j in range(len(loop))])
 arr,_,fs,*_=delaunay_2d_cdt([Vector(x) for x in vv],ee,[],0,.00001)
 edges=set()
 for f in fs:
  p=sum((arr[i] for i in f),Vector((0,0)))/3.
  if not inside(p,outer) or any(inside(p,x) for x in loops[1:]): continue
  k="patina" if torn and p.y< -23 and abs(p.x)<26 else "teal807"
  face(k,[(*arr[i],2) for i in f]);face(k,[(*arr[i],0) for i in reversed(f)])
  for j,a in enumerate(f):
   b=f[j-1]
   if (a,b) in edges:edges.remove((a,b))
   else:edges.add((b,a))
 for a,b in edges:face('teal807',[(*arr[a],0),(*arr[b],0),(*arr[b],2),(*arr[a],2)])
 if torn:
  for a,x in [(1,-12),(-1,5)]:
   for i in range(6):
    y=-31+i
    line("kraft",(x-a*3,y,1.45),(x+a*(3+.35*(i%3)),y-.5,1.8),.52,.53)
   for i in range(5):
    patch("512_wet",x-a*(7+i),-28+i*.3,2.04+.03*i,2.7,1.3,9)
 end("Torn" if torn else "Seal")
# Wet varnish on bowl floor, concentrated in the recesses. Silt sits against the float.
for dense in [False,True]:
 for i in range(13):
  x=random.uniform(-38,38);y=random.choice([-16,16])+random.uniform(-1,1)
  patch(random.choice(["patina","512_wet","512_varnish","kraft"]),x,y,.03+i*.033,random.uniform(3,12),random.uniform(1,4))
 if dense:
  for i in range(175):
   x=random.uniform(-43,43)
   y=random.choice([-16,15,0])+random.uniform(-5,5)
   w=random.uniform(.45,2.6)
   patch(random.choice(["oil","512_oxidized","patina","brass","512_ash"]),x,y,.48+random.random()*.34,w,w*.7,6)
  for i in range(31):
   x=random.uniform(-24,24)
   pin(random.choice(["512_varnish","patina"]),x,random.uniform(-18,-12),1.0,random.uniform(.9,2.7),random.uniform(.8,2.2),6)
 end("Dirt" if dense else "Film")
# Plumbed compressed-air gun at the right side of the basin.
shape('dark',(0,0,16),(154,105,22),4)
shape('steel807',(0,0,29),(148,101,6),2)
for x in range(-60,61,15):shape('phosphate',(x,0,32),(6,86,1))
pin("plated",0,-120,84,20,180)
pin("red",0,-120,169,31,46)
pin("steel807",0,-60,180,16,120,14,'X')
pin("brass",0,0,172,21,32,6)
pin("zinc",0,0,145,9,24,14)
ring("plated",0,0,3,7,130,135,12)
end("Air")
for i in range(19):
 x,y=random.uniform(-13,13),random.uniform(-11,11)
 line("glass",(x,y,random.uniform(-26,-1)),(x*.2,y*.2,random.uniform(9,24)),1.4,1.4)
end("Mist")
ring("glass",0,0,2.2,5.7,0,.15)
end("Wet")
for bad in [False,True]:
 jet(0,bad)
 bmesh.ops.scale(bm,vec=(4.2,)*3,verts=list(bm.verts))
 # Frosted loupe diffuser, positive contrast through a clear bore. No
 # fault indication on the rim, the player decides what to make of it.
 pin("ivory",0,0,-6,87,1.4,48)
 pin("glow",0,0,-5,20,.8,24)
 ring("phosphate",0,0,43,49,-8,-4,48)
 ring("steel807",0,0,44,47,-4,-3.1,48)
 for a in range(24):
  t=a*pi/12
  pin("ivory",45*cos(t),45*sin(t),-3,1.3 if a%3==0 else .8,.4,6)
 end("LoupeClog" if bad else "LoupeJet")
# A break in the seal leaves a damp streak on the near edge.
for x in [-9,-7,-5,-4,-2,-1,2,3,4,8]:
 length=random.uniform(6,19)
 line("512_wet",(x,-32.4,48),(x,-31.3,48-length),1.8,1.7)
 pin("512_oil",x,-32.7,48,2.7,1.8)
end("Seep")
# Used finish on exposed casting and around fittings, without marking a fault.
for a in [-1,1]:
 for b in [-1,1]:
  x,y=a*54,b*20
  ring("512_oxidized",x,y,7,8,-2.9,-2.1)
  for j in range(3):
   xx=x-a*random.uniform(2,7);yy=y-b*random.uniform(2,5)
   pin("512_groove",xx,yy,-2.7,random.uniform(.4,1.8),.45,6)
for i in range(14):
 x=random.choice([-1,1])*random.uniform(7,32)
 pin("512_oxidized",x,random.uniform(-10,16),-1.25,random.uniform(.4,1.6),.55,6)
end("Used")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path("carb065.blend").resolve()))
