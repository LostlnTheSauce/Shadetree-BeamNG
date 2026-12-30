"""Engine bay fasteners, 1.8.6. Battery hold-down, coil, cable, fan, pump, regulator,
filter and trunk tray hardware. Heads that were cast into a part come off it, the
faces they clamp get holes. What each follows in real life: docs/RealParts186-bay.md.
Millimetres, every part in its own old frame. Starts from the meshes of 1.8.5.
../render143/runtime/python.exe bay186.py [name ...]     safe to run again
Then: cond180_elec.py coil coil120 m4chargeCable m4starterCable   for the worn shapes"""
import sys
src=open('engine186.py',encoding='utf8').read().split("if __name__=='__main__':")[0]
exec(src.replace("BASE='b93ca352'","BASE='b9039854'"))
_finish=finish
def finish(*a):
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));_finish(*a)
want=[a for a in sys.argv[1:] if not a.endswith('.py')]
SD=V((0,0,-1))
def hole(p,axis,r,wide,mat='steel807'):
    """A drilled hole seen from outside: bright rim, dark bore, both a hair proud."""
    p=V(p);axis=V(axis).normalized();ring(mat,p,axis,.35,wide,r,22);pin('dark',p-axis*.2,p+axis*.2,r+.1,18)
def box(mat,a,b,bevel=.4):
    x,y=(a[0],b[0]),(a[1],b[1]);prism(mat,[(x[0],y[0]),(x[1],y[0]),(x[1],y[1]),(x[0],y[1])],a[2],b[2],'z',bevel)
def thread(mat,a,b,r,axis=Z,pitch=1.6):
    """Threaded rod from a to b along axis, origin 0."""
    rows=[(a,r)];z=a+.6
    while z<b-1.4:rows+=[(z,r),(z+pitch*.35,r*.86),(z+pitch*.7,r)];z+=pitch
    turn(mat,(0,0,0),rows+[(b-.6,r),(b,r*.72)],axis,12)
def at(fn,p):
    """Draw fn, then shift it to p."""
    n=len(bm.verts);fn();bm.verts.ensure_lookup_table()
    for v in list(bm.verts)[n:]:v.co+=V(p)

# Battery ---------------------------------------------------------------------
HOOK=-134.   # hook level below the battery origin, both trays
def bar():
    # Pressed crossbar over the case between the caps, a rib keeps it from bowing.
    prism('phosphate',[(-13,-98),(-8,-104),(8,-104),(13,-98),(13,98),(8,104),(-8,104),(-13,98)],0,3,'z',.4)
    prism('phosphate',[(-5,2.6),(5,2.6),(3,6),(-3,6)],-76,76,'y',.3)
    for s in(-1,1):hole((0,s*93,3),Z,4.4,8.6);hole((0,s*93,0),SD,4.4,8.6)
    finish('holdBar186')
def rod():
    # J-bolt. Origin at the eye it hooks into, the point goes towards the battery (-Y).
    tube('zinc',[(0,0,142),(0,0,14),(0,0,6),(0,-2,1.5),(0,-7,0),(0,-15,0)],3.2,12,2)
    thread('zinc',138,184,3.7);finish('holdRod186')
def nut(key,af,h,washer,mat='zinc'):
    r=af/2/.866
    turn('steel807',(0,0,0),[(0,washer),(1.1,washer),(1.4,washer*.94)],Z,22)
    turn(mat,(0,0,1.3),[(0,r*.9),(.7,r),(h*.82,r),(h,r*.86)],Z,6)
    pin('dark',(0,0,h+1.2),(0,0,h+1.5),af*.33,16);finish(key)
def traybay():
    for s in(-1,1):
        y=618+s*88
        prism('dark',[(497,-158),(523,-158),(523,-128),(517,-122),(503,-122),(497,-128)],y-1.5,y+1.5,'y',.3)
        for t in(-1,1):hole((510,y+t*1.5,HOOK),(0,t,0),5,8)
    finish('batteryTray130',lambda c,s,m:abs(c[0]-510)<1 and s[2]>140 and s[0]<20,2)
def base():
    for x in(-131,131):
        for y in(-82,82):hole((x,y,-157.5),Z,5.4,9.5)
    finish('trayBase160',lambda c,s,m:m=={'chrome'},4)
def rear():
    for x in(-1,1):
        for y in(-82,82):
            a,b=x*112,x*146
            prism('nickel',[(a,y-14),(b-x*6,y-14),(b,y-8),(b,y+8),(b-x*6,y+14),(a,y+14)][::x],-157.4,-153.4,'z',.4)
            hole((x*131,y,-153.4),Z,5.4,9.5)
    for s in(-1,1):
        for t in(-1,1):hole((0,s*85+t*3.5,HOOK),(0,t,0),5,9)
    finish('trayRear160',lambda c,s,m:s[2]>150 and s[0]<30,2)

# Coils -----------------------------------------------------------------------
def terminals(z,base):
    for x in(-22,22):
        turn(base,(x,0,z),[(0,7),(1.6,7),(2.2,6)],Z,6)
        at(lambda:thread('brass',0,15,2.5,Z,1.2),(x,0,z))
def coilfoot():
    for y in(-295,-330):hole((171,y,-99),Z,5.4,9.6)
    finish('coilFoot150',lambda c,s,m:abs(c[0]-171)<1 and s[0]<20,2)
def coil():
    terminals(112,'brass');finish('coil',lambda c,s,m:abs(abs(c[0])-22)<1 and abs(c[2]-115.5)<1 and s[2]>5,2)
def coil120():
    terminals(88,'nickel')
    for x in(-37,37):hole((x,0,5),Z,5.4,9)
    finish('coil120',lambda c,s,m:abs(abs(c[0])-37)<1 and s[0]<16 and 'zinc' in m or abs(abs(c[0])-22)<1 and s[2]<15,6)
def coilplate():
    # Stock foot without its straps, padded out for the two feet of the performance coil.
    prism('steel807',[(188,-342),(276,-342),(284,-334),(284,-306),(276,-298),(188,-298)],-105,-97.1,'z',.4)
    for x in(198,272):hole((x,-320,-97.1),Z,5.4,9)
    parts,n=without(old('coilFoot150'),lambda c,s,m:c[0]>180 and (c[2]>-101 or s[0]<13))
    export('coilPlate186',False,True,keep(parts));fresh()
def coilwire():
    # Origin between the studs, on the seat the ring terminals lie on.
    for x,m in((-22,'epdm'),(22,'red')):
        ring('brass',(x,0,0),Z,1.1,5.6,2.6,20)
    pts={'epdm':[(-29,0,.6),(-40,-3,2),(-52,-9,-3),(-64,-14,-6),(-84,-20,-22)],'red':[(22,-7,.6),(20,-18,3),(6,-34,2),(-24,-40,2),(-58,-34,-6),(-84,-32,-24)]}
    pin('brass',(-26,0,.6),(-33,0,.8),2,10);pin('brass',(22,-4,.6),(22,-11,1),2,10)
    for m,p in pts.items():
        tube(m,p,1.7,9,2)
        a,b=V(p[-2]),V(p[-1]);d=(b-a).normalized();pin(m,b-d*2,b+d*15,3.3,12);pin('dark',b+d*15,b+d*15.4,1.8,10)
    finish('coilWire186')

# Cables and fuel inlet -------------------------------------------------------
def cable(key,x,y,ringtop):
    if key=='m4starterCable':at(lambda:thread('steel807',0,16,6.6,Z,2.2),(x,y,ringtop-1))
    finish(key,lambda c,s,m:'zinc' in m and 'brass' in m and abs(s[2]-12)<1,1)
def feed():finish('m4feed',lambda c,s,m:m=={'plated'},1)
def feednut():
    turn('plated',(0,0,0),[(-6.5,13),(-5.5,15),(4.8,15),(6.5,12.6)],YV,6);ring('plated',(0,-9.5,0),YV,3.2,10.5,6,24);finish('feedNut186')

# Fan, pump, regulator, filter ------------------------------------------------
def fanplug(key,off):
    def half(p,d,m,l):
        d=V(d).normalized();u,v=basis(d);q=V(p)
        loft(m,[[q+d*h+(u*a+v*b)*k for a,b in((7,5),(-7,5),(-7,-5),(7,-5))] for h,k in((0,.86),(1,1),(l-1,1),(l,.86))])
        for s in(-3,3):tube('red' if s>0 else 'epdm',[q+u*s-d*(8 if m=='phosphate' else -l-8),q+u*s+d*(1 if m=='phosphate' else l-1)],1.5,8,0)
    half((90,17,-114),(.28,0,-.96),'phosphate',11)
    p,d=((93.1,17,-125),(.28,0,-.96)) if not off else ((99,40,-138),(.5,-.75,-.45))
    half(p,d,'dark',14);e=V(p)+V(d).normalized()*20
    tube('epdm',[e,e+V(d).normalized()*12,(104,4,-176),(110,-24,-205),(113,-38,-226)],3.4,10,2)
    finish(key)
def pumpfoot():
    # Clamp legs down from the band round the pump, feet out to the shelf.
    for s in(-1,1):
        prism('zinc',[(s*37,-13),(s*40,-13),(s*40,-47),(s*42,-49),(s*58,-49),(s*58,-52),(s*40.5,-52),(s*37,-48.5)][::-s],-10,10,'y',.25)
        hole((s*48,0,-49),Z,3.7,7.4)
    finish('pumpFoot186')
def regfoot():
    prism('zinc',[(-60,-8),(-54,-14),(54,-14),(60,-8),(60,8),(54,14),(-54,14),(-60,8)],-52,-49,'z',.3)
    for s in(-1,1):hole((s*48,0,-49),Z,3.7,7.4)
    finish('regFoot186')
def shelf(key,wall):
    # Folded shelf on the inner fender, slotted for both sizes of foot. Top on z 0.
    prism('phosphate',[(-64,-14),(-58,-19),(wall-3,-19),(wall-3,19),(-58,19),(-64,14)],-3.2,0,'z',.3)
    box('phosphate',(wall-3,-19,-40),(wall,19,0),.3)
    for y in(-18.6,15.6):prism('phosphate',[(wall-3,-3),(wall-3,-36),(-20,-3)],y,y+3,'y',.2)
    for s in(-1,1):
        for x in(43,45.5,48):pin('dark',(s*x,0,-.1),(s*x,0,.12),3.6,14);pin('dark',(s*x,0,-3.3),(s*x,0,-3.1),3.6,14)
    finish(key)
def clamp():
    # Half band over the filter. One foot hooks under, the other takes the screw.
    out=[(24.2*cos(radians(a)),24.2*sin(radians(a))) for a in range(0,181,15)];inn=[(22.3*cos(radians(a)),22.3*sin(radians(a))) for a in range(180,-1,-15)]
    prism('zinc',[(24.2,-16),*out,(-24.2,-16),(-22.3,-16),*inn,(22.3,-16)],-8,8,'y',.2)
    for s in(-1,1):prism('zinc',[(s*22.3,-17.4),(s*42,-17.4),(s*42,-15),(s*22.3,-15)][::s],-9,9,'y',.2)
    hole((-33,0,-15),Z,3.7,7.2);finish('filterClamp186')
def small():bolt('boltS186',11.1,5.8,8,1.2,3.2,15)
# Track parts -----------------------------------------------------------------
def dome(p,axis,r,mat='dark'):
    turn(mat,p,[(0,r),(r*.35,r*.9),(r*.6,r*.5),(r*.68,.2)],axis,12)
def boss(p,axis,l=6,af=14):
    turn('steel807',p,[(0,af/2/.866),(l,af/2/.866)],axis,6)
def flare():
    # Tube nut. Seat at 0, the tube comes out through the far end.
    turn('brass',(0,0,0),[(-1,3.6),(0,3.6),(0,5.6),(9.5,5.6),(10.5,4.9),(12.5,3.4)],Z,6);finish('flareNut186')
def pigtail(pts,axis,colors=('red','epdm')):
    for i,m in enumerate(colors):
        o=V((3.2*(i*2-1),0,0));tube(m,[V(p)+o for p in pts],1.5,8,2)
def half(p,d,m,l=13,w=8,h=5.5):
    d=V(d).normalized();u,v=basis(d);q=V(p)
    loft(m,[[q+d*z+(u*a+v*b)*k for a,b in((w,h),(-w,h),(-w,-h),(w,-h))] for z,k in((0,.86),(1,1),(l-1,1),(l,.86))])
def lock():
    # Origin on the joint between coil and valve block.
    turn('phosphate',(0,0,0),[(0,14),(.6,18),(43,18),(45,16)],Z,30);turn('zinc',(0,0,44),[(0,14),(3,14),(4,12.6)],Z,24);turn('zinc',(0,0,-1.5),[(0,19.2),(2.4,19.2)],Z,30)
    box('brass',(-17,-17,-27),(17,17,-1.4),1.2);turn('zinc',(0,0,-27),[(0,8),(5,8),(6,7)],SD,6)
    boss((17,0,-13),X);boss((0,17,-13),YV)
    # Foot shares the stud of the master cylinder flange.
    prism('zinc',[(-15,-8),(15,-8),(16,40),(60,58),(63,70),(56,80),(46,80),(-8,48),(-15,40)],-25.4,-22.6,'y',.3)
    ring('zinc',(0,0,12),Z,8,19.6,18,30);ring('zinc',(0,0,32),Z,8,19.6,18,30)
    for z in(12,32):box('zinc',(-9,-23,z-4),(9,-17,z+4),.3)
    hole((52,-22.6,70),YV,4.6,8.6)
    pigtail([(0,0,46),(0,2,54),(-14,6,58),(-28,9,50),(-30,10,36)],Z);half((-30,10,38),(0,0,-1),'dark')
    finish('trackLock186')
def lead():
    # The other half of the plug with its cable. Origin on the joint, hangs down.
    half((0,0,0),(0,0,-1),'ivory',12,7.2,4.7)
    tube('epdm',[(0,0,-11),(0,0,-26),(3,-4,-60),(2,-18,-110),(0,-34,-128)],3.2,10,2);finish('trackLead186')
def locklines():
    # Master cylinder frame: out of its rear port, through the solenoid, down to the front brakes.
    tube('nickel',[(-37,48,-14),(-37,48,-50),(-37,48.5,-74),(-46,49.6,-83),(-58,50,-83)],2.4,12,3)
    tube('nickel',[(-82,74,-83),(-82,94,-83),(-83,105,-92),(-86,107,-116),(-90,98,-230),(-92,74,-330)],2.4,12,3);finish('trackLockLine186')
def valve():
    box('aluminium111',(-13,-17,-26),(13,17,25),1.4);boss((13,0,10),X,5);boss((0,17,-12),YV,5)
    turn('steel807',(0,0,25),[(0,8.5),(3,8.5),(4,6)],Z,6);pin('steel807',(0,0,26),(0,0,34),3.6,16)
    prism('zinc',[(-10,-40),(10,-40),(13,-34),(13,34),(10,40),(-10,40),(-13,34),(-13,-34)],-20.5,-17.2,'y',.3)
    for z in(-33,33):dome((0,-17.2,z),YV,4)
    finish('trackValve186')
def knob():
    n=20;r=13
    prism('dark',[((r if i%2 else r-1.1)*cos(pi*i/n),(r if i%2 else r-1.1)*sin(pi*i/n)) for i in range(2*n)],0,13,'z',.6)
    prism('ivory',[(1,-1),(11,-1),(11,1),(1,1)],12.9,13.4,'z',.1);turn('steel807',(0,0,-1),[(0,6.5),(1.4,6.5)],Z,6);finish('trackKnob186')
def valvelines():
    tube('nickel',[(-37,102,-14),(-37,102,-22),(-44,101,-33),(-66,96,-35),(-92,84,-17),(-114,56,-15),(-135,47,-15)],2.4,12,3)
    tube('nickel',[(-152,69,-37),(-152,88,-37),(-153,98,-46),(-155,100,-70),(-150,92,-210),(-140,74,-350)],2.4,12,3);finish('trackValveLine186')
def step():
    prism('phosphate',[(-66,-10),(-55,-34),(55,-34),(66,-10),(74,-10),(76,-8),(76,8),(74,10),(66,10),(55,34),(-55,34),(-66,10),(-74,10),(-76,8),(-76,-8),(-74,-10)][::-1],0,2.6,'y',.3)
    box('dark',(-54,2.6,-34),(54,38,34),2.4)
    for s in(-1,1):hole((s*66,2.6,0),YV,3.4,7.4)
    prism('aluminium111',[(-48,-27),(48,-27),(48,27),(-48,27)],38,38.8,'y',.2)
    for x in(-26,8):
        ring('dark',(x,38.7,4),YV,.5,15.5,12.6,30)
        for i in range(10):
            a=2*pi*i/10;c=V((x+14*sin(a),38.9,4+14*cos(a)));pin('ivory',c,c+V((0,.5,0)),1.0 if i else 1.7,8)
    ring('zinc',(37,38.6,14),YV,1.4,4.6,2.6,18);dome((37,38.7,14),YV,3.2,'red')
    pigtail([(30,20,-32),(30,20,-42),(30,21,-52)],Z);half((30,21,-49),(0,0,-1),'dark')
    finish('trackStep186')
def dial():
    turn('phosphate',(0,0,0),[(0,11.4),(2,11.4),(3,9.6),(10,9),(11,8)],Z,26);prism('ivory',[(-.9,2),(.9,2),(.9,8.4),(-.9,8.4)],10.9,11.5,'z',.1)
    prism('phosphate',[(-1.6,7),(1.6,7),(0,12.6)],0,2.4,'z',.1);finish('trackDial186')
SLOPE=.1955;AXIS=lambda y:-191.6+SLOPE*y
def tbar():
    # Origin on the axle centre line over the spring. The rear plate hangs on the U-bolt studs,
    # the tube runs under the spring to just below its front eye.
    d=V((0,1,SLOPE)).normalized();q=lambda y,x,z:V((x,y,AXIS(y)+z))
    def tubing(m,a,b,w,t):
        o=lambda y,k:[q(y,x,z) for x,z in((k,k-2),(k-2,k),(2-k,k),(-k,k-2),(-k,2-k),(2-k,-k),(k-2,-k),(k,2-k))]
        loft(m,[o(a,w),o(b,w),o(b,w-t),o(a,w-t)],wrap=True)
    tubing('red',-46,646,16,3)
    def plate():prism('red',[(-54,-64),(54,-64),(58,-60),(58,60),(54,64),(-54,64),(-58,60),(-58,-60)],-145,-140,'z',.4)
    plate()
    for x in(-36,36):
        for y in(-49,49):hole((x,y,-140),Z,6.4,9.4);hole((x,y,-145),SD,6.4,10.6)
    for s in(-1,1):
        x=s*16.2
        prism('red',[(-62,-144.6),(62,-144.6),(62,-160),(40,AXIS(40)-10),(-44,AXIS(-44)-10),(-62,-168)],min(x,x+s*5),max(x,x+s*5),'x',.3)
    def ear():prism('red',[(-50,501),(50,501),(50,529),(-50,529)],AXIS(515)-21,AXIS(515)-16.4,'z',.3)
    ear()
    for x in(-37,37):hole((x,515,AXIS(515)-16.4),Z,5.6,8);hole((x,515,AXIS(515)-21),SD,5.6,8)
    turn('steel807',(0,612,AXIS(612)+15),[(0,11),(6,11),(7,10)],Z,6);turn('steel807',(0,612,AXIS(612)-15),[(0,11),(5,11)],SD,6)
    finish('trackBar186')
def strap():
    # U-bolt over the main leaf, legs down through the ears of the bar. Origin as the bar.
    b=AXIS(515)-21;top=-14
    tube('zinc',[(-37,515,b-20),(-37,515,top-14),(-33,515,top-4),(-24,515,top),(24,515,top),(33,515,top-4),(37,515,top-14),(37,515,b-20)],4.9,14,3)
    finish('trackStrap186')
def snub():
    # Rubber on a threaded stud. Origin on top of the bar's collar, screwed all the way down.
    turn('zinc',(0,0,7.4),[(0,15),(2,17),(3,17)],Z,26);turn('epdm',(0,0,10.2),[(0,16.5),(2,17.5),(7,17),(10,14),(11,9),(11,.3)],Z,28)
    at(lambda:thread('zinc',-64,8,5.8,Z,1.8),(0,0,0));turn('steel807',(0,0,-62),[(0,10),(1,11),(9,11),(10,10)],SD,6);finish('trackSnub186')
def tracknut():nut('trackNut186',19,10,14)
JOBS=dict(holdBar186=bar,holdRod186=rod,holdNut186=lambda:nut('holdNut186',12.7,8.5,9.5),batteryTray130=traybay,trayBase160=base,trayRear160=rear,
 coilFoot150=coilfoot,coilPlate186=coilplate,coil=coil,coil120=coil120,coilWire186=coilwire,coilNut186=lambda:nut('coilNut186',9.5,4.6,5.8,'brass'),
 m4chargeCable=lambda:cable('m4chargeCable',-257,318,-90),m4starterCable=lambda:cable('m4starterCable',228,-170,-301),cableNut186=lambda:nut('cableNut186',18,8,11.5),
 m4feed=feed,feedNut186=feednut,fanPlug186=lambda:fanplug('fanPlug186',False),fanPlugOff186=lambda:fanplug('fanPlugOff186',True),
 pumpFoot186=pumpfoot,regFoot186=regfoot,shelfP186=lambda:shelf('shelfP186',78),shelfR186=lambda:shelf('shelfR186',66),filterClamp186=clamp,boltS186=small,
 flareNut186=flare,trackLock186=lock,trackLead186=lead,trackLockLine186=locklines,trackValve186=valve,trackKnob186=knob,trackValveLine186=valvelines,
 trackStep186=step,trackDial186=dial,trackBar186=tbar,trackStrap186=strap,trackSnub186=snub,trackNut186=tracknut)
for k,f in JOBS.items():
    if not want or k in want:fresh();f()
