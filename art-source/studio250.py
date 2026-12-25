"""Editable parts specimen from production geometry.
blender -b --factory-startup -P studio250.py -- parts250.blend
"""
from pathlib import Path
import os, sys
from math import radians
names='head1 head2 head3 crankshaft crankshaft325 crankshaft375 crankshaft400 conrod conrod600 piston rodCapLoose1100 mainCapLoose1100 sumpLoose1100 sumpSeal oilPump pickup plugTip250 boot'.split()
before='--previous' in sys.argv
if before:names.remove('plugTip250')
else:names += ['valveInstalled250_'+str(i+1) for i in range(8)]
src=Path("studio241.py").read_text()
if before:
    sys.argv[-1]=str(Path(sys.argv[-1]).resolve())
    os.chdir('../Shadetree240')
exec(src[src.index("exec(Path('library13.py')"):src.index("place('longblockP1')")])
for n in names:bpy.data.meshes['stg_'+n].polygons.foreach_set('use_smooth',[False]*len(bpy.data.meshes['stg_'+n].polygons))
parts.name='01   Bottom end and chamber detail'
library.name='08   Alternative heads, rods and cranks'
X=lambda a: Matrix.Rotation(radians(a),3,'X')
Y=lambda a: Matrix.Rotation(radians(a),3,'Y')
Z=lambda a: Matrix.Rotation(radians(a),3,'Z')

def item(name,x,y,rot,z0=0):
    o=place(name,(x,y,0),rot)
    z=min((rot@Vector(p)).z for p in o.bound_box)
    if z==0 or o.bound_box[0][0]==-1:
        z=min((rot@p.co).z for p in o.data.vertices)
    o.location.z=z0-z
    return o.location.copy()

# Lay the head on the rocker rails. Two empty seats for inspection at
# the right, two installed plugs on the left, and one bank of closed valves.
r=Z(90)@Y(180)
p=item('head1',.01,.295,r,.06)
for j in range(2,2 if before else 8):
    place('valveInstalled250_'+str(j+1),p+r@Vector((.028,(j-3.5)*.068,.095)),r)
for j in (() if before else (2,3)):
    place('plugTip250',p+r@Vector((.03,(j-1.5)*.137+.013,0)),r)
item('crankshaft',.025,.057,Z(90)@Y(17))
item('sumpLoose1100',-.016,-.256,Z(90))
for sign in (-1,1):
    x=.423*sign
    rot=Z(180 if sign==1 else 0)@X(-90)
    p=item('piston',x,.22+.072*(-sign),rot)
    q=p-rot@Vector((0,0,.14478))
    place('conrod',q,rot)
    place('rodCapLoose1100',q,rot)
    item('mainCapLoose1100',x,-.378,Z(90)@X(90))
    item('mainCapLoose1100',x,-.15,Z(90)@X(90))
# Five main caps are machined in this set. The fifth is in the library.
exec(src[src.index("scene.render.engine="):src.index("scene.camera=camera(")])
scene.cycles.samples=16
scene.view_settings.exposure=.45
scene.render.resolution_x=1344
scene.render.resolution_y=1080
scene.camera=camera('Machine shop',(-.27,-.82,1.865),48)
scene.camera.rotation_euler=(Vector((0,-.06,.095))-scene.camera.location).to_track_quat('-Z','Y').to_euler()
for name,p,color,power,size in [('Key',(-.58,.6,1.28),(1,.91,.82),57,.8),('Rim',(.67,-.36,.82),(.72,.84,1),43,.5),('Fill',(-.55,-.58,.51),(.91,.95,1),17,.6)]:
    a=bpy.data.lights.new(name,'AREA')
    a.energy=power
    a.color=color
    a.size=size
    point(bpy.data.objects.new(name,a),p)
exec(src[src.index("bpy.ops.mesh.primitive_plane_add"):src.index("scene.render.filepath")].replace("-.58","-.002"))
floor.data.materials[0]=bpy.data.materials['stg_agedIron'].copy()
floor.data.materials[0].node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(.012,.018,.024,1)
scene.render.filepath='//'+out.stem+'.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out),compress=True)
if '--no-render' not in sys.argv:bpy.ops.render.render(write_still=True)


