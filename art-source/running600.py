"""Original 353 suspension and brake assemblies. Coordinates in meters, +X outboard."""
from pathlib import Path
from math import pi,cos,sin
import numpy as np
src=Path(__file__).with_name('models.py').read_text(encoding='utf8')
a=src[:src.index("box('alloy',0,0,0,.205")]
a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
exec(a+src[src.index("def pipe("):src.index("def coupling(")])
def emit(key):
    save('r6'+key)
def spindle(k,r,z,t,y=0,x=0,n=24):
    s=len(verts)
    cyl(k,r,z,t,x,y,n)
    tilt(s)
def tilt(start):
    mat=np.array([[0,0,-1],[0,1,0],[1,0,0]])
    verts[start:]=list(np.array(verts[start:])@mat)
    normals[start:]=list(np.array(normals[start:])@mat)
def flan(k,ri,ro,z,t,n=36):
    s=len(verts);ring(k,ri,ro,z,t,n);tilt(s)
def eye(x,y,z,r=.027):
    pipe('dark',[(x,y-.025,z),(x,y+.025,z)],r)
    pipe('nickel',[(x,y-.03,z),(x,y+.03,z)],r*.45)
    for a in [-1,1]:box('ash',x,y+a*.026,z-.012,.023,.006,.024)
def caps(r,z,t):
    for i in range(5):
        a=i*.4*pi
        spindle('chrome',.005,z,t,r*sin(a),-r*cos(a),8)
for key,w,d in [('lower',.268,.151),('upper',.232,.117)]:
    for s in [-1,1]:
        pipe('ash',[(.015,0,0),(-w*.28,s*d*.27,.01),(-w*.68,s*d*.8,.014),(-w,s*d,.02)],.025 if key=='lower' else .018,8)
        eye(-w,s*d,.02)
    cyl('dark',.043,-.015,.022,count=16)
    cyl('nickel',.017,-.03,.035,count=8)
    if key=='lower':
        cyl('dark',.076,.009,.031,-.135,0,20)
        cyl('ash',.064,.031,.036,-.135,0,20)
    emit(key+'1')
pipe('ash',[(-.04,0,.146),(-.021,0,.078),(0,0,.03),(0,0,-.137)],.028,7)
pipe('ash',[(0,0,0),(-.016,-.067,-.042),(-.023,-.153,-.072)],.017,7)
spindle('alloy',.049,-.041,.04)
spindle('nickel',.018,.04,.087)
for a in [-.14,.143]:cyl('dark',.034,a-.02,a+.02,-.022,0,8)
emit('knuckle1')
for n,m in enumerate(['dark','blue','ember','paper'],1):
    turns=[6,6,7,8][n-1]
    for z in [0,.298]:ring('rubber',.045,.067,z,z+.012,24)
    pipe(m,[(.055*cos(pi*j/10),.055*sin(pi*j/10),.008+.294*j/(turns*20)) for j in range(turns*20+1)],.008,7)
    emit('spring'+str(n))
    for k in ['shock','rearShock']:
        if n>2 and k=='rearShock':continue
        eye(0,0,0,.021)
        cyl('chrome',.009,.019,.341,count=12)
        cyl(m,.021,.003,.18,count=16)
        cyl('ash',.023,.166,.182,count=16)
        cyl('ivory',.0215,.065,.115,count=16)
        cyl(m,.022,.093,.104,count=16)
        cyl('dark',.018,.219,.319,count=16)
        eye(0,0,.338,.019)
        emit(k+str(n))
for n,m in enumerate(['dark','blue','red'],1):
    box(m,0,0,-.063,.114,.166,.136)
    for x in [-.044,.044]:
        for y in [-.063,.063]:cyl('chrome',.009,.073,.082,x,y,6)
    cyl('dark',.048,.064,.086,count=16)
    pipe('ash',[(0,.018,-.031),(0,.102,-.061),(.082,.107,-.09)],.019)
    emit('box'+str(n))
    pipe(m,[(-.564,-.157,.025),(-.53,-.04,0),(-.436,0,0),(-.18,0,-.031),(.18,0,-.031),(.436,0,0),(.53,-.04,0),(.564,-.157,.025)],.014+n*.001,10)
    for s in [-1,1]:
        box('rubber',s*.39,0,-.026,.053,.061,.052)
        box('alloy',s*.39,0,.026,.018,.081,.008)
        cyl('nickel',.009,-.015,.088,s*.564,-.157,10)
        cyl('dark',.016,.049,.071,s*.564,-.157,10)
    emit('sway'+str(n))
spindle('dark',.013,-.414,0)
spindle('nickel',.015,-.24,-.183,n=6)
for x in [-.39,0]:
    cyl('ash',.021,-.014,.018,x,0,12)
    cyl('nickel',.01,.018,.032,x,0,6)
emit('tie1')
for n,m in enumerate(['ash','dark'],1):
    for j in range(4+n):
        half=.635-.089*j
        pipe(m,[(0,half*t/10,.101*(half*t/6.35)**2-.011*j) for t in range(-10,11)],.013,6)
    for sign in [-1,1]:
        spindle('dark',.026,-.03,.03,sign*.635,-.103,12)
        spindle('nickel',.013,-.034,.034,sign*.635,-.103,8)
        for x in [-.034,.034]:
            box('ash',x,sign*.635,.091,.012,.045,.135)
        spindle('dark',.022,-.051,.051,sign*.635,-.211,10)
        spindle('nickel',.012,-.061,.061,sign*.635,-.211,6)
        box('dark',0,sign*.635,.225,.106,.097,.021)
        for y in [-.048,.048]:
            cyl('nickel',.006,-.076,.131,.024*sign,y,8)
    box(m,0,0,-.068,.087,.132,.015)
    emit('leaf'+str(n))
spindle('dark',.045,-.664,.664)
spindle('ash',.134,-.116,.116,n=14)
for sign in [-1,1]:
    x=sign*.644
    spindle('dark',.081,x-.021,x+.021)
    box('ash',sign*.55,0,-.077,.095,.144,.038)
emit('axle1')
for k in ['hub','rearHub']:
    spindle('dark',.021,-.055 if k=='hub' else -.58,.061)
    spindle('ash',.067,-.007,.019)
    flan('nickel',.03,.045,.019,.029,24)
    caps(.057,.016,.097)
    emit(k+'1')
for n in [1,2]:
    rad=.142 if n==1 else .153
    flan('nickel',.084,rad,-.021,-.014)
    flan('nickel',.084,rad,-.009,-.002)
    flan('ash',.084,rad-.006,-.014,-.009)
    spindle('dark',.086,-.021,.008)
    flan('alloy',.043,.083,.008,.01,24)
    if n==2:
        for j in range(32):
            a=j*pi/16
            for r in [.106,.127,.143]:spindle('dark',.003,-.003,0,r*sin(a),r*cos(a),6)
    emit('disc'+str(n))
    m='ash' if n==1 else 'paper'
    box(m,0,-.017,-.061,.081,.052,.119)
    for z in [-.043,.046]:
        spindle(m,.03,-.035,.04,-.003,-z,12)
        spindle('dark',.009,.039,.047,-.009,-z,6)
    box('nickel',.043,-.031,-.031,.007,.025,.065)
    if n==2:
        for z in [-.02,0,.02]:box('red',.047,-.031,z,.004,.014,.006)
    emit('caliper'+str(n))
for n,m in enumerate(['dark','blue','red','brass'],1):
    for x in [-.037,.027]:
        box('rubber',x,0,-.051,.011,.037,.098)
        box(m,x+.006,0,-.046,.003,.039,.089)
    emit('pad'+str(n))
    for j in [-1,1]:
        pipe(m,[(0,j*.101*cos(x*.109),.101*sin(x*.109)) for x in range(-11,12)],.016,7)
        pipe('rubber',[(0,j*.114*cos(x*.109),.114*sin(x*.109)) for x in range(-10,11)],.01,6)
        pipe('nickel',[(0,-.08,j*.066),(0,.08,j*.066)],.003)
    emit('shoe'+str(n))
for n,m in enumerate(['dark','blue','ash'],1):
    spindle(m,.128,-.054,.012,n=36)
    for i in range(n+2):flan('alloy',.123,.134,-.05+i*.012,-.046+i*.012)
    flan('ash',.07,.113,.012,.016)
    emit('drum'+str(n))
spindle('dark',.023,-.046,.026)
pipe('alloy',[(0,-.046,0),(0,.046,0)],.017)
emit('cylinder1')
for k in ['hose','rearHose']:
    pipe('rubber',[(0,0,0),(-.037,-.026,.024),(-.075,-.064,.101),(-.146,-.062,.163),(-.237,0,.177)],.007,9)
    spindle('brass',.012,-.017,.012,n=6)
    emit(k+'1')
pipe('dark',[(0,-.066,0),(0,.013,0)],.094,20)
box('alloy',0,.064,-.024,.075,.174,.046)
box('ivory',0,.065,.023,.074,.147,.052)
for y in [.021,.109]:cyl('dark',.027,.074,.094,0,y,14)
emit('master1')
cyl('brass',.008,-.012,.006,count=6)
cyl('red',.005,.006,.017,count=8)
emit('bleed')
spindle('paper',.011,-.005,.018,n=6)
emit('bolt')
# Alignment console with alignment bars, task display and wheel targets.
for name,m,w,h in [('align','blue',.627,.843),('balance','denim',.512,.913),('changer','red',.616,.761)]:
    box('rubber',0,0,.022,w+.024,.58,.047)
    box(m,0,0,.066,w,.547,h-.066)
    box('dark',0,0,h,w+.028,.564,.037)
    for j in range(7):box('rubber',0,-.275,.172+j*.025,w*.59,.005,.013)
    for j,k in enumerate(['paper','red','blue']):
        box('dark',-.141+j*.141,-.281,h-.122,.078,.033,.061)
        box(k,-.141+j*.141,-.306,h-.109,.035,.023,.038)
    if name=='align':
        box('dark',0,.103,h,.061,.066,.531)
        box('dark',0,.042,1.036,.59,.097,.356)
        box('glass',0,-.01,1.062,.545,.008,.302)
        for x in [-.147,.147]:
            for j in range(3):
                box('slate',x,-.019,1.112+j*.073,.21,.006,.023)
                box('glow',x+.014*j,-.023,1.109+j*.073,.026,.006,.026)
        for j in range(9):box('alloy',-.185+.042*j,-.142,.882,.034,.121,.006)
    elif name=='balance':
        spindle('chrome',.031,-.494,-.21,x=-.794)
        spindle('dark',.076,-.265,-.164,x=-.794)
        box('dark',0,.08,.951,.41,.216,.205)
        box('glass',0,-.033,.992,.361,.012,.129)
        for j in range(5):box('paper',-.12+j*.06,-.041,1.027,.026,.011,.045)
        pipe('dark',[(-.33,.312,.789),(-.33,.307,1.075),(-.33,.161,1.193),(-.33,-.211,1.21)],.032)
    else:
        cyl('alloy',.218,.803,.847,count=16)
        for x in [-.13,.13]:
            for y in [-.13,.13]:box('dark',x,y,.842,.061,.068,.047)
        box('oxblood',0,.319,0,.134,.09,1.443)
        box('dark',0,.162,1.365,.118,.428,.091)
        cyl('chrome',.021,1.086,1.437,0,-.029,16)
        box('brass',0,-.042,1.064,.066,.061,.029)
        for x in [-.179,0,.179]:box('dark',x,-.351,.062,.085,.213,.034)
    emit(name)
# Bench-type hydraulic shop press with jack and cross beam.
for x in [-.24,.24]:
    box('blue',x,0,.045,.065,.086,1.566)
    box('dark',x,0,.014,.117,.49,.056)
    for j in range(9):box('dark',x,-.046,.206+j*.078,.022,.011,.029)
for z in [.773,1.491]:box('denim',0,0,z,.593,.118,.083)
cyl('red',.051,1.256,1.486,count=16)
cyl('chrome',.024,1.051,1.252,count=16)
cyl('dark',.052,1.033,1.054,count=18)
for x in [-.08,.08]:box('ash',x,0,.856,.105,.13,.025)
pipe('nickel',[(.024,-.035,1.382),(.205,-.174,1.53)],.012)
pipe('rubber',[(.142,-.128,1.479),(.205,-.174,1.53)],.016)
emit('press')
lathe('nickel',[(.188,-.108),(.198,-.108),(.198,-.093),(.175,-.089),(.175,.089),(.201,.093),(.201,.109),(.187,.109),(.167,.09),(.167,-.09),(.188,-.108)])
cyl('ash',.071,.027,.064,count=32)
for i in range(5):
    a=i*pi*.4
    pipe('alloy',[(.055*cos(a),.055*sin(a),.047),(.17*cos(a),.17*sin(a),.077)],.024,7)
emit('rim')
lathe('rubber',[(.188,-.082),(.248,-.116),(.299,-.106),(.319,-.089),(.319,.089),(.299,.106),(.248,.116),(.188,.082),(.202,.072),(.289,.076),(.289,-.076),(.202,-.072),(.188,-.082)])
for j in range(4):
    z=-.081+j*.043
    ring('rubber',.315,.325,z,z+.036,48)
emit('tire')
# Four-link conversion, preserving the two native arm pickup pairs.
for x,y,z,dx,dy,dz in [(0,0,0,.012,.518,.008),(-.082,.043,.204,-.244,.403,.183)]:
    pipe('dark',[(x,y,z),(dx,dy,dz)],.026,8)
    pipe('ash',[(x,y,z),(.44*dx+.56*x,.44*dy+.56*y,.44*dz+.56*z)],.029,8)
    for xx,yy,zz in [(x,y,z),(dx,dy,dz)]:
        spindle('rubber',.036,xx-.041,xx+.041,yy,-zz,12)
        spindle('nickel',.013,xx-.049,xx+.049,yy,-zz,8)
previous=list(verts)
materialsPerTri=[(m[4:],ids.copy()) for m,ids in faces.items()]
emit('leaf3')
for m,ids in materialsPerTri:
    for j in range(0,len(ids),3):
        tri(m,*[(-previous[k][0],previous[k][1],previous[k][2]) for k in ids[j:j+3][::-1]])
emit('leafLH')
for n,m in enumerate(['dark','red','paper','denim'],3):
    eye(0,0,0,.021)
    cyl('chrome',.014,.021,.331,count=12)
    cyl('alloy',.027,.037,.189,count=16)
    for z in [.078,.282]:ring('nickel',.011,.054,z,z+.012,20)
    pipe(m,[(.045*cos(j*pi/9),.045*sin(j*pi/9),.093+.18*j/108) for j in range(109)],.007,7)
    cyl('dark',.029,.263,.326,count=18)
    eye(0,0,.337,.019)
    if n>=4:
        pipe('brass',[(0,.028,.294),(.015,.075,.278),(.002,.083,.259)],.006,8)
        cyl(m,.021,.16,.26,0,.084,12)
    emit('rearShock'+str(n))
# Laminated wheel cribs support a bare shell between sessions.
for i in range(3):
    for s in [-1,1]:
        if i%2:box('oak',s*.081,0,.006+.064*i,.071,.249,.064)
        else:box('wood',0,s*.079,.006+.064*i,.255,.07,.064)
box('rubber',0,0,.198,.206,.204,.017)
emit('crib')
# Mounted alternatives reuse our original rim patterns, with the tire
# radius and width matched to their 353 native tire slots.
wheelSource=Path(__file__).with_name("undercar500.py").read_text(encoding="utf8")
wheelSource=wheelSource[wheelSource.index("def radial("):wheelSource.index("for i,(w,r,n) in enumerate")]
wheelSource=wheelSource.replace("def wheel(i,w,r,count,name):","def remount(i,w,r,count,name,h,tread):")
wheelSource=wheelSource.replace("h=.31 if i<3 else .323 if i!=5 else .334","")
wheelSource=wheelSource.replace("if i==5:", "if tread==5:").replace("3 if i==4 else 5 if i!=6","3 if tread==4 else 5 if tread!=6").replace("if i==1: ring","if False: ring")
wheelSource=wheelSource.replace("if i in (4,5,6):","if tread in (4,5,6):").replace("if i!=6 else 'paper'","if tread!=6 else 'paper'")
wheelSource=wheelSource.replace("count=64)","count=40)").replace("around(40)","around(32)")
def around(n,offset=0):
    return (2*pi*i/n+offset for i in range(n))
exec(wheelSource)
for rim,design,radius,spokes,profiles in [
 (1,1,.178,12,[(.29,.088,2),(.317,.093,1)]),
 (2,2,.191,8,[(.338,.105,1),(.29,.098,5)]),
 (3,3,.216,5,[(.315,.113,6),(.33,.111,1)]),
 (4,4,.191,5,[(.343,.144,5),(.322,.138,3)]),
 (5,5,.191,8,[(.333,.141,4),(.322,.138,3)]),
 (6,6,.216,12,[(.315,.113,3),(.33,.111,1)]),
 (7,4,.191,5,[(.35,.067,4)]),
 (8,5,.191,8,[(.306,.11,5),(.305,.113,3),(.305,.113,1)])]:
    for version,(radiusT,widthT,tread) in enumerate(profiles,1 if rim==8 else 2):
        remount(design,widthT,radius,spokes,'mount%d_%d'%(rim,version),radiusT,tread)
# Covered tire work station at the right jamb, local +Y into the wall.
box('dark',0,0,0,2.417,1.051,.022)
box('ash',0,0,.022,2.401,1.027,.009)
for x in [-1.167,1.167]:
    box('dark',x,.399,.019,.073,.078,2.336)
    box('nickel',x,.39,.127,.089,.089,.107)
    box('dark',x,-.189,2.307,.074,1.295,.067)
    pipe('ash',[(x,.393,1.922),(x,-.091,2.321)],.033,6)
    for z in [.241,1.72,2.128]:
        box('slate',x,.379,z,.101,.068,.201)
        box('chrome',x,.339,z+.086,.025,.014,.023)
box('dark',0,.402,.093,2.309,.048,1.878)
for j in range(-20,21):
    box('slate',j*.055,.371,.125,.018,.021,1.761)
box('blue',0,.326,1.806,2.355,.056,.108)
box('red',0,.289,1.823,2.332,.022,.027)
box('alloy',0,-.224,2.369,2.473,1.355,.054)
for j in range(-11,12):
    box('ash',j*.105,-.224,2.422,.023,1.355,.021)
for x in [-.655,.655]:
    box('chrome',x,-.461,2.307,1.09,.122,.056)
    for y in [-.434,-.49]:box('glow',x,y,2.281,1.032,.044,.027)
# Anchored air rail and short service hoses.
pipe('brass',[(-1.026,.325,.706),(1.047,.325,.706)],.012)
for x in [-.883,.217,.847]:
    cyl('nickel',.016,.659,.754,x,.324,12)
    pipe('rubber',[(x,.324,.688),(x,.255,.537),(x-.045,.21,.467),(x-.097,.175,.443)],.009,7)
for i in range(19):box('paper',-1.134+.126*i,-.494,.032,.069,.037,.002)
emit('serviceBay')
