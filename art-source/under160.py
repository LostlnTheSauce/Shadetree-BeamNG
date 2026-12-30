"""Under the car, 1.6.0: bellhousing face, wheel cylinder, automatic valve body and filter.
Same frames, envelopes and bolt seats as the meshes they replace. Millimetres."""
exec(open('kit160.py').read())
want=set(sys.argv[1:])
def part(f):
    if not want or f.__name__ in want:f()
    return f
SEATS=[(s*x,z) for s in (-1,1) for x,z in ((202,-428),(175,-490),(110,-546))]
@part
def bell():
    # Lower half of the cast housing around the crank at z -379. Engine side y -318.
    C=-379
    def ringpart(r0,r1,y0,y1,a0,a1,n=56):
        rows=[]
        for i in range(n+1):
            a=radians(a0+(a1-a0)*i/n);c,s=cos(a),sin(a)
            rows.append([V((r*c,y,C+r*s)) for r,y in ((r0(a),y0),(r1(a),y0),(r1(a),y1),(r0(a),y1))])
        loft('x',rows)
    k=lambda q:(lambda a:q)
    outer=lambda a:192+5*cos(2*a)+sum(17*math.exp(-((a%tau-atan2(z-C,x)%tau)/.115)**2) for x,z in SEATS)
    def shape():
        ringpart(k(150),outer,-318,-332,-191,11)            # engine flange
        ringpart(k(155),lambda a:184+4*cos(2*a),-328,-352,-190,10)  # wall
        ringpart(k(146),k(172),-346,-378,-189,9)            # tapering tail
        for x,z in SEATS:
            d=V((x,0,z-C)).normalized();turn('x',(x,-318,z),[(0,17),(3,18),(52,17),(61,14.4)],-Y,26)
            limb([(x,-352,z),(x-d.x*30,-360,z-d.z*30)],[11,8])
        # stiffening ribs fan out from the tail to the flange
        for a in (-168,-152,-122,-106,-90,-74,-58,-28,-12):
            c,s=cos(radians(a)),sin(radians(a))
            limb([(186*c,-332,C+186*s),(178*c,-350,C+178*s),(166*c,-370,C+166*s)],[4.6,4.4,3.6])
        # inspection cover lip and starter pocket on the right
        limb([(-70,-334,-556),(0,-334,-570),(70,-334,-556)],[6.5,6.5,6.5])
        for s in (-1,1):limb([(s*190,-326,-352),(s*193,-326,-341)],[9,6])
    def cut():
        turn('x',(0,-300,C),[(0,147),(110,140)],-Y,72)
        for x in (-30,30):pin('x',(x,-300,-566),(x,-345,-566),3.4,12)
    casting('agedIron',shape,cut,voxel=2.6,soft=5,tris=15000)
    for x,z in SEATS:
        # spot faced seat, the bolt itself is drawn by the game
        turn('steel807',(x,-379,z),[(-.5,15.4),(7,15.4),(7.6,14.8),(7.6,6.2),(-.5,6.2)],-Y,30,True)
        ring('phosphate',(x,-386.6,z),-Y,3.4,14.2,6.4,28)
        ring('zinc',(x,-389.2,z),-Y,.8,13.6,7,24)
    for x,z in ((-141,-505),(141,-505)):
        turn('steel807',(x,-316.4,z),[(-2,5.6),(1.8,5.6)],-Y,16)  # dowels
    # stamped dust shield in the open lower half
    def shield(y,r):return [V((r*cos(radians(a)),y,C+r*sin(radians(a)))) for a in range(-176,-3,6)]
    label((0,-353.5,-548),-Y,9,'3859','agedIron')
    export('bell230',road=False)

@part
def cylinder():
    # Double ended drum brake wheel cylinder, boots at the ends, links to the shoes.
    def body():
        turn('x',(0,-28,0),[(0,14.6),(1,15.6),(9,15.6),(12,13.4),(44,13.4),(47,15.6),(55,15.6),(56,14.6)],Y,32)
        turn('x',(6,0,0),[(0,14),(8,14),(11.4,13)],X,28)
        for y,z in ((-15,-12.6),(15,-12.6),(0,14.6)):limb([(8,y*.7,z*.6),(12.6,y,z)],[7,6.4])
        limb([(3,17,11),(5,17,17)],[7,6])
    casting('iron111',body,voxel=.8,soft=4,tris=3600)
    turn('steel807',(17,0,0),[(0,12),(1.6,12),(2,11.6),(2,.1)],X,28)
    # backing plate bolts and the fluid inlet
    for y,z in ((-15,-12.6),(15,-12.6)):turn('phosphate',(17.6,y,z),[(0,3.6),(1.3,3.6),(1.3,2.1),(.4,2.1),(.4,.1)],X,16)
    turn('brass',(18.4,0,0),[(0,6),(1.4,6)],X,6);turn('phosphate',(19.4,0,0),[(0,3),(.6,3),(.6,1.9),(.1,.1)],X,16)
    # bleeder with its rubber cap
    a=V((.25,0,1)).normalized();turn('zinc',(5,17,17.6),[(-1,4.6),(3.4,4.6)],a,6);turn('zinc',(5.8,17,21),[(0,2.6),(3.6,2.6)],a,12);turn('epdm',(6.2,17,22.6),[(0,3.6),(1.4,3.7),(2.6,2.8),(3.6,1.6)],a,14)
    for s in (-1,1):
        d=Y*s
        # rolled lip dust boot with two folds
        turn('epdm',(0,s*26,0),[(-2,14),(-2,16.9),(1.4,17.2),(2.8,16.4),(3.4,14.6),(5,15.2),(6.4,14.2),(6.8,11.8),(8,12.2),(9,10.8),(9.2,7.2),(5,7)],d,32,True)
        # shoe link: round shank, flattened slotted tip that holds the web
        pin('zinc',(0,s*32,0),(0,s*38,0),5.6,20)
        for q in (-1,1):
            loft('agedIron',[[V((q*2.6+x,s*36.5,z)) for x,z in ((-1.9,-5),(1.9,-5),(1.9,5),(-1.9,5))],[V((q*3.2+x,s*47.8,z)) for x,z in ((-1.7,-6.2),(1.7,-6.2),(1.7,6.2),(-1.7,6.2))]])
        loft('zinc',[[V((x,s*36,z)) for x,z in ((-4.6,-5.2),(4.6,-5.2),(4.6,5.2),(-4.6,5.2))],[V((x,s*40,z)) for x,z in ((-4.8,-5.6),(4.8,-5.6),(4.8,5.6),(-4.8,5.6))]])
    # keep the old outline so the backing plate clip lands where it did
    tube('agedIron',[(-14,-21,0),(-20,-23,0),(-23,-30,0)],1.4,8,1);tube('agedIron',[(-14,21,0),(-20,23,0),(-23,30,0)],1.4,8,1)
    export('r6cylinder1',road=False)

VSEAT=[(-82,-116),(-82,116),(82,116),(82,-116)]
@part
def valve():
    # Two piece hydraulic control assembly. Underside at z -23 faces the mechanic.
    def upper():
        prism('x',[(-99,-104),(-70,-134),(72,-134),(99,-112),(99,86),(84,96),(84,134),(-60,134),(-99,112)],-11,0)
        for y in (-92,-58,-24,10,44,78):limb([(-96,y,-8),(96,y,-8)],[7.4,7.4])
    casting('alloy',upper,voxel=1.9,soft=3,tris=5200)
    # separator plate shows as a bright line all the way round
    prism('satin111',[(-97,-103),(-69,-132),(71,-132),(97,-111),(97,85),(82,95),(82,132),(-59,132),(-97,111)],-12.4,-11)
    # lower casting with worm tracks milled between the ridges
    out=[(-92,-96),(-66,-124),(66,-124),(92,-104),(92,80),(76,92),(76,124),(-54,124),(-92,104)]
    tracks=[[(-70,-70),(-30,-70),(-30,-96),(20,-96)],[(-74,-40),(-10,-40),(-10,-66),(38,-66),(38,-84)],[(-60,-8),(-60,-22),(26,-22),(26,-46),(66,-46)],
            [(-70,20),(-22,20),(-22,4),(52,4),(52,-18)],[(-66,52),(-40,52),(-40,36),(34,36),(34,22),(66,22)],[(-50,84),(-2,84),(-2,62),(50,62)],[(-30,106),(30,106),(30,86),(58,86)]]
    def lower():
        prism('x',out,-19.6,-12.4)
        for x,y in VSEAT:turn('x',(x,y,-12),[(0,12),(6.6,11.4)],-Z,24)
    def mill():
        for t in tracks:
            for a,b in zip(t,t[1:]):
                x0,x1=sorted((a[0],b[0]));y0,y1=sorted((a[1],b[1]));w=4.2
                prism('x',[(x0-w,y0-w),(x1+w,y0-w),(x1+w,y1+w),(x0-w,y1+w)],-24,-15.4)
        for x,y in VSEAT:pin('x',(x,y,-30),(x,y,-10),4.6,16)
    casting('alloy',lower,mill,voxel=1.6,soft=2,tris=9000)
    # check balls and orifices at the ends of the passages
    for i,t in enumerate(tracks):
        x,y=t[0];pin('dark',(x,y,-15.5),(x,y,-15.2),2.6,14);x,y=t[-1]
        if i%2:ball((x,y,-17.2),3.1,'chrome',8)
        else:pin('dark',(x,y,-15.5),(x,y,-15.2),2,12)
    # spool bores: plugs and retaining plates along both edges
    for i,y in enumerate((-92,-58,-24,10,44,78)):
        for s in (-1,1):
            if s>0 and y==78:continue
            turn('brass' if (i+s)%3==0 else 'satin111',(s*93,y,-8),[(0,5.6),(5.6,5.6),(6.6,4.8),(6.6,2.4),(4,2.2),(4,.1)],X*s,20)
        pad('zinc',-90,y,-21.4,11,15,2,2,.3);turn('phosphate',(-90,y,-21.4),[(0,3.1),(1.4,3)],-Z,14)
    # accumulator cover, solenoid, connector and loom
    pad('satin111',46,104,-22.2,50,27,3.2,8,.6)
    for x in (28,64):hexbolt((x,104,-22.0),-Z,5.6,1,'zinc',washer=False,mark=False)
    turn('phosphate',(4,-108,-17.4),[(0,7.6),(3,8.4),(26,8.4),(28,7.4)],X,24);turn('satin111',(33,-108,-17.4),[(0,6),(9,6),(9,3),(14,3)],X,20)
    turn('ivory',(-14,-108,-17.4),[(0,5.4),(17,6.4)],X,18)
    tube('oxide',[(-14,-106,-18.6),(-40,-108,-20),(-64,-92,-20.6),(-76,-64,-20.6),(-78,-34,-20.6)],1.05,8,2);tube('epdm',[(-14,-110,-18.6),(-42,-112,-20),(-67,-95,-20.8),(-79,-66,-20.8),(-81,-34,-20.6)],1.05,8,2)
    # manual valve link and detent spring
    pin('steel807',(70,86,-15),(70,130,-15),3.6,18)
    for y in (96,110,122):ring('steel807',(70,y,-15),Y,4,5.4,3.6,18)
    loft('zinc',[[V((x,y,z)) for x,y,z in ((84,30,-20.2),(91,30,-20.2),(91,30,-21.2),(84,30,-21.2))],[V((x,y,z)) for x,y,z in ((84,62,-20.6),(91,62,-20.6),(91,62,-21.6),(84,62,-21.6))],[V((x,y,z)) for x,y,z in ((85,84,-16),(90,84,-16),(90,84,-17),(85,84,-17))]])
    hexbolt((87.5,36,-21.2),-Z,7,1.2,'zinc',washer=False,mark=False)
    # filter pickup port
    turn('steel807',(43,-36,-19.4),[(0,15),(2.6,15),(3.6,14),(3.6,11.6),(0,11.6)],-Z,30,True);pin('dark',(43,-36,-19.6),(43,-36,-20),11.6,24)
    for x,y in ((-20,-116),(58,-6),(-56,70),(6,48),(-4,-10),(58,-90)):hexbolt((x,y,-19.6),-Z,6.6,2.4,'zinc',washer=False,mark=False)
    export('at060Valve',road=False)

@part
def filter():
    for clog in (False,True):
        def out(k):return [V((x*k,y*k,0)) for x,y in [(-89,-60),(-62,-87),(62,-87),(89,-60)]+[(89,58),(60,87),(-60,87),(-89,58)]]
        def lay(k,z):return [p+V((0,0,z)) for p in out(k)]
        # crimped two part pan: deep upper shell, rolled hem, woven screen window
        loft('zinc',[lay(.86,1.2),lay(.905,.2),lay(.93,-4),lay(.935,-9),lay(.97,-10.4),lay(1,-11.2),lay(1,-13.6),lay(.975,-14.6),lay(.93,-14.4)],cap=False)
        face('zinc',[bm.verts.new(p) for p in lay(.86,1.2)])
        for j in (-1,0,1):
            tube('zinc',[(-52,j*44,1.2),(52,j*44,1.2)],2.6,10,0)
        loft('zinc',[lay(.93,-14.4),lay(.885,-15.2),lay(.875,-13.2)],cap=False)
        face('oil' if clog else 'grain',[bm.verts.new(p) for p in lay(.88,-13.4)][::-1])
        # screen wires and the bridge ribs that hold them
        n=22
        for i in range(n+1):
            x=-76+152*i/n;y=75-max(0,abs(x)-52)*1.0
            pin('phosphate' if clog else 'brass',(x,-y,-13.9),(x,y,-13.9),.42,5)
        for i in range(n+1):
            y=-75+150*i/n;x=76-max(0,abs(y)-50)*1.0
            pin('phosphate' if clog else 'brass',(-x,y,-14.2),(x,y,-14.2),.42,5)
        for x in (-38,0,38):
            loft('zinc',[[V((x+q*4,y,z)) for q,z in ((-1,-14.4),(1,-14.4),(.6,-16.6),(-.6,-16.6))] for y in (-77,77)])
        # neck and O ring
        turn('zinc',(43,-36,0),[(0,27),(2,24),(3,21),(10,20.4),(10.6,19.6),(10.6,16.6),(1,16.6)],Z,36,True);turn('epdm',(43,-36,5),[(0,20.6),(.8,22.7),(3.2,22.7),(4,20.6)],Z,36,True);pin('dark',(43,-36,1.4),(43,-36,1.6),16.6,24)
        if clog:
            rng=random.Random(8)
            # clutch dust settles against the ribs, with bright slivers in it
            for i in range(26):
                x=rng.choice((-38,0,38))+rng.uniform(-9,9);y=rng.uniform(-60,60);q=rng.uniform(4,10)
                loft('scuff' if i%3 else 'oil',[[V((x+q*k*cos(a)*(1+.3*sin(3*a+i)),y+q*k*1.5*sin(a)*(1+.25*cos(2*a+i)),z)) for a in around(12)] for k,z in ((1,-13.6),(.8,-14.9),(.35,-15.5))])
            for i in range(26):
                x,y=rng.uniform(-60,60),rng.uniform(-62,62);a=rng.uniform(0,pi);d=V((cos(a),sin(a),0))*rng.uniform(.8,2.4);p=V((x,y,-15.6));pin('brass' if i%4 else 'chrome',p-d,p+d,.32,5)
        export('at060'+('Clog' if clog else 'Filter'),road=False)
