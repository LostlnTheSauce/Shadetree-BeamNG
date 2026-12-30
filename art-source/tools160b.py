"""Diagnostic tools, 1.6.0. Millimetres. Each tool keeps the origin, needle pivot,
socket and probe points used by diagnosis.lua, stgDiagnosis092.lua and probe270.lua."""
_p=open('parts160.py').read();exec(_p[:_p.index('@part\ndef regulator')])
_l=_f[_f.index('def letters('):_f.index('def counter(')].replace('resolution_u=5','resolution_u=2');exec(_l)  # small print needs few segments
import subprocess,tempfile
_was=Path(tempfile.mkdtemp())
def before(key):
    f=_was/f'stg_{key}.dae'
    if not f.exists():f.write_bytes(subprocess.check_output(['git','show',f'ef23a3c:mod/art/shapes/shadetree_grant/stg_{key}.dae']))
    return read(key,_was)
def moved(fn,m):
    """Draw fn, then place everything it drew with matrix m."""
    k=len(bm.verts);j=len(bm.faces);fn();bm.verts.ensure_lookup_table();bm.faces.ensure_lookup_table()
    for v in bm.verts[k:]:v.co=m@v.co
    if m.determinant()<0:
        for f in bm.faces[j:]:f.normal_flip()
def flat(text,x,y,z,h,mat='dark',wide=None,deep=.3,bold=.02):
    """Lettering lying on a face that looks up, read from -Y."""
    moved(lambda:letters(text,0,0,0,h,mat,False,deep,wide,bold),Matrix(((1,0,0,x),(0,0,1,y),(0,-1,0,z),(0,0,0,1))))
def box(mat,a,b):loft(mat,[[(a[0],a[1],z),(b[0],a[1],z),(b[0],b[1],z),(a[0],b[1],z)] for z in (a[2],b[2])])
def sweep(f):return radians(225-270*f)
def tick(c,z,r0,r1,w,a,mat):
    d=V((cos(a),sin(a),0));u=V((-sin(a),cos(a),0));c=V((*c,z))
    loft(mat,[[c+d*r0-u*w+Z*h,c+d*r1-u*w+Z*h,c+d*r1+u*w+Z*h,c+d*r0+u*w+Z*h] for h in (-.1,.25)])
def band(c,z,r0,r1,f0,f1,mat):
    n=max(3,int(abs(f1-f0)*40));A=[sweep(f0+(f1-f0)*i/n) for i in range(n+1)];c=V((*c,z))
    q=[c+V((cos(a)*r1,sin(a)*r1,0)) for a in A]+[c+V((cos(a)*r0,sin(a)*r0,0)) for a in A[::-1]]
    for i in range(n):
        s=[q[i],q[i+1],q[-2-i],q[-1-i]];loft(mat,[[p+Z*h for p in s] for h in (-.1,.16)])
def dial(c,R,top,low,nums,unit,minor=5,face='ivory',ink='rubber',boot='rubber',bezel='chrome',bands=(),small=None,ribs=True):
    """Pressure gauge lying face up. nums: labels spread over 270 degrees."""
    x,y=c;p=(x,y,0);h=top-low
    turn(boot,p,[(low+1.6,R-2.4),(low,R-3.6),(low,R-9),(low,.1)][::-1]+[(low+3.4,R-.4),(low+5,R),(top-5,R),(top-3.6,R-.6),(top-3.4,R-2)],Z,56)
    if ribs:
        for a in around(28):
            d=V((cos(a),sin(a),0));u=V((-sin(a),cos(a),0));q=V((x,y,0))+d*(R-.3)
            loft(boot,[[q-u*1.7+Z*(low+5.5),q+d*1.5-u*.8+Z*(low+5.8),q+d*1.5+u*.8+Z*(low+5.8),q+u*1.7+Z*(low+5.5)],[q-u*1.7+Z*(top-5.6),q+d*1.5-u*.8+Z*(top-5.9),q+d*1.5+u*.8+Z*(top-5.9),q+u*1.7+Z*(top-5.6)]])
    r=R-1.2
    turn(bezel,p,[(top-4.4,r-3),(top-4.4,r-.4),(top-3.6,r),(top+.6,r),(top+1.8,r-.7),(top+2.2,r-1.8),(top+1.7,r-2.8),(top-.6,r-3.6)],Z,56,True)
    f=r-3.3;turn(face,p,[(top-3,f),(top,f)],Z,56)
    for a,b,m in bands:band(c,top,f-3.4,f-1.1,a,b,m)
    n=(len(nums)-1)*minor
    for i in range(n+1):
        big=i%minor==0;half=minor%2==0 and i%(minor//2)==0
        tick(c,top,f-(6.4 if big else 4.6 if half else 3.8),f-.9,.42 if big else .2,sweep(i/n),ink)
    k=small or R*.155
    for i,t in enumerate(nums):
        a=sweep(i/(len(nums)-1));q=f-(6.9 if R>25 else 5.9)-k*(.52+.24*(len(t)-1)*abs(cos(a)));flat(t,x+q*cos(a),y+q*sin(a),top+.02,k,ink)
    flat(unit,x,y-R*.27,top+.02,k*.72,ink)
    if R>34:flat('SHADETREE',x,y+R*.25,top+.02,k*.5,ink)
    tick(c,top,f-9,f-7.6,.5,sweep(-.012),'nickel')
    return f
def pointer(c,z,R,f,mat='red'):
    """Fixed hand, resting on its stop."""
    moved(lambda:hand(R,mat),Matrix.Translation((*c,z))@Matrix.Rotation(sweep(f),4,'Z'))
def hand(L,mat):
    prism(mat,[(L,-.22),(L,.22),(3,1.0),(-L*.16,1.1),(-L*.26,2.1),(-L*.30,1.6),(-L*.30,-1.6),(-L*.26,-2.1),(-L*.16,-1.1),(3,-1.0)],-.35,.35)
    turn('dark',(0,0,0),[(-1.6,2.9),(.7,2.9),(1.3,2.2),(1.5,.1)],Z,20)
def hose(pts,r=4.1,mat='rubber'):limb(pts,[r]*len(pts),mat,14)
def crimp(p,d,r=4.1,L=13,mat='brass'):
    """Swaged ferrule over a hose end at p, looking along d."""
    p=V(p);d=V(d).normalized();s=r+1.5
    turn(mat,p-d*L*.5,[(0,r+.2),(.6,s),(2.4,s),(2.9,s-.7),(3.8,s-.7),(4.3,s),(6.6,s),(7.1,s-.7),(8,s-.7),(8.5,s),(L-.6,s),(L,r)],d,20)
def nut(p,d,af=13,L=7,mat='brass',then=None):
    p=V(p);d=V(d).normalized();r=af*.577;turn(mat,p,[(0,r*.9),(.8,r),(L-.8,r),(L,r*.9)],d,6)
    if then:turn(mat,p+d*L,then,d,20)
def thread(p,d,r,L,mat='brass',pitch=1.6):
    n=int(L/pitch);turn(mat,V(p),[q for i in range(n) for q in ((i*pitch,r*.86),((i+.5)*pitch,r))]+[(L,r*.84),(L,.1)],V(d).normalized(),18)
def knurl(p,d,r,L,mat,n=20,deep=.7):
    p=V(p);d=V(d).normalized();u,v=basis(d);A=around(n*2)
    loft(mat,[[p+d*h+(u*cos(a)+v*sin(a))*(k-(deep if i%2 else 0)) for i,a in enumerate(A)] for h,k in ((0,r-1),(1,r),(L-1,r),(L,r-1))])
def croc(mat):
    """Alligator clip. Tip at z 0, cable leaves at z 66."""
    for s in (-1,1):
        def jaw():
            # folded sheet jaw with teeth, open rear loop to squeeze
            t=[(2.4 if i%2 else .5,z) for i,z in enumerate(np.linspace(1.5,17,12))]
            prism('nickel',[(1.6,0),(4.0,2),(6.4,23),(4.6,24),(2.2,18),(2.2,1)],-3.1,3.1,'y')
            for z in np.linspace(2.4,16.4,8):prism('nickel',[(2.3,z-.9),(2.3,z+.9),(.35,z)],-3.0,3.0,'y')
            rows=[]
            for z,x,w,d in ((19.6,4.4,2.6,1.2),(21,4.2,4.6,2.6),(25,5.4,5.2,3.4),(34,8.0,5.6,3.6),(45,9.6,5.6,3.2),(54,8.8,5.0,2.8),(59,7.2,3.8,2.0),(61,6.6,2.2,1.1)):rows.append([V((x+d*cos(a),w*sin(a)*.95,z)) for a in around(16)])
            loft(mat,rows)
            for z in (32,36,40,44):block(mat,12.0-abs(z-41)*.09,0,z,1.6,7,1.5,.4,1)
        moved(jaw,Matrix.Scale(s,4,(1,0,0)))
    pin('zinc',(0,-4.6,23),(0,4.6,23),1.7,14)
    for s in (-1,1):turn('zinc',(0,s*4.6,23),[(0,2.7),(s*.9,2.4)],Y,14)
    spring_coil('zinc',3.0,.6,[21.5+i*.25 for i in range(13)],16,6)
    turn('dark',(0,0,40),[(0,2.6),(3,3.4),(12,3.4),(13,2.6),(15,2.6),(16,3.2),(18,3.2),(19,2.5),(21,2.5),(22,3),(24,3),(26,1.9)],Z,18)
def plugtip(x,y):
    """Spark plug hole adapter pointing +Y."""
    crimp((x,y-4,9),Y,4,13);knurl((x,y+2,9),Y,6.6,11,'phosphate')
    turn('brass',(x,y+13,9),[(0,5.4),(6,5.4),(6.4,4.6),(7,4.6)],Y,20);turn('epdm',(x,y+20,9),[(0,4.8),(.5,5.9),(1.7,5.9),(2.2,4.8)],Y,20)
    thread((x,y+22,9),Y,5.6,11);

@part
def compression():
    dial((-7,18),31,20,3,['0','60','120','180','240','300'],'PSI',6,small=4.2)
    pointer((-7,18),21.6,20,0)
    # brass tee with the pressure release button, hose loop, plug adapter
    nut((-7,-10,10),-Y,15,8);turn('brass',(-7,-18,10),[(0,6),(9,6),(9.6,5)],-Y,22)
    turn('brass',(-13,-22,10),[(0,4.2),(5,4.2),(5.4,3.4)],-X,18);turn('zinc',(-18,-22,10),[(0,2.6),(3,2.6),(3.6,2)],-X,16);turn('red',(-21,-22,10),[(0,4),(3.4,4),(4.2,3.2)],-X,20)
    crimp((-7,-32,9),-Y);hose([(-7,-28,9),(-7,-48,8),(-3,-72,6),(12,-84,5),(28,-76,5),(35,-50,6),(36,-10,8),(36,30,9),(36,46,9)])
    plugtip(36,48);out('p5compression')

@part
def leak():
    for s,nums,u,b in ((-1,['0','20','40','60','80','100'],'PSI',()),(1,['0','20','40','60','80','100'],'%',((0,.2,'blue'),(.2,.4,'plated'),(.4,1,'red')))):
        c=(s*22.5,34);dial(c,21.4,21,5,nums,u,2,bands=b,small=2.7);pointer(c,22.6,13.5,0 if s<0 else 0)
        nut((s*22.5,13,12),-Y,12,5)
    block('satin111',0,1,12,74,15,15,2.6)
    for s in (-1,1):hexbolt((s*8,1,19.4),Z,5,2.6,'zinc',False,False)
    # regulator bonnet and knob, air nipple on the left, tested cylinder on the right
    turn('satin111',(0,-6,12),[(0,10),(6,10),(8,7),(14,7)],-Y,28);knurl((0,-20,12),-Y,11.5,13,'red',18,.9);turn('dark',(0,-33,12),[(0,7),(.6,6.6)],-Y,24)
    nut((-37,1,12),-X,11,5);turn('steel807',(-42,1,12),[(0,4),(2,4),(2.6,3),(4,3),(5,4),(7,3.2),(7.4,2)],-X,18)
    nut((28,-6,12),-Y,11,5);crimp((28,-16,11),-Y,3.8,11)
    hose([(28,-13,11),(28,-34,10),(24,-60,8),(8,-80,6),(-14,-82,5),(-30,-68,5),(-35,-48,6),(-35,-37,7)],3.8)
    crimp((-35,-34,7),Y,3.8,11);knurl((-35,-28,7),Y,6.4,14,'phosphate',16)
    out('p5leak')

@part
def plug():
    # Folding inspection loupe: domed lens in a grooved rim, turned handle
    turn('nickel',(0,0,0),[(1,33.4),(0,34.4),(0,35.4),(1.4,37),(10,37),(10.8,36.4),(12.6,36.4),(13.4,37),(22.4,37),(24,35.4),(24,34),(22.6,33)],Z,72,True)
    turn('glass',(0,0,0),[(3,.1),(3.6,12),(5.4,23),(8.4,33.2),(16,33.2),(19,23),(20.6,12),(21.2,.1)],Z,56)
    turn('nickel',(0,-36,12),[(0,6),(3,5),(7,4.4),(10,5),(10.6,7.4),(19,7.6),(20,7)],-Y,28)
    turn('walnut',(0,-55.4,12),[(0,7.2),(3,8.8),(10,9.6),(20,8.8),(28,9.4),(34,9.8),(38,8.8),(40.4,6),(41,.1)],-Y,28)
    out('p5plug')

@part
def filter():
    # Oil filter cutter: C frame, two rollers, cutting wheel on a screw fed slide
    def add():
        block('x',24,0,17,16,104,20,4);block('x',2,46,17,58,20,20,5);block('x',2,-40,17,58,20,20,5)
        for x in (-17,9):pin('x',(x,40,17),(x,56,17),9.5,24)
    def cut():
        for x in (-17,9):pin('x',(x,33,11),(x,33,23),12,28)
        block('x',-3,35,17,58,16,11.6,.3,1);block('x',-6,-40,17,18,40,11,.3,1)
    casting('red',add,cut,voxel=1.0,soft=4,tris=2600)
    for x in (-17,9):turn('steel807',(x,34,11.6),[(0,7.6),(.6,8.4),(4,8.4),(4.6,7),(6.4,7),(7,8.4),(10.4,8.4),(11,7.6)],Z,30);pin('zinc',(x,34,5.4),(x,34,28.6),2.6,16)
    block('steel807',-6,-27,17,17,30,10.4,1.2);turn('phosphate',(-6,-12,14.6),[(0,4),(1.6,11.4),(2.4,12),(3.2,11.4),(4.8,4)],Z,40);pin('zinc',(-6,-12,9),(-6,-12,25),3,18)
    for s in (-1,1):block('steel807',-6,-17,17+s*5,11,18,2.6,1)
    thread((-6,-48,17),-Y,5,20,'phosphate',1.8);knurl((-6,-68,17),-Y,14,18,'satin111',18,1.2);turn('dark',(-6,-86,17),[(0,8),(.5,7.6)],-Y,24)
    out('p5filter')

@part
def vacuum():
    dial((0,32),38,30.8,4,['0','5','10','15','20','25','30'],'inHg',5,boot='blue')
    nut((0,-4,14),-Y,16,9);crimp((0,-17,13),-Y,4.4)
    hose([(0,-14,13),(0,-34,12),(-4,-62,9),(-18,-78,7),(-34,-68,6),(-40,-44,8),(-40,-22,10),(-40,-14,10)],4.4)
    crimp((-40,-12,10),Y,4.4,11);turn('rubber',(-40,-7,10),[(0,6),(3,6.4),(16,4),(20,3),(20.4,1.6)],Y,20)
    out('p5vacuum')

@part
def fuelGauge():
    dial((0,33),38,29.6,3,['0','15','30','45','60'],'PSI',5,boot='ember')
    pointer((0,33),31.2,25.5,0)
    nut((0,-3,14),-Y,16,9);turn('brass',(0,-12,14),[(0,6),(4,6)],-Y,20);crimp((0,-20,13),-Y,4.4)
    hose([(0,-17,13),(0,-36,12),(-5,-64,9),(-20,-79,7),(-34,-70,6),(-38,-52,7),(-38,-40,8)],4.4)
    crimp((-38,-38,8),Y,4.4,11);nut((-38,-32,8),Y,13,8,'ember',[(0,5),(5,5.8),(5.6,4.6),(9,5.4),(9.6,4),(12,3.2)])
    out('p5fuelGauge')

@part
def oilGauge():
    dial((0,32),39,30.8,3,['0','25','50','75','100'],'PSI',5,'dark','ivory',bands=((0,.15,'red'),))
    nut((0,-5,14),-Y,17,9);crimp((0,-18,13),-Y,4.6)
    hose([(0,-15,13),(0,-36,12),(-5,-63,9),(-20,-78,7),(-32,-70,7),(-34,-50,9),(-34,-34,11)],4.6)
    crimp((-34,-31,11.5),Y,4.6,11);nut((-34,-25,11.8),Y,13,8);thread((-34,-17,11.8),Y,4.8,10)
    out('p5oilGauge')

@part
def coolGauge():
    dial((0,32),39,30.8,3,['0','3','6','9','12','15'],'PSI',6,bands=((.85,1,'red'),))
    # hand pump under the dial, hose barb to the cap adapter
    block('satin111',0,-10,15,30,14,24,4);nut((14,-10,13),X,12,6,'brass',[(0,4.4),(3,5),(3.6,3.8),(6.6,4.8),(7.2,3.6),(10,3)])
    turn('red',(-15,-10,15),[(0,4),(5,4),(6,3)],-X,18)
    turn('blue',(0,-17,15),[(0,12),(1,13.6),(38,13.6),(39,12.4)],-Y,36)
    for y in (-22,-51):turn('nickel',(0,y,15),[(0,13.4),(.6,14.6),(3.4,14.6),(4,13.4)],-Y,36)
    turn('dark',(0,-56,15),[(0,12.4),(3,11),(4,6)],-Y,30);pin('chrome',(0,-58,15),(0,-84,15),3.6,18)
    limb([(-29,-85,15),(-14,-86,15),(0,-86.4,15),(14,-86,15),(29,-85,15)],[5.4,6.4,6,6.4,5.4],'rubber',18)
    for s in (-1,1):
        for i in range(4):turn('rubber',(s*(11+i*4),-86,15),[(0,6.3),(.5,7),(1.5,7),(2,6.3)],X,20)
    out('p5coolGauge')

@part
def dial092():
    dial((0,32),29.5,30.8,8,['0','0.3','0.6','0.9','1.2','1.5'],'mm',6,small=3.5,ribs=False,boot='satin111')
    # back plunger arm, swivel clamp and post down to the magnetic base
    block('satin111',0,-6,14,15,30,11,4);turn('satin111',(0,-19,3),[(0,6),(1,7),(19,7),(20,6)],Z,28);turn('brass',(0,-19,0),[(0,4.4),(3.4,4.4)],Z,20)
    turn('dark',(0,-19,23),[(0,5),(2,6),(6,6),(7,5)],Z,20)
    block('red',0,-53,15,56,50,30,4);block('steel807',0,-53,1.6,57,51,3.2,.8)
    for s in (-1,1):block('steel807',s*28.2,-53,12,1,44,17,.3,1)
    turn('dark',(0,-58,30),[(0,13),(2,13),(2.4,12.4)],Z,36);block('nickel',0,-58,34,7,24,5,2);flat('ON',18,-46,30.05,4,'ivory');flat('OFF',-18,-46,30.05,4,'ivory')
    turn('chrome',(0,-34,29.4),[(0,5),(3,5),(3.6,4)],Z,24)
    turn('dark',(-9,-26,15),[(0,6),(9,6),(10,5)],-X,22);knurl((-19,-26,15),-X,8.6,8,'dark',14,.8)
    out('p5dial092')
    # switchable magnet that holds on the brake drum, and the spring plunger
    prism('steel807',[(-20,-104),(-14,-104),(-6,-97),(6,-97),(14,-104),(20,-104),(20,-62),(16,-58),(-16,-58),(-20,-62)],-74,-36,'y',.8)
    block('red',0,-55,-60,41,39,7,1.6);turn('chrome',(0,-55,-57),[(0,7),(4,7),(5,5.4),(57,5.4),(58,5)],Z,24)
    turn('dark',(20,-55,-80),[(0,7),(4,7),(4.6,6)],X,24);block('nickel',26,-55,-80,3.4,3.6,12,1)
    out('p5shoe092')
    turn('chrome',(0,-19,-93),[(0,2),(98,2),(98.6,1.6)],Z,16);turn('brass',(0,-19,-102),[(0,.4),(.6,1.6),(1.8,2.4),(3,2.6),(4.4,2.2),(5,3),(9,3),(10,2.2)],Z,20)
    out('p5plunger092')

@part
def meter_live():
    # Same instrument as the one lying on the tray, at the size it is held
    block('tool160',0,0,16.4,73,146,32.6,8,4)
    for s in (-1,1):
        for i in range(9):block('tool160',s*36.4,-28+i*7,17,2.2,3.4,22,1)
    block('dark',0,0,33.8,64,134,5.4,2.2,3)
    block('epdm',0,41,36.6,60,33,2.6,1.2);block('glass',0,40,38.0,54,23,1.8,.8)
    flat('V DC',18.6,49.6,38.92,2.5,'dark');flat('AUTO',-19,49.6,38.92,2.5,'dark')
    flat('SHADETREE',0,61.2,36.52,4.6,'ivory')
    for x,t in ((-21,'HOLD'),(-7,'RANGE'),(7,'REL'),(21,'MIN')):block('ash',x,17,37,10.6,5.6,2,1);flat(t,x,17,38.02,2,'ivory',8.6)
    turn('epdm',(0,-14,36.4),[(0,17.6),(1,17.6),(1.8,16.8),(2.2,15)],Z,48);knurl((0,-14,38),Z,13.8,5.4,'ash',22,.8);block('ash',0,-14,43.8,6.4,26,5,2.2);block('ivory',0,-3.6,46.3,1.2,5,.4,0)
    for i,(t,m) in enumerate((('OFF','red'),('V~','ivory'),('V','ivory'),('mV','ivory'),('OHM','ivory'),('Hz','ivory'),('mA','ivory'),('A','ivory'))):
        a=radians(90-(i-0)*360/8);flat(t,24.6*cos(a) if abs(cos(a))>.1 else 0,-14+22.4*sin(a),36.52,2.9,m)
    for i in range(24):tick((0,-14),36.5,18.3,19.4,.18,radians(15*i),'ivory')
    for x,m,t in ((-15,'dark','COM'),(15,'red','V OHM'),(0,'plated','10A')):
        turn(m if x else 'epdm',(x,-54,36),[(0,6.4),(1,6.4),(1.6,5.6)],Z,28)
        if x:turn(m,(x,-54,36),[(0,4.4),(7,4.4),(8,3.6)],Z,22)
        else:turn('plated',(x,-54,37.5),[(0,2.6),(.3,2.4)],Z,20)
        flat(t,x,-63.6 if x else -45.6,36.52,2.8,'ivory')
    out('p5liveMeter092')
    # LCD figures, seven segments with cut corners and a slight lean
    seg={'a':(0,1,0),'b':(1,.5,1),'c':(1,-.5,1),'d':(0,-1,0),'e':(-1,-.5,1),'f':(-1,.5,1),'g':(0,0,0)}
    shown='abcdef,bc,abged,abgcd,fgbc,afgcd,afgedc,abc,abcdefg,abcdfg,g'.split(',')
    for i,q in enumerate(shown):
        for k in q:
            sx,sy,up=seg[k];x,y=sx*3.1,sy*6.4;L=(2.9 if up else 2.75);w=.72
            if up:y=sy*6.4
            o=[(-L,0),(-L+w,-w),(L-w,-w),(L,0),(L-w,w),(-L+w,w)];o=[((x-b),(y+a)) for a,b in o] if up else [(x+a,y+b) for a,b in o]
            prism('dark',[(a+b*.09,b) for a,b in o],-.25,.25)
        out(f'p5digit092_{i}')

@part
def probes():
    for name,mat in (('Red','red'),('Black','dark')):
        croc(mat if name=='Red' else 'rubber');out(f'p5clip{name}092')
        turn('nickel',(0,0,0),[(0,.15),(3,1.2),(24,1.3)],Z,14);m=mat if name=='Red' else 'epdm'
        turn(m,(0,0,21),[(0,1.9),(1,2.6),(9,4),(10,4.4),(10.8,8.4),(12,9),(13.2,8.4),(14,5.4),(18,5.2),(24,5.8),(50,5.4),(58,5)],Z,26)
        for i in range(6):turn(m,(0,0,42+i*4.6),[(0,5.3),(.6,6.3),(2,6.3),(2.6,5.3)],Z,24)
        turn('dark',(0,0,78),[(0,5.3),(2,5.3),(3,4.4),(6,4.4),(7,5),(9,5),(10,4),(13,4),(14,4.6),(16,4.6),(17,3.6),(20,3.6),(21,4.2),(23,4.2),(24,3.2),(32,2.2)],Z,20)
        out(f'p5probe{name}092')
        turn(mat if name=='Red' else 'rubber',(0,0,0),[(0,1.9),(1000,1.9)],Z,12);out(f'p5lead{name}092')
    turn('rubber',(0,0,0),[(0,3.4),(1000,3.4)],Z,14);out('p5probeLead270')

@part
def hands():
    for k,L,m in (('p5needle270',27,'ember'),('p5needle550',27,'red'),('p5hand092',23,'oxblood')):hand(L,m);out(k)
    turn('glow',(0,0,0),[(0,3),(1,3),(1.8,2),(2.1,.1)],Z,20);out('p5ready092')

@part
def adapters():
    # knurled quick coupler with its hose, and the oil pressure tap
    nut((0,0,-6),Z,13,8);turn('brass',(0,0,2),[(0,5.4),(2,5.4)],Z,22);knurl((0,0,4),Z,7,12,'brass',16);turn('steel807',(0,0,16),[(0,5.6),(3,5.6)],Z,22)
    turn('rubber',(0,0,18.6),[(0,6),(1,7),(4,7),(5,6),(7,6),(8,6.8),(10,6.8),(11,5.6),(13,5.6),(14,6.2),(16,6.2),(17,5),(20.4,5)],Z,22);out('p5coupler270')
    turn('dark',(0,0,-35),[(0,11),(2,13.6),(20,13.6),(22,12.4),(27,12.4)],Z,30);nut((0,0,-9),Z,20.6,10);turn('nickel',(0,0,1),[(0,8),(2,8),(2.6,6.6),(5,6.6),(6,7.4),(7,6.4)],Z,26);turn('dark',(0,0,7.4),[(0,4.4),(1.2,4)],Z,22);out('p5tap270')

@part
def bottle_gauge():
    dial((0,0),33,21,2,['0','300','600','900','1200','1500'],'PSI',6,bezel='steel807',small=4.3,bands=((900/1500,950/1500,'blue'),))
    pointer((0,0),22.6,21,925/1500,'oxide');nut((0,0,-18),Z,15,20);thread((0,0,-18),-Z,6.4,13);out('p12gauge')

@part
def feelers():
    # Leaf in use lies flat at z 0 and reaches 100 forward from the pivot at x 100
    def leaf(mat,a,L,z,t=.3,w=6.2):
        o=[(0,-w),(L-5,-w)]+[(L-5+5*sin(radians(q)),-w+5-5*cos(radians(q))) for q in (30,60,90)]+[(L-5+5*cos(radians(q)),w-5+5*sin(radians(q))) for q in (0,30,60,90)]+[(0,w)]
        c,s=cos(a),sin(a);prism(mat,[(100-(x*c-y*s),x*s+y*c) for x,y in o][::-1],z-t,z)
    leaf('nickel',0,100,0)
    for i in range(8):leaf(('steel807','plated','nickel')[i%3],.30+.125*i,92,-.42-.3*i,.22)
    # slotted steel case, locking screw with knurled nut
    side=arc(100,0,9,90,270,12)+arc(194,0,8,-90,90,10)
    for z in (.02,-4.0):prism('phosphate',side,z-1.0,z-.02 if z<0 else z-.4,'z')
    prism('phosphate',[(140,-8),(194,-8),(194,-6.6),(140,-6.6)],-4.4,-.4)
    turn('zinc',(100,0,-4.9),[(0,5),(-1,5),(-1.6,4.2)],Z,24);turn('zinc',(100,0,-.2),[(0,5),(.5,5),(.9,4.2)],Z,24)
    turn('nickel',(188,0,-5),[(0,3),(-.5,2.4)],Z,16)
    out('feeler097')

@part
def strobe():
    # The light used at the balancer is the one from the tray, a little closer to the eye
    k=1.13;_parts=[]
    for m,p,n in before('p5timing'):_parts.append((m,p*k+np.array([0,-1,48.]),n))
    turn('glow',(0,91.6,121.4),[(0,19.6),(.3,19.6),(.5,17),(.6,.1)],Y,32)
    export('strobe',road=False,join=keep(_parts))

def pan(x0,x1,y0,y1,low,floor,lip,mat='red',r=9,flare=2.5):
    """Folded and welded sheet tray with a rolled edge, open on top."""
    def loop(d,z):
        x,y=(x0+x1)/2,(y0+y1)/2;return rect(x,y,z,x1-x0-2*d,y1-y0-2*d,max(.6,r-d))
    loft(mat,[loop(flare+1,low),loop(flare,low+1),loop(1.6,lip-4),loop(.2,lip-3.2),loop(-.6,lip-1.8),loop(-.2,lip-.5),loop(1,lip),loop(2.2,lip-.5),loop(2.8,lip-1.8),loop(3,lip-3.4),loop(flare+1.4,floor),loop(flare+2.4,floor-.6)])
def mat_(x0,x1,y0,y1,z0,z1,pitch=9):
    prism('rubber',[(x0,y0),(x1,y0),(x1,y1),(x0,y1)],z0,z1-1.2)
    n=int((x1-x0)/pitch)
    for i in range(n):
        x=x0+(i+.5)*(x1-x0)/n;prism('rubber',[(x-2.3,z1-1.3),(x-1.6,z1),(x+1.6,z1),(x+2.3,z1-1.3)],y0+1.5,y1-1.5,'y')
def divide(x,y0,y1,z):
    limb([(x,y0,z-1),(x,y0+8,z+2),(x,(y0+y1)/2,z+2.4),(x,y1-8,z+2),(x,y1,z-1)],[1.7]*5,'nickel',8)
def leg(x,y,top,bot,mat='nickel'):
    turn(mat,(x,y,bot),[(3,7),(top-bot,7)],Z,20);turn('rubber',(x,y,bot),[(0,8),(1,9),(6,9),(7,7.6)],Z,20);turn(mat,(x,y,top-4),[(0,10),(3,10),(3.8,9)],Z,20)
@part
def trays():
    pan(-319,319,-115.5,115.5,-1,11,31);mat_(-313,313,-110,110,10,13)
    prism('oxblood',[(-306,-104),(306,-104),(306,104),(-306,104)],-27,-1,'z',3)
    for i in range(1,6):divide((i-3)*98,-104,104,13)
    for s in (-1,1):leg(s*309,-104,-3,-123)
    letters('SHADETREE DIAGNOSTICS',0,-113.6,14,9,'ivory',False,1.2)
    out('p5tray')
    pan(-319,319,4,226,113,125,142);mat_(-313,313,10,220,124,127.6)
    for i in range(1,6):divide((i-3)*98,16,214,127)
    for x,y in ((-309,14),(309,14),(-309,216),(309,216)):leg(x,y,114,0,'red')
    for s in (-1,1):limb([(s*309,14,20),(s*309,115,96),(s*309,216,20)],[3,3,3],'red',10)
    old=[]
    for m,p,n in before('p5rack'):
        c=p.mean(1);k=(c[:,0]>200)&(c[:,0]<292)&(c[:,1]>26)&(c[:,1]<198)&(c[:,2]>128.5)&(p.max(1)[:,0]<300)&(p.min(1)[:,0]>195)
        if k.any():old.append((m,p[k],n[k]))
    for m,p,n in before('p5rack'):
        if m=='chrome':
            k=p.max(1)[:,2]>200
            if k.any():old.append((m,p[k],n[k]))
    export('p5rack',road=False,join=keep(old))
    pan(-511.5,-321,-117,93,-1,11,22);mat_(-506,-326.5,-112,88,10,13.6);divide(-411.5,-106,82,13);out('p5wing092')
    pan(321,511,4,226,113,125,142);mat_(326.5,505.5,10,220,124,127.6);divide(408.5,16,214,127);leg(500,14,114,-18,'red');leg(500,216,114,-18,'red');out('p5wing270')

@part
def remote():
    # Two handed starter switch: moulded grip, push button, clipped leads
    def add():
        limb([(0,-58,18),(0,-20,18),(0,20,18),(0,46,18)],[15,16.4,17.6,17],'x',28);block('x',0,28,21,34,56,28,8,4);block('x',0,-28,18,31,66,28,9,4)
    casting('dark',add,None,voxel=1.1,soft=8,tris=3200)
    for i in range(6):
        y=-46+i*8;turn('rubber',(0,y,18),[(0,15.4),(1,17.4),(3,17.4),(4,15.4)],Y,30)
    turn('nickel',(0,31,34),[(0,15),(3,15),(4,13.6),(4,11)],Z,36);turn('rubber',(0,31,37),[(0,11.6),(2,11.2),(4.4,9.8)],Z,32);turn('red',(0,31,40),[(0,9.6),(6,9.6),(8,8.6),(8.8,6),(9,.1)],Z,36)
    turn('nickel',(0,6,34),[(0,4.6),(3,4.6),(3.8,3.6)],Z,24);turn('glass',(0,6,37),[(0,3.4),(1.4,2.6),(1.8,.1)],Z,20)
    for s,m in ((-1,'rubber'),(1,'red')):turn(m,(s*8,-60,18),[(-4,6),(0,6),(1,5),(3,5),(4,5.8),(6,5.8),(7,4.6),(9,4.6),(10,5.2),(12,5.2),(13,4),(15,4),(16,4.4),(18,4.4),(19,2.4)],-Y,20)
    out('p5remote092')

@part
def sparkLamp():
    old=[]
    for m,p,n in before('p5sparkLamp'):
        c=p.mean(1);k=(c[:,0]>-24) if m in ('red','nickel','zinc') else np.ones(len(p),bool)
        if m=='rubber':k=np.ones(len(p),bool)
        if k.any():old.append((m,p[k],n[k]))
    moved(lambda:croc('red'),Matrix.Translation((-33,16,14))@Matrix.Rotation(pi/2,4,'X'))
    export('p5sparkLamp',road=False,join=keep(old))
