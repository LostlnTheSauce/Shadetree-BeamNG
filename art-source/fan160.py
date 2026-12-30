"""Electric pusher fan and the street parts counter it is shown on, 1.6.0. Millimetres.
Fan: 308 across, radiator side at y -17 as before, motor toward the grille (+Y).
Counter: same footprint, sample seats and heights as town290.py / samples[] in world700.lua."""
exec(open('kit160.py').read())
want=set(sys.argv[1:] or ('fan','counter'))
def swept(mat,r0,r1,a0,sweep,chord0,chord1,p0,p1,y,t=1.5,n=9):
    """Moulded blade: swept back, twisted from root to tip, thin rounded section."""
    rows=[]
    for i in range(n+1):
        k=i/n;r=r0+(r1-r0)*k;a=a0+sweep*k**1.6;c=(chord0+(chord1-chord0)*k)*(1-.10*k**7);p=radians(p0+(p1-p0)*k)
        o=V((cos(a),0,sin(a)))*r;u=V((-sin(a),0,cos(a)));row=[]
        for s,h in ((-.5,0),(-.36,.55),(-.1,1),(.2,.85),(.42,.4),(.5,0),(.42,-.35),(.2,-.45),(-.1,-.5),(-.36,-.45)):
            cam=5.*(.25-s*s)*(c/50);q=s*c;m=h*t+cam;row.append(o+u*(q*cos(p)-m*sin(p))+Y*(y+q*sin(p)+m*cos(p)))
        rows.append(row)
    loft(mat,rows)
def fan(kind):
    curved=kind==2
    # one piece moulded shroud: duct, rolled lips, stiffening rim, four ears
    turn('dark',(0,0,0),[(-17,143),(-17,151),(-15.6,153.6),(-13,154),(-11,152.6),(-10.4,149),(4,148.4),(5,150.6),(9,150.6),(10.4,149),(10.4,145),(8,142.6),(-10,140.6),(-14,141)],Y,72,True)
    for q in range(4):
        a=pi/4+q*pi/2;c=V((cos(a),0,sin(a)));u=V((-sin(a),0,cos(a)))
        rows=[]
        for d,w in ((146,31),(160,21),(176,12),(186,9)):rows.append([c*d+u*w+Y*-16.5,c*d-u*w+Y*-16.5,c*d-u*w+Y*-11.5,c*d+u*w+Y*-11.5][::-1])
        loft('dark',rows)
        turn('dark',c*180,[(-16.8,3.4),(-16.8,10.4),(-15,11.6),(-9.4,11.6),(-8.4,10.6),(-8.4,3.4)],Y,24,True);turn('zinc',c*180,[(-17,3.3),(-17,5),(-8,5),(-8,3.3)],Y,18,True)
        for s in (-1,1):limb([c*150+u*(s*19)+Y*-10.5,c*166+u*(s*11)+Y*-10.5,c*176+u*(s*4)+Y*-10.5],[2.2,2,1.6],'dark',8)
    # rotor
    n=10 if curved else 8
    turn('dark',(0,0,0),[(6,50),(-8,50),(-11.4,48.6),(-13.4,45),(-14.2,38),(-14.6,20),(-14.8,.1)],Y,48)
    for i in range(n):
        a=tau*i/n
        if curved:swept('dark',48.5,137.5,a,-.62,37,50,40,23,-3.5)
        else:swept('dark',48.5,137.5,a,0,40,56,36,26,-3.5)
    for i in range(6):
        a=tau*i/6+.2;d=V((cos(a),0,sin(a)));limb([d*20+Y*-14.4,d*43+Y*-13.4],[1.5,1.5],'dark',8)
    turn('zinc',(0,-14.2,0),[(0,9.4),(-1,9.6),(-1,4.6)],Y,24);turn('zinc',(0,-15.2,0),[(0,6),(-1.6,6),(-1.8,5.2)],Y,6)
    # motor carried on ribbed struts, finger guard rings between them
    turn('phosphate',(0,0,0),[(8,46),(9,51),(10,52.4),(23,52.4),(25,51),(26,47),(26.6,30),(29,28),(29.6,24),(29.6,.1)],Y,48)
    turn('satin111',(0,0,0),[(12.5,52.2),(12.5,53),(20.5,53),(20.5,52.2)],Y,48,True)
    for i in range(8):
        a=tau*(i+.5)/8;d=V((cos(a),0,sin(a)));u=V((-sin(a),0,cos(a)));e=a+.13;f=V((cos(e),0,sin(e)))
        loft('dark',[[p+u*w+Y*h for w,h in ((-3,-3.4),(3,-3.4),(2.2,3.4),(-2.2,3.4))] for p in (d*50+Y*12.5,d.lerp(f,.5)*99+Y*11.4,f*147+Y*7.6)])
    for r,y in ((66,13.2),(82,12.6),(98,11.8),(114,10.8),(130,9.8)):
        loft('dark',circular([V((r*cos(a),y,r*sin(a))) for a in np.linspace(0,tau,61)],[1.5]*61,7))
    for a in around(3,.4):hexbolt((37*cos(a),26.4,37*sin(a)),Y,6,1.8,'zinc',washer=False,mark=False)
    pad_=[V((x,29.9,z)) for x,z in ((-17,-9),(17,-9),(17,9),(-17,9))];loft('ivory',[pad_,[p+Y*.25 for p in pad_]])
    for i in range(3):loft('dark',[[V((x,30.15+h,z)) for x,z in ((-13,5-i*4),(9-i*4,5-i*4),(9-i*4,3.6-i*4),(-13,3.6-i*4))] for h in (0,.12)])
    # pigtail and two pin plug clipped to a strut
    for s,m in ((-1,'red'),(1,'dark')):tube(m,[(34+s*1.7,22,-40),(48+s*1.7,20,-60),(66+s*1.7,18,-83),(83+s*1.7,17,-101),(94+s*1.7,17,-110)],1.6,8,3)
    casting('epdm',lambda:limb([(93,17,-109),(101,17,-117),(108,16.5,-124)],[5.2,7,6]),voxel=.9,soft=2,tris=420)
    ring('epdm',(66,18,-83),V((.6,0,-.75)).normalized(),3,5,3.4,16)
    key=f'm4electricFan{kind}';global MOUNTS
    export(key,road=False,join=native(key,(0,704,-300)))
def native(key,shift):
    def j(p,n,g):
        write0=globals()['write'];write0(key,p+np.array(shift)*.001,n,g,True,False);return p,n,g
    return j
if 'fan' in want:
    for k in (1,2):fan(k)

def block(mat,x,y,z,w,d,h,r=3.,seg=2):
    """Box centred at x,y,z with rounded edges."""
    if mat not in materials:materials.append(mat)
    g=bmesh.new();bmesh.ops.create_cube(g,size=1);bmesh.ops.scale(g,vec=(w,d,h),verts=g.verts);r=min(r,.45*min(w,d,h))
    if r>.3:bmesh.ops.bevel(g,geom=list(g.edges),offset=r,segments=seg,profile=.5,affect='EDGES')
    v={q:bm.verts.new(q.co+V((x,y,z))) for q in g.verts}
    for f in g.faces:bm.faces.new([v[q] for q in f.verts]).material_index=materials.index(mat)
    g.free()
def letters(text,x,y,z,h,mat='ivory',back=False,deep=5,wide=None,bold=.018):
    """Real lettering, centred, standing on a -Y (or +Y) face."""
    c=bpy.data.curves.new('t','FONT');c.body=text;c.size=1;c.extrude=.5;c.offset=bold;c.resolution_u=5;c.space_character=1.06
    o=bpy.data.objects.new('t',c);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.update()
    me=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()));P=np.array([v.co[:] for v in me.vertices]);a,b=P.min(0),P.max(0)
    cap=.70 if text.upper()==text else b[1]-a[1];k=h/cap
    if wide and (b[0]-a[0])*k>wide:k=wide/(b[0]-a[0])
    if mat not in materials:materials.append(mat)
    s=1 if back else -1;vs=[bm.verts.new((x-s*(p[0]-(a[0]+b[0])/2)*k,y+s*(p[2]+.5)*deep,z+(p[1]-cap/2)*k)) for p in P]
    for p in me.polygons:
        try:f=bm.faces.new([vs[i] for i in p.vertices])
        except ValueError:continue
        f.material_index=materials.index(mat);f.normal_update()
    bpy.data.objects.remove(o,do_unlink=True);bpy.data.meshes.remove(me);bpy.data.curves.remove(c)
def counter():
    # cabinet: recessed kick plate, framed doors with pulls
    block('dark',0,0,55,3260,960,110,4);block('blue',0,0,500,3300,1020,790,8)
    for i in range(6):
        x=(i-2.5)*540
        block('dark',x,-511,400,526,6,560,3);block('blue',x,-516,400,514,14,548,7,3)
        for z,m in ((640,'satin111'),):turn('satin111',(x-75,-534,z),[(0,5),(1,6),(149,6),(150,5)],X,16);[pin('satin111',(x+s*62,-520,z),(x+s*62,-534,z),4.6,12) for s in (-1,1)]
        for z in (195,600):turn('zinc',(x+(-1 if i%2 else 1)*249,-520,z-22),[(0,5),(44,5)],Z,12)
    for s,z0 in ((-1,-522),(1,522)):
        block('ivory',0,z0,738,3300,24,40,5);block('tool160',0,z0,690,3300,20,22,4)
    block('dark',0,512,400,3200,12,520,3)
    for i in range(26):block('phosphate',-1500+i*120,519,400,60,5,500,2,1)
    # end panels with rolled front posts
    for s in (-1,1):
        block('blue',s*1684,40,1240,68,985,2480,12,3);block('ash',s*1684,-468,1620,84,70,1440,20,4)
        block('ivory',s*1721,40,738,6,900,40,2,1);block('tool160',s*1721,40,690,6,900,22,2,1)
        for z in (930,1320,1700,2060):turn('zinc',(s*1726,-468,z),[(0,7),(2.4,6.4),(3.6,4)],X*s,14)
    # bench: steel sub top, butcher block with an ember edge strip
    block('satin111',0,0,922,3420,1124,40,6);block('oak',0,0,957,3460,1150,25,9,3);block('ember',0,-577,957,3380,5,17,2,1)
    # slatwall back with aluminium channels
    block('dark',0,492,1650,3300,20,1330,3)
    for i in range(12):
        z=1022+i*110;block('slate',0,474,z+48,3296,20,92,5);block('satin111',0,476,z-4,3296,10,7,1.5,1)
    # roller shutter pulled up into its housing
    block('ash',0,-420,2030,3280,120,110,26,4);block('dark',0,-420,1972,3200,70,20,4)
    block('satin111',0,-420,1955,3190,34,26,8)
    for s in (-1,1):block('satin111',s*1636,-420,1470,22,46,990,4)
    # fascia with a return edge, raised letters, roof with gutter
    for s in (-1,1):
        block('blue',0,s*591,2260,3460,85,361,16,3)
        for z in (2098,2422):block('ivory',0,s*634,z,3420,8,12,3,1)
        letters('ALDER AUTO PARTS',0,s*633,2268,170,'ivory',s>0,14,2900,.03)
    block('slate',0,0,2480,3550,1310,50,14,3);block('slate',0,0,2519,3470,1230,60,18,3);block('satin111',0,-652,2478,3500,8,26,3,1);block('satin111',0,652,2478,3500,8,26,3,1)
    block('ivory',0,0,2440,3300,1080,14,3)
    for s in (-1,1):
        x=s*820;block('ash',x,-246,2424,1420,92,30,10,3);turn('glow',(x-670,-246,2404),[(0,12),(4,15),(1336,15),(1340,12)],X,18)
        for e in (-1,1):block('ivory',x+e*688,-246,2406,24,44,42,5)
    # six bays: ribbed mat with a lip, header card, ticket rail
    names=(('BATTERY','12 volt'),('FILTER','Fuel line'),('THERMOSTAT','Cooling'),('PUMP','Electric fuel'),('REGULATOR','Fuel pressure'),('FAN','Radiator, 12 volt'))
    for i,(name,sub) in enumerate(names):
        x=(i-2.5)*540;y=-280
        pad('epdm',x,y,969,512,482,8,16,2)
        for a,b,w,d in ((x-250,y,8,478),(x+250,y,8,478),(x,y-235,504,8),(x,y+235,504,8)):block('epdm',a,b,977,w,d,10,3)
        for k in range(17):block('epdm',x,y-208+k*26,977.6,478,9,3.6,1.4,1)
        # card on a wire easel
        prism('ivory',[(x+dx*183,1180+dz*199) for dx,dz in ((-1,-1),(1,-1),(1,1),(-1,1))],57,61,'y',.8)
        block('blue',x,55,1322,366,5,114,1,1);letters(name,x,52.4,1326,46,'ivory',False,1.6,320,.02);letters(sub,x,56.8,1232,26,'dark',False,1,300,.004)
        for q,l in enumerate((250,290,210,265)):block('ash',x-(290-l)/2,56.6,1178-q*24,l,1.2,5,.2,1)
        block('tool160',x,56,1017,366,3,14,.5,1)
        for s in (-1,1):
            tube('satin111',[(x+s*150,70,1370),(x+s*150,72,1100),(x+s*150,72,985),(x+s*150,150,975)],3,10,2);tube('satin111',[(x+s*150,72,1000),(x+s*150,44,982),(x+s*150,46,994)],3,10,2)
        # sloped label holder on the front edge
        loft('dark',[[V((x+s*251,yy,z)) for yy,z in ((-576,951),(-592,949),(-606,832),(-602,826),(-576,826))] for s in (-1,1)])
        for z,y0 in ((943,-594.5),(836,-607.5)):block('satin111',x,y0,z,494,5,7,1.6,1)
        letters(name,x,-598.6,889,52,'ivory',False,5,440,.022)
        if 1<=i<=4:
            pad('slate',x,y,977,220,192,65,14,4);pad('epdm',x,y,1040.4,196,168,1.6,10,.4);block('ivory',x,y-97,1010,150,4,30,1.5,1);block('tool160',x,y-99,1001,140,2,5,.5,1)
    # bumper rail where the battery sits, cradle that holds the fan upright
    x=1350;y=-280;C=982+154
    for s in (-1,1):
        for d in (-1,1):tube('satin111',[(x+s*128,y+d*9-75*0,986),(x+s*78,y+d*24,988),(x+s*70,y+d*24,C-sqrt(154**2-70**2)+16)],3.4,10,2)
        block('satin111',x+s*104,y,985,66,70,6,2);a=radians(-90+s*27);n=V((cos(a),0,sin(a)))
        pin('epdm',V((x,y-29,C))+n*158,V((x,y+29,C))+n*158,4.4,14)
    export('town290',road=False)
if 'counter' in want:counter()
