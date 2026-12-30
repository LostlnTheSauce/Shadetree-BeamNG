"""Bench battery charger, 1.8.4. Millimetres in the charger's own frame: the bench
top is z 840, the battery stands on z 952 at x 170 exactly as before, so batteries
left charging in a save stay put. Writes the charger for both garages, its idle
and charging states, the leads and the display digits.
../render143/runtime/python.exe charger184.py     safe to run again"""
exec(open('kit160.py').read())
XV,YV,FV=V((1,0,0)),V((0,1,0)),V((0,-1,0))
FACE=-141          # front of the black panel
def label(text,x,z,h,mat='ivory',y=FACE,align='CENTER'):
    """Printed lettering: real letter shapes, a hair proud of the panel."""
    c=bpy.data.curves.new('t','FONT');c.body=text;c.size=h*1.42;c.align_x=align;c.align_y='CENTER';c.resolution_u=2
    o=bpy.data.objects.new('t',c);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.update()
    me=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    v=[bm.verts.new((x+p.co.x,y-.35,z+p.co.y)) for p in me.vertices]
    if mat not in materials:materials.append(mat)
    for p in me.polygons:
        try:f=bm.faces.new([v[i] for i in p.vertices])
        except ValueError:continue
        f.material_index=materials.index(mat);f.normal_update()
        if f.normal.y>0:f.normal_flip()
    o.to_mesh_clear();bpy.data.objects.remove(o,do_unlink=True)
def rrect(a,c,w,h,r,n=6):
    """Rounded outline in two axes, centre (a,c)."""
    return arc(a+w/2-r,c+h/2-r,r,0,90,n)+arc(a-w/2+r,c+h/2-r,r,90,180,n)+arc(a-w/2+r,c-h/2+r,r,180,270,n)+arc(a+w/2-r,c-h/2+r,r,270,360,n)
def slot(mat,x,z,w,h,y,r=2,deep=2):
    prism(mat,rrect(x,z,w,h,r,3),y,y-deep,'y',.5)
def louvre(p,along,out,length,mat='dark',h=9):
    """Pressed vent: a lip that leans out over a dark slit."""
    p=V(p);a=along*(length/2);up=Z
    rows=[[p+s*a+up*b+out*c for b,c in((h*.5,0),(h*.1,5.2),(-h*.42,5.6),(-h*.42,4.4),(-h*.05,3.6),(h*.38,-.6))] for s in(-1,1)]
    loft(mat,rows)
    loft('rubber',[[p+s*a*.97+up*b+out*c for b,c in((h*.36,.25),(-h*.62,.25),(-h*.62,-.4),(h*.36,-.4))] for s in(-1,1)])
def clamp(tip,d,n,mat):
    """Spring clamp. tip: between the teeth, d: towards the handles, n: opening direction."""
    tip,d,n=V(tip),V(d).normalized(),V(n);n=(n-d*n.dot(d)).normalized();w=d.cross(n)
    def bar(m,rows,s):
        loft(m,[[tip+d*a+n*s*(b+q*t)+w*k*half for q,k in((0,-1),(0,1),(1,.72),(1,-.72))] for a,b,half,t in rows])
    for s in(1,-1):
        bar('copper097',[(-3,5,5.5,3),(10,4.6,7.5,4),(34,8.5,9,4.5),(56,9.5,9,4)],s)
        for i in range(4):
            q=tip+d*(1+i*7)+n*s*4.9;loft('copper097',[[q+d*a+w*k for a,k in((-2.6,-5),(2.6,-5),(2.6,5),(-2.6,5))],[q-n*s*3+d*a+w*k for a,k in((-.4,-4),(.4,-4),(.4,4),(-.4,4))]])
        # moulded grip with finger ribs
        bar(mat,[(44,8.4,9.5,3),(47,8,11,7),(62,9.5,11.5,8),(92,17.5,12.5,8.5),(116,21.5,12.5,8),(121,22,10.5,5)],s)
        for i in range(5):
            a=76+i*9;q=tip+d*a+n*s*(9.5+(a-62)*.262+8.1);pin(mat,q-w*8.5,q+w*8.5,1.7,8)
    pin('zinc',tip+d*52-w*12.5,tip+d*52+w*12.5,2.6,12)
    c=[tip+d*52+w*(-7+14*i/60)+(d*cos(i*tau/12)+n*sin(i*tau/12))*6.4 for i in range(61)];loft('zinc',circular(c,[1.2]*61,6))
    return tip+d*112,d
def cable(mat,pts,r=5.2):
    tube(mat,pts,r,12,3)
RELIEF={'red':(-14,62,1010),'rubber':(-14,86,972)}
def body():
    # one folded chassis carries the head and the battery deck
    for x in(-320,320):
        for y in(-160,160):turn('rubber',(x,y,840),[(0,17),(2,19),(12,17)],Z,20)
    pad('dark',0,0,851,736,412,79,16,4)
    pad('steel807',0,0,868,739,415,3,17,1)
    # deck: sheet edge round the tray, vents below it for the transformer
    for i in range(3):
        for k in range(3):louvre((62+k*108,-206,912-i*13),XV,FV,92)
    prism('orange184',rrect(-168,892,300,46,6),-205,-209,'y',1)
    label('VALLEY ELECTRIC',-168,898,15,'rubber',-209);label('BENCH CHARGER   MODEL 20',-168,880,7.5,'rubber',-209)
    for x in(-306,-30):screw((x,-209,892),FV,2.7)
    # rubber tray with a lip the battery drops into
    pad('rubber',170,0,930,270,226,14,14,2)
    outer=lambda z,i=0:rect(170,0,z,266-2*i,222-2*i,12-i*.5);inner=lambda z,i=0:rect(170,0,z,236+2*i,192+2*i,6+i*.5)
    loft('rubber',[outer(943),outer(964),outer(967,2.5),inner(967,2.5),inner(964),inner(943)],wrap=True)
    for i in range(9):pad('rubber',170-100+i*25,0,943,9,184,8.6,2,.8)
    # head: one bent orange shell with soft folds, separate end cheeks
    prof=arc(-135+20,1150-20,20,180,90,7)+arc(125-14,1150-14,14,90,0,6)+[(125,930),(-135,930)]
    prism('orange184',prof[::-1],-322,-16,'x',2.5)
    prism('dark',rrect(-169,1036,288,196,9),-134,FACE,'y',1.4)
    for x in(-304,-34):
        for z in(947,1125):screw((x,FACE,z),FV,2.6)
    for i in range(6):louvre((-322,20,1112-i*19),YV,-XV,150,'orange184',12);louvre((-16,-28,1112-i*19),YV,XV,120,'orange184',12)
    # carry handle, folded strap with a rubber grip
    tube('chrome',[(-262,0,1148),(-262,0,1186),(-76,0,1186),(-76,0,1148)],5,14,3)
    pin('rubber',(-232,0,1186),(-106,0,1186),10.5,20)
    for i in range(9):ring('rubber',(-225+i*14,0,1186),XV,4,11.6,10,20)
    for x in(-262,-76):turn('chrome',(x,0,1150),[(0,12),(2.5,12),(4,8)],Z,20)
    # moving coil ammeter
    m=(-246,FACE,1064)
    turn('rubber',m,[(0,50),(5,50),(8,47.5),(8,43)],FV,48);turn('chrome',m,[(7,47),(9.5,46),(10,43),(7,41.5)],FV,48,True)
    turn('paper',m,[(8,42.5),(8.3,42.5)],FV,48)
    c=V((-246,FACE-8.5,1050))
    for i in range(11):
        a=radians(150-12*i);d=V((cos(a),0,sin(a)));big=i%5==0
        pin('rubber',c+d*(33 if not big else 30),c+d*38,.55 if not big else 1,5)
        if big:label(str(i*2),(c+d*24).x,(c+d*24).z,7,'rubber',c.y+.1)
    label('AMPS DC',-246,1036,6.5,'rubber',c.y+.1);turn('rubber',c,[(0,5.5),(2.5,5.5),(3.6,4)],FV,20)
    # display window
    x,z=-112,1088
    prism('rubber',rrect(x,z,124,54,6),FACE,FACE-5,'y',1.2);slot('512_dark',x,z,112,42,FACE-5,3,.6)
    label('STATE OF CHARGE',x,z-36,6.2)
    # lamps
    for k,(t,lx) in enumerate((('CHARGING',-140),('FULL',-72))):
        turn('chrome',(lx,FACE,1034),[(0,8),(2,8),(3,6.5)],FV,20);turn('slate',(lx,FACE-2.6,1034),[(0,5),(2,4.6),(3.4,2.6)],FV,16);label(t,lx,1019,6)
    # rate knob with a pointer, and a rocker switch
    k=V((-92,FACE,978));turn('steel807',k,[(0,20),(1,20)],FV,36)
    n=36;loft('rubber',[[k+FV*h+V((cos(a),0,sin(a)))*(r*(.93 if i%4==0 else 1)) for i,a in enumerate(around(n))] for h,r in((1,17),(3,17),(15,15),(16.5,13.5))])
    a=radians(45);pin('ivory',k+FV*16.7+V((cos(a),0,sin(a)))*4,k+FV*16.7+V((cos(a),0,sin(a)))*12.5,1,6)
    for t,b in(('2',135),('10',90),('20',45)):b=radians(b);label(t,k.x+27*cos(b),k.z+27*sin(b),8)
    label('A',k.x+38,k.z+19,6)
    slot('rubber',-172,978,26,44,FACE,3,3)
    loft('red',[[V((-172+s*10,FACE-y,978+z)) for y,z in((2.6,-19),(8.5,-19),(4.4,0),(4.2,19),(2.6,19))] for s in(-1,1)])
    label('I',-172,987,7,'ivory',FACE-4.4);label('POWER',-172,948,6)
    label('12 V',-262,985,24,'orange184');label('LEAD ACID',-262,962,7)
    for m,p in RELIEF.items():
        turn('dark',(p[0]-3,p[1],p[2]),[(0,12),(5,12),(6,10)],XV,20);turn('rubber',(p[0],p[1],p[2]),[(0,9),(3,9.5),(24,6.6)],XV,18)
        for i in range(3):ring('rubber',V(p)+XV*(6+i*5),XV,2.2,9.6-i*.7,6,18)
def needle(amps):
    c=V((-246,FACE-10,1050));a=radians(150-6*amps);d=V((cos(a),0,sin(a)));s=V((-d.z,0,d.x))
    loft('red',[[c-d*8+s*1.8*k+FV*h for k,h in((-1,0),(1,0),(1,1),(-1,1))],[c+d*36+s*.45*k+FV*h for k,h in((-1,0),(1,0),(1,1),(-1,1))]])
def percent():label('%',-71,1088,21,'glow',FACE-5.7)
def lamp(mat,x):turn(mat,(x,FACE-2.9,1034),[(0,5.4),(2.2,5),(3.8,2.8)],FV,16)
def cabinet():
    """Roll cabinet for the garage without a wall bench."""
    for x in(-296,296):
        for y in(-150,150):
            pin('rubber',(x-13,y,42),(x+13,y,42),41,28);pin('steel807',(x-14,y,42),(x+14,y,42),20,20)
            for s in(-18,18):prism('zinc',[(y-16,42),(y+16,42),(y+24,96),(y-24,96)],x+s-2,x+s+2,'x')
            pad('zinc',x,y,94,62,62,6,6,1)
    pad('dark',0,0,100,700,396,722,14,4);pad('dark',0,0,820,736,412,20,16,5)
    z=112
    for h in(238,196,152,112):
        prism('orange184',rrect(0,z+h/2-3,664,h-6,8),-197,-208,'y',2.2)
        zz=z+h-26;limb([(-262,-206,zz),(-262,-226,zz),(262,-226,zz),(262,-206,zz)],[5]*4,'chrome',10)
        z+=h
export_=lambda k:export(k,False,True)
def fresh():materials[:]=[]
# The charger's own orange, with the shared painted sheet metal surface.
m=json.loads(json.dumps(json.loads((SHOP/'main.materials.json').read_text(encoding='utf8'))['stg_paint2']))
m['name']=m['mapTo']='stg_orange184';m['Stages'][0]['baseColorFactor']=[.93,.19,.012,1]
(SHOP/'charger184.main.materials.json').write_text(json.dumps({'stg_orange184':m},indent=1),encoding='utf8',newline='\n')
body();export_('charger171')
bm=bmesh.new();fresh();cabinet();body();export_('charge130')
bm=bmesh.new();fresh();needle(0)
# leads thrown in the empty tray
for m,x,yaw,z in(('red',212,-.55,964),('rubber',118,-.35,964)):
    d=V((sin(-yaw)*-1,cos(yaw),.05));e,_=clamp((x,-62,z),d,(cos(yaw),0,.05),m);p=V(RELIEF[m])
    cable(m,[p+XV*18,p+XV*38,p+V((62,26,-6 if m=='red' else 4)),(80 if m=='red' else 60,132,982),(x-20,146,985),e+V((-2,22,14)),e+V(d)*8,e-V(d)*30,e-V(d)*56])
export_('idle184')
SEG={'0':'abcdef','1':'bc','2':'abged','3':'abgcd','4':'fgbc','5':'afgcd','6':'afgedc','7':'abc','8':'abcdefg','9':'abcdfg'}
for t in '0123456789':
    bm=bmesh.new();fresh();w,h=8,15.5
    for s in SEG[t]:
        cx,cz,v={'a':(0,h,0),'g':(0,0,0),'d':(0,-h,0),'f':(-w,h/2,1),'b':(w,h/2,1),'e':(-w,-h/2,1),'c':(w,-h/2,1)}[s]
        L,q=(6.6,2) if not v else (6.4,2);pts=[(-L-.2,0),(-L+q,-q),(L-q,-q),(L+.2,0),(L-q,q),(-L+q,q)]
        if v:pts=[(b,a) for a,b in pts][::-1]
        prism('glow',[(cx+a+(cz+b)*.1,cz+b) for a,b in pts],0,-.7,'y')
    export_('cell130d'+t)
for k,mat,x,amps in(('charging130','amber130',-140,16),('full130','green130',-72,1)):
    bm=bmesh.new();fresh();needle(amps);percent();lamp(mat,x);export_(k)
bm=bmesh.new();fresh()
for m,x in(('rubber',93),('red',247)):
    d=V((0,.8,.6));e,_=clamp((x,-4,1143),d,XV,m);p=V(RELIEF[m]);up=1255 if m=='red' else 1240
    cable(m,[p+XV*18,p+XV*40,(48 if m=='red' else 34,132,p.z+26),(x-60,178,1160),(x-8,172,up),e+d*34,e+d*8,e-d*30,e-d*56])
export_('leads130')
