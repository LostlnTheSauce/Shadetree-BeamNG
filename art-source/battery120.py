"""Battery posts, cast lead clamps and corrosion, modelled in Blender. Millimetres in, metres out.
    ../render143/runtime/python.exe battery120.py [preview folder]
Production cables keep their routes. Only the ends are replaced, starting from
the art tagged v1.1.9-candidate, so running this again gives the same result.
Reference: tapered lead posts, split clamp with a cross bolt, white sulfate on
the lead and blue-green copper salts where the cable enters."""
from pathlib import Path
import sys,json,subprocess,random
sys.path.insert(0,str(Path('../blender9').resolve()))
import bpy,bmesh
import numpy as np
from math import sin,cos,pi,radians
from mathutils import Vector as V,Matrix,noise
from xml.etree import ElementTree as ET
out=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((out/'main.materials.json').read_text())
new={'lead120':(.33,.34,.36,.55,.56),'leadDull120':(.25,.26,.265,.28,.78),'sulfate120':(.80,.83,.80,0,.97),'verdigris120':(.10,.44,.40,0,.93),'verdPale120':(.40,.70,.64,0,.96),'eaten120':(.085,.105,.095,.1,.9)}
extra={}
for k,(r,g,b,m,h) in new.items():
 k='stg_'+k;extra[k]=materials[k]={'name':k,'mapTo':k,'class':'Material','version':1.5,'Stages':[{'baseColorFactor':[r,g,b,1],'metallicFactor':m,'roughnessFactor':h},{},{},{}]}
(out/'battery120.main.materials.json').write_text(json.dumps(extra,indent=1))
source=Path('models.py').read_text()
exec(source[source.index('verts=[]'):source.index('def lathe(')])
exec(source[source.index('def save(label):'):source.index('def ring(')])
bpy.ops.wm.read_factory_settings(use_empty=True)
soup=[]
def add(k,xyz,nrm):soup.append((k,np.asarray(xyz,float),np.asarray(nrm,float)))
def old(name):
 text=subprocess.run(['git','show','v1.1.9-candidate:'+str((out/f'stg_{name}.dae').as_posix())],capture_output=True,check=True).stdout
 doc=ET.fromstring(text)
 v,n=[np.array(a.text.split(),float).reshape(-1,3) for a in doc.findall('.//{*}float_array')]
 r=[]
 for g in doc.findall('.//{*}triangles'):
  t=np.array(g.find('{*}p').text.split(),int).reshape(-1,3,2)
  r.append((g.attrib['material'][4:],v[t[:,:,0]]*1000,n[t[:,:,1]]))
 return r
def take(bm,k,at,angle=38,pick=None):
 """Triangles of a bmesh with smooth normals inside the angle."""
 bmesh.ops.triangulate(bm,faces=list(bm.faces));bm.normal_update()
 co=cos(radians(angle));groups={}
 for f in bm.faces:
  if f.calc_area()<1e-7:continue
  key=pick(f) if pick else k
  p,n=groups.setdefault(key,([],[]))
  ps,ns=[],[]
  for l in f.loops:
   near=[g.normal*g.calc_area() for g in l.vert.link_faces if g.normal.dot(f.normal)>co]
   s=sum(near,V((0,0,0)));ps.append(tuple(l.vert.co+V(at)));ns.append(tuple(s.normalized() if s.length else f.normal))
  p.append(ps);n.append(ns)
 bm.free()
 for key,(p,n) in groups.items():add(key,p,n)
def emit(label):
 for k,p,n in soup:
  if not len(p):continue
  faces.setdefault('stg_'+k,[]).extend(range(len(verts),len(verts)+3*len(p)))
  verts.extend((p.reshape(-1,3)*.001).tolist());normals.extend(n.reshape(-1,3).tolist())
 soup.clear();save(label)
def bevel(bm,w,seg=2,angle=30):
 e=[x for x in bm.edges if len(x.link_faces)==2 and x.calc_face_angle(0)>radians(angle)]
 bmesh.ops.bevel(bm,geom=e,offset=w,segments=seg,profile=.6,affect='EDGES',clamp_overlap=True)
def extrude(pts,z0,z1):
 bm=bmesh.new();f=bm.faces.new([bm.verts.new((x,y,z0)) for x,y in pts])
 g=bmesh.ops.extrude_face_region(bm,geom=[f])['geom']
 bmesh.ops.translate(bm,verts=[v for v in g if isinstance(v,bmesh.types.BMVert)],vec=(0,0,z1-z0))
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));return bm
def cone(r1,r2,a,b,n=28):
 a,b=V(a),V(b);d=b-a;bm=bmesh.new()
 bmesh.ops.create_cone(bm,cap_ends=True,segments=n,radius1=r1,radius2=r2,depth=d.length,matrix=Matrix.Translation((a+b)/2)@d.to_track_quat('Z','Y').to_matrix().to_4x4())
 return bm
def post(at,r):
 """Tapered lead post standing in its moulded collar. at is the clamp middle."""
 for r1,r2,a,b in [(13.2,12.4,-12,-9.4),(r+.7,r-.5,-9.4,10.6)]:
  bm=cone(r1,r2,(0,0,a),(0,0,b),32);bevel(bm,.8);take(bm,'lead120',at)
def clamp(at,plus):
 """Split ring, two ears, cross bolt, crimped barrel and sleeve."""
 ri,ro,g=9.1,15.2,2.1
 a0=np.arcsin(g/ro);b0=np.arcsin(g/ri)
 pts=[(ro*sin(t),ro*cos(t)) for t in np.linspace(.62,2*pi-.62,44)]
 pts+=[(-8.6,16.5),(-8.6,30),(-g,30),(-g,ri*cos(b0))]
 pts+=[(ri*sin(t),ri*cos(t)) for t in np.linspace(2*pi-b0,b0,40)][1:-1]
 pts+=[(g,ri*cos(b0)),(g,30),(8.6,30),(8.6,16.5)]
 bm=extrude(pts,-7.4,7.4);bevel(bm,.9);take(bm,'lead120',at)
 # Cast rim round the top of the ring.
 for x,n,rad in [(-1,6,6.4),(1,6,6.4)]:
  bm=cone(rad,rad,(x*8.7,23.4,0),(x*13.4,23.4,0),n);bevel(bm,.55);take(bm,'nickel',at)
 bm=cone(7.4,7.4,(-9.7,23.4,0),(-8.5,23.4,0),24);take(bm,'nickel',at)
 bm=cone(3,3,(-9,23.4,0),(18.2,23.4,0),16);bevel(bm,.4);take(bm,'nickel',at)
 # Barrel: a neck off the ring, then the tube the copper is crimped into.
 bm=extrude([(-8,-11),(8,-11),(9,-20),(8.6,-30),(-8.6,-30),(-9,-20)],-6.6,6.2);bevel(bm,1.6,3);take(bm,'lead120',at)
 bm=cone(9.7,9.7,(0,-24,-1),(0,-42,-1),28);bevel(bm,.8);take(bm,'lead120',at)
 for y in (-29.5,-36):
  bm=cone(10.3,10.3,(0,y,-1),(0,y-1.6,-1),28);bevel(bm,.5);take(bm,'leadDull120',at)
 bm=cone(8.9,8.9,(0,-41,-1),(0,-57,-1),24);bevel(bm,.9);take(bm,'red' if plus else 'dark',at)
 # Raised + or – on the front of the neck.
 bm=extrude([(-4.4,-17),(4.4,-17),(4.4,-19.2),(-4.4,-19.2)],6,7.3);bevel(bm,.3);take(bm,'leadDull120',at)
 if plus:
  bm=extrude([(-1.1,-13.7),(1.1,-13.7),(1.1,-22.5),(-1.1,-22.5)],6,7.3);bevel(bm,.3);take(bm,'leadDull120',at)
def crud(level,seed):
 """Deposits grow at the seams first. Spots merge into one crust."""
 rnd=random.Random(seed*100+level);spots=[]
 green=seed==2
 def put(x,y,z,r,flat=.62):spots.append((V((x,y,z)),r,flat))
 def around(r,z,n,size,a=0,b=2*pi):
  for i in range(n):
   t=rnd.uniform(a,b);q=r+rnd.uniform(-1.2,1.2)
   put(q*sin(t),q*cos(t),z+rnd.uniform(-1,1),size*rnd.uniform(.55,1.3))
 n=[None,(46,26,24),(130,90,80),(210,170,150)][level];s=[None,.62,1.05,1.5][level]
 lean=rnd.uniform(0,2*pi)
 around(10.4,7.6,n[0],s,lean,lean+[0,2.4,5,6.28][level])          # round the post
 around(15.6,-6.6,n[1],s*1.15,lean+pi,lean+pi+[0,2,4.4,6.28][level]) # under the ring
 for i in range(n[2]):                                             # where the cable enters
  t=rnd.uniform(0,2*pi);r=[0,9.4,10,10.8][level];put(r*sin(t),rnd.uniform(-43,-20),-1+r*cos(t),s*rnd.uniform(.5,1.25))
 if level>1:
  for i in range([0,0,40,110][level]):put(rnd.choice((-1,1))*rnd.uniform(5,12),rnd.uniform(16,29),rnd.uniform(-6,7),s*rnd.uniform(.5,1.1))
 if level==3:
  # Heavy growth creeps down onto the case.
  for i in range(170):
   t=rnd.uniform(0,2*pi);r=rnd.uniform(12,27)*(.8+.35*sin(t*2+lean));put(r*sin(t),r*cos(t),-13.4+rnd.uniform(-.4,1.2),rnd.uniform(.7,2.0),.5)
  for i in range(90):put(rnd.uniform(-9,9),rnd.uniform(-22,-9),rnd.uniform(4,8.5),rnd.uniform(.9,2.4))
 bm=bmesh.new()
 for p,r,flat in spots:
  bmesh.ops.create_icosphere(bm,subdivisions=2,radius=r,matrix=Matrix.Translation(p)@Matrix.Diagonal((1,1,flat if abs(p.z)>5 else 1,1)))
 me=bpy.data.meshes.new('crud');bm.to_mesh(me);bm.free()
 ob=bpy.data.objects.new('crud',me);bpy.context.scene.collection.objects.link(ob)
 m=ob.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=[0,.28,.36,.46][level]
 bpy.context.view_layer.update()
 done=bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
 bm=bmesh.new();bm.from_mesh(done);bm.normal_update()
 off=V((seed*31.7,level*17.3,5))
 move=[(v,v.normal*(noise.noise(v.co*1.1+off)*.5+noise.noise(v.co*2.9+off)*.4)*[0,.45,.7,1][level]) for v in bm.verts]
 for v,d in move:v.co+=d
 bm.to_mesh(done);bm.free();ob.modifiers.clear();ob.data=done
 m=ob.modifiers.new('d','DECIMATE');m.ratio=min(1,[0,2600,6500,11000][level]/max(1,sum(len(f.vertices)-2 for f in done.polygons)))
 bpy.context.view_layer.update()
 done=bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
 bm=bmesh.new();bm.from_mesh(done);bpy.data.objects.remove(ob)
 def tint(f):
  c=f.calc_center_median();n=noise.noise(c*.14+off)*1.1+.16*noise.noise(c*.6+off)
  copper=(.42 if c.y<-17 else -.12)+(.30 if green else -.16)+n
  if copper>.34:return 'verdigris120'
  if copper>.08:return 'verdPale120'
  return 'eaten120' if level==3 and noise.noise(c*.5-off)>.44 else 'sulfate120'
 take(bm,None,(0,0,0),80,tint)
built=[]
for i,label in [(1,'m4battery1'),(2,'m4battery2')]:
 for k,p,n in old(label):
  if k!='nickel':add(k,p,n)
 for s in (-1,1):post((s*77,0,36),8.6 if s>0 else 8.0)
 emit(label);built.append(label)
for name,at in [('m4%s',(510,618,45)),('free130%s',(510,510,26)),('rearOn160%s',(0,0,36)),('rearFree160%s',(0,-108,17))]:
 for key,s in [('ground',-1),('positive',1)]:
  label=name%key;o=(at[0]+s*77,at[1],at[2])
  for k,p,n in old(label):
   c=p.mean(axis=1);near=(abs(c[:,0]-o[0])<24)&(c[:,1]>o[1]-(50 if k=='nickel' else 38))&(abs(c[:,2]-o[2])<30)
   # The old cap was a plain box in the cable's colour. Take all of it.
   near|=((abs(p[:,:,0]-o[0])<16.2)&(p[:,:,1]>o[1]-44)&(abs(p[:,:,2]-o[2])<30)).all(1)
   add(k,p[~near],n[~near])
  clamp(o,s>0);emit(label);built.append(label)
for level in (1,2,3):
 for seed in (1,2):crud(level,seed);emit(f'crud120_{level}{"ab"[seed-1]}')
# The driven car. Same frames as battery130.py and trunk160.py, meshes only:
# the names are already in stg400_installed.jbeam.
native=Path('native400.py').read_text()
ns={'__name__':'cell'}
native=native[:native.index("    j={'stg400_installed'")]
native='\n'.join(s for s in native.splitlines() if not s.startswith("(out/'sg4.main.materials.json')"))
# Keep both normals along every cast edge.
assert native.count('if name.lower().endswith((')==1
native=native.replace('if name.lower().endswith((','if name.startswith(("m4","rear160")) or name.lower().endswith((')
exec(native,ns)
for i in (1,2):
 k='m4battery'+str(i)
 for key,x,y,z in ((k,.510,.618,.009),('rear160'+k,.335,-3.49,-.101)):
  ns['add'](key,k,x,y,z);ns['add'](key,'tie130',x,y,z);ns['add'](key,'hex105',x,y+.066,z+.036)
for k in ('ground','positive'):
 ns['add']('m4'+k,'m4'+k);ns['add']('rear160m4'+k,'rearOn160'+k,.335,-3.49,-.101)
ns['materials'].update({'sg4_lead120':dict(extra['stg_lead120'],name='sg4_lead120',mapTo='sg4_lead120'),'sg4_leadDull120':dict(extra['stg_leadDull120'],name='sg4_leadDull120',mapTo='sg4_leadDull120')})
(Path('mod/vehicles/barstow')/'battery120.materials.json').write_text(json.dumps({k:ns['materials'][k] for k in ('sg4_lead120','sg4_leadDull120')},indent=1))
for k in ('m4battery2','rear160m4battery2'):
 # Batteries sharing a vertex position can't be shown one at a time.
 v=np.asarray(ns['parts'][k][0]);v[:,2]+=np.clip((v[:,2]-v[:,2].min())/.14,0,1)*.003;ns['parts'][k]=(v.tolist(),*ns['parts'][k][1:])
ns['emit']()
sys.path.insert(0,str(Path('.').resolve()))
import bounds1000
b=Path('mod/lua/ge/extensions/shadetree/bounds1000.lua');rows=b.read_text(encoding='utf-8')
import re
for path in sorted(out.glob('stg_*.dae')):
 k=path.stem[4:]
 if not (k.startswith('crud120_') or k in built):continue
 xs,ys,zs=zip(*bounds1000.positions(path));num=bounds1000.num
 row='  ["%s"]={x=%s,y=%s,z=%s,w=%s,l=%s,h=%s},'%(k,*(num((min(a)+max(a))/2) for a in (xs,ys)),num(min(zs)),*(num(max(a)-min(a)) for a in (xs,ys,zs)))
 rows,n=re.subn(r'(?m)^  \["%s"\]=.*$'%k,row,rows)
 if not n:rows=rows.replace('  ["wear513Corrosion"]',row+'\n  ["wear513Corrosion"]',1)
b.write_text(rows,encoding='utf-8',newline='\n')
if len(sys.argv)>1:
 folder=Path(sys.argv[1]);bpy.ops.wm.read_factory_settings(use_empty=True)
 def show(name,at):
  doc=ET.parse(out/f'stg_{name}.dae');v,n=[np.array(a.text.split(),float).reshape(-1,3) for a in doc.findall('.//{*}float_array')]
  for g in doc.findall('.//{*}triangles'):
   t=np.array(g.find('{*}p').text.split(),int).reshape(-1,3,2);p=v[t[:,:,0]].reshape(-1,3)+at
   me=bpy.data.meshes.new(name);me.from_pydata([tuple(x) for x in p],[],[(i,i+1,i+2) for i in range(0,len(p),3)])
   me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));me.normals_split_custom_set([tuple(x) for x in n[t[:,:,1]].reshape(-1,3)])
   k=g.attrib['material'];mat=bpy.data.materials.get(k)
   if not mat:
    mat=bpy.data.materials.new(k);mat.use_nodes=True;s=materials[k]['Stages'][0];b=mat.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=s['baseColorFactor'];b.inputs['Metallic'].default_value=s['metallicFactor'];b.inputs['Roughness'].default_value=s['roughnessFactor']
   me.materials.append(mat);ob=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(ob)
 for i,c in enumerate(['',(1,'a','b'),(2,'a','b'),(3,'a','b')]):
  at=np.array([(i%2)*.27,-(i//2)*.25,0]);show('m4battery1',at)
  for key,s in (('ground',-1),('positive',1)):
   show('rearOn160'+key,at)
   if c:show(f'crud120_{c[0]}{c[1] if s<0 else c[2]}',at+[s*.077,0,.036])
 sc=bpy.context.scene;sc.world=bpy.data.worlds.new('w');sc.world.use_nodes=True;sc.world.node_tree.nodes['Background'].inputs[0].default_value=(.5,.55,.6,1);sc.world.node_tree.nodes['Background'].inputs[1].default_value=.7
 l=bpy.data.lights.new('s','SUN');l.energy=3;l.angle=.1;o=bpy.data.objects.new('s',l);o.rotation_euler=(.7,.35,.4);sc.collection.objects.link(o)
 cam=bpy.data.cameras.new('c');cam.lens=52;co=bpy.data.objects.new('c',cam);co.location=(.13,-.72,.62) if len(sys.argv)<3 else (.30,-.52,.26);co.rotation_euler=((V((.135,-.12,.03)) if len(sys.argv)<3 else V((.272,-.262,.03)))-co.location).to_track_quat('-Z','Y').to_euler();sc.collection.objects.link(co);sc.camera=co
 sc.render.engine='CYCLES';sc.cycles.samples=24;sc.cycles.device='CPU';sc.render.resolution_x=1500;sc.render.resolution_y=1000;sc.view_settings.view_transform='AgX'
 sc.render.filepath=str(folder/'battery120.png');bpy.ops.render.render(write_still=True)
