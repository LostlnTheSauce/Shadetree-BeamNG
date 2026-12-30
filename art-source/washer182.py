"""Solvent parts washer, 1.8.2. Millimetres, front to -Y, then baked into garage
coordinates beside the blue bench in wash170. The spout ends where stgCarb065.lua
rinses (100,0,1017) and the air gun stands on its grate at (-199,-36,915).
../render143/runtime/python.exe washer182.py      safe to run again"""
_s=open('lift160.py').read();exec(_s[:_s.index('@part\ndef jack')])
W,D,FLOOR,TOP=412,296,914,984
def skin(mat,rows,out,axis=2):
    """Open sheet between outlines, facing away from the middle or into it."""
    k=len(bm.faces);_loft(mat,rows,False,False);bm.faces.ensure_lookup_table();new=bm.faces[k:]
    P=[v for row in rows for v in row];c=sum(P,V())/len(P);s=0
    for f in new:
        f.normal_update();d=f.calc_center_median()-c;d[axis]=0;n=f.normal.copy();n[axis]=0;s+=n.dot(d)*f.calc_area()
    if (s>0)!=out:
        for f in new:f.normal_flip()
def tub():
    # Pressed tub: outside, rolled rim, inside walls with soft corners, sloped floor
    def row(i,z,r):return rect(0,0,z,2*(W-i),2*(D-i),r)
    skin('red',[row(26,800,34),row(20,806,38),row(16,812,40),row(5,948,44),row(3,968,44),row(-5,972,48),row(-9,978,50),row(-8,984,50),row(-3,988,48),row(4,988,44),row(10,984,42)],True)
    skin('satin111',[row(10,984,42),row(15,976,40),row(19,936,40),row(23,926,38),row(32,917,34),row(46,FLOOR,28)],False)
    loft('satin111',[row(46,FLOOR-6,28),row(46,FLOOR,28)])
    loft('red',[row(26,800,34),row(26,803,34)])
    # drain strainer
    turn('satin111',(60,90,FLOOR),[(0,38),(2.4,37),(3,31),(1.2,28),(1.2,0.5)],Z,24)
    for i in range(3):
        for a in around(6+i*6):pin('dark',(60+cos(a)*(8+i*8),90+sin(a)*(8+i*8),FLOOR+1),(60+cos(a)*(8+i*8),90+sin(a)*(8+i*8),FLOOR+1.7),2.1,8)
    # stiffening swages on the front
    for x in (-265,265):block('red',x,-D+8,880,190,8,66,3,2)
def stand():
    for a in (-1,1):
        for b in (-1,1):
            angle('ash',(a*404,b*286,8),(a*394,b*276,812),a,b,46,3.2)
            turn('rubber',(a*388,b*270,0),[(0,24),(4,26),(9,25),(11,18)],Z,22)
            for z in (832,):bolt((a*(W-10),b*180,z+10),(a,0,0),12,6)
    for b in (-1,1):bar('ash',(-396,b*276,168),(396,b*276,168),4,38,1.5)
    for a in (-1,1):bar('ash',(a*396,-276,168),(a*396,276,168),4,38,1.5)
    # shelf with a folded lip
    block('ash',0,0,182,786,548,3,1,1)
def drum():
    # 16 gallon solvent drum with rolled hoops, bung and dial-type level sight
    p=[(0,164),(3,170),(12,171),(16,168)]
    for z in (150,300):p+=[(z-14,168),(z-7,173),(z,175),(z+7,173),(z+14,168)]
    p+=[(438,168),(443,171),(452,171),(455,167),(455,160),(446,156),(446,1)]
    turn('blue',(60,40,186),p,Z,24)
    for x,y,r in ((60,40,30),(150,-30,19)):turn('satin111',(x,y,632),[(0,r),(5,r),(7,r-3),(7,r*.4),(12,r*.4),(12,1)],Z,24)
    # paper label wrapped on the front
    def lab(m,z0,z1,h,r):
        a=[radians(270-h+2*h*i/18) for i in range(19)]
        loft(m,[[V((60+k*cos(t),40+k*sin(t),z)) for t in a] for k,z in ((r,z0),(r,z1))],cap=False)
    lab('ivory',360,462,34,169.6);lab('red',430,462,34,170.1)
    words('SOLVENT',60,40-171.5,446,17,'ivory',0,1.2);words('FLAMMABLE',60,40-170.6,405,12,'dark',0,.8)
    # drain from the sink, and the pump hose up the back
    turn('satin111',(60,90,FLOOR-3),[(0,24),(-90,24),(-92,33),(-116,33),(-118,20)],Z,26)
    tube('satin111',[(60,90,800),(60,90,740),(60,66,690),(60,40,650),(60,40,634)],16,18,3)
    tube('rubber',[(150,-30,640),(152,-28,700),(190,60,750),(250,240,770),(262,316,840),(262,318,930),(262,312,985)],9,14,4)
    for q in ((150,-30,648),(262,312,968)):turn('satin111',q,[(0,11),(1,11.4),(10,11.4),(11,11)],Z,20)
def smooth_(P):
    P=[V(p) for p in P];o=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(12):
            f=k/12;o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return o+[P[-1]]
def spout():
    # Flexible metal hose on a flanged base at the back rim
    turn('satin111',(262,262,986),[(-4,24),(4,24),(7,21),(7,14),(22,14),(24,11)],Z,28)
    for a in around(3,.4):turn('satin111',(262+18*cos(a),262+18*sin(a),990),[(0,3.4),(3,3),(3.4,1.5)],Z,6)
    pts=smooth_([(262,262,1006),(262,262,1110),(256,250,1190),(228,196,1240),(178,110,1236),(130,42,1180),(106,8,1108),(100,0,1062)])
    fine=[];step=12;acc=0
    for a,b in zip(pts,pts[1:]):
        L=(b-a).length;t=acc
        while t<L:fine.append(a+(b-a)*(t/L));t+=step/2
        acc=t-L
    loft('chrome',circular(fine,[8.9 if i%2 else 7.5 for i in range(len(fine))],10))
    turn('chrome',(100,0,1066),[(0,10.4),(-3,11),(-12,11),(-15,9.4),(-46,7),(-49,6.4),(-49,4.6),(-20,4.4)],Z,24)
    # tap on the base
    rod('chrome',(262,246,1000),(262,222,1000),6);prism('red',[(-5,0),(5,0),(7,34),(0,38),(-7,34)],217,223,'y',1)
def lid():
    # Raised lid, dished pan with cross ribs, continuous hinge, prop with fusible link
    y0=D-2
    def row(i,y,r):return [V((p.x,y,p.y+1254)) for p in rect(0,0,0,2*(W-6-i),2*(258-i),r)]
    skin('red',[row(4,y0-26,30),row(0,y0-22,34),row(0,y0+10,34),row(4,y0+14,30)],True,1)
    loft('red',[row(4,y0-26,30),row(4,y0-25,30),row(14,y0-25,22),row(14,y0-26,22)],wrap=True)
    skin('red',[row(13,y0-26,23),row(15,y0-22,22),row(18,y0-2,20),row(24,y0+2,16)],False,1);loft('red',[row(23,y0+2,16),row(23,y0+4,16)])
    loft('red',[row(4,y0+14,30),row(30,y0+16,20)])
    for x in (-196,196):block('red',x,y0-4,1040,18,10,428,3,2)
    rod('satin111',(-388,y0+4,992),(388,y0+4,992),6.5,14)
    for i in range(8):
        x=-336+i*96;block('satin111',x,y0+8,996,54,2.4,20,1)
    rod('satin111',(-W+30,150,992),(-W+26,y0-30,1240),4,10);turn('satin111',(-W+30,150,984),[(0,9),(12,9),(13,6)],Z,16)
    block('brass',-W+28,(150+y0-30)/2,1108,9,5,30,1)
    # warning plate riveted in the dish
    block('ivory',0,y0-3.5,1180,300,3,150,.8,1);block('red',0,y0-5,1284,300,1.6,46,.4,1)
    words('PARTS WASHER',0,y0-6,1307,22,'ivory',0,1)
    for i,t in enumerate(('CLOSE LID AFTER USE','NO OPEN FLAME')):words(t,0,y0-5.4,1226-i*32,15,'dark',0,.8)
    for a in (-1,1):
        for z in (1188,1322):turn('satin111',(a*142,y0-5,z),[(0,4),(2,3.4),(2.6,1.5)],V((0,-1,0)),12)
def details():
    # switch box, cable, brush, rag on the rail
    block('ash',W+22,-150,872,34,74,96,6,2);block('satin111',W+40,-150,884,2,58,72,.6,1)
    rod('chrome',(W+41,-150,924),(W+49,-150,924),7,14);rod('chrome',(W+49,-150,924),(W+62,-150,934),3.2,10)
    turn('red',(W+41,-150,902),[(0,6),(4,5.6),(6,3),(6.4,.5)],X,16)
    tube('rubber',[(W+22,-150,873),(W+22,-146,800),(W+8,-40,560),(W-16,130,360),(W-20,262,240),(W-22,276,20),(W-60,300,6),(W-160,318,6)],4.2,10,4)
    turn('satin111',(-W-3,-170,930),[(0,7),(-3,7),(-4,3)],X,12);tube('satin111',[(-W-4,-170,930),(-W-24,-170,928),(-W-30,-170,914),(-W-24,-170,904)],2.4,8,4)
    # parts brush hung by the hole in its handle
    limb([(-W-24,-170,912),(-W-24,-170,850),(-W-24,-170,780),(-W-24,-170,716)],[7,9,8,13],'oak',14)
    block('oak',-W-24,-170,640,30,34,84,6,3)
    for i in range(4):
        for j in range(4):pin('dark',(-W-24-10+j*6.6,-170-17,650+i*16),(-W-24-10+j*6.6+(j-1.5),-170-40,649+i*16),2.6,6)
    # rag over the front rim
    f=lambda x,k:3*sin(x*.09+k)
    rows=[]
    for y,z in ((-196,914),(-250,930),(-278,985),(-300,995),(-311,984),(-314,930),(-317,880),(-315,842)):
        rows.append([V((-150+i*11+f(i*11,z*.01)*.5,y+f(i*11,1)*(.4 if z>980 else 1)-1,z+(f(i*11,2) if z<900 else 0))) for i in range(13)])
    back=[[p+V((0,2.2 if r>3 else 0,-2.2 if r<=3 else 0)) for p in row] for r,row in enumerate(rows)]
    loft('blue',[a+b[::-1] for a,b in zip(rows,back)])
old=[]
for m,p,n in read('wash170'):
    k=p[:,:,1].min(1)<6980
    if k.any():old.append((m,p[k],n[k]))
def count(f):
    k=len(bm.faces);f();bm.faces.ensure_lookup_table();print(f.__name__,sum(len(q.verts)-2 for q in bm.faces[k:]))
moved(lambda:[count(f) for f in (tub,stand,drum,spout,lid,details)],Matrix.Translation((-6220,7480,0))@Matrix.Rotation(pi/2,4,'Z'))
export('wash170',road=False,join=keep(old))
