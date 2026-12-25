"""Build portable instrument kit via ../render143/runtime/python.exe instruments092.py.
Metres, Z up. Reference silhouettes and mechanics in docs/Diagnosis092.md.
Uses the existing material bank and flat triangle COLLADA writer.
"""
from pathlib import Path
import sys,json
from math import pi,sin,cos
sys.path.insert(0,str(Path("../blender9").resolve()))
import bpy
from mathutils import Vector as V
import numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
out=Path("mod/art/shapes/shadetree_grant")
materials=json.loads((out/"main.materials.json").read_text())
source=Path("models.py").read_text()
verts=[];normals=[];faces={}
exec(source[source.index("def save(label):"):source.index("def ring(")])

def freeze(mat,bevel=0):
    o=bpy.context.object
    if bevel:
        mod=o.modifiers.new("Cast edge","BEVEL")
        mod.width=bevel
        mod.segments=2
        mod.limit_method='ANGLE'
        bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh=o.data
    mesh.calc_loop_triangles()
    stream=faces.setdefault("stg_"+mat,[])
    matrix=o.matrix_world
    rotation=matrix.to_3x3()
    for tri in mesh.loop_triangles:
        if tri.area<1e-13:continue
        n=tuple((rotation@tri.normal).normalized())
        for j in tri.vertices:
            stream.append(len(verts))
            verts.append(tuple(matrix@mesh.vertices[j].co))
            normals.append(n)
    bpy.data.objects.remove(o,do_unlink=True)
    bpy.data.meshes.remove(mesh)

def block(mat,x,y,z,w,l,h,bevel=0,angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=(0,0,angle))
    bpy.context.object.dimensions=(w,l,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    freeze(mat,bevel)

def rod(mat,a,b,r,n=12,edge=0):
    a,b=V(a),V(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=(b-a).length,location=(a+b)*.5)
    bpy.context.object.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    bpy.context.view_layer.update()
    freeze(mat,edge)

def disc(mat,x,y,z,h,r,n=32,e=0): rod(mat,(x,y,z),(x,y,z+h),r,n,e)

# Remote starter with knurled button, indicator and separate strain reliefs.
block("rubber",0,0,.016,.041,.119,.032,.009)
block("dark",0,0,.027,.038,.116,.019,.006)
for i in range(5):
    block("rubber",0,-.036+i*.009,.021,.043,.005,.034,.002)
disc("nickel",0,.031,.035,.005,.015,24,.001)
disc("rubber",0,.031,.04,.002,.012)
disc("red",0,.031,.042,.007,.010,24,.0015)
disc("nickel",0,.006,.036,.002,.004,12)
disc("glass",0,.006,.038,.001,.003,12)
for x,m in [(-.008,'rubber'),(.008,'red')]:
    rod(m,(x,-.055,.018),(x,-.079,.018),.0055)
    for n in range(3):rod('dark',(x,-.06-.005*n,.018),(x,-.062-.005*n,.018),.0063)
save('p5remote092')
disc("glow",0,0,0,.002,.003,12)
save('p5ready092')
for side,mat in [('Red','red'),('Black','rubber')]:
    # Unit longitudinal axis for the adjustable cable sections.
    disc(mat,0,0,0,1,.0017,8)
    save('p5lead'+side+'092')
    # Spring grips, exposed jaws and insulated handles.
    for s in (-1,1):
        rod("nickel",(.003*s,0,0),(.008*s,0,.025),.0025,6)
        rod(mat,(.008*s,0,.024),(.005*s,0,.054),.004,8)
        block("brass",.003*s,0,.004,.003,.007,.008,.0006)
    rod("dark",(0,-.006,.022),(0,.006,.022),.004)
    rod(mat,(0,0,.046),(0,0,.066),.004)
    save('p5clip'+side+'092')
    disc("nickel",0,0,0,.024,.0013,10)
    disc(mat,0,0,.023,.077,.005,12,.001)
    disc(mat,0,0,.035,.005,.009,16,.001)
    for i in range(4):disc("dark",0,0,.078+.004*i,.0015,.00535,12)
    disc("dark",0,0,.1,.01,.0038,10)
    save('p5probe'+side+'092')

# The meter is stored with probes. Use the separate body once picked up.
block("paper",0,0,.017,.073,.146,.034,.007)
block("dark",0,0,.032,.066,.14,.008,.003)
block("rubber",0,.039,.036,.058,.039,.004,.0015)
block("dark",0,.039,.040,.051,.032,.001,.0003)
disc("ivory",-.001,.032,.041,.0006,.00095,10)
block("ivory",.020,.026,.0415,.001,.004,.0005,angle=.34)
block("ivory",.0214,.026,.0415,.001,.004,.0005,angle=-.34)
for n in range(3):block("ash",-.02+n*.02,.011,.037,.016,.008,.005,.0015)
disc("rubber",0,-.016,.035,.007,.019,28,.001)
block("stone",0,-.016,.043,.008,.034,.005,.002,.37)
for n in range(11):
    a=n*pi/10
    block("ivory",.022*cos(a),.022*sin(a)-.016,.0365,.001,.003,.0006,angle=a-pi/2)
for x,m in [(-.015,"rubber"),(.015,"red")]:
    disc("nickel",x,-.054,.036,.002,.009)
    disc(m,x,-.054,.038,.006,.006,12,.001)
save('p5liveMeter092')
# Four independent places, plus sign. Reuse ten small segment meshes.
for i,segments in enumerate(('abcdef','bc','abged','abgcd','fgbc','afgcd','afgecd','abc','abcdefg','afbgcd','g')):
    for seg in segments:
        if seg in 'agd':
            block('ivory',0,{'a':.007,'g':0,'d':-.007}[seg],0,.0059,.0013,.00055)
        else:
            block('ivory',.0033 if seg in 'bc' else -.0033,.0035 if seg in 'bf' else -.0035,0,.0013,.0058,.00055)
    save('p5digit092_'+str(i))

# Folding stand and rack, plus ruled indicator and damped vacuum gauge.
block("red",-.413,-.012,.005,.197,.21,.012,.002)
block("dark",-.413,-.012,.012,.192,.205,.003)
for x in (-.507,-.41,-.317):block("oxblood",x,-.012,.016,.004,.20,.008,.001)
save("p5wing092")
for dial in (False,True):
    if dial:
        block("dark",0,-.055,.013,.046,.048,.026,.003)
        block("red",0,-.055,.026,.042,.04,.007,.002)
        disc("nickel",0,-.055,.029,.002,.011)
        block("rubber",0,-.055,.033,.007,.021,.007,.001,.42)
        rod("nickel",(-.037,-.059,.013),(-.037,.036,.013),.004)
        for y in (-.055,.033):
            rod("chrome",(-.04,y,.013),(0,y,.013),.004)
            disc("brass",-.037,y,.006,.015,.0075,6)
            disc("rubber",-.037,y,.021,.006,.006,12,.001)
        rod("brass",(0,.014,.013),(0,-.012,.013),.005,8)
        # A compact right-angle lever. A plunger flexes into the cam
        # and bears on the hub face, never on the magnetic foot.
        rod("chrome",(0,-.012,.013),(0,-.019,.013),.0025,8)
        disc("dark",0,-.019,.003,.015,.0055,16)
        rod("brass",(-.007,-.019,.01),(.007,-.019,.01),.0025,10)
    else:
        pts=[(0,.005,.012),(0,-.04,.012),(-.006,-.068,.012),(-.023,-.079,.012),(-.036,-.069,.012),(-.036,-.033,.012)]
        for x,y in zip(pts,pts[1:]): rod("rubber",x,y,.004,8)
        for x,y in [(0,-.029),(-.036,-.041)]:rod("brass",(x,y,.012),(x,y+.019,.012),.007,6)
    r=.033 if dial else .04
    disc("rubber",0,.032,0,.025,r,40,.002)
    disc("nickel",0,.032,.024,.005,r-.001,40,.001)
    disc("dark" if dial else "blue",0,.032,.029,.001,r-.004,40)
    disc("ivory",0,.032,.030,.0007,r-.006,40)
    count=50 if dial else 30
    for n in range(count+1):
        a=pi*(1.25-1.5*n/count)
        length=.008 if n%5==0 else .004
        radius=r-.007-length/2
        block("red" if (n>6 if dial else n<10) else "dark",radius*cos(a),.032+radius*sin(a),.031,.001 if n%5 else .0016,length,.0005,angle=a-pi/2)
    disc("brass",0,.032,.031,.004,.003,12)
    save("p5dial092" if dial else "p5vacuum")
block("oxblood",.008,0,0,.029,.0017,.0014,.0003)
save("p5hand092")

# Shoe and plunger unfold when placed. Kept separate from the stored
# unit so the rig also lies flat on a bench or the rolling tray.
block("dark",0,-.055,-.048,.040,.038,.098,.002)
block("nickel",0,-.055,-.091,.042,.040,.013,.001)
for x in (-.013,.013):
    block("rubber",x,-.055,-.1,.010,.035,.008,.001)
save("p5shoe092")
disc("chrome",0,-.019,-.093,.098,.002,12)
disc("brass",0,-.019,-.102,.011,.003,12)
save("p5plunger092")

# Listening probe, compression ferrule and nonconductive diaphragm body.
# The point sits at the measured contact, its stem runs along local Z.
disc("nickel",0,0,0,.151,.002,12,.0005)
disc("brass",0,0,.15,.013,.006,6,.0005)
disc("dark",0,0,.162,.034,.014,24,.002)
for z in (.166,.174,.182,.190):disc("rubber",0,0,z,.003,.015,24)
disc("nickel",0,0,.194,.004,.012,24)
disc("dark",0,0,.198,.009,.006,16)
save("p5listen092")

# Dial numbers. A separate overlay only while a gauge is in hand or at
# its measuring point keeps glyphs out of the general workshop draw list.
def glyph(text,x,y,size,mat):
    bpy.ops.object.text_add(location=(x,.032+y,.0312))
    ob=bpy.context.object
    ob.data.body=text
    ob.data.align_x="CENTER"
    ob.data.align_y="CENTER"
    ob.data.size=size
    ob.data.resolution_u=2
    ob.data.offset=.000055
    bpy.ops.object.convert(target='MESH')
    freeze(mat)

for key,values,unit,r,size,mat in (
    ("oilGauge",range(0,101,25),"PSI",.0157,.0064,"ivory"),
    ("coolGauge",range(0,16,3),"PSI",.0159,.0064,"dark"),
    ("vacuum",range(0,31,5),"inHg",.0185,.0064,"dark"),
    ("dial092",[0,.3,.6,.9,1.2,1.5],"mm",.0123,.0049,"dark")
):
    for j,value in enumerate(values):
        a=pi*(1.25-1.5*j/(len(values)-1))
        glyph(str(value),r*cos(a),r*sin(a),size,mat)
    glyph(unit,0,-.71*r,size*.84,mat)
    save("p5scale"+key+"092")
