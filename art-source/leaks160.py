"""Leaks, seepage and grime, 1.6.0. Same places as the 0.6-5.5 witnesses, but drawn as films
that lie on the surface: dust caked at the edge, wet in the middle, a bead where it hangs.
Frames as serviceWear513, service068 and cool550. Millimetres."""
exec(open('kit160.py').read())
want=set(sys.argv[1:])
def out_(key):
    global bm,materials
    if not want or key in want:export(key,road=False)
    else:
        bm.free();bm=bmesh.new();materials[:]=[]
rng=random.Random(160)
def spline(P,per=5):
    P=[V(p) for p in P];o=[]
    if len(P)<3:return [P[0].lerp(P[-1],i/per) for i in range(per+1)]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(per):
            f=k/per;o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return o+[P[-1]]
def film(mat,P,w,normal,h=None,rough=.18,taper=(.55,1.),per=5,closed=False,lift=0):
    """Low lens section swept along P. normal: vector or function of the point."""
    c=spline(P,max(per,5));h=h or w*.42;rows=[];s1,s2=rng.random()*9,rng.random()*9
    # even steps along the run, so edges wander instead of zigzagging
    at=[0]
    for i in range(1,len(c)):at.append(at[-1]+(c[i]-c[i-1]).length)
    m=max(5,min(70,int(at[-1]/(w*.8))));o=[];j=0
    for i in range(m+1):
        g=at[-1]*i/m
        while j<len(c)-2 and at[j+1]<g:j+=1
        o.append(c[j].lerp(c[j+1],(g-at[j])/max(at[j+1]-at[j],1e-6)))
    c=o
    for i,p in enumerate(c):
        t=i/m;d=(c[min(i+1,m)]-c[max(i-1,0)]).normalized()
        n=V(normal(p) if callable(normal) else normal);n=(n-d*n.dot(d)).normalized();u=n.cross(d)
        k=(taper[0]+(taper[1]-taper[0])*t)*(1 if closed else .35+.65*min(1,2.6*sqrt(sin(pi*min(max(t,.012),.988)))));g=t*at[-1]/w
        l=w*k*(1+rough*sin(g*.85+s1)+rough*.6*sin(g*1.9+s2));r=w*k*(1+rough*sin(g*.95+s2)+rough*.6*sin(g*1.7+s1));e=h*k
        q=p+n*lift
        rows.append([q-u*l-n*h*.8,q-u*l*.8+n*e*.25,q-u*l*.38+n*e*.8,q+n*e,q+u*r*.38+n*e*.8,q+u*r*.8+n*e*.25,q+u*r-n*h*.8])
    loft(mat,rows)
    return c[-1]
def bead(mat,p,r,normal,down=(0,0,-1),long=1.5):
    p=V(p);n=V(normal(p) if callable(normal) else normal).normalized();d=V(down);d=(d-n*d.dot(n)*.6).normalized();u=n.cross(d).normalized();rows=[]
    for i in range(1,8):
        a=pi*i/8;y=-cos(a);q=sin(a)*(1+.22*y);rows.append([p+d*(y*r*long)+u*(r*q*cos(t))+n*(r*.62*q*sin(t)) for t in around(10)])
    loft(mat,rows)
def wet(P,w,normal,mat='wetoil160',crust='grime160',drop=True):
    """One run: caked edge, wet centre, hanging bead."""
    film(crust,P,w*1.75,normal,h=w*.34,rough=.26,taper=(.8,.95));e=film(mat,P,w,normal,h=w*.55,rough=.2,taper=(.7,.85),lift=w*.06)
    if drop:bead(mat,e,w*1.05,normal)
def ringrun(c,r,u,v,n,a0,a1,w,mat='wetoil160',crust='grime160',sag=None):
    """Film along an arc. n None: normal points away from the axis."""
    c,u,v=V(c),V(u),V(v);pts=[c+(u*cos(a)+v*sin(a))*r for a in np.linspace(a0,a1,max(5,int(abs(a1-a0)*4)))]
    nn=n if n else (lambda p:(p-c))
    f=abs(a1-a0)>6.2;film(crust,pts,w*1.6,nn,h=w*.4,rough=.24,taper=(1,1),closed=f);film(mat,pts,w*.85,nn,h=w*.62,rough=.26,taper=(1,1),lift=w*.05,closed=f)
def speck(mat,p,r,n):
    p,n=V(p),V(n).normalized();a,b=basis(n);loft(mat,[[p+(a*cos(t)*(1+.25*sin(3*t+p.x))+b*sin(t))*r*k+n*h for t in around(8)] for k,h in ((1,-.3),(.8,r*.22),(.35,r*.34))])

# --- shock absorbers: blown rod seal, oil runs with road dust stuck to them
def shock(token,centre,r,axis=(0,0,1),length=80):
    w=V(axis).normalized();u=Y.cross(w).normalized();v=w.cross(u);c=V(centre)
    pt=lambda a,h:c+w*h+(u*cos(a)+v*sin(a))*r
    nn=lambda p:(p-c)-w*(p-c).dot(w)
    ringrun(c,r,u,v,None,0,tau,2.6)
    for a,f,q in ((.22,.78,3.4),(1.05,.35,2.2),(1.85,.61,2.8),(2.99,.98,3.9),(3.33,.42,2.4),(4.1,.55,2.),(4.88,.87,3.1)):
        wet([pt(a,1),pt(a+.03,-13),pt(a+.12,-length*f*.5),pt(a+.10,-length*f*.76),pt(a+.12,-length*f)],q*.8,nn)
    for i in range(26):speck('grime160',pt(rng.uniform(0,tau),-rng.uniform(8,length)),rng.uniform(.5,1.4),nn(pt(rng.uniform(0,tau),0)))
    out_('wear513'+token)
for name,r,z in (('Damper',22,177),('Coilover',27,186),('Adjustable',25,177)):shock(name,(0,0,z),r)
for s,name in ((1,'Left'),(-1,'Right')):
    shock(name+'Damper',(-14*s,5,-70),21.7,(.135*s,-.044,1),65);shock(name+'RearDamper',(-15*s,-12,-34),22,(.53*s,.50,1),88)
shock('Spring',(0,0,27),21.6)

# --- crank seals and timing cover
for name,y,r,s in (('Front',314,43,1),('Rear',-305,43,-1),('Covered',361,33,1)):
    n=V((0,s,0));ringrun((0,y,0),r,X,Z,n,17*pi/18,37*pi/18,4.2)
    if name=='Covered':wet([(11,y,-31),(12,357,-45),(13,350,-57),(14,326,-62),(14,322,-78)],4.2,V((0,1,-.35)))
    else:
        for x,l,w in ((-7,80,3.6),(13,65,3.2),(-24,58,2.3),(27,54,2)):
            z0=-sqrt(max(1,r*r-x*x));wet([(x,y,z0+2),(x-1.5,y,(z0-l)/2-2),(x+1,y,-l)],w,n)
        film('grime160',[(-20,y,-44),(-2,y,-58),(18,y,-50)],11,n,h=1.1,rough=.35,taper=(1,1))
    out_('wear513'+name)
film('grime160',[(57,320,-40),(48,321,-56),(33,321,-70)],10,V((0,1,-.2)),h=1.1,rough=.35,taper=(1,1))
wet([(61,319,-35),(55,321,-50),(41,322,-64),(28,322,-72),(29,321,-82)],4,V((0,1,-.3)));wet([(44,322,-61),(45,321,-74)],2.4,V((0,1,-.2)));out_('wear513Timing')

# --- hubs: grease slung out past the seal
for token,x,s in (('Hub',29,1),('LeftHub',-13,-1),('RightHub',13,1)):
    n=X*s;ringrun((x,0,0),36.5,Y,Z,n,0,tau,3.6,mat='grease160')
    for a,l in ((.1,13),(.75,6),(1.6,9),(2.4,7),(3.2,11),(4.1,8),(5.15,15)):
        film('grease160',[(x,(37+i*l)*cos(a+.12*i),(37+i*l)*sin(a+.12*i)) for i in (0,.5,1)],2.6,n,rough=.3,taper=(1.2,.5));q=(x,(37+l*1.35)*cos(a+.16),(37+l*1.35)*sin(a+.16));speck('grease160',q,1.4,n)
    out_('wear513'+token)

# --- brake hose: cracked outer jacket with cord showing, damp below the crimp
d=V((-37,-26,24));L=d.length;w=d.normalized();u=w.cross(Z).normalized();v=u.cross(w)
for k,q in ((.40,0),(.45,1.4),(.52,.4),(.59,2.1),(.66,.9),(.78,1.8)):
    c=w*L*k;a=[c+(u*cos(q+t)+v*sin(q+t))*6.7+w*(.7*sin(t*4+q)) for t in np.linspace(0,3.3,12)];nn=lambda p,c=c:p-c-w*(p-c).dot(w)
    film('scuff',a,1.25,nn,h=.5,rough=.3,taper=(.4,.5),per=2);film('dark',a,.5,nn,h=.62,taper=(.3,.5),per=2)
    for t in np.linspace(.6,2.7,6):
        p=c+(u*cos(q+t)+v*sin(q+t))*6.9;pin('ivory',p-w*1.1,p+w*1.1,.22,5)
wet([(-14,-8,5),(-15,-10,-3),(-14.6,-9,-9),(-14,-8,-14)],2.7,V((-.6,-.8,0)),mat='wetfluid160');out_('wear513Hose')

# --- radiator tank: opened crimp, dried white tide line and a wet track
for name in ('Tank','TankStock'):
    if name=='Tank':top=[(212,-36,190),(217,-37,182),(211,-37,167),(219,-35,160)];path=[top[-1],(220,-24,150),(220,-25,118),(208,-25,86)]
    else:top=[(235,1797,826),(231,1796,818),(235,1795,807),(229,1796,796)];path=[top[-1],(234,1794,778),(242,1793,762)]
    n=V((0,-1,0));film('scale160',top,6.4,n,h=2.2,rough=.45,taper=(1,1));film('scale160',path,6,n,h=1.4,rough=.4,taper=(1,.8))
    film('wetcool160',path,3.1,n,h=2.4,rough=.25,lift=.3);bead('wetcool160',path[-1],3.6,n)
    film('dark',[V(p)+V((0,-1.9,0)) for p in top],.9,n,h=.8,rough=.5,taper=(.6,.5))
    for i in range(20):
        p=V(top[i%4]).lerp(V(top[(i+1)%4]) if i%4<3 else V(top[2]),rng.random())+V((rng.uniform(-7,7),-.5,0));speck('scale160',p,rng.uniform(.8,2),n)
    out_('wear513'+name)

# --- split ball joint boots, bushings, surface rust and weeping pistons
def boot(c,r):
    """Folded dust boot with a long tear, grease pushed out through it."""
    c=V(c);prof=[(r,-1),(r+1,3),(r-1.6,6),(r+.4,9.4),(r-2.4,12.4),(r-1,15.6),(r-4,18.4),(r-6,18)]
    A=np.linspace(.95,.95+radians(292),40)
    loft('epdm',[[c+V(((q*(1+.012*sin(9*a+z)))*cos(a),q*sin(a),z+(1.6*sin(z)*(abs(j-19.5)>16)))) for q,z in prof] for j,a in enumerate(A)],cap=False)
    # inside of the boot, seen through the tear
    turn('grease160',c,[(-.5+0,r-2.4)][:0]+[(-.6,r-2.6),(8,r-3.6),(15,r-5),(18,r-7.5)],Z,28)
    for a0 in (A[0],A[-1]):film('scuff',[c+V((q*cos(a0),q*sin(a0),z)) for q,z in prof],1.,lambda p:p-c,h=.7,rough=.4,taper=(1,1),per=2)
    for a,z,l in ((.25,3,9),(-.2,6,15),(.55,9,7),(-.05,12,6),(.8,4,5)):
        P=[c+V((q*cos(a),q*sin(a),h)) for q,h in ((r-2,z+4),(r+1.6,z),(r+1.2,z-l*.5),(r-.5,z-l))];film('grease160',P,3.4,lambda p:p-c,h=2.2,rough=.35,taper=(1.2,.7));bead('grease160',P[-1],3,lambda p:p-c,long=1.1)
    ring('zinc',c+Z*1.2,Z,1.5,r+1.5,r+.2,30)
def bush(c,r,h,axis=Y):
    """Perished rubber bush: bulged lip, radial cracks, rusty sleeve."""
    c=V(c);a,b=basis(axis)
    turn('epdm',c,[(-h/2,r-5),(-h/2-1,r-2),(-h/2+1,r+.6),(-h/4,r-.6),(h/4,r-.4),(h/2-1,r+.8),(h/2+1,r-2),(h/2,r-5)],axis,28,True)
    turn('patina',c,[(-h/2-2,r-9),(-h/2-2,r-6.4),(h/2+2,r-6.4),(h/2+2,r-9)],axis,24,True)
    for s in (-1,1):
        for t in (.3,1.1,1.9,3.3,4.4,5.5):
            e=a*cos(t)+b*sin(t);f=a*cos(t+.16)+b*sin(t+.16);film('dark',[c+axis*(s*(h/2+1.1))+e*(r-5.4),c+axis*(s*(h/2+1.2))+f*(r-3.4),c+axis*(s*(h/2+.8))+e*(r-1.6)],.55,axis*s,h=.35,rough=.4,per=2)
for side,s in (('L',-1),('R',1)):
    for name,x,y,z,ix,iy,iz in (('Lower',211,-100,-45,-217,-151,11),('Upper',121,-32,-9,-126,62,0)):
        boot((x*s,y,z),29 if name=='Lower' else 24);bush((ix*s,iy-13.5,iz),26,27);out_('wear068'+name+side)
    boot((211*s,10,-17),21);out_('wear068Tie'+side)
boot((0,0,-8),27);out_('wear068Arm');boot((0,0,-8),22);out_('wear068Tie')
def rust(c,r,axis,h,spans,mat='patina'):
    """Scabs of rust around a round section, lifted at the edges."""
    c=V(c);a,b=basis(axis)
    for a0,a1,o in spans:
        P=[c+axis*(o+1.2*sin(3*t))+(a*cos(t)+b*sin(t))*r for t in np.linspace(a0,a1,max(4,int((a1-a0)*6)))]
        film(mat,P,h,lambda p:(p-c)-axis*(p-c).dot(axis),h=.9,rough=.45,taper=(1,.8),per=3)
        for i in range(int((a1-a0)*7)):
            t=rng.uniform(a0-.1,a1+.1);e=a*cos(t)+b*sin(t);speck('rust160' if i%2 else mat,c+axis*(o+rng.uniform(-h*1.5,h*1.5))+e*(r+.3),rng.uniform(.8,2),e)
for name,z in (('Spring',-47),('Coil',23)):rust((0,0,z),62.5,Z,3.4,[(.22+i*.5,1.5+i*.5,5*i) for i in range(3)]);out_('wear068'+name)
for name,x,y,z in (('Leaf',565,41,49),('Back',0,595,123),('Link',0,224,65)):
    bush((x+20.5,y,z),20,36,X);rust((x+20.5,y,z),21,X,6,[(.6,2.2,-10),(2.6,4.6,6),(4.9,5.8,-3)]);out_('wear068'+name)
for name,r,z in (('Pot',44,46),('Cast',27,35),('Big',34,52)):
    for s in (-1,1):
        n=X*s;c=V((s*r,-8,z));ringrun(c,13.5,Y,Z,n,.3,5.4,2.6,mat='patina',crust='rust160')
        for j,(o,l) in enumerate(((-10,27),(-4,20),(1,14))):wet([c+V((0,o,-9)),c+V((0,o+1,-9-l*.5)),c+V((0,o,-9-l))],2.1,n,mat='wetfluid160')
    out_('wear068'+name)
# wheel cylinder: cup leaks past the boot, fluid washes the dust off below it
for s in (-1,1):
    d=Y*s
    ringrun((0,s*29.6,0),16.6,X,Z,None,pi*.75,pi*2.3,2.2,mat='wetfluid160')
    film('rust160',[(16.4*cos(a),s*(21+1.5*sin(4*a)),16.4*sin(a)) for a in np.linspace(-.3,2.6,10)],2.4,lambda p:V((p.x,0,p.z)),h=.7,rough=.45,taper=(1,.7),per=3)
    for x,l in ((9,15),(2,20),(-7,12)):
        z0=-sqrt(16.8**2-x*x);wet([(x,s*29,z0+2),(x*.96,s*28,z0-3),(x*.8,s*26.6,z0-l*.5)],2.1,lambda p:V((p.x*.3,s,.0)),mat='wetfluid160')
out_('wear068Cup')

# --- cooling system and gasket witnesses
fl=lambda s:V((0,0,s))
for s in (-1,1):
    z=3 if s>0 else -1;P=[(13,106,z),(17,109,z),(19,106,z),(24,112,z),(31,107,z)]
    film('grain',P,4.4,fl(s),h=1.1,rough=.5,taper=(1,1));film('wetoil160',[(x,y,z+s*.6) for x,y,z in P],2.3,fl(s),h=1.5,rough=.35);film('grain',[(23,111,z),(32,115,z+s*2),(36,118,z+s*2)],2.2,fl(s),rough=.5)
out_('cool550Intake')
for s in (-1,1):
    P=[(12,8*s,-27),(17,9*s,-29),(18,8*s,-35),(22,8*s,-39)];n=V((0,s,0));film('grain',P,3.8,n,h=1.2,rough=.5,taper=(1,.8));film('wetoil160',P,2,n,h=2,rough=.35);film('walnut',[(14,8*s,-29),(17,9*s,-27),(19,12*s,-18)],2.4,n,rough=.4)
out_('cool550Lip')
for s in (-1,1):
    z=5 if s>0 else -2;P=[(-169,2,z),(-181,-7,z),(-181,-2,z),(-195,-9,z)]
    film('grain',P,4.6,fl(s),h=1.3,rough=.5,taper=(1,.9));film('wetoil160',P,2.5,fl(s),h=2.4,rough=.35);film('epdm',[(-186,-2,z),(-193,-4,z),(-196,19,z+11*s)],3,fl(s),h=2.4,rough=.2)
out_('cool550Rail')
n=V((-1,0,0));film('grime160',[(-192,-27,1),(-194,-6,0),(-190,23,0)],7,n,h=1.2,rough=.35,taper=(1,1));film('wetoil160',[(-192,-27,2),(-194,-6,1),(-190,23,0)],3.6,n,h=2.3,rough=.35,taper=(1,1))
for y,l in ((-11,38),(4,19)):wet([(-194,y,1),(-192,y,-8),(-171.5,y,-16),(-170,y,-l)],2.7,V((-1,0,-.5)))
out_('cool550Sump')
for s in (-1,1):
    P=[(45,2+s*3,-224),(50,1+s*3,-220),(58,1+s*3,-219),(60,1+s*3,-221)];n=V((0,s,0));film('grain',P,3.9,n,h=1.2,rough=.5,taper=(1,1));film('wetoil160',[(x,y+s*.8,z) for x,y,z in P],2.1,n,h=1.8,rough=.35)
out_('cool550Timing')
for upper in (True,False):
    c=V((118,460,32) if upper else (-188,430,-352));w=V((.98,.17,-.04) if upper else (-.72,.40,-.57)).normalized();u=w.cross(Z).normalized();z=u.cross(w);nn=lambda p:(p-c)-w*(p-c).dot(w)
    for j in (-1,1):
        P=[c+w*(i*8+1.5*sin(i*2))+z*j*(22.4-.7*abs(i)/3)+u*(1.3*sin(i*1.7)) for i in range(-3,4)]
        film('scuff',P,4,nn,h=1.6,rough=.35,taper=(.8,.8));film('dark',P,1.3,nn,h=2,rough=.45,taper=(.5,.6))
        for i in range(-2,3):
            p=c+w*(i*8)+z*j*24;pin('ivory',p+u*2.4,p-u*2.4+w*1.4,.4,5)
        film('scale160',[P[1]+u*3,P[3]+u*5,P[5]+u*3],2.6,nn,h=.9,rough=.5)
    for i in (-1,1):ringrun(c+w*(i*21),21.4,u,z,None,.2,5.6,1.7,mat='wetcool160',crust='scale160')
    out_('cool550'+('Upper' if upper else 'Lower'))
def hang(mat,p,l):
    p=V(p);turn(mat,p,[(0,2.6),(l*.18,1.7),(l*.45,1.05),(l*.68,1.3),(l*.82,2.7),(l*.93,3.7),(l*1.02,3.8),(l*1.1,2.9),(l*1.15,1)],-Z,12)
hang('wetcool160',(0,0,0),43);out_('cool550Drop')

# --- carburetor: fuel stain at the bowl gasket, spray in the bore
for x,l in ((-9,14),(-7,9),(-4,19),(-1,11),(2,17),(4,7),(8,12)):
    film('512_wet',[(x,-32.6,48),(x+.5,-32.2,48-l*.5),(x,-31.6,48-l)],1.5,V((0,-1,0)),h=.7,rough=.3,taper=(1,.6))
film('512_oil',[(-11,-32.5,48.6),(-3,-32.7,48.2),(5,-32.6,48.7),(11,-32.5,48.3)],1.6,V((0,-1,0)),h=1,rough=.35,taper=(1,1));out_('cb065Seep')
for i in range(58):
    t=rng.random();a=rng.uniform(0,tau);r=13*(1-t)*sqrt(rng.random())+1.2;p=V((r*cos(a),r*.85*sin(a),-26+48*t));d=(V((p.x*.2,p.y*.2,24))-p).normalized();q=rng.uniform(.35,.85)
    turn('glass',p,[(-q*3,.1),(-q,q*.8),(q*.6,q),(q*1.5,q*.55),(q*1.8,.1)],d,7)
out_('cb065Mist')
