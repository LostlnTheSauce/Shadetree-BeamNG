"""353 cooling system pump, seals and leak evidence. Work in model-space metres.
A falling gauge shows a leak, a cold downstream hose indicates no flow.
References: https://www.hella.com/techworld/us/technical/car-cooling-system/rinsing-and-ventilating-cooling-system/
https://www.hella.com/techworld/au/technical/car-cooling-system/cooling-system-check/
"""
from pathlib import Path
from math import cos,sin,pi
exec(Path("running600.py").read_text().split("def eye(")[0])
def finish(name): save('cool550'+name)

# Blue hand pump beside the gauges. The pointer is animated separately.
cyl("rubber",.041,0,.026,0,.032,40)
cyl("nickel",.039,.026,.029,0,.032,40)
cyl("ivory",.036,.029,.030,0,.032,40)
for i in range(31):
    a=(1.25-i*1.5/30)*pi
    def p(r):return (r*cos(a),.032+r*sin(a),.031)
    pipe("red" if i>=25 else "blue" if i==24 else "rubber",[p(.022 if i%2==0 else .027),p(.033)],.00088,6)
cyl("nickel",.004,.030,.034,0,.032,12)
for m,y,end,r in [('brass',-.002,-.020,.007),('blue',-.015,-.077,.015),('nickel',-.074,-.085,.008)]:
    pipe(m,[(0,y,.015),(0,end,.015)],r,16)
for y in [-.019,-.026,-.065,-.073]:pipe("rubber",[(0,y,.015),(0,y-.003,.015)],.0155,14)
pipe('rubber',[(-.032,-.085,.015),(.032,-.085,.015)],.007,12)
pipe('brass',[(.012,-.044,.015),(.026,-.044,.015)],.006,14)
save('p5coolGauge')
pipe('red',[(-.005,0,0),(.027,0,0)],.00165,6)
save('p5needle550')
# Gasket frame with a rounded outer edge and bolt bores.
def cover(torn):
    # Each eyelet clears the 52 and 55 mm cover bolt centres (service.lua).
    for side in [-1,1]:
        x=.06*side
        for y,t in [(-.284,-.153),(-.137,.137),(.153,.284)]:
            if torn and t==.137 and x>0:
                box('walnut',x,-.050,0,.016,.174,.004)
                box('walnut',x,.097,0,.016,.080,.004)
                pipe('grain',[(x,.034,.002),(x+.003,.04,.002),(x+.009,.046,-.007)],.0045,8)
                pipe('oil',[(x,.059,.002),(x-.007,.054,.001),(x-.009,.046,-.004)],.004,8)
            else:box('walnut',x,(y+t)/2,0,.016,t-y,.004)
        for y in [-.145,.145]:
            lathe('grain',[(.006,0),(.014,0),(.014,.004),(.006,.004),(.006,0)],side*.0535,y,24)
    for y in [-.289,.289]:box('walnut',0,y,0,.135,.012,.004)
    finish('CoverTorn' if torn else 'CoverSeal')
cover(False)
cover(True)
# Folded radiator core and replacement thermostat element.
box('dark',0,0,.005,.568,.303,.032)
for i in range(67):
    x=(i-33)*.0083
    box('nickel',x,0,.037,.0015,.302,.003)
for x in [-.292,.292]:box('brass',x,0,0,.020,.310,.046)
for y in [-.15,.15]:box('alloy',0,y,0,.57,.007,.043)
finish('Core')
ring('alloy',.018,.031,.007,.010,40)
cyl('brass',.008,0,.047)
cyl('nickel',.022,.010,.012)
pipe('chrome',[(.014*cos(i*pi/8),.014*sin(i*pi/8),.012+i*.00042) for i in range(65)],.0014,6)
for s in [-1,1]:
    box('alloy',s*.017,0,.01,.004,.009,.036)
box('nickel',0,0,.044,.038,.009,.003)
finish('Wax')
def drops(x,y,z,length):
    pipe('denim',[(x,y,z),(x+.002,y,z-length*.5),(x-.002,y,z-length)],.0025,7)
    cyl('glass',.004,z-length-.006,z-length+.002,x-.002,y,10)
# Streaks align with the outer face of the pump hub and vent.
pipe('faded',[(.020,.055,-.020),(.016,.054,-.030),(.011,.052,-.038),(.015,.043,-.049),(.011,.039,-.060)],.005,8)
pipe('dark',[(.021,.057,-.018),(.018,.057,-.026)],.0035,8)
drops(.014,.044,-.048,.032)
finish('Vent')
# The wax capsule has jammed. Scale at the water neck remains visible when removed.
for j in range(13):
    a=pi*j/6
    cyl(['walnut','faded','grain'][j%3],.003+.001*cos(8*a),.016+.012*sin(a),.022+.012*sin(a),.012*cos(a),.058,8)
finish('Scale')
# Fluids collect along the outer edge of the valley and wick into the embossing.
for s in [-1,1]:
    z=.003 if s>0 else -.001
    path=[(.013,.106,z),(.017,.109,z),(.019,.106,z),(.024,.112,z),(.031,.107,z)]
    pipe("walnut",path,.0034,6)
    pipe("oil",[(x,y,z+s*.002) for x,y,z in path],.002,6)
    pipe("grain",[(.023,.111,z),(.032,.115,z+s*.003),(.036,.118,z+s*.004)],.0018,7)
finish('Intake')
# Frayed sealing lip on both faces. The oil trail persists on removal.
for s in [-1,1]:
    path=[(.012,.008*s,-.027),(.017,.009*s,-.029),(.018,.008*s,-.035),(.022,.008*s,-.039)]
    pipe("grain",path,.0031,7)
    pipe("oil",[(x,y+.002*s,z) for x,y,z in path],.0018,7)
    pipe('walnut',[(.014,.008*s,-.029),(.017,.009*s,-.027),(.019,.012*s,-.018)],.0024,7)
finish('Lip')
for flank in [-1,1]:
    z=.005 if flank>0 else -.002
    path=[(-.169,.002,z),(-.181,-.007,z),(-.181,-.002,z),(-.195,-.009,z)]
    pipe("grain",path,.0038,7)
    pipe("oil",[(x,y,z+.0025*flank) for x,y,z in path],.0022,7)
    pipe("rubber",[(-.186,-.002,z),(-.193,-.004,z),(-.196,.019,z+.011*flank)],.0035,7)
finish('Rail')
pipe("oil",[(-.192,-.027,.002),(-.194,-.006,.001),(-.190,.023,0)],.004,7)
for y,l in [(-.011,.038),(.004,.019)]:
    pipe('oil',[(-.194,y,.001),(-.192,y,-.008),(-.171,y,-.016),(-.170,y,-l)],.003,7)
    cyl('oil',.004,-l-.005,-l+.002,-.17,y,8)
finish('Sump')
pipe('oil',[(.067,.025,0),(.069,.051,.003),(.07,.065,-.012),(.069,.055,-.034)],.0045,8)
cyl("oil",.005,-.042,-.034,.069,.055,8)
finish('CamBox')
for s in [-1,1]:
    pipe("grain",[(.045,.002+s*.003,-.224),(.05,.001+s*.003,-.220),(.058,.001+s*.003,-.219),(.060,.001+s*.003,-.221)],.0033,7)
    pipe("oil",[(.047,.002+s*.006,-.222),(.053,.002+s*.006,-.220),(.057,.002+s*.006,-.218)],.002,7)
finish('Timing')
# The first bends do not move when the radiator ends come loose.
for upper in [True,False]:
    center=np.array([.118,.46,.032] if upper else [-.188,.43,-.352])
    direction=np.array([.98,.17,-.04] if upper else [-.72,.40,-.57])
    direction/=np.linalg.norm(direction)
    u=np.cross(direction,[0,0,1]);u/=np.linalg.norm(u)
    z=np.cross(u,direction)
    for j in (-1,1):
        path=[center+direction*(i*.008)+z*j*(.023-.002*abs(i)/3) for i in range(-3,4)]
        pipe("scuff",path,.004,8)
        pipe("rubber",[p+j*z*.003 for p in path],.0021,7)
        for i in (-2,-1,0,1,2):
            p=path[i+3]+j*z*.004
            pipe("faded",[p+u*.0022,p-u*.0022+direction*.0014],.00085,6)
    for i in (-1,1):
        pipe("oil",[center+direction*(i*.021+.001*sin(j))+(.021+.001*cos(2*j))*(u*cos(j*pi/9)+z*sin(j*pi/9)) for j in range(20)],.0016,6)
    finish("Upper" if upper else "Lower")
drops(0,0,0,.043)
finish("Drop")
# Part bounds are merged so the other build generators retain their entries.
import bounds1000 as dims
import re
text=dims.out.read_text()
for path in sorted([*out.glob("stg_*550*.dae"),out/"stg_p5coolGauge.dae"]):
    key=path.stem[4:]
    if not (key.startswith("cool550") or key in ("p5coolGauge","p5needle550")):continue
    v=np.asarray(dims.positions(path));a=v.min(axis=0);b=v.max(axis=0)
    vals=[(a[0]+b[0])/2,(a[1]+b[1])/2,a[2],*(b-a)]
    line='  ["'+key+'"]={'+','.join(f'{k}={dims.num(v)}' for k,v in zip('xyz wlh'.replace(' ',''),vals))+'},'
    text=re.sub(r'^  \["'+key+r'"\].*\n','',text,flags=re.M)
    text=text.replace("local M = {\n","local M = {\n"+line+"\n")
dims.out.write_text(text,encoding="utf8",newline="\n")
