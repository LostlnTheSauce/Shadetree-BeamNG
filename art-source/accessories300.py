"""Generate 353 accessory and exhaust assets, preserving shared material files."""
import ast
from pathlib import Path
from math import sin, cos, pi, asin, hypot
import numpy as np
import json
# Reuse just the shared primitives without invoking an entire workshop rebuild.
out=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((out/'main.materials.json').read_text())
verts=[]; normals=[]; faces={}
src=ast.parse(Path('models.py').read_text())
for fn in src.body:
    if isinstance(fn,ast.FunctionDef) and fn.name in ('tri','lathe','cyl','box','save','pipe'):
        exec(compile(ast.Module(body=[fn],type_ignores=[]),'models.py','exec'))

def axial(m,r,y0,y1,x=0,z=0,n=32):
    i=len(verts)
    cyl(m,r,y0,y1,x,-z,n)
    for j in range(i,len(verts)):
        verts[j]=[verts[j][0],verts[j][2],-verts[j][1]]
        normals[j]=[normals[j][0],normals[j][2],-normals[j][1]]
def angles(n):
    return [2*pi*i/n for i in range(n)]
def bolts(n,r,y,mat='chrome',size=.005):
    for a in angles(n):axial(mat,size,y,y+.005,r*cos(a),r*sin(a),6)
def hoop(m,r,y,size):
    p=[(r*cos(a),y,r*sin(a)) for a in angles(32)]
    pipe(m,p+p[:1],size,8)

# Twisted swept blades. The root is riveted to a staggered hub.
for clutch in (False,True):
    axial('dark',.022,-.076,.006)
    axial('nickel',.046,-.021,.015)
    axial('alloy',.048 if clutch else .029,.015,.044 if clutch else .023)
    if clutch:
        for a in angles(28):
            pipe('chrome',[(r*cos(a),.044,r*sin(a)) for r in [.017,.047]],.0026,6)
        hoop('brass',.011,.046,.002)
    else:
        bolts(4,.021,.023)
    for a in angles(7 if clutch else 5):
        def p(i,j,t):
            r=.028+i*.028
            k=.021+j*.061 if i==6 else .003*i+j*(.025+.009*i)
            return (r*cos(a)-k*sin(a),.006+t+j*(.012+i*.004),r*sin(a)+k*cos(a))
        for i in range(6):
            for j,t,J,T in [(-.5,0,.5,0),(.5,0,.5,.002),(.5,.002,-.5,.002),(-.5,.002,-.5,0)]:
                q=[p(i,j,t),p(i+1,j,t),p(i+1,J,T),p(i,J,T)]
                m='dark' if not clutch else 'nickel'
                tri(m,*q[:3]);tri(m,q[0],*q[2:])
        u,v,w,h=p(6,-.5,0),p(6,.5,0),p(6,.5,.002),p(6,-.5,.002)
        tri(m,u,v,w);tri(m,w,h,u)
        for k in [-.008,.008]:
            axial('brass',.003,.008,.014,.039*cos(a)-k*sin(a),.039*sin(a)+k*cos(a),8)
    save('auxClutch' if clutch else 'auxFan')

for race in (False,True):
    m='chrome' if race else 'dark'
    r=.052 if race else .061
    axial(m,r,-.030,.006)
    for y in [-.019,-.009,.005]: hoop(m,r,y,.0025)
    for a in angles(6):
        axial('rubber',.011,.006,.0068,.65*r*cos(a),.65*r*sin(a),16)
    axial('alloy',.020,.006,.012)
    axial('chrome',.012,.012,.020,n=6)
    bolts(3,.017,.012,'brass',.0035)
    save('auxRace' if race else 'auxPulley')

# Alternator vents and stator windings behind the ribbed end bells.
axial('alloy',.065,-.144,-.041)
axial('dark',.066,-.114,-.080)
for y in [-.108,-.102,-.096,-.090,-.084]: hoop('brass',.066,y,.002)
for i in angles(18):
    x,z=.049*cos(i),.049*sin(i)
    axial('rubber',.008,-.042,-.040,x,z,10)
    pipe('nickel',[(r*cos(i),y,r*sin(i)) for r,y in [(.067,-.080),(.067,-.045),(.027,-.024)]],.0034,6)
axial('nickel',.030,-.040,-.008)
axial('dark',.031,-.008,.021)
for y in [-.006,.009,.020]:hoop('chrome',.031,y,.0024)
axial('chrome',.011,.021,.034,n=6)
for x in [-.07,.07]:
    box('alloy',x,-.080,-.011,.033,.038,.022)
    axial('chrome',.007,-.064,-.051,x,0,6)
pipe('dark',[(.1,-.12,-.09),(.07,-.082,0),(.11,-.106,-.021)],.013)
axial('red',.012,-.153,-.142,.030,.023)
axial('brass',.006,-.163,-.153,.030,.023)
save('auxAlternator')
# Alternator belt around secondary drive. The long sections are tangent
# to both pulleys. The shorter underdrive pulley has a different tangent.
x,z=-.226,.233
phi=np.arctan2(z,x)
for label,diam in [('auxBelt',.061),('auxSportBelt',.052)]:
    theta=np.arccos((diam-.032)/hypot(x,z))
    P=[]
    for xc,zc,r,a0,a1 in [(0,0,diam,phi+theta,phi+2*pi-theta),(x,z,.032,phi-theta,phi+theta)]:
        for a in np.linspace(a0,a1,21):
            P.append((xc+r*cos(a),.430,-.379+zc+r*sin(a)))
    pipe('rubber',P+P[:1],.005,8)
    save(label)

axial('dark',.053,-.106,.042)
for y in [-.109,-.098,.030]:axial('nickel',.055,y,y+.009)
axial('alloy',.041,-.167,-.108)
axial('nickel',.027,-.085,.029,0,.067)
for x in [-.012,.012]:
    axial('rubber',.010,.028,.039,x,.067)
    axial('brass',.006,.039,.053,x,.067,6)
axial('alloy',.042,.039,.058)
axial('nickel',.016,.058,.066)
bolts(4,.034,.058)
box('ivory',0,-.051,.052,.029,.034,.001)
save('auxStarter')

for race in (False,True):
    r=.049 if race else .040
    m='nickel' if race else 'alloy'
    pipe(m,[(-.10,0,.014),(-.046,0,.014),(0,0,0)],.019)
    cyl(m,r,-.025,.025,count=32)
    cyl('red' if race else 'dark',r+.004,-.005,.005,count=32)
    cyl(m,r*.8,-.037,-.025,count=24)
    cyl(m,r*.65,.025,.043,count=24)
    for a in angles(6):
        cyl('chrome',.004,.025,.032,r*.84*cos(a),r*.84*sin(a),6)
    for sign in [-1,1]:
        pipe('brass',[(sign*.014,r*.5,-.016),(sign*.014,r+.012,-.016),(sign*.027,r+.023,-.016)],.007,8)
    save('auxFuel' if race else 'auxPump')

def smooth(p):
    v=np.array(p,dtype=float)
    for _ in range(2):
        v=np.concatenate(([v[0]],np.stack([.75*v[:-1]+.25*v[1:],.25*v[:-1]+.75*v[1:]],axis=1).reshape(-1,3),[v[-1]]))
    return list(v)
for kind in ('Iron','Short','Long'):
    iron=kind=='Iron'
    tube='ash' if iron else 'nickel' if kind=='Short' else 'chrome'
    box('ash',.006,0,-.028,.012,.51,.056)
    for i,y in enumerate([-.204,-.068,.068,.204]):
        for off in [-.034,.034]:
            pipe('brass',[(.012,y+off,0),(.021,y+off,0)],.006,6)
            box('brass',.021,y+off,-.004,.001,.009,.008)
        if iron:
            path=[(0,y,0),(.051,y,-.008),(.058,y,-.064)]
        elif kind=='Short':
            path=[(0,y,0),(.062,y,-.003),(.074+.016*i,y-.01,-.068),(.084+.018*i,y-.067,-.102),(.102+.015*(i%2),-.21,-.167-.026*(i//2))]
        else:
            path=[(0,y,0),(.065,y,0),(.074+.021*i,y,-.063),(.081+.021*i,y-.01,-.21+.018*i),(.093+.021*i,y-.070,-.286+.014*i),(.120+.036*(i%2),-.348,-.282+.034*(i//2)),(.120+.036*(i%2),-.407,-.282+.034*(i//2))]
        pipe(tube,smooth(path),.022,14)
    if iron:
        pipe(tube,smooth([(.058,.22,-.064),(.058,-.232,-.064),(.067,-.277,-.17)]),.037,18)
        axial(tube,.037,.216,.222,.058,-.064,18)
    x,y,z={'Iron':(.067,-.277,-.17),'Short':(.11,-.21,-.18),'Long':(.138,-.407,-.265)}[kind]
    axial(tube,.053,y-.084,y+.028,x,z)
    axial('alloy',.063,y-.096,y-.082,x,z,12)
    axial('rubber',.044,y-.098,y-.096,x,z)
    for a in angles(3):axial('brass',.005,y-.102,y-.076,x+.054*cos(a),z+.054*sin(a),6)
    # Reflect Y before the left bank's 180 degree yaw so both collectors
    # exit towards the bellhousing. Reverse winding to preserve normals.
    mirrored=[(k[4:],[(verts[i][0],-verts[i][1],verts[i][2]) for i in ids]) for k,ids in faces.items()]
    save('aux'+kind)
    for k,points in mirrored:
        for j in range(0,len(points),3):tri(k,points[j],points[j+2],points[j+1])
    save('aux'+kind+'Left')
