"""353 hardware. Regenerate from work/Shadetree with Python and NumPy.
Photo references, for geometry and finishes only:
 https://www.hotrod.com/how-to/three-ways-to-pick-up-power-with-your-350-chevy-engine
 https://inthegaragemedia.com/how-to-decoding-a-small-block-chevy-engine/
Dimensions below in millimetres. Mounted hardware travels independently. Shelf
assemblies include the captive hardware and use their existing saved footprint.
"""
from pathlib import Path
import math,json
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def B('):src.index('def hexhead')])

def flange(r):
    # Shaft below the washer remains in the seat at full extension.
    L('steel807',0,0,[(0,-14),(r*.49,-14),(r*.49,0),(r+2,0),
                      (r+2,1),(r+1.35,1.55),(0,1.55)],16)

def screw(r,h):
    flange(r)
    L('zinc',0,0,[(0,1.5),(r*.88,1.5),(r,2.15),(r,h-.8),(r*.86,h),(0,h)],6)
    for a in around(3):
        radial('steel807',a,r*.48*.001,(h+.08)*.001,r*.36*.001,.0008,.00016)

def rodnut():
    flange(7.45)
    L('zinc',0,0,[(0,1.5),(6.8,1.5),(7.45,2),(7.45,8.5),(6.4,9),(0,9)],6)
    L('phosphate',0,0,[(0,9),(4.8,9),(4.8,9.4),(4.2,9.4),(4.2,11),(3.5,11.6),(0,11.6)],12)

def pivot():
    # Dark polylock barrel and bright wrench flats, Allen keyway in top.
    L("phosphate",0,0,[(0,-13),(5,-13),(5,0),(8,0),(8,5),(7.4,6),(0,6)],16)
    L("zinc",0,0,[(0,5),(8.1,5),(9.35,6),(9.35,11.7),(8,12.5),(0,12.5)],6)
    L("phosphate",0,0,[(0,12.5),(5.6,12.5),(5,13.0),(0,13.0)],16)
    C("epdm",3.4,13.0,13.15,n=6)

for label,fn in (('capBolt',lambda:screw(9.55,10)),('lidBolt',lambda:screw(6.5,7)),('rodNut',rodnut),('lockNut',pivot)):
    fn()
    save(label+'1100')

def flipped(fn,x,y,z):
    i=len(verts)
    fn()
    verts[i:]=list(np.array(verts[i:])*[1,-1,-1]+np.array([x,y,z])*.001)
    normals[i:]=list(np.array(normals[i:])*[1,-1,-1])

def rocker(loose):
    # Split fork for the roller, central clearance, trunnion with machined
    # end rings, short pushrod cup. Valve/pushrod axes at +38 and -25.
    for j in (-1,1):
        cast('zinc',5,11.8*j,-6,72,5.6,12,2.6)
        cast('steel807',1,j*11.8,5,32,5.6,4,1.4)
        pin('zinc',11,(0,9*j,0),(0,15*j,0),24)
        pin('steel807',8.8,(0,15*j,0),(0,15.6*j,0),20)
        pin('phosphate',7,(0,15.6*j,0),(0,16*j,0),18)
        pin('zinc',6,(38,9*j,0),(38,14.6*j,0),16)
    pin('steel807',7,(0,-10,0),(0,10,0),18)
    pin('phosphate',7,(38,-8,0),(38,8,0),20)
    pin('steel807',3.2,(38,-15,0),(38,15,0),14)
    cast('zinc',-25,0,-7,14,23,14,3)
    C("phosphate",3,7,7.25,-25,0,12)
    L("steel807",0,0,[(0,4),(9,4),(9,7),(7.8,8),(0,8)],18)
    if loose:
        start=len(verts)
        pivot()
        verts[start:]=list(np.array(verts[start:])+[0,0,.008])
        # Match saved 28 mm box height.
        verts[:]=list(np.array(verts)*[1,1,28/32.15]+[0,0,.011*28/32.15])

# Fixed rocker stud passes through the pivot. Its base spans the casting boss.
L("steel807",0,0,[(0,0),(11,0),(11,6),(7.8,10),(7.8,63),(6.5,70),(0,70)],16)
L("steel807",38,0,[(0,-9),(16,-9),(17,7),(17,9),(0,9)],22)
save("post1100")

def arch(k,r0,r1,w):
    # Solid lower half-shell, centred on the journal and split plane.
    steps=32
    for j in range(steps):
        def loop(i):
            a=pi+i*pi/steps
            return [np.array([r*cos(a),y,r*sin(a)])*.001 for r,y in
                    [(r0,-w/2),(r1,-w/2),(r1,w/2),(r0,w/2)]]
        u,v=loop(j),loop(j+1)
        for h in range(4):
            tri(k,u[h-1],v[h],v[h-1]);tri(k,u[h-1],u[h],v[h])
        for cap in ([u[::-1]] if j==0 else [v] if j==steps-1 else []):
            tri(k,cap[0],cap[1],cap[2]);tri(k,cap[0],cap[2],cap[3])

def rodend(loose):
    arch('nickel',25,26.5,22)
    arch('agedIron',26.5,34,22)
    cast('agedIron',0,0,-39,24,20,9,2.5)
    cast('steel807',0,0,-40.5,22,18,2,1)
    for j in (-1,1):
        cast('agedIron',36*j,0,-15,18,22,15,2)
        C('steel807',8.5,-16,-14,37*j,0,18)
        if loose: flipped(rodnut,38*j,0,-16)

def main(loose):
    arch("nickel",30,32,24)
    arch("agedIron",32,43,26)
    for j in (-1,1):
        cast('agedIron',54*j,0,-34,48,30,34,3)
        C('steel807',12.4,-34.5,-33,58*j,0,20)
        if loose: flipped(lambda:screw(9.55,10),58*j,0,-34.5)
        # Reinforced shoulders either side of the journal.
        pin('agedIron',7,(38*j,0,-18),(21*j,0,-35),12)
    cast('agedIron',0,0,-43.5,32,23,8,2)
    for j in (-1,0,1):
        cast('steel807',j*5,0,-44,2,8,1,.3)

def pan(loose):
    # Keep the sump profile, drain, and ribs. Replace the old cosmetic row
    # of 24 heads with the eight working bolts and rolled reinforcement rails.
    source=Path('sump12.py').read_text()
    code=source[:source.index('    for i in range(8):')]+source[source.index("    pipe('brass'"):source.index("    save('sump')")]
    scope={}
    exec(code,scope)
    # sump12 uses centred box heights. The shared writer starts at z instead.
    scope['build'](lambda k,x,y,z,w,d,h:box(k,x,y,z-h*.5,w,d,h),cyl,save,pipe)
    for j in (-1,1):
        cast("phosphate",j*181,0,-9.5,21,619,3,1)
        for y in (-270,-90,90,270):
            C('steel807',10,-10,-9,181*j,y,18)
            if loose: flipped(lambda:screw(6.5,7),181*j,y,-10)

for name,fn in [('rocker',rocker),('mainCap',main),('rodCap',rodend),('sump',pan)]:
    for loose in (False,True):
        fn(loose)
        if loose:
            # Keep shelf models inside the saved AABB, especially the captive
            # shanks behind the flange and the pressed rod nut flanges.
            if name=='rodCap': verts[:]=list(np.array(verts)*[45/47.45,1,1])
            if name=='mainCap': verts[:]=list(np.array(verts)*[1,1,.99])
            if name=='sump': verts[:]=list(np.minimum(verts,[np.inf,np.inf,0]))
        save(name+('Loose' if loose else 'Work')+'1100')


