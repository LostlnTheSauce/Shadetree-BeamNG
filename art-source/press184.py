"""Twenty ton shop press, 1.8.4. Millimetres, front faces -Y, stands on z 0.
press184 frame, bed and plates (plate tops at z 868.5 as before), pressRam184
jack, crosshead and ram with its nose at z 1033, lowered by the game.
../render143/runtime/python.exe press184.py     safe to run again"""
import json
from pathlib import Path
root=Path('mod/art/shapes/shadetree_grant')
p=root/'charger184.main.materials.json';j=json.loads(p.read_text())
b=json.loads(json.dumps(j['stg_orange184']));b['name']=b['mapTo']='stg_press184'
b['Stages'][0]['baseColorFactor']=[.035,.115,.26,1];b['Stages'][0]['roughnessFactor']=.42;j['stg_press184']=b
p.write_text(json.dumps(j,indent=1))
s=open('charger184.py',encoding='utf8').read()
exec(s[:s.index('RELIEF=')])
P='press184'
def channel(a,b,axis,web,deep,wide,at,t=7):
    """Rolled channel between a and b. at: middle of the web's outer face, web: +1/-1 side the flanges point to."""
    k=web;h=wide/2
    o=[(0,-h),(deep*k,-h),(deep*k,-h+t),(t*k,-h+t),(t*k,h-t),(deep*k,h-t),(deep*k,h),(0,h)]
    # three plain slabs keep the bevels crisp
    for q in((o[0],o[7],(t*k,h),(t*k,-h)),((t*k,-h),o[1],o[2],(t*k,-h+t)),((t*k,h-t),o[5],o[6],(t*k,h))):
        xs=[c[0] for c in q];ys=[c[1] for c in q]
        r=[(min(xs),min(ys)),(max(xs),min(ys)),(max(xs),max(ys)),(min(xs),max(ys))]
        prism(P,[(x+at[0],y+at[1]) for x,y in r],a,b,axis,1.2)
def bolt(p,axis,af=19,h=11):hexbolt(p,axis,af,h,'zinc')
HOLES=[250+i*88 for i in range(10)]
def frame():
    for s in(-1,1):
        # uprights: web outside, pin holes through it
        channel(6,1530,'z',-s,44,104,(s*290,0))
        for z in HOLES:
            pin('rubber',(s*289.2,0,z),(s*290.7,0,z),14,22);ring('steel807',(s*290.1,0,z),XV*s,.9,16.5,14,22)
            pin('rubber',(s*283.4,0,z),(s*282.4,0,z),14,22)
        # floor angle, gussets and anchor bolts
        prism(P,[(-245,0),(245,0),(245,7),(-245,7)],s*283,s*335,'x',1.2);prism(P,[(-245,0),(245,0),(238,62),(-238,62)],s*297.5,s*290.5,'x',1.2)
        for y in(-1,1):
            prism(P,[(y*52,62),(y*190,62),(y*52,230)][::y],s*296.5,s*290.5,'x',.8)
            bolt((s*317,y*205,7),Z,17,10);bolt((s*297.5,y*72,38),XV*s,17,10)
        for z in(1425,1500):
            for y in(-30,30):bolt((s*290,y,z),XV*s,19,11)
    # head: two channels with a gap for the jack screw, tie plate on top
    for y,k in((-60,1),(60,-1)):
        channel(-282,282,'x',k,30,126,(y,1462))
    prism(P,rrect(0,0,180,132,6,3),1525,1535,'z',1.2)
    for x in(-68,68):
        for y in(-46,46):bolt((x,y,1535),Z,17,10)
    # maker's plate and load rating
    prism('ivory',rrect(0,1466,250,58,5,4),-60,-61.6,'y',.4);prism('red',rrect(-83,1466,76,50,4,4),-61.4,-62.2,'y')
    label('20',-83,1472,25,'ivory',-62.2);label('TON',-83,1451,9,'ivory',-62.2);label('ALDER',40,1474,22,'512_dark',-61.6);label('SHOP PRESS',40,1453,9.5,'512_dark',-61.6)
    # bed: channels front and back, open between them for a long shaft
    for y,k in((-64,1),(64,-1)):channel(-282,282,'x',k,32,112,(y,758))
    for x in(-205,205):
        for z in(728,788):
            pin('zinc',(x,-70,z),(x,70,z),8,14);bolt((x,-64,z),FV,17,9);bolt((x,64,z),YV,17,9)
    for s in(-1,1):
        # bed pins sit in the upright holes, with a ring pull and a clip
        z=690;pin('zinc',(s*262,-88,z),(s*262,88,z),12.5,24);turn('chrome',(s*262,-88,z),[(0,12.5),(6,15),(12,14),(14,10)],FV,24)
        c=V((s*262,-108,z-13));loft('zinc',circular([c+V((0,cos(a),sin(a)))*13 for a in around(25)]+[c+V((0,1,0))*13],[1.8]*26,8))
    # arbor plates, notched, worn bright on top
    for s in(-1,1):
        o=[(s*28,-65),(s*132,-65),(s*132,65),(s*28,65),(s*28,18),(s*46,18),(s*46,-18),(s*28,-18)]
        prism('steel807',o[:: s],814.5,868.5,'z',2.2)
        prism('phosphate',rrect(s*92,0,54,96,5,3),868.4,868.9,'z')
        for y in(-40,40):pin('dark',(s*132,y,842),(s*132.8,y,842),6,14)
    # chart holder and rag on the side, spare V block below
    pin('zinc',(290,-18,1210),(330,-18,1210),4,12);pin('zinc',(330,-18,1206),(330,-18,1226),4,12)
    ring('steel807',(312,-18,1188),XV,14,24,15,28);ring('steel807',(302,-18,1190),XV,8,22,16,28)
def ram():
    # crosshead slides between the uprights on two shoes
    for y,k in((-52,1),(52,-1)):channel(-232,232,'x',k,26,60,(y,1118))
    prism(P,rrect(0,0,300,116,5,3),1148,1160,'z',1.2)
    for s in(-1,1):
        prism('phosphate',[(-46,1092),(46,1092),(46,1144),(-46,1144)],s*232,s*241,'x',1.5)
        for y in(-28,28):bolt((s*205,y,1148),Z,15,8)
        # return springs up into the head
        n=54;o=(s*176,0)
        turns=26;m=turns*12;c=[V((o[0]+12.5*cos(i*tau/12),12.5*sin(i*tau/12),1176+i*(1440-1176)/m)) for i in range(m+1)]
        loft('zinc',circular(c,[2]*len(c),6))
        pin('zinc',(o[0],0,1148),(o[0],0,1180),6,12);ring('zinc',(o[0],0,1172),Z,4,16,6,20)
    # bottle jack: base, tank, collar, screw
    prism('red',rrect(0,0,132,112,14,6),1160,1176,'z',2.5)
    turn('red',(0,0,1176),[(0,50),(4,47),(12,45),(128,45),(136,42),(142,35)],Z,48)
    ring('chrome',(0,0,1316),Z,10,33,20,36);turn('chrome',(0,0,1320),[(0,20),(150,20),(153,18)],Z,32)
    turn('dark',(0,0,1392),[(0,30),(12,30),(16,26)],Z,8)
    for z in(1196,1296):ring('red',(0,0,z),Z,5,47,44,48)
    # rating label on the front of the tank
    n=16;R=45.6;row=lambda z:[V((R*sin(a),-R*cos(a),z)) for a in[-.75+1.5*i/n for i in range(n+1)]]
    for i in range(n):
        A,B=row(1216),row(1284);loft('ivory',[[A[i],A[i+1],B[i+1],B[i]],[q*.99 +V((0,0,q.z*.01)) for q in(A[i],A[i+1],B[i+1],B[i])]])
    label('20 T',0,1258,19,'red',-R-.3);label('ALDER',0,1234,9,'512_dark',-R-.3)
    # pump, release valve and the handle, parked up and to the right
    pin('red',(58,-30,1172),(58,-30,1236),15,20);pin('chrome',(58,-30,1236),(58,-30,1262),8,18)
    prism('red',[(40,1160),(76,1160),(76,1184),(40,1184)],-46,-12,'y',2)
    pin('phosphate',(-44,-52,1170),(-44,-72,1170),7,12);pin('zinc',(-62,-68,1170),(-26,-68,1170),3.2,10)
    a=V((58,-30,1262));d=V((.62,-.42,.66)).normalized();pin('zinc',a-XV*14,a+XV*14,4,12)
    pin('dark',a-d*16,a+d*66,11.5,20);pin('chrome',a+d*40,a+d*330,8,18);pin('rubber',a+d*250,a+d*372,12.5,20)
    for i in range(9):ring('rubber',a+d*(258+i*12),d,4,14,12,20)
    # pressure gauge on a short pipe
    tube('zinc',[(-44,-6,1240),(-72,-20,1240),(-84,-52,1246),(-84,-60,1262)],4.4,12,3)
    g=V((-84,-58,1296));turn('dark',g,[(-10,34),(12,36)],FV,40);ring('chrome',g+FV*11,FV,6,36.5,31,40);turn('ivory',g,[(12.5,31.5),(13,31.5)],FV,40)
    for i in range(11):
        t=radians(225-27*i);pin('red' if i>8 else 'dark',g+FV*13.2+V((cos(t),0,sin(t)))*24,g+FV*13.2+V((cos(t),0,sin(t)))*29,.8,5)
    t=radians(222);pin('red',g+FV*14,g+FV*14+V((cos(t),0,sin(t)))*23,.9,6);turn('dark',g,[(13,4),(15.5,3)],FV,14);label('TON',-84,1281,5,'dark',-71.5)
    # ram: screw collar and a hardened nose, worn bright
    turn('phosphate',(0,0,1086),[(0,34),(6,36),(62,36)],Z,40);turn('chrome',(0,0,1033),[(0,20),(3,23),(54,23)],Z,36);ring('steel807',(0,0,1066),Z,9,29,22,8)
def fresh():
    global bm
    if not bm.is_valid:bm=bmesh.new()
    materials[:]=[]
for k,f in(('press184',frame),('pressRam184',ram)):
    fresh();f();export(k,False,True)
