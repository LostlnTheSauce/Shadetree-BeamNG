"""Shadetree 353 / editable front drive, rotor and rocker adjuster.
From the project root: blender -b --factory-startup -P timing260.py
References: Cloyes https://cloyes.com/parts/part/9-3100 and timing diagrams
https://cloyes.com/tech-center/high-performance-sets . All geometry is original.
Dimensions in metres except the legacy front1100 profiles, which are mm.
"""
from pathlib import Path
import os, math, json
import bpy, bmesh
from mathutils import Vector
from mathutils.geometry import tessellate_polygon
os.chdir(Path(__file__).resolve().parent)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
exec(Path("camgear170.py").read_text().split("def build():")[0])
front=Path("front1100.py").read_text()
exec(front[:front.index("# Drawn-steel cover")])
writer=save
def save(label,origin=(0,0,0)):
    # Retain all pieces in an editable Blender file with named surfaces,
    # preserving their workshop pivots instead of centering each bounding box.
    mesh=bpy.data.meshes.new(label)
    coords=[]; cache={}; polys=[]; indices=[]
    for j,(name,v) in enumerate(faces.items()):
        m=bpy.data.materials.get(name) or bpy.data.materials.new(name)
        prop=materials[name]['Stages'][0]
        m.diffuse_color=prop.get('baseColorFactor',[.32,.33,.34,1])
        m.metallic=prop.get('metallicFactor',.5)
        m.roughness=prop.get('roughnessFactor',.4)
        mesh.materials.append(m)
        for k in range(0,len(v),3):
            f=[]
            for index in v[k:k+3]:
                point=tuple(round(float(x),7) for x in verts[index])
                if point not in cache:
                    cache[point]=len(coords);coords.append(point)
                f.append(cache[point])
            if len(set(f))==3:
                polys.append(tuple(f));indices.append(j)
    mesh.from_pydata(coords,[],polys)
    for p,i in zip(mesh.polygons,indices): p.material_index=i
    obj=bpy.data.objects.new(label,mesh)
    bpy.context.collection.objects.link(obj)
    obj.location=origin
    mesh.update()
    writer(label)

# Slotted adjuster and low jam nut centred on pushrod socket.
cyl('phosphate',.006,.002,.0075,count=18)
cyl('zinc',.0068,.0055,.0082,count=6)
lathe('brass',[(0,.007),(.005,.007),(.005,.010),(.0045,.0106),(0,.0106)],count=20)
box('dark',0,0,.0105,.0089,.0015,.00028)
save('adjust260',(.23,0,-.04))

# Fitted hand-turn fastener, also used on the empty crank snout.
disc('phosphate',-.001,.0018,.0147,n=24)
disc('zinc',.0016,.009,.011,n=6)
disc('steel807',.0087,.0095,.00985,n=6)
disc('alloy',.00935,.00965,.0058,n=16)
box('brass',.006,.0096,-.001,.006,.0005,.002)
save('turn260',(.28,0,-.06))

# Positive X brass pointer. The #1 contact is fixed to the housing, so the
# exposed shaft can be indexed with the cap lifted clear of the distributor.
lathe('phosphate',[(0,0),(.012,0),(.014,.003),(.014,.011),(.010,.014),(0,.014)],count=28)
box('oxblood',.017,0,.005,.046,.016,.008)
for y in (-.008,.008): box('red',.020,y,.008,.040,.002,.005)
box('brass',.020,0,.013,.039,.008,.0015)
box('brass',.039,0,.011,.005,.012,.0045)
for x in (.012,.029):cyl('zinc',.0015,.014,.015,x,0,10)
cyl('nickel',.004,.013,.017,count=18)
cyl('brass',.002,.017,.018,count=12)
save('rotor',(.25,0,.03))
# Inboard brass "1" stripe and ivory identifying ring at tower 1.
lathe('red',[(.049,0),(.052,0),(.052,.007),(.050,.010),(.049,.032),(.047,.037),
  (.039,.044),(.027,.046),(.018,.046),(.015,.048),(0,.048),
  (0,.043),(.031,.042),(.044,.034),(.046,.010),(.049,0)],count=56)
for a in around(8):
    x,y=.040*cos(a),.040*sin(a)
    lathe('red',[(0,.030),(.010,.030),(.010,.048),(.008,.051),(.008,.061),(.007,.062),(0,.062)],x,y,24)
    cyl('brass',.005,.061,.063,x,y,16)
    cyl('dark',.0035,.063,.0633,x,y,16)
lathe('brass',[(.0078,.051),(.0087,.051),(.0087,.056),(.0078,.056),(.0078,.051)],.040,0,24)
box('brass',.050,0,.005,.003,.006,.041)
cyl('red',.013,.043,.058,count=24)
cyl('red',.010,.058,.065,count=24)
cyl('brass',.005,.065,.066,count=16)
cyl('dark',.003,.066,.0662,count=16)
for s in (-1,1):
    box('zinc',0,s*.052,.001,.009,.003,.011)
    box('dark',0,s*.050,.011,.010,.005,.002)
save('cap',(.25,0,.072))

# Build the front-gear web from a hollow triangulated profile. Each through
# window has rounded ends, machined sides and visible rear faces.
def solid(name,loops,y0,y1):
    loops=[[(float(x),float(z)) for x,z in loop] for loop in loops]
    vectors=[[Vector((x,z,0)) for x,z in loop] for loop in loops]
    flat=[v for loop in vectors for v in loop]
    bm=bmesh.new()
    layers=[[bm.verts.new((v.x,y,v.y)) for v in flat] for y in (y0,y1)]
    for f in tessellate_polygon(vectors):
        for layer in layers:bm.faces.new([layer[i] for i in f])
    j=0
    for loop in loops:
        for k in range(len(loop)):
            a,b=j+k,j+(k+1)%len(loop)
            bm.faces.new((layers[0][a],layers[0][b],layers[1][b],layers[1][a]))
        j+=len(loop)
    assert all(e.is_manifold for e in bm.edges)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    for f in bm.faces:tri(name,*(tuple(v.co) for v in f.verts))
    bm.free()

def arc(x,z,r,t0,t1,n):return [(x+r*cos(t),z+r*sin(t)) for t in np.linspace(t0,t1,n,endpoint=False)]
def window(t,r=.045,w=.0063,h=.438):
    a,b=t-h,t+h
    return (arc(0,0,r+w,a,b,16)+arc(r*cos(b),r*sin(b),w,b,b+pi,10)+
            arc(0,0,r-w,b,a,16)+arc(r*cos(a),r*sin(a),w,a+pi,a+2*pi,10))[::-1]
solid('steel807',[arc(0,0,.062,0,2*pi,84),arc(0,0,.026,2*pi,0,48)]+
      [window(t) for t in around(3,pi/2)],-.004,.004)
disc('chrome',-.004,.004,.034,.029,n=48)
disc('alloy',-.009,.007,.031,.012,n=48)
disc('phosphate',-.010,.0055,.0122,n=32)
disc('chrome',-.007,.007,.068,.0605,n=80)
for i in range(40):
    for y in (-.0045,.0045):tooth('zinc',2*pi*(i+.5)/40,.0674,.0755,.042,.016,y-.0024,y+.0024)
for a in around(3,-pi/2):
    x,z=.021*cos(a),.021*sin(a)
    disc('phosphate',.0068,.008,.0073,x=x,z=z,n=20)
    disc('zinc',.0078,.0125,.006,x=x,z=z,n=6)
    disc('dark',-.0125,-.008,.005,x=x,z=z,n=12)
disc('brass',.0065,.008,.0029,x=.019,z=.017,n=12)
def dot(z,dz,y):
    disc('phosphate',y-.001,y+.0006,.0055,z=z,n=22)
    disc('brass',y+.0004,y+.0013,.0043,z=z,n=22)
    disc('ivory',y+.0012,y+.0016,.0021,z=z,n=16)
    box('brass',0,y+.0006,z+dz*.5-.5*abs(dz),.0025,.0011,abs(dz))
dot(-.061,.008,.007)
save('camgear',(0,0,0))

disc('alloy',-.011,.009,.032,.017,n=48)
disc('chrome',-.006,.010,.021,.0171,n=40)
for i in range(20):
    for y in (-.0045,.0045):tooth('zinc',2*pi*(i+.5)/20,.0315,.0387,.089,.034,y-.0024,y+.0024)
box('dark',0,.010,-.023,.006,.001,.006)
dot(.026,-.005,.010)
save('crankgear',(0,0,-.169))

# Open roller chain. Pitch-circle tangency and length solved for 60 links
# on 40/20 teeth at 169 mm centres. Pins sit between successive teeth.
D=.169
R=.073
for _ in range(8):
    a=math.asin(R*.5/D)
    R=2*D*math.cos(a)/(1.5*pi-a)
r=R/2
assert .073 < R < .074 and .0365 < r < .037, (R,r)
line=D*math.cos(a)
upper=(pi+2*a)*R
lower=(pi-2*a)*r
pitch=(upper+lower+2*line)/60
def position(s):
    if s<upper:
        ang=-a+s/R
        return R*cos(ang),R*sin(ang)
    s-=upper
    if s<line:return -R*cos(a)+s*sin(a),-R*sin(a)-s*cos(a)
    s-=line
    if s<lower:
        ang=pi+a+s/r
        return r*cos(ang),r*sin(ang)-D
    s-=lower
    return r*cos(a)+s*sin(a),-D-r*sin(a)+s*cos(a)
pins=[position((a*R+j*pitch)%(60*pitch)) for j in range(60)]
for j,(x,z) in enumerate(pins):
    X,Z=pins[j-1]
    d=math.atan2(Z-z,X-x)
    outline=arc(x,z,.0042,d+pi/2,d+3*pi/2,6)+arc(X,Z,.0042,d-pi/2,d+pi/2,6)
    y=.008+.0015*(j%2)
    for off in (-y,y):
        solid('alloy' if j%2 else 'zinc',[outline],off-.00065,off+.00065)
    disc('phosphate',-.0075,.0075,.0033,x=x,z=z,n=8)
    disc('steel807',-.0107,.0107,.00195,x=x,z=z,n=8)
save("chain")

# A graduated fixed timing tab on the cover and a single moving stripe on
# the damper. The centre mark reads TDC at 675° or 315° crank angle.
exec(front[front.index("# Drawn-steel cover"):front.index("# Formed timing pointer")])
def clock(deg,r,y,z0=0):
    t=math.radians(deg)
    return r*sin(t),y,z0+r*cos(t)
def tab(deg,r): return clock(deg,r,98,-169)
T('steel807',5.2,[(71,10,-92),(71,55,-92),(53,96,-99),(47,96,-97)],10,1)
def rim(a,b,r,z0=-.169):
    return [(x,z) for x,y,z in [clock(t,r,0,z0) for t in np.linspace(a,b,15)]]
solid('phosphate',[rim(11,44,.089)+rim(44,11,.081)],.096,.098)
# The scalloped scale sits clear of the belt. A brass triangular pointer
# with a bright central hairline distinguishes true zero from all other ticks.
for degrees in range(-10,21,2):
    if degrees==0:continue
    t=34-degrees
    pin('ivory' if degrees%10==0 else 'zinc',.87 if degrees%10==0 else .60,tab(t,80.7),tab(t,88.8 if degrees%10==0 else 85.1),8)
points=[tab(34,79.7),tab(31.2,89.3),tab(36.8,89.3)]
solid('brass',[[(x/1000,z/1000) for x,y,z in points]],.0981,.09975)
pin('ivory',1.08,clock(34,79.8,99.7,-169),clock(34,89.1,99.7,-169),10)
save("timingCover",(.49,-.020,0))

exec(front[front.index("# Solid harmonic balancer"):front.index("for i in range(-4,5):")])
pin('ivory',1.6,clock(79,60,52),clock(79,78,52),10)
pin('ivory',1.3,clock(79,79,47),clock(79,79,51),10)
pin('ivory',1.3,clock(79,79,3),clock(79,79,23),10)
save("balancer",(.49,.026,-.169))

for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.color_type='MATERIAL'
            space.shading.show_cavity=True
            space.clip_start=.001
            space.region_3d.view_rotation=Vector((0,-1,0)).to_track_quat('-Z','Y')
            space.region_3d.view_location=(.25,0,-.06)
            space.region_3d.view_distance=.73
            space.region_3d.view_perspective='ORTHO'
bpy.ops.wm.save_as_mainfile(filepath=str(Path("timing260.blend").resolve()))

