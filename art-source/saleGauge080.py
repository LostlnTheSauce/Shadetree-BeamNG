"""Mechanical comparators for on-site seller inspections. Run via ../render143/runtime/python.exe"""
from pathlib import Path
exec(Path('stand062.py').read_text().split('# Welded rails')[0])
# Scale is metric. Camera-facing dial center is at the origin, glass faces -Y.
def axis(k,r,a,b,n=48):
    cyl(k,(0,a,0),(0,b,0),r,n)
def spin(k,r,t,x,z,w,h,depth=.00027):
    make(k,bmesh.ops.create_cube,size=1,matrix=Matrix.Translation((r*sin(t),x,r*cos(t)))@
         Matrix.Rotation(t,4,'Y')@Matrix.Translation((0,0,z))@Matrix.Diagonal((w,depth,h,1)))
def quad(k,p):
    vs=[bm.verts.new(u) for u in p]
    face=bm.faces.new(vs)
    face.material_index=material(k)
    face.normal_update()
    if face.normal.y>0:face.normal_flip()
def arc(k,lo,hi,x,r,s):
    def pt(a,u):return (u*sin(a),x,u*cos(a))
    quad(k,[pt(lo,r),pt(hi,r),pt(hi,s),pt(lo,s)])
# Scale markings on the actual face, including units and separate minor divisions.
glyphs={
 '0':'abcdef','1':'bc','2':'abdeg','3':'abcdg','4':'bcfg','5':'acdfg','6':'acdefg',
 '7':'abc','8':'abcdefg','9':'abcdfg','I':'hi','N':'febcj','M':'febckl','/':'m'}
strokes=dict(a=(0,2,2,2),b=(2,2,2,1),c=(2,1,2,0),d=(2,0,0,0),e=(0,0,0,1),f=(0,1,0,2),
 g=(0,1,2,1),h=(1,0,1,1),i=(1,1,1,2),j=(0,2,2,0),k=(0,2,1,1),l=(1,1,2,2),m=(0,0,2,2))
def label(x,z,text,H):
    for i,c in enumerate(text):
        orig=x+(i-(len(text)-1)*.5)*H*.80
        for n in glyphs[c]:
            xl,zl,xr,zr=strokes[n]
            a=Vector((orig+(xl-1)*H*.275,-.00443,z+(zl-1)*H*.5))
            b=Vector((orig+(xr-1)*H*.275,-.00443,z+(zr-1)*H*.5))
            d=(b-a).normalized()
            v=Vector((-d.z,0,d.x))*.068*H
            a-=d*.053*H
            b+=d*.053*H
            quad('rubber',[a+v,b+v,b-v,a-v])
def face(clutch):
    axis('rubber',.0365,-.0034,.014)
    axis('alloy',.0345,-.0036,-.0032)
    axis('epdm',.0334,-.0038,-.0036)
    # Recessed dial, with the bezel wrapped around it.
    for j in range(48):
        a,b=j*pi/24,(j+1)*pi/24
        arc('ivory',a,b,-.004,.0002,.0325)
    cap=30 if clutch else 12
    n=30 if clutch else 24
    start=-math.radians(132)
    angle=lambda i:start*(1-2*i/n)
    for i in range(n+1):
        labelIt=i%(5 if clutch else 4)==0
        if i<n:
            low=i<(10 if clutch else 6)
            arc('red' if low else 'slate',angle(i),angle(i+1),-.0041,.030,.0318)
        spin('epdm',.0273 if labelIt else .0285,angle(i),-.00435,0,.00076 if labelIt else .00042,.0048 if labelIt else .0023)
        if labelIt:
            t=angle(i)
            label(.0203*sin(t),.0203*cos(t),str(round(i*cap/n)),.0044)
    label(0,-.012,'MM' if clutch else 'IN/32',.0034)
    for i in [-1,1]:
        cyl('alloy',(i*.010,-.0042,0),(i*.010,-.0046,0),.0014,12)
        box('rubber',(i*.010,-.00465,0),(.0019,.0002,.00042),ry=.6)
    for r,z1,z2,k in [(.0061,-.036,-.042,'brass'),(.0046,-.042,-.052,'nickel'),(.0052,-.051,-.054,'epdm')]:
        cyl(k,(0,.005,z1),(0,.005,z2),r,18)
    if not clutch:
        box('alloy',(0,.005,-.055),(.059,.013,.004))
        for side in (-1,1):
            box('dark',(side*.018,.005,-.057),(.019,.013,.001))
    else:
        for j in range(7):cyl('dark',(0,.005,-.042-j*.0013),(0,.005,-.04245-j*.0013),.005,16)
    finish('salePedal080' if clutch else 'saleTread080')
face(False)
face(True)
# Red pointer with a contrasting hub. Pivot at (0,0,0).
quad('red',[(-.00155,-.005,-.007),(.00155,-.005,-.007),(.0003,-.005,.030),(-.0003,-.005,.030)])
axis('dark',.0038,-.0054,-.0047,24)
axis('brass',.0026,-.0058,-.0054,16)
finish('saleNeedle080')
# Ground plunger. +Z withdraws into the sprung sleeve.
cyl('nickel',(0,.005,-.0575),(0,.005,-.018),.0017,14)
cyl('dark',(0,.005,-.058),(0,.005,-.057),.00175,12)
finish('salePin080')
# Section through three grooves for the close-up, referred to the gauge face.
# The base of the grooves is a separate moving piece. Its top meets the plunger.
for j in range(4):
    x=(j-1.5)*.024
    box('rubber',(x,.006,-.0646),(.016,.029,.0142))
    box('ash',(x,.005,-.05797),(.014,.027,.00086))
    for y in [-.002,.010]:
        make('epdm',bmesh.ops.create_cube,size=1,matrix=Matrix.Translation((x,y,-.05775))@Matrix.Rotation(.22*(-1)**j,4,'Z')@Matrix.Diagonal((.014,.0009,.00047,1)))
    for k in [-1,1]:
        cyl('dark',(x+k*.007,-.008,-.05854),(x+k*.007,.020,-.05854),.001,9)
finish('saleBlocks080')
box('epdm',(0,.005,-.0655),(.088,.027,.015))
for x in [-.024,0,.024]:
    box('dark',(x,.005,-.05825),(.008,.027,.0005))
finish('saleGrooves080')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path("saleGauge080.blend").resolve()))
