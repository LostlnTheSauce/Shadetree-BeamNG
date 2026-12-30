"""Engine bolts, 1.8.6. Fasteners that were cast into the part come off it, the
faces they clamp get real holes, and the pump, pickup and cap get what holds them.
What each follows in real life: docs/RealParts186-engine.md.
Millimetres, every part in its own old frame. Starts from the meshes of 1.8.5.
../render143/runtime/python.exe engine186.py          safe to run again
Then: cond180_engine.py camgear oilPump oilPumpOpen513 pickup / cond180_front.py pulleys
      cond180_elec.py auxPulley auxRace               for the worn shapes"""
import re,subprocess
exec(open('kit160.py').read())
BASE='b93ca352'
def old(key):
    s=subprocess.run(['git','show',f'{BASE}:mod/art/shapes/shadetree_grant/stg_{key}.dae'],capture_output=True,text=True,check=True).stdout
    f=[np.array(b.split(),float).reshape(-1,3) for b in re.findall(r'<float_array id="\w+"[^>]*>([^<]*)<',s)];out=[]
    for m,b in re.findall(r'<triangles material="([^"]+)".*?<p>([^<]*)</p>',s,re.S):
        i=np.array(b.split(),int).reshape(-1,3,2);v=f[0][i[:,:,0]]*1000
        if key=='camgear' and m=='stg_chrome':v[abs(v[...,1]-4)<.01]-=(0,.2,0)   # shared a plane with the hub
        out.append((m[4:],v,f[1][i[:,:,1]]))
    return out
def without(parts,drop):
    """Leave out the closed pieces drop(centre,size,materials) names."""
    P=np.concatenate([p for _,p,_ in parts]);ids={};up=[]
    def top(a):
        while up[a]!=a:up[a]=up[up[a]];a=up[a]
        return a
    tri=[]
    for t in np.round(P,3):
        v=[]
        for q in t:
            q=tuple(q)
            if q not in ids:ids[q]=len(up);up.append(len(up))
            v.append(ids[q])
        for a in v[1:]:up[top(a)]=top(v[0])
        tri.append(v[0])
    r=np.array([top(a) for a in tri]);M=np.concatenate([[m]*len(p) for m,p,_ in parts]);gone=np.zeros(len(P),bool);n=0
    for k in np.unique(r):
        s=r==k;q=P[s].reshape(-1,3);lo,hi=q.min(0),q.max(0)
        if drop((lo+hi)/2,hi-lo,set(M[s])):gone|=s;n+=1
    out=[];at=0
    for m,p,nn in parts:
        g=~gone[at:at+len(p)];at+=len(p)
        if g.any():out.append((m,p[g],nn[g]))
    return out,n
def fresh():
    global bm
    if not bm.is_valid:bm=bmesh.new()
    materials[:]=[]
XV=V((1,0,0));YV=V((0,1,0));DN=V((0,0,-1))
def finish(key,drop=None,want=0):
    parts=[]
    if drop:
        parts,n=without(old(key),drop)
        if n!=want:print('DROPPED',key,n,'expected',want)
    export(key,False,True,keep(parts) if parts else None);fresh()
def bolt(key,af,h,washer,thick,shank,length):
    """Head up +Z, washer face on z 0, threads below."""
    turn('steel807',(0,0,0),[(0,washer),(thick*.8,washer),(thick,washer*.95)],Z,24)
    hexbolt((0,0,thick),Z,af,h,'zinc',False)
    rows=[(0,shank)];z=-1.5
    while z>-length+2:rows+=[(z,shank),(z-.55,shank*.9),(z-1.1,shank)];z-=1.7
    turn('steel807',(0,0,0),rows+[(-length+.4,shank*.9),(-length,shank*.7)],Z,14);finish(key)
CIRCLE=[(30*cos(a),30*sin(a)) for a in(pi/2,pi/2+tau/3,pi/2+2*tau/3)]   # pulley to damper, both frames
def damper():
    # Bolt face for the crank pulley: three tapped holes and a bore for the crank bolt.
    # .15 proud of the old hub face, two faces in one plane flicker.
    turn('steel807',(0,43.15,0),[(0,40),(9.8,40),(11,38.8)],YV,48)
    ring('steel807',(0,54.05,0),YV,.5,19.5,12,36);pin('dark',(0,53.95,0),(0,54.3,0),12.2,28)
    for x,z in CIRCLE:ring('satin111',(x,54.05,z),YV,.35,6.2,4.3,20);pin('dark',(x,53.95,z),(x,54.25,z),4.4,16)
    finish('balancer',lambda c,s,m:hypot(c[0],c[2])<50 and c[1]>43.2 and max(s[0],s[2])<40,26)
def crankpulley(key,skin):
    # One turned hub: register, bolting flange through the web and a slim snout.
    turn(skin,(0,0,0),[(-30,15),(-30,37),(-28,39),(-20.5,39),(-18.5,37.5),(-17.4,31),(-13.4,31),(-12.6,30),(-12.6,18.5),(-10,17),(10,16),(12,15)],YV,52)
    pin('steel807',(0,11.9,0),(0,13.2,0),14.4,32);hexbolt((0,13.2,0),YV,19.6,7,'zinc',False)
    for x,z in CIRCLE:
        ring('steel807',(x,-13.2,z),YV,2.2,10,4.8,22);pin('dark',(x,-13,z),(x,-11.9,z),4.9,16)
    finish(key,lambda c,s,m:abs(c[1]+5)<1 and s[1]>45,1)
def camgear():
    for a in(-pi/2,pi/6,5*pi/6):
        x,z=21*cos(a),21*sin(a);ring('steel807',(x,7.9,z),YV,.25,6.6,4.2,18);pin('dark',(x,7.8,z),(x,8.08,z),4.3,14)
    finish('camgear',lambda c,s,m:m=={'zinc'} and abs(hypot(c[0],c[2])-21)<1,3)
def ears(key):
    # Two ears under the rear main cap, bolts up through them from below.
    def solid():
        for s in(-1,1):
            pin('x',(s*40,43.4,31.5),(s*40,43.4,43.2),10.6,30)
            prism('x',[(s*17,33.5),(s*40,33.2),(s*40,53.6),(s*17,53)][::s],31.5,43.2,'z',.6)
            prism('x',[(s*15,14),(s*31,16),(s*37,32),(s*37,34),(s*15,40)][::s],39,48,'y',.6)
    def bores():
        for s in(-1,1):pin('x',(s*40,43.4,20),(s*40,43.4,60),5.3,24)
    casting('iron111',solid,bores,1.1,3,2600)
    for s in(-1,1):
        ring('steel807',(s*40,43.4,42.9),Z,.6,10,5.3,26);ring('steel807',(s*40,43.4,31.9),DN,.6,10,5.3,26)
    finish(key,lambda c,s,m:False,0)
def pickup():
    # Stay from the tube up to the second main cap, foot flat under the cap.
    prism('phosphate',[(43,72.6),(43,69.4),(23.5,69.4),(10.4,-5),(7.2,-4),(20.4,72.6)],-83,-63,'y',.3)
    ring('steel807',(31.5,-73,69.5),DN,.4,8.6,4.3,20);pin('dark',(31.5,-73,72.5),(31.5,-73,72.8),4.2,16);pin('dark',(31.5,-73,69.6),(31.5,-73,69.1),4.2,16)
    ring('phosphate',(0,-80,-4),YV,14,11.6,8.6,30)
    finish('pickup',lambda c,s,m:False,0)
def latch():
    """Spring clip over the foot of the cap. Hinge at the origin, +X away from the cap."""
    T=.85;c=[(0,0),(3.6,6),(4.6,16),(4.4,27),(3.6,33.4),(1.6,36),(-2,36.2),(-4.4,34.2)]
    mid=path([V((x,0,z)) for x,z in c],2);L=[]
    for i,q in enumerate(mid):
        d=(mid[min(i+1,len(mid)-1)]-mid[max(i-1,0)]).normalized();n=V((d.z,0,-d.x));w=5.2-1.6*min(1,max(0,(q.z-20)/17))
        L.append([q+n*T+YV*w,q+n*T-YV*w,q-n*T-YV*w,q-n*T+YV*w])
    loft('zinc',L)
    pin('steel807',(0,-7.6,0),(0,7.6,0),1.7,14)
    # lip where the screwdriver goes under
    prism('zinc',[(4,17.4),(9.6,20.6),(9,21.9),(4,19.6)],-4.2,4.2,'y',.2);pin('zinc',(9.3,-4.2,21.3),(9.3,4.2,21.3),1.1,10)
    finish('capLatch186')
def posts():
    """What the clips hinge on: two eared lugs on the distributor bowl, in the frame of the cap."""
    for s in(-1,1):
        for x in(-6.9,6.9):prism('alloy',[(s*30,-26.5),(s*53.5,-23.4),(s*56.4,-21.6),(s*56.4,-19.4),(s*54,-17.8),(s*46,-18.2),(s*30,-21.5)][::s],x-1.2,x+1.2,'x',.25)
        prism('alloy',[(s*29,-27),(s*36,-26.4),(s*36,-21.6),(s*29,-21)][::s],-8,8,'x',.4)
    finish('capPosts186')
def collar():finish('collar180',lambda c,s,m:abs(abs(c[0])-41.1)<1 and s[1]<6 and abs(c[2]+26.5)<1,2)
fresh()
if __name__=='__main__':
    bolt('camBolt186',12.7,6.6,8.6,1.8,3.9,15)
    bolt('damperBolt186',19.2,9.5,17.5,3.6,7,42)
    bolt('pumpBolt186',15.9,8.6,11,2,4.9,27)
    damper();crankpulley('auxPulley','phosphate');crankpulley('auxRace','alloy');camgear()
    for k in('oilPump','oilPumpOpen513','oilPumpWorn513','oilPumpOpenWorn513','oilPumpOpen513Used080'):ears(k)
    pickup();latch();posts();collar()
