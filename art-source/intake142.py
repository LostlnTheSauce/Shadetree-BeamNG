"""Blender production source for the 353 Canyon and Sierra single-carb castings.
Use Blender's Python (bpy, bmesh and numpy) from this directory.
Dimensions in mm. Match our heads and carb, not the dimensions of a donor car.
See docs/ModelReview142.md. Does not touch shared materials or other bakes.
"""
from pathlib import Path
import bpy, bmesh
import numpy as np
import json, math
from math import pi, sin, cos
# Reuse the stock castings' loft, end socket and writer. Import only helpers.
src=Path("intake1100.py").read_text()
exec(src[:src.index("def build(")])
source=Path("trim241.py").read_text()
exec(source[source.index("def contour("):source.index("def boss(")])
def socket(k,x,y,r,z,t):
    n=20 if r>10 else 12
    L(k,x,y,[(r+3,z),(r+3,t-1),(r+2,t),(r,t),(r-1,t-1),(r-1,z)],n)
    C('epdm',r-1,z,z+1,x,y,n)
def rounded(k,sections,n=4):
    contour(k,[loop(*a,n) for a in sections])
def channel(x,y,w,h,r,z):
    return loop(x,y,z,w,h,r,5)
def plenum(k,dual,gap):
    bottom=52 if gap else 10
    count=2 if dual else 1
    for i in range(count):
        w=86 if dual else 172
        x=(-43 if i==0 else 43) if dual else 0
        cx=x*.82
        throat=56 if dual else 124
        depth=56 if i else 44
        def rect(z,inset):return channel(x,0,w-2*inset,156-2*inset,13-inset,z)
        a=rect(bottom,6);b=rect(81,0);c=rect(104,0);d=rect(108,3)
        cap(k,a[::-1]);band(k,a,b);band(k,b,c);band('zinc',c,d)
        lip=channel(cx,0,throat+5,122,21,108)
        throat1=channel(cx,0,throat,117,19,105)
        throat2=channel(cx,0,throat-3,113,18,max(bottom+2,depth))
        band('nickel',d,lip);band('zinc',lip,throat1)
        band('steel807',throat1,throat2);cap('phosphate',throat2)
        # Raised ribs on the deep plenum floor, below the butterflies.
        for y in range(-36,37,9):
            z=max(bottom+2,depth)
            T('steel807',1.1,[(cx-throat*.48,y,z),(cx+throat*.48,y,z)],6)
    if dual:
        casting(k,0,0,16,154,bottom,101,5,2)
    for s in (-1,1):
        for y in (-89,89):
            # Machined ears match the four stud datums in workshop.lua.
            x=s*83
            L(k,x,y,[(6,80),(10,80),(14,90),(14,105),(13,107),(6,107),(6,80)],18)
            L('nickel',x,y,[(13,107),(12.5,108),(6.2,108),(5.6,107),(5.6,95)],18)
            T(k,9,[(s*59,y*.72,88),(s*73,y*.9,91),(x,y,95)],10,1)
            T(k,4,[(s*58,y*.78,101),(s*69,y*.91,102),(s*75,y*.96,102)],8)
def runner142(k,s,y,high,gap):
    # Rounded rectangular runner, rising off the shield before turning down.
    t=1 if y>0 else -1
    outer=abs(y)>140
    rise=(79 if high else 66) if gap else (68 if high else 55)
    points=[(s*(46 if outer else 80),t*(72 if outer else 24),rise-4),
            (s*(48 if outer else 101),t*(110 if outer else 39),rise),
            (s*(76 if outer else 107),t*(145 if outer else 78),rise+2),
            (s*105,y,50 if gap else 42),(s*126,y,23)]
    centers=curve(points,1)
    stack=[]
    for i,c in enumerate(centers):
        f=centers[min(len(centers)-1,i+1)]-centers[max(0,i-1)]
        f=f/np.linalg.norm(f)
        w=np.cross([0,0,1],f);w/=np.linalg.norm(w)
        u=np.cross(f,w)
        ring=[c*.001+w*p[0]+u*p[1] for p in loop(0,0,0,46-i*.4,39,14,3)]
        stack.append(ring)
    contour(k,stack)
def tunnel(k):
    # Paired, nearly vertical runners, with a parting seam below the
    # removable cross-plenum. Two square-bore pads on 278 mm centers.
    for sign in (-1,1):
        y=sign*139
        for side in (-1,1):
            def section(x,a,z,w,l,r):
                return loop(x*side,sign*a,z,w,l,r,4)
            rings=[section(107,134,17,40,104,12),section(105,134,37,44,111,13),
                   section(88,134,68,53,115,16),section(52,137,149,63,125,18),
                   section(50,137,161,66,128,18)]
            contour(k,rings)
            for a in (-1,1):
                T(k,4,[(side*122,y+a*21,26),(side*117,y+a*21,61),
                       (side*81,y+a*21,150)],8,1)
            T(k,5,[(side*124,y,26),(side*115,y,63),(side*81,y,150)],8,1)
        rounded(k,[(0,y,150,168,134,24),(0,y,155,172,138,25),(0,y,166,172,138,25)])
        rounded('steel807',[(0,y,157,173,139,25),(0,y,159,173,139,25)])
        # Form the lip around the hollow throat, then recess four runners
        # into the opening. No screws or mounting plates over the air path.
        def ring(w,l,z,r=23):return loop(0,y,z,w,l,r,5)
        a,b,c=ring(146,164,164),ring(158,194,181),ring(154,195,207)
        d,e,f=ring(149,176,229),ring(173,174,244),ring(169,172,246)
        g,h,j=ring(125,124,246),ring(119,118,243),ring(113,112,173)
        for m,n in zip((a,b,c,d,e),(b,c,d,e,f)):band(k,m,n)
        band('nickel',f,g);band('zinc',g,h);band('steel807',h,j)
        cap('phosphate',j)
        for dx,dy in ((114,6),(6,114)):casting('steel807',0,y,dx,dy,172,184,2,1)
        for s in (-1,1):
            for a in (-1,1):
                L(k,s*83,y+a*89,[(6,213),(15,212),(16,237),(15,245),(13,246),(6,246),(6,213)],16)
                L('phosphate',s*83,y+a*89,[(6.1,244),(6.1,215)],12)
    rounded(k,[(0,0,165,138,136,19),(0,0,178,174,148,22),(0,0,207,178,155,22),(0,0,226,145,150,20)])
    for x in range(-42,43,21):
        T(k,3,[(x,-57,226),(x,57,226)],8)
def build142(i):
    dual=i<4;gap=i in (3,5)
    k='aluminium111' if gap else 'alloy'
    rounded(k,[(0,0,0,234,452,26),(0,0,7,246,456,25),(0,0,9,242,451,23)])
    for end in (-1,1):
        rounded(k,[(0,end*220,-2.5,222,39,10),(0,end*220,17,261,39,10),(0,end*220,22,256,32,8)])
        for s in (-1,1):
            T(k,9,[(s*16,end*187,18),(s*82,end*205,18),(s*117,end*216,20)],12,1)
            T(k,3,[(s*18,end*184,26),(s*86,end*207,26),(s*121,end*219,27)],8,1)
    for s in (-1,1):
        rail(k,s,0,472,[(1,98,119,9),(26,109,141,11),(30,114,144,9)])
        for y in (-205.5,-68.5,68.5,205.5):
            x=150*s
            L(k,x,y,[(6,25),(16,25),(17,29),(15,45),(13,47),(6,47),(6,25)],16)
            L('nickel',x,y,[(13,47),(12,48),(6.8,48),(6,47)],16)
            L('phosphate',x,y,[(6,47),(6,26)],16)
            for t in (-1,1):
                T(k,3,[(s*119,y+t*24,23),(s*135,y+t*12,34),(s*142,y+t*10,40)],9,1)
        for j,y in enumerate((-164,-104,104,164)):
            if i!=6:runner142(k,s,y,dual and (j+(s>0))%2,gap)
            rail(k,s,y,49,[(10,98,128,8),(30,105,145,10),(36,110,143,7)])
        # Cast ribs between the end water crossings and the port flanges.
        for e in (-1,1):
            T(k,4,[(s*72,e*213,22),(s*106,e*201,26),(s*115,e*176,37)],8,1)
    if i==6:tunnel(k)
    else:plenum(k,dual,gap)
    for y,r,z in [(182,20,51),(-192,19,38)]:
        socket(k,0,y,r+5,8,z-3)
        socket('nickel',0,y,r,z-4,z)
        for s in (-1,1):socket(k,s*(r+13),y,5,9,z-1)
    for x,y in [(67,194),(-65,196),(-61,-192)]:
        C(k,12,9,32,x,y,16)
        C('steel807',9,32,34,x,y,18)
        C('patina',7.4,34,39,x,y,6)
        C('oil',3.6,39,39.3,x,y,6)
    # Cast ribs give the valley floor a readable gap under the high runners.
    for y in (-110,0,110):
        T(k,3,[(-111,y,17),(-78,y,10),(78,y,10),(111,y,17)],8,1)
    # Oil splash baffle, rolled lip and captive rivets on the underside.
    rounded('steel807',[(0,0,-2,166,308,18),(0,0,-1,168,310,19),(0,0,1,168,310,19)])
    for s in (-1,1):
        for y in (-130,0,130):C('nickel',4,-2.4,-1.8,74*s,y,10)
        for y in (-164,-104,104,164):
            # Slanted port recesses on the diagonal head mating faces.
            def port(r):
                return [np.array([s*(119+z*1000+r),y+x*1000,z*1000])*.001
                        for x,z,_ in loop(0,16,0,36,24,6,3)]
            lip=port(-.01)
            if s>0:lip=lip[::-1]
            cap('phosphate',lip)
    # Enforce the diagonal pushrod envelope before export.
    a=np.asarray(verts)*1000
    assert np.all(a[:,2]>=np.minimum(23.8,abs(a[:,0])-119)-.002),a[np.argmin(a[:,2]-np.minimum(23.8,abs(a[:,0])-119))]
    assert np.allclose(np.ptp(a,axis=0),[334,488,248.5] if i==6 else [334,479,110.5]),np.ptp(a,axis=0)
    export(i)
def export(i):
    # Weld the Blender mesh and split normals only at hard transitions.
    bm=bmesh.new()
    keys=list(faces)
    for j,idx in enumerate(faces.values()):
        for t in range(0,len(idx),3):
            face=bm.faces.new([bm.verts.new(verts[v]) for v in idx[t:t+3]])
            face.material_index=j
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=1e-6)
    bmesh.ops.dissolve_limit(bm,angle_limit=.114,verts=list(bm.verts),edges=list(bm.edges),delimit={'MATERIAL'})
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.71
    for f in bm.faces:f.smooth=True
    mesh=bpy.data.meshes.new("inlet900"+str(i));bm.to_mesh(mesh);bm.free()
    mesh.update()
    assert not mesh.validate() and len(mesh.polygons)<16000
    data=[(keys[p.material_index],[(np.array(mesh.vertices[mesh.loops[j].vertex_index].co),np.array(mesh.corner_normals[j].vector)) for j in p.loop_indices]) for p in mesh.polygons]
    bpy.data.meshes.remove(mesh)
    verts.clear();normals.clear();faces.clear()
    for vehicle in (False,True):
        prefix='sg4_' if vehicle else 'stg_'
        directory=Path('mod/vehicles/barstow') if vehicle else out
        mats=json.loads((directory/('sg4.main.materials.json' if vehicle else 'main.materials.json')).read_text())
        writer=Path('models.py').read_text(encoding='utf8')
        env=dict(np=np,out=directory,materials=mats,verts=verts,normals=normals,faces=faces,print=lambda *a:None)
        exec(writer[writer.index('def save(label)'):writer.index('def ring(')].replace('stg_',prefix),env)
        index={}
        for name,triangle in data:
            assert len(triangle)==3
            for p,n in triangle:
                key=(*p,*n)
                if key not in index:
                    index[key]=len(verts)
                    verts.append(p*[-1,-1,1]+[0,-1.20,.642] if vehicle else p)
                    normals.append(n*[-1,-1,1] if vehicle else n)
                faces.setdefault(prefix+name[4:],[]).append(index[key])
        print(i,vehicle,len(data),'faces',len(verts),'indexed vertices')
        env['save']('inlet900'+str(i))
for i in (6,3,2,4,5):build142(i)
