"""353 hardware and routing. Millimetres relative to the carb pad.
Run after assembly generators and before bounds1000.py. See docs/Art111.md.
"""
from pathlib import Path
import json
import math
from xml.etree import ElementTree as ET
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
util=Path('underhood807.py').read_text()
exec(util[util.index('def B('):util.index('def hexhead')])

def finish(name,color,metal,rough):
    m='stg_'+name
    materials[m]={'name':m,'mapTo':m,'class':'Material','version':1.5,
        'Stages':[dict(baseColorFactor=[*color,1],metallicFactor=metal,roughnessFactor=rough)]}
for i in range(1,7):
    c=materials['stg_paint'+str(i)]['Stages'][0]['baseColorFactor'][:3]
    finish(f'lead111_{i}',[v*.7+.009 for v in c],.02,.54)
finish('aluminium111',[.382,.390,.389],.43,.66)
finish('iron111',[.155,.151,.144],.23,.74)
finish('satin111',[.493,.501,.489],.74,.31)
(out/'main.materials.json').write_text(json.dumps(materials,indent=2))

# Split-channel wire comb. Leads slide through the spring jaws.
def clip(count,x,y,z):
    half=(count-1)*6.5
    cast('epdm',x,y,z-10,half*2+15,13,7,2)
    B('steel807',x,y,z-10.4,half*2+11,8,1)
    for i in range(count):
        cx=x-half+13*i
        def point(a,r,t):
            return np.array([cx+r*cos(a),y+t,z+r*sin(a)])*.001
        for a,b in zip(np.linspace(2.2,7.22,15),np.linspace(2.2,7.22,15)[1:]):
            for r,t,rr,u in [(4.3,-6,6.4,-6),(6.4,-6,6.4,6),(6.4,6,4.3,6),(4.3,6,4.3,-6)]:
                p,q,d,e=point(a,r,t),point(b,r,t),point(b,rr,u),point(a,rr,u)
                tri('phosphate',p,d,q);tri('phosphate',p,e,d)
        for a in (2.2,7.22):
            pin('epdm',1.25,point(a,5.3,-6)*1000,point(a,5.3,6)*1000,8)
for count in (3,4):
    clip(count,0,0,0)
    save(f'loomClip111_{count}')

def capboot(x,y,z):
    L('epdm',x,y,[(7,z-8),(10,z-8),(10,z-3),(9,z-2),(9,z+6),(7,z+10),(6,z+16),(0,z+16)],12)
    C('phosphate',9.5,z+1,z+3,x,y,12)
    C('epdm',6.9,z+11,z+13,x,y,12)
capboot(0,0,0)
save('tower111')
for i in range(1,7):
    color=f'lead111_{i}'
    # Small overlap closes the seams between individually articulated wire segments.
    pin(color,4.35,(0,-18,0),(0,1018,0),10)
    save(f'leadP{i}')

def bezier(a,b,c,d,n):
    return [a*(1-t)**3+3*b*t*(1-t)**2+3*c*t*t*(1-t)+d*t**3 for t in np.linspace(0.,1.,n+1)]
def route(side,j):
    # Same three anchor stations as spark.lua. The first wire peels off
    # behind the last three, then each exits the loom above its own plug.
    y=(j-1.5)*137
    k=j+(4 if side>0 else 0)
    a=np.array([40*cos(k*pi/4),-315+40*sin(k*pi/4),49])
    mid=np.array([side*(302+j*9),-332-j*12,33+j*10])
    x=side*(380+j*13)
    comb=np.array([x,-265,-62])
    start=np.array([x,y-37,-62])
    tip=np.array([side*360,y,-179])
    path=bezier(a+[0,0,12],a+[0,0,90],np.array([side*205,-351-j*12,84+j*10]),mid,8)
    path+=bezier(mid,mid+[side*54,8,-26],comb+[0,-55,3],comb,7)[1:]
    path+=bezier(start,start+[0,45,-15],tip+[side*40,0,20],tip,7)
    return a,path
for i in range(1,7):
    for side in (-1,1):
        clip(4,side*399.5,-265,-62)
        clip(3,side*406,-138,-62)
        for j in range(4):
            a,path=route(side,j)
            capboot(*a)
            y=path[-1][1]
            T(f'lead111_{i}',4.35,path+[(side*347,y,-185)],8)
            pin('epdm',9,(side*350,y,-185),(side*254,y,-200))
            pin('phosphate',10,(side*320,y,-190),(side*326,y,-189))
    save(f'loomP{i}')

# The whole steel rod pivots at the same rear eye as before. Both spring
# hooks land on holes in the linkage, even when it swings off the carb.
pin('steel807',4.7,(0,0,-9),(0,0,10))
C('zinc',7.7,6,8)
T('plated',1.55,[(-1,-11,9),(6,-6,9),(6,6,9),(0,10,9),(-5,6,9),(-2,-9,9)])
cast('dichromate',14,0,-6,42,15,7,3)
C('steel807',8.5,0,3)
C('zinc',6.6,3,5.5)
C('patina',2.8,10,10.6)
T('steel807',4,[(27,0,-2),(43,0,-2),(61,-21,-3),(63,-89,-5),(64,-162,-14),(66,-214,-17),(66,-228,-64)],12,2)
pin('phosphate',6.4,(66,-219,-30),(66,-228,-63))
pin('steel807',7,(66,-224,-48),(66,-228,-64),8)
pin('zinc',5.5,(62,-39,-4),(62,-70,-5))
for j in range(2):
    y=-40-29*j
    pin('plated',7,(62,y+2,-4-j),(62,y-3,-4-j),6)
# Rolled tab, punched anchor and slotted rear clevis
for y,z in [(0,-3),(-161,-14)]:
    if y:
        cast('dichromate',44,y,z-4,46,14,4,2)
        cast('zinc',63,y,z-6,16,19,13,2)
        pin('phosphate',7,(63,y+12,z),(63,y-12,z))
        C('plated',5.4,z+7,z+10,63,y,6)
    cast('zinc',29,y,z-3,5,14,20-z,1.6)
    pin('phosphate',4.9,(25,y,11),(33,y,11))
    pin('steel807',3.3,(24,y,11),(34,y,11))
    pin('plated',2.1,(23,y,11),(35,y,11))
# Fine close-wound extension spring alongside pull rod
T('satin111',1.28,[(29,-36,16.6),(29,0,16.6),(29,5,15),(29,6,11),(29,4,6),(29,-1,5.5),(29,-4.5,8)],8,1)
coil=[(29+5.6*sin(t),-36-87*t/(64*pi),11+5.6*cos(t)) for t in np.linspace(0,64*pi,32*10+1)]
T('satin111',1.2,coil,7)
T('satin111',1.28,[(29,-123,16.6),(29,-161,16.6),(29,-166,15),(29,-167,11),(29,-165,6),(29,-160,5.5),(29,-156,8)],8,1)
save('clip105')

def collar(mat,p,d,r,a,b,sides=20):
    T(mat,r,[p+a*d,p+b*d],sides)
def clamp(p,d):
    # Screw faces up or outboard. Rolled lips frame the slotted steel strip.
    side=np.cross(d,[0,0,1.])
    side=side/np.linalg.norm(side)
    up=np.cross(side,d)
    for a,b,r,k in [(0,5,20.3,'epdm'),(8,22,20,'steel807'),(8,9.7,20.6,'zinc'),
                     (20.3,22,20.6,'zinc'),(23,26,19.6,'epdm')]:
        collar(k,p,d,r,a,b,24)
    for a in np.arange(.42,3.9,.16):
        edge=p+(up*cos(a)+side*sin(a))*19.95
        pin('phosphate',.69,edge+11*d,edge+19*d,5)
    hub=p+15*d+21.5*up
    pin('steel807',5.1,hub-11*side,hub+11*side,10)
    pin('zinc',4.1,hub-13*side,hub+13*side,12)
    pin('dichromate',4.9,hub+12*side,hub+17*side,6)
    pin('phosphate',.68,hub+17*side-3*up,hub+17*side+3*up,5)
    pin('satin111',4.4,hub-12*side,hub-11*side)
for key,pts in {
    'upperHose':[(60,290,-112),(60,335,-56),(90,348,-38),(163,368,-34),(222,385,-37),
                 (258,455,-55),(251,557,-110),(250,598,-120),(250,650,-120)],
    'lowerHose':[(-58,350,-240),(-91,383,-260),(-188,397,-305),(-228,446,-418),
                 (-220,510,-452),(-220,620,-450),(-220,650,-450)]}.items():
    path=curve(pts,3)
    T('epdm',19,path,16)
    for line in (path,path[::-1]):
        d=line[1]-line[0]
        clamp(line[0],d/np.linalg.norm(d))
    # Faint raised mold line along top
    T('phosphate',.78,path+np.array([0,0,18.6]),6)
    save('m4'+key)

# Housing stays on the front of the block. The removable water neck
# belongs to the intake so it cannot float when the manifold comes off.
for typ in (1,2):
    metal='aluminium111' if typ==1 else 'satin111'
    T(metal,18,[(0,0,0),(-3,-16,27),(-24,-48,60),(-32,-56,65)],18,2)
    pin('zinc',20,(-22,-45,56),(-28,-52,63),16)
    L(metal,0,0,[(0,-33),(26,-33),(29,-30),(29,-13),(33,-10),(33,-3),(27,4),(0,4)],20)
    C('steel807',33,-7,-4,0,0,18)
    pin(metal,15,(0,0,0),(0,16,19),18)
    save(f'm4thermostat{typ}')

def water_neck(metal):
    for x in (-33,33):
        cast(metal,x*.64,182,51,43,23,8,3)
        C(metal,9,51,59,x,182)
        C('steel807',7,59,60.2,x,182)
        C('zinc',5.8,60.2,66,x,182,6)
    L(metal,0,182,[(0,50),(25,50),(27,51),(27,59),(21,62),(17,65),(0,65)],24)
    T(metal,17,[(0,182,61),(0,182,86),(7,200,85),(27,232,70),(31,236,60)],18,2)
    for x in (-11,11):
        T(metal,3.8,[(x,182,54),(x,199,71),(14+x,220,66),(27+x,230,64)],8,2)
    pin('phosphate',15,(25,229,69),(30,235,62),18)
# Reuse the same bore patterns, mounting heights and stud locations.
source=Path('intake1100.py').read_text()
source=source[source.index('def loop('):]
assert "k='alloy' if bright or dual else 'agedIron'" in source
source=source.replace("k='alloy' if bright or dual else 'agedIron'",
                      "k='satin111' if bright else 'aluminium111' if dual else 'iron111'")
source=source.replace('    save(name)', "    water_neck(k)\n    save(name)")
exec(source)

# Retain current visibility keys and all existing trim. Rewrite only the
# affected vehicle groups with better quantization for small hardware.
bake=Path('native1100.py').read_text()
exec(bake[:bake.index("add('sump'")])
for i in range(1,7):
    add(f'loom{i}',f'loomP{i}')
for i in range(1,3):
    m=f'm4thermostat{i}'
    add(m,m,.060,.290,-.112)
for m in ('m4upperHose','m4lowerHose'):
    add(m,m)
add('line807','fuel',.132,.134,.072)
add('line807','ports')
add('line807','clip105',.166,0,.047)
ns['emit']()

