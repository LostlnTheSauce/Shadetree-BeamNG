"""Produce the split automatic. Local +Y faces the converter. The case is
closed by a removable pump at +Y and pan at -Z. Metres, +Z up.
Run from Shadetree400 with Python / numpy. Reuses project metals and DAE writer.
"""
from pathlib import Path
source=Path("undercar500.py").read_text()
exec(source[:source.index("def wheel(")])
bounds={}
def savepart(name):
    name="at060"+name
    p=np.array(verts)
    lo,hi=p.min(axis=0),p.max(axis=0)
    bounds[name]=[*((hi+lo)*.5)[:2],lo[2],*(hi-lo)]
    save(name)
def shift(start,dy):
    # Point the assembly's +Z into the front of the car.
    for i in range(start,len(verts)):
        x,y,z=verts[i];verts[i]=(x,z+dy,-y)
        x,y,z=normals[i];normals[i]=(x,z,-y)
def rim(mat,w,d,z,h,thick,y=0,corner=.020):
    def path(w,d,c):
        a,b=w*.5,d*.5
        return [(-a+c,-b),(a-c,-b),(a,-b+c),(a,b-c),
                (a-c,b),(-a+c,b),(-a,b-c),(-a,-b+c)]
    outside=path(w,d,corner)
    inside=path(w-2*thick,d-2*thick,max(.003,corner-thick*.6))
    for j in range(8):
        def v(points,k,u):return (points[k][0],points[k][1]+y,u)
        for a,b,c,e in [(v(outside,j-1,z),v(outside,j,z),v(outside,j,z+h),v(outside,j-1,z+h)),
                        (v(inside,j-1,z+h),v(inside,j,z+h),v(inside,j,z),v(inside,j-1,z)),
                        (v(inside,j-1,z),v(inside,j,z),v(outside,j,z),v(outside,j-1,z)),
                        (v(outside,j-1,z+h),v(outside,j,z+h),v(inside,j,z+h),v(inside,j-1,z+h))]:
            tri(mat,a,b,c);tri(mat,a,c,e)
for n,material,badge in [(4,"ash","blue"),(5,"alloy","ember"),(6,"ash","brass")]:
    # Cast shell with front bore, solid geartrain behind the drum and tail splines.
    lathe(material,[(0,-.29),(.037,-.29),(.038,-.26),(.049,-.25),(.059,-.14),
                    (.104,-.078),(.109,-.055),(.11,.26),(.116,.275),(.116,.302),(.095,.302),
                    (.095,.158),(.084,.14),(.06,.14),(.058,.151),(.035,.151),(0,.139)],count=40)
    for z,r in ((-.261,.049),(-.191,.061),(-.071,.112),(-.043,.112),(.039,.113),(.13,.114),(.258,.114),(.290,.119)):
        ring("alloy",r-.013,r,z,z+.007,36)
    for a in around(12):
        radial("alloy",a,.111,-.075,.010,.009,.359)
        pipe("alloy",[(.054*cos(a),.054*sin(a),-.217),(.107*cos(a),.107*sin(a),-.065)],.005,6)
    shift(0,0)
    box("alloy",0,.077,-.119,.236,.302,.050)
    rim("nickel",.286,.336,-.128,.013,.029,.077)
    for s in (-1,1):
        for j in range(7):box("alloy",.112*s,-.055+j*.044,-.115,.014,.009,.10)
        box(badge,s*.123,.12,-.053,.005,.078,.027)
        for j in range(3+(n==5)):box("chrome",s*.126,.095+j*.014,-.049,.003,.006,.019)
    box("ash",0,.077,-.123,.19,.274,.010)
    for j in range(6):box("dark",-.066+j*.026,.083,-.124,.013,.209,.003)
    for y in (.000,.16):
        for x in (-.084,.084):cyl("oil",.008,-.125,-.120,x,y,16)
    savepart("Case"+str(n))
# Hydraulic pump. +Z faces the player looking into the bell.
lathe("alloy",[(.022,-.034),(.09,-.034),(.094,-.029),(.094,0),(.114,.001),(.114,.009),(.109,.012),
               (.070,.012),(.064,.006),(.032,.006),(.032,.019),(.023,.019),(.022,-.034)],count=40)
ring("rubber",.021,.027,.018,.021)
ring("brass",.086,.088,.012,.013)
for a in around(6,pi/6):radial("ash",a,.052,.006,.042,.008,.006)
for j in range(3):ring("nickel",.023,.034,.012+j*.003,.014+j*.003)
savepart("Pump")
# Drum and its service frictions are a single replaceable component.
for worn in (False,True):
    lathe("ash",[(.016,0),(.087,0),(.089,.003),(.089,.009),(.032,.009),(.03,.016),(.016,.016),(.016,0)],count=36)
    ring("nickel",.011,.019,.012,.106,32)
    for a in around(18):radial("alloy",a,.019,.026,.004,.002,.073)
    for i in range(5):
        z=.011+i*.015
        ring("nickel" if not worn else "ash",.029,.079,z,z+.003,36)
        for j,a in enumerate(around(12)):
            radial("nickel",a,.079,z,.012,.012,.003)
        mat="oil" if worn else "grain"
        ring(mat,.032,.077,z+.004,z+(.007 if worn else .012),36)
        for j,a in enumerate(around(20)):
            radial("scuff" if worn else "brass",a,.030,z+.004,.012,.006,.003)
    ring("chrome",.017,.03,.086,.090,36)
    for j in range(4):
        ring("oil" if worn else "oak",.035+j*.010,.044+j*.01,.078 if worn else .082,.080 if worn else .084,48)
    if worn:
        for j,a in enumerate(around(11)):
            radial("scuff" if j%2 else "oxblood",a,.061,.080,.029,.005,.001)
    savepart("Burnt" if worn else "Pack")
# Stamped sump with magnet and a red dip / fill plug on the shoulder.
for dirty in (False,True):
    box("dark",0,0,-.062,.197,.275,.005)
    box("dark",0,0,-.062,.230,.24,.005)
    rim("dark",.232,.280,-.062,.060,.007)
    rim("alloy",.286,.336,-.009,.009,.034)
    rim("rubber",.279,.33,-.001,.002,.022)
    for j in range(6):box("ash",.0,-.108+j*.041,-.066,.178,.010,.005)
    cyl("ash",.021,-.069,-.060,.062,.082,24)
    cyl("nickel",.021,-.070,-.069,.062,.082,24)
    cyl("ash",.020,-.069,-.060,-.062,-.075,24)
    cyl("red",.014,-.076,-.068,-.062,-.075,6)
    cyl("rubber",.031,-.058,-.052,-.028,.032,24)
    if dirty:
        box("oil",0,0,-.057,.208,.252,.002)
        for j in range(32):
            x,y=-.028+.039*cos(j*2)*(.5+(j%5)/9),.032+.042*sin(j*2)*(.5+(j%7)/10)
            box("brass" if j%3 else "nickel",x,y,-.055,.004+j%4*.001,.004,.005)
    savepart("Sludge" if dirty else "Pan")
for dirty in (False,True):
    box("ash",0,0,-.007,.163,.162,.009)
    rim("nickel",.178,.174,-.017,.018,.012)
    box("oil" if dirty else "kraft",0,0,-.015,.156,.153,.009)
    for i in range(13):box("scuff" if dirty else "paper",-.069+.0115*i,0,-.016,.003,.15,.002)
    for j in range(3):box("ash",0,-.056+j*.056,-.017,.158,.006,.002)
    cyl("rubber",.023,.001,.011,.043,-.036,20)
    if dirty:
        for i in range(17):box("brass" if i%4 else "chrome",.045*cos(i*2),.067*sin(i*4),-.017,.003,.008,.002)
    savepart("Clog" if dirty else "Filter")
box("alloy",0,0,-.018,.201,.270,.018)
for i in range(10):
    y=-.116+.025*i
    box("ash",-.012*(i%3-1),y,-.020,.167,.008,.003)
    cyl("brass",.006,-.021,-.019,.076*(-1)**i,y,12)
for x in (-.055,.05):box("nickel",x,0,-.023,.006,.26,.005)
for s in (-1,1):
    for j in range(4):
        cyl("nickel",.009,-.021,-.016,.086*s,-.079+j*.05,12)
savepart("Valve")
cyl("ash",.006,-.015,.001,count=12)
cyl("chrome",.014,0,.003,count=24)
cyl("nickel",.011,.003,.013,count=6)
cyl("alloy",.008,.013,.014,count=6)
savepart("Bolt")
# Sealed refill jug.
box("red",0,0,0,.169,.092,.221)
box("red",0,0,.216,.128,.084,.026)
for s in (-1,1):
    box("ivory",0,s*.046,.052,.122,.001,.137)
    box("red",0,s*.047,.142,.124,.001,.042)
    for i in range(3):box("ash",0,s*.047,.079+i*.012,.090,.002,.004)
cyl("red",.024,.236,.258,-.045,0,16)
cyl("dark",.027,.258,.277,-.045,0,16)
box("red",.058,.0,.233,.023,.037,.056)
box("red",.032,0,.269,.069,.037,.020)
savepart("ATF")
print("COPY bounds to bounds1000:")
for k,b in bounds.items():
    print('  ["'+k+'"]={'+','.join(f'{n}={v:.5g}' for n,v in zip('xyzwlh',b))+'},')

