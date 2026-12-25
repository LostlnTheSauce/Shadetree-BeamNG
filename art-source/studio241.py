"""Blender 4.5 LTS. Reassemble the production meshes at the workshop mounting points."""
from pathlib import Path
names='longblockP1 head1 head2 head3 camshaft camgear chain crankgear timingCover balancer headSeal spring valve rockerWork1100 post1100 capBolt1100 lockNut1100 rodGuide150 liftSeat150 lifter push150 cover lidBolt1100 waterPump sumpWork1100 seal iron dual seat150iron seat150dual web155iron web155dual hex105'.split()
exec(Path('library13.py').read_text(encoding='utf8').split('def part(name,')[0].replace("assert out.suffix=='.blend' and not out.exists()", "assert out.suffix=='.blend'").replace("for path in root.glob('*.dae'):", "for path in [root/('stg_'+k+'.dae') for k in names]:"))
# Preserve the exported split normals at machined edges, rings and webs.
for name in names:
    mesh=bpy.data.meshes['stg_'+name]
    tree=ET.parse(root/('stg_'+name+'.dae'))
    normals=list(map(float,tree.findall('.//{*}float_array')[1].text.split()))
    normals=list(zip(normals[::3],normals[1::3],normals[2::3]))
    loops=[normals[i] for g in tree.findall('.//{*}triangles') for i in list(map(int,g.find('{*}p').text.split()))[1::2]]
    if len(loops)==len(mesh.loops):
        mesh.polygons.foreach_set('use_smooth',[True]*len(mesh.polygons))
        mesh.normals_split_custom_set(loops)
for m in bpy.data.materials:
    if not m.use_nodes:continue
    # The stock game albedos are specified in sRGB.
    c=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in m.diffuse_color[:3]]+[1.]
    m.diffuse_color=c
    m.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=c
from mathutils import Matrix
from math import pi, radians
parts.name='01   Short block & front drive'
covers=collection('05   Valve covers')
gaskets=collection('06   Intake gaskets')
studio=collection('09   Studio')
library.name='10   Parts library'
def optional(c):
    c.hide_render=c.hide_viewport=True
optional(covers)
optional(gaskets)
def place(n,p=(0,0,0),r=None,c=parts):
    ob=bpy.data.objects.new(n,bpy.data.meshes['stg_'+n])
    ob.location=p
    if r is not None:
        ob.rotation_mode='QUATERNION'
        ob.rotation_quaternion=r.to_quaternion()
    c.objects.link(ob)
    return ob
place('longblockP1')
for n,y,z in [('camshaft',.31,-.21),('camgear',.334,-.21),('chain',.334,-.21),('crankgear',.334,-.379),('balancer',.36,-.379),('timingCover',.314,-.21),('waterPump',.36,-.21),('sumpWork1100',0,-.382)]:
    place(n,(0,y,z))
for side in (-1,1):
    c=collection('02   Left bank' if side<0 else '03   Right bank')
    R=Matrix.Rotation(side*pi/4,3,'Y')
    half=Matrix.Rotation(pi if side<0 else 0,3,'Z')
    bank=R@half
    def at(x,y,z):
        return Vector((side*.1621,0,-.2169))+R@Vector((side*x,y,z))
    place('head1',at(0,0,.004),bank,c)
    place('headSeal',at(0,0,0),bank,c)
    place('cover',at(0,0,.097),bank,covers)
    place('seal',at(-.10606,0,.0505),R.inverted()@half,gaskets)
    for x in (-.052,.052):
        for y in (-.145,.145):place('lidBolt1100',at(x,y,.197),bank,covers)
    for x in (-.048,.059):
        for y in (-.204,-.068,.068,.204):place('capBolt1100',at(x,y,.096),R,c)
    for j in range(8):
        y=(j-3.5)*.068
        pivot=at(-.010,y,.166)
        hub=Vector((0,y+side*.014,-.21))
        def base(d): return hub+R@Vector((0,0,d))
        cup=base(.07)
        tip=pivot+bank@Vector((-.025,0,-.007))
        rod=(tip-cup).to_track_quat('Z','Y').to_matrix()
        place('liftSeat150',base(.063),R,c)
        place('lifter',base(.017),R,c)
        place('push150',cup,rod,c)
        place('rodGuide150',at(-.062398063,y+side*.004541343,.0995),rod,c)
        place('post1100',at(-.010,y,.090),bank,c)
        place('rockerWork1100',pivot,bank,c)
        place('lockNut1100',at(-.010,y,.174),bank,c)
        for n in ('spring','valve'):place(n,at(.028,y,.099),R,c)
for n,title in [('iron','07   Iron intake'),('dual','08   Aluminum intake')]:
    c=collection(title)
    optional(c)
    place(n,(0,0,-.108),None,c)
    for prefix in ('seat150','web155'):place(prefix+n,c=c)
    for x in (-.136,.136):
        for y in (-.2055,-.0685,.0685,.2055):place('hex105',(x,y,-.084),None,c)
scene.render.engine='CYCLES'
scene.cycles.samples=12
scene.cycles.use_denoising=True
scene.view_settings.exposure=-.37
scene.render.threads_mode='FIXED'
scene.render.threads=6
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.resolution_x=1280
scene.render.resolution_y=1080
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Softbox')
scene.world.color=(.27,.30,.35)
def point(o,p,t=(0,0,-.135)):
    studio.objects.link(o)
    o.location=p
    o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler()
def camera(n,p,lens):
    obj=bpy.data.objects.new(n,bpy.data.cameras.new(n))
    obj.data.lens=lens
    obj.data.clip_start=.006
    point(obj,p)
    return obj
scene.camera=camera('Valley',(-.131,.624,.711),36)
camera('Intake face',(.231,.151,.12),23)
camera('Three quarter',(-.87,.93,.56),43)
for name,p,color,power,size in [('Key',(-.58,.6,.72),(1,.88,.71),19,.66),('Rim',(.46,-.56,.39),(.77,.85,1),26,.44),('Fill',(.44,.29,.56),(.91,.95,1),11,.5)]:
    a=bpy.data.lights.new(name,'AREA')
    a.energy=power
    a.color=color
    a.size=size
    point(bpy.data.objects.new(name,a),p)
bpy.ops.mesh.primitive_plane_add(size=90,location=(0,0,-.58))
floor=bpy.context.object
floor.name='Backdrop'
floor.data.materials.append(bpy.data.materials['stg_dark'])
studio.objects.link(floor)
scene.collection.objects.unlink(floor)
bpy.ops.object.select_all(action='DESELECT')
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        v=a.spaces.active
        v.overlay.show_overlays=False
        v.shading.color_type='MATERIAL'
        v.clip_start=.002
        v.region_3d.view_perspective='CAMERA'
        v.region_3d.view_camera_zoom=9
        v.region_3d.view_location=(0,0,-.135)
        v.region_3d.view_distance=1.
scene.render.filepath='//353.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out),compress=True)
bpy.ops.render.render(write_still=True)
