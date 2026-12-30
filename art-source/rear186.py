"""Rear axle for 1.8.6. ../render143/runtime/python.exe rear186.py [part ...]
Patterned on a ten bolt axle with pressed-in tubes, see docs/RealParts186-drivemodels.md."""
exec(open('drive186.py').read())
c_,s_=.99657,.08280
PIN=V((0,c_,s_));PUP=V((0,-s_,c_));P0=V((0,0,-32))          # pinion axis in car axes
ONPIN=frame((-1,0,0),PUP,PIN,P0)
CAPB=43
PLUGN=V((.69,.64,-.34)).normalized();PLUG=V((76,80,-38))+PLUGN*12      # seat and axis of the fill plug
@part
def axle():
    # x right, y forward, z up. Rear opening faces -y.
    def shell():
        turn('x',(0,0,0),[(-72,128.6),(-62,128.6),(-58,126),(-54,117),(-20,114),(10,113),(42,107),(70,93),(94,73),(108,58)],Y,72)
        def nose():turn('x',(0,0,0),[(60,80),(92,66),(118,56),(136,52),(160,45),(214,41),(236,44),(286,44),(298,42)],Z,48)
        onlyloc(nose,ONPIN)
        for s in (-1,1):turn('x',(0,0,0),[(62,84),(96,69),(126,57),(150,53),(176,52),(179,50)],X*s,48)
        # ribs from the nose to the hubs and top and bottom of the nose
        for s in (-1,1):
            limb([(s*150,8,0),(s*96,66,-4),(s*48,128,-14),(s*36,190,-18)],[12,13,10,6]);limb([(s*150,-6,34),(s*92,-20,78),(s*70,-50,98)],[8,9,8])
            limb([(s*150,-6,-34),(s*92,-20,-78),(s*70,-50,-98)],[8,9,8])
        limb([(0,60,92),(0,120,46),(0,200,28)],[8,10,6]);limb([(0,60,-98),(0,120,-76),(0,200,-60)],[8,10,6])
        for i in range(10):p=clock(105,i,10);limb([(p.x*1.05,-57,p.y*1.05),(p.x*1.06,-36,p.y*1.06)],[12.5,9])
        turn('x',(118,-36,40),[(0,15),(24,14)],V((.55,-.25,.8)).normalized(),24)
        turn('x',PLUG-PLUGN*34,[(0,21),(28,19),(34,17.5)],PLUGN,28)   # boss of the fill plug, front right, below the axle line
    def hollow():
        turn('x',(0,0,0),[(-90,97),(-20,99),(30,98),(56,86),(80,64),(96,46),(98,20)],Y,72)
        onlyloc(lambda:turn('x',(0,0,0),[(40,40),(122,40),(123,27),(212,27),(213,34),(320,34)],Z,40),ONPIN)
        for s in (-1,1):pin('x',(s*50,0,0),(s*200,0,0),31,32)
        turn('x',(0,-78,0),[(0,150),(6.4,150)],Y,64)          # machined face
        for i in range(10):p=clock(105,i,10);pin('x',(p.x,-90,p.y),(p.x,-50,p.y),4.4,14)
        pin('x',PLUG+PLUGN*10,PLUG-PLUGN*44,8.2,20)
    def tint(c,n):
        r=hypot(c.x,c.z)
        if n.y<-.97 and c.y<-70:return 'aluminium111'
        if -72<c.y<99 and r<np.interp(c.y,[-90,-20,30,56,80,96,98],[97,99,98,86,64,46,20])+1.2:return 'iron111'
        q=c-P0;h=q.dot(PIN);d=q-PIN*h
        if h>60 and d.length<41 and d.dot(n)<0:return 'iron111'
        if abs(c.x)>60 and hypot(c.y,c.z)<33 and c.y*n.y+c.z*n.z<0:return 'iron111'
    casting('phosphate',shell,hollow,voxel=2.8,soft=4,tris=9000,paint=tint,split=[((0,-71.4,0),(0,1,0))])
    # what the outside keeps clear of: x 80, y 73
    # bearing saddles with tapped cap holes
    for s in (-1,1):
        def web():prism('x',[(0,59),(0,32.4)]+[(32.4*sin(a),32.4*cos(a)) for a in [pi*i/20 for i in range(1,20)]]+[(0,-32.4),(0,-59),(30,-59),(50,-48),(66,-28),(73,0),(66,28),(50,48),(30,59)],s*61,s*80,'x',.8)
        def tap():
            for z in (-CAPB,CAPB):pin('x',(s*70,-4,z),(s*70,26,z),5.6,16)
        machined('iron111',web,tap,lambda c,n:'aluminium111' if n.y<-.9 or hypot(c.y,c.z)<33 else None)
        pin('dark',(s*88,0,0),(s*88.4,0,0),0.01,3) if False else None
        # tube, pressed in, with its plug weld and the bearing flange
        turn('phosphate',(0,0,0),[(150,42),(560,42),(622,45),(628,58),(628,38),(560,33),(150,33)],X*s,40,True)
        turn('steel807',(s*179,0,0),[(-1,41),(-1,49),(2,47),(4,42)],X*s,36,True)
        turn('phosphate',(s*628,0,0),[(0,38),(0,78),(3,81),(20,81),(22,76),(36,64),(36,38)],X*s,40,True)
        for a in around(4,.785):hexbolt((s*628,62*cos(a),62*sin(a)),-X*s,14,7,'zinc',False,False)
        # pressed spring perch, welded to the tube, locating hole below
        def perch():
            rbox('x',s*574-30,s*574+30,-42,42,-72,-66,6)
            for y in (-1,1):prism('x',[(y*42,-70),(y*36,-70),(y*36,-34),(y*42,-22)][::y],s*574-30,s*574+30,'x')
            for x in (-28,24):prism('x',[(-40,-70),(40,-70),(40,-20),(-40,-20)],s*574+x,s*574+x+5,'x')
        machined('phosphate',perch,lambda:(pin('x',(s*574,0,-80),(s*574,0,-60),8,18),pin('x',(s*530,0,0),(s*620,0,0),41.5,32)))
        for y in (-1,1):tube('zinc',[(s*574-29,y*41,-13),(s*574+29,y*41,-13)],2.6,8,0)
    pin('zinc',(210,-30,28),(210,-30,54),4,10);turn('zinc',(210,-30,54),[(0,6),(9,6),(10,4)],Z,14)
    # brake line clips and vent on the tubes
    for x in (-420,-300,300,420):ring('zinc',(x-3,0,0),X,6,43.4,41.6,28)
    export('r6axle1',road=False)
@part
def caps():
    # x across, y up, z to the rear. Seats at z 30, y +-43.
    def b():
        o=[(-58,0)]+[(-58,22),(-54,30),(-32,30)]
        o+=[(46*sin(a),46*cos(a)) for a in [-.80+1.60*i/10 for i in range(11)]]+[(32,30),(54,30),(58,22),(58,0),(32.4,0)]
        o+=[(32.4*cos(a),32.4*sin(a)) for a in [pi*i/20 for i in range(1,20)]]+[(-32.4,0)]
        prism('x',o,-8,8,'x',1.2)
    machined('iron111',b,lambda:[pin('x',(0,y,-5),(0,y,60),6,18) for y in (-CAPB,CAPB)],lambda c,n:'aluminium111' if n.z<-.9 or hypot(c.y,c.z)<33 or n.z>.95 and c.z>29 and c.z<31 else None)
    pin('steel807',(0,-3,45.9),(0,3,45.9),1,6)
    export('bearingCap186',road=False)
@part
def carrier():
    # x right, y up, z rear. Ring bolts up from the left.
    for kind in (1,2,3):
        def case():
            turn('x',(0,0,0),[(-62,29),(-56,30),(-50,40),(-44,51),(-30,53),(36,53),(48,46),(55,33),(62,29)],X,56)
            for a in around(5,.3):limb([(-58,30*cos(a),30*sin(a)),(-49,56*cos(a),56*sin(a)),(-46.5,69*cos(a),69*sin(a))],[4.4,4.6,3.6],'x',8)
            turn('x',(0,0,0),[(-46,74),(-44,76),(-38,76),(-36,54)],X,72)
        def cuts():
            pin('x',(-90,0,0),(90,0,0),17,28);pin('x',(-37.8,0,0),(-30,0,0),200,4) if False else None
            turn('x',(0,0,0),[(-38,54.4),(-38,90),(-30,90),(-30,54.4)],X,64,True)
            for i in range(10):a=tau*i/10;pin('x',(-60,66*cos(a),66*sin(a)),(-20,66*cos(a),66*sin(a)),5.9,16)
            if kind<3:
                rbox('x',-22,36,-29,29,-80,80,12);turn('x',(0,0,0),[(-32,10),(-28,40),(-16,45),(28,45),(40,38),(44,10)],X,40);pin('x',(8,-70,0),(8,70,0),9.6,20)
            else:
                turn('x',(0,0,0),[(-30,10),(-30,43),(40,43),(40,10)],X,40)
                for a in around(8):pin('x',(6,0,0),(6,70*cos(a),70*sin(a)),8,16)
            pin('x',(26,-20,60),(26,-20,30),0,3) if False else None
        def tint(c,n):
            r=hypot(c.y,c.z)
            if abs(n.x)>.97 and r>54 and c.x<-36:return 'aluminium111'
            if r>75 and c.x<-36:return 'aluminium111'
        machined('iron111',lambda:casting('iron111',case,None,voxel=1.7,soft=3,tris=5200),cuts,tint)
        for s in (-1,1):
            turn('aluminium111',(0,0,0),[(60,17),(60,24),(79,24),(80,23),(80,17)],X*s,40,True);bearing((s*62,0,0),X*s,24,32,16,18)
        if kind<3:
            # cross pin held by a roll pin, two pinions, two side gears
            pin('satin111',(8,-52,0),(8,52,0),9.4,28);pin('dark',(8,-52.2,0),(8,52.2,0),3,12);pin('phosphate',(8,43,-18),(8,43,-31.4),2.4,10)
            for s in (-1,1):
                def bevel(p,ax,ro,ri,h,n):
                    turn('steel807',p,[(0,ri),(0,ro),(-h*.25,ro+1),(-h,ro*.62),(-h,ri)],ax,36,True);u,v=basis(ax)
                    for a in around(n):
                        d=u*cos(a)+v*sin(a);t=ax.cross(d)
                        loft('satin111',[[V(p)+d*r+t*w+ax*z for w,z in ((-q,z0),(q,z0),(q*.5,z0-4.4),(-q*.5,z0-4.4))] for r,z0,q in ((ro+.5,-h*.18,3.0),(ro*.66,-h*.9,2.0))])
                bevel((8+s*30,0,0),X*s,33,15,20,14);bevel((8,s*41,0),Y*s,21,10,17,10)
                turn('zinc',(8+s*30,0,0),[(0,16),(0,34),(1.4,34),(1.4,16)],X*s,32,True)
            if kind==2:
                # plate stacks behind the side gears and the preload springs between them
                for s in (-1,1):
                    for i in range(3):turn('brass' if i%2 else 'phosphate',(8+s*(31.4+i*2.0),0,0),[(0,18),(0,38),(1.7,38),(1.7,18)],X*s,36,True)
                for z in (-15,15):
                    for x in (-10,):
                        q=[V((-9+34*i/72,5*cos(i*.84),z+5*sin(i*.84))) for i in range(73)];loft('zinc',circular(q,[1.25]*73,6))
                for s in (-1,1):box('steel807',8+s*17.4-1.6,8+s*17.4+1.6,-10,10,-24,24,.6)
        else:
            # locker: spider in the middle, driven clutches with dogs, springs
            turn('steel807',(6,0,0),[(-7,30),(-7,42),(7,42),(7,30)],X,48,True)
            for s in (-1,1):
                turn('satin111',(6+s*9,0,0),[(0,18),(0,41),(12,41),(12,18)],X*s,48,True)
                for a in around(18):d=V((0,cos(a),sin(a)));loft('satin111',[[V((6+s*x,0,0))+d*r+X.cross(d)*w for r,w in ((33,-2),(41.5,-2.6),(41.5,2.6),(33,2))] for x in (6.4,9.4)])
        for k in (f'u5carrier120{kind}',f'u5diff{kind}'):
            keepbm=bm.copy();m=list(materials);export(k,road=False)
            globals()['bm']=keepbm;materials[:]=m
        globals()['bm']=bmesh.new();materials[:]=[]
TEETH={273:(41,15),283:(34,12),308:(37,12),323:(42,13),337:(37,11),355:(39,11),373:(41,11),390:(39,10),410:(41,10),430:(43,10),456:(41,9),488:(39,8),513:(41,8)}
def slope_of(n):a,b=TEETH[n];return min(b/a,.30)
@part
def ratio():
    for n,(count,_) in TEETH.items():
        k=slope_of(n);zp=lambda r:-38+r*k                        # pitch cone, apex on the pinion axis
        def blank():turn('x',(0,0,0),[(0,55),(0,84),(-2,86.6),(max(zp(88),-24)+3.4,88.4),(zp(88)+2.4,88.4),(zp(61)+3,61),(zp(61)+1,58.5),(-3,55)][::-1],Z,96,True)
        def taps():
            for i in range(10):p=clock(66,i,10);pin('x',(p.x,p.y,9),(p.x,p.y,-9.5 if n>300 else -8.5),5.5,14)
        machined('steel807',blank,taps,lambda c,q:'satin111' if q.z>.97 and c.z>-.2 else 'dark' if hypot(c.x,c.y)<72 and c.z<-1 and c.z>-10 and abs(q.z)<.5 and hypot(c.x,c.y)>59.5 else None)
        w=tau/count
        for i in range(count):
            a=tau*i/count;rows=[]
            for r in (61.5,70.5,79.5,88.4):
                b=a+(r-61)*.0135+((r-61)*.0135)**2*.5;z=zp(r);d=1-.012*(88.4-r)
                rows.append([polar(r,b-w*.34,z+3.2),polar(r,b+w*.34,z+3.2),polar(r+.3,b+w*.12,z-3.4*d),polar(r+.3,b-w*.12,z-3.4*d)])
            loft('satin111',rows)
        ring('steel807',(0,0,-.6),Z,.6,84,83,72)
        export(f'u5ratio{n}',road=False)
@part
def pinion():
    # z along the shaft to the front, origin on the ring gear's centreline.
    for n,(count,np_) in TEETH.items():
        k=slope_of(n);rp=lambda z:hypot(z,29)*k
        h=[(54,rp(54)*.55),(55,rp(55)-3.2),(88,rp(88)-3.2),(91,rp(88)-4),(92,24)]
        turn('steel807',(0,0,0),h+[(92,23),(120,19),(122,17.4),(222,16.6),(224,16),(250,16),(252,14.6),(337,14.2),(338,10.4),(340,10.4)],Z,40)
        w=tau/np_
        for i in range(np_):
            rows=[]
            for z in (55,66,77,88.4):
                a=w*i-(z-55)*.030;r=rp(z)
                rows.append([polar(r-3.6,a-w*.34,z),polar(r-3.6,a+w*.34,z),polar(r+3.0,a+w*.13,z),polar(r+3.0,a-w*.13,z)])
            loft('satin111',rows)
        bearing((0,0,94),Z,22,38.6,25,17);bearing((0,0,248),-Z,16,32.6,22,15)
        turn('zinc',(0,0,122),[(0,18),(0,20),(40,20),(52,22.6),(64,20),(102,20),(102,18)],Z,30,True)      # crush sleeve
        for a in around(22):
            loft('satin111',[[polar(r,a+q,z) for r,q in ((13.6,-.085),(15.8,-.05),(15.8,.05),(13.6,.085))] for z in (256,334)])
        threads('satin111',(0,0,339),Z,10.6,22,1.5);turn('satin111',(0,0,360.6),[(0,9.6),(1.6,8.4)],Z,16)
        export(f'pinion{n}',road=False)
@part
def yoke():
    # x right, y up, z to the axle, origin in the middle of the joint
    def body():
        turn('x',(0,0,0),[(40,25),(46,28),(58,26),(66,20),(88,17.6),(91,17.4)],Z,36)
        for s in (-1,1):
            limb([(s*8,0,56),(s*30,0,50),(s*50,0,34),(s*55,0,18)],[19,17,15,13],'x',14)
            rbox('x',s*55-10,s*55+10,-36,36,-1,21,5,1)
    def cut():
        pin('x',(-90,0,0),(90,0,0),19.2,40);rbox('x',-43,43,-60,60,-60,26,10)
        pin('x',(0,0,30),(0,0,39.9),40,30);pin('x',(0,0,30),(0,0,120),14.8,26);pin('x',(0,0,-10),(0,0,40),24,30)
        for s in (-1,1):
            for y in (-28.5,28.5):pin('x',(s*55,y,-10),(s*55,y,17),4,14)
    machined('iron111',lambda:casting('iron111',body,None,voxel=1.5,soft=3,tris=3600),cut,lambda c,n:'aluminium111' if hypot(c.y,c.z)<19.6 and abs(c.x)>40 or n.z<-.95 and c.z<.6 or c.z>67 and hypot(c.x,c.y)<19 and hypot(c.x,c.y)>16 else None)
    turn('zinc',(0,0,72),[(0,18),(0,33),(2,35),(5,36),(5,34),(2,18)],Z,36,True)        # slinger
    for a in around(22):loft('phosphate',[[polar(r,a+q,z) for r,q in ((15,-.05),(13.9,-.03),(13.9,.03),(15,.05))] for z in (41,90)])
    export('u5pin160',road=False)
@part
def straps():
    for s in (-1,1):
        o=[];
        for k,r in ((1,21.4),(-1,19.3)):
            arc_=[(r*cos(a),-r*sin(a)) for a in [pi*i/16 for i in range(17)]]
            e=[(37,-1.15 if k<0 else -3.6),(23.4 if k>0 else 19.3,-1.15 if k<0 else -3.6)]
            row=e+arc_[1:-1]+[(-e[1][0],e[1][1]),(-e[0][0],e[0][1])]
            o.append(row)
        def band():
            # outline in (y,z), 13 wide
            prism('x',o[0]+o[1][::-1],s*55-6.6,s*55+6.6,'x')
        machined('zinc',band,lambda:[pin('x',(s*55,y,-9),(s*55,y,5),4.4,16) for y in (-28.5,28.5)])
    export('u5straps160',road=False)
@part
def small():
    # yoke nut on its thick washer
    turn('zinc',(0,0,0),[(0,10.8),(0,19.4),(.4,20),(2.6,20),(3,19.4),(3,10.8)],Z,36,True)
    turn('phosphate',(0,0,3),[(0,10.2),(0,18.3),(10.4,18.3),(12,16),(12,10.2)],Z,6,True)
    turn('zinc',(0,0,3),[(8,10.1),(12.2,10.1),(12.2,12),(8,12)],Z,24,True)
    export('yokeNut186',road=False)
    # seal: steel case, driving flange, lip with garter spring
    turn('zinc',(0,0,0),[(-11,33.6),(0,33.8),(0,40),(2.4,40),(3,39),(3,33),(2,24),(0,24),(0,32),(-11,32)],Z,56,True)
    turn('rubber',(0,0,0),[(2.6,30),(2.6,21),(0,17.4),(-2,18.6),(-7,18.4),(-8,22),(-1,26),(0,30)],Z,48,True)
    turn('zinc',(0,0,-6),[(-1.4,21),(0,22.4),(1.4,21),(0,19.8)],Z,40,True)
    export('pinionSeal186',road=False)
    # gasket with ten holes
    n=120;hole=lambda a:0
    def g():turn('x',(0,0,0),[(0,96),(0,127.6),(1,127.6),(1,96)],Z,120,True)
    machined('kraft',g,lambda:[pin('x',clock(105,i,10,-4),clock(105,i,10,4),5,14) for i in range(10)])
    export('coverGasket186',road=False)
    # splined inner end of an axle shaft, from the side gear out to where the hub mesh ends
    turn('satin111',(0,0,0),[(4,15.6),(-30,15.6),(-32,14.4),(-104,14.4),(-106,13)],X,36)
    for a in around(28):
        d=V((0,cos(a),sin(a)));t=X.cross(d);loft('satin111',[[V((x,0,0))+d*r+t*w for r,w in ((14,-1.2),(15.8,-.7),(15.8,.7),(14,1.2))] for x in (-104,-34)])
    export('axleSpline186',road=False)
@part
def oil():
    # flat quart bottle with a long spout
    L=[rect(0,0,z,w,d,r,6) for z,w,d,r in ((0,88,54,12),(3,96,62,15),(8,98,64,16),(132,98,64,16),(144,94,60,20),(156,74,50,20),(165,50,42,18),(171,34,34,16.8))]
    loft('dark',L);turn('dark',(0,0,170),[(0,16),(4,15)],Z,32)
    turn('oxblood',(0,0,173),[(0,17.6),(1,18.4),(17,18),(19,15),(24,9),(62,4.6),(64,4.2)],Z,36)
    for a in around(26):pin('oxblood',polar(18.2,a,175),polar(17.8,a,189),.9,6)
    turn('ivory',(0,0,237),[(0,5.4),(9,5),(10,3.6)],Z,20)
    for s in (-1,1):
        q=.7;box('ivory',-40,40,s*32-(q if s<0 else 0),s*32+(q if s>0 else 0),26,122);box('oxblood',-40,40,s*32.6-(q if s<0 else 0),s*32.6+(q if s>0 else 0),98,122)
    for s in (-1,1):
        lettering('GEAR OIL',110,13,'ivory',s,33.5);lettering('80W-90',78,19,'dark',s,32.9);lettering('HYPOID AXLE',57,8,'dark',s,32.9);lettering('ONE QUART',40,7,'dark',s,32.9)
    export('gearOil186',road=False)
STACK={1:(-49,'agedIron'),2:(-59,'phosphate')}
@part
def leaf():
    import subprocess,tempfile
    d=Path(tempfile.mkdtemp())
    for kind,(low,steel) in STACK.items():
        (d/f'stg_r6leaf{kind}.dae').write_bytes(subprocess.check_output(['git','show',f'63e948a9:mod/art/shapes/shadetree_grant/stg_r6leaf{kind}.dae']))
        old=read(f'r6leaf{kind}',d);kept=[]
        top=max(p[(abs(p[:,:,1])<9).any(1)][:,:,2].max() for m,p,_ in old if m==steel and (abs(p[:,:,1])<9).any()) if any(m==steel and (abs(p[:,:,1])<9).any() for m,p,_ in old) else 0
        up=34-top;print('top',top,'stack underside',low+up)
        for m,p,n in old:
            z=p[:,:,2].mean(1);y=np.abs(p[:,:,1].mean(1))
            ok={steel:np.ones(len(p),bool),'epdm':z<150,'iron111':((y>560)&(z<132)&(np.abs(p[:,:,0]).max(1)<33)&(np.ptp(p[:,:,2],1)<60))|((y>280)&(y<315))}.get(m,np.zeros(len(p),bool))
            # shackle plates share the eye's height, they are the tall flat ones
            q=p[ok].copy();q[:,:,2]+=up*(1-np.clip(np.abs(q[:,:,1])/635,0,1)**2);q[:,:,2]-=7*(m=='iron111')*(np.abs(q[:,:,1])<330);kept.append((m,q,n[ok]))
        turn('zinc',(0,0,33),[(0,7.6),(6,7.6),(7,6.4)],Z,24);hexbolt((0,0,low+up),-Z,14,8,'zinc',False,False);pin('zinc',(0,0,low+up-12),(0,0,low+up),4,12)
        export(f'r6leaf{kind}',road=False,join=keep(kept))
@part
def springbits():
    # U-bolt over the axle tube, legs down, threaded ends
    a=[V((0,49*cos(t),44*sin(t)+3)) for t in [pi*i/20 for i in range(21)]]
    c=[V((0,49,-120))]+a+[V((0,-49,-120))];loft('zinc',circular(c,[5.6]*len(c),14))
    for y in (-49,49):threads('zinc',(0,y,-118),-Z,5.6,42,1.7)
    export('uBolt186',road=False)
    # lower plate: pressed, turned up edges, four holes and the locating hole
    def pl():
        rbox('x',-52,52,-66,66,-6,0,8,.6)
        for x in (-1,1):box('x',x*52-(5 if x>0 else 0),x*52+(5 if x<0 else 0),-52,52,-6,9)
    machined('iron111',pl,lambda:[pin('x',(x,y,-20),(x,y,20),r,18) for x,y,r in ((-36,-49,6.6),(-36,49,6.6),(36,-49,6.6),(36,49,6.6),(0,0,11))])
    export('springPlate186',road=False)
    # shackle: two links, rubber bushings, the bolts are the game's
    def links():
        for x in (-1,1):
            o=[(21*cos(t),21*sin(t)) for t in [pi+pi*i/12 for i in range(13)]]+[(21*cos(t),107+21*sin(t)) for t in [pi*i/12 for i in range(13)]]
            prism('x',o,x*38,x*44,'x',.8)
    machined('iron111',links,lambda:[pin('x',(-60,0,z),(60,0,z),6.6,18) for z in (0,107)])
    ring('steel807',(-37,0,107),X,74,9.5,6.6,24);ring('epdm',(-36,0,107),X,72,19,9.5,30)
    for s in (-1,1):ring('epdm',(s*38,0,107),-X*s,6,25,9.5,30)
    export('shackle186',road=False)
    # front hanger: folded bracket, three holes up into the floor rail
    def han():
        for x in (-1,1):prism('x',[(-34,-26),(34,-26),(46,20),(46,66),(-46,66),(-46,20)],x*39,x*44,'x')
        box('x',-44,44,-46,46,62,67);box('x',-44,44,41,46,-6,66)
        for x in (-1,1):box('x',x*44 if x>0 else -74,74 if x>0 else -44,-34,34,62,67)
    machined('iron111',han,lambda:([pin('x',(-60,0,0),(60,0,0),6.6,18)],[pin('x',(x,y,50),(x,y,80),5.4,14) for x,y in ((-60,0),(60,-20),(60,20))]))
    for x,y in ((-60,0),(60,-20),(60,20)):hexbolt((x,y,62),-Z,14,8,'zinc')
    export('leafHanger186',road=False)
