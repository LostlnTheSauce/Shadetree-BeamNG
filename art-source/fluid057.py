"""0.57 fluid evidence. Used oil and coolant in the catch basin, the stream at
the plug and the old spin-on filter, whole or cut open. Metres, Z up.
Basin frame matches maintenance400 m4pan: inner disc r .182, top at .077.
Run from the project directory: python fluid057.py
"""
from pathlib import Path
import json
exec(Path(__file__).with_name("running600.py").read_text().split("def eye(")[0])

# Glossy fluids, a light emulsion and bright flakes that still read under
# the dim light below a car. Existing palette entries are left untouched.
new={'oil057Amber':(.62,.34,.035,.08,.1),'oil057Brown':(.17,.085,.022,.1,.14),
     'oil057Milk':(.60,.49,.34,.02,.42),'oil057Cream':(.74,.64,.48,.02,.5),
     'glint057Silver':(.82,.84,.86,.95,.1),'glint057Copper':(.86,.40,.16,.95,.14),
     'coolant057':(.06,.46,.40,.05,.08),'sheen057':(.20,.12,.04,.25,.12)}
glow={'glint057Silver':[.22,.23,.25],'glint057Copper':[.26,.11,.04]}
file=out/'main.materials.json'
shared=json.loads(file.read_text())
for key,(r,g,b,m,h) in new.items():
    name='stg_'+key
    entry={'name':name,'mapTo':name,'class':'Material','version':1.5,'Stages':[{'baseColorFactor':[r,g,b,1],'metallicFactor':m,'roughnessFactor':h},{},{},{}]}
    if key in glow:entry['Stages'][0].update(emissive=True,emissiveFactor=glow[key])
    materials[name]=shared[name]=entry
file.write_text(json.dumps(shared,indent=2))

def emit(key):save('fluid057'+key)
def scatter(n,rmin,rmax,seed=7):
    """Deterministic points over an annulus, no clumping at the centre."""
    v=seed
    for i in range(n):
        v=v*16807%2147483647;a=v/2147483647*2*pi
        v=v*16807%2147483647;r=rmin+(rmax-rmin)*(v/2147483647)**.5
        yield i,r*cos(a),r*sin(a)

# Pool surface, just above the basin's own dark disc.
for key,mat in [('Amber','oil057Amber'),('Brown','oil057Brown'),('Black','oil'),('Milky','oil057Milk')]:
    cyl(mat,.184,.0772,.0786,count=48)
    if key=='Milky':
        for j,(r0,mat2) in enumerate([(.03,'oil057Cream'),(.07,'oil057Brown'),(.11,'oil057Cream'),(.15,'oil057Cream')]):
            pipe(mat2,[((r0+.004*i)*cos(j*1.7+i*.35),(r0+.004*i)*sin(j*1.7+i*.35),.0789) for i in range(9)],.0022,6)
    emit('Pool'+key)
for key,mats in [('Silver',['glint057Silver']),('Copper',['glint057Copper','glint057Copper','glint057Silver'])]:
    for i,x,y in scatter(64,.01,.16):
        box(mats[i%len(mats)],x,y,.0786,.0034+.0012*(i%3),.0024,.0006)
    emit('Glint'+key)
cyl('coolant057',.184,.0772,.0786,count=48)
emit('Coolant')
for i,x,y in scatter(8,.02,.12,11):
    cyl('sheen057',.016+.004*(i%4),.0786,.0791,x,y,20)
emit('Sheen')

# Stream from the sump plug or petcock. Origin at the opening, falls -Z.
def stream(mat):
    pipe(mat,[(0,0,-.004),(0,0,-.05)],.0055,10)
    pipe(mat,[(0,0,-.05),(0,.002,-.12)],.0042,10)
    pipe(mat,[(0,.002,-.12),(0,.004,-.17)],.0032,10)
    cyl(mat,.005,-.19,-.181,0,.005,10)
for key,mat in [('Amber','oil057Amber'),('Brown','oil057Brown'),('Black','oil'),('Milky','oil057Milk'),('Coolant','coolant057')]:
    stream(mat)
    emit('Drip'+key)
pipe('sheen057',[(.004,0,-.01),(.0035,.002,-.09),(.003,.003,-.15)],.0013,6)
emit('DripSheen')

# Old spin-on filter lying in the basin. Built upright like sump12 oilFilter
# (r .04), then laid along +X with the gasket end outward, resting on Z=0.
def lay(start):
    tilt(start)
    for i in range(start,len(verts)):verts[i]=verts[i]+np.array([0,0,.04])
def gasketEnd(z):
    cyl('dark',.041,z,z+.006,count=28)
    ring('rubber',.028,.036,z+.006,z+.010,28)
    ring('nickel',.009,.0125,z+.006,z+.008,16)
    for i in range(6):
        a=i*pi/3
        cyl('oil',.0035,z+.0061,z+.0066,.02*cos(a),.02*sin(a),8)
s=len(verts)
cyl('ivory',.04,0,.097,count=28)
ring('blue',.0401,.0406,.03,.07,28)
gasketEnd(.097)
# Lowest side after laying is +X here: a wet run back from the gasket.
pipe('oil',[(.0405,0,.104),(.0406,.003,.07),(.0406,-.002,.03),(.0405,.001,.008)],.003,6)
lay(s)
emit('FilterUsed')

# Opened with the can cutter: shorter shell with a bright cut lip, pleats
# facing up for inspection. The cut-off base plate lies beside it, gasket up.
s=len(verts)
cyl('ivory',.04,0,.002,count=28)
ring('ivory',.0385,.04,0,.084,28)
ring('alloy',.0382,.0403,.084,.0855,28)
lathe('paper',[(.017,.004),(.0355,.004),(.0355,.082),(.017,.082),(.017,.004)],count=56,pleat=.0035)
ring('nickel',.0145,.0165,.004,.084,16)
px,py=.035,.095
cyl('dark',.041,0,.005,px,py,28)
lathe('rubber',[(.028,.005),(.036,.005),(.036,.009),(.028,.009),(.028,.005)],px,py,28)
lathe('nickel',[(.009,.005),(.0125,.005),(.0125,.012),(.009,.012),(.009,.005)],px,py,16)
emit('FilterCut')

# Overlays on the exposed pleat face, same frame as FilterCut.
def face(build):
    build()
face(lambda:lathe('oil',[(.017,.0821),(.0356,.0821),(.0356,.0828),(.017,.0828),(.017,.0821)],count=56,pleat=.0035))
emit('PleatsBlack')
def sludge():
    for i,x,y in scatter(16,.019,.034,5):
        cyl('oil057Milk' if i%3 else 'oil057Cream',.0026+.0008*(i%3),.0821,.0834,x,y,8)
face(sludge)
emit('PleatsMilky')
for key,mats in [('Silver',['glint057Silver']),('Copper',['glint057Copper','glint057Copper','glint057Silver'])]:
    def flakes():
        for i,x,y in scatter(70,.018,.0355,3):
            box(mats[i%len(mats)],x,y,.08365,.0019+.0007*(i%3),.00135,.0006)
    face(flakes)
    emit('Pleats'+key)
