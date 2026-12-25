"""Build worn diagnostic witnesses and repair kits in Blender, then export the
actual loop triangles with Shadetree's common BeamNG Collada serializer.
Run from project with ../render143/runtime/python.exe service068.py
"""
import sys,os
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy
from mathutils import Vector,Euler
from pathlib import Path
import json,numpy as np
from math import sin,cos,pi
out=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((out/'main.materials.json').read_text())
source=Path("models.py").read_text()
exec(source[source.index("verts=[]"):source.index("def lathe(")])
exec(source[source.index("def save(label):"):source.index("def ring(")])
bpy.ops.wm.read_factory_settings(use_empty=True)
def piece(k,coords,polys):
 m=bpy.data.meshes.new(k);m.from_pydata(coords,[],polys);m.update()
 assert not m.validate()
 obj=bpy.data.objects.new(k,m);bpy.context.scene.collection.objects.link(obj)
 obj['shade']=k
def ring(k,c,r,h,w,ang=(0,0,0),n=24,a=0,s=2*pi):
 p=[];t=[];mat=Euler(ang).to_matrix()
 for j in range(n+1):
  b=a+s*j/n
  for d,z in [(r-w,0),(r,0),(r,h),(r-w,h)]:
   p.append(mat@Vector((cos(b)*d,sin(b)*d,z))+Vector(c))
  if j:
   for i in range(4):
    x=(j-1)*4+i;y=(j-1)*4+(i+1)%4
    t.append((x,y,y+4,x+4))
 if s<2*pi:
  t.extend([(3,2,1,0),(n*4,n*4+1,n*4+2,n*4+3)])
 piece(k,p,t)
def pin(k,c,r,h,ang=(0,0,0),n=20):
 bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=h,location=c,rotation=ang)
 bpy.context.object['shade']=k
def emit(key):
 bpy.context.view_layer.update()
 for obj in list(bpy.context.scene.objects):
  m=obj.data
  m.calc_loop_triangles()
  for f in m.loop_triangles:
   tri(obj['shade'],*(tuple(obj.matrix_world@m.vertices[j].co) for j in f.vertices))
  bpy.data.objects.remove(obj,do_unlink=True)
  bpy.data.meshes.remove(m)
 save(key)
# grease from a split seal and torn pivot bushing. Centred on the Barstow
# mesh extrema measured from the local DAE. Mirror only across car center.
def torn(x,y,z,r):
 ring('rubber',(x,y,z),r,.008,.006)
 ring('oil',(x,y,z+.006),r+.0004,.006,.006)
 ring('rubber',(x,y,z+.007),r+.001,.007,.005,a=.78,s=4.38)
 ring('scuff',(x,y,z+.014),r-.001,.003,.004)
 for a in [0,.28,1.7,3.08,5.9]:
  pin('oil',(x+cos(a)*r,y+sin(a)*r,z+.002),.0028,.017,(0,.13,a),7)
for side,sgn in [('L',-1),('R',1)]:
 for name,x,y,z,ix,iy,iz in [('Lower',.211,-.10,-.045,-.217,-.151,.011),('Upper',.121,-.032,-.009,-.126,.062,0)]:
  torn(x*sgn,y,z,.029 if name=='Lower' else .024)
  ring('rubber',(ix*sgn,iy,iz),.026,.027,.008,(pi/2,0,0),22,.3,4.7)
  ring('patina',(ix*sgn,iy,iz),.019,.031,.005,(pi/2,0,0),21,1.8,3.8)
  emit('wear068'+name+side)
 torn(.211*sgn,.01,-.017,.021)
 emit('wear068Tie'+side)
for name in ['Arm','Tie']:
 torn(0,0,-.008,.027 if name=='Arm' else .022)
 emit('wear068'+name)
for name,z in [('Spring',-.047),('Coil',.023)]:
 for i in range(3):
  ring('patina',(0,0,z+.005*i),.064,.005,.016,n=10,a=.22+i*.18,s=1.7)
 emit('wear068'+name)
for name,x,y,z in [('Leaf',.565,.041,.049),('Back',0,.595,.123),('Link',0,.224,.065)]:
 ring('patina',(x,y,z),.022,.041,.011,(0,pi/2,0),18,.6,5.2)
 emit('wear068'+name)
for name,r,z in [('Pot',.044,.046),('Cast',.027,.035),('Big',.034,.052),('Cup',.026,0)]:
 for s in [-1,1]:
  ring('patina',(s*r,-.008,z),.016,.006,.008,(0,pi/2*s,0),17,.3,5.1)
  for j in range(3):
   pin('oil',(s*r,-.01+.004*j,z-.019),.0025,.029-.005*j,(0,0,0),7)
 emit('wear068'+name)
ring('ash',(0,0,0),.043,.028,.016)
ring('steel807',(0,0,.028),.038,.01,.011)
ring('oil',(0,0,.036),.036,.003,.007)
for a in range(16):
 ring('scuff' if a%2 else 'chrome',(0,0,.039),.037,.001,.009,n=3,a=a*pi/8,s=.14)
emit('u5release068')
ring('ash',(0,0,0),.136,.012,.041,n=54)
ring('agedIron',(0,0,.01),.114,.029,.014,n=54)
ring('steel807',(0,0,.037),.105,.005,.021,n=54)
for i in range(18):
 a=pi*i/9
 ring('nickel' if i%3 else 'scuff',(0,0,.04),.091,.005,.06 if i not in (1,2,3) else .031,n=4,a=a,s=.295)
 ring('patina',(0,0,-.001),.117,.002,.019,n=5,a=a,s=.1+.09*cos(a))
emit('u5diaphragm068')
for x in [-.063,.063]:
 pin('agedIron',(x,0,.018),.022,.032)
 pin('brass',(x,0,.038),.006,.009,n=6)
 for a in range(4):
  b=a*pi/2;ang=(0,pi/2,b)
  for k,r,h,t in [('steel807',.013,.026,.029),('ash',.017,.019,.048),('nickel',.018,.003,.041)]:
   pin(k,(x+cos(b)*t,sin(b)*t,.018),r,h,ang)
emit('u5jointKit068')
# A faint rubbed band with directional scallops. Unit radius, centered on
# the rolling surface. A transform fits this to the mounted tire in GE.
for i in range(29):
 ring('scuff' if i%4 else 'ash',(0,0,-.028),1.002,.052,.018,n=4,a=2*pi*i/29,s=.17+.025*cos(i*3))
emit('wear068Shoulder')
