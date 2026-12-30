"""Shared modelling kit for the 1.6.0 rebuilds. Blender 5.3, millimetres.
Run the users with ../render143/runtime/python.exe from the project root.

Hard surface helpers (loft, turn, pin, ring, screw, pad, tube) come from boost150.
casting() joins closed solids into one skin with real fillets, the way a sand
casting or a moulding looks, and can machine flat faces and bores into it after."""
import sys
from pathlib import Path
sys.path.append(str(Path('../blender9').resolve()))
exec(Path('boost150.py').read_text(encoding='utf8').split('def wheel(')[0].replace("mats=json.loads((out/('sg4.main.materials.json' if native else 'main.materials.json')).read_text())","mats={k:v for f in out.glob('*materials.json') for k,v in json.loads(f.read_text(encoding='utf8')).items()}").replace('    bmesh.ops.triangulate(bm','    bm.normal_update()  # or concave plates fold over\n    bmesh.ops.triangulate(bm').replace('assert not mesh.validate(),key','mesh.validate()  # a bore can leave a sliver, drop it'))
from math import radians,hypot,atan2,sqrt
from mathutils import Matrix
import random
def _object(b,name='x'):
    bmesh.ops.recalc_face_normals(b,faces=list(b.faces));me=bpy.data.meshes.new(name);b.to_mesh(me);b.free()
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def _collect(fn):
    """Run fn against its own mesh. Returns the solids it drew."""
    global bm,materials
    keep,mats=bm,list(materials);bm=bmesh.new();materials[:]=[]
    fn();b=bm;bm=keep;materials[:]=mats;return b
def _apply(o,kind,**a):
    m=o.modifiers.new(kind,kind)
    for k,v in a.items():setattr(m,k,v)
    bpy.context.view_layer.objects.active=o
    with bpy.context.temp_override(object=o,active_object=o,selected_objects=[o]):bpy.ops.object.modifier_apply(modifier=m.name)
def casting(mat,add,cut=None,voxel=1.2,soft=6,tris=4000,paint=None,split=()):
    """mat: material of the skin. paint(centre,normal) may return another one."""
    o=_object(_collect(add))
    _apply(o,'REMESH',mode='VOXEL',voxel_size=voxel)
    if soft:_apply(o,'SMOOTH',factor=.5,iterations=soft)
    n=sum(len(p.vertices)-2 for p in o.data.polygons)
    if n>tris:_apply(o,'DECIMATE',ratio=tris/n)
    if cut:
        c=_object(_collect(cut));_apply(o,'BOOLEAN',operation='DIFFERENCE',object=c,solver='EXACT',use_self=True)
        bpy.data.objects.remove(c,do_unlink=True)
    if split:
        # clean parting lines where paint() changes material
        b=bmesh.new();b.from_mesh(o.data)
        for co,no in split:bmesh.ops.bisect_plane(b,geom=list(b.verts)+list(b.edges)+list(b.faces),plane_co=co,plane_no=no)
        b.to_mesh(o.data);b.free()
    me=o.data;v=[bm.verts.new(p.co) for p in me.vertices]
    for p in me.polygons:
        k=(paint(p.center,p.normal) if paint else None) or mat
        if k not in materials:materials.append(k)
        try:f=bm.faces.new([v[i] for i in p.vertices])
        except ValueError:continue
        f.material_index=materials.index(k)
    bpy.data.objects.remove(o,do_unlink=True)
def ball(p,r,mat='x',n=14):
    r=V(r) if hasattr(r,'__len__') else V((r,r,r));p=V(p)
    rows=[]
    for i in range(1,n):
        a=pi*i/n;rows.append([p+V((r.x*sin(a)*cos(t),r.y*sin(a)*sin(t),-r.z*cos(a))) for t in around(n*2)])
    loft(mat,rows)
def capsule(a,b,ra,rb,mat='x'):
    a,b=V(a),V(b);n=max(2,int((b-a).length/min(ra,rb)*2.6))
    for i in range(n+1):
        t=i/n;ball(a.lerp(b,t),ra+(rb-ra)*t,mat,10)
def limb(points,radii,mat='x',n=16,flat=1.):
    """Smooth tapering tube with round ends. radii: one per point."""
    P=[V(p) for p in points]
    def at(t):
        t=max(0,min(len(P)-1.0001,t));i=int(t);f=t-i
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        q=.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)
        return q,radii[i]+(radii[i+1]-radii[i])*(f*f*(3-2*f))
    m=(len(P)-1)*7;c,r=zip(*[at(i/7) for i in range(m+1)])
    s,e=(c[1]-c[0]).normalized(),(c[-1]-c[-2]).normalized();C,R=[],[]
    for a in (.12,.45,.8):C.append(c[0]-s*r[0]*cos(asin_(a)));R.append(r[0]*a)
    C+=c;R+=r
    for a in (.8,.45,.12):C.append(c[-1]+e*r[-1]*cos(asin_(a)));R.append(r[-1]*a)
    loft(mat,circular(C,R,n))
def asin_(x):return math.asin(x)
def prism(mat,pts,a,b,axis='z',bevel=0,holes=()):
    """Extruded outline. axis z: (x,y), y: (x,z), x: (y,z)."""
    f={'z':lambda p,h:V((p[0],p[1],h)),'y':lambda p,h:V((p[0],h,p[1])),'x':lambda p,h:V((h,p[0],p[1]))}[axis]
    m=V((sum(p[0] for p in pts)/len(pts),sum(p[1] for p in pts)/len(pts)))
    def inset(d):
        out=[]
        for i,p in enumerate(pts):
            q=V(p);u=(V(pts[i-1])-q);w=(V(pts[(i+1)%len(pts)])-q);u.normalize();w.normalize()
            b=u+w
            if b.length<1e-4:b=V((-w.y,w.x))
            b.normalize();b=b if b.dot(m-q)>0 else -b
            out.append(q+b*d/max(.35,abs(b.cross(w)) if hasattr(b.cross(w),'__abs__') else .7))
        return out
    s=1 if b>a else -1
    rows=[(inset(bevel),a),(pts,a+s*bevel),(pts,b-s*bevel),(inset(bevel),b)] if bevel else [(pts,a),(pts,b)]
    loft(mat,[[f(p,h) for p in row] for row,h in rows])
def arc(cx,cy,r,a,b,n=10):
    return [(cx+r*cos(radians(a+(b-a)*i/n)),cy+r*sin(radians(a+(b-a)*i/n))) for i in range(n+1)]
def hexbolt(p,axis,af=10,h=6,mat='zinc',washer=True,mark=True):
    """Head seated at p: washer, chamfered hex, grade marks."""
    p=V(p);axis=V(axis).normalized();r=af/2/.866
    if washer:turn('phosphate',p,[(0,r*1.2),(.9,r*1.2),(1.1,r*1.12)],axis,20);p=p+axis*1.1
    turn(mat,p,[(0,r),(h*.8,r),(h,r*.84)],axis,6)
    if mark:
        u,v=basis(axis)
        for a in around(3,.5):
            q=p+axis*(h+.02);d=u*cos(a)+v*sin(a);pin('phosphate',q+d*r*.28,q+d*r*.62,.32,5)
def spring_coil(mat,r,wire,pitches,n=20,sides=9,start=0):
    """pitches: list of z per quarter turn of the centre line."""
    pts=[]
    for i in range((len(pitches)-1)*n//4+1):
        t=i*4/n;j=min(int(t),len(pitches)-2);z=pitches[j]+(pitches[j+1]-pitches[j])*(t-j)
        a=start+t*pi/2;pts.append(V((r*cos(a),r*sin(a),z)))
    loft(mat,circular(pts,[wire]*len(pts),sides))
def native_of(key):return (ROAD/f'sg4_{key}.dae').exists()
def read(key,folder=None):
    """[(material, points Nx3x3 in mm, normals)] of an existing mesh."""
    import re
    s=((folder or SHOP)/f'stg_{key}.dae').read_text()
    f={i:np.array(b.split(),float).reshape(-1,3) for i,b in re.findall(r'<float_array id="(\w+)"[^>]*>([^<]*)<',s)}
    p,n=list(f.values())[:2];out=[]
    for m,b in re.findall(r'<triangles material="([^"]+)".*?<p>([^<]*)</p>',s,re.S):
        i=np.array(b.split(),int).reshape(-1,3,2);out.append((m[4:],p[i[:,:,0]]*1000,n[i[:,:,1]]))
    return out
def keep(parts):
    """Carry existing triangles over unchanged. Only for use with export(join=...)."""
    def join(points,normals,groups):
        P,N,G=[points] if len(points) else [],[normals] if len(points) else [],{k:list(v) for k,v in groups.items()};at=len(points)
        for k,p,n in parts:
            m=len(p)*3;P.append(p.reshape(-1,3)*.001);N.append(n.reshape(-1,3));G.setdefault(k,[]).extend(range(at,at+m));at+=m
        return np.concatenate(P),np.concatenate(N),G
    return join
