"""Custom cabinet skins, lane markings, LED lighting, air kit and race awards."""
from pathlib import Path
from math import pi,cos,sin
src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
a=src[:src.index("box('alloy',0,0,0,.205")]
a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
exec(a+src[src.index("def pipe("):src.index("def coupling(")])
def emit(k):
    save("d5"+k)
letters={'3':[30,1,1,14,1,1,30],'5':[31,16,16,30,1,1,30],
'W':[17,17,17,21,21,21,10],'I':[31,4,4,4,4,4,31],'N':[17,25,25,21,19,19,17],
'P':[30,17,17,30,16,16,16],'A':[14,17,17,31,17,17,17],'S':[15,16,16,14,1,1,30],
'L':[16,16,16,16,16,16,31],'R':[30,17,17,30,20,18,17],'E':[31,16,16,30,16,16,31],
'C':[15,16,16,16,16,16,15],'G':[15,16,16,19,17,17,15]}
def text(label,m,x,y,z,u):
    for i,k in enumerate(label):
        for j,row in enumerate(letters[k]):
            for b in range(5):
                if row & (16>>b):
                    box(m,x+((i-len(label)/2)*6+.5+b)*u,y,z+(3-j)*u,u*1.01,.003,u*1.01)

for i,color in enumerate(['red','blue','ember','dark','ivory']):
    # Stencilled tire lanes and four high-contrast corner stops.
    for s in [-1,1]:
        box(color,s*.987,-.32,.005,.072,6.03,.002)
        box('ivory' if i!=4 else 'dark',s*1.056,-.32,.005,.018,6.03,.002)
        for j in range(18):
            box('ivory',s*.871,-3.097+j*.327,.005,.048,.155,.002)
        for v in [-1,1]:
            y=v*2.61
            box(color,s*.754,y,.005,.414,.063,.002)
            for j in range(5):
                box('paper',s*(.58+.08*j),y-.107*v,.005,.036,.096,.002)
        for j in range(8):box('paper',s*(1.103+j*.062),-2.085,.005,.032,.228,.002)
    emit('lane'+str(i))
    if not i:continue
    # Exact clearances to the built-in cabinet drawer fronts preserve chrome pulls.
    for y,w,z,h,n in [(-1.05,.78,.12,.9,6),(-.25,.78,.12,.9,4),(-.65,1.3,1.06,.5,6)]:
        for j in range(n):
            b=z+j*h/n
            box(color,4.173,y,b+.009,.009,w-.009,h/n-.01)
            box('dark',4.167,y,b+.012,.003,w-.026,.004)
    for s in [-1,1]:
        box(color,4.17,.62+.174*s,.008,.011,.337,1.937)
        for j in range(6):
            box('dark',4.162,.62+.139*s,1.55+j*.05,.006,.232,.015)
    for x in [-3.18,4.83]:box(color,x,.1,1.019,.011,8.99,.165)
    box(color,.83,4.525,1.019,8.035,.011,.165)
    for x,w in [(-2.877,.68),(3.657,2.28)]:box(color,x,-4.326,1.019,w,.011,.165)
    box(color,4.135,-.65,1.559,.038,1.323,.023)
    box(color,4.48,-.65,1.618,.628,1.334,.008)
    # Racing pennant on rear wall above the stock shelves.
    box('dark',-1.585,4.446,2.464,2.735,.026,.495)
    box(color,-1.585,4.427,2.486,2.692,.015,.451)
    text('353','dark' if i==4 else 'ivory',-1.585,4.416,2.69,.045)
    for s in [-1,1]:
        for j in range(8):
            for l in range(4):
                box('ivory' if (j+l)%2 else 'dark',-1.585+s*(.563+j*.084),4.415,2.542+l*.084,.084,.004,.084)
    emit("paint"+str(i))
for x in [-.796,.796]:
    box('dark',x,0,3.095,.107,4.971,.07)
    box('alloy',x,0,3.062,.139,4.972,.037)
    for offset in [-.032,.032]:
        box('glow',x+offset,0,3.045,.039,4.943,.019)
    for y in [-2.46,-1.54,0,1.54,2.46]:box('dark',x,y,3.038,.163,.039,.042)
emit("lights")
box('dark',0,0,-.019,.324,.057,.038)
for y in [-.016,0,.016]:
    for s in [-1,1]:box('glow',0,y,s*.02,.301,.009,.004)
for x in [-.171,.171]:
    box('paper',x,0,-.028,.039,.08,.056)
    box('rubber',x,0,-.031,.012,.083,.062)
emit("lamp")

# Regulator, coiled hose and impact wrench secured to the left wall.
box('ash',-.151,0,-.249,.083,.486,.498)
box('blue',-.084,0,-.192,.11,.432,.384)
for i in range(7):
    x=-.046+i*.015
    pipe('red',[(x,.175*cos(j*pi/20),.175*sin(j*pi/20)) for j in range(41)],.009,7)
for x in [-.061,.054]:
    pipe('dark',[(x,.192*cos(j*pi/20),.192*sin(j*pi/20)) for j in range(41)],.014)
    for i in range(6):
        a=i*pi/3
        pipe('dark',[(x,0,0),(x,.192*cos(a),.192*sin(a))],.011)
pipe('nickel',[(-.123,0,0),(.095,0,0)],.035)
box('blue',.077,0,-.029,.026,.057,.058)
pipe('red',[(.033,.183,0),(.038,.183,-.378),(.044,.138,-.445),(.057,.022,-.469),(.054,-.093,-.433),(.031,-.19,-.3)],.009)
cyl('brass',.018,-.34,-.28,.031,-.192,8)
cyl('dark',.024,-.28,-.242,.031,-.192,8)
box('alloy',-.024,-.19,-.337,.123,.056,.072)
emit('air')
box('dark',-.186,0,-.17,.062,.235,.349)
box('alloy',-.108,0,-.024,.18,.107,.045)
box('dark',-.018,0,-.116,.053,.042,.13)
box('paper',-.018,0,-.092,.056,.044,.08)
box('dark',0,.01,.016,.081,.15,.072)
box('paper',0,-.007,.019,.084,.127,.066)
pipe('nickel',[(0,.069,.051),(0,.112,.051)],.029)
pipe('dark',[(0,.108,.051),(0,.155,.051)],.017)
cyl('brass',.009,-.144,-.11,-.018,0,8)
for j in range(3):box('dark',.044,-.038+j*.014,.045,.004,.005,.024)
emit('impact')

# Championship display. Raised enamel letters remain legible at desk distance.
box('walnut',0,.154,0,1.434,.138,.712)
box('dark',0,.074,.023,1.402,.036,.651)
for x in [-.701,.701]:
    box('walnut',x,0,0,.053,.346,.741)
    box('brass',x,-.174,.003,.014,.005,.717)
for z in [0,.699]:
    box('oak',0,0,z,1.452,.344,.042)
    box('brass',0,-.175,z+.006,1.452,.009,.009)
for x in [-.412,0,.412]:
    box('glow',x,-.059,.69,.24,.045,.008)
text('RACING','brass',0,.053,.589,.019)
emit('display')
def base(label):
    box('walnut',0,0,0,.243,.171,.068)
    box('dark',0,0,.068,.25,.18,.015)
    box('brass',0,-.086,.009,.18,.005,.05)
    text(label,'dark',0,-.09,.032,.005)
base('PASS')
for x in [-.051,.051]:
    pipe('brass',[(x,0,.091),(x*.6,0,.248)],.014)
cyl('brass',.048,.083,.127)
cyl('nickel',.084,.244,.358,count=36)
for z in [.304,.321,.337]:ring('dark',.083,.085,z,z+.006)
box('dark',0,-.08,.255,.032,.015,.032)
emit('pass')
base('LAP')
pipe('nickel',[(-.079,0,.08),(-.079,0,.423)],.009)
cyl('brass',.014,.419,.441,-.079,0,10)
for i in range(7):
    for j in range(5):
        box('ivory' if (i+j)%2 else 'dark',-.057+i*.031,.016*sin(i*1.2),.248+j*.031,.032,.022,.031)
emit('lap')
base('WIN')
lathe('brass',[(0,.083),(.099,.083),(.1,.105),(.068,.118),(.024,.164),(.024,.236),
(.053,.25),(.098,.299),(.119,.389),(.124,.456),(.114,.456),(.109,.39),(.087,.308),(.046,.265),(0,.263)])
for s in [-1,1]:
    pipe('brass',[(s*.086,0,.302),(s*.145,0,.334),(s*.166,0,.386),(s*.159,0,.418),(s*.114,0,.418)],.012,10)
ring('nickel',.12,.129,.443,.455)
emit('win')
# Rubber-tipped inspection bar supports for the fender and floor.
pipe('nickel',[(.183,0,0),(.332,0,0),(.364,0,-.028),(.364,0,-.211)],.009)
cyl('dark',.022,-.229,-.144,.364,0,16)
cyl('rubber',.053,-.277,-.224,.364,0,20)
emit("lampMount")
for x in [-.171,.171]:
    box('dark',x,0,-.089,.028,.042,.07)
    box('rubber',x,0,-.089,.042,.158,.016)
emit("lampFeet")
