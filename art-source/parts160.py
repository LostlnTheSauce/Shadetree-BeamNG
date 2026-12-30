"""Fuel, cooling, brake and steering parts, 1.6.0 second pass. Millimetres.
Seats, envelopes, bolt and hose points are those of the meshes they replace."""
exec(open('kit160.py').read())
_f=open('fan160.py').read()
exec(_f[_f.index('def swept'):_f.index('def fan(')]);exec(_f[_f.index('def native('):_f.index("if 'fan' in want")]);exec(_f[_f.index('def block('):_f.index('def counter(')])
want=set(sys.argv[1:])
def part(f):
    if not want or f.__name__ in want:f()
    return f
def out(key,shift=None):export(key,road=False,join=native(key,shift) if shift and native_of(key) else None)
def polar(r,a,z=0):return V((r*cos(a),r*sin(a),z))
def fitting(p,axis,af=15,mat='brass'):
    """Hex pipe fitting with a barb."""
    p=V(p);a=V(axis).normalized();turn(mat,p,[(0,af*.577),(6,af*.577),(7,af*.5)],a,6);turn(mat,p+a*7,[(0,4.6),(4,5.4),(4.6,4.3),(8,5.2),(8.6,4.2),(11,3.6)],a,20)

@part
def regulator():
    # Two port return-less regulator: cast body, bolted diaphragm bonnet, adjusting screw.
    for kind,bonnet in ((1,'satin111'),(2,'blue')):
        def add():
            turn('x',(0,0,-46),[(0,19),(2,21),(20,22),(30,30),(34,36),(38,36.4)],Z,48)
            for s in (-1,1):pin('x',(0,0,-33),(0,s*28,-33),11,24)
            block('x',0,0,-44,30,34,10,3)
        def cut():
            for s in (-1,1):pin('x',(0,s*22,-33),(0,s*40,-33),6.4,20)
        casting('aluminium111',add,cut,voxel=1.0,soft=4,tris=2600)
        for s in (-1,1):fitting((0,s*27.4,-33),(0,s,0),16,'brass')
        turn('epdm',(0,0,-8.4),[(0,36.8),(1.6,36.8)],Z,48)
        turn(bonnet,(0,0,-6.8),[(0,37),(4,37.4),(5.4,36.4),(5.8,28),(8,25.4),(15,22),(20,16),(22,12.4),(25,11.6)],Z,48)
        for a in around(8,.2):hexbolt(polar(32.4,a,-1.4),Z,6.4,3.4,'zinc',True,False);turn('zinc',polar(32.4,a,-8.8),[(0,3.6),(-3,3.6),(-3.4,3)],Z,6)
        turn('zinc',(0,0,18.2),[(0,9.2),(4.4,9.2),(5,8)],Z,6);pin('steel807',(0,0,14),(0,0,28.6),4.4,18)
        block('dark',0,0,28.7,1.1,7.4,.5,0)
        # mounting ear pair under the body
        prism('zinc',[(-30,-15),(30,-15),(30,15),(-30,15)],-49,-47,'z',.4)
        for s in (-1,1):turn('dark',(s*25,0,-46.9),[(0,3.4),(.05,3.3)],Z,18)
        out(f'm4regulator{kind}',(462,-68,-135))

@part
def pump():
    # Electric booster: motor can standing on a cast vane housing.
    for kind,can in ((1,'satin111'),(2,'blue')):
        def add():
            turn('x',(0,0,-46),[(0,24),(2,29),(6,31),(16,31),(20,33)],Z,48)
            for s in (-1,1):pin('x',(s*9,0,-34),(s*9,s*31,-34),10,24)
            block('x',0,0,-36,58,20,14,4)
        def cut():
            for s in (-1,1):pin('x',(s*9,s*24,-34),(s*9,s*40,-34),6.2,20)
        casting('aluminium111',add,cut,voxel=1.0,soft=4,tris=2600)
        for s in (-1,1):fitting((s*9,s*30,-34),(0,s,0),15,'brass')
        for a in around(6,.3):hexbolt(polar(25,a,-46),-Z,5.4,3,'zinc',False,False)
        turn(can,(0,0,-25.6),[(0,33.4),(1.6,34.4),(3,33.4),(38,33.4),(41,32),(43.4,28.4),(44,24)],Z,56)
        turn('dark',(0,0,18.4),[(-.6,25),(1.4,24),(2.6,18),(5,17),(6,14)],Z,40)
        turn('ivory',(0,0,-12),[(0,33.5),(0,33.8),(18,33.8),(18,33.5)],Z,56,True);turn('ember',(0,0,-10),[(0,33.7),(0,33.95),(3,33.95),(3,33.7)],Z,56,True)
        for s,m in ((-1,'dark'),(1,'red')):
            turn('brass',(s*9,0,22),[(0,3.4),(2,3.4),(2,2),(6.8,2)],Z,12);tube(m,[(s*9,0,25.5),(s*14,4,27),(s*24,12,25),(s*33,14,14),(s*36.6,13,-6)],1.5,8,3)
        # saddle strap with two rubber isolated feet
        turn('zinc',(0,0,-22),[(0,34.4),(0,35.6),(9,35.6),(9,34.4)],Z,56,True)
        for s in (-1,1):block('zinc',s*36.6,0,-17.5,4,13,9,.8)
        out(f'm4electricPump{kind}',(450,-205,-115))

def core(kind,race=False):
    """Tanks, tubes, fins and straps. kind 1 brass, 2 and 4 aluminium."""
    tank={1:'dark',2:'satin111',4:'phosphate'}[kind];fin={1:'ash',2:'nickel',4:'nickel'}[kind];tubes={1:'phosphate',2:'satin111',4:'satin111'}[kind]
    for z0,z1,s in ((160,210,1),(-210,-160,-1)):
        def rr(w,d,z,r):return rect(0,0,z,w,d,r,6)
        o=z0 if s>0 else z1
        rows=[rr(720,73,o,8),rr(720,73,o+s*5,8),rr(712,66,o+s*6,10),rr(712,66,o+s*34,16),rr(706,60,o+s*42,18),rr(692,46,o+s*48,18),rr(676,30,o+s*50,14)]
        loft(tank,rows if s>0 else [r[::-1] for r in rows])
        # pressed stiffening beads and the solder / weld seam
        for x in range(-280,281,80):
            if s>0 and abs(x-202)<45:continue
            for q in (-1,1):limb([(x,q*33,o+s*12),(x,q*33.4,o+s*24),(x,q*31,o+s*36)],[2.6,3,2.4],tank,8)
        for q in (-1,1):pin('nickel' if kind>1 else 'agedIron',(-354,q*36,o),(354,q*36,o),1.4 if kind>1 else 1,8)
    for i in range(49):
        x=(i-24)*13.4;loft(tubes,[rect(x,0,z,2.6,47,1.2,2) for z in (-160,160)])
    for i in range(64):
        z=-157.5+i*5;P=[V((-330,-24.5,z)),V((330,-24.5,z)),V((330,24.5,z)),V((-330,24.5,z))];loft(fin,[P,[p+Z*.7 for p in P]])
    for s in (-1,1):
        # side straps, folded, with slotted mounting ears
        prism(tank,[(s*331,-29),(s*346,-29),(s*346,29),(s*331,29)][::s],-160,160,'z',1.2)
        for q in (-1,1):block(tank,s*350,0,q*116,7,30,44,1.6);turn('dark',(s*353.4,0,q*116),[(0,4.6),(.2,4.5)],X*s,16)
def cap(p):
    p=V(p);turn('nickel',p,[(0,24),(0,26),(7,26),(8.4,25),(9,22),(11.5,20),(12.6,15),(12.8,.1)],Z,48)
    for s in (-1,1):
        P=[(s*22,-9),(s*36,-6.5),(s*37.4,0),(s*36,6.5),(s*22,9)];prism('nickel',[(p.x+x,p.y+y) for x,y in P[::s]],p.z+1,p.z+4.6,'z',1)
    turn('ivory',p+Z*12.7,[(0,15),(.35,14.8)],Z,40);letters_top('16 PSI',p+Z*13.1,5.6)
def letters_top(t,p,h,mat='dark'):
    """Flat lettering that reads from the front (-Y)."""
    k=len(bm.verts);bm.verts.ensure_lookup_table();letters(t,0,0,0,h,mat,False,.4,24,.02);bm.verts.ensure_lookup_table()
    for v in bm.verts[k:]:v.co=V((v.co.x,v.co.z,-v.co.y))+p
@part
def radiator():
    for kind in (1,2,4):
        core(kind);turn('nickel' if kind>1 else 'brass',(202,0,206),[(0,29),(6,26),(12,24),(12,21)],Z,40);cap((202,0,218))
        out(f'm4radiator{kind}',(0,650,-313))
    core(1);tube('dark',[(202,0,206),(202,0,222),(202,-14,256),(202,-46,300),(202,-60,324),(202,-60,330)],24,32,2)
    turn('dark',(202,0,206),[(0,31),(5,29),(8,25)],Z,40);turn('nickel',(202,-60,326),[(0,24.6),(2,29),(11,29),(12,27.6),(12,20),(4,19)],Z,40,True);turn('epdm',(202,-60,329),[(0,19.4),(.4,19)],Z,32)
    out('bayRad090')
    turn('nickel',(0,0,0),[(0,22),(0,26),(9,26),(11,25),(12,22),(15,20),(17,15),(17.4,.1)],Z,48)
    for s in (-1,1):prism('nickel',[(x,y) for x,y in [(s*22,-9),(s*36,-6.5),(s*37.4,0),(s*36,6.5),(s*22,9)][::s]],1,5,'z',1)
    turn('ivory',(0,0,17.3),[(0,15),(.4,14.8)],Z,40);letters_top('16 PSI',V((0,0,17.8)),5.6);out('bayRadCap090')

@part
def oil():
    # Spin-on can, drawn shell with a rolled seam, wrench flutes and a printed band.
    n=60
    def shell(r,z,flute=0):return [polar(r-(flute*(.5+.5*cos(15*a))**3),a,z) for a in around(n)]
    loft('ivory',[shell(r,z,f) for r,z,f in ((12,-110,0),(24,-109.6,0),(33,-107.6,0),(37.6,-104,2.2),(39.4,-99,2.6),(40,-90,2.6),(40,-83,1.2),(40,-80,0),(40,-12,0),(39.6,-9,0))])
    turn('blue',(0,0,0),[(-70,39.9),(-70,40.25),(-30,40.25),(-30,39.9)],Z,60,True)
    for z in (-74,-26.8):turn('dark',(0,0,0),[(z,39.9),(z,40.2),(z+1.2,40.2),(z+1.2,39.9)],Z,60,True)
    turn('dark',(0,0,0),[(-9.6,39.4),(-9,41),(-3.6,41),(-2.6,40.2),(-2.4,37),(-3,33),(-4,16),(-4,9.6),(-12,9.6)],Z,60)
    turn('epdm',(0,0,0),[(-3.4,30.5),(-.6,30.5),(0,31.4),(0,35),(-.7,36),(-2.8,36)],Z,60,True)
    for a in around(8):turn('phosphate',polar(23,a,-3.95),[(0,3.4),(.12,3.3)],Z,14)
    for z in (-10.5,-8,-5.5):ring('steel807',(0,0,z),Z,1.2,9.7,8.7,28)
    # name wrapped round the can, twice
    for turn_ in (0,pi):
        for text,z,h in (('SHADETREE',-46,9),('FULL FLOW OIL FILTER',-60,4.6)):
            k=len(bm.verts);letters(text,0,0,z,h,'ivory',False,.5,86,.02);bm.verts.ensure_lookup_table()
            for v in bm.verts[k:]:
                a=v.co.x/40.3-pi/2+turn_;v.co=polar(40.3-v.co.y,a,v.co.z)
    out('oilFilter')
@part
def adapter():
    # 90 degree filter head: round seat, cored passage, square flange to the block.
    def add():
        turn('x',(0,0,-4),[(0,42),(2,43),(16,42),(26,34),(34,24)],Z,56)
        limb([(4,0,18),(50,0,24),(110,0,26)],[27,24,27],'x',28);block('x',122,0,26,30,90,60,6)
        for s in (-1,1):limb([(30,s*26,14),(108,s*30,26)],[6,7],'x',14)
    def cut():
        turn('x',(0,0,-10),[(0,37),(9,37)],Z,56);block('x',142,0,26,12,120,90,0)
    casting('aluminium111',add,cut,voxel=1.3,soft=5,tris=5200)
    turn('satin111',(0,0,0),[(-4.5,37),(-4.5,42.6),(-3,43),(-3,37)],Z,56,True);turn('steel807',(0,0,0),[(-17,8.8),(-16.4,9.6),(0,9.6),(0,6.4),(-17,6.4)],Z,28,True)
    for i in range(6):ring('steel807',(0,0,-14.6+i*2.2),Z,1.1,10.4,9,24)
    for y in (-34,34):
        for z in (8,44):hexbolt((106.6,y,z),-X,12,6)
    turn('zinc',(62,0,47),[(0,10),(5,10),(6,9)],Z,6);out('oilAdapter143')

@part
def cooling_fan():
    # Belt driven fans. Hub, spacer, four bolt circle and tip radius as before.
    # blades lean toward the radiator, clear of the hoses behind them
    def lean(r):return 6*min(1,max(0,(r-38)/62))
    for key,n,m in (('auxFan',5,'dark'),('auxClutch',7,'satin111')):
        clutch=key=='auxClutch'
        turn('dark',(0,0,0),[(-76,16),(-76,22),(-8,22),(-8,30),(-4,30),(-4,16)],Y,36,True)
        # pressed spider: one ring with arms, blades riveted on
        turn('zinc' if not clutch else 'steel807',(0,0,0),[(-4,24),(-4,45),(0,46),(4,46),(4,24)],Y,56,True)
        for i in range(n):
            a=tau*i/n;d=V((cos(a),0,sin(a)));u=V((-sin(a),0,cos(a)))
            def sec(r,w,p,c):return [d*r+u*(q*w)+Y*(q*w*sin(p)+c*(1-4*q*q)+lean(r)) for q in np.linspace(-.5,.5,9)]
            rows=[]
            for r,w,p,c in ((38,24,.08,0),(56,28,.22,1.5),(76,48,.42,4),(100,62,.46,6),(130,70,.42,7),(160,74,.37,7),(186,74,.33,6),(199,66,.31,5),(203,50,.30,4)):
                top=sec(r,w,p,c);rows.append([q+Y*1 for q in top]+[q-Y*1 for q in top[::-1]])
            loft(m,rows)
            loft('zinc' if not clutch else 'steel807',[[d*r+u*(q*w)+Y*(q*w*sin(p)+h+lean(r)) for q,h in ((-.5,2.6),(.5,2.6),(.5,-2.6),(-.5,-2.6))] for r,w,p in ((40,26,.08),(62,26,.24),(84,20,.40),(92,10,.44))])
            for r,q,p in ((52,-7,.18),(52,7,.18),(76,-5,.36),(76,5,.36)):
                c=d*r+u*q+Y*(q*sin(p)+lean(r));turn('zinc',c+Y*2.4,[(0,3.4),(1.4,3),(2.2,1.6)],Y,12);turn('zinc',c-Y*2.4,[(0,3.4),(-1.4,3),(-2.2,1.6)],Y,12)
        if clutch:
            turn('aluminium111',(0,0,0),[(4,26),(6,47),(15,48),(15,40),(38,40),(41,36),(42,24),(43.6,22),(44,14)],Y,56)
            for i in range(28):
                a=tau*i/28;d=V((cos(a),0,sin(a)));u=V((-sin(a),0,cos(a)))
                loft('aluminium111',[[d*r+u*w+Y*h for w,h in ((-.9,y0),(.9,y0),(.6,y1),(-.6,y1))] for r,y0,y1 in ((22,38,43.6),(38,16,43),(48,16,38))])
            pts=[V((r*cos(t),46,r*sin(t))) for t in np.linspace(0,tau*3,90) for r in [4+t*.55]];loft('brass',circular(pts,[.9]*90,6))
            for a in around(4):hexbolt((36*cos(a+.4),5,36*sin(a+.4)),-Y,8,4,'zinc',False,False)
        else:
            turn('satin111',(0,0,0),[(4,31),(14,31),(16,29),(23,29),(24,27),(24,10)],Y,48);turn('dark',(0,23.6,0),[(0,9.8),(.5,9.6)],Y,28)
        out(key)

@part
def master():
    # Vacuum booster, twin bore casting, moulded reservoir. +Y is toward the front of the car.
    turn('phosphate',(0,0,0),[(-66,20),(-66,60),(-64,68),(-58,74),(-46,84),(-36,89),(-31,90)],Y,72)
    turn('zinc',(0,0,0),[(-32,89),(-32,94),(-29,94),(-28,92),(-26,94),(-24,94),(-24,89)],Y,72,True)
    turn('phosphate',(0,0,0),[(-25,90),(-20,89.4),(-10,84),(0,74),(5,62),(7,52),(9,46),(11,44),(11,20)],Y,72)
    for a in around(10,.31):block('phosphate',87*cos(a),-13,87*sin(a),9,9,9,2)
    pin('zinc',(52,3,30),(52,17,30),7,18);turn('epdm',(52,9,30),[(0,9),(5,9),(6,7.6)],Y,24);tube('epdm',[(52,14,30),(52,24,30),(60,28,40)],5,12,2)
    def add():
        limb([(0,18,0),(0,60,0),(0,120,0),(0,139,0)],[22,21,19,16],'x',28)
        prism('x',[(-37,-10),(37,-10),(37,10),(24,20),(-24,20),(-37,10)],10,20,'y',2);block('x',0,72,15,34,118,18,4)
        for y in (46,100):pin('x',(0,y,0),(-31,y,0),9,20)
    casting('aluminium111',add,None,voxel=1.1,soft=5,tris=4200)
    turn('zinc',(0,138,0),[(0,15),(9,15),(11,13)],Y,6)
    for y in (46,100):
        turn('brass',(-30,y,0),[(0,7),(6,7),(7,6)],-X,6)
        tube('nickel',[(-36,y,0),(-37.4,y,-2),(-37.4,y+4,-16)],2.4,10,2)
    for s in (-1,1):hexbolt((s*30,20,0),Y,11,7)
    # translucent reservoir with two caps, seam and level marks
    rows=[rect(0,65,z,w,d,r,6) for z,w,d,r in ((24,58,126,14),(27,66,134,16),(46,72,142,18),(48,74,146,18),(50,74,146,18),(52,72,142,18),(66,70,138,18),(71,62,128,16),(73,52,118,12))];loft('ivory',rows)
    for y in (30,102):
        turn('dark',(0,y,72),[(0,24),(2,27),(4,27),(5,25.4),(16,25),(19,23),(20,18),(20,.1)],Z,44)
        for a in around(18):pin('dark',(25*cos(a),y+25*sin(a),78),(25*cos(a),y+25*sin(a),87),1.5,6)
    letters('MAX',36.2,0,0,0.1) if False else None
    for z,w in ((62,16),(36,16)):block('dark',36,66,z,.6,w,1.2,.1)
    out('r6master1')

@part
def steering_box():
    # Recirculating ball box. Same four hold downs, input shaft and pitman arm reach.
    for kind,lid in ((1,'dark'),(2,'blue'),(3,'red')):
        def add():
            limb([(0,-66,0),(0,-20,0),(0,40,0),(0,62,0)],[38,40,40,36],'x',30)
            turn('x',(0,14,-58),[(0,27),(4,29),(30,33),(80,40),(104,46)],Z,40)
            for x in (-46,46):
                for y in (-50,50):pin('x',(x,y,-44),(x,y,49),13.6,24);limb([(x*.5,y*.6,0),(x,y,-10)],[20,14],'x',16);limb([(x*.4,y*.5,30),(x,y,34)],[16,12],'x',16)
        def trim():
            block('x',0,0,66,200,200,30,0);block('x',0,-110,0,90,80,90,0);block('x',0,108,20,90,88,90,0)
        casting('iron111',add,trim,voxel=1.6,soft=5,tris=6000)
        prism(lid,[(-60,-52),(-50,-63),(50,-63),(60,-52),(60,52),(50,63),(-50,63),(-60,52)],50.6,57,'z',1.4)
        turn(lid,(0,14,56),[(0,34),(3,32),(6,22),(8,18)],Z,44);turn('zinc',(0,14,63.6),[(0,12),(6,12),(7,10.6)],Z,6);pin('steel807',(0,14,66),(0,14,78),5.4,20);block('dark',0,14,78,1.4,9,.6,0)
        for x in (-46,46):
            for y in (-50,50):turn('phosphate',(x,y,57),[(0,14),(2.4,14),(3,13)],Z,28);hexbolt((x,y,60),Z,19,12,'zinc',False)
        # input end: adjuster ring, seal, splined shaft
        turn('agedIron',(0,0,0),[(-66,34),(-74,34),(-76,32),(-78,24),(-78,15)],Y,44);turn('zinc',(0,0,0),[(-68,37.4),(-73,37.4),(-73,33),(-68,33)],Y,8,True)
        turn('satin111',(0,0,0),[(-76,13.4),(-92,13.4),(-92,.1)],Y,30)
        for a in around(24):pin('satin111',(13.4*cos(a),-81,13.4*sin(a)),(13.4*cos(a),-91.6,13.4*sin(a)),.9,5)
        turn('agedIron',(0,0,0),[(60,34),(70,34),(74,31),(77,24),(77,.1)],Y,44)
        # sector shaft and forged pitman arm
        pin('steel807',(0,14,-58),(0,14,-88),15,28)
        def arm():
            turn('x',(0,14,-86),[(0,25),(2,27),(20,27),(22,25)],Z,36);limb([(0,18,-76),(24,58,-80),(58,92,-90),(74,107,-92)],[15,12,11,13],'x',20);turn('x',(74,107,-103),[(0,15),(1.6,16.6),(20,16.6),(22,15)],Z,32)
        casting('agedIron',arm,lambda:pin('x',(74,107,-120),(74,107,-60),7.4,24),voxel=1.2,soft=5,tris=3000)
        turn('zinc',(0,14,-86),[(0,19),(-3,19),(-3,17),(-17,16),(-19,14)],Z,6)
        out(f'r6box{kind}')

@part
def knuckle():
    # Forged spindle. Ball joint tapers at z -140 and 143, steering arm to the tie rod end.
    def add():
        limb([(-22,0,-136),(-20,0,-90),(-14,0,-44),(-10,0,0),(-14,0,44),(-26,0,92),(-22,0,140)],[25,22,27,38,26,18,22],'x',26)
        turn('x',(0,0,0),[(-30,38),(-24,47),(-6,49),(0,48),(4,42)],X,48);turn('x',(0,0,0),[(0,36),(14,30),(26,26)],X,40)
        limb([(-14,-20,-20),(-16,-67,-42),(-22,-120,-64),(-23,-152,-72)],[22,15,13,16],'x',20)
        for a in around(4,.5):pin('x',(-22,37*cos(a),37*sin(a)),(-4,37*cos(a),37*sin(a)),9,18)
    def cut():
        pin('x',(-22,0,-200),(-22,0,-100),9.5,24);pin('x',(-22,0,104),(-22,0,220),8.4,24);pin('x',(-23,-152,-110),(-23,-152,-40),7,20)
        block('x',-22,0,-168,90,90,20,0);block('x',-22,0,171,90,90,20,0)
        for a in around(4,.5):pin('x',(-12,37*cos(a),37*sin(a)),(4,37*cos(a),37*sin(a)),4.6,18)
    casting('iron111',add,cut,voxel=1.6,soft=5,tris=7000)
    turn('satin111',(0,0,0),[(24,25.4),(30,25.4),(31,24),(50,24),(56,18),(72,17.6),(73,14),(86,14),(87,12.6),(87,.1)],X,48)
    for i in range(6):ring('steel807',(74+i*2,0,0),X,1.1,14.6,13,28)
    turn('dark',(86.9,0,0),[(0,3),(.2,2.9)],X,14)
    for z,s in ((-158,-1),(161,1)):ring('satin111',(-22,0,z),Z*s,1.4,17,9.6,32)
    out('r6knuckle1')
