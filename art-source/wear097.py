"""Damage that shows its cause. Run python wear097.py from the project root after wear510/bottomWear513.
Original geometry throughout, dimensions in mm. Observed features:
* Melted crown edge. The top land softens and washes away on one side, the hollow runs down
  behind the rings and the rings still span it. Bright metal is dragged down the skirt.
  https://www.ms-motorservice.com/int/en/technipedia/damage-due-to-abnormal-combustion-2-3-1028
* Oil starved shell. Streaked and smeared, worst at the centre, through the lining to the copper.
  https://issuu.com/tmeyerinc/docs/bearing_failure (text), https://www.knowyourparts.com/technical-resources/engine/types-of-engine-bearing-damage/
"""
from pathlib import Path
exec(Path('wear510.py').read_text(encoding='utf8').split('def valve(')[0])
path=out/'main.materials.json'
if True:
    m=json.loads(json.dumps(materials['stg_brass']).replace('stg_brass','stg_copper097'))
    if 'persistentId' in m:
        import uuid;m['persistentId']=str(uuid.uuid5(uuid.NAMESPACE_URL,'stg_copper097'))
    m['Stages'][0].update(baseColorFactor=[.42,.135,.055,1],metallicFactor=.62,roughnessFactor=.42)
    materials['stg_copper097']=m
    path.write_text(json.dumps(materials,indent=2)+'\n',encoding='utf8')


def split(tris,norms,limit):
    """Midpoint split of every edge over the limit. The choice depends on the edge alone, so neighbours agree."""
    for _ in range(12):
        nt,nn,again=[],[],False
        for t,n in zip(tris,norms):
            long=[np.linalg.norm(t[(i+1)%3]-t[i])>limit for i in range(3)]
            if not any(long):
                nt.append(t);nn.append(n);continue
            again=True
            i=max(range(3),key=lambda k:round(np.linalg.norm(t[(k+1)%3]-t[k]),4))
            a,b,c=t[i],t[(i+1)%3],t[(i+2)%3]
            x,y,z=n[i],n[(i+1)%3],n[(i+2)%3]
            m=(a+b)/2;w=x+y;w=w/max(np.linalg.norm(w),1e-9)
            nt+=[np.array([a,m,c]),np.array([m,b,c])];nn+=[np.array([x,w,z]),np.array([w,y,z])]
        tris,norms=nt,nn
        if not again:break
    return np.array(tris),np.array(norms)


def contour(P,D,level):
    """Cut every face along a line of equal depth. Shared edges are cut at the same point."""
    A,B=[],[]
    for t,d in zip(P,D):
        s=d>=level
        if s.all() or not s.any():A.append(t);B.append(d);continue
        i=next(k for k in range(3) if s[k]!=s[k-1] and s[k]!=s[(k+1)%3])
        a,b,c=t[i],t[(i+1)%3],t[(i+2)%3];x,y,z=d[i],d[(i+1)%3],d[(i+2)%3]
        u=(level-x)/(y-x);v=(level-x)/(z-x)
        if min(u,v)<.02 or max(u,v)>.98:A.append(t);B.append(d);continue
        m,n=a+(b-a)*u,a+(c-a)*v
        for q,e in (((a,m,n),(x,level,level)),((m,b,c),(level,y,z)),((m,c,n),(level,z,level))):
            A.append(np.array(q));B.append(np.array(e))
    return np.array(A),np.array(B)


def hollow(a,z,much):
    foot=-17 if much>.5 else 15
    """Radius left at an angle and height. Wide at the crown, narrow by the oil ring."""
    t=np.clip((z+17)/56.4,0,1)
    wide=.17+.60*t**1.7
    wander=.07*np.sin(z*.31)+.05*np.sin(z*.83+1)
    k=np.exp(-((a-wander)/wide)**4)
    k=k*(1+.10*np.sin(9*a+z*.4)+.06*np.sin(23*a))
    return 50.0-much*(2.4+9.4*t**1.2)*k*np.clip((z-foot)/6,0,1)


def piston(name,much,side):
    doc=ET.parse(out/'stg_piston.dae')
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    v=v*1000
    turn=np.array([side,side,1.])
    soup={}
    for group in doc.findall('.//{*}triangles'):
        mat=group.attrib['material'][4:]
        t=np.fromstring(group.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2)
        P,N=v[t[:,:,0]],n[t[:,:,1]]
        r=np.hypot(P[:,:,0],P[:,:,1])
        ring=mat=='steel807' and True
        # Only faces the melt reaches are cut finer. Sample inside the big ones too.
        w=np.array([(i,j,6-i-j) for i in range(7) for j in range(7-i)])/6
        X=np.einsum('sk,nkc->nsc',w,P);R=np.hypot(X[...,0],X[...,1]);A=np.arctan2(X[...,1],X[...,0])
        near=((R>37)&(R>hollow(A,X[...,2],much)+.05)|(X[...,2]>34)&(R>33.5)&(abs(A)<1.05)).any(1)
        # The rings are hard steel. They stay and bridge the hollow.
        if ring: near&=r.max(1)<49.99
        soup.setdefault(mat,[]).append((P[~near],N[~near],None))
        if near.any():
            p,q=split(P[near],N[near],2.7)
            soup[mat].append((p,q,True))
    changed=[]
    for mat,parts in soup.items():
        for P,N,edit in parts:
            if edit is None:
                emit(mat,P,N,turn);continue
            x,y,z=P[...,0],P[...,1],P[...,2]
            r=np.hypot(x,y);a=np.arctan2(y,x)
            R=hollow(a,z,much)
            # The inside of the skirt stays behind the outside.
            R=R-1.1*((N[...,0]*x+N[...,1]*y)<-.3*r)
            # Crown edge slumps as well as shrinking.
            k=np.exp(-(a/.80)**4)
            slump=much*8.0*k*np.clip((r-33)/16,0,1)**1.8*(z>30)*(1+.12*np.sin(11*a))
            new=np.where(r>37,np.minimum(r,R),r)
            s=np.where(r>1e-6,new/np.maximum(r,1e-6),1)
            Q=np.stack([x*s,y*s,z-slump],-1)
            d=np.linalg.norm(Q-P,axis=-1)
            moved=d.max(1)>.02
            emit(mat,P[~moved],N[~moved],turn)
            changed.append((mat,Q[moved],d[moved]))
    # Smooth the melt across materials, keep real corners.
    Q=np.concatenate([c[1] for c in changed]);D=np.concatenate([c[2] for c in changed])
    mats=np.concatenate([[c[0]]*len(c[1]) for c in changed])
    parts,own=[],[]
    levels=(.45,2.3*much,6.6*much)
    for m in np.unique(mats):
        q,d=Q[mats==m],D[mats==m]
        for level in levels:q,d=contour(q,d,level)
        parts.append((q,d));own+=[m]*len(q)
    Q=np.concatenate([p[0] for p in parts]);D=np.concatenate([p[1] for p in parts]);mats=np.array(own)
    F=np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]);L=np.linalg.norm(F,axis=1)
    span=np.linalg.norm(Q-np.roll(Q,1,axis=1),axis=2).max(1);ok=L>.004*span;Q,D,mats,F,L=Q[ok],D[ok],mats[ok],F[ok],L[ok]
    U=F/L[:,None]
    key={}
    for i,t in enumerate(np.round(Q,2)):
        for p in t:key.setdefault(tuple(p),[]).append(i)
    N=np.empty_like(Q)
    for i,t in enumerate(np.round(Q,2)):
        for j,p in enumerate(t):
            near=[k for k in key[tuple(p)] if U[k]@U[i]>.55]
            w=F[near].sum(0);w=w/np.linalg.norm(w);N[i,j]=w if w@U[i]>.1 else U[i]
    deep=D.mean(1)
    tone=np.select([deep>levels[2],deep>levels[1],deep>levels[0]],['oil','scuff',mats],mats)
    for m in np.unique(tone):emit(m,Q[tone==m],N[tone==m],turn)
    # Metal dragged down the skirt and spatter thrown on the crown.
    for i in range(26 if much>.5 else 0):
        a=rng.normal(0,.30);r=50.09+rng.uniform(0,.1)
        lo=-rng.uniform(8,29);hi=rng.uniform(-14,-6)
        if hi-lo<4:continue
        ribbon(rng.choice(['nickel','nickel','aluminium111','scuff']),
               lambda z,w:(side*r*cos(a+w),side*r*sin(a+w),z),(lo,hi),rng.uniform(.004,.014),5)
    for i in range(int(46*much)):
        a=rng.normal(0,.9);r=rng.uniform(6,33);s=rng.uniform(.25,.9)
        x,y=side*r*cos(a),side*r*sin(a);w=rng.uniform(0,pi)
        ribbon('nickel',lambda u,q:(x+u*cos(w)-q*sin(w),y+u*sin(w)+q*cos(w),40.13),(-s,s),s*.6,4)
    pack(name)


def emit(mat,xyz,norm,turn=np.ones(3)):
    if not len(xyz):return
    faces.setdefault('stg_'+mat,[]).extend(range(len(verts),len(verts)+3*len(xyz)))
    verts.extend((xyz*turn).reshape(-1,3)*.001)
    normals.extend((norm*turn).reshape(-1,3))


def pack(label):
    # Shared position and normal pairs are written once.
    packed,indices=np.unique(np.round(np.hstack((verts,normals)),7),axis=0,return_inverse=True)
    for k,v in faces.items():faces[k]=indices.ravel()[v].tolist()
    verts[:]=packed[:,:3].tolist();normals[:]=packed[:,3:].tolist()
    save(label)


def starved(sign,z0,ri,ro,w,y0=0,phase=0.,na=40,ny=26):
    """Loaded half of a shell run dry. Smeared around the bore, copper at the centre."""
    def xyz(a,r,y):return (r*cos(a),y0+y,z0+sign*r*sin(a))
    def face(m,*q):quad(m,*(q if sign==1 else q[::-1]))
    # Dragged metal. Each band ends in a torn feather that follows the rotation.
    bands=('nickel','chrome','ash','oil','copper097','oil','ash','chrome','nickel')
    steps=(3,3,2,1,na//4,1,2,3,3)
    seed=np.random.default_rng(int(97+phase*10))
    rows=[]
    for j in range(ny+1):
        v=abs(2*j/ny-1)
        body=max(0,1-v**2.6)**.5
        tear=[seed.uniform(-.13,.13) for _ in range(8)]
        half=[1.40*(.35+.65*body)+.04,1.12*body,.84*body,.70*body]
        cut=[1.53-h-t*body for h,t in zip(half,tear)]+[1.53+h+t*body for h,t in zip(half[::-1],tear[4:])]
        cut=np.maximum.accumulate(np.clip(cut,.06,pi-.06)+np.arange(8)*.004)
        edge=[0,*cut,pi]
        rows.append(np.concatenate([np.linspace(edge[i],edge[i+1],steps[i]+1)[:-1] for i in range(9)]+[[pi]]))
    names_=[m for m,n in zip(bands,steps) for _ in range(n)]
    for j in range(ny):
        y,Y=-w+2*w*j/ny,-w+2*w*(j+1)/ny
        for i,m in enumerate(names_):
            q=[(rows[j][i],y),(rows[j][i+1],y),(rows[j+1][i+1],Y),(rows[j+1][i],Y)]
            if sign!=1:q=q[::-1]
            # The running face is round, so it is lit as round.
            for t in ((0,1,2),(0,2,3)):
                T=np.array([xyz(q[k][0],ri,q[k][1]) for k in t]);R=np.array([(-cos(q[k][0]),0,-sign*sin(q[k][0])) for k in t])
                if np.linalg.norm(np.cross(T[1]-T[0],T[2]-T[0]))>2e-3:
                    emit('patina' if m=='copper097' and j%6==2 else m,T[None],R[None])
    for i in range(na):
        a,b=i*pi/na,(i+1)*pi/na
        ring=[(ri,w),(ro,w),(ro,-w),(ri,-w)]
        for (r,y),(R,Y) in zip(ring,ring[1:]):
            face('nickel',xyz(a,r,y),xyz(b,r,y),xyz(b,R,Y),xyz(a,R,Y))
    for a,flip in ((0,False),(pi,True)):
        q=(xyz(a,ri,-w),xyz(a,ri,w),xyz(a,ro,w),xyz(a,ro,-w))
        face('nickel',*(q[::-1] if flip else q))


def bearings():
    for s in (-1,1):starved(s,s*8,24.5,27.5,9.55,phase=s)
    pack('bearingPairStarved097')
    for m in ('rodCapLoose1100','rodCapWork1100'):
        stock(m,lambda k,p:k!='nickel');starved(-1,0,25,26.5,10.9);pack(m+'Starved097')
    for m in ('mainCapLoose','mainCapWork'):
        stock(m+'1100',lambda k,p:k!='nickel');starved(-1,0,30,32,10.9,phase=2);pack(m+'Starved097')
    starved(1,0,30,30.56,10.9,phase=1);pack('mainSaddleStarved097')
    for j in range(-2,3):
        for s in (-1,1):starved(s,s*10.8,30,32,10.9,j*27.28,j+s*.5,24,16)
    pack('mainsSetStarved097')


if __name__=='__main__':
    bearings()
    for tag,much in (('Lean',.34),('Melted',1.)):
        piston('piston'+tag+'097',much,1)
        piston('piston'+tag+'B097',much,-1)
