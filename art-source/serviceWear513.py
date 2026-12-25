"""Service wear witnesses in the local frames of running600 and native500.
The native meshes remain in the game installation. All dimensions here in m.
"""
from pathlib import Path
exec(Path(__file__).with_name("running600.py").read_text().split("def eye(")[0])

def finish(name):
    save('wear513'+name)

# Paired grooves on the two swept faces. Keep them clear of the cooling
# drillings, with a bright narrow lip alongside the darker deep cuts.
def track(x,sgn,ri,ro,mat):
    start=len(verts)
    lathe(mat,[(ri,x),(ri,x+.0008*sgn),(ro,x+.0008*sgn),(ro,x)][::(-sgn)],count=44)
    tilt(start)

for token,back,front in [('Rotor',-.021,-.002),('Solid',-.00658,.00658),('Drilled',-.00963,.00963)]:
    for x,sgn in [(back,-1),(front,1)]:
        for r,w in [(.092,.002),(.096,.0008),(.111,.003),(.117,.0014),(.120,.001)]:
            track(x,sgn,r,r+w,'dark' if w>.001 else 'scuff')
        track(x,sgn,.114,.115,'chrome')
    finish(token)

# Heat discoloration and scarring. Drums and hubs in the player's VFS
# are handed and recentered. Their shop stand-ins point out along X.
for token,x,sgn in [('Drum',-.054,-1),('LeftDrum',.04445,1),('RightDrum',-.04445,-1)]:
    for r,w,mat in [(.094,.007,'scuff'),(.103,.002,'grain'),(.108,.009,'dark'),(.119,.003,'ash')]:
        track(x,sgn,r,r+w,mat)
    finish(token)
for token,x,sgn in [('Hub',.029,1),('LeftHub',-.013,-1),('RightHub',.013,1)]:
    track(x,sgn,.032,.041,'oil')
    for a,length in [(.1,.013),(1.6,.009),(3.2,.011),(5.15,.015)]:
        pipe('oil',[(x,(.037+i*length)*cos(a+.12*i),(.037+i*length)*sin(a+.12*i)) for i in [0,.5,1]],.0028,6)
    finish(token)

# Worn pair keeps the backing plate, color and location of the kit.
# Cut through the edge of the last 2.3 mm of lining to expose the plate.
for n,m in enumerate(['dark','blue','red','brass'],1):
    for x in [-.037,.027]:
        box(m,x+.006,0,-.046,.003,.039,.089)
        for z,h in [(-.046,.028),(-.016,.034),(.021,.022)]:
            box('rubber',x+.00335,0,z,.0023,.037,h)
        for z in [-.018,.018]:
            box('nickel',x+.0044,0,z,.00045,.032,.0018)
    finish('Pad'+str(n))
    for j in [-1,1]:
        curve=lambda r,seq:[(0,j*r*cos(x*.109),r*sin(x*.109)) for x in seq]
        pipe(m,curve(.101,range(-11,12)),.016,7)
        for seq in [range(-10,-4),range(-4,6),range(6,11)]:
            pipe('rubber',curve(.116,seq),.003,6)
        for v in [-5,5]:
            pipe('nickel',curve(.115,[v,v+1]),.002,6)
        pipe('nickel',[(0,-.08,j*.066),(0,.08,j*.066)],.003)
    finish('Shoe'+str(n))

# Split outer jacket at the crimp. Three broken rings follow the
# oblique centreline, leaving thin slivers of reinforcement exposed.
d=np.array([-.037,-.026,.024])
u=np.cross(d,[0,0,1]);u/=np.linalg.norm(u)
v=np.cross(u,d);v/=np.linalg.norm(v)
for ratio in [.45,.59,.78]:
    pipe('scuff',[d*(ratio+.016*(j%2))+.0068*(u*cos(j*.42)+v*sin(j*.42)) for j in range(13)],.0012,5)
pipe('oil',[(-.014,-.008,.005),(-.015,-.01,-.003),(-.014,-.008,-.014)],.0033,7)
cyl('oil',.004,-.019,-.012,-.014,-.008,8)
finish("Hose")

# Blown damper seal. Oil ring at the gland and several uneven streaks
# over the tube. The native Barstow shocks have tilted axes.
def leak(token,centre,r,axis=(0,0,1),length=.080):
    w=np.asarray(axis,dtype=float);w/=np.linalg.norm(w)
    u=np.cross([0,1,0],w);u/=np.linalg.norm(u)
    v=np.cross(w,u)
    def pt(a,h):return centre+w*h+r*(u*cos(a)+v*sin(a))
    pipe('oil',[pt(j*pi/14,0) for j in range(29)],.0028,6)
    for a,f in [(.22,.78),(1.85,.61),(2.99,.98),(3.33,.42),(4.88,.87)]:
        path=[pt(a,0),pt(a+.04,-.013),pt(a+.16,-length*f*.71),pt(a+.13,-length*f)]
        pipe('oil',path,.003,7)
        pipe('oil',[path[-1]+.004*w,path[-1]-.002*w],.004,7)
    finish(token)
for name,r,z in [('Damper',.022,.177),('Coilover',.027,.186),('Adjustable',.025,.177)]:
    leak(name,[0,0,z],r)
for sign,name in [(1,'Left'),(-1,'Right')]:
    leak(name+'Damper',[-.014*sign,.005,-.070],.0217,[.135*sign,-.044,1],.065)
    leak(name+'RearDamper',[-.015*sign,-.012,-.034],.022,[.53*sign,.50,1],.088)
leak('Spring',[0,0,.027],.0216)

# Crank nose, rear main and timing-cover lower rim. Positive Y faces
# the pump. Coordinates relative to the crank centre in the block.
def smear(pts,w):
    pipe('oil',pts,w,7)
    x,y,z=pts[-1]
    cyl('oil',w*1.3,z-w,z+w,x,y,8)
for name,y,r in [('Front',.314,.043),('Rear',-.305,.043),('Covered',.361,.033)]:
    pipe('oil',[(r*cos(a*pi/18),y,r*sin(a*pi/18)) for a in range(17,38)],.0046,8)
    if name=='Covered':
        smear([(.011,y,-.031),(.012,.357,-.045),(.013,.350,-.057),(.014,.325,-.062),(.014,.321,-.078)],.005)
    else:
        for x,l in [(-.007,.080),(.013,.065)]:
            smear([(x,y,-.039),(x-.002,y,-.051),(x+.001,y,-l)],.004)
    finish(name)
smear([(.061,.319,-.035),(.055,.321,-.05),(.041,.322,-.064),(.028,.322,-.072),(.029,.321,-.082)],.0048)
finish('Timing')

# Sediment backs up in the pleats of the inner-fender paper element.
# A band of dirty material stays below the rolled metal cap.
for deep in (False,True):
    for i in range(24):
        a=i*pi/12
        h=(.029 if deep else .013)+.004*cos(7*a)+.003*sin(3*a)
        x,y=.0276*cos(a),.0276*sin(a)
        cyl(['oil','walnut','scuff'][i%3],.00175,-.038,-.038+h,x,y,6)
        if deep or i%3:
            cyl('oil' if deep else 'walnut',.00265,-.037,-.025 if deep else -.031,x,y,6)
    ring('oil',.0275,.0288,-.038,-.019 if deep else -.031,32)
    finish('FilterBlocked' if deep else 'FilterDirty')

# A split crimp, the remains of dried coolant along the seam and the wet
# path down the face. The shop and original vehicle tanks differ in height.
for name in ('Tank','TankStock'):
    if name=='Tank':
        top=[(.212,-.036,.19),(.217,-.037,.182),(.211,-.037,.167),(.219,-.035,.160)]
        path=[top[-1],(.22,-.024,.15),(.22,-.025,.118),(.208,-.025,.086)]
    else:
        top=[(.235,1.797,.826),(.231,1.796,.818),(.235,1.795,.807),(.229,1.796,.796)]
        path=[top[-1],(.234,1.794,.778),(.242,1.793,.762)]
    pipe('faded',top,.005,6)
    pipe('dark',[(x,y-.004,z) for x,y,z in top],.0022,6)
    pipe('denim',path,.004,7)
    x,y,z=path[-1]
    cyl('denim',.005,z-.006,z+.002,x,y,7)
    finish(name)

# Deposits at the junction between post, terminal and cable.
for i in range(25):
    a=2*pi*i/25
    r=.020+.0015*sin(a*8)
    cyl(['ivory','alloy','denim','faded','ivory'][i%5],.0038+.001*cos(5*a),-.010,.004+.003*sin(a*3),r*cos(a),r*sin(a),6)
finish('Corrosion')

# Exactly on the exposed top run between pump and alternator. Scatter
# tiny cuts across the width, never across the pulleys or the fan.
for j in range(7):
    x=-.17267+.00755*j
    z=-.14562-(x+.17267)*.8616
    pipe('ash',[(x-.001,.425,z-.001),(x+.001,.431,z),(x-.001,.435,z-.001)],.0015,6)
    pipe('oil',[(x-.001,.425,z),(x+.001,.431,z+.001),(x-.001,.435,z)],.001,6)
finish('Belt')

