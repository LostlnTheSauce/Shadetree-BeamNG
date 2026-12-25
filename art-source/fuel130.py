"""Original inner-fender fuel filter, carrier and quick union. Units mm."""
from pathlib import Path
import json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')].replace('i+sign','i-sign'))
def B(k,*a):box(k,*[x*.001 for x in a])
for i,c in enumerate(('paper','blue'),1):
    # Shared dimensions retain compatibility with old loose-item footprints.
    L('steel807',0,0,[(0,-49),(20,-49),(27,-45),(28,-41),(26.5,-40),(26.5,1),(28,3),(24,10),(0,10)],32)
    # Recess the can behind the sleeve. Both ends tuck under the zinc rims.
    radius=28.1 if i==1 else 27.5
    L(c,0,0,[(27,-40),(radius,-39),(radius,0),(27,2)],32)
    for a in around(24):
        x,y=(radius-.5)*cos(a),(radius-.5)*sin(a)
        C('kraft' if i==1 else 'teal807',.85,-39,1,x,y,6)
    for z in (-41,1):
        L('zinc',0,0,[(27,z-2),(29,z-1),(29,z+2),(27,z+3)],32)
    C('oxide' if i==1 else 'blue',21,9,11,0,0,32)
    C('nickel',13,11,14,0,0,24)
    C('brass',11,14,21,0,0,6)
    C('phosphate',8,21,24)
    C('plated',6,24,29)
    save('m4fuelFilter'+str(i))

# A stamped, zinc-plated bracket. Leave the receiving cup visible after removal.
cast('steel807',0,0,-59,82,89,10,10)
L('plated',0,0,[(28,-49),(36,-49),(36,-44),(29,-44),(28,-49)],36)
C('phosphate',27,-49,-48,0,0,28)
C('brass',9,-48,-44)
C('epdm',6,-44,-43)
for x in [-32,32]:
    B('steel807',x,0,-52,5,29,30)
    C('zinc',6,-22,-18,x,0,12)
T('steel807',8,[(25,0,-57),(29,0,-100),(68,0,-140),(104,0,-140)],10,1)
cast('phosphate',109,0,-170,9,100,60,3)
for y in (-30,30):pin('zinc',7,(97,y,-140),(106,y,-140),6)
# Fixed inlet socket. Open brass face stays targetable once the feed is off.
T('steel807',9,[(0,-35,-52),(0,-58,-52),(0,-58,-18),(0,-87,-18)],12,1)
pin('brass',15,(0,-78,-18),(0,-94,-18),6)
pin('epdm',10,(0,-94,-18),(0,-96,-18),12)
# Outlet runs under the bracket to the inboard regulator.
T('epdm',6,[(0,30,-52),(20,60,-52),(42,55,-52),(49,0,-52),(49,-145,-77),
 (49,-276,-157),(49,-392,-159),(37,-517,-139),(-23,-654,-314)],12,1)
save('m4filterMount130')

# The inlet fitting stays distinct from the body. Its released hose sags clear.
for loose in (False,True):
    x,y,z=(381,172,-27) if loose else (413,213,6)
    T('epdm',7,[(180,274,-290),(270,291,-269),(362,209,-160),
        (x,y-56,z-89),(x,y-47,z),(x,y-18,z)],14,2)
    pin('nickel',10,(x,y-34,z),(x,y-18,z),14)
    pin('brass',12,(x,y-18,z),(x,y+12,z),12)
    pin('plated',15,(x,y-10,z),(x,y+3,z),6)
    for j in (-17,5):pin('oxide',14,(x,y+j,z),(x,y+j+5,z),16)
    pin('phosphate',9,(x,y+12,z),(x,y+15,z),12)
    save('m4feedFree130' if loose else 'm4feed')

# Re-bake only the native flexbodies for this repair, keep all other bindings.
src=Path('native400.py').read_text()
src=src[:src.index("    j={'stg400_installed'")]
src=src[:src.index("(out/'sg4.main.materials.json')")]+src[src.index('meshes=[]'):]
ns={}
exec(src,ns)
for k in ['m4fuelFilter1','m4fuelFilter2','efiFilter120']:
    ns['add'](k,k,.413,.324,.024)
ns['add']('m4feed','m4feed')
ns['add']('m4feed','m4filterMount130',.413,.324,.024)
ns['emit']()
