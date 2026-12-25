"""353 service parts. Original geometry in metres. Run after undercar500 and chassis130."""
from pathlib import Path
base=Path("undercar500.py").read_text()
exec(base.split("def wheel(")[0])
# Six-bolt flywheel, six pressure-plate bolts. No baked-in bolts under the moving heads.
for i in (1,2,3):
    if i<3:
        ring('ash' if i==1 else 'nickel',.022,.143,0,.032)
        ring('alloy',.074,.139,.032,.035)
        ring('dark',.026,.068,.032,.033)
    else:
        ring('nickel',.022,.062,0,.023)
        ring('nickel',.114,.143,0,.023)
        ring('alloy',.075,.137,.023,.026)
        for a in around(12): radial('nickel',a,.086,.002,.071,.021,.018)
    lathe('ash',[(.142,.002),(.146,.002),(.146,.016),(.142,.016)],count=180,pleat=.0035)
    emit("fly160"+str(i))
for i in (1,2):
    mat='alloy' if i==1 else 'red'
    lathe(mat,[(.066,0),(.138,0),(.138,.011),(.119,.012),(.111,.041),(.086,.045),(.071,.041),(.066,0)],count=36)
    for a in around(18):
        radial('dark',a,.055,.038,.061,.009,.006)
        radial('nickel',a,.035,.043,.021,.007,.003)
    ring('nickel',.077,.089,.044,.046)
    emit('clamp160'+str(i))
# Flexplate and converter pack with peripheral mounting lugs.
for i,m in enumerate(('blue','ember','oxblood'),1):
    ring('ash',.02,.164,-.004,.002)
    lathe('nickel',[(.16,-.005),(.163,-.005),(.163,.005),(.16,.005)],count=168,pleat=.003)
    lathe(m,[(0,0),(.104,0),(.125,.019),(.132,.06),(.121,.082),(.063,.107),(.032,.107),(.031,.135),(0,.135)])
    ring('nickel',.128,.136,.053,.064)
    for a in around(3,-pi/2): radial('alloy',a,.137,.002,.046,.031,.017)
    cyl('dark',.019,.135,.138)
    emit('pack160'+str(i))
# Slip yoke, shaft, welded ends and cross trunnions.
for i in (1,2,3):
    r=(.038,.044,.046)[i-1]
    cyl(('dark','alloy','ash')[i-1],r,.11,1.151,count=24)
    for z in (.055,1.215):
        cyl('ash',.027,z-.054,z+.054,count=12)
        for s in (-1,1):
            box('ash',s*.034,0,z-.045,.018,.049,.048)
            box('ash',0,s*.036,z-.004,.047,.018,.048)
        pipe('nickel',[(-.067,0,z),(.067,0,z)],.018)
        pipe('nickel',[(0,-.051,z),(0,.051,z)],.018)
        for s in (-1,1):pipe('brass',[(s*.041,0,z),(s*.064,0,z)],.019)
    for z in (.10,1.141):
        ring('nickel',.026,r+.003,z,z+.022,24)
        ring('ash',r-.002,r+.005,z+.008,z+.012,24)
    for z in (.34,.396):
        ring(('paper','blue','red')[i-1],r-.001,r+.001,z,z+.04,24)
    emit("tube160"+str(i))
# A dark pinion yoke seats into the differential, two formed straps hug the bearing caps.
cyl('ash',.043,.037,.30,count=20)
for s in (-1,1):
    box("dark",s*.052,.012,-.044,.033,.027,.105)
    box("dark",s*.041,.01,.046,.051,.031,.033)
emit("pin160")
for s in (-1,1):
    # Local Y points up under the car. The feet face down and span the trunnion.
    for j in (-1,1):
        box('alloy',s*.052,-.0125,j*.035-.015,.032,.025,.030)
    for i in range(10):
        a,b=pi*i/10,pi*(i+1)/10
        def point(u,r,x):return (s*.052+x,-sin(u)*r,cos(u)*r)
        for r in (.019,.025):
            p,q,t,v=point(a,r,-.016),point(a,r,.016),point(b,r,.016),point(b,r,-.016)
            if r==.025:q,v=v,q
            tri("nickel",p,q,t)
            tri("nickel",p,t,v)
        for x in (-.016,.016):
            p,q,t,v=point(a,.019,x),point(a,.025,x),point(b,.025,x),point(b,.019,x)
            if x<0:q,v=v,q
            tri("alloy",p,q,t)
            tri("alloy",p,t,v)
emit('straps160')
# Contrasting zinc flange, rolled thread and six-sided head. Origin at bearing surface.
cyl("ash",.006,-.030,.001,count=10)
for j in range(7):cyl("nickel",.0066,-.0025*j-.003,-.0025*j-.002,count=10)
cyl("dark",.014,0,.002,count=18)
cyl("chrome",.013,.002,.005,count=18)
cyl("nickel",.0115,.005,.017,count=6)
cyl("chrome",.009,.017,.018,count=6)
cyl("ash",.004,.018,.0185,count=12)
emit('driveBolt160')


# Outboard service ears let a spanner clear the automatic pan.
for s in (-1,1):
    pipe("alloy",[(.068*s,-.039,.008),(.140*s,-.075,.008)],.024,12)
    cyl("ash",.022,0,.024,.14*s,-.075,count=18)
    cyl("nickel",.016,.024,.026,.14*s,-.075,count=18)
emit("ears160")
# Dual exhaust service assemblies with formed clamp saddles and rolled outlets.
def oval(m,x,y,z,h,w,d):
    start=len(verts)
    cyl(m,1,0,d,count=24)
    for i in range(start,len(verts)):
        a,b,c=verts[i]
        verts[i]=(x+a*w,y-c,z+b*h)
        a,b,c=normals[i]
        n=np.array((a/w,-c,b/h))
        normals[i]=n/np.linalg.norm(n)
for k in (1,2):
    race=k==2
    metal='nickel' if race else 'alloy'
    r=.038 if race else .029
    for s in (-1,1):
        x=s*.238
        # Rolled bends above rear axle, outward kick past the fuel tank.
        path=[(x,1.014,.14),(x,.92,.05),(x,.797,-.038),(x,.693,-.055),(x,-.905,-.055),
              (.27*s,-1.025,-.055),(.32*s,-1.162,-.016),(.34*s,-1.30,.142),
              (.354*s,-1.411,.178),(.415*s,-1.6,.158),(.525*s,-1.762,.034),(.542*s,-1.835,-.008),
              (.542*s,-2.442,-.008)]
        pipe(metal,path,r,16)
        if not race:
            oval("ash",x,-.51,-.055,.059,.112,.372)
            for j in (0,1):
                oval("alloy",x,-.51-j*.366,-.055,.062,.114,.008)
            for j in (-1,1):box("nickel",x+.107*j,-.7,-.055,.015,.368,.005)
        else:
            oval("dark",x,-.522,-.055,.054,.061,.334)
            for y in (-.53,-.829):oval("red",x,y,-.055,.056,.062,.014)
        oval("chrome",.542*s,-2.27,-.008,r+.005,r+.005,.181)
        oval("dark",.542*s,-2.451,-.008,r,r,.001)
        # Two collector bolts, one rear clamp screw. Game coordinates also used by undercar.lua.
        oval("ash",x,.618,-.055,r+.007,r+.007,.043)
        box("alloy",x,.596,-.103,.153,.034,.013)
        for j in (-1,1):
            box("ash",x+.055*j,.596,-.093,.026,.031,.05)
            cyl("dark",.014,-.105,-.102,x+.055*j,.596,count=16)
        oval("ash",x,-.91,-.055,r+.008,r+.008,.04)
        box("alloy",x,-.93,-.106,.072,.034,.017)
        pipe("dark",[(x,-.93,-.046),(.325*s,-.93,-.025),(.325*s,-.93,.056)],.011,10)
    if race: pipe(metal,[(-.238,-.315,-.063),(.238,-.315,-.063)],r*.85,14)
    emit("pipes"+str(k))
