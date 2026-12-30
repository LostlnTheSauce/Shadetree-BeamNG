"""Condition variants of the chassis parts, 1.8.0. Millimetres.
  ../render143/runtime/python.exe cond180_chassis.py [part ...]     (all parts without a name)
Level 2 worn, 3 nearly gone or bent and still working, 4 broken. Every variant is complete on
its own: no wear068, wear513, r80 or gear1500 overlay belongs on top of it.
r50_* are the parts the game borrows from BeamNG. Theirs are never copied into this mod, the
shapes here are our own on the same mounts. Their _c1 is the same model in new condition."""
exec(open('kit160.py').read())
import ctypes,re,sys
if str(Path('.').resolve()) not in sys.path:sys.path.insert(0,str(Path('.').resolve()))
ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(),0x4000)
from mathutils import geometry
from tempfile import gettempdir as tempfile_dir
LIST={}      # base -> levels, aliases and note, for tests/cond180/chassis.json
# ---------------------------------------------------------------- soup: [(material, points Tx3x3, normals Tx3x3)]
def unit(a):return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
def soup_of(b,mats):
    """bmesh with drawn solids -> soup, split normals the way export() makes them."""
    b.normal_update();bmesh.ops.triangulate(b,faces=list(b.faces));b.normal_update()
    for e in b.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.74
    for f in b.faces:f.smooth=True
    me=bpy.data.meshes.new('s');b.to_mesh(me);b.free();me.update()
    n=len(me.polygons);v=np.empty(len(me.vertices)*3);me.vertices.foreach_get('co',v);v=v.reshape(-1,3)
    i=np.empty(n*3,int);me.loops.foreach_get('vertex_index',i);m=np.empty(n,int);me.polygons.foreach_get('material_index',m)
    N=np.array([c.vector[:] for c in me.corner_normals]).reshape(-1,3,3);P=v[i].reshape(-1,3,3);bpy.data.meshes.remove(me)
    good=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)>1e-4
    return [(k,P[(m==j)&good],N[(m==j)&good]) for j,k in enumerate(mats) if ((m==j)&good).any()]
def draw(fn):
    """Soup of whatever fn draws with the kit."""
    global bm,materials
    keep_,mats=bm,list(materials);bm=bmesh.new();materials[:]=[]
    fn();b,k=bm,list(materials);bm=keep_;materials[:]=mats;return soup_of(b,k)
def merge(*soups):
    by={}
    for s in soups:
        for m,p,n in s:
            if len(p):by.setdefault(m,[]).append((p,n))
    return [(m,np.concatenate([a for a,_ in q]),np.concatenate([b for _,b in q])) for m,q in by.items()]
def count(s):return sum(len(p) for _,p,_n in s)
def pick(s,test):
    """(inside, outside) by triangle centre, test(centre Nx3, material)."""
    a,b=[],[]
    for m,p,n in s:
        k=np.broadcast_to(test(p.mean(1),m),len(p));a.append((m,p[k],n[k]));b.append((m,p[~k],n[~k]))
    return merge(a),merge(b)
def only(s,*names):return pick(s,lambda c,m:m in names)
def recolour(s,**to):return merge([(to.get(m.replace('512_','q'),m),p,n) for m,p,n in s])
def mirror(s):return [(m,p[:,::-1]*[-1,1,1],n[:,::-1]*[-1,1,1]) for m,p,n in s]
def move(s,d,rot=None,at=(0,0,0)):
    """rot: (axis, degrees)"""
    R=np.array(Matrix.Rotation(radians(rot[1]),3,V(rot[0]))) if rot else np.eye(3);at=np.array(at,float)
    return [(m,(p-at)@R.T+at+np.array(d,float),n@R.T) for m,p,n in s]
def _h(i,seed):
    i=i.astype(np.int64);h=(i[...,0]*73856093)^(i[...,1]*19349663)^(i[...,2]*83492791)^(seed*2654435)
    h=(h^(h>>13))*1274126177&0x7fffffff;return ((h^(h>>16))&0xffff)/32767.5-1
def noise(p,size,seed=0,octaves=2):
    """Smooth value noise about -1..1."""
    out=0;amp=1;tot=0
    for o in range(octaves):
        q=np.asarray(p,float)/size+seed*7.31+o*3.7;i=np.floor(q);f=q-i;f=f*f*(3-2*f);v=0
        for a in (0,1):
            for b in (0,1):
                for c in (0,1):v=v+_h(i+np.array([a,b,c]),seed+o)*(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2])
        out=out+v*amp;tot+=amp;amp*=.5;size=size/2.1
    return out*1.5/tot
def ramp(x,a,b):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def refine(s,size,test=None):
    """Split long edges at the middle. The choice belongs to the edge, so neighbours stay closed."""
    for _ in range(9):
        out=[];n0=count(s)
        for m,p,n in s:
            mid=(p+np.roll(p,-1,1))/2;L=np.linalg.norm(p-np.roll(p,-1,1),axis=2);cut=L>size
            if test is not None:cut&=test(mid)
            k=cut.sum(1);P=[p[k==0]];N=[n[k==0]]
            nm=unit(n+np.roll(n,-1,1))
            for c in (1,2,3):
                r=np.where(k==c)[0]
                if not len(r):continue
                if c==3:sh=np.zeros(len(r),int)
                elif c==1:sh=cut[r].argmax(1)                 # cut edge first
                else:sh=((~cut[r]).argmax(1)+1)%3              # whole edge last
                ix=(sh[:,None]+np.arange(3))%3;R=r[:,None]
                for A,M,O in ((p[R,ix],mid[R,ix],P),(n[R,ix],nm[R,ix],N)):
                    a,b,q=A[:,0],A[:,1],A[:,2];u,v,w=M[:,0],M[:,1],M[:,2]
                    t={1:[(a,u,q),(u,b,q)],2:[(u,b,v),(a,u,v),(a,v,q)],3:[(a,u,w),(u,b,v),(w,v,q),(u,v,w)]}[c]
                    O+=[np.stack(x,1) for x in t]
            out.append((m,np.concatenate(P),np.concatenate(N)))
        s=out
        if count(s)==n0:break
    return s
def split(p,n,f):
    """Cut triangles on the zero line of f (Tx3). -> inside (p,n,f), outside, zero edges (2 points, 2 normals)."""
    f=np.where(np.abs(f)<1e-6,1e-6,f);pos=f>0;k=pos.sum(1);I=[(p[k==3],n[k==3],f[k==3])];O=[(p[k==0],n[k==0],f[k==0])];E=[]
    for c in (1,2):
        r=np.where(k==c)[0]
        if not len(r):continue
        lone=(pos[r] if c==1 else ~pos[r]).argmax(1);ix=(lone[:,None]+np.arange(3))%3;R=r[:,None];A,B,F=p[R,ix],n[R,ix],f[R,ix]
        t1=(F[:,0]/(F[:,0]-F[:,1]))[:,None];t2=(F[:,0]/(F[:,0]-F[:,2]))[:,None]
        ab,ac=A[:,0]+(A[:,1]-A[:,0])*t1,A[:,0]+(A[:,2]-A[:,0])*t2;nb,nc=unit(B[:,0]+(B[:,1]-B[:,0])*t1),unit(B[:,0]+(B[:,2]-B[:,0])*t2);z=np.zeros(len(r))
        tip=(np.stack((A[:,0],ab,ac),1),np.stack((B[:,0],nb,nc),1),np.stack((F[:,0],z,z),1))
        rest=(np.concatenate((np.stack((ab,A[:,1],A[:,2]),1),np.stack((ab,A[:,2],ac),1))),np.concatenate((np.stack((nb,B[:,1],B[:,2]),1),np.stack((nb,B[:,2],nc),1))),np.concatenate((np.stack((z,F[:,1],F[:,2]),1),np.stack((z,F[:,2],z),1))))
        (I if c==1 else O).append(tip);(O if c==1 else I).append(rest)
        # the outside face runs ab->ac along the cut when the tip is inside, and ac->ab otherwise
        E.append((np.stack((ac,ab) if c==1 else (ab,ac),1),np.stack((nc,nb) if c==1 else (nb,nc),1)))
    j=lambda q:tuple(np.concatenate([x[i] for x in q]) for i in range(3))
    I,O=j(I),j(O);ok=lambda q:np.linalg.norm(np.cross(q[0][:,1]-q[0][:,0],q[0][:,2]-q[0][:,0]),axis=1)>1e-3
    a,b=ok(I),ok(O);E=(np.concatenate([e[0] for e in E]),np.concatenate([e[1] for e in E])) if E else (np.zeros((0,2,3)),)*2
    return tuple(x[a] for x in I),tuple(x[b] for x in O),E
def stain(s,mat,field,on=None,rise=0):
    on=fam(on)
    """Where field(points,normals)>0 the skin becomes mat. Borders are cut, not stepped."""
    out=[]
    for m,p,n in s:
        if (on and m not in on) or m==mat or not len(p):out.append((m,p,n));continue
        i,o,_=split(p,n,field(p,n));out+= [(mat,i[0]+(i[1]*(rise*np.minimum(1,i[2]))[...,None] if rise else 0),i[1]),(m,o[0],o[1])]
    return merge(out)
def tear(s,field,t=2.,inner='rust160',lip='steel807',band=30.,curl=None,on=None):
    """Real opening where field>0. The edge gets thickness t and the inside a skin as far as band.
    curl(points, distance to the edge 0..1) may bend the lip."""
    on=fam(on)
    keepers=[] if on is None else [(m,p,n) for m,p,n in s if m not in on];out=[];rim=[];skins=[]
    for m,p,n in s:
        if on is not None and m not in on:continue
        _,o,(ep,en)=split(p,n,field(p,n));out.append((m,o[0],o[1]))
        near=(o[2]>-band).any(1);q,qn=o[0][near],o[1][near];skins.append((inner,(q-qn*t)[:,::-1],-qn[:,::-1]))
        if len(ep):
            a,b=ep[:,0],ep[:,1];c,d=a-en[:,0]*t,b-en[:,1]*t;T=np.concatenate((np.stack((b,a,c),1),np.stack((b,c,d),1)))
            fn=unit(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]));rim.append((lip,T,np.repeat(fn[:,None],3,1)))
    r=merge(out,skins,rim)
    if curl:r=warp(r,curl)
    return merge(r,keepers)
def warp(s,fn):
    """fn(points ...x3)->points. Normals follow through the inverse transpose of the gradient."""
    out=[]
    for m,p,n in s:
        if not len(p):continue
        q=fn(p);e=.05;J=np.stack([(fn(p+d)-q)/e for d in np.eye(3)*e],-1)
        det=np.linalg.det(J);J=np.where((np.abs(det)<.03)[...,None,None],np.eye(3),J)
        N=unit((np.linalg.inv(J).swapaxes(-1,-2)@n[...,None])[...,0]);out.append((m,q,N))
    return facing(out)
def facing(s):
    """No vertex normal may point through its own face."""
    out=[]
    for m,p,n in s:
        g=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);l=np.linalg.norm(g,axis=1);ok=l>1e-4;p,n,g=p[ok],n[ok],g[ok]/l[ok][:,None]
        d=np.einsum('tcx,tx->tc',n,g);n=np.where((d<.05)[...,None],unit(n+g[:,None]*(.12-d)[...,None]),n);out.append((m,p,n))
    return out
def dent(c,r,d,power=2):
    """Displacement d around c with radius r (number or xyz)."""
    c,d=np.array(c,float),np.array(d,float);r=np.array(r,float)
    def f(p):
        q=((p-c)/r)**2;w=np.exp(-(q.sum(-1)*1.3)**(power/2));return p+w[...,None]*d
    return f
def lean(points,sides,d):
    """Bent about held points: zero shift at a and b, d in the middle of the line, sharp at t0."""
    a,b=np.array(points[0],float),np.array(points[1],float);L=((b-a)**2).sum();d=np.array(d,float);t0,k=sides
    def f(p):
        t=((p-a)@(b-a))/L;w=np.where(t<t0,ramp(t,k,t0)**.9,ramp(1-t,k,1-t0)**.9);w=np.clip(1-np.sqrt((1-w)**2+.004),0,1);return p+w[...,None]*d
    return f
def snap(s,at,axis,jag=4.,grainy=7.,cap='512_core',seed=1,edge=None):
    """Break right through at a plane. -> (side the axis comes from, side it points to), each with a rough inner face."""
    ax=V(axis).normalized();A=np.array(ax);at_=np.array(at,float)
    def j(p):q=p-((p-at_)@A)[...,None]*A;return jag*noise(q,grainy,seed,2)
    names=list(dict.fromkeys(m for m,p,_ in s if len(p)))
    P=np.concatenate([p for _,p,_n in s]);N=np.concatenate([n for _,_p,n in s]);M=np.concatenate([[names.index(m)]*len(p) for m,p,_ in s])
    d=((P-at_)@A)-j(P);hit=(d.min(1)<0)&(d.max(1)>0);sides=[]
    # whole triangles go to their own side, connected solids that are hit are welded and cut
    key=np.round(P,2).reshape(-1,3);_,vid=np.unique(key,axis=0,return_inverse=True);vid=vid.reshape(-1,3);par=np.arange(vid.max()+1)
    while True:
        lo=par[vid].min(1);new=par.copy()
        for c in range(3):np.minimum.at(new,vid[:,c],lo)
        new=new[new]
        if (new==par).all():break
        par=new
    isl=par[vid[:,0]];cutting=np.unique(isl[hit]);res={-1:[],1:[]}
    free=~np.isin(isl,cutting)
    for sg in (-1,1):
        k=free&((d.mean(1)*sg)>0)
        for i,m in enumerate(names):
            q=k&(M==i);res[sg].append((m,P[q],N[q]))
    for c in cutting:
        k=isl==c
        for sg in (-1,1):
            b=bmesh.new();la=b.loops.layers.float_vector.new('n');vs={}
            for tri,nn,mm,vi in zip(P[k],N[k],M[k],vid[k]):
                fv=[]
                for x,w in zip(tri,vi):
                    if w not in vs:vs[w]=b.verts.new(x-A*j(x))
                    fv.append(vs[w])
                if len(set(fv))<3:continue
                try:f=b.faces.new(fv)
                except ValueError:continue
                f.material_index=int(mm)
                for l,x in zip(f.loops,nn):l[la]=x
            r=bmesh.ops.bisect_plane(b,geom=list(b.verts)+list(b.edges)+list(b.faces),dist=1e-4,plane_co=V(at_),plane_no=ax,clear_outer=sg<0,clear_inner=sg>0)
            es=[e for e in r['geom_cut'] if isinstance(e,bmesh.types.BMEdge) and e.is_valid and e.is_boundary]
            faces=[]
            if es:
                try:g=bmesh.ops.triangle_fill(b,edges=es,use_beauty=True,use_dissolve=False,normal=ax*(-sg));faces=[f for f in g['geom'] if isinstance(f,bmesh.types.BMFace)]
                except RuntimeError:pass
            if faces:
                for f in faces:
                    if f.normal.dot(ax)*sg>0:f.normal_flip()
                g=bmesh.ops.poke(b,faces=faces);faces=g['faces']
            fs=set(faces);b.faces.ensure_lookup_table();cp=[];by={}
            for f in b.faces:
                q=np.array([v.co[:] for v in f.verts]);q=q+j(q)[:,None]*A
                if f in fs:cp.append(q)
                else:
                    L=[l[la][:] for l in f.loops]
                    for i in range(1,len(q)-1):by.setdefault(names[f.material_index],[]).append((q[[0,i,i+1]],np.array([L[0],L[i],L[i+1]])))
            for m,q in by.items():res[sg].append((m,np.array([x for x,_ in q]),unit(np.array([y for _,y in q]))))
            if cp:
                q=np.array(cp);fn=unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]));res[sg].append((cap,q,np.repeat(fn[:,None],3,1)))
            b.free()
    return merge(res[-1]),merge(res[1])
def tidy(s):
    out=[]
    for m,p,n in s:
        ok=np.linalg.norm(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]),axis=1)>2e-3;out.append((m,p[ok],n[ok]))
    return facing(merge(out))
def groups(T,tol):
    """Which pieces of a mesh touch: a label per triangle. Pieces closer than about tol count as one."""
    import itertools
    # sample triangles about every tol, join samples that share or neighbour a cell
    P,I=[],[]
    for i,t in enumerate(T):
        L=max(np.linalg.norm(t[1]-t[0]),np.linalg.norm(t[2]-t[0]),np.linalg.norm(t[2]-t[1]));k=int(min(L/tol+1,60));u,v=np.meshgrid(np.arange(k+1)/k,np.arange(k+1)/k);m=u+v<=1.0001;u,v=u[m],v[m];q=t[0]+u[:,None]*(t[1]-t[0])+v[:,None]*(t[2]-t[0]);P.append(q);I.append(np.full(len(q),i))
    P=np.concatenate(P);I=np.concatenate(I);C=np.floor(P/tol).astype(int);C-=C.min(0);D=C.max(0)+3;key=((C[:,0]+1)*D[1]+C[:,1]+1)*D[2]+C[:,2]+1
    U,inv=np.unique(key,return_inverse=True);par=np.arange(len(U))
    E=[]
    for d in itertools.product((-1,0,1),repeat=3):
        o=(d[0]*D[1]+d[1])*D[2]+d[2]
        if o<=0:continue
        j=np.searchsorted(U,U+o);j=np.minimum(j,len(U)-1);ok=U[j]==U+o;E.append(np.stack((np.arange(len(U))[ok],j[ok])))
    first=np.zeros(len(T),int);first[I[::-1]]=inv[::-1];E.append(np.stack((inv,first[I])));E=np.concatenate(E,1)
    while 1:
        m=np.minimum(par[E[0]],par[E[1]]);new=par.copy();np.minimum.at(new,E[0],m);np.minimum.at(new,E[1],m);new=new[new]
        if (new==par).all():break
        par=new
    lab=par[first];return lab
DROP=60      # loose crumbs of a broken part up to this many triangles are left out, nothing may hang in the air
CAP=3000     # most triangles a variant may have, a part can set its own
def save(key,s,base=None):
    """Write one variant with shared corners."""
    s=tidy([(LAST.get(m,m),p,n) for m,p,n in s]);full=count(s)
    if full>CAP:s=tidy(thin(s,CAP/full))
    if key.endswith('_c4'):
        lab=groups(np.concatenate([p for _,p,_n in s]),1.6);u,i,c=np.unique(lab,return_inverse=True,return_counts=True);ok=c[i]>(170 if 'axle' in key or 'box' in key else 110 if 'wheel' in key or 'runner' in key or 'ratio' in key else DROP);at=0;t=[]
        for m,p,n in s:o=ok[at:at+len(p)];at+=len(p);t.append((m,p[o],n[o]))
        s=[x for x in t if len(x[1])]
    P,Q,G=[],[],{};at=0
    for m,p,n in s:
        k=len(p)*3;P.append(p.reshape(-1,3));Q.append(n.reshape(-1,3));G[m]=np.arange(at,at+k);at+=k
    P,Q=np.concatenate(P),np.concatenate(Q);a=np.concatenate((np.round(P,2),np.round(unit(Q),2)),1);_,first,inv=np.unique(a,axis=0,return_index=True,return_inverse=True);inv=inv.ravel()
    write(key,np.round(P[first],2)*.001,unit(Q[first]),{m:inv[i].tolist() for m,i in G.items()},False,True)
    from surface160 import ART
    f=ART/f'stg_{key}.dae';f.write_bytes(coords(f.name,f.read_bytes()))
    print(f'{key:24s}{count(s):6d}'+(f'  base {base}' if base else ''),flush=True)
MAT=re.compile(rb'<triangles[^>]*material="(?:stg|sg4)_([^"]+)"')
def planes(p,rounds=14):
    """Which way each triangle's texture is projected. Neighbours on a smooth surface vote, so no single triangle
    in a wall looks another way: the light would show it as a hard edged patch."""
    c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);area=np.linalg.norm(c,axis=1);u=c/np.maximum(area,1e-12)[:,None]
    _,k=np.unique(np.round(p.reshape(-1,3),5),axis=0,return_inverse=True);k=k.reshape(-1,3);e=np.sort(np.concatenate((k,np.roll(k,-1,1)),1).reshape(len(p),2,3).transpose(0,2,1).reshape(-1,2),1);t=np.repeat(np.arange(len(p)),3)
    o=np.lexsort((e[:,1],e[:,0]));same=(e[o[1:]]==e[o[:-1]]).all(1);A,B=t[o[:-1]][same],t[o[1:]][same];ok=(u[A]*u[B]).sum(1)>.70;A,B=A[ok],B[ok]
    w=np.abs(u)**2*np.maximum(area,np.median(area)*.2)[:,None];f=w.copy()
    for _ in range(rounds):
        g=f.copy();np.add.at(g,A,f[B]);np.add.at(g,B,f[A]);d=np.ones(len(p));np.add.at(d,A,1);np.add.at(d,B,1);f=g/d[:,None]
    f=np.where(np.abs(u)>.30,f,-1);return f.argmax(1)
def coords(file,data):
    """surface160 coordinates, weathered groups on a larger tile so the pattern does not repeat in view (from weather180)."""
    import surface160 as sf
    data=sf.finish(file,data);own=lambda g:MAT.match(g.group(1)).group(1).startswith(b'c180')
    def mesh(m):
        t=m.group(0)
        if b'TEXCOORD' not in t or not any(own(g) for g in sf.TRI.finditer(t)):return t
        arr={a:np.array(b.split(),float) for a,b in re.findall(rb'<float_array id="([^"]+)"[^>]*>([^<]*)<',t)};src=dict(re.findall(rb'<source id="([^"]+)">\s*<float_array id="([^"]+)"',t))
        v=arr[src[re.search(rb'<vertices[^>]*>\s*<input semantic="POSITION" source="#([^"]+)"',t).group(1)]].reshape(-1,3)
        size=(v.max(0)-v.min(0)).max();k=1/(.055 if size<.05 else .11 if size<.16 else .17 if size<.32 else .29 if size<2 else .6)
        ts=re.search(rb'semantic="TEXCOORD" source="#([^"]+)"',t).group(1);old=arr[src[ts]].reshape(-1,2);new=[old];at=[len(old)]
        G=[g for g in sf.TRI.finditer(t) if own(g) and len(g.group(3).split())];I=[np.array(g.group(3).split(),np.int64).reshape(-1,3,3)[:,:,0] for g in G];way=planes(v[np.concatenate(I)]);ends=np.cumsum([0]+[len(i) for i in I]);way={g.start():way[ends[i]:ends[i+1]] for i,g in enumerate(G)}
        def tri(g):
            q=np.array(g.group(3).split(),np.int64)
            if not own(g) or not len(q):return g.group(0)
            q=q.reshape(-1,3,3);p=v[q[:,:,0]];ax=way[g.start()];kk=1/.055 if b'c180cord' in g.group(1) or b'c180ply' in g.group(1) else k
            a=np.where(ax==0,1,0);b=np.where(ax==2,1,2);r=np.arange(len(p))[:,None];c=np.arange(3)[None]
            uv=np.round(np.stack((p[r,c,a[:,None]],p[r,c,b[:,None]]),2)*kk+ax[:,None,None]*np.array([.37,.0]),4)
            u,i=np.unique(uv.reshape(-1,2),axis=0,return_inverse=True);q[:,:,2]=i.reshape(-1,3)+at[0];at[0]+=len(u);new.append(u)
            return g.group(1)+g.group(2)+b'<p>'+' '.join(map(str,q.ravel().tolist())).encode()+b'</p>'
        t=sf.TRI.sub(tri,t);u=np.concatenate(new)
        return re.sub(rb'(<source id="'+re.escape(ts)+rb'">\s*<float_array id="[^"]+" count=)"\d+">[^<]*(</float_array>.*?<accessor[^>]*count=)"\d+"',lambda g:g.group(1)+b'"%d">'%u.size+' '.join('%g'%x for x in u.ravel().tolist()).encode()+g.group(2)+b'"%d"'%len(u),t,count=1,flags=re.S)
    return sf.MESH.sub(mesh,data)
def note(base,text,levels=(2,3,4),alias=None):
    LIST[base]=dict(levels=list(levels),alias={str(k):v for k,v in (alias or {}).items()},note=text)
def thin(s,ratio):
    """Fewer triangles for the flat, dull parts of heavy meshes. Keeps hard edges and materials."""
    if ratio>=1:return s
    names=[m for m,_,_ in s];b=bmesh.new();seen={}
    for i,(m,p,_) in enumerate(s):
        for t in p:
            f=[]
            for x in t:
                k=tuple(np.round(x,2))
                if k not in seen:seen[k]=b.verts.new(x)
                f.append(seen[k])
            try:b.faces.new(f).material_index=i
            except ValueError:pass
    me=bpy.data.meshes.new('t');b.to_mesh(me);b.free();o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o)
    _apply(o,'DECIMATE',ratio=ratio);b=bmesh.new();b.from_mesh(o.data);bpy.data.objects.remove(o,do_unlink=True);return soup_of(b,names)
# ---- looks shared by all metal parts
def narrow(p,width):
    """Faces of narrow strips: rims, ribs, flange edges, weld beads. That is where rust starts. A strip ends at real
    edges, so two paints never meet inside a smooth surface: in the game the change of gloss shows as a polygon."""
    k=np.round(p,1).reshape(-1,3);_,k=np.unique(k,axis=0,return_inverse=True);k=k.reshape(-1,3);c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);area=np.linalg.norm(c,axis=1);u=unit(c)
    e=np.stack((k,np.roll(k,-1,1)),-1).reshape(-1,2);L=np.linalg.norm(np.roll(p,-1,1)-p,axis=-1).reshape(-1);e.sort(1);t=np.repeat(np.arange(len(p)),3);o=np.lexsort((e[:,1],e[:,0]))
    same=(e[o[1:]]==e[o[:-1]]).all(1);A,B=t[o[:-1]][same],t[o[1:]][same];E=o[1:][same];ok=(u[A]*u[B]).sum(1)>.80;A,B,E=A[ok],B[ok],E[ok];par=np.arange(len(p))
    while 1:
        m=np.minimum(par[A],par[B]);new=par.copy();np.minimum.at(new,A,m);np.minimum.at(new,B,m);new=new[new]
        if (new==par).all():break
        par=new
    S=np.bincount(par,area/2,len(p));R=np.bincount(par,L.reshape(-1,3).sum(1),len(p))-2*np.bincount(par[A],L[E],len(p));return (2*S/np.maximum(R,1e-6))[par]<width
GROUP=dict(blue='blue',denim='denim',red='ember',ember='ember',dark='black',agedIron='iron',iron111='iron',ash='iron',slate='iron',**{k:'rust' for k in ('phosphate','patina','rust160')})
PLATED=('zinc','nickel','steel807','satin111','chrome','alloy','dichromate','plated','aluminium111')
FAMILY=tuple(f'c180{g}{x}' for g in ('rust','iron','black','blue','denim','ember') for x in ('A','B','O'))+('c180rust',)
def fam(on):
    """Any of the weathered paints stands for all of them."""
    return on if on is None else tuple(dict.fromkeys((*on,*(FAMILY if set(on)&set(FAMILY) else ()))))
def aged(s,level,**more):
    """Whole surfaces go over to the weathered paints, which keep their colour. Level 4 is no rustier than 3:
    what broke may have been new. more: material='new one' or None to leave it."""
    P=np.concatenate([p for _,p,_n in s if len(p)]).reshape(-1,3);size=np.ptp(P,0).max();x='A' if level==2 else 'B'
    def to(m):
        k=m.replace('512_','q')
        if k in more:return more[k] or m
        return 'steel807' if m=='512_core' else 'c180'+GROUP[m]+x if m in GROUP else 'c180plate' if m in PLATED else m
    out=[]
    for m,p,n in s:
        t=to(m)
        if t[:-1]+'A' not in FAMILY or not len(p):out.append((t,p,n));continue
        b=narrow(p,min(size*.035,9)) if level==2 else np.ones(len(p),bool);g=t[:-1]
        out+=[(g+'B',p[b],n[b]),(g+'A',p[~b],n[~b])]
    return merge(out)
def swap(s,mat,*on):
    """Weather whole surfaces: soft edges come from the texture, never from a cut in the mesh. Oil keeps the paint below it."""
    on=fam(on);wet=mat in('c180oil','c180soak','c180damp')
    def to(m):
        if m not in on:return m
        return mat if not wet else m[:-1]+'O' if m in FAMILY[:-1] else 'c180rustO'
    return merge([(to(m),p,n) for m,p,n in s])
LAST={'c180rust':'c180rustB','c180soak':'c180rustO','c180oil':'c180rustO','c180damp':'c180rustO','512_core':'steel807'}
def bands(s,at,lo,hi,on='steel807'):
    """Friction face: scored steel, straw and blue-grey where it ran hottest. Every band ends in a groove."""
    out=[]
    for m,p,n in s:
        if m!=on:out.append((m,p,n));continue
        t=(at(p.mean(1))-lo)/(hi-lo);h=(t>.38)&(t<.62);y=((t>.24)&(t<.76))&~h
        out+=[('c180heat',p[h],n[h]),('c180straw',p[y],n[y]),('c180score',p[~(h|y)],n[~(h|y)])]
    return merge(out)
def tent(x,lo,top,hi):return np.clip(np.where(x<top,(x-lo)/(top-lo),(hi-x)/(hi-top)),0,1)
def fold(s,at,axis,side,d,peak,gap,r,fall=40.,jag=6.,grainy=9.,seed=3,bits=3):
    """Broken almost through and still one piece. The part breaks at `at`, both sides move by d*peak(p), and the
    crack opens towards `side` only: on the other side the two faces keep touching, with torn strips across."""
    A=np.array(V(axis).normalized());at_=np.array(at,float);S=np.array(side,float);S-=(S@A)*A;S/=np.linalg.norm(S);T=np.cross(A,S);d=np.array(d,float)
    def f(sg):
        def g(p):
            q=p-at_;u=q@A;w=(np.clip((q@S)/r,-1,1)+1)/2;return p+peak(p)[...,None]*d+(sg*gap*.5*w*np.exp(-np.abs(u)/fall))[...,None]*A
        return g
    a,b=snap(s,at,axis,jag,grainy,'512_core',seed)
    def strips():
        for i in range(bits):
            o=at_+T*r*(-.62+1.24*(i+.5)/bits)-S*r*(.55 if i%2 else .30);k=[o-A*12,o-A*3,o+S*2,o+A*3,o+A*12];q=[f(-1)(k[0]),f(-1)(k[1]),(f(-1)(k[2])+f(1)(k[2]))/2,f(1)(k[3]),f(1)(k[4])]
            limb([V(x) for x in q],[r*.14,r*.17,r*.12,r*.17,r*.14],'512_core',6)
    return merge(warp(a,f(-1)),warp(b,f(1)),draw(strips))
def rubbed(s,field,on=None,mat='steel807'):return stain(s,mat,field,on)
def drip(mat,p,length,r=3,seed=0,axis=(0,0,-1)):
    """A run with a hanging drop at the end."""
    rg=random.Random(seed);p=V(p);a=V(axis);u,v=basis(a);pts=[p+a*(length*i/5)+(u*rg.uniform(-1,1)+v*rg.uniform(-1,1))*r*.5*(0<i) for i in range(6)]
    limb(pts,[r*.7,r*.6,r*.55,r*.5,r*.8,r*1.25],mat,8)
def outward(s):
    """Turn every shell that is inside out."""
    P=np.concatenate([p for _,p,_n in s]);_,v=np.unique(np.round(P,2).reshape(-1,3),axis=0,return_inverse=True);v=v.reshape(-1,3);par=np.arange(v.max()+1)
    while True:
        lo=par[v].min(1);new=par.copy()
        for c in range(3):np.minimum.at(new,v[:,c],lo)
        new=new[new]
        if (new==par).all():break
        par=new
    k=par[v[:,0]];n_=k.max()+1;w=np.maximum(np.bincount(k,minlength=n_),1);mid=np.stack([np.bincount(k,P.mean(1)[:,i],n_)/w for i in range(3)],1)
    bad=(np.bincount(k,np.einsum('ti,ti->t',np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),P.mean(1)-mid[k]),n_)<0)[k];out=[];at=0
    for m,p,n in s:
        b=bad[at:at+len(p)];at+=len(p);p,n=p.copy(),n.copy();p[b]=p[b][:,::-1];n[b]=n[b][:,::-1];d=(np.einsum('tcx,tx->t',n,np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]))<0);n[d]*=-1;out.append((m,p,n))
    return out
def largest(s):
    """(the connected piece with most triangles, everything else)"""
    P=np.concatenate([p for _,p,_n in s]);_,v=np.unique(np.round(P,2).reshape(-1,3),axis=0,return_inverse=True);v=v.reshape(-1,3);par=np.arange(v.max()+1)
    while True:
        lo=par[v].min(1);new=par.copy()
        for c in range(3):np.minimum.at(new,v[:,c],lo)
        new=new[new]
        if (new==par).all():break
        par=new
    k=par[v[:,0]];big=k==np.bincount(k).argmax();a,b,at=[],[],0
    for m,p,n in s:
        q=big[at:at+len(p)];at+=len(p);a.append((m,p[q],n[q]));b.append((m,p[~q],n[~q]))
    return merge(a),merge(b)
PARTS={}
def part(f):PARTS[f.__name__]=f;return f
def build(base,make,text,levels=(2,3,4),**k):
    for l in levels:save(f'{base}_c{l}',make(l),k.get('tris'))
    note(base,text,levels,k.get('alias'))
def pair(base,make,text,levels=(1,2,3,4)):
    """Left and right hand of a part that BeamNG draws. make() gives the left one."""
    for l in levels:
        s=make(l);save(f'{base}L_c{l}',s);save(f'{base}R_c{l}',mirror(s))
    for q in 'LR':note(base+q,text,levels)
if __name__=='__main__' or True:pass

# ================================================================ front end
def web(mat,A,B,t,n=9):
    """Plate between two curves, t thick."""
    rows=[]
    for i in range(n):
        a,b=A(i/(n-1)),B(i/(n-1));rows.append([a+Z*t,b+Z*t,b-Z*t,a-Z*t])
    loft(mat,rows)
def along(pts):
    P=[V(p) for p in pts]
    def f(t):
        t=min(t*(len(P)-1),len(P)-1.0001);i=int(t);return P[i].lerp(P[i+1],t-i)
    return f
def bush(at,level,seed,r=22,half=29):
    """Rubber bushing with outer shell and inner sleeve along Y."""
    x,y,z=at;Yv=V((0,1,0))
    if level<4:
        turn('zinc' if level==1 else 'patina',(x,y-half*.86,z),[(0,r-2.4),(0,r-.6),(1.5,r),(half*1.72-1.5,r),(half*1.72,r-.6),(half*1.72,r-2.4)],Yv,20,False)
        out_=half+(5 if level==3 else 0)
        for s in (-1,1):   # rubber shoulder, swollen and split when old
            turn('epdm',(x,y,z),[(s*half*.84,9),(s*half*.84,r-1.5+(3 if level==3 else 0)),(s*out_*.97,r-3+(4 if level==3 else 0)),(s*out_,r-6),(s*out_,9)][::1 if s>0 else -1],Yv,20,True)
        if level==3:
            for i,a in enumerate((.4,1.5,2.3,3.6,4.4,5.5)):
                for s in (-1,1):
                    p=V((x+cos(a)*9,y+s*(out_+.4),z+sin(a)*9));q=V((x+cos(a+.12)*(r-1),y+s*(out_-1.5),z+sin(a+.12)*(r-1)));pin('grease160' if i%2 else 'patina',p,q,1.3,5)
        turn('steel807' if level==1 else 'agedIron',(x,y-half-3,z),[(0,6),(0,9.4),(2*half+6,9.4),(2*half+6,6)],Yv,16,True)
    else:
        # torn: bare rusty shell, shredded rubber, sleeve hanging out of line
        turn('rust160',(x,y-half*.8,z),[(0,r-3),(0,r),(half*1.6,r),(half*1.6,r-3)],Yv,20,True)
        rg=random.Random(seed)
        for i in range(9):
            a=i*.7+rg.uniform(-.2,.2);b=V((x+cos(a)*(r-3),y+rg.uniform(-half,half)*.8,z+sin(a)*(r-3)));limb([b,b+V((-cos(a)*6,rg.uniform(-9,9),-sin(a)*6)),b+V((-cos(a)*rg.uniform(3,11),rg.uniform(-22,22),-sin(a)*rg.uniform(3,11)-5))],[4.5,3.6,1.2],'epdm',7)
        d=V((.22,1,-.30)).normalized();c=V((x+4,y+7,z-9));turn('steel807',c-d*(half+3),[(0,6),(0,9.4),(2*half+6,9.4),(2*half+6,6)],d,16,True)
def ball_joint(at,level,up=False,seed=3):
    """Stud pointing down (lower) or up. Boot fat, dry, then gone with the stud pulled out."""
    x,y,z=at;s=1 if up else -1;D=Z*s;p=V(at)
    turn('phosphate' if level<3 else 'patina',p-D*9,[(0,23),(1.5,25),(7,25),(8.5,23.5),(8.5,17)],D,24)
    if level<3:
        turn('epdm',p,[(-1,21),(3,22.5),(9,20),(13,14),(17,9.5),(19,8.6)],D,20)
        if level==2:turn('grime160',p,[(-.6,22),(3.2,23.3),(8,21.3)],D,20)
        turn('steel807',p+D*15,[(0,7.2),(5,7.2),(17,6),(17,6),(26,5.8),(26.5,5)],D,14)
    elif level==3:
        # boot split all round one side, grease thrown out
        turn('epdm',p,[(-1,21),(2,23.5),(5,23)],D,20)
        for i in range(10):
            a=i*.63;q=p+V((cos(a)*21,sin(a)*21,0))+D*4;limb([q,q+V((cos(a)*4,sin(a)*4,0))+D*6,q+V((cos(a)*(1 if i%3 else 9),sin(a)*(1 if i%3 else 9),0))+D*(14 if i%3 else 9)],[3.2,2.8,1],'epdm',7)
        ball(p+D*7,(15,15,9),'grease160',8);turn('patina',p+D*12,[(0,7.2),(8,7.2),(20,6),(29,5.8),(29.5,5)],(D+V((.12,.05,0))).normalized(),14)
    else:
        turn('rust160',p,[(-1,17),(0,24),(2,24),(2,17),(-6,16),(-6,.1)],D,20)   # empty socket
        for i in range(6):
            a=i*1.05+.3;q=p+V((cos(a)*20,sin(a)*20,0))+D*2;limb([q,q+V((cos(a)*5,sin(a)*5,0))+D*7,q+V((cos(a)*12,sin(a)*12,0))+D*5],[3.4,2.8,1],'epdm',7)
        e=(D+V((.55,-.35,0))).normalized();c=p+D*20+V((13,-9,0));ball(c,11,'steel807',10);turn('patina',c,[(8,8),(20,6.4),(38,5.8),(38.5,5)],e,14)
        ball(p+D*1,(13,13,5),'grease160',7)
@part
def lower():
    BJ=(-211,-100,-34);F=(115,228,21);R=(217,-151,11)
    def make(l):
        fr=[(-211,-99,-36),(-96,-2,-22),(18,70,-9),(82,130,9),(110,188,24)];rr=[(-211,-103,-36),(-70,-119,-26),(70,-122,-14),(160,-138,4),(217,-156,11)]
        def add():
            limb(fr,[20,17,16,16,19],'x',12);limb(rr,[20,17,16,16,19],'x',12)
            web('x',along(fr[:3]+[(50,95,0)]),along(rr[:3]+[(95,-122,-10)]),6,10)
            pin('x',(-211,-101,-52),(-211,-101,-20),29,20);pin('x',(115,196,21),(115,206,21),24,20);pin('x',(108,176,20),(114,200,21),17,14)
            for f,y in ((R,0),):pin('x',(f[0],y+f[1]-20,f[2]),(f[0],f[1]+20,f[2]),25,20)
        def cut():
            turn('x',(-52,-52,-60),[(0,30),(34,27),(70,27)],Z,28);turn('x',(30,-28,-60),[(0,17),(80,17)],Z,20)
            pin('x',(R[0],R[1]-60,R[2]),(R[0],R[1]+60,R[2]),21,20)
        skin='phosphate'
        body=draw(lambda:casting(skin,add,cut,voxel=4.2,soft=3,tris=1500))
        trim=draw(lambda:(turn(skin,(115,205,21),[(0,21),(0,25),(46,25),(46,21)],V((0,1,0)),20,True),bush(F,l,1),bush(R,l,2),ball_joint((-211,-101,-50),l,False)))
        whole=merge(body,trim)
        if l==1:return whole
        if l==2:
            return aged(whole,2)
        body=refine(merge(body),26 if l==3 else 30)
        # the long front leg folds down and back, both ends stay on their bolts
        def kink(p):
            t=ramp(p[...,1],-40,78)*ramp(-p[...,1],-178,-88);k=(1-np.abs(np.clip((p[...,1]-84)/90,-1,1)))**1.0
            w=t*k;return p+w[...,None]*np.array([-34.,-8,-66])+ (np.exp(-((p[...,1]-84)/11)**2)*t*9*np.sign(p[...,2]+8*0+20))[...,None]*np.array([0,0,1.])
        if l==3:
            return aged(merge(warp(body,kink),trim),3)
        pk=lambda p:tent(p[...,1],-30,136,198)*ramp(-p[...,1],-196,-150)*ramp(p[...,1],-40,40) if False else tent(p[...,1],-30,136,199)
        body=refine(body,18,lambda p:np.abs(p[...,1]-136)<60)
        return aged(merge(fold(body,(92,136,12),(.42,.9,.12),(0,0,1),(-24,-14,-58),pk,34,17,30,7,11,4),trim),4)
    pair('r50_lower',make,'2 surface rust and road grime, 3 front leg folded down, split bushings, torn ball joint boot, 4 front leg torn off at the bushing, rubber shredded, ball stud pulled out')
@part
def upper():
    def make(l):
        fr=[(-121,-30,-8),(-62,34,-2),(12,58,2),(75,64,2),(124,64,0)];rr=[(-121,-34,-8),(-62,-74,-3),(12,-92,2),(75,-92,2),(124,-90,0)]
        skin='phosphate'
        def add():
            limb(fr,[15,13,13,13,14],'x',12);limb(rr,[15,13,13,13,14],'x',12);limb([(98,64,2),(98,-90,2)],[14,14],'x',12)
            web('x',along(fr[:4]),along(rr[:4]),5,9);pin('x',(-121,-32,-21),(-121,-32,5),25,20)
            for y in (62,-131+41):pass
            pin('x',(126,50,0),(126,84,0),23,20);pin('x',(126,-116,0),(126,-84,0),23,20)
        def cut():
            turn('x',(40,-14,-40),[(0,31),(80,31)],Z,28);turn('x',(-22,-16,-40),[(0,20),(80,20)],Z,22)
            pin('x',(126,10,0),(126,120,0),19.4,20);pin('x',(126,-160,0),(126,-60,0),19.4,20)
        body=draw(lambda:casting(skin,add,cut,voxel=3.4,soft=3,tris=1400))
        trim=draw(lambda:(bush((126,67,0),l,5,20,25),bush((126,-104,0),l,6,20,25),ball_joint((-121,-32,-19),l,False)))
        if l==1:return merge(body,trim)
        if l==2:return aged(merge(body,trim),2)
        body=refine(body,18)
        if l==3:
            def kink(p):
                w=ramp(p[...,0],-104,-30)*ramp(-p[...,0],-100,-16)*ramp(-p[...,1],-58,40);w=w**.8;return p+w[...,None]*np.array([4.,30,-46])
            return aged(merge(warp(body,kink),trim),3)
        a,b=snap(body,(62,-88,2),(1,.12,.1),7,12,'512_core',2)
        # the rear leg has let go, the front leg and the cross tube still hold the arm together
        front=warp(a,lambda p:p+(ramp(-p[...,1],-60,92)**1.2*ramp(-p[...,0],-124,-40))[...,None]*np.array([-10.,6,-40]))
        b=warp(b,lambda p:p+(ramp(-p[...,0],-104,-62)*ramp(-p[...,1],40,84))[...,None]*np.array([6.,-4,20]))
        return aged(merge(front,b,trim),4)
    pair('r50_upper',make,'2 surface rust and grime, 3 rear leg folded down, split bushings and boot, 4 rear leg torn off at the bushing, ball stud pulled out')
def rod_end(at,level,axis,arm,seed):
    """Tie rod ball end: housing at `at`, stud along axis, neck towards arm."""
    p=V(at);D=V(axis).normalized();q=V(arm)
    pin('phosphate' if level<3 else 'patina',p,p+(q-p).normalized()*30,8.5,14)
    turn('phosphate' if level<3 else 'rust160',p-D*11,[(0,11),(1.5,14),(15,14.5),(17,12)],D,20)
    if level<4:
        if level<3:turn('epdm',p+D*5,[(0,14),(4,15),(9,12),(13,7.4)],D,18);turn('steel807',p+D*17,[(0,6.4),(12,5.2),(20,5),(20.5,4)],D,12)
        else:
            for i in range(8):
                a=i*.8;u,v=basis(D);w=u*cos(a)+v*sin(a);b=p+D*5+w*13;limb([b,b+w*4+D*4,b+w*(0 if i%2 else 8)+D*(9 if i%2 else 5)],[2.6,2.2,.9],'epdm',6)
            ball(p+D*7,10,'grease160',7);turn('patina',p+D*9,[(0,6.4),(20,5.2),(28,5),(28.5,4)],(D+q.normalized()*.0+V((.05,.12,0))).normalized(),12)
@part
def tie():
    A=(-218,9,-9);B=(214,-6,3)
    def make(l):
        e=l if l<4 else 3;rg=random.Random(4);skin='phosphate'
        mid=lambda t:V(A).lerp(V(B),t)+V((0,0,sin(t*pi)*9))
        def bar():
            loft(skin,circular([mid(t) for t in (.42,.5,.6,.72,.84,.93)],[8.4,8.4,8.6,8.6,8.4,8.8],14))
            loft(skin,circular([mid(t) for t in (.07,.16,.24)],[8.6,8.2,8.2],14))
        def ends():
            rod_end(A,e,(0,0,1),mid(.2),1);rod_end(B,e,(0,-1,0),mid(.8),2)
            # adjusting sleeve with its slot and two clamps
            a,b=mid(.15),mid(.45);d=(b-a).normalized();turn('zinc' if l<3 else 'patina',a,[(0,9),(0,11.6),((b-a).length,11.6),((b-a).length,9)],d,16)
            pin('dark',a+V((0,-9.4,0))+d*3,b+V((0,-9.4,0))-d*3,2.6,6)
            for t in (.12,.88):
                c=a.lerp(b,t);turn('phosphate' if l<3 else 'rust160',c-d*5,[(0,11.4),(0,14.6),(10,14.6),(10,11.4)],d,16,True);hexbolt(c+V((0,-16,10)),(0,-1,0),9,5,'zinc' if l<3 else 'patina',False,False);pin('phosphate' if l<3 else 'rust160',c+V((0,-16,10)),c+V((0,12,10)),4,8)
        s=draw(lambda:(bar(),ends()))
        if l==1:return s
        if l==2:return aged(s,2)
        if l==3:
            s=refine(s,20,lambda p:np.abs(p[...,0]-20)<110)
            f=lambda p:p+(1-np.sqrt(np.clip((p[...,0]-34)/215,-1,1)**2+.006)).clip(0)[...,None]*np.array([0,-26.,-66.])
            return aged(warp(s,f),3)
        s=refine(s,14,lambda p:np.abs(p[...,0]-60)<56);neck=lambda p:p+(np.exp(-((p[...,0]-62)/20)**2)*-.25)[...,None]*(p-np.array([62.,-1,6]))*[0,1,1]
        return aged(fold(warp(s,neck),(62,-1,6),(1,.1,.05),(0,.2,-1),(0,-34,-92),lambda p:tent(p[...,0],-205,62,202),17,8,18,5,6,3),4)
    pair('r50_tie',make,'2 rust and grime, 3 rod bent like a bow, boots split, 4 snapped in the middle, both halves hanging from their joints')
@part
def spring():
    def coil(l,mat,r,wire,z0,z1,turns,n=22):
        """Centre line of one coil spring as points."""
        P=[];N=int(turns*n)
        for i in range(N+1):
            t=i/N
            q={1:t,2:t,3:t-.10*sin(t*tau)-.055*sin(t*2*tau),4:t}[l]
            a=t*turns*tau;rr=r*(.94 if i in (0,N) else 1);P.append(V((rr*cos(a),rr*sin(a),z0+(z1-z0)*q)))
        return P
    def make(l):
        skin='phosphate';s=[]
        def seats():
            for z,d in ((-75,1),(75,-1)):
                turn('epdm',(0,0,z),[(0,42),(0,63),(5,64),(6.5,60),(6.5,42)][::1 if d>0 else 1] if d>0 else [(-6.5,42),(-6.5,60),(-5,64),(0,63),(0,42)],Z,30,True)
        P=coil(l,skin,53,8.2,-62,62,3.35)
        if l<4:s=draw(lambda:(seats(),loft(skin,circular(P,[8.2]*len(P),12))))
        else:
            k=int(len(P)*.47);lo,hi=P[:k],P[k:]
            # it lets go in the middle: the coils fall together and the two ends come to lie side by side, one on the other
            n_=22;ang=lambda p,da,dr,dz:V((p.x*cos(da)-p.y*sin(da),p.x*sin(da)+p.y*cos(da),p.z))*1+V((p.x,p.y,0)).normalized()*dr+Z*dz
            kick=lambda w:min(max((w-.89)/.11,0),1)**1.3;lo=[ang(p,.42*w,3*w+27*kick(w),-20*w-5*kick(w)) for p,w in ((p,(i/k)**2.6) for i,p in enumerate(lo))];hi=[ang(p,-.42*w,-3*w-20*kick(w),-14*w+9*kick(w)) for p,w in ((p,(1-i/len(hi))**2.6) for i,p in enumerate(hi))]
            s=draw(lambda:(seats(),loft(skin,circular(lo,[8.2]*len(lo),12)),loft(skin,circular(hi,[8.2]*len(hi),12))))
            for q,d in ((lo[-1],lo[-1]-lo[-2]),(hi[0],hi[0]-hi[1])):
                a,b=snap(s,q-d.normalized()*5,d,4,5,'512_core',6) if False else (s,None)
            s=merge(s,draw(lambda:[turn('512_core',q-d.normalized()*.2,[(0,8.3),(2.5,7.6),(5.5,3),(4,.1)],(d.normalized()+V((.25,.2,.1))).normalized(),10) for q,d in ((lo[-1],lo[-1]-lo[-2]),(hi[0],hi[0]-hi[1]))]))
        if l==1:return s
        if l==2:return aged(s,2)
        torn,s=only(s,'512_core');s=aged(s,l)
        # coils that touched rubbed each other bright
        return merge(s,torn)
    pair('r50_spring',make,'2 paint going, rust, 3 sagged with coils bunched together and rubbed bright, deep rust, 4 snapped, broken ends sprung aside')

def place(s,at,axis):
    """A part drawn around Z, stood on `at` along axis."""
    R=np.array(Z.rotation_difference(V(axis).normalized()).to_matrix());return [(m,p@R.T+np.array(at,float),n@R.T) for m,p,n in s]
def polarz(p):return np.arctan2(p[...,1],p[...,0]),np.hypot(p[...,0],p[...,1])
def runs(seed,top,bottom,r,count_=5,wide=.30):
    """Field of oil runs down a tube around Z: ragged ring at the seal, then streaks."""
    rg=random.Random(seed);R=[(-1+i*2*pi/count_+rg.uniform(-.4,.4),rg.uniform(.6,1)*wide,rg.uniform(.35,1)*(top-bottom)) for i in range(count_)]
    def f(p,n):
        a,_=polarz(p);h=top-p[...,2];b=.6-h/((top-bottom)*.16)+.5*noise(p,14,seed)
        for a0,w,l in R:
            d=np.abs((a-a0-.06*np.sin(h*.11+a0*3)+pi)%tau-pi);b=np.maximum(b,np.minimum(1-d/(w*(1-.3*np.clip(h/l,0,1))),(l-h)/9))
        return b
    return f
def tuck(z0,z1,z2,d):
    """Sideways kink of something standing on Z: nothing below z0, d at z1, nothing from z2."""
    d=np.array(d,float)
    def f(p):
        z=p[...,2];w=np.where(z<z1,ramp(z,z0,z1),1-ramp(z,z1,z2));return p+(w*(1-.12*np.exp(-((z-z1)/8)**2)))[...,None]*d
    return f
def eye(at,axis,r,half,level):
    """Shock eye: shell, rubber, sleeve."""
    a=V(axis).normalized();p=V(at)-a*half;torn=level==4
    turn('phosphate',p,[(0,r-3),(0,r),(half*2,r),(half*2,r-3)],a,18,True)
    turn('epdm',p-a*(1 if torn else 3),[(0,9),(0,r-3.2),(half*2+6 if not torn else half*1.1,r-3.2),(half*2+6 if not torn else half*1.1,9)],a,18,True)
    turn('steel807',p-a*6,[(0,5.6),(0,8.6),(half*2+12,8.6),(half*2+12,5.6)],a,12,True)
def damper(l,H):
    """Tube, dust cover, rod. H: heights of foot, tube top, cover bottom, cover top, stud end; r tube, R cover."""
    foot,seal,cb,ct,end,r,R=H
    def body():
        turn('phosphate',(0,0,0),[(foot,.1),(foot,r*.72),(foot+3,r*.93),(foot+6,r),(seal-5,r),(seal-1,r*.93),(seal,r*.8),(seal,7)],Z,26)
        turn('steel807',(0,0,foot+9),[(0,r+.1),(1,r+1.2),(3,r+1.2),(4,r+.1)],Z,26)
    def cover():
        turn('phosphate',(0,0,0),[(cb,R-1.6),(cb,R),(ct-9,R),(ct-3,R*.88),(ct,R*.5),(ct,8),(ct-2,8),(ct-4,R*.8),(ct-10,R-1.6)],Z,28,True)
    def rod():
        turn('chrome' if l<4 else 'steel807',(0,0,0),[(seal-4,6.8),(ct,6.8),(end-4,6.8),(end-4,6.8)],Z,12)
    def seal_():
        if l<4:turn('epdm',(0,0,seal-.5),[(0,r*.74),(2.4,r*.7),(4.4,8.5),(4.4,7)],Z,20)
        else:   # blown out and hanging round the rod
            turn('epdm',(3,-2,seal+17),[(0,8),(0,15),(4,14),(5,8)],V((.35,-.2,1)).normalized(),18,True)
            turn('zinc',(2,1,seal+8),[(0,11.5),(0,13.5),(2,13.5),(2,11.5)],V((-.3,.3,1)).normalized(),18,True)
            for i in range(6):
                a=i*1.1;b=V((cos(a)*r*.7,sin(a)*r*.7,seal-1));limb([b,b+V((cos(a)*5,sin(a)*5,7)),b+V((cos(a)*(12 if i%2 else 3),sin(a)*(12 if i%2 else 3),11))],[2.6,2.2,.8],'epdm',6)
    return [draw(f) for f in (body,cover,rod,seal_)]
def oily(l,H,sway,seed,parts,ends):
    """Turn the four pieces of damper() into one level."""
    body,cover,rod,sl=parts;foot,seal,cb,ct,end,r,R=H
    if l==1:return merge(body,cover,rod,sl,ends)
    if l==2:return merge(aged(merge(body,cover,ends),2),recolour(rod,chrome='c180plate'),recolour(sl,epdm='scuff'),draw(lambda:turn('grime160',(0,0,seal-14),[(0,r+.1),(2,r+.7),(9,r+.8),(12,r+.1)],Z,20)))
    tube=refine(only(body,'phosphate')[0],15,lambda p:p[...,2]>foot+8)
    tube=recolour(tube,phosphate='c180rustA' if l==3 else 'c180rustO')
    if l==3:
        tube=swap(tube,'c180oil','c180rustA');beads=draw(lambda:[drip('wetoil160',(cos(a)*r,sin(a)*r,seal-3),q,2.3,i) for i,(a,q) in enumerate(((-1.0,(seal-foot)*.55),(.5,(seal-foot)*.3),(-2.3,(seal-foot)*.4),(2.2,(seal-foot)*.5)))]);tube=merge(tube,beads)
        drops=draw(lambda:[ball((cos(a)*r*.75,sin(a)*r*.75,foot+1),(3,3,5),'wetoil160',6) for a in (.4,2.2,4.3)])
        c=refine(cover,24);c=warp(c,dent((R*.7,-R*.75,(cb+ct)/2),(R*.8,R*.8,(ct-cb)*.33),(-R*.34,R*.36,0)))
        return merge(tube,drops,aged(merge(c,only(body,'phosphate')[1],ends),3),recolour(rod,chrome='c180plate'),recolour(sl,epdm='wetoil160'))
    k=tuck(seal-(seal-foot)*.42,seal+12,ct+6,sway)
    c=refine(cover,17);c=tear(c,lambda p,n:np.minimum(1.25-np.abs((polarz(p)[0]-atan2(sway[1],sway[0])+pi)%tau-pi),((ct-9-p[...,2])/14))*9-3+3*noise(p,13,seed),0.0001,'c180rust','c180rustB',0.)
    c=warp(c,lambda p:p+(ramp(-p[...,2],-ct,-cb)**1.3)[...,None]*(np.array([-.16,-.12,0])*1.*R+.10*R*np.stack((noise(p,30,3),noise(p,30,4),p[...,2]*0),-1)))
    wet=draw(lambda:[drip('wetoil160',(cos(a)*r,sin(a)*r,seal-4),rr,2.6,i) for i,(a,rr) in enumerate(((.3,60),(1.5,38),(2.9,70),(4.4,50)))])
    s=warp(refine(merge(tube,rod,sl,wet),18,lambda p:np.abs(p[...,2]-seal)<70),k)
    return merge(recolour(s,steel807='c180plate'),aged(merge(warp(c,k),only(body,'phosphate')[1],ends),4))
@part
def shock():
    O=(-14.5,5,-70);D=V((.135,-.044,1)).normalized();H=(-90,72,76,176,231,21.5,39)
    def make(l):
        def ends():
            for h,g in ((180,17),(200,17)):turn('epdm' ,(0,0,h),[(0,8),(0,g),(3,g+1.5),(9,g),(9,8)],Z,18,True)
            turn('zinc',(0,0,190.5),[(0,7),(0,21),(2.4,21),(2.4,7)],Z,20,True);turn('zinc',(0,0,211),[(0,7),(0,20),(2.4,20),(2.4,7)],Z,20,True);turn('zinc',(0,0,213.4),[(0,10.5),(7,10.5),(8,9)],Z,6)
            turn('phosphate',(0,0,-101),[(0,.1),(0,6),(12,6)],Z,12);turn('epdm',(0,0,-97),[(0,6),(0,14),(7,15),(7,6)],Z,16,True)
        return place(oily(l,H,(30,-26,0),3,damper(l,H),draw(ends)),O,D)
    pair('r50_shock',make,'2 dusty and rusty, 3 oil running down the tube, dust cover dented, 4 rod and tube bent, seal blown out, dust cover torn open, oil soaked. The gear1500 grade sleeve still fits all levels')
@part
def rearshock():
    A=V((-64,-57,-136));B=V((61,55,125));D=(B-A).normalized();L=(B-A).length;ax=V((0,.93,-.36))
    H=(20,122,120,L-24,L-14,20.5,29)
    def make(l):
        inv=D.rotation_difference(Z);a=inv@ax
        ends=draw(lambda:(eye((0,0,0),a,18,20,l),eye((0,0,L),a,18,20,l),pin('phosphate',(0,0,14),(0,0,24),10,12),pin('phosphate',(0,0,L-28),(0,0,L-14),10,12)))
        return place(oily(l,H,(24,20,0),7,damper(l,H),ends),A,D)
    pair('r50_rearShock',make,'as r50_shock, with an eye at both ends')
def bar(mat,pts,r,n=12,smooth=2):return draw(lambda:tube(mat,pts,r,n,smooth))
@part
def bars():
    half=[(0,156,46),(180,151,46),(300,141,49),(395,124,46),(450,88,41),(474,72,34),(525,24,22),(556,-24,17),(580,-90,11),(603,-150,2)]
    pts=[(-x,y,z) for x,y,z in half[:0:-1]]+half
    rhalf=[(0,-181,-29),(98,-170,-24),(118,-163,-16),(152,-142,10),(183,-132,20),(300,-124,20),(372,-110,20),(430,-78,20),(476,13,20),(500,110,18),(523,170,17)]
    rpts=[(-x,y,z) for x,y,z in rhalf[:0:-1]]+rhalf
    for key,P,ends,mounts in (('r50_sway',pts,'link',(395,122,47)),('r50_rearBar',rpts,'eye',(300,-124,20))):
        def make(l):
            hw=[]
            def fit(s):
                x,y,z=P[-1];x*=s
                if ends=='link':
                    q=V((x,y-2,z));turn('phosphate',q-Z*8,[(0,6),(0,15),(16,15),(16,6)],Z,16,True)
                    if not(l==4 and s>0):
                        pin('zinc',(x,y-2,-58),(x,y-2,26),5,10)
                        for h in (-46,-22,12):turn('epdm',(x,y-2,h),[(0,5),(0,12),(2,13.5),(8,12),(8,5)],Z,14,True)
                        hexbolt((x,y-2,24),Z,17,5,'zinc',False,False)
                    else:pin('zinc',(x,y-2,-58),(x+3,y-4,2),5,10);turn('epdm',(x,y-2,-46),[(0,5),(0,12),(2,13.5),(8,12),(8,5)],Z,14,True)
                else:
                    q=V((x,y+8,z));turn('phosphate',q-X*9,[(0,7),(0,17),(18,17),(18,7)],X,16,True);turn('epdm',q-X*11,[(0,5),(0,11),(22,11),(22,5)],X,12,True)
                m=V((mounts[0]*s,mounts[1],mounts[2]));block_=lambda mt,w,d,h,c:prism(mt,[(c.x-w/2,c.y-d/2),(c.x+w/2,c.y-d/2),(c.x+w/2,c.y+d/2),(c.x-w/2,c.y+d/2)],c.z-h/2,c.z+h/2,'z',2)
                block_('epdm',34,36,36,m);block_('phosphate',26,44,41,m)
            both=draw(lambda:(fit(1),fit(-1)));s=bar('phosphate',P,11.8)
            if l==1:return merge(s,both)
            if l==2:return aged(merge(s,both),2)
            s=refine(s,40)
            if l==3:
                m0,m1=(412,602) if ends=='link' else (316,512);bend=lambda p:p+(np.sin(np.clip((p[...,0]-m0)/(m1-m0),0,1)*pi)**1.4)[...,None]*np.array([34.,-30,92])
                return aged(merge(warp(s,bend),both),3)
            yz=(-126,20) if ends=='eye' else (145,48);s=refine(s,16,lambda p:np.abs(p[...,0]-255)<50)
            return aged(merge(fold(s,(255,*yz),(1,.05,.05),(0,.1,-1),(0,-14,-78),lambda p:tent(p[...,0],-60,255,mounts[0]-16),20,11.8,24,6,8,5),both),4)
        build(key,make,'2 rust, 3 one arm bent up, 4 bar broken beside its bushing, hanging by a strip'+(', end link broken' if ends=='link' else ''),(1,2,3,4))
@part
def knuckle():
    base=merge(thin(only(read('r6knuckle1'),'iron111')[0],.24),only(read('r6knuckle1'),'satin111','steel807','dark')[0])
    def make(l):
        if l==2:return aged(base,2,steel807='c180plate',satin111='c180plate')
        s=refine(base,20,lambda p:(p[...,1]<-45)|(p[...,0]>22))
        spindle=lambda p:p+(ramp(p[...,0],14,34)*np.clip(p[...,0]-14,0,80))[...,None]*np.array([0,0,-.30])
        arm=lambda p:p+(ramp(-p[...,1],40,120)*np.clip(-p[...,1]-40,0,140))[...,None]*np.array([.30,0,-.42])
        if l==3:
            s=warp(warp(s,arm),spindle)
            return aged(s,3,satin111='c180straw',steel807='c180plate')
        core,sp=snap(s,(43,0,0),(1,.1,-.2),4,6,'512_core',2)
        arm_,core=snap(core,(0,-92,-62) if False else (-4,-86,-20),(0,-1,0),6,9,'512_core',4)[::-1]
        arm_=move(arm_,(0,0,0),((1,.2,.1),20),(-4,-86,-34))
        sp=move(sp,(0,0,0),((0,1,.1),17),(43,0,-23))
        ta,s=only(merge(core,arm_,sp),'512_core');return merge(aged(s,4,satin111='c180plate'),recolour(ta,q512='steel807',q512_core='x') if False else ta)
    build('r6knuckle1',make,'2 surface rust, 3 spindle and steering arm bent down, spindle blued, 4 spindle sheared off, steering arm broken',tris=10582)
    for q in 'LR':
        for l in (2,3,4):
            s=move(make(l),(-19.5,59.5,-1.5));save(f'r50_knuckle{q}_c{l}',s if q=='R' else mirror(s))
        note('r50_knuckle'+q,'loose spindle, same as r6knuckle1')
@part
def leaf():
    for kind in (1,2):
        base=read(f'r6leaf{kind}');steel='agedIron' if kind==1 else 'phosphate'
        def make(l):
            if l==2:return aged(base,2)
            lf,hw=only(base,steel);lf=refine(lf,70)
            islands=[pick(lf,lambda c,m,z0=z0,z1=z1:(c[:,2]-(c[:,1]**2)*2.2e-4>z0)&(c[:,2]-(c[:,1]**2)*2.2e-4<=z1)) for z0,z1 in ()]
            def wind(p):   # S-shaped wind-up between the held clamp and eyes
                y=p[...,1];w=np.sin(np.clip((np.abs(y)-60)/545,0,1)*pi)**1.5;return p+(w*np.where(y>0,-82.,62.))[...,None]*np.array([0,0,1.])
            clips,hw=pick(hw,lambda c,m:(np.abs(np.abs(c[:,1])-298)<14))
            if l==3:
                clip2=merge(warp(pick(clips,lambda c,m:c[:,1]>0)[0],wind),move(warp(pick(clips,lambda c,m:c[:,1]<0)[0],wind),(9,-16,-6),((0,1,.4),24),(0,-298,20)))
                s=warp(lf,wind);s=warp(s,lambda p:p+(ramp(-p[...,1],150,520)*np.clip((-p[...,2]+p[...,1]**2*2.6e-4-8)/40,0,1))[...,None]*np.array([3.,0,-20]))
                return merge(aged(merge(s,clip2,hw),3))
            lf=refine(lf,24,lambda p:np.abs(p[...,1]+232)<60)
            lf=warp(lf,lambda p:p+(ramp(p[...,1],120,560)*np.clip((-p[...,2]+p[...,1]**2*2.6e-4-8)/40,0,1))[...,None]*np.array([14.,0,-30]))
            br=fold(lf,(0,-232,14),(.12,-1,.22),(0,0,-1),(8,0,-74),lambda p:tent(-p[...,1],70,232,610),40,24,60,11,15,3,4)
            return aged(merge(br,pick(clips,lambda c,m:c[:,1]>0)[0],hw),4)
        build(f'r6leaf{kind}',make,'2 rust, 3 wound up into an S, leaves apart, one clip off, 4 leaves broken between axle and front eye, folded down and hanging together by a strip',tris=count(base))
        if kind==1:
            R=np.array([[0,1,0],[-1,0,0],[0,0,1]],float)
            for l in (2,3,4):
                s=[(m,(p*[.92,.914,.84])@R.T,unit(n/[.92,.914,.84])@R.T) for m,p,n in make(l)];s=move(s,(0,0,-64))
                save(f'r50_leafL_c{l}',s);save(f'r50_leafR_c{l}',s)
            for q in 'LR':note('r50_leaf'+q,'loose leaf spring, same as r6leaf1')
@part
def links():
    def arms(l,A,B,C,D_,r,R,half,ax1,ax2):
        z=lambda a,b,t,d:V(a).lerp(V(b),t)+V(d)*sin(t*pi)
        d1={3:(-10,0,-64),4:(-4,0,-20)}.get(l,(0,0,0));d2={3:(24,0,26),4:(30,0,40)}.get(l,(0,0,0))
        def ends():
            for p,ax in ((A,ax1),(B,ax1),(C,ax2),(D_,ax2)):eye(p,ax,R,half,l)
        t=bar('phosphate',[z(A,B,i/12,d1) for i in range(13)],r,14,0);u=bar('phosphate',[z(C,D_,i/8,d2) for i in range(9)],r*.8,12,0);e=draw(ends)
        if l==1:return merge(t,u,e)
        if l<4:return aged(merge(t,u,e),l)
        m=z(A,B,.52,d1);t=refine(t,18,lambda p:np.abs(p[...,1]-m.y)<56)
        return aged(merge(fold(t,m,(0,1,.05),(0,0,-1),(-10,0,-74),lambda p:tent(p[...,1],A[1]+22,m.y,B[1]-22),24,r,30,7,11,3),u,e),4)
    for l in (1,2,3,4):
        s=arms(l,(0,0,0),(12,518,8),(-82,43,204),(-244,403,183),17,34,34,X,X);q='' if l==1 else f'_c{l}'
        pins=draw(lambda:[pin('zinc',V(c)-X*47,V(c)+X*47,11,12) for c in ((0,0,0),(12,518,8),(-82,43,204),(-244,403,183))]) if l<4 else []
        if l>1:pins=aged(pins,l) if pins else pins
        s=merge(s,pins);save(f'r6leaf3{q}',s,384);save(f'r6leafLH{q}',mirror(s),384)
    for k in ('r6leaf3','r6leafLH'):note(k,'base rebuilt too. 2 rust, 3 lower arm bent like a bow, 4 lower arm folded and torn nearly through, bushings gone')
    def loose(l):return arms(l,(-19,-265,-37),(-18,255,-29),(-87,-188,48),(93,112,-16),16,27,24,X,V((.95,.05,-.3)))
    pair('r50_link',loose,'loose four-link arms, as r6leaf3')
@part
def axle():
    # the base is drawn by rear186.py. s: tubes, perches and flanges, h: the centre
    def make(l,k=1.):
        f=lambda c,m:np.abs(c[:,0])>181
        b=read('r6axle1');s,h=pick(b,f);x=lambda p:p*np.array([k,1,1])
        return thin(h,.62) if l>1 else h,warp(s,x) if k!=1 else s
    def level(l,k):
        h,s=make(l,k);w=664*k
        if l==1:return merge(h,s)
        if l==2:return aged(merge(h,s),2)
        s=refine(s,60)
        if l==3:
            # right tube bent up, its flange still on the shaft line
            f=lambda p:p+(ramp(p[...,0],150,390*k)*(1-ramp(p[...,0],390*k,600*k)))[...,None]*np.array([0,-14.,64.])
            s=warp(s,f);r=merge(swap(aged(h,3),'c180oil','c180rustB'),s,draw(lambda:[drip('wetoil160',(x,-10,-126),18,4,i) for i,x in enumerate((-30,24))]))
            return aged(r,3)
        s=refine(s,34,lambda p:np.abs(p[...,0]-330*k)<90);inside=draw(lambda:pin('c180gear',(150,0,-4),(330*k,0,-34),16,14) or pin('c180gear',(330*k,0,-34),(500*k,0,-6),16,14))
        s=fold(s,(330*k,0,0),(1,.1,.15),(0,.25,-1),(0,-8,-40),lambda p:tent(p[...,0],140,330*k,600*k),46,44,60,13,20,3,3)
        t,s=only(s,'512_core');h=swap(aged(h,4),'c180oil','c180rust');s=merge(s,draw(lambda:[drip('wetoil160',(310*k+i*14,-6,-68),18+i*5,4,i) for i in range(3)]))
        t=stain(t,'c180burnt',lambda p,n:34-np.hypot(p[...,1]+8*tent(p[...,0],140,330*k,600*k),p[...,2]+40*tent(p[...,0],140,330*k,600*k)));return merge(aged(merge(h,s),4),[(('steel807' if m=='512_core' else m),a_,b_) for m,a_,b_ in t],inside)
    global CAP
    CAP=18000
    for l in (2,3,4):save(f'r6axle1_c{l}',level(l,1.),368)
    for l in (1,2,3,4):save(f'r50_axle_c{l}',level(l,1.095),376)
    note('r6axle1','2 rust, 3 right tube bent up, oil round the centre, 4 right tube broken through with the shaft showing, oil');note('r50_axle','loose housing, as r6axle1',(1,2,3,4));CAP=3000

# ================================================================ brakes and hubs
def disc_face(l,x,sgn,ri,ro,seed,back):
    """Closed ring with a grooved working face at x, plain back at `back`."""
    rg=random.Random(seed);prof=[(ri,0)];bands=[]
    if l==2:
        r=ri+4
        while r<ro-7:
            w=rg.uniform(7,13);prof+=[(r,0),(r+.6,-.7),(r+1.6,-.7),(r+2.2,0)];r+=w
        prof+=[(ro-1,0),(ro,-.8)]
    else:
        prof+=[(ri+3,0),(ri+3.6,-1.7)];r=ri+6
        while r<ro-10:
            d=rg.uniform(.9,2.6);w=rg.uniform(3.5,8.5);prof+=[(r,-1.7),(r+1,-1.7-d),(r+2.6,-1.7-d),(r+3.4,-1.6)];r+=w
        prof+=[(ro-3.4,-1.8),(ro-3,.5),(ro-.6,.5),(ro,-.4)]
    def go():
        k=[(x+sgn*h,r) for r,h in prof]+[(back,ro),(back,ri)]
        turn('steel807',(0,0,0),k if sgn<0 else k[::-1],X,64 if l>2 else 48,True)
    return draw(go)
def chunk(s,dist,ang,seed,jag=6,cap='512_core'):
    """Break a piece off the rim beyond a chord."""
    d=V((0,cos(ang),sin(ang)));return snap(s,d*dist,d,jag,14,cap,seed)[0]
def cracked(s,ang,gap,seed,cap='512_core',jag=5):
    """Cracked right across. It gapes on one side, the other side still holds."""
    d=V((0,-sin(ang),cos(ang)));far=tuple(V((0,cos(ang),sin(ang)))*-140);a,b=snap(s,(0,0,0),d,jag,16,cap,seed);w=gap/280/2*180/pi;return merge(move(a,(0,0,0),(X,-w),far),move(b,(0,0,0),(X,w),far))
@part
def disc():
    global CAP
    for kind,ro in ((1,142),(2,153)):
        base=read(f'r6disc{kind}');rest,_=pick(base,lambda c,m:(m!='alloy')&(m!='aluminium111')&(m!='c')&~((m=='phosphate')&(c[:,0]<-1.5)&(np.hypot(c[:,1],c[:,2])>88)&(kind==2)))
        def make(l):
            ri=83
            out=disc_face(l,-2,1,ri,ro,3,-8.4);inn=disc_face(l,-21,-1,ri,ro,4,-14.6)
            if kind==2:   # drillings, open in the new disc, packed with dust here
                def holes():
                    for j,(r,n) in enumerate(((98,14),(114,16),(130,18),(144,20))):
                        for i in range(n):
                            a=tau*i/n+j*.13;d=(1.9 if l>2 else .4);p=V((0,r*cos(a),r*sin(a)));turn('dark' if l<4 else 'c180rust',p+X*(-2-d-.9),[(0,3.9),(1.2+ (0 if l>2 else .3),3.9)],X,8);turn('dark' if l<4 else 'c180rust',p+X*(-21+d+.9),[(0,3.9),(1.2+(0 if l>2 else .3),3.9)],-X,8)
                hs=draw(holes)
            else:hs=[]
            f=refine(merge(out,inn),34) if l>2 else merge(out,inn)
            if l==2:return merge(f,hs,aged(rest,2))
            f=bands(f,lambda c:np.hypot(c[:,1],c[:,2]),ri,ro)
            f=stain(f,'c180ironB',lambda p,n:np.hypot(p[...,1],p[...,2])-ro+4)
            s=merge(f,hs,aged(rest,l))
            if l==3:return s
            s=chunk(s,ro*.70,2.25,3);s=chunk(s,ro*.86,.35,5,5);return cracked(s,.95,13,6)
        CAP=6800 if kind==1 else 8800   # thinning a grooved face leaves flat wedges in it
        build(f'r6disc{kind}',make,'2 light grooves, rusty edge, 3 deep grooves, blue heat spots, rusty lip left standing, 4 cracked right across with chunks missing',tris=count(base));CAP=3000
@part
def drum():
    global CAP
    for kind in (1,2,3):
        base=read(f'r6drum{kind}');rest=pick(base,lambda c,m:~((m=='satin111')&(c[:,0]<-3)&(np.hypot(c[:,1],c[:,2])>100)))[0]
        skin={1:'agedIron',2:'phosphate',3:'iron111'}[kind]
        rest=thin(rest,.62)
        def make(l):
            rg=random.Random(4);prof=[(-54,125)];x=-51
            while x<-7:
                d=rg.uniform(.6,1.0) if l==2 else rg.uniform(1.4,3.4);w=rg.uniform(4,8);prof+=[(x,125),(x+.8,125+d),(x+2,125+d),(x+2.8,125)] if l==2 else [(x,126.6),(x+.8,126.6+d),(x+2.2,126.6+d),(x+3,126.4)];x+=w
            prof+=[(1.5,125),(1.5,128.5),(-54,128.5)]
            wall=draw(lambda:turn('steel807',(0,0,0),prof[::-1],X,64,True))
            if l==2:return merge(wall,aged(rest,2) if kind==1 else recolour(aged(rest,2),**{}))
            wall=bands(refine(wall,40),lambda c:c[:,0],-54,0)
            if l==3:return merge(wall,aged(rest,3))
            s=merge(wall,aged(rest,4));s=chunk(s,104,2.4,3,8);return cracked(s,.9,13,6,'512_core',7)
        CAP=6000;build(f'r6drum{kind}',make,'2 scored wall, surface rust, 3 deep scoring, blue heat spots, 4 cracked across the hub, chunk of the rim missing',tris=count(base));CAP=3000
@part
def pads():
    for n,g in [(n,g) for n in (1,2) for g in ('','2','3','4')]:
        W=read(f'br90pad{n}W{g}');s=1 if n==1 else -1;face=-27.0 if n==1 else -6.0
        # everything on the lining side of the steel goes
        plate=pick(W,lambda c,m:((c[:,0]-face)*s<.35)&~((m=='agedIron')&((c[:,0]-face)*s>-2)))[0];paint=[m for m,_,_ in plate if m not in('steel807','512_dark','dark')];paint=next((m for m in ('blue','red','dichromate') if m in paint),'phosphate')
        plate=refine(plate,24,lambda p:True|(p[...,0]>0));plate=warp(plate,lambda p:p+(np.abs(p[...,2]/50)**2)[...,None]*np.array([2.4*s,0,0]))
        rub=lambda p,n_:np.minimum((p[...,0]-face)*s*3+1.2,1)-1.25*(np.abs(p[...,2])>47)-1.5*(np.abs(p[...,1])>14.5)+.4*noise(p,12,n)
        plate=recolour(plate,**{paint:dict(blue='c180blueB',red='c180emberB').get(paint,'c180rustB'),'alloy':'c180plate','agedIron':'c180ironB','zinc':'c180plate','patina':'c180rustB'})
        def scored():
            # chewed steel with ridges running the way the disc turns
            rows=[];y=-14
            rg=random.Random(n);Y_=[(-14.5+i*2.417,rg.uniform(-.3,.5) if i%2 else rg.uniform(1.1,2.0)) for i in range(13)]
            for z in (-47,-30,-12,6,24,47):
                b=2.4*(z/50)**2
                rows.append([V((face+s*(h*(1-.35*abs(z)/47)+b),y,z)) for y,h in Y_]+[V((face-s*(1-b),15,z)),V((face-s*(1-b),-15,z))])
            loft('steel807',rows if s>0 else [r[::-1] for r in rows])
        sc_=draw(scored);sc_=bands(sc_,lambda c:c[:,1],-15,15)
        def crumbs():
            for (y0,y1,z0,z1,h) in ((-14,-3,31,45,4.6),(4,13,-44,-37,3.2)):prism('512_ash',[(y0,z0),(y1,z0+3),(y1-2,z1),((y0+y1)/2,z1-4),(y0+1,z1)],*(sorted((face+s*(1.5),face+s*(h+1.5)),reverse=s<0)),'x',.8)
        save(f'br90pad{n}N{g}_c4',merge(plate,sc_,draw(crumbs)),count(W))
        note(f'br90pad{n}N{g}','2 grooved, about half left, 3 almost through, 4 lining gone, bare scored and blued steel, a crumb in the corner. Same meshes as before for 2 and 3',(2,3,4),{2:f'br90pad{n}M{g}',3:f'br90pad{n}W{g}'})
@part
def shoes():
    for n,g in [(n,g) for n in (1,2) for g in ('','2','3','4')]:
        W=read(f'br90shoe{n}W{g}');M=read(f'br90shoe{n}M{g}');s=-1 if n==1 else 1
        body=pick(W,lambda c,m:~((m=='scuff')|(m=='512_groove')|((m=='patina'))))[0]
        ln=pick(M,lambda c,m:m=='512_ash')[0]
        paint=[m for m,_,_ in body if m in('blue','red','dichromate')] or ['phosphate']
        body=aged(body,3,**painted(3))
        # bare table: chewed ridges where the lining was
        def table():
            rows=[];rg=random.Random(n);X_=[(-13.5+i*1.5,rg.uniform(.2,1.4)*(1 if i%2 else -.2)) for i in range(19)]
            for i in range(17):
                a=radians(-58+116*i/16);rows.append([V((x,s*cos(a)*(113.2+h),sin(a)*(113.2+h))) for x,h in X_]+[V((13.5,s*cos(a)*112,sin(a)*112)),V((-13.5,s*cos(a)*112,sin(a)*112))])
            loft('steel807',rows)
        T=draw(table);T=bands(T,lambda c:c[:,0],-14,14)
        # what is left of the lining: a broken end piece, lifted off the table
        ln=refine(ln,30);k=snap(ln,(0,s*70,-52),(0,0,1),7,14,'512_dark',3)[0];k=move(k,(0,s*2.5,-1),(X,s*3.5),(0,s*62,-96))
        r=merge(body,T,k)
        save(f'br90shoe{n}N{g}_c4',r,count(W))
        note(f'br90shoe{n}N{g}','2 grooved lining, 3 worn to the table, 4 lining broken away except a loose end, bare chewed steel. Same meshes as before for 2 and 3',(2,3,4),{2:f'br90shoe{n}M{g}',3:f'br90shoe{n}W{g}'})
@part
def hubs():
    global CAP
    base={k:thin(read(k),.80) for k in ('r6hub1','r6rearHub1')}
    grease=lambda sd,reach:(lambda p,n:(lambda a,r:np.maximum((44-r)/12+.7*noise(p,14,sd),np.max([np.minimum(1-np.abs((a-a0+pi)%tau-pi)/.16,(r1-r)/9) for a0,r1 in ((.5,64),(1.9,58),(2.8,67),(4.1,60),(5.3,66))],0)))(np.arctan2(p[...,2],p[...,1]),np.hypot(p[...,1],p[...,2]))-reach*(p[...,0]>30)-3*(p[...,0]<-60))
    for key in base:
        rear=key=='r6rearHub1'
        def make(l):
            s=base[key]
            if l==2:
                return merge(aged(s,2,steel807='c180plate'),draw(lambda:turn('grime160',(-7.8 if not rear else 7.2,0,0),[(0,35),(1.6,35.4),(2.2,39),(0,43)],X,28)))
            shaft,s=pick(s,lambda c,m:(m=='phosphate')&(c[:,0]<20)&(np.hypot(c[:,1],c[:,2])<22)) if rear else ([],s)
            studs=lambda a0:(lambda c,m:(np.abs((np.arctan2(c[:,2],c[:,1])-a0+pi)%tau-pi)<.36)&(np.hypot(c[:,1],c[:,2])>44)&(c[:,0]>3))
            A0=atan2(18,-54)
            if l==3:
                bent,s=pick(s,studs(A0));bent=warp(refine(bent,12),lambda p:p+(np.clip(p[...,0]-9,0,90)**1.35*.11)[...,None]*np.array([0,-.8,.35]))
                s=aged(s,3);a_,s=pick(s,lambda c,m:(np.hypot(c[:,1],c[:,2])<44)&(c[:,0]>-60)&(m!='c180ironB'));s=merge(s,swap(a_,'c180greased','c180plate','c180rustB'))
                blobs=draw(lambda:[ball((-7+22*(i%2),44*cos(i*1.3),44*sin(i*1.3)),(4,8,7),'grease160',7) for i in range(6)])
                sh=aged(warp(refine(shaft,45),lambda p:p+(np.sin(np.clip((p[...,0]+560)/520,0,1)*pi))[...,None]*np.array([0,9.,-34])),3) if rear else []
                return merge(s,blobs,aged(bent,3),sh)
            # flange broken with two studs gone, bearing fallen apart
            gone=pick(s,studs(A0))[0];s=pick(s,studs(A0))[1]
            s=pick(s,lambda c,m:((m=='satin111')&(c[:,0]<-30)&(c[:,1]>-6))|((m=='steel807')&(c[:,0]<-38)))[1]
            fl,s=pick(s,lambda c,m:(m=='iron111'));fl=refine(fl,24)
            d=V((0,cos(A0-.1),sin(A0-.1)));fl=snap(fl,d*43,d,6,12,'steel807',2)[0]
            tn,fl=only(fl,'steel807')
            race=draw(lambda:(turn('c180rustB',(-44,3,-5),[(0,31),(0,37.5),(7,37.5),(7,32)],V((1,.16,.12)).normalized(),24,True),[ball((-43+i%3,29*cos(3.3+i*.42)+(i%2)*2,29*sin(3.3+i*.42)-3),4.1,'steel807',7) for i in range(4)],turn('c180rust',(-36,0,0),[(0,20),(0,24),(9,24),(9,20)],X,20,True)))
            stub=draw(lambda:turn('steel807',(-10,54*cos(A0+1.257),54*sin(A0+1.257)),[(0,5.6),(18,5.6),(20,4),(21.5,1)],X,10))
            other=pick(s,studs(A0+1.257))[1]
            r=aged(merge(other,fl),4,satin111='c180plate');a_,r=pick(r,lambda c,m:(np.hypot(c[:,1],c[:,2])<44)&(c[:,0]>-60)&(m!='c180ironB'));r=merge(r,swap(a_,'c180greased','c180plate','c180rustB'))
            if not rear:return merge(r,tn,race)
            shaft=refine(shaft,20,lambda p:np.abs(p[...,0]+190)<110)
            tw=lambda p:(lambda k,q:np.stack((p[...,0],(p[...,1]*np.cos(k)-p[...,2]*np.sin(k))*q,(p[...,1]*np.sin(k)+p[...,2]*np.cos(k))*q),-1))(2.4*np.exp(-np.abs(p[...,0]+190)/60)*np.sign(p[...,0]+190)*(1-np.exp(-np.abs(p[...,0]+190)/14)),1-.36*np.exp(-((p[...,0]+190)/30)**2))
            br=fold(warp(shaft,tw),(-190,0,0),(1,.1,.1),(0,.3,-1),(0,-12,-46),lambda p:tent(p[...,0],-575,-190,-30),18,14,26,6,8,4)
            return merge(r,tn,race,aged(br,4))
        CAP=3900
        build(key,make,'2 rust, grease ring, 3 grease thrown out over the flange, a stud bent'+(', shaft bent' if rear else '')+', 4 flange broken with two studs gone, bearing in pieces'+(', shaft twisted off' if rear else ''),tris=3612);CAP=3000
@part
def caliper():
    for key in ('r6caliper1','r6caliper2'):
        base=read(key);skin='iron111' if key[-1]=='1' else 'ember'
        def make(l):
            if l==2:
                return aged(base,2,ember='c180emberA')
            s=refine(base,17)
            wet=lambda p,n:np.maximum(np.minimum(1-np.abs(p[...,1]-3-2*np.sin(p[...,2]*.13))/11,(22-p[...,2])/20)+.6*noise(p,12,2),(-34-p[...,2])/18+.5*noise(p,12,4))
            s=aged(s,l,ember='c180emberB')
            if l==3:
                s=swap(s,'c180damp','c180rustB')
                bits=draw(lambda:([limb([(-25,19*cos(a),19*sin(a)),(-19,22*cos(a),22*sin(a)),(-14 if i%2 else -21,(17 if i%2 else 27)*cos(a),(17 if i%2 else 27)*sin(a))],[3,2.6,.9],'epdm',6) for i,a in enumerate(around(9))],[drip('wetfluid160',(x,y,-68),16,3.2,i) for i,(x,y) in enumerate(((-34,-6),(24,2),(-34,10)))]))
                return merge(s,bits)
            # lower bridge torn through, outer half swung open, piston stuck out cocked
            sel=lambda c,m:c[:,0]>-13
            br,o=pick(s,lambda c,m:(c[:,1]<-29)&(c[:,2]<-25)&(c[:,0]>-26)&(c[:,0]<15))
            low,high=pick(s,lambda c,m:c[:,2]<0)
            a,b=snap(low,(-12,-38,-46),(1,.15,.3),5,8,'steel807',3)
            up_a,up_b=snap(high,(-12,-38,46),(1,-.1,.2),4,8,'steel807',5)
            k=((0,.35,1),13);c=(-12,-34,48)
            out=move(merge(b,up_b),(6,-3,0),((0,1,.25),-11),(-12,-34,46))
            s=merge(swap(merge(a,up_a),'c180soak','c180rust'),swap(out,'c180damp','c180rustB'))
            s=pick(s,lambda c,m:(c[:,0]>-26)&(c[:,0]<-3)&(np.hypot(c[:,1]-3,c[:,2]+4)<17))[1]   # nothing of the old bore face inside the hollow piston
            def piston():
                d=V((1,.18,-.22)).normalized();turn('c180plate',(-29,1,-2),[(0,17),(18,17),(20,16),(20,12),(15,12),(15,.1)],d,24);turn('epdm',(-22,2,-5),[(0,17.4),(0,22),(3,24),(5,20)],V((1,.4,.3)).normalized(),20,True)
            return merge(s,draw(piston),draw(lambda:[drip('wetfluid160',(x,y,-66),18,3.4,i) for i,(x,y) in enumerate(((-34,-4),(-34,12)))]))
        for l in (2,3,4):
            s=make(l);save(f'{key}_c{l}',s,count(base));L=key.replace('r6caliper','r80caliperL')
            save(f'{L}_c{l}',[(m,p[:,::-1]*[1,-1,1],n[:,::-1]*[1,-1,1]) for m,p,n in s],count(base))
        for k in (key,key.replace('r6caliper','r80caliperL')):note(k,'2 rust and brake dust, 3 dust boot torn, fluid running out, 4 bridges broken, outer half hanging open, piston cocked out of its bore, soaked')
@part
def cylinder():
    base=thin(read('r6cylinder1'),.45)
    def make(l):
        if l==2:return merge(aged(base,2),draw(lambda:[turn('grime160',(0,s*24,0),[(0,16.6),(2,18),(6,17.6),(8,16.9)],Y*s,20) for s in (-1,1)]))
        s=refine(base,11);wet=lambda p,n:(-p[...,2]-2)/12+.8*noise(p,9,3)+(np.abs(p[...,1])-22)/14
        boots,s=pick(s,lambda c,m:(m=='epdm')&(np.abs(c[:,1])>20))
        L_,R_=pick(boots,lambda c,m:c[:,1]<0)
        def rags(sg,big):
            for i,a in enumerate(around(9)):
                b=V((16*cos(a),sg*25,16*sin(a)));limb([b,b+V((2*cos(a),sg*4,2*sin(a))),b+V((big*cos(a)*(i%2),sg*(9 if i%2 else 3),big*sin(a)*(i%2)-2))],[2.8,2.4,.8],'epdm',6)
        drops=draw(lambda:[drip('wetfluid160',(x,y,-15),d,2.4,i) for i,(x,y,d) in enumerate(((-3,-31,12),(2,-17,9),(1,30,14),(-3,14,8)))])
        if l==3:
            R_=recolour(warp(R_,dent((0,30,-17),10,(0,2,-6))),epdm='wetfluid160')
            return merge(swap(aged(s,3),'c180damp','c180rustB'),L_,R_,draw(lambda:rags(1,7)),drops)
        # right side: boot gone, piston and spring pushed right out; casting split along the top
        pushed,s=pick(s,lambda c,m:(c[:,1]>29)&(np.abs(c[:,0])<8)&(np.abs(c[:,2])<8));pushed=move(pushed,(-1,9,-2),((1,0,.4),-9),(0,30,0))
        s=aged(s,4);s=tear(s,lambda p,n:2.0-np.abs(p[...,0]-1-2.2*noise(p,7,2))-4*(np.abs(p[...,1]-6)>15)-6*(p[...,2]<6),3.5,'512_dark','steel807',14,None,('c180rust',))
        s=swap(s,'c180soak','c180rust')
        ext=draw(lambda:(turn('c180plate',(0,24,0),[(0,.1),(0,11),(13,11),(14,9),(14,.1)],V((-.05,1,-.07)).normalized(),18),loft('zinc',circular([V((6.5*cos(i*.8),20+i*.35,6.5*sin(i*.8))) for i in range(40)],[1]*40,5)),turn('epdm',(-1,38,-2),[(0,4),(0,10),(3,11),(4,6)],V((-.3,1,-.4)).normalized(),16,True)))
        return merge(s,L_,draw(lambda:rags(1,9)),ext,pushed,drops)
    build('r6cylinder1',make,'2 rust and dust, 3 one boot torn, fluid weeping and dripping, 4 casting split, boot gone, piston and cup pushed out, soaked',tris=6328)
@part
def hoses():
    for key,flip in (('r6hose1',0),('r6hose1L',0),('r6rearHose1',0)):
        base=read(key);rub=only(base,'epdm')[0];P=np.unique(np.round(rub[0][1].reshape(-1,3),1),axis=0)
        # rings of 8 around the tube: order them along x
        order=np.argsort(P[:,0]);A,B=P[order[:6]].mean(0),P[order[-6:]].mean(0)
        mid=np.array([ -150.,(-110 if key=='r6hose1' else 110),70]) if 'rear' not in key else np.array([-126.,-34,84])
        d=np.linalg.norm(P-mid,axis=1);M=P[np.argsort(d)[:14]].mean(0)
        i=np.argsort(np.linalg.norm(P-M,axis=1));ev=np.linalg.eigh(np.cov(P[i[:28]].T))[1][:,2];ax=V(ev).normalized();ax=ax if ax.x>0 else -ax
        AX=np.array(ax)
        def make(l):
            if l==2:
                return aged(base,2,epdm='c180crack')
            s=refine(base,9,lambda p:np.linalg.norm(p-M,axis=-1)<62)
            if l==3:
                def bulge(p):
                    q=p-M;t=q@AX;r=q-t[...,None]*AX;return p+(np.exp(-(t/19)**2)*1.15)[...,None]*r
                hose,hw=only(s,'epdm');hose=warp(hose,bulge)
                hose=recolour(hose,epdm='c180crack');SD=np.cross(AX,[0,0,1.]);SD/=np.linalg.norm(SD);UP=np.cross(SD,AX);hose=tear(refine(hose,3.4,lambda p:(np.abs((p-M)@AX)<20)&((p-M)@UP>0)),lambda p,n:np.where((p-M)@UP>1,np.max([w-np.abs((p-M)@SD-o-1.6*np.sin((p-M)@AX*.5+o)) for o,w in ((-5,1.1),(0.5,1.5),(6,1.0))],0)-np.maximum(np.abs((p-M)@AX)-9,0)*.35,-9),1.6,'kraft','512_dark',14,None,('c180crack',))
                return merge(hose,swap(aged(hw,3),'c180damp','c180rustB'),draw(lambda:drip('wetfluid160',V(M)-Z*17,13,3,2)))
            hose,hw=only(s,'epdm')
            a,b=snap(hose,M,ax,7,6,'512_dark',3)
            pull=lambda w:(lambda p:p+(np.exp(-(((p-M)@AX)/34)**2))[...,None]*np.array(w,float))
            a=warp(a,pull((-6,0,-10)));b=warp(b,pull((5,2,4)))
            def frays():
                rg=random.Random(4);u,v=basis(ax)
                for sg,off in ((-1,V((-6,0,-10))),(1,V((5,2,4)))):
                    for i in range(9):
                        w=u*cos(i*.7)*6+v*sin(i*.7)*6;q=V(M)+off+w-ax*(-sg)*2;limb([q-ax*(-sg)*-3*0,q+w*.25-ax*sg*rg.uniform(5,9),q+w*rg.uniform(.5,1.3)-ax*sg*rg.uniform(9,20)],[1.1,1,.5],'kraft' if i%3 else 'steel807',5)
            hose=recolour(merge(a,b),epdm='c180crack')
            def cords():   # what is left of the braid still holds the two ends
                u,v=basis(ax);A_=V(M)+V((-6,0,-10))-ax*13;B_=V(M)+V((5,2,4))+ax*13
                for i in range(6):w=u*cos(i*1.05)*7.6+v*sin(i*1.05)*7.6;limb([A_+w,A_+w+ax*9,(A_+B_)/2+w*(.6+.25*(i%3)),B_+w-ax*9,B_+w],[1.3,1.3,1.0,1.3,1.3],'kraft' if i%3 else 'steel807',5)
                w=V((0,0,-7));limb([A_+w,A_+w+ax*10,(A_+B_)/2+w*1.2,B_+w-ax*10,B_+w],[5,5.5,4,5.5,5],'c180crack',7,.5)
            hose=merge(hose,draw(cords))
            return merge(hose,swap(aged(hw,4),'c180damp','c180rustB'),draw(frays),draw(lambda:drip('wetfluid160',V(M)+V((-9,0,-22)),16,3.2,2)))
        build(key,make,'2 dry cracked rubber, rusty fittings, 3 swollen bulge with the cords showing, weeping, 4 burst apart, cords frayed, fluid everywhere',tris=count(base))
@part
def master():
    global CAP
    base=thin(read('r6master1'),.42)
    def make(l):
        s=base
        if l==2:return aged(s,2,aluminium111='alloy',dark='dark')
        s=refine(s,15,lambda p:np.abs(p[...,0]-6)<40);run=lambda p,n:np.maximum(1-np.abs(p[...,0]-6-7*np.sin(p[...,2]*.05))/26,.0)-.55+.7*noise(p,17,5)-1.5*(p[...,2]>62)+.5*(p[...,1]<18)*(p[...,2]<10)
        if l==3:
            s=aged(s,3,aluminium111='alloy',brass='brass',dark='dark',ivory='faded');return merge(only(s,'c180rustA','c180rustB')[0],swap(only(s,'c180rustA','c180rustB')[1],'c180damp','c180rustB'),draw(lambda:[drip('wetfluid160',(x,60,-20),15,3.4,i) for i,x in enumerate((-9,14))]))
        # reservoir split with a corner gone, bore cracked, booster dented
        s=warp(s,dent((-40,-58,30),(46,60,46),(16,30,-10)))
        s=aged(s,4,aluminium111='alloy',dark='dark')
        s=tear(s,lambda p,n:15-np.linalg.norm((p-np.array([38,118,62]))*[1,.62,.8],axis=-1)+4*noise(p,11,2),2.4,'512_dark','ivory',22,None,('ivory',))
        s=swap(s,'faded','ivory');b_,s=only(s,'c180rustA','c180rustB');s=merge(b_,swap(s,'c180soak','c180rust'))
        crack=draw(lambda:[limb([(38.4,y+5*sin(y*.4),z) for y,z in ((96,60),(84,57),(74,61),(62,55),(50,57),(38,52))],[1.1]*6,'512_dark',5),tube('dark',[(-18,0,25.5),(-9,30,25),(4,48,26)],1.3,5,1)])
        return merge(s,crack,draw(lambda:[drip('wetfluid160',(x,y,-20),19,3.8,i) for i,(x,y) in enumerate(((-9,60),(14,90),(3,30)))]))
    CAP=9000;build('r6master1',make,'2 dusty, light rust, 3 reservoir yellowed, fluid running down the booster, 4 reservoir broken open, booster dented, soaked',tris=12104);CAP=3000
@part
def box():
    global CAP
    for kind in (1,2,3):
        base=thin(read(f'r6box{kind}'),.40)
        def make(l):
            if l==2:return aged(base,2)
            arm,s=pick(base,lambda c,m:(c[:,2]<-59)&(m=='agedIron'));arm=refine(arm,12);s=refine(s,20)
            wet=lambda p,n:(-p[...,2]-6)/34+.7*noise(p,22,3)-.8*(p[...,2]>45)
            col={k:k for k in ('blue','red')}
            if l==3:
                arm=warp(arm,lambda p:p+(np.clip(np.hypot(p[...,0],p[...,1]-14)-18,0,200)**1.12)[...,None]*np.array([0,0,-.34]))
                return merge(swap(aged(s,3),'c180oil','c180rustB'),aged(arm,3),draw(lambda:[drip('wetoil160',(x,y,-60),17,3.6,i) for i,(x,y) in enumerate(((-26,30),(20,-22)))]))
            a,b=snap(arm,(38,55,-80),(.6,.8,0),5,9,'steel807',3);b=move(b,(0,0,0),((.8,-.6,0),-24),(38,55,-91));t,arm=only(merge(a,b),'steel807')
            s=aged(s,4)
            cap_,s=pick(s,lambda c,m:c[:,1]<-46);s=tear(s,lambda p,n:17-np.linalg.norm((p-np.array([56,-10,-8]))*[.5,.8,1],axis=-1)+7*noise(p,13,4),5,'512_dark','512_core',26,None,('c180rust',));s=merge(s,cap_)
            s=swap(s,'c180soak','c180rust')
            worm=draw(lambda:(pin('512_dark',(26,-24,-8),(26,44,-8),25,14),[turn('steel807',(38,y,-8),[(0,16),(2,20),(5,20),(7,16)],Y,18) for y in range(-34,22,9)]))
            return merge(s,aged(arm,4),t,worm,draw(lambda:[drip('wetoil160',(x,y,-58+z),22,4,i) for i,(x,y,z) in enumerate(((-26,30,0),(20,-22,12),(40,20,12)))]))
        CAP=5500;build(f'r6box{kind}',make,'2 rust, 3 pitman arm bent down, oil dripping, 4 pitman arm snapped, hole in the case with the worm showing, soaked',tris=12000);CAP=3000

# ================================================================ driveline
def painted(l):
    b='c180blueA' if l==2 else 'c180blueB';d='c180denimA' if l==2 else 'c180denimB';r='c180emberA' if l==2 else 'c180emberB';return dict(blue=b,denim=d,wheel=d,red=r,ember=r)
def around_z(p,a,at):
    """Turn p about the Z line through at by angle a (array)."""
    c,s_=np.cos(a),np.sin(a);x,y=p[...,0]-at[0],p[...,1]-at[1];return np.stack((at[0]+x*c-y*s_,at[1]+x*s_+y*c,p[...,2]),-1)
@part
def shafts():
    for key in ('u5tube1601','u5tube1602','u5tube1603','u5shaft1','u5shaft2'):
        base=read(key);z0,z1=(112,1149) if 'tube' in key else (108,1277);mid=(z0+z1)/2;R=38 if key in('u5tube1601','u5shaft1') else 44;T=('dark','alloy')
        def make(l):
            s=aged(base,l,paper='paper',**painted(l))
            if l==2:return s
            tb,rest=pick(base,lambda c,m:(np.abs(c[:,2]-mid)<(z1-z0)/2-12)&(np.hypot(c[:,0],c[:,1])>25))
            tb=refine(aged(tb,l,paper='paper',**painted(l)),52,lambda p:np.abs(p[...,2]-mid)<330);rest=aged(rest,l,**painted(l))
            if l==3:
                f=dent((R*.8,-R*.75,mid-60),(R*1.1,R*1.1,78),(-R*.62,R*.58,0));g=dent((-R,-6,mid+190),(R,R,50),(R*.5,0,0))
                bow=lambda p:p+(np.sin(np.clip((p[...,2]-z0)/(z1-z0),0,1)*pi)**2)[...,None]*np.array([16.,-34,0])
                w=draw(lambda:turn('c180straw',(0,0,z1-26),[(0,R+.2),(2,R+.9),(10,R+.9),(12,R+.2)],Z,24))
                return merge(warp(warp(warp(tb,f),g),bow),rest,w)
            # wrung like a cloth, then torn in two
            def wring(p):
                q=around_z(p,3.1*np.tanh((p[...,2]-mid)/85),(0,0));k=np.exp(-((p[...,2]-mid)/95)**2);a=np.arctan2(p[...,1],p[...,0]);f=1-k*(.42+.24*np.cos(2*a))
                return np.stack((q[...,0]*f,q[...,1]*f,q[...,2]),-1)
            tb=refine(tb,30,lambda p:np.abs(p[...,2]-mid)<130)
            return merge(aged(fold(warp(tb,wring),(0,0,mid),(.1,.05,1),(.5,-1,0),(34,-66,0),lambda p:tent(p[...,2],z0,mid,z1),44,R*.6,60,12,15,4,4),4),rest)
        build(key,make,'2 rust, 3 tube dented and bowed, 4 tube wrung like a cloth, folded and torn nearly through. The older Worn513 and Broken513 meshes are not needed with these',tris=count(base))
@part
def joint():
    base=read('u5joint513')
    def make(l):
        s=aged(base,l,steel807='c180gear',agedIron='c180burnt')
        if l==2:return merge(s,draw(lambda:[turn('grease160',V(d)*15.5,[(0,13.5),(1.6,18.6),(4,18.9),(6,14)],V(d),18) for d in ((1,0,0),(-1,0,0),(0,1,0),(0,-1,0))]))
        if l==3:
            cup=lambda q:pick(q,lambda c,m:(c[:,0]>22)&((np.hypot(c[:,1],c[:,2])>13.6)|(c[:,0]>45)));c_,s=cup(s);c_=move(c_,(3,1,-2),((0,1,.3),7),(46,0,0))
            dust=[]
            return merge(s,c_,dust,draw(lambda:[turn('rust160',V(d)*35,[(0,13.2),(8,13.4),(10,12.9)],V(d),20) for d in ((0,1,0),(0,-1,0))]))
        # one trunnion sheared, its cup lying open with the needles out
        # one arm of the cross broken and bent down, its cup half off, needles in the old grease
        raw=refine(read('u5joint513'),9,lambda p:np.abs(p[...,0]-27)<12);br=snap(raw,(27,0,0),(1,.12,.15),4,6,'512_core',4);b=br[1];hot=dict(steel807='c180gear',agedIron='c180burnt')
        cup,arm_=pick(b,lambda c,m:(np.hypot(c[:,1],c[:,2])>13.4)|(c[:,0]>45.8));k=(((0,1,.35),33),(27,0,-12))
        def loose_():
            rg=random.Random(3);ball((46,1,-22),(8,10,7),'grease160',9)
            for i in range(8):q=V((46+rg.uniform(-7,6),rg.uniform(-9,10),-25+rg.uniform(-4,6)));e=V((rg.uniform(-1,1),rg.uniform(-1,1),rg.uniform(-.4,.4))).normalized();pin('steel807',q-e*6,q+e*6,1.5,6)
            for y in (-6,0,7):limb([(20,y,-11.5),(27,y,-12.6),(34,y,-16)],[2.4,2.8,2.2],'steel807',6)
        return merge(aged(merge(br[0],move(arm_,(0,0,0),*k),move(move(cup,(6,0,0)),(0,0,0),*k)),4,**hot),draw(loose_))
    build('u5joint513',make,'2 grease pushed out, rust, 3 red dust, one cup walking out, rust rings, 4 one arm of the cross broken and bent down, cup half off, needles in the grease. u5jointWorn513 not needed',tris=count(base))
@part
def cover():
    global CAP
    base=read('u5diffCover');base=refine(base,60)
    def make(l):
        s=aged(base,l,**painted(l))
        if l==2:return s
        on=(painted(l)['denim'],)
        s=refine(s,16,lambda p:((p[...,2]>7)&(np.hypot(p[...,0]+30,p[...,1]-20)<92))|((p[...,1]<-30)&(p[...,2]>5)))
        if l==3:
            s=warp(s,dent((-36,26,52),(52,50,60),(12,-9,-34)));return merge(swap(s,'c180oil','c180rustB'),draw(lambda:[drip('wetoil160',(x,-126,5),16,3.6,i,(0,-1,0)) for i,x in enumerate((-18,22))]))
        s=warp(s,dent((-36,26,52),(62,58,60),(12,-9,-30)))
        s=tear(s,lambda p,n:27-np.hypot((p[...,0]+34)*.8,p[...,1]-24)+9*noise(p,15,3),3,'512_dark','steel807',30,lambda p:p+(np.exp(-np.maximum(np.hypot((p[...,0]+34)*.8,p[...,1]-24)-27,0)/9)*(p[...,2]>9))[...,None]*np.array([0,0,-13.]),on)
        s=swap(s,'c180soak','c180rust')
        cr=draw(lambda:[limb([(-34+cos(a)*r+4*sin(r),24+sin(a)*r*1.0+3*cos(r*.7),z) for r,z in ((30,40),(42,39),(54,34),(66,28))],[1.4,1.2,1,.5],'512_dark',5) for a in (.5,2.6,4.0)])
        return merge(s,cr,draw(lambda:[drip('wetoil160',(x,-126,5),22,4,i,(0,-1,0)) for i,x in enumerate((-40,-8,30))]))
    CAP=5200;build('u5diffCover',make,'2 rust, 3 pushed in, oil along the bottom, 4 punched through with a curled hole, cracks and oil',tris=count(read('u5diffCover')));CAP=3000
@part
def gears():
    global CAP
    for r_ in (273,283,308,323,337,355,373,390,410,430,456,488,513):
        base=outward(read(f'u5ratio{r_}'));teeth,rest=pick(base,lambda c,m:(m=='satin111')&(c[:,2]<-1.6))
        np_=dict(zip((273,283,308,323,337,355,373,390,410,430,456,488,513),(15,12,12,13,11,11,11,10,10,10,9,8,8)))[r_];nr=dict(zip((273,283,308,323,337,355,373,390,410,430,456,488,513),(41,34,37,42,37,39,41,39,41,43,41,39,41)))[r_];cone=lambda r:-38+r*min(np_/nr,.30)   # rear186.py
        def make(l):
            t=teeth;hard=dict(iron111='c180burnt',steel807='c180gear',satin111='c180gear',phosphate='c180burnt',dark='c180burnt')
            if l==2:
                return merge(aged(merge(rest,t),2,**hard))
            sec=lambda c:np.arctan2(c[...,1],c[...,0])
            hit=(lambda a:np.abs((a-2.3+pi)%tau-pi)) if l==3 else (lambda a:np.minimum(np.abs((a-2.3+pi)%tau-pi)*.62,np.abs((a+.9+pi)%tau-pi)*1.3))
            lim=.5 if l==3 else .78
            # teeth in the bad sector break off low, the tops are rough bright steel
            def low(p):
                a=sec(p);k=ramp(lim-hit(a),0,.06);z=np.maximum(p[...,2],cone(np.hypot(p[...,0],p[...,1]))+1.1+.9*noise(p,8,r_)-(2.*(np.sin(a*23)>.45) if l==3 else 0));return np.stack((p[...,0],p[...,1],p[...,2]*(1-k)+z*k),-1)
            t=refine(t,15,lambda p:hit(sec(p))<lim+.1);b,g=pick(t,lambda c,m:hit(sec(c))<lim);b=warp(b,low)
            b=stain(b,'steel807',lambda p,n:-n[...,2]*3-1.6,('satin111',));tops,b=only(b,'steel807')
            b=recolour(b,satin111='c180heat');near_,g=pick(g,lambda c,m:hit(sec(c))<lim+.32);near_=recolour(near_,satin111='c180straw');s=merge(aged(merge(rest,g,b,near_),3,**hard),tops)
            def chips():
                rg=random.Random(r_)
                for i in range(5 if l==3 else 11):
                    a=2.3+rg.uniform(-.7,.7);q=rg.uniform(63,86);ball((q*cos(a),q*sin(a),cone(q)-1-rg.uniform(0,2)),(rg.uniform(3,6),rg.uniform(2,4),rg.uniform(2,3.4)),'steel807',5)
            s=merge(s,draw(chips),draw(lambda:[ball((76*cos(a),76*sin(a),cone(76)),(8,7,3.4),'wetoil160',7) for a in ((2.0,2.6) if l==3 else (1.8,2.2,2.7,-.8))]))
            if l==4:
                t=-.9;v=np.array((-sin(t),cos(t),0));a,b=snap(s,(0,0,0),V(v),6,14,'steel807',3);at=(-75*cos(t),-75*sin(t),0)
                s=merge(move(a,-v*.3,(Z,-2.6),at),move(b,v*.3,(Z,2.6),at))
            return s
        CAP=max(3000,int(count(base)*1.35));build(f'u5ratio{r_}',make,'2 worn, dull, 3 a run of teeth chipped, blue from heat, chips in old oil, 4 teeth stripped in two places, ring gear cracked through',tris=count(base));CAP=3000
@part
def diffs():
    global CAP
    for key in ('u5carrier1201','u5carrier1202','u5carrier1203','u5diff1','u5diff2','u5diff3'):
        full=read(key);n0=count(full);base=thin(full,9000/n0)
        def make(l):
            hot=dict(phosphate='c180burnt',iron111='c180burnt',steel807='c180gear',satin111='c180gear',aluminium111='c180gear',zinc='c180burnt',brass='c180straw');on=('c180burnt','c180burntB','c180burntA')
            if l==2:return aged(base,2,**hot)
            body,gears_=pick(base,lambda c,m:(m=='iron111')|(m=='aluminium111'));g=aged(gears_,l,**hot)
            if l==3:
                # window corner cracked, cross pin walking out, old oil baked on, chips in it
                pin_,g=pick(aged(gears_,3,**{**hot,'satin111':'satin111'}),lambda c,m:(m=='satin111')&(np.hypot(c[:,0]-8,c[:,2])<9.7));pin_=move(pin_,(0,9,0))
                cr=draw(lambda:[limb([(x0+3*sin(i*2.3+k_),y,z) for i,(y,z) in enumerate([(sg*(29+j*5),sqrt(max(1,53.2**2-(29+j*5)**2))) for j in range(4)])],[1.6,1.4,1.1,.6],'512_dark',5) for k_,(x0,sg) in enumerate(((34,1),(-20,-1)))])
                return merge(aged(body,3,**hot),swap(g,'satin111'),pin_,cr,draw(lambda:[ball((8+x,y,-30+z),(3,2.4,2),'steel807',5) for x,y,z in ((-14,-20,2),(10,-24,-4),(2,-22,6))]))
            # a piece of the case gone next to the window, pin out at an angle, side gear without teeth
            body=refine(body,14,lambda p:(p[...,0]>-34)&(p[...,2]>-10));f=lambda p,n:27-np.linalg.norm((p-np.array((26.,34,38)))*[1,1,.8],axis=-1)+8*noise(p,13,5)
            body=tear(aged(body,4,**hot),f,4,'512_dark','512_core',40,None,None)
            pin_,g=pick(g,lambda c,m:(np.hypot(c[:,0]-8,c[:,2])<9.7)&(np.abs(c[:,1])<53));pin_=move(pin_,(0,15,3),((1,0,.4),9),(8,40,0))
            return merge(body,g,pin_,draw(lambda:[limb([(-24+3*sin(i*2.1),-29-i*6,sqrt(max(1,53.2**2-(29+i*6)**2))) for i in range(4)],[1.8,1.5,1.2,.7],'512_dark',5)]))
        CAP=12500;build(key,make,'2 dull, 3 blue from heat, cross pin walking out, cracks at the window, 4 a piece of the case gone, cross pin hanging out',tris=n0);CAP=3000
@part
def pipes():
    global CAP
    for key in ('u5pipes1','u5pipes2'):
        base=read(key);r1=key[-1]=='1'
        def make(l):
            t='c180plate' if l==2 else 'c180ironB';s=aged(base,l,alloy=t,nickel=t,red=painted(l)['red'])
            if l==2:return s
            s=refine(s,58,lambda p:((p[...,1]>-1000)&(p[...,1]<-380))|((p[...,1]>60)&(p[...,1]<420)&(p[...,0]<0)))
            k=np.array((-238.,-690,-55));q=np.array((238.,-690,-55))
            sq=lambda c,d:dent(c+np.array((0,0,-58)),(110,120,70),(0,0,d))
            if l==3:
                s=warp(s,sq(k,54));s=warp(s,sq(q+np.array((10,90,0)),40));s=warp(s,dent((-200 if r1 else -205,250,-90),(70,85,60),(0,0,38)))
                m=tear(s,lambda p,n:np.max([17-np.linalg.norm(p-np.array(c),axis=-1) for c in ((-338,-600,-60),(338,-780,-50))],0)+5*noise(p,12,2),2,'c180rust','c180rust',60,None,(t,'c180rustB'));return m
            s=warp(s,sq(k,34))
            # left muffler burst along its belly, pipe behind it broken off and hanging
            s=tear(s,lambda p,n:46-np.abs(p[...,0]+238+16*noise(p,50,2))-np.maximum(np.abs(p[...,1]+690)-115,0)*.7+15*noise(p,26,4)-200*(p[...,2]>-66),3,'512_dark','steel807',90,lambda p:p+(np.exp(-np.maximum(np.abs(p[...,0]+238)-46,0)/22)*(p[...,2]<-66)*(np.abs(p[...,1]+690)<150))[...,None]*np.array([0,0,-26.]),('c180rust','c180rustB'))
            packing=draw(lambda:[limb([(-262+i*11,-760+i*21,-84),(-266+i*12,-752+i*20,-112),(-258+i*9,-742+i*22,-134-(i%3)*9)],[11,8,2.5],'kraft',7) for i in range(6)])
            L,R_=pick(s,lambda c,m:c[:,0]<0);a,b=snap(L,(-240,-985,-40),(0,-1,.1),14,26,'512_dark',3)
            c_=np.concatenate([p.reshape(-1,3) for m,p,_n in a if m=='512_dark'] or [np.zeros((1,3))]);c_=c_[(np.abs(c_[:,1]+985)<30)&(c_[:,0]>-330)];top=c_[np.argmax(c_[:,2])]   # it hangs from the top of the pipe
            b=move(b,(0,0,0),((1,0,0),2.8),tuple(top))
            tops=[c_[np.argmax(c_[:,2]-9*np.abs(c_[:,0]-top[0]-x))] for x in (-14,0,14)]
            b=merge(b,draw(lambda:[limb([V(t)+V((0,d,-1.5)) for d in (13,4,-4,-13)],[4,5,5,4],'steel807',6,.6) for t in tops]))
            if r1:pass
            R_=warp(R_,sq(q,50));return merge(a,b,R_,packing)
        CAP=6000;build(key,make,'2 dull, rusty clamps, 3 mufflers crushed from below, rust holes, front pipe pinched, 4 left muffler burst with its packing hanging out, tailpipe broken off and hanging',tris=count(base));CAP=3000
# ================================================================ wheels
def sector(p,a0,w):
    a=np.arctan2(p[...,1],p[...,0]);return np.exp(-(np.abs((a-a0+pi)%tau-pi)/w)**2*1.2)
@part
def wheels():
    global CAP
    # only the loose tire: the player's wheels keep their own rim and tire, the game deforms those itself
    for key in ('r6tire',):
        base=read(key);RIM=[(m,p,n) for m,p,n in base if m!='rubber'];TY=only(base,'rubber')[0];n0=count(base)
        rmax=max(np.hypot(p[...,0],p[...,1]).max() for _,p,_n in TY) if TY else 0;hw=max(np.abs(p[...,2]).max() for _,p,_n in TY) if TY else 0
        rr=0;BUL=[None];WORN=[[]]
        if RIM:   # the lip is the largest ring of metal that is not whitewall paint on the tyre
            q=np.concatenate([p.reshape(-1,3) for m,p,_ in RIM]);q=q[np.hypot(q[:,0],q[:,1])<206];rr=np.hypot(q[:,0],q[:,1]).max();zf=q[np.hypot(q[:,0],q[:,1])>rr-9][:,2].max()
        def tyre(l):
            if not TY:return []
            car,blocks=pick(TY,lambda c,m:np.ones(len(c),bool)) if False else (TY,[])
            sh=rmax-7
            if l==2:
                return warp(TY,lambda p:p*np.stack([np.where(np.hypot(p[...,0],p[...,1])>sh+1.6,(sh+1.6+(np.hypot(p[...,0],p[...,1])-sh-1.6)*.25)/np.maximum(np.hypot(p[...,0],p[...,1]),1),1)]*2+[np.ones(p.shape[:-1])],-1))
            # smooth: the tread blocks are gone, only the carcass is left
            body=refine(largest(TY)[0],46)
            crown=lambda p:np.hypot(p[...,0],p[...,1])-(rmax-16)
            body=recolour(body,rubber='c180crack')
            if l==3:
                # smooth rubber, worn into the ply in a few places, with a thin skin around each
                full=body;area=lambda p:np.maximum(np.maximum(sector(p,-.9,.34)-((p[...,2]-hw*.30)/(hw*.34))**2,.9*sector(p,.95,.22)-((p[...,2]+hw*.35)/(hw*.22))**2),np.maximum(sector(p,2.6,.28)-((p[...,2]-hw*.38)/(hw*.24))**2,.9*sector(p,4.3,.26)-((p[...,2]-hw*.05)/(hw*.30))**2))+.10*noise(p,46,3)
                band=refine(pick(refine(body,24,lambda p:(crown(p)>-2)&(area(p)>-.25)),lambda c,m:(crown(c)>-2)&(area(c)>-.2))[0],13)
                band=only(stain(band,'c180ply',lambda p,n:area(p)-.22,('c180crack',)),'c180ply')[0];band=stain(band,'c180cord',lambda p,n:area(p)-.42,('c180ply',))
                bul=lambda p:p+(sector(p,.9,.24)*np.exp(-((np.hypot(p[...,0],p[...,1])-(rmax*.5+rr*.5 if rr else rmax*.8))/30)**2)*(p[...,2]>hw*.4))[...,None]*np.array([0,0,34.])
                BUL[0]=bul;lift=lambda p:p+np.stack((p[...,0],p[...,1],p[...,0]*0),-1)*(1.6/np.maximum(np.hypot(p[...,0],p[...,1]),1))[...,None];WORN[0]=warp(band,lift);return warp(full,bul)
            # blown: a long hole through tread and sidewall, the rest sagging off the rim
            A0=4.1;r=lambda p:np.hypot(p[...,0],p[...,1])
            body=refine(body,26,lambda p:sector(p,A0,.75)>.25)
            f=lambda p,n:(sector(p,A0,.34)-.42)*95+16*noise(p,34,5)-np.maximum(r(p)*0+np.abs(p[...,2]-hw*.30)-hw*.80,0)*3-np.maximum((rr+34 if rr else rmax*.72)-r(p),0)*3
            body=tear(body,f,8,'512_dark','512_dark',70,lambda p:p+(np.clip(sector(p,A0,.62)-.18,0,1)*(r(p)>(rr+20 if rr else 0)))[...,None]*(np.stack((-p[...,0]*.10,-p[...,1]*.10,np.sign(p[...,2]-hw*.25)*16),-1)+16*np.stack((noise(p,30,7),noise(p,30,8),noise(p,30,9)),-1)),('c180crack',))
            def threads():
                rg=random.Random(8)
                for i in range(22):
                    a=A0+(-1 if i%2 else 1)*rg.uniform(.23,.33);z=rg.uniform(-hw*.4,hw*.95);q=rmax-rg.uniform(12,20)-(0 if abs(z)<hw*.8 else 26);d=-1 if not i%2 else 1
                    P0=V((q*cos(a),q*sin(a),z));t=V((-sin(a),cos(a),0))*d;limb([P0,P0+t*rg.uniform(14,26)+V((cos(a),sin(a),0))*rg.uniform(-9,10),P0+t*rg.uniform(30,52)+V((cos(a),sin(a),0))*rg.uniform(-24,24)+Z*rg.uniform(-14,14)],[1.7,1.4,.8],'steel807' if i%3 else 'kraft',4)
            strip=draw(lambda:limb([V((cos(a),sin(a),0))*(rmax-6+h)+Z*(-20+30*sin(i)) for i,(a,h) in enumerate(((A0+.36,-8),(A0+.24,10),(A0+.10,26),(A0-.02,20)))],[16,17,14,6],'c180crack',8,.35))
            return merge(body,draw(threads),strip)
        def make(l):
            BUL[0]=None;WORN[0]=[];t=tyre(l);r_=t;k=count(WORN[0]);return merge(thin(r_,(CAP-k)/count(r_)) if k else r_,WORN[0])
        CAP=int(max(5000,min(n0*1.15,9000)));what=[]
        build(key,make,'; '.join([f'{l} '+', '.join(x for x in ({2:'scraped lip, corroded',3:'lip bent in two places',4:'rim folded in and cracked to the hub'}[l] if RIM else '',{2:'tread low',3:'bald, cords showing, bulge in the wall',4:'tyre blown open'}[l] if TY else '') if x) for l in (2,3,4)]),tris=n0);CAP=3000
@part
def hubcap():
    global CAP
    prof=[(0,21),(20,21),(40,18),(63,11),(71,20),(76,18),(89,-14),(94,-7),(110,-8),(124,-12),(128,-20)]
    def make(l):
        c=draw(lambda:(turn('chrome',(0,0,0),([(z,max(r,.1)) for r,z in prof]+[(z-1.6,max(r-1.2,.1)) for r,z in prof[::-1]])[::-1],Z,48),
            [prism('dark',[(cos(a+d)*r,sin(a+d)*r) for d,r in ((-.045,98),(.045,98),(.035,120),(-.035,120))],-11,-8.2,'z',0) for a in around(20)]))
        if l==1:return c
        if l==2:return merge(aged(c,2,chrome='c180chrome',dark='dark'),draw(lambda:[limb([(cos(a)*r,sin(a)*r,-7.4) for a,r in ((x,96),(x+.12,107),(x+.2,119))],[.5,1.4,.5],'steel807',5) for x in (.4,1.7,1.85,4.4)]))
        c=refine(c,14 if l==3 else 12)
        if l==3:return aged(warp(warp(c,dent((-34,-30,20),(38,36,60),(6,5,-27))),dent((92,62,-10),(38,38,60),(-20,-14,16))),3,chrome='c180chrome',dark='dark')
        d=V((cos(.6),sin(.6),0));a,b=snap(c,d*66,d,9,17,'512_core',3);s=warp(a,lambda p:p+(ramp(-(p@np.array((cos(.9),sin(.9),0))),-10,120)**1.5)[...,None]*np.array([18.,14,58]))
        s=warp(s,dent((-20,40,20),(40,30,60),(3,-6,-24)));return aged(s,4,chrome='c180chrome',dark='dark')
    CAP=3600;build('hubcap090',make,'own mesh for the cap that is a game part when new; 2 dull, scratched, 3 two deep dents, 4 torn with a third missing, folded up',(1,2,3,4));CAP=3000
@part
def coilovers():
    for k in range(3,9):
        base=read(f'r6rearShock{k}');over=k<7;mat={3:'dark',4:'red',5:'paper',6:'denim'}.get(k)
        def make(l):
            pt=dict(painted(l),paper='c180plate',oxblood='oxblood')
            if over:coil,rest=pick(base,lambda c,m:(m==mat)&(c[:,2]>84)&(c[:,2]<282)&(np.hypot(c[:,0],c[:,1])>32)&(np.hypot(c[:,0],c[:,1])<60)&(c[:,1]<62))
            else:coil,rest=[],base
            if l==2:return aged(base,2,**pt)
            z0,z1=(37,189) if over else (16,183);r=27.3 if over else 24.4
            rest=refine(rest,16,lambda p:(np.hypot(p[...,0],p[...,1])<r+1)&(p[...,2]<z1+4)&(p[...,2]>z0-4)) if l==3 else rest
            shaft=lambda c,m:(np.hypot(c[:,0],c[:,1])<r+4)&(c[:,2]>z0-3)&(c[:,2]<z1+3)
            rest=aged(rest,l,**pt)
            if l==3:
                tubes,rest=pick(rest,shaft);wet=merge(swap(tubes,'c180oil','c180rustB','c180plate','c180rustA'),draw(lambda:[drip('wetoil160',(cos(a)*r,sin(a)*r,z1-2),q,2.4,i) for i,(a,q) in enumerate(((-1.0,85),(.4,50),(-2.2,66),(2.3,74)))]))
                drops=draw(lambda:[drip('wetoil160',(x,y,-24),17,3,i) for i,(x,y) in enumerate(((-9,8),(10,-6)))])
                if over:   # tired: sagged onto the lower seat, a clash mark, leaning
                    coil=aged(warp(coil,lambda p:p+np.stack((9*np.sin(np.clip((p[...,2]-86)/194,0,1)*pi),0*p[...,0],-34*np.sin(np.clip((p[...,2]-86)/194,0,1)*pi)**1.4),-1)),3,**pt)
                return merge(rest,wet,drops,coil)
            # rod bent, seal blown, body soaked; the spring snapped with its halves apart
            tubes,rest=pick(rest,shaft);tubes=swap(tubes,'c180oil','c180rustB','c180plate')
            zc=z1+20;side,main=pick(rest,lambda c,m:c[:,0]>32 if k==8 else np.zeros(len(c),bool))
            main=refine(merge(main,tubes),20);main=warp(main,tuck(z0+50,zc,318,(17,-19,0) if over else (32,-34,0)))
            burst=draw(lambda:(turn('epdm',(15,-17,z1+9) if over else (29,-31,z1+9),[(0,13),(0,20),(4,19),(5,12)],V((.5,.2,1)).normalized(),16,True),[drip('wetoil160',(x,y,-24),24,3.6,i) for i,(x,y) in enumerate(((-9,8),(10,-6),(2,12)))]))
            if k==8:
                side=refine(side,50);side=warp(side,dent((58,300,120),(60,90,150),(34,0,-30)))
            if not over:return merge(main,burst,side)
            A=.8;at=183
            gone,left=pick(refine(coil,14),lambda c,m:(np.abs((np.arctan2(c[:,1],c[:,0])-A+pi)%tau-pi)<.17)&(np.abs(c[:,2]-at)<17))
            up,lo=largest(left);lo=largest(lo)[0]
            if np.concatenate([p for _,p,_n in up])[...,2].mean()<np.concatenate([p for _,p,_n in lo])[...,2].mean():up,lo=lo,up
            def end(q,sg):
                P=np.concatenate([p.reshape(-1,3) for _,p,_n in q]);a=np.arctan2(P[:,1],P[:,0]);z=np.abs(P[:,2]-at)<17;k_=z&(np.abs(a-(A+sg*.17))<.09);c=P[k_].mean(0) if k_.any() else P[0]
                return draw(lambda:ball(tuple(c),(8.2,8.2,8.2),'steel807',9))
            up=merge(aged(up,4,**pt),end(up,UPS[0]));lo=merge(aged(lo,4,**pt),end(lo,-UPS[0]))
            up=warp(up,lambda p:p+((282-p[...,2])/100)[...,None]*np.array([-10.,-6,-13]));lo=warp(lo,lambda p:p+((p[...,2]-86)/100)[...,None]*np.array([13.,9,-6]))
            return merge(main,burst,up,lo)
        UPS=[1]
        build(f'r6rearShock{k}',make,('2 rust, 3 spring sagged, oil down the tube and dripping, 4 spring snapped, rod bent, seal out, soaked' if over else '2 rust, 3 oil down the body, 4 rod and body bent, seal out, soaked')+(', link frame bent' if k==8 else ''),tris=count(base))
# ---------------------------------------------------------------- run
if __name__=='__main__':
    names=[a for a in sys.argv[1:] if not a.startswith('-')]
    for n in names or PARTS:PARTS[n]()
    f=Path('tests/cond180/chassis.json');f.parent.mkdir(exist_ok=True)
    import time,os
    lock=Path(tempfile_dir())/'chassis180.lock'
    while True:
        try:os.mkdir(lock);break
        except FileExistsError:time.sleep(.1)
    old=json.loads(f.read_text(encoding='utf8')) if f.exists() else {}
    old.update(LIST);f.write_text(json.dumps(dict(sorted(old.items())),indent=1),encoding='utf8',newline='\n');os.rmdir(lock)
