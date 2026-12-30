"""Blender 5.3. Run with Python 3.13 and bpy, from project root.
Shop tools in hand106 coordinates. No glove on parked or delivered stock.
Pump bearing boss is below the belt plane. See Workshop140.md for references.
"""
from pathlib import Path
src=Path('battery120.py').read_text()
exec(src[:src.index('new={')]+src[src.index("source=Path('models.py')"):src.index("def post(")].replace('v1.1.9-candidate:', '5623a81:'))
Z=(0,0,0)
root=Path('../../outputs/Shadetree-v1.4.0').resolve()
root.mkdir(exist_ok=True,parents=True)
def cyl(k,r,a,b,s=None,w=.38,n=24):
 bm=cone(r,s or r,a,b,n)
 if w:bevel(bm,w)
 take(bm,k,Z)
def plate(k,pts,t,w=0,y=0):
 bm=extrude(pts,-t/2,t/2)
 if w:bevel(bm,w,3)
 bm.transform(Matrix.Rotation(radians(90),4,'X')); take(bm,k,(0,y,0))
def block(k,x,y,z,a,b,c,w=.8):
 bm=extrude([(-a/2,-b/2),(a/2,-b/2),(a/2,b/2),(-a/2,b/2)],-c/2,c/2)
 if w:bevel(bm,w)
 take(bm,k,(x,y,z))
def ring(k,x,y,z,r0,r1,t,notches=0):
 bm=bmesh.new();sets=[]
 n=24 if notches else 32
 for r,side in [(r1,-1),(r1,1),(r0,1),(r0,-1)]:
  sets.append([bm.verts.new((x+(r+(notches if r==r0 and i%2 else 0))*cos(i*2*pi/n),y+side*t/2,z+(r+(notches if r==r0 and i%2 else 0))*sin(i*2*pi/n))) for i in range(n)])
 for l,a in enumerate(sets):
  b=sets[l-1]
  for i in range(n):bm.faces.new((a[i-1],a[i],b[i],b[i-1]))
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bevel(bm,.46,1);take(bm,k,Z)
def screw(x,y,z,r=2):
 cyl('steel807',r,(x,y,z),(x,y-1,z),w=.21,n=12)
 cyl('dark',.56*r,(x,y-1,z),(x,y-1.1,z),w=0,n=6)
def asset(label,at):
 # Retain material slots and per-corner shading on a playable scale source mesh.
 mesh=bpy.data.meshes.new(label);obj=bpy.data.objects.new(label,mesh)
 bpy.context.collection.objects.link(obj)
 pp=np.concatenate([x[1] for x in soup]).reshape(-1,3)
 nn=np.concatenate([x[2] for x in soup]).reshape(-1,3)
 mesh.from_pydata((pp*.001).tolist(),[],np.arange(len(pp)).reshape(-1,3).tolist())
 ids=[]
 for i,(k,p,n) in enumerate(soup):
  name='stg_'+k
  mat=bpy.data.materials.get(name)
  if not mat:
   mat=bpy.data.materials.new(name);s=materials[name]['Stages'][0]
   mat.diffuse_color=s['baseColorFactor'];mat.metallic=s['metallicFactor'];mat.roughness=s['roughnessFactor']
   mat.use_nodes=True
   shader=mat.node_tree.nodes.get('Principled BSDF')
   shader.inputs['Base Color'].default_value=mat.diffuse_color
   shader.inputs['Metallic'].default_value=mat.metallic
   shader.inputs['Roughness'].default_value=mat.roughness
  if mesh.materials.find(name)<0:mesh.materials.append(mat)
  ids.extend([mesh.materials.find(name)]*len(p))
 mesh.polygons.foreach_set('material_index',np.array(ids,np.int32))
 mesh.polygons.foreach_set('use_smooth',np.ones(len(ids),bool))
 mesh.normals_split_custom_set(nn.tolist());obj.location=at
 print(label,len(ids))
def finish(name,r,pos):
 label='park060'+name
 asset(label,(pos,0,0))
 tmp=soup[:];emit(label);soup.extend(tmp)
 # shared glove geometry from hand106
 glove(r)
 emit('held106'+name)
def glove(r):
 global verts,normals,faces
 src=Path('hand106.py').read_text()
 env={'__file__':'hand106.py'}
 exec(src[:src.index('# Offset open jaw')],env)
 env['glove'](r)
 for k,idx in env['faces'].items():
  add(k[4:],np.asarray(env['verts'])[idx].reshape(-1,3,3)*1000,np.asarray(env['normals'])[idx].reshape(-1,3,3))
def combo():
 plate('zinc',[(-8,-62),(8,-62),(6,-42),(6,89),(10,103),(-10,103),(-6,89),(-6,-42)],7,1.8)
 # Open forged jaw and broached box.
 plate('zinc',[(-7,119),(-6,111),(6,111),(9,127),(13,125),(16,116),(14,104),(7,98),(-9,98),(-15,105),(-16,117),(-12,127),(-9,128)],9,1.1)
 ring('zinc',0,0,-70,7.2,12.6,10,1.2)
 for s in (-1,1):
  block('steel807',0,s*3.44,56,8.6,.3,52,.13)
  for x in (-4.6,4.6):cyl('chrome',.5,(x,s*3.4,31),(x,s*3.4,87),w=0,n=8)
  for z in (34,37,77,80):block('chrome',0,s*3.64,z,7,.2,.48,0)
 # Forged SAE stamp (the game changes opening size per tool).
 c=bpy.data.curves.new('stamp','FONT');c.body='S A E';c.size=5.8;c.extrude=.08;c.align_x='CENTER';c.align_y='CENTER'
 o=bpy.data.objects.new('stamp',c);bpy.context.collection.objects.link(o);bm=bmesh.new()
 bm.from_mesh(bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())));bm.transform(Matrix.Rotation(pi/2,4,'X')@Matrix.Rotation(pi/2,4,'Z'));take(bm,'dark',(0,-3.68,57));bpy.data.objects.remove(o,do_unlink=True)
 finish('combo',9,-.31)
def pack(small):
 w,d=(37,43) if small else (61,82)
 y=0 if small else 13
 for z,h,r,k in [(-46,10,0,'rubber'),(-52,4,1,'red'),(-63,20,3,'phosphate'),(-74,6,2,'epdm')]:
  block(k,0,y,z,w+r,d+r,h,2.6)
 for x in (-1,1):
  block('red',x*(w*.5+.6),y,-59,4,19,9,1.4)
  for j in range(3):block('dark',x*(w*.5+2.5),y+j*4-4,-59,1,1.6,6,.3)
 for i in range(4):block('ember' if i<3 else 'dark',i*4-6,y-d/2-1.7,-65,2.6,1,3,.24)
def handle(name):
 power=name in ('impact','cordless')
 r=16 if power else 13
 cyl('epdm',r, (0,0,-47),(0,0,40),s=r-1,w=2)
 for i in range(10):
  z=i*7-34
  cyl('rubber',r+.28-i*.07,(0,0,z),(0,0,z+3),w=.48,n=16)
 if power:pack(name=='cordless')
 else:
  cyl('steel807',13,(0,0,-58),(0,0,-42))
  cyl('epdm',14,(0,0,-62),(0,0,-53))
 cyl('ember',r,(0,0,35),(0,0,39))
def rat(name,h):
 handle(name)
 if name=='cordless':
  cyl('red',17,(0,0,32),(0,0,95),s=18,w=3)
  cyl('phosphate',18,(0,0,85),(0,0,97),s=16)
  cyl('steel807',15,(0,0,96),(0,0,117),s=11)
  block('epdm',0,-17.5,37,16,5,38,1.8);block('steel807',0,-20,50,11,2,7,.7)
  for s in (-1,1):
   for i in range(4):
    block('rubber',s*10,-13.1,65+4*i,7,3.8,2.1,.7)
   screw(6*s,-16,82)
  block('rubber',0,-17,72,9,2,20)
  for i in range(3):block('ember',0,-18.1,68+i*4,5,.5,1,.2)
 else:
  cyl('zinc',9,(0,0,36),(0,0,h-13),w=1.1)
  if name=='torque':
   cyl('steel807',10,(0,0,47),(0,0,129))
   cyl('chrome',13,(0,0,38),(0,0,57))
   cyl('red',13.2,(0,0,54),(0,0,56))
   for i in range(18):
    block('dark',-1.6,-9.9,61+i*3,8 if i%5==0 else 4,.6,.53,0)
    a=i*pi/9
    cyl('dark',.33,(13*cos(a),13*sin(a),46),(13*cos(a),13*sin(a),53 if i%3==0 else 50),w=0,n=6)
   block('dark',2,-9.8,86,.54,.54,58,0)
 plate('steel807',[(-8,h-25),(8,h-25),(14,h-4),(-14,h-4)],16,2)
 for k,r,y,t in [('zinc',15,-9,10),('phosphate',12.5,-10,-8),('steel807',8,-11,-10),('chrome',4,-13,-11),('phosphate',10,9,14)]:
  cyl(k,r,(0,y,h),(0,t,h))
 block('phosphate',0,15,h,9,12,9)
 block('red',3,-11,h-9,13,4,4,1)
 screw(-6,-8,h-14);screw(6,-8,h-14)
 finish(name,14,{'ratchet':-.22,'torque':-.13,'cordless':-.03}[name])
def impact():
 handle('impact')
 block('red',0,1,33,36,43,45,6)
 block('epdm',0,24,32,21,10,20,3)
 block('phosphate',0,2,46,45,12,8,2)
 for k,r,s,a,b in [('rubber',27,33,-40,-30),('red',34,35,-32,31),('phosphate',35,35,29,36),('steel807',34,29,35,66),('rubber',29,26,65,72),('chrome',20,16,71,80),('steel807',13,12,79,90)]:
  cyl(k,r,(0,a,77),(0,b,77),s,1.5,32)
 block('steel807',0,97,77,13,20,13,1)
 for s in (-1,1):
  for i in range(4):
   block('epdm',s*32,-18+6*i,77,5,3.8,25,1)
  for z in (56,98):
   block('phosphate',s*23,49,z,7,25,7,2)
   screw(s*18,-36,z,3)
 cyl('phosphate',23,(0,-40,77),(0,-42,77))
 for i in range(5):block('epdm',0,-42,63+i*7,30,2,3,.7)
 block('ember',0,-43,77,17,1,3,.3)
 finish('impact',17,.09)
combo()
for k,h in [('cordless',132),('torque',157),('ratchet',119)]:rat(k,h)
impact()

def pump():
 # Smooth the original iron jacket without softening sharp machined edges.
 original=old('waterPump')
 for k,p,n in original:
  if k!='agedIron':add(k,p,n);continue
  bm=bmesh.new();v={}
  for face in p:
   vv=[]
   for a in face:
    key=tuple(a.round(4))
    if key not in v:v[key]=bm.verts.new(a)
    vv.append(v[key])
   if len(set(vv))==3:
    try:bm.faces.new(vv)
    except ValueError:pass
  take(bm,k,Z,48)
 for x in (-138,138):
  for z in (20,-44):ring('steel807',x,10.1,z,5.4,13,1.4)
  ring('agedIron',x,-46.5,-12,14.8,21.5,2)
 # Stamped backing plate with pressed stiffener and eight bolt lands.
 cyl('agedIron',54,(0,-1,-4),(0,-15,-4),s=46)
 cyl('steel807',47,(0,-15,-4),(0,-18,-4),w=.9,n=48)
 ring('phosphate',0,-18,-4,35,39,1.6)
 for j in range(8):
  a=(j+.5)*pi/4
  screw(43*cos(a),-18,43*sin(a)-4,3.2)
 # The drain gallery is part of the stationary casting. Visible at the
 # lower shoulder adjacent to the pulley, and clear of the lower hose.
 cyl('agedIron',17,(-75,5,-12),(-98,16,-18),s=12,w=1)
 ring('agedIron',-98,17,-18,5,11,4)
 ring('steel807',-98,19,-18,4.6,5.6,1)
 cyl('dark',4.8,(-98,15.6,-18),(-98,16.6,-18),w=0)
 plate('agedIron',[(-109,-18),(-82,-18),(-89,-36),(-96,-43),(-104,-39)],12,1.4,10)
 asset('waterPump',(.34,0,0));emit('waterPump')
 random.seed(140)
 # Deposits feather into the rough iron as thin, overlapping, shallow
 # patches, with a narrow glassy channel below the recessed lip.
 for i in range(90):
  t=random.random()
  x=-98+max(-5,min(5,random.gauss(0,3.8)))*(1-.43*t)+2.1*sin(t*5)
  z=-23-t*17
  y=(19.12 if z>-27.4 else 16.08)+random.random()*.51
  r=random.uniform(.5,2.2)
  cyl(random.choice(['patina','patina','ivory','coolant057']),r,(x,y-.65,z),(x,y,z),s=r*.78,n=7,w=0)
 for i,(x,y,z) in enumerate([(-98,19.6,-23),(-97.4,19.7,-26),(-97.6,19.6,-28),(-96.5,16.9,-30),(-97,16.9,-36),(-99,16.7,-41)]):
  if i:cyl('coolant057',1.55,prev,(x,y,z),s=1.2,w=0,n=8)
  prev=(x,y,z)
 asset('cool550Vent',(.34,0,0));emit('cool550Vent')
pump()
# Sockets are scaled radially by selected SAE opening. Keep their drive ends fixed.
ring('steel807',0,15,0,5.4,9.5,30)
ring('zinc',0,4,0,6,9.9,5)
ring('phosphate',0,25,0,6,9.8,1.6)
ring('chrome',0,29.5,0,6.8,9.8,2)
emit('driveSocket140')
if '--render' in sys.argv:
 scene=bpy.context.scene
 scene.world=bpy.data.worlds.new('Workshop')
 scene.world.color=(.078,.099,.116)
 scene.render.engine='CYCLES';scene.cycles.samples=6;scene.cycles.use_denoising=True
 scene.render.resolution_x=1600;scene.render.resolution_y=700;scene.render.resolution_percentage=100
 def point(o,at):o.rotation_euler=(V(at)-o.location).to_track_quat('-Z','Y').to_euler()
 for pos,pow in [((-.4,-.6,.6),24),((.48,-.5,.1),9),((.3,.36,.45),20)]:
  bpy.ops.object.light_add(type='AREA',location=pos);l=bpy.context.object;l.data.energy=pow;l.data.size=.54;point(l,(0,0,.05))
 bpy.ops.object.camera_add(location=(.12,-1.25,.4));scene.camera=cam=bpy.context.object
 cam.data.type='ORTHO';cam.data.ortho_scale=.94;point(cam,(.09,0,.024))
 for ob in scene.objects:
  if ob.name in ['waterPump','cool550Vent']:ob.rotation_euler.z=pi-.38
 bpy.ops.wm.save_as_mainfile(filepath=str(root/'Workshop140.blend'))
 scene.render.filepath=str(root/'Tools.png');bpy.ops.render.render(write_still=True)
 cam.location=(.34,-1,0);point(cam,(.34,0,-.016));cam.data.ortho_scale=.414
 scene.render.resolution_y=1000
 scene.render.filepath=str(root/'Pump.png');bpy.ops.render.render(write_still=True)
