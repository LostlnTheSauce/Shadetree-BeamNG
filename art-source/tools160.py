"""Hand and test tools, 1.6.0. Same axes, lens ends, dial faces and outline as before.
Gauge dials are carried over because live needles are drawn on top of them. Millimetres."""
exec(open('kit160.py').read())
import subprocess,tempfile
want=set(sys.argv[1:])
def part(f):
    if not want or f.__name__ in want:f()
    return f
def original(key):
    s=subprocess.run(['git','show','4ca5100:'+(SHOP/f'stg_{key}.dae').as_posix()],capture_output=True,text=True,check=True).stdout
    d=Path(tempfile.mkdtemp());(d/f'stg_{key}.dae').write_text(s);return read(key,d)
def only(parts,test):
    o=[]
    for m,p,n in parts:
        k=np.array([test(m,q) for q in p.mean(1)],bool) if len(p) else np.zeros(0,bool)
        if k.any():o.append((m,p[k],n[k]))
    return o
def rrect(cx,cy,w,h,r,n=5):
    p=[]
    for i,(sx,sy) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
        for j in range(n+1):
            a=(i+j/n)*pi/2;p.append((cx+sx*(w/2-r)+r*cos(a),cy+sy*(h/2-r)+r*sin(a)))
    return p
def shell_y(mat,rows,cap=True):
    """Rounded body along Y. rows: y, centre x, centre z, width, height, corner radius."""
    loft(mat,[[V((x,y,z)) for x,z in rrect(cx,cz,w,h,r)][::-1] for y,cx,cz,w,h,r in rows],cap)
def shell_z(mat,rows,cap=True):
    loft(mat,[[V((x,y,z)) for x,y in rrect(cx,cy,w,h,r)] for z,cx,cy,w,h,r in rows],cap)
def flex(points,r,mat='rubber',end=None):tube(mat,points,r,12,3)
def jack(p,d,r=4,l=11,mat='brass'):
    p=V(p);d=V(d).normalized();turn(mat,p,[(0,r*1.45),(l*.55,r*1.45)],d,6);turn(mat,p,[(l*.55,r*1.1),(l*.62,r*1.2),(l,r)],d,18)

@part
def timing():
    # Pistol grip strobe: moulded case, chrome bezel, thick lens, dial back, trigger.
    def case():
        shell_y('x',[(-70,0,64,30,30,14),(-62,0,64.5,40,38,16),(-20,0,64.5,43,40,15),(38,0,64.5,42,39,16),(62,0,65,45,43,20)])
        limb([(0,-20,56),(0,-25,34),(0,-31,14)],[15,14,14.6])
        limb([(0,-6,50),(0,-16,40)],[9,9])
    casting('red',case,voxel=1.5,soft=5,tris=5200,paint=lambda c,n:'epdm' if c.z<45 else None,split=[((0,0,45),(0,0,1))])
    turn('epdm',(0,58,65),[(0,20),(1,23.4),(6,24.6),(19,24.6),(22,23),(22,19),(14,18.6)],Y,40)
    turn('chrome',(0,80,65),[(0,18.4),(1.4,21.6),(2.4,21.6),(3,20.6),(2,18),(-14,8),(-14,.1)],Y,40)
    turn('glass',(0,81,65),[(0,18.2),(1.2,17.6),(2,12),(2.3,.1)],Y,32)
    for a in around(12):
        c=V((24.3*cos(a),0,24.3*sin(a)));pin('epdm',(c.x,64,65+c.z),(c.x,77,65+c.z),1.5,8)
    # moulding seam, trigger, vents
    loft('epdm',[[V((s*.35,y,z)) for s,z in ((-1,86),(1,86),(1,85),(-1,85))] for y in (-58,56)]) if False else None
    casting('epdm',lambda:limb([(0,-6,45),(0,-3.4,38),(0,-6.6,30)],[4.8,5,4.4]),voxel=.9,soft=3,tris=500)
    for i in range(5):pad('phosphate',0,2+i*7,84.3,26-abs(i-2)*2,2.6,1.1,1.2,.2)
    # advance dial at the back with ticks and a pointer
    turn('epdm',(0,-69,64),[(0,16),(4,17.4),(13,16.4),(15,14.6),(15.6,.1)],-Y,36)
    for a in around(24):
        d=V((cos(a),0,sin(a)));pin('epdm',V((0,-73,64))+d*17,V((0,-81,64))+d*16.3,.9,6)
    pin('ivory',(0,-84.8,66),(0,-84.8,77),.9,6)
    for i in range(-4,5):
        a=pi/2+i*.33;d=V((cos(a),0,sin(a)));pin('ivory',V((0,-69.4,64))+d*17.4,V((0,-69.4,64))+d*(20.2 if i%2 else 21.6),.5,5)
    # grip ribs, lead strain relief
    for i in range(6):
        z=36-i*4.4;y=-24.5-i*1.25;turn('phosphate',(0,y,z),[(-.8,14.2),(0,15),(.8,14.2)],V((0,.28,1)).normalized(),28,True)
    turn('rubber',(0,-32,3.4),[(-2,7),(2,7.4),(4,6.2)],Z,16)
    export('p5timing',road=False)

@part
def infrared():
    def case():
        shell_y('x',[(-59,0,58,30,26,9),(-52,0,58,40,34,11),(-10,0,58,42.6,35,11),(30,0,58,39,33,13),(60,0,59,31,29,14)])
        limb([(0,-22,48),(0,-28,28),(0,-34,16)],[14.6,13.2,14])
        shell_z('x',[(1.5,0,-35,30,45,9),(14,0,-33,30,42,10),(20,0,-31,27,34,11)])
    casting('dark',case,voxel=1.4,soft=5,tris=5200,paint=lambda c,n:'tool160' if c.z>49 and -49<c.y<50 else None,split=[((0,0,49),(0,0,1)),((0,-49,0),(0,1,0)),((0,50,0),(0,1,0))])
    # lens tube, recessed optic, two aiming dots
    turn('epdm',(0,57,60),[(0,14),(1,16),(14,15.4),(19,14.6),(20.4,13.4),(20.4,10.4),(12,8.6)],Y,36)
    turn('glass',(0,70,60),[(-1,8.7),(.6,7),(1.6,.1)],Y,28);turn('phosphate',(0,71,60),[(0,10),(1,10),(1,8.8),(0,8.8)],Y,28,True)
    pin('red',(0,75.5,72.2),(0,77.4,72.2),1.5,12)
    # display with a bezel at the back, two buttons
    shell_y('epdm',[(-57,0,58,34,27,6),(-60,0,58,37,29.4,6),(-61.6,0,58,36,28.4,6)])
    shell_y('glass',[(-61,0,60,28,17,2),(-62.2,0,60,27.4,16.4,2)])
    for s in (-1,1):shell_y('phosphate',[(-61,s*8.5,48.4,9,4,1.8),(-62.4,s*8.5,48.4,8.4,3.4,1.6)])
    casting('red',lambda:limb([(0,-9,47),(0,-5.6,40),(0,-10,32)],[4.4,4.8,4]),voxel=.9,soft=3,tris=420)
    for i in range(5):pad('epdm',0,-30+i*7.4,74.8,25,2.8,1.2,1.3,.25)
    for i in range(5):
        z=38-i*4.2;turn('epdm',(0,-25-i*1.2,z),[(-.8,13.4),(0,14.2),(.8,13.4)],V((0,.3,1)).normalized(),26,True)
    pad('phosphate',0,-35,1,24,38,.7,5)
    export('p5infrared',road=False)

@part
def magnet():
    # Telescopic pick up: knurled cushion grip, three draws, magnet in a steel cup.
    z=11
    turn('blue',(0,-91,z),[(0,7),(1.4,10.6),(4,12),(10,12.6),(16,11.4),(30,11),(46,11.8),(54,12.6),(58,11.4),(59,8)],Y,32)
    for i in range(9):turn('epdm',(0,-79+i*4.6,z),[(-.9,11.2),(0,12.1),(.9,11.2)],Y,28,True)
    turn('satin111',(0,-91.6,z),[(0,4),(.8,5),(1.6,5)],Y,20)
    for a,b,r in ((-33,2,5.4),(0,34,4.5),(32,62,3.6)):
        turn('chrome',(0,a,z),[(0,r),(b-a-1.4,r),(b-a-.6,r+.45),(b-a,r+.2),(b-a,r-.8)],Y,24)
    pad('chrome',0,-6,z+4.9,3.4,40,2,1.5,.4)
    turn('satin111',(0,77,z-9.4),[(0,15.6),(1,17),(14,17),(17,15.6),(18.6,12),(19,4)],Z,40)
    turn('phosphate',(0,77,z-9.4),[(0,15.4),(-.6,14.8),(-.6,.1)],Z,36);ring('satin111',(0,77,z-10.1),-Z,.5,15,12.6,36)
    turn('steel807',(0,59,z),[(0,4.6),(5,6)],Y,18)
    export('p5magnet',road=False)

def gauge_can(cx,cy,r,top):
    turn('epdm',(cx,cy,0),[(0,r-3),(2.4,r),(top-9,r),(top-7,r-1.2)],Z,48)
@part
def vacuum():
    keepers=only(original('p5vacuum'),lambda m,q:m not in ('brass',) and q[1]>-8.5 and q[2]>1 and hypot(q[0],q[1]-32)<41 or m=='brass' and q[2]>28)
    # brass stem out of the case, black hose, tapered manifold tip
    turn('brass',(0,-7,12),[(-3,8.4),(1,8.4),(2,7),(9,7)],-Y,6);turn('brass',(0,-16,12),[(0,4.6),(3,5.4),(4,4.4),(7,5.2),(8,4.2),(12,4.8)],-Y,18)
    flex([(0,-20,12),(0,-52,12),(-3,-76,12),(-24,-78,12),(-35,-62,12),(-36,-42,12)],4.3)
    turn('nickel',(0,-24,12),[(-2,5),(-1.4,5.6),(1.4,5.6),(2,5)],-Y,20,True)
    turn('brass',(-36,-42,12),[(0,5.4),(4,5.4),(5,4.2),(9,5),(10,3.8),(14,4.6),(15,3.4),(20.5,3)],Y,20)
    export('p5vacuum',road=False,join=keep(keepers))
@part
def compression():
    keepers=only(original('p5compression'),lambda m,q:not(m=='brass' and q[2]<22.05) and not(m=='rubber' and (q[1]<-16.2 or q[0]>28.5)))
    # release valve block under the dial, quick coupler, 14 mm adapter with O ring
    casting('satin111',lambda:(shell_y('x',[(-29,0,12,24,14,5),(-26,0,12,30,17,6),(-4,0,12,30,17,6)]),limb([(-14,-19,12),(14,-19,12)],[8.6,8.6])),voxel=1,soft=3,tris=1500)
    turn('brass',(-14,-19,12),[(5,4.6),(8,4.6),(9,3.2),(13,3)],-X,16);pin('zinc',(-26,-19,12),(-28.4,-19,12),3.8,16)
    turn('brass',(0,-28,12),[(0,6),(5,6),(6,5.2),(8,5.2)],-Y,6)
    flex([(0,-33,12),(0,-62,10),(-2,-84,9),(18,-86,9),(28,-66,9),(33,-20,9),(36,30,9),(36,52,9)],4)
    turn('phosphate',(36,50,9),[(0,5.4),(7,5.4),(8,6.4),(14,6.4),(15,5.2)],Y,24)
    turn('brass',(36,65,9),[(0,6.8),(5.6,6.8)],Y,6);turn('epdm',(36,70.6,9),[(0,5),(.6,6),(1.6,6),(2.2,5)],Y,22,True)
    for i in range(8):turn('brass',(36,71.4+i*1.35,9),[(0,4.3),(.55,5.1),(1.1,4.3)],Y,18)
    pin('brass',(36,70,9),(36,83,9),4.2,18)
    export('p5compression',road=False,join=keep(keepers))

@part
def scope():
    # Stethoscope: chest piece, Y tube, sprung headset with soft tips.
    c=V((22,40,0))
    turn('satin111',c,[(0,17.4),(1,18.6),(5,18.8),(7,16),(10,11),(13,8),(17,8.4),(20,11.6),(21.6,12.4),(22,11.6)],Z,44)
    turn('epdm',c,[(-.1,16.8),(-.6,18.4),(1.4,19.4),(3,19)],Z,44);turn('ivory',c,[(-.2,16.4),(-.4,.1)],Z,36);turn('phosphate',c+Z*22,[(-1,10.6),(-.6,.1)],Z,30)
    turn('chrome',c+V((0,0,14)),[(7,3.6),(12,3.6),(13,4.4),(22,3.8)],V((.1,-1,0)).normalized(),18)
    flex([(24,20,14),(29,46,12),(26,78,10),(4,80,10),(-22,58,10),(-29,28,10),(-14,2,10),(-2,-14,10),(0,-27,10)],4.6)
    casting('rubber',lambda:(limb([(0,-24,10),(0,-32,10)],[6,6.4]),limb([(0,-31,10),(-9,-40,10)],[5.8,4.6]),limb([(0,-31,10),(9,-40,10)],[5.8,4.6])),voxel=.8,soft=4,tris=900)
    for s in (-1,1):
        tube('chrome',[(s*8,-39,10),(s*24,-46,10),(s*37,-60,10),(s*35,-78,10),(s*22,-88,10),(s*14,-90,10)],2.5,12,3)
        turn('epdm',(s*18.6,-89.6,10),[(0,3.2),(2,4.4),(5,5.6),(7.4,5.2),(9,3),(9.3,1.4)],V((-s,.06,0)).normalized(),20)
    tube('satin111',[(-21,-45,12),(-8,-49,12),(8,-49,12),(21,-45,12)],1.3,8,3)
    export('p5scope',road=False)

@part
def spark():
    # In line spark tester: clear barrel with electrodes, boot, spring clip on a lead.
    z=14
    turn('tool160',(0,-15,z),[(0,7),(1,11.6),(3,12.8),(13,12.8),(15,11.8),(15,8)],Y,32);turn('tool160',(0,37,z),[(0,8),(0,11.8),(2,12.8),(13,12.8),(16,11)],Y,32)
    for a in around(16):
        for y0 in (-11,42):pin('tool160',(12.6*cos(a),y0,z+12.6*sin(a)),(12.6*cos(a),y0+7,z+12.6*sin(a)),.8,6)
    turn('glass',(0,-1,z),[(0,10.8),(39,10.8)],Y,32)
    turn('brass',(0,-1,z),[(0,3),(13,3),(16,1),(16.4,.1)],Y,16);turn('brass',(0,38,z),[(0,3),(11,3),(13.6,1.2),(14,.1)],-Y,16)
    turn('epdm',(0,51,z),[(0,11),(3,12),(8,11.4),(10,10),(26,9.2),(33,9.8),(35,8.6),(35,5.4),(22,5)],Y,28)
    for y in (64,69,74):turn('epdm',(0,y,z),[(-1,9.3),(0,10.4),(1,9.3)],Y,26,True)
    turn('epdm',(0,-15,z),[(0,7),(8,5),(9,4)],-Y,18)
    flex([(0,-20,z),(0,-56,z),(-6,-80,z),(-26,-80,z),(-33,-66,z),(-33,-50,z)],3.4)
    # clip: two jaws, pivot, coil spring
    for s in (-1,1):
        loft('red',[[V((-33+s*o+a,y,z+b)) for a,b in ((-1.7,-5.5),(1.7,-5.5),(1.7,5.5),(-1.7,5.5))] for y,o in ((-52,3.4),(-40,6.4),(-22,6),(-14,4.4),(-6,3.8))])
        loft('nickel',[[V((-33+s*o+a,y,z+b)) for a,b in ((-.6,-h),(.6,-h),(.6,h),(-.6,h))] for y,o,h in ((-10,3.6,4.6),(-2,4.6,4.8),(8,4,4.2),(15,1.6,3.2),(17,.7,3))])
        for i in range(4):loft('nickel',[[V((-33+s*x,9+i*2+q,z+b)) for q in (0,1.6)] + [V((-33+s*(x-1.2),9.8+i*2,z+b))] for x,b in ((3-i*.55,-3),(3-i*.55,3))])
    pin('zinc',(-33,-12,z-7),(-33,-12,z+7),1.8,12)
    export('p5sparkLamp',road=False)

@part
def meter():
    # Holstered multimeter, probes clipped along both sides. Screen stays at z 29.
    casting('tool160',lambda:shell_z('x',[(0,0,20,56,126,9),(3,0,20,64,134,11),(19,0,20,65,135,11),(24,0,20,60,130,10)]),voxel=1.8,soft=4,tris=2600)
    shell_z('dark',[(22,0,20,60,124,7),(26,0,20,60,124,7),(27,0,20,58,122,6)])
    shell_z('epdm',[(26.6,0,58,56,33,3),(28,0,58,55,32,3)]);shell_z('glass',[(27.8,0,58,50,26,2),(29,0,58,49,25,2)])
    for i in range(4):shell_z('ash',[(26.8,-19.5+i*13,37.4,10,5,2),(28.8,-19.5+i*13,37.4,9.2,4.2,1.8)])
    turn('epdm',(0,12,27),[(0,18),(1,18),(2.6,16.4),(6,15.6),(7,14.4)],Z,44)
    casting('epdm',lambda:limb([(-1.2,-.5,34.6),(0,12,35),(1.2,26,34.6)],[3.6,4.2,3.4]),voxel=.8,soft=2,tris=500);pin('ivory',(0,20,38.9),(0,26,38.3),.8,6)
    for i in range(20):
        a=-.7+i*4.55/19+pi/2-1.57;d=V((cos(a),sin(a),0));pin('ivory' if i%5 else 'red',V((0,12,27.05))+d*19.6,V((0,12,27.05))+d*(21.4 if i%5 else 22.4),.42,5)
    for x,m in ((-17,'epdm'),(0,'epdm'),(17,'red')):
        turn(m,(x,-28,26.8),[(0,6.2),(1.8,5.8),(1.8,3.2),(.3,3)],Z,24)
    for s,m in ((-1,'epdm'),(1,'red')):
        turn(m,(s*17,-28,27),[(0,4.4),(6,4.2),(9,3.4)],Z,16) if False else None
        flex([(s*17,-28,28),(s*17,-46,29),(s*18,-72,24),(s*27,-82,16),(s*38,-66,13),(s*40,-22,14)],2,m)
        turn(m,(s*17,-22,29),[(0,2.6),(1,4),(12,3.8),(14,2.6)],-Y,16)
        turn(m,(s*40,-24,14),[(0,2.6),(3,4),(20,4.4),(48,4.6),(52,6.6),(54,6.6),(55,4.6),(66,3.4),(71,3)],Y,20)
        for i in range(5):turn(m,(s*40,-4+i*4,14),[(-.7,4.4),(0,5),(.7,4.4)],Y,18,True)
        turn('nickel',(s*40,47,14),[(0,1.6),(22,1.4),(26,.3)],Y,12)
    export('p5meter',road=False)

@part
def ratchet():
    o=V((0,-106,0))
    def forging():
        turn('x',o+Z*25,[(0,21),(2,22.6),(16,22.6),(19,21)],Z,40)
        limb([(0,-92,35),(0,-70,35),(0,-40,35),(0,10,35)],[13,7.6,6.4,7.4],flat=1)
    casting('chrome',forging,voxel=1.3,soft=5,tris=4200)
    turn('satin111',o+Z*44,[(-1,18),(.6,18),(1,17)],Z,40);turn('phosphate',o+Z*45,[(0,12.6),(1,13.4),(3.6,13),(5,11.6)],Z,36)
    for a in around(20):pin('phosphate',o+V((13*cos(a),13*sin(a),45.6)),o+V((12.8*cos(a),12.8*sin(a),48.8)),.7,5)
    loft('ember',[[o+V((x,y,z)) for x,y in ((-1.4,2),(1.4,2),(1,9.6),(-1,9.6))] for z in (49.6,50)])
    # selector lever, drive square with its ball
    limb_=[(o.x,o.y+13,47),(o.x+7,o.y+20,46)];casting('phosphate',lambda:limb(limb_,[2.6,3]),voxel=.7,soft=2,tris=260)
    turn('satin111',o+Z*13,[(0,12),(12.4,12)],Z,32)
    shell=[[o+V((x,y,z)) for x,y in rrect(0,0,w,w,1)] for z,w in ((0,10.6),(1.2,12.7),(14,12.7))]
    loft('chrome',shell);ball(o+V((6.2,0,6)),1.7,'steel807',8)
    # moulded grip with a coloured inlay and flared end
    turn('epdm',(0,14,35),[(0,7.4),(2,10.4),(6,11.4),(14,10.4),(46,11.6),(82,12.8),(104,13.4),(113,12.4),(117,8),(117.6,.1)],Y,32)
    for i in range(11):turn('epdm',(0,34+i*6.6,35),[(-1.2,11.2+i*.18),(0,12.5+i*.18),(1.2,11.2+i*.18)],Y,30,True)
    turn('ember',(0,20,35),[(-1.4,11),(-.9,11.8),(.9,11.8),(1.4,11)],Y,32,True);turn('ember',(0,122,35),[(-1.4,13),(-.9,13.9),(.9,13.9),(1.4,13)],Y,32,True)
    label((0,62,41.9),Z,4,'12','ivory') if False else None
    export('ratchet',road=False)

@part
def deepSocket():
    turn('chrome',(0,0,0),[(6,13),(0,13.4),(0,16.2),(1,17),(46,17),(48,16),(49,14.6),(50,14.6),(50,16),(56,16.8),(74,16.6),(77,14.4),(80,9.2),(150,9.2)],Z,40)
    ring('dark',(0,0,49),Z,7.6,17.1,15,40)
    for i in range(12):
        a=tau*i/12;pin('phosphate',(13.6*cos(a),13.6*sin(a),-.05),(13.6*cos(a),13.6*sin(a),12),1.1,6)
    pin('phosphate',(0,0,5.6),(0,0,6),13,30)
    turn('satin111',(0,0,80),[(0,9.4),(3,10.4),(12,10.4),(15,9.4)],Z,28)
    def forging():
        turn('x',(0,0,153),[(0,16),(2,17.8),(21,17.8),(24,16.4)],Z,40);limb([(0,8,165),(0,40,165),(0,90,165)],[11.6,6.6,6.8])
    casting('chrome',forging,voxel=1.2,soft=5,tris=3600)
    turn('phosphate',(0,0,176),[(0,12),(2,12.6),(3.4,11.6),(4,9)],Z,32);turn('satin111',(0,0,150),[(0,9.4),(3.4,12.6)],Z,28)
    turn('epdm',(0,96,166),[(0,7),(2,10),(6,11),(18,10),(50,11),(88,11.8),(95,10),(98,6),(98,.1)],Y,30)
    for i in range(9):turn('epdm',(0,116+i*7,166),[(-1.2,10.4+i*.16),(0,11.5+i*.16),(1.2,10.4+i*.16)],Y,28,True)
    turn('red',(0,105,166),[(-3.4,10.4),(-3,11.5),(3,11.3),(3.4,10.2)],Y,30,True)
    export('deepSocket',road=False)

@part
def compressor():
    # Overhead valve spring tool: forged C frame, screw with a tee bar, slotted cup.
    path_=[(0,0,128),(26,0,136),(52,0,130),(58,0,104),(58,0,66),(58,0,26),(50,0,4),(28,0,0),(6,0,0)]
    def frame_():
        limb(path_,[8.6,7,7.6,7.2,6.8,7.2,7.6,6.8,6.4]);turn('x',(0,0,112),[(0,10.6),(1,11.6),(27,11.6),(28,10.6)],Z,28)
        limb([(53,0,122),(53,0,20)],[3,3])
    casting('red',frame_,voxel=1.4,soft=5,tris=4200)
    turn('chrome',(0,0,30),[(0,4.8),(136,4.8)],Z,20)
    for i in range(30):turn('chrome',(0,0,44+i*2.2),[(-.7,4.7),(0,5.6),(.7,4.7)],Z,16,True)
    turn('steel807',(0,0,110),[(0,8),(2.4,8)],Z,6);turn('steel807',(0,0,140),[(0,9),(5,9),(6,8)],Z,6)
    # tee bar slides through the head of the screw
    turn('steel807',(0,0,155),[(0,6),(1.6,8.6),(15,8.6),(17,6.6)],Z,24)
    turn('chrome',(-45,0,164),[(0,3.4),(1,4.6),(89,4.6),(90,3.4)],X,18)
    for s in (-1,1):turn('epdm',(s*30,0,164),[(0,5.2),(1.6,6),(13,6),(15,4.8)],X*s,20)
    # cup with two windows for getting at the keepers
    for q in (0,pi):
        rows=[]
        for u in np.linspace(.42,pi-.42,16):
            c,s=cos(q+u),sin(q+u);rows.append([V((r*c,r*s,z)) for r,z in ((16.4,21.8),(23,21.8),(24,23),(24,27),(20,31.4),(8,33),(7,30.4),(16,28.6))])
        loft('satin111',rows)
    turn('satin111',(0,0,29.6),[(0,16),(1.6,20),(3,12),(4,7)],Z,36)
    turn('satin111',(0,0,-6.8),[(0,7),(1.4,8.4),(9,8),(11,6)],Z,28) if False else None
    export('compressor',road=False)
