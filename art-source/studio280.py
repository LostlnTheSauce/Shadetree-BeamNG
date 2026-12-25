"""Blender 4.5 LTS. Reassemble the production meshes at the workshop mounting points."""
from pathlib import Path
names='crankshaft piston conrod mainCapWork1100 rodCapWork1100 oilPump pickup auxPulley auxAlternator auxBelt frontBracket1100 adjust260 plug boot dist cap rotor collar150 longblockP1 head1 head2 head3 camshaft camgear chain crankgear timingCover balancer headSeal spring valve rockerWork1100 post1100 capBolt1100 lockNut1100 rodGuide150 liftSeat150 lifter push150 cover lidBolt1100 waterPump sumpWork1100 seal iron dual seat150iron seat150dual web155iron web155dual hex105'.split()+['valveInstalled250_'+str(i) for i in range(1,9)]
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
for n,y,z in [('camshaft',.31,-.21),('camgear',.334,-.21),('chain',.334,-.21),('crankgear',.334,-.379),('balancer',.36,-.379),('timingCover',.314,-.21),('waterPump',.36,-.21),('sumpWork1100',0,-.49)]:
    if n=='camshaft':place(n,(0,y,z),Matrix.Rotation(radians(315/2),3,'Y'))
    elif n in ('timingCover','balancer','waterPump','sumpWork1100'):
        if n=='balancer':lid=collection('04   Sump, front cover and accessory drive')
        place(n,(0,y,z),c=lid)
    else:place(n,(0,y,z))
for name,p in [('auxPulley',(0,.444,-.379)),('auxAlternator',(-.226,.429,-.146)),('auxBelt',(0,0,0)),('frontBracket1100',(0,0,0))]:
    place(name,p,c=lid)
for x in (-.300,-.152):place("hex105",(x,.390,-.146),Matrix.Rotation(-pi/2,3,'X'),lid)
from math import sin,cos,sqrt,atan2
place('crankshaft',(0,0,-.379),Matrix.Rotation(radians(315),3,'Y'))
for j in range(5):place('mainCapWork1100',(0,(j-2)*.137,-.379))
for s in [-1,1]:
    for j,k in enumerate([0,90,270,180]):
        a=radians(315+k)
        y=(j-1.5)*.137+s*.013
        r=.0127*3.51
        theta=a-s*pi/4
        h=.1621+(r*cos(theta)+sqrt((.0254*5.7)**2-(r*sin(theta))**2)-.0254*9.025)/sqrt(2)
        pin=Vector((r*sin(a),y,-.379+r*cos(a)))
        wrist=Vector((s*h,y,-.379+h))
        place('piston',wrist,Matrix.Rotation(s*pi/4,3,'Y'))
        v=wrist-pin
        for n in ['conrod','rodCapWork1100']:place(n,pin,Matrix.Rotation(atan2(v.x,v.z),3,'Y'))
place('oilPump',(0,.23,-.466))
place('pickup',(0,.21,-.493))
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
        place('spring',at(.028,y,.099),R,c)
        place('valveInstalled250_'+str(8-j if side<0 else j+1),at(.028,y,.099),bank,c)
        place('adjust260',pivot+bank@Vector((-.025,0,0)),bank,c)
for n,title in [('iron','07   Iron intake'),('dual','08   Aluminum intake')]:
    c=collection(title)
    optional(c)
    place(n,(0,0,-.108),None,c)
    for prefix in ('seat150','web155'):place(prefix+n,c=c)
    for x in (-.136,.136):
        for y in (-.2055,-.0685,.0685,.2055):place('hex105',(x,y,-.084),None,c)
scene.render.engine='CYCLES'
scene.render.threads_mode="FIXED"
scene.render.threads=6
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
camera('Valley',(-.131,.624,.711),36)
camera('Intake face',(.231,.151,.12),23)
scene.camera=camera('Three quarter',(-.91,1.26,.47),50)
pointTarget=Vector((0,.045,-.274))
scene.camera.rotation_euler=(pointTarget-scene.camera.location).to_track_quat('-Z','Y').to_euler()
for name,p,color,power,size in [('Key',(-.58,.6,.72),(1,.88,.71),19,.66),('Rim',(.46,-.56,.39),(.77,.85,1),26,.44),('Fill',(.44,.29,.56),(.91,.95,1),11,.5),('Front strip',(-.15,1.2,-.16),(.85,.91,1),44,.84),('Case softbox',(-1.2,.3,-.24),(1,.95,.86),38,.78)]:
    a=bpy.data.lights.new(name,'AREA')
    a.energy=power
    a.color=color
    a.size=size
    point(bpy.data.objects.new(name,a),p)
bpy.ops.mesh.primitive_plane_add(size=90,location=(0,0,-.627))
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
