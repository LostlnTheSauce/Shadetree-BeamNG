"""Original Shadetree V8 run cradle, in metres relative to the carb pad.
Build with ../render143/runtime/python.exe stand062.py. See docs/RunStand062.md.
Model in Blender's BMesh, then export evaluated triangles via the game's DAE writer.
"""
from pathlib import Path
import os,sys,json,math
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy,bmesh,numpy as np
from mathutils import Matrix,Vector
from math import sin,cos,pi
out=Path(__file__).parent/'mod/art/shapes/shadetree_grant'
materials=json.loads((out/'main.materials.json').read_text())
source=Path("models.py").read_text()
exec(source[source.index("def save(label):"):source.index("def ring(")])
verts=[];normals=[];faces={}
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.engine='BLENDER_EEVEE'
scene.unit_settings.system='METRIC'
mats={}
bm=bmesh.new()
V=Vector
def material(k):
    if k not in mats:
        info=materials['stg_'+k]['Stages'][0]
        m=bpy.data.materials.new('stg_'+k)
        m.diffuse_color=info['baseColorFactor']
        m.metallic=info.get('metallicFactor',0)
        m.roughness=info.get('roughnessFactor',.6)
        mats[k]=m
    return list(mats).index(k)
def make(k,op,**kw):
    vs=op(bm,**kw)['verts']
    mi=material(k)
    for v in vs:
        for f in v.link_faces:f.material_index=mi
def box(k,o,size,rx=0,ry=0):
    make(k,bmesh.ops.create_cube,size=1,matrix=Matrix.Translation(o)@Matrix.Rotation(rx,4,'X')@Matrix.Rotation(ry,4,'Y')@Matrix.Diagonal((*size,1)))
def cyl(k,a,b,r,n=16):
    a,b=V(a),V(b)
    make(k,bmesh.ops.create_cone,cap_ends=True,cap_tris=False,segments=n,radius1=r,radius2=r,depth=(a-b).length,
        matrix=Matrix.Translation((a+b)*.5)@(b-a).to_track_quat('Z','Y').to_matrix().to_4x4())
def hose(k,r,*path):
    # BMesh tubes with rounded elbows and a ferrule at each end.
    pts=[V(p) for p in path]
    smooth=[pts[0]]
    for a,b,c in zip(pts,pts[1:],pts[2:]):
        d=min(.066,(a-b).length*.42,(c-b).length*.42)
        left=b+(a-b).normalized()*d
        right=b+(c-b).normalized()*d
        for u in [0,.25,.5,.75,1]:smooth.append(left*(1-u)**2+2*b*u*(1-u)+right*u*u)
    smooth.append(pts[-1])
    frame=None
    for i,p in enumerate(smooth):
        tangent=(smooth[min(i+1,len(smooth)-1)]-smooth[max(i-1,0)]).normalized()
        if frame is None:frame=tangent.orthogonal()
        second=tangent.cross(frame).normalized()
        frame=second.cross(tangent)
        loop=[bm.verts.new(p+r*(cos(j*pi/6)*frame+sin(j*pi/6)*second)) for j in range(12)]
        if i:
            for j in range(12):bm.faces.new([prev[j-1],prev[j],loop[j],loop[j-1]]).material_index=material(k)
        prev=loop
    for p,q in [(pts[0],pts[1]),(pts[-1],pts[-2])]:
        v=(q-p).normalized()
        cyl('nickel',p+v*r*.5,p+v*r*1.4,r*1.16)
def finish(key):
    global bm
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    m=bpy.data.meshes.new(key)
    bm.to_mesh(m)
    bm.free();bm=bmesh.new()
    o=bpy.data.objects.new(key,m)
    scene.collection.objects.link(o)
    for mat in mats.values():m.materials.append(mat)
    for f in m.polygons:
        for i in f.vertices:
            faces.setdefault(m.materials[f.material_index].name,[]).append(len(verts))
            verts.append(tuple(m.vertices[i].co))
            normals.append(tuple(f.normal))
    save(key)
    return o
# Welded rails bolt onto existing rolling stand. Compact heat exchanger below fan.
box('blue',(0,.505,-.951),(.805,.062,.044))
for side in [-1,1]:
    x=.41*side
    box('blue',(x,.141,-.975),(.051,.75,.05))
    box('dark',(x,.093,-.94),(.243,.39,.024))
    for y in [-.035,.216]:box('blue',(x*.93,y,-.977),(.176,.054,.042))
    cyl('alloy',(side*.34,.504,-.94),(side*.34,.504,-.922),.014,6)
box('rubber',(0,.586,-.798),(.6,.072,.277))
for i in range(-23,24):box('ash',(i*.011,.625,-.8),(.004,.006,.243))
for i in range(-5,6):box('stone',(0,.63,-.799+i*.021),(.531,.005,.003))
for sign in [-1,1]:
    x=.291*sign
    box('alloy',(x,.588,-.804),(.051,.101,.305))
    box('nickel',(0,.589,-.8+.14*sign),(.57,.095,.019))
    box('blue',(x,.533,-.827),(.039,.028,.249))
    for z in [-.91,-.676]:
        cyl('chrome',(x,.635,z),(x,.649,z),.009,6)
cyl('alloy',(.29,.584,-.66),(.29,.584,-.625),.026)
cyl('paper',(.29,.584,-.626),(.29,.584,-.613),.034,10)
# Fuel cell and battery.
box('oxblood',(.421,.076,-.823),(.215,.343,.206))
for y in [-.039,.19]:box('dark',(.421,y,-.82),(.218,.032,.215))
cyl('rubber',(.422,.083,-.727),(.422,.083,-.707),.046)
cyl('red',(.422,.083,-.708),(.422,.083,-.691),.042,12)
cyl('brass',(.384,.24,-.741),(.384,.24,-.68),.014)
box('dark',(-.409,.106,-.826),(.198,.317,.206))
box('rubber',(-.409,.106,-.735),(.21,.334,.033))
box('ivory',(-.51,.108,-.823),(.004,.194,.085))
box('ember',(-.513,.108,-.801),(.004,.195,.014))
for i in range(6):cyl('ash',(-.41,.012+.037*i,-.719),(-.41,.012+.037*i,-.71),.013)
for x,k in [(-.47,'red'),(-.35,'nickel')]:
    cyl(k,(x,.217,-.72),(x,.217,-.692),.022)
    cyl('chrome',(x,.217,-.694),(x,.217,-.678),.012)
# Upright, sloping instrument binnacle and knurled throttle.
box('blue',(.454,.464,-.484),(.047,.046,1))
box('dark',(.454,.464,-.356),(.058,.056,.117))
panel=V((.459,.50,-.035));T=.56
def fp(x,y,z):return panel+Matrix.Rotation(T,3,'X')@V((x,y,z))
box('oxblood',panel,(.368,.067,.225),T)
box('red',fp(0,.033,0),(.364,.005,.216),T)
for x in [-.165,.165]:
    for z in [-.09,.09]:cyl('chrome',fp(x,.035,z),fp(x,.039,z),.005,8)
def print_face(text,x,z,unit,depth=.049):
    for i,ch in enumerate(text):
        pattern={'R':(6,5,6,5,5),'P':(6,5,6,4,4),'M':(5,7,7,5,5),'O':(7,5,5,5,7),
                 'I':(7,2,2,2,7),'L':(4,4,4,4,7),'T':(7,2,2,2,2),'E':(7,4,6,4,7),
                 'H':(5,5,7,5,5),'S':(7,4,7,1,7),'A':(2,5,7,5,5),'F':(7,4,6,4,4),
                 '0':(7,5,5,5,7),'1':(2,6,2,2,7),'2':(7,1,7,4,7),'3':(7,1,7,1,7),
                 '4':(5,5,7,1,1),'6':(7,4,7,5,7),'8':(7,5,7,5,7),'X':(5,5,2,5,5)}
        for row,bits in enumerate(pattern[ch]):
            for col in range(3):
                if bits & (4>>col):
                    u=x+(1-col+4*((len(text)-1)*.5-i))*unit
                    v=z+(2-row)*unit
                    pixels=[bm.verts.new(fp(u+dx*unit*.48,depth,v+dy*unit*.48))
                            for dx,dy in [(-1,-1),(-1,1),(1,1),(1,-1)]]
                    bm.faces.new(pixels).material_index=material('ivory')
for x in [-.111,0,.111]:
    print_face('RPM' if x>0 else 'OIL' if x==0 else 'TEMP',x,.019,.0022)
    graduations=('0','3','6') if x>0 else ('0','40','80') if x==0 else ('60','160','260')
    for dx,value in zip([.023,0,-.023],graduations):
        print_face(value,x+dx,.060 if dx==0 else .031,.00195 if x>=0 else .00155)
    print_face('X1000' if x>0 else 'PSI' if x==0 else 'F',x,.005,.0014)

    for m,y,r in [('nickel',.046,.052),('rubber',.048,.047)]:cyl(m,fp(x,.035,.037),fp(x,y,.037),r,32)
    for i in range(17):
        a=2.17-i*4.34/16
        short=(i%2)*.004
        o=fp(x+.038*sin(a),.049,.037+.038*cos(a))
        box('red' if i>13 or x==0 and i<3 else 'ivory',o,(.003,.001,.009-short),T,a)
    cyl('nickel',fp(x,.048,.037),fp(x,.057,.037),.006)
for x,m,r in [(-.108,'dark',.028),(.016,'red',.024),(.105,'paper',.026)]:
    cyl('chrome',fp(x,.035,-.056),fp(x,.043,-.056),r+.005)
    cyl('rubber',fp(x,.043,-.056),fp(x,.065,-.056),r)
    cyl(m,fp(x,.064,-.056),fp(x,.072,-.056),r*.93)
for x,title in [(.105,'START'),(.016,'STOP')]:
    print_face(title,x,-.056,.00195,.073)
print_face('THROTTLE',-.108,-.094,.00225,.0368)
finish('rig062')
box('ivory',(0,0,.009),(.005,.003,.018))
mark=finish('throttle062')
mark.location=fp(-.108,.073,-.056)
mark.rotation_euler.x=T
for i,x in enumerate([-.111,0,.111]):
    # Dynamic needles share one pivot-relative model.
    if i==0:
        box('paper',(0,0,.014),(.003,.002,.046))
        o=finish('needle062')
        o.location=fp(x,.052,.037);o.rotation_euler.x=T
    else:
        copy=o.copy();scene.collection.objects.link(copy);copy.location=fp(x,.052,.037)
# Bypass original radiator, fuel tank and wiring on this self-contained test loop.
hose('rubber',.019,(.292,.586,-.686),(.291,.731,-.68),(.242,.712,-.26),(.204,.61,-.02),(.046,.461,-.007),(.036,.276,-.055))
hose('rubber',.021,(-.293,.576,-.872),(-.254,.451,-.884),(-.24,.387,-.316),(-.097,.364,-.242))
finish('water062')
hose('rubber',.009,(.384,.24,-.685),(.384,.301,-.521),(.336,.307,-.296),(.18,.275,-.293))
finish('feed062')
hose('red',.008,(-.47,.217,-.683),(-.47,.221,-.588),(-.448,-.144,-.565),(-.282,-.316,-.515),(.168,-.314,-.51),(.182,-.237,-.392))
hose('rubber',.008,(-.35,.217,-.683),(-.356,.173,-.584),(-.201,.145,-.478))
finish('power062')
# Temporary pump-outlet to inlet coupler for engines without a hard line.
hose('rubber',.008,(.183,.274,-.29),(.212,.32,-.287),(.219,.362,-.112),(.201,.354,.047),(.153,.271,.072),(.132,.134,.072))
cyl('brass',(.132,.13,.072),(.135,.146,.072),.014,6)
finish('union062')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path("stand062.blend").resolve()))


