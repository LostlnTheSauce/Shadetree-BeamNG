"""Blender 5.3. Run ../render143/runtime/python.exe bayEngine090.py in the project.
Bake the customer's stock cleaner as one handled assembly and the original 353
firing order as eight independent leads, each with fitted and parked poses.
See docs/Engine090.md for dimensions and references.
"""
from pathlib import Path
import sys, json
from math import pi, sin, cos, radians
from xml.etree import ElementTree as ET
sys.path.insert(0,str(Path('../blender9').resolve()))
import bpy
from mathutils import Matrix, Vector as V
import numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
out=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((out/'main.materials.json').read_text())
source=Path('models.py').read_text()
exec(source[source.index('verts=[]'):source.index('def lathe(')])
exec(source[source.index('def save(label):'):source.index('def ring(')])

def bake(points, polygons, mats, split_normals=None):
    mesh=bpy.data.meshes.new('bay090')
    mesh.from_pydata(points, [], polygons)
    mesh.update()
    if mesh.validate(): raise ValueError("Invalid faces")
    mesh.calc_loop_triangles()
    for f in mesh.loop_triangles:
        if f.area<1e-12:continue
        k=mats if isinstance(mats,str) else mats[f.polygon_index]
        stream=faces.setdefault('stg_'+k,[])
        for j in f.vertices:
            stream.append(len(verts))
            verts.append(tuple(mesh.vertices[j].co))
            normals.append(tuple(f.normal if split_normals is None else split_normals[j]))
    bpy.data.meshes.remove(mesh)

def reuse(path,rot,origin,visible=None):
    root=ET.parse(path)
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in root.findall('.//{*}float_array')]
    xyz=[];polys=[];mats=[];norm=[]
    for g in root.findall('.//{*}triangles'):
        if visible and not visible(g.attrib['material'][4:]): continue
        for t in np.fromstring(g.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2):
            start=len(xyz)
            polys.append((start,start+1,start+2))
            mats.append(g.attrib['material'][4:])
            for i,j in t:
                xyz.append(rot @ V(v[i])+origin)
                norm.append(rot @ V(n[j]))
    bake(xyz,polys,mats,norm)

for piece in ['base','filter','lid']:
    reuse('mod/vehicles/barstow/sg4_'+piece+'.dae',Matrix.Diagonal((-1,-1,1)),V((0,-1.2,-.824)))
assert .347<np.ptp(np.array(verts)[:,0])<.358
save('bayAir090')

# The original loom is one flexbody. Keep the same eight towers and combs as
# native260.py. A boot pulls up and aft without moving neighboring wires.
def path(mat,pts,r=.00425,res=8):
    polys=[]; xyz=[]
    ref=V((0,1,0))
    for j,p in enumerate(pts):
        axis=(pts[min(j+1,len(pts)-1)]-pts[max(0,j-1)]).normalized()
        side=axis.cross(ref).normalized()
        ref=side.cross(axis).normalized()
        for i in range(res):
            a=2*pi*i/res
            xyz.append(p+(ref*cos(a)+side*sin(a))*r)
            if j:
                a=j*res+i;b=j*res+(i+1)%res
                polys.append((a-res,b-res,b,a))
    bake(xyz,polys,mat)

def bend(a,b,c,d,n):
    return [a*(1-u)**3+b*3*u*(1-u)**2+c*3*u*u*(1-u)+d*u**3 for u in np.linspace(0,1,n+1)[1:]]

for socket in range(1,9):
    j=(socket-1)%4
    s=-1 if socket<=4 else 1
    angle=-[1,5,4,2,6,3,7,8].index(socket)*pi/4
    root=V((.040*cos(angle),-.315+.040*sin(angle),.061))
    mid=V((s*(.302+.009*j),-.345-j*.012,.012+j*.007))
    x=s*(.380+.013*j)
    comb=V((x,-.265,-.062))
    y=(j-1.5)*.137
    exit=V((x,y-(.037 if j<2 else .090),-.062))
    base=V((s*.307,y+(.034 if j<2 else -.034),-.212))
    rot=Matrix.Rotation(s*radians(81),3,'Y')
    axis=rot@V((0,0,1))
    for parked in [False,True]:
        p=base+(V((s*.051,-.052,.068)) if parked else V((0,0,0)))
        terminal=p+axis*.079
        tail=terminal+V((s*.010,0,.006))
        pts=[root]+bend(root,root+V((0,0,.049+.006*j)),V((s*.205,-.373-.012*j,.061+.008*j)),mid,5)
        pts+=bend(mid,mid+V((s*.054,.008,-.026)),comb+V((0,-.055,.003)),comb,4)+[exit]
        pts+=bend(exit,exit+V((s*.014,.057,-.011)),tail+V((s*.052,0,.007)),tail,7)+[terminal]
        path("paint3",pts)
        path("phosphate",[root-V((0,0,.014)),root+V((0,0,.004))],.008,10)
        # Molded boot with raised crimp band. End overlaps the wire by 3 mm.
        profile=[(.023,.009),(.025,.012),(.030,.012),(.031,.011),(.066,.011),(.068,.012),(.076,.012),(.082,.009),(.082,.002),(.078,.002),(.075,.007),(.023,.007),(.023,.009)]
        for m,((z,r),(zz,rr)) in enumerate(zip(profile,profile[1:])):
            ring=[p+rot@V((radius*cos(i*pi/7),radius*sin(i*pi/7),h)) for h,radius in [(z,r),(zz,rr)] for i in range(14)]
            bake(ring,[(i,(i+1)%14,(i+1)%14+14,i+14) for i in range(14)],"brass" if m==5 else "epdm")
        save(('bayPark090_' if parked else 'bayLead090_')+str(socket))


# Split the workshop radiator at the cap. The mouth stays on the upper tank.
for cap in [False,True]:
    reuse(out/'stg_m4radiator1.dae',Matrix.Identity(3),V((-.202,0,-.210) if cap else (0,0,0)),lambda k:(k in ('paper','nickel'))==cap)
    if not cap:
        # The support covers the tank on a Barstow. Bring the fill neck up
        # behind its edge, with a rolled lip and a visible open bore.
        ring=[(.023,.206),(.023,.224),(.022,.228),(.022,.309),(.024,.312),
              (.024,.328),(.026,.329),(.026,.334),(.029,.335),(.029,.338),
              (.020,.338),(.020,.309),(.019,.29)]
        def setback(z):
            return -.060*max(0,min(1,(z-.228)/.081))
        for j,((r,h),(rr,hh)) in enumerate(zip(ring,ring[1:])):
            coords=[(.202+rad*cos(i*pi/12),setback(z)+rad*sin(i*pi/12),z) for rad,z in [(r,h),(rr,hh)] for i in range(24)]
            bake(coords,[(i,(i+1)%24,(i+1)%24+24,i+24) for i in range(24)],'nickel' if 5<=j<10 else 'dark')
    save('bayRadCap090' if cap else 'bayRad090')

# A radiator stay from the tank flange up to the native support.
for y,z,l,h in [(0,.058,.044,.116),(-.026,.113,.094,.005),(0,.003,.068,.006)]:
    bpy.ops.mesh.primitive_cube_add(size=1)
    tab=bpy.context.object
    tab.scale=(.047,l,h)
    tab.location=(0,y,z)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    bevel=tab.modifiers.new('formed edge','BEVEL')
    bevel.width=.0018
    bevel.segments=2
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    bake([tab.matrix_world@v.co for v in tab.data.vertices],[tuple(f.vertices) for f in tab.data.polygons],"dark")
    bpy.data.objects.remove(tab,do_unlink=True)
save('bayStay090')

# Slotted worm-drive clamp screw and flared fuel-line union. Existing hose
# bands and lines stay in their workshop meshes. Z is the fastener axis.
def lathe090(m,profile,count):
    for (r,z),(rr,h) in zip(profile,profile[1:]):
        ring=[(rad*cos(i*2*pi/count),rad*sin(i*2*pi/count),height)
              for rad,height in ((r,z),(rr,h)) for i in range(count)]
        bake(ring,[(i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count)],m)

lathe090("zinc",[(.0029,-.011),(.0029,0),(.0055,0),(.0055,.0013),(.0047,.0016),(.0039,.0016)],16)
lathe090("steel807",[(.0047,.001),(.0047,.0047),(.0043,.0052),(.00015,.0052)],6)
bpy.ops.mesh.primitive_cube_add(size=1)
slot=bpy.context.object
slot.scale=(.0078,.0014,.0002)
slot.location.z=.00523
bake([slot.location+V((v.co.x*slot.scale.x,v.co.y*slot.scale.y,v.co.z*slot.scale.z)) for v in slot.data.vertices],
     [tuple(f.vertices) for f in slot.data.polygons],"dark")
save("bayWorm090")
lathe090("brass",[(.0052,-.008),(.0099,-.008),(.0117,-.007),(.0117,.006),(.0102,.007),(.0052,.007),(.0052,-.008)],6)
save("bayUnion090")
