"""Cast detail on the two end faces of the engine block, 1.6.0. Adds to the 1.5.2 mesh and
leaves every machined seat, bore and bolt where it was. Faces at y +300 and -300. Millimetres."""
exec(open('kit160.py').read())
import subprocess,tempfile
def original(key):
    s=subprocess.run(['git','show','4ca5100:'+(SHOP/f'stg_{key}.dae').as_posix()],capture_output=True,text=True,check=True).stdout
    d=Path(tempfile.mkdtemp());(d/f'stg_{key}.dae').write_text(s);return read(key,d)
def details(paint):
    def rib(s,P,r,flat=.55):
        """Half buried cast rib with run out ends."""
        c=[V((x,s*300,z)) for x,z in P];rows=[]
        for i,p in enumerate(c):
            d=(c[min(i+1,len(c)-1)]-c[max(i-1,0)]).normalized();u=d.cross(Y).normalized();k=.55 if i in(0,len(c)-1) else 1
            rows.append([p+u*(r*k*cos(a)*1.25)+Y*(s*r*k*flat*sin(a)-s*.8) for a in np.linspace(0,pi,9)]+[p-Y*s*4-u*r*k,p-Y*s*4+u*r*k])
        loft(paint,rows)
    def boss(s,x,z,r,h):turn(paint,(x,s*300,z),[(-3,r+5),(0,r+4.4),(h*.35,r+1.4),(h-.8,r),(h,r-1),(h,.1)],Y*s,28)
    def plug(s,x,z,r,h=3.4,cup=False):
        boss(s,x,z,r+3.4,h);n=Y*s;p=V((x,s*(300+h),z))
        turn('satin111',p,[(-.2,r+1.8),(.35,r+1.6),(.35,r)],n,28,True)
        if cup:turn('zinc',p,[(.5,r),(.7,r-.8),(-1.6,r-2.4),(-2,.1)],n,28)
        else:turn('phosphate',p,[(.3,r),(1.4,r-.5),(1.4,r*.55),(-1,r*.5),(-1,.1)],n,24)
    for s in (1,-1):
        for q in (1,-1):
            # flange that carries the deck, and the skirt edge
            if s<0:rib(s,[(q*x,z) for x,z in ((98,-164),(132,-200),(166,-239),(190,-267))],6)
            rib(s,[(q*x,z) for x,z in ((188,-282),(166,-303),(146,-322),(134,-334))],5)
            rib(s,[(q*x,z) for x,z in ((128,-352),(128,-390),(128,-430),(128,-470))],5)
        turn('steel807',(108,s*300,-452),[(-2,5),(7,5),(8.4,4)],Y*s,18);turn('steel807',(-108,s*300,-452),[(-2,5),(7,5),(8.4,4)],Y*s,18)
    # rear: cam plug land, galleries, main cap register, foundry marks
    s=-1
    for q in (1,-1):
        plug(s,q*140,-252,15,3,True);plug(s,q*110,-338,13,3,True)
        rib(s,[(q*x,z) for x,z in ((58,-206),(80,-230),(92,-262),(94,-300))],5);rib(s,[(q*x,z) for x,z in ((76,-352),(90,-330),(94,-306))],5)
        rib(s,[(q*x,z) for x,z in ((58,-408),(80,-430),(98,-462))],5)
    rib(s,[(x,z) for x,z in ((-74,-312),(-40,-292),(0,-285),(40,-292),(74,-312))],5.5)
    pad('satin111',-150,-302,0,.1,.1,.1,.05,.02) if False else None
    label((146,-300.4,-214),-Y,9,'350','alloy') if False else None
    # front: raised pads for the numbers stamped at the plant, right by the deck
    for q in (1,-1):boss(1,q*166,-228,5.4,2.4)
    P=[(118,-176),(150,-206),(143,-213),(111,-183)]
    loft('satin111',[[V((x,y,z)) for x,z in P] for y in (299,301.6)])
    d=V((32,0,-30)).normalized();e=V((d.z,0,-d.x))*-1
    for i,g in enumerate('4017228'):
        c=V((118,301.7,-183.5))+d*(i*4.4)+V((0,0,0))
        for a,b in {'4':((0,3,0,0),(0,0,2,0),(2,3,2,-3)),'0':((0,3,2,3),(2,3,2,-3),(2,-3,0,-3),(0,-3,0,3)),'1':((1,3,1,-3),),'7':((0,3,2,3),(2,3,.6,-3)),'2':((0,3,2,3),(2,3,2,0),(2,0,0,0),(0,0,0,-3),(0,-3,2,-3)),'8':((0,3,2,3),(2,3,2,-3),(2,-3,0,-3),(0,-3,0,3),(0,0,2,0))}[g] and [((t[0],t[1]),(t[2],t[3])) for t in {'4':((0,3,0,0),(0,0,2,0),(2,3,2,-3)),'0':((0,3,2,3),(2,3,2,-3),(2,-3,0,-3),(0,-3,0,3)),'1':((1,3,1,-3),),'7':((0,3,2,3),(2,3,.6,-3)),'2':((0,3,2,3),(2,3,2,0),(2,0,0,0),(0,0,0,-3),(0,-3,2,-3)),'8':((0,3,2,3),(2,3,2,-3),(2,-3,0,-3),(0,-3,0,3),(0,0,2,0))}[g]]:
            pin('dark',c+d*(a[0]*1.3)+V((-d.z,0,d.x))*a[1],c+d*(b[0]*1.3)+V((-d.z,0,d.x))*b[1],.35,4)
for key in sys.argv[1:] or ['longblock']+[f'longblockP{i}' for i in range(1,7)]:
    old=original(key);best=('',0)
    for m,p,n in old:
        a=(p[:,:,1].mean(1)>299)&(p[:,:,1].mean(1)<301)
        if a.sum() and np.ptp(p[a][:,:,0])>best[1]:best=(m,np.ptp(p[a][:,:,0]))
    print(key,best);details(best[0]);export(key,road=False,join=keep(old))
