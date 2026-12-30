"""Jacks, stands, two-post lift, cranes and lifting tackle, 1.6.0. Millimetres.
Pivots, saddle heights, pads, buttons and casters stay where shadetreeJack350.lua,
undercar.lua, stand.lua and gantry140.lua place and aim at them."""
_t=open('tools160b.py').read();exec(_t[:_t.index('@part\ndef compression')])
_loft=loft
def loft(mat,loops,cap=True,wrap=False):
    """As before, but a solid that came out inside out is turned round."""
    k=len(bm.faces);_loft(mat,loops,cap,wrap);bm.faces.ensure_lookup_table();new=bm.faces[k:]
    if not (cap or wrap):return
    o=V(loops[0][0]);vol=0
    for f in new:
        c=[v.co-o for v in f.verts]
        for i in range(1,len(c)-1):vol+=c[0].dot(c[i].cross(c[i+1]))
    if vol<0:
        for f in new:f.normal_flip()
def prism(mat,pts,a,b,axis='z',bevel=0,holes=()):
    """Extruded outline, concave shapes included. axis z: (x,y), y: (x,z), x: (y,z)."""
    f={'z':lambda p,h:V((p[0],p[1],h)),'y':lambda p,h:V((p[0],h,p[1])),'x':lambda p,h:V((h,p[0],p[1]))}[axis]
    P=[V((p[0],p[1])) for i,p in enumerate(pts) if (V((p[0],p[1]))-V((pts[i-1][0],pts[i-1][1]))).length>.05];n=len(P)
    if sum(P[i-1].x*P[i].y-P[i].x*P[i-1].y for i in range(n))<0:P=P[::-1]
    def inset(d):
        out=[]
        for i,q in enumerate(P):
            u=(q-P[i-1]).normalized();w=(P[(i+1)%n]-q).normalized();m=V((-u.y,u.x))+V((-w.y,w.x));m=m.normalized() if m.length>1e-4 else V((-u.y,u.x))
            out.append(q+m*d/max(.45,m.dot(V((-u.y,u.x)))))
        return out
    s=1 if b>a else -1
    rows=[(inset(bevel),a),(P,a+s*bevel),(P,b-s*bevel),(inset(bevel),b)] if bevel else [(P,a),(P,b)]
    loft(mat,[[f(p,h) for p in row] for row,h in rows])
def bar(mat,a,b,w,h,r=5,up=Z,open_=None):
    """Rounded box section from a to b. w across, h along up."""
    a,b=V(a),V(b);d=(b-a).normalized();u=(V(up)-d*V(up).dot(d)).normalized();s=u.cross(d);L=(b-a).length
    def row(t,i):return [a+d*t+s*p.x+u*p.y for p in rect(0,0,0,w-2*i,h-2*i,max(.4,r-i))]
    loft(mat,[row(0,1.2),row(1.2,0),row(L-1.2,0),row(L,1.2)])
    if open_:loft(open_,[row(L-.5,4),row(L+.15,4)]);loft(open_,[row(-.15,4),row(.5,4)])
def rod(mat,a,b,r,n=20):
    a,b=V(a),V(b);d=(b-a).normalized();L=(b-a).length;c=min(1.2,r*.2,L*.2);turn(mat,a,[(0,r-c),(c,r),(L-c,r),(L,r-c)],d,n)
def bolt(p,d,af=13,h=7):hexbolt(p,d,af,h,'zinc',True,False)
def wheel(c,r,w,tyre='rubber',hub='ash',n=36):
    """Wheel on an X axis at c, with a crowned tyre and dished hub."""
    n=22 if r<35 else n;x,y,z=c;h=w/2;turn(tyre,(x,y,z),[(-h,r*.62),(-h,r*.86),(-h*.8,r*.95),(-h*.4,r),(h*.4,r),(h*.8,r*.95),(h,r*.86),(h,r*.62)],X,n)
    for s in (-1,1):turn(hub,(x+s*(h-.4),y,z),[(0,r*.70),(s*1.4,r*.68),(s*.2,r*.58),(-s*1.2,r*.40),(s*2.2,r*.32),(s*2.6,r*.24)][::s],X if s>0 else X,n)
def ywheel(c,r,w,tyre='rubber',hub='ash'):moved(lambda:wheel((0,0,0),r,w,tyre,hub),Matrix.Translation(c)@Matrix.Rotation(pi/2,4,'Z'))
def caster(x,y,floor,top,r,w,turned=0,mat='zinc',trail=None):
    """Swivel caster, wheel resting on floor, plate at top."""
    k=r*.35 if trail is None else trail
    def draw():
        wheel((0,k,r),r,w)
        for s in (-1,1):
            e=w/2+2.5;prism(mat,[(k-r*.34,r-r*.2),(k+r*.34,r-r*.2),(k+r*.4,r*1.2),(r*.62,top-floor-r*.30),(-r*.62,top-floor-r*.30),(k-r*.4,r*1.2)],s*e,s*(e+2.4),'x')
            turn('zinc',(s*(e+2.4),k,r),[(0,r*.24),(s*r*.14,r*.24),(s*r*.17,r*.18)],X,6)
        turn(mat,(0,0,top-floor-r*.34),[(0,r*.60),(r*.05,r*.74),(r*.15,r*.74),(r*.2,r*.62),(r*.24,r*.62)],Z,28)
        block(mat,0,0,top-floor-2,r*1.75,r*1.9,4,1.4)
        for a in (-1,1):
            for b in (-1,1):turn('zinc',(a*r*.62,b*r*.68,top-floor),[(0,r*.13),(r*.09,r*.11)],Z,6)
    moved(draw,Matrix.Translation((x,y,floor))@Matrix.Rotation(turned,4,'Z'))
def words(t,x,y,z,h,mat,yaw=0,deep=.8,wide=None):
    """Lettering on an upright face. yaw 0 looks to -Y."""
    moved(lambda:letters(t,0,0,0,h,mat,False,deep,wide),Matrix.Translation((x,y,z))@Matrix.Rotation(yaw,4,'Z'))
def angle(mat,p,q,sx,sy,w,t):
    """Folded angle iron leg from p (low) to q (high), corner outwards."""
    def row(c,k):
        r=[(0,0),(-w*k,0),(-w*k,-t),(-t,-t),(-t,-w*k),(0,-w*k)];r=[V((c[0]+sx*a,c[1]+sy*b,c[2])) for a,b in r];return r if sx*sy>0 else r[::-1]
    loft(mat,[row(p,1),row(q,.8)])
def bead(pts,r=2.2,mat='red'):limb(pts,[r]*len(pts),mat,6)

@part
def jack():
    # Side frames, stepped over the front axle and up to the handle yoke
    top=[(86,72),(60,86),(10,92),(-220,98),(-340,106),(-430,124),(-505,137),(-560,137)]
    side=[(-584,116),(-588,70),(-566,42),(40,38),(74,40),(90,56)]+top
    for s in (-1,1):
        prism('red',side,s*88,s*95,'y',.8)
        for a,b in zip(top,top[1:]):bar('red',(a[0]+1,s*102,a[1]-2.6),(b[0]-1,s*102,b[1]-2.6),16,5,1.4)
        bar('red',(-540,s*101,43),(20,s*101,43),14,5,1.4)
        words('SHADETREE',-92,s*95.2,74,17,'ivory',0 if s<0 else pi);words('3 TON',-92,s*95.2,54,9,'ivory',0 if s<0 else pi)
        limb([(-352,s*96,88),(-348,s*122,92),(-318,s*132,94),(-252,s*132,92),(-222,s*122,90),(-218,s*96,86)],[6.5]*6,'red',14)
        # steel front wheel, swivel caster at the back
        turn('zinc',(44,s*88,44),[(0,17),(s*10,17),(s*11,15)],Y,28);ywheel((44,s*128,44),44,38,'ash','red')
        rod('zinc',(44,s*147,44),(44,s*151,44),11,6)
        prism('red',[(-566,60),(-500,60),(-500,84),(-566,84)],s*94,s*150,'y',1);caster(-534,s*124,0,62,24,17,.5*s,'zinc')
        for x in (-470,-400):bolt((x,s*95,66),(0,s,0),13,6)
        turn('zinc',(-550,s*95,109),[(0,17),(s*5,17),(s*6,14)],Y,6);rod('nickel',(-550,s*100,109),(-550,s*112,109),9)
    rod('zinc',(44,-90,44),(44,90,44),9);rod('red',(-40,-88,48),(-40,88,48),9)
    prism('red',[(-572,-88),(-300,-88),(-300,88),(-572,88)],38,42,'z',.6)
    # power unit lies between the two lift arms
    def unit():
        block('x',-462,0,88,150,62,68,8,3);pin('x',(-400,0,82),(-318,0,82),26,28);block('x',-512,0,108,58,58,58,10,3)
    casting('dark',unit,None,voxel=1.5,soft=3,tris=1800)
    turn('chrome',(-318,0,82),[(0,17),(14,17),(15,15)],X,24);turn('dark',(-318,0,82),[(0,27),(5,27),(6,24)],X,28)
    turn('brass',(-452,0,121),[(0,8),(6,8),(7,6)],Z,6);turn('nickel',(-430,20,120),[(0,5),(9,5),(10,4)],Z,18);turn('zinc',(-486,-29,92),[(0,8),(-6,8),(-7,6.5)],Y,6)
    rod('nickel',(-550,-96,109),(-550,96,109),12)
    for s in (-1,1):block('dark',-550,s*42,112,30,8,46,3)
    out('trolley430')
    # pump handle: yoke, two piece tube with a pinch bolt, foam bumper, grip, release knob
    d=V((-.4702,0,.8826));at=lambda t:d*t
    turn('dark',(0,-33,0),[(0,17),(1,18.5),(65,18.5),(66,17)],Y,30)
    bar('dark',at(8),at(130),40,42,9,Y);turn('dark',at(126),[(0,23),(4,25),(26,25),(30,21)],d,32);bolt(at(142)+Y*24,Y,11,6)
    turn('red',at(150),[(0,16),(1,17),(392,17),(393,16)],d,32);turn('rubber',at(330),[(0,17),(2,22),(6,23),(150,23),(154,22),(156,17)],d,32)
    turn('zinc',at(543),[(0,17),(1,20),(20,20),(21,17)],d,32);turn('zinc',at(553)+Y*19,[(0,5),(9,5),(10,4)],Y,16)
    turn('red',at(562),[(0,15),(250,15)],d,32);turn('rubber',at(780),[(0,15.4),(2,20)]+[q for i in range(14) for q in ((8+i*15,20),(10+i*15,22.4),(18+i*15,22.4),(20+i*15,20))]+[(222,23),(226,23),(228,20)],d,30)
    turn('dark',at(1008),[(0,19),(4,20),(16,20)],d,28);knurl(at(1022),d,21,18,'dark',16,1.4);turn('red',at(1040),[(0,12),(1.6,11),(1.8,.1)],d,24)
    out('lever430')
    # lift arm: two shaped plates tied together, round eyes, saddle link below
    for s in (-1,1):
        o=arc(0,0,15,110,260,8)+arc(540,0,14,-80,60,8)+[(500,24),(420,38),(300,45),(170,43),(70,28)]
        prism('red',o,s*46,s*56,'y',.8);turn('zinc',(0,s*56,0),[(0,18),(s*3,18),(s*4,15)],Y,28);turn('zinc',(540,s*56,0),[(0,16),(s*3,16),(s*4,13)],Y,28)
        bar('oxblood',(30,s*63,-3),(518,s*63,-3),6,11,1.6);turn('zinc',(30,s*66,-3),[(0,9),(s*4,9)],Y,6);turn('zinc',(518,s*66,-3),[(0,9),(s*4,9)],Y,6)
    for x,z,r in ((250,24,12),(440,18,10)):rod('red',(x,-47,z),(x,47,z),r)
    prism('red',[(268,-46),(424,-46),(424,46),(268,46)],33,38,'z',.8)
    for x in (0,540):rod('nickel',(x,-83,0),(x,83,0),11)
    out('arms430')
    # swivel saddle on its trunnion, cast lugs and a rubber pad
    block('dark',0,0,-2,34,76,26,6,3);turn('dark',(0,0,8),[(0,30),(3,34),(5,34)],Z,36)
    turn('red',(0,0,11),[(0,40),(1,58),(7,72),(9,74),(24,74),(26,72.6),(26,68),(19,66)],Z,56)
    turn('rubber',(0,0,28),[(0,66.5),(12,66.5),(14,65),(14,52),(12.6,50),(12.6,22),(14,20),(14,.1)],Z,56)
    for i in range(12):
        a=pi*i/6;u=V((cos(a),sin(a),0));loft('rubber',[[u*28+V((-u.y,u.x,0))*q+Z*h,u*47+V((-u.y,u.x,0))*q+Z*h,u*47-V((-u.y,u.x,0))*q+Z*h,u*28-V((-u.y,u.x,0))*q+Z*h][::-1] for h,q in ((40,3),(42,2.2))])
    for i in range(4):
        a=pi*i/2+pi/4;u=V((cos(a),sin(a),0));bar('ash',u*70+Z*30,u*70+Z*52,20,9,3,u)
    out('pad430')

@part
def stands():
    # Four folded legs welded to a square tower, tied at the feet
    for sx in (-1,1):
        for sy in (-1,1):
            angle('red',(sx*124,sy*124,7),(sx*39,sy*39,212),sx,sy,44,4.5)
            prism('oxblood',[(sx*108+a*24,sy*108+b*24) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))],0,7,'z',1)
            bead([(sx*126,sy*88,8),(sx*126,sy*126,8),(sx*88,sy*126,8)],2.4)
    for s in (-1,1):
        bar('red',(-112,s*114,46),(112,s*114,46),5,34,1.6);bar('red',(s*114,-112,46),(s*114,112,46),5,34,1.6)
    for a,b,w,d in ((0,36,82,8),(0,-36,82,8),(37,0,8,66),(-37,0,8,66)):block('red',a,b,212,w,d,170,2)
    ring_=[(-43,-42),(43,-42),(43,42),(-43,42)]
    for s in (-1,1):block('oxblood',0,s*42,288,96,8,18,2);block('oxblood',s*44,0,288,8,90,18,2)
    block('dark',0,0,130,62,60,2,0)
    words('3 TON',0,-40.3,244,15,'ivory');words('PER PAIR',0,-40.3,227,7,'ivory')
    # ratchet pawl shaft and handle, bent out clear of the leg
    rod('zinc',(0,-62,200),(0,58,200),9);turn('zinc',(0,46,200),[(0,14),(8,14),(9,12)],Y,6);block('dark',26,0,200,24,40,20,5)
    turn('dark',(0,-46,200),[(0,15),(-12,15),(-13,13)],Y,26);limb([(0,-56,200),(40,-58,198),(84,-58,189),(148,-58,172)],[7,6.5,6,6],'zinc',14)
    turn('rubber',(82,-58,189.4),[(0,6),(2,10)]+[q for i in range(6) for q in ((5+i*9,10),(6.4+i*9,11.6),(10.6+i*9,11.6),(12+i*9,10))]+[(64,10.6),(67,8),(68,.1)],V((.966,0,-.257)),20)
    out('tripod430')
    # Ratchet post. The saddle face is the height the stand is set to.
    def post():prism('x',[(-27,-268),(20,-268),(20,-24)]+[(-27,-24)],-24,24,'y')
    prism('ash',[(-27,-267),(19,-267),(19,-18),(-27,-18)],-24,24,'y',1.6)
    for i in range(11):
        z=-256+i*21;prism('ash',[(18.6,z),(30,z+15),(30,z+18.6),(18.6,z+18.6)],-23,23,'y')
    for i in range(4):turn('dark',(-6,-24.05,-230+i*52),[(0,4),(.3,4)],-Y,16)
    block('dark',0,0,-20,88,56,10,3);o=[(-72,30),(-72,24),(-60,-1)]+[(-36,0),(36,0)]+[(60,-1),(72,24),(72,30),(62,32),(52,14),(40,1.5)]
    prism('dark',[(-72,26),(-70,-6),(-58,-18),(58,-18),(70,-6),(72,26),(66,30),(60,28),(54,6),(44,0),(-44,0),(-54,6),(-60,28),(-66,30)],-32,32,'y')
    for s in (-1,1):prism('dark',[(s*30,-40),(s*30,-18),(s*56,-18)],-4,4,'y')
    out('post430')

@part
def lift():
    # Folded C column open towards the car, on a gusseted base plate
    prism('dark',[(-195,-222),(-187,-230),(187,-230),(195,-222),(195,222),(187,230),(-187,230),(-195,222)],0,22,'z',2)
    c=[(-102,-124),(94,-124),(102,-116),(102,116),(94,124),(-102,124),(-102,66),(-93,66),(-93,113),(86,113),(91,108),(91,-108),(86,-113),(-93,-113),(-93,-66),(-102,-66)]
    prism('blue',c,20,2994,'z')
    for s in (-1,1):
        for x in (-60,60):prism('blue',[(s*124,22),(s*196,22),(s*196,34),(s*124,170)],x-6,x+6,'x',1)
        for x in (-150,150):bolt((x,s*180,22),Z,28,17);rod('zinc',(x,s*180,38),(x,s*180,62),9)
    prism('blue',[(102,22),(180,22),(180,34),(102,190)],-6,6,'y',1)
    # lifting ram, leaf chain and lock ladder inside the column
    turn('satin111',(60,0,22),[(0,30),(10,34),(1500,34),(1510,30),(1514,22)],Z,32);turn('chrome',(60,0,1530),[(0,19),(1330,19)],Z,28)
    for y in (-58,58):
        prism('zinc',[(70,y-9),(76,y-9),(76,y+9),(70,y+9)],60,2900,'z')
        for i in range(44):block('zinc',68,y,80+i*64,7,20,46,2,1)
    for i in range(20):block('ash',84,-88,230+i*108,12,24,26,2,1)
    # head: end plate, chain sheave, cable guard
    prism('denim',[(-115,-133),(115,-133),(115,133),(-115,133)],2991,3001,'z',2);block('denim',4,0,3040,190,236,80,16,4)
    for s in (-1,1):bolt((-80,s*104,3001),Z,16,9);bolt((100,s*104,3001),Z,16,9)
    words('SHADETREE',0,-124.2,2660,29,'ivory',0,1,186);words('9000 LB',0,-124.2,2604,34,'ivory',0,1)
    moved(lambda:words('SHADETREE',0,0,0,92,'ivory',0,1.2),Matrix.Translation((102.4,0,1900))@Matrix.Rotation(pi/2,4,'Z')@Matrix.Rotation(-pi/2,4,'Y'))
    # warning stripes on both lips that face the car
    for s in (-1,1):
        for i in range(9):
            z=70+i*66;prism('paper' if i%2==0 else 'rubber',[(-102.6,z),(-102.6,z+66),(-101.8,z+66),(-101.8,z)],s*67,s*123,'y')
            m='paper' if i%2==0 else 'rubber';prism(m,[(-101,z),(-40,z),(-40,z+66),(-101,z+66)],s*123.6,s*124.6,'y')
    # control box: up, lock, down on the approach side
    block('satin111',0,-130,1198,150,14,350,4,3);block('dark',0,-154,1198,138,60,330,10,4)
    for z,m,t in ((1300,'blue','UP'),(1200,'paper','LOCK'),(1100,'red','DOWN')):
        turn('nickel',(0,-183.5,z),[(0,36),(-4,36),(-7,33),(-7,30)],Y,40);turn('rubber',(0,-184,z),[(0,30),(-10,30),(-12,28)],Y,36);turn(m,(0,-194,z),[(0,27),(-22,27),(-27,24),(-30,16),(-31,.1)],Y,36)
        words(t,0,-184.2,z-45,10,'ivory',0,.6)
    for x in (-58,58):
        for z in (1044,1352):turn('zinc',(x,-184,z),[(0,5),(-2,4.4)],Y,14)
    turn('zinc',(46,-150,1362),[(0,17),(12,17),(13,14)],Z,6);limb([(46,-150,1370),(46,-150,1430),(46,-142,1500),(46,-140,2700),(46,-132,2790),(46,-112,2830)],[10]*6,'rubber',14)
    for z in (1560,1900,2240,2580):block('zinc',46,-131,z,40,14,16,3)
    out('u5post')
    def reach(s,mid,end):
        # clevis, pin with its arm lock gear, three piece telescoping arm, screw pad
        p=V((-180,s*197,0));m,e=V(mid),V(end);d=(m-p).normalized();n=V((-d.y,d.x,0))
        for z in (62,160):prism('dark',[(-132,s*150),(-132,s*232),(-206,s*238),(-232,s*214),(-228,s*176),(-200,s*150)][::s],z,z+14,'z',1)
        turn('zinc',p+Z*50,[(0,24),(128,24),(130,30),(142,30),(144,26)],Z,30);turn('nickel',p+Z*194,[(0,14),(6,14),(7,11)],Z,6)
        knurl(p+Z*174,Z,50,9,'ash',22,4)
        turn('paper',p+Z*78,[(0,50),(1,52),(79,52),(80,50)],Z,40)
        a=p+d*30+Z*112;bar('paper',a,m+Z*112,104,76,10,Z,'dark');bar('paper',p+d*46+Z*70,p+d*(m-p).length*.62+Z*70,40,12,2)
        turn('red',m-d*44+Z*150,[(0,8),(16,8),(18,13),(26,13),(28,10)],Z,18)
        bar('dark',m-d*60+Z*112,e+d*18+Z*112,80,54,8,Z);
        for i in range(4):
            q=e-d*(70+i*46)+Z*139;turn('rubber',q,[(0,7),(.3,7)],Z,16)
        q=V((e.x,e.y,0));turn('dark',q+Z*84,[(0,40),(2,42),(56,42),(58,40)],Z,32)
        turn('zinc',q+Z*140,[v for i in range(8) for v in ((i*5,26),(i*5+2.5,29))]+[(40,26)],Z,24)
        turn('dark',q+Z*176,[(0,34),(4,60),(12,66),(14,66)],Z,40);turn('rubber',q+Z*188,[(0,68),(28,68),(31,65),(31,.1)],Z,40)
        for i in range(-2,3):
            w=sqrt(58**2-(i*22)**2);block('rubber',q.x+i*22,q.y,220,9,2*w,3.4,1,1)
    def carriage():
        prism('blue',[(-197,-134),(-191,-140),(-125,-140),(-119,-134),(-119,134),(-125,140),(-191,140),(-197,134)],53,533,'z',1.6)
        block('dark',-104,0,293,34,116,440,3)
        for z in (90,496):
            for y in (-46,46):turn('satin111',(-90,y,z),[(-12,15),(12,15)],X,20)
        moved(lambda:words('9000 LB',0,0,0,38,'ivory'),Matrix.Translation((-197.3,0,420))@Matrix.Rotation(-pi/2,4,'Z'))
        for y in (-104,104):
            for z in (330,480):moved(lambda:bolt((0,0,0),Z,17,9),Matrix.Translation((-197,y,z))@Matrix.Rotation(-pi/2,4,'Y'))
        block('dark',-168,0,124,72,170,120,6)
    carriage()
    for s in (-1,1):reach(s,(-622,s*574,0),(-878,s*807.5,0))
    out('u5arms');carriage()
    for s in (-1,1):reach(s,(-180,s*655,0),(-180,s*890,0))
    out('u5fold')

@part
def transmission():
    def head(z0,w,l,ear):
        # tilting saddle plate, padded rails and a hold down chain
        prism('dark',[(-w,-l),(w,-l),(w,l),(-w,l)],z0,z0+9,'z',1.4)
        for s in (-1,1):
            bar('dark',(-w+20,s*l*.55,z0-6),(w-20,s*l*.55,z0-6),26,12,2)
            bar('paper',(s*(w-19),-l,z0+9+ear/2),(s*(w-19),l,z0+9+ear/2),30,ear,5);bar('rubber',(s*(w-19),-l+8,z0+9+ear),(s*(w-19),l-8,z0+9+ear),22,4,1.6)
            for y in (-l+26,l-26):bolt((s*(w-46),y,z0+9),Z,11,6)
        block('dark',0,0,z0-14,74,90,24,6)
    def column(k,reachx,reachy,wheel_,rtop,base,top,ramtop,rad):
        for sx in (-1,1):
            for sy in (-1,1):
                e=V((sx*reachx,sy*reachy,base));bar('paper',(sx*rad*.7,sy*rad*.66,base+12),e+V((sx*8,sy*8,-4)),44,34,6);caster(e.x,e.y,0,base-20,wheel_,24,atan2(sy,sx))
        turn('paper',(0,0,base-14),[(0,rad+6),(4,rad+12),(20,rad+12),(26,rad+2),(34,rad),(top-base-6,rad),(top-base,rad+3),(top-base+8,rad+3)],Z,44)
        turn('dark',(0,0,top-8),[(0,rad+5),(3,rad+8),(26,rad+8),(30,rad+3),(34,rtop+6),(38,rtop+4)],Z,44)
    column(0,250,250,31,41,92,758,1030,60);turn('chrome',(0,0,786),[(0,39),(226,39)],Z,40);head(1056,137,140,38)
    # pump on the side of the column with its lever, foot pedal
    block('dark',62,0,664,60,54,70,9,3);bar('dark',(86,0,690),(160,0,826),20,24,5,Y);rod('zinc',(160,-20,826),(160,20,826),8);turn('red',(165,0,820),[(0,14),(3,17),(124,17),(130,14),(131,.1)],Z,26)
    bar('zinc',(50,0,136),(150,0,130),24,10,3);block('rubber',158,0,138,62,70,14,4)
    turn('dark',(0,-62,560),[(0,9),(-14,9)],Y,20);turn('red',(0,-76,560),[(0,18),(-9,18),(-11,15)],Y,24);words('SHADETREE',0,-61.6,420,13,'dark',0,2.4,70)
    out('u5transJack')
    column(1,229,212,24,36,70,214,240,62);head(238,120,129,30)
    block('dark',68,0,142,54,54,60,8,3);bar('dark',(86,0,150),(160,0,226),18,20,4,Y);turn('red',(161,0,222),[(0,12),(3,16),(66,16),(71,13),(72,.1)],Z,26)
    out('u5lowJack')
    for key,low in (('u5cradle',-842),('u5lowCradle',-295)):
        turn('chrome',(0,0,low),[(0,26),(2,28),(-low-62,28)],Z,36);head(-20,165,147,38);out(key)

@part
def creeper():
    for s in (-1,1):
        x=188*s;rod('red',(x,-428,66),(x,428,66),14,24)
        for y in (-390,0,390):caster(x,y,0,56,20,17,.7*s+y*.002,'zinc',8)
        for e in (-1,1):limb([(x,e*420,66),(x-s*6,e*434,66),(x-s*26,e*439,66),(x-s*60,e*440,66)],[14]*4,'red',18)
    for e in (-1,1):rod('red',(-140,e*440,66),(140,e*440,66),14,24)
    for y in (-250,0,250):bar('red',(-180,y,70),(180,y,70),30,12,3)
    block('oak',0,-4,84,330,862,12,3)
    # stitched vinyl pads with a seam between each, raised head rest
    for i in range(4):
        y=-353+i*157;block('dark',0,y,101,322,153,26,10,5)
        for s in (-1,1):bead([(s*150,y-66,113.6),(s*150,y+66,113.6)],1,'ash')
    block('oxblood',0,340,128,312,180,72,20,6);bead([(-140,262,150),(-146,340,160),(-140,418,150)],1,'ash');bead([(140,262,150),(146,340,160),(140,418,150)],1,'ash')
    words('SHADETREE',0,250-.4,128,17,'ivory')
    for s in (-1,1):
        for y in (-400,-200,200):turn('zinc',(s*160,y,90),[(0,5),(2,4)],Z,14)
    out('u5creeper160')

@part
def engine_stand():
    f=-1180
    for s in (-1,1):
        bar('blue',(s*340,-500,-1005),(s*340,515,-1005),68,70,6,Z,'dark')
        for y in (-455,445):caster(s*340,y,f,-1040,43,30,.5*s+(.4 if y<0 else 0))
        bar('blue',(s*290,-420,-968),(s*46,-432,-640),44,44,5,Y)
        prism('blue',[(s*306,-376),(s*306,-240),(s*180,-376)][::s],-976,-970,'z')
    bar('blue',(-310,-420,-1005),(310,-420,-1005),78,72,6)
    # mast stands on the cross member and carries the head tube
    bar('blue',(0,-435,-972),(0,-435,-216),96,96,7,Y,'dark')
    for s in (-1,1):prism('blue',[(s*48,-969),(s*150,-969),(s*48,-850)][::s],-441,-429,'y')
    for s in (-1,1):bead([(s*50,-486,-968),(s*50,-384,-968)],3,'blue')
    turn('satin111',(0,-600,-340),[(0,66),(2,69),(250,69),(254,66)],Y,48);turn('blue',(0,-486,-340),[(0,70),(2,77),(100,77),(102,70)],Y,48)
    turn('dark',(0,-352,-340),[(0,70),(2,96),(16,98),(18,96)],Y,48)
    # four adjustable arms with sleeves, bolts to the bell housing
    for x,z in ((-170,-470),(170,-470),(-170,-240),(170,-240)):
        c=V((0,-346,-340));e=V((x,-346,z));d=(e-c).normalized();bar('dark',c+d*60,e+d*20,34,14,3,Y);bolt(c+d*76+Y*7,Y,17,9)
        turn('zinc',e-Y*66,[(0,18),(1,19),(134,19),(135,18)],Y,28);turn('nickel',e+Y*60,[(0,9),(10,9)],Y,18);hexbolt(e-Y*66,-Y,19,10,'zinc',True,False)
    # index plate, turning bar with grips, lock pin
    turn('dark',(0,-600,-340),[(0,60),(-4,60),(-6,58),(-50,37),(-56,34)],Y,40)
    for i in range(8):turn('rubber',(52*cos(i*pi/4),-600.2,-340+52*sin(i*pi/4)),[(0,5),(-4.2,5)],Y,14)
    rod('chrome',(-255,-630,-340),(255,-630,-340),13,24)
    for s in (-1,1):turn('rubber',(s*170,-630,-340),[(0,13.4),(s*3,19)]+[q for i in range(6) for q in ((s*(8+i*18),19),(s*(10+i*18),21.6),(s*(20+i*18),21.6),(s*(22+i*18),19))]+[(s*118,19),(s*120,.1)],X,24)
    turn('zinc',(0,-500,-262),[(0,8),(28,8)],Z,18);turn('red',(0,-500,-234),[(0,12),(4,14),(14,14),(18,11),(19,.1)],Z,22)
    words('SHADETREE',0,-456.4,-1005,20,'ivory',0,3);words('1250 LB',0,-483.4,-700,17,'ivory')
    out('engineStand')

@part
def crane():
    f=-1480
    for s in (-1,1):
        x=s*420;bar('red',(x,-456,-1302),(x,1076,-1302),74,74,6,Z,'dark')
        for y in (-410,1010):caster(x,y,f,-1340,43,30,.4*s+(.5 if y>0 else 0))
        bar('red',(s*372,880,-1262),(s*44,880,-600),48,48,5,Y);prism('brass',[(s*420-41,-464),(s*420+41,-464),(s*420+41,-404),(s*420-41,-404)],-1342,-1262,'z',2)
        prism('red',[(s*383,820),(s*383,690),(s*250,820)][::-s],-1272,-1264,'z')
        rod('zinc',(x-44,900,-1302),(x+44,900,-1302),11,6)
    bar('red',(-384,880,-1301),(384,880,-1301),118,78,6)
    # mast stands on the cross member and forks around the boom pivot
    bar('red',(0,880,-1264),(0,880,560),114,128,8,Y,'dark')
    for s in (-1,1):
        prism('red',[(816,470),(944,470),(944,640),(920,704),(850,704),(816,640)],s*68,s*78,'x',1);turn('zinc',(s*78,882,650),[(0,24),(s*4,24),(s*6,20)],X,6)
        prism('red',[(s*57,-1262),(s*190,-1262),(s*57,-1090)][::s],874,886,'y')
    rod('nickel',(-80,882,650),(80,882,650),16)
    # boom, sliding extension with load holes and safety hook
    bar('red',(0,960,648),(0,214,648),132,114,8,Z,'dark');bar('dark',(0,300,632),(0,-54,632),94,84,6,Z,'rubber')
    for y in (260,390,520,650):
        for s in (-1,1):turn('zinc',(s*66,y,620),[(0,14),(s*8,14),(s*10,11)],X,6)
    for s in (-1,1):
        for i,t in enumerate(('1/2 TON','1 TON','1 1/2','2 TON')):moved(lambda:letters(t,0,0,0,13,'ivory',False,1),Matrix.Translation((s*66.4,260+i*130,668))@Matrix.Rotation(s*pi/2,4,'Z'))
        for y in (60,150,220):turn('rubber',(s*47,y,632),[(0,9),(s*.4,9)],X,18)
        moved(lambda:letters('SHADETREE',0,0,0,30,'ivory',False,1.2),Matrix.Translation((s*57.6,880,-120))@Matrix.Rotation(s*pi/2,4,'Z')@Matrix.Rotation(-pi/2,4,'Y'))
    block('zinc',0,0,586,30,44,26,5);turn('zinc',(0,0,575),[(0,14),(-16,14),(-24,20),(-40,20),(-46,13)],Z,24)
    limb([(0,0,532),(0,-4,516),(0,22,500),(0,27,476),(0,8,458),(0,-16,464),(0,-25,484)],[11,11,11.5,12,11.5,9,6],'brass',16);limb([(0,16,526),(0,-8,512),(0,-24,492)],[3,3,3],'zinc',8)
    # long ram between mast bracket and boom, pump lever with grip
    a,b=V((0,770,-900)),V((0,600,40));d=(b-a).normalized();block('red',0,800,-905,70,64,84,6);rod('zinc',(-46,770,-900),(46,770,-900),12)
    turn('dark',a,[(-6,40),(0,50),(90,50),(94,42),(940,42),(944,50),(956,50),(960,44)],d,40);c=V((0,489,560));turn('chrome',a+d*950,[(0,26),((c-a).length-960,26)],(c-b).normalized(),32)
    block('red',0,489,580,60,70,36,6);rod('zinc',(-44,489,560),(44,489,560),12)
    block('dark',0,714,-800,72,74,110,9,3);g=V((30,760,-780));h=V((280,1240,-140));e=(h-g).normalized();L=(h-g).length
    turn('red',g,[(0,13),(L-150,13)],e,24);turn('rubber',g+e*(L-160),[(0,13),(3,19)]+[q for i in range(8) for q in ((8+i*18,19),(10+i*18,21),(20+i*18,21),(22+i*18,19))]+[(156,19),(160,14),(161,.1)],e,24)
    turn('red',(38,714,-800),[(0,9),(10,9),(12,15),(20,15),(22,12)],X,20)
    out('shopCrane')

def links(a,b,pitch=30,wire=4.2,mats=('zinc','satin111')):
    """Welded chain, every other link turned a quarter."""
    a,b=V(a),V(b);v=b-a;n=max(2,round(v.length/pitch));w=v.normalized();t=(w.cross(Y) if abs(w.y)<.9 else w.cross(X)).normalized();k=v.length/n
    for i in range(n):
        q=a+v*((i+.5)/n);s=t if i%2 else w.cross(t);P=[q+w*((k*.5+wire*.9-wire*2.1)*(1 if sin(j*pi/6)>0 else -1 if j%6 else 0)+wire*2.1*sin(j*pi/6))+s*(wire*2.1*cos(j*pi/6)) for j in range(12)]
        loops=[]
        for j in range(12):
            d=(P[(j+1)%12]-P[j-1]).normalized();o=d.cross(w.cross(s)).normalized();u=d.cross(o);loops.append([P[j]+(o*cos(x)+u*sin(x))*wire for x in around(6)])
        loft(mats[i%2],loops,wrap=True)
def shackle(p,mat='zinc'):
    p=V(p);limb([p+V((-15,0,-6)),p+V((-16,0,12)),p+V((0,0,28)),p+V((16,0,12)),p+V((15,0,-6))],[5,5,5.4,5,5],mat,12);rod('zinc',p+V((-24,0,-8)),p+V((24,0,-8)),5.6,16);turn('zinc',p+V((21,0,-8)),[(0,9),(6,9)],X,6)
@part
def tackle():
    ring_=[V((26*cos(a),0,470+30*sin(a))) for a in around(24)]
    loft('zinc',[[p+(V((cos(a),0,sin(a)))*cos(t)+Y*sin(t))*7.5 for t in around(12)][::-1] for p,a in zip(ring_,around(24))],wrap=True)
    for s in (-1,1):
        for t in (-1,1):
            k=V((s*210,t*285,240));links((s*14,t*8,448),k,34,4.6);links(k,(s*210,t*285,-128),34,4.6)
            shackle((s*210,t*285,-146));block('brass',s*210,t*285,-172,40,34,36,5);bolt((s*210,t*285,-154),Z,17,8)
    out('liftChains')
    old=[(m,p,n) for m,p,n in before('sling140') if m in ('alloy','nickel')]
    # leveller: threaded screw in a boxed beam, spreader bars, lifting eye
    bar('red',(0,-88,550),(0,786,550),82,54,8,Z,'dark');rod('chrome',(0,-104,550),(0,-60,550),13)
    for i in range(9):
        for s in (-1,1):turn('rubber',(s*41,6+i*83,552),[(0,9),(s*.5,9)],X,18)
    for y in (40,685):block('oxblood',0,y,562,102,92,80,9,3);[bolt((s*51,y+q,574),(s,0,0),13,6) for s in (-1,1) for q in (-28,28)]
    block('oxblood',0,715,622,96,70,26,8);bar('oxblood',(0,697,612),(0,733,612),70,60,16,Z);turn('rubber',(0,696.6,622),[(0,13),(-.4,13)],Y,20)
    for s in (-1,1):bar('red',(s*235,-290,254),(s*235,290,254),46,38,7,Z,'dark')
    for s in (-1,1):
        for t in (-1,1):
            shackle((s*235,t*277,244));block('brass',s*215,t*253,-140,48,34,52,6);turn('zinc',(s*215,t*253,-146),[(0,17),(30,17),(31,14)],Z,6)
    limb([(0,-46,520),(0,-44,496),(0,0,486),(0,44,496),(0,46,520)],[8]*5,'brass',14)
    export('sling140',road=False,join=keep(old))

@part
def gantry():
    # bridge: rolled I section, end trucks with flanged wheels, load rating both sides
    I=[(-65,2912),(65,2912),(65,2922),(16,2932),(8,2942),(8,3062),(16,3072),(65,3082),(65,3092),(-65,3092),(-65,3082),(-16,3072),(-8,3062),(-8,2942),(-16,2932),(-65,2922)]
    prism('red',I,-905,4515,'x')
    for x in (-810,4420):
        bar('slate',(x,-244,2942),(x,244,2942),212,76,8,Z,'dark');block('red',x,0,3000,150,150,60,5)
        for s in (-1,1):
            y=s*178
            for q in (-1,1):prism('slate',[(y-46,2978),(y+46,2978),(y+30,3104),(y-30,3104)],x+q*92,x+q*102,'x',1);turn('zinc',(x+q*102,y,3074),[(0,17),(q*8,17),(q*10,13)],X,6)
            turn('ash',(x-86,y,3074),[(0,40),(0,58),(9,59),(13,50),(159,50),(163,59),(172,58),(172,40)],X,40)
            block('rubber',x,s*245,2942,90,16,50,6)
        for q in (-1,1):
            for s in (-1,1):bolt((x+q*50,s*50,3030),Z,19,10)
    def plate(yaw,sy):
        for i in range(17):
            x=190+i*240
            if abs(x-1800)<840:continue
            prism('paper',[(x-60,2952),(x-10,2952),(x+60,3052),(x+10,3052)],sy*8.4,sy*9.4,'y')
        prism('dark',[(1020,2946),(2580,2946),(2580,3058),(1020,3058)],sy*8.2,sy*22,'y',2)
        words('ALDER',1430 if yaw==0 else 2170,sy*22.2,3002,84,'ivory',yaw,2);words('1000 LB',2130 if yaw==0 else 1470,sy*22.2,3002,84,'ivory',yaw,2)
    plate(0,-1);plate(pi,1);out('bridge140')
    # electric chain hoist: ribbed motor one side, gear case the other
    block('red',0,0,2819,250,214,178,16,4);block('dark',0,-112,2812,150,20,96,6,3);words('ALDER HOIST',0,-122.2,2826,13,'ivory');words('1000 LB',0,-122.2,2800,17,'paper')
    turn('dark',(124,0,2811),[(0,86)]+[q for i in range(9) for q in ((6+i*13,86),(7+i*13,96),(11+i*13,96),(12+i*13,86))]+[(126,84),(134,70),(138,44),(138,.1)],X,48)
    turn('red',(-124,0,2811),[(0,88),(-60,88),(-70,82),(-112,62),(-134,58),(-138,50),(-138,.1)],X,48)
    for i in range(6):
        a=i*pi/3;turn('zinc',(-184,78*cos(a),2811+78*sin(a)),[(0,8),(-8,8)],X,6)
    for s in (-1,1):
        prism('oxblood',[(-168,2880),(168,2880),(176,2990),(150,3012),(-150,3012),(-176,2990)],s*96,s*106,'y',1)
        for i in (-1,1):
            turn('ash',(i*115,s*70,2960),[(0,46),(s*18,48),(s*20,57),(s*25,57),(s*26,44)],Y,36);turn('zinc',(i*115,s*106,2960),[(0,19),(s*12,19),(s*14,15)],Y,6)
        rod('zinc',(0,-118,2900),(0,118,2900),12) if s>0 else None
    block('rubber',0,0,2712,150,140,60,14,4)
    out('trolley140')
    # pendant: moulded handset, two guarded buttons. Beams and hangers stay.
    old=[]
    for m,p,n in before('rails140'):
        c=p.mean(1);k=~((c[:,0]>2640)&(c[:,0]<2820)&(c[:,1]>3790)&(c[:,1]<3990)&(c[:,2]<1500)&(p.max(1)[:,2]<1600))
        old.append((m,p[k],n[k]))
    x,y=2730,3890;block('red',x,y,1192,122,92,392,22,5);block('oxblood',x,y-30,1192,100,40,330,14,4)
    for z,m,t in ((1271,'ivory','UP'),(1109,'paper','DOWN')):
        turn('rubber',(x,y-49,z),[(0,46),(-8,46),(-12,43),(-12,38)],Y,40);turn(m,(x,y-58,z),[(0,36),(-16,36),(-20,32),(-22,.1)],Y,40);words(t,x,y-80.3,z,17,'dark',0,1)
    block('ivory',x,y-49.6,1190,76,2,22,.6);words('HOIST',x,y-50.8,1190,12,'dark')
    for q in (-46,46):
        for z in (1012,1372):turn('zinc',(x+q,y-45,z),[(0,5),(-3,4.4)],Y,14)
    turn('rubber',(x,y,1384),[(0,26),(6,25)]+[v for i in range(6) for v in ((10+i*14,17),(13+i*14,20),(18+i*14,20),(21+i*14,17))]+[(110,14.4)],Z,24)
    export('rails140',road=False,join=keep(old))

@part
def recovery():
    # Deck winch: channel base, grooved drum with real wraps, gear case and motor, rollers
    prism('ash',[(-235,-130),(235,-130),(235,130),(-235,130)],0,10,'z',1.4)
    for s in (-1,1):bar('ash',(-235,s*121,25),(235,s*121,25),18,30,3);[bolt((q,s*92,10),Z,17,9) for q in (-205,-60,60,205)]
    for x in (-150,150):prism('red',[(-106,10),(106,10),(106,120),(70,216),(36,234),(-36,234),(-70,216),(-106,120)],x-9,x+9,'x',1.4)
    turn('ash',(-140,0,135),[(0,40),(0,98),(5,100),(9,98),(10,76),(270,76),(271,98),(275,100),(280,98),(280,40)],X,48)
    P=[V((-124+248*i/(13*16),80.5*cos(i*tau/16),135+80.5*sin(i*tau/16))) for i in range(13*16+1)];loft('nickel',circular(P,[9.2]*len(P),7))
    turn('red',(159,0,135),[(-4,60),(0,60),(6,52),(8,30),(9,.1)],X,36);turn('red',(-159,0,150),[(0,72),(-20,72),(-24,68)],X,40)
    turn('dark',(-183,0,150),[(0,60)]+[q for i in range(5) for q in ((-6-i*12,60),(-7-i*12,68),(-11-i*12,68),(-12-i*12,60))]+[(-70,58),(-77,44),(-77,.1)],X,40)
    block('dark',-215,0,222,70,66,26,7,3);turn('brass',(-228,-18,234),[(0,7),(8,7)],Z,6);turn('brass',(-202,-18,234),[(0,7),(8,7)],Z,6)
    limb([(-159,40,212),(-166,62,238),(-170,70,262)],[7,6.5,6],'zinc',12);ball((-171,72,266),12,'red',10)
    for z in (92,160):rod('chrome',(-118,-116,z),(118,-116,z),16,28)
    for s in (-1,1):rod('chrome',(s*112,-116,74),(s*112,-116,178),14,24);block('ash',s*112,-116,66,44,44,14,4);block('ash',s*112,-116,186,44,44,14,4)
    out('winch390')
    # moulded wheel chock: ribbed faces, rubber foot, pull handle
    o=[(-92,31),(92,31),(88,48),(40,132),(30,139),(-30,139),(-40,132),(-88,48)]
    prism('tool160',o,-110,110,'x',4)
    for s in (-1,1):
        for i in range(6):
            t=.08+i*.16;a=V((0,s*88,48)).lerp(V((0,s*40,132)),t);bar('tool160',a+X*-100,a+X*100,9,7,2,V((0,s*.868,.496)))
        prism('dark',[(-50,46),(50,46),(26,112),(-26,112)],s*110.2,s*111.6,'x',.5);turn('rubber',(s*111,0,84),[(0,20),(s*3,20),(s*4,17)],X,28)
    prism('rubber',[(-119,-95),(119,-95),(119,95),(-119,95)],11,31,'z',3)
    for i in range(9):block('rubber',0,-80+i*20,10,226,9,5,1.4,1)
    out('chock390')
    # ratchet binder: side plates, toothed spool with webbing, folding handle
    prism('ash',[(-64,-108),(64,-108),(64,108),(-64,108)],2,12,'z',2)
    for s in (-1,1):
        for y in (-86,86):bolt((s*46,y,12),Z,15,8)
        prism('zinc',[(-80,12),(70,12),(78,40),(46,92),(18,100),(-8,92),(-60,52),(-84,34)],s*36,s*41,'x',.8)
        A=around(32);turn('zinc',(s*43,16,72),[(0,18),(s*4,18)],X,24)
        prism('satin111',[(16+(26 if i%2 else 21)*cos(a),72+(26 if i%2 else 21)*sin(a)) for i,a in enumerate(A)],s*42,s*47,'x')
        prism('zinc',[(16-12,60),(28,60),(20,84),(-60,112),(-104,120),(-108,104),(-64,92)][::-1],s*49,s*53,'x',.8)
    turn('red',(-34,16,72),[(0,12),(2,24),(66,24),(68,12)],X,36);bar('red',(0,16,49),(0,104,26),48,3,.8)
    turn('red',(-56,-102,112),[(0,10),(3,14),(109,14),(112,10)],X,26);rod('zinc',(-56,16,72),(56,16,72),9)
    bar('zinc',(-34,-46,64),(34,-46,64),18,5,1)
    out('clamp390')
    # laminated wood cribbing, corners broken, spiked together, rubber cap
    for z,m,along in ((38,'wood',0),(102,'oak',1),(166,'wood',0)):
        for s in (-1,1):
            c=(0,s*79) if along==0 else (s*80,0);sz=(254,70) if along==0 else (70,248)
            block(m,c[0]+s*(1.5 if z>100 else -1),c[1],z,sz[0],sz[1],63.6,4,2)
            for q in (-1,1):turn('zinc',(q*80,s*79,z+31.8),[(0,5),(.6,4.4)],Z,12) if along==0 else None
    prism('rubber',[(-103,-102),(103,-102),(103,102),(-103,102)],198,215,'z',3)
    for i in range(9):block('rubber',0,-84+i*21,215,196,8,2.4,.8,1)
    out('r6crib')
