"""Render cause-specific damage. python look097.py OUT.png with bpy on PYTHONPATH."""
import sys,json
from pathlib import Path
if Path('../blender9').is_dir():sys.path.insert(0,str(Path('../blender9').resolve()))
import bpy
from math import radians
from mathutils import Vector,Euler
from xml.etree import ElementTree as ET
root=Path('mod/art/shapes/shadetree_grant');out=Path(sys.argv[1]).resolve()
bpy.ops.wm.read_factory_settings(use_empty=True);scene=bpy.context.scene
defs=json.loads((root/'main.materials.json').read_text())
def mat(k):
    if k in bpy.data.materials:return bpy.data.materials[k]
    p=defs[k]['Stages'][0];m=bpy.data.materials.new(k);m.use_nodes=True
    n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=p['baseColorFactor'];n.inputs['Roughness'].default_value=p['roughnessFactor'];n.inputs['Metallic'].default_value=p['metallicFactor']
    return m
def load(name,at,turn):
    d=ET.parse(root/f'stg_{name}.dae');arr=[list(map(float,a.text.split())) for a in d.findall('.//{*}float_array')][:2]
    P,N=[list(zip(a[::3],a[1::3],a[2::3])) for a in arr]
    v,f,n,ix,ms=[],[],[],[],[]
    for g in d.findall('.//{*}triangles'):
        r=list(map(int,g.find('{*}p').text.split()));ms.append(mat(g.attrib['material']))
        for i in range(0,len(r),6):
            f.append((len(v),len(v)+1,len(v)+2));ix.append(len(ms)-1)
            for j in (0,2,4):v.append(P[r[i+j]]);n.append(N[r[i+j+1]])
    me=bpy.data.meshes.new(name);me.from_pydata(v,[],f)
    for m in ms:me.materials.append(m)
    me.polygons.foreach_set('material_index',ix);me.polygons.foreach_set('use_smooth',[True]*len(f))
    me.normals_split_custom_set(n)
    o=bpy.data.objects.new(name,me);scene.collection.objects.link(o);o.location=at;o.rotation_euler=Euler([radians(a) for a in turn])
rows=[[('piston',(0,0,-90)),('pistonLean097',(0,0,-90)),('pistonMelted097',(0,0,-90)),('pistonMelted097',(38,0,-90))],
      [('rodCapLoose1100',(60,0,0)),('rodCapLoose1100Worn510',(60,0,0)),('rodCapLoose1100Starved097',(60,0,0)),('mainSaddleStarved097',(-120,0,0))]]
for j,row in enumerate(rows):
    for i,(n,t) in enumerate(row):load(n,((i-1.5)*.125,0,.055-j*.115),t)
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True;scene.render.threads_mode='FIXED';scene.render.threads=6
scene.render.resolution_x=1500;scene.render.resolution_y=760;scene.view_settings.view_transform='AgX'
w=bpy.data.worlds.new('w');w.use_nodes=True;b=w.node_tree.nodes.get('Background');b.inputs[0].default_value=(.35,.4,.48,1);b.inputs[1].default_value=.22;scene.world=w
for p,e in (((-.3,-.5,.5),5),((.45,-.4,.1),2),((0,-.2,.6),1.5)):
    l=bpy.data.lights.new('a','AREA');l.energy=e;l.size=.25;o=bpy.data.objects.new('a',l);scene.collection.objects.link(o);o.location=p;o.rotation_euler=(-Vector(p)).to_track_quat('-Z','Y').to_euler()
c=bpy.data.cameras.new('c');c.type='ORTHO';c.ortho_scale=.52;c.clip_start=.001;o=bpy.data.objects.new('c',c);scene.collection.objects.link(o)
o.location=(0,-.9,.36);o.rotation_euler=(-Vector(o.location)).to_track_quat('-Z','Y').to_euler();scene.camera=o
scene.render.filepath=str(out);bpy.ops.render.render(write_still=True)
