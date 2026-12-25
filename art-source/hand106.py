"""First-person right-hand props. In millimetres, Z along handle, Y away from eye."""
from pathlib import Path
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
import json
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')])
def shaft(k,r,a,b,x=0,y=0):
    L(k,x,y,[(0,a),(r*.89,a),(r,a+1),(r,b-1),(r*.89,b),(0,b)],24)
def edge(k,xy,w):
    # Convex plates in XZ, with a rolled outer edge.
    xy=np.array(xy,dtype=float)
    if sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(xy,np.roll(xy,-1,axis=0)))<0:xy=xy[::-1]
    mid=xy.mean(axis=0)
    def ring(t,y):return [np.array([x,y,z])*.001 for x,z in mid+(xy-mid)*t]
    a,b,c,d=ring(.92,-w),ring(1,-w+.72),ring(1,w-.72),ring(.92,w)
    for i in range(len(a)):
        for u,v in [(a,b),(b,c),(c,d)]:
            tri(k,u[i-1],v[i-1],u[i]);tri(k,u[i],v[i-1],v[i])
        if i>1:tri(k,a[0],a[i-1],a[i]);tri(k,d[0],d[i],d[i-1])
def glove(r=9):
    # Four fingers curled over the front of the grip, thumb crossing them.
    for j in range(4):
        z=16-j*17
        T('epdm',8.9,[(13,r-2,z-5),(3,r+5,z),(-r-6,5,z),(-r-7,-r,z),(1,-r-6,z-2),(11,-r,z-5)],12,2)
    T("rubber",20,[(16,7,14),(19,7,-18),(36,7,-51),(64,9,-95)],16,2)
    T("epdm",14,[(22,2,-7),(21,-r-9,4),(11,-r-13,18),(-4,-r-9,27)],16,2)
    T("phosphate",1,[(25,-r-21,4),(13,-r-26,18),(-3,-r-23,28)],8,2)
    T("oxide",2,[(30,-r-16,3),(23,-r-19,11),(17,-r-21,17)],8,2)
def finish(key,r=9):
    glove(r)
    save('held106'+key)
# Offset open jaw, inset flanks, forged handle and stamped witness bands.
edge('zinc',[(-7,-64),(7,-64),(6,101),(9,110),(-7,110),(-6,99)],3.7)
box('steel807',0,-.0037,.037,.008,.00045,.054)
for x in [-5,5]:pin('chrome',.72,(x,-3.6,25),(x,-3.6,92))
for z in (68,71,89):box('phosphate',0,-.0038,z*.001,.008,.0005,.001)
# Recessed maker's mark, shared by the SAE set
for z in (76,80,84):T('phosphate',.53,[(-2,-4,z),(0,-4,z+1),(2,-4,z)],7)
edge('zinc',[(-12,106),(-6,99),(5,98),(13,104),(12,110),(-5,115)],4)
edge('zinc',[(-5,114),(-12,106),(-16,116),(-14,129),(-11,131)],4)
edge('zinc',[(7,109),(13,104),(17,113),(14,121),(8,127),(5,127)],4)
finish("combo")
for name in ("ratchet","torque","cordless"):
    power=name=="cordless"
    h={"ratchet":119,"torque":157,"cordless":132}[name]
    shaft('steel807',9,-75,h-9)
    shaft('epdm',14,-64,43)
    for z in range(-35,41,6):C('phosphate',14.5,z,z+2)
    C('ember',14.5,38,42)
    if power:
        shaft("red",22,33,90)
        for z in range(63,84,5):C('phosphate',22.3,z,z+2)
        box("rubber",0,-.022,.040,.023,.007,.014)
    elif name=="torque":
        shaft('zinc',11,44,125)
        for j in range(14):box('phosphate',-.002,-.011,.048+.004*j,.009 if j%2 else .014,.001,.001)
    edge('steel807',[(-9,h-20),(9,h-20),(16,h-2),(-16,h-2)],9)
    pin('zinc',16,(0,-10,h),(0,10,h),24)
    pin('phosphate',12,(0,-11,h),(0,-10,h),24)
    pin('chrome',5,(0,-13,h),(0,-11,h),16)
    pin('steel807',9,(0,10,h),(0,39,h),16)
    pin('red',3,(-3,-13,h-8),(6,-13,h-13))
    finish(name,14)
for name in ('phillips','flat'):
    shaft('rubber',14,-50,46)
    shaft('ember' if name=='phillips' else 'blue',15,38,47)
    shaft('zinc',3.6,46,133)
    if name=='flat':edge('steel807',[(-3,130),(3,130),(5,143),(-5,143)],1)
    else:
        for a,b in [(.007,.002),(.002,.007)]:box('phosphate',0,0,.131,a,b,.008)
        L('steel807',0,0,[(3,139),(0,143)],8)
    finish(name,14)
pin('epdm',10,(-56,0,30),(56,0,30))
shaft('zinc',5,-48,135)
shaft('steel807',11,104,147)
C('zinc',11.5,136,140)
finish('spark')
shaft('rubber',17,-50,72)
pin('red',35,(0,-26,78),(0,48,78),24)
pin('epdm',33,(0,-33,78),(0,-26,78),20)
pin('steel807',24,(0,48,78),(0,83,78),20)
pin('zinc',13,(0,83,78),(0,110,78),12)
for i in range(4):box('phosphate',0,-.034,.062+i*.008,.035,.003,.004)
finish('impact',17)

