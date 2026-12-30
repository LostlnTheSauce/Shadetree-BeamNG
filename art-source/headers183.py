"""Exhaust manifolds and headers, 1.8.3. Millimetres in the header's own frame:
head face at x=0, ports at y +-68 and +-204, outlet to -Y. Ports, bolts and
outlets are where they always were, so heads, pipes and saves are untouched.
../render143/runtime/python.exe headers183.py [iron short long]    safe to run again
Then the worn ones: cond180_elec.py 'aux*' (only the exhaust keys)."""
import sys
WANT=[a for a in sys.argv[1:] if a in('iron','short','long')] or ['iron','short','long']
exec(open('kit160.py').read())
PORTS=(204,68,-68,-204)
# The driven car carries every header at once, so its copies use fewer sides.
LOW=False
XV=V((1,0,0));BACK=V((0,-1,0))
def bent(points,R,step=11):
    """Mandrel bent centre line: straight runs joined by true arcs. R: one per corner."""
    if LOW:step=17
    P=[V(p) for p in points];out=[P[0]]
    for i in range(1,len(P)-1):
        a=(P[i-1]-P[i]).normalized();b=(P[i+1]-P[i]).normalized();half=a.angle(b)/2;r=R[i-1]
        t=r/math.tan(half);room=min((P[i-1]-P[i]).length,(P[i+1]-P[i]).length)
        assert t<room,(i,t,room)
        c=P[i]+(a+b).normalized()*(r/sin(half));s=P[i]+a*t-c;e=P[i]+b*t-c;w=s.angle(e);n=max(2,math.ceil(math.degrees(w)/step))
        out+=[c+(s*sin(w*(1-k/n))+e*sin(w*k/n))/sin(w) for k in range(n+1)]
    out.append(P[-1]);keep=[out[0]]
    for p in out[1:]:
        if (p-keep[-1]).length>.5:keep.append(p)
    return keep
def bead(p,axis,r,mat='steel807',size=2.6,n=44):
    """Hand laid weld: a small ring with a ripple for every dip of the rod."""
    p=V(p);axis=V(axis).normalized();u,v=basis(axis);rows=[]
    if LOW:n=18
    for k in range(5):
        a=tau*k/5;row=[]
        for i,t in enumerate(around(n)):
            q=size*(1.12 if i%2 else .84);row.append(p+axis*(q*sin(a))+(u*cos(t)+v*sin(t))*(r+q*.75*cos(a)))
        rows.append(row)
    loft(mat,rows,wrap=True)
def plate(mat,outline,origin,u,v,axis,h,bevel=.8,holes=()):
    """Flat plate cut to an outline of (a,b) points, edges broken."""
    o=V(origin);c=(sum(p[0] for p in outline)/len(outline),0);k=len(outline);inner=[]
    for i,p in enumerate(outline):
        a,b=outline[i-1],outline[(i+1)%k];dx,dy=b[0]-a[0],b[1]-a[1];l=hypot(dx,dy);inner.append((p[0]-dy/l*bevel,p[1]+dx/l*bevel))
    at=lambda q,z:o+u*q[0]+v*q[1]+axis*z
    loft(mat,[[at(q,z) for q in row] for row,z in ((inner,0),(outline,bevel),(outline,h-bevel),(inner,h))])
def head_plate(mat,r):
    """One laser cut plate: round at each port, an ear at each bolt, a narrow bar between."""
    def half(y):
        h=8.5
        for p in PORTS:
            for c,q in ((p,28),(p-34,13.5),(p+34,13.5)):
                d=abs(y-c)
                if d<q:h=max(h,sqrt(q*q-d*d))
        return h
    N=72 if LOW else 150;ys=[-251.4+502.8*i/N for i in range(N+1)]
    top=[(y,half(y)) for y in ys];pts=[(y,-h) for y,h in top]+top[::-1]
    thin=[p for i,p in enumerate(pts) if i%(N+1) in(0,N) or abs((pts[i][1]-pts[i-1][1])-(pts[(i+1)%(2*N+2)][1]-pts[i][1]))>.12]
    plate(mat,thin,(0,0,0),V((0,1,0)),V((0,0,1)),XV,10)
    for p in PORTS:
        for s in(-34,34):hexbolt((10,p+s,0),XV,11,7,'plated')
def outlet_plate(mat,p,h=10,bolt='plated',bore=38):
    """Three bolt flange. Open bore, dark inside."""
    p=V(p);u,v=V((1,0,0)),V((0,0,1));pts=[]
    for i in range(60):
        a=tau*i/60;best=50
        for k in range(3):
            t=a-tau*k/3;c=54*cos(t);d=54*sin(t)
            if abs(d)<11.5 and c>0:best=max(best,c+sqrt(11.5**2-d*d))
            # straight flank from the round to the ear
        pts.append((best*cos(a),best*sin(a)))
    o=[V((x,0,z)) for x,z in pts];rows=[]
    hole=[(bore*cos(tau*i/60),bore*sin(tau*i/60)) for i in range(60)]
    at=lambda q,y:p+u*q[0]+v*q[1]+V((0,y,0));sh=[(x*.985,z*.985) for x,z in pts]
    loft(mat,[[at(q,y) for q in row] for row,y in ((hole,0),(sh,0),(pts,1),(pts,h-1),(sh,h),(hole,h))],wrap=True)
    turn('rubber',p+V((0,6,0)),[(0,bore+.4),(.4,bore+.4)],V((0,1,0)),30)
    for k in range(3):
        a=tau*k/3;q=p+u*54*cos(a)+v*54*sin(a)
        pin(bolt,q+V((0,h,0)),q+V((0,h+13,0)),4,10);hexbolt(q+V((0,h,0)),V((0,1,0)),13,7,bolt,mark=False)
        turn(bolt,q,[(0,7.2),(4.5,7.2),(5.4,6.2)],BACK,6)
def tubes(mat,r,off,centre,inlet,face_,routes,bends):
    cx,cz=centre;ends=[]
    for port,(sx,sz,mid) in zip(PORTS,routes):
        x,z=cx+sx*off,cz+sz*off;pts=[(6,port,0)]+[(x if a is None else a,b,c) for a,b,c in mid]+[(x,inlet-10,z)]
        c=bent([(p[0],p[1],z if p[2] is None else p[2]) for p in pts],bends)
        loft(mat,circular(c,[r]*len(c),14 if LOW else 22));bead((11,port,0),XV,r);ends.append((x,z))
    # collector: wraps the four tubes, then draws down to one round outlet
    n=36 if LOW else 56
    def clover(R):
        row=[]
        for t in around(n,pi/4):
            d=off*sqrt(2);b=0
            for k in range(4):
                g=t-(pi/4+k*pi/2);q=R*R-(d*sin(g))**2
                if q>0 and cos(g)>0:b=max(b,d*cos(g)+sqrt(q))
            row.append((cos(t),sin(t),b))
        return row
    big=clover(r+2.2);L=inlet-(face_+10);rows=[]
    for k,(f,blend,grow) in enumerate(((0,0,0),(.015,0,1.2),(.2,0,1.2),(.34,.22,1),(.48,.5,.6),(.62,.8,.2),(.76,1,0),(1,1,0))):
        rows.append([V((cx+c*((b+grow)*(1-blend)+43*blend),inlet-L*f,cz+s*((b+grow)*(1-blend)+43*blend))) for c,s,b in big])
    loft(mat,rows)
    # weld where the tubes enter, following the clover
    loft('steel807',[[V((cx+c*(b+1+q*cos(a)),inlet+q*sin(a),cz+s*(b+1+q*cos(a)))) for i,(c,s,b) in enumerate(big) for q in [2.6*(1.1 if i%2 else .85)]] for a in around(5)],wrap=True)
    pin('steel807',(cx,inlet-2,cz),(cx,inlet+3,cz),off*.52,12)
    bead((cx,face_+10,cz),BACK,43);outlet_plate(mat,(cx,face_,cz))
def short(mat):
    head_plate(mat,20.6)
    tubes(mat,20.6,21.6,(110,-180),-236,-312,[
        (-1,-1,[(52,204,0),(None,196,-62),(None,-150,None)]),
        ( 1,-1,[(52,68,0),(None,64,-64),(None,-88,None)]),
        ( 1, 1,[(52,-68,0),(None,-70,-60),(None,-104,None)]),
        (-1, 1,[(52,-204,0),(None,-190,-60),(None,-196,None)])],None)
def long(mat):
    head_plate(mat,22.2)
    tubes(mat,22.2,23.4,(138,-265),-398,-509,[
        (-1,-1,[(54,204,0),(None,200,-90),(None,-190,None)]),
        ( 1,-1,[(54,68,0),(None,64,-100),(None,-190,None)]),
        ( 1, 1,[(54,-68,0),(None,-72,-100),(None,-236,None)]),
        (-1, 1,[(54,-204,0),(None,-206,-100),(None,-330,None)])],None)
_bent=bent
def bent(points,R,step=11):
    """Largest radius each corner has room for, up to a normal 1.5 to 2 diameter bend."""
    P=[V(p) for p in points];out=[]
    for i in range(1,len(P)-1):
        a,b=P[i-1]-P[i],P[i+1]-P[i];h=math.tan(a.angle(b)/2)
        room=min(a.length*(.92 if i==1 else .49),b.length*(.92 if i==len(P)-2 else .49));out.append(min(72,room*h))
    return _bent(points,out,step)
def iron(mat):
    top='patina' if mat=='agedIron' else 'plated'
    def add():
        for y in PORTS:
            pts=[(28*cos(a),24*sin(a)) for a in around(28)]
            loft('x',[[V((x,y+a*k,b*k)) for a,b in pts] for x,k in((-3,1.05),(9,1.05),(13,.94))])
            for s in(-34,34):
                pin('x',(-3,y+s,0),(12,y+s,0),13,20);pin('x',(10,y+s,0),(15,y+s,0),10,20)
            loft('x',[[V((x,y+a,b)) for a,b in((-34,-11),(34,-11),(34,11),(-34,11))] for x in(-3,9)])
            limb([(6,y,0),(30,y-1,0),(52,y-5,-14),(64,y-10,-44),(66,y-16,-66)],[22,21.5,22,24,25],n=20)
            # stiffening web under each runner
            loft('x',[[V((a,y+d,b)) for a,b in((8,-16),(44,-20),(56,-62),(8,-26))] for d in(-3.4,3.4)])
        limb([(62,226,-60),(63,140,-62),(64,40,-65),(65,-70,-69),(66,-180,-74),(67,-246,-92),(67,-296,-136),(67,-338,-166),(67,-376,-170)],[25,28,30.5,33,35.5,38,40.5,43,44],n=30)
        # heat riser stove pad and raised casting number
        loft('x',[[V((x,y,z)) for y,z in rr] for x,rr in ((80,[(-42,-92),(42,-92),(42,-44),(-42,-44)]),(98,[(-38,-86),(38,-86),(38,-50),(-38,-50)]))])
        for y in(-31,31):pin('x',(84,y,-68),(100.5,y,-68),7,16)
        pin('x',(84,150,-60),(97,150,-60),11,20)
        for k in range(3):
            a=tau*k/3;q=(67+54*cos(a),-170+54*sin(a));pin('x',(q[0],-379,q[1]),(q[0],-364,q[1]),12.5,20)
        pin('x',(67,-379,-170),(67,-365,-170),51,40)
    def cut():
        loft('x',[[V((x,y,z)) for y,z in((-400,-60),(400,-60),(400,60),(-400,60))] for x in(-30,-.2)])
        loft('x',[[V((x,y,z)) for x,z in((-100,-300),(250,-300),(250,0),(-100,0))] for y in(-420,-378.6)])
        pin('x',(67,-400,-170),(67,-352,-170),38,36)
        for y in PORTS:pin('x',(-20,y,0),(16,y,0),17,24)
    casting(mat,add,cut,voxel=1.9,soft=3,tris=7600)
    turn('rubber',V((67,-354,-170)),[(0,37.9),(.5,37.9)],V((0,1,0)),30)
    for y in PORTS:
        for s in(-34,34):hexbolt((14.8,y+s,0),XV,11,7,top)
    for i,t in enumerate('3704'):flat_num(t,(-20+i*11.5,-62),98.1,mat)
    pin(top,(97,150,-60),(101,150,-60),6.4,6)
    for y in(-31,31):hexbolt((100.3,y,-68),XV,8,5,top,mark=False)
    for k in range(3):
        a=tau*k/3;q=V((67+54*cos(a),-364.4,-170+54*sin(a)))
        pin(top,q,q+V((0,14,0)),4,10);hexbolt(q,V((0,1,0)),13,8,'brass',mark=False);turn(top,q+V((0,-14.4,0)),[(0,7.2),(4,7.2),(5,6)],BACK,6)
FLIP=False   # the left casting is a mirror, but its number still reads forwards
SEG={'0':'abcdef','3':'abgcd','4':'fgbc','7':'abc'}
def flat_num(t,at,x,mat):
    """Raised seven stroke foundry numerals."""
    y,z=at;w,h=5.4,11
    L=dict(a=((0,h),(w,h)),b=((w,h),(w,h/2)),c=((w,h/2),(w,0)),d=((0,0),(w,0)),e=((0,0),(0,h/2)),f=((0,h/2),(0,h)),g=((0,h/2),(w,h/2)))
    for s in SEG[t]:
        (a,b),(c,d)=L[s]
        if FLIP:a,c=-a,-c;y=-abs(at[0]) if at[0]>0 else abs(at[0])
        pin(mat,(x,y+a,z-h+b),(x,y+c,z-h+d),1.05,6)
def finish(name,n,draw,mat,sides=(False,True)):
    """Shop mesh for each side and the two that ride in the car."""
    global bm
    got=[];export('hdr183',False,False,join=lambda p,nn,g:(got.append((p,nn,g)),(p,nn,g))[1])
    p,nn,g=got[0]
    for left in sides:
        P,N=p.copy(),nn.copy();G=g
        if left:
            P[:,1]*=-1;N[:,1]*=-1;G={k:np.array(v).reshape(-1,3)[:,::-1].ravel().tolist() for k,v in g.items()}
        cer=mat=='ivory'
        if not LOW:write(name+('Left' if left else '')+('Ceramic' if cer else ''),P,N,G,False,True)
        if n>1 and not LOW:continue
        s=-1 if left else 1;q=P*[s,s,1]+[s*.238,0,-.237+(.002 if cer else 0)]
        write(f"x{1 if left else 2}_{n}_{2 if cer else 1}",q,N*[s,s,1],G,True,False)
for name,n,draw,plain in(('auxIron',1,iron,'agedIron'),('auxShort',2,short,'nickel'),('auxLong',3,long,'chrome')):
    if name[3:].lower() in WANT:
        for mat in(plain,'ivory'):
            for FLIP in((False,True) if n==1 else (False,)):draw(mat);finish(name,n,draw,mat,(FLIP,) if n==1 else (False,True))
            if n>1:LOW=True;draw(mat);finish(name,n,draw,mat);LOW=False
