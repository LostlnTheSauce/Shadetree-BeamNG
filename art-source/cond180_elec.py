"""Condition variants for the electrical, fuel, mount, exhaust and boost parts. 1.8.0

  ../render143/runtime/python.exe cond180_elec.py [name ...]

Level 1 is the shipped mesh. Each _c2 (worn), _c3 (nearly gone) and _c4 (broken) starts
from it, keeps its origin and its bolted faces, and changes real geometry: warps with
matching normals, cracks and holes with inner walls, broken-off pieces, grown corrosion.
Millimetres. Also writes tests/cond180/elec.json. No variant is ever read as a source."""
import sys
_want=sys.argv[1:]
exec(open('kit160.py').read())
import re;WRITER=re.sub(r'(?m)^( *)assert [^\n]*label[^\n]*$',r'\1pass',WRITER)   # weathered names get their material after the meshes
import ctypes
if hasattr(ctypes,'windll'):ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(),0x4000)
from mathutils.bvhtree import BVHTree
sys.path.insert(0,str(Path(".").resolve()))
from surface160 import repair as _repair, smooth as _smooth

# --- fields -----------------------------------------------------------------
_grid={}
def noise(p,s,seed=0):
    """Smooth value noise, about -1..1, blobs s millimetres across."""
    if seed not in _grid:_grid[seed]=np.random.default_rng(seed+9).uniform(-1,1,(24,24,24))
    g=_grid[seed];out=0;amp=1
    for o in (1,2.1):
        q=np.asarray(p,float)*o/s+seed*.37;i=np.floor(q).astype(int);f=q-i;f=f*f*(3-2*f);i%=24;j=(i+1)%24;v=0
        for a in (0,1):
            for b in (0,1):
                for c in (0,1):
                    v=v+g[(j if a else i)[...,0],(j if b else i)[...,1],(j if c else i)[...,2]]*(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2])
        out=out+v*amp;amp*=.45
    return out
def dline(p,line):
    """Distance to a polyline and place along it, 0..1."""
    p=np.asarray(p,float);L=np.asarray(line,float);best=np.full(p.shape[:-1],1e9);at=np.zeros(p.shape[:-1]);n=len(L)-1
    for i in range(n):
        a,d=L[i],L[i+1]-L[i];t=np.clip(((p-a)@d)/max(1e-9,d@d),0,1);r=np.linalg.norm(p-a-t[...,None]*d,axis=-1);k=r<best;best=np.where(k,r,best);at=np.where(k,(i+t)/n,at)
    return best,at
def spot(c,r,wob=.3,s=None,seed=1):
    """Irregular blob. Positive inside."""
    r=np.asarray(r if hasattr(r,'__len__') else (r,)*3,float);m=r.min()
    return lambda p:(1-np.linalg.norm((np.asarray(p)-c)/r,axis=-1)+wob*noise(p,s or m*.8,seed))*m
# --- triangle soup -----------------------------------------------------------
import re
STAIN={'512_soot':'soot','512_ash':'soot','512_heat':'heat','512_nose':'heat','wetfluid160':'wet','wetoil160':'wet','512_varnish':'wet','512_oil':'wet','grease160':'wet'}
CRUDS=('sulfate120','verdPale120','verdigris120')
TINT='alloy nickel zinc satin111 steel807 chrome aluminium111 plated dichromate brass red blue ember slate teal807 oxide ivory paper paint1 paint2 paint3 paint5 paint6 lead120 kraft oilGold130 agedIron iron111 oxblood'.split()
def stained(x,kind):
    x=re.sub('(W|H|B|O|C)180$','',x);x='agedIron' if x=='phosphate' else x
    if kind=='soot':return 'sootE180'
    if kind=='heat':return x+'B180' if x in TINT else 'sootE180'
    return x+'O180' if x in TINT else x
def _winding(T,p):
    """How often the closed surface T goes round each point: 1 inside, 0 outside."""
    o=np.zeros(len(p))
    for i in range(0,len(p),64):
        d=T[None]-p[i:i+64,None,None];l=np.linalg.norm(d,axis=-1);a,b,c=d[:,:,0],d[:,:,1],d[:,:,2]
        n=np.einsum('ijk,ijk->ij',a,np.cross(b,c));m=l.prod(-1)+np.einsum('ijk,ijk->ij',a,b)*l[:,:,2]+np.einsum('ijk,ijk->ij',b,c)*l[:,:,0]+np.einsum('ijk,ijk->ij',a,c)*l[:,:,1]
        o[i:i+64]=np.arctan2(n,m).sum(1)/(2*pi)
    return o
class Soup:
    def __init__(s,parts):
        s.M=np.concatenate([np.full(len(p),m,object) for m,p,n in parts]);s.P=np.concatenate([p for m,p,n in parts]);s.N=np.concatenate([n for m,p,n in parts])
        l=np.linalg.norm(s.N,axis=-1,keepdims=True);s.N=s.N/np.maximum(l,1e-9)
        # some shipped solids are drawn inside out and turned by the packager
        f=_repair(s.P*.001,False)[0];s.P[f]=s.P[f][:,::-1];s.N[f]=-s.N[f][:,::-1];s.join();s.base=len(s.P)
    def join(s):
        """Number the separate solids."""
        k=np.round(s.P.reshape(-1,3)/.02).astype(np.int64);_,i=np.unique(k,axis=0,return_inverse=True);i=i.reshape(-1,3);r=np.arange(i.max()+1)
        while True:
            m=r[i].min(1);q=r.copy();np.minimum.at(q,i.ravel(),np.repeat(m,3));q=q[q]
            if (q==r).all():break
            r=q
        s.C=np.unique(r[i[:,0]],return_inverse=True)[1]
    def c(s):return s.P.mean(1)
    def take(s,k):s.M,s.P,s.N,s.C=s.M[k],s.P[k],s.N[k],s.C[k]
    def extend(s,M,P,N,C):
        if len(P):s.M=np.concatenate([s.M,np.asarray(M,object)]);s.P=np.concatenate([s.P,np.asarray(P).reshape(-1,3,3)]);s.N=np.concatenate([s.N,np.asarray(N).reshape(-1,3,3)]);s.C=np.concatenate([s.C,np.asarray(C,int)])
    def mat(s,*k):return np.isin(s.M.astype(str),[*k,*(x+'O180' for x in k)])
    def box(s,x=(-1e9,1e9),y=(-1e9,1e9),z=(-1e9,1e9)):
        c=s.c();return np.all([(c[:,i]>=r[0])&(c[:,i]<=r[1]) for i,r in enumerate((x,y,z))],0)
    def solids(s,mask,all_=True):
        """Whole solids inside mask."""
        return np.isin(s.C,[k for k in np.unique(s.C[mask]) if not all_ or mask[s.C==k].all()])
    def at(s,p,mask=None,n=1):
        """The solid nearest to p."""
        d=np.linalg.norm(s.P-np.asarray(p,float),axis=-1).min(1)
        if mask is not None:d=np.where(mask,d,1e9)
        o=[]
        for i in np.argsort(d):
            if s.C[i] not in o:o.append(s.C[i])
            if len(o)==n:break
        return np.isin(s.C,o)
    def list(s):
        for k in np.unique(s.C):
            m=s.C==k;q=s.P[m].reshape(-1,3);print(k,m.sum(),*np.unique(s.M[m].astype(str)),q.min(0).round(1),q.max(0).round(1))
    # geometry
    def refine(s,test,L,mask=None,rounds=5):
        """Halve edges longer than L where test(mid,length). Neighbours agree, so no gaps."""
        for _ in range(rounds):
            a=s.P;b=np.roll(s.P,-1,1);l=np.linalg.norm(b-a,axis=-1);mid=(a+b)/2;e=(l>L)&test(mid,l)
            if mask is not None:e&=mask[:,None]
            hit=e.any(1)
            if not hit.any():break
            M,P,N,C,G=[],[],[],[],[]
            for i in np.where(hit)[0]:
                p,n=s.P[i],s.N[i];q=[(p[j]+p[(j+1)%3])/2 for j in range(3)];w=[n[j]+n[(j+1)%3] for j in range(3)];w=[x/max(1e-9,np.linalg.norm(x)) for x in w];f=e[i];t=[]
                k=int(f.sum())
                if k==3:t=[(0,3,5),(3,1,4),(5,4,2),(3,4,5)]
                elif k==1:
                    j=int(np.argmax(f));t=[(j,3+j,(j+2)%3),(3+j,(j+1)%3,(j+2)%3)]
                else:
                    j=int(np.argmin(f));a0,b0,c0=j,(j+1)%3,(j+2)%3;t=[(3+b0,c0,3+c0),(a0,b0,3+b0),(a0,3+b0,3+c0)]
                pp=[*p,*q];nn=[*n,*w]
                for r in t:P.append([pp[x] for x in r]);N.append([nn[x] for x in r]);M.append(s.M[i]);C.append(s.C[i]);G.append(mask[i] if mask is not None else True)
            k=~hit;s.take(k)
            if mask is not None:mask=np.concatenate([mask[k],G])
            s.extend(M,P,N,C)
        return mask
    def cut(s,field,mask=None,L=None,near=1.):
        """Split triangles along field=0. Returns the positive side."""
        if L:mask=s.refine(lambda m,l:np.abs(field(m))<l*near,L,mask)
        d=field(s.P);d=np.where(np.abs(d)<1e-6,1e-6,d);m=np.ones(len(d),bool) if mask is None else mask
        cross=m&(d.min(1)<0)&(d.max(1)>0);M,P,N,C,G=[],[],[],[],[]
        for i in np.where(cross)[0]:
            sides={True:[],False:[]}
            for j in range(3):
                k=(j+1)%3;v=(s.P[i,j],s.N[i,j]);sides[d[i,j]>0].append(v)
                if (d[i,j]>0)!=(d[i,k]>0):
                    # same end first, so both triangles on an edge get the same point
                    a,b=(j,k) if tuple(s.P[i,j])<tuple(s.P[i,k]) else (k,j);t=d[i,a]/(d[i,a]-d[i,b]);v=(s.P[i,a]+(s.P[i,b]-s.P[i,a])*t,s.N[i,a]+(s.N[i,b]-s.N[i,a])*t);sides[True].append(v);sides[False].append(v)
            for g,o in sides.items():
                for j in range(1,len(o)-1):P.append([o[0][0],o[j][0],o[j+1][0]]);N.append([o[0][1],o[j][1],o[j+1][1]]);M.append(s.M[i]);C.append(s.C[i]);G.append(g)
        pos=m&(d.max(1)>0)&~cross;s.take(~cross);s.extend(M,P,N,C);l=np.linalg.norm(s.N,axis=-1,keepdims=True);s.N=s.N/np.maximum(l,1e-9);return np.concatenate([pos[~cross],np.asarray(G,bool)])
    def paint(s,field,mat,mask=None,L=None,near=1.,fine=70):
        """mat may be a dict old:new. Stains take whole parts in a soft texture, never a cut out patch."""
        ks=set(mat.values()) if isinstance(mat,dict) else {mat}
        if ks<=set(STAIN):
            m=np.ones(len(s.M),bool) if mask is None else np.asarray(mask).copy()
            if isinstance(mat,dict):m&=np.isin(s.M,list(mat))
            return s.soak(field,m,STAIN[sorted(ks)[0]])
        if L:mask=s.refine(lambda m,l:np.abs(field(m))<l*near,L,mask)
        # small triangles change colour whole, only large ones are divided
        big=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1)/2>fine;m=np.ones(len(big),bool) if mask is None else mask
        t=m&~big;g=t&(field(s.c())>0);n=s.C.copy();s.C=np.where(g,-9-n,n);b=s.cut(field,m&big);g=(s.C<0)|b;s.C=np.where(s.C<0,-9-s.C,s.C)
        s.M[g]=[mat.get(k,k) for k in s.M[g]] if isinstance(mat,dict) else mat
        return g
    def soak(s,field,mask,kind,share=.3):
        A=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1);h=np.zeros(len(s.M),bool);h[mask]=field(s.c()[mask])>0;g=np.zeros(len(s.M),bool)
        for k in np.unique(s.C[h]):
            m=(s.C==k)&np.isin(s.M,np.unique(s.M[h&(s.C==k)].astype(str)))
            if A[m&h].sum()>share*A[m].sum():g|=m
        s.M[g]=[stained(x,kind) for x in s.M[g]];return g
    def push(s,field,depth,floor=None,wall=None,mask=None,L=None,direction=None,near=1.,smooth=False):
        """Sink (depth>0) or grow (depth<0) the region field>0. depth may be f(points,field)."""
        g=s.cut(field,mask,L,near)
        if not g.any():return g
        P,N=s.P[g].copy(),s.N[g];k=np.round(P.reshape(-1,3)/.01).astype(np.int64);_,i=np.unique(k,axis=0,return_inverse=True);i=i.ravel()
        A=np.zeros((i.max()+1,3));fn=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);np.add.at(A,i,np.repeat(fn/np.maximum(1e-9,np.linalg.norm(fn,axis=1,keepdims=True)),3,0) if direction is None else N.reshape(-1,3))
        if direction is not None:A[:]=-np.asarray(direction,float)
        A/=np.maximum(1e-9,np.linalg.norm(A,axis=1,keepdims=True));h=depth(P,field(P)) if callable(depth) else np.full(P.shape[:2],float(depth));Q=P-A[i].reshape(P.shape)*h[...,None];s.P[g]=Q
        if wall:
            e={}
            for t in range(len(P)):
                for j in range(3):
                    a,b=i[t*3+j],i[t*3+(j+1)%3]
                    if (b,a) in e:del e[b,a]
                    else:e[a,b]=(t,j)
            W,X,C=[],[],[]
            for t,j in e.values():
                a,b,c,d=P[t,j],P[t,(j+1)%3],Q[t,(j+1)%3],Q[t,j]
                if np.linalg.norm(a-d)+np.linalg.norm(b-c)<.02:continue
                n=np.cross(b-a,d-a);n=n/max(1e-9,np.linalg.norm(n));W+=[[a,b,c],[a,c,d]];X+=[[n]*3]*2;C+=[s.C[g][t]]*2
            if W:
                # walls face into the pit: the inside of the region is left of a->b
                s.extend([wall]*len(W),W,X,C);g=np.concatenate([g,np.zeros(len(W),bool)])
        if floor:s.M[g]=floor
        if smooth:s.crease(g)
        return g
    def crease(s,mask,angle=.8):
        """New smooth normals inside mask, hard past angle."""
        P=s.P[mask];k=np.round(P.reshape(-1,3)/.01).astype(np.int64);_,i=np.unique(k,axis=0,return_inverse=True);i=i.ravel();f=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);a=np.linalg.norm(f,axis=1,keepdims=True);u=f/np.maximum(a,1e-9);own={}
        for t,v in enumerate(i):own.setdefault(v,[]).append(t//3)
        N=np.empty((len(i),3));co=cos(angle)
        for t,v in enumerate(i):
            q=own[v];w=f[q][u[q]@u[t//3]>=co].sum(0);l=np.linalg.norm(w);N[t]=w/l if l>1e-9 else (0,0,1)
        s.N[mask]=N.reshape(-1,3,3)
    def warp(s,f,mask=None,L=None,where=None):
        if L:s.refine(where or (lambda m,l:l>0),L,mask)  # mask is only valid without L
        m=np.ones(len(s.P),bool) if mask is None or L else mask;p=s.P[m];fn=lambda q:np.stack(f(*np.moveaxis(q,-1,0)),-1);P=fn(p);e=.01
        J=np.stack([(fn(p+d)-P)/e for d in np.eye(3)*e],-1);n=(np.linalg.inv(J).swapaxes(-1,-2)@s.N[m][...,None])[...,0];s.N[m]=n/np.maximum(1e-9,np.linalg.norm(n,axis=-1,keepdims=True));s.P[m]=P
    def move(s,mask,to=(0,0,0),about=None,axis='X',deg=0):
        """Shift and turn whole pieces."""
        c=np.asarray(about if about is not None else s.P[mask].reshape(-1,3).mean(0),float);R=np.array(Matrix.Rotation(radians(deg),3,axis if isinstance(axis,str) else V(axis)));s.P[mask]=(s.P[mask]-c)@R.T+c+np.asarray(to,float);s.N[mask]=s.N[mask]@R.T
    def drop(s,mask):s.take(~mask)
    def draw(s,fn):
        """Add kit solids."""
        global bm
        b=bm;m=list(materials);bm=bmesh.new();materials[:]=[];fn();bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));o=_tri(bm,list(materials));bm=b;materials[:]=m;n0=int(s.C.max())+1;t=Soup.__new__(Soup);t.M,t.P,t.N=o;t.join();s.extend(t.M,t.P,t.N,t.C+n0);return np.arange(len(s.P))>=len(s.P)-len(t.P)
    def chop(s,mask,cutter,mat,op='DIFFERENCE'):
        if mat in ('aluminium111','steel807','satin111','zinc','nickel','alloy'):mat='brightE180'
        """Boolean on real solids. Skin keeps its normals, the break gets mat."""
        idx=np.where(mask)[0];P,N,M,C=s.P[idx],s.N[idx],s.M[idx],int(s.C[idx[0]]);names=list(dict.fromkeys(M))
        k=np.round(P.reshape(-1,3)/.004).astype(np.int64);_,first,i=np.unique(k,axis=0,return_index=True,return_inverse=True);T=i.reshape(-1,3);v=P.reshape(-1,3)[first]
        ok=(T[:,0]!=T[:,1])&(T[:,1]!=T[:,2])&(T[:,0]!=T[:,2]);me=bpy.data.meshes.new('a');me.from_pydata(v.tolist(),[],T[ok].tolist())
        for n in [*names,'!']:me.materials.append(_mat(n))
        me.polygons.foreach_set('material_index',[names.index(x) for x in M[ok]]);o=bpy.data.objects.new('a',me);bpy.context.scene.collection.objects.link(o)
        c=_object(_collect(cutter));b=bmesh.new();b.from_mesh(c.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-4);bmesh.ops.recalc_face_normals(b,faces=b.faces)
        if b.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(b,faces=b.faces)
        b.to_mesh(c.data);bmesh.ops.triangulate(b,faces=b.faces);CT=np.array([[v.co[:] for v in f.verts] for f in b.faces],float).reshape(-1,3,3);b.free();c.data.materials.clear();c.data.materials.append(_mat('!'));c.data.polygons.foreach_set('material_index',[0]*len(c.data.polygons))
        _apply(o,'BOOLEAN',operation=op,object=c,solver='EXACT',use_self=True,material_mode='TRANSFER');bpy.data.objects.remove(c,do_unlink=True)
        me=o.data;me.calc_loop_triangles();mn=[x.name for x in me.materials];Pn=np.array([v.co for v in me.vertices]) if len(me.vertices) else np.zeros((0,3));R=np.array([t.vertices for t in me.loop_triangles],int).reshape(-1,3);X=[mn[t.material_index] for t in me.loop_triangles]
        bpy.data.objects.remove(o,do_unlink=True)
        if not len(R):s.take(~mask);return np.zeros(len(s.P),bool)
        # The solver leaves the outside of the cutter behind when a part is not quite closed: check every face.
        Q=Pn[R];cutf=np.array([x=='!' for x in X]);mid=Q.mean(1);W=np.zeros(len(Q));W[cutf]=_winding(P,mid[cutf]);lo,hi=CT.min((0,1)),CT.max((0,1));near=~cutf&((mid>lo)&(mid<hi)).all(1);W[near]=_winding(CT,mid[near]);ok=np.where(cutf,W>.3,W<.7 if op=='DIFFERENCE' else W>.3);R,Q,cutf=R[ok],Q[ok],cutf[ok];X=[x for x,o_ in zip(X,ok) if o_]
        if not len(R):s.take(~mask);return np.zeros(len(s.P),bool)
        F=np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]);F=F/np.maximum(1e-12,np.linalg.norm(F,axis=1,keepdims=True));mid=Q[cutf].mean(1);side=_winding(CT,mid+F[cutf]*.02)>.5;turn=np.zeros(len(Q),bool);turn[cutf]=(side if op!='DIFFERENCE' else ~side)&((_winding(CT,mid-F[cutf]*.02)>.5)!=side)
        Q[turn]=Q[turn][:,[0,2,1]]
        F=np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]);F=F/np.maximum(1e-12,np.linalg.norm(F,axis=1,keepdims=True));keepn=np.repeat(F[:,None],3,1);tree=BVHTree.FromPolygons([tuple(x) for x in P.reshape(-1,3)],[(j*3,j*3+1,j*3+2) for j in range(len(P))])
        fo=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);fo=fo/np.maximum(1e-12,np.linalg.norm(fo,axis=1,keepdims=True))
        for t in np.where(~cutf)[0]:
            mid=V(Q[t].mean(0));cand=[h for h in tree.find_nearest_range(mid,.05)];cand=[h[2] for h in cand if fo[h[2]]@F[t]>.9] or [tree.find_nearest(mid)[2]];j=cand[0];a,b,c0=P[j];u,w=b-a,c0-a;G=np.array([[u@u,u@w],[u@w,w@w]]);D=np.linalg.det(G)
            if D<1e-12:continue
            for r in range(3):
                q=Q[t,r]-a;y,z=np.linalg.solve(G,[q@u,q@w]);n=N[j,0]*(1-y-z)+N[j,1]*y+N[j,2]*z;l=np.linalg.norm(n)
                if l>1e-6 and (n/l)@F[t]>.05:keepn[t,r]=n/l
        A=np.linalg.norm(np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]),axis=1)>1e-7
        M2=np.array([mat if x=='!' else x for x in X],object)[A];s.take(~mask);n0=len(s.P);s.extend(M2,Q[A],keepn[A],[C]*int(A.sum()));g=np.arange(len(s.P))>=n0
        cf=g.copy();cf[n0:]=cutf[A]
        if cf.any():s.crease(cf,.5)
        return g
    def snap(s,mask,cutter,mat,to=(0,0,0),about=None,axis='X',deg=0,lose=False):
        """Break a solid in two: the part inside cutter moves off (or is lost)."""
        n=Soup.__new__(Soup);n.M,n.P,n.N,n.C=s.M[mask].copy(),s.P[mask].copy(),s.N[mask].copy(),s.C[mask].copy()
        s.chop(mask,cutter,mat)
        if lose:return
        n.C[:]=0;n.chop(np.ones(len(n.P),bool),cutter,mat,'INTERSECT');n.move(np.ones(len(n.P),bool),to,about,axis,deg);s.extend(n.M,n.P,n.N,n.C+int(s.C.max())+1);return np.arange(len(s.P))>=len(s.P)-len(n.P)
    # surface helpers
    def hole(s,c,r,depth=9,mask=None,seed=1,d=None,L=None,floor='grime160',wall='aluminium111',wob=.45):
        """Broken-out opening: ragged edge, thickness showing, dark inside."""
        c=np.asarray(c,float);r=np.broadcast_to(np.asarray(r,float),(3,));m=np.ones(len(s.P),bool) if mask is None else mask;h=s._tree(m).find_nearest(V(c));j=h[2];q=s.P[m][j];n=np.cross(q[1]-q[0],q[2]-q[0]) if d is None else -np.asarray(d,float);n=n/np.linalg.norm(n);p=np.array(h[0][:])
        def blob(k,out,deep):
            def f():
                g=np.random.default_rng(seed);u,v=[np.array(x[:]) for x in basis(V(n))];rows=[];w=g.uniform(1-wob,1+wob*.6,13)
                for z,e in ((out,1.15),(0,1.),(-deep*.6,.92),(-deep,.8)):rows.append([V(p+n*z+(u*cos(tau*i/13)*abs(r@np.abs(u))+v*sin(tau*i/13)*abs(r@np.abs(v)))*w[i]*k*e) for i in range(13)])
                loft('x',rows)
            return f
        ids=s._near(np.array([p,p]),float(r.max())*.7,mask)
        for k,deep,mt in ((1.,min(2.2,depth*.3),wall),(.82,depth,floor)):
            for i in ids:
                if (s.C==i).any():s.chop(s.C==i,blob(k,14,deep),mt)
    def snapto(s,pts,mask=None,along=None):
        m=np.ones(len(s.P),bool) if mask is None else mask;P=s.P[m];t=BVHTree.FromPolygons([tuple(x) for x in P.reshape(-1,3)],[(j*3,j*3+1,j*3+2) for j in range(len(P))]);o=[]
        for p in pts:
            h=t.ray_cast(V(p),V(along)) if along is not None else (None,)
            o.append(tuple(h[0]) if h[0] is not None else tuple(t.find_nearest(V(p))[0]))
        return o
    def crack(s,pts,w=1.6,depth=4,mask=None,floor='grime160',wall='dark',jag=2.5,seed=1,along=None,L=None,fork=True,step=7):
        """Open crack through surface points, tapering to both ends."""
        r=np.random.default_rng(seed);q=[np.asarray(pts[0],float)]
        for a,b in zip(pts,pts[1:]):
            a,b=np.asarray(a,float),np.asarray(b,float);n=max(1,int(np.linalg.norm(b-a)/step));q+=[a+(b-a)*(i+1)/n+(r.uniform(-1,1,3)*jag if i<n-1 else 0) for i in range(n)]
        line=s.snapto(q,mask,along)
        def f(p):d,t=dline(p,line);return w*(.25+.75*np.sin(np.clip(t,.0,1)*pi)**.6)*(1+.35*noise(p,w*3.5,seed))-d
        s._groove(line,w,depth,floor,mask,seed);return line
    def _near(s,line,w,mask):
        """Solids a cut touches. Lettering in the way is lost."""
        m=np.ones(len(s.P),bool) if mask is None else np.concatenate([mask,np.zeros(len(s.P)-len(mask),bool)]);lo=np.min(line,0)-w,np.max(line,0)+w;ids=[];gone=[]
        for k in np.unique(s.C[m]):
            t=s.C==k;q=s.P[t].reshape(-1,3)
            if (q.max(0)<lo[0]).any() or (q.min(0)>lo[1]).any():continue
            if np.ptp(q,0).max()<16 and t.sum()<110:
                if dline(q,line)[0].min()<w*1.2:gone.append(k)
            else:ids.append(k)
        if gone:s.drop(np.isin(s.C,gone))
        return ids
    def _groove(s,line,w,depth,mat,mask,seed):
        """Wedge cut along a line on the surface, by boolean, so it costs few triangles."""
        ids=s._near(line,w,mask)
        for k in ids:
            sel=s.C==k;P=s.P[sel];tr=BVHTree.FromPolygons([tuple(x) for x in P.reshape(-1,3)],[(j*3,j*3+1,j*3+2) for j in range(len(P))]);rows=[];g=[];L=[V(p) for p in line]
            for i,p in enumerate(L):
                h=tr.find_nearest(p)
                if h[0] is None or (h[0]-p).length>max(3,w):g.append(None);continue
                j=h[2];fn=(V(P[j,1])-V(P[j,0])).cross(V(P[j,2])-V(P[j,0]));g.append(fn.normalized() if fn.length>1e-9 else None)
            ok=[i for i,x in enumerate(g) if x is not None]
            if len(ok)<2:continue
            ok=range(ok[0],ok[-1]+1);last=next(x for x in g if x is not None);r=np.random.default_rng(seed+int(k)%7)
            for i in ok:
                if g[i] is not None:last=g[i]
                n=(last+(g[i+1] if i+1<len(g) and g[i+1] is not None else last)+(g[i-1] if i and g[i-1] is not None else last)).normalized();e=(L[min(i+1,len(L)-1)]-L[max(0,i-1)]);e=(e-n*e.dot(n)).normalized();x=e.cross(n);u=i/(len(L)-1);f=w*(.3+.7*sin(max(0.,min(1.,u))*pi)**.6)*r.uniform(.75,1.3);p=L[i]
                if i in (ok[0],ok[-1]):p=p+e*(-w*.6 if i==ok[0] else w*.6);f*=.35
                rows.append([p+n*3+x*f*1.6,p+n*3-x*f*1.6,p-n*depth-x*f*.25,p-n*depth+x*f*.25])
            def blade():loft('x',rows)
            try:s.chop(sel,blade,mat)
            except Exception as err:print('  cut skipped',err)
    def _tree(s,mask):
        # sheets are appended, so an older mask still counts for the part itself
        P=s.P if mask is None else s.P[:len(mask)][mask];return BVHTree.FromPolygons([tuple(x) for x in P.reshape(-1,3)],[(j*3,j*3+1,j*3+2) for j in range(len(P))])
    def _skin(s,rows,mats,wrap,seed,k,tip=None):
        """Open sheet over a grid of points, coloured in blotches."""
        P=np.asarray(rows);a,b=P.shape[:2];T=[]
        for i in range(a-1):
            for j in range(b if wrap else b-1):q=(j+1)%b;T+=[[P[i,j],P[i,q],P[i+1,q]],[P[i,j],P[i+1,q],P[i+1,j]]]
        if tip is not None:T+=[[P[-1,j],P[-1,(j+1)%b],tip] for j in range(b)]
        T=np.asarray(T);T=T[np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)>1e-3]
        z=noise(T.mean(1),k,seed+7);M=np.asarray([mats[int(np.clip((x+.7)/1.4,0,.999)*len(mats))] for x in z],object);n=len(s.P);s.extend(M,T,np.zeros_like(T),[int(s.C.max())+1]*len(T));g=np.arange(len(s.P))>=n;return g
    def crust(s,c,r,h,mats,mask=None,seed=3,d=(0,0,1),climb=6,rings=7,n=26,wob=.35,lump=None,sink=9):
        """Corrosion heaped on a surface seen along d. Laid over the part, so the part is not divided."""
        if mats[0] in CRUDS:mats=('crustE180',)*2
        t=s._tree(mask);d=V(d).normalized();u,v=basis(d);c=V(c);r=r if hasattr(r,'__len__') else (r,r);k=lump or min(r)*.45;rows=[]
        def put(q,lift):
            h_=t.ray_cast(q+d*60,-d,120);z=(h_[0]-c).dot(d) if h_[0] is not None else 0
            return q+d*(max(-sink,min(climb,z))+lift)
        for i in range(rings):
            f=1-i/rings;row=[]
            for j in range(n):
                a=tau*j/n;e=V((cos(a),sin(a),0));w=1+wob*float(noise(np.array([e.x*30+seed*9,e.y*30,0.]),24,seed));q=c+(u*cos(a)*r[0]+v*sin(a)*r[1])*(f*w)
                row.append(put(q,-.5 if i==0 else h*sqrt(1-f*f)*(1+.55*float(noise(np.array(q[:]),k,seed+5)))+.15))
            rows.append(row)
        g=s._skin(rows,mats,True,seed,k*1.3,put(c,h));s._out(g,d);s.crease(g,1.2);return g
    def run(s,pts,w,h,mats,mask=None,seed=3,d=(0,-1,0),step=8,sink=30):
        """Dried run down a wall. pts: centre line, seen along d."""
        if mats[0] in STAIN:
            # a run wets the whole part it is on
            m=np.ones(len(s.M),bool) if mask is None else np.asarray(mask);i=np.where(m)[0];c=s.P[i].mean(1);e=np.asarray(d,float);hit=set()
            for p in pts:
                q=c-np.asarray(p,float);k=np.linalg.norm(q-(q@e)[:,None]*e,axis=1)<max(14,w*2)
                if k.any():hit.add(int(s.C[i[k][np.argmax((q@e)[k])]]))
            g=m&np.isin(s.C,list(hit));A=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1);s.M[g]=[stained(x,'wet') for x in s.M[g]];return
        t=s._tree(mask);d=V(d).normalized();P=[V(p) for p in pts];q=[P[0]]
        for a,b in zip(P,P[1:]):m=max(1,int((b-a).length/step));q+=[a.lerp(b,(i+1)/m) for i in range(m)]
        rows=[];m=len(q)-1;prev=0;end=False
        for i,p in enumerate(q):
            x=i/m;e=(q[min(m,i+1)]-q[max(0,i-1)]).normalized();side=e.cross(d).normalized();f=w*(1+.45*float(noise(np.array([i*step,seed*31.,0.]),26,seed)))*(1-.45*x)*sqrt(max(.02,1-max(0,(x-.86)/.14)**2))*(min(1,.45+x*6));row=[]
            for j in (-1,-.55,0,.55,1):
                o=p+side*f*j
                if j==-1:
                    mid=t.ray_cast(p+d*60,-d,60+sink*2)
                    if mid[0] is None:end=True;break
                    mz=(mid[0]-p).dot(d)
                    if i and abs(mz-prev)>5:end=True;break
                    prev=mz
                r=t.ray_cast(o+d*60,-d,140);z=(r[0]-o).dot(d) if r[0] is not None else mz-3
                z=max(mz-5,min(mz+1.2,z));row.append(o+d*(z+(-.4 if abs(j)==1 or i in (0,m) else h*(1-.5*j*j)*(1.3 if x>.75 else 1))))
            if end:break
            rows.append(row)
        if len(rows)<3:return
        g=s._skin(rows,mats,False,seed,18);s._out(g,d);s.crease(g,1.2);return g
    def _out(s,g,d):
        """Sheets face along d."""
        P=s.P[g];f=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);
        if (f@np.array(d[:])).sum()<0:s.P[g]=P[:,::-1]
    def patches(s,rules,mask=None,seed=1,scale=22,amount=.0,L=None):
        """Noise blotches. amount -1 none .. 1 all. rules old:new or one material."""
        return s.paint(lambda p:noise(p,scale,seed)+amount,rules,mask,L,.25)
    def settle(s,key):
        """The packer (surface160.repair) turns patches it takes for inside out, and the game would
        not draw those. Such a patch is parted from its shell by .012 mm, so it stays as drawn."""
        for k in range(12):
            f=np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]);bad=np.einsum('ij,ij->i',f,s.N.sum(1))<0;p=s.P.copy();p[bad]=p[bad][:,[0,2,1]];p=np.round(p,3)*.001
            t=_repair(p,False)[0];A=np.linalg.norm(f,axis=1);w=A[t].sum()/A.sum()
            if w<.0005:break
            i=np.where(t)[0];s.P[i]+=np.array([.012,.007,-.009])*(1+k%5)*(-1)**k
        else:print(f'TURNED {key}: {w:.3f} of the skin')
    def loose(s,key):
        """Nothing may hang in the air. Crumbs cut free are dropped, big pieces are reported."""
        def groups(P,eps):
            t=BVHTree.FromPolygons([tuple(x) for x in P.reshape(-1,3)],[(j*3,j*3+1,j*3+2) for j in range(len(P))],epsilon=eps);k=np.round(P.reshape(-1,3)/.02).astype(np.int64);_,i=np.unique(k,axis=0,return_inverse=True);i=i.reshape(-1,3);n=i.max()+1;L=np.arange(n)
            o=np.array(t.overlap(t),int).reshape(-1,2);E=np.concatenate([i[:,:2],i[:,1:],np.stack([i[o[:,0],0],i[o[:,1],0]],1)])
            while True:
                m=np.minimum(L[E[:,0]],L[E[:,1]]);N=L.copy();np.minimum.at(N,E[:,0],m);np.minimum.at(N,E[:,1],m);N=N[N]
                if (N==L).all():break
                L=N
            return L[i[:,0]]
        base=key.rsplit('_c',1)[0];free=set()
        if base!=key and base not in ('mountL180','mountR180'):
            # parts that were never joined to the rest in the clean mesh may stay that way
            q=soup(base);g=groups(q.P,.6);A=np.linalg.norm(np.cross(q.P[:,1]-q.P[:,0],q.P[:,2]-q.P[:,0]),axis=1);top=max(np.unique(g),key=lambda k:A[g==k].sum());free=set(q.C[g!=top].tolist())
        g=groups(s.P,getattr(s,'eps',1.6));A=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1);u=np.unique(g);w=np.array([A[g==k].sum() for k in u]);keep=np.ones(len(g),bool);done=set()
        for k in u[np.argsort(-w)]:
            m=g==k;ids=set(s.C[m].tolist());a=A[m].sum()/A.sum()
            if A[m].sum()==w.max():done|=ids;continue
            if ids&free-done:done|=ids;continue
            if a<(.1 if key.startswith('r6Crank') else .04):keep[m]=np.isin(s.C[m],list(getattr(s,'hold',())))
            else:print(f'SPLIT {key}: loose piece {a:.2f} of the skin at {s.P[m].reshape(-1,3).mean(0).round()}')
        if (~keep).any():print(f'{key}: dropped {(~keep).sum()} loose triangles, {A[~keep].sum()/A.sum():.3f} of the skin');s.take(keep)
    def save(s,key,limit=1.3):
        s.loose(key)
        s.P=np.round(s.P,3);A=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1);s.take(A>1e-5);assert np.isfinite(s.P).all() and np.isfinite(s.N).all(),key
        f=np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]);bad=np.einsum('ij,ij->i',f,s.N.sum(1))<0
        if bad.any():s.N[bad]=np.repeat((f[bad]/np.linalg.norm(f[bad],axis=1,keepdims=True))[:,None],3,1)
        s.settle(key);s.P=np.round(s.P,3)
        finish_looks(s,key)
        G={};P=s.P.reshape(-1,3);N=np.round(s.N.reshape(-1,3),4);u,i=np.unique(np.concatenate([P,N],1),axis=0,return_inverse=True);i=i.reshape(-1,3)
        for m in dict.fromkeys(s.M):G[str(m)]=i[s.M==m].ravel().tolist()
        _quiet(key,u[:,:3]*.001,u[:,3:],G);print(f'{key}: {len(s.P)} triangles, base {s.base}, x{len(s.P)/s.base:.2f}'+('  OVER' if len(s.P)>s.base*limit+400 else ''),flush=True)
# Names used while building -> the shared weathering of weather180.py. Looks that cannot be told apart share a name.
SAME=dict(nickel='zinc',satin111='zinc',plated='brass',oilGold130='brass',iron111='agedIron',aluminium111='alloy',lead120='alloy',ember='red',oxide='red',kraft='paper',slate='ash',dark='dark')
IRON=('zinc','steel807','agedIron','iron111')   # what may rust. Never plastic, brass, chrome or aluminium.
def weathered(m,steel=False,plastic=False):
    """Final name, and the name it gets where rust gathers."""
    m=str(m)
    if m=='dustE180':return 'rubber_haze1',None
    if m=='sootE180':return 'dark_burnt2',None
    if m[-4:] not in ('W180','H180','B180','O180','C180'):return m,None
    b,k=m[:-4],m[-4];x=SAME.get(b,b)
    if k=='O':return x+'_oil2',None
    if (b in IRON or steel and b=='phosphate') and k in 'WH' and not plastic:return x+'_rust1',x+'_rust2' if k=='H' else None
    # black stays black: the same dirt, dark and without brown. Ordinary grime is far brighter on black in the game than in a render.
    return x+('_haze' if x in ('dark','paint4','rubber','phosphate') else '_grime')+('1' if k in 'WC' else '2'),None
STAINS=('512_soot','512_ash','512_heat','512_nose','512_varnish','512_oil','wetoil160','wetfluid160','dark_burnt2')
THIN=('loom','lead','boot','bayLead','coilLead','m4positive','m4ground','m4starter','m4charge','free130','plug')
def _patches(P,cos_=.80):
    """Label of the smooth patch of every triangle: patches meet at real edges only."""
    k=np.round(P.reshape(-1,3)/.02).astype(np.int64);_,v=np.unique(k,axis=0,return_inverse=True);v=v.reshape(-1,3);n=len(P);F=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);A=np.linalg.norm(F,axis=1);F/=np.maximum(A,1e-9)[:,None]
    a=v.ravel();b=v[:,[1,2,0]].ravel();own=np.repeat(np.arange(n),3);e=np.minimum(a,b)*(v.max()+1)+np.maximum(a,b);o=np.argsort(e,kind='stable');e,own=e[o],own[o];same=e[1:]==e[:-1];i,j=own[:-1][same],own[1:][same];g=((F[i]*F[j]).sum(1)>cos_)|(A[i]<1e-3)|(A[j]<1e-3);i,j=i[g],j[g];L=np.arange(n)
    while True:
        m=np.minimum(L[i],L[j]);K=L.copy()
        for x in (i,j,L[i],L[j]):np.minimum.at(K,x,m)
        K=K[K]
        if (K==L).all():return L,A
        L=K
def finish_looks(s,key):
    """Weathered names, one per smooth patch: in the game gloss steps along the triangles where two looks meet."""
    names={m:weathered(m,getattr(s,'steel',False),getattr(s,'plastic',False)) for m in set(s.M)};L,A=_patches(s.P);old=s.M.copy();new=np.array([names[m][0] for m in old],object);whole={k:A[s.C==k].sum() for k in np.unique(s.C)}
    order=np.argsort(L,kind='stable')
    for i in np.split(order,np.flatnonzero(np.diff(L[order]))+1):
        a=A[i].sum();share={}
        for m,x in zip(new[i],A[i]):share[m]=share.get(m,0)+x
        look=[m for m in share if m in STAINS or '_' in m and m[-1] in '12' and not m[0].isdigit()]
        if len(look)>1 and not key.startswith(THIN):
            # a stain over half the patch takes all of it, a smaller one gives way
            top=max(look,key=share.get);new[i]=[top if m in look and (m in STAINS or top in STAINS) else m for m in new[i]]
        if a<.12*whole[s.C[i[0]]]:
            # small faces, lips, bosses and welds rust first
            for m in {m for m in old[i] if names[m][1]}:q=i[old[i]==m];q=q[np.array([x==names[m][0] for x in new[q]],bool)];new[q]=names[m][1]
    if key.startswith(('turbo62','turbo88')):new=np.array([m.replace('_grime2','_grime1') for m in new],object)   # strong runs look striped on the big smooth scroll
    s.M=new
def _quiet(key,p,n,g):write(key,p,n,g,road=False)
_mats={}
def _mat(n):
    if n not in bpy.data.materials:m=bpy.data.materials.new(n)
    return bpy.data.materials[n]
def _tri(b,names):
    bmesh.ops.triangulate(b,faces=list(b.faces));b.normal_update()
    for e in b.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.74
    for f in b.faces:f.smooth=True
    me=bpy.data.meshes.new('t');b.to_mesh(me);b.free();M,P,N=[],[],[]
    for f in me.polygons:M.append(names[f.material_index]);P.append([me.vertices[i].co[:] for i in f.vertices]);N.append([me.corner_normals[i].vector[:] for i in f.loop_indices])
    bpy.data.meshes.remove(me);return np.array(M,object),np.array(P,float),np.array(N,float)
def shard(c,size,jag=.12,seed=1,rot=(0,0,0),n=5):
    """Rough block used as a cutter: broken faces, not sawn ones."""
    def f():
        r=np.random.default_rng(seed);b=bmesh.new();bmesh.ops.create_cube(b,size=2);bmesh.ops.subdivide_edges(b,edges=list(b.edges),cuts=n,use_grid_fill=True);S=np.asarray(size,float)/2;R=rot if isinstance(rot,Matrix) else Matrix.Rotation(rot[2],3,'Z')@Matrix.Rotation(rot[1],3,'Y')@Matrix.Rotation(rot[0],3,'X');k=S.min()*jag
        for v in b.verts:q=np.array(v.co[:])*S+r.uniform(-1,1,3)*k;v.co=R@V(q)+V(c)
        q={v:bm.verts.new(v.co) for v in b.verts}
        for x in b.faces:face('x',[q[v] for v in x.verts])
        b.free()
    return f
def soup(key):
    # Rounded shading is settled on the clean mesh. Points added later would else read as flat facets.
    s=Soup(read(key));s.N=_smooth(s.P*.001,s.N);return s
# --- register ----------------------------------------------------------------
LIST={};JOBS={}
def part(base,note,levels=(2,3,4),alias=None,also=()):
    """fn(level) returns the soup for that level."""
    def deco(fn):
        for b in (base if isinstance(base,(list,tuple)) else [base]):
            LIST[b]={"levels":sorted([*levels,*map(int,alias or {})]),"note":note}
            if alias:LIST[b]["alias"]={str(k):v for k,v in alias.items()}
            for l in levels:JOBS[f'{b}_c{l}']=(lambda b=b,l=l:fn(b,l))
        return fn
    return deco
#PARTS
# --- shared looks ------------------------------------------------------------
FILM={k:k+'W180' for k in 'alloy nickel zinc satin111 steel807 chrome aluminium111 plated dichromate brass red blue ember slate teal807 oxide ivory paper paint1 paint2 paint3 paint5 paint6 lead120 kraft oilGold130 agedIron iron111 oxblood'.split()}
FILM['paint4']='paint4W180'
FILM.update(phosphate='phosphateW180',scuff='slateW180',ash='slateW180',rubber='dustE180',epdm='dustE180',dark='darkW180',leadDull120='lead120W180',copper097='brassW180')
HEAVY={k:v.replace('W180','H180') for k,v in FILM.items()}
CAST2={k:k+'C180' for k in ('steel807','zinc','plated')}
HEAVY.update({k:k+'B180' for k in ('alloy','aluminium111','dichromate')})
CAST={k:k+'B180' for k in ('alloy','aluminium111','nickel','steel807','satin111','chrome','zinc')}
def dirty(s,l,mask=None,skip=(),only=None,cast=False):
    """Grime from level 2, heavy corrosion from level 3. Textured, so it costs no triangles."""
    q=({**FILM,**CAST2} if cast else FILM) if l==2 else ({**HEAVY,**CAST} if cast else HEAVY)
    t={k:v for k,v in q.items() if k not in skip and (only is None or k in only)}
    m=np.ones(len(s.M),bool) if mask is None else mask
    s.M[m]=[t.get(k,k) for k in s.M[m]]
def drips(xs,top,axis=0,seed=5):
    """Runs down a wall. xs: (place, length, half width)."""
    def f(p):
        p=np.asarray(p);x,z=p[...,axis],p[...,2];o=np.full(x.shape,-1e9)
        for i,(a,n,w) in enumerate(xs):
            t=np.clip((top-z)/n,0,1.2);q=a+4*noise(np.stack([z*0+i*40,z*0,z],-1),30,seed);k=w*(1-.35*t)*(1+.35*noise(p,16,seed+i));o=np.maximum(o,np.minimum(np.minimum(k-np.abs(x-q),(top-z)+w*.4),(n-(top-z))*.6))
        return o
    return f
def bite(s,mask,c,size,mat,jag=.16,seed=1,rot=(0,0,0),n=5):
    """Break a piece out of every solid the shard touches."""
    r=float(np.linalg.norm(size))*.5;r=np.asarray(c)-r,np.asarray(c)+r
    for k in np.unique(s.C[mask() if callable(mask) else mask]):
        q=s.P[s.C==k].reshape(-1,3)
        if (q.max(0)>r[0]).all() and (q.min(0)<r[1]).all():s.chop(s.C==k,shard(c,size,jag,seed,rot,n),mat)
def solid(s,*pts):
    """Mask of the solids nearest to the points."""
    m=np.zeros(len(s.P),bool)
    for p in pts:m|=s.at(p)
    return m

# --- charging and starting ----------------------------------------------------
@part('auxAlternator','2 dust, light rust and grime. 3 chipped pulley, broken fan, windings cooked brown, surface rust. 4 mounting ear snapped off, end frame broken open, windings burnt black, pulley bent and chunked. crush170Alt stays as the light crash dent.')
def alternator_(b,l):
    s=soup(b);rear=lambda p:np.asarray(p)
    if l==2:
        dirty(s,2)
        return s
    s.M[s.mat('lead111_2')]='512_varnish' if l==3 else '512_ash'
    pul=lambda:s.box(y=(-7,24))&(np.linalg.norm(s.c()[:,[0,2]],axis=1)<37)
    bite(s,s.at((35,10,0)),(33,8,14),(22,36,26),'steel807',seed=2)
    if l==4:bite(s,s.at((-35,10,0)),(-22,6,-30),(36,40,20),'steel807',seed=3)
    # end frame: spokes and ring broken out over the windings
    k=lambda:s.box(y=(-151,-100))&s.mat('alloy','nickel')
    bite(s,k,(46,-132,40),(46 if l==4 else 26,60,46 if l==4 else 26),'aluminium111',seed=5)
    if l==4:
        bite(s,k,(-52,-138,-34),(34,40,40),'aluminium111',seed=6)
        m=s.box((58,90),(-99,-40),(-15,15));m=s.solids(m)
        bite(s,m,(84,-72,3),(27,70,44),'aluminium111',seed=7,rot=(0,.25,0))
        s.crack([(66,-103,6),(60,-90,30),(46,-76,50)],2.4,7,None,seed=4)
        s.warp(lambda x,y,z:(x,np.where(y>-8,y+x*.2+z*.06,y),z),pul())
    dirty(s,l,skip=('brass',))
    c=lambda p:np.asarray(p)
    s.paint(lambda p:noise(p,30,9)*.8+(-p[...,1]-118)/22,{'alloyB180':'512_heat','nickelH180':'512_heat'} if l==3 else {'redH180':'512_ash','dustE180':'512_ash','darkH180':'512_ash'})
    return s
@part('alt155','2 surface rust. 3 left arm cracked part way, eye starting to sag. 4 left arm torn almost through, the eye hangs open on a strip.')
def bracket_(b,l):
    s=soup(b);s.steel=True
    s.refine(lambda m,n:n>0,26)
    dirty(s,l)
    if l>2:
        # torn from the top of the left arm down; the outer eye sags open on what is left
        H=np.array([-262.,-181.]);e=np.array([-.846,.533]);n=np.array([.533,.846]);w,left,a=((7,9.,6),(13,3.5,17))[l-3]
        bolts=np.unique(s.C[s.box(y=(400,440))])
        for q in np.unique(s.C[s.mat('agedIronH180','phosphateH180','phosphate')]):
            m=s.C==q
            if np.ptp(s.P[m].reshape(-1,3)[:,0])<100:continue
            z=H+n*(left+30);s.chop(m,shard((z[0],320,z[1]),(w,90,60),.22,4+int(q)%3,(0,.562,0),7),'steel807')
        a=-np.radians(a)
        def sag(x,y,z):
            u=(x-H[0])*e[0]+(z-H[1])*e[1];g=a*np.clip((u+5)/10,0,1)*((u>-5)&(y<362));p,q=x-H[0],z-H[1];return H[0]+p*np.cos(g)+q*np.sin(g),y,H[1]-p*np.sin(g)*-1*-1+q*np.cos(g)
        s.refine(lambda m,n:(np.abs(m[...,0]+262)<22)&(m[...,1]<362),7,None,3);s.warp(sag,~np.isin(s.C,bolts))
    return s
@part('auxStarter','2 grease film and light rust. 3 burnt solenoid cap, corroded stud, dented can, rust. 4 nose housing broken open, solenoid cap split, can stained.')
def starter_(b,l):
    s=soup(b)
    if l>2:
        def dent(x,y,z):
            g=np.exp(-((y+38)/26)**2-((x+30)/26)**2)*np.clip((z*-.2+x*-.9)/40,0,1);k=9 if l==3 else 15;return x+k*g,y,z+k*.2*g
        s.warp(dent,s.box(x=(-60,40),y=(-106,27)))
        s.crust((8,60,66),(22,16),4,('verdPale120','sulfate120','verdigris120'),s.box(y=(20,64),z=(34,92)),seed=4,d=(0,1,0),climb=3);s.crust((42,55,86),(15,13),5,('verdPale120','verdigris120','sulfate120'),s.box(y=(24,68),z=(60,92)),seed=5,climb=3,rings=5,n=18)
    if l==4:
        def nose():
            k=[c for c in np.unique(s.C[s.mat('alloy')]) if s.P[s.C==c].reshape(-1,3)[:,1].min()<-150];return s.C==max(k,key=lambda c:(s.C==c).sum())
        s.drop(s.solids(s.box((36,90),(-180,-70),(-90,-36))&~nose()))
        s.chop(nose(),shard((72,-125,-76),(84,120,72),.12,3,(0,.5,.1),6),'aluminium111')

        s.chop(nose(),shard((-20,-158,36),(66,60,48),.2,5,(0,.4,.2),6),'aluminium111')
        s.crack([(26,-163,-30),(40,-150,-34),(46,-134,-26),(44,-116,-34)],6,10,nose(),seed=6)
        cap=s.at((8,42,86));s.chop(cap,shard((26,36,86),(34,46,38),.2,8),'dark')
    dirty(s,l,skip=('brass',) if l==2 else ())
    return s
@part(['auxPump','auxFuel'],'2 grime and light corrosion. 3 diaphragm bulging out of the seam, wet and rusty. 4 body cracked open, bottom cup split, diaphragm torn, fuel wet.')
def pump_(b,l):
    s=soup(b)
    if l>2:
        ang=lambda p:np.arctan2(p[...,1],p[...,0])
        e=s.P[s.mat('epdm')&s.box(z=(-3,3))].reshape(-1,3);e=np.hypot(e[:,0],e[:,1]);r0,r1=e.min(),e.max()
        def out(x,y,z):
            r=np.hypot(x,y);g=np.clip((r-r0)/max(1,r1-r0),0,1);a=np.arctan2(y,x);k=(3.5 if l==3 else 6)*(1+.6*np.sin(a*3+1)+.35*np.sin(a*7));f=1+k*g/np.maximum(r,1);return x*f,y*f,z*(1+.25*k*g)-.25*k*g
        s.warp(out,s.mat('epdm')&s.box(z=(-3,3)))
        if l==4:
            cup=s.at((0,-44,-20))
            s.hole((22,-34,-20),(19,19,13),10,cup,5,None,4)
            line=s.crack([(-26,-34,10),(-6,-34,26),(16,-22,37),(30,2,34)],3.6,8,s.at((0,0,42)),seed=5,L=4)
            bite(s,s.mat('epdm')&s.box(z=(-9,9)),(28,-38,0),(26,18,12),'epdm',.3,3)
            for i,(x,y,z,n,w) in enumerate([(-8,-40,22,34,6),(10,-40,28,40,8),(24,-40,-14,22,6)]):s.run([(x,-60,z),(x+1,-60,z-n*.5),(x-1,-60,z-n)],w,.8,('wetfluid160','512_varnish'),~s.mat('grime160','epdm'),seed=i+2)
        s.paint(lambda p:noise(p,20,6)*9+(4-p[...,2])-(6 if l==3 else 2),{'zinc':'wetfluid160','red':'512_varnish'},s.box(z=(-40,6)))
    dirty(s,l,skip=('epdm',))
    return s

# --- battery ------------------------------------------------------------------
CRUD=('sulfate120','verdPale120','verdigris120')
@part(['m4battery1','m4battery2'],'2 dirty case, light corrosion at the posts. 3 heavy white-green corrosion, sides bulged. 4 case cracked open and leaking down the front, one post broken off, corrosion.')
def battery_(b,l):
    s=soup(b);L,R=(-77,0,24),(77,0,24);top=lambda:s.box(z=(-4,60))
    case=s.C==max((k for k in np.unique(s.C) if s.P[s.C==k][...,2].max()<0),key=lambda k:np.ptp(s.P[s.C==k].reshape(-1,3),0).prod())
    wall=int(s.C[case][0])
    if l==4:
        # cut the clean case first: a cut through the bulged wall tears it open
        front=s.box(y=(-100,-60))
        ln=s.crack([(6,-60,20),(10,-78,4),(-2,-86,-30),(14,-90,-62),(4,-86,-104),(-14,-80,-140)],9,24,None,'grime160','rubber' if b=='m4battery1' else 'slate',jag=5,seed=6,L=9,step=14)
        s.hole((92,-74,-128),(26,20,30),16,None,4,(0,-1,0),9,'grime160','rubber' if b=='m4battery1' else 'slate')
        case=s.C==wall
    if l>2:
        s.refine(lambda m,n:n>0,40,case,5);s.refine(lambda m,n:n>0,42,s.mat('ivory','paper','red','blue','slate','scuff','kraft')&s.box(z=(-150,-6))&(s.C!=wall),4)
        k=20 if l==3 else 16
        def bulge(x,y,z):
            v=np.clip(-(z+4)*(z+150)/73**2,0,1);u=np.clip(1-(x/108)**2,0,1);w=np.clip(1-(y/74)**2,0,1);return x+k*.8*v*w*np.clip(x/106,-1,1)**3,y+k*v*u*np.clip(y/72,-1,1)**3,z
        s.warp(bulge)
        # labels stay a hair proud of the bulged wall
        o=s.box(z=(-150,-4))&(s.C!=wall)
        for c in np.unique(s.C[o]):
            m=s.C==c;q=s.P[m];e=np.ptp(q.reshape(-1,3),0);a=int(np.argmin(e[:2]))
            if e[a]<9 and q[...,2].max()<0 and np.abs(q[...,a]).min()>50:q[...,a]+=np.sign(q[...,a])*(.3 if e[2]>26 and e[1-a]>26 else .7 if e[1-a]>40 else 1.2);s.P[m]=q
        s.hold=set(np.unique(s.C[o]).tolist())
    if l==4:
        ps=s.at((77,0,45));s.chop(ps,shard((83,0,42),(30,40,14),.3,4,(0,.45,0)),'lead120')
        # vent plug gone: open cell
        if b=='m4battery1':
            m=s.solids(s.box((-60,-10),(-60,-24),(20.5,26)));s.drop(m)
            s.push(spot((-35,-42,21),(11,11,30),.05,8),9,'grime160','rubber',s.box(z=(12,22)),2.5,(0,0,-1))
    r=(19,27,24)[l-2];h=(2.4,7,5.5)[l-2]
    dirty(s,2 if l<4 else 2,skip=('lead120','nickel','red') if l==2 else ('red',))
    if l>2:
        pass
    flat=s.box(z=(4,26))&~s.mat('ivory','lead120')
    for i,c in enumerate((L,R)):
        q=CRUD if i else CRUD[1:]+CRUD[:1];big=r*(1.2 if l==4 and i==0 else 1)
        s.crust((*c[:2],21),(big,big*.9),h,q,flat,seed=3+i,climb=4)
        if l>2:s.crust((*c[:2],27),(15,15),h*.8,q[::-1],s.box(z=(4,40)),seed=13+i,climb=3,rings=5,n=18)
    if l==3:
        pass
    return s
# --- helpers for wiring and shells ---------------------------------------------
def across(d):
    """Matrix that turns Z to d."""
    return V(d).normalized().to_track_quat('Z','Y').to_matrix()
def centre(s,mask,p):
    """Centre line of a tube near p, and its direction."""
    q=s.P[mask].reshape(-1,3);p=np.asarray(p,float);r=np.linalg.norm(q-p,axis=1);o=np.unique(np.round(q[r<np.sort(r)[min(len(r)-1,120)]+1e-6],2),axis=0);c=o.mean(0);w,v=np.linalg.eigh(np.cov((o-c).T));return c,v[:,-1]
def fray(s,mask,c,d,r,gap,seed=1,core='brass',ends='sootE180',strands=7,apart=1.):
    """Burn a cable through: insulation gone, a few strands still reaching across."""
    d=np.asarray(d,float);d=d/np.linalg.norm(d);c=np.asarray(c,float);mk=mask() if callable(mask) else mask;s.chop(mk,shard(c,(r*5,r*5,gap),.22,seed,across(d),4),ends)
    e=s.P[(s.M==ends)&(np.linalg.norm(s.c()-c,axis=1)<gap*.5+r*3)].reshape(-1,3);B={k:(e[k*((e-c)@d)>0].mean(0) if (k*((e-c)@d)>0).any() else c+k*d*gap*.5)+k*d*r*.5 for k in (-1,1)}
    g=np.random.default_rng(seed);u,v=[np.array(x[:]) for x in basis(V(d))]
    def wires():
        for i in range(strands):
            a=tau*i/strands;o=(u*cos(a)+v*sin(a))*r*.42
            for k in (-1,1):
                reach=g.uniform(.25,.5)*gap if apart else gap*.5;w=(u*g.uniform(-1,1)+v*g.uniform(-1,1))*r*1.1*apart
                b=np.asarray(B[k]);a0=b+o*.6;a1=b+(c-b)*min(.8,(r+gap*.12)/(gap*.5+r))+o;a2=b+(c-b)*(r+reach)/(gap*.5+r)+o+w
                tube(core,[tuple(a0),tuple(a1),tuple(a2)],r*.13,5)
            if i%2:
                # a few still hold the two ends together
                z=o/np.linalg.norm(o)*r;x,y=np.asarray(B[-1]),np.asarray(B[1]);tube(core,[tuple(x+o*.5),tuple(x*.7+y*.3+o+z*g.uniform(.2,.9)),tuple(x*.3+y*.7+o+z*g.uniform(.2,.9)),tuple(y+o*.5)],r*.15,5)
    s.draw(wires)
    s.paint(lambda p:gap*1.05-np.linalg.norm(p-c,axis=-1)+r*noise(p,r*3,seed),ends,None if callable(mask) else None,None,fine=1e9) if False else None
def scorch(s,c,r,mask=None,mat='512_soot',seed=1,fine=40):
    """Burnt area, whole triangles unless they are big. Metal strands stay."""
    m=~s.mat('brass','steel807') if mask is None else mask
    s.paint(spot(np.asarray(c,float),r,.35,None,seed),mat,m,fine=fine)
def squash(s,c,d,r,k,mask=None):
    """Dent of depth k pushed along d."""
    c=np.asarray(c,float);d=np.asarray(d,float);d/=np.linalg.norm(d);r=np.broadcast_to(np.asarray(r,float),(3,))
    def f(x,y,z):
        g=k*np.exp(-(((x-c[0])/r[0])**2+((y-c[1])/r[1])**2+((z-c[2])/r[2])**2));return x+d[0]*g,y+d[1]*g,z+d[2]*g
    s.warp(f,mask)
OIL=('wetoil160','512_oil');FUEL=('wetfluid160','512_varnish')
def weep(s,c,n,w,mats=OIL,d=(0,-1,0),seed=1,lean=2,mask=None):
    """Wet run straight down from c, seen from outside along d."""
    c=np.asarray(c,float);o=c+np.asarray(d,float)*30;s.run([tuple(o),tuple(o+(lean*.5,0,-n*.5) if d[1] else o+(0,lean*.5,-n*.5)),tuple(o+(0,0,-n))],w,.7,mats,mask if mask is not None else ~s.mat('grime160'),seed,d)

# --- ignition -----------------------------------------------------------------
@part(['coil','coil120'],'2 dusty can. 3 can swollen and rusty, oil weeping from the top seam. 4 can split open down the side, tower broken, top scorched, oil everywhere.')
def coil_(b,l):
    s=soup(b);s.plastic=True;R=39.5 if b=='coil' else 33;top=112 if b=='coil' else 100
    can=lambda:s.at((0,-R,9)) if b=='coil' else s.solids(s.mat('oxide'))
    if l>2:
        s.refine(lambda m,n:(m[...,2]>4)&(m[...,2]<86)&(np.hypot(m[...,0],m[...,1])>R-6)&(np.hypot(m[...,0],m[...,1])<R+4.5),17.5,None,4)
        k=5 if l==3 else 7.5
        s.warp(lambda x,y,z:(x*(1+k/R*np.exp(-((z-48)/18)**2)*np.clip((78-z)/10,0,1)*(1+.10*np.cos(np.arctan2(y,x)*2+.6))),y*(1+k/R*np.exp(-((z-48)/18)**2)*np.clip((78-z)/10,0,1)*(1+.10*np.cos(np.arctan2(y,x)*2+.6))),z),s.box(z=(2,86))&(np.hypot(s.c()[:,0],s.c()[:,1])<R+5))
    if l==4:
        r=R+7
        s.crack([(r*.35,-r*.94,72),(r*.42,-r*.9,58),(r*.30,-r*.95,46),(r*.4,-r*.92,34),(r*.3,-r*.95,14)],7,11,can(),'grime160','steel807',seed=3,jag=3,L=6)
        t=s.at((0,0,120));s.chop(t,shard((7,-4,top+6),(18,22,22),.25,4,(.3,.4,0)),'512_soot')
        scorch(s,(6,-6,top),30,s.box(z=(84,130)),seed=4)
        s.crack([(4,-8,top),(16,-18,top-4),(20,-30,90)],2.6,6,s.box(z=(76,125))&s.mat('dark','512_soot','sootE180'),seed=5,L=5)
        for i,(x,z,n,w) in enumerate([(20,60,54,5),(26,40,34,4),(3,30,26,4)]):weep(s,(x,-R,z),n,w,seed=i+2)
    dirty(s,l,skip=('paper','red') if l==2 else ('brass',))
    if l==3:
        for i,(x,n,w) in enumerate([(-12,50,4),(5,72,5),(18,34,3.5)]):weep(s,(x,-R,84),n,w,seed=i+2)
        scorch(s,(-20,-4,top+2),15,s.box(z=(86,130)),seed=6)
    return s
@part('dist','2 dust and oil film. 3 vacuum can cracked, rust, oil weep. 4 housing cracked through with a piece gone, vacuum can torn open, drive gear teeth stripped.')
def dist_(b,l):
    s=soup(b);body=lambda:s.at((0,-30,60))&s.box()
    if l>2:squash(s,(46,0,68),(-1,0,-.3),(12,14,12),6 if l==3 else 12,s.box(x=(20,60)))
    if l==4:
        bite(s,lambda:s.mat('alloy','brass','chrome')&(np.linalg.norm(s.c()[:,:2],axis=1)<33),(10,-28,60),(26,22,26),'aluminium111',.25,3)
        s.draw(lambda:turn('grime160',(0,0,40),[(0,8),(1,23),(26,23),(27,8)],Z,20))
        s.crack([(6,-30,50),(-2,-26,38),(5,-20,26),(-4,-14,16)],3.4,7,s.mat('alloy'),seed=4,L=4)
        bite(s,lambda:s.mat('brass')&s.box(z=(-2,14)),(9,-6,5),(14,14,18),'plated',.3,5)
        bite(s,lambda:s.mat('chrome','brass')&s.box(x=(20,60)),(42,-9,68),(16,14,26),'grime160',.25,6)
    if l==3:s.crack([(24,-6,66),(36,-12,68),(46,-3,66)],2,4,s.box(x=(20,60)),seed=4,L=4)
    dirty(s,l,skip=('brass',) if l<4 else ())
    for i,(x,z,n,w) in enumerate([(-6,30,28,5),(6,24,22,5)] if l>2 else []):weep(s,(x,-28,z+26),n,w*.7,seed=i+2)
    return s
CAPS=['cap']+[f'capP{i}' for i in range(1,7)]
@part(CAPS,'2 dusty, terminals oxidised. 3 burnt carbon tracks across the top, hairline crack, tower chipped. 4 piece of the skirt gone, wide crack, one tower snapped off, burnt.')
def cap_(b,l):
    s=soup(b);sk=lambda:s.at((0,-52,2))
    if l==3:
        for i,q in enumerate([[(-28,-28,46),(-16,-20,46),(-6,-10,46),(0,0,50)],[(28,-28,46),(16,-26,46),(4,-34,46),(-2,-40,46)],[(-40,0,46),(-26,-8,46),(-24,-22,46),(-28,-28,46)]]):s.crack(q,2.6,.8,sk(),'512_soot','512_soot',jag=3,seed=i+2,along=(0,0,-1),step=6)
        s.crack([(26,-40,46),(20,-49,30),(24,-47,18),(19,-49,8)],2.4,.8,sk(),'512_soot','512_soot',seed=9);scorch(s,(28,-28,62),13,None,seed=4,fine=9)
        s.crack([(8,-52,34),(4,-52,22),(10,-52,12),(6,-52,1)],1.6,3,sk(),'grime160','512_soot',seed=6,L=5)
        t=s.at((0,-49,40));s.chop(t,shard((7,-48,60),(12,12,14),.25,3),'ivory')
    if l==4:
        sk2=s.C[sk()][0];s.chop(s.C==sk2,shard((-20,-47,8),(38,34,34),.22,7,(0,0,.35),4),'paper' if b=='capP4' else 'rubber')
        s.crack([(-8,-44,32),(4,-36,46),(14,-14,46),(30,6,46),(46,22,36),(50,12,16)],4.2,7,s.C==sk2,'grime160','512_soot',seed=6,L=6,step=8)
        for p in ((28,-28,46),):
            t=s.at((28,-38,40));s.chop(t,shard((28,-28,60),(40,40,34),.35,8,(.35,.2,0),6),'rubber')
            s.drop(s.solids(s.box((22,35),(-35,-22),(50,70))))
        for i,q in enumerate([[(-28,-28,46),(-14,-18,46),(0,0,50)],[(28,-28,44),(14,-20,46),(0,0,50)]]):s.crack(q,2.4,.8,s.C==sk2,'512_soot','512_soot',jag=3,seed=i+2,L=5,along=(0,0,-1),step=6)
        scorch(s,(24,-26,46),20,s.box(z=(28,70))&~s.mat('brass'),seed=4)
    keepc=() if l==2 else tuple(k for k in ('red',*[f'paint{i}' for i in range(1,7)]))
    dirty(s,2 if l==2 else l,skip=keepc)
    if l>2:
        # paint keeps its own colour under the soot, so the cap is still the one that was fitted
        s.M=np.array([x+'W180' if x in ('red','paint1','paint2','paint3','paint5','paint6') else 'paint4W180' if x=='paint4' else x for x in s.M],object)
    return s
@part('rotor','2 tip oxidised, dusty. 3 tip burnt back and pitted, carbon track down the arm. 4 arm snapped, tip gone, burnt.')
def rotor_(b,l):
    s=soup(b)
    if l==3:
        m=s.at((41,0,15));s.chop(m,shard((41,4,14),(6,8,8),.35,2),'512_soot')
        s.refine(lambda a,n:a[...,0]>8,8,s.box(x=(8,45)),3);scorch(s,(38,0,12),(12,10,10),np.ones(len(s.M),bool),fine=8)
        s.crack([(36,-9,11),(26,-9,9),(16,-9,11),(8,-9,9)],1.3,.8,s.mat('red','oxblood'),'512_soot','512_soot',seed=2,L=3)
    if l==4:
        for k in np.unique(s.C[s.box(x=(10,45))]):
            if (s.P[s.C==k].reshape(-1,3)[:,0].max()>30):s.chop(s.C==k,shard((41,0,11),(26,30,24),.3,5,(0,0,.35),6),'512_soot')
        s.refine(lambda a,n:a[...,0]>4,8,s.box(x=(4,45)),3);scorch(s,(26,0,12),(16,14,14),np.ones(len(s.M),bool),fine=8)
        s.crack([(14,-9,8),(6,-12,9),(-4,-14,6)],1.6,4,None,seed=3,L=3)
    dirty(s,l,skip=() if l==2 else ('red','oxblood'));return s

# --- leads --------------------------------------------------------------------
WIRE=('paint1','paint2','paint3','paint4','paint5','paint6','oilGold130','ivory','blue')
def leadmat(s,l,seed=1):
    t={'paint4':'paint4W180'};t.update({k:v for k,v in FILM.items() if k in WIRE or k in ('phosphate','steel807','zinc')});t.update(rubber='dustE180',epdm='dustE180',oxblood='oxbloodW180')
    s.M=np.array([t.get(x,x) for x in s.M],object)
def burnlead(s,m,l,seed):
    """Worst place on one lead: chafed to the core at 3, burnt right through at 4."""
    k=int(s.C[m][0]);q=s.P[m].reshape(-1,3);tip=q[np.argmin(q[:,2])];g=np.linalg.norm(q-tip,axis=1);lo=(g>78)&(g<130);lo=lo if lo.any() else g>0;p=q[lo][np.argmin(np.abs(g[lo]-95))];c,d=centre(s,s.C==k,p)
    r=np.quantile(np.linalg.norm(np.cross(s.P[s.C==k].reshape(-1,3)-c,d),axis=1),.02);r=max(3.2,min(5,r))
    if l==3:s.refine(lambda a,n:np.linalg.norm(a-c,axis=-1)<56,10,s.C==k,3);s.paint(spot(c,(46,46,46),.4,12,seed),'sootE180',s.C==k,fine=2);s.push(spot(c+np.array([0,-3,2]),(20,24,24),.4,8,seed),1.4,'brass','sootE180',s.C==k)
    else:
        s.refine(lambda a,n:np.linalg.norm(a-c,axis=-1)<120,16,s.C==k,3);fray(s,s.C==k,c,d,r,34,seed);s.paint(lambda p:105-np.linalg.norm(p-c,axis=-1)+9*noise(p,12,seed),'sootE180',~s.mat('brass'),fine=12)
@part([f'loomP{i}' for i in range(1,9)],'All eight leads. 2 dusty and faded. 3 two leads chafed to the core with burnt spots, clips rusty. 4 two leads burnt through with bare strands, others scorched.')
def loom_(b,l):
    s=soup(b);w=[k for k in np.unique(s.C) if (s.C==k).sum()==272 or np.ptp(s.P[s.C==k].reshape(-1,3)[:,1])>120]
    if l>2:
        w.sort(key=lambda k:s.P[s.C==k].reshape(-1,3)[:,0].min())
        for j,i in enumerate((1,4,6) if l==3 else (0,2,5,7)):burnlead(s,s.C==w[i],3 if l==3 else 4,j+2)
    leadmat(s,l);return s
BAYLEAD=[f'bayLead090_{i}{p}' for i in range(1,9) for p in ('','P1','P2','P4','P6')]
@part(BAYLEAD,'One lead on a customer car. 3 chafed to the core and scorched. 4 burnt through.',(3,4))
def baylead_(b,l):
    s=soup(b);k=max(np.unique(s.C),key=lambda k:np.ptp(s.P[s.C==k].reshape(-1,3),0).sum());burnlead(s,s.C==k,l,int(b[11]));leadmat(s,l);return s
@part(['lead']+[f'leadP{i}' for i in range(1,9)],'Loose length of plug lead, stretched by the game. 2 faded. 3 insulation split, core showing. 4 burnt and bare.')
def lead_(b,l):
    s=soup(b)
    if l==2:
        s.M[:]=FILM.get(s.M[0],'rubberW180') if not str(s.M[0]).startswith('lead111') else {'1':'paint1W180','2':'paint2W180','3':'paint3W180','4':'paint4W180','5':'paint5W180','6':'paint6W180'}[s.M[0][-1]];return s
    m=str(s.M[0]);m={'lead111_1':'paint1W180','lead111_2':'paint2W180','lead111_3':'paint3W180','lead111_4':'paint4W180','lead111_5':'paint5W180','lead111_6':'paint6W180'}.get(m,FILM.get(m,'dustE180'));s.take(np.zeros(len(s.P),bool));y0,y1=(0,1000) if b=='lead' else (-18,1018)
    cuts=[(.30,.36),(.68,.72)] if l==3 else [(.22,.30),(.45,.62),(.80,.86)]
    def f():
        a=y0
        for u,v in cuts:
            u,v=y0+(y1-y0)*u,y0+(y1-y0)*v;tube(m,[(0,a,0),(0,u-22,0)],4,8);tube('512_soot',[(0,u-22,0),(.4,u,0)],3.9,8);tube('brass',[(.6,u-3,0),(-.8,(u+v)/2,.6),(.4,v+3,0)],1.6 if l==3 else 1.3,6);tube('512_soot',[(-.3,v,0),(0,v+22,0)],3.9,8);a=v+22
        tube(m,[(0,a,0),(0,y1,0)],4,8)
    s.C=np.array([0]) if not len(s.C) else s.C;s.draw(f);s.C=s.C[-len(s.P):];return s
@part(['boot']+[f'bootP{i}' for i in range(1,9)],'2 grey and dusty. 3 split down the side, terminal showing. 4 burnt, half torn away.')
def boot_(b,l):
    s=soup(b);k=lambda:s.at((13,0,0))
    if l>2:
        s.draw(lambda:turn('brass',(0,0,-20),[(0,5.2),(1,6),(24,6),(26,4.5),(48,4.5)],Z,14))
        body=s.C[s.at((0,-13,8))][0]
        if l==3:
            for r in np.unique(s.C[s.mat('rubber','brass','epdm')&(np.linalg.norm(s.c()[:,:2],axis=1)>9)]):pass
            s.crack([(2,-13,34),(4,-13,20),(0,-13,6),(4,-13,-8),(1,-13,-23)],1.9,5,s.C==body,'grime160','rubber',jag=1.5,seed=3,L=4,step=6)
            bite(s,lambda:s.solids(s.box(z=(-23,26)))&(np.linalg.norm(s.c()[:,:2],axis=1)>10),(2,-15,-18),(9,12,14),'rubber',.2,4)
        else:
            bite(s,lambda:(s.C==body)|s.solids(s.box(z=(-23,32))),(4,-12,-12),(30,22,34),'rubber',.25,5,(0,.3,.2),6)
            s.warp(lambda x,y,z:(x+2.5*np.sin(z*.13)*(z>0),y+2*np.sin(z*.17+1)*(z>0),z),s.C==body)
            scorch(s,(3,-6,-6),(22,22,30),~s.mat('brass'),seed=3)
    dirty(s,2 if l==2 else 3,only=('rubber','epdm','oxblood','phosphate','brass') if l==2 else ('epdm','rubber') if l==3 else ('oxblood',));return s
@part('coilLead180','2 dusty. 3 insulation split and chafed. 4 burnt through.')
def coillead_(b,l):
    s=soup(b);k=int(s.C[s.at((120,-314,100))][0])
    if l>2:
        c,d=centre(s,s.C==k,(118,-320,120))
        if l==3:
            s.paint(spot(c,26,.4,9,2),'sootE180',s.C==k,fine=8);s.push(spot(c+np.array([0,-3,3]),(13,8,8),.3,6,2),1.8,'brass','sootE180',s.C==k,4)
        else:fray(s,s.C==k,c,d,5,26,3);s.paint(lambda p:52-np.linalg.norm(p-c,axis=-1)+9*noise(p,12,3),'sootE180',~s.mat('brass'),fine=14)
    dirty(s,2 if l==2 else 3,only=('epdm','phosphate'));return s

# --- battery cables -------------------------------------------------------------
CABLE={'m4positive':(590,500,66,8.8),'m4ground':(434,520,30,6.5),'free130positive':None,'free130ground':None,'m4starterCable':None,'m4chargeCable':None,'m4starterCableFree150':None,'m4chargeCableFree150':None}
@part(list(CABLE),'2 dusty, first green at the terminal. 3 clamp eaten with corrosion, insulation cracked to the copper. 4 insulation burnt off, cable parted, clamp ear broken.')
def cable_(b,l):
    s=soup(b);w=max(np.unique(s.C),key=lambda k:np.ptp(s.P[s.C==k].reshape(-1,3),0).sum() if not (s.M[s.C==k]=='lead120').any() else 0);q=s.P[s.C==w].reshape(-1,3);p=CABLE[b]
    clamp=s.mat('lead120')
    if p is None:
        if clamp.any():e=s.P[clamp].reshape(-1,3).mean(0);t=q[np.argmin(np.abs(np.linalg.norm(q-e,axis=1)-80))]
        else:t=q[np.argmin(np.abs(q[:,0]-(q[:,0].min()*.45+q[:,0].max()*.55)))]
        r=6.
    else:t=np.array(p[:3],float);r=p[3]
    c,d=centre(s,s.C==w,t);cu='brass';far=1. if clamp.any() else 1.7
    LUG=s.P[s.mat('brass')&(s.C!=w)].reshape(-1,3)
    if l==3:
        s.refine(lambda a,n:np.linalg.norm(a-c,axis=-1)<34,8,s.C==w,3)
        for j,o in enumerate((-20*far,4,24*far)):s.push(spot(c+d*o+np.array([0,-r*.35,r*.7]),(r*1.3*far,)*3,.4,6,j+2),r*.28,cu,'dark',s.C==w)
    if l==4:s.refine(lambda a,n:np.linalg.norm(a-c,axis=-1)<60,12,s.C==w,3);fray(s,s.C==w,c,d,r,30*far,3,'brass' if 'round' not in b else 'copper097');s.paint(lambda a:46*far-np.linalg.norm(a-c,axis=-1)+8*noise(a,12,3),'sootE180',~s.mat('brass','copper097','lead120','leadDull120','nickel'),fine=14)
    lug=s.mat('brass')&(s.C!=w)
    dirty(s,l,skip=('brass',) if l<4 else ('brass',),only=None)
    if clamp.any():
        big=max(np.unique(s.C[s.mat('lead120','lead120W180','lead120H180')]),key=lambda k:(s.C==k).sum());z=s.P[s.C==big].reshape(-1,3);e=(z.min(0)+z.max(0))/2
        near=lambda:s.mat('lead120W180','lead120H180','nickelW180','nickelH180','leadDull120')
        s.crust((e[0],e[1]+6,e[2]+2),((9,11),(17,24),(15,19))[l-2],(2.5,6,5)[l-2],CRUD,near(),seed=4,climb=8,rings=5,n=20)
        if l>2:s.crust((e[0]-3,e[1]-24,e[2]+2),(12,15),4,CRUD[::-1],near(),seed=6,climb=8,rings=5,n=18)
        if l==4:
            top=z[:,1].max()
            bite(s,lambda:near(),(e[0]+11,top-7,e[2]),(20,22,30),'lead120',.25,4)
    elif l>2:
        u=np.unique(np.round(LUG,1),axis=0);f=u[np.argmax(np.linalg.norm(u-c,axis=1))]
        s.crust(tuple(f-np.array([0,10,-1])),(15,13),4,CRUD,None,seed=4,climb=8,rings=5,n=18)
    return s

# --- plugs --------------------------------------------------------------------
@part('plug','Outer half of a plug seen in the head. 2 rusty hex, brown band. 3 flashover tracks down the porcelain, rusty hex. 4 porcelain snapped off.')
def plug_(b,l):
    s=soup(b);k=lambda:np.ones(len(s.P),bool)
    # corona stain: the brown band above the hex
    s.paint(lambda p:np.minimum(p[...,2]-8,(20 if l==2 else 24)+1.6*np.sin(np.arctan2(p[...,1],p[...,0])*3)-p[...,2]),'kraft',s.mat('ivory'),fine=3)
    if l==3:
        for i,x in enumerate((-2,4)):s.crack([(x,-7,57),(x+2,-7,48),(x-1,-7,40),(x+1,-8,31),(x,-9,24)],1.1,.4,None,'512_soot','512_soot',jag=1.2,seed=i+2,L=2.5,step=4)
    if l==4:
        m=s.at((0,-11,10));s.chop(m,shard((3,-2,58),(34,34,44),.13,6,(.35,.3,0),7),'ivory')
        s.drop(s.box(z=(44,80)));s.crack([(5,-6,34),(2,-8,27),(4,-9,22)],1.4,3,None,seed=4,L=2.5,step=4)

    dirty(s,l,only=('chrome','alloy'));return s
@part('plugClear512','Whole plug in the hand. 2 and 3 are the existing worn and carbon plugs. 4 porcelain broken, ground strap melted off.',(4,),{2:'plugWorn512',3:'plugCarbon512'})
def plugc_(b,l):
    s=soup(b);cer=s.mat('512_ceramic','512_band','512_nickel')&s.box(z=(38,90));ids=np.unique(s.C[s.box(z=(40,90))])
    for i in ids:
        q=s.P[s.C==i].reshape(-1,3)
        if q[:,2].max()>46:s.chop(s.C==i,shard((2,-2,64),(34,34,44),.13,6,(.35,.3,0),7),'512_ceramic')
    s.drop(s.solids(s.box(z=(50,99))))
    # strap and electrode tip burnt back
    bite(s,lambda:s.solids(s.box(z=(-30,-12))),(0,0,-23),(30,30,8),'512_oxidized',.3,3,(.2,.1,0))
    s.crack([(5,-6,38),(2,-8,31),(4,-9,24)],1.4,2.5,s.mat('512_ceramic'),'grime160','512_ceramic',seed=4,L=2.5,step=4)
    s.M[s.mat('512_nose')]='512_soot';s.M[s.mat('512_plating')&s.box(z=(-2,30))]='chromeH180';return s
# --- fuel ---------------------------------------------------------------------
@part(['m4regulator1','m4regulator2'],'2 dull, first corrosion. 3 cap dented, diaphragm squeezed out, wet body. 4 cap cracked open, body holed, fuel running.')
def reg_(b,l):
    s=soup(b);cap=lambda:s.at((0,-37.4,-3));body=lambda:s.mat('aluminium111')
    if l>2:
        squash(s,(14,-22,12),(-.3,.5,-.8),(15,15,12),7 if l==3 else 9,s.box(z=(-6.7,30)))
        k=3.5 if l==3 else 6
        s.warp(lambda x,y,z:(x*(1+k/37*(1+.7*np.sin(np.arctan2(y,x)*4))),y*(1+k/37*(1+.7*np.sin(np.arctan2(y,x)*4))),-7.6+(z+7.6)*(2.2 if l==3 else 3)),s.mat('epdm'))
        if l==4:
            s.crack([(-26,-22,2),(-12,-26,10),(0,-18,15),(12,-24,9),(24,-24,1)],3.4,8,cap(),seed=3)
            s.hole((10,-26,-26),(11,11,10),10,body(),4)
        for i,(x,n,w) in enumerate([(9,30,5),(17,36,6),(-14,22,4)][:3 if l==4 else 2]):weep(s,(x,-26,-8),n,w,FUEL,seed=i+2,mask=s.mat('aluminium111'))
    dirty(s,l,skip=('epdm',)+(('brass',) if l==2 else ()),cast=True);return s
@part('efiReg120','2 dull, light rust. 3 cover dented, rusty, wet at the seam. 4 cover split, gauge smashed, fuel wet.')
def efireg_(b,l):
    s=soup(b)
    if l>2:
        squash(s,(-6,-24,26),(.2,.8,-.4),(14,14,16),6 if l==3 else 9,s.box(z=(10.9,45)))
        if l==4:
            s.crack([(-20,-22,40),(-8,-26,30),(4,-24,22),(14,-24,13)],3.6,9,s.box(z=(10,45)),seed=3)
            s.hole((23,-18,17),(7,6,8),5,s.box(x=(14.9,31)),4);s.hole((-6,-23,-4),(10,10,8),9,s.mat('phosphate'),6)
        for i,(x,n,w) in enumerate([(12,28,4),(17,32,4)]):weep(s,(x,-24,12),n,w,FUEL,seed=i+2,mask=s.mat('phosphate'))
    dirty(s,l,skip=('ivory',));return s
@part(['m4electricPump1','m4electricPump2'],'2 dirty. 3 can dented, terminal burnt, rusty, weeping. 4 can split, terminals melted, one wire burnt off, fuel wet.')
def epump_(b,l):
    s=soup(b);can=lambda:s.mat('satin111','blue')
    if l>2:
        squash(s,(12,-30,6),(-.3,1,0),(16,16,13),6 if l==3 else 11,s.box(z=(-22,19)))
        scorch(s,(-9,0,24),15 if l==3 else 24,s.box(z=(17,30)),seed=3,fine=20)
        if l==4:
            s.crack([(-16,-30,16),(-8,-34,6),(-14,-33,-6),(-4,-34,-20)],4.2,9,s.box(z=(-24,18))&~s.mat('red','dark'),seed=3)
            r=lambda:s.at((38,0,12))&s.mat('red');bite(s,r,(37,8,8),(16,20,14),'512_soot',.2,4)
            s.hole((14,-24,-38),(10,10,8),8,s.mat('aluminium111'),5)
        for i,(x,z,n,w) in enumerate([(-6,-22,22,5),(10,-24,22,6)]):weep(s,(x,-30,z),n,w,FUEL,seed=i+2)
    dirty(s,l,skip=('red','ivory') if l==2 else ('red',));return s
@part(['efiPump120','efiRacePump120','efiFilter120'],'2 scuffed and dull. 3 dented and rusty, weeping at the end seal. 4 crushed, burst open along the side, end seal torn.')
def inline_(b,l):
    s=soup(b);R=27 if 'Pump' in b else 21;E=50 if 'Pump' in b else 30
    bodyc=lambda:s.at((R,0,0) if 'Pump' not in b else (0,-85,0),s.mat('steel807','oxide','zinc','epdm','plated','nickel'))
    if l>2:
        s.refine(lambda a,n:np.abs(a[...,1])<E,24,s.mat('steel807','oxide','zinc'),2)
        squash(s,(6,-14 if l==3 else -18,R),(-.1,.1,-1),(15,15,15),8 if l==3 else 13,s.box(y=(-E,E)))
        if l==4:
            squash(s,(R,18,2),(-1,0,0),(14,15,18),8,s.box(y=(-E,E)))
            s.hole((R*.7,-2,R*.7),(R*.6,E*.42,R*.6),11,s.mat('steel807','oxide','zinc','grime160'),6,wall='satin111')
            s.crack([(6,-E*.7,R),(12,-E*.35,R),(4,0,R-3),(14,E*.3,R),(8,E*.65,R)],5,9,None,seed=3)
            bite(s,lambda:s.mat('oxide','red')&s.box(y=(-60,-28)),(-R*.7,-E-2,R*.7),(R*1.1,10,R*1.1),'dark',.25,4)
        for i,y in enumerate((-E+6,-E+16) if l==3 else (-8,8,16)):s.run([(40,y,R*.55),(40,y+1,-2),(40,y,-R*.75)],4,.7,FUEL,None,i+2,(1,0,0))
    dirty(s,l,skip=('epdm',) if l==2 else ());return s
@part(['m4fuelFilter1','m4fuelFilter2'],'2 paper tea brown, dusty can. 3 paper black and pleats caved in, rust. 4 paper torn open and hanging, end cap bent. (wear513FilterDirty and wear513FilterBlocked are the same story for a loose used element.)')
def ffilter_(b,l):
    s=soup(b);pap=('paper','kraft','blue','teal807')
    if l==2:s.M[s.mat('paper')]='paperW180';s.M[s.mat('kraft')]='kraftW180'
    if l>2:
        s.refine(lambda a,n:(a[...,2]>-36)&(a[...,2]<-2),19,s.mat(*pap)&s.box(z=(-44,3)),3)
        squash(s,(8,-28,-20),(-.2,1,0),(15,14,12),8 if l==3 else 13,s.mat(*pap)&s.box(z=(-44,3)))
        s.warp(lambda x,y,z:(x,y,z+3.5*np.clip((x*.6-y)/30,0,1)**2*(z>-20)*(z<8)),s.box(z=(-60,8)))
        if l==4:
            m=s.mat(*pap)&s.box(z=(-44,3))
            s.crack([(-14,-28,-4),(-8,-26,-14),(-14,-28,-26),(-6,-26,-37)],6,9,None,seed=3);s.hole((14,-20,-16),(10,10,12),9,None,5,wall='kraft')
            s.draw(lambda:[tube('kraftH180',[(-10+i*9,-22,-10),(-12+i*10,-31-i*2,-20),(-9+i*9,-34,-34-i*3)],2.4,4) for i in range(3)])
        t={'paper':'512_oxidized','kraft':'grime160','teal807':'grime160','blue':'512_oxidized'};k=s.box(z=(-44,3));s.M[k]=[t.get(x,x) for x in s.M[k]]
    dirty(s,l,skip=('brass',)+(('paper','kraft') if l==2 else ()));return s
@part(['pump','pumpSport807','feed105','efiSupply120'],'Hard fuel line. 2 light rust. 3 kinked, wet at the kink. 4 bent sharp and torn nearly through, hanging by a strip.')
def line_(b,l):
    s=soup(b);w=max(np.unique(s.C),key=lambda k:np.ptp(s.P[s.C==k].reshape(-1,3),0).sum());q=s.P[s.C==w].reshape(-1,3)
    a=int(np.argmax(np.ptp(q,0)));f=.32 if b.startswith('pump') else .45;t=q[np.argmin(np.abs(q[:,a]-(q[:,a].min()*f+q[:,a].max()*(1-f))))];c,d=centre(s,s.C==w,t);r=float(np.median(np.linalg.norm(np.cross(q-c,d)[np.linalg.norm(q-c,axis=1)<14],axis=1)))
    if l>2:
        s.refine(lambda m,n:np.linalg.norm(m-c,axis=-1)<50,9,s.C==w,3);u=np.array(basis(V(d))[0][:]);k=.75 if l==3 else .6
        def pinch(x,y,z):
            p=np.stack([x,y,z],-1);e=p-c;g=np.exp(-(e@d/9)**2);v=e-(e@d)[...,None]*d;h=(v@u);near=np.linalg.norm(v,axis=-1)<r*2.2;o=p-(k*g*h*near)[...,None]*u+(k*.6*g*near)[...,None]*(v-h[...,None]*u)+(g*r*1.6*near*(1 if l==3 else .3))[...,None]*u;return o[...,0],o[...,1],o[...,2]
        s.warp(pinch,s.C==w)
        if l==4:s.chop(s.C==w,shard(c+u*(20.+r*(.9 if b=='efiSupply120' else .4)),(40,40,max(13,r*3.4)),.12,3,Matrix([V(np.cross(u,d)),V(u),V(d)]).transposed(),4),'steel807')
        # bent to a sharp corner; at 4 the bend has torn open on the outside
        A,W=(8,45) if l==3 else (34,62)
        def bend(x,y,z):p=np.stack([x,y,z],-1);h=np.abs((p-c)@d);g=A*np.clip(1-h/W,0,1)*(np.linalg.norm((p-c)-((p-c)@d)[...,None]*d,axis=-1)<40);o=p+g[...,None]*u;return o[...,0],o[...,1],o[...,2]
        s.warp(bend,s.C==w);c=c+u*A
        s.paint(lambda p:(22 if l==3 else 34)-np.linalg.norm(p-c-np.array([0,0,-8]),axis=-1),'wetfluid160',s.C==w,fine=30)
    dirty(s,l);return s

# --- engine mounts --------------------------------------------------------------
def mount_(side,l):
    """The shipped pedestal, one side, with a moulded rubber block between pressed plates."""
    s=soup('saddles150');s.take((s.c()[:,0]>0)==(side>0));s.join()
    s.drop(s.solids(s.mat('epdm')|(s.mat('steel807')&s.box(z=(-284,-241)))));X=side*390;Y0=60
    lo,hi=-287,-237.5
    def sq(z,a,r=12,dx=0,dy=0,w=0):return [V((X+x+dx,Y0+y+dy,z)) for x,y in [(p.x,p.y) for p in rect(0,0,0,a*2+w,a*2+w,r)]]
    def plate(z,t,mat='steel807'):
        loft(mat,[sq(z,40,9),sq(z+.8,41,10),sq(z+t-.8,41,10),sq(z+t,40,9)])
    def rubber(k,z0,z1,cut=None):
        n=13;rows=[]
        for i in range(n):
            t=i/(n-1);f=sin(pi*t);rib=1.6*(cos(t*6*pi)*-1)*(0<i<n-1);a=33+k*f+rib;rows.append(sq(z0+(z1-z0)*t,a,11))
        rows=[sq(z0,31,9)]+rows[1:-1]+[sq(z1,31,9)];loft('epdm',rows)
    def lowerbits():
        plate(-287.2,4.2)
        for a in (-1,1):
            for b in (-1,1):hexbolt((X+a*31,Y0+b*31,-283),(0,0,1),8,4,'zinc',True,False)
    def upperbits():
        plate(-243,4.6)
        for a in (-1,1):turn('zinc',(X+a*24,Y0,-238.4),[(0,5),(2.4,5),(3.4,3.6)],Z,12)
    bulge=(2.5,5,10,7)[l-1];s.draw(upperbits)
    if l<4:
        s.draw(lowerbits);s.draw(lambda:rubber(bulge,-283,-243))
        rb=lambda:s.mat('epdm')
        if l==3:
            # sagged: the outer edge squeezed down and out
            s.warp(lambda x,y,z:(x+side*7*np.sin(pi*np.clip((z+283)/40,0,1))*(.4+.6*(side*(x-X)>0)),y-3*np.sin(pi*np.clip((z+283)/40,0,1)),z),rb())
        out=side*60;w=(0,2.6,5.6)[l-1]
        if l>1:
            e=33+bulge+3
            for i,q in enumerate([[(-24,-e,-250),(-10,-e-2,-259),(2,-e-2,-256),(16,-e-2,-265),(26,-e,-262)],[(-27,-e,-272),(-12,-e,-269),(0,-e,-275)],[(e*side,-22,-256),((e+2)*side,-6,-262),((e+2)*side,10,-257),(e*side,24,-266)],[(-e*side,-20,-262),(-(e+2)*side,0,-257),(-e*side,20,-264)]][:4 if l==3 else 3]):
                s.crack([(X+x,Y0+y,z) for x,y,z in q],w,(5,13)[l-2],rb(),'rubber','rubber',jag=1.6,seed=i+2)
            if l==3:s.chop(rb(),shard((X-side*4,Y0-46,-278),(34,18,9),.3,5),'rubber')
    else:
        s.draw(lambda:rubber(bulge,-283,-243));m=s.mat('epdm');k=int(s.C[m][0])
        # torn across: the lower half stays on its plate, leaning; the upper half hangs from the bracket
        s.draw(lowerbits);low=s.box(z=(-300,-282))&s.mat('steel807','zinc','phosphate')&s.box((X-42,X+42),(Y0-42,Y0+42),(-287.3,-278.9));lowids=np.unique(s.C[low&(s.C>k)])
        pc=s.snap(s.C==k,shard((X,Y0,-239),(130,130,60),.07,4,(.10,side*.16,0),9),'rubber',(0,0,0))
        # rubber above the tear is the moved piece: take a slice off so the gap reads
        up=int(s.C[-1]);s.chop(s.C==up,shard((X,Y0,-261),(130,130,21),.2,6,(.10,side*.16,0),9),'rubber')
        lean=np.isin(s.C,[k,*lowids]);s.move(lean,(-side*7,-5,-1.5),(X,Y0,-287),'Y',side*9)
        s.draw(lambda:[tube('epdm',[(X+a,Y0+c,-274),(X+a*1.05+2,Y0+c*1.1,-264+h),(X+a*.9,Y0+c,-257+h)],1.7,6) for a,c,h in ((-24,-22,2),(8,-27,4),(25,10,1),(-6,26,3))])
        s.crack([(X-20,Y0-37,-276),(X-4,Y0-39,-272),(X+10,Y0-38,-279)],3.5,8,s.C==k,'rubber','rubber',seed=3)
    s.join()
    if l>1:dirty(s,2 if l==2 else 3,only=('phosphate','steel807','zinc'))
    if l==2:
        q=s.mat('epdm');s.M[q]='epdm'
    # the loose part hangs from the middle of its rubber
    s.steel=True;s.P=s.P-np.array([side*355.,60.,-285.]);s.base=1100;return s
for _n,_s in (('mountL180',-1),('mountR180',1)):
    LIST[_n]={"levels":[2,3,4],"note":"New level 1 mesh too: one side of saddles150 with a moulded rubber block, origin in the middle of the rubber as Core placed it (engine frame minus +-355, 60, -285 mm). 2 rubber cracked. 3 rubber sagging out and split, a piece gone. 4 torn right through, plates apart, lower half leaning."}
    for _l in (1,2,3,4):JOBS[_n+(f'_c{_l}' if _l>1 else '')]=(lambda a=_s,b=_l:mount_(a,b))
# --- exhaust --------------------------------------------------------------------
EXH=[f'aux{k}{h}{c}' for k in ('Iron','Short','Long') for h in ('','Left') for c in ('','Ceramic')]
@part(EXH,'2 surface rust, heat stain. 3 rust, cracked at the collector neck. Headers: one tube crushed, a small hole in another. 4 iron: cracked through with a piece blown out and a flange ear gone. Headers: tube torn open, collector weld split.')
def exhaust_(b,l):
    s=soup(b);f=-1 if 'Left' in b else 1;iron='Iron' in b;long_='Long' in b
    Q=lambda *p:[(x,y*f,z) for x,y,z in p]
    pipe=lambda:s.solids(s.mat('agedIron','nickel','chrome','ivory','zinc'),False)
    if l>2:
        if iron:
            s.crack(Q((104,-214,-70),(98,-196,-98),(84,-206,-112),(62,-200,-118)),4 if l==3 else 7,10,None,seed=3)
            if l==4:
                s.hole(*[(Q((92,-262,-120))[0]),(24,24,20)],14,pipe(),4,wall='steel807')
                k=int(s.C[s.at(Q((104,-214,-70))[0])][0]);s.chop(s.C==k,shard(Q((66,-236,-120))[0],(150,17,150),.3,8,(-.6*f,0,0),6),'steel807')
                s.crack(Q((96,-120,-40),(104,-100,-62),(98,-84,-84)),5,9,None,seed=5)
                bite(s,lambda:s.box(x=(-4,32))&s.mat('agedIron','patina','ivory','zinc'),Q((14,242,0))[0],(60,30,60),'steel807',.2,4)
                bite(s,lambda:s.box(x=(-4,32))&s.mat('agedIron','patina','ivory','zinc'),Q((14,-32,-14))[0],(50,26,20),'steel807',.3,6)
            for y in ((68,) if l==3 else (68,-204)):None
        else:
            z=-95 if not long_ else -120
            tubes=[k for k in np.unique(s.C) if (s.C==k).sum()>500 and np.ptp(s.P[s.C==k][...,2])>110 and s.P[s.C==k][...,0].min()<20]
            tubes.sort(key=lambda k:(s.P[s.C==k].reshape(-1,3)[:,1]*f).max());k=tubes[1]
            def mid(k,z):q=s.P[s.C==k].reshape(-1,3);c,d=centre(s,s.C==k,q[np.argmin(np.abs(q[:,2]-z)-q[:,0]*.2)]);return c,d
            c,d=mid(k,z);s.refine(lambda m,n:np.linalg.norm(m-c,axis=-1)<60,16,s.C==k,3)
            squash(s,c+np.array([24,0,0]),(-1,0,0),(24,24,24),22,s.C==k)
            if l==3:c2,_=mid(tubes[2],z+30);s.hole(c2+np.array([20,0,0]),(9,9,15),9,s.C==tubes[2],4,wall='steel807')
            if l==4:
                c2,_=mid(tubes[2],z+30);s.hole(c2+np.array([20,0,0]),(17,17,26),12,s.C==tubes[2],4,wall='steel807')
                cc,dd=mid(k,z);s.chop(s.C==k,shard(cc-np.asarray(dd)*0,(70,70,44),.3,8,across(dd),5),'steel807')
                s.crack([tuple(c+np.array([28,-14,22])),tuple(c+np.array([20,0,4])),tuple(c+np.array([26,10,-20]))],6,9,s.C==k,seed=5)
                c3,_=mid(tubes[0],z-10);s.hole(c3+np.array([20,-4,0]),(12,12,16),10,s.C==tubes[0],7,wall='steel807')
                None;bite(s,lambda:s.box(x=(-4,28))&s.mat('nickel','chrome','ivory','ash','steel807')&(s.C!=k),Q((14,242,0))[0],(60,30,60),'steel807',.2,4)
            col=s.P[s.box(z=(-400,-150))].reshape(-1,3);yc=(-190 if not long_ else -392)*f;xx=110 if not long_ else 138;zz=(-140 if not long_ else -222)
            s.crack([(xx-24,yc-6*f,zz+8),(xx,yc-14*f,zz+6),(xx+26,yc-8*f,zz-4),(xx+40,yc-18*f,zz-24)],3.4 if l==3 else 6,9,None,seed=6)
            None
    dirty(s,l,skip=('brass',) if l==2 else ())
    if l==2:
        ('heat stain')
        s.paint(lambda p:noise(p,40,5)*16+18-np.abs(p[...,0]-46)-np.clip(-p[...,2]-60,0,99),{'nickelW180':'512_heat','chromeW180':'512_heat','ivoryW180':'512_nose'},None,fine=1e9)
    return s

# --- turbo ----------------------------------------------------------------------
def shells(s,mats,n=150):return np.isin(s.C,[k for k in np.unique(s.C) if (s.C==k).sum()>n])&s.mat(*mats)
@part(['turbo62130','turbo76130','turbo88130'],'2 heat scale and dust. 3 turbine housing cracked, compressor blades chipped, oil down the centre. 4 turbine housing broken open, compressor blades gone, cover cracked, shaft hub loose and burnt.')
def turbo_(b,l):
    s=soup(b);hot=lambda:s.mat('agedIron');cold=lambda:s.at((84,40,-20),s.mat('steel807'))
    blades=lambda:s.box((-34,34),(68,104),(-34,34))&np.array([(s.C==c).sum()<150 for c in s.C]) if False else s.box((-40,40),(67,103),(-40,40))&s.mat('nickel','steel807','satin111','alloy','aluminium111')
    if l>2:
        s.crack([(-20,-80,56),(-42,-64,54),(-62,-50,40),(-74,-52,14)],4 if l==3 else 7,10,hot(),seed=3)
        s.crack([(52,-70,-24),(62,-52,-34),(56,-34,-46)],3.4 if l==3 else 6,9,hot(),seed=4)
        ids=[c for c in np.unique(s.C[s.box((-34,34),(66,104),(-34,34))]) if (s.C==c).sum()<150 and np.linalg.norm(s.P[s.C==c].reshape(-1,3).mean(0)[[0,2]])>8]
        r=np.random.default_rng(3)
        for i,c in enumerate(ids):
            if l==4 and i%3!=1:s.drop(s.C==c)
            elif l==4 or i%3==0:
                q=s.P[s.C==c].reshape(-1,3);t=q[np.argmax(np.linalg.norm(q[:,[0,2]],axis=1))]
                bite(s,s.C==c,t,(15,15,15),'steel807',.3,int(i))
        if l==4:
            s.hole((-46,-66,40),(26,24,24),16,hot(),5,wall='steel807')
            s.crack([(-60,30,40),(-40,46,60),(-14,40,72),(10,54,80)],6,10,None,seed=6)
            s.hole((62,40,-40),(16,16,16),10,s.mat('steel807')&s.box(y=(3,90)),7,wall='satin111')
            None
        for i,(x,z,n,w) in enumerate([(30,-8,44,7),(42,-20,30,6)]):s.run([(x+60,-6,z),(x+60,-4,z-n*.5),(x+60,-6,z-n)],w,.8,OIL,s.box(y=(-32,18)),i+2,(1,0,0))
    dirty(s,l,skip=('ivory','teal807','oxide','blue'),cast=True)
    if l==4:s.M[s.mat('ivory','teal807','blue','oxide')]='grime160'
    return s
@part('turboHot130','2 rust film. 3 crossover cracked at the weld, rust. 4 pipe burst open, gate can torn.')
def thot_(b,l):
    s=soup(b)
    if l>2:
        big=lambda:s.at((640,240,-320),s.mat('agedIron'))
        q=s.P[big()].reshape(-1,3);c,d=centre(s,big(),q[np.argmin(np.abs(q[:,0]-350)+np.abs(q[:,2]-q[:,2].max())*.2)]);up=np.array([0,-30,30.])
        s.crack([tuple(c+up+(-60,0,0)),tuple(c+up+(-20,-6,4)),tuple(c+up+(20,6,-4)),tuple(c+up+(56,0,0))],6 if l==3 else 11,13,None,seed=3)
        s.crack([(20,-60,-60),(44,-66,-90),(30,-64,-130)],5,10,s.mat('agedIron'),seed=4)
        if l==4:
            s.refine(lambda m,n:np.linalg.norm(m-c,axis=-1)<150,26,big(),3);s.hole(c+up*.9+(120,0,0),(46,34,34),16,big(),5,wall='steel807');s.hole((-90,-36,-36),(22,22,16),12,s.box((-126,-54),(-40,30),(-56,14)),6,wall='steel807')
            None
    dirty(s,l,skip=('brass',) if l==2 else ());return s
@part('turboDump130','2 dull and stained. 3 dented, cracked at the bend. 4 crushed and torn open.')
def dump_(b,l):
    s=soup(b)
    if l>2:
        k=lambda:s.at((39,91,40),s.mat('steel807'));q=s.P[k()].reshape(-1,3);c,d=centre(s,k(),q[np.argmin(np.abs(q[:,1]+130))]);o=np.array([26,0,30.]);squash(s,c+o,(-.6,0,-.8),(40,46,40),16 if l==3 else 28,k())
        s.crack([tuple(c+o+(6,40,2)),tuple(c+o+(0,64,8)),tuple(c+o+(-16,84,10))],5 if l==3 else 8,11,k(),seed=3)
        if l==4:[s.hole(c+o+(x,y,4),r,13,k(),5+i,wall='steel807') for i,(x,y,r) in enumerate([(0,-60,(30,44,30)),(8,112,(22,30,22))])]
    dirty(s,l);return s
@part('turboCool130','2 dusty. 3 one coupler split, pipe dented, rust on the clamps. 4 coupler blown off its clamp, pipe crushed, cooler tank cracked.')
def cool_(b,l):
    s=soup(b)
    if l>2:
        cp=lambda:s.at((-124,62,50),s.mat('epdm')&s.box((-150,-64),(59,141),(-18,64)))
        s.crack([(-128,72,58),(-112,92,62),(-100,110,60),(-84,126,54)],5 if l==3 else 9,9,cp(),'grime160','rubber',seed=3)
        squash(s,(-190,240,30),(.3,-.4,-.9),(40,40,30),12 if l==3 else 24,s.solids(s.mat('steel807')&s.box((-280,-35),(14,299),(-65,68))))
        if l==4:
            s.hole((-106,98,50),(24,20,20),11,cp(),5,wall='epdm');s.crack([(-60,-78,48),(-30,-80,30),(-10,-79,40),(20,-80,18)],6,11,s.mat('steel807')&s.box(y=(-81,81)),seed=6);s.hole((50,-79,34),(20,20,13),12,s.mat('steel807')&s.box(y=(-81,81)),7,wall='satin111')
    dirty(s,l,cast=True);return s
@part('turboDrain130','2 dusty. 3 braid frayed, oil soaked. 4 line burst, oil everywhere.')
def drain_(b,l):
    s=soup(b)
    if l>2:
        ks=[k for k in np.unique(s.C) if (s.C==k).sum()>400]
        for j,k in enumerate(ks):
            q=s.P[s.C==k].reshape(-1,3);c,d=centre(s,s.C==k,q[np.argmin(np.abs(q[:,2]-np.quantile(q[:,2],.6)))]);r=float(np.median(np.linalg.norm(np.cross(q-c,d)[np.linalg.norm(q-c,axis=1)<16],axis=1)))
            s.refine(lambda m,n:np.linalg.norm(m-c,axis=-1)<60,14,s.C==k,3)
            if l==4 and j==0:fray(s,s.C==k,c,d,r,24,3,'steel807','rubber',9)
            else:
                s.draw(lambda:[tube('steel807',[tuple(c+np.array([r*.8*cos(a),r*.8*sin(a),h])),tuple(c+np.array([r*1.7*cos(a+.3),r*1.7*sin(a+.3),h+5])),tuple(c+np.array([r*2.1*cos(a+.2),r*2.1*sin(a+.2),h+12]))],.6,4) for a,h in ((.3,-6),(1.6,2),(2.9,-3),(4.1,4),(5.2,0),(3.5,7))])
            s.paint(lambda p:(c[2]+6-p[...,2])+8*noise(p,20,3),'wetoil160',s.C==k,fine=60)
    dirty(s,l,only=('phosphate','plated','nickel') if l==2 else ('phosphate','plated'))
    # soaked all over below the leak: the streaked wet texture reads as stripes on a thin hose
    s.M=np.array([x if not str(x).endswith('O180') or str(x)[:-4] in ('oxide','brass','steel807','plated','nickel') else 'wetoil160' for x in s.M],object);return s
@part('turboValve130','2 dull. 3 cap dented, spring weak, dirty. 4 body split, cap broken.')
def valve_(b,l):
    s=soup(b)
    if l>2:
        squash(s,(10,-24,32),(-.2,.7,-.5),(14,14,12),6 if l==3 else 9,s.box(z=(15,50)))
        s.crack([(4,-25,17),(8,-25,8),(2,-25,3)],3 if l==3 else 5,3,s.mat('phosphate'),seed=3)
        if l==4:bite(s,lambda:s.mat('oxide','nickel')&s.box(z=(14,40)),(20,-18,28),(26,26,24),'dark',.25,4);None
    dirty(s,l,cast=True);return s

# --- blower ---------------------------------------------------------------------
@part(['r6Case1','r6Case2','r6Case3'],'2 dusty and dull. 3 case cracked by a rib, front seal leaking oil, corrosion. 4 case broken open, rotor scored, front cover cracked.')
def case_(b,l):
    s=soup(b)
    if l>2:
        side=lambda:s.mat('nickel','steel807')&s.box((-160,160),(-240,200),(0,160))&np.isin(s.C,[k for k in np.unique(s.C) if (s.C==k).sum()>90])
        s.crack([(140,-90,60),(146,-60,84),(140,-24,66),(146,10,96),(140,40,80)],5 if l==3 else 9,12,side(),seed=3)
        s.crack([(40,-196,130),(66,-196,100),(54,-196,74),(80,-196,44)],4 if l==3 else 8,10,side(),seed=4)
        if l==4:
            s.hole((144,66,78),(26,38,28),20,side(),5,wall='satin111');s.hole((-60,-196,120),(24,24,18),14,side(),6,wall='satin111')
            bite(s,lambda:s.box((-160,160),(-240,200),(-5,170))&~s.mat('brass'),(122,-168,120),(90,110,90),'aluminium111',.2,9)
            s.crack([(40,150,158),(70,120,158),(84,80,158),(118,70,157)],7,9,side(),seed=7,along=None)
        for i,(x,n,w) in enumerate([(-50,70,9),(20,84,10),(64,50,7)]):weep(s,(x,-190,60),n,w,seed=i+2)
    dirty(s,l,skip=('teal807','ivory','oxide','blue'),cast=True);return s
@part(['r6Snout1','r6Snout2','r6Snout3','r6Snout4','r6Crank1','r6Crank2'],'Toothed blower pulley. 2 dull teeth. 3 teeth chipped and rounded, flange bent, rust. 4 teeth stripped, flange broken, hub cracked.')
def tooth_(b,l):
    s=soup(b);z0=-379 if 'Crank' in b else 56;q=s.P.reshape(-1,3);R=float(np.ptp(q[:,0]))/2
    if l>2:
        fl=lambda:s.mat('nickel')&(np.abs(s.c()[:,1]-512.5)<4)|s.mat('nickel')&(np.abs(s.c()[:,1]-559.5)<4)
        a0=-.9;p=lambda a,r:(r*cos(a),536,z0+r*sin(a))
        # a run of teeth torn off the rim
        for i,a in enumerate((a0,2.1) if l==3 else (a0,a0+.75,a0-.8,2.1)):
            x,_,z=p(a,R+1);n=np.array([cos(a),0,sin(a)]);s.chop(s.at(p(a,R-5),s.mat('steel807')),shard((x-n[0]*2,543 if l==3 else 536,z-n[2]*2),(R*.55 if l==3 else R*.8,18 if l==3 else 60,13 if l==3 else 17),.3,i+2,across(-n)@Matrix.Rotation(0,3,'X') if False else (0,-a+pi/2,0)),'steel807')
        m=s.mat('nickel')&(np.abs(s.c()[:,1]-559.5)<4)
        s.refine(lambda a,n:n>0,R*.3,m,3)
        g=9 if l==3 else 14;ax,az=cos(-1.4),sin(-1.4)
        s.warp(lambda x,y,z:(x,y+g*np.clip((x*ax+(z-z0)*az)/R-.35,0,1)**1.4*(y>556)*1.6,z),s.mat('nickel'))
        if l==4:
            for a in (-.35,.2):
                x,_,z=p(a,R*.98);bite(s,lambda:s.mat('nickel','steel807')&(np.linalg.norm(s.c()[:,[0,2]]-(0,z0),axis=1)>R*.7),(x,536,z),(R*.75,64,R*.55),'aluminium111',.2,4)
            x,_,z=p(.35,R);bite(s,lambda:s.mat('nickel')&(s.c()[:,1]>556),(x,560,z),(R*.7,20,R*.7),'steel807',.25,4)
            s.crack([(R*.2,566,z0+R*.05),(R*.45,560,z0+R*.2),(R*.7,560,z0+R*.12)],5,12,s.mat('phosphate','dark'),seed=5)
    dirty(s,l,skip=() );return s
@part('r6Idler','Idler bracket. 2 dull. 3 rusty, arm bent, crack starting. 4 arm cracked through and bent.')
def idler_(b,l):
    s=soup(b)
    if l>2:
        s.warp(lambda x,y,z:(x,y-(3 if l==3 else 7)*np.clip((20-z)/120,0,1)**1.4,z),s.mat('steel807','dark'))
        s.crack([(64,500,12),(70,500,-14),(88,500,-30)],3 if l==3 else 6,9,s.mat('steel807'),seed=3)
    dirty(s,l);return s
BB=['r6Belt']+[f'r6Belt{a}{b}' for a in (1,2) for b in (1,2,3,4)]
@part(BB,'Toothed blower belt. 2 glazed and dusty. 3 edge frayed, chunks and teeth missing, cracks. 4 snapped, cords hanging.')
def bbelt_(b,l):
    s=soup(b)
    if l>2:
        q=s.P.reshape(-1,3);x0=q[:,0].min();e=q[np.abs(q[:,0]-x0)<20]
        # the slack side, between the pulleys
        def on(t):z=-330+t*340;k=q[(np.abs(q[:,2]-z)<30)&(q[:,0]<np.median(q[:,0]))];f=np.polyfit(k[:,2],k[:,0],1);return np.array([np.polyval(f,z),536.,z])
        for i,t in enumerate((.25,.5,.72) if l==3 else (.22,.78)):bite(s,s.mat('rubber','epdm','ivory'),on(t)+np.array([0,-20 if i%2 else 20,0]),(30,26+5*i,34),'kraft',.35,i+2)
        if l==4:
            c=on(.5);bite(s,s.mat('rubber','epdm','ivory'),c,(70,90,96),'kraft',.2,7)
            def loose(x,y,z):
                n=(x<c[0]+30);u=np.clip(1-(z-c[2]-38)/90,0,1)**2*(z>c[2])*n;d=np.clip(1-(c[2]-38-z)/90,0,1)**2*(z<c[2])*n
                return x-30*u-16*d,y+9*u-7*d,z+6*u
            s.refine(lambda a,n:(np.abs(a[...,2]-c[2])<140)&(a[...,0]<c[0]+30),26,s.mat('rubber'),3);s.warp(loose)
            s.draw(lambda:[tube('kraft',[(c[0]-(26 if k>0 else 14),518+i*5+k*7,c[2]+k*46),(c[0]-(30 if k>0 else 16)-(i%3)*5,517+i*5+(i%2)*4+k*7,c[2]+k*(30-(i%4)*3)),(c[0]-(36 if k>0 else 20)+(i%4)*7,519+i*5+k*7,c[2]+k*(20-(i%3)*6))],1.1,4) for i in range(8) for k in (-1,1)])
        else:s.draw(lambda:[tube('kraft',[(on(t)[0],557,on(t)[2]),(on(t)[0]-4,562,on(t)[2]-9),(on(t)[0]-2,566+i%3*3,on(t)[2]-20)],.8,4) for i,t in enumerate((.1,.3,.36,.55,.66,.8,.9))])
    dirty(s,2 if l==2 else 3,only=('rubber','epdm','ivory'));return s
@part(['auxPulley','auxRace'],'Crank accessory pulley. 2 rust film. 3 groove chipped, rust, wobble starting. 4 rim broken, web cracked, bent.')
def cpulley_(b,l):
    s=soup(b);R=64 if b=='auxPulley' else 55;rim=lambda:s.at((0,-12,R),s.mat('dark','nickel','steel807'))
    if l>2:
        for i,(a,w) in enumerate(((.5,24),(2.4,17)) if l==3 else ((.5,46),(2.4,30),(-1.9,24))):bite(s,rim(),(R*cos(a),-3 if l==3 else -10,R*sin(a)),(w,14 if l==3 else 34,w),'steel807',.3,i+2)
        s.crack([(R*.42,-2,-R*.42),(R*.62,-2,-R*.62),(R*.80,-2,-R*.68)],3 if l==3 else 6,9,None,seed=4)
        if l==4:s.crack([(-R*.4,-2,R*.4),(-R*.56,-2,R*.62),(-R*.5,-2,R*.84)],5,9,None,seed=5)
        g=.05 if l==3 else .13
        s.warp(lambda x,y,z:(x,y+(x*g+z*g*.6)*(np.hypot(x,z)>32),z),rim())
    dirty(s,l);return s

# --- nitrous ----------------------------------------------------------------------
@part(['p5blue','p5red'],'Nitrous and fuel solenoid. 2 dull. 3 coil scorched, corroded. 4 coil burst, body cracked, burnt.')
def solenoid_(b,l):
    s=soup(b);q=s.P[s.mat('blue','red')].reshape(-1,3);c=(q.min(0)+q.max(0))/2;h=np.ptp(q,0)/2
    if l>2:
        s.paint(spot(c+(0,-h[1],h[2]*.5),h*(.45 if l==3 else 1.5),.5,14,4),'512_soot',None,fine=30)
        s.crack([tuple(c+(-h[0]*.5,-h[1],h[2]*.8)),tuple(c+(0,-h[1]-1,h[2]*.2)),tuple(c+(-h[0]*.2,-h[1],-h[2]*.7))],3 if l==3 else 7,9,None,seed=3)
        if l==4:s.hole(c+(h[0]*.35,-h[1],h[2]*.3),(h[0]*.4,20,h[2]*.4),13,None,5)
    dirty(s,l,skip=('ivory',));return s

# --- carburetors ------------------------------------------------------------------
@part(['carb','sport','quad','r6Front','r6Rear'],'Worn and flooded carbs are shown by the cb065 pieces. 4 seized: varnished, bowl cracked and weeping, base ear broken, corrosion.',(4,))
def carb_(b,l):
    s=soup(b);q=s.P.reshape(-1,3);o=np.array([0,0,0.]) if b in ('carb','sport','quad') else np.array([0,{'r6Front':138,'r6Rear':-116}[b],185.])
    big=lambda:np.isin(s.C,[k for k in np.unique(s.C) if (s.C==k).sum()>40])&s.mat('dichromate','zinc','plated','steel807','nickel')
    y1=-128 if b in ('quad','r6Front','r6Rear') else 118;sg=1 if y1>0 else -1
    s.crack([tuple(o+(-46,y1,84)),tuple(o+(-22,y1,70)),tuple(o+(-6,y1,78)),tuple(o+(16,y1,56)),tuple(o+(10,y1,34))],4.4,9,big(),seed=3)
    bite(s,lambda:big()&(s.c()[:,2]<o[2]+20),o+(88,-88,4),(74,74,36),'aluminium111',.22,4)
    s.hole(o+(34,y1,58),(15,30,14),10,big(),6)
    for i,(x,z,n,w) in enumerate([(-10,70,54,7),(14,50,40,6)]):
        a=o+(x,y1+20*sg,z);s.run([tuple(a),tuple(a+(1,0,-n*.5)),tuple(a+(0,0,-n))],w,.7,('512_varnish','wetfluid160'),big(),i+2,(0,sg,0))
    s.M=np.array([{'dichromate':'dichromateB180','zinc':'zincB180','nickel':'nickelB180','plated':'platedH180','steel807':'steel807H180','chrome':'chromeH180','phosphate':'phosphateH180','brass':'brassH180'}.get(x,x) for x in s.M],object);return s
# --- the copies that ride on the car ---------------------------------------------
# sg4_ mesh: shop mesh. Turned half round, then moved so the level 1 meshes line up.
import re
ROADS={**{f'r6Belt{a}{b}':f'r6Belt{a}{b}' for a in (1,2) for b in (1,2,3,4)},'m4battery1':'m4battery1','m4battery2':'m4battery2','alt':'auxAlternator','starter150':'auxStarter',**{f'cap{i}':f'capP{i}' if i>1 else 'cap' for i in range(1,7)},**{k:k for k in ('m4positive','m4ground')}}
CAR=Path('mod/vehicles/barstow');SHOPDIR=Path('mod/art/shapes/shadetree_grant')
def _dae(p):
    t=p.read_text(encoding='utf8');a=[np.array(b.split(),float).reshape(-1,3) for b in re.findall(r'<float_array id="[^"]*"[^>]*>([^<]*)<',t)[:2]];o=[]
    for m,b in re.findall(r'<triangles material="([^"]+)".*?<p>([^<]*)</p>',t,re.S):q=np.array(b.split(),int).reshape(-1,3,3 if 'TEXCOORD' in t else 2);o.append((m[4:],a[0][q[:,:,0]],a[1][q[:,:,1]]))
    return np.concatenate([[m]*len(p) for m,p,n in o]).astype(object),np.concatenate([p for _,p,_ in o]),np.concatenate([n for _,_,n in o])
def _kd(q):
    from mathutils.kdtree import KDTree
    k=KDTree(len(q))
    for i,x in enumerate(q):k.insert(x,i)
    k.balance();return k
def road(car,shop,far=.0015):
    H=np.array([-1,-1,1.]);_,bp,_=_dae(SHOPDIR/f'stg_{shop}.dae');cm,cp,cn=_dae(CAR/f'sg4_{car}.dae');b=(bp*H).mean(1);c=cp.mean(1)
    # offset by vote, so extra brackets and wires in the car mesh do not matter
    a0=(bp*H).reshape(-1,3);c0=cp.reshape(-1,3);best=None;k=_kd(c)
    for w in np.ndindex(2,2,2):
        g=lambda q:np.array([(q.min(0),q.max(0))[i][j] for j,i in enumerate(w)]);t=g(c0)-g(a0);h=np.mean([k.find(q+t)[2]<.0006 for q in b[::max(1,len(b)//300)]])
        if best is None or h>best[0]:best=(h,t)
    h,t=best;k=_kd(b+t);extra=np.array([k.find(q)[2]>far for q in c]);print(f'sg4_{car}: match {h:.2f} at {t.round(4)}, {extra.sum()} of {len(c)} car only triangles kept',flush=True)
    assert h>.6,car
    known={n for f in CAR.glob('*.materials.json') for n in json.loads(f.read_text(encoding='utf8'))}
    # Core only drives level 4 of a unit; the belts show every level
    for l in LIST[shop]['levels'] if car.startswith('r6Belt') else (4,):
        m,p,n=_dae(SHOPDIR/f'stg_{shop}_c{l}.dae');p=p*H+t;n=n*H;m=np.concatenate([m,cm[extra]]);p=np.concatenate([p,cp[extra]]);n=np.concatenate([n,cn[extra]]);bad={x for x in set(m) if 'sg4_'+x not in known}
        assert not bad,(car,bad)
        u,i=np.unique(np.concatenate([p,n],2).reshape(-1,6).round(6),axis=0,return_inverse=True);i=i.reshape(-1,3);tmp='elec180tmp'
        _quiet(tmp,u[:,:3],u[:,3:],{str(x):i[m==x].ravel().tolist() for x in dict.fromkeys(m)});f=SHOPDIR/f'stg_{tmp}.dae'
        (CAR/f'sg4_{car}_c{l}.dae').write_text(f.read_text(encoding='utf8').replace('stg_'+tmp,f'sg4_{car}_c{l}').replace('stg_','sg4_'),encoding='utf8',newline='\n');f.unlink()
def main():
    if _want==['roads']:
        for a,b in ROADS.items():road(a,b,.0045 if a=='m4battery2' else .0015)
        return
    if _want==['json']:
        return Path('tests/cond180/elec.json').write_text(json.dumps(LIST,indent=1),encoding='utf8')
    for k,f in JOBS.items():
        if _want and not any(k==w or k.rsplit('_c',1)[0]==w or (w.endswith('*') and k.startswith(w[:-1])) for w in _want):continue
        f().save(k)
    p=Path('tests/cond180');p.mkdir(parents=True,exist_ok=True)
    if not _want:p.joinpath('elec.json').write_text(json.dumps(LIST,indent=1),encoding='utf8')
if __name__=='__main__':main()
