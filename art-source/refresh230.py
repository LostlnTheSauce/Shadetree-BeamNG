"""Rebuild the Shadetree 353 service parts with the shared material library."""
from pathlib import Path
import math
if "__file__" not in globals():__file__="refresh230.py"
exec(Path('performance500.py').read_text().split('def emit')[0])
materials=json.loads((out/'main.materials.json').read_text())
def pin(mat,a,b,r,n=16):
    pipe(mat,[a,b],r,n)
    for p,v in [(a,np.subtract(a,b)),(b,np.subtract(b,a))]:
        v=v/np.linalg.norm(v)
        u=np.eye(3)[np.argmin(abs(v))]
        u=np.cross(v,u)
        u=u/np.linalg.norm(u)
        w=np.cross(v,u)
        def pt(j):return tuple(np.array(p)+r*(u*cos(j*2*pi/n)+w*sin(j*2*pi/n)))
        for j in range(n):tri(mat,p,pt(j),pt(j+1))
pin('nickel',(-.021,0,0),(.038,0,0),.019,6)
pin('blue',(-.029,0,0),(-.007,0,0),.021,12)
pipe('blue',[(-.025,0,0),(-.055,0,0),(-.071,.021,0),(-.071,.10,-.045)],.009)
save('p5union230')
# The rear hard-line endpoint follows the engine frame while the union
# belongs to the trunk. Scale only the length of this blue flexible section.
cyl('blue',.008,0,1,count=12)
save('p5tail230')
# Opening the valve exposes the stem and turns the witness stripe.
bottle_body()
cyl('brass',.010,.162,.173,-.233,0,12)
for j in range(4):
    z=.156+.003*j
    cyl('nickel',.011,z,z+.001,-.233,0,12)
cyl('red',.034,.171,.185,-.233,0,20)
for i in range(8):
    a=i*pi/4+pi/8
    cyl('oxblood',.006,.171,.185,-.233+.033*cos(a),.033*sin(a),8)
pin('ivory',(-.233,0,.185),(-.209,.010,.185),.002,8)
cyl('nickel',.006,.185,.188,-.233,0,6)
save('p5bottleOpen230')
# Empty cradle stays bolted down when carrying the bottle.
for side in (-1,1):
    x=side*.12
    box("dark",x,0,0,.035,.206,.04)
    for j in (-1,1):cyl("chrome",.006,.04,.047,x,j*.09,6)
    arc=[(x,.089*sin(i*pi/16),.111-.089*cos(i*pi/16)) for i in range(-8,9)]
    pipe('nickel',arc,.009,10)
    for j in (-1,1):pin('nickel',(x,j*.071,.04),(x,j*.071,.059),.008)
save("p5cradle230")
for i in range(1,5):
    cyl('brass',.010,-.009,.009,0,0,6)
    lathe('brass',[(.009,.008),(.008,.014),(.002+i*.00065,.014),(.002+i*.00065,.007)],count=20)
    cyl('oil',.002+i*.00065,.008,.01,count=20)
    for j in range(i):cyl('dark',.0101,-.005+.003*j,-.004+.003*j,0,0,6)
    save('p5insert230_'+str(i))
# Reinforced bell flange follows the upper half of the flywheel.
for s in (-1,1):
    points=[(0,-.144),(.077,-.157),(.152,-.211),(.198,-.285),(.20,-.365)]
    for (x,z),(x1,z1) in zip(points,points[1:]):
        for y,r in [(-.324,.036),(-.351,.020)]:
            pin('agedIron',(s*x,y,z),(s*x1,y,z1),r)
    for x,z in points[1:-1]:
        pin('steel807',(s*x,-.314,z),(s*x,-.369,z),.024)
        pin('zinc',(s*x,-.369,z),(s*x,-.371,z),.018)
save('bell230')
# Angle boot skirt overlaps the insulator almost down to the plug hex.
lathe('rubber',[(.009,-.022),(.013,-.022),(.014,-.020),(.014,.031),(.012,.037),(.006,.038),(0,.038)],count=28)
for h in [-.018,-.014,.025]:cyl('rubber',.0145,h,h+.002,count=28)
cyl('brass',.0145,.027,.031,count=28)
save('boot')
for k in range(1,7):
    (out/f'stg_bootP{k}.dae').write_text((out/'stg_boot.dae').read_text().replace('stg_boot',f'stg_bootP{k}'))
# Stamped pan. Walk the entire cross section from the closed bottom
# up the exterior, across the flange and down inside the open shell.
def loop(w,d,h,r):
    ring=[]
    for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
        for j in range(7):
            a=i*pi/2+j*pi/12
            x,y=sx*(w-r)+r*cos(a),sy*(d-r)+r*sin(a)
            ring.append((x,y,h))
    return ring
def join(a,b,mat):
    for i in range(len(a)):
        tri(mat,a[i-1],a[i],b[i])
        tri(mat,a[i-1],b[i],b[i-1])
def floor(w,d,h,r,inner):
    # Continuous deep pickup well at positive Y, with a sloping step.
    ys=[-d,-.24,-.15,-.06,.035,.055,.090,.11,.18,.24,d]
    for i in range(1,len(ys)):
        def section(y):
            z=h-.059*min(1,max(0,(y-.042)/.063))
            return [(-w,y,z),(w,y,z)]
        a,b=section(ys[i-1]),section(ys[i])
        for f in [(a[0],a[1],b[1]),(a[0],b[1],b[0])]:tri("agedIron" if inner else "dark",*(f if inner else f[::-1]))
    return [(w,y,section(y)[0][2]) for y in ys]+[(-w,y,section(y)[0][2]) for y in ys[::-1]]
for inner in [False,True]:
    ring=floor(.142,.285,-.071 if inner else -.075,0,inner)
    for delta,dz in [(.009,.003),(.016,.010),(.019,.021),(.023,-.014)]:
        nxt=[(math.copysign(.142+delta-(.004 if inner else 0),x),y*(1+delta/.285),z+dz if dz>0 else dz) for x,y,z in ring] if dz<0 else [(math.copysign(.142+delta-(.004 if inner else 0),x),y,z+dz) for x,y,z in ring]
        if inner:join(nxt,ring,'agedIron')
        else:join(ring,nxt,'dark')
        ring=nxt
    corners=[ring[i] for i in (10,11,21,0)]
    # Match the subdivided side edges to the rolled, rounded sealing rail.
    rail=loop(.167 if inner else .171,.311,0 if inner else -.008,.016)
    for i in range(4):
        p=corners[i]
        for j in range(6):
            a,b=rail[i*7+j:i*7+j+2]
            tri('dark',p,a,b) if inner else tri('dark',p,b,a)
        a,b=rail[i*7+6],rail[(i*7+7)%28]
        edge=[p,corners[(i+1)%4]] if not i%2 else ring[11:] if i==1 else ring[:11]
        for l,h in zip(edge,edge[1:]):
            tri('dark',l,h,a) if not inner else tri('dark',l,a,h)
        tri('dark',edge[-1],b,a) if not inner else tri('dark',edge[-1],a,b)
    if inner:join(last,rail,'phosphate')
    else:
        last=rail
        for z in [-.008,0]:
            r=loop(.1925,.325,z,.021)
            join(last,r,'dark')
            last=r
for side in [-1,1]:
    for i in range(8):
        y=-.3+i*.6/7
        lathe('steel807',[(.008,0),(.008,.0006),(.0045,.0006),(.0045,0)],side*.181,y,16)
        cyl('oil',.0045,0,.0001,side*.181,y,16)
    box('steel807',side*.11,.174,-.056,.087,.232,.003)
    box('agedIron',side*.07,.174,-.071,.003,.232,.016)
    for i in range(5):
        y=.12+i*.038
        pipe('dark',[(side*.165,y,-.028),(side*.164,y,-.086),(side*.154,y,-.117)],.004,8)
pin('steel807',(0,.275,-.091),(0,.318,-.091),.018)
pin('brass',(0,.318,-.091),(0,.336,-.091),.013,6)
for k in ('sump','sumpWork1100','sumpLoose1100'):
    v,n,f=verts.copy(),normals.copy(),faces.copy()
    save(k)
    if k!='sumpLoose1100':verts.extend(v);normals.extend(n);faces.update(f)
import cam13
cam13.build(tri,save)
