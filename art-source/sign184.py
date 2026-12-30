"""Wall readout for the bay scale and its reweigh button, 1.8.4. Millimetres.
Front faces -Y. The sign is toed toward the driver, so its arms reach back at an angle.
../render143/runtime/python.exe sign184.py     safe to run again"""
exec(open('kit160.py').read())
XV,YV,FV=V((1,0,0)),V((0,1,0)),V((0,-1,0))
FACE=-52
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
SEG={'0':'abcdef','1':'bc','2':'abged','3':'abgcd','4':'fgbc','5':'afgcd','6':'afgedc','7':'abc','8':'abcdefg','9':'abcdfg'}

def digit(t,h,w,r):
    """Seven segment figure centred on the origin, leaning slightly."""
    for s in SEG[t]:
        cx,cz,v={'a':(0,h,0),'g':(0,0,0),'d':(0,-h,0),'f':(-w,h/2,1),'b':(w,h/2,1),'e':(-w,-h/2,1),'c':(w,-h/2,1)}[s]
        L=(h/2 if v else w)-r*.35;pts=[(-L,0),(-L+r,-r),(L-r,-r),(L,0),(L-r,r),(-L+r,r)]
        if v:pts=[(b,a) for a,b in pts][::-1]
        prism('glow',[(cx+a+(cz+b)*.09,cz+b) for a,b in pts],0,-1.6,'y')
def sign():
    prism('dark',rrect(0,0,1300,760,26),46,-44,'y',5)
    prism('steel807',rrect(0,0,1316,776,32),20,6,'y',2)
    prism('512_dark',rrect(0,0,1256,716,16),-44,-46,'y',.5)
    prism('orange184',rrect(0,312,1236,64,10),-46,-52,'y',1)
    label('VEHICLE SCALE',-596,312,34,'rubber',align='LEFT');label('CAPACITY 8000 LB',596,312,18,'rubber',align='RIGHT')
    label('LB',520,62,70,'ivory',-46)
    prism('steel807',rrect(0,-72,1216,4,1.5),-46,-47.5,'y')
    prism('steel807',rrect(176,-218,4,250,1.5),-46,-47.5,'y')
    for t,x,z in(('FL',-590,-146),('FR',-190,-146),('RL',-590,-284),('RR',-190,-284)):label(t,x,z,30,'orange184',-46,'LEFT')
    for t,z in(('FRONT',-146),('CROSS',-284)):label(t,206,z,30,'orange184',-46,'LEFT');label('%',578,z,46,'ivory',-46)
    for x in(-626,626):
        for z in(-352,352):screw((x,-44,z),FV,5)
    # arms and wall plates. The wall lies 60 degrees round from the back of the sign.
    d=V((.5,.866,0))
    for x,z in((-420,230),(-420,-230),(420,230),(420,-230)):
        n=(WALL-x*.5-30*.866);p=V((x,30,z));q=p+d*n
        pin('dark',p,q,16,14);turn('dark',q-d*10,[(0,52),(10,52)],d,28)
        turn('dark',p+d*0,[(0,34),(12,34),(18,20)],d,24)
WALL=430        # centre of the sign to the wall
def button():
    prism('steel807',rrect(0,0,130,190,10),0,-46,'y',4)
    prism('orange184',rrect(0,62,114,40,5),-46,-48,'y',.6);label('SCALE',0,62,20,'rubber',-48)
    turn('chrome',(0,-46,-10),[(0,37),(5,37),(9,33)],FV,40);turn('paint6',(0,-46,-10),[(0,29),(15,29),(19,25)],FV,40)
    label('REWEIGH',0,-70,15,'rubber',-46)
    pin('zinc',(0,-16,94),(0,-16,980),10,14)
    turn('zinc',(0,-16,92),[(0,16),(16,16),(20,12)],Z,16)
    for z in(300,560):prism('zinc',rrect(0,z,60,16,4),0,-28,'y',1)
    for x in(-52,52):screw((x,-46,-84),FV,3)
export_=lambda k:export(k,False,True)
def fresh():
    global bm
    if not bm.is_valid:bm=bmesh.new()
    materials[:]=[]
for k,f in(('scaleSign184',sign),('scaleButton184',button)):
    fresh();f();export_(k)
for t in '0123456789':
    fresh();digit(t,118,62,15);export_('scaleBig184_'+t)
    fresh();digit(t,40,21,5.6);export_('scaleSmall184_'+t)
fresh();prism('glow',[(-50,-13),(50,-13),(50,13),(-50,13)],0,-1.6,'y');export_('scaleBig184_dash')
