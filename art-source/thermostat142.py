"""353 water neck, upper hose and bypass. Run with Blender Python after cooling210.
Source dimensions in mm, y toward fan. All meshes reuse existing visibility groups.
"""
from pathlib import Path
import bpy, bmesh
from math import sin, cos, pi
import numpy as np
source=Path('art120.py').read_text()
exec(source[:source.index("cast('steel807',-57")])
source=Path('cooling210.py').read_text()
exec(source[source.index('def nipple('):source.index('nipple(-157')])
exec(source[source.index('def band('):source.index('def neck(')])
def surface(k,a,b):
    for i in range(len(a)):
        tri(k,a[i-1],a[i],b[i])
        tri(k,a[i-1],b[i],b[i-1])
def smooth(label):
    # Recompute smooth normals along the bends with hard edges at the seats.
    bm=bmesh.new()
    keys=list(faces)
    for j,idx in enumerate(faces.values()):
        for start in range(0,len(idx),3):
            face=bm.faces.new([bm.verts.new(verts[v]) for v in idx[start:start+3]])
            face.material_index=j
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.0000003)
    bmesh.ops.dissolve_limit(bm,angle_limit=.045,verts=list(bm.verts),edges=list(bm.edges),delimit={'MATERIAL'})
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.74
    for f in bm.faces:f.smooth=True
    mesh=bpy.data.meshes.new(label)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    assert not mesh.validate(),label
    verts.clear();normals.clear();faces.clear()
    cache={}
    for face in mesh.polygons:
        assert len(face.loop_indices)==3
        for i in face.loop_indices:
            pos=tuple(mesh.vertices[mesh.loops[i].vertex_index].co)
            norm=tuple(mesh.corner_normals[i].vector)
            key=pos+norm
            if key not in cache:
                cache[key]=len(verts)
                verts.append(pos);normals.append(norm)
            faces.setdefault(keys[face.material_index],[]).append(cache[key])
    print(label,len(mesh.polygons),'faces')
    bpy.data.meshes.remove(mesh)
    save(label)
def flange(k):
    from mathutils import geometry, Vector
    # Tangent arcs around the central seat and two bolt ears form one
    # continuous machined face with three openings. No internal split lines.
    alpha=np.arccos((26-12)/33)
    def edge(z,offset):
        points=[]
        for x,a,b,r in [(33,-alpha,alpha,12),(0,alpha,pi-alpha,26),
                        (-33,pi-alpha,pi+alpha,12),(0,pi+alpha,2*pi-alpha,26)]:
            for t in np.linspace(a,b,11):
                points.append(np.array([x+(r-offset)*cos(t),(r-offset)*sin(t),z])*.001)
        return points
    def openings(z,offset):
        return [[np.array([x+(r+offset)*cos(t),(r+offset)*sin(t),z])*.001 for t in around(n)]
                for x,r,n in [(-33,5.1,16),(0,16.4,24),(33,5.1,16)]]
    contours=[(edge(z,r),openings(z,o)) for z,r,o in [(1,.7,.5),(2,0,0),(9.6,0,0),(11,1.3,.9)]]
    for (outer,holes),(top,bores) in zip(contours,contours[1:]):
        surface(k,outer,top)
        for lower,upper in zip(holes,bores):surface('phosphate',upper,lower)
    for i,sign in [(0,-1),(-1,1)]:
        outer,holes=contours[i]
        rings=[outer]+[v[::-1] for v in holes]
        ps=sum(rings,[])
        tris=geometry.tessellate_polygon([[Vector(p[:2]) for p in v] for v in rings])
        assert len(tris)==len(ps)+4
        for a,b,c in tris:
            if np.cross(ps[b]-ps[a],ps[c]-ps[a])[2]*sign<0:b,c=c,b
            tri(k,ps[a],ps[b],ps[c])
    for x in (-33,33):
        L('steel807',x,0,[(6,11),(10.5,11),(10.5,11.3),(6,11.3),(6,11)],16)
    L('epdm',0,0,[(16,0),(24,0),(24,1),(16,1),(16,0)],28)
def casting(k):
    flange(k)
    L(k,0,0,[(16,10),(22,10),(22,14),(20,17),(18,22),(14,22),(14,10)],28)
    # Swept elbow with rolled cuff and open bore. y=182+77, z=-57+51 at lip.
    a=[]
    def ring(y,z,t,r):
        return [np.array([r*cos(u),y+r*sin(u)*cos(t),z-r*sin(u)*sin(t)])*.001 for u in around(28)]
    for t in np.linspace(0,pi/2,11):
        a.append(ring(30*(1-cos(t)),21+30*sin(t),t,18-1.5*t/(pi/2)))
    for y,r in [(68,16.5),(70,18.15),(73,18.15),(75,16.5),(76,16.5),(77,15.5),(77,14),(76,13.5)]:
        a.append(ring(y,51,pi/2,r))
    for i in range(len(a)-1):
        surface('nickel' if i in (15,16) else k,a[i],a[i+1])
    interior=[a[-1]]+[ring(30*(1-cos(t)),21+30*sin(t),t,13.5) for t in np.linspace(pi/2,0,11)]
    for i in range(len(interior)-1):surface('phosphate',interior[i],interior[i+1])
    # Stamped skirt, brass motor, return spring and the lower bridge.
    L('zinc',0,0,[(0,1),(17,1),(18,.6),(18,-1),(16,-2),(14,-2),(12,1)],28)
    L('brass',0,0,[(0,-28),(5,-28),(7,-26),(7,-10),(9,-9),(9,-4),(6,-2),(6,2),(0,2)],18)
    for s in (-1,1):
        cast('nickel',s*13,0,-23,2.5,6,23,1)
        pin('nickel',2.8,(s*13,0,-22),(s*5,0,-27),10)
    T('steel807',1.2,[(10*cos(t),10*sin(t),-3-t*.84) for t in np.linspace(0,7*pi,49)],6)
for i,k in [(1,'aluminium111'),(2,'dark')]:
    casting(k)
    smooth('m4thermostat'+str(i))
for on in [False,True]:
    a,b,c=(250,598,-145) if on else (294,537,-93)
    route=[(0,230,-6),(0,269,-6),(27,305,-6),(43,398,21),(65,450,34),(151,465,30),
           (211,470,-6),(a,473,c*.64),(a,492,c),(a,b-(57 if on else 27),c),(a,b+14,c)]
    T('epdm',20,route,24,2)
    band(0,243,-6,20)
    band(a,b,c,20)
    if not on:mouth(a,b+14,c,20)
    smooth('m4upperHose'+('' if on else 'Free150'))
    # Bypass feed intersects the side of the water crossover, below the insert.
    T('aluminium111',13,[(7,195,-79),(21,221,-79),(81,237,-86),(109,252,-91),(109,275,-91)],20,2)
    nipple(109,274,-91,10,27)
    x,y,z=(109,391,-173) if on else (150,359,-141)
    T('epdm',14,[(109,279,-91),(109,309,-91),(x,331,-105),(x,335,z),(x,y+11,z)],20,2)
    band(109,290,-91,14);band(x,y,z,14)
    if not on:mouth(x,y+11,z,14)
    smooth('bypass150'+str(int(on)))
# Keep the water scale on the outlet lip and outer cuff, including when loose.
for i in range(24):
    mat=['walnut','faded','grain','ivory'][i%4]
    a=i*2.4
    r=14.5+(i%3-1)*.82
    x,z=r*cos(a),51+r*sin(a)
    pin(mat,.85+.3*(i%4),(x,75,z),(x,77.4+.31*(i%4),z),6)
smooth('cool550Scale')
# Vehicle coordinates and material names are baked by the shared native writer.
bake=Path("native1100.py").read_text()
code=bake[:bake.index("for name in ('iron'")]
code=code.replace("step=.001 if name","step=.0002 # if name")
exec(code.replace("exec(source,ns)","exec('\\n'.join(line for line in source.splitlines() if not line.startswith(\"(out/'sg4.main.materials.json')\")),ns)"))
for key in ['m4upperHose','m4upperHoseFree150','bypass1501','bypass1500']:add(key,key)
for key in ['m4thermostat1','m4thermostat2']:
    add(key,key,0,.182,-.057)
    for x in [-.033,.033]:add(key,'hex105',x,.182,-.046)
ns['emit']()
