"""Shadetree 0.80 engine condition variants. Build in Blender's BMesh, then
export with the game's own Collada writer from models.py.
Run from Shadetree400 after wear510.py and bottomWear513.py:
    ../render143/runtime/python.exe condition080.py
See docs/Condition080.md. Source dimensions are millimetres, exported in metres.

Each <part>Used080 mesh keeps every production triangle of <part> with its split
normals, then adds service patina measured off that same mesh. stgCondition080
selects it between the loss knee (28) and the worn threshold (43, springs 40).
The cond080 deck meshes sit in the head gasket's frame, on its outboard seam.

Reference features, interpreted for readability rather than tolerance:
* MAHLE Engine Component Failure Guide: polished load zone, circumferential
  scoring through the overlay into copper, edge wipe, journal polishing.
  https://www.mbs.id.au/tuning/TechTalk/VACC/MAHLE%20Failure%20Manual.pdf
* Fel-Pro leak inspection checklist: crust at the gasket seam, oil film and
  drips below it, soot tracking where combustion escapes.
  https://www.felpro.com/technical/tecblogs/leak-inspection-checklist.html
"""
from pathlib import Path
import os,sys,json
sys.path.insert(0,os.path.abspath('../blender9'))
import bpy,bmesh
import numpy as np
from xml.etree import ElementTree as ET
from mathutils import Matrix,Vector
from math import sin,cos,pi,sqrt
out=Path(__file__).parent/'mod/art/shapes/shadetree_grant'
materials=json.loads((out/'main.materials.json').read_text())
source=Path(__file__).with_name("models.py").read_text()
exec(source[source.index("verts=[]"):source.index("def lathe(")])
exec(source[source.index("def save(label):"):source.index("def ring(")])
bpy.ops.wm.read_factory_settings(use_empty=True)
V=Vector
bm=bmesh.new()
mats=[]
built=[]

def lin(a,b,n):
    return [a+(b-a)*i/(n-1) for i in range(n)]

def mi(k):
    assert 'stg_'+k in materials,k
    if k not in mats:mats.append(k)
    return mats.index(k)

def radial_xy(c):return V((c.x,c.y,0))
def radial_xz(c):return V((c.x,0,c.z))

def grid(k,point,us,vs,want,smooth=True):
    """Quad sheet through point(u,v). Each face is wound to agree with want(centre)."""
    rows=[[bm.verts.new(point(u,v)) for v in vs] for u in us]
    m=mi(k)
    for i in range(len(us)-1):
        for j in range(len(vs)-1):
            f=bm.faces.new((rows[i][j],rows[i+1][j],rows[i+1][j+1],rows[i][j+1]))
            f.material_index=m
            f.smooth=smooth
            f.normal_update()
            if f.normal.dot(want(f.calc_center_median()))<0:f.normal_flip()

def blob(k,centre,radius,phase,normal,side,up):
    """Flat, irregular fan lying in the plane through centre."""
    ring=[]
    for i in range(14):
        t=2*pi*i/14
        r=radius*(1+.27*sin(3*t+phase)+.12*sin(7*t+2.3*phase))
        ring.append(bm.verts.new(centre+side*(r*cos(t))+up*(r*.72*sin(t))))
    hub=bm.verts.new(centre)
    m=mi(k)
    for i in range(14):
        f=bm.faces.new((hub,ring[i],ring[(i+1)%14]))
        f.material_index=m
        f.smooth=False
        f.normal_update()
        if f.normal.dot(normal)<0:f.normal_flip()

def nodule(k,centre,size):
    """Low dome of dried deposit, half buried in the seam."""
    vs=bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1,
        matrix=Matrix.Translation(centre)@Matrix.Diagonal((*size,1)))['verts']
    m=mi(k)
    for v in vs:
        for f in v.link_faces:
            f.material_index=m
            f.smooth=True

def stock(name):
    """Production triangle soup: [material, xyz mm (n,3,3), normals (n,3,3)]."""
    doc=ET.parse(out/f'stg_{name}.dae')
    v,n=[np.array(a.text.split(),float).reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    soup=[]
    for g in doc.findall('.//{*}triangles'):
        t=np.array(g.find('{*}p').text.split(),int).reshape(-1,3,2)
        soup.append([g.attrib['material'][4:],v[t[:,:,0]]*1000,n[t[:,:,1]]])
    return soup

def points(soup):
    return np.concatenate([xyz.reshape(-1,3) for _,xyz,_ in soup])

def recolor(soup,old,new,pick):
    """Move the picked triangles of one material to another existing material."""
    moved=0
    for g in list(soup):
        if g[0]!=old:continue
        mask=pick(g[1].mean(axis=1))
        if mask.any():
            soup.append([new,g[1][mask],g[2][mask]])
            g[1],g[2]=g[1][~mask],g[2][~mask]
            moved+=int(mask.sum())
    assert moved,(old,new)
    return moved

def emit(label,soup=()):
    global bm
    for k,xyz,nrm in soup:
        if not len(xyz):continue
        faces.setdefault('stg_'+k,[]).extend(range(len(verts),len(verts)+3*len(xyz)))
        verts.extend((xyz.reshape(-1,3)*.001).tolist())
        normals.extend(nrm.reshape(-1,3).tolist())
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    added=0
    for f in bm.faces:
        if f.calc_area()<1e-6:continue
        key='stg_'+mats[f.material_index]
        for l in f.loops:
            n=l.vert.normal if f.smooth and l.vert.normal.dot(f.normal)>.2 else f.normal
            faces.setdefault(key,[]).append(len(verts))
            verts.append(tuple(l.vert.co*.001))
            normals.append(tuple(n.normalized()))
        added+=1
    assert added,label
    bm.free();bm=bmesh.new();mats.clear()
    built.append(label)
    save(label)

def near(p,dist,target,label,tol=.06):
    """Fail loudly if an overlay would not sit on the measured production surface."""
    assert np.abs(dist(p)-target).min()<tol,(label,target,np.abs(dist(p)-target).min())

# Piston: polished thrust faces and light varnish on the top land. The crown
# carbon is already drawn by shortblock.lua from the same 28 threshold.
def piston():
    soup=stock('piston')
    p=points(soup)
    r=np.hypot(p[:,0],p[:,1])
    skirt=r[(p[:,2]>-22)&(p[:,2]<12)].max()
    land=r[(p[:,2]>34.4)&(p[:,2]<38.9)].max()
    assert 48<skirt<50.8 and 48<land<50.8,(skirt,land)
    R=skirt+.07
    for a0,half,t0,t1 in [(0,.34,-21,11),(pi,.22,-15,7)]:
        def pt(u,v,a0=a0,half=half,t0=t0,t1=t1):
            a=a0+half*(.55+.45*sin(pi*u)**.5)*(2*v-1)
            return V((R*cos(a),R*sin(a),t0+(t1-t0)*u))
        grid('nickel',pt,lin(0,1,11),lin(0,1,9),radial_xy)
    for a0 in (-.12,.05,.19):
        def line(u,v,a0=a0):
            a=a0+.0045*(2*v-1)*(.4+.6*sin(pi*u))
            return V(((R+.05)*cos(a),(R+.05)*sin(a),-17+24*u))
        grid('scuff',line,lin(0,1,7),lin(0,1,2),radial_xy)
    RL=land+.07
    def varnish(u,v):
        a=2*pi*u
        top=38.1+.45*sin(3*a+.4)+.2*sin(7*a)
        return V((RL*cos(a),RL*sin(a),34.7+(top-34.7)*v))
    grid('512_varnish',varnish,lin(0,1,97),lin(0,1,3),radial_xy)
    emit('pistonUsed080',soup)

# Shell bores face their journal. Polished load zone, three fine scores into
# the copper underlay and a short wipe along one edge. Upper main shells keep
# their oil groove clear.
def shell(sign,z0,ri,w,y0=0,groove=False):
    rs=ri-.06
    def P(a,t,r=rs):return V((r*cos(a),y0+t,z0+sign*r*sin(a)))
    inward=lambda c:V((-c.x,0,-(c.z-z0)))
    def ang(u,span):return 1.4+span*(2*u-1)
    def reach(u):return .66*w*max(.08,1-abs(2*u-1))**.5+.3
    for s in ((1,-1) if groove else (0,)):
        def band(u,v,s=s):
            e=reach(u)
            lo,hi=(-e,e) if s==0 else (1.5,e) if s>0 else (-e,-1.5)
            return P(ang(u,.95),lo+(hi-lo)*v)
        grid('chrome',band,lin(0,1,25),lin(0,1,5),inward)
    for i,(t,width) in enumerate([(-.38*w,.30),(.12*w,.36),(.47*w,.24)]):
        if groove and abs(t)<2:continue
        def score(u,v,t=t,width=width,i=i):
            return P(ang(u,.62-.12*i),t+width*(2*v-1)*(.35+.65*sin(pi*u)),rs-.04)
        grid('plated',score,lin(0,1,17),lin(0,1,2),inward)
    def wipe(u,v):
        a=ang(u,.42)
        lo=.80*w+.25*sin(9*a)
        return P(a,lo+(.94*w-lo)*v,rs-.03)
    grid('patina',wipe,lin(0,1,15),lin(0,1,3),inward)

def bearings():
    for name,shells in [('bearingPair',[(s,s*8,24.568,9.55,0,False) for s in (-1,1)]),
                        ('rodCapWork1100',[(-1,0,25,10.9,0,False)]),
                        ('rodCapLoose1100',[(-1,0,25,10.9,0,False)]),
                        ('mainCapWork1100',[(-1,0,30,10.9,0,False)]),
                        ('mainCapLoose1100',[(-1,0,30,10.9,0,False)]),
                        ('mainSaddle513',[(1,0,30,10.9,0,True)]),
                        ('mainsSet513',[(s,s*10.8,30,10.9,j*27.28,s==1) for j in range(-2,3) for s in (-1,1)])]:
        soup=stock(name)
        p=points(soup)
        for sign,z0,ri,w,y0,groove in shells:
            band=p[np.abs(p[:,1]-y0)<=w+.02]
            near(band,lambda q:np.hypot(q[:,0],q[:,2]-z0),ri,name)
            shell(sign,z0,ri,w,y0,groove)
        emit(name+'Used080',soup)

# Valves: even grey contact band on the seat face, a heat tint on the margin
# and a light carbon film on the combustion face. No channel, no recession.
def valve(j=None):
    if j is None:
        model,x,y,r,z='valve',0,0,21.5,-90
    else:
        model=f'valveInstalled250_{j+1}'
        x=-26
        y=(j//2-1.5)*137+13+(-21.5 if j%2==0 else 21.5)-(j-3.5)*68
        r=20.3 if j%2==0 else 17.7
        z=-88
    soup=stock(model)
    p=points(soup)
    low=p[p[:,2]<z+4]
    near(low,lambda q:np.hypot(q[:,0]-x,q[:,1]-y),r,model)
    s2=sqrt(.5)
    def seat(u,v):
        a=2*pi*u
        lo=.30+.04*sin(5*a)
        k=lo+(.62+.03*sin(3*a+1)-lo)*v
        R=r-2.85*k+.06*s2
        return V((x+R*cos(a),y+R*sin(a),z+3.3+2.85*k+.06*s2))
    grid('scuff',seat,lin(0,1,81),lin(0,1,3),lambda c:V((c.x-x,c.y-y,0)).normalized()+V((0,0,1)))
    def margin(u,v):
        a=2*pi*u
        top=1.6+.5+.5*sin(2*a+.7)
        return V((x+(r+.05)*cos(a),y+(r+.05)*sin(a),z+.9+(top-.9)*v))
    grid('patina',margin,lin(0,1,81),lin(0,1,2),lambda c:V((c.x-x,c.y-y,0)))
    knots=[0,r-9.5,r-7,r-4.5,r-2]
    def face(u,v):
        a=2*pi*u
        rho=.3+(r-2.6-.7*(.5+.5*sin(4*a+1.3))-.3)*v
        return V((x+rho*cos(a),y+rho*sin(a),z+float(np.interp(rho,knots,[1,1,.72,.21,0]))-.06))
    grid('512_soot',face,lin(0,1,65),lin(0,1,8),lambda c:V((0,0,-1)))
    emit(model+'Used080',soup)

# Gasket: carbon at each combustion edge and a heat-tinted fire ring on both faces.
def gasket():
    soup=stock('headSeal')
    p=points(soup)
    z0,z1=p[:,2].min(),p[:,2].max()
    for yc in (-192.5,-55.5,81.5,218.5):
        hole=np.hypot(p[:,0],p[:,1]-yc).min()+.15
        assert 45<hole<58,(yc,hole)
        for zf,dz in [(z1,.05),(z0,-.05)]:
            def soot(u,v,yc=yc,zf=zf,dz=dz):
                a=2*pi*u
                rho=hole+.9*v
                return V((rho*cos(a),yc+rho*sin(a),zf+dz))
            def tint(u,v,yc=yc,zf=zf,dz=dz):
                a=2*pi*u
                rho=hole+.9+(1.5+.5*(.5+.5*sin(5*a+yc)))*v
                return V((rho*cos(a),yc+rho*sin(a),zf+dz))
            want=lambda c,dz=dz:V((0,0,dz))
            grid('512_soot',soot,lin(0,1,73),lin(0,1,2),want)
            grid('patina',tint,lin(0,1,73),lin(0,1,2),want)
    emit('headSealUsed080',soup)

# Flat tappet: a concentric polished foot and varnish above the oil band.
def lifter():
    soup=stock('lifter')
    p=points(soup)
    assert abs(p[:,2].min())<.01 and abs(np.hypot(p[:,0],p[:,1]).max()-11)<.01
    def foot(u,v):
        a=2*pi*u
        rho=3+(9.1+.3*sin(5*a)-3)*v
        return V((rho*cos(a),rho*sin(a),-.05))
    grid('nickel',foot,lin(0,1,49),lin(0,1,4),lambda c:V((0,0,-1)))
    def body(u,v):
        a=2*pi*u
        return V((11.06*cos(a),11.06*sin(a),34+(15.8+.6*sin(3*a))*v))
    grid('512_varnish',body,lin(0,1,49),lin(0,1,2),radial_xy)
    emit('lifterUsed080',soup)

# Varnish on the turns that sit in the oil, browned outer chain plates.
def spring():
    soup=stock('spring')
    recolor(soup,'chrome','512_varnish',lambda c:c[:,2]<15)
    grid_free_emit('springUsed080',soup)

def chain():
    soup=stock('chain')
    recolor(soup,'alloy','512_varnish',lambda c:np.ones(len(c),bool))
    grid_free_emit('chainUsed080',soup)

def grid_free_emit(label,soup):
    # Recolor-only variants add no BMesh faces.
    for k,xyz,nrm in soup:
        if not len(xyz):continue
        faces.setdefault('stg_'+k,[]).extend(range(len(verts),len(verts)+3*len(xyz)))
        verts.extend((xyz.reshape(-1,3)*.001).tolist())
        normals.extend(nrm.reshape(-1,3).tolist())
    built.append(label)
    save(label)

# Cam: a polished contact track centred on every lobe across the ramps and
# nose. Lobes are found by their out-of-round section, not by catalogue.
def cam(sku):
    model='camshaft'+(str(sku) if sku>1 else '')
    soup=stock(model)
    p=points(soup)
    r=np.hypot(p[:,0],p[:,2])
    a=np.arctan2(p[:,2],p[:,0])
    sector=((a+pi)/(2*pi)*12).astype(int)%12
    keep=r>16  # Ignore the continuous 13.8 mm spindle in each profile.
    bins=np.floor(p[:,1]).astype(int)
    lobe=[]
    for b in np.unique(bins[keep]):
        m=keep&(bins==b)
        top=[r[m&(sector==s)].max() for s in range(12) if (m&(sector==s)).any()]
        if len(top)>=8 and max(top)-min(top)>4.5:lobe.append(b)
    clusters=[]
    for b in lobe:
        if clusters and b-clusters[-1][-1]<=1:clusters[-1].append(b)
        else:clusters.append([b])
    # The stock export records the two shoulders of each lobe separately.
    if len(clusters)==32:
        assert all(10<=clusters[i+1][0]-clusters[i][0]<=15 for i in range(0,32,2))
        clusters=[a+b for a,b in zip(clusters[::2],clusters[1::2])]
    assert len(clusters)==16,(model,len(clusters))
    bases=0
    for c in clusters:
        m=keep&(bins>=c[0])&(bins<=c[-1])
        lo,hi=p[m,1].min(),p[m,1].max()
        centre,half=(lo+hi)/2,(hi-lo)/2
        # Outer envelope per angle over the whole lobe width.
        bins_a=((a[m]+pi)/(2*pi)*144).astype(int)%144
        prof=np.full(144,np.nan)
        for s in np.unique(bins_a):prof[s]=r[m][bins_a==s].max()
        known=np.flatnonzero(~np.isnan(prof))
        assert len(known)>=24,(model,centre)
        prof=np.interp(np.arange(144),known,prof[known],period=144)
        base,peak=prof.min(),prof.max()
        bases+=16<base<18.2
        nose=int(prof.argmax())
        thr=base+.18*(peak-base)
        span=[0,0]
        for d,s in [(-1,0),(1,1)]:
            k=0
            while k<70 and prof[(nose+d*(k+1))%144]>thr:k+=1
            span[s]=d*k
        def R(ang):
            return float(np.interp((ang+pi)/(2*pi)*144-.5,np.arange(144),prof,period=144))
        a0=(nose+span[0]+.5)*2*pi/144-pi
        a1=(nose+span[1]+.5)*2*pi/144-pi
        def track(u,v,a0=a0,a1=a1,centre=centre,half=half,base=base,peak=peak,thr=thr):
            ang=a0+(a1-a0)*u
            rr=R(ang)
            k=min(1,max(.15,(rr-thr)/(peak-thr)))**.35
            t=.5*half*k*(2*v-1)
            return V(((rr+.07)*cos(ang),centre+t,(rr+.07)*sin(ang)))
        grid('nickel',track,lin(0,1,61),lin(0,1,4),radial_xz)
        hi_thr=base+.6*(peak-base)
        k=0
        while k<70 and prof[(nose-k-1)%144]>hi_thr:k+=1
        n0=(nose-k+.5)*2*pi/144-pi
        k=0
        while k<70 and prof[(nose+k+1)%144]>hi_thr:k+=1
        n1=(nose+k+.5)*2*pi/144-pi
        for off in (-.21,.21):
            def line(u,v,off=off,n0=n0,n1=n1,centre=centre,half=half):
                ang=n0+(n1-n0)*u
                rr=R(ang)+.11
                return V((rr*cos(ang),centre+off*half+.11*(2*v-1),rr*sin(ang)))
            grid('scuff',line,lin(0,1,25),lin(0,1,2),radial_xz)
    # A journal face caught in a cluster would show as a wrong base circle.
    assert bases>=16,(model,bases)
    emit(model+'Used080',soup)

# Crank: replace exactly the five main running strips, as crankWorn513 does,
# with a polished band and fine circumferential lines. Diameter is unchanged.
def crank(name):
    soup=stock(name)
    cut=0
    for g in soup:
        if g[0]!='steel807':continue
        xyz=g[1]
        strip=(np.abs(np.ptp(xyz[:,:,1],axis=1)-23.6)<.01)&np.all(np.abs(np.hypot(xyz[:,:,0],xyz[:,:,2])-30)<.01,axis=1)
        cut+=int(strip.sum())
        g[1],g[2]=xyz[~strip],g[2][~strip]
    assert cut==480,(name,cut)
    for j in range(-2,3):
        s=.7*j
        profile=[(-11.8,'steel807',30),(-7.4,'chrome',30),(s-3.05,'scuff',29.99),(s-2.75,'chrome',30),
                 (s+3.49,'scuff',29.99),(s+3.71,'chrome',30),(5.82,'scuff',29.99),(5.97,'chrome',30),
                 (7.4,'steel807',30),(11.8,None,30)]
        for (t0,k,rad),(t1,_,_) in zip(profile,profile[1:]):
            def ring(u,v,t0=t0,t1=t1,rad=rad):
                ang=2*pi*u
                return V((rad*cos(ang),j*137+t0+(t1-t0)*v,rad*sin(ang)))
            grid(k,ring,lin(0,1,49),lin(0,1,2),radial_xz)
    emit(name+'Used080',soup)

# Open pump: faint polish arcs where the worn view has scars.
def pump():
    soup=stock('oilPumpOpen513')
    ox=-72
    def arc(cx,z,rad,phase,span):
        for side in (1,-1):
            def pt(u,v):
                ang=phase+span*u
                rr=rad+.3*(2*v-1)*(.3+.7*sin(pi*u))
                return V((cx+rr*cos(ang),30+rr*sin(ang),z-.12))
            grid('nickel',pt,lin(0,1,31),lin(0,1,2),lambda c,side=side:V((0,0,side)),smooth=False)
    for x in (-13,13):
        arc(x,-20.6,8.4,x*.37,3.4)
        arc(ox+x,-20.4,11.6,x*.22,2.9)
        arc(ox+x,-20.4,7.3,x*.3,2.6)
    emit('oilPumpOpen513Used080',soup)

# Deck evidence in the gasket frame: +X outboard, +Y along the bank, +Z toward
# the head. The outboard seam is measured from the gasket and head castings.
def deck():
    g=points(stock('headSeal'))
    heads=[points(stock(h))+np.array([0,0,4.0]) for h in ('head1','head2','head3')]
    zg0,zg1=g[:,2].min(),g[:,2].max()
    y0,y1=g[:,1].min(),g[:,1].max()
    xh=max(h[h[:,2]<h[:,2].min()+3][:,0].max() for h in heads)
    xe=max(g[:,0].max(),xh)+.4
    zs=(zg0+zg1)/2
    print('deck seam x',round(xe,2),'y',round(y0,1),round(y1,1),'z',round(zg0,2),round(zg1,2))
    out_x=V((1,0,0))
    def film(lo,hi,ya,yb,x):
        def pt(u,v):
            y=ya+(yb-ya)*u
            return V((x,y,lo-.4*(.5+.5*sin(y*.21))+(hi-lo+.8*(.5+.5*sin(y*.13)))*v))
        grid('512_wet',pt,lin(0,1,41),lin(0,1,2),lambda c:out_x,smooth=False)
    def drip(y,length,width,x):
        def pt(u,v):
            w=width*(.25+.75*sin(pi*(.15+.7*u)))
            return V((x,y+.6*sin(u*2.4)+w*(2*v-1),zg0-.2-length*u))
        grid('512_wet',pt,lin(0,1,9),lin(0,1,2),lambda c:out_x,smooth=False)
    def build(leak,weather):
        if leak=='Weep':
            film(zg0,zg1,-95,70,xe+.15)
            for y,l in [(-61,8),(-8,11),(44,9)]:drip(y,l,.8,xe+.15)
        elif leak=='Seam':
            film(zg0-.5,zg1+.5,-150,160,xe+.15)
            for y,l in [(-118,14),(-66,22),(-21,26),(31,19),(77,24),(128,15)]:drip(y,l,1.0,xe+.15)
            for i in range(15):
                y=13+(-82+11.5*i)+3*sin(i*1.7)
                size=(.55*(1.2+.9*(.5+.5*sin(i*2.1))),1.6+.9*(.5+.5*sin(i*1.3)),1.1+.7*(.5+.5*sin(i*.7)))
                nodule('ivory',V((xe+.3,y,zs+.9*sin(i*1.9))),size)
            blob('512_soot',V((xe+.4,13,zs+1.5)),6.5,.8,out_x,V((0,1,0)),V((0,0,1)))
        if weather:
            for i in range(18):
                y=y0+10+(y1-y0-20)*i/17+4*sin(i*2.7)
                above=i%2==0
                z=(zg1+3.2+4.5*(.5+.5*sin(i*1.1))) if above else (zg0-3.2-6*(.5+.5*sin(i*.9)))
                if leak=='Seam' and abs(y-13)<12:continue
                blob('512_oxidized',V((xe+.25,y,z)),2.2+1.6*(.5+.5*sin(i*1.37)),i*.9,
                     out_x,V((0,1,0)),V((0,0,1)))
    for leak,weather in [('Weep',False),('Seam',False),('',True),('Weep',True),('Seam',True)]:
        build(leak,weather)
        emit('cond080'+leak+('Weather' if weather else ''))

if __name__=='__main__':
    piston()
    bearings()
    valve()
    for j in range(8):valve(j)
    gasket()
    lifter()
    spring()
    chain()
    for sku in range(1,6):cam(sku)
    for s in ('','325','375','400'):crank('crankshaft'+s)
    pump()
    deck()
    assert len(built)==len(set(built))==36,len(built)
    print('built',len(built),'condition meshes')
