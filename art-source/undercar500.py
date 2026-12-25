"""Original 353 driveline, tire assemblies and workshop equipment. All dimensions in metres."""
from pathlib import Path
from math import sin, cos, pi
import numpy as np

# Reuse the same COLLADA writer and material set without rebuilding other assets.
src=Path(__file__).with_name('models.py').read_text(encoding='utf8')
a=src[:src.index("box('alloy',0,0,0,.205")]
a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
exec(a+src[src.index("def pipe("):src.index("def coupling(")])
def emit(name):
    save('u5'+name)

def around(n,offset=0):
    return (2*pi*i/n+offset for i in range(n))

def radial(m,a,r,z,length,width,height):
    start=len(verts)
    box(m,r,0,z,length,width,height)
    t=np.array([[cos(a),sin(a),0],[-sin(a),cos(a),0],[0,0,1]])
    verts[start:]=list(np.array(verts[start:])@t)
    normals[start:]=list(np.array(normals[start:])@t)

def bolts(n,r,z,rad=.007,m='chrome',h=.008,offset=0):
    for a in around(n,offset):
        cyl(m,rad,z,z+h,cos(a)*r,sin(a)*r,6)

def wheel(i,w,r,count,name):
    # Ply beads, raised shoulders, tread lands and separate rim lips.
    h=.31 if i<3 else .323 if i!=5 else .334
    shoulder=w*.82
    lathe('rubber',[(r-.015,-w*.86),(r+.01,-w*.96),(.5*(h+r),-w),
        (h-.023,-w*.935),(h-.009,-shoulder),(h-.006,-w*.72),
        (h-.006,w*.72),(h-.009,shoulder),(h-.023,w*.935),
        (.5*(h+r),w),(r+.01,w*.96),(r-.015,w*.86),(r-.015,-w*.86)])
    if i==5:
        lathe('rubber',[(h-.01,-shoulder),(h,-w*.67),(h,w*.67),(h-.01,shoulder)])
    else:
        grooves=3 if i==4 else 5 if i!=6 else 4
        step=(shoulder*2)/grooves
        for j in range(grooves):
            lo=-shoulder+step*j+.0025
            hi=lo+step-.005
            lathe('rubber',[(h-.009,lo),(h,lo+.002),(h,hi-.002),(h-.009,hi)],count=64)
        for j in [-1,1]:
            for a in around(40):
                radial('rubber',a,h-.004,shoulder*j*.72-shoulder*.27,.011,.038,shoulder*.54)
    if i==1: ring('ivory',r+.031,r+.043,w-.001,w+.001)
    else:
        ring('dark',r+.019,r+.022,w-.003,w+.001)
        ring('dark',r+.04,r+.044,w-.003,w+.001)
    if i in (4,5,6):
        for s in [0,pi]:
            for a in [-.23,-.17,-.11,-.05,.01,.07,.13,.19]:
                radial('ivory' if i!=6 else 'paper',s+a,(r+h)*.5,w-.001,.016,.008,.002)
    rim='alloy' if i==1 else 'nickel' if i!=6 else 'brass'
    lathe('dark',[(r-.015,-w*.91),(r,-w*.91),(r,w*.91),(r-.015,w*.91),(r-.015,-w*.91)])
    lathe(rim,[(r-.019,w*.72),(r-.008,w*.858),(r-.008,w*.9),(r+.004,w*.92),(r+.004,w*.957),
               (r-.006,w*.957),(r-.016,w*.882),(r-.019,w*.72)])
    cyl('dark',.075,-.044,.048)
    cyl(rim,.072,.042,.054)
    for a in around(count,pi/count):
        # Open spokes, inlaid faces and a barrel bolt at the toe.
        spoke='alloy' if i==1 else 'dark' if i in (2,4,5) else rim
        radial(spoke,a,(r+.033)*.5,.014,r-.042,.043 if i!=3 else .056,.027)
        radial(rim,a,(r+.045)*.5,.041,r-.068,.016 if i not in (2,4,5) else .006,.003)
    if i in (4,5):bolts(24,r-.008,w*.949,.004,'chrome',.004)
    if i==1:
        lathe('alloy',[(.067,.025),(.088,.023),(.117,.005),(.128,.01),(.117,.019),(.092,.038),(.067,.048)])
    if i==2: ring('chrome',.072,.083,.036,.049)
    ring('chrome',.029,.035,.054,.064)
    cyl('dark',.029,.054,.066)
    cyl('red' if i!=6 else 'brass',.017,.066,.067,count=8)
    emit(name)
for i,(w,r,n) in enumerate([(.091,.178,12),(.105,.191,8),(.113,.216,5),(.141,.191,5),(.144,.191,8),(.127,.228,12)],1):
    wheel(i,w,r,n,'wheel'+str(i))
wheel(4,.067,.191,5,'runner')
cyl('dark',.119,-.078,-.035)
cyl('ash',.109,-.035,-.025)
cyl('alloy',.068,-.025,.004)
cyl('dark',.033,.004,.037)
bolts(5,.057,.004,.005,'nickel',.058,pi)
emit('hub')
cyl('chrome',.013,-.013,-.007,count=18)
cyl('nickel',.011,-.007,.012,count=6)
cyl('chrome',.009,.012,.015,count=12)
emit('lug')
cyl('rubber',.005,-.032,.009,count=10)
cyl('brass',.004,.009,.016,count=8)
cyl('dark',.006,.015,.024,count=8)
emit('valve')

for i in [1,2]:
    mat='ash' if i==1 else 'nickel'
    ring(mat,.022,.143,0,.032)
    ring('alloy',.074,.139,.032,.035)
    ring('dark',.040,.074,.032,.033)
    lathe('nickel',[(.142,.002),(.146,.002),(.146,.016),(.142,.016)],count=180,pleat=.0035)
    bolts(6,.045,.033)
    if i==2:bolts(15,.123,-.001,.009,'ash',.002)
    emit('flywheel'+str(i))
for i in [1,2,3,4]:
    for z in ([0,.013] if i==4 else [0]):
        ring('alloy',.017,.073,z,z+.007,32)
        for a in around(6):
            radial('nickel',a,.082,z+.001,.087,.041,.004)
            radial('dark',a,.046,z+.006,.024,.016,.008)
            for j in range(4):
                radial('red' if i!=1 else 'blue',a,.037+j*.006,z+.007,.003,.017,.008)
            if i==3:
                radial('grain',a,.099,z+.005,.044,.056,.008)
                radial('chrome',a,.099,z+.013,.005,.007,.001)
        if i!=3:
            ring('rubber' if i!=4 else 'ash',.076,.124,z,z+.011)
            bolts(14,.103,z+.011,.003,'nickel',.001)
            for a in around(14,pi/14):radial('dark',a,.1,z+.011,.047,.002,.001)
    ring('dark',.013,.021,-.008,.027,20)
    emit('clutch'+str(i))
for i in [1,2]:
    mat='alloy' if i==1 else 'red'
    lathe(mat,[(.066,0),(.137,0),(.137,.011),(.123,.012),(.111,.041),(.086,.045),(.071,.041),(.066,0)],count=36)
    bolts(9,.129,.011)
    for a in around(18):
        radial('dark',a,.055,.038,.061,.009,.006)
        radial('nickel',a,.035,.043,.021,.007,.003)
    ring('nickel',.077,.089,.044,.046)
    emit('pressure'+str(i))
    lathe('blue' if i==1 else 'ember',[(0,0),(.11,0),(.134,.019),(.14,.06),(.127,.082),(.063,.107),(.032,.107),(.031,.135),(0,.135)])
    ring('nickel',.139,.145,.053,.064)
    cyl('dark',.019,.135,.138)
    bolts(8,.115,.082,.008,'chrome')
    emit('converter'+str(i))
ring('nickel',.017,.044,0,.034,32)
ring('dark',.022,.039,.034,.04,32)
emit('bearing1')
lathe('alloy',[(.176,0),(.189,0),(.189,.014),(.175,.014),(.17,.08),(.116,.212),(.116,.232),(.099,.232),(.095,.207),(.158,.07),(.16,.007),(.176,0)],count=36)
bolts(10,.18,.014,.008)
for a in around(12):
    pipe('nickel',[(.169*cos(a),.169*sin(a),.065),(.115*cos(a),.115*sin(a),.205)],.005,6)
emit('bell1')
for i in range(1,6):
    mat=['ash','alloy','nickel','ash','alloy'][i-1]
    lathe(mat,[(0,-.32),(.112,-.32),(.112,-.288),(.104,-.282),(.106,-.091),(.104,.035),(.076,.081),(.054,.22),(.047,.254),(.034,.254),(.032,.29),(0,.29)],count=24)
    for z in [-.311,-.24,-.112,.025,.19]:
        r=.114 if z<.1 else .063
        ring('alloy',r-.02,r,z,z+.009,24)
    bolts(8,.105,-.286)
    for a in around(10):
        radial('alloy',a,.106,-.279,.012,.008,.312)
        pipe('alloy',[(.104*cos(a),.104*sin(a),.025),(.055*cos(a),.055*sin(a),.222)],.004,6)
    if i>=4:
        box('dark',0,.118,-.292,.249,.055,.326)
        box('alloy',0,.113,-.297,.271,.014,.341)
        for j in range(9):box('ash',0,.176,-.274+j*.035,.221,.005,.011)
    else:
        box('dark',0,-.097,.039,.113,.086,.11)
        pipe('chrome',[(0,-.13,.094),(0,-.212,.094)],.014)
    box(['slate','denim','red','blue','ember'][i-1],.11,0,-.219,.009,.055,.072)
    emit('gearbox'+str(i))
for i in [1,2]:
    cyl('dark' if i==1 else 'alloy',.038 if i==1 else .044,.102,1.283,count=24)
    for z in [.055,1.33]:
        cyl('alloy',.027,z-.054,z+.054,count=12)
        box('ash',0,0,z-.025,.093,.057,.05)
        pipe('nickel',[(-.053,0,z),(.053,0,z)],.018)
        pipe('nickel',[(0,-.045,z),(0,.045,z)],.018)
    for z in [.1,1.267]:ring('nickel',.029,.047,z,z+.019,24)
    ring('blue' if i==2 else 'paper',.036,.045,.348,.38)
    emit('shaft'+str(i))
for i in [1,2,3]:
    mat=['dark','blue','red'][i-1]
    lathe(mat,[(0,-.151),(.084,-.15),(.144,-.106),(.154,-.076),(.154,.05),(.141,.075),(.113,.092),(.045,.1),(0,.1)],count=18)
    bolts(10,.14,.069,.009)
    for j in range(-2,3):box('ash' if i==1 else 'nickel',j*.03,0,.09,.009,.158,.016)
    cyl('brass',.014,.10,.112,.085,.022,6)
    emit('diff'+str(i))
for i,ratio in enumerate([283,308,337,373,410,456]):
    ring('ash',.066,.112,-.014,.014)
    lathe('nickel',[(.111,-.014),(.116,-.014),(.116,.011),(.111,.014)],count=2*(35+i),pleat=.008)
    bolts(10,.083,.014,.006)
    ring('dark',.063,.071,-.032,.031)
    emit('ratio'+str(ratio))
# Lift towers. Hoist arms and locks move independently of the floor anchors.
box('dark',0,0,0,.39,.46,.032)
for x in [-.15,.15]:
    for y in [-.18,.18]:cyl('nickel',.02,.032,.058,x,y,6)
box('blue',0,0,.032,.205,.249,2.962)
box('denim',0,0,2.991,.231,.266,.09)
box('dark',-.106,0,.075,.018,.142,2.776)
cyl('nickel',.018,.156,2.941,-.121,0,14)
for y in [-.096,.096]:box('nickel',-.11,y,.07,.02,.022,2.84)
for i in range(14):box('ash',-.12,.048,.23+.162*i,.02,.048,.024)
box('dark',0,-.147,1.019,.156,.075,.358)
box('alloy',0,-.189,1.04,.136,.011,.314)
for i,m in enumerate(['red','paper','blue']):
    pipe('dark',[(0,-.187,1.101+i*.099),(0,-.206,1.101+i*.099)],.037)
    pipe(m,[(0,-.193,1.101+i*.099),(0,-.219,1.101+i*.099)],.03)
    box(m,0,-.221,1.077+i*.099,.046,.012,.048)
for i in range(8):
    box('paper' if i%2==0 else 'rubber',0,.13,.06+i*.074,.201,.016,.074)
for i in range(3):box('ivory',0,-.13,2.52+.062*i,.166,.014,.026)
pipe('rubber',[(.033,-.103,2.83),(.057,-.17,2.729),(.059,-.17,1.323)],.009)
emit('post')
box('blue',-.158,0,.053,.078,.28,.48)
box('dark',-.168,0,.074,.079,.478,.11)
for s in [-1,1]:
    cyl('paper',.066,.066,.179,-.18,.197*s,18)
    cyl('nickel',.033,.18,.194,-.18,.197*s,12)
    pipe('paper',[(-.18,.197*s,.103),(-.594,.542*s,.103)],.068,6)
    pipe('dark',[(-.569,.521*s,.103),(-.878,.808*s,.103)],.049,6)
    cyl('nickel',.031,.102,.201,-.878,.808*s,10)
    cyl('rubber',.069,.179,.219,-.878,.808*s,14)
emit('arms')
# Low service jack, ratcheting axle stands and hydraulic transmission cradle.
for y in [-.105,.105]:
    box('red',-.32,y,.049,.72,.039,.093)
    for x in [-.609,-.039]:
        pipe('rubber',[(x,y-.034,.05),(x,y+.034,.05)],.049)
        box('dark',x,y,.032,.071,.074,.058)
box('oxblood',-.39,0,.068,.43,.206,.043)
cyl('dark',.086,.042,.129,count=16)
cyl('red',.079,.13,.164,count=18)
pipe('red',[(-.581,0,.099),(-.708,0,.209),(-1.023,0,.894)],.022)
pipe('rubber',[(-.946,0,.713),(-1.023,0,.894)],.031)
emit('jack')
cyl('nickel',.043,-.221,.176,count=16)
cyl('dark',.088,.17,.213,count=16)
emit('ram')
for x in [-.082,.082]:
    for y in [-.082,.082]:
        box('dark',x,y,0,.062,.054,.012)
        pipe('red',[(x,y,.012),(x*.3,y*.3,.292)],.019,6)
box('red',0,0,.203,.098,.097,.11)
box('dark',0,0,.313,.062,.058,.176)
for j in range(6):box('ash',.035,0,.326+j*.024,.018,.053,.012)
box('dark',0,0,.476,.14,.069,.036)
for x in [-.058,.058]:box('dark',x,0,.506,.025,.068,.038)
pipe('nickel',[(0,-.06,.24),(.111,-.06,.295)],.009)
emit('stand')
for s in [-1,1]:
    pipe('paper',[(-.25,-.25*s,.089),(.25,.25*s,.089)],.04,6)
    for x in [-.25,.25]:
        cyl('rubber',.043,0,.066,x,.25*s,12)
        cyl('ash',.02,.066,.104,x,.25*s,10)
cyl('paper',.065,.097,.758,count=18)
cyl('dark',.068,.752,.792,count=18)
cyl('nickel',.041,.792,1.033,count=18)
box('paper',0,0,1.03,.252,.282,.035)
for x in [-.122,.122]:box('dark',x,0,1.065,.03,.28,.038)
pipe('dark',[(0,0,.666),(.165,0,.842),(.165,0,.96)],.017)
pipe('red',[(.165,0,.821),(.165,0,.953)],.023)
box('rubber',.104,0,.123,.169,.069,.028)
emit('transJack')
cyl('nickel',.028,-.842,-.05,count=16)
box('dark',0,0,-.051,.33,.294,.041)
for x in [-.139,.139]:box('paper',x,0,-.012,.041,.294,.065)
emit('cradle')

# Yellow edge rails and numbered bins, with tire bays either end.
for x in [-1.584,-.82,.82,1.584]:
    for y in [-.30,.30]:
        box('dark',x,y,.016,.047,.046,1.51)
        box('ash',x,y,.008,.09,.083,.027)
        for j in range(8):
            box('nickel',x,y+.025,.16+.17*j,.018,.004,.026)
for x in [-1.196,1.196]:
    for y in [-.23,.23]:box('paper',x,y,.031,.738,.061,.057)
    for s in [-1,1]:box('ash',x+s*.285,0,.063,.041,.61,.119)
    box('paper',x,-.309,.469,.718,.055,.039)
    box('dark',x,-.297,1.06,.702,.028,.252)
    for j in range(4):box('paper',x-.221+j*.137,-.268,1.135,.082,.031,.10)
for z in [.144,.831,1.264]:
    box('dark',0,0,z-.043,1.632,.611,.042)
    box('paper',0,.303,z-.056,1.663,.026,.061)
    box('rubber',0,0,z,1.60,.57,.003)
    for x in [-.67,-.34,0,.34,.67]:
        box('ivory',x,.318,z-.048,.152,.006,.042)
        for j in range(6):box('dark',x-.047+.017*j,.322,z-.042,.006+.002*(j%3),.004,.028)
for x in [-.54,.54]:
    box('dark',x,0,1.264,.052,.11,.056)
    for y in [-.058,.058]:box('alloy',x,y,1.308,.058,.016,.04)
for x in [-.795,.795]:
    pipe('glow',[(x,-.133,.152),(x,-.133,.798)],.008)
box('slate',0,-.299,.161,1.58,.021,1.093)
emit('shelf')
# Stowed arms sit parallel to the sill, outside both walking and driving paths.
box('blue',-.158,0,.053,.078,.28,.48)
box('dark',-.168,0,.074,.079,.478,.11)
for s in [-1,1]:
    cyl('paper',.066,.066,.179,-.18,.197*s,18)
    cyl('nickel',.033,.18,.194,-.18,.197*s,12)
    pipe('paper',[(-.18,.197*s,.103),(-.18,.67*s,.103)],.068,6)
    pipe('dark',[(-.18,.66*s,.103),(-.18,.89*s,.103)],.049,6)
    cyl('nickel',.031,.102,.201,-.18,.89*s,10)
    cyl('rubber',.069,.179,.219,-.18,.89*s,14)
emit('fold')
for s in [-1,1]:
    pipe('paper',[(-.229,-.212*s,.068),(.229,.212*s,.068)],.034,6)
    for x in [-.229,.229]:
        cyl('rubber',.034,0,.051,x,.212*s,12)
        cyl('ash',.017,.051,.078,x,.212*s,10)
cyl('paper',.07,.068,.218,count=18)
cyl('dark',.078,.212,.24,count=18)
box('dark',0,0,.238,.24,.258,.021)
for x in [-.108,.108]:box('paper',x,0,.259,.03,.255,.033)
pipe('dark',[(0,0,.134),(.161,0,.229),(.161,0,.288)],.013)
pipe('red',[(.161,0,.244),(.161,0,.294)],.017)
emit('lowJack')
cyl('nickel',.027,-.295,-.05,count=16)
box('dark',0,0,-.051,.33,.294,.041)
for x in [-.139,.139]:box('paper',x,0,-.012,.041,.294,.065)
emit('lowCradle')
