"""Make an editable Blender asset library from the mod's native metre-scale triangle data."""
import bpy, sys, json
from pathlib import Path
from mathutils import Vector
from xml.etree import ElementTree as ET
root=Path('mod/art/shapes/shadetree_grant')
out=Path(sys.argv[-1]).resolve()
assert out.suffix=='.blend' and not out.exists()
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.name="Shadetree 353"
def collection(name):
    c=bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c
parts=collection('01  •  353 on stand')
library=collection('02  •  Source parts at mounting origins')
library.hide_render=True
library.hide_viewport=True
for key,d in json.loads((root/'main.materials.json').read_text()).items():
    props=d['Stages'][0]
    m=bpy.data.materials.new(key)
    m.diffuse_color=props['baseColorFactor']
    m.use_nodes=True
    node=m.node_tree.nodes.get('Principled BSDF')
    node.inputs['Base Color'].default_value=m.diffuse_color
    node.inputs['Roughness'].default_value=props['roughnessFactor']
    node.inputs['Metallic'].default_value=props['metallicFactor']
for path in root.glob('*.dae'):
    tree=ET.parse(path)
    a=list(map(float,tree.find('.//{*}float_array').text.split()))
    points=list(zip(a[::3],a[1::3],a[2::3]))
    vertices={};faces=[];indexes=[];materials=[]
    for group in tree.findall('.//{*}triangles'):
        indexes.extend([len(materials)]*int(group.attrib['count']))
        materials.append(bpy.data.materials[group.attrib['material']])
        refs=list(map(int,group.find('{*}p').text.split()))[::2]
        for i in range(0,len(refs),3):
            f=[vertices.setdefault(points[n],len(vertices)) for n in refs[i:i+3]]
            faces.append(f)
    mesh=bpy.data.meshes.new(path.stem)
    mesh.from_pydata(list(vertices),[],faces)
    for m in materials: mesh.materials.append(m)
    mesh.polygons.foreach_set('material_index',indexes)
    mesh.validate()
    mesh.update()
    ob=bpy.data.objects.new(path.stem,mesh)
    library.objects.link(ob)
    ob.asset_mark()
    ob.asset_data.description='Shadetree 353 / '+path.stem[4:]+' / metre scale / Z up'
    ob['source_file']=path.name
    ob['reference_triangles']=len(faces)
def part(name,x=0,y=0,z=0):
    ob=bpy.data.objects.new(name,bpy.data.meshes['stg_'+name])
    ob.location=(x,y,z+1.18)
    parts.objects.link(ob)
    return ob
for n in ('longblock','engineStand','quad'):part(n)
part('dual',z=-.108)
part('dist',0,-.315,-.118);part('cap',0,-.315,-.013)
part('rotor',0,-.315,-.029);part('coil',.235,-.32,-.097)
for side in (-1,1):
    part('seal',side*.15,0,-.112)
    for i in range(4):
        y=(i-1.5)*.137
        part('hex',side*.15,y,-.084)
        part('plug',side*.322,y,-.175)
        part('boot',side*.322,y,-.111)
    for y in (-.089,.089):part('hex',side*.083,y,.012)
    for j in range(8):
        y=(j-3.5)*.068
        for name,x,h in [('rocker',.225,-.048),('rod',.19,-.16),('lifter',.19,-.19),('spring',.253,-.108),('hex',.225,-.020)]:
            part(name,side*x,y,h)
    if side==-1:
        part('cover',-.225,0,-.110)
        for j in range(4):part('hex',-.28,-.24+.16*j,-.014)
    import math
    for name,z in [('head2',-.203),('headSeal',-.207),('header',-.17)]:
        ob=part(name,side*(.29 if name=='header' else .225),0,z)
        if side<0:ob.rotation_euler.z=math.pi
    for j in range(8):
        y=(j-3.5)*.068
        part('valve',side*.253,y,-.108)
        part('hex',side*.282,y,-.111)
for n,y,z in [('camshaft',.31,-.21),('camgear',.334,-.21),('crankgear',.334,-.379),('chain',.334,-.21),('balancer',.36,-.379),('waterPump',.36,-.21),('timingSeal',.314,-.21),('timingCover',.314,-.21),('belt',.402,-.21)]:
    o=part(n,0,y,z)
    if n in ['belt','waterPump','balancer','timingCover','timingSeal']:
        o.hide_viewport=True
        o.hide_render=True
# Match the workshop at zero crank angle. Keep the sump in a separate
# collection so the crank assembly is accessible immediately.
rotating=collection("03  •  353 rotating assembly")
oiling=collection("04  •  Pan, oiling and fasteners")
oiling.hide_viewport=True
oiling.hide_render=True
def lower(name,x,y,z,angle=0,collection=rotating):
    obj=part(name,x,y,z)
    parts.objects.unlink(obj)
    collection.objects.link(obj)
    obj.rotation_euler.y=angle
    return obj
lower('crankshaft',0,0,-.379)
lower('flywheel',0,-.333,-.379)
for y in (.31,-.309):
    lower('crankSeal',0,y,-.379)
for i in range(5):
    y=(i-2)*.137
    lower('mainCap',0,y,-.379)
    for side in (-1,1): lower('hex',side*.06,y,-.444,math.pi)
for j,phase in enumerate((0,90,270,180)):
    a=math.radians(phase)
    r=.0127*3.51
    for side in (-1,1):
        y=(j-1.5)*.137+side*.013
        pin=Vector((r*math.sin(a),y,-.379+r*math.cos(a)))
        theta=a-side*math.pi/4
        travel=r*math.cos(theta)+math.sqrt((5.7*.0254)**2-(r*math.sin(theta))**2)
        wrist=Vector((side*.225,y,-.207-.0254*9.025+travel))
        delta=wrist-pin
        angle=math.atan2(delta.x,delta.z)
        lower('piston',*wrist)
        rod=lower('conrod',*pin,angle)
        rod.scale.z=delta.length/.145
        lower('rodCap',*pin,angle)
        for x in (-.033,.033):
            offset=rod.rotation_euler.to_matrix()@Vector((x,0,-.041))
            lower('hex',*(pin+offset),angle+math.pi)
        lower('hex',side*.173,(j-1.5)*.18,-.50,math.pi,oiling)
for name,x,y,z in [('sump',0,0,-.49),('sumpSeal',0,0,-.489),('oilFilter',-.224,-.218,-.395),
                   ('oilPump',0,.23,-.466),('pickup',0,.21,-.493)]:
    lower(name,x,y,z,collection=oiling)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.shading.color_type='MATERIAL'
        sp.shading.show_cavity=True
        sp.region_3d.view_location=(0,0,.78)
        sp.region_3d.view_distance=2.45
        sp.region_3d.view_rotation=Vector((-1.6,-1.9,-1.3)).to_track_quat('-Z','Y')
bpy.ops.wm.save_as_mainfile(filepath=str(out),compress=True)
bpy.ops.wm.open_mainfile(filepath=str(out))
lib=bpy.data.collections['02  •  Source parts at mounting origins']
assert len(lib.objects)==len(list(root.glob('*.dae')))
assert all(o.asset_data and len(o.data.polygons) for o in lib.objects)
for source in ('crankshaft','flywheel','crankSeal','piston','conrod','rodCap','mainCap','sump',
               'sumpSeal','oilPump','pickup','oilFilter','engineCradle','terminal','toolWall','workTripod','machinist','slotMat','raceArt'):
    assert lib.objects['stg_'+source].asset_data
assert len(bpy.data.collections['03  •  353 rotating assembly'].objects)==59
assert len(bpy.data.collections['04  •  Pan, oiling and fasteners'].objects)==13
print('Verified',len(lib.objects),'parts in',out)
