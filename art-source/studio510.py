"""Render the actual shoulder, chamber and face meshes in Blender, no post work.
blender -b --factory-startup -P studio510.py -- ../../outputs/Shadetree-5100
"""
from pathlib import Path
from mathutils import Vector,Matrix
from math import radians,pi
import sys
directory=Path(sys.argv[-1]).resolve()
directory.mkdir(parents=True,exist_ok=True)
names='valve valveWorn510 lifter lifterWorn510 lifterWornPressed510 pistonWorn510 headSealWorn510 rodCapLoose1100Worn510'.split()
exec(Path('library13.py').read_text(encoding='utf8').split('def part(name,')[0].replace("assert out.suffix=='.blend' and not out.exists()", "").replace("for path in root.glob('*.dae'):", "for path in [root/('stg_'+k+'.dae') for k in names]:"))
scene.render.engine='CYCLES'
scene.cycles.samples=8
scene.cycles.use_denoising=True
scene.cycles.max_bounces=4
scene.render.threads_mode='FIXED'
scene.render.threads=7
scene.render.resolution_x=1600
scene.render.resolution_y=800
scene.render.resolution_percentage=100
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
world=bpy.data.worlds.new('Bench surround')
world.use_nodes=True
world.node_tree.nodes.get('Background').inputs[0].default_value=(.075,.095,.135,1)
world.node_tree.nodes.get('Background').inputs[1].default_value=.50
scene.world=world
station=collection('Photography')
def aim(o,p):
    station.objects.link(o)
    o.location=p
    o.rotation_euler=(-Vector(p)).to_track_quat('-Z','Y').to_euler()
    return o
camera=bpy.data.cameras.new('Bench camera')
camera.type='ORTHO'
camera.ortho_scale=.48
camera.clip_start=.001
scene.camera=aim(bpy.data.objects.new('Workshop',camera),(0,0,1))
scene.camera.rotation_euler=(0,0,0)
for n,p,c,e,w in [
 ('Cool strip',(-.26,.28,.35),(.75,.87,1),4,.36),
 ('Key',(-.25,-.14,.33),(1,.82,.68),2.8,.14),
 ('Right',(.29,-.28,.24),(1,.93,.91),3,.20),
 ('Edge',(.18,.30,.11),(.92,.94,1),2.1,.24)]:
    a=bpy.data.lights.new(n,'AREA')
    a.energy=e
    a.color=c
    a.size=w
    aim(bpy.data.objects.new(n,a),p)
def paint(name,color,em=False):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=(*color,1)
    p.inputs['Specular IOR Level'].default_value=.08
    p.inputs['Roughness'].default_value=.87
    if em:
        p.inputs['Emission Color'].default_value=(*color,1)
        p.inputs['Emission Strength'].default_value=1.5
    return m
graphite=paint('rubber mat',(.017,.027,.031))
label=paint('lettering',(.63,.72,.70),True)
highlight=paint('header',(1,.41,.076),True)
lines=paint('rule',(.135,.195,.18))
def box(x,y,w,h,z,mat):
    bpy.ops.mesh.primitive_cube_add(size=.001,location=(x/1000,y/1000,z/1000))
    ob=bpy.context.object
    ob.scale=(w,h,.1)
    ob.data.materials.append(mat)
    parts.objects.link(ob)
    scene.collection.objects.unlink(ob)
box(0,0,900,550,0,graphite)
box(0,78,438,.55,1,lines)
box(0,-73,438,.55,1,lines)
font=bpy.data.fonts.load("C:/Windows/Fonts/segoeuib.ttf")
def text(s,x,y,h,mat=label,align="CENTER"):
    d=bpy.data.curves.new(s,'FONT')
    d.body=s;d.font=font;d.size=h*.001185
    d.align_x=align;d.align_y='CENTER'
    o=bpy.data.objects.new(s,d)
    parts.objects.link(o)
    o.location=(x*.001,y*.001,.001)
    d.materials.append(mat)
def place(n,x,y,axis,scale=1,rotation=0):
    mesh=bpy.data.meshes['stg_'+n]
    o=bpy.data.objects.new(n,mesh)
    parts.objects.link(o)
    r=Vector(axis).to_track_quat('Z','Y').to_matrix()@Matrix.Rotation(radians(rotation),3,'Z')
    coords=[scale*(r@v.co) for v in mesh.vertices]
    low=Vector([min(c[i] for c in coords) for i in range(3)])
    high=Vector([max(c[i] for c in coords) for i in range(3)])
    o.location=(x*.001-(low.x+high.x)/2, y*.001-(low.y+high.y)/2,.001-low.z)
    o.rotation_euler=r.to_euler()
    o.scale=(scale,)*3
def render(n):
    out=directory/(n+'.blend')
    scene.render.filepath=str(directory/(n+'.png'))
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(out),compress=True)
    bpy.ops.render.render(write_still=True)
base=list(parts.objects)
text('SHADETREE    /    353 V8       •       VALVE TRAIN',-219,98,10,highlight,'LEFT')
text('WORKSHOP MESHES     /     01',219,98,8,label,'RIGHT')
box(-24,0,.45,132,1,lines)
for n,x,desc in [('valve',-171,'Stock valve'),('valveWorn510',-78,'Burnt margin')]:
    place(n,x,1,(.28,.62,-1),1.25,185)
    text(desc,x,-92,11)
for n,x,desc in [('lifter',21,'Full height'),('lifterWorn510',99,'Sunken cup'),('lifterWornPressed510',182,'Under pressure')]:
    place(n,x,1,(.03,.8,1),2.55)
    text(desc,x,-92,11)
render('TopEnd510')
for o in list(parts.objects):
    if o not in base:bpy.data.objects.remove(o,do_unlink=True)
text('SHADETREE    /    353 V8       •       TEARDOWN',-219,98,10,highlight,'LEFT')
text('WORKSHOP MESHES     /     02',219,98,8,label,'RIGHT')
place('rodCapLoose1100Worn510',-125,1,(0,-.71,1),1.73)
place('pistonWorn510',37,1,(-.15,.85,.63),1.05,88)
place('headSealWorn510',173,1,(0,0,1),.21,15)
text('Bearing wear',-138,-92,11)
text('Scored skirt',37,-92,11)
text('Gasket breach',173,-92,11)
render('Teardown510')

