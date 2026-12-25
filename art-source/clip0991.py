"""Clipboard picture only, nothing in the mod uses it. runtime/python clip0991.py OUTDIR"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path('../blender9').resolve()))
import bpy,math
out=Path(sys.argv[1]).resolve()
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene
def mat(n,c,r=.6,m=0,img=None):
    x=bpy.data.materials.new(n);x.use_nodes=True;b=x.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r;b.inputs['Metallic'].default_value=m
    if img:
        t=x.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(img));x.node_tree.links.new(t.outputs[0],b.inputs['Base Color'])
    return x
def box(n,x,y,z,w,h,d,m,bev=.001):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z));o=bpy.context.object;o.name=n;o.scale=(w,h,d)
    bpy.ops.object.transform_apply(scale=True);b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=3;o.data.materials.append(m);return o
def cyl(n,x,y,z,r,l,m,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=l,location=(x,y,z),rotation=rot,vertices=40);o=bpy.context.object;o.data.materials.append(m);bpy.ops.object.shade_smooth();return o
wood=mat('board',(.17,.075,.03),.55);steel=mat('steel',(.62,.63,.65),.28,1);dark=mat('hole',(.02,.02,.02),.8)
page=mat('page',(1,1,1),.9,0,out/'paper.png');under=mat('under',(.78,.76,.7),.9);yellow=mat('pencil',(.85,.45,.03),.4);pink=mat('rubber',(.75,.25,.22),.8);tip=mat('tip',(.7,.5,.3),.8);string=mat('string',(.55,.5,.4),.9)
# metres, face toward +Z
box('board',0,0,.002,.25,.345,.004,wood,.002)
for i,a in enumerate((.9,-.6)):
    o=box('sheet',.001*i,-.018,.0045+.0004*i,.216,.28,.0003,under,.0001);o.rotation_euler.z=math.radians(a)
bpy.ops.mesh.primitive_grid_add(size=1,x_subdivisions=20,y_subdivisions=30,location=(0,-.018,.0056));p=bpy.context.object;p.scale=(.216,.28,1);bpy.ops.object.transform_apply(scale=True)
for v in p.data.vertices:
    k=max(0,(-v.co.y-.09)/.05)*max(0,(v.co.x+.02)/.128);v.co.z+=.009*k*k
p.data.materials.append(page);bpy.ops.object.shade_smooth()
box('plate',0,.146,.0075,.15,.03,.004,steel,.0015);box('jaw',0,.128,.0085,.15,.010,.005,steel,.002)
cyl('spring',0,.147,.0125,.0055,.075,steel,(0,math.pi/2,0));box('lever',0,.163,.017,.055,.028,.002,steel,.001)
for x in(-.055,.055):cyl('rivet',x,.148,.0105,.004,.003,steel)
cyl('hook',0,.176,.010,.0022,.03,steel,(math.pi/2,0,0))
# pencil on a string
px=.143;cyl('pen',px,-.035,.006,.0037,.13,yellow,(math.pi/2,0,0));cyl('ferr',px,.034,.006,.0039,.01,steel,(math.pi/2,0,0));cyl('rub',px,.043,.006,.0037,.01,pink,(math.pi/2,0,0))
bpy.ops.mesh.primitive_cone_add(radius1=.0037,radius2=.0004,depth=.016,location=(px,-.108,.006),rotation=(math.pi/2,0,0));bpy.context.object.data.materials.append(tip)
c=bpy.data.curves.new('s','CURVE');c.dimensions='3D';c.bevel_depth=.0007;s=c.splines.new('BEZIER');s.bezier_points.add(2)
for q,co in zip(s.bezier_points,((.07,.148,.011),(.118,.10,.008),(px,.032,.0095))):q.co=co;q.handle_left_type=q.handle_right_type='AUTO'
o=bpy.data.objects.new('s',c);S.collection.objects.link(o);c.materials.append(string)
bpy.ops.mesh.primitive_plane_add(size=3,location=(0,0,-.012));w=bpy.context.object;w.is_shadow_catcher=True
bpy.ops.object.light_add(type='AREA',location=(-.5,1.1,1.3));l=bpy.context.object;l.data.energy=22;l.data.size=.5;l.rotation_euler=(-math.radians(40),-math.radians(20),0)
W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;W.node_tree.nodes['Background'].inputs[0].default_value=(.75,.85,1,1);W.node_tree.nodes['Background'].inputs[1].default_value=.55
bpy.ops.object.camera_add(location=(.01,0,1.3));cam=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=.46;S.camera=cam
S.render.engine='CYCLES';S.cycles.samples=48;S.cycles.use_denoising=False;S.render.film_transparent=True
S.render.resolution_x,S.render.resolution_y=1080,1380;S.view_settings.view_transform='Standard'
S.render.image_settings.file_format='PNG';S.render.image_settings.color_mode='RGBA';S.render.filepath=str(out/'board.png')
bpy.ops.render.render(write_still=True)
