"""Gearboxes, bellhousing, clutch linkage and what bolts to them, 1.8.6.
../render143/runtime/python.exe gearbox186.py [part ...]
Drawn x right, y up, z to the rear, millimetres. docs/DriveModels186.md has the numbers."""
exec(open('drive186.py').read())
_hb=hexbolt
def hexbolt(p,axis,af=10,h=6,mat='zinc',washer=True,mark=False):_hb(p,axis,af,h,mat,False,mark)
EARS=[(sx*118,y) for sx in (-1,1) for y in (84,-84)]
def oval(w,top,bottom,r,n=7):
    """Case outline: straight sides at +-w, round top, rounder and narrower bottom."""
    P=[]
    for cx,cy,a0,rr in ((w-r,top-r,0,r),(-(w-r),top-r,90,r),(-(w*.80-r),bottom+r,180,r),(w*.80-r,bottom+r,270,r)):
        P+=[(cx+rr*cos(radians(a0+90*i/n)),cy+rr*sin(radians(a0+90*i/n))) for i in range(n+1)]
    return P
def grow(P,d):
    m=V((sum(p[0] for p in P)/len(P),sum(p[1] for p in P)/len(P)));o=[]
    for i,p in enumerate(P):
        t=(V(P[(i+1)%len(P)])-V(P[i-1])).normalized();o.append(V(p)+V((t.y,-t.x))*d)
    return [tuple(q) for q in o]
def bossed(mat,p,axis,r,h,hole):
    ring(mat,p,axis,h,r,hole,24)
def lever(mat,shaft,end,x,s,t=5,w=13):
    """Flat shift lever in the y-z plane on a shaft along x. s: side."""
    a,b=V((x,)+shaft),V((x,)+end);d=(b-a).normalized();n=X.cross(d)
    def b_():
        o=[]
        for c,r,f in ((a,w,1),(b,w*.62,-1)):
            for i in range(9):
                q=pi*i/8;o.append(c+n*r*cos(q)*f-d*r*sin(q)*f)
        prism('x',[(p.y,p.z) for p in o],x-t/2,x+t/2,'x',.6)
    machined(mat,b_,lambda:pin('x',b-X*20,b+X*20,4.6,14))
    turn('phosphate',(x+s*t/2,)+shaft,[(0,8.2),(6,8.2),(6.6,7.2)],X*s,6);pin('zinc',(x+s*(t/2+6),)+shaft,(x+s*(t/2+9),)+shaft,4,12)
def tail(mat,iron,z0,flange,trans=False,fins=0):
    """Extension housing from z0 to the seal at 290."""
    def b():
        prism('x',flange,z0,z0+11,'z')
        w=76 if not trans else 92
        turn('x',(0,-6 if not trans else 0,0),[(z0+2,w),(z0+34,w-4),(z0+90,62),(z0+140,52),(210,47),(262,44)],Z,48)
        turn('x',(0,0,0),[(150,46),(246,44),(262,46),(270,47),(289,47),(290,46)],Z,48)
        # mount pad with its ribs
        rbox('x',-62,62,190,258,-62,-40,8,0,'y');
        for x in (-50,0,50):prism('x',[(-60,196),(-60,252),(-20,258),(-20,120)][::-1],x-4,x+4,'x')
        # shifter bosses on the left, speedometer boss on the right
        for z in (105,165):turn('x',(-30,0,z),[(0,15),(29.4,13.6)],NX,24)
        limb([(-46,0,105),(-46,0,165)],[11,11]);turn('x',(20,-14,130),[(0,20),(40,17)],X,28)
        for a in range(3 if not trans else 6):
            t=(a-1)*.9+pi/2 if not trans else a*pi/3+.5;limb([(74*cos(t),74*sin(t)-4,z0+12),(54*cos(t),54*sin(t)-2,z0+120),(46*cos(t),46*sin(t),210)],[6,5,4],'x',8)
    def c():
        turn('x',(0,0,0),[(262,33.4),(300,33.4)],Z,40);pin('x',(0,0,150),(0,0,300),22,30)
        for x in (-46,46):pin('x',(x,-90,224),(x,-46,224),5.6,16)
        for z in (105,165):pin('x',(-90,0,z),(-44,0,z),4.8,14)
        pin('x',(90,-14,130),(40,-14,130),9.4,20);rbox('x',-90,90,170,280,-90,-62,3,0,'y');box('x',-90,-60,-30,30,80,190);box('x',60,90,-44,20,100,160)
    def tint(q,n):
        if n.y<-.97 and abs(q.y+62)<.6 or n.x<-.97 and abs(q.x+60)<.6 or n.x>.97 and abs(q.x-60)<.6:return 'aluminium111'
        if hypot(q.x,q.y)<33.8 and q.z>140 and n.x*q.x+n.y*q.y<0:return 'aluminium111' if q.z>262 else 'phosphate'
        if n.z>.97 and q.z>289:return 'aluminium111'
    casting(mat,b,c,voxel=2.3,soft=4,tris=3300,paint=tint)
    seal(272)
def seal(z):
    turn('zinc',(0,0,z),[(0,31),(0,33.3),(16,33.3),(18,37),(21,37),(21.6,36),(21.6,28),(20,24),(18.6,24),(18.6,31)],Z,48,True)
    turn('rubber',(0,0,z),[(20.6,28.4),(20,22),(16,18.6),(12,19.4),(8,19.2),(6,24),(16,30)],Z,40,True)
def seal_part():
    seal(-18);export('tailSeal186',road=False)
def inputshaft():
    ring('aluminium111',(0,0,-303.2),NZ,5.6,114,54,72)                   # register for the housing bore
    turn('ash',(0,0,-303),[(0,56),(7,56),(9,54),(12,30),(20,21),(24,17.6),(97,16.6),(97,13.2),(0,13.2)],NZ,48,True)
    for a in around(4,.785):hexbolt((44*cos(a),44*sin(a),-311.4),NZ,12.7,5.6,'zinc')
    turn('satin111',(0,0,0),[(-396,13),(-424,13),(-426,11.4),(-500,11.4),(-502,11),(-504,7.6),(-529,7.6),(-530.5,6.6)][::-1],Z,30)
    for a in around(10):loft('satin111',[[polar(r,a+q,z) for r,q in ((11,-.19),(13.1,-.13),(13.1,.13),(11,.19))] for z in (-499,-428)])
@part
def manual():
    for kind in (1,2,3):
        body={1:'ash',2:'alloy',3:'alloy'}[kind];O=oval(84,92,-150,46)
        z1=-49;L=dict(sh=-160.,)
        def shell():
            prism('x',O,-303,z1,'z')
            # square front flange: ears top and bottom with their webs
            prism('x',[(-134,72),(-132,94),(-120,101),(-96,101),(-60,96),(60,96),(96,101),(120,101),(132,94),(134,72),(100,20),(100,-20),(134,-72),(132,-94),(120,-101),(98,-101),(72,-116),(-72,-116),(-98,-101),(-120,-101),(-132,-94),(-134,-72),(-100,-20),(-100,20)][::-1],-303,-287,'z')
            for x,y in EARS:
                turn('x',(x,y,-303),[(0,17),(16,17)],Z,24);s=1 if x>0 else -1;limb([(x-s*8,y*.9,-286),(s*84,y*.78,-262),(s*78,y*.72,-236)],[10,9,6],'x',10)
            prism('x',grow(O,7),z1-13,z1,'z')
            for z in (-245,-190,-135,-80) if kind==1 else (-262,-232,-202,-172,-142,-112,-82):
                g=grow(O,2.6 if kind==1 else 4.5);prism('x',g,z-2.6,z+2.6,'z')
            if kind>1:
                for y in (50,10,-30,-70):limb([(84,y,-280),(84,y,-60)],[5,5],'x',8)
            # drain and filler bosses, side cover land
            turn('x',(0,-140,-120),[(0,17),(15,15)],NY,24);turn('x',(76,-62,-150),[(0,17),(14,15)],X,24)
            prism('x',cover_o(6),-76,-90,'x')
        def cover_o(d=0):
            P=[(66,-88),(66,-250),(52,-264),(-56,-264)]+[(-56-42*sin(radians(a)),-170-94*cos(radians(a))) for a in range(12,180,12)]+[(-56,-76),(52,-76)]
            return grow(P,-d)
        def cut():
            box('x',-200,200,-200,-0,0,1) if False else None
            box('x',-120,-90,-180,120,-284,-62)
            for x,y in EARS:pin('x',(x,y,-320),(x,y,-270),6.8,18);turn('x',(x,y,-287),[(0,14.6),(40,14.6)],Z,24)
            box('x',-200,200,-200,200,-330,-303)
        machined('x',lambda:casting(body,shell,None,voxel=2.6,soft=3,tris=5200),cut,lambda q,n:'aluminium111' if n.z<-.95 and q.z<-302 or n.z>.95 and abs(q.z+287)<.5 or n.x<-.97 and abs(q.x+90)<.5 or hypot(abs(q.x)-118,abs(q.y)-84)<7 and abs(n.z)<.3 else body)
        # side cover, nine bolts, fork domes, two levers
        g=cover_o();prism('kraft',grow(g,-.5),-90,-91,'x')
        def cv():
            prism('x',g,-91,-97,'x')
            limb([(-93,-10,-242),(-93,-10,-104)],[25,25],'x',16,1);limb([(-94,34,-206),(-94,-66,-206)],[16,14]);limb([(-94,34,-134),(-94,-66,-134)],[16,14])
            for z in (-206,-134):turn('x',(-94,-10,z),[(0,19),(18,16)],NX,28)
        casting('alloy',cv,lambda:box('x',-91,-40,-200,200,-400,0),voxel=1.9,soft=3,tris=1900)
        B=[(56,-98),(58,-170),(56,-242),(8,-255),(-52,-252),(-88,-206),(-88,-134),(-52,-86),(8,-85)]
        for y,z in B:turn('alloy',(-94,y,z),[(0,9),(3.4,8.6)],NX,18);hexbolt((-97.4,y,z),NX,12.7,5.4,'zinc')
        for z in (-206,-134):pin('satin111',(-110,-10,z),(-117,-10,z),8,18)
        lever('zinc',(-10,-206),(52,-206),-119,-1);lever('zinc',(-10,-134),(-70,-134),-119,-1)
        # middle plate and tail
        prism('kraft',grow(O,6.5),z1,z1+1,'z');prism('ash' if kind==1 else 'aluminium111',grow(O,7.5),z1+1,-35,'z',.8);prism('kraft',grow(O,6.5),-35,-34,'z')
        tail('alloy' if kind>1 else 'alloy',None,-34,grow(O,7),False)
        for x,y in ((-62,86),(62,86),(92,-10),(66,-128),(-66,-128)):turn('alloy',(x,y,-26),[(0,12),(6,11)],Z,18);hexbolt((x,y,-20),Z,14.3,6.4,'zinc')
        # reverse lever
        turn('alloy',(-60,-48,18),[(0,22),(27,17)],NX,26);pin('satin111',(-87,-48,18),(-95,-48,18),8,18);lever('zinc',(-48,18),(8,18),-97,-1)
        # plugs: square head filler on the right, hex drain below, tag on the case bolt
        turn('brass',(90,-62,-150),[(0,11),(3,11)],X,6);box('brass',93,99,-67,-57,-155,-145);turn('brass',(0,-155,-120),[(0,11),(6,11),(7,9.6)],NY,6)
        inputshaft()
        turn('ash',(0,0,150),[(0,15.6),(126,15.6),(127,14.6)],Z,30)
        for a in around(27):loft('satin111',[[polar(r,a+q,z) for r,q in ((15,-.07),(16.6,-.045),(16.6,.045),(15,.07))] for z in (170,274)])
        if kind==2:
            hexbolt((-58,20,-20),Z,12,6,'zinc');box('ivory',-30,30,92.4,94.2,-220,-180,.3)
        if kind==3:
            box('oxblood',-34,34,96,98,-230,-190,.4);turn('chrome',(0,97,-90),[(0,6),(14,6),(15,8),(22,8),(24,5)],Y,18)
        export(f'u5gearbox{kind}',road=False)
PANS=[]
def autocase(kind):
    main='alloy';low='ash' if kind!=5 else 'alloy'
    F=[(-134,72),(-132,95),(-118,102),(-92,100),(-60,122),(0,130),(60,122),(92,100),(118,102),(132,95),(134,72),(128,30),(130,0),(128,-30),(134,-72),(132,-95),(118,-101),(96,-101),(80,-114),(-80,-114),(-96,-101),(-118,-101),(-132,-95),(-134,-72),(-128,-30),(-130,0),(-128,30)][::-1]
    def shell():
        prism('x',F,-302,-286,'z')
        for x,y in EARS:turn('x',(x,y,-302),[(0,17),(15,17)],Z,24)
        # flares to the front like the nose of a bell, waisted behind it
        turn('x',(0,0,0),[(-300,127),(-286,126),(-262,117),(-226,108),(-180,104),(-60,102),(-8,102),(4,106),(16,106)],Z,64)
        # skirt down to the pan
        rbox('x',-126,126,-240,88,-128,-60,14,0,'y')
        rbox('x',-143,143,-245,91,-128,-114,12,0,'y')
        for z in (-214,-160,-106,-52,2,56):
            for s in (-1,1):limb([(s*134,-118,z),(s*124,-78,z),(s*104,-30,z)],[6,6,4],'x',8)
        for a in (20,55,90,125,160):
            t=radians(a);limb([(122*cos(t),122*sin(t),-284),(108*cos(t),108*sin(t),-226),(104*cos(t),104*sin(t),4)],[5,4.4,4.4],'x',8)
        # band adjuster boss left, servo cover land right, lever boss left, cooler bosses right
        turn('x',(-84,40,-196),[(0,17),(30,15)],NX,24);turn('x',(70,-34,-108),[(0,46),(46,44)],X,36);turn('x',(-84,-52,-66),[(0,22),(34,19)],NX,28)
        for z in (-180,-40):turn('x',(84,-44,z),[(0,15),(28,13.6)],X,20)
        turn('x',(86,24,-248),[(0,18),(34,16)],V((1,.35,0)).normalized(),24);turn('x',(70,-40,40),[(0,20),(8,20)],Z,20)
    def cut():
        box('x',-300,300,-300,300,-330,-302)
        turn('x',(0,0,0),[(-320,91),(-60,91),(-50,60),(-40,30)],Z,64)
        rbox('x',-108,108,-220,68,-160,-74,10,0,'y');rbox('x',-66,66,-220,-20,-100,-40,10,0,'y')
        for x,y in EARS:pin('x',(x,y,-320),(x,y,-270),6.8,18);turn('x',(x,y,-286.6),[(0,14.4),(24,14.4)],Z,24)
        for a in around(6):pin('x',(100*cos(a),100*sin(a),-320),(100*cos(a),100*sin(a),-272),4.4,12)
        for x,z in PANS:pin('x',(x,-140,-77-z),(x,-116,-77-z),4,12)
        box('x',-200,200,-150,-128,-300,120);box('x',112,160,-60,-30,-200,-20);turn('x',(0,0,0),[(16,140),(30,140)],Z,8);pin('x',(0,0,-60),(0,0,60),22,24)
    def tint(q,n):
        r=hypot(q.x,q.y)
        if n.z<-.95 and q.z<-301 or n.y<-.97 and q.y<-127 or n.z>.95 and abs(q.z+286.6)<.6:return 'aluminium111'
        if r<92 and q.z<-39 and q.x*n.x+q.y*n.y<.2:return 'slate' if False else 'ash'
    casting(main,shell,cut,voxel=2.6,soft=4,tris=4300,paint=tint)
    prism('kraft',[(104*cos(a),104*sin(a)) for a in around(48)],16,17,'z')
    tail(low,None,17,[(105*cos(a)*(1+.05*cos(6*a)),105*sin(a)*(1+.05*cos(6*a))) for a in around(48)],True)
    for a in around(6,pi/6):hexbolt((97*cos(a),97*sin(a),28),Z,12.7,6,'zinc')
    # intermediate servo cover, four bolts
    turn('alloy',(116,-34,-108),[(0,42),(6,42),(9,36),(9,26),(12,22)],X,40)
    for a in around(4,.785):hexbolt((122,-34+34*cos(a),-108+34*sin(a)),X,11,5,'zinc')
    # band adjuster: stud and lock nut
    turn('phosphate',(-114,40,-196),[(0,11),(8,11),(9,9.6)],NX,6);turn('zinc',(-123,40,-196),[(0,5.6),(9,5.6)],NX,14)
    # two shafts, one in the other: outer lever selects, inner one is the downshift
    pin('satin111',(-118,-52,-66),(-126,-52,-66),10,20);lever('zinc',(-52,-66),(-104,-52),-128.5,-1);pin('satin111',(-131,-52,-66),(-147,-52,-66),5.4,16);lever('zinc',(-52,-66),(4,-82),-146,-1,4,10)
    # neutral switch under the outer lever
    prism('phosphate',[(-84,-90),(-24,-90),(-18,-66),(-24,-40),(-84,-40)],-119,-125,'x',1)
    # cooler fittings, open to the right
    for z in (-180,-40):turn('brass',(112,-44,z),[(0,11),(3,11),(3.4,8.6),(3.4,5)],X,6) if False else ring('brass',(112,-44,z),X,2.4,11.4,5.2,20)
    # vacuum modulator behind the case, right
    turn('zinc',(70,-40,46),[(0,11),(6,11),(8,24),(12,27),(20,27),(24,24),(26,8),(40,5),(41,4)],Z,32)
    # filler tube socket and a breather
    d=V((1,.35,0)).normalized();ring('steel807',V((86,24,-248))+d*33,d,3,14,9.4,24);turn('zinc',(40,98,-70),[(0,5),(16,5),(17,8),(24,8),(26,5)],Y,16)
    # name plates only by colour, as the old ones had
    c={4:'blue',5:'ember',6:'brass'}[kind];box(c,-30,30,101,109.6,-150,-118,.6) if kind!=5 else box(c,-46,46,101,109.8,-170,-104,.6)
    if kind==6:
        for z in (-200,-170,-140,-110,-80):
            for s in (-1,1):tube('alloy',[(s*40,96,z),(s*76,71,z),(s*98,36,z)],5,8,1)
    if kind==5:
        # wrap-around strap and brake solenoid of the drag box
        ring('ash',(0,0,-200),Z,20,109,103,56);turn('ember',(98,60,-60),[(0,14),(46,14),(47,12)],NZ,24);tube('phosphate',[(98,60,-106),(98,72,-160),(80,90,-240)],3,8,2)
@part
def auto():
    import re as re_
    t=Path('mod/lua/common/stgAutomatic060.lua').read_text(encoding='utf8');m=re_.search(r'panSeats\s*=\s*(\{\{.*?\}\})',t,re_.S)
    PANS[:]=[tuple(1000*float(q) for q in re_.findall(r'-?\.?\d+\.?\d*',w)[:2]) for w in re_.findall(r'\{([^{}]+)\}',m[1])];print('pan seats',PANS)
    for kind in (4,5,6):
        autocase(kind);b=bm.copy();ms=list(materials)
        # frame R for the open case: y forward, z up
        for v in bm.verts:v.co=V((v.co.x,-v.co.z,v.co.y))
        export(f'at060Case{kind}',road=False)
        globals()['bm']=b;materials[:]=ms
        # complete unit: the pan as it is, its bolts, a closed front pump with the drive tangs
        k=[]
        for key,o in (('at060Pan',(0,77,-129)),('at060Pump',None)):
            for m_,p,n in read(key):
                if not o and m_ in ('brass','rubber'):continue
                if o:p=p+np.array(o);p=np.stack((p[...,0],p[...,2],-p[...,1]),-1);n=np.stack((n[...,0],n[...,2],-n[...,1]),-1)
                else:p=np.stack((-p[...,0],p[...,1],-p[...,2]),-1)+np.array((0,0,-302.));n=np.stack((-n[...,0],n[...,1],-n[...,2]),-1)
                k.append((m_,p,n))
        for x,y in PANS:hexbolt((x,-134,-77-y),NY,12.7,5,'zinc')
        export(f'u5gearbox{kind}',road=False,join=keep(k))
# ------------------------------------------------------------------ bellhousing
LUGS=[(-202,-52),(212,-72),(175,-114),(-175,-114),(110,-170),(-110,-170)]
STARTER=(185,-16)
@part
def bell():
    A=[(-.0,0)]
    def shell():
        # front flange with six lugs, conical wall, square rear pad
        turn('x',(0,-3,0),[(18,174),(36,174)],Z,72)
        for x,y in LUGS:
            turn('x',(x,y,18),[(0,18),(18,17)],Z,24);d=V((x,y+3,0)).normalized();n=Z.cross(d);q=V((x,y,0))
            prism('x',[(p.x,p.y) for p in (V((0,-3,0))+d*150+n*46,V((0,-3,0))+d*150-n*46,q-n*17,q+n*17)],18,34,'z')
        turn('x',(0,-3,0),[(30,172),(52,170),(110,163),(160,150),(205,134),(221,128)],Z,72)
        rbox('x',-136,136,-104,104,212,232,20)
        for x,y in EARS:turn('x',(x,y,190),[(0,14),(12,19),(42,19)],Z,24)
        # ribs from the ears out to the flange
        for x,y in EARS:
            s=1 if x>0 else -1;u=1 if y>0 else -1
            limb([(x,y,216),(s*126,u*96,150),(s*132,u*110,70),(s*134,u*114,30)],[11,9,8,8],'x',10)
        for a in (64,90,116,-72,-108):
            t=radians(a);limb([(122*cos(t),122*sin(t)-3,218),(152*cos(t),152*sin(t)-3,150),(170*cos(t),170*sin(t)-3,60),(172*cos(t),172*sin(t)-3,28)],[6,6,6,6],'x',8)
        # starter nose bulge, right
        x,y=STARTER
        turn('x',(x,y,0),[(76,50),(92,49),(106,44),(118,36),(122,30)],Z,40);limb([(x-20,y,104),(x-60,y,140),(x-80,y,170)],[36,32,22])
        for q in ((245,2),(241,-66)):turn('x',(q[0],q[1],76),[(0,17),(18,15)],Z,24);limb([(q[0],q[1],86),(x,y,92)],[13,20])
        # raised frame of the fork window, left
        rbox('x',-34,28,140,186,-172,-120,8,0,'x')
        # rails for the dust cover
        for s in (-1,1):rbox('x',s*84-14,s*84+14,40,130,-176,-140,5,0,'y')
        rbox('x',-96,96,116,132,-176,-140,5,0,'y')
    def cut():
        turn('x',(0,-3,0),[(0,157),(46,157),(110,151),(158,138),(200,120),(214,117)],Z,72);turn('x',(0,0,0),[(200,116),(240,116)],Z,64)
        box('x',-400,400,-400,400,0,18);box('x',-400,400,-400,400,232,260)
        for x,y in LUGS:pin('x',(x,y,0),(x,y,60),5.8,18);turn('x',(x,y,36),[(0,13.6),(46,13.6)],Z,24)
        for x,y in EARS:pin('x',(x,y,204),(x,y,240),5.6,18)
        x,y=STARTER
        turn('x',(x,y,0),[(0,51),(78,51)],Z,40);turn('x',(x,y,0),[(60,37),(100,37),(112,30)],Z,40)
        for q in ((245,2),(241,-66)):turn('x',(q[0],q[1],0),[(0,20),(78,20)],Z,20);pin('x',(q[0],q[1],60),(q[0],q[1],110),5,14)
        rbox('x',-26,20,147,179,-200,-110,6,0,'x')
        rbox('x',-70,70,0,118,-260,-120,6,0,'y');box('x',-260,260,-260,-176,0,240)
        box('x',-96,96,-260,-158,0,38)
        for s in (-1,1):
            for z in (69,115):pin('x',(s*84,-190,z),(s*84,-160,z),4,12)
        pin('x',(-92,0,190),(-92,0,232.0),7,16)
        for s in (-1,1):turn('x',(s*140,96,18),[(-10,7),(9,7)],Z,16)
    def tint(q,n):
        if n.z<-.96 and q.z<18.6 or n.z>.96 and q.z>231 or n.y<-.97 and q.y<-175:return 'aluminium111'
        if n.z>.96 and abs(q.z-36)<.6 or hypot(q.x,q.y)<116.6 and q.z>200 and abs(n.z)<.5:return 'aluminium111'
        if n.z<-.9 and abs(q.z-78)<1:return 'aluminium111'
    casting('alloy',shell,cut,voxel=2.7,soft=4,tris=15000,paint=tint)
    for s in (-1,1):turn('steel807',(s*140,96,27),[(0,6.6),(-13,6.6),(-14,5.8)],Z,18) if False else None
    export('u5bell1',road=False)
    # plate between block and bell, nuts of the bell bolts welded to its front
    def pl():
        a=[(172*cos(t),172*sin(t)-3) for t in [radians(d) for d in range(36,201,8)]]
        prism('x',a+[(-196,-20),(-220,-44),(-220,-64),(-196,-124),(-180,-132),(-128,-184),(-112,-188),(-98,-184),(98,-184),(112,-188),(128,-184),(180,-132),(196,-126),(232,-82),(246,-40),(250,-12),(240,24),(216,48),(180,60),(160,66)],-1.5,0,'z')
    def hc():
        turn('x',(0,-3,0),[(-9,153),(9,153)],Z,72);pin('x',(185,-16,-9),(185,-16,9),50,40);box('x',-94,94,-220,-120,-9,9)
        for x,y in LUGS:pin('x',(x,y,-9),(x,y,9),5.8,16)
    machined('zinc',pl,hc)
    for x,y in LUGS:turn('phosphate',(x,y,-1.5),[(0,5.4),(0,10.6),(8.6,10.6),(9.6,9.4),(9.6,5.4)],NZ,6,True)
    export('blockPlate186',road=False)
@part
def dust():
    # pressed cover below the bell: floor with beads, lip up in front, four holes
    def b():
        rbox('x',-97,97,20,131,-177.5,-176,7,0,'y')
        prism('x',[(-90,-176.8),(90,-176.8),(84,-160),(-84,-160)],19.6,21,'z')
        for x in (-44,0,44):limb([(x,-178.2,34),(x,-178.2,116)],[4.6,4.6],'x',10,1)
        limb([(-58,-178.2,92),(58,-178.2,92)],[4,4],'x',10)
    machined('zinc',b,lambda:[pin('x',(s*84,-200,z),(s*84,-150,z),3.9,14) for s in (-1,1) for z in (69,115)])
    export('dustCover186',road=False)
# ------------------------------------------------------------------ flexplate, converter
@part
def flex():
    def disc():
        P=[(0,17),(0,62),(4,74),(17,96),(21.5,104),(21.5,137),(12,140.5),(10,141),(12.6,141),(14.6,140.5),(24,138.5),(24,103.4),(19.5,95),(6.4,73),(2.6,61),(2.6,17)]
        turn('x',(0,0,0),P,Z,96,True)
    def holes():
        for a in around(6):pin('x',polar(45,a,-9),polar(45,a,12),5.7,16)
        for i in range(4):pin('x',polar(126,(i-1)*pi/2,10),polar(126,(i-1)*pi/2,40),5.1,16);
        # notch in the rim at each nut, so it can be reached from below
        for i in range(4):
            q=(i-1)*pi/2;c,s_=cos(q),sin(q);loft('x',[[V((r*c-w*s_,r*s_+w*c,z)) for r,w in ((134,-14),(146,-14),(146,14),(134,14))] for z in (13.1,40)])
        for i in range(4):pin('x',polar(121,(i-.5)*pi/2,10),polar(121,(i-.5)*pi/2,40),12,24)
        for i in range(6):pin('x',polar(84,(i+.5)*pi/3,-6),polar(84,(i+.5)*pi/3,40),9,20)
    machined('zinc',disc,holes)
    ring('steel807',(0,0,-.6),Z,2.6+.6-.2,31,19,40) if False else None
    n=120;k=[]
    for i in range(n):
        a=tau*i/n;w=tau/n;k+=[(146.2,a-.25*w),(149.8,a-.13*w),(149.8,a+.13*w),(146.2,a+.25*w)]
    # ring gear, teeth cut across
    out=[V((r*cos(a),r*sin(a),0)) for r,a in k];rows=[]
    inn=[V((140.6*cos(a),140.6*sin(a),0)) for r,a in k]
    loft('steel807',[[p+Z*1 for p in inn],[p+Z*1 for p in out],[p+Z*13 for p in out],[p+Z*13 for p in inn]],wrap=True)
    for i in range(3):
        a=tau*i/3+.6;box_=polar(140.6,a,12.8);ball(box_,(3,3,1.6),'phosphate',7)
    # balance weight
    a=2.2;prism('phosphate',[(r*cos(a+q),r*sin(a+q)) for r,q in ((112,-.10),(132,-.10),(132,.10),(112,.10))],24,28,'z',.8)
    export('flexplate186',road=False)
@part
def converter():
    for kind,mat,R in ((1,'blue',134),(2,'dark',134),(3,'ember',127)):
        old=json.loads('{}')
        # front cover, weld seam, impeller shell, hub
        turn(mat,(0,0,0),[(30,.1),(30,112),(34,122),(44,R-3),(58,R-1),(66,R-1)],Z,80)
        turn('zinc',(0,0,0),[(60,R-2),(62,R+1.6),(66,R+2.2),(70,R+1.6),(72,R-2)],Z,80,True)
        turn(mat,(0,0,0),[(66,R-1),(74,R),(96,R-5),(114,R-22),(126,R-48),(130,R-72),(130,44),(134,34),(138,24)],Z,80)
        turn('satin111',(0,0,0),[(130,17),(130,24),(231,24),(233,23),(233,17)],Z,40,True)
        for s in (-1,1):box('dark',s*20.6-3.8,s*20.6+3.8,-5,5,221,233.2)
        turn('satin111',(0,0,0),[(30,20),(6,20),(4,18),(4,.1)],Z,36)
        for i in range(4):
            a=(i-1)*pi/2;c,s=cos(a),sin(a);u=V((c,s,0));w=V((-s,c,0))
            o=[u*r+w*t for r,t in ((108,-17),(134,-13),(138,-8),(138,8),(134,13),(108,17))];loft('ash',[[p+Z*24 for p in o],[p+Z*48 for p in o]]);threads('zinc',u*126+Z*24,NZ,4.8,19,1.4)
        # drain plug and balance weights
        turn('brass',polar(96,.8,30),[(0,8),(5,8),(6,7)],NZ,6);turn(mat,(0,0,0),[(28.6,60),(28.6,90),(30.4,92),(30.4,58)],Z,56,True)
        a=2.4;prism('zinc',[((R-14+q)*cos(a+d),(R-14+q)*sin(a+d)) for q,d in ((0,-.13),(10,-.13),(10,.13),(0,.13))],106,112,'z',.6)
        if kind>1:
            for i in range(12):
                a=tau*i/12;limb([polar(R-10,a,106),polar(R-48,a,127)],[2.6,2.2],mat,6)
        export(f'u5pack160{kind}',road=False)
# ------------------------------------------------------------------ clutch
@part
def clutch():
    # fork: pressed steel, two fingers on the bearing, hangs on the ball stud, out through the left window
    def f():
        rows=[]
        for x,h,z in ((-60,34,166),(-92,24,164),(-120,18,162),(-160,15,162),(-205,12,163),(-244,9,163)):
            rows.append([V((x,y,z+q)) for y,q in ((-h,-7),(-h+5,-3),(h-5,-3),(h,-7),(h,-2),(h-4,2),(-h+4,2),(-h,-2))])
        loft('x',[[p+V((0,-3 if p.x>-150 else -6,0)) for p in r] for r in rows])
        for s in (-1,1):limb([(-58,s*27-3,164),(-34,s*36-3,162),(-6,s*37-3,160),(12,s*33-3,159)],[9,8,7,5.6],'x',12,.6)
    casting('ash',f,lambda:(turn('x',(-92,-3,166),[(0,9.4),(-3,9),(-6,6),(-8,1)],Z,24),pin('x',(-236,-6,140),(-236,-6,190),4.6,16)),voxel=1.3,soft=2,tris=4200)
    # spring clip that holds it to the ball
    tube('zinc',[(-108,10,167),(-90,8,170),(-76,2,168),(-90,-10,170),(-108,-14,167)],1.4,8,2)
    turn('steel807',(-92,-3,214),[(0,7),(20,7),(21,11),(30,11),(32,8),(40,6.6)],NZ,6);ball((-92,-3,169),7.4,'satin111',12)
    # boot
    P=[(-176,-26,20,147,179),(-181,-24,18,149,177),(-190,-26,20,147,179),(-196,-20,14,151,175),(-206,-21,13,150,176),(-212,-15,5,155,171)]
    L=[]
    for x,y0,y1,z0,z1 in P:
        r=6;q=[]
        for cy,cz,a0 in ((y1-r,z1-r,0),(y0+r,z1-r,1),(y0+r,z0+r,2),(y1-r,z0+r,3)):q+=[V((x,cy+r*cos((a0+i/4)*pi/2),cz+r*sin((a0+i/4)*pi/2))) for i in range(5)]
        L.append(q)
    loft('rubber',L+[[p+V((1.5,0,0))*1-(p-V((p.x,(P[-1][1]+P[-1][2])/2,163)))*.25 for p in L[-1]]],cap=False)
    export('clutchFork186',road=False)
    # rod: round end in the fork, long nut and lock nut, clevis eye to the front
    ball((0,0,0),6.4,'satin111',12);pin('zinc',(0,0,0),(0,0,-96),4.8,14);threads('zinc',(0,0,-40),NZ,5.4,58)
    turn('zinc',(0,0,-52),[(0,8.4),(6,8.4)],NZ,6);turn('zinc',(0,0,-62),[(0,8.4),(38,8.4)],NZ,6);pin('zinc',(0,0,-98),(0,-0,-176),4.8,14)
    machined('zinc',lambda:prism('x',[(9*cos(a),-184+9*sin(a)) for a in around(20)],-4,4,'x',.6),lambda:pin('x',(-9,0,-184),(9,0,-184),4.6,16));pin('zinc',(-10,0,-184),(12,0,-184),4.3,14);turn('zinc',(-10,0,-184),[(0,7),(2,7)],X,16)
    turn('rubber',(0,0,-14),[(0,9),(3,9)],NZ,20)
    export('clutchRod186',road=False)
    # alignment tool: plastic, stepped nose
    turn('ivory',(0,0,0),[(-43,6.4),(-41,7.4),(-18,7.4),(-16,10.6),(-14,11.4),(52,11.4),(54,12.6),(58,17),(62,17),(66,12.4),(124,12.4),(127,11)],Z,32)
    for a in around(10):loft('ivory',[[polar(r,a+q,z) for r,q in ((11,-.17),(12.8,-.11),(12.8,.11),(11,.17))] for z in (-13,50)])
    for a in around(16):pin('ivory',polar(12.2,a,72),polar(12.2,a,120),1.3,6)
    export('clutchTool186',road=False)
    turn('brass',(0,0,0),[(-9.5,8.2),(-9.5,13),(-8.6,13.8),(8.6,13.8),(9.5,13),(9.5,8.6),(8,7.8),(-8,7.8)],Z,36,True)
    export('pilotBushing186',road=False)
# ------------------------------------------------------------------ crossmember, mount
@part
def cross():
    # x right, y forward, z up. Pressed channel, open below, arched over the two exhaust pipes (the larger set reaches x 202-274, z -19 in the car).
    st=[(-481,18,24,20,.0),(-440,18,24,22,0),(-404,16,26,26,1),(-372,8,34,27,1),(-338,24,52,27,1),(-304,68,92,27,1),(-180,68,92,27,1),(-150,26,56,28,1),(-122,-8,28,31,1),(-90,-16,22,33,1)]
    st=st+[(-x,a,b,w,k) for x,a,b,w,k in st[::-1]]
    def o():
        loft('x',[[V((x,y,z)) for y,z in ((-w,a),(w,a),(w,b-3),(w-3,b),(-w+3,b),(-w,b-3))] for x,a,b,w,k in st])
    def c():
        q=[s for s in st if s[4]];t=4
        loft('x',[[V((x,y,z)) for y,z in ((-w+t,a-9),(w-t,a-9),(w-t,b-t-3),(w-t-3,b-t),(-w+t+3,b-t),(-w+t,b-t-3))] for x,a,b,w,k in q])
        pin('x',(0,0,0),(0,0,40),6.6,18)
        for s in (-1,1):
            pin('x',(s*46,0,0),(s*46,0,40),14,28);pin('x',(s*424,0,0),(s*424,0,40),6.4,18)
            for x in (214,270):pin('x',(s*x,-60,79),(s*x,60,79),6,20)
    machined('dark',o,c)
    for s in (-1,1):
        turn('dark',(s*46,0,22),[(-3,14),(-3,18.4),(1.4,17.4),(1.4,14)],Z,28,True)
    export('u5cross130',road=False)
    # rubber mount: top plate, block, lower plate with its stud
    machined('zinc',lambda:rbox('x',-62,62,-32,32,-6,0,9,.8),lambda:[pin('x',(s*46,0,-20),(s*46,0,20),6.2,18) for s in (-1,1)])
    def rub():
        loft('x',[rect(0,0,z,w,d,r,6) for z,w,d,r in ((-46,60,58,8),(-42,62,60,9),(-36,56,54,9),(-14,56,54,9),(-9,62,60,9),(-5,60,58,8))])
    rub();materials[materials.index('x')]='rubber' if 'rubber' not in materials else 'x'
    rbox('zinc',-34,34,-34,34,-50,-45,6,.8)
    pin('zinc',(0,0,-50),(0,0,-60),5.4,16);threads('zinc',(0,0,-52),NZ,5.6,24,1.6)
    export('transMount186',road=False)
# ------------------------------------------------------------------ shifters, rods, lines
def swivel(p,axis):
    turn('zinc',p,[(-8,5),(-6,6.4),(6,6.4),(8,5)],V(axis),14)
def lrod(pts,r=4.6):
    tube('zinc',pts,r,10,2)
@part
def shifters():
    for kind in ('shifter186','shifterAuto186'):
        m=kind=='shifter186'
        # bracket on the two tail bosses, holes on their centres
        machined('zinc',lambda:prism('x',[(-20,88),(-20,182),(30,186),(66,176),(66,96),(30,84)],-60.4,-65.4,'x',.8),lambda:[pin('x',(-90,0,z),(-40,0,z),5,16) for z in (105,165)])
        if m:
            # closed mechanism with three levers below and the stick on top
            prism('dark',[(18,98),(18,172),(82,164),(92,150),(92,118),(82,106)],-65.4,-94,'x',2)
            for y,z in ((28,106),(28,164),(80,114),(80,156)):hexbolt((-94,y,z),NX,9.5,4.4,'zinc',False)
            pin('phosphate',(-60,14,135),(-100,14,135),6,16)
            for i,(x,e) in enumerate(((-71,(-26,128)),(-79.6,(-26,137)),(-88,(-26,146)))):
                machined('zinc',lambda:prism('x',[(26,128),(26,144),(-22,e[1]+7),(-32,e[1]+6),(-33,e[1]-5),(-22,e[1]-7)],x-2.4,x+2.4,'x'),lambda:pin('x',(x-9,-26,e[1]),(x+9,-26,e[1]),4.6,12))
            limb([(-80,88,134),(-80,130,136),(-76,190,150)],[7,7,6.4],'chrome',14);turn('rubber',(-80,90,134),[(0,17),(4,18),(12,14),(20,16),(26,11),(32,9)],Y,24)
            # rods: 3-4, 1-2, reverse
            lrod([(-71,-26,128),(-71,-34,110),(-98,-34,60),(-128,20,-40),(-128,52,-190),(-126,52,-206)]);swivel((-124,52,-206),X)
            lrod([(-79.6,-26,137),(-82,-46,116),(-106,-60,60),(-128,-70,-20),(-128,-70,-118),(-126,-70,-134)]);swivel((-124,-70,-134),X)
            lrod([(-88,-26,146),(-90,-20,128),(-106,0,90),(-106,8,40),(-104,8,18)]);swivel((-102,8,18),X)
        else:
            turn('phosphate',(-65.4,34,135),[(0,14),(14,13)],NX,24);lever('zinc',(34,135),(-34,120),-82,-1);lever('zinc',(34,135),(96,142),-90,-1);
            limb([(-90,96,142),(-88,140,146),(-80,190,150)],[6,6,5.6],'chrome',12);turn('rubber',(-88,120,145),[(0,15),(6,15),(14,10),(22,9)],Y,20)
            lrod([(-86,-34,120),(-100,-40,110),(-134,-70,40),(-134,-104,-30),(-134,-104,-52)]);swivel((-133,-104,-52),X);turn('zinc',(-134,-104,-20),[(0,8),(26,8)],NZ,6)
        export(kind,road=False)
    # downshift rod from the inner lever up to the carburettor side
    swivel((-150,4,-82),X);lrod([(-150,4,-82),(-158,12,-96),(-176,60,-170),(-186,170,-330),(-186,300,-440),(-178,350,-470)],3.6);turn('zinc',(-181,120,-256),[(0,7),(24,7)],V((-.05,.56,-.82)).normalized(),6);swivel((-178,350,-470),X)
    export('kickdown186',road=False)
@part
def lines():
    # two steel tubes from the case fittings, side by side forward past the starter
    for i,z in enumerate((-180,-40)):
        turn('brass',(114.4,-44,z),[(0,7),(12,7),(13,5.6),(13,4.6)],X,6)
        d=i*13;tube('zinc',[(124,-44,z),(146,-44,z),(155+d*.4,-52,z-14),(157+d*.4,-128-d,z-60),(160+d*.3,-150-d,-260),(162+d*.3,-152-d,-545),(202,-160-d,-640),(204,-160-d,-900),(204,-150-d,-1250)],4,10,3)
        turn('brass',(204,-150-d,-1250),[(0,6.6),(12,6.6)],NZ,6);turn('rubber',(204,-150-d,-1262),[(0,8),(50,8)],NZ,16);turn('zinc',(204,-150-d,-1272),[(0,9),(8,9)],NZ,20)
    for z in (-300,-760):
        x=161 if z>-500 else 203;box('phosphate',x-6,x+10,-178,-144,z-7,z+7,1)
    export('coolerLines186',road=False)
    # filler tube with bracket, dipstick handle
    d=V((1,.35,0)).normalized();a=V((86,24,-248))+d*35
    P=[a-d*10,a+d*8,(150,64,-262),(186,120,-300),(202,220,-360),(204,330,-420),(204,400,-440)]
    tube('dark',P,8.6,14,3);turn('zinc',a,[(0,8),(0,12),(3,12.6),(6,8)],d,24)
    e=V((204,400,-440));t=(e-V((204,330,-420))).normalized();turn('dark',e,[(-8,8.6),(-2,10.6),(6,10.8),(7,9)],t,22);turn('oxblood',e+t*7,[(0,11),(6,11),(8,6)],t,22)
    tube('zinc',[e+t*14,e+t*30+V((0,0,10)),e+t*44,e+t*30-V((0,0,10)),e+t*14],1.8,8,2)
    machined('zinc',lambda:box('x',150,212,248,251,-388,-364),lambda:pin('x',(162,230,-376),(162,270,-376),5,14));ring('zinc',(203,244,-375),Y,10,10.8,8.4,20)
    export('autoDip186',road=False)
    # speedometer cable: knurled nut, ferrule, black sheath up to the firewall
    turn('zinc',(60,-14,130),[(0,9.2),(4,9.2),(4,12.4),(14,12.4),(15,11),(15,6),(24,5.4)],X,24)
    for q in around(24):pin('zinc',V((65,-14+12.3*cos(q),130+12.3*sin(q))),V((73,-14+12.3*cos(q),130+12.3*sin(q))),.9,5)
    tube('rubber',[(82,-14,130),(112,-14,122),(136,10,70),(140,60,-40),(140,130,-200),(126,240,-360),(110,320,-440)],4.4,10,3)
    for z,y,x in ((-40,60,140),):turn('zinc',(x,y,z),[(0,5.6),(9,5.6)],V((0,.4,-.92)).normalized(),16)
    ring('rubber',(110,318,-438),V((-.18,.68,-.7)).normalized(),8,13,4,24)
    export('speedoCable186',road=False)
@part
def slip():
    # sleeve of the slip yoke, in the shaft's own frame: 95 mm go into the tail
    turn('satin111',(0,0,0),[(-96,14.6),(-96,17),(-95,17.6),(6,17.6),(8,21),(14,26),(20,27),(20,14.6)],Z,40,True)
    for a in around(27):loft('phosphate',[[polar(r,a+q,z) for r,q in ((15,-.05),(13.7,-.03),(13.7,.03),(15,.05))] for z in (-95,-20)])
    export('slipYoke186',road=False);seal_part()
