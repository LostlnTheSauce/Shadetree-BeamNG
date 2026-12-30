"""Condition variants for the front of the engine and the cooling system, 1.8.0.
../render143/runtime/python.exe cond180_front.py [group ...]     no group = all
2 worn, 3 nearly gone or dented but working, 4 broken. Millimetres.
Every variant starts from the shipped mesh, so holes, faces and origin stay put.
Reads only bases, never its own output. Writes stg_*_cN, the in-car sg4_*_cN and
tests/cond180/front.json."""
import sys
WANT=[a for a in sys.argv[1:] if not a.startswith('-')]
_k=open('kit160.py').read();exec(_k)
import re
sys.path.insert(0,str(Path('.').resolve()))
from surface160 import repair
import weather180 as weather
def _fix(fn):
    def go(mat,loops,cap=True,wrap=False):
        """A solid that came out inside out is turned round."""
        k=len(bm.faces);fn(mat,loops,cap,wrap);bm.faces.ensure_lookup_table();new=bm.faces[k:]
        if not (cap or wrap):return
        o=V(loops[0][0]);vol=0
        for f in new:
            c=[v.co-o for v in f.verts]
            for i in range(1,len(c)-1):vol+=c[0].dot(c[i].cross(c[i+1]))
        if vol<0:
            for f in new:f.normal_flip()
    return go
loft=_fix(loft)
# --- triangle soup ----------------------------------------------------------
class Soup:
    def __init__(s,parts):
        s.names=[];P=[];N=[];M=[]
        for m,p,n in parts:P.append(p);N.append(n);M.append(np.full(len(p),s.id(m)))
        s.P,s.N,s.M=np.concatenate(P),np.concatenate(N),np.concatenate(M)
    def id(s,m):
        if m not in s.names:s.names.append(m)
        return s.names.index(m)
    def has(s,mats):return np.isin(s.M,[s.names.index(m) for m in mats if m in s.names]) if mats else np.ones(len(s.M),bool)
    def take(s,k):s.P,s.N,s.M=s.P[k],s.N[k],s.M[k]
    def add(s,P,N,m):
        s.P=np.concatenate((s.P,P));s.N=np.concatenate((s.N,N));s.M=np.concatenate((s.M,np.full(len(P),s.id(m)) if isinstance(m,str) else m))
    def parts(s):return [(m,s.P[s.M==i],s.N[s.M==i]) for i,m in enumerate(s.names) if (s.M==i).any()]
def unit(v):return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def refine(s,size,mats=None,where=None,rounds=9):
    """Halve edges longer than size. An edge decides for itself, so neighbours agree."""
    for _ in range(rounds):
        P=s.P;mid=(P+P[:,[1,2,0]])/2;L=np.linalg.norm(P-P[:,[1,2,0]],axis=2)
        want=L>(size(mid) if callable(size) else size)
        if where is not None:want&=where(mid)
        want&=s.has(mats)[:,None]
        k=want.sum(1)
        if not k.any():return
        Nm=unit(s.N+s.N[:,[1,2,0]]);oP,oN,oM=[P[k==0]],[s.N[k==0]],[s.M[k==0]]
        def put(rows,tris):
            A=np.concatenate((P[rows],mid[rows]),1);B=np.concatenate((s.N[rows],Nm[rows]),1)
            for t in tris:oP.append(A[:,t]);oN.append(B[:,t]);oM.append(s.M[rows])
        # corners 0 1 2, midpoints 3 (01) 4 (12) 5 (20)
        put(np.nonzero(k==3)[0],([0,3,5],[3,1,4],[5,4,2],[3,4,5]))
        for r in range(3):
            q=lambda t:[(i+r)%3 if i<3 else 3+(i-3+r)%3 for i in t]
            put(np.nonzero((k==1)&want[:,r])[0],(q([0,3,2]),q([3,1,2])))
            put(np.nonzero((k==2)&~want[:,r])[0],(q([0,1,4]),q([0,4,5]),q([5,4,2])))
        s.P,s.N,s.M=map(np.concatenate,(oP,oN,oM))
def split(s,f,mats=None):
    """Cut every triangle along f=0. Returns which side each one is on."""
    v=f(s.P);v=np.where(np.abs(v)<1e-5,1e-5,v);ok=s.has(mats);v=np.where(ok[:,None],v,-1.)
    pos=v>0;c=pos.sum(1);oP,oN,oM,oS=[s.P[c%3==0]],[s.N[c%3==0]],[s.M[c%3==0]],[c[c%3==0]==3]
    for r in range(3):
        for sign in (True,False):
            k=np.nonzero((pos[:,r]==sign)&(c==(1 if sign else 2)))[0]
            if not len(k):continue
            a,b,d=r,(r+1)%3,(r+2)%3
            def cut(i,j):
                t=(v[k,i]/(v[k,i]-v[k,j]))[:,None];return s.P[k,i]*(1-t)+s.P[k,j]*t,unit(s.N[k,i]*(1-t)+s.N[k,j]*t)
            (p,n),(q,m)=cut(a,b),cut(a,d);A,B,D=(s.P[k,i] for i in (a,b,d));E,F,G=(s.N[k,i] for i in (a,b,d))
            for tri,nor,side in (((A,p,q),(E,n,m),sign),((p,B,D),(n,F,G),not sign),((p,D,q),(n,G,m),not sign)):
                oP.append(np.stack(tri,1));oN.append(np.stack(nor,1));oM.append(s.M[k]);oS.append(np.full(len(k),side))
    s.P,s.N,s.M=map(np.concatenate,(oP,oN,oM));side=np.concatenate(oS)
    e=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1)>1e-3
    s.take(e);return side[e]
def paint(s,f,mat,mats=None):
    k=split(s,f,mats);s.M=np.where(k,s.id(mat),s.M)
def cut(s,f,mats=None):s.take(~split(s,f,mats))
def warp(s,fn,mats=None,hard=.8):
    k=s.has(mats);p=s.P[k];q=fn(p);h=.02
    J=np.stack([(fn(p+e*h)-q)/h for e in np.eye(3)],-1)
    det=np.linalg.det(J);good=np.abs(det)>.03;J=np.where(good[...,None,None],J,np.eye(3))
    n=unit((np.linalg.inv(J).swapaxes(-1,-2)@s.N[k][...,None])[...,0]);s.P[k]=q;s.N[k]=n
    if hard:
        go=np.linalg.norm(q-p,axis=2);z=go.max(1)>hard;i=np.nonzero(k)[0][z]
        # creases fade in with the distance moved, so the edge of a dent does not show as a panel
        if len(i):old=s.N[i].copy();facet(s,i);w=sm(go[z],hard*.5,hard+4)[...,None];s.N[i]=unit(old*(1-w)+s.N[i]*w)
def facet(s,k,crease=.80):
    """Fresh, creased normals for crushed metal."""
    P=s.P[k];g=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);f=unit(g);q=np.round(P.reshape(-1,3)*20).astype(np.int64)
    _,at=np.unique(q,axis=0,return_inverse=True);at=at.ravel();acc=np.zeros((at.max()+1,3))
    np.add.at(acc,at,np.repeat(g,3,0));m=unit(acc)[at].reshape(-1,3,3);same=np.einsum('ijk,ik->ij',m,f)>crease
    s.N[k]=np.where(same[...,None],m,f[:,None,:])
# --- fields -----------------------------------------------------------------
def noise(p,size,seed=0,octaves=3):
    """Value noise, about -1..1."""
    p=np.asarray(p,float)/np.asarray(size,float);out=0;a=1;tot=0
    for o in range(octaves):
        i=np.floor(p).astype(np.int64);f=p-i;f=f*f*(3-2*f);v=0
        for c in range(8):
            d=np.array([c&1,c>>1&1,c>>2]);h=i+d
            x=(h[...,0]*374761393+h[...,1]*668265263+h[...,2]*2147483647+(seed*131+o)*974711)&0xffffffff
            x=((x^(x>>13))*1274126177)&0xffffffff;x=(x^(x>>16))&0xffff
            v=v+x/32767.5*np.prod(np.where(d,f,1-f),-1)
        out=out+a*(v-1);tot+=a;a*=.55;p=p*2.03+7.1
    return out/tot*1.9
def sm(x,a,b):
    t=np.clip((np.asarray(x)-a)/(b-a),0,1);return t*t*(3-2*t)
def ball_(p,c,r):return np.linalg.norm((p-np.asarray(c,float))/np.asarray(r,float),axis=-1)
def dent(c,push,r,flat=.25,rough=.12,seed=1,grain=26):
    """Displacement around c: flat struck face, creased walls, slight raised rim."""
    push=np.asarray(push,float);d=np.linalg.norm(push)
    def go(p):
        t=ball_(p,c,r);w=1-sm(t,flat,1);e=w*(1-.55*w)*4
        k=w+rough*e*noise(p,grain,seed,2)-.07*np.exp(-((t-1.02)/.14)**2)
        return k[...,None]*push
    return go
def moved_by(*ds):
    def go(p):
        q=p.copy()
        for d in ds:q=q+d(p)
        return q
    return go
def hit(s,o,d,far=400):
    """First surface along each ray that faces it. Returns point, normal, ok."""
    o=np.atleast_2d(np.asarray(o,float));d=unit(np.broadcast_to(np.asarray(d,float),o.shape));out=[];nor=[];ok=[]
    lo,hi=s.P.min(1),s.P.max(1)
    A=s.P[:,0];U=s.P[:,1]-A;W=s.P[:,2]-A;G=np.cross(U,W)
    for a,b in zip(o,d):
        de=-(G@b);g=de>1e-9;T=a-A[g];D=de[g];q=np.cross(T,b);t=np.einsum('ij,ij->i',T,G[g])/D;u=np.einsum('ij,ij->i',W[g],-q)/-D;v=np.einsum('ij,ij->i',U[g],q)/-D
        k=(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6)&(t>-1e-3)&(t<far)
        if not k.any():out.append(a);nor.append(-b);ok.append(False);continue
        j=np.nonzero(k)[0][t[k].argmin()];i=np.nonzero(g)[0][j];n=unit(s.N[i,0]*(1-u[j]-v[j])+s.N[i,1]*u[j]+s.N[i,2]*v[j])
        out.append(a+b*t[j]);nor.append(n);ok.append(True)
    return np.array(out),np.array(nor),np.array(ok)
def frame(n,up=(0,0,1)):
    n=unit(np.asarray(n,float));u=np.cross(up,n)
    if np.linalg.norm(u)<.2:u=np.cross((0,1,0),n)
    u=unit(u);return u,np.cross(n,u),n
def strip(s,pts,nor,width,mat,lift=.35,jump=1e9):
    """Flat ribbon laid on the surface. width: one number per point."""
    pts=np.asarray(pts,float);nor=unit(np.asarray(nor,float));t=unit(np.gradient(pts,axis=0));side=unit(np.cross(nor,t));w=np.asarray(width,float)[:,None]
    a=pts+nor*lift-side*w/2;b=pts+nor*lift+side*w/2;P=[];N=[];g=np.linalg.norm(np.diff(pts,axis=0),axis=1);g=g>min(jump,max(6,3*np.median(g)))
    for i in range(len(pts)-1):
        if g[i]:continue
        P+=[(a[i],a[i+1],b[i+1]),(a[i],b[i+1],b[i])];N+=[(nor[i],nor[i+1],nor[i+1]),(nor[i],nor[i+1],nor[i])]
    if not P:return
    P=np.array(P);N=np.array(N);k=np.einsum('ij,ij->i',np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),N.sum(1))<0
    P[k]=P[k][:,[0,2,1]];N[k]=N[k][:,[0,2,1]];s.add(P,N,mat)
def lay(s,uv,c,n,up=(0,0,1),far=300,off=60):
    """Drop 2D points (u,v) of the plane at c onto the surface, along -n."""
    u,v,n=frame(n,up);uv=np.asarray(uv,float);o=np.asarray(c,float)+uv[:,:1]*u+uv[:,1:]*v+n*off
    p,m,ok=hit(s,o,-n,far);return p[ok],m[ok]
def crack(s,uv,c,n,w=2.4,mat='grime160',edge='steel807',up=(0,0,1),seed=0,jag=3,lift=.35):
    """Zig-zag fracture with a bright edge, tapered at both ends."""
    r=random.Random(seed);P=[np.array(uv[0],float)]
    for a,b in zip(uv,uv[1:]):
        a,b=np.array(a,float),np.array(b,float);k=max(2,int(np.linalg.norm(b-a)/(jag*2.2)));side=np.array([-(b-a)[1],(b-a)[0]])/max(1e-6,np.linalg.norm(b-a))
        for i in range(1,k+1):P.append(a+(b-a)*i/k+side*(r.uniform(-jag,jag) if i<k else 0))
    p,m=lay(s,P,c,n,up)
    if len(p)<3:return
    t=np.linspace(0,1,len(p));q=np.minimum(1,np.minimum(t,1-t)*5+.12);q=q*np.array([r.uniform(.7,1.25) for _ in t])
    far=np.linalg.norm(np.diff(np.array(P),axis=0),axis=1).max()*2+3
    if edge:strip(s,p,m,q*w*2.1,edge,lift,far)
    strip(s,p,m,q*w,mat,lift+.25,far)
def tear(s,c,n,ru,rv,mats,up=(0,0,1),depth=None,lip='steel807',jag=.28,curl=9,seed=3,count=34,dark='grime160',petals=5,fine=None,inner=True,wall=.9,reach=45):
    """Real opening. The skin inside a jagged outline is cut away, its edge is bent into
    lips with thickness. depth: closes a dark cavity behind it (solid castings, tubes)."""
    r=random.Random(seed);U,W,D=frame(n,up);c=np.asarray(c,float)
    k=np.array([r.uniform(1-jag,1) if i%2 else r.uniform(1-jag*.35,1+jag*.35) for i in range(count)]);A=np.linspace(0,2*pi,count,endpoint=False)
    def R(a):
        x=(a%(2*pi))/(2*pi)*count;i=np.floor(x).astype(int)%count;f=x-np.floor(x);return k[i]*(1-f)+k[(i+1)%count]*f
    def flat(p):q=p-c;return q@U,q@W,q@D
    def f(p):
        a,b,h=flat(p);a,b=a/ru,b/rv;return R(np.arctan2(b,a))-np.hypot(a,b)
    # outline on the untouched skin
    P=[];Q=[]
    for i,a in enumerate(A):
        e=np.array((cos(a)*ru,sin(a)*rv));P.append(e*k[i]);Q.append(e*(k[i]+.0)+e/np.linalg.norm(e)*4)
    o=lambda q:c+np.array([x*U+y*W for x,y in q])+D*reach
    edge,en,ok1=hit(s,o(P),-D,reach*2.4);far_,fn,ok2=hit(s,o(Q),-D,reach*2.4)
    for a,ok in ((edge,ok1),(far_,ok2)):
        for i in np.nonzero(~ok)[0]:
            j=np.nonzero(ok)[0];j=j[np.abs((j-i+count//2)%count-count//2).argmin()] if len(j) else i;a[i]=a[i]-D*((a[i]-a[j])@D)
    near=lambda p:(np.abs(flat(p)[2])<reach)&(ball_(p,c,1)<max(ru,rv)*1.7)
    refine(s,fine or max(7,min(ru,rv)*.45),mats,near)
    away=s.has(mats)&near(s.P.mean(1));fd=np.einsum('ij,j->i',unit(s.N.mean(1)),D)
    away&=(fd>.05) if not inner else (np.abs(fd)>.05)
    idx=s.M.copy();tmp=len(s.names)
    s.names+=['_'+m for m in s.names[:tmp]];s.M=np.where(away,s.M+tmp,s.M)
    side=split(s,lambda p:np.where(near(p),f(p),-1.),[m for m in s.names if m[0]=='_']);s.take(~side);s.M=s.M%tmp;s.names=s.names[:tmp]
    # lips: petals bent in or out
    ph=r.uniform(0,6);L=[]
    for i,a in enumerate(A):
        inw=unit((c-edge[i])-D*((c-edge[i])@D));w=.5+.5*sin(petals*a+ph);l=curl*(.25+.95*w*w)*r.uniform(.75,1.15);out=1 if sin(petals*a*.5+ph)>-.15 else -1
        g=unit(en[i]*.6+D*.4);x=far_[i]+unit(fn[i])*.35;e=edge[i]+g*.7;tip=edge[i]+inw*l*.45+g*out*l*.85
        th=g*wall if out>0 else -g*wall;mid=edge[i]+inw*l*.32+g*(out*l*.30+.6)
        L.append([V(x),V(e),V(mid),V(tip),V(mid-g*wall*1.3),V(e-g*(wall+2.2))])
    loft(lip,L,wrap=True)
    if depth:
        rows=[]
        for t,h in ((1.05,-.8),(1.10,-depth*.35),(1.0,-depth*.75),(.6,-depth)):
            rows.append([V(c+((e-c)-D*((e-c)@D))*t+D*(((e-c)@D)+h)) for e in edge])
        k0=len(bm.faces);loft(dark,rows,cap=False);m=bm.verts.new(V(c+D*(-depth+np.mean((edge-c)@D))));last=[bm.verts.new(p) for p in rows[-1]]
        for i in range(count):face(dark,(last[i-1],last[i],m))
        look=V(c-D*depth*.3);bm.faces.ensure_lookup_table();bm.normal_update()
        for q in bm.faces[k0:]:
            if q.normal.dot(look-q.calc_center_median())<0:q.normal_flip()
    return edge
def spots(s,count,mats,weight=None,seed=0):
    """Random places on the skin: (point, normal)."""
    r=np.random.RandomState(seed);k=np.nonzero(s.has(mats))[0];P=s.P[k];a=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)
    i=r.choice(len(k),count*14,p=a/a.sum());b=r.dirichlet((1,1,1),len(i));p=np.einsum('ij,ijk->ik',b,P[i]);n=unit(np.einsum('ij,ijk->ik',b,s.N[k][i]))
    if weight is not None:
        w=np.clip(weight(p),0,None)+1e-9;j=r.choice(len(p),count,replace=False,p=w/w.sum())
    else:j=np.arange(count)
    return list(zip(p[j],n[j]))
def lighten(s,mats,ratio=.62,small=None):
    """Fewer triangles in trim nobody looks at (bolt washers, ribs, beads)."""
    k=s.has(mats)
    if small:
        c=comps(s);z=np.array([np.ptp(s.P[c==i].reshape(-1,3),axis=0).max() for i in range(c.max()+1)]);k&=(z<small)[c]
    for i in np.unique(s.M[k]):
        j=k&(s.M==i);P=s.P[j];q,v=np.unique(np.round(P.reshape(-1,3),3),axis=0,return_inverse=True);v=v.reshape(-1,3);v=v[(v[:,0]!=v[:,1])&(v[:,1]!=v[:,2])&(v[:,0]!=v[:,2])]
        me=bpy.data.meshes.new('l');me.from_pydata(q.tolist(),[],v.tolist());o=bpy.data.objects.new('l',me);bpy.context.scene.collection.objects.link(o);_apply(o,'DECIMATE',ratio=ratio)
        me=o.data;Q=np.array([x.co[:] for x in me.vertices])[np.array([p.vertices[:] for p in me.polygons])];bpy.data.objects.remove(o,do_unlink=True)
        M=s.M.copy();s.take(~j);k=k[~j];n0=len(s.M);s.add(Q,np.repeat(unit(np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]))[:,None],3,1),s.names[i]);k=np.concatenate((k,np.zeros(len(Q),bool)));facet(s,np.arange(n0,len(s.M)))
def apart(s,mats,gap,where):
    """Keep the hidden side of a dented sheet clear of the struck side."""
    k=s.has(mats);s.P[k]=s.P[k]+s.N[k]*(gap*where(s.P[k]))[...,None]
def comps(s):
    q=np.round(s.P.reshape(-1,3)*50).astype(np.int64);q=np.c_[q,np.repeat(s.M,3)];_,v=np.unique(q,axis=0,return_inverse=True);v=v.reshape(-1,3);lab=np.arange(v.max()+1)
    while True:
        m=lab[v].min(1);new=lab.copy();np.minimum.at(new,v.ravel(),np.repeat(m,3));new=new[new]
        if (new==lab).all():break
        lab=new
    return np.unique(lab[v[:,0]],return_inverse=True)[1].ravel()
def pick(s,mats,test,name):
    """Rename connected pieces that pass test(size,middle,count)."""
    c=comps(s);k=s.has(mats);s.was=getattr(s,'was',{});s.was[name]=mats[0]
    for i in np.unique(c[k]):
        j=c==i;p=s.P[j].reshape(-1,3)
        if test(np.ptp(p,axis=0),(p.max(0)+p.min(0))/2,j.sum()):s.M[j&k]=s.id(name)
def wear(s,look,mats,f=None,wob=0,size=14,fine=True):
    """Give whole parts, or the region f(p)>0 of them, a weathered material. The soft edges are in the
    texture. First call wins, so special places come before the general coat."""
    mats=[m for m in mats if m in s.names]
    if not mats:return
    if LEVEL==4 and look=='rust2':look='rust1'  # a crash can break a new part, so broken is no rustier
    if look=='score2' and f is not None:
        # bare metal: one smooth outline in small steps with no islands, and thin scratches around it
        w=min(wob,.12);inner=lambda p:f(p)+w*noise(p,30,7,1);refine(s,13,[m for m in mats if m not in ('trim','alloy','chrome','copper097')],lambda p:np.abs(inner(p))<.10,3)
        wear(s,'score2-',mats,inner);wear(s,'score1',mats,lambda p:inner(p)+.38) if fine<2 else None;return  # fine=2: no ring, on dark dirty metal it shows as a clean patch
    look=look.rstrip('-');k=s.has(mats)
    if f is not None:
        g=(lambda p:f(p)+wob*noise(p,size,7,2)) if wob else f;split(s,g,mats) if fine else None;k=s.has(mats)&(g(s.P.mean(1))>0)
    was=getattr(s,'was',{})
    for i in np.unique(s.M[k]):
        m=s.names[i];s.M[k&(s.M==i)]=s.id(weather.name(was.get(m,m),look))
def ball(c,r):
    """Region inside an ellipsoid, 1 at its centre."""
    return lambda p:1-ball_(p,c,r)
def back(s,names=None):
    names=names or s.was
    for a,b in names.items():
        if a in s.names:s.M[s.M==s.names.index(a)]=s.id(b)
def snap(s,f,mats,cap):
    """Break off everything where f>0 and close the stump with a rough face."""
    k=split(s,f,mats);s.take(~k);P=s.P[s.has(mats)]
    if not len(P):return
    q=np.round(P.reshape(-1,3)*200).astype(np.int64);u,v=np.unique(q,axis=0,return_inverse=True);v=v.reshape(-1,3);X=np.zeros((len(u),3));X[v.ravel()]=P.reshape(-1,3)
    e={}
    for t in v.tolist():
        for a,b in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])):
            if (b,a) in e:del e[b,a]
            else:e[a,b]=1
    val=f(X[None])[0];edge={b:a for a,b in e if abs(val[a])<.35 and abs(val[b])<.35};seen=set();T=[]
    for a0 in list(edge):
        if a0 in seen:continue
        loop=[a0];x=edge[a0]
        while x in edge and x not in seen and x!=a0 and len(loop)<400:loop.append(x);seen.add(x);x=edge[x]
        seen.add(a0)
        if len(loop)<3:continue
        m=X[loop].mean(0)
        for i in range(len(loop)):T.append((m,X[loop[i-1]],X[loop[i]]))
    if T:T=np.array(T);g=unit(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]));s.add(T,np.repeat(g[:,None],3,1),cap)
def zig(seed,step=5.,amp=4.):
    r=np.random.RandomState(seed);k=r.uniform(-1,1,64)
    def go(t):
        x=np.asarray(t)/step+32;i=np.floor(x).astype(int);f=x-i;return amp*(k[i%64]*(1-f)+k[(i+1)%64]*f)
    return go
def drop(p,r=2.4,mat='wetoil160',h=2.2):
    turn(mat,V(p),[(0,r*.35),(-r*.5,r*.62),(-r*h*.6,r),(-r*h,r*.82),(-r*(h+.5),r*.25)],Z,10)
# --- reading and writing ----------------------------------------------------
NAT=json.loads((ROAD/'sg4.main.materials.json').read_text(encoding='utf8'))
SWAP={'rust160':'patina','wetoil160':'oil','grime160':'epdm','scale160':'stone','wetcool160':'teal807','coolant057':'teal807','copper097':'oxide','512_dark':'epdm','512_soot':'epdm','oil057Brown':'oil'}
def grab(key,at=None):
    """Base mesh in its own shop frame. at: where the car copy hangs its origin."""
    f=(ROAD/f'sg4_{key}.dae') if at is not None else (SHOP/f'stg_{key}.dae');t=f.read_text()
    a={i:np.array(b.split(),float).reshape(-1,3) for i,b in re.findall(r'<float_array id="(\w+)"[^>]*>([^<]*)<',t)};p,n=list(a.values())[:2];out=[]
    for m,b in re.findall(r'<triangles material="([^"]+)".*?<p>([^<]*)</p>',t,re.S):
        i=np.array(b.split(),int).reshape(-1,3,2);P=p[i[:,:,0]]*1000;N=n[i[:,:,1]]
        if at is not None:P=(P-[0,-1200,750])*[-1,-1,1]-at;N=N*[-1,-1,1]
        if len(P):out.append((m[4:],P,N))
    s=Soup(out);w=repair(s.P*.001,False)[0];s.P[w]=s.P[w][:,[0,2,1]];s.N[w]=-s.N[w][:,[0,2,1]];return s
def loosen(s):
    """The packer turns over any shell whose faces disagree on their winding. Cut metal can meet
    itself edge on, so such triangles are pulled off their neighbour by a few hundredths."""
    for _ in range(12):
        q=np.round(s.P.reshape(-1,3)*200).astype(np.int64);_,v=np.unique(q,axis=0,return_inverse=True);v=v.reshape(-1,3);a=v.ravel();b=v[:,[1,2,0]].ravel();n=int(v.max())+1
        real=a!=b;u=np.minimum(a,b)*n+np.maximum(a,b);_,ui,uc=np.unique(u,return_inverse=True,return_counts=True);o=np.argsort(ui,kind='stable');at=np.cumsum(uc)-uc;two=np.nonzero(uc==2)[0];e0,e1=o[at[two]],o[at[two]+1]
        bad=(a[e0]==a[e1])&real[e0]
        if not bad.any():return
        t0,t1=e0[bad]//3,e1[bad]//3;ar=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1);t=np.unique(np.where(ar[t0]<ar[t1],t0,t1))
        c=s.P[t].mean(1,keepdims=True);d=s.P[t]-c;s.P[t]=c+d*(1-.03/np.maximum(np.linalg.norm(d,axis=2,keepdims=True),.06))
    print('   still disagrees')
def tidy(s):
    """A snapped part stays one object: small shells that touch nothing else are dropped."""
    from mathutils.bvhtree import BVHTree
    n=len(s.P);C=comps(s);k=C.max()+1;size=np.bincount(C,minlength=k);par=list(range(k))
    def find(a):
        while par[a]!=a:par[a]=par[par[a]];a=par[a]
        return a
    tree=BVHTree.FromPolygons(s.P.reshape(-1,3).tolist(),np.arange(n*3).reshape(-1,3).tolist(),all_triangles=True)
    small=[i for i in range(k) if size[i]<200]
    for i in small:
        for p in np.unique(np.concatenate((s.P[C==i].reshape(-1,3),s.P[C==i].mean(1))),axis=0)[:60]:
            for h in tree.find_nearest_range(p.tolist(),4.):
                a,b=find(i),find(int(C[h[2]]))
                if a!=b:par[a]=b
    r=np.array([find(i) for i in range(k)])[C];u,c=np.unique(r,return_counts=True);bad=u[c<70]
    if len(bad):print('   loose bits dropped:',len(bad),int(c[c<70].sum()),'triangles');s.take(~np.isin(r,bad))
LEVEL=0;MADE={};NOTE={};ALIAS={};BASE={}
def save(key,level,s,at=None):
    global bm
    bmesh.ops.triangulate(bm,faces=list(bm.faces));bm.normal_update()
    for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<.74
    for f in bm.faces:f.smooth=True
    me=bpy.data.meshes.new('x');bm.to_mesh(me);bm.free();me.update()
    if len(me.polygons):
        v=np.array([p.co[:] for p in me.vertices]);n=np.array([c.vector[:] for c in me.corner_normals]);t=np.array([p.vertices[:] for p in me.polygons]);l=np.array([list(p.loop_indices) for p in me.polygons]);mi=np.array([p.material_index for p in me.polygons])
        P=v[t];N=n[l];ok=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)>1e-4
        for i,m in enumerate(materials):
            k=ok&(mi==i)
            if k.any():s.add(P[k],N[k],m)
    bpy.data.meshes.remove(me);materials.clear();bm=bmesh.new()
    if hasattr(s,'was'):back(s)
    s.take(np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1)>1e-3)
    if level>2:tidy(s)
    loosen(s)
    P=s.P.reshape(-1,3);N=unit(s.N.reshape(-1,3));M=s.M
    if at is not None:P=(P+at)*[-1,-1,1]+[0,-1200,750];N=N*[-1,-1,1]
    A=np.round(np.concatenate((P*.001,N),1),6);A[:,3:]=np.round(A[:,3:],4);u,ix=np.unique(A,axis=0,return_inverse=True);ix=ix.reshape(-1,3)
    g={}
    for i,m in enumerate(s.names):
        k=M==i
        if k.any():
            if at is not None:
                q=weather.NAME.match(m);m=SWAP.get(q.group(1),q.group(1))+'_'+q.group(2)+q.group(3) if q else SWAP.get(m,m)
            g.setdefault(('stg_' if at is None else 'sg4_')+m,[]).extend(ix[k].ravel().tolist())
    out=SHOP if at is None else ROAD
    lib={k for f in SHOP.glob('*.materials.json') for k in json.loads(f.read_text(encoding='utf8'))} if at is None else set(NAT)
    lib|={k for k in g if weather.NAME.match(k)}
    env=dict(out=out,materials=dict.fromkeys(lib),verts=u[:,:3].tolist(),normals=u[:,3:].tolist(),np=np,faces=g,print=lambda *a:None)
    src=WRITER[WRITER.index('def save(label)'):WRITER.index('def ring(')]
    if at is not None:src=src.replace('stg_','sg4_')
    exec(src,env);env['save'](f'{key}_c{level}' if level else key)
    if not level:return print(key,len(M))
    q=out/f"{'stg' if at is None else 'sg4'}_{key}_c{level}.dae";q.write_bytes(weather.coords(q.name,q.read_bytes()))
    b=BASE.get((key,at is None));t=len(M);flag='' if not b or t<=b*1.26 else '   OVER'
    print(f"{'sg4_' if at is not None else ''}{key}_c{level} {t} / {b}  {t/b:.2f}{flag}")
    if at is None:MADE.setdefault(key,set()).add(level)
SLIM='-slim' in sys.argv;QUICK='-q' in sys.argv;LIST='-n' in sys.argv
def make(keys,fn,at=None,levels=(2,3,4),note=''):
    global LEVEL
    if QUICK:keys=keys[:1] if isinstance(keys,(list,tuple)) else keys;at=None
    """fn(soup,level,key) damages one mesh. at gives the in-car copy too."""
    for key in keys if isinstance(keys,(list,tuple)) else [keys]:
        if LIST:NOTE[key]=note;continue
        for place in ([None] if at is None else [None,np.asarray(at,float)]):
            if place is not None and not (ROAD/f'sg4_{key}.dae').exists():continue
            for l in levels:
                s=grab(key,place);BASE[key,place is None]=len(s.M);LEVEL=l;random.seed(180+l);fn(s,l,key);save(key,l,s,place)
        NOTE[key]=note
GROUPS=[]
def group(f):GROUPS.append(f);return f
PAN=(0,0,-490)
@group
def pans():
    def pan(s,l,key):
        hero=np.array((48.,62.,-139.));pick(s,['dark'],lambda z,m,n:z[2]>110 and z[0]>318,'skin');pick(s,['dark'],lambda z,m,n:z[2]>110,'shell');pick(s,['dark'],lambda z,m,n:n<80 and m[2]<-60,'rib');sheet=['skin','shell'];skin=['skin']
        def stay(p):return np.maximum(sm(p[...,2],-34,-14),1-sm(ball_(p,(0,318,-98),(34,46,34)),.7,1.4))[...,None]
        low=lambda p:.15+sm(-p[...,2],60,135);high=lambda p:.12+2*sm(p[...,2],-46,-16)
        if l==2:ds=[dent((90,150,-139),(0,0,7),46,.1),dent((-150,40,-100),(6,0,0),40,.1)];refine(s,64,sheet)
        else:
            z=1 if l==3 else 1.15
            refine(s,24 if l==3 else 30,skin,lambda p:ball_(p,hero,(120*z,130*z,80*z))<1);refine(s,34,['shell'],lambda p:ball_(p,hero,(120*z,130*z,80*z))<1);refine(s,24,sheet,lambda p:(ball_(p,(-155,190,-96),(56,54,46))<1)|(ball_(p,(60,-190,-78),(70,60,50))<1));refine(s,90,sheet)
            ds=[dent(hero,(-6,4,48),(128,112,84),.22,.16,4,34),dent((-155,190,-96),(19,0,4),(60,58,46),.2,.2,8,22),dent((60,-190,-78),(0,0,12),(70,60,50),.2,.2,9)] if l==3 else \
               [dent(hero,(-22,10,66),(150,150,104),.26,.17,4,52),dent((-155,190,-96),(26,0,8),(70,64,54),.2,.2,8,22),dent((60,-190,-78),(0,0,16),(80,70,60),.2,.05,9)]
        f=moved_by(*ds);warp(s,lambda p:p+(f(p)-p)*(1-stay(p)),sheet+['dark','rib'])
        if l>2:apart(s,['shell'],11,lambda p:sm(np.linalg.norm(f(p)-p,axis=-1),.1,4)*sm(-p[...,2],20,40))
        lighten(s,['steel807','zinc','ash','nickel','phosphate','brass'],.6 if l<4 else .5);lighten(s,['dark','rib'],.55 if l<4 else .5)
        s.was={'skin':'dark','shell':'dark','rib':'dark','hurt':'dark'};rail=lambda p:p[...,2]+44
        if l==2:
            wear(s,'score1',skin,lambda p:np.minimum(ball((-20,100,-139),(105,135,12))(p),-129-p[...,2]),.3)
            wear(s,'rust2',skin,rail,16);wear(s,'rust1',skin+['rib']);wear(s,'rust1',['phosphate','steel807','zinc'])
        else:
            d=lambda p,r=(120,105,95):1-ball_(p,hero+[0,0,26 if l==3 else 40],r)
            paint(s,lambda p:d(p,(100,92,84))*1.5+noise(p,(20,40,20),3,2)*.35-.1,'hurt',skin)
        if l==4:
            c=(30,70,-86);n=(.22,-.12,-1)
            x0,x1,q0,q1,h=(-150,150,-50,300,-51) if key=='sump' else (-62,112,14,148,-52);P0=np.array([[(x0,q0,h),(x1,q1,h),(x1,q0,h)],[(x0,q0,h),(x0,q1,h),(x1,q1,h)]],float);s.add(P0,np.zeros((2,3,3))+[0,0,-1],'grime160');tear(s,c,n,84,46,sheet+['hurt','rib'],(0,1,0),None,'steel807',.36,24,5,26,petals=5,fine=34,reach=60)
            crack(s,((66,8),(100,26),(124,20)),c,n,5,'grime160','steel807',(0,1,0),3,5,.8);crack(s,((-68,-6),(-96,-28),(-118,-22)),c,n,5,'grime160','steel807',(0,1,0),4,5,.8)
            for x,y in ((52,18),(14,122),(74,96),(-26,60),(-60,120)):
                p,m,ok=hit(s,(x,y,-260),(0,0,1))
                if ok[0]:drop(p[0]+[0,0,.6],3.6 if y>50 else 2.8)
        if l>2:
            wear(s,'score2',['hurt']);wear(s,'score1',skin+['rib'],lambda p:d(p,(150,140,110)),.3) if l==3 else None;wear(s,'score2',skin,ball((-138,192,-92),(40,38,34)),.3)
            wear(s,'rust2',skin,rail,16) if l==3 else None
            wear(s,'rust1' if l==3 else 'oil2',skin+['rib']);wear(s,'rust2',['phosphate','steel807','zinc'])
    make(['sumpLoose1100','sumpWork1100','sumpOpenLoose080','sumpOpenWork080','sump'],pan,PAN,note='2 chipped paint, grime, rust at the rail. 3 dented sump scraped to bright metal, holds oil. 4 sump crushed and torn open, wet with oil')
RAD=(0,650,-313)
def shingles(s,x,z,rx,rz,side,mat,shape,seed,y=25.2,pitch=6.5,seg=5):
    """Fins knocked flat: overlapping strips with ragged ends."""
    r=random.Random(seed);P=[];N=[];k=int(2*rz/pitch)
    for i in range(k):
        h=z-rz+pitch*(i+.5);w=sqrt(max(.02,1-((h-z)/rz)**2))*rx;a=x-w*r.uniform(.75,1.12);b=x+w*r.uniform(.75,1.12);pts=[]
        for j in range(seg+1):
            t=j/seg;u=a+(b-a)*t;o=r.uniform(-1.6,1.6);e=0 if 0<j<seg else 1
            pts.append(((u,side*(y+.3),h+pitch*.62+o),(u+r.uniform(-3,3),side*(y+(1.8 if not e else .2)+r.uniform(0,1.6)),h-pitch*.62+o*1.5)))
        for (a1,b1),(a2,b2) in zip(pts,pts[1:]):P+=[(a1,b1,b2),(a1,b2,a2)]
    P=shape(np.array(P,float));g=unit(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]));w=g[:,1]*side<0;P[w]=P[w][:,[0,2,1]];g[w]*=-1;s.add(P,np.repeat(g[:,None],3,1),mat)
@group
def radiators():
    def rad(s,l,key):
        every=list(s.names);C=comps(s);tag={}
        for i in range(C.max()+1):
            k=C==i;p=s.P[k].reshape(-1,3);z=np.ptp(p,axis=0);n=k.sum()
            name='fin' if z[0]>600 and z[2]<3 and n==12 else 'tube' if z[2]>300 and z[0]<6 else 'gus' if n==332 and z[0]<10 else 'tank' if z[0]>700 and n>300 else None
            if name:
                m=s.names[s.M[k][0]]
                lo,hi=p.min(0),p.max(0)
                if name!='tank':
                    if name=='tube':lo[1]*=.9;hi[1]*=.9
                    q=np.array([(x,y,w) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for w in (lo[2],hi[2])]);f=[(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)][:8 if name=='tube' else 12]
                    f=np.array(f[4:]) if name=='fin' else np.array(f);m8=len(f);j=np.nonzero(k)[0];T=q[f].astype(float);G=unit(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]));bad=np.einsum('ij,ij->i',G,T.mean(1)-(lo+hi)/2)<0;T[bad]=T[bad][:,[0,2,1]];G[bad]*=-1
                    s.P[j[:m8]]=T;s.N[j[:m8]]=np.repeat(G[:,None],3,1);s.M[j[:m8]]=s.id(name);s.M[j[m8:]]=9999;tag[name]=m
                else:s.M[k]=s.id(name);tag[name]=m
        s.take(s.M!=9999)
        core=['fin','tube'];X=70.;wide=lambda p,a,b:np.exp(-((p[...,0]-X)/a)**2-((p[...,2]+10)/b)**4)
        if l==2:shape=lambda p:p-np.stack((0*p[...,0],3*wide(p,90,110),0*p[...,0]),-1)
        elif l==3:
            def shape(p):
                g=wide(p,105,150);t=sm(p[...,2],120,200)*np.exp(-((p[...,0]-X)/120)**2);y=sm(-p[...,2],120,200)*np.exp(-((p[...,0]-X)/120)**2)
                return p-np.stack((0*g,20*g+7*g*np.sin(p[...,0]*.05)-9*t,-9*t+5*y),-1)
        else:
            def shape(p):
                x=p[...,0];a=np.exp(-((x-X)/112)**2);fold=np.exp(-np.abs(x-X-p[...,2]*.16)/58);t=sm(p[...,2],100,200)*a;y=sm(-p[...,2],100,200)*a
                c=np.clip((235-np.abs(x-X+20))/90,0,1);c=c*c*(3-2*c);k=c*(26*a+34*fold)+c*5*np.sin(x*.07+p[...,2]*.03)
                return p-np.stack((-8*np.sin((x-X)/70)*a,k*(1-.35*t),24*t-15*y+5*a*np.sin(p[...,2]*.05)),-1)
        if l>2:
            refine(s,165 if l==3 else 125,core,lambda p:np.abs(p[...,0]-X)<(150 if l==3 else 165));refine(s,90,every,lambda p:(np.abs(p[...,0]-X)<170)&(np.abs(p[...,2])>140));refine(s,50 if l==3 else 66,['tank'],lambda p:(np.abs(p[...,0]-X)<170)&(np.abs(p[...,2])>140))
        lighten(s,[m for m in every if m not in ('ivory',)],.6,60)
        warp(s,shape,None,3.)
        T='tank';front=lambda p:.2+(p[...,1]>10)
        r=random.Random(9)
        lite='flat';s.was={**tag,'flat':'phosphate'}
        if l==2:
            for i,(x,z,a,b,sd) in enumerate(((60,40,44,17,1),(-170,-70,34,20,1),(200,-60,30,13,1),(-90,60,26,14,-1),(150,20,46,16,-1),(-230,-20,24,20,-1))):shingles(s,x,z,a,b,sd,lite,shape,i,seg=4)
        elif l==3:
            shingles(s,X,0,120,92,1,lite,shape,1,seg=7);shingles(s,X+20,-10,84,70,-1,lite,shape,2,seg=6);shingles(s,-190,60,40,24,1,lite,shape,3)
        else:
            shingles(s,X-10,0,175,128,1,lite,shape,1,seg=7);shingles(s,X,0,130,110,-1,lite,shape,2,seg=6);shingles(s,-200,-60,44,30,1,lite,shape,3)
        if l==4:
            tm=[T,'gus','steel807','scale160',tag['tank']]
            green='coolant057'
            for sd,(x,q,b) in ((1,(X-26,96,15)),(-1,(X+30,62,12))):
                p,n,ok=hit(s,(x,sd*120,166),(0,-sd,0))
                c=p[0];nn=unit(np.array((0,sd,.25)));tear(s,c,nn,q,b,tm,(0,0,1),15,'steel807',.4,13,6+sd,26,petals=5,fine=28,inner=False,reach=16)
        hot=lambda w:(lambda p:1-np.abs(p[...,0]-X)/w);tk=[T,'gus']
        if l==4:
            wear(s,'cool2',['flat'],lambda p:hot(78)(p)-.0055*(100-p[...,2]),.12,40);wear(s,'cool2',core,lambda p:hot(120)(p)+.003*(p[...,2]-60),.25,20,False);wear(s,'cool2',tk,hot(240),.3,30)
        if l==3:wear(s,'cool2',tk,hot(150),.3,30)
        wear(s,'score2' if l>2 else 'score1',['flat']);wear(s,'grime1' if l==2 else 'grime2',core);wear(s,'cool1',tk);wear(s,'rust1' if l<4 else 'rust2',['steel807','zinc','phosphate','brass'])
        back(s)
    make(['m4radiator1','m4radiator2','m4radiator4','bayRad090'],rad,RAD,note='2 patches of bent fins, dust, mineral stains. 3 wide patch of flattened fins, bowed core and tanks, dry. 4 core folded in, tank seams burst open, green coolant stains')
def slim():
    """The gussets on the base radiators were rounded boxes of 332 triangles, 30 of them. Plain
    boxes look the same from arm's length. Run once with -slim; a slim radiator is left alone."""
    for key in ('m4radiator1','m4radiator2','m4radiator4','bayRad090'):
        for place in (None,np.asarray(RAD,float)):
            if place is not None and not (ROAD/f'sg4_{key}.dae').exists():continue
            s=grab(key,place);C=comps(s);drop_=np.zeros(len(s.M),bool);new=[]
            for i in range(C.max()+1):
                k=C==i
                if k.sum()!=332 or np.ptp(s.P[k][...,0])>=10:continue
                p=s.P[k].reshape(-1,3);lo,hi=p.min(0),p.max(0);c=(lo+hi)/2;h=(hi-lo)/2-[.6,1.7,1.7];drop_|=k;m=s.names[s.M[k][0]]
                for a in range(3):
                    for g in (1,-1):
                        n=np.zeros(3);n[a]=g;u=np.roll(np.abs(n),1)*h;v=np.cross(n,np.roll(np.abs(n),1))*h;o=c+n*h;q=[o-u-v,o+u-v,o+u+v,o-u+v];new.append((np.array(((q[0],q[1],q[2]),(q[0],q[2],q[3]))),np.tile(n,(2,3,1)),m))
            if not new:continue
            s.take(~drop_)
            for x in new:s.add(*x)
            save(key,0,s,place)
def blades(s,test):
    """Rename every fan blade b0, b1 ... in order round the hub."""
    c=comps(s);out=[]
    for i in range(c.max()+1):
        k=c==i;p=s.P[k].reshape(-1,3);m=(p.max(0)+p.min(0))/2
        if test(np.ptp(p,axis=0),m,k.sum()):out.append((atan2(p[:,2].mean(),p[:,0].mean())%tau,k))
    out.sort(key=lambda x:x[0]);base=s.names[s.M[out[0][1]][0]];s.was={'b%d'%i:base for i in range(len(out))};A=[]
    for i,(a,k) in enumerate(out):s.M[k]=s.id('b%d'%i);A.append(a)
    return A
def polar(p,a):
    x,z=p[...,0],p[...,2];return x*cos(a)+z*sin(a),-x*sin(a)+z*cos(a)
def bend(s,name,a,r0,push,curl=0,twist=0):
    """Blade bent about a line at radius r0. push: how far the tip moves along y."""
    def go(p):
        r,t=polar(p,a);L=max(1,(200 if r.max()>170 else r.max())-r0);u=np.clip((r-r0)/L,0,1.2);k=u*u*(3-2*np.minimum(u,1));q=p.copy()
        d=k*curl;R=r-d;T=t+twist*k*20;q[...,0]=R*cos(a)-T*sin(a);q[...,2]=R*sin(a)+T*cos(a);q[...,1]=p[...,1]+push*k+t*twist*k*.5;return q
    warp(s,go,[name],.8)
@group
def fans():
    def fan(s,l,key):
        lighten(s,['zinc','steel807','satin111' if key=='auxFan' else 'brass','aluminium111','brass'],.5,100)
        A=blades(s,lambda z,m,n:n==320);B=['b%d'%i for i in range(len(A))];edge='steel807' if key=='auxFan' else 'scuff';n=len(A)
        lines=lambda i,r0,amp,seed,slant=0:(lambda p,a=A[i],z=zig(seed,7,amp):(lambda r,t:r-r0-z(t)-slant*t)(*polar(p,a)))
        if l==3:
            snap(s,lines(1,176,6,3,.9),['b1'],edge);refine(s,26,['b0'],None);bend(s,'b0',A[0],92,-52,20,.5)
            z=zig(8,5,3);snap(s,lambda p:(lambda r,t:14-np.hypot(r-158,(t-34)*1.0)+z(r))(*polar(p,A[3])),['b3'],edge)
        if l==4:
            snap(s,lines(1,96,9,3,.25),['b1'],edge);snap(s,lines(2,146,9,5,-.8),['b2'],edge)
            for i,(r0,push,c,t) in {0:(88,-62,34,.7),n-1:(96,34,12,-.5)}.items():refine(s,24,['b%d'%i]);bend(s,'b%d'%i,A[i],r0,push,c,t)
        for i in ([3] if l==3 else [0,3] if l==4 else []):
            a=A[i];o=V((cos(a),0,sin(a)))
            for sd in (1,-1):crack(s,((-34,-6),(-6,3),(22,-5)),tuple(o*(104 if l==3 else 122)),(0,sd,0),4 if l==3 else 6,'grime160',edge,tuple(o),i,5,.6)
        plain=key=='auxClutch'
        if plain and l>2:wear(s,'oil2' if l==4 else 'oil1',['aluminium111','satin111','zinc','alloy'])
        wear(s,'rust2',B,lambda p:np.hypot(p[...,0],p[...,2])-(150 if l==3 else 118),22) if not plain and l>2 else None
        wear(s,('grime1','grime2','grime2')[l-2] if plain else ('rust1','rust1','rust1')[l-2],B);wear(s,'rust1' if l==2 else 'rust2',['zinc','steel807','satin111','phosphate','dark'])
        back(s)
    make(['auxFan','auxClutch'],fan,None,note='2 rust, grime and nicks. 3 one blade bent, one chipped, crack at a root, still turns. 4 blades snapped off and folded over')
    def electric(s,l,key):
        lighten(s,['dark'],.34);lighten(s,['zinc','epdm','phosphate','satin111'],.5)
        A=blades(s,lambda z,m,n:z[1]>19 and n<130 and m[0]**2+m[2]**2>50**2 and m[0]**2+m[2]**2<100**2 and max(z[0],z[2])>60);B=['b%d'%i for i in range(len(A))];n=len(A);edge='scuff'
        lines=lambda i,r0,amp,seed,slant=0:(lambda p,a=A[i],z=zig(seed,7,amp):(lambda r,t:r-r0-z(t)-slant*t)(*polar(p,a)))
        pick(s,['dark'],lambda z,m,n:z[0]>300,'ring');pick(s,['dark'],lambda z,m,n:z[0]>120 and z[1]<6,'wire');s.was.update({'ring':'dark','wire':'dark'})
        ang=lambda p,a:(np.arctan2(p[...,2],p[...,0])-a+pi)%tau-pi
        if l==3:
            snap(s,lines(1,88,7,3,.8),['b1'],edge);snap(s,lines(2,116,6,5,-.7),['b2'],edge);snap(s,lines(n-2,104,6,4,-.6),['b%d'%(n-2)],edge)
            refine(s,16,['wire'],lambda p:np.abs(ang(p,.9))<.55);warp(s,lambda p:p+np.stack((0*p[...,0],22*np.exp(-((ang(p,.9))/.30)**2)*sm(np.hypot(p[...,0],p[...,2]),60,95),0*p[...,0]),-1),['wire'],.5)
        if l==4:
            for i,r,sl in ((1,62,.2),(2,66,-.3),(4,98,.9)):snap(s,lines(i,r,7,i,sl),['b%d'%i],edge)
            refine(s,20,['b0']);bend(s,'b0',A[0],60,16,16,.8)
            z=zig(4,.06,.055);y=lambda p:.017*p[...,1]
            snap(s,lambda p:.20-np.abs(ang(p,.62)+y(p))+z(p[...,1]*.02+np.hypot(p[...,0],p[...,2])*.004),['ring'],edge)
            snap(s,lambda p:.24-np.abs(ang(p,.62))+z(np.hypot(p[...,0],p[...,2])*.02),['wire'],edge)
            refine(s,16,['wire'],lambda p:np.abs(ang(p,.62))<.7);warp(s,lambda p:p+np.stack((0*p[...,0],24*np.exp(-((ang(p,.62))/.34)**2)*sm(np.hypot(p[...,0],p[...,2]),60,95),-9*np.exp(-((ang(p,.62))/.34)**2)),-1),['wire'],.5)
        for i,a in enumerate((2.3,4.4) if l==3 else (2.5,4.2,5.5) if l==4 else ()):
            for sd in (1,-1):crack(s,((-24,-3),(0,3),(22,-2)),(147*cos(a),-4,147*sin(a)),(cos(a)*sd,0,sin(a)*sd),4 if l==3 else 5.5,'grime160',edge,(0,1,0),i,4,.5)
        wear(s,'dry2' if l==2 else 'dry1',['ring']);wear(s,('dry1','grime2','grime2')[l-2],['wire']);wear(s,('grime2','grime2','grime1')[l-2],B)
        wear(s,('rust1','rust2','burnt2')[l-2],['phosphate']);wear(s,'rust1' if l<4 else 'rust2',['satin111','zinc','steel807'])
        back(s)
    make(['m4electricFan1','m4electricFan2'],electric,(0,704,-300),note='2 dust, faded plastic, nicks. 3 two blades chipped, guard bent, shroud cracked. 4 blades gone, piece of the shroud missing, motor scorched')
def along(s,mats,p,r=26):
    """Direction of a pipe or strap near p."""
    q=s.P[s.has(mats)].reshape(-1,3);q=q[np.linalg.norm(q-p,axis=1)<r*2.2];q=q if len(q) else s.P[s.has(mats)].reshape(-1,3)[:9];w=np.linalg.svd(q-q.mean(0),full_matrices=False)[2][0];return w if w[np.abs(w).argmax()]>0 else -w
def swell(s,mats,keep_,*spots_):
    """Push the skin out along its own normals. spots_: (centre, radius, amount)."""
    k=s.has(mats);P=s.P[k];_,at=np.unique(np.round(P.reshape(-1,3)*20).astype(np.int64),axis=0,return_inverse=True);at=at.ravel();g=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);acc=np.zeros((at.max()+1,3));np.add.at(acc,at,np.repeat(g,3,0));n=unit(acc)[at].reshape(-1,3,3);w=0
    for c,r,a in spots_:w=w+a*np.exp(-(np.linalg.norm(P-c,axis=2)/r)**2)
    s.P[k]=P+n*(w*keep_(P))[...,None]
@group
def hoses():
    side={'upper':((130,420,60),(.15,-.25,1)),'lower':((-300,470,-370),(-.8,0,.55)),'bypass':((109,328,-60),(.75,.2,.55))}
    def hose(s,l,key):
        big='bypass' not in key;kind=[k for k in side if k in key][0];pick(s,['epdm'],lambda z,m,n:n>400,'hose');h=['hose'];R=19 if big else 11
        lighten(s,['phosphate','alloy','zinc','steel807','epdm','aluminium111'],.55)
        q=s.P[s.has(h)].reshape(-1,3);mid=(q.max(0)+q.min(0))/2;n=unit(np.array(side[kind][1],float))
        # a point on the hose, seen from its open side
        cen=(q[q[:,1]>np.median(q[:,1])] if kind=='lower' else q).mean(0);t=along(s,h,q[np.linalg.norm(q-cen,axis=1).argmin()],R)
        near_=q[np.linalg.norm(q-cen,axis=1).argmin()];ring_=q[np.abs((q-near_)@t)<R*.7];ring_=ring_[np.linalg.norm(ring_-near_,axis=1)<R*2.3];ax=ring_.mean(0);n=unit(n-t*(n@t))
        top,tn,ok=hit(s,ax+n*R*4,-n);top=top[0];tn=n
        refine(s,(30,17,19)[l-2],h,lambda p:np.linalg.norm(p-ax,axis=-1)<R*(3.4 if l==3 else 4))
        other=lambda d:(lambda k:q[k])(np.linalg.norm(q-(ax+t*d),axis=1).argmin())
        cl=s.P[s.has(['alloy'])].reshape(-1,3)[::7];calm=lambda P:sm(np.linalg.norm(P[...,None,:]-cl,axis=-1).min(-1),R*.35,R*1.9)
        if l==3:
            swell(s,h,calm,(ax,R*(2.1 if kind!='lower' else 1.7),R*.95),(other(R*5),R*1.5,R*.5));facet(s,s.has(h),.55)
        if l==4:
            swell(s,h,calm,(ax,R*2.6,R*.32));facet(s,s.has(h),.55)
        ends=[q[np.abs(q-e).sum(1).argmin()] for e in ((s.P[s.has(['alloy'])].reshape(-1,3)).min(0),(s.P[s.has(['alloy'])].reshape(-1,3)).max(0))]
        cl=s.P[s.has(['alloy'])].reshape(-1,3)
        edge=lambda p:np.exp(-(np.min(np.linalg.norm(p[:,None]-cl[None,::9],axis=2),1)/(R*1.6))**2)
        at=spots(s,(0,9,0)[l-2],h,None,8) if l==3 else [];r=random.Random(4)
        for i,(p,m) in enumerate(at):
            L=R*r.uniform(.35,.7)*(1 if l==2 else 1.35);tt=unit(np.cross(m,t));up=tt*r.uniform(.6,1)+t*r.uniform(-.5,.5)
            crack(s,((0,-L),(R*.06,0),(0,L)),p,m,(1.3,2.4,1.8)[l-2]*(R/19)**.5,'512_dark',None,tuple(up),i,R*.3,.45)
        if l==3:
            top,_,_=hit(s,ax+n*R*4,-n);crack(s,((0,-R*1.9),(R*.12,-R*.5),(-R*.1,R*.5),(0,R*1.9)),top[0],n,R*.17,'512_dark','rubber',tuple(t),2,R*.12,.6)
            for k_ in (-1,1):crack(s,((R*.75*k_,-R),(R*.6*k_,R*.8)),top[0],n,R*.1,'512_dark','rubber',tuple(t),5+k_,R*.12,.6)
        if l==4:
            top,_,_=hit(s,ax+n*R*4,-n);top=top[0]
            tear(s,top-n*.5,n,R*.72,R*(3.1 if kind!='lower' else 2.1),h+['slate','512_dark','scuff','scale160','coolant057'],tuple(t),R*.95,'hoseIn',.22,R*.7,7,24,'512_dark',petals=4,fine=11,inner=False,wall=1.6,reach=R*.8)
            s.was['hoseIn']='rubber';wear(s,'cool1',h,lambda p:1-np.linalg.norm(p-ax,axis=-1)/(R*4.6),.25,R)
        wear(s,'dry1' if l!=3 else 'dry2',h+['hoseIn']);wear(s,'rust1' if l<4 else 'rust2',['alloy','zinc','steel807','phosphate']);wear(s,'cool1',['aluminium111'])
    make(['m4upperHose','m4upperHoseFree150','m4lowerHose','m4lowerHoseFree150','bypass1500','bypass1501'],hose,(0,0,0),note='2 dull, fine cracks, white crust at the clamps. 3 swollen soft bulge with long cracks, holds for now. 4 split wide open, coolant over it')
def loop(s,mats,n=240):
    """Belt centre line in x,z as closed path, with its length."""
    q=s.P[s.has(mats)].reshape(-1,3);c=np.array(((q[:,0].min()+q[:,0].max())/2,(q[:,2].min()+q[:,2].max())/2));a=np.arctan2(q[:,2]-c[1],q[:,0]-c[0]);d=np.hypot(q[:,0]-c[0],q[:,2]-c[1]);A=np.linspace(-pi,pi,n,endpoint=False)
    # ray against every edge keeps long straights exact
    P=s.P[s.has(mats)];o=np.zeros(n);i_=np.full(n,1e9);E0=P.reshape(-1,3)[:,[0,2]]-c;E1=P[:,[1,2,0]].reshape(-1,3)[:,[0,2]]-c
    for i,x in enumerate(A):
        u=np.array((cos(x),sin(x)));w=np.array((-u[1],u[0]));f,g=E0@w,E1@w;k=(f*g<=0)&(np.abs(f-g)>1e-9);t=(f/(np.where(np.abs(f-g)<1e-9,1,f-g)))[k];r=(E0[k]@u)*(1-t)+(E1[k]@u)*t;r=r[r>0]
        if len(r):o[i],i_[i]=r.max(),r.min()
    M=c+np.c_[np.cos(A),np.sin(A)]*((o+i_)/2)[:,None];L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.r_[M,M[:1]],axis=0),axis=1))]
    def arc_(p):
        a=np.arctan2(p[...,2]-c[1],p[...,0]-c[0]);x=(a+pi)/tau*n;i=np.floor(x).astype(int)%n;f=x-np.floor(x);return L[i]*(1-f)+L[i+1]*f
    T=unit(np.roll(M,-3,0)-np.roll(M,3,0));flat=[]
    for i in range(n):flat.append(sum(T[(i+j)%n]@T[i]>.9998 for j in range(-45,46)))
    return c,M,L[-1],arc_,T,int(np.argmax(flat)),L,float(np.median(o-i_))/2
@group
def belts():
    def belt(s,l,key):
        every=list(s.names);B=[m for m in every if m!='ivory'];tooth='r6' in key;y0,y1=s.P[:,:,1].min(),s.P[:,:,1].max()
        lighten(s,B,.3 if len(s.M)>5000 else .6)
        c,M,total,A,T,i0,L,half=loop(s,B);gap=lambda p,x:(A(p)-x+total/2)%total-total/2;s0=L[i0];r=random.Random(3)
        at=lambda x:(lambda i:(M[i],T[i],np.array((-T[i][1],T[i][0]))*(-1 if np.array((-T[i][1],T[i][0]))@(M[i]-c)<0 else 1)))(int(np.searchsorted(L,x%total)-1)%len(M))
        W=(y1-y0);far=y1
        # glaze on the running faces, seen as pale bands
        step=26 if not tooth else 34
        if l==4:
            refine(s,step*2.4,B,lambda p:np.abs(gap(p,s0))<200);refine(s,30,B,lambda p:np.abs(gap(p,s0))<48)
            for sg in (1,):
                def slack(p):
                    g=gap(p,s0);q=p.copy();u=np.sign(g+1e-9);k=np.exp(-np.abs(g)/ (46 if not tooth else 60));m,t,n=at(s0)
                    out=np.where(u>0,1.,-.75)*k*(34 if not tooth else 46);tw=np.where(u>0,1.,-.4)*k*(16 if not tooth else 9)
                    q[...,0]+=n[0]*out;q[...,2]+=n[1]*out;q[...,1]+=tw;return q
            z1=zig(3,2.4,5.5);z2=zig(5,2.4,5.5)
            snap(s,lambda p:(20 if not tooth else 26)-np.abs(gap(p,s0))+np.where(gap(p,s0)>0,z1(p[...,1]*(1 if not tooth else .5)+p[...,0]*.4),z2(p[...,1]*(1 if not tooth else .5)-p[...,2]*.4)),every,'slate')
            refine(s,30 if not tooth else 30,B,lambda p:np.abs(gap(p,s0))<(110 if not tooth else 240));warp(s,slack,None,.5)
            for sg in (-1,1):
                for i in range(9 if not tooth else 16):
                    m,t,n=at(s0+sg*(19 if not tooth else 25));k=1 if sg>0 else -.75;o=(34 if not tooth else 46)*k*.66;yy=y0+W*r.uniform(.1,.9)+(11 if sg>0 else -4)*(1 if not tooth else .5);d=-sg*t
                    p=np.array((m[0]+n[0]*o,yy,m[1]+n[1]*o));Ln=r.uniform(9,30);dd=np.array((d[0]+n[0]*r.uniform(-.2,.9)*k,r.uniform(-.5,.5),d[1]+n[1]*r.uniform(-.2,.9)*k-.25))
                    tube('stone' if i%3 else 'paper',[tuple(p-dd*6),tuple(p+dd*Ln*.5),tuple(p+dd*Ln+np.array((0,0,-Ln*.25)))],.8,3,1)
        if l>=3:
            for i in range((5,3)[l-3]):
                x=s0+total*(.13+.17*i+.02*r.random());m,t,n=at(x);o=(half+1)*(1 if i%2 else -1)*(-1 if tooth else 1);pt=np.array((m[0]+n[0]*o,(y0+y1)/2+W*(.42 if i%3 else -.42)*(1 if tooth else .9),m[1]+n[1]*o));rr=(6.2 if not tooth else 11)+r.uniform(0,2)
                z=zig(i,3,1.4);refine(s,lambda p:np.maximum(12,(np.linalg.norm(p-pt,axis=-1)-rr*1.6)*1.8+12),B);snap(s,lambda p:np.where(np.linalg.norm(p-pt,axis=-1)<rr*3,rr-ball_(p,pt,1)+z(p[...,0]+p[...,2]),-1.),B,'slate')
        k=0 if l==2 else int(total/22)
        for i in range(k):
            x=(i+r.uniform(-.3,.3))*total/k;m,t,n=at(x)
            if l==4 and abs((x-s0+total/2)%total-total/2)<70:continue
            for d,face_n in ((np.array((0,1.,0)),(0,-1,0)),(np.array((n[0],0,n[1])),None),(np.array((-n[0],0,-n[1])),None)):
                if 1:
                    if r.random()<.35:continue
                    p,q,ok=hit(s,(m[0]+d[0]*40+t[0]*2,(y0+y1)/2+d[1]*(W+30),m[1]+d[2]*40+t[1]*2),-d,120)
                    if ok[0]:
                        w=(half if d[1] else W/2)*.92;up=np.cross(q[0],(t[0],0,t[1]));u=[(0,-w),(r.uniform(-1,1),0),(0,w)];crack(s,u,p[0],q[0],1.9,'512_dark',None,tuple(up),i,2.4 if not tooth else 5,.4)
        if l==3:
            for i in range(7):
                m,t,n=at(s0+total*(.05+.13*i));o=half*.7*(1 if i%2 else -1);p=np.array((m[0]+n[0]*o,y1-W*.1,m[1]+n[1]*o));Ln=r.uniform(14,34)
                tube('stone',[tuple(p),tuple(p+np.array((t[0]*Ln*.5+n[0]*3*(1 if o>0 else -1),3,t[1]*Ln*.5+n[1]*3*(1 if o>0 else -1)))),tuple(p+np.array((t[0]*Ln+n[0]*9*(1 if o>0 else -1),5,t[1]*Ln+n[1]*9*(1 if o>0 else -1))))],.7,3,1)
        wear(s,'dry1' if l==2 else 'dry2',B)
    make(['belt'],belt,(0,360,-210),note='2 glazed grey bands. 3 cracked across, chunks missing, loose cords. 4 snapped, frayed ends hang apart')
    make(['auxBelt','auxSportBelt'],belt,(0,0,0),note='same as belt')
@group
def pumps():
    def pump(s,l,key):
        lighten(s,['zinc','phosphate','steel807','dark','agedIron','alloy'],.5,100)
        pick(s,['steel807'],lambda z,m,n:z[0]>150 and n>300,'sheave');pick(s,['satin111'],lambda z,m,n:z[0]>300,'body');lighten(s,['sheave'],.5);lighten(s,['body'],.8)
        b=['body'];w=['sheave'];r=random.Random(5);low=lambda p:.2+sm(-p[...,2],-10,60)
        if l>2:
            a0=.9;c=np.array((80*cos(a0),40,80*sin(a0)));refine(s,14,w,lambda p:ball_(p,c,46)<1)
            warp(s,moved_by(dent(c,(-15*cos(a0),-9,-15*sin(a0)) if l==4 else (-9*cos(a0),-5,-9*sin(a0)),(34,40,34),.1,.1,3,12)),w)
        if l==4:
            a1=2.5;c1=np.array((82*cos(a1),40,82*sin(a1)));refine(s,12,w,lambda p:ball_(p,c1,40)<1);z=zig(4,6,5);snap(s,lambda p:np.where(ball_(p,c1,1)<60,29-ball_(p,c1,1)+z(p[...,0]-p[...,2]),-1.),w,'phosphate')
            k=s.has(w+['alloy','satin111'])
            def tilt(p):
                h=sm(p[...,1],20,30);q=p.copy();q[...,1]+=h*(p[...,0]*.055+p[...,2]*.03);q[...,2]-=h*3;return q
            warp(s,tilt,None,3.)
        if l>2:
            p,m,ok=hit(s,(118,90,-6),(0,-1,0));crack(s,((-26,-14),(-6,2),(18,12),(30,30)),p[0],m[0],4 if l==3 else 6,'512_dark','steel807',(0,0,1),3,5,.7)
        if l==4:
            p,m,ok=hit(s,(-118,120,-28),(0,-1,0));n=unit(m[0]+np.array((0,1.,.2)));tear(s,p[0],n,25,17,b+['patina','scale160','grime160','coolant057'],(0,0,1),24,'steel807',.34,7,3,22,petals=4,fine=10,inner=False,wall=2.4,reach=26)
            wear(s,'cool2',b,ball(p[0]+[0,0,-14],(70,60,52)),.3)
        if l>2:wear(s,'cool2',b,lambda p:-14-p[...,2],14)
        wear(s,'cool1',b);wear(s,'rust1' if l<4 else 'rust2',w,(lambda p:np.hypot(p[...,0],p[...,2])-66) if l==3 else None);wear(s,'rust2' if l==3 else 'rust1',w);wear(s,'rust1' if l==2 else 'rust2',['phosphate','zinc','steel807','dark','agedIron','alloy'])
    make(['waterPump'],pump,(0,360,-210),note='2 surface rust, mineral marks. 3 bent pulley rim, crack, crusty weep. 4 housing broken open, pulley chunk missing and crooked, coolant run')
@group
def thermostats():
    def stat(s,l,key):
        lighten(s,['steel807','phosphate','zinc','nickel','brass','epdm'],.5);skin='aluminium111' if key[-1]=='1' else 'dark'
        pick(s,[skin],lambda z,m,n:n>300 and z[1]>90,'neck');b=[skin,'neck'];r=random.Random(3);R=18
        if l==3:refine(s,9,['neck']);warp(s,moved_by(dent((-17,26,52),(3.4,0,-1.4),(17,24,19),.2,.05,4,14)))
        if l==3:
            p,m,ok=hit(s,(-60,30,46),(1,0,0));crack(s,((-16,-7),(-4,2),(10,-3),(22,6)),p[0],m[0],1.8,'512_dark','nickel',(0,0,1),4,3,.5)
            p,m,ok=hit(s,(22,4,60),(0,0,-1));crack(s,((-8,-14),(0,2),(4,16)),p[0],m[0],2,'512_dark','nickel',(0,1,0),6,3,.5)
        if l==4:
            for sd in (-1,1):
                p,m,ok=hit(s,(sd*70,24,58),(-sd,0,-.12));n=unit(m[0]+np.array((sd*.4,0,.25)));tear(s,p[0],n,13,15,b+['scale160','grime160','patina','coolant057'],(0,0,1),14,'nickel',.38,5,4+sd,20,petals=3,fine=6,inner=False,wall=2.2,reach=15)
                crack(s,((14,4),(24,-4),(36,2)),p[0]-n*2,n,2.2,'512_dark','nickel',(0,0,1),7,3,.6)
            p,m,ok=hit(s,(-24,4,60),(0,0,-1));crack(s,((-10,-10),(0,2),(9,14)),p[0],m[0],2.6,'512_dark','nickel',(0,1,0),6,3,.5)
        if l>2:wear(s,'cool2',b,(lambda p:16-p[...,2]) if l==3 else (lambda p:52-p[...,2]),8)
        if l==2:wear(s,'cool2',b,lambda p:22-p[...,2],7)
        wear(s,'cool1',b);wear(s,('rust1','rust2','rust2')[l-2],['steel807','zinc','brass','phosphate'])
    make(['m4thermostat1','m4thermostat2'],stat,(0,182,-57),note='2 scale and stains. 3 dented neck with a crack, crusted flange. 4 neck broken open, coolant stains')
@group
def caps():
    def cap(s,l,key):
        lighten(s,['nickel','zinc','steel807'],.7);m0='nickel' if key[0]=='b' else 'steel807';ear='nickel' if key[0]=='b' else 'zinc';pick(s,[ear],lambda z,m,n:abs(m[0])>20 and z[0]<24,'ear');b=[m0,'ear'];r=random.Random(3)
        top=s.P[:,:,2].max()
        if l>2:refine(s,7.5,[m0,'ivory','blue','dark'],lambda p:p[...,2]>top-6);warp(s,moved_by(dent((9,-8,top),(0,0,-3.4 if l==3 else -7),(17,15,14),.2,.1,4,9)))
        if l==4:z=zig(3,2,1.6);snap(s,lambda p:p[...,0]-26-z(p[...,1]),['ear'],'patina');warp(s,lambda p:p+np.stack((0*p[...,0],0*p[...,0],6*sm(-p[...,0],26,38)),-1),['ear'])
        if l>2:
            p,m,ok=hit(s,(-4,6,60),(0,0,-1));crack(s,((-18,-9),(-6,2),(5,-2),(17,9)),p[0],(0,0,1),1.3 if l==3 else 2.8,'512_dark','steel807' if key[0]=='b' else 'nickel',(0,1,0),5,2,.5)
        s.was={'ear':ear}
        wear(s,('rust1','rust2','rust2')[l-2],b);wear(s,('grime1','grime2','rust2')[l-2],['ivory','blue'])
    make(['bayRadCap090','m4waterCap130'],cap,None,note='2 rust specks and scale. 3 dented, cracked top, crusted rim. 4 ear snapped off, caved in and split')
@group
def pulleys():
    def rim(s,names,a0,R,y,depth,push,seed,rad=30):
        c=np.array((R*cos(a0),y,R*sin(a0)));refine(s,rad*.42,names,lambda p:ball_(p,c,rad*1.4)<1);warp(s,moved_by(dent(c,(-depth*cos(a0),push,-depth*sin(a0)),(rad,rad,rad),.1,.1,seed,12)),names)
    def bite(s,names,a0,R,y,size,seed,capm):
        c=np.array((R*cos(a0),y,R*sin(a0)));refine(s,size*.4,names,lambda p:ball_(p,c,size*1.5)<1);z=zig(seed,size*.22,size*.16);snap(s,lambda p:np.where(ball_(p,c,1)<size*2,size-np.hypot(p[...,0]-c[0],p[...,2]-c[2])+z(p[...,0]*sin(a0)-p[...,2]*cos(a0)+p[...,1]*.4),-1.),names,capm)
    def damper(s,l,key):
        lighten(s,['steel807','phosphate','dark','zinc','satin111','epdm'],.62)
        pick(s,['phosphate'],lambda z,m,n:z[0]>150,'ring');pick(s,['satin111'],lambda z,m,n:z[0]>150,'sheave');pick(s,['epdm'],lambda z,m,n:z[0]>100,'rubber_');s.was['rubber_']='epdm'
        if l==3:
            warp(s,lambda p:p+np.stack((0*p[...,0],0*p[...,0]-4.5,0*p[...,0]),-1),['ring'],9);rim(s,['sheave'],.5,76,42,9,-4,3,24)
            for i in range(10):
                a=i*tau/10+.2;q=(60.5*cos(a),-3 if i%2 else 1,60.5*sin(a));u=(-sin(a),0,cos(a));tube('epdm',[tuple(np.array(q)-np.array(u)*7),(q[0],q[1]-5-i%3*2,q[2]),tuple(np.array(q)+np.array(u)*8)],2.6,6,1)
        if l==4:
            bite(s,['sheave'],.75,78,42,30,3,'phosphate');rim(s,['sheave'],2.6,76,42,13,-9,4,30)
            bite(s,['ring'],3.6,78,14,34,5,'phosphate')
            warp(s,lambda p:p+np.stack((0*p[...,0]+2.5,-9-.045*p[...,0]-.05*p[...,2],0*p[...,0]-3),-1),['ring'],99)
            for i in range(14):
                a=i*tau/14+.3+.1*(i%3);R=62+(i%3)*3;q=np.array((R*cos(a),-7-(i%4)*3,R*sin(a)));u=np.array((-sin(a),0,cos(a)));e=np.array((cos(a),0,sin(a)));tube('epdm',[tuple(q-u*9+[0,7,0]),tuple(q+e*(i%3)*3),tuple(q+u*(8+i%3*5)+e*(3+i%4*3)+[0,-3-i%3*3,0])],3 if i%2 else 2.2,6,1)
            for a in (1.5,4.6):crack(s,((-13,-3),(0,2),(13,-2)),(60*cos(a),58,60*sin(a)),(0,1,0),3,'512_dark','steel807',(cos(a),0,sin(a)),5,3,.5)
        wear(s,'dry1' if l==2 else 'dry2',['rubber_']);wear(s,'rust1' if l==2 else 'rust2',['ring']);wear(s,'rust1' if l<4 else 'rust2',['sheave','satin111']);wear(s,'rust1' if l<4 else 'rust2',['steel807','phosphate','zinc'])
    make(['balancer'],damper,None,note='2 rust. 3 outer ring walked back, rubber squeezed out, rim bent. 4 rim and ring broken, rubber torn out, ring crooked')
@group
def fronts():
    def cover(s,l,key):
        pick(s,['phosphate'],lambda z,m,n:n>1000 and z[0]>200,'skin');lighten(s,['zinc','steel807','phosphate','epdm'],.6);b=['skin'];X=(6,30,62);r=random.Random(3)
        low=lambda p:.15+sm(-p[...,2],20,200)
        if l>2:
            c=np.array((8.,36.,40.));refine(s,15 if l==3 else 17,b,lambda p:ball_(p,c,(74,60,66))<1)
            warp(s,moved_by(dent(c,(0,-13,0) if l==3 else (2,-21,-3),(62,50,56) if l==3 else (70,55,64),.2,.14,4,20)),b+['phosphate'])
        if l==3:
            p,m,ok=hit(s,(30,90,60),(0,-1,0));crack(s,((-34,-8),(-10,4),(14,-6),(40,16),(58,8)),p[0],(0,1,0),2.6,'512_dark','alloy',(0,0,1),4,4,.7)
        if l==4:
            p,m,ok=hit(s,(10,90,40),(0,-1,0));cc=p[0];tear(s,cc,(0,1,.05),42,31,b+['alloy','grime160','patina','rust160','wetoil160','phosphate'],(0,0,1),17,'alloy',.42,11,5,26,petals=5,fine=19,inner=False,wall=2.4,reach=30);p,m,ok=hit(s,(10,-90,40),(0,1,0));tear(s,p[0],(0,-1,0),38,28,b+['alloy','grime160','patina','rust160','wetoil160','phosphate'],(0,0,1),12,'alloy',.42,8,9,22,petals=5,fine=24,inner=False,wall=2.4,reach=24)
            for i,u in enumerate((((44,6),(66,20),(84,14)),((-42,-8),(-62,-2),(-80,-18)),((10,-32),(4,-54),(16,-82)),((-14,30),(-22,48),(-14,66)))):crack(s,u,cc+[0,8,0],(0,1,0),3.4,'512_dark','alloy',(0,0,1),i,4,.8)
        if l>2:g=ball(c,(40,60,34) if l==3 else (60,60,50));wear(s,'score2',b,lambda p:np.minimum(g(p),(p[...,1]-22)/20),.45,14,2)
        wear(s,'grime1' if l==2 else 'grime2' if l==3 else 'oil2',b);wear(s,'rust1' if l<4 else 'rust2',['phosphate','zinc','steel807'])
    make(['timingCover'],cover,(0,310,-210),note='2 oily dirt, flaked finish. 3 dented and scraped bright, one crack, damp. 4 smashed hole with cracks around it, oil down the front')
    def valve(s,l,key):
        paint_=[m for m in s.names if m.startswith('paint') or m in ('chrome','alloy','oxblood')];skinm=None
        for m in paint_:
            pick(s,[m],lambda z,q,n:z[1]>560 and z[2]>60,'skin')
            if 'skin' in s.names and (s.M==s.names.index('skin')).any():skinm=m;break
        lighten(s,['steel807','phosphate','nickel'],.55);pick(s,[skinm],lambda z,m,n:z[1]>10,'trim');b=['skin'];fins=[m for m in s.names if m in ('alloy','chrome','copper097','trim')];r=random.Random(6);bare='alloy' if skinm!='alloy' else 'steel807';bare='steel807' if skinm=='chrome' else bare
        top=lambda p:.2+sm(p[...,2],50,95)
        if l>2:
            c=np.array((26.,-60.,98.));e=np.array((66.,120.,60.));q=lambda p:(ball_(p,c,(80,105,70))<1)|(ball_(p,e,(50,80,60))<1)
            refine(s,46 if l==3 else 48,b+['satin111'],q);refine(s,44,fins,lambda p:ball_(p,c,(80,105,70))<1)
            ds=[dent(c,(-3,3,-17) if l==3 else (-8,4,-34),(62,88,56) if l==3 else (74,104,62),.2,.13,5,24),dent(e,(-9,0,0) if l==3 else (-15,0,-3),(44,66,46),.2,.16,7,18)]
            f=moved_by(*ds);hold=lambda p:sm(p[...,2],14,30)[...,None];warp(s,lambda p:p+(f(p)-p)*hold(p),b+fins+['satin111'])
            if l==3:lighten(s,fins,.3)
        if l==3:
            p,m,ok=hit(s,(40,-20,200),(0,0,-1));crack(s,((-10,-34),(4,-6),(-4,18),(12,44)),p[0],(0,0,1),2.8,'512_dark',bare,(0,1,0),4,4,.9)
        if l==4:
            p,m,ok=hit(s,(24,-60,200),(0,0,-1));cc=p[0];n=unit(np.array((.25,0,1.)));kill=[x for x in s.names if x not in ('steel807','phosphate','nickel','epdm')]+['steel807']
            tear(s,cc,n,32,54,kill,(0,1,0),26,bare,.40,14,6,28,petals=6,fine=30,inner=False,wall=1.4,reach=34)
            lighten(s,fins,.2)
            for i,u in enumerate((((4,54),(-6,78),(8,104)),((-32,10),(-50,22),(-62,14)),((8,-54),(16,-76),(6,-100)))):crack(s,u,cc+[0,0,6],(0,0,1),4,'512_dark',bare,(0,1,0),i,4,.9)
        s.was['trim']=skinm
        if l>2:wear(s,'score2',b+fins,ball(c-[0,0,6 if l==3 else 16],(46,72,30) if l==3 else (62,92,44)),.35,20)
        wear(s,'grime1' if l<4 else 'oil1',b+['trim']);wear(s,'grime1' if l<4 else 'grime2',fins);wear(s,'rust1' if l<4 else 'rust2',['steel807','nickel'])
    make([f'cover{t}P{c}' for t in ('','S1','S4') for c in range(1,7)]+['coverChrome','clubCover5','clubCover6'],valve,None,note='2 chipped paint, oil film at the lip. 3 dented top and side, scraped to metal, one crack. 4 caved in and torn open, oil down the side')
@group
def filters():
    def can(s,l,key):
        lighten(s,['ivory'],.5,30);lighten(s,['dark','phosphate','steel807','epdm'],.5);pick(s,['ivory'],lambda z,m,n:z[2]>90,'can');pick(s,['blue'],lambda z,m,n:True,'band');b=['can','band'];low=lambda p:.2+sm(-p[...,2],30,100);r=random.Random(2)
        if l>2:
            c=np.array((34.,-22.,-58.));e=np.array((-30.,16.,-88.));refine(s,10 if l==3 else 12,b,lambda p:(ball_(p,c,(42,42,44))<1)|(ball_(p,e,(34,34,32))<1));f=moved_by(*([dent(c,(-10,7,2),(32,32,34),.2,.1,4,12),dent(e,(5,-3,3),(24,24,24),.2,.1,5,10)] if l==3 else [dent(c,(-20,13,3),(38,38,42),.2,.16,4,13),dent(e,(9,-5,6),(30,30,28),.2,.16,5,11)]));warp(s,lambda p:p+(f(p)-p)*sm(-p[...,2],12,24)[...,None],b+['ivory','dark'])
        if l==4:
            d=unit(np.array((34.,-22,0)));p,m,ok=hit(s,np.array((0,0,-60))+d*90,-d);tear(s,p[0],d,14,19,b+['ivory','grime160','patina','rust160','steel807'],(0,0,1),20,'steel807',.4,7,4,24,petals=5,fine=8,inner=False,wall=1,reach=22)
            for i in range(3):drop((22-8*i,-14+4*i,-109.4),1.7)
        s.was['band']='blue'
        if l>2:wear(s,'score2',b,ball(c,(26,26,24)),.35,9)
        if l==3:wear(s,'rust2',b,lambda p:p[...,2]+34,6,10)
        wear(s,'rust1' if l<4 else 'oil2',b);wear(s,'rust1' if l<4 else 'rust2',['dark','phosphate','steel807'])
    make(['oilFilter'],can,None,note='2 grime, light rust. 3 dented can, rust, seeping. 4 crushed and punctured, oil running')
@group
def gaskets():
    def flat(s,l,key):
        ax=1 if key=='timingSeal' else 2;up=np.eye(3)[ax]*1.;mats=[m for m in s.names if m not in ('chrome','alloy','brass')];strip_={'seal':['phosphate','agedIron','blue'],'cool550CoverSeal':['walnut','grain'],'sumpSeal':['rubber'],'timingSeal':['paper','dark']}[key];r=random.Random(3)
        if key=='timingSeal':lighten(s,['paper'],.5);lighten(s,['alloy','rubber','chrome'],.5)
        if key=='seal':lighten(s,['phosphate','agedIron','blue'],.8)
        Q=s.P[s.has(strip_)].mean(1);span=np.ptp(Q,axis=0);W={'seal':7,'cool550CoverSeal':7,'sumpSeal':10,'timingSeal':8}[key]
        side=np.eye(3)[0];pts={'seal':((-24,-76,0),(24,130,0)),'cool550CoverSeal':((60,64,2),(-60,-190,2)),'sumpSeal':((181,150,2),(-181,-120,2)),'timingSeal':((112,1,-4),(-90,1,-120))}[key]
        ex=[Q[np.linalg.norm(Q-np.array(p),axis=1).argmin()] for p in pts]
        W*=1.35 if key=='sumpSeal' else 1
        if l>2:
            for j,c in enumerate(ex):
                c=np.asarray(c,float);G=(5 if l==3 else 12 if j==0 else 5)+W*.25
                refine(s,max(9,W),strip_,lambda p:np.linalg.norm(p-c,axis=-1)<(34 if l==3 else 64))
                z=zig(j+3,2.6,2.6);t=along(s,strip_,c,16);o=np.cross(up,t)
                if l==3 or j:  # one cut only at level 4, so the gasket stays in one piece
                    # bitten edge, not through
                    if key!='seal':e=c+o*W*.95;snap(s,lambda p:np.where(np.linalg.norm(p-c,axis=-1)<44,W*.95-np.hypot((p-e)@t*.7,(p-e)@o)+z((p-e)@t)*.4,-1.),strip_,'grime160')
                    if key=='timingSeal':m=s.P.mean(1);s.take(~(~s.has(strip_)&(np.linalg.norm(m-c,axis=1)<30)))
                    warp(s,lambda p:p+up*(8*np.exp(-(np.linalg.norm(p-c,axis=-1)/18)**2))[...,None],strip_,.4)
                else:
                    snap(s,lambda p:np.where(np.linalg.norm(p-c,axis=-1)<60,G-np.abs((p-c)@t)+z((p-c)@o),-1.),strip_,'grime160');m=s.P.mean(1);s.take(~(~s.has(strip_)&(np.linalg.norm(m-c,axis=1)<60)&(np.abs((m-c)@t)<G+7)))
                    def lift(p):
                        u=(p-c)@t;w=np.exp(-np.abs(u)/20)*(np.linalg.norm(p-c,axis=-1)<90);g=np.where(u>0,1,-.35)*w;return p+up*(13*np.maximum(g,0)+1.5*w)[...,None]+o*(15*g)[...,None]*(1 if j==0 else -1)+t*(np.sign(u)*w*2)[...,None]
                    warp(s,lift,strip_,.4)
            lighten(s,strip_,.5 if l==3 else .4) if key!='seal' else lighten(s,strip_,.55) if l==4 else None
        if l>2:
            for i,(p,n) in enumerate(spots(s,(0,10,8)[l-2],strip_,None,9) if l>2 else []):crack(s,((-W*.8,-1),(0,1),(W*.8,-1)),p*[1,1,1],up,(.9,1.5,1.7)[l-2],'512_dark' if key!='sumpSeal' else 'slate','ivory' if key=='cool550CoverSeal' else None,tuple(np.eye(3)[1 if ax==2 else 0]) if i%2 else tuple(np.eye(3)[0 if ax==2 else 2]),i,1.6,.4)
        wear(s,'oil2',strip_,None if l>2 else (lambda p:noise(p,70,5,1)+.05));wear(s,'oil1',strip_)
    make(['seal','cool550CoverSeal','sumpSeal','timingSeal'],flat,None,note='2 oil stained, hairline cracks. 3 squashed and bitten at the edge, lifting. 4 torn through, a piece gone, loose ends curled up')
if __name__=='__main__':
    if SLIM:slim();sys.exit()
    for g in GROUPS:
        if not WANT or g.__name__ in WANT:g()
    if LIST:
        out={}
        for k,note in NOTE.items():
            have=[l for l in (2,3,4) if (SHOP/f'stg_{k}_c{l}.dae').exists()]
            if have:out[k]=dict(levels=have,alias={},note=note+('. In-car copies: sg4_%s_c2 to _c4'%k if (ROAD/f'sg4_{k}_c4.dae').exists() else ''))
        p=Path('tests/cond180/front.json');p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(out,indent=1)+'\n',encoding='utf8',newline='\n');print(len(out),'bases')
