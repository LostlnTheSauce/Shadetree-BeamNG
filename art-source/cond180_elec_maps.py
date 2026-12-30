"""Coordinates and materials for the 1.8.0 electrical, fuel and boost variants (normal python).

  python cond180_elec_maps.py materials   crust map and the few weathered names weather180.py has not written
  python cond180_elec_maps.py wrap        texture coordinates into the finished meshes, last step

The look comes from weather180: <base>_<look><strength>, second layer over the part's own metal or paint.
Box coordinates change direction half way round a round part, and soft dirt then shows a straight edge
there. wrap() finds the shape of every smooth patch instead and lays the texture round it: a turned part
by its axis with a whole number of tiles, a dome from its pole, a bent tube along its centre line, a flat
face flat. Patches only meet where the metal itself has an edge."""
import json,re,sys
from pathlib import Path
import numpy as np
import surface160 as s
import weather180 as w
N=s.N;noise=s.noise;TAU=2*np.pi
# --- shape of a patch -------------------------------------------------------------
def weld(p,q=1e5):
    _,i=np.unique(np.round(p.reshape(-1,3)*q).astype(np.int64),axis=0,return_inverse=True);return i.reshape(-1,3)
def groups(n,a,b):
    """Label of every item 0..n-1 after joining the pairs a-b."""
    L=np.arange(n)
    while True:
        m=np.minimum(L[a],L[b]);K=L.copy();np.minimum.at(K,a,m);np.minimum.at(K,b,m);np.minimum.at(K,L[a],m);np.minimum.at(K,L[b],m);K=K[K]
        if (K==L).all():return L
        L=K
def turned(c,f,A):
    """Axis (point, direction) round which the surface could be turned."""
    o=np.average(c,axis=0,weights=A);k=max(1e-6,np.sqrt(np.average(((c-o)**2).sum(1),weights=A)));q=(c-o)/k;R=np.concatenate([np.cross(q,f),f],1);M=(R*A[:,None]).T@R/A.sum()
    X=np.linalg.pinv(M[3:,3:]+np.eye(3)*1e-5);S=M[:3,:3]-M[:3,3:]@X@M[3:,:3];e,v=np.linalg.eigh(S);out=[]
    for i in (0,1):
        a=v[:,i];m=-X@M[3:,:3]@a;m=m-a*(a@m);out.append((o+np.cross(a,m)*k,a))
    return out
def misfit(ax,c,f,A):
    v=np.cross(ax[1],c-ax[0]);return np.average(np.abs((v*f).sum(1))/np.maximum(1e-9,np.linalg.norm(v,axis=1)),weights=A)
def basis(a):
    x=np.cross(a,[0,0,1.] if abs(a[2])<.9 else [0,1.,0]);x/=np.linalg.norm(x);return x,np.cross(a,x)
def scale(girth,tile):
    """Whole tiles round the part, and tiles per metre along it."""
    n=max(1,round(girth/tile));return n,np.sqrt(n/girth/tile)
def ring(u,n):
    """Turns -> texture, every triangle on one side of the joint."""
    d=u-u[:,:1];d-=np.round(d);return (u[:,:1]+d)*n
def stretch(p,T,A):
    """Usual length to width of a texture grain on the surface."""
    e,f=p[:,1]-p[:,0],p[:,2]-p[:,0];x=e/np.maximum(1e-12,np.linalg.norm(e,axis=1))[:,None];n=np.cross(e,f);n/=np.maximum(1e-14,np.linalg.norm(n,axis=1))[:,None];y=np.cross(n,x)
    l=np.maximum(1e-12,(e*x).sum(1));a,b=(f*x).sum(1),np.maximum(1e-12,(f*y).sum(1));u=(T[:,1]-T[:,0])/l[:,None];v=(T[:,2]-T[:,0]-u*a[:,None])/b[:,None];s_=np.linalg.svd(np.stack([u,v],1),compute_uv=False)
    q=np.minimum(9,s_[:,0]/np.maximum(1e-9,s_[:,1]));return np.average(q,weights=A)
def round_uv(ax,p,c,f,A,tile):
    o,a=ax;x,y=basis(a);q=p-o;z=q@a;X,Y=q@x,q@y;r=np.hypot(X,Y);rc=np.average(r.mean(1),weights=A)
    if np.average(np.abs(f@a)>.8,weights=A)>.22 and np.ptp(z)<2.2*r.max():
        # a dome: rolled out flat from its pole
        z0=np.median(z[r<=np.quantile(r,.05)+1e-9]);h=r+np.abs(z-z0);k=h/np.maximum(r,1e-9);return np.stack([X*k,Y*k],2)/tile
    t=np.arctan2(Y,X)/TAU;thin=r<1e-3*rc
    if thin.any():
        m=~thin;g=np.arctan2((Y*m).sum(1),(X*m).sum(1))/TAU;t=np.where(thin,g[:,None],t)
    zc,rr=c@a,r.mean(1);s_=np.sign(((zc-np.average(zc,weights=A))*(rr-np.average(rr,weights=A))*A).sum()) or 1
    n,k=scale(TAU*rc,tile);U=ring(t,n);V=(z+s_*r)*k;T=np.stack([U,V],2)
    # a ring turns over, there the texture has to follow its section
    zo=np.average(zc,weights=A);g=np.average(np.hypot(rr-rc,zc-zo),weights=A)
    if stretch(p,T,A)>2.2 and g>1e-4:
        m,_=scale(TAU*g,tile);W=np.stack([U,ring(np.arctan2(z-zo,r-rc)/TAU,m)],2)
        if stretch(p,W,A)<stretch(p,T,A):T=W
    return T if abs(a[2])>.6 else T[:,:,::-1]
def walk(n,a,b,W,i):
    """Shortest way from triangle i to all others."""
    from heapq import heappush,heappop
    G=[[] for _ in range(n)]
    for x,y,l in zip(a.tolist(),b.tolist(),W.tolist()):G[x].append((y,l));G[y].append((x,l))
    D=np.full(n,np.inf);D[i]=0;h=[(0.,i)]
    while h:
        d,x=heappop(h)
        if d>D[x]:continue
        for y,l in G[x]:
            if d+l<D[y]:D[y]=d+l;heappush(h,(d+l,y))
    D[~np.isfinite(D)]=0;return D
def tube_uv(p,c,f,A,v,ea,eb,tile):
    """A bent tube: centre line from the surface, angle carried along it without twist."""
    d=f[ea]-f[eb];l=(d*d).sum(1);k=l>.02
    if k.sum()<12:return None
    R=((c[ea]-c[eb])*d).sum(1)[k]/l[k];r=np.median(R)
    if not 1e-4<r<.2 or np.subtract(*np.percentile(R,[80,20]))>.9*r:return None
    q=c-f*r;W=np.linalg.norm(q[ea]-q[eb],axis=1)+1e-6*r;n=len(p);a=walk(n,ea,eb,W,0);D=walk(n,ea,eb,W,int(a.argmax()));L=D.max()
    if L<2.5*r:return None
    m=max(3,int(L/(1.2*r)));b=np.minimum(m-1,(D/L*m).astype(int));w_=np.bincount(b,A,m);C=np.stack([np.bincount(b,A*q[:,i],m) for i in range(3)],1)/np.maximum(w_,1e-12)[:,None];ok=w_>0
    if ok.sum()<3:return None
    C=C[ok]
    for _ in range(2):C[1:-1]=C[1:-1]*.5+(C[:-2]+C[2:])*.25
    g=np.diff(C,axis=0);l=np.linalg.norm(g,axis=1);keep=np.r_[True,l>.05*r];C=C[keep]
    if len(C)<3:return None
    T=np.gradient(C,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True);S=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]
    x=basis(T[0])[0];Xs=[]
    for t in T:x=x-t*(x@t);x/=np.linalg.norm(x);Xs.append(x)
    Xs=np.array(Xs);Ys=np.cross(T,Xs)
    if np.median(np.linalg.norm(q[:,None]-C[None],axis=2).min(1)) >.9*r:return None
    # every corner takes one place on the line, so neighbours agree
    u,first,inv=np.unique(v.ravel(),return_index=True,return_inverse=True);P=p.reshape(-1,3)[first];near=np.bincount(inv.ravel(),np.repeat(D,3))/np.bincount(inv.ravel());f_=np.clip(near/L*(len(C)-1),0,len(C)-1)
    dist=np.linalg.norm(P[:,None]-C[None],axis=2)+np.abs(np.arange(len(C))[None]-f_[:,None])*r*.15;i=dist.argmin(1);e=((P-C[i])*T[i]).sum(1);j=np.clip(i+np.sign(e).astype(int),0,len(C)-1);gap=np.maximum(1e-9,np.linalg.norm(C[j]-C[i],axis=1));h=np.clip(np.abs(e)/gap,0,.5)[:,None]*(i!=j)[:,None]
    O=C[i]*(1-h)+C[j]*h;X=Xs[i]*(1-h)+Xs[j]*h;Y=Ys[i]*(1-h)+Ys[j]*h;z=P-O;t=np.arctan2((z*Y).sum(1),(z*X).sum(1))/TAU;along=S[i]+e
    n_,k=scale(TAU*r,tile);t=t[inv].reshape(-1,3);al=along[inv].reshape(-1,3);way=np.abs(np.average(T[:,2]));return np.stack([ring(t,n_),al*k],2) if way>.6 else np.stack([al*k,ring(t,n_)],2)
def flat_uv(p,m,tile):
    a=np.abs(m).argmax();return p[:,:,[(1,2),(0,2),(0,1)][a]]/tile
def shape_uv(p,tile):
    """Texture coordinates of a triangle list, continuous over every smooth patch."""
    X=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);A=np.linalg.norm(X,axis=1);f=X/np.maximum(A,1e-14)[:,None];c=p.mean(1);v=weld(p);n=len(p);A=A+1e-13
    a=v.ravel();b=v[:,[1,2,0]].ravel();own=np.repeat(np.arange(n),3);k=np.minimum(a,b)*(v.max()+1)+np.maximum(a,b);o=np.argsort(k,kind='stable');k,own=k[o],own[o];same=k[1:]==k[:-1];ea,eb=own[:-1][same],own[1:][same];g=ea!=eb;ea,eb=ea[g],eb[g]
    body=groups(n,ea,eb);sm=((f[ea]*f[eb]).sum(1)>.80)|(A[ea]<1e-10)|(A[eb]<1e-10);patch=groups(n,ea[sm],eb[sm]);uv=np.zeros((n,3,2));kind=np.zeros(n,np.int8);total=A.sum()
    axes=[]
    for lab in (body,patch):
        w_=np.bincount(lab,A,n)
        for i in np.argsort(-w_)[:40]:
            m=lab==i
            if w_[i]<.002*total or m.sum()<8:break
            for ax in turned(c[m],f[m],A[m]):
                if misfit(ax,c[m],f[m],A[m])<.25 and not any(abs(ax[1]@q[1])>.9998 and np.linalg.norm(np.cross(ax[0]-q[0],q[1]))<4e-4 for q in axes):axes.append(ax)
    order=np.argsort(patch,kind='stable');cut=np.flatnonzero(np.diff(patch[order]))+1;es=ea[sm],eb[sm]
    for i in np.split(order,cut):
        q=np.average(f[i],axis=0,weights=A[i]);l=np.linalg.norm(q)
        if l>.05 and (f[i][A[i]>1e-10]@(q/l)).min(initial=1)>.72:uv[i]=flat_uv(p[i],q,tile);kind[i]=1;continue
        fit=sorted((misfit(ax,c[i],f[i],A[i]),j) for j,ax in enumerate(axes))
        if fit and fit[0][0]<.16:uv[i]=round_uv(axes[fit[0][1]],p[i],c[i],f[i],A[i],tile);kind[i]=2;continue
        t=None
        if len(i)>40:
            back=np.full(n,-1);back[i]=np.arange(len(i));m=(back[es[0]]>=0)&(back[es[1]]>=0);t=tube_uv(p[i],c[i],f[i],A[i],v[i],back[es[0][m]],back[es[1][m]],tile)
        if t is not None:uv[i]=t;kind[i]=3;continue
        if fit and fit[0][0]<.3:uv[i]=round_uv(axes[fit[0][1]],p[i],c[i],f[i],A[i],tile);kind[i]=2;continue
        ax=np.abs(f[i]).argmax(1);r=np.arange(len(i))[:,None];h=np.arange(3)[None];uv[i]=np.stack((p[i][r,h,np.where(ax==0,1,0)[:,None]],p[i][r,h,np.where(ax==2,1,2)[:,None]]),2)/tile
    return uv,kind,A
def wrap(file,data):
    """Finished DAE bytes. Weathered groups get shape_uv, the rest keeps the coordinates of surface160."""
    data=s.finish(file,data);log=[]
    def mesh(m):
        t=m.group(0);T=[g for g in s.TRI.finditer(t)]
        if b'TEXCOORD' not in t or not any(NAME.match(w.MAT.match(g.group(1)).group(1).decode()) for g in T):return t
        arr={a:np.array(b.split(),float) for a,b in re.findall(rb'<float_array id="([^"]+)"[^>]*>([^<]*)<',t)};src=dict(re.findall(rb'<source id="([^"]+)">\s*<float_array id="([^"]+)"',t))
        v=arr[src[re.search(rb'<vertices[^>]*>\s*<input semantic="POSITION" source="#([^"]+)"',t).group(1)]].reshape(-1,3);tile=w.tile((v.max(0)-v.min(0)).max())
        ids=[np.array(g.group(3).split(),np.int64).reshape(-1,3,3) for g in T];allp=np.concatenate([v[q[:,:,0]] for q in ids]);UV,kind,A=shape_uv(allp,tile);log.append([round(float(A[kind==k].sum()/A.sum()),2) for k in range(4)])
        ts=re.search(rb'semantic="TEXCOORD" source="#([^"]+)"',t).group(1);old=arr[src[ts]].reshape(-1,2);new=[old];at=[len(old),0,0]
        def tri(g):
            q=ids[at[1]].copy();at[1]+=1;i0=at[2];at[2]+=len(q)
            if not len(q) or not NAME.match(w.MAT.match(g.group(1)).group(1).decode()):return g.group(0)
            u,i=np.unique(np.round(UV[i0:at[2]],4).reshape(-1,2),axis=0,return_inverse=True);q[:,:,2]=i.reshape(-1,3)+at[0];at[0]+=len(u);new.append(u)
            return g.group(1)+g.group(2)+b'<p>'+' '.join(map(str,q.ravel().tolist())).encode()+b'</p>'
        t=s.TRI.sub(tri,t);u=np.concatenate(new)
        return re.sub(rb'(<source id="'+re.escape(ts)+rb'">\s*<float_array id="[^"]+" count=)"\d+">[^<]*(</float_array>.*?<accessor[^>]*count=)"\d+"',lambda g:g.group(1)+b'"%d">'%u.size+' '.join('%g'%x for x in u.ravel().tolist()).encode()+g.group(2)+b'"%d"'%len(u),t,count=1,flags=re.S)
    return s.MESH.sub(mesh,data),log
def job(f):
    f=Path(f);d=f.read_bytes()
    if b'TEXCOORD' in d:return f.stem,None
    d,log=wrap(f.name,d);f.write_bytes(d);return f.stem,log
NAME=re.compile(r'^(.*)_('+'|'.join(w.LOOKS)+r'|haze)([12])$')   # haze: grime for black parts, ours
def mine(which='sc'):
    """Files of this group."""
    from fnmatch import fnmatch
    L=json.loads(Path('tests/cond180/elec.json').read_text(encoding='utf8'));o=[]
    if 's' in which:
        for b,v in L.items():o+=[s.ART/f'stg_{b}_c{l}.dae' for l in v['levels'] if str(l) not in (v.get('alias') or {})]
        o+=[s.ART/f'stg_mount{x}180.dae' for x in 'LR']
    if 'c' in which:o+=[f for f in s.CARS.glob('sg4_*_c?.dae') if any(fnmatch(f.name,f'sg4_{k}_c?.dae') for k in ('r6Belt??','m4battery?','alt','starter150','cap?','m4positive','m4ground'))]
    return [f for f in o if f.exists()]
RIDES=('r6Belt*','m4battery?','auxAlternator','auxStarter','cap','capP?','m4positive','m4ground')
# --- terminal corrosion, the one map of our own --------------------------------------
def step(x,a,b):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return a*(1-t[...,None])+np.ones((N,N,3))*b*t[...,None]
def crusty():
    """Powder white into blue green, grains and pits."""
    big,mid,fine,grit=noise(281,1.2,4),noise(282,4,15),noise(283,14,60),noise(284,50,170)
    g=step(big*.4+mid*.7+fine*.35,-.7,1.3);p=step(-fine*.7-mid*.4+.3*grit,.7,1.7);c=mix(np.ones((N,N,3))*(.74,.78,.74)*(1+.05*grit)[...,None],(.20,.50,.44),g*.85);c=mix(c,(.27,.24,.16),p*.7)
    return c,g*0+.95,1.2*grit+1.4*fine+.8*mid-p,.10
def materials():
    from fnmatch import fnmatch
    if not (s.ART/'srf160_e180crust.color.dds').exists():
        c,r,h,k=crusty();f=s.ART/'srf160_e180crust';s.dds(np.clip(w.SRGB(np.clip(c,0,1)),0,1),f.with_name(f.name+'.color.dds'));s.dds(np.clip(r,.04,1),f.with_name(f.name+'.data.dds'));s.dds(s.normal(h,k*2)*.5+.5,f.with_name(f.name+'.normal.dds'),True)
    lib={'stg':{},'sg4':{}};OWN=('cond180elec.main.materials.json','cond180elec.materials.json')
    for pre,d in (('stg',s.ART),('sg4',s.CARS)):
        for f in d.glob('*materials.json'):
            if f.name not in OWN:lib[pre].update(json.loads(f.read_text(encoding='utf-8-sig')))
    used={'stg':set(),'sg4':set()}
    for f in mine('s'):
        m={x.decode() for x in re.findall(rb'<triangles material="stg_([^"]+)"',f.read_bytes())};used['stg']|=m
        if any(fnmatch(f.name,f'stg_{k}_c?.dae') for k in RIDES):used['sg4']|=m
    layer={}
    for k,q in lib['stg'].items():
        m=NAME.match(k[4:])
        if m and len(q['Stages'])>1 and q['Stages'][1]:layer[m[2]]=q['Stages'][1]
    out={}
    for pre in used:
        out[pre]={}
        for n in sorted(used[pre]):
            key=f'{pre}_{n}'
            if key in lib[pre]:continue
            m=NAME.match(n)
            if n=='crustE180':
                p=s.WEB+'srf160_e180crust';q={'class':'Material','version':1.5,'Stages':[dict(baseColorFactor=[1,1,1,1],metallicFactor=0,roughnessFactor=1,baseColorMap=p+'.color.png',roughnessMap=p+'.data.png',normalMap=p+'.normal.png'),{},{},{}]}
            elif n=='brightE180':q=json.loads(json.dumps(lib['stg']['stg_aluminium111']));q['Stages'][0].update(baseColorFactor=[1,1,1,1],metallicFactor=.85)
            elif m:
                b=lib['stg'][f'stg_{m[1]}'];top=json.loads(json.dumps(layer['grime' if m[2]=='haze' else m[2]]));
                if m[2]=='haze':top.update(baseColorFactor=[.42,.47,.54,1] if m[1]=='phosphate' else [.2,.225,.26,1])
                top['opacityMap']=re.sub(r'mask\d','mask'+m[3],top['opacityMap']);q=json.loads(json.dumps({**b,'activeLayers':2,'Stages':[b['Stages'][0],top,{},{}]}))
            elif 'stg_'+n in lib['stg']:q=json.loads(json.dumps(lib['stg']['stg_'+n]))
            else:print('no material',pre,n);continue
            q.pop('persistentId',None);q.update(name=key,mapTo=key);out[pre][key]=q
    for pre,d,f in (('stg',s.ART,OWN[0]),('sg4',s.CARS,OWN[1])):(d/f).write_text(json.dumps(out[pre],indent=1),encoding='utf8',newline='\n')
    print('names used, shop',len(used['stg']),'car',len(used['sg4']),'; of our own, shop',len(out['stg']),'car',len(out['sg4']),sorted(k[4:] for k in out['stg']))
if __name__=='__main__':
    if 'materials' in sys.argv:materials()
    if 'wrap' in sys.argv:
        from concurrent.futures import ProcessPoolExecutor
        F=sys.argv[2:] or [str(f) for f in mine()]
        with ProcessPoolExecutor(5) as e:R=[r for r in e.map(job,F,chunksize=4) if r[1]]
        print(len(R),'wrapped; share laid by box only, worst:',sorted(((max(q[0] for q in l),n) for n,l in R if l),reverse=True)[:12])
