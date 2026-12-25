"""Original Barstow undercarriage. From work/Shadetree400 run
../render143/runtime/python.exe running080.py. Geometry in mm while drafting.
X points out of the right hub. Native pivot points from shadetreeBarstow240.
"""
import sys,os
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy
from mathutils import Vector,Quaternion
from pathlib import Path
from math import sin,cos,pi
import json,numpy as np
out=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((out/'main.materials.json').read_text())
src=Path("models.py").read_text()
exec(src[src.index('verts=[]'):src.index("def tri(")])
exec(src[src.index("def save(label):"):src.index("def ring(")])
bpy.ops.wm.read_factory_settings(use_empty=True)
X=(1,0,0);Y=(0,1,0);Z=(0,0,1)
tau=2*pi
V=Vector
vs=[]; fs=[]; keys=[]
def piece(m,points,polys):
 o=len(vs);vs.extend([V(p)/1000 for p in points])
 for poly in polys:
  fs.append(tuple(o+j for j in poly));keys.append(m)
def emit(name):
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(vs,[],fs);mesh.update()
 assert not mesh.validate(),name
 obj=bpy.data.objects.new(name,mesh);bpy.context.scene.collection.objects.link(obj)
 mesh.calc_loop_triangles()
 for f in mesh.loop_triangles:
  if f.area<1e-12:continue
  ids=faces.setdefault('stg_'+keys[f.polygon_index],[])
  for j in f.vertices:
   ids.append(len(verts));verts.append(tuple(mesh.vertices[j].co));normals.append(tuple(f.normal))
 save(name)
 bpy.data.objects.remove(obj,do_unlink=True);bpy.data.meshes.remove(mesh)
 vs.clear();fs.clear();keys.clear()
def strip(m,pr,c=(0,0,0),axis=X,n=24,a=0,s=tau):
 # Profile wraps the spindle. Keep phase common around each mating pair.
 z=V(axis).normalized()
 x=z.orthogonal().normalized() if axis not in [X,Y,Z] else V(Y if axis==X else Z if axis==Y else X)
 y=z.cross(x)
 pts=[];polys=[];L=len(pr)
 for j in range(n+1):
  b=a+j*s/n;t=x*cos(b)+y*sin(b)
  for i,(r,h) in enumerate(pr):
   pts.append(V(c)+t*r+z*h)
   if j and i:
    w=(j-1)*L+i-1
    polys.append((w,w+L,w+L+1,w+1))
 if s<tau: 
  # First point repeats only for a closed profile
  nn=L-int(pr[0]==pr[-1])
  polys.extend([tuple(range(nn)),tuple(n*L+i for i in reversed(range(nn)))])
 piece(m,pts,polys)
def ring(m,r,R,h,H,c=(0,0,0),axis=X,n=24,a=0,s=tau):
 strip(m,[(r,h),(R,h),(R,H),(r,H),(r,h)],c,axis,n,a,s)
def cyl(m,r,h,H,c=(0,0,0),axis=X,n=16):
 strip(m,[(0,h),(r,h),(r,H),(0,H)],c,axis,n)
def nut(c,r=8,axis=X):
 cyl('phosphate',r*1.31,-2,0,c,axis,12);cyl('zinc',r,0,r*.73,c,axis,6)
 cyl('steel807',r*.54,r*.73,r*.79,c,axis,8)
def path(m,pts,r,n=8):
 vs=[];fs=[];u=None
 for j,v in enumerate(pts):
  w=(V(pts[min(j+1,len(pts)-1)])-V(pts[max(0,j-1)])).normalized()
  u=w.orthogonal().normalized() if u is None else (u-w*u.dot(w)).normalized()
  y=w.cross(u)
  for i in range(n):
   a=i*tau/n;vs.append(V(v)+r*(u*cos(a)+y*sin(a)))
   if j:
    q=(j-1)*n+i;b=q+1 if i<n-1 else q+1-n
    fs.append((q,b,b+n,q+n))
 piece(m,vs,fs)
def slab(m,x,X1,shape,bevel=0):
 # Radiused casting contours, bevel at both parting faces.
 y=sum(t for t,z in shape)/len(shape);z=sum(t for y,t in shape)/len(shape)
 shape=list(shape)
 if sum(a*d-b*c for (a,b),(c,d) in zip(shape,shape[1:]+shape[:1]))<0:shape.reverse()
 L=len(shape);pts=[];fs=[]
 steps=[(x,0),(X1,0)] if not bevel else [(x,bevel),(x+bevel,0),(X1-bevel,0),(X1,bevel)]
 for j,(xx,b) in enumerate(steps):
  for i,(yy,zz) in enumerate(shape):
   d=(V((y,z,0))-V((yy,zz,0))).normalized()
   pts.append((xx,yy+d.x*b,zz+d.y*b))
   if j:
    l=(j-1)*L+i;h=l+1 if i<L-1 else l+1-L
    fs.append((l,h,h+L,l+L))
 fs.extend([tuple(reversed(range(L))),tuple(len(pts)-L+i for i in range(L))])
 piece(m,pts,fs)
def box(m,c,w,d,h,b=0):
 x,y,z=c;slab(m,x-w/2,x+w/2,[(y+i*d/2,z+j*h/2) for i,j in ((-1,-1),(1,-1),(1,1),(-1,1))],b)
def circle(r,n=5):
 for j in range(n):
  a=j*tau/n+pi/2
  yield (0,r*cos(a),r*sin(a))
def track(m,r,w,h,n=64):
 # Single machined face. The swept surface is always backed by solid iron.
 strip(m,[(r+w,h),(r,h)],n=n)
def stain(r,width,h,a,span,seed,material,n):
 # Irregular tapered oxidisation and scoring on the raised rim of the disc.
 pts=[];quads=[]
 for i in range(n+1):
  t=i/n;b=a+span*t
  g=r+width*(.12*sin(21*t+seed)+.1*cos(9*t+seed*.34))
  w=width*(.03+sin(pi*t)**.52)*(.69+.19*cos(7*t+seed)+.12*sin(40*t+seed))
  for d in (g+w,g-w):pts.append((h,d*cos(b),d*sin(b)))
  if i:quads.append((i*2-2,i*2,i*2+1,i*2-1))
 piece(material,pts,quads)
for i,R in [(1,142),(2,153)]:
 # Annular friction plates with an open cooling vane gallery. Cast bell
 # lands on the back of the separate hub flange. Asymmetric surface tracks.
 strip('agedIron',[(32,-8),(72,-13),(78,-11),(86,-6),(86,-3),(76,-1),(65,9),(32,9),(32,-8)],n=48)
 ring('iron111',33,70,9,10,n=48)
 for p in circle(57):ring('phosphate',6,8.5,10,10.4,p,n=10)
 for h in (-21,-8):
  strip('alloy',[(80,h),(R-1,h),(R,h+1),(R,h+5),(R-1,h+6),(80,h+6),(80,h)],n=64)
 for j in range(36):
  ring('iron111',83,R-2,-15,-8,n=1,a=j*tau/36,s=.033)
 for r in [81,85,94,105,123,132,R-3]:
  track('iron111' if r==81 else 'aluminium111',r,.75 if r>90 else 1.8,-1.75)
 ring('phosphate',76,83,-1.94,-1.4,n=48)
 if i==2:
  for j in range(21):
   for k in range(3):
    a=tau*(j+.24*k)/21;r=99+20*k
    cyl('phosphate',3.8,-2,-1.35,(0,r*cos(a),r*sin(a)),n=9)
 emit('r6disc'+str(i))
 # Wear follows the swept plate and cast edge rather than a full disc mask.
 for heavy in (False,True):
  for j in range(9):
   t=tau*j/9+.11*cos(4*j)
   stain(R-2.45,2.4,-1.4,t,.55+.18*cos(j),j,'patina' if j%2 else 'agedIron',11)
   stain(78,3.3,.16,t+.25,.55+.17*sin(j),3*j,'agedIron' if j%3 else '512_oxidized',9)
  if heavy:
   for k,r in enumerate([88,92,93.4,106,113,115,124,131]):
    track('512_groove' if k%2 else 'scuff',r,.84 if k%3 else 1.38,-1.28)
   for k in (1,5,7,9,14,17,21,26):
    t=k*tau/28
    stain(127+9*sin(3*k),1.91,-1.09,t,.26,k,'512_heat',8)
    stain(95+5*sin(k),1.55,-1.05,t+.94,.11,k,'agedIron',6)
    stain(R-5,3.7,-1.02,t-.04,.15,k+4,'patina',7)
  emit(('r80Score' if heavy else 'r80Rust')+str(i))
 # Slider ears, bridge window, hydraulic bore, piston shrouds, anti-rattle leaf.
 m='iron111' if i==1 else 'ember'
 hull=[(-33,-32),(-29,-53),(-18,-66),(6,-70),(19,-59),(21,-38),(17,-30),(17,30),(21,38),(19,59),(6,70),(-18,66),(-29,53),(-33,32)]
 bridges=[]
 for x in (-42,17):
  slab(m,x,x+14,hull,3)
 for s in (-1,1):
  z=s*45
  # The outer bridge spans the swept faces. Offset it to the outside
  # edge of the rotor, clearing both cheeks on each side of the car.
  startBridge=len(vs);firstBridge=len(fs)
  slab(m,-41,29,[(-47,z-12),(-34,z-16),(-31,z-4),(-33,z+14),(-47,z+13)],3)
  for x in (-42,17):slab(m,x,x+14,[(-46,z-10),(-14,z-14),(-14,z+14),(-46,z+12)],2)
  bridges.append((startBridge,len(vs),firstBridge,len(fs)))
  cyl(m,16,-39,-26,(0,-9,z),n=14);cyl(m,16,16,38,(0,-9,z),n=14);ring('phosphate',7,11,38,43,(0,-9,z),n=14)
  ring('zinc',6,9,43,48,(0,-9,z),n=12)
  cyl('phosphate',9,-47,-40,(0,-9,z),n=10)
  path('zinc',[(33,-21,z),(36,-24,z*.68),(36,-14,z*.32),(35,-14,0)],1.7,6)
 for z in ([0] if i==1 else [-18,18]):
  r=23 if i==1 else 17
  cyl(m,r,-46,-34,(0,0,z));ring('epdm',r-6,r-3,-28,-24,(0,0,z),n=14)
  if i==2:
   cyl(m,r,26,40,(0,0,z));ring('scuff',r-5,r-3,40,41,(0,0,z),n=14)
 # Body lettering emboss and cast ridge
 for a in [-1,0,1]:
  box('agedIron' if i==1 else 'satin111',(32,4,7*a),3,14,3,.6)
 cyl(m,11,49,71,(15,0,0),Z,12)
 # Integral bleeder standpipe and hex seat
 cyl('steel807',10,67,74,(15,0,0),Z,6)
 # The bridge continues around the outer lip. Reflect it for the LH
 # casting while preserving pin locations and the same casting profile.
 points,facesL,mats=list(vs),list(fs),list(keys)
 emit('r6caliper'+str(i))
 vs.extend(points);fs.extend(facesL);keys.extend(mats)
 for start,end,startFace,endFace in bridges:
  for j in range(start,end):vs[j].y=-vs[j].y
  for j in range(startFace,endFace):fs[j]=tuple(reversed(fs[j]))
 emit('r80caliperL'+str(i))
for i,m in enumerate(['phosphate','blue','red','dichromate'],1):
 for worn in [0,1]:
  for s in [-1,1]:
   # Place pads against x -26,-7 with pressed steel backing plates.
   face=-26 if s<0 else -7
   back=face+s*(2 if worn else 10)
   slab(m,min(back,back+4*s),max(back,back+4*s),[(-13,-50),(0,-54),(10,-51),(16,-44),(16,44),(10,51),(0,54),(-13,50),(-18,38),(-18,-38)],1)
   for j in [-1,1]:
    slab('512_ash' if not worn else 'agedIron',min(back,face),max(back,face),[(-14,j*2),(14,j*2),(14,j*34),(9,j*43),(-9,j*45),(-14,j*38)],.7)
    cyl('zinc',3,min(back+4*s,back+5*s),max(back+4*s,back+5*s),(0,0,j*38),X,9)
   if worn:path('patina',[(face,5,-31),(face,2,-20),(face,11,-6)],1,5)
  emit(('wear513Pad' if worn else 'r6pad')+str(i))

# Rear brake internals, compound shoes, hold downs, shoe strut, return springs.
def spring(y,Y1,z,Z1,x,r,count,mat):
 if openShoes:return
 pts=[(x,y,z)]
 for j in range(count*7+1):
  a=tau*j/7;t=.12+.76*j/(count*7)
  pts.append((x+r*cos(a),y+(Y1-y)*t,z+(Z1-z)*t+r*sin(a)))
 path(mat,pts+[(x,Y1,Z1)],1.45,5)
for i,m in enumerate(['phosphate','blue','red','dichromate','phosphate'],1):
 openShoes=i==5
 for worn in [0,1]:
  for s in [-1,1]:
   a=pi if s<0 else 0
   ring(m,81,114,-3,2,n=19,a=a-1.06,s=2.09)
   ring('steel807',111,114,-15,15,n=23,a=a-1.06,s=2.09)
   ring('scuff' if worn else '512_ash',114,115 if worn else 122,-14,14,n=24,a=a-.98,s=1.96)
   for k in [-1,1]:
    cyl('phosphate',4.5,2,3,(0,s*84,35*k),X,9)
    cyl('agedIron',3.5,2,3,(0,s*76,50*k),X,9)
    path('steel807',[(0,57*s,k*93),(0,41*s,82*k),(0,33*s,k*82)],8,5)
   cyl('zinc',6,2,13,(0,s*98,0),n=8)
   ring('dichromate',4,12,12,15,(0,s*98,0),n=14)
   cyl('phosphate',4,13,16,(0,s*98,0),n=6)
   spring(0,86*s,94,49,7,3.7,10,'oxide' if s<0 else 'zinc')
  spring(-72,72,-64,-64,7,4.5,14,'zinc')
  box('agedIron',(0,0,49),7,160,12,2)
  cyl('zinc',6,-44,44,(0,0,-82),Y,9)
  ring('dichromate',6,12,4,9,(0,0,-82),Y,12)
  for k in range(8):ring('phosphate',6,7,-20+3*k,-18+3*k,(0,0,-82),Y,8)
  emit(('r80shoeLoose' if worn else 'r80shoeFresh') if openShoes else ('wear513Shoe' if worn else 'r6shoe')+str(i))
for i in [1,2,3]:
 m='agedIron' if i==1 else 'phosphate' if i==2 else 'iron111'
 strip(m,[(124,-54),(128,-54),(130,-49),(129,3),(125,8),(112,14),(90,14),(78,9),(31,9),(31,4),(76,4),(90,8),(112,8),(124,0),(124,-54)],n=56)
 ring('steel807',32,76,9,10,n=48)
 ring('phosphate',112,115,13.5,14.3,n=48)
 for p in circle(57):ring('phosphate',6,8,10,10.5,p,n=12)
 for j in range(3+i):
  h=-47+8*j
  ring('iron111' if i==1 else 'satin111',128,134,h,h+3,n=40)
 if i==3:
  for j in range(17):
   a=tau*j/17
   ring('phosphate',91,109,14,15,n=2,a=a,s=.19)
 emit('r6drum'+str(i))
for s in [-1,1]:
 for r,h,H,m in [(12,22,30,'phosphate'),(16,26,31,'epdm'),(13,31,35,'epdm'),(8,35,42,'zinc')]:
  cyl(m,r,h if s>0 else -H,H if s>0 else -h,(0,0,0),Y,12)
 cyl('agedIron',11,-13,20,(0,s*31,0),X,10)
cyl('iron111',17,-24,24,axis=Y)
cyl('agedIron',10,-24,6)
nut((12,0,0),9)
# Offset neck for the valve on top of rear cylinder
path('iron111',[(0,22,0),(6,41,14),(7,41,24)],7)
emit('r6cylinder1')
for name in ['hub1','rearHub1']:
 rear=name=='rearHub1'
 cyl('phosphate',21,-580 if rear else -54,25,n=20)
 ring('iron111',21,67,-16 if not rear else -8,-8 if not rear else 7,n=36)
 ring('steel807',20,34,-7,20,n=26)
 strip('zinc',[(18,17),(27,17),(27,22),(23,23),(21,27),(18,27),(18,17)],n=24)
 ring('phosphate',18,21,27,29,n=24)
 # Tapered roller inspection face
 ring('phosphate',21,37,-42,-31,n=24)
 ring('steel807',34,38,-47,-39,n=28)
 for p in circle(28,15):
  cyl('satin111',4,-46,-38,p,X,7)
 for p in circle(57):
  cyl('phosphate',9,-20,-13,p,X,8)
  cyl('steel807',6,-13,72,p,X,10)
  ring('phosphate',5,7,3,10,p,n=10)
  for j in range(6):strip('agedIron',[(6,34+j*6),(6.45,35+j*6),(6,36+j*6)],p,n=8)
 emit('r6'+name)
for r,h,H,m,n in [(6,-10,0,'steel807',12),(10,0,9,'brass',6),(5.3,9,14,'steel807',10),(6.7,14,16,'zinc',12),(5.5,16,18,'iron111',10)]:
 cyl(m,r,h,H,axis=Z,n=n)
cyl('phosphate',2,18,18.7,axis=Z,n=9)
emit('r6bleed')
for name,r,depth in [('Small',10,7),('Stud',13,9),('Castle',19,11)]:
 cyl('phosphate',r*.6,-40,1,n=12)
 ring('zinc',r*.52,r*1.25,-3,0,n=16)
 cyl('steel807',r,0,depth,n=6)
 cyl('phosphate',r*.5,depth,depth+1,n=10)
 if name=='Castle':
  for j in range(6):ring('steel807',11,16,depth,depth+7,n=3,a=j*pi/3,s=.61)
  cyl('iron111',10,depth,depth+7,n=10)
  path('dichromate',[(14,-21,0),(14,20,0),(22,24,1),(23,21,3),(13,17,4),(13,4,3)],1.7,6)
 emit('r6160'+name)
# Native Barstow arm and steering detail. Reference the native meshes'
# recentered pivot coordinates. Reinforce the real sleeve and bushings.
for suffix,sgn in [('L',-1),('R',1)]:
 for name,x,y,z,x1,y1,z1,x2,y2,z2 in [
  ('lower',211,-100,-45,-217,-151,11,-115,228,21),
  ('upper',121,-32,-9,-126,62,0,-126,-131,0),
  ('tie',211,10,-17,-204,-7,0,-204,-7,0)]:
  # The grease nipple is on the underside of lower ball joints.
  c=(x*sgn,y,z)
  d=1 if name!='lower' else -1
  r=26 if name=='lower' else 19 if name=='tie' else 22
  axis=(0,0,d)
  strip('epdm',[(0,-11),(r-4,-11),(r+1,-6),(r+1,-3),(r-3,0),(r+2,4),(r,9),(r-5,11),(0,11)],c,axis,n=16)
  ring('zinc',r-2,r+1,-1,1,c,axis,16)
  cyl('iron111',r-3,9,16,c,axis,16);cyl('dichromate',5,16,22,c,axis,6)
  cyl('zinc',3.8,21,26,c,axis,8)
  if name!='tie':
   for a,b,h in [(x1,y1,z1),(x2,y2,z2)]:
    c=(a*sgn,b,h)
    ring('iron111',22,25,-22,22,c,Y,16)
    for end in [-1,1]:
     ring('epdm',9,23,end*23-3,end*23+3,c,Y,16)
     ring('zinc',6,11,end*26-2,end*26+2,c,Y,12)
  else:
   c=(114*sgn,7,1)
   cyl('iron111',14,-43,43,c,X,12)
   for i in [-1,1]:
    ring('zinc',12,17,i*34-6,i*34+6,c,X,12)
    nut((c[0]+i*34,6,-17),6,(0,0,-1))
    for j in range(4):ring('phosphate',9,11,i*(45+j*3),i*(45+j*3)+1,c,X,10)
  emit('r80'+name+suffix)
# Insulator and retaining plate on the stock front springs
for z in [-76,73]:
 ring('epdm',44,64,z,z+6,axis=Z,n=24)
 ring('agedIron',52,65,z+6,z+9,axis=Z,n=24)
emit('r80spring')
# HD leaf packs. Flat arc, center bolt, clamps, nested steel and liners.
for i,m in [(1,'agedIron'),(2,'phosphate')]:
 for j in range(4+i):
  l=635-80*j
  shape=[(l*t/11,103*(l*t/6985)**2-j*10) for t in range(-11,12)]
  slab(m,-29,29,shape+[(y,z-9) for y,z in reversed(shape)])
 for s in [-1,1]:
  ring('iron111',20,28,-32,32,(0,s*635,103),X,18)
  ring('epdm',9,22,-37,37,(0,s*635,103),X,16)
  cyl('zinc',9,-46,46,(0,s*635,103))
  for x in [-35,35]:
   box('iron111',(x,s*635,159),11,41,137,3)
   path('steel807',[(x,s*46,-72),(x,s*46,62),(x,s*12,76),(x,0,76)],5)
   cyl('zinc',7,-78,-64,(x,s*46,0),Z,6)
  ring('epdm',9,21,-44,44,(0,s*635,210),X,12)
  cyl('steel807',10,-48,48,(0,s*635,210),n=9)
  for x in [-30,30]:box('iron111',(x,298*s,7),5,22,53,1)
  box('iron111',(0,298*s,33),65,22,4)
 box('iron111',(0,0,-59),88,129,12,2)
 emit('r6leaf'+str(i))
for n,m in enumerate(['dark','blue','red'],1):
 strip('iron111',[(0,-50),(48,-50),(56,-30),(54,32),(44,52),(0,52)],axis=Z,n=16)
 for x in [-48,48]:
  for y in [-52,52]:
   cyl(m,14,-47,52,(x,y,0),Z,10)
   nut((x,y,52),10,Z)
 box(m,(0,0,45),104,128,17,6)
 cyl('phosphate',32,54,72,axis=Z,n=20);nut((0,0,72),11,Z)
 cyl('agedIron',40,-82,77,axis=Y,n=12)
 cyl('satin111',16,-92,-79,axis=Y,n=12)
 for z in [-44,0,44]:ring('iron111',38,43,z,z+6,axis=Y,n=14)
 path('iron111',[(0,4,-30),(0,102,-61),(82,107,-90)],17)
 emit('r6box'+str(n))

# Bleed set hangs from the nipple. Clear side gauge in translucent blue
# glass with an open sight window. Bubbles are independent mesh islands.
for step in [0,1,2,3]:
 cyl('brass',8,-9,-4,axis=Z,n=6);cyl('iron111',5,-4,5,axis=Z,n=10)
 start=(0,0,15);b=(131,0,-142)
 tube=[start,(0,0,29),(7,0,46),(20,0,54),(46,0,57),(65,0,53),(83,0,38),(89,0,17),(92,0,-59),(103,0,-81),(119,0,-89),(131,0,-106),(131,0,-124)]
 path('dichromate' if step>0 else 'glass',tube,5.5,10)
 if step<3:
  for z in [-55,-44,-24,-17,1,12]:
   if step==2 and z!=-24: continue
   if step>0:cyl('ivory',5.9,z,z+5,(91-.04*z,0,0),axis=Z,n=9)
 # A clear sight strip through the collection bottle
 strip('glass',[(0,-69),(32,-69),(36,-62),(36,1),(31,8),(20,15),(15,15),(15,24)],b,Z,24,a=.58,s=tau-1.16)
 ring('steel807',30,36,-69,-63,b,Z,n=24)
 cyl('epdm',21,14,25,b,Z,n=20)
 for j in range(6):
  h=-57+j*10
  ring('ivory',35,37,h,h+1.7,b,Z,n=5,a=.18,s=.43 if j%2 else .24)
 if step:
  cyl('dichromate',35,-63,-60+17*step,b,Z,n=20)
  ring('paper',31,35,-61+17*step,-59+17*step,b,Z,n=20)
  if step<3:
   for j in range(6-step*2):cyl('ivory',2,-60+17*step,-55+17*step,(149+3*j,-10+3*j,-142),Z,8)
 # Spring hook on the bottle clips over the upper caliper pin. The clear
 # section runs beside it so it can be watched without crouching.
 for side in (-1,1):
  path('steel807',[(129,side*17,-123),(115,side*20,-121),(64,side*24,-117),(51,side*18,-105),(49,side*18,-42),(42,side*13,-22),(35,side*9,-18),(27,side*6,-23),(27,side*6,-34)],2.7,7)
 emit('r80bleed'+str(step))
# Press tooling and new consumables in the hand
def cartridge(c):
 ring('steel807',24,29,-11,12,c,Z,24)
 ring('agedIron',14,17,-10,11,c,Z,24)
 for k in range(16):
  a=tau*k/16
  cyl('satin111',3.8,-9,10,(c[0]+20*cos(a),c[1]+20*sin(a),c[2]),Z,7)
 ring('dichromate',16,26,8,10,c,Z,24)
cartridge((0,0,11))
emit('r80bearing')
def sleeve(c):
 ring('steel807',20,22,-19,19,c,Z,20)
 ring('epdm',11,20,-22,22,c,Z,20)
 ring('zinc',7,11,-24,24,c,Z,16)
sleeve((-28,23,24));sleeve((25,23,24))
def swivel(c):
 cyl('iron111',22,-21,4,c,Z,16)
 ring('zinc',16,24,-6,-4,c,Z,16)
 for j in [5,11]:cyl('epdm',22-(j-5)*.68,j-1,j+4,c,Z,16)
 cyl('steel807',9,14,28,c,Z,12)
 nut((c[0],c[1],c[2]+28),11,Z)
swivel((0,-26,21))
emit('r80pivots')
cyl('steel807',20,-5,110,axis=Z,n=20);cyl('epdm',31,-10,-3,axis=Z,n=24)
emit('r80die')
for i in range(3):
 # The C frame bridges *over* a shaft lying on the floor. A moving
 # screw, stepped socket and receiving cup share the cross axis.
 slab('oxide',-11,11,[(-81,-14),(-57,-14),(-57,40),(-47,52),(45,52),(58,42),(58,-15),(80,-15),(80,51),(69,67),(48,74),(-46,74),(-66,69),(-81,51)],3)
 for d in [-1,1]:
  path('iron111',[(d*10,-70,24),(d*10,-68,50),(d*10,-49,63),(d*10,46,63),(d*10,69,50),(d*10,68,26)],2.5,6)
 ring('steel807',17,24,-88,-44,axis=Y,n=18)
 ring('iron111',20,27,-51,-43,axis=Y,n=18)
 ring('agedIron',10,19,51,83,axis=Y,n=16)
 extent=155-19*i
 cyl('steel807',9,33-i*12,extent,axis=Y,n=12)
 for h in range(85,extent-12,6):ring('iron111',8,10,h,h+2,axis=Y,n=10)
 cyl('zinc',14,extent-8,extent+8,axis=Y,n=6)
 cyl('zinc',5,-40,42,(0,extent,0),X,8)
 cyl('phosphate',8,-43,-38,(0,extent,0),X,8)
 cyl('phosphate',8,40,45,(0,extent,0),X,8)
 cyl('zinc',15,32-i*12,41-i*12,axis=Y,n=14)
 emit('r80vise'+str(i))
ring('dichromate',17,21,-2,2,axis=Y,n=13,a=.55,s=tau-.99)
for x in [-9,9]:ring('dichromate',2.5,4.5,-2,2,(x,0,20),Y,n=9)
emit('r80circlip')
# Oxide tracks and rubber fatigue on otherwise serviceable parts.
for key in ['lower','upper','tie']:
 for suffix,sgn in [('L',-1),('R',1)]:
  xyz={'lower':(211,-100,-45,26),'upper':(121,-32,-9,22),'tie':(211,10,-17,19)}[key]
  x,y,z,r=xyz
  ring('patina',r-2,r+2,-7,3,(x*sgn,y,z),Z,10,1.5,2.45)
  for j in (0,1):
   ring('agedIron',r-1,r+2,7,9,(x*sgn,y,z),Z,5,j*2,.5)
  emit('r80aged'+key+suffix)
# Caliper weeping and overheated guide-pin cupping at the exposed edges
for level in [1,2]:
 for s in (-1,1):
  c=(0,-9,45*s)
  ring('patina',10,16,37,39,c,X,14,a=.4,s=4.1)
  if level==2:
   ring('oil',9,13,39,41,c,X,12,a=2.9,s=3.5)
   path('512_wet',[(38,-16,45*s),(33,-12,45*s-13),(32,-19,45*s-23)],2)
   for z in [-48,48]:ring('512_oxidized',14,17,-23,14,(0,-8,z),X,9,a=2.5,s=1.48)
 emit('r80stain'+str(level))
# Bleed fitting and flex hose end collars, crimps and union.
def emitHose(label,mirror):
 if mirror:
  flipped=[V((v.x,-v.y,v.z)) for v in vs]
  reverse=[tuple(reversed(face)) for face in fs];mats=list(keys)
 emit(label)
 if mirror:
  vs.extend(flipped);fs.extend(reverse);keys.extend(mats)
  emit(label+'L')
for k in ['hose','rearHose']:
 front=k=='hose'
 points=([(0,0,0),(4,-29,18),(5,-70,38),(-3,-92,54),(-24,-108,72),(-62,-111,84),(-114,-104,94),(-185,-54,115),(-226,-17,117)]
         if front else [(0,0,0),(-37,-26,24),(-75,-64,101),(-146,-62,163),(-237,0,177)])
 path('epdm',points,8 if front else 7,10)
 for c,p in [(points[0],points[1]),(points[-1],points[-2])]:
  u=tuple((V(p)-V(c)).normalized())
  cyl('steel807',9,2,28,c,u,12)
  for h in (7,14,21):ring('iron111',8,10,h,h+2,c,u,n=12)
  cyl('dichromate',11,-7,4,c,u,6)
 if front:
  # Crushed washers sandwich the banjo eye, tab on chassis holds union
  ring('brass',7,14,-11,8,n=16)
  for a in [-13,8]:ring('dichromate',7,12,a,a+2,n=12)
  cyl('satin111',10,10,22,n=6)
  u=tuple((V(points[6])-V(points[5])).normalized())
  cyl('steel807',11,-9,34,points[5],u,12)
  cyl('dichromate',14,8,19,points[5],u,6)
  ring('phosphate',10,13,0,4,points[5],u,n=12)
  box('agedIron',points[-1],11,47,24,2)
  nut((-222,-2,117),8)
  for i in range(4):
   u=tuple((V(points[2])-V(points[1])).normalized())
   ring('agedIron',8,9,1+4*i,2.4+4*i,points[1],u,n=10)
 else:nut((0,0,0),10)
 emitHose('r6'+k+'1',front)

# Coppery spots on the backing plate and fretting at the rear of the
# bearing cone. Follow the rollers and grease seal rather than hanging a
# flat damage decal beyond the hub nut.
for severity in [1,2]:
 for j in range(7):
  a=j*tau/7
  ring('agedIron' if severity==1 else 'patina',28,34,-45,-42,n=3,a=a,s=.21+sin(j)*.12)
  ring('agedIron',21,26,21.5,23.4,n=4,a=-a,s=.54)
 if severity==2:
  for j in range(4):
   a=j*tau/4
   path('oil',[(22,21*cos(a),21*sin(a)),(21,26*cos(a),26*sin(a)),(19,31*cos(a+.1),31*sin(a+.1)),(17,34*cos(a+.18),34*sin(a+.18))],2.3,5)
  ring('512_wet',18,24,24,25,n=20)
 emit('r80grease'+str(severity))
 for j in range(9):
  t=tau*j/9+.11*cos(4*j)
  stain(115,4.2,14.54,t,.55+.18*cos(j),j,'patina' if j%2 else 'agedIron',11)
  stain(83,2.1,12.47,t,.38+.17*sin(j),3*j,'agedIron' if j%3 else '512_oxidized',9)
  ring('patina',129,130.8,-48,-37,n=4,a=t,s=.12+.035*j)
 if severity==2:
  for j in (0,4,6,9,16,17,23,29):
   ring('512_groove' if j%2 else 'agedIron',122.9,124.3,-37+j,-36+j,n=42)
  for j in range(7):
   a=j*tau/7
   stain(106,2.4,14.3,a,.52+.18*cos(j),j,'512_heat',8)
 emit('r80bell'+str(severity))
 for i in [1,2]:
  u=tuple((V(points[i+1])-V(points[i])).normalized())
  for dist in [23,41,47]:
   ring('scuff',6.8,7.8,dist,dist+1.6,points[i],u,n=7,a=i,s=3.3)
  ring('patina',8,9.6,19,22,points[0],tuple((V(points[1])-V(points[0])).normalized()),n=8,a=i,s=2.4)
 if severity==2:
  path('512_wet',[(-21,-13,13),(-18,-12,10),(-16,-15,1),(-19,-12,-13)],3.3,7)
  cyl('oil',4,-18,-11,(-19,-12,0),axis=Z,n=8)
  path('dark',[(-54,-49,62),(-56,-53,63),(-58,-53,60)],1.8,6)
 emit('r80flex'+str(severity))
 # Following the flex between the union and first crimp, not a generic stain.
 for a,b in [((4,-29,18),(5,-70,38)),((-62,-111,84),(-114,-104,94))]:
  u=tuple((V(b)-V(a)).normalized())
  for n in [11,13,21,32]:
   ring('scuff',7.8,8.6,n,n+1.4,a,u,n=6,a=.4+n*.13,s=2.7)
 ring('patina',13,14.4,-2,4,n=9,a=1.1,s=1.9)
 if severity==2:
  path('512_wet',[(10,0,6),(13,-4,0),(14,-4,-13),(14,-6,-16)],2.4,7)
  cyl('oil',3,-21,-14,(14,-6,0),axis=Z,n=8)
  path('dark',[(12,-43,30),(13,-45,25),(14,-47,26)],1.8,6)
 emitHose('r80frontFlex'+str(severity),True)
