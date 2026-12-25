"""Blender models for the hand-held drain pan, wet floor and shop towels."""
from pathlib import Path
import random
exec(Path('stand062.py').read_text().split('# Welded rails')[0])
def joinrings(a,b,k):
    for i in range(len(a)):
        bm.faces.new([a[i-1],a[i],b[i],b[i-1]]).material_index=material(k)
def ring(r,z,n=64,scale=1):
    return [bm.verts.new((r*cos(i*2*pi/n),scale*r*sin(i*2*pi/n),z)) for i in range(n)]
def disk(a,k):
    bm.faces.new(a).material_index=material(k)
# Molded, open pan with return lip, easy-grip handles and drain spout.
a=None
for r,z,k in [(.155,.001,'epdm'),(.174,.004,'rubber'),(.181,.012,'epdm'),(.193,.073,'rubber'),(.2,.078,'dark'),(.204,.08,'rubber'),(.204,.09,'dark'),(.2,.093,'epdm'),(.179,.093,'dark'),(.176,.089,'rubber'),(.177,.084,'epdm'),(.188,.081,'dark'),(.188,.074,'rubber'),(.17,.017,'dark'),(.159,.011,'rubber')]:
    b=ring(r,z)
    if a:joinrings(a,b,k)
    else:disk(b[::-1],k)
    a=b
disk(a,'epdm')
for s in [-1,1]:
    hose('dark',.013,(-.08,s*.177,.082),(-.065,s*.247,.084),(.065,s*.247,.084),(.08,s*.177,.082))
    box('oxblood',(0,s*.246,.084),(.101,.026,.026))
    for i in range(-4,5):box('red',(i*.011,s*.247,.098),(.006,.021,.002))
    for y in [-.06,.06]:
        for dx in [-.005,.005]:
            x=.181 if s==1 else .174
            cyl('epdm',(s*(.167+dx),y,.013),(s*(x+dx),y,.081),.003,7)
for y in [-.05,.05]:
    for j in range(3):
        box('slate',(-.169-j*.003,y,.035+j*.014),(.004,.035 if j==1 else .022,.002))
# Hollow pour neck
a=None
for r,x,k in [(.026,.184,'dark'),(.024,.256,'epdm'),(.027,.257,'dark'),(.027,.265,'epdm'),(.018,.265,'slate'),(.018,.18,'rubber')]:
    b=[bm.verts.new((x,r*cos(i*pi/12),.05+.22*(x-.184)+r*sin(i*pi/12))) for i in range(24)]
    if a:joinrings(a,b,k)
    a=b
finish('drainPan080')
# Perforated spill mat, raised corners, bonded dimples, compressed spare stack.
def towel(z,mat):
    rows=[]
    for i in range(15):
        x=(i-7)*.026
        rows.append([bm.verts.new((x,.024*(j-6),z+.003*cos(i*.85)*sin(j*.84)+.009*(abs(i-7)/7)**7*(.5+.5*cos(j)))) for j in range(13)])
    for i in range(1,15):
        for j in range(1,13):
            bm.faces.new([rows[i-1][j-1],rows[i][j-1],rows[i][j],rows[i-1][j]]).material_index=material(mat if i not in (1,14) else 'denim')
    for i in range(2,14,2):
        for j in range(2,12,2):
            a=rows[i][j].co
            cyl('slate',a,a+V((0,0,.001)),.0025,6)
for mat,label in [('faded','Dry'),('oil','Oil'),('coolant057','Wet')]:
    towel(.009,mat)
    finish('pad080'+label)
for i in range(6):
    box('faded' if i%2 else 'ash',(0,0,.004+i*.008),(.36,.28,.007))
towel(.05,'faded')
finish('pads080')
# Asymmetric meniscus. Narrow peripheral wetting band, beads, rivulets, specular flecks.
for name,k in [('Coolant','coolant057'),('PoolAmber','oil057Amber'),('PoolBrown','oil057Brown'),('PoolMilky','oil057Milk'),('PoolBlack','oil')]:
    rng=random.Random(271 if name=='Coolant' else 447)
    center=bm.verts.new((0,0,.002))
    a=None
    def spread(t):
        return .2+.034*sin(3*t+.4)+.022*sin(5*t-1)+.015*cos(8*t)+.008*sin(13*t+.4)+.004*cos(23*t)
    for f,z in [(.36,.002),(.88,.0018),(.984,.0014),(1,.0002)]:
        b=[]
        for i in range(120):
            t=i*pi/60
            r=spread(t)*f
            b.append(bm.verts.new((1.14*r*cos(t),r*.91*sin(t),z+.0003*sin(6*t)*f)))
        if a:joinrings(a,b,k if f<1 else 'sheen057')
        else:
            for i in range(120):bm.faces.new([center,b[i-1],b[i]]).material_index=material(k)
        a=b
    for i in range(27):
        t=rng.random()*2*pi;r=spread(t)+rng.uniform(.008,.05)
        x,y=1.14*r*cos(t),.91*r*sin(t)
        cyl(k,(x,y,0),(x,y,.001),rng.uniform(.0015,.006),8)
    if name=='PoolMilky':
        for i in range(28):
            x,y=rng.uniform(-.115,.115),rng.uniform(-.07,.07)
            cyl('oil057Cream',(x,y,.0015),(x,y,.0026),rng.uniform(.002,.009),7)
    finish('slick080'+name)
    # Unit-height tapered, slightly buckled streams; the game scales to real drain height.
    for tag,h in [('runoff080',-1),('pour080',.135)]:
        if tag=='pour080' and name not in ('PoolAmber','Coolant'):continue
        a=None
        for i in range(17):
            t=i/16
            radius=(.0046+.006*t) if h>0 else .009/(1+1.1*t)
            b=ring(radius,h*t,10)
            for v in b:v.co.x+=.006*sin(t*pi)+.001*sin(18*t)*t
            if a:
                joinrings(a,b,k)
                # A wet leading edge catches light in the shadow below the sump.
                if h<0 and name!='Coolant':
                    for j in (2,7):
                        f=next(f for f in b[j].link_faces if b[j-1] in f.verts)
                        f.material_index=material('oil057Amber' if name!='PoolAmber' else 'oil057Cream')
            a=b
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        finish(tag+name)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path("basin080.blend").resolve()))
