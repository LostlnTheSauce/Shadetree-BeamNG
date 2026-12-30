"""Engine bolt-ons rebuilt for 1.6.0. Envelopes, seats and bolt patterns are those of
the meshes they replace, so nothing in the game code moves. Millimetres."""
exec(open('kit160.py').read())
want=set(sys.argv[1:])
def part(f):
    if not want or f.__name__ in want:f()
    return f
def pair(key,native,shift):
    """Shop mesh plus its flexbody copy. shift: engine frame position of the origin."""
    write0=globals()['write']
    def both(k,p,n,g,road=True,shop=True):
        write0(k,p,n,g,False,True)
        MOUNTS.pop(native,None);write0(native,p+np.array(shift)*.001,n,g,True,False)
    globals()['write']=both
    try:export(key)
    finally:globals()['write']=write0

@part
def balancer():
    # Inertia ring, bonded rubber, hub with cast windows, two groove sheave in front.
    turn('phosphate',(0,0,0),[(0,30),(0,74),(1.2,77.6),(3,79),(23,79),(25,77.6),(26,75),(26,60.5),(24.6,59),(24.6,30)],Y,72,True)
    turn('epdm',(0,0,0),[(1,55.5),(.2,56.5),(.2,59.5),(1,60.5),(24.8,60.5),(25.8,59.4),(25.8,56.6),(24.8,55.5)],Y,64,True)
    turn('satin111',(0,0,0),[(3,24),(3,55.6),(24,55.6),(25,54),(25,46),(18,43),(18,24)],Y,64,True)
    # hub barrel and front register
    turn('steel807',(0,0,0),[(0,16),(0,24),(1,25),(40,25),(43,28),(52,28),(53.4,26.6),(54,25),(54,16)],Y,48,True)
    # sheave: pressed, rolled lips and deep vees
    turn('satin111',(0,0,0),[(27,50),(27,75),(28,78),(29.4,79),(30.4,78.2),(36.6,65),(37.6,65),(39.6,78),(40.6,79),(41.4,78),(47.4,65),(48.4,65),(50,77.6),(51,78.8),(51.9,78.2),(52,76),(49.6,62.5),(48.6,61),(45,58),(43.4,52),(43.4,26),(41.6,26),(41.6,50)],Y,72,True)
    # six lightening windows read as dark pockets with a rolled edge
    for i,a in enumerate(around(6,pi/6)):
        o=V((40.5*cos(a),0,40.5*sin(a)));t=V((-sin(a),0,cos(a)));rr=V((cos(a),0,sin(a)))
        if i%2:continue
        def loop(k,h,s=1):
            pts=[]
            for j in range(20):
                q=tau*j/20;x=9.5*cos(q);z=6.2*sin(q)
                pts.append(V((0,h,0))+o+t*(x*k*s)+rr*(z*k*s)+rr*(-.018*(x*k)**2))
            return pts
        loft('satin111',[loop(1.16,43.2),loop(1.16,44.3),loop(1.05,44.6),loop(1.0,43.45)],cap=False)
        loft('dark',[loop(1.0,43.4),loop(1.0,43.5)])
    for a in around(3,pi/2):
        hexbolt((41*cos(a),43.3,41*sin(a)),Y,11.2,5.6,'zinc')
    # crank bolt, thick washer, keyway in the hub nose
    turn('phosphate',(0,54,0),[(-1,17.6),(.4,17.6),(1.3,16.8),(1.3,6)],Y,36)
    hexbolt((0,55.2,0),Y,20,4.7,'zinc',washer=False)
    pad('dark',0,0,0,1,1,1) if False else None
    # timing: cut line on the ring, stamped degree ticks and figures
    for i in range(-4,5):
        a=pi/2+i*.07;long=i==0
        pin('ivory' if long else 'steel807',(79.05*cos(a),2.5,79.05*sin(a)),(79.05*cos(a),23.5 if long else 12,79.05*sin(a)),.85 if long else .55,6)
    # balance drillings in the back edge of the ring
    for a in (-1.9,-1.72,-1.54):
        p=V((79.03*cos(a),12,79.03*sin(a)));d=V((cos(a),0,sin(a)));turn('dark',p,[(-.5,4.4),(.02,4.4)],d,16)
        turn('phosphate',p,[(-.2,5.2),(.05,5.1),(.05,4.3),(-.2,4.3)],d,16,True)
    export('balancer',road=False)

def oval(r,c,cy,z,n=12,k=1):
    """Two gear bores side by side."""
    p=arc(c,cy,r*k,-90,90,n)+arc(-c,cy,r*k,90,270,n);return [V((x,y,z)) for x,y in p]
def gears(worn):
    for x,ph in ((-13,0),(13,pi/12)):
        turn('steel807',(x,30,-20.6),[(0,5),(0,10.9),(3.3,10.9)],Z,36)
        for a in around(12,ph):
            def s(z):return [V((x+q*cos(a+u),30+q*sin(a+u),z)) for u,q in ((-.17,10.4),(-.13,12.6),(-.07,14.9),(.07,14.9),(.13,12.6),(.17,10.4))]
            loft('plated' if not worn else 'steel807',[s(-20.6),s(-17.2)])
        pin('zinc',(x,30,-21.1),(x,30,-20.5),4.2,20);pin('phosphate',(x,30,-21.2),(x,30,-21.05),1.6,12)
        if worn:
            for j,(q,m) in enumerate(((8.4,'phosphate'),(7.2,'oil'),(9.6,'chrome'))):
                ring(m,(x,30,-20.62),-Z,.06,q+.28,q-.28,28)
def pump_body(opened):
    def body():
        loft('x',[oval(19,13,31.5,-14,k=.99),oval(19.4,13,31.5,-12),oval(19.4,13,31.5,12),oval(17.5,13,31.5,18),oval(13,12,31,21)])
        # neck up to the main cap, mounting foot
        limb([(0,38,10),(0,43,24),(0,44,33)],[14,13.5,15],flat=1)
        pad('x',0,43.4,30,49,18.6,9,8.5)
        for s in (-1,1):limb([(s*20,43,33),(s*22,36,14)],[5,4])
        # relief valve barrel, pick-up elbow and boss
        limb([(-29,11,2),(26,11,2)],[7.4,7.4])
        limb([(0,24,-4),(0,6,-9),(0,-1,-19),(0,-4,-26)],[13,12.2,12.2,12.4])
        turn('x',(0,-15,-27),[(-6,13.4),(3.2,13.4)],-Y,28)
        for x in (-24,24):
            for y in (12,47):limb([(x,y,-12),(x*.93,y+(3 if y<30 else -3),6)],[6.2,3.8])
        turn('x',(0,30,-3),[(0,20),(0,20)],Z,20) if False else None
    casting('iron111',body,voxel=1.0,soft=5,tris=5200)
    # machined faces
    pad('steel807',0,43.4,38.5,46,16.4,4.7,7,.6)
    pin('phosphate',(0,43.4,43.18),(0,43.4,43.24),6.6,20)
    for s in (-1,1):turn('phosphate',(s*16.5,43.4,43.16),[(0,3.3),(.06,3.3)],Z,16)
    turn('steel807',(0,-15,-27),[(1,13.2),(5.2,13.2),(6,12.4),(6,8.6),(1,8.6)],-Y,32,True);pin('oil',(0,-18.4,-27),(0,-18.5,-27),8.7,24)
    # relief valve plug, cotter pin
    hexbolt((25.6,11,2),X,10.5,4.6,'zinc',washer=True,mark=False);tube('zinc',[(-26,3.2,2),(-26,19,2),(-27.6,20.4,3.4)],.75,6,0)
    # register the cover sits on
    if opened:
        loft('steel807',[oval(18.6,13,31.5,-14.2),oval(18.4,13,31.5,-17.2)])
        loft('oil',[oval(16.4,13,30.6,-17.2),oval(16.4,13,30.6,-17.26)])
def pump_cover(ox,face,worn=None):
    """End plate at z -19, laid beside the pump when opened."""
    loft('satin111',[oval(18.8,13,31.5,-14.2) if not ox else [p+V((ox,0,0)) for p in oval(18.8,13,31.5,-16)],
                     [p+V((ox,0,0)) for p in oval(19.3,13,31.5,-14.8 if not ox else -16.6)],
                     [p+V((ox,0,0)) for p in oval(19.3,13,31.5,-18.6 if not ox else -19.7)],
                     [p+V((ox,0,0)) for p in oval(18.6,13,31.5,-19.2 if not ox else -20.25)]])
@part
def oilPump():
    for opened in (False,True):
        for worn in (False,True):
            pump_body(opened)
            if not opened:
                pump_cover(0,-19)
                for x in (-24,24):
                    for y in (16,47):hexbolt((x*.98,y,-19.1),-Z,8.6,4,'zinc')
                for x in (-13,13):
                    turn('satin111',(x,30,-19.1),[(-1,8.6),(1.6,8.2),(2.4,7)],-Z,24);pin('phosphate',(x,30,-21.4),(x,30,-21.6),2.6,12)
                for s in (-1,1):tube('satin111',[(s*3,20,-19.2),(s*3,41,-19.2)],1,6,0)
            else:
                pump_cover(-72,-20);gears(worn)
                for x in (-24,24):
                    for y in (16,47):
                        pin('phosphate',(x*.98,y,-14.1),(x*.98,y,-17.32),3.1,14)
                        ring('phosphate',(-72+x*.98,y,-20.25),-Z,.05,4,2.6,14);pin('oil',(-72+x*.98,y,-20.25),(-72+x*.98,y,-20.29),2.6,12)
                for x in (-13,13):
                    ring('steel807',(-72+x,30,-20.25),-Z,.05,12.9,4.4,32);pin('phosphate',(-72+x,30,-20.25),(-72+x,30,-20.34),4,16)
                    if worn:
                        for q,m in ((11.6,'phosphate'),(10.4,'oil'),(8.2,'phosphate'),(7.3,'chrome'),(6,'oil')):ring(m,(-72+x,30,-20.3),-Z,.06,q+.3,q-.3,32)
            if worn:
                pin('agedIron',(0,-20.9,-27),(0,-21.15,-27),8.4,20)
                rng=random.Random(5)
                for j in range(15):
                    a=tau*j/15;q=3+4.6*rng.random();c=V((q*cos(a),-21.2,-27+q*sin(a)));d=V((rng.uniform(-1,1),0,rng.uniform(-1,1))).normalized()
                    pin(('plated','grain','nickel')[j%3],c-d*.9,c+d*.9,.22,5)
            name='oilPump'+('Open' if opened else '')+('Worn' if worn else '')
            export(name+('513' if opened or worn else ''),road=False)
    # Service patina on the opened pump, over the unchanged production mesh
    base=read('oilPumpOpen513')
    for x in (-13,13):
        for q in (8.6,12.4):ring('phosphate',(x-72,30,-20.3),-Z,.05,q+.25,q-.25,28)
        ring('oil',(x,30,-20.63),-Z,.05,7.7,7.0,24)
    for x,y in ((-90,38),(-60,22),(-81,20)):pin('oil',(x,y,-20.25),(x,y,-20.31),2.1,14)
    export('oilPumpOpen513Used080',road=False,join=keep(base))

@part
def auxStarter():
    # Delco style: cast nose with drive housing, rolled steel case, solenoid on top.
    def nose():
        turn('x',(0,-140,0),[(0,40),(2,47),(26,52.4),(33,52.6),(36,50)],Y,40)
        turn('x',(0,-165,0),[(0,27),(2,31),(24,32.6),(30,38)],Y,32)
        limb([(8,-126,40),(8,-104,60)],[20,24])
        for x,z in ((60,18),(56,-50)):
            turn('x',(x,-137.5,z),[(0,17.6),(1,18.8),(19,18.8),(20,17.6)],Y,24)
            limb([(x*.35,-126,z*.35),(x,-127,z)],[17,14.5])
    def bores():
        turn('x',(0,-170,0),[(0,25),(30,25)],Y,32)
        # drive housing is open at the bottom of the nose, where the pinion meets the ring gear
        for x,z in ((60,18),(56,-50)):turn('x',(x,-145,z),[(0,5.4),(40,5.4)],Y,16)
        pad('x',-26,-153,-20,34,21,40,5)
    casting('alloy',nose,bores,voxel=1.5,soft=5,tris=6000)
    # pinion and shaft inside the nose
    pin('steel807',(0,-164,0),(0,-138,0),7,18);turn('brass',(0,-165.6,0),[(0,9),(0,12.6),(3,12.6),(3,9)],Y,24,True)
    n=9
    def tooth(y,k=1):
        r=[]
        for i in range(n):
            for da,q in ((-.24,15.5),(-.12,20.6),(.12,20.6),(.24,15.5)):r.append(V((q*k*cos(tau*i/n+da),y,q*k*sin(tau*i/n+da))))
        return r
    loft('satin111',[tooth(-160,.94),tooth(-158),tooth(-143)])
    for x,z in ((60,18),(56,-50)):
        for y,s in ((-137.6,-1),(-117.4,1)):turn('satin111',(x,y,z),[(-.4,12.5),(.25,12.5),(.25,5.6),(-.4,5.6)],Y*s,22,True)
    # field case: seam, pole screws, end frame with brush windows and through bolts
    turn('phosphate',(0,0,0),[(-107,45),(-106,47),(26,47),(27,45)],Y,48)
    for y in (-103,-99,22):turn('phosphate',(0,y,0),[(-1.2,46.6),(-.6,47.7),(.6,47.7),(1.2,46.6)],Y,48,True)
    for a in (radians(200),radians(-20),radians(270)):
        for y in (-62,-22):
            p=V((46.6*cos(a),y,46.6*sin(a)));d=V((cos(a),0,sin(a)));turn('zinc',p,[(0,6.4),(1.2,6.4),(2,4.8)],d,18);w=V((0,1,0));pin('phosphate',p+d*2-w*4,p+d*2+w*4,.55,5)
    turn('alloy',(0,0,0),[(27,44),(28,48),(44,48),(50,45),(55,36),(56,24),(56,0.1)],Y,48)
    for a in (radians(-70),radians(20),radians(-160)):
        d=V((cos(a),0,sin(a)));t=V((-sin(a),0,cos(a)))
        q=[[d*48.02*cos(u)+t*48.02*sin(u)+V((0,y,0)) for u,y in ((-.2,30.5),(.2,30.5),(.2,41),(-.2,41))],[d*48.3*cos(u)+t*48.3*sin(u)+V((0,y,0)) for u,y in ((-.2,30.5),(.2,30.5),(.2,41),(-.2,41))]]
        loft('dark',q)
    turn('satin111',(0,56,0),[(-1,15),(3,15),(5,13),(6,9)],Y,28);pin('brass',(0,61.6,0),(0,62.1,0),5,16)
    for s in (-1,1):hexbolt((s*37,53.5,-17*s*0+17*(-1 if s<0 else -1)),Y,9,5,'zinc')
    # solenoid
    turn('satin111',(8,0,63),[(-104,20),(-103,24),(-100,26.6),(20,26.6),(21,28.4),(24,28.4),(24,20)],Y,40)
    turn('phosphate',(8,0,63),[(-101,27.6),(-96,27.6),(-96,24),(-101,24)],Y,40,True)
    turn('epdm',(8,24,63),[(0,27.4),(13,26.4),(17,24),(18,18)],Y,40)
    for x in (-5,21):
        turn('brass',(x,41,63),[(0,8.6),(2,8.6)],Y,18);turn('brass',(x,43,63),[(0,7.6),(5,7.6),(5.8,6.6)],Y,6)
        pin('brass',(x,41,63),(x,59,63),4,14)
        for y in range(50,59,2):ring('brass',(x,y,63),Y,.8,4.5,3.7,14)
    pin('zinc',(8,41,80),(8,51,80),2.2,10);turn('zinc',(8,42,80),[(0,4.4),(3,4.4)],Y,6)
    # motor strap: flat braid from the solenoid to the field coil
    c=path([(-5,52.5,63),(-14,64,56),(-19,62,40),(-18,52,29)],2);w=[]
    for i,p in enumerate(c):
        d=(c[min(i+1,len(c)-1)]-c[max(i-1,0)]).normalized();side=d.cross(V((.75,.25,.6))).normalized();up=side.cross(d)
        w.append([p+side*4.6+up*.9,p-side*4.6+up*.9,p-side*4.6-up*.9,p+side*4.6-up*.9])
    loft('patina',w)
    # charge post on its insulator
    tube('brass',[(21,52,63),(32,53,64),(42,52,70)],3.2,10,2)
    turn('epdm',(43,52,69),[(0,15),(1,16),(11,15),(14,11)],Z,28)
    turn('brass',(43,52,83),[(0,11.8),(1.4,11.8)],Z,22);turn('brass',(43,52,84.4),[(0,8),(5,8),(6,7)],Z,6);pin('brass',(43,52,84),(43,52,103),4.6,14)
    for z in range(92,102,2):ring('brass',(43,52,z),Z,.8,5.1,4.3,14)
    # riveted tag
    def tag(k,h):return [V((r*sin(u),y,r*cos(u))) for r in (47+h,) for u,y in ((-.33*k,-12-24*k),(-.11*k,-12-24*k),(.11*k,-12-24*k),(.33*k,-12-24*k),(.33*k,-12+24*k),(.11*k,-12+24*k),(-.11*k,-12+24*k),(-.33*k,-12+24*k))]
    a=[V((p.x*-1,p.y,-p.z)) for p in tag(1,.1)]
    pair('auxStarter','starter150',(185,-222,-392))

@part
def fuelPumps():
    for race in (False,True):
        r=49 if race else 40;body='nickel' if race else 'alloy';band='red' if race else 'zinc'
        def cast_():
            turn('x',(0,0,5),[(0,r*.9),(0,r+2),(5,r+2),(8,r-2),(22,r*.80),(31,r*.60),(37,r*.30)],Z,40)
            limb([(-10,0,18),(-50,0,15),(-80,0,14)],[21,17,17]);turn("x",(-94,0,14),[(0,17),(14,17)],X,28)
            prism('x',[(-30,14)]+arc(-31,14,9,130,230,6)+[(-12,-4)]+arc(0,14,19,-120,-60,8)+[(12,-4)]+arc(31,14,9,-50,50,6)+[(12,32)]+arc(0,14,19,60,120,8)+[(-12,32)],-100,-90,'x')
            for a in around(6):limb([(r*.88*cos(a),r*.88*sin(a),9),(r*.72*cos(a),r*.72*sin(a),20)],[6,4])
            limb([(-20,0,32),(-70,0,28)],[4,3])
        def holes():
            for y in (-31,31):turn('x',(-105,y,14),[(0,4.6),(30,4.6)],X,16)
        casting(body,cast_,holes,voxel=1.3,soft=4,tris=4600)
        for y in (-31,31):ring('satin111',(-90,y,14),X,.5,8.2,4.8,20)
        # vent, pivot pin, rocker arm
        pin('zinc',(-58,-19,16),(-58,19,16),3.4,12);turn('phosphate',(-20,-r*.62,24),[(0,2.4),(.5,2.4)],V((0,-1,.5)).normalized(),10)
        # crimped diaphragm seam and lower can
        turn('epdm',(0,0,0),[(-1.4,r+.6),(-1.4,r+2.6),(1.4,r+2.6),(1.4,r+.6)],Z,48,True)
        turn(band,(0,0,0),[(1.2,r-4),(1.2,r+3.4),(2.4,r+4),(5.2,r+4),(5.2,r-4)],Z,48,True)
        turn(band,(0,0,0),[(-1.2,r+3.4),(-2.4,r+4),(-4.6,r+4),(-5.4,r+2),(-7,r-.5),(-20,r-1.4),(-26,r-4.5),(-29,r-10),(-30,r*.62),(-34,r*.58),(-36.4,r*.5),(-37,r*.36),(-37,.1),(-1.2,.1)],Z,48)
        turn('satin111' if race else 'zinc',(0,0,-37),[(0,6),(.01,6),(3,5)],-Z,6) if False else None
        for a in around(6,.26):
            p=V((r*.92*cos(a),r*.92*sin(a),10));turn('chrome',p,[(0,4.6),(2.6,4.6),(3.8,3)],Z,18);d=V((cos(a+.6),sin(a+.6),0));pin('phosphate',p+Z*3.8-d*3,p+Z*3.8+d*3,.6,5)
        for s in (-1,1):
            tube('satin111',[(s*12,r*.55,-16),(s*13,r+3,-16)],7.4,14,0)
            turn('brass',(s*14,r+1,-16),[(0,8.8),(8,8.8),(9,7.6)],Y,6)
            tube('brass',[(s*14,r+8,-16),(s*14,r+13,-16),(s*19,r+19,-16),(s*27,r+23.4,-16)],4.3,14,2,1.2)
            e=V((s*27,r+23.4,-16))
            turn('brass',e,[(-3.4,4.4),(-2,5.3),(-.4,5.1),(-.4,3)],V((s*.88,.48,0)).normalized(),16)
        # cast arrows and a lot number so the two ports can be told apart
        label((-34,-15.6,22),-Y,6.5,'41' if race else '40','satin111')
        export('auxFuel' if race else 'auxPump',road=False)

def helix(rc,z,turns,shape,start=0,hand=1,steps=20,bow=0):
    """Swept section. z(t): height, shape: (radial, axial) outline."""
    rows=[];n=int(turns*steps)
    for i in range(n+1):
        t=i/n;a=start+hand*tau*turns*t;h,k=z(t);b=bow*sin(pi*t)**2
        rows.append([V(((rc+x)*cos(a)+b,(rc+x)*sin(a),h+y*k)) for x,y in (shape if hand>0 else shape[::-1])])
    return rows
@part
def spring():
    wire=[(2.35*cos(a),2.35*sin(a)) for a in around(9,.2)]
    flat=[(1.0,1.55),(-1.0,1.55),(-1.0,-1.55),(1.0,-1.55)]
    def coil(sag=0,worn=False):
        lo,hi=6.6,50.3-sag
        def z(t):
            # Dead coil at both ends, open in the middle. Worn springs stack at the bottom.
            u=t*6.4;d=.98
            open_=(hi-lo-2*2.35*2*.98)/(6.4-2*d)
            h=lo+(u*4.6 if u<d else d*4.6+(u-d)*open_ if u<6.4-d else hi-(6.4-u)*4.6-0*lo)
            if u>=6.4-d:h=hi-(6.4-u)*4.6
            if worn:
                s=(h-lo)/(hi-lo);h=lo+(hi-lo)*float(np.interp(s,[0,.41,.65,1],[0,.345,.70,1]))
            return h,1
        return helix(14.2,z,6.4,wire,start=.4,bow=1.0 if worn else 0)
    def hardware(top=60):
        s=top-60
        turn('dark',(0,0,0),[(0,9.4),(0,16.4),(.6,17),(1.8,17),(2.4,16.2),(2.4,12.4),(5,11.8),(5,9.4)],Z,30,True)
        turn('satin111',(0,0,s),[(49.6,9.6),(52,11.2),(52.5,16),(53.3,16.7),(55,16.7),(56,15.4),(56.6,11),(59,9.8),(59.4,8.6),(59.2,4.9),(49.6,4.9)],Z,30,True)
        for q in (0,pi):
            loft('phosphate',[[V((r*cos(q+u),r*sin(q+u),s+h)) for r,h in ((3.2,49.6),(4.8,49.6),(6.4,59.5),(3.2,59.5))] for u in np.linspace(.08,pi-.08,8)])
        turn('steel807',(0,0,s),[(38,3.6),(59,3.6),(60,3)],Z,18)
        loft('satin111',helix(9.6,lambda t:(5.6+(43.4+s)*t+0,1),8.2,flat,hand=-1,steps=14))
    hardware();loft('steel807',coil());pts=None
    # paint dab that identifies the rate
    export('spring',road=False)
    def coloured(rows,pick):
        for i in range(len(rows)-1):
            m=pick(sum(rows[i],V())/len(rows[i]));loft(m,[rows[i],rows[i+1]],cap=i in (0,len(rows)-2))
    for name,sag in (('springWorn513',0),('springSag099',3.6)):
        hardware(60-sag)
        coloured(coil(sag,True),lambda c:'chrome' if c.x>10 and 9<c.z<29 else 'agedIron' if c.z<26 else 'steel807')
        export(name,road=False)
    # Used: same spring, oil stained toward the seat and dulled where the coils touch
    base=[]
    for m,p,n in read('spring'):
        if m!='steel807':base.append((m,p,n));continue
        c=p.mean(1);a=np.arctan2(c[:,1],c[:,0]);k=(c[:,2]<13+3*np.sin(3*a))|(c[:,2]>46.5+1.5*np.sin(2*a))
        base+=[('agedIron',p[k],n[k]),(m,p[~k],n[~k])]
    export('springUsed080',road=False,join=keep(base))
