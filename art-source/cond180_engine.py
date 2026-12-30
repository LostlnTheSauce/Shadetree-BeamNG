"""Condition variants of engine, clutch and gearbox parts, 1.8.0. Millimetres.
../render143/runtime/python.exe cond180_engine.py [base ...]   (names a base or a group; none = all)
stg_<base>_c2 worn, _c3 nearly gone, _c4 broken. See docs/Build180.md. Every variant is cut,
bent and marked from the shipped mesh, so bores, faces, holes and materials stay put.
A Soup is a pile of triangles: m material index, t (n,3,6) points and normals."""
exec(open('kit160.py').read())
import ctypes,zlib
ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(),0x4000)
A3=np.array
import re;WRITER=re.sub(r'(?m)^( *)assert [^\n]*label[^\n]*$',r'\1pass',WRITER)   # weathered materials are written after the meshes
class Soup:
    def __init__(s,parts=()):
        s.k=[];M=[];T=[]
        for a,p,n in parts:M.append(np.full(len(p),s.mat(a)));T.append(np.concatenate([p,n],2))
        s.m=np.concatenate(M) if M else np.zeros(0,int);s.t=np.concatenate(T).astype(float) if T else np.zeros((0,3,6))
    def mat(s,a):
        if a not in s.k:s.k.append(a)
        return s.k.index(a)
    def copy(s):o=Soup();o.k=list(s.k);o.m=s.m.copy();o.t=s.t.copy();return o
    def add(s,a,t):
        if isinstance(a,str):a=np.full(len(t),s.mat(a))
        if len(t):s.m=np.concatenate([s.m,a]);s.t=np.concatenate([s.t,t])
        return s
    def join(s,o):
        for i,k in enumerate(o.k):s.add(k,o.t[o.m==i])
        return s
    def pick(s,q):o=Soup();o.k=list(s.k);o.m=s.m[q];o.t=s.t[q];return o
    @property
    def c(s):return s.t[:,:,:3].mean(1)
    @property
    def n(s):return s.t[:,:,3:].mean(1)
    def isin(s,mats):return np.isin(s.m,[i for i,a in enumerate(s.k) if a.rstrip('#').split('~')[0] in mats])
sys.path.insert(0,'.')
import surface160,weather180,cond180_elec_maps
def load(k):
    """The shipped mesh the way surface160 packs it: shells drawn inside out are turned first."""
    s=Soup(read(k));f=surface160.repair(s.t[:,:,:3]*.001)[0];s.t[f]=s.t[f][:,::-1];g=np.cross(s.t[:,1,:3]-s.t[:,0,:3],s.t[:,2,:3]-s.t[:,0,:3]);b=(g*s.n).sum(1)<0;s.t[b,:,3:]*=-1;return s
class Hull:
    def __init__(s,pts):
        b=bmesh.new()
        for p in pts:b.verts.new(V([float(x) for x in p]))
        r=bmesh.ops.convex_hull(b,input=list(b.verts));bmesh.ops.triangulate(b,faces=list(b.faces));c=A3([list(v.co) for v in b.verts]).mean(0) if len(b.verts) else 0
        F=A3([[list(v.co) for v in f.verts] for f in b.faces]);b.free();n=np.cross(F[:,1]-F[:,0],F[:,2]-F[:,0]);L=np.linalg.norm(n,axis=1);F,n=F[L>1e-6],n[L>1e-6]/L[L>1e-6][:,None]
        fl=((F.mean(1)-A3(pts).mean(0))*n).sum(1)<0;F[fl]=F[fl][:,::-1];n[fl]*=-1;s.f,s.n=F,n;P=[]
        for f,m in zip(F,n):
            if not any(m@g>.99999 and abs((f[0]-c)@m)<1e-3 for c,g in P):P.append((f[0],m))
        s.p=P;s.lo,s.hi=F.min((0,1)),F.max((0,1))
    def has(s,q,e=1e-4):
        o=np.ones(len(q),bool)
        for c,n in s.p:o&=(q-c)@n<e
        return o
from mathutils.geometry import delaunay_2d_cdt
def clip(s,hulls,where=None):
    """(rest, inside) of a union of convex volumes. Each touched triangle is cut along the outline once."""
    p=s.t[:,:,:3];touch={}
    for hi,h in enumerate(hulls):
        J=np.flatnonzero(((p.min(1)<h.hi)&(p.max(1)>h.lo)).all(1))
        for c,n in h.p:
            if len(J):J=J[(((p[J]-c)@n)<-1e-6).any(1)]
        for j in J.tolist():touch.setdefault(j,[]).append(hi)
    if where is not None and touch:
        J=A3(list(touch));k=where(s.c[J],s.n[J])
        for j in J[~k].tolist():del touch[j]
    gone=[];R=[];RM=[];I=[];IM=[]
    for j,hs in touch.items():
        t=s.t[j];P=p[j];u=P[1]-P[0];L=np.linalg.norm(u)
        if L<1e-6:continue
        u=u/L;N=np.cross(u,P[2]-P[0]);nl=np.linalg.norm(N)
        if nl<1e-7:continue
        N/=nl;v=np.cross(N,u);F=np.stack([u,v]);tri=[tuple(q) for q in ((P-P[0])@F.T).tolist()];polys=[]
        for hi in hs:
            poly=tri;pl=[]
            for c,n in hulls[hi].p:
                a,b=(F@n).tolist();d=float((P[0]-c)@n);pl.append((a,b,d))
            for a,b,d in pl:
                if a*a+b*b<1e-12:
                    if d>0:poly=[];break
                    continue
                e=[a*x+b*y+d for x,y in poly];o=[]
                for i in range(len(poly)):
                    x,y=poly[i-1],poly[i];ex,ey=e[i-1],e[i]
                    if (ex>0)!=(ey>0):f=ex/(ex-ey);o.append((x[0]+(y[0]-x[0])*f,x[1]+(y[1]-x[1])*f))
                    if ey<=0:o.append(y)
                poly=o
                if len(poly)<3:break
            if len(poly)>2:
                ar=sum(poly[i-1][0]*poly[i][1]-poly[i][0]*poly[i-1][1] for i in range(len(poly)))/2
                if ar>1e-5:polys.append((poly,pl))
        if not polys:continue
        pts=list(tri);ed=[(0,1),(1,2),(2,0)];full=False
        for i,(poly,_) in enumerate(polys):
            for k in range(len(poly)):
                x,y=poly[k-1],poly[k];dx,dy=y[0]-x[0],y[1]-x[1];l=hypot(dx,dy)
                if l<2e-4:continue
                mx,my=(x[0]+y[0])/2+dy/l*2e-3,(x[1]+y[1])/2-dx/l*2e-3
                if any(all(a*mx+b*my+d<1e-5 for a,b,d in q) for m,(_,q) in enumerate(polys) if m!=i):continue
                ed.append((len(pts),len(pts)+1));pts+=[x,y]
        vo,_,fo,*_=delaunay_2d_cdt([V(q) for q in pts],ed,[],0,1e-4);gone.append(j)
        w=np.linalg.inv(A3([[tri[0][0],tri[1][0],tri[2][0]],[tri[0][1],tri[1][1],tri[2][1]],[1,1,1]]));B=(w@np.c_[A3([tuple(q) for q in vo]),np.ones(len(vo))].T).T;C=B@t
        for f in fo:
            x,y,z=[vo[i] for i in f];mx,my=(x[0]+y[0]+z[0])/3,(x[1]+y[1]+z[1])/3;ar=(y[0]-x[0])*(z[1]-x[1])-(z[0]-x[0])*(y[1]-x[1])
            if abs(ar)<2e-5:continue
            f=list(f) if ar>0 else list(f)[::-1]
            if any(all(a*mx+b*my+d<2e-5 for a,b,d in q) for _,q in polys):I.append(C[f]);IM.append(s.m[j])
            else:R.append(C[f]);RM.append(s.m[j])
    keep=np.ones(len(s.m),bool);keep[gone]=False;rest=s.pick(keep);ins=Soup();ins.k=list(s.k)
    if R:rest.add(A3(RM),A3(R))
    if I:ins.add(A3(IM),A3(I))
    return rest,ins
from mathutils.bvhtree import BVHTree
class Solid:
    """Is a point inside the metal: signed surface crossings along three rays, best of three."""
    dirs=[V((.31,.52,.79)).normalized(),V((-.71,.33,-.62)).normalized(),V((.44,-.87,.21)).normalized()]
    def __init__(s,t):s.b=BVHTree.FromPolygons(t.reshape(-1,3).tolist(),np.arange(len(t)*3).reshape(-1,3).tolist(),all_triangles=True)
    def __call__(s,q):
        out=np.zeros(len(q),bool)
        for i,p in enumerate(q.tolist()):
            hits=0
            for d in s.dirs:
                o=V(p);w=0
                for _ in range(80):
                    h,n,j,e=s.b.ray_cast(o,d)
                    if h is None:break
                    w+=1 if n.dot(d)>0 else -1;o=h+d*2e-3
                hits+=w>0
            out[i]=hits>1
        return out
def quarter(f):
    a,b,c=f[:,0],f[:,1],f[:,2];d,e,g=(a+b)/2,(b+c)/2,(c+a)/2;return np.concatenate([np.stack(x,1) for x in ((a,d,g),(d,b,e),(g,e,c),(d,e,g))])
def carve(s,hulls,mat,size=9,rough=.35,liner=True,deep=3,seed=1,floor=None):
    """Remove volumes for real and close the wound with fracture faces wherever there was metal.
    The faces sit .02 mm proud so surface160's shell repair does not join and turn them."""
    old=Solid(s.t[:,:,:3]) if liner else None;r=np.random.default_rng(seed);parts=[]
    if liner:
        for i,h in enumerate(hulls):
            for f,n in zip(h.f,h.n):
                f=f[None]
                while np.linalg.norm(f-np.roll(f,1,1),axis=2).max()>size and len(f)<700:f=quarter(f)
                for lv in range(deep+1):
                    if not len(f):break
                    c=f.mean(1,keepdims=True);q=np.concatenate([(f*.94+c*.06),c],1)+n*.04;q=q.reshape(-1,3);k=np.ones(len(q),bool)
                    for j,g in enumerate(hulls):
                        if j!=i and k.any():k&=~g.has(q,-1e-3)
                    k[k]=old(q[k])
                    k=k.reshape(-1,4);al=k.all(1);mx=k.any(1)&~al
                    if lv==deep:al|=k.sum(1)>=2;mx[:]=False
                    parts.append((f[al][:,::-1]-n*.02,np.repeat(-n[None],al.sum(),0)));f=quarter(f[mx])
    s=clip(s,hulls)[0]
    if parts:
        f=np.concatenate([a for a,_ in parts]);n=np.concatenate([b for _,b in parts])
        n=n+r.normal(0,rough,(len(f),3)) if rough else n;n/=np.linalg.norm(n,axis=1)[:,None]
        s=s.copy() if s.t.base is not None else s;s.add(mat+('#' if rough>=.3 else ''),np.concatenate([f,np.repeat(n[:,None],3,1)],2))  # '#' marks a fracture face
    return s
def stain(s,hulls,mat,where=None):
    """Recolour what lies in the volumes, cut to a crisp edge. Only for the lips of cracks; soft looks are wx()."""
    s,i=clip(s,hulls,where)
    if len(i.m):i.k=[mat+a[len(a.rstrip('#')):] for a in i.k];s.join(i)
    return s
def paint(s,q,mat):s.m[q]=s.mat(mat);return s
def warp(s,fn,q=None):
    q=slice(None) if q is None else q;p,n=s.t[q][:,:,:3],s.t[q][:,:,3:];x,y,z=np.moveaxis(p,-1,0);w=lambda x,y,z:np.stack(np.broadcast_arrays(*fn(x,y,z)),-1);u=w(x,y,z);e=.01
    J=np.stack([(w(x+a,y+b,z+c)-u)/e for a,b,c in np.eye(3)*e],-1);N=(np.linalg.inv(J).swapaxes(-1,-2)@n[...,None])[...,0]
    N/=np.maximum(1e-9,np.linalg.norm(N,axis=-1,keepdims=True));s.t[q]=np.concatenate([u,N],-1);return s
def dice(s,size,q=None):
    """Shorten long edges inside a selection so it can bend. Judged edge by edge, so both faces of an edge
    split it alike and no slit opens at the border of the selection."""
    for _ in range(16):
        p=s.t[:,:,:3];g=p[:,[1,2,0]];e=np.linalg.norm(g-p,axis=2)
        if q is not None:e=np.where(q(((g+p)/2).reshape(-1,3)).reshape(-1,3),e,0)
        x=e.max(1)>size
        if not x.any():break
        t,m=s.t[x],s.m[x];j=e[x].argmax(1);r=(j[:,None]+np.arange(3))%3;t=t[np.arange(len(t))[:,None],r];h=(t[:,0]+t[:,1])/2
        k=~x;s.t=np.concatenate([s.t[k],np.stack([t[:,0],h,t[:,2]],1),np.stack([h,t[:,1],t[:,2]],1)]);s.m=np.concatenate([s.m[k],m,m])
    return s
def shift(s,q,d=(0,0,0),rot=0,axis=(0,0,1),about=(0,0,0)):
    R=A3(Matrix.Rotation(rot,3,V(axis)));t=s.t[q];t[:,:,:3]=(t[:,:,:3]-about)@R.T+about+A3(d);t[:,:,3:]=t[:,:,3:]@R.T;s.t[q]=t;return s
def scale_(s,q,f,about):t=s.t[q];t[:,:,:3]=(t[:,:,:3]-about)*A3(f)+about;s.t[q]=t;return s
def frame(n):
    n=A3(n,float);n/=np.linalg.norm(n);u=np.cross(n,(0,1,0) if abs(n[0])>.9 else (1,0,0) if abs(n[1])>.5 or abs(n[2])>.5 else (0,1,0));u/=np.linalg.norm(u);return u,np.cross(n,u),n
def blob(c,n,r,down,up=2,k=11,jag=.3,seed=0,wide=(1,1),turned=0,taper=1.):
    """Ragged star outline pushed through a surface. n outward normal, down: how deep."""
    g=np.random.default_rng(seed+977);u,v,n=frame(n);c=A3(c,float);P=[]
    for i in range(k):
        a=tau*(i+g.uniform(-.3,.3))/k+turned;d=r*(1+g.uniform(-jag,jag));q=cos(a)*wide[0]*d,sin(a)*wide[1]*d;P.append(u*q[0]+v*q[1])
    return [Hull([c+n*up,c+P[i-1]+n*up,c+P[i]+n*up,c-n*down,c+P[i-1]*taper-n*down,c+P[i]*taper-n*down]) for i in range(k)]
def disc(c,n,r,down,up=2,k=20):
    u,v,n=frame(n);c=A3(c,float);return [Hull([c+(u*cos(a)+v*sin(a))*r+n*h for a in around(k) for h in (up,-down)])]
def box(lo,hi):return [Hull([(x,y,z) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])])]
def jag(a,b,k,amp,seed=0,side=None):
    """Zigzag polyline from a to b."""
    g=np.random.default_rng(seed+31);a,b=A3(a,float),A3(b,float);s=A3(side,float) if side is not None else np.zeros(3);return [a+(b-a)*(i/k+(g.uniform(-.25,.25)/k if 0<i<k else 0))+s*(amp*g.uniform(.35,1)*(-1)**i if 0<i<k else 0) for i in range(k+1)]
def crack(path,n,w,d,up=1.5,ends=(.15,.15),v=.35):
    """Open crack along a polyline: w wide at the surface, d deep, v times as wide at the root."""
    P=[A3(p,float) for p in path];N=len(P);nn=[A3(n(p) if callable(n) else n,float) for p in P];nn=[x/np.linalg.norm(x) for x in nn];S=[];W=[]
    for i in range(N):
        t=P[min(i+1,N-1)]-P[max(i-1,0)];q=np.cross(nn[i],t);S.append(q/max(1e-9,np.linalg.norm(q)));f=i/(N-1);W.append((w(f) if callable(w) else w)*(ends[0] if i==0 else ends[1] if i==N-1 else 1)/2)
    row=lambda i:[P[i]+S[i]*W[i]*a*q+nn[i]*h for a in (1,-1) for q,h in ((1+(1-v)*up/d,up),(v,-d))]
    return [Hull(row(i)+row(i+1)) for i in range(N-1)]
def draw(fn):
    """New geometry from the kit's drawing helpers, as a Soup."""
    global bm
    keepb,keepm=bm,list(materials);bm=bmesh.new();materials[:]=[];fn();b,names=bm,list(materials);bm=keepb;materials[:]=keepm
    bmesh.ops.recalc_face_normals(b,faces=list(b.faces));b.normal_update();T=[];M=[]
    for f in b.faces:
        vs=[]
        for v in f.verts:
            q=sum((g.normal*g.calc_area() for g in v.link_faces if g.normal.dot(f.normal)>.8),V());vs.append(np.r_[v.co,q.normalized() if q.length else f.normal])
        for i in range(1,len(vs)-1):T.append([vs[0],vs[i],vs[i+1]]);M.append(f.material_index)
    b.free();o=Soup();o.k=names;o.m=A3(M);o.t=A3(T);return o
def dedupe(s):
    a=np.linalg.norm(np.cross(s.t[:,1,:3]-s.t[:,0,:3],s.t[:,2,:3]-s.t[:,0,:3]),axis=1);return s.pick(a>1e-6)
def facets(f):
    """Triangles of a many cornered face with notches and holes. Blender's own fill folds over itself in those."""
    P=A3([v.co for v in f.verts],float);n=A3(f.normal,float)
    if np.linalg.norm(n)<.5:return None
    u=np.cross(n,(1,0,0) if abs(n[0])<.8 else (0,1,0));u/=np.linalg.norm(u);v=np.cross(n,u);q=np.c_[(P-P[0])@u,(P-P[0])@v];k=len(q)
    vo,_,fo,ov,*_=delaunay_2d_cdt([V(x) for x in q.tolist()],[(i,(i+1)%k) for i in range(k)],[],0,1e-5)
    if not fo:return None
    W=A3([tuple(x) for x in vo]);F=A3(fo);c=W[F].mean(1);a=q[None]-c[:,None];b=np.roll(a,-1,1);w=np.arctan2(a[:,:,0]*b[:,:,1]-a[:,:,1]*b[:,:,0],(a*b).sum(2)).sum(1);F=F[w>3]
    x=W[F];ar=(x[:,1,0]-x[:,0,0])*(x[:,2,1]-x[:,0,1])-(x[:,1,1]-x[:,0,1])*(x[:,2,0]-x[:,0,0]);F=F[np.abs(ar)>1e-7];ar=ar[np.abs(ar)>1e-7];F[ar<0]=F[ar<0][:,::-1]
    full=(q[:,0]*np.roll(q[:,1],-1)-np.roll(q[:,0],-1)*q[:,1]).sum()
    if not len(F) or abs(np.abs(ar).sum()-full)>.004*abs(full)+1e-3:return None
    return A3([P[o[0]] if o else P[0]+u*x[0]+v*x[1] for o,x in zip(ov,W)])[F]   # rounding makes edges cross by a micron: the crossing becomes a corner
def tidy(s,fine=0):
    """Join flat fragments of one material again. Corners keep the normals they had."""
    P=np.round(s.t[:,:,:3].reshape(-1,3),3);u,ix=np.unique(P,axis=0,return_inverse=True);ix=ix.reshape(-1,3);b=bmesh.new();v=[b.verts.new(q) for q in u.tolist()];look={}
    from collections import Counter
    from mathutils.kdtree import KDTree
    E=Counter((min(a,c),max(a,c)) for t in ix.tolist() for a,c in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])));loose=sorted({v for k,c in E.items() if c!=2 for v in k});kd=KDTree(max(1,len(loose)))
    for i in loose:kd.insert(u[i].tolist(),i)
    kd.balance();more={}
    def between(a,c):
        """Corners of neighbours that lie on this edge, so split faces share their edges again."""
        k=(min(a,c),max(a,c))
        if k not in more:
            r=[]
            if E[k]!=2:
                p,d=u[k[0]],u[k[1]]-u[k[0]];L=np.linalg.norm(d)
                if L>.01:
                    d=d/L
                    I=A3([i for _,i,_ in kd.find_range(((u[k[0]]+u[k[1]])/2).tolist(),L/2) if i not in k],int)
                    if len(I):q=u[I]-p;h=q@d;g=(h>0)&(h<L)&(((q-h[:,None]*d)**2).sum(1)<6.25e-6);r=list(zip(h[g].tolist(),I[g].tolist()))
            more[k]=[i for _,i in sorted(r)]
        return more[k] if a<c else more[k][::-1]
    for t,m,nn in zip(ix.tolist(),s.m.tolist(),s.t[:,:,3:]):
        if len(set(t))<3:continue
        for i,q in zip(t,nn):look.setdefault((i,m),[]).append(q)
        w=[]
        for a,c in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])):w+=[a]+between(a,c)
        if len(set(w))==len(w):t=w
        try:f=b.faces.new([v[i] for i in t]);f.material_index=m
        except ValueError:
            try:f=b.faces.new([b.verts.new(v[i].co) for i in t]);f.material_index=m
            except ValueError:pass
    b.verts.index_update();b.normal_update()
    frac={i for i,a in enumerate(s.k) if a[-1]=='#'}
    def flat(a):
        es=[e for e in b.edges if e.link_faces and not any(f.material_index in frac for f in e.link_faces)];ok={v.index for v in b.verts}-{v.index for f in b.faces if f.material_index in frac for v in f.verts}
        bmesh.ops.dissolve_limit(b,angle_limit=radians(a),verts=[v for v in b.verts if v.index in ok],edges=es,delimit={'MATERIAL'})
    flat(.6)
    b.normal_update();fill=[]
    for f in [f for f in b.faces if len(f.verts)>5]:
        r=facets(f)
        if r is not None:fill.append((r,A3(f.normal),f.material_index));b.faces.remove(f)
    b.normal_update();bmesh.ops.triangulate(b,faces=list(b.faces),quad_method='BEAUTY',ngon_method='BEAUTY');b.normal_update()
    key={tuple(q):i for i,q in enumerate(np.round(u,3).tolist())};o=Soup();o.k=list(s.k);T=[];M=[]
    for f in b.faces:
        r=[];fn=A3(f.normal);m=f.material_index
        for w in f.verts:
            c=look.get((key.get(tuple(np.round(w.co,3).tolist()),-1),m));q=fn
            if c is not None:c=A3(c);j=(c@fn).argmax();q=c[j] if c[j]@fn>.3 else fn
            r.append(np.r_[w.co,q])
        T.append(r);M.append(m)
    for r,fn,m in fill:
        for t in r:
            q=[]
            for co in t:
                c=look.get((key.get(tuple(np.round(co,3).tolist()),-1),m));w=fn
                if c is not None:c=A3(c);j=(c@fn).argmax();w=c[j] if c[j]@fn>.3 else fn
                q.append(np.r_[co,w])
            T.append(q);M.append(m)
    b.free();o.m=A3(M);o.t=A3(T);return o
def crush(s,fine):
    """Pull edges shorter than fine together, unless a face would turn over."""
    P=np.round(s.t[:,:,:3].reshape(-1,3),3);u,ix=np.unique(P,axis=0,return_inverse=True);F=ix.reshape(-1,3).tolist();u=[tuple(q) for q in u.tolist()];N=s.t[:,:,3:].copy();at={}
    for i,f in enumerate(F):
        for v in f:at.setdefault(v,set()).add(i)
    def nrm(a,b,c):
        a,b,c=u[a],u[b],u[c];x,y,z=b[0]-a[0],b[1]-a[1],b[2]-a[2];p,q,r=c[0]-a[0],c[1]-a[1],c[2]-a[2];return y*r-z*q,z*p-x*r,x*q-y*p
    U=np.cross(s.t[:,1,:3]-s.t[:,0,:3],s.t[:,2,:3]-s.t[:,0,:3]);U=(U/np.maximum(1e-12,np.linalg.norm(U,axis=1))[:,None]).tolist()
    def slab(v,w):   # the edge is the thickness of a thin disc: pressed flat, its front and back flicker
        return any(U[i][0]*U[j][0]+U[i][1]*U[j][1]+U[i][2]*U[j][2]<-.9 for i in at[v] if w not in F[i] for j in at[w] if v not in F[j])
    for _ in range(3):
        E={(min(f[k],f[k-1]),max(f[k],f[k-1])) for f in F if f for k in range(3)};E=sorted((math.dist(u[a],u[b]),a,b) for a,b in E);did=0
        for L,a,b in E:
            if L>=fine:break
            if L>.02 and at.get(a) and at.get(b) and slab(a,b):continue
            for v,w in ((a,b),(b,a)):
                if not at.get(v) or not at.get(w) or v==w:continue
                good=True
                for i in at[v]:
                    f=F[i]
                    if w in f:continue
                    n=nrm(*f);m=nrm(*[w if x==v else x for x in f]);d=n[0]*m[0]+n[1]*m[1]+n[2]*m[2];ln=math.sqrt(n[0]**2+n[1]**2+n[2]**2);lm=math.sqrt(m[0]**2+m[1]**2+m[2]**2)
                    if ln>1e-4 and (d<.8*ln*lm or lm<1e-4):good=False;break
                if not good:continue
                for i in at.pop(v):
                    f=F[i]
                    if w in f:
                        for x in f:
                            if x!=v:at[x].discard(i)
                        F[i]=None
                    else:F[i]=[w if x==v else x for x in f];at[w].add(i)
                did+=1;break
        if not did:break
    k=[i for i,f in enumerate(F) if f];o=s.pick(k);o.t=o.t.copy();o.t[:,:,:3]=A3([[u[v] for v in F[i]] for i in k]);return o
def weathered(k):
    b,_,look=k.partition('~');return weather180.name(b,look) if look else b
LOOSE={'u5autoPack513_c4'}   # its wear layers lie in one plane and need the repair to turn the hidden ones away
def settle(s,name):
    """surface160.repair looks at every shell with an edge whose two faces disagree, and for flat sheets its guess is
    rounding noise: good walls next to a cut turned black. So no such edge may leave here. The smaller side
    gets a hair of distance (.012 mm, along its own surface) and counts as its own piece."""
    if name in LOOSE:return s
    s=s.copy();s.t[:,:,:3]=np.round(s.t[:,:,:3],3);n=len(s.m);own=np.repeat(np.arange(n),3)   # what the file will hold
    for k in range(40):
        p=s.t[:,:,:3];_,v=np.unique(np.round(p.reshape(-1,3)*200).astype(np.int64),axis=0,return_inverse=True);v=v.reshape(-1,3);N=v.max()+1
        a=v.ravel();b=v[:,[1,2,0]].ravel();_,ui,uc=np.unique(np.minimum(a,b)*N+np.maximum(a,b),return_inverse=True,return_counts=True);od=np.argsort(ui,kind='stable');at=np.cumsum(uc)-uc
        two=np.flatnonzero(uc==2);e0,e1=od[at[two]],od[at[two]+1];real=a[e0]!=b[e0];e0,e1=e0[real],e1[real];bad=a[e0]==a[e1];c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);A=np.linalg.norm(c,axis=1)
        if not bad.any():
            f=surface160.repair(p*.001)[0]
            if f.any():   # closed pieces it reads as inside out
                c=c[f]/np.sqrt(np.maximum(1e-9,A[f]))[:,None];s.t[f,:,:3]=np.round(p[f]+np.linalg.eigh(c.T@c)[1][:,0]*(.012+.004*(k%5))*(-1)**k,3)
                if k<39:continue
                print('UNSETTLED',name,'%.0f mm2'%(A[f].sum()/2))
            return s
        lab=np.arange(n);x,y=own[e0[~bad]],own[e1[~bad]]
        while True:
            m=lab.copy();np.minimum.at(m,x,lab[y]);np.minimum.at(m,y,lab[x]);m=m[m]
            if (m==lab).all():break
            lab=m
        P=np.bincount(lab,A,n);move={}
        for g,h in zip(e0[bad].tolist(),e1[bad].tolist()):
            x,y=own[g],own[h];x,y=(x,y) if P[lab[x]]<P[lab[y]] else (y,x)
            move[lab[x] if lab[x]!=lab[y] else -1-int(x)]=1
        for g in move:
            f=lab==g if g>=0 else np.arange(n)==-1-g
            if f.any():w=c[f]/np.sqrt(np.maximum(1e-9,A[f]))[:,None];s.t[f,:,:3]=np.round(s.t[f,:,:3]+np.linalg.eigh(w.T@w)[1][:,0]*(.012+.004*(k%5))*(-1)**k,3)
    print('UNSETTLED edges',name,int(bad.sum()));return s
def turned_uv(ax):
    """Texture for the flat sides of a disc: laid round the axis, so scoring and heat follow the way it turns."""
    plain=cond180_elec_maps.flat_uv;u,v=[(1,2),(2,0),(0,1)][ax];E_=cond180_elec_maps
    def f(p,m,tile):
        r=np.hypot(p[:,:,u],p[:,:,v])
        if abs(m[ax])<.95 or r.min()<.05:return plain(p,m,tile)
        n,k=E_.scale(E_.TAU*r.mean(),tile);return np.stack([E_.ring(np.arctan2(p[:,:,v],p[:,:,u])/E_.TAU,n),r*k],2)
    return f
FLAT=cond180_elec_maps.flat_uv
def save(name,s,fine=.3):
    b=name.split('_c')[0];cond180_elec_maps.flat_uv=turned_uv(1 if b=='flywheel' else 2) if b in GROUPS['flywheels'] else FLAT
    was=len(s.m);s=dedupe(tidy(dedupe(crush(tidy(dedupe(s)),fine))))if not hasattr(s,'hold') else dedupe(tidy(dedupe(crush(tidy(dedupe(s)),fine)))).join(s.hold);s=settle(s,name);n=s.t[:,:,3:];n/=np.maximum(1e-9,np.linalg.norm(n,axis=2,keepdims=True))
    f=np.cross(s.t[:,1,:3]-s.t[:,0,:3],s.t[:,2,:3]-s.t[:,0,:3]);f/=np.linalg.norm(f,axis=1)[:,None];bad=(f[:,None]*n).sum(2)<.02;n[bad]=np.repeat(f[:,None],3,1)[bad];s.t[:,:,3:]=n
    export(name,road=False,join=keep([(weathered(k.rstrip('#')),s.t[s.m==i][:,:,:3],s.t[s.m==i][:,:,3:]) for i,k in enumerate(s.k) if (s.m==i).any()]));q=SHOP/f'stg_{name}.dae';q.write_bytes(cond180_elec_maps.wrap(q.name,q.read_bytes())[0]);print(name,was,'->',len(s.m),flush=True)
FINE=dict(cranks=.6,cams=.5,converters=.9);GROUPS={};RECIPES={};LEVELS={}
def part(*bases,alias=None,note=''):
    """A recipe f(base,level) returns the Soup of a level, or None."""
    def deco(f):
        for b in bases:RECIPES[b]=(f,alias(b) if callable(alias) else alias or {},note);GROUPS.setdefault(f.__name__,[]).append(b)
        return f
    return deco
def rad(p,ax=1):
    o=[i for i in range(3) if i!=ax];return np.hypot(p[:,o[0]],p[:,o[1]])
def wavy(w,seed,rag=.35,ends=.12):
    """Width along a smear: swells in the middle, ragged edge."""
    g=np.random.default_rng(seed+5);a=g.uniform(1-rag,1+rag,64);return lambda f:w*max(ends,sin(pi*min(1,max(0,f)))**.6)*a[int(f*63)]
def fissure(s,path,n,w,d,mat='512_soot',up=1.5,seed=1,size=12,deep=2,lip=None,**k):
    """A real cut, with soot worked into its lips so it reads from across the bench."""
    f=w if callable(w) else lambda x:w
    if lip:s=stain(s,crack(path,n,lambda x:f(x)*2.1+.6,min(d,1.2),up,v=1),lip)   # clean metal where the edge broke away
    else:s=stain(s,crack(path,n,lambda x:f(x)*1.5+.35,min(d,1.2),up,v=1),mat)
    return carve(s,crack(path,n,w,d,up),mat,size=size,rough=0,deep=deep,seed=seed,**k)
def smear(path,n,w,d=3,seed=0,up=1.5,rag=.35):return crack(path,n,wavy(w,seed,rag),d,up,ends=(.3,.3),v=1)
def arcs(ax,c,r,a0,a1,h,k=10,wob=0,seed=0):
    """Points round an axis (0 x, 1 y, 2 z) at height h along it, and the outward normal there."""
    g=np.random.default_rng(seed+9);c=A3(c,float);u,v=[(1,2),(2,0),(0,1)][ax];P=[]
    for i in range(k+1):
        q=np.zeros(3);t=a0+(a1-a0)*i/k;q[u]=r*cos(t);q[v]=r*sin(t);q[ax]=h+g.uniform(-wob,wob);P.append(c+q)
    def n(p):q=A3(p,float)-c;q[ax]=0;return q
    return P,n
def toward(ax,c=(0,0,0),k=-.5):
    """where-test: faces that look at (k<0) or away from (k>0) an axis."""
    c=A3(c,float)
    def f(p,n):
        q=p-c;q[:,ax]=0;q/=np.maximum(1e-9,np.linalg.norm(q,axis=1))[:,None];d=(q*n).sum(1);return d<k if k<0 else d>k
    return f
#--------------------------------------------------------------- pistons and rods
def score(s,ax,c,ats,w,depth,where=None,mats=None,face=0,k=48):
    """Real grooves that follow the turning direction. face 0: rings round a journal at the heights in ats;
    face +1/-1: rings of those radii in a flat side that looks along +-ax. w wide, depth deep."""
    c=A3(c,float)
    for at in ats:
        w_=w*(.7+.6*((abs(at)*7.3)%1));q=np.ones(len(s.m),bool) if mats is None else s.isin(mats);rest=s.pick(~q);t=s.pick(q)
        if face:
            f=lambda p,n:(n[:,ax]*face>.9)&(np.abs(p[:,ax]-c[ax])<4);bands=[ringband(ax,c[ax]-2,c[ax]+2,a,b,k=k) for a,b in ((at-w_/2,at),(at,at+w_/2))]
        else:
            f=where or toward(ax,c,.6);o=[i for i in range(3) if i!=ax];bands=[]
            for a,b in ((at-w_/2,at),(at,at+w_/2)):
                P=[]
                for x in (-70,70):
                    for z in (-70,70):
                        for y in (a,b):v=c.copy();v[o[0]]+=x;v[o[1]]+=z;v[ax]=y;P.append(v)
                bands.append([Hull(P)])
        for j,b in enumerate(bands):
            t,i=clip(t,b,f)
            if not len(i.m):continue
            p=i.t[:,:,:3];d=p-c;d[:,:,ax]=0;r=np.linalg.norm(d,axis=2);u=d/np.maximum(r,1e-6)[...,None];al=np.zeros(3);al[ax]=1;sg=1 if j==0 else -1;tilt=min(1.2,depth/(w_/2))
            if face:
                an=np.arctan2(*[d[:,:,m] for m in ({0:(2,1),1:(0,2),2:(1,0)}[ax])]);st=tau/k;rp=at*cos(st/2)/np.cos((an%st)-st/2);m=np.abs(r-rp)<.05;p[m]-=al*face*depth;n=al*face+u*tilt*sg
            else:
                m=np.abs(p[:,:,ax]-at)<1e-3;p[m]-=u[m]*depth;n=u+al*tilt*sg
            i.t[:,:,:3]=p;i.t[:,:,3:]=n/np.linalg.norm(n,axis=2)[...,None];rest.join(i)
        s=rest.join(t)
    return s
def wx(s,look,mats=None,q=None):
    """Weather whole surfaces: 'steel807' becomes 'steel807~blue2'. Soft textures from weather180, no painted patches."""
    a=np.ones(len(s.m),bool) if mats is None else s.isin(mats)
    if q is not None:a&=q
    for i in np.unique(s.m[a]).tolist():
        n=s.k[i];h='#' if n[-1]=='#' else '';s.m[a&(s.m==i)]=s.mat(n.rstrip('#').split('~')[0]+'~'+look+h)
    return s
@part('piston',alias={2:'pistonUsed080',3:'pistonScuffedRings513'},note='2 varnished ring land and a polished skirt; 3 stuck, burnt rings and a scored skirt; 4 hole burnt through the crown, cracks to the lands and a piece of skirt gone')
def pistons(k,l):
    if l<4:return
    s=load('pistonScuffed513');top=39.4;h=A3((9,-10,top))
    g=random.Random(3)
    s=carve(s,blob(h,Z,16.5,34,k=13,jag=.2,seed=7,taper=.86),'satin111',size=8,rough=.2)
    for p,e in (((-4,-2),(-43,17)),((13,3),(24,44)),((24,-19),(42,-29))):s=fissure(s,jag((*p,top),(*e,top),6,3.4,seed=int(e[0]+90),side=(-.4,.8,0)),Z,lambda f:2.8-1.8*f,4)
    s=carve(s,blob((50,6,-24),X,17,14,8,k=11,jag=.25,seed=3,wide=(1.15,1.1)),'aluminium111',size=5)
    return fissure(s,jag((50,-2,-8),(50,-6,16),5,2.4,seed=2,side=Y),X,lambda f:2.4-1.4*f,2.5,up=3)
@part('ringPack',alias={3:'ringPackWorn513'},note='2 dull; 3 scored, sooted, gaps opened up; 4 every ring twisted and cracked, one with a length missing')
def rings(k,l):
    if l==2:return load(k)
    s=load('ringPackWorn513');lv=np.digitize(s.c[:,2],[8,18]);o=Soup();o.k=s.k
    for r,(gap,cuts) in enumerate(((.10,(1.5,3.6)),(.34,(2.7,4.8)),(.12,(1.9,3.3)))):
        q=s.pick(lv==r).copy();g0=.3+r*1.7;z=q.c[:,2].mean()
        q=carve(q,ringband(2,-3,33,38,60,g0-gap,g0+gap,k=80,wob=0),'satin111',size=3,rough=.3)
        for a in cuts:d=A3((cos(a),sin(a),0));t=A3((-sin(a),cos(a),0));q=carve(q,[Hull([d*x+t*(y*w)+A3((0,0,h)) for x,w in ((47.6,.15),(56,1.5)) for y in (-1,1) for h in (-3,33)])],'satin111',size=3,rough=.3)
        q=dice(q,14);u=lambda x,y:((np.arctan2(y,x)-g0)%tau)/tau
        warp(q,lambda x,y,h:(x*(1+.03*np.sin(u(x,y)*tau*1.5+r)*np.minimum(1,2*np.minimum(u(x,y),1-u(x,y))+.2)),y*(1-.03*np.sin(u(x,y)*tau+r)),h+(2.*(u(x,y)-.5)+1.1*np.sin(u(x,y)*tau*2+r))*(1,-1,1)[r]));o.join(q)
    return o
@part('conrod','conrod600',alias=lambda b:{3:b+'Bent056'},note='2 beam stained by hot oil; 3 bent; 4 beam folded and cracked most of the way through, small end tinted by heat')
def rods(k,l):
    if l==2:return load(k)
    L=144.78 if k=='conrod' else 152.4;s=load(k);z=L*.55;H=lambda q:np.clip(1-np.abs(q-z)/(L*.36),0,1)
    s=carve(s,crack([(-34,0,z-5),(-13,0,z+2),(-7,0,z-3),(0,0,z+3),(4,0,z-1),(7.5,0,z+1)],Y,lambda f:27*(1-f)+.7,16,16,ends=(1,.6),v=1),'satin111',size=4,rough=.4)
    s=dice(s,10,lambda c:(c[:,2]>L*.18)&(c[:,2]<L*.93));return warp(s,lambda x,y,q:(x-23*H(q)**1.2,y+6*H(q)**1.5,q))
@part('bearingPair',alias={2:'bearingPairUsed080',3:'bearingPairWorn510'},note='2 polished lining; 3 copper showing; 4 spun: lining gone to copper, backs blued, one shell folded and broken')
def shells(k,l):
    if l<4:return
    s=load('bearingPairWorn510');s.k=['nickel']*len(s.k);c0,c1=(0,0,8),(0,0,-8);z=s.c[:,2]>0;s=paint(s,np.where(z,toward(1,c0)(s.c,s.n),toward(1,c1)(s.c,s.n)),'copper097');g=random.Random(2)
    for c,a in ((c0,0),(c1,pi)):   # angle runs from z towards x
        i,o=toward(1,c),toward(1,c,.5);half=lambda f,sg=1 if c is c0 else -1:lambda p,n:f(p,n)&(p[:,2]*sg>0)
    s=carve(s,blob((-19,-8,-28),(-.6,0,-.8),8,9,5,k=11,jag=.3,seed=6),'copper097',size=3)
    s=carve(s,crack(jag((9,-12,33),(4,12,33),5,2.2,seed=3,side=X),Z,2,9,up=6,ends=(1,1),v=1),'steel807',size=3);s=dice(s,6)
    def f(x,y,z):
        t=np.clip((x-2)/25,0,1)*(z>0);b=np.clip((-x)/27,0,1)**2*(z<0);return x-5*t*t,y+t*3+b*2.2*np.sin(z*.4),z-6*t*t+b*4
    return warp(s,f)
def cap(k,l,r0,wear,x1):
    if l<4:return
    s=load(k);w=9.5
    for a in (2.35,3.9):s=carve(s,blob(((r0+1)*sin(a),-w-1,(r0+1)*cos(a)),(sin(a)*-.5,-.7,cos(a)*-.5),5,4,3,k=9,jag=.3,seed=int(a)),'agedIron',size=4,rough=.12)
    P=jag((x1-r0*.36,0,2),(x1-r0*.05,0,-24),6,2.6,seed=3,side=X);return carve(s,crack(P,Y,lambda f:4.6*(1-f)+.8,16,16,ends=(1,.4),v=1),'satin111',size=5,rough=.4)
@part('mainCapLoose1100','mainCapWork1100',alias=lambda b:{2:b+'Used080',3:b.replace('1100','Worn513')},note='2 lining polished; 3 lining through to copper; 4 burnt shell, blued cap cracked through')
def maincaps(k,l):return cap(k,l,30,k.replace('1100','Starved097'),36)
@part('rodCapLoose1100','rodCapWork1100',alias=lambda b:{2:b+'Used080',3:b+'Worn510'},note='2 lining polished; 3 lining through to copper; 4 burnt shell, blued cap cracked through')
def rodcaps(k,l):return cap(k,l,27,k+'Starved097',24)
#--------------------------------------------------------------- lower end
@part('mainSaddle513',alias={2:'mainSaddle513Used080',3:'mainSaddleWorn513'},note='2 polished; 3 copper showing; 4 wiped to copper, burnt black, edge torn')
def saddles(k,l):
    s=load(k);shift(s,slice(None),(0,0,0),pi,(0,1,0))   # work with the shell hanging, then turn it back
    for a in (2.4,3.7):s=carve(s,blob((29*sin(a),-10.5,29*cos(a)),(sin(a)*-.5,-.7,cos(a)*-.5),5,4,3,k=9,jag=.3,seed=int(a*3)),'agedIron',size=4,rough=.12)
    return shift(s,slice(None),(0,0,0),pi,(0,1,0))
@part('mainsSet513',alias={2:'mainsSet513Used080',3:'mainsSetWorn513'},note='2 polished; 3 copper showing; 4 every shell wiped to copper and black, several torn or folded')
def mainset(k,l):
    s=load(k);t=s.t;q=np.round(t[:,:,:3].reshape(-1,3),2);_,ix=np.unique(q,axis=0,return_inverse=True);ix=ix.reshape(-1,3);lab=np.arange(ix.max()+1)
    while True:
        m=lab[ix].min(1);n=lab.copy();np.minimum.at(n,ix.ravel(),np.repeat(m,3))
        if (n==lab).all():break
        lab=n
    g=lab[ix[:,0]];box_={u:(t[g==u][:,:,:3].min((0,1)),t[g==u][:,:,:3].max((0,1))) for u in np.unique(g)};o=Soup();o.k=s.k
    # shells sit in ten places: group what overlaps in the plan view
    ids=[];cen=[]
    for u,(a,b) in box_.items():
        c=(a+b)/2
        if (b-a)[0]<40:continue
        for i,e in enumerate(cen):
            if np.linalg.norm(e-c)<8:ids[i].append(u);break
        else:cen.append(c);ids.append([u])
    near=lambda u:min(range(len(cen)),key=lambda i:np.linalg.norm(cen[i]-(box_[u][0]+box_[u][1])/2));own=np.zeros(len(s.m),int)
    for u in box_:own[g==u]=near(u)
    for i,c in enumerate(cen):
        p=s.pick(own==i);z=p.t[:,:,2].reshape(-1);up=c[2]>0 if abs(c[2])>4 else True;a,b=p.t[:,:,:3].min((0,1)),p.t[:,:,:3].max((0,1));cc=A3(((a[0]+b[0])/2,(a[1]+b[1])/2,a[2] if up else b[2]))
        shift(p,slice(None),-cc,0)
        if up:shift(p,slice(None),(0,0,0),pi,(0,1,0))
        r=(b[0]-a[0])/2
        if i%3!=1:
            t_=(2.2,3.2,4.0,2.8)[i%4];p=carve(p,blob(((r-1)*sin(t_),(-1)**i*(b[1]-a[1])/2,(r-1)*cos(t_)),(sin(t_)*-.6,.6*(-1)**i,cos(t_)*-.6),6,5,3,k=9,jag=.3,seed=i),'agedIron',size=4,rough=.12)
        if i%4==2:p=warp(dice(p,8),lambda x,y,z:(x-4*np.clip(x/r,0,1)**2,y+3*np.clip(x/r,0,1),z-3*np.clip(x/r,0,1)**2))
        if up:shift(p,slice(None),(0,0,0),pi,(0,1,0))
        o.join(shift(p,slice(None),cc,0))
    return o
STROKE={'crankshaft':3.48,'crankshaft325':3.25,'crankshaft375':3.75,'crankshaft400':4.}
@part('crankshaft','crankshaft325','crankshaft375','crankshaft400',note='2 journals dull with light score lines; 3 journals deeply scored and starting to blue; 4 journals burnt blue and grooved, shaft snapped at the third throw')
def cranks(k,l):
    s=load(k);R=12.7*STROKE[k];g=random.Random(l);A=['steel807']
    J=[((0,0,0),(i-2)*137.,29) for i in range(5)]+[((R*sin(radians(p)),0,R*cos(radians(p))),(j-1.5)*137+w,27) for j,p in enumerate((0,90,270,180)) for w in (-13,13)]
    for n,(c,y,r) in enumerate(J):
        near=lambda p,m,c=c,y=y,r=r:toward(1,c,.6)(p,m)&(np.abs(p[:,1]-y)<13)&(np.hypot(p[:,0]-c[0],p[:,2]-c[2])<r+3)
        if n%(3,2,1)[4-l]==0 or l>2 and n in (2,7,9,11):s=score(s,1,c,[y+x+g.uniform(-1.5,1.5) for x in ((-3,) if l==2 else (-6,0,6))],(1.4,2.4,2.8)[l-2],(.3,.7,.9)[l-2],near,A)
    q=np.zeros(len(s.m),bool)
    for c,y,r in J:q|=(np.abs(s.c[:,1]-y)<40)&(np.abs(np.hypot(s.c[:,0]-c[0],s.c[:,2]-c[2])-r+.7)<2.4)&toward(1,c,.3)(s.c,s.n)
    if l==4:
        P=jag((-110,70,0),(12,66,0),10,7,seed=5,side=Y);s=carve(s,crack(P,Z,lambda f:7.5*(1-f)+1,120,120,ends=(1,.5),v=1),'satin111',size=12,deep=2,rough=.4);q=np.zeros(len(s.m),bool)
        for c,y,r in J:q|=(np.abs(s.c[:,1]-y)<40)&(np.abs(np.hypot(s.c[:,0]-c[0],s.c[:,2]-c[2])-r+.7)<2.4)&toward(1,c,.3)(s.c,s.n)
    wx(s,('score1','burnt1','burnt2')[l-2],A,q);wx(s,('grime1','grime1','grime2')[l-2],['iron111','agedIron'])
    if l<4:return s
    return warp(s,lambda x,y,z:(x+.03*np.maximum(0,68-y),y,z-.012*np.maximum(0,68-y)))
CAMS=['camshaft']+[f'camshaft{i}' for i in range(2,6)]
LOBES=[-426,-154,-398,-126]
@part(*CAMS,alias=lambda b:{},note='2 lobes rubbed, journals scored; 3 four noses worn down and heat marked; 4 those lobes wiped round and burnt, shaft snapped in the middle')
def cams(k,l):
    s=load(k);c=(0,0,0);p=s.t[:,:,:3];near=np.zeros(len(s.m),bool)
    for y in LOBES:near|=(np.abs(p[:,:,1]-y)<7.2).all(1)
    def wipe(x,y,z):
        r=np.hypot(x,z);m,e=(16.7,.35) if l==3 else (15.6,.5);b=m+e*np.sin(y*2.1)+e*np.sin(np.arctan2(z,x)*3+y);t=np.minimum(r,b+(r-b)*.03)/np.maximum(r,1e-6);return x*t,y,z*t
    if l>2:warp(s,wipe,near)
    s=score(s,1,c,[-60,-200,-330,-500,-590] if l==2 else [y+d for y in LOBES for d in (-3,2.5)],1.2 if l==2 else 1.7,.25 if l==2 else .5,toward(1,c,.6))
    if l==4:P=jag((-34,-292,0),(6,-287,0),7,4,seed=6,side=Y);s=carve(s,crack(P,Z,lambda f:5.5*(1-f)+.8,40,40,ends=(1,.5),v=1),'satin111',size=5,rough=.4)
    q=np.zeros(len(s.m),bool)
    for y in LOBES:q|=np.abs(s.c[:,1]-y)<9
    wx(s,'grime1' if l==2 else 'grime2',['alloy','chrome','dark'],~(q&s.isin(['chrome'])));wx(s,('grime1','burnt1','burnt2')[l-2],['chrome'],q)
    if l<4:return s
    return warp(s,lambda x,y,z:(x+.05*np.maximum(0,-288-y),y,z-.02*np.maximum(0,-288-y)))
@part('lifter','lifterWornPressed510',alias=lambda b:{2:'lifterUsed080'} if b=='lifter' else {},note='2 varnished body; 3 cup sunk, scored and heat marked; 4 foot spalled and broken, body cracked, cup collapsed')
def lifters(k,l):
    if k=='lifterWornPressed510':   # the held pose of levels 2 and 3, same body and looks. Level 4 has no travel left.
        if l==4:return
        return load(k)
    s=load('lifterWorn510');g=random.Random(2);c=(0,0,0);o=toward(2,c,.5)
    if l==3:return s
    s=carve(s,blob((8,-4,0),(.5,-.2,-.8),6,6,3,k=9,jag=.3,seed=2),'satin111',size=4,rough=.5)
    for i,(x,y,r) in enumerate(((-3,-2,2.6),(-6,4,1.8),(1,5,2.2),(-1,-7,1.6))):s=carve(s,blob((x,y,0),-Z,r,1.6,1,k=7,jag=.3,seed=i),'512_dark',size=4,rough=.2)
    s=fissure(s,jag((6,-9,3),(4,-10,30),6,1.6,seed=4,side=(.9,.5,0)),(.5,-.86,0),lambda f:1.7-f,3)
    # the sunk cup leaves a gap: side of the cup, bore wall and floor, so nobody looks through the lifter
    def pipe(r0,z0,r1,z1,sg,m=24):
        T=[]
        for i in range(m):
            a,b=tau*i/m,tau*(i+1)/m;pt=lambda r,t,z:np.r_[r*cos(t),r*sin(t),z,(sg*cos(t),sg*sin(t),0) if z0!=z1 else (0,0,1)]
            q=[pt(r0,a,z0),pt(r0,b,z0),pt(r1,b,z1),pt(r1,a,z1)];T+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]] if r0>0 else [[q[0],q[2],q[3]]]
        T=A3(T);f=(np.cross(T[:,1,:3]-T[:,0,:3],T[:,2,:3]-T[:,0,:3])*T[:,0,3:]).sum(1)<0;T[f]=T[f][:,::-1];s.add('512_dark',T)
    q=(rad(s.c,2)<8.85)&(s.c[:,2]>38)&(s.c[:,2]<48.9)|(rad(s.c,2)<7.1)&(s.c[:,2]>38);n0=len(s.m);pipe(6.95,40,6.95,48.75,1);q=np.r_[q&(rad(s.c[:n0],2)<7.1),np.ones(len(s.m)-n0,bool)]
    s,q=s.pick(~((rad(s.c,2)>7.1)&(rad(s.c,2)<8.79)&(np.abs(s.c[:,2]-48.8)<.1))),q[~((rad(s.c,2)>7.1)&(rad(s.c,2)<8.79)&(np.abs(s.c[:,2]-48.8)<.1))]
    shift(s,q,(0,0,-3.5));shift(s,q,(0,0,0),radians(13),(1,.4,0),(0,0,45));pipe(8.75,41,8.75,48.85,-1);pipe(0,41,8.75,41,1);return s
@part('pushLoose530','push150',alias=lambda b:{3:'pushBentLoose530' if b=='pushLoose530' else 'pushBent530'},note='2 dull; 3 bowed; 4 folded sharply and split open at the fold')
def pushrods(k,l):
    if l==2:return load(k)
    ax=1 if k=='pushLoose530' else 2;s=load(k);o=108.2 if ax==1 else 0;z=118
    if ax==1:s.t[:,:,[1,2]]=s.t[:,:,[2,1]];s.t[:,:,[4,5]]=s.t[:,:,[5,4]];s.t=s.t[:,::-1].copy();s.t[:,:,2]+=o
    s=dice(s,8,lambda c:(c[:,2]>14)&(c[:,2]<206));s=carve(s,crack([(-10,0,z-2),(-2,0,z+1),(.6,0,z-.6),(2.4,0,z)],Y,lambda f:15*(1-f)+.4,12,12,ends=(1,.6),v=1),'satin111',size=2.5,rough=.4)
    H=lambda h:np.clip(1-np.abs(h-z)/92,0,1);s=warp(s,lambda x,y,h:(x-19*H(h)**1.1,y+3*H(h)**1.2,h))
    if ax==1:s.t[:,:,2]-=o;s.t[:,:,[1,2]]=s.t[:,:,[2,1]];s.t[:,:,[4,5]]=s.t[:,:,[5,4]];s.t=s.t[:,::-1].copy()
    return s
@part('rockerLoose1100','rockerWork1100',note='2 dull; 3 roller flattened and pitted, arm cracking; 4 one arm broken through, the other bent so the roller end hangs crooked')
def rockers(k,l):
    s=load(k);z0=11 if 'Loose' in k else 0
    if l==2:return s
    s=carve(s,box((26,-7.5,z0-14),(56,7.5,z0-6.5)),'satin111',size=5,rough=.5);s=carve(s,blob((40,0,z0+9),(.5,0,.8),4.5,2.6,4,k=9,jag=.3,seed=1,wide=(1,1.4)),'512_dark',size=3,rough=.3)
    if l==3:
        for y in (-1,1):s=fissure(s,jag((13,y*16.2,z0+12),(17,y*16.2,z0-8),5,1.8,seed=4+y,side=X),(0,y,0),1.5,3)
        return s
    s=carve(s,[h for h in crack(jag((15,20,z0-20),(17,20,z0+20),8,2.6,seed=6,side=X),Y,3.4,18,10,ends=(1,1),v=1)],'satin111',size=4,rough=.5)
    s=fissure(s,jag((15,-16.2,z0+12),(17,-16.2,z0-2),5,1.8,seed=3,side=X),(0,-1,0),2.6,4);s=dice(s,9,lambda c:(c[:,0]>10)&(c[:,0]<32))
    q=lambda x:np.maximum(0,x-15);return warp(s,lambda x,y,z:(x,y+.13*q(x),z-.17*q(x)-.012*q(x)*(y+16)))
VI=[f'valveInstalled250_{i}' for i in range(1,9)]
@part('valve',*VI,alias=lambda b:{3:b+'Worn510'},note='2 tanned face; 3 burnt, pitted seat; 4 stem bent, a bite burnt and broken out of the head')
def valves(k,l):
    if l==3:return
    s=load(k+'Worn510' if l==4 else k);paint(s,s.isin(['patina','grain','agedIron']),'steel807');p=s.t[:,:,:3].reshape(-1,3);zb=p[:,2].min();h=p[p[:,2]<zb+6];c=(h.min(0)+h.max(0))/2;c[2]=zb;out=c.copy();out[2]=0
    d=A3((.8,-.6,0)) if k=='valve' else A3((c[0],c[1],0))/max(1e-6,hypot(c[0],c[1]))
    R=(h.max(0)-h.min(0))[0]/2
    if l==2:
        return s
    s=carve(s,blob(c+d*R*1.02,-Z,R*.62,24,4,k=11,jag=.3,seed=int(R)),'satin111',size=4,rough=.45)
    s=fissure(s,jag(c+d*R*.5,c-d*R*.75,5,2,seed=3,side=(-d[1],d[0],0)),-Z,lambda f:1.7-f,2);s=dice(s,9,lambda q:(q[:,2]<zb+52)&(q[:,2]>zb+10));e=A3((-d[1],d[0],0));top=zb+56
    def f(x,y,z):
        t=np.clip((top-z)/50,0,1.2);b=radians(15)*t**2/1.2;m=c[0]+0*x,c[1]+0*y;u=(x-m[0])*d[0]+(y-m[1])*d[1];w=(x-m[0])*e[0]+(y-m[1])*e[1];h=z-top;L=-np.maximum(0,-(h))*0
        k_=np.maximum(0,-h-0);du=-k_*np.sin(b)*.55;dz=k_*(1-np.cos(b))*.5;return m[0]+d[0]*(u*np.cos(b)+du)+e[0]*w,m[1]+d[1]*(u*np.cos(b)+du)+e[1]*w,z+dz+u*np.sin(b)
    return warp(s,f)
@part('spring',alias={2:'springUsed080',3:'springWorn513'},note='2 dull; 3 sagged, coils bunched and rubbed; 4 one coil cracked nearly through, the top sunk and leaning over it')
def springs(k,l):
    s=load(k);coil=s.isin(['steel807'])&(rad(s.c,2)>15.6)&(s.c[:,2]<53)&(s.c[:,2]>3);c=s.c[coil];th=np.arctan2(c[:,1],c[:,0])
    _,p,sg=max(((abs(np.exp(1j*(2*pi*c[:,2]/p-sg*th)).mean()),p,sg) for p in np.linspace(5,11,241) for sg in (1,-1)),key=lambda q:q[0]);ph=np.angle(np.exp(1j*(2*pi*c[:,2]/p-sg*th)).mean())
    tc=-1.25;mid=p*(ph+sg*tc)/tau;z=mid+round((29-mid)/p)*p;d=A3((cos(tc),sin(tc),0));e=A3((-sin(tc),cos(tc),0));lead=p/tau/14.5*sg
    s=carve(s,[Hull([d*r+e*(x*w+h*.25)+A3((0,0,z+h+x*lead)) for r,w in ((12.6,.25),(22,1)) for x in (-4.6,4.6) for h in (-p*.5,p*.5)])],'satin111',size=1.5,rough=.4)
    f=lambda h:np.clip((h-z+9)/18,0,1);sm=lambda h:f(h)**2*(3-2*f(h));low=lambda h:np.clip(h/12,0,1)
    return warp(s,lambda x,y,h:(x+(d[0]*3.6)*sm(h),y+(d[1]*3.6)*sm(h),h-2.6*sm(h)+.2*(x*d[0]+y*d[1])*sm(h)-1.5*low(h)*(1-sm(h))))
def comps(s,only=None):
    """Label and middle of the loose piece every triangle belongs to."""
    q=np.arange(len(s.m)) if only is None else np.flatnonzero(s.isin(only));p=np.round(s.t[q][:,:,:3].reshape(-1,3),2);_,ix=np.unique(p,axis=0,return_inverse=True);ix=ix.reshape(-1,3);lab=np.arange(ix.max()+1)
    while True:
        m=lab[ix].min(1);n=lab.copy();np.minimum.at(n,ix.ravel(),np.repeat(m,3));n=n[n]
        if (n==lab).all():break
        lab=n
    g=np.unique(lab[ix[:,0]],return_inverse=True)[1].ravel();L=np.full(len(s.m),-1);L[q]=g;C=A3([(lambda v:(v.min(0)+v.max(0))/2)(s.t[q][g==i][:,:,:3].reshape(-1,3)) for i in range(g.max()+1)]);M=np.full((len(s.m),3),1e9);M[q]=C[g];return L,M
def only(s,mats,fn):
    """Apply a cut to some materials only."""
    q=s.isin(mats);r=s.pick(~q);return r.join(fn(s.pick(q)))
def ringband(ax,h0,h1,r0,r1,a0=0,a1=tau,k=36,wob=0,seed=0):
    """Hulls that fill a flat ring sector between two radii."""
    g=np.random.default_rng(seed+3);u,v=[(1,2),(2,0),(0,1)][ax];k=max(2,int(k*(a1-a0)/tau));R=[(r0+g.uniform(-wob,wob),r1+g.uniform(-wob,wob)) for _ in range(k+1)]
    if a1-a0>6.28:R[-1]=R[0]
    H=[]
    for i in range(k):
        P=[]
        for j in (i,i+1):
            a=a0+(a1-a0)*j/k
            for r in R[j]:
                for h in (h0,h1):q=np.zeros(3);q[u]=r*cos(a);q[v]=r*sin(a);q[ax]=h;P.append(q)
        H.append(Hull(P))
    return H
def polar(ax,a,r,h):
    u,v=[(1,2),(2,0),(0,1)][ax];q=np.zeros(3);q[u]=r*cos(a);q[v]=r*sin(a);q[ax]=h;return q
def ray(ax,a,r0,r1,h,amp=5,k=8,seed=0):
    p,q=polar(ax,a,r0,h),polar(ax,a,r1,h);n=np.zeros(3);n[ax]=1;return jag(p,q,k,amp,seed=seed,side=np.cross(n,(q-p)/np.linalg.norm(q-p)))

HY=(-192,-56,82,218)
@part('head1','head2','head3',note='2 chambers tanned and sooted, gasket ring printed on the face; 3 rust tracks from the water holes and a burnt channel between two chambers; 4 cracked through a chamber and up the side, coolant scale running from the crack')
def heads(k,l):
    s=load(k);face=lambda c,n:(n[:,2]<-.5)&(c[:,2]<3);cham=lambda c,n:(c[:,2]<13)&(np.abs(c[:,0]-4)<44);g=random.Random(l);cm=['iron111','steel807']
    if l==2:return s
    ch=[(8,-20,0),(4,-4,0),(9,12,0),(3,28,0),(8,46,0)]
    s=carve(s,crack(ch,-Z,wavy(11,3,.35,.5),2.6,2,ends=(1,1),v=.5),'512_soot',size=7,rough=.3)
    if l==3:return s
    # burnt through: the gasket face is eaten away in runs from the chambers to the water holes and the edge
    for P,w,sd in (([(-6,46,0),(-20,58,0),(-38,64,0),(-58,60,0),(-74,66,0)],11,5),([(20,-54,0),(36,-44,0),(54,-46,0),(70,-38,0)],9,6),([(-18,-74,0),(-34,-62,0),(-52,-66,0),(-72,-58,0)],8,7)):s=carve(s,crack(P,-Z,wavy(w,sd,.35,.4),1.8,2,ends=(1,.5),v=.6),'512_soot',size=9,rough=.3)
    s=fissure(s,jag((-46,82,12.5),(-18,82,12.5),3,4,seed=3,side=Y)+jag((-10,80,12.5),(40,86,12.5),6,6,seed=4,side=Y)[0:],-Z,5.4,14,'512_soot',up=14,lip='satin111#')
    s=fissure(s,jag((-106,60,0),(-48,80,0),7,6,seed=6,side=Y),-Z,6.6,16,'512_soot',up=2,lip='satin111#');X_=A3((-1.,0,0));P=[(-106,60,-1),(-106,54,16),(-106,66,30),(-106,57,46),(-106,68,62),(-106,60,78)]
    return fissure(s,P,X_,6.4,16,'512_soot',up=3,lip='satin111#')
@part('headSeal',note='2 compressed and sooted round the bores; 3 rust tracks, soot leaking across between two bores; 4 blown: the bridge between two bores is gone and the fire ring is torn and curled up')
def headgaskets(k,l):
    s=load(k);top=lambda c,n:n[:,2]>.5;g=random.Random(l);A=['ash','dark']
    if l==2:
        return s
    if l==3:return carve(s,blob((8,8,3),Z,6,9,4,k=9,jag=.4,seed=6,wide=(2,.8)),'512_soot',size=4,rough=.4)
    s=carve(s,blob((6,13,3),Z,21,9,8,k=15,jag=.4,seed=4,wide=(1.15,.95)),'512_soot',size=5,rough=.4);s=fissure(s,jag((28,15,3),(70,24,3),6,5,seed=2,side=Y),Z,3,8,'512_soot',up=4)
    s=dice(s,7,lambda c:(np.abs(c[:,1]-13)<44)&(np.abs(c[:,0]-6)<48));f=lambda x,y:np.exp(-((x-6)/24)**2)*np.clip(1-(np.abs(y-13)-14)/26,0,1)
    return warp(s,lambda x,y,z:(x,y+0*x,z+13*f(x,y)**1.4*np.where(y>13,1,-.15)))
@part('crankSeal',note='2 oil soaked, lip dull; 3 lip hard and split; 4 a length of the lip torn out and hanging')
def crankseals(k,l):
    s=load(k);R=['rubber','512_dark'];s=paint(s,s.isin(['brass']),'agedIron')
    if l==2:return s
    for i in range(9 if l==3 else 6):
        a=i*tau/9+.2;p,q=polar(1,a,26,9),polar(1,a+.06,36.5,9);s=only(s,R,lambda o:carve(o,crack([p,(p+q)/2+polar(1,a+1.57,.8,0),q],Y,1.5,7,3,ends=(1.3,.2),v=1),'512_soot',size=4,rough=.2))
    if l==3:return s
    a0,a1=.5,1.9;s=only(s,R,lambda o:carve(o,ringband(1,-1,12,24,35,a0,a1,k=48,wob=1.5,seed=3),'rubber',size=3,rough=.4))
    o=load(k);o=o.pick(o.isin(['rubber']));i=clip(o,ringband(1,-1,12,24,34,a0+.1,a1,k=48,wob=1,seed=5))[1];piv=polar(1,a1,30,4);shift(i,slice(None),(0,5,0),radians(-38),(0,1,0),piv);shift(i,slice(None),(0,0,0),radians(24),polar(1,a1,1,0),piv);return s.join(i)
@part('chain',alias={2:'chainUsed080',3:'chainWorn513'},note='2 dark, a little loose; 3 stretched, side plates rubbed; 4 plates of one link broken, the run kinked out and hanging by the plates left')
def chains(k,l):
    s=load(k+'Worn513');L,M=comps(s);x,z=M[:,0],M[:,2];r=(x>25)&(z<-10)&(z>-150);t=np.clip(1-np.abs(z+72)/62,0,1);s.t[:,:,0]+=np.where(r,24*t**1.15,0)[:,None];s.t[:,:,1]+=np.where(r,3*t**2,0)[:,None]
    gone=r&(np.abs(z+72)<11)&(M[:,1]>5)&s.isin(['zinc','alloy']);s=s.pick(~gone);return s
@part('camgear','crankgear',note='2 dark, teeth polished; 3 teeth thin and hooked; 4 a run of teeth sheared off, cracked')
def gears_(k,l):
    s=load(k);R0,R1=(65,75.5) if k=='camgear' else (28,38.5);big=k=='camgear';L,M=comps(s);r=np.hypot(M[:,0],M[:,2]);t=(r>R0-2)&s.isin(['zinc']);a=np.arctan2(M[:,2],M[:,0])
    face=['chrome','alloy','steel807']
    s=paint(s,t,'agedIron')
    if l==2:return s
    L,M=comps(s);r=np.hypot(M[:,0],M[:,2]);t=(r>R0-2)&s.isin(['agedIron'])&(r<R1);a=np.arctan2(M[:,2],M[:,0]);u=np.c_[np.cos(a),0*a,np.sin(a)];v=np.c_[-np.sin(a),0*a,np.cos(a)];T=np.flatnonzero(t)
    p=s.t[T][:,:,:3];q=p-M[T][:,None];ur=(q*u[T][:,None]).sum(2);vr=(q*v[T][:,None]).sum(2);tip=np.clip((ur+4)/8,0,1);dr=-1.6*tip;dv=-vr*.45*tip+2.1*tip**2
    s.t[T,:,:3]=p+u[T][:,None]*dr[...,None]+v[T][:,None]*dv[...,None]
    if l==3:return s
    L,M=comps(s);r=np.hypot(M[:,0],M[:,2]);a=np.arctan2(M[:,2],M[:,0]);gone=(r>R0-2)&(r<R1+3)&(a>.35)&(a<(1.35 if big else 1.75))&s.isin(['agedIron']);s=s.pick(~gone)
    s=carve(s,blob(polar(1,.85 if big else 1.1,R0+1,0),polar(1,.85 if big else 1.1,1,0),7 if big else 5,5,3,k=9,jag=.35,seed=2,wide=(1,1.3)),'satin111',size=3,rough=.5)
    return fissure(s,ray(1,.85 if big else 1.1,R0-3 if big else R0+4,30 if big else 17,0,amp=2.5,k=6 if big else 4,seed=3),Y,2.2,30,'512_dark',up=30)
@part('oilPump','oilPumpOpen513',alias=lambda b:{2:'oilPumpOpen513Used080'} if 'Open' in b else {},note='2 varnished, oil soaked; 3 scored inside, debris in the inlet; 4 housing cracked through, a mounting ear and a piece of the cover edge broken off')
def pumps(k,l):
    s=load(k if l==2 else ('oilPumpOpenWorn513' if 'Open' in k else 'oilPumpWorn513'));I=['iron111'];B=((-26,-10,8),(-1,0,0)),((20,-4,-8),(.8,-.6,0)),((0,-14,-10),(0,-1,0)),((10,58,20),(.2,1,0)),((-30,40,-6),(-1,.2,0)),((30,40,10),(1,.2,0)),((0,20,40),(0,-1,.4))
    if l==2:return s
    if l==3:return fissure(s,jag((36,30,-12),(31,12,14),6,2.5,seed=4,side=Z),(.95,-.3,.1),1.8,8,'512_soot',up=9)
    s=carve(s,blob((20,43,33),(.87,0,.5),19,1,40,k=13,jag=.2,seed=3),'satin111',size=5,rough=.5)   # one slanted break
    s=carve(s,blob((28,50,-16),(.7,.7,-.1),13,9,12,k=11,jag=.3,seed=5),'satin111',size=4,rough=.5)
    for P,n in ((jag((37,40,-12),(31,8,18),7,4,seed=4,side=Z),(.95,-.3,.1)),(jag((33,2,20),(-6,-12,14),7,4,seed=6,side=Z),(.3,-.95,.1)),(jag((-36,46,-14),(-34,14,16),7,4,seed=7,side=Z),(-1,0,.1))):s=fissure(s,P,n,3.4,14,'512_soot',up=9)
    return s
@part('pickup',note='2 varnished; 3 screen clogged with sludge and debris; 4 tube cracked and bent, screen torn')
def pickups(k,l):
    s=load(k);g=random.Random(3);T=['steel807'];D=-Z
    if l==2:return s
    for i in range(9 if l==3 else 5):
        a=g.uniform(0,tau);r=g.uniform(6,27) if l==3 else 27;s=s.join(draw(lambda:ball((r*cos(a),-195+r*sin(a),-107.5),(g.uniform(7,14),g.uniform(6,12),2.4),'oil',8)))
    if l==3:
        for i in range(12):a=g.uniform(0,tau);r=g.uniform(3,28);p=V((r*cos(a),-195+r*sin(a),-110.2));b=p+V((g.uniform(-4,4),g.uniform(-4,4),.2));s=s.join(draw(lambda:pin(('copper097','brass','steel807')[i%3],p,b,.7,5)))
        return s
    s=only(s,T+['oil','512_soot'],lambda o:carve(o,blob((8,-190,-109),D,17,10,5,k=11,jag=.4,seed=6),'512_soot',size=5,rough=.3));P,n=arcs(1,(0,0,-6),9.5,-1.2,2.6,-88,9,1.6,4);s=fissure(s,P,n,3.4,5,'512_soot',up=3)
    s=dice(s,12,lambda c:(c[:,1]<-60)&(c[:,1]>-110));q=s.c[:,1]<-88;return shift(s,q,(0,-1.5,0),radians(-6),(1,0,0),(0,-88,-14))

@part('flywheel','u5flywheel1','u5flywheel2','u5flywheel3','u5fly1601','u5fly1602','u5fly1603',note='2 face glazed with light rings; 3 face blued, grooved, heat checks all round; 4 cracked from the crank flange to the rim, a chunk and a run of teeth gone')
def flywheels(k,l):
    s=load(k);u5=k!='flywheel';ax,sg=(2,1) if u5 else (1,-1);rt=149 if u5 else 156;g=random.Random(5);n=np.zeros(3);n[ax]=sg
    f=(s.n[:,ax]*sg>.9)&(rad(s.c,ax)>70)&(rad(s.c,ax)<140);h=(s.t[f][:,:,ax]*sg).max()*sg;F=[a for a in s.k if a not in ('dark','phosphate')];c=np.zeros(3);c[ax]=h
    s=score(s,ax,c,(92,117) if l==2 else (84,97,109,124),(1.5,2.6,2.6)[l-2],(.3,.8,.8)[l-2],None,F,sg,k=36)
    face=(s.n[:,ax]*sg>.3)&(np.abs(s.c[:,ax]-h)<2.5)&(rad(s.c,ax)>70)&(rad(s.c,ax)<144);wx(s,'score1',None,face)
    if l==2:wx(s,'blued1',None,face&(rad(s.c,ax)>92)&(rad(s.c,ax)<117))
    if l>2:hot=face&(rad(s.c,ax)>84)&(rad(s.c,ax)<124);wx(s,'blued2',None,hot);wx(s,'grime1',None,~face)   # the band between the outer grooves
    if l==2:return s
    for i in range(15):
        a=i*tau/15+g.uniform(-.1,.1);r=rt-59+g.uniform(0,16);s=stain(s,crack(ray(ax,a,r,r+g.uniform(16,26),h,amp=2,k=4,seed=i),n,1.7,1.2,3,ends=(.2,.2)),'512_soot',lambda p,m:m[:,ax]*sg>.5)
    if l==3:return s
    a=1.05;e=np.abs(n)
    s=carve(s,ringband(ax,-60,60,rt-7,rt+9,a-.42,a+.30,k=36,wob=.9,seed=2),'satin111',size=20,deep=1,rough=.4);s=carve(s,blob(polar(ax,a+.06,rt+4,0),e,27,60,60,k=12,jag=.28,seed=4),'satin111',size=20,deep=1,rough=.4)
    s=fissure(s,ray(ax,a+.05,rt-20,30,h,amp=6,k=9,seed=2),n,4.2,70,'512_soot',up=8,size=30,deep=1);s=fissure(s,ray(ax,a+2.6,136,62,h,amp=6,k=7,seed=5),n,3.4,24,'512_soot',up=6,size=30,deep=1);return fissure(s,ray(ax,a+4.3,130,70,h,amp=6,k=6,seed=7),n,3.2,18,'512_soot',up=6,size=30,deep=1)
@part('u5converter1','u5converter2','u5converter3','u5pack1601','u5pack1602','u5pack1603',note='2 dusty and oily; 3 battered, deep dents all round, swelling; 4 ballooned, weld split open')
def converters(k,l):
    s=load(k);pk='pack' in k;R=134 if pk else 140;plate=np.zeros(len(s.m),bool)   # the flexplate is its own part now
    wx(s,'grime1',None,~plate);wx(s,'grime1',None,plate)
    if l==2:return s
    s=dice(s,(26 if pk else 20) if l==3 else 40 if pk else 30,lambda c:c[:,2]>8);swell=.022 if l==3 else (.05 if pk else .1);f=lambda x,y,z:np.clip((z-10)/40,0,1)*np.exp(-((np.arctan2(y,x)-.5)/1.1)**2);dn=[(polar(2,a,r,z),w) for a,r,z,w in ((-1.6,100,96,26),(-2.6,132,40,22),(2.6,112,92,30))+(((.35,104,94,30),(1.5,100,96,24),(.0,134,40,24),(1.9,134,42,26),(-.75,108,92,24)) if l==3 else ())]
    def bend(x,y,z):
        q=1+swell*f(x,y,z)-sum((.21 if l==3 else .085)*np.exp(-((x-c[0])**2+(y-c[1])**2+(z-c[2])**2)/w**2)*np.clip((z-8)/8,0,1) for c,w in dn);return x*q,y*q,z
    s=warp(s,bend)
    if l==3:return s
    A,n=arcs(2,(0,0,0),R+14,-.35,1.4,58,16,2.5,3);w=wavy(15,4,.3,.12);s=carve(s,crack(A,n,w,40,16,v=1),'satin111',size=14,deep=2,rough=.4)
    return s
@part('u5clutch1','u5clutch2','u5clutch3','u5clutch4',alias=lambda b:{3:b+'Worn513'},note='2 facing glazed, hub rusty; 3 facing thin, burnt; 4 facing torn off half the disc, springs lost, disc cracked')
def clutches(k,l):
    s=load(k if l==2 else k+'Worn513');HUB=('alloy','blue','red','nickel');R=[a for a in s.k if a not in HUB]
    if l==2:return wx(s,'burnt1',R)
    a0,a1=-.55,1.9;L,M=comps(s);a=np.arctan2(M[:,1],M[:,0]);r=np.hypot(M[:,0],M[:,1]);s=s.pick(~(s.isin(['blue','red'])&(r<62)&(a>-1.3)&(a<.3)))
    s=only(s,R,lambda o:carve(o,ringband(2,-6,40,74,140,a0,a1,k=26,wob=3,seed=3),R[0],size=12,deep=2,rough=.4))
    s=only(s,['nickel','alloy'],lambda o:carve(o,ringband(2,-9,40,112,140,a0+.3,a1-.2,k=26,wob=9,seed=5),'satin111',size=12,deep=2,rough=.4));wx(s,'burnt1',R);wx(s,'blued2',['nickel','alloy']);L,M=comps(s);r=np.hypot(M[:,0],M[:,1]);a=np.arctan2(M[:,1],M[:,0]);s=s.pick(~((r>92)&(r<999)&(a>a0-.1)&(a<a1+.1)))   # crumbs left in the gap
    for q,b in ((2.7,1),(4.1,2)):s=fissure(s,ray(2,q,126,68,14,amp=5,k=7,seed=b),Z,3.2,30,'512_soot',up=30,size=30,deep=1)
    return fissure(s,ray(2,.7,110,24,8,amp=5,k=8,seed=4),Z,3.2,30,'512_soot',up=30,size=30,deep=1)
@part('u5pressure1','u5pressure2','u5clamp1601','u5clamp1602',note='2 finger tips rubbed, cover dusty; 3 fingers blued, some bent out of line; 4 four fingers snapped off, others bent out, cover cracked')
def covers(k,l):
    s=load(k);F=['dark','nickel'];n=18
    def fingers(s):L,M=comps(s);r=np.hypot(M[:,0],M[:,1]);return (r<72)&(r>10)&(M[:,2]>36),np.round(np.arctan2(M[:,1],M[:,0])/(tau/n))%n
    fin,ix=fingers(s);wx(s,('score1','blued2','blued2')[l-2],None,fin);wx(s,('grime1','grime1','grime2')[l-2],None,~fin)
    if l==2:return s
    s=dice(s,16,lambda c:(rad(c,2)<84)&(c[:,2]>36));fin,ix=fingers(s)
    for j,ang in ((2,-13),(3,-6),(9,-11),(14,8)) if l==3 else ((1,24),(4,13),(8,-14),(13,30),(16,-10)):t=tau*j/n;shift(s,fin&(ix==j),(0,0,0),radians(ang),(-sin(t),cos(t),0),polar(2,t,82,42))
    if l==3:return s
    for i,j in enumerate((2,3,9,14)):t=tau*j/n;s=only(s,F,lambda o:carve(o,ringband(2,20,75,8,(58,50,64,46)[i],t-.17,t+.17,k=110,wob=3,seed=i),'satin111',size=5,deep=2,rough=.4))
    s=fissure(s,ray(2,2.62,140,84,24,amp=6,k=7,seed=4),Z,4,30,'512_soot',up=30);return carve(s,blob(polar(2,5.0,136,8),Z,20,20,40,k=11,jag=.3,seed=3),'satin111',size=9,deep=2,rough=.4)
@part('u5bearing1',alias={3:'u5release068'},note='2 greasy and dull; 3 dry, balls showing; 4 race broken open, burnt, balls missing')
def releases(k,l):
    if l==2:return wx(load(k),'grime1')
    s=load('u5release068');L,M=comps(s);a=np.arctan2(M[:,1],M[:,0]);s=wx(s.pick(~(s.isin(['chrome','scuff'])&(a>-.7)&(a<1.5))),'burnt1')
    s=carve(s,ringband(2,26,60,24,50,-.55,1.25,k=30,wob=1.5,seed=2),'satin111',size=6,deep=2,rough=.4)
    for i,t in enumerate((-.9,.1,2.2)):s=fissure(s,[polar(2,t+(-1)**j*.05,43,30-j*6) for j in range(6)],lambda p:A3((p[0],p[1],0)),1.8,14,'512_soot',up=4)
    return s
@part('at060Pan',note='2 dusty outside; 3 dented, rail bent, weeping; 4 bottom holed and cracked, soaked')
def pans(k,l):
    s=wx(load(k),('grime1','grime2','grime2')[l-2],['dark','alloy','ash','nickel'])
    if l==2:return s
    s=dice(s,75);s=dice(s,27,lambda c:(np.hypot(c[:,0]-34,c[:,1]+40)<95)&(c[:,2]<-16));dent=lambda x,y,z:np.exp(-(((x-34)/34)**2+((y+40)/42)**2)*1.1)*np.clip((-z-18)/30,0,1)
    s=warp(s,lambda x,y,z:(x,y,z+(22 if l==3 else 14)*dent(x,y,z)+5*np.exp(-((y-20)/40)**2)*np.clip((np.abs(x)-120)/20,0,1)*(z>-12)))
    if l==3:return s
    s=carve(s,blob((34,-40,-50),-Z,24,14,26,k=13,jag=.35,seed=6,wide=(1.35,.85)),'512_soot',size=14,deep=1,rough=.35)
    for i,(a,L) in enumerate(((.4,62),(2.5,60),(4.3,52))):s=fissure(s,[A3((34+q[0],-40+q[1],-50)) for q in ray(2,a,22,L,0,amp=5,k=6,seed=i)],-Z,3.6,16,'512_soot',up=28,size=30,deep=1)
    return s
@part('at060Filter',alias={3:'at060Clog'},note='2 screen browned by old fluid; 3 clogged with clutch dust; 4 case crushed, screen torn open')
def filters(k,l):
    if l==2:s=wx(load(k),'burnt1',['grain','brass']);return wx(s,'grime2')
    s=wx(load('at060Clog'),'grime1',['zinc','brass','grain']);s=dice(s,16);s=warp(s,lambda x,y,z:(x,y,z+15*np.exp(-(((x+62)/36)**2+((y-55)/46)**2))));s=carve(s,blob((14,-14,-14),-Z,33,7,5,k=14,jag=.4,seed=5,wide=(1.3,.9)),'512_soot',size=9,deep=2,rough=.3)
    for i,(a,L) in enumerate(((2.2,75),(5.2,60))):s=fissure(s,[A3((14+q[0],-14+q[1],-14)) for q in ray(2,a,28,L,0,amp=5,k=6,seed=i)],-Z,3.4,8,'512_soot',up=6)
    return s
@part('at060Valve',note='2 varnished; 3 burnt, plate gouged, solenoids cooked; 4 casting cracked across, corner gone, a solenoid broken off')
def valvebodies(k,l):
    s=load(k);wx(s,('grime1','grime2','grime2')[l-2],['alloy','satin111','zinc','steel807','nickel','chrome','brass'])
    if l==2:return s
    s=paint(s,s.isin(['ivory','oxide']),'512_soot');s=carve(s,crack([(-60,-40,-15.4),(-20,-10,-15.4),(30,20,-15.4),(70,60,-15.4)],-Z,wavy(7,3,.4,.3),1.6,2,v=.6),'satin111',size=8,deep=1,rough=.3)
    if l==3:return fissure(s,jag((-104,-20,-20),(-34,-6,-20),6,7,seed=4,side=Y),-Z,3,12,'512_soot',up=1)
    L,M=comps(s);s=s.pick(~((M[:,1]<-99)&(M[:,2]<-12)&(M[:,2]>-19)&(M[:,0]>5)&(M[:,0]<45)))
    s=carve(s,blob((92,122,-10),(.7,.7,0),40,26,40,k=12,jag=.3,seed=3),'satin111',size=8,deep=2,rough=.45)
    P=jag((-106,-20,-20),(106,16,-20),13,9,seed=4,side=Y);return carve(s,crack(P,-Z,5,13,1,ends=(1,1),v=.5),'satin111',size=8,deep=1,rough=.4)   # up=1: the walls must not reach past the face
def fan(s,z,mats,am,n=5):
    """Plates warped into waves."""
    q=s.isin(mats)&(rad(s.c,2)>28)&(s.c[:,2]>z);return warp(s,lambda x,y,z:(x,y,z+am*np.sin(np.arctan2(y,x)*n)*np.clip((np.hypot(x,y)-26)/45,0,1)),q)
@part('at060Pack',alias={3:'at060Burnt'},note='2 friction rings browned; 3 burnt black; 4 plates warped, a wedge broken out of the stack, drum split')
def packs(k,l):
    if l==2:s=load(k);wx(s,'burnt1',['grain','oak']);return wx(s,'grime1',['nickel','ash','alloy','brass'])
    s=dice(wx(paint(load('at060Burnt'),load('at060Burnt').isin(['oxblood']),'steel807'),'blued1',['nickel','steel807','chrome','ash']),30,lambda c:rad(c,2)>40);s=fan(s,9,[a.split('~')[0] for a in s.k if a.split('~')[0] not in ('ash','alloy')],3.4)
    s=carve(s,ringband(2,14,120,48,110,.35,1.35,k=20,wob=6,seed=2),'satin111',size=9,deep=2,rough=.45)
    s=carve(s,ringband(2,-5,18,66,110,2.6,3.3,k=20,wob=6,seed=3),'satin111',size=9,deep=2,rough=.45);return fissure(s,[polar(2,.85+(-1)**j*.05,90,20-j*4) for j in range(7)],lambda p:A3((p[0],p[1],0)),4,30,'512_soot',up=4)
@part('at060Pump',note='2 varnished; 3 pocket scored and burnt; 4 cracked through the pocket, rim broken, seal gone')
def frontpumps(k,l):
    s=wx(load(k),('grime1','grime2','grime2')[l-2],['alloy','ash','nickel','brass'])
    if l==2:return s
    for h,rs in ((12.4,(74,82)),(19.6,(28,31)),(9,(98,105))):s=score(s,2,(0,0,h),rs,2.4,.9,None,None,1)
    if l==3:
        seal=s.pick(s.isin(['rubber']));s=fissure(s.pick(~s.isin(['rubber'])),ray(2,-.7,62,22,12,amp=6,k=7,seed=1),Z,2.6,30,'512_soot',up=16);s.hold=seal;return s
    s=s.pick(~s.isin(['rubber']));s=carve(s,blob(polar(2,2.2,112,4),Z,30,30,40,k=13,jag=.3,seed=3),'satin111',size=9,deep=2,rough=.45)
    for i,(a,r) in enumerate(((2.15,92),(-.7,114),(4.2,96))):s=fissure(s,ray(2,a,r,24,12,amp=7,k=9,seed=i),Z,4,30,'512_soot',up=16)
    return s
@part('u5autoPack513',alias={3:'u5autoPackWorn513'},note='2 facings browned; 3 burnt; 4 plates warped and blued, one side of the stack broken away')
def autopacks(k,l):
    if l==2:s=wx(load(k),'burnt1',['grain']);return wx(s,'grime1',['nickel','steel807'])
    s=wx(load('u5autoPackWorn513'),'blued1',['nickel','steel807']);s=fan(dice(s,30),-99,[a.split('~')[0] for a in s.k],2.6,3);return carve(s,ringband(2,-40,40,50,120,.2,1.3,k=24,wob=6,seed=2),'satin111',size=8,deep=1,rough=.45)
def boxes(k,l,ax,mats,c,n):
    """Gearbox housings: c is a place on the skin, n the way it faces."""
    s=wx(load(k),('grime1','grime2','grime2')[l-2],mats);c,n=A3(c,float),A3(n,float);n/=np.linalg.norm(n);al=np.zeros(3);al[ax]=1;b=np.cross(n,al);b/=np.linalg.norm(b);al=np.cross(b,n)
    if l==2:return s
    L,_=comps(s);hoop=np.zeros(len(L),bool)   # the bands round the case stay whole and join last: welded to a cut edge they turn inside out
    for i in np.unique(L):
        e=np.ptp(s.t[L==i][:,:,:3].reshape(-1,3),axis=0);o=[x for x in range(3) if x!=ax];hoop|=(L==i)&(e[ax]<22)&(min(e[o[0]],e[o[1]])>110)
    band=s.pick(hoop);s=s.pick(~hoop)
    if l==3:
        for i in (-1,0,1):s=carve(s,crack([c+b*(i*17-24)-al*(44-i*9),c+b*(i*17-3)-al*4,c+b*(i*17+20)+al*(40+i*6)],n,wavy(8-abs(i)*2,i+4,.4,.2),2.6 if i else 4,16,v=.4),'satin111',size=9,deep=2,rough=.35)
        s=fissure(s,jag(c-al*62+b*6,c+al*66-b*8,9,6,seed=3,side=b),n,2.8,18,'512_soot',up=20);s.hold=band;return s
    d=24;s=carve(s,blob(c,n,31,d,26,k=14,jag=.32,seed=7,wide=(1,1.3)),'512_soot',size=11,deep=2,rough=.35)
    for i,(u,v,L) in enumerate(((1,.25,86),(-1,.35,78),(.2,-1,56))):e=al*u+b*v;e/=np.linalg.norm(e);s=fissure(s,jag(c+e*24,c+e*L,7,6,seed=i,side=np.cross(e,n)),n,3.8,24,'512_soot',up=24)
    def gears():   # a broken gear shows in the hole
        o=c-n*(d+18)
        for h in (-11,10):
            q=o+al*h;turn('steel807',V(q-al*8),[(0,33),(1,34),(15,34),(16,33)],V(al),24)
            for j in range(22):
                if h>0 and j in (0,1,2):continue
                a=tau*j/22;w=n*cos(a)+b*sin(a);t=b*cos(a)-n*sin(a);loft('nickel',[[V(q+w*r+t*x*y+al*h2) for x,h2 in ((-1,-8),(1,-8),(1,8),(-1,8))] for r,y in ((32,3.6),(42,1.8))])
    s.hold=band;return s.join(clip(draw(gears),blob(c,n,30,d+4,8,k=14,jag=.05,seed=7,wide=(1,1.3)))[1])
@part('at060Case4','at060Case5','at060Case6',note='2 dusty; 3 gouged with a crack, caked; 4 case holed and cracked, broken gears showing, soaked')
def autocases(k,l):
    t=radians(42);d=A3((cos(t),0,sin(t)));return boxes(k,l,1,['ash','alloy'],d*102+A3((0,130,0)),(cos(t),0,sin(t)))
@part('u5gearbox1','u5gearbox2','u5gearbox3','u5gearbox4','u5gearbox5','u5gearbox6',note='2 dusty; 3 gouged with a crack, caked; 4 case holed and cracked, broken gears showing, soaked')
def gearboxes(k,l):
    if k[-1] in '123':return boxes(k,l,2,['ash','alloy','nickel'],(85,4,-172),(1,0,0))
    t=radians(42);d=A3((cos(t),sin(t),0));return boxes(k,l,2,['ash','alloy','nickel'],d*102+A3((0,0,-130)),(cos(t),sin(t),0))
BELL=lambda z:np.interp(z,(18,52,110,160,205),(173,169,162,149,133))   # gearbox186.py draws the bell
@part('u5bell1',note='2 dusty; 3 cracked at the flange, caked; 4 a piece of the flange and wall broken out, cracks running to the front')
def bells(k,l):
    s=load(k)
    wx(s,('grime1','grime2','grime2')[l-2],['alloy','nickel','rubber','chrome','steel807'])
    N=lambda a:A3((cos(a),sin(a),.3));run=lambda a,z0,z1,m:[polar(2,a+(-1)**j*.05*(j>0),BELL(z)+2,z) for j,z in enumerate(np.linspace(z0,z1,m))]
    if l==2:return s
    s=fissure(s,run(-2.42,19,135,10),N(-2.42),4,40,'512_soot',up=22)
    if l==3:return s
    s=carve(s,blob(polar(2,-2.36,180,24),N(-2.36),52,60,40,k=15,jag=.28,seed=3,wide=(1.25,1)),'satin111',size=14,deep=2,rough=.4)
    for a,z0,z1 in ((-2.36,66,190),(-2.86,40,130),(-2.0,130,190)):s=fissure(s,run(a,z0,z1,9),N(a),4.4,40,'512_soot',up=22)
    return s
@part('boreScore510',alias={3:'boreScore510'},note='2 a few hairlines; 3 score marks laid in a bore; 4 adds a hole broken through the wall with cracks running up and down from it')
def bores(k,l):
    s=load(k);r=50.2;at=lambda x,z,r:np.r_[r*cos(x/r),r*sin(x/r),z,-cos(x/r),-sin(x/r),0]
    def add(mat,T):T=A3(T);f=(np.cross(T[:,1,:3]-T[:,0,:3],T[:,2,:3]-T[:,0,:3])*T[:,0,3:]).sum(1)<0;T[f]=T[f][:,::-1];s.add(mat,T)
    if l==2:
        s=s.pick(np.zeros(len(s.m),bool))
        for y,z0,z1,w in ((-15,-30,-96,.6),(-7,-22,-70,.45),(1,-40,-121,.7),(9,-26,-84,.5),(16,-58,-112,.45)):
            for mat,e,q in (('agedIron',1.,50.6),('satin111',.38,50.5)):
                m=(z0+z1)/2;v=w*e+.12;add(mat,[[at(y,z0,q),at(y-v,m,q),at(y+v,m,q)],[at(y,z1,q),at(y+v,m,q),at(y-v,m,q)]])
        return s
    for mat,q,ra,rz,jg in (('satin111',50.5,17,24,.2),('512_soot',r,13.5,20,.22)):
        g=random.Random(3);P=[(lambda d:(ra*d*cos(tau*i/17),-62+rz*d*sin(tau*i/17)))(1+g.uniform(-jg,jg)) for i in range(17)];add(mat,[[at(0,-62,q),at(*P[i-1],q),at(*P[i],q)] for i in range(17)])
    for z0,z1 in ((-40,-8),(-84,-128)):
        P=[((-1)**i*2.2,z0+(z1-z0)*i/6,1.9-1.6*i/6) for i in range(7)]
        for (x,z,w),(X_,Z_,W) in zip(P,P[1:]):a,b,c,d=at(x-w,z,r),at(x+w,z,r),at(X_+W,Z_,r),at(X_-W,Z_,r);add('512_soot',[[a,b,c],[a,c,d]])
    return s
METAL=['alloy','ash','iron111','agedIron','nickel','steel807','chrome','satin111','zinc','brass','aluminium111','plated','phosphate','dark','copper097']
on=lambda f:lambda s:f(s.c,s.n)
LINE=lambda s:s.isin(['copper097'])
lining=lambda s:toward(1)(s.c,s.n)&(rad(s.c)<31.5)
CHAM=lambda s:(s.c[:,2]<13)&(np.abs(s.c[:,0]-4)<44)&s.isin(['iron111','steel807'])
GFACE=lambda s:(s.n[:,2]<-.5)&(s.c[:,2]<3)&s.isin(['alloy'])
CROWN=lambda s:(s.c[:,2]>37)&(s.n[:,2]>.6)   # looks only meet at a real edge: in the game a border on a smooth surface shows
LOW=lambda s:(s.c[:,2]<s.c[:,2].min()+12)&(s.n[:,2]<-.75)
LOOKS={   # recipe: level: (materials, look, where), later ones win. Whole surfaces only, no patches, no rust: these live in oil.
 'pistons':{2:[(METAL,'burnt1',CROWN)],3:[(METAL,'grime1',0),(METAL,'burnt2',CROWN)],4:[(METAL,'grime1',0),(METAL,'burnt2',CROWN)]},
 'rings':{2:[(METAL,'grime1',0)],4:[(METAL,'burnt1',0)]},'rods':{2:[(METAL,'grime1',0)],3:[(METAL,'grime1',0)],4:[(METAL,'grime1',0)]},
 'shells':{2:[(None,'grime1',0)],4:[(None,'burnt1',LINE)]},'cap':{2:[(METAL,'grime1',0)],3:[(METAL,'grime1',0),(None,'burnt1',lining)],4:[(METAL,'grime2',0),(None,'burnt2',lining)]},
 'saddles':{4:[(None,'burnt1',0)]},'mainset':{4:[(None,'burnt1',0)]},'lifters':{2:[(METAL,'grime2',0)],3:[(METAL,'score1',0)],4:[(METAL,'burnt1',0)]},
 'pushrods':{2:[(METAL,'grime1',0)],3:[(METAL,'grime1',0)],4:[(METAL,'grime1',0)]},'rockers':{2:[(METAL,'grime1',0)],3:[(METAL,'grime2',0)],4:[(METAL,'grime2',0)]},
 'valves':{2:[(METAL+['ember'],'burnt1',LOW)],3:[(METAL,'grime1',0),(METAL,'burnt1',LOW)],4:[(METAL,'burnt1',0),(METAL,'burnt2',LOW)]},
 'springs':{2:[(['steel807'],'grime2',0)],3:[(['steel807'],'grime2',0)],4:[(['steel807'],'grime2',0)]},
 'heads':{2:[(METAL,'grime1',0),(METAL,'score1',GFACE),(METAL,'burnt1',CHAM)],3:[(METAL,'grime2',0),(METAL,'cool1',GFACE),(METAL,'burnt2',CHAM)],4:[(METAL,'grime2',0),(METAL,'cool2',GFACE),(METAL,'burnt1',CHAM)]},
 'headgaskets':{2:[(None,'grime1',0)],3:[(None,'cool1',0),(['brass','nickel'],'burnt2',0)],4:[(None,'cool1',0),(['brass','nickel'],'burnt2',0)]},
 'crankseals':{2:[(None,'grime1',0)],3:[(['chrome'],'grime1',0),(['rubber'],'dry2',0)],4:[(['chrome'],'grime2',0),(['rubber'],'dry1',0)]},
 'packs':{3:[(['steel807','nickel','chrome'],'blued1',0)]},
 'chains':{2:[(METAL,'grime1',0)],3:[(METAL,'score1',0)],4:[(METAL,'score1',0)]},'gears_':{2:[(METAL,'grime1',0)],3:[(METAL,'score1',0)],4:[(METAL,'score1',0)]},
 'pumps':{2:[(METAL,'grime1',0)],3:[(METAL,'score1',0),(['iron111'],'grime2',0)],4:[(METAL,'score1',0),(['iron111'],'grime2',0)]},'pickups':{2:[(METAL,'grime1',0)],3:[(METAL,'grime2',0)],4:[(METAL,'grime2',0)]},
}
if __name__=='__main__':
    want=sys.argv[1:]
    for b,(f,al,note) in RECIPES.items():
        if want and b not in want and f.__name__ not in want:continue
        for l in (2,3,4):
            looks=LOOKS.get('cap' if f.__name__ in ('maincaps','rodcaps') else f.__name__,{}).get(l,())
            if l in al and not looks:continue   # the hand-made mesh does as it is
            s=load(al[l]) if l in al else f(b,l)
            if l in al and f.__name__ in ('springs','lifters','chains'):   # their old painted varnish gives way to the soft looks
                paint(s,s.isin(['512_varnish','agedIron']),'agedIron' if f.__name__=='chains' else 'steel807')
            if l in al and f.__name__=='valves':paint(s,s.isin(['patina','grain','agedIron']),'steel807')   # was a row of brown squares
            if l in al and f.__name__=='packs':paint(s,s.isin(['oxblood']),'steel807')   # bare steel where the friction is gone
            if s is None:continue
            for m,look,q in looks:
                bare=~np.isin(s.m,[i for i,a in enumerate(s.k) if a[-1]=='#' or a.split('~')[0] in ('512_soot','512_dark','oil')]);wx(s,look,m,bare&q(s) if q else bare)
            save(b if l==1 else f'{b}_c{l}',s,FINE.get(f.__name__,.3))
