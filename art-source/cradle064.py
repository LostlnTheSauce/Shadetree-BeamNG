"""Spearleaf yard core. Run with Blender Python from Shadetree400.
Reference for bolted rails and swivel casters
https://www.speedwaymotors.com/Rolling-Engine-Cradle-Stand-SBC-BBC-Chevy-V8%2C330741.html
"""
import os,sys
from pathlib import Path
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy
from mathutils import Vector
from math import pi,cos,sin
bpy.ops.wm.read_factory_settings(use_empty=True)
src=Path("models.py").read_text()
exec(src[:src.index("def ring(")].replace("(out/'main.materials.json').write_text(json.dumps(materials,indent=2))",""))
def material(k):
 m=bpy.data.materials.get(k) or bpy.data.materials.new(k)
 m.diffuse_color=(*palette[k][:3],1)
 return m
def part(k,bevel=0):
 o=bpy.context.object
 o.data.materials.append(material(k))
 if bevel:
  b=o.modifiers.new("Fold radius","BEVEL")
  b.width=bevel;b.segments=2
 return o
def rail(k,a,b,w,d=None,r=.002):
 mid=(Vector(b)+Vector(a))*.5
 delta=Vector(b)-Vector(a)
 bpy.ops.mesh.primitive_cube_add(size=1,location=mid)
 o=part(k,r);o.scale=w,d or w,delta.length
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 o.rotation_euler=delta.to_track_quat('Z','Y').to_euler()
def drum(k,a,b,r,n=24):
 v=Vector(b)-Vector(a)
 bpy.ops.mesh.primitive_cylinder_add(vertices=n,location=(Vector(b)+Vector(a))*.5,radius=r,depth=v.length)
 part(k).rotation_euler=v.to_track_quat('Z','Y').to_euler()
def export(name):
 group=bpy.data.collections.new(name)
 bpy.context.scene.collection.children.link(group)
 dg=bpy.context.evaluated_depsgraph_get()
 for ob in list(bpy.context.scene.collection.objects):
  obj=ob.evaluated_get(dg)
  mesh=obj.to_mesh()
  mesh.calc_loop_triangles()
  for t in mesh.loop_triangles:
   tri(mesh.materials[t.material_index].name,*(tuple(obj.matrix_world@mesh.vertices[i].co) for i in t.vertices))
  obj.to_mesh_clear()
  group.objects.link(ob)
  bpy.context.scene.collection.objects.unlink(ob)
 save(name)
for i in [-1,1]:
 x=i*.298
 rail('oxblood',(x,-.44,.135),(x,.44,.135),.059,.048)
 for j in [-1,1]:
  y=j*.355
  drum('alloy',(x,y,.077),(x,y,.114),.041)
  drum('rubber',(x-.021,y-.014,.041),(x+.021,y-.014,.041),.041)
  for side in [-1,1]:
   X=x+side*.025
   rail('nickel',(X,y,.098),(X,y-.014,.04),.042,.006)
   drum('dark',(X,y-.014,.041),(X+side*.009,y-.014,.041),.012,6)
  y=j*.24
  rail('red',(x,y,.148),(i*.165,y,.459),.049,.045)
  rail('oxblood',(x,y-j*.12,.15),(x*.84,y,.261),.026)
  rail('dark',(i*.165,y-.063,.455),(i*.165,y+.063,.455),.063,.018)
  for k in [-1,1]:
   drum('nickel',(i*.196,y+k*.043,.449),(i*.208,y+k*.043,.449),.013,6)
 rail('oxblood',(-.3,i*.386,.14),(.3,i*.386,.14),.048)
# Square stock with a hanging inventory ticket at the side, removable filter.
rail('dark',(.298,.27,.15),(.47,.245,.635),.015)
rail('paper',(.47,.245,.551),(.47,.245,.703),.116,.007)
drum('brass',(.47,.239,.69),(.47,.254,.69),.008)
for j in range(13):
 x=.429+.0065*j
 rail('dark',(x,.25,.578),(x,.25,.611),.002 if j%3 else .005,.002,0)
for j in range(3):
 rail('walnut',(.424,.25,.637+j*.014),(.487+.008*j,.25,.637+j*.014),.004,.003,0)
drum('dark',(-.159,-.212,.392),(-.233,-.212,.392),.037)
drum('ivory',(-.229,-.212,.282),(-.229,-.212,.399),.048)
drum('blue',(-.229,-.212,.34),(-.229,-.212,.367),.0485)
export('coreCart064')
drum('nickel',(0,-.024,0),(0,.031,0),.021,12)
drum('slate',(0,.03,0),(0,.062,0),.027)
rail('nickel',(0,.046,0),(0,.046,.201),.018)
drum('rubber',(0,.046,.168),(0,.046,.263),.015)
drum('red',(0,.046,.26),(0,.046,.265),.015)
export('coreBar064')
bpy.ops.wm.save_as_mainfile(filepath=str(Path("cradle064.blend").resolve()))
