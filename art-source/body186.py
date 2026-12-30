"""Body and cabin fixings, 1.8.6. Millimetres.
screw186   chrome trim screw with a cup washer, z 0 is the panel it bears on, head up
nut186     flange nut on the end of a stud, for studs that come through a panel
base186    chrome base under a door mirror, second hole 44 forward of the first
foot186    pressed foot of a dash light, first hole at the origin, second 52 to the right
gauges186  the eight gauge panel off the car: both pods, faces, loom and mounting ears
coach120blade3 / coach120raceF,R  fiberglass race bumper on aluminium brackets,
           bracket holes at x +-493, 95 behind the datum, underside at z 0
../render143/runtime/python.exe body186.py [name ...]     safe to run again"""
import sys,re
want=sys.argv[1:]
s=open('charger184.py',encoding='utf8').read()
exec(s[:s.index('RELIEF=')])
from xml.etree import ElementTree as ET
def fresh():
    global bm
    if not bm.is_valid:bm=bmesh.new()
    materials[:]=[]
def screw186():
    turn('chrome',(0,0,0),[(0,7.6),(.5,7.9),(1.5,6.4),(1.7,5.4)],Z,28)
    # Pan head around a cross recess: petals between the arms, dark floor below.
    turn('chrome',(0,0,1.5),[(0,5.3),(1.1,5.3),(2.3,4.4),(2.9,2.9)],Z,28)
    turn('chrome',(0,0,4.1),[(0,3.2),(.42,3.0),(.55,2.7)],Z,20)
    for a in(0,pi/2):
        c,q=cos(a),sin(a);o=[(-2.7,-.55),(2.7,-.55),(2.7,.55),(-2.7,.55)]
        prism('rubber',[(x*c-y*q,x*q+y*c) for x,y in o],4.5,4.75,'z')
    turn('zinc',(0,0,-14),[(0,.6),(4,2.2),(14,2.2)],Z,12)
    for i in range(6):ring('zinc',(0,0,-10+i*1.6),Z,.7,2.7,2,12)
def nut186():
    turn('zinc',(0,0,0),[(0,10.6),(1.2,10.8),(2.2,8.4)],Z,28)
    turn('zinc',(0,0,2.2),[(0,8.6),(5.4,8.6),(6.4,7.2)],Z,6)
    turn('phosphate',(0,0,-2.5),[(0,3.6),(13.6,3.6),(14.6,2.8)],Z,16)
    for i in range(4):ring('steel807',(0,0,9+i*1.05),Z,.5,3.9,3.2,16)
def plate(mat,o,h,a,b):
    """Flat bar with a real hole. Both outlines need the same point count."""
    loft(mat,[[V((*p,z)) for p in row] for row,z in((o,a),(o,b),(h,b),(h,a))],wrap=True)
def base186():
    for s in(-1,1):
        r=(11,11,.2,.2) if s>0 else (.2,.2,11,11);a,b=(22,58) if s>0 else (-14,22)
        o=[p for i,(cx,cy) in enumerate(((12-r[0],b-r[0]),(-12+r[1],b-r[1]),(-12+r[2],a+r[2]),(12-r[3],a+r[3]))) for p in arc(cx,cy,r[i],i*90,i*90+90,5)]
        plate('chrome',o,rrect(0,22+s*22,6,6,2.9,5),-1,2)
def foot186():
    for s in(-1,1):
        # two halves that meet square in the middle
        r=(8,.2,.2,8) if s>0 else (.2,8,8,.2);a,b=(26,66) if s>0 else (-14,26)
        o=[p for i,(cx,cy) in enumerate(((b-r[0],12-r[0]),(a+r[1],12-r[1]),(a+r[2],-12+r[2]),(b-r[3],-12+r[3]))) for p in arc(cx,cy,r[i],i*90,i*90+90,5)]
        plate('dark',o,rrect(26+s*26,0,6,6,2.9,5),-1.8,0)
    for x in(0,52):ring('zinc',(x,0,0),Z,.25,8.8,3,24)
FACES='oil water temp boost afr volt fuel trans'.split()
def merge(key,native,at=None):
    """Shop copy of a finished native mesh, turned into the car frame."""
    r=ET.parse(ROAD/(native+'.dae')).getroot();ns={'c':r.tag[1:].split('}')[0]};ids={x.get('id'):x for x in r.iter() if x.get('id')}
    for g in r.findall('.//c:geometry',ns):
        for t in g.findall('.//c:triangles',ns)+g.findall('.//c:polylist',ns):
            ins=t.findall('c:input',ns);v=next(i for i in ins if i.get('semantic')=='VERTEX');n=max(int(i.get('offset')) for i in ins)+1
            src=ids[ids[v.get('source')[1:]].find('c:input',ns).get('source')[1:]].find('c:float_array',ns)
            P=np.array(src.text.split(),float).reshape(-1,3);I=np.array(t.find('c:p',ns).text.split(),int).reshape(-1,n)[:,int(v.get('offset'))].reshape(-1,3)
            m=t.get('material') or '';name=re.sub('^(sg4|stg6?)_','',re.sub('_mat$','',m))
            cache={}
            def vert(i):
                q=tuple(np.round(P[i]*1000,4))
                if q not in cache:
                    p=V((-q[0],-q[1],q[2]))
                    if at:
                        # resting on zero, shortened to stay inside the bezel
                        x,z=p.x*.7,p.z*.7;p=V((x*cos(tau/3)-z*sin(tau/3)-at[0]*1000,p.y-at[1]*1000,x*sin(tau/3)+z*cos(tau/3)+at[2]*1000))
                    cache[q]=bm.verts.new(p)
                return cache[q]
            for a,b,c in I:
                f=[vert(a),vert(b),vert(c)]
                if len(set(f))<3:continue
                try:face(name,f)
                except ValueError:pass
CX,TOP,LOW=-6,1015,657
def gauges186():
    for i,k in enumerate(FACES):
        # needles turn about their own origin on the dash, so stand them back on their dials
        merge(k,'stg6_face'+k);merge(k,'stg6_tick'+k,(.006+(.5-(i%4)/3)*.238,-.226 if i<4 else -.099,.968 if i<4 else .694))
    # loom between the pods, taped where it leaves each one
    for x in(-52,40):
        tube('rubber',[(CX+x,281,955),(CX+x,300,900),(CX+x*.4,268,800),(CX+x*.6,190,735),(CX+x,153,705)],5.5,12,3)
    for v in bm.verts:v.co-=V((CX,205,LOW))
W=900
def sweep(x):t=abs(x)/W;return -(t**3.2)*150-(t**14)*34
def bumper():
    """Outline runs around a hollow 4 mm shell: rounded face out, open back."""
    n=48;rows=[]
    outer=[(-34,9),(6,7),(38,13),(55,30),(61,58),(57,63),(57,113),(61,118),(55,146),(38,166),(6,174),(-34,170)]
    inner=[(-34,13),(5,11.5),(35,17),(50.5,32),(56,59),(52,64),(52,112),(56,117),(50.5,144),(35,162),(5,169.5),(-34,166)]
    loop=outer+inner[::-1]
    for i in range(n+1):
        a=-1+2*i/n;x=W*sin(a*pi/2)*.35+W*a*.65;t=abs(x)/W
        flat=1-.42*max(0,(t-.72)/.28)**2.2;deep=1-.75*max(0,(t-.86)/.14)**3
        rows.append([V((x,sweep(x)+d*deep,88+(z-88)*flat)) for d,z in loop])
    loft('dark',rows)
    # carriage bolt heads through the face, two to a bracket
    for sx in(-1,1):
        x=sx*493;y=sweep(x)
        for z in(46,130):
            turn('nickel',(x,y+56,z),[(0,10),(2,9.6),(4.5,7.6),(6.2,4),(6.6,1.2)],YV,20)
        # bracket: foot with a slotted hole, web up the back of the shell
        plate('alloy',rrect(x,-62,74,120,10,5),rrect(x,-95,11.5,17,5.7,5),0,6)
        prism('alloy',[(x+a,c) for a,c in rrect(0,88,74,108,8,5)],y+44,y+50,'y',.8)
        for e in(-31,31):
            o=[(-88,6),(y+44,6),(y+44,140),(y+30,140)]
            prism('alloy',o,x+e-2.5,x+e+2.5,'x',.6)
        for z in(46,130):hexbolt((x,y+44,z),V((0,-1,0)),13,7,'nickel')
def lampback186(s):
    """Back of a tail lamp: pressed pan with three twist-in sockets, studs and pigtails.
    Lies on the slanted back of the game's own lamp, inside its outline."""
    # x grows outward here, both sides share the drawing
    def at(x,z,h):
        n=V((-s*-.165*-1,1,-.35)).normalized();return V((s*x,-2397+.165*(x-757)+.35*(z-679),z))+n*h,n
    rim=[(842,676),(841,628),(824,606),(760,588),(676,586),(671,592),(671,766),(676,771),(815,771),(840,757)]
    c=(757,679)
    def ringrow(k,h):return [at(c[0]+(x-c[0])*k,c[1]+(z-c[1])*k,h)[0] for x,z in rim]
    loft('ash',[ringrow(1,.5),ringrow(1,3.5),ringrow(.95,5),ringrow(.86,5),ringrow(.83,2.2),ringrow(.02,2.2)])
    for i,(x,z) in enumerate(((757,730),(757,675),(757,622))):
        p,n=at(x,z,2.2)
        turn('ash',p,[(0,19),(2.2,18.6),(2.8,16.6),(2.8,14.6)],n,28)
        turn('zinc',p,[(0,14.2),(4.5,14.2),(5.2,12.6),(11,12.2),(11.6,11)],n,24)
        turn('dark',p+n*11.4,[(0,10.6),(3.2,10.2),(4,8.6)],n,20)
        side=n.cross(Z).normalized();up=side.cross(n)
        for k in range(3):   # twist lugs
            a=tau*k/3+.5;q=p+(side*cos(a)+up*sin(a))*14.6+n*3.4
            turn('zinc',q,[(0,3),(1.4,3),(1.8,2.2)],n,10)
        for k,m in enumerate(('red','rubber')):
            b=p+side*(4*(2*k-1))+n*14.6;d=side*s*(1 if side.x*s<0 else -1)
            e=at(700,z+4-8*k,6)[0]
            tube(m,[b,b+n*2.2+(e-b)*.18,b*.45+e*.55+n*1.5,e],1.5,8,3)
        p=at(692,z,2.4)[0];turn('dark',p,[(0,9.5),(7,9.5),(8,8.4)],n,4)
    for x,z in((822,744),(826,640),(694,600),(694,752)):
        p,n=at(x,z,4);turn('zinc',p,[(0,5.4),(1,5.4),(1.6,3),(13,3),(13.8,2.2)],n,14)
def doorback186(s):
    """Hardboard behind a door trim panel, with its spring clips and handle holes."""
    line=[(-681,757),(-385,757),(-250,759),(-100,762),(50,765),(120,766),(180,769),(250,773),(300,776),(350,780),(392,784)]
    def X(y):
        for (a,p),(b,q) in zip(line,line[1:]):
            if y<=b:return p+(q-p)*max(0,(y-a)/(b-a))
        return line[-1][1]
    ys=[-674,-560,-430,-300,-170,-40,90,190,270,330,372,390];rows=[]
    for y in ys:
        e=min(y+681,398-y);lo=354+max(0,14-e)*.8;hi=858-max(0,14-e)*.8;x=X(y)+1
        rows.append([V((s*x,y,lo)),V((s*(x+3),y,lo)),V((s*(x+3),y,hi)),V((s*x,y,hi))])
    loft('board186',rows[::-1])
    N=V((s,0,0))
    def clip(y,z,flat):
        p=V((s*(X(y)+4.2),y,z));prism('rubber',rrect(y,z,24 if flat else 13,13 if flat else 24,6,5),p.x-.3,p.x+.35,'x')
        turn('zinc',p,[(0,5.6),(1,5.6),(1.6,3.4),(6,3.2),(9.5,4.6),(14,1.4)],N,14)
    for y in(-600,-380,-150,80,300):clip(y,838,True)
    for y in(-600,-380,-150,80,300):clip(y,378,True)
    for z in(520,710):clip(-655,z,False);clip(362,z,False)
    # window crank and latch come through here, with the screws of the armrest
    for y,z,r in((180,640,26),(300,690,17)):
        turn('rubber',(s*(X(y)+5.4),y,z),[(0,r),(.6,r)],N,28);ring('zinc',(s*(X(y)+4),y,z),N,2.6,r+3,r-.5,28)
    prism('ash',rrect(-190,600,300,34,6,4),s*(X(-190)+4),s*(X(-190)+7),'x',.6)
    for y in(-300,-80):turn('zinc',(s*(X(-190)+7),y,600),[(0,7),(3,7),(3.6,5)],N,6)
def dashback186():
    """Firewall side of the dash: the pressed carrier, its brace, gauge cans and loom."""
    y=452
    prism('ash',[(-640,706),(640,706),(652,720),(652,884),(636,900),(-636,900),(-652,884),(-652,720)],y,y+2.5,'y',.6)
    for a,b in((-610,-250),(-190,190),(250,610)):
        prism('ash',rrect((a+b)/2,803,b-a,130,18,6),y+2,y+7,'y',2)
    for x in(-490,-370):
        turn('zinc',(x,y+6,806),[(0,50),(34,50),(38,46)],YV,32)
        turn('dark',(x,y+43,806),[(0,12),(6,11),(8,7)],YV,18)
    for x,z in((-575,806),(-292,806)):turn('zinc',(x,y+6,z),[(0,24),(24,24),(27,21)],YV,24)
    tube('dark',[(-600,y+22,742),(-420,y+30,744),(-150,y+24,752),(60,y+26,770),(330,y+20,760),(600,y+16,752)],8,14,4)
    for x in(-560,-480,-370,-292):tube('rubber',[(x,y+26,743),(x+4,y+40,762),(x,y+38,790)],3.2,8,3)
    for x in(-520,-240,40,300,560):
        ring('zinc',(x,y+22,747 if x<-100 else 762),V((1,0,0)),8,12,9,14)
    prism('dark',rrect(360,808,150,84,10,5),y+6,y+30,'y',3)
    for x in(-630,630):
        for z in(730,875):hexbolt((x,y+2.5,z),V((0,1,0)),11,6,'zinc')
def mirrored(f):
    f(1)
    for v in bm.verts:v.co.x*=-1
    bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
def place(kind):
    global bm
    for v in bm.verts:
        c=v.co
        v.co=V((-c.x,-2185-c.y,339+c.z)) if kind=='F' else V((c.x,2623+c.y,355+c.z))
def out(k,f,after=None):
    if want and k not in want:return
    fresh();f()
    if after:after()
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces)) if k.startswith('coach120') or 'back186' in k else None
    export(k,False,True)
out('screw186',screw186);out('foot186',foot186);out('nut186',nut186);out('base186',base186);
for side,s in(('L',-1),('R',1)):
    out('lampback186'+side,lambda s=s:lampback186(1) if s>0 else mirrored(lampback186));out('doorback186'+side,lambda s=s:doorback186(1) if s>0 else mirrored(doorback186))
out('dashback186',dashback186);out('gauges186',gauges186);out('coach120blade3',bumper)
for side in'FR':
    k='coach120race'+side;out(k,bumper,lambda s=side:place(s))
    if not want or k in want:(ROAD/f'stg120_{k}.dae').write_text((SHOP/f'stg_{k}.dae').read_text(encoding='utf8').replace('stg_phosphate','stg_ash').replace('stg_phosphate','stg_ash').replace('stg_phosphate','stg_ash').replace('stg_','stg120_'),encoding='utf8')
