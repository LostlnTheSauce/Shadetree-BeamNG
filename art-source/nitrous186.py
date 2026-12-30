"""Shadetree 1.8.6. Blender source for the wet nitrous kit that bolts together.
../render143/runtime/python.exe nitrous186.py [key ...]   (tree root, millimetres)

Engine bay parts are in the carb pad frame, trunk parts in the trunk floor frame
(bottle axis along x, 111 mm up), panel parts in the frame of the old dash panel.
Bolts, unions, screws and clamp screws are separate meshes the game turns: see
stgNitrous186.lua for the seats. Sources in docs/RealParts186-nitrous.md."""
from pathlib import Path
import sys
exec(Path('kit160.py').read_text(encoding='utf8'))
want=[a for a in sys.argv[1:] if not a.startswith('-')]
def out(key,join=None):
    global bm
    if want and key not in want:
        bm.free();bm=bmesh.new();materials.clear();return
    export(key,road=False,join=join);bm=bmesh.new()
STUD=[(x,y) for x in(-83,83) for y in(-89,89)]

def cutplate(mat,outline,z0,z1,holes,axis='z',at=0,seg=.35):
    """Flat plate with through holes. outline and holes are (u,v) polygons."""
    f={'z':lambda p,h:V((p[0],p[1],h)),'y':lambda p,h:V((p[0],h,p[1])),'x':lambda p,h:V((h,p[0],p[1]))}[axis]
    from mathutils.geometry import tessellate_polygon
    loops=[[V((p[0],p[1],0)) for p in outline]]+[[V((p[0],p[1],0)) for p in h] for h in holes]
    flat=[p for l in loops for p in l];tri=tessellate_polygon(loops)
    lo=[bm.verts.new(f(p,z0)) for p in flat];hi=[bm.verts.new(f(p,z1)) for p in flat]
    for a,b,c in tri:
        face(mat,(hi[a],hi[b],hi[c]));face(mat,(lo[c],lo[b],lo[a]))
    i=0
    for l in loops:
        n=len(l)
        for k in range(n):
            a,b=i+k,i+(k+1)%n;face(mat,(lo[a],lo[b],hi[b],hi[a]))
        i+=n
def hole(x,y,r,n=14):return [(x+r*cos(a),y+r*sin(a)) for a in around(n)]
def box2(x,y,w,h,r,n=5):return [(p.x,p.y) for p in rect(x,y,0,w,h,r,n)]
def hull(circles,n=24):
    pts=[(x+r*cos(a),y+r*sin(a)) for x,y,r in circles for a in around(n)];pts=sorted(set((round(a,3),round(b,3)) for a,b in pts))
    def half(p):
        o=[]
        for q in p:
            while len(o)>1 and (o[-1][0]-o[-2][0])*(q[1]-o[-2][1])-(o[-1][1]-o[-2][1])*(q[0]-o[-2][0])<=0:o.pop()
            o.append(q)
        return o[:-1]
    return half(pts)+half(pts[::-1])

# --- plate stack --------------------------------------------------------------------
def rim(grow=0):
    """Four-barrel flange outline, corners round the studs."""
    return hull([(x,y,14+grow) for x,y in STUD])
def lugged():
    """The plate's outline with two solenoid lugs and the throttle switch lug."""
    out=[]
    def corner(cx,cy,a,b):out.extend(arc(cx,cy,14,a,b,5))
    corner(-83,-89,180,270);corner(83,-89,270,360)
    out.extend([(97,-66),(112,-62),(126,-60),(126,-40),(112,-38),(97,-34),(97,44),(106,48)])
    out.extend(arc(120,62,11,-60,60,5));out.extend([(106,77),(97,80)])
    corner(83,89,0,90);corner(-83,89,90,180)
    out.extend([(-97,80),(-106,77)]);out.extend(arc(-120,62,11,120,240,5));out.extend([(-106,48),(-97,44)])
    return out
def studs():
    for x,y in STUD:
        turn('steel807',(x,y,0),[(-10,3.0),(-9,3.7),(12,3.7),(12.6,3.2),(24,3.2),(24.6,3.7),(45,3.7),(46.5,2.6)],Z,12)
        for h in(-6,-2,2,6,28,32,36,40):ring('phosphate',(x,y,h),Z,1.2,3.95,3.2,12)
    out('p5studs186')
def gasket(key):
    # composition gasket, open centre, four stud holes
    cutplate('grain',rim(-1),0,1.5,[hole(x,y,4.6) for x,y in STUD]+[box2(0,0,140,162,16)])
    out(key)
def plate():
    cutplate('blue',lugged(),1.5,14.2,[hole(x,y,4.6) for x,y in STUD]+[box2(0,0,138,160,18)]+[hole(s*120,62,3.3,10) for s in(-1,1)])
    # two spray bars across the opening, one per side: nitrous on top, fuel below
    for y,z,m in((7,9.6,'nickel'),(-7,6.4,'brass')):
        pin(m,(-70,y,z),(70,y,z),3.1,12)
        for i in range(9):pin('oil',(-56+14*i,y,z-3.3),(-56+14*i,y,z-2.6),.7,6)
    for s in(-1,1):
        # port: elbow turned up, flared end for the hard tube
        turn('brass',(s*97,22,7.8),[(-1,6.2),(8,6.2)],X*s,6)
        ball((s*108,22,7.8),6.6,'brass',7)
        turn('brass',(s*108,22,8),[(0,5.4),(9,5.4),(9,6.6),(13,6.6),(13,4.6),(22,4.6),(26,2.6)],Z,14)
    # the wide-open-throttle switch, riveted to the plate's own lug
    prism('zinc',[(97,14.2),(126,14.2),(126,16.4),(112.2,16.4),(112.2,58),(110,58),(110,16.4),(97,16.4)],-60,-40,'y')
    for y in(-55,-45):pin('steel807',(104,y,16.4),(104,y,18),2.4,10)
    pad('oil',118.6,-50,34,12,30,18,2,.8)
    pin('ivory',(124.2,-58,38),(124.9,-58,48),.8,6)
    for y in(-58,-42):pin('steel807',(109,y,48),(127,y,48),1.7,8)
    tube('steel807',[(118.6,-40,52.4),(118.6,-52,56),(118.6,-60,61)],1.1,6,0)
    ring('ivory',(116.6,-61,62),X,4,3.4,1.2,12)
    pad('oil',118.6,-70,37,11,12,10,1.6,.6)
    out('p5plate')

# --- solenoids ------------------------------------------------------------------------
def solenoid(s,col,key):
    # bracket: foot on the plate's lug, wall outboard, one hole
    foot=hull([(s*120,62,10),(s*132,54,3),(s*132,70,3)])
    cutplate('plated',foot,14.3,17.1,[hole(s*120,62,3.6,12)])
    prism('plated',[(s*132,14.3),(s*135,14.3),(s*135,50),(s*132,50)],50,74,'y')
    for z in(26,42):pin('steel807',(s*131,62,z),(s*133,62,z),3,6)
    # valve body with coil can and nut
    pad('brass' if col=='blue' else 'nickel',s*153,62,18,36,36,20,3,1)
    turn('steel807',(s*153,62,38),[(0,12),(3,12),(3,19.6),(4.5,20.4)],Z,24)
    turn(col,(s*153,62,42),[(0,20),(1,20.6),(37,20.6),(38.5,19.4)],Z,28)
    turn('steel807',(s*153,62,80.4),[(0,19.4),(2,19.4),(2.6,18.6)],Z,24)
    hexbolt((s*153,62,83),Z,11,6,'zinc',False,False)
    # outlet at the rear, short hard tube looping down into the plate's port
    turn('brass',(s*150,44,28),[(0,6),(7,6)],-Y,6)
    tube('plated',[(s*150,38,28),(s*150,28,29),(s*146,22,38),(s*132,20,53),(s*116,21,53),(s*108,22,44),(s*108,22,20)],2.5,10,2)
    turn('brass',(s*108,22,22),[(0,3.6),(6,3.6)],Z,10)
    # inlet facing the fender
    if s<0:
        turn('brass',(s*171,62,27),[(0,7),(6,7),(6,5.4),(15,5.4),(20,3)],X*s,14)
        # leads of both coils meet in one connector behind it
        for o in(0,3.4):tube('oil' if o else 'red',[(-140,46+o,62),(-133,34,56),(-126+o,10,42),(-120+o,-6,38)],1.3,6,1)
        pad('dark',-118.4,-12,31.5,14,14,12,2,.8)
    else:
        turn('brass',(s*171,62,27),[(0,6),(4,6),(4,4.2),(8,4.2),(9,5.2),(12,4.2),(15,4.2),(16,5.2),(19,4.2),(23,3.4)],X*s,14)
        for o in(0,3.4):tube('oil' if o else 'red',[(140,46+o,62),(135,30,58),(132,14+o,48)],1.3,6,1)
    out(key)

# --- feed line -------------------------------------------------------------------------
AXLE=(-500,-3130,-78)
def route(lift):
    a=[(-194,62,27+lift),(-212,58,27+lift),(-250,20,26+lift*.96),(-330,-90,20+lift*.7),(-388,-180,-34+lift*.25),(-412,-262,-150),(-436,-390,-292),(-439,-590,-480)]
    return a+[(-439,-2930,-480),(-470,-3070,-300),AXLE]
def line(key,lift):
    tube('blue',route(lift),5.6,10,1)
    turn('nickel',(-186.4,62,27+lift),[(0,7),(16,7),(18,5.8)],-X,12)
    # cushioned clips where it follows the fuel line under the floor
    for y in(-800,-1500,-2250):
        ring('epdm',(-439,y-7,-480),Y,14,8.4,5.4,14)
        prism('zinc',[(-440,-471.5),(-412,-471.5),(-412,-469.5),(-440,-469.5)],y-7,y+7,'y')
        pin('steel807',(-420,y,-474.4),(-420,y,-471.4),4,6)
    out(key)
def coiled():
    pts=[]
    for i in range(0,3*20+1):
        a=tau*i/20;pts.append((84*cos(a),84*sin(a),-4+14*i/20+2*sin(a*3)))
    pts=[(pts[0][0]+6,-46,-4)]+pts+[(pts[-1][0]+8,48,pts[-1][2])]
    tube('blue',pts,5.6,10,0)
    for a,d in((V(pts[0]),-Y),(V(pts[-1]),Y)):
        turn('nickel',a,[(-2,5.8),(0,7),(16,7)],d,12);turn('oxide',a+d*14,[(0,8),(14,8),(16,6.9)],d,6)
    # two ties keep the coil together
    for t in(1.1,3.9):
        p=V((84*cos(t),84*sin(t),16.5));u=V((cos(t),sin(t),0));w=V((-sin(t),cos(t),0))
        loft('oil',[[p+u*x*k+Z*z*k2+w*h for x,z,k,k2 in((-8,-27,1,1),(8,-27,1,1),(8,27,1,1),(-8,27,1,1))] for h in(-2,2)])
    out('p5lineLoose120')
def tail():
    # bottle end: hose end, elbow. The nut is a separate mesh.
    turn('nickel',(-4,0,0),[(0,7),(18,7),(20,5.8)],-X,12)
    tube('blue',[(-22,0,0),(-42,6,-3),(-62,44,-22),(-71,100,-45)],5.6,10,1)
    out('p5union230')

# --- fuel tee ---------------------------------------------------------------------------
def band(p,axis,r,out_):
    ring('steel807',V(p)-V(axis)*5,V(axis),10,r+1.2,r,20)
    q=V(p)+V(out_)*(r+3.6);u=V(axis).cross(V(out_))
    loft('steel807',[[q+V(axis)*a*5+V(out_)*b*3.2+u*h for a,b in((-1,-1),(1,-1),(1,1),(-1,1))] for h in(-7,7)])
def tee(key,lift):
    # sits in the rubber feed hose beside the filter
    c=V((412,164,-46));d=(V((413,162,-26))-V((408,166,-76))).normalized();w=V((-1,-.15,.35)).normalized()
    turn('brass',c-d*17,[(0,5.4),(5,5.4),(6,8.4),(28,8.4),(29,5.4),(34,5.4)],d,14)
    turn('brass',c,[(6,6.4),(17,6.4),(18,5),(26,5)],w,12)
    tube('epdm',[c+w*20,c+w*34,(352,152,12+lift*.35),(280,112,32+lift*.8),(222,74,28+lift),(202,64,27+lift),(178,62,27+lift)],8,12,1)
    band((184,62,27+lift),X,8,Z);band(c+d*24,d,9.6,(0,-1,0))
    band(c-d*24,d,9.6,(0,-1,0));band(c+w*25,w,8,Y)
    out(key)

# --- wiring -------------------------------------------------------------------------------
def loom():
    # from the grommet in the firewall, behind the carb, a leg to each connector
    pin('epdm',(-232,-432,62),(-232,-424,62),16,18);pin('epdm',(-232,-428,62),(-232,-416,62),11,18)
    trunk=[(-232,-424,62),(-228,-380,58),(-206,-260,48),(-170,-178,40),(-134,-132,34)]
    tube('oil',trunk,5.2,10,2)
    tube('oil',[(-134,-132,34),(-122,-100,35),(-118.4,-62,37.5)],3.8,8,2)
    tube('oil',[(-134,-132,34),(-96,-160,30),(-20,-172,27),(66,-166,28),(112,-140,34),(118.6,-122,42)],3.8,8,2)
    # the fuel side's lead carries on to its coil
    tube('oil',[(112,-140,34),(134,-104,32),(139,-40,34),(134,-4,42),(132,12,48)],2.6,8,2)
    for p,a in(((-206,-260,48),(.3,.9,-.1)),((-20,-172,27),(1,0,0)),((139,-40,34),(0,1,0))):ring('ivory',V(p)-V(a)*2,V(a).normalized(),4,6.4,3,12)
    out('p5loom186')
def cabinloom():
    # panel frame: over the top of the panel and away behind the dash
    tube('oil',[(40,-60,-100),(40,-36,-104),(46,8,-84),(50,20,-20),(48,26,70),(20,60,150),(-30,110,190)],3.8,8,2)
    out('p5loomCabin186')
def plug():
    # connector shell, plugs in along +y, wires leave towards -y
    pad('ivory',0,-8,-6,13,16,12,1.8,.7);prism('ivory',[(-2.5,6),(2.5,6),(2.5,8.4),(-2.5,8.4)],-10,4,'y')
    for x,m in((-3.4,'red'),(0,'oil'),(3.4,'blue')):tube(m,[(x,-15,0),(x*.8,-26,-1),(x*.5,-36,0)],1.2,6,1)
    pin('oil',(0,-34,0),(0,-44,0),3.9,10)
    out('p5plug186')

# --- dash panel --------------------------------------------------------------------------
def panel():
    src=[(m,p,n) for m,p,n in read('dashSwitch170')]
    keepers=[]
    for m,p,n in src:
        c=p.mean(1)
        # old top plates and straps go, two front tabs with holes come back
        ok=~((c[:,2]>30)&(abs(c[:,0])>44)&(c[:,1]>-52)&((m!='dark')|(c[:,2]>50)|(abs(c[:,0])>62)))
        k=(c[:,2]<47.5)&(c[:,1]>-120)&~((abs(c[:,0])>62.5)&(abs(c[:,0])<75.5)&(c[:,1]>-51.5)&(c[:,1]<-.5)&(c[:,2]>23)&(m=='dark')&(np.ptp(p[:,:,0],1)<13)&(p[:,:,2].max(1)>60))
        k&=p[:,:,2].max(1)<60
        keepers.append((m,p[k],n[k]))
    for s in(-1,1):
        prism('dark',[(s*63,-48),(s*75,-48),(s*75,-2),(s*63,-2)],46,150,'z',1)
        cutplate('ash',box2(s*69,158,26,46,5),-51.5,-48,[hole(s*69,165,2.6,12)],'y')
        prism('dark',[(s*63,-48.2),(s*75,-48.2),(s*75,-20),(s*63,-20)],150,156,'z')
        pin('oil',(s*69,-48,165),(s*69,-47,165),2.5,10)
    # socket for the harness under the front edge
    pad('dark',40,-60,-55,17,13,9,1.6,.6)
    out('p5dash186',keep(keepers))
def small():
    # clamp screw, slotted
    turn('steel807',(0,0,0),[(0,3.2),(1,3.2),(1,4.6),(6,4.6),(7,3.8)],Z,6)
    loft('oil',[[V((a*4,b*.5,h)) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))] for h in(6.6,7.15)])
    out('p5clampScrew186')
    # pan head panel screw
    turn('phosphate',(0,0,0),[(0,5.2),(1.2,5.2),(2.8,4.2),(3.4,2.4)],Z,16)
    loft('oil',[[V((a*4,b*.55,h)) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))] for h in(2.5,3.5)])
    out('p5screw186')
    # quarter turn buckle of the blanket strap
    pad('oil',0,0,0,26,20,2.4,3,.6);ring('steel807',(0,0,2.4),Z,2,9,6.6,18);prism('steel807',[(-1.6,-8),(1.6,-8),(1.6,8),(-1.6,8)],3,5.4,'z')
    out('p5buckle186')
    # purge button and heater rocker on the panel's face, both face -y
    ring('steel807',(0,0,0),-Y,3,9,6.6,20);turn('blue',(0,0,0),[(0,6.4),(6,6.4),(7,5.4)],-Y,18);out('p5button186')
    pad('oil',0,-1.5,-8,15,3.4,16,1.2,.4);prism('oxblood',[(-3,-6),(-6.4,-6),(-3.6,6),(-3,6)],-5.4,5.4,'x');out('p5heat186')
    # frost on a leaking union, along z
    random.seed(4)
    for i in range(16):
        a=random.random()*tau;h=random.uniform(-8,24);r=random.uniform(7,9.6);ball((r*cos(a),r*sin(a),h),random.uniform(2.4,4.8),'ivory',4)
    out('p5frost186')
    ball((0,0,0),(1.9,1.9,2.6),'oil057Amber',6);out('p5drip186')

# --- trunk ----------------------------------------------------------------------------------
CZ=111;BAND=120
def saddle(a,b,r0,r1,x,w,mat,n=20):
    loft(mat,[[V((x-w/2,r*cos(t),CZ+r*sin(t))) if e==0 else V((x+w/2,r*cos(t),CZ+r*sin(t))) for r,e in((r0,0),(r1,0),(r1,1),(r0,1))] for t in(a+(b-a)*i/n for i in range(n+1))])
def cradle(key,shut):
    for x in(-BAND,BAND):
        # foot with an ear at each end that carries the bolt clear of the saddle, two gussets, lower saddle
        cutplate('steel807',box2(x,0,38,188,2),0,4,[])
        o=1 if x>0 else -1
        for s in(-1,1):cutplate('steel807',box2(x+o*14,s*109.5,66,31,6),0,4,[hole(x+o*30,s*109.5,5)])
        for s in(-1,1):
            prism('steel807',[(s*88,4),(s*92,4),(s*96,CZ-4),(s*92,CZ-4)],x-17,x+17,'x')
        for t in(x-17,x+14):prism('steel807',[(-90,4),(90,4),(74,40),(46,24),(0,17.5),(-46,24),(-74,40)],t,t+3,'x')
        saddle(-pi+.02,-.02,90.6,93.8,x,34,'steel807')
        saddle(-pi+.3,-.3,89.2,90.6,x,30,'epdm')
        # rear flange for the clamp bolt, hinge in front
        cutplate('steel807',box2(x,-106,34,26,4),CZ-5,CZ-1.6,[hole(x,-108,4.4)])
        pin('zinc',(x-17,97,CZ+2),(x+17,97,CZ+2),4.4,12)
        before=set(bm.verts)
        saddle(.05,pi-.02,90.6,93,x,28,'steel807',22);saddle(.3,pi-.3,89.3,90.6,x,26,'epdm',20)
        cutplate('steel807',box2(x,-106,28,26,4),CZ+1.4,CZ+4,[hole(x,-108,4.4)])
        if not shut:
            # swung open on the hinge, resting to the front
            R=Matrix.Translation(V((0,97,CZ+2)))@Matrix.Rotation(-radians(122),4,'X')@Matrix.Translation(-V((0,97,CZ+2)))
            for v in bm.verts:
                if v not in before:v.co=R@v.co
    out(key)
def bottle(key,opened):
    prof=[(-207,16),(-206,24),(-198,25),(-190,27),(-176,46),(-160,67),(-140,81),(-118,88),(-100,89),(168,89),(184,85),(196,73),(203,55),(205,30),(203,12)]
    # shell closed to a point at both ends
    u,v=basis(X);rows=[[bm.verts.new(V((h,0,CZ))+(u*cos(a)+v*sin(a))*r) for a in around(40)] for h,r in prof]
    for a,b in zip(rows,rows[1:]):
        for i in range(40):face('blue',(a[i-1],a[i],b[i],b[i-1]))
    for row,h in((rows[0],-207),(rows[-1],203)):
        m=bm.verts.new((h,0,CZ))
        for i in range(40):face('blue',(row[i-1],row[i],m))
    # label, reads from the side that faces up and to the front once it lies right
    n=14
    for k,(x0,x1,a0,a1,m,r) in enumerate(((-66,74,.42,1.16,'ivory',89.35),(-58,66,.74,.86,'blue',89.7),(-58,20,.56,.62,'oxblood',89.7),(-58,40,.98,1.03,'oxblood',89.7))):
        rows=[]
        for i in range(n+1):
            t=a0+(a1-a0)*i/n+pi/4
            rows.append([V((x0,(r-.6)*cos(t),CZ+(r-.6)*sin(t))),V((x0,r*cos(t),CZ+r*sin(t))),V((x1,r*cos(t),CZ+r*sin(t))),V((x1,(r-.6)*cos(t),CZ+(r-.6)*sin(t)))])
        loft(m,rows)
    # brass valve on the neck: body, outlet on the axis, relief disc, hand wheel
    turn('nickel',(-207,0,CZ),[(-4,25),(5,25)],-X,20)
    turn('brass',(-210,0,CZ),[(0,15),(6,15),(8,19),(36,19),(38,12),(39,7),(50,7),(54,4)],-X,18)
    turn('brass',(-232,0,CZ),[(14,10),(28,10),(30,8),(36,8)],Z,14)
    turn('brass',(-232,0,CZ),[(14,9),(24,9),(24,7.4),(28,7.4)],-Y,6)
    turn('nickel',(-232,0,CZ),[(14,8),(23,8),(25,6)],Y,6)
    up=16 if opened else 0
    pin('steel807',(-232,0,CZ+34),(-232,0,CZ+54+up),4,10)
    turn('red',(-232,0,CZ+50+up),[(0,9),(0,20),(3,22),(11,22),(14,20),(14,8)],Z,24)
    for i in range(8):
        a=tau*i/8+(.4 if opened else 0);pin('red',(-232+22*cos(a),22*sin(a),CZ+52+up),(-232+22*cos(a),22*sin(a),CZ+62+up),3.2,8)
    turn('steel807',(-232,0,CZ+64+up),[(0,5),(4,5),(5,4)],Z,6)
    out(key)

# --- add-ons: the old bodies, now with something to bolt them down by ---------------------
def before(key):
    """The model as it was in 1.8.5, so this can run again on its own output."""
    import subprocess,tempfile
    d=Path(tempfile.mkdtemp());(d/f'stg_{key}.dae').write_bytes(subprocess.run(['git','show',f'b284f19c:{SHOP.as_posix()}/stg_{key}.dae'],capture_output=True,check=True).stdout)
    return read(key,d)
def addons():
    for s in(-1,1):
        cutplate('zinc',box2(s*68,0,30,22,4),33.6,36.4,[hole(s*69,0,2.6,12)],'y')
        prism('zinc',[(s*50,-9),(s*56,-9),(s*56,9),(s*50,9)],33.6,36.4,'y')
    out('p12prog',keep(before('p12prog')))
    cutplate('zinc',box2(41,-1,30,20,4),27,29.8,[hole(43,-2,2.6,12)],'y')
    pin('zinc',(30,20,0),(30,28,0),5,10);out('p12safety',keep(before('p12safety')))
    # gauge: stem and seat for its own nut, screws into the port of the valve
    # 1 1/2 in dial like the real ones, so its nut shows beside it
    turn('brass',(0,0,-14),[(-43,4.4),(0,4.4)],Z,12);out('p12gauge',keep([(m,p*.62,n) for m,p,n in before('p12gauge')]))
    for y in(-1,):
        prism('steel807',[(-22,-96),(22,-96),(22,-80),(-22,-80)],-122,-118.4,'y');pin('oil',(0,-122.3,-88),(0,-121.6,-88),2.6,10)
    out('p12heater',keep(before('p12heater')))
    prism('oil',[(-15,-100),(15,-100),(15,-44),(-15,-44)],-125.6,-122.4,'y');out('p12blanket',keep(before('p12blanket')))

studs();gasket('p5gasketA186');gasket('p5gasketB186');plate()
solenoid(-1,'blue','p5blue');solenoid(1,'red','p5red')
line('p5line',0);line('p5line177',185);coiled();tail();tee('p5feedT',0);tee('p5feedT177',185)
loom();cabinloom();plug();panel();small()
cradle('p5cradle230',False);cradle('p5cradleShut186',True);bottle('p5bottle',False);bottle('p5bottleOpen230',True)
if '-addons' in sys.argv:addons()
