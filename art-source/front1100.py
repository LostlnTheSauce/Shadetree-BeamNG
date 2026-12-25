"""353 pressed front cover, water pump and alternator bracket in mm.
Photo studies: Hot Rod small block build (19-small-block-chevy-timing-cover),
Speedway Stewart 13113 rear face and eBay 284971519989 front casting.
Driven faces, pulley grooves and fan axis stay on the existing 353 datum.
"""
from pathlib import Path
import json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')].replace('i+sign','i-sign'))

def axial(m,x,z,profile,n=28):
    start=len(verts)
    L(m,x,-z,profile,n)
    for arr in (verts,normals):
        u=np.asarray(arr[start:])
        arr[start:]=list(u[:,[0,2,1]]*np.array([1,1,-1]))

def flange(m,x,z,y0,y1,r):
    axial(m,x,z,[(5,y0),(r-1,y0),(r,y0+1),(r,y1-2),(r-2,y1),(5,y1),(5,y0)],20)
    pin('phosphate',5.1,(x,y0,z),(x,y1-.7,z),16)

def press(m,points):
    for a,b in zip(points,points[1:]):
        for i in range(len(a)):
            tri(m,a[i-1],b[i-1],a[i])
            tri(m,a[i],b[i-1],b[i])

def casting(m,sections):
    # Sections measured along X, with a flattened rounded profile.
    press(m,[[(x*.001,(y+ry*sin(a))*.001,(z+rz*cos(a))*.001)
              for a in around(24)] for x,y,z,ry,rz in sections])

def frame(R,r,y):
    return [((rad*cos(a))*.001,y*.001,(offset+rad*sin(a))*.001)
            for rad,offset,start in [(R,0,0),(r,-169,pi)]
            for a in np.linspace(start,start+pi,30)]

# Drawn-steel cover shell. No baked-in false heads. The rim seats on the seal.
steel='phosphate'
press(steel,[frame(R,r,y) for R,r,y in [
 (0,0,3),(113,77,3),(115,79,4),(115,79,7),(112,76,8),(103,63,8),
 (101,61,11),(99,59,34),(97,57,39),(93,53,42),(77,46,42),
 (75,44,44),(73,42,44),(71,40,42),(0,0,42)]])
for side in [-1,1]:
    for x,z in [(50,104),(114,0),(94,-92),(74,-184)]:
        flange(steel,x*side,z,3,12,13)
    T(steel,3.2,[(side*52,41,11),(side*52,41,-45),(side*26,41,-91)],10,2)
axial('steel807',0,-169,[(0,41),(42,41),(40,46),(0,46)],48)
axial('epdm',0,-169,[(14,46),(35,46),(32,48),(16,48),(14,46)],48)
pin('dark',14,(0,46,-169),(0,47,-169),32)
# Formed timing pointer with etched graduated edge above the damper.
T('steel807',5,[(75,7,-92),(74,30,-92),(62,49,-95),(43,49,-95)],10,1)
for i in range(7):
    x=42+i*4
    pin('zinc',.78,(x,53,-95),(x,53,-106 if i==3 else -101),6)
save('timingCover')

# Water jacket feeds and four boss ears around a short snout.
iron='agedIron'
casting(iron,[(-151,-17,-12,0,0),(-137,-17,-12,18,27),(-94,3,-8,11,34),
              (-51,9,-4,11,47),(-15,10,-3,12,54),(25,10,-3,12,54),
              (63,8,-7,11,42),(95,2,-10,11,32),(137,-17,-12,18,27),(151,-17,-12,0,0)])
for s in [-1,1]:
    x=138*s
    for z in [20,-44]:
        flange(iron,x,z,-46,10,15)
        T(iron,5,[(x,0,z),(s*97,10,z*.77),(s*46,19,0)],12,2)
    axial(iron,x,-12,[(0,-46),(22,-46),(24,-44),(24,-25),(12,-15),(0,-15)],24)
    pin('phosphate',15,(x,-47,-12),(x,-45,-12),24)
    T(iron,6,[(s*129,-6,-10),(s*104,9,-10),(s*25,18,0)],10,2)
# Reinforced coolant inlet angled down, rolled lip and bypass neck.
T(iron,19,[(36,5,-20),(78,2,-57),(111,-8,-86),(131,3,-109)],20,2)
pin('steel807',17,(126,0,-103),(148,11,-127),24)
pin('zinc',18,(144,9,-123),(147,10,-126),24)
pin('dark',13,(147,10,-126),(149,11,-128),24)
T('steel807',8,[(20,12,35),(46,14,54),(68,14,82)],16,1)
axial(iron,0,0,[(0,.5),(57,.5),(56,13),(46,18),(30,20),(23,24),(0,24)],40)
# Smooth front hub and double rolled pulley. Preserve the existing belt plane.
axial('steel807',0,0,[(0,21),(78,21),(80,23),(80,29),(77,31),(65,33),
 (65,47),(78,48),(80,50),(80,54),(78,56),(61,56),(59,53),(57,49),(29,49),(26,55),(0,55)],56)
axial('phosphate',0,0,[(58,54),(60,55),(61,56.4),(60,57),(58,56),(58,54)],52)
axial('zinc',0,0,[(0,55),(26,55),(25,57),(0,57)],32)
axial('dark',0,0,[(0,57),(9,57),(8,58),(0,58)],24)
for a in around(4,pi/4):
    axial('alloy',42*cos(a),42*sin(a),[(0,48),(11,48),(12,50),(11,51),(0,51)],20)
    axial('dark',42*cos(a),42*sin(a),[(0,51),(10,51),(9.5,52),(0,52)],20)
for a in around(4):
    axial('phosphate',16*cos(a),16*sin(a),[(0,57),(5.4,57),(5.4,58),(0,58)],16)
    axial('zinc',16*cos(a),16*sin(a),[(0,58),(4.8,58),(4.8,61),(4,62),(0,62)],6)
save('waterPump')

# Fixed alternator saddle and slotted adjustment strap, in engine coordinates.
for x in [-300,-152]:
    flange('steel807',x,-146,359,390,14)
    pin('phosphate',11,(x,357,-146),(x,311,-146),18)
T('steel807',9,[(-152,368,-146),(-150,350,-123),(-161,314,-112),(-173,285,-114)],14,1)
T('phosphate',11,[(-300,326,-146),(-290,320,-197),(-226,310,-231),(-155,292,-224)],16,2)
for r in [138,157]:
    T('steel807',5,[(-152-r*cos(a),381,-146+r*sin(a)) for a in np.linspace(-.26,.36,15)],12)
for a in [-.26,.36]:
    pin('steel807',5,(-152-138*cos(a),381,-146+138*sin(a)),(-152-157*cos(a),381,-146+157*sin(a)),12)
save('frontBracket1100')


# Solid harmonic balancer. The legacy model used open-ended pipe walls.
axial('phosphate',0,0,[(0,0),(75,0),(79,2),(79,24),(77,27),(0,27)],56)
axial('epdm',0,0,[(52,27),(58,27),(58,28),(52,28),(52,27)],48)
axial('steel807',0,0,[(0,26),(76,26),(79,28),(79,33),(66,35),
 (66,45),(79,47),(79,51),(77,52),(60,52),(53,43),(0,43)],56)
axial('dark',0,0,[(63,33),(66,34),(66.5,37),(66.5,43),(63,44),(63,33)],52)
axial('alloy',0,0,[(0,43),(29,43),(29,52),(26,54),(0,54)],32)
axial('dark',0,0,[(0,54),(15,54),(14,55),(0,55)],24)
axial('zinc',0,0,[(0,55),(12,55),(12,59),(11,60),(0,60)],6)
for a in around(3,pi/2):
    axial('phosphate',41*cos(a),41*sin(a),[(0,42),(9,42),(9,46),(0,46)],18)
    axial('zinc',41*cos(a),41*sin(a),[(0,46),(6,46),(6,52),(5,53),(0,53)],6)
for i in range(-4,5):
    a=pi/2+i*.07
    pin('ivory',.95,(79*cos(a),3,79*sin(a)),(79*cos(a),23 if i==0 else 13,79*sin(a)),8)
save('balancer')

# A solid filter adapter that stays with the block when the canister is off.
cast('agedIron',-174,-218,-390,120,66,38,8)
L('agedIron',-224,-218,[(0,-395),(42,-395),(44,-392),(44,-373),(34,-357),(0,-357)],40)
L('steel807',-224,-218,[(0,-398),(39,-398),(41,-395),(39,-393),(0,-393)],40)
C('phosphate',11,-405,-396,-224,-218)
for y in (-241,-195):
    T('agedIron',6,[(-153,y,-336),(-171,y,-365),(-218,y,-365)],12,1)
    C('zinc',6,-355,-349,-200,y,6)
# Fixed dipstick guide. Seat it in a cast boss on the skirt with a support tab.
T('steel807',5.8,[(-276,200,-148),(-276,200,-302),(-270,200,-348),
  (-228,203,-394),(-185,207,-427),(-145,207,-445)],14,2)
L('steel807',-276,200,[(0,-169),(7,-169),(7,-152),(9,-150),(9,-146),(0,-146)],20)
C('epdm',6.9,-146,-145,-276,200)
cast('agedIron',-152,207,-464,70,42,45,9)
pin('steel807',10,(-163,207,-435),(-182,207,-426),16)
T('phosphate',4,[(-274,200,-320),(-252,199,-323),(-191,199,-340),(-146,199,-345)],10,1)
C('zinc',7,-329,-314,-275,200,12)
save('m4oilMount1100')

# Moving dipstick has a thin blade that stays inserted when the ring is lifted.
pin('steel807',2.4,(0,0,-139),(0,0,0),12)
L('epdm',0,0,[(0,-6),(8,-6),(8,4),(6,8),(0,8)],16)
T('paper',5,[(20*cos(a),0,24+20*sin(a)) for a in np.linspace(0,2*pi,29)],12)
save('m4dipstick')
