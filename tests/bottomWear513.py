"""Lower end inspection regression. Shares the BeamNG mathlib/scene setup from visual510."""
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np

setup=Path('tests/visual510.py').read_text().split('local full,cam=K.lift')[0]
exec(setup+'''
worn180=function(m,b)
 local base=require("stgCond180").known(m)
 return base and (base==b or base==b.."513" or base==b.."1100") or m==b.."Worn510" or m==b.."Worn513"
end
local b,m=d.bottom,S.objects
show()
assert(m.bt_crank=="crankshaft" and m.bt_pump=="oilPump" and m.bt_main1=="mainCapWork1100")
a[75],a[76],a[77]=63,85,72
show()
assert(worn180(m.bt_crank,"crankshaft") and worn180(m.bt_pump,"oilPump"))
for i=1,5 do assert(worn180(m["bt_main"..i],"mainCapWork")) end
local count=replacements
show()
assert(replacements==count)
b.crank=false
show()
for i=1,5 do assert(worn180(m["bt_saddle"..i],"mainSaddle")) end
local function loose(o)
 S.grip10="p1"
 assert(V.loose(S,"p1",o,eye,Q,{},function(k,model,p,q)
  assert(shadetree_bounds1000[model] or V.visual(model),model)
  spawn(k,model);move(k,p,q)
 end))
 return m.partp1
end
local main={minor={id="main1"},model="mainCap"}
local kit={repair510={w=83},model="mainsSet"}
assert(worn180(loose(main),"mainCapLoose"))
assert(worn180(loose(kit),"mainsSet"))
kit.repair510.w=0
assert(loose(kit)=="mainsSet513")
a[75]=0
show()
assert(m.bt_saddle1=="mainSaddle513" and loose(main)=="mainCapLoose1100")
local pump={minor={id="pump"},model="oilPump"}
assert(worn180(loose(pump),"oilPump"))
S.inspect105=true
assert(worn180(loose(pump),"oilPumpOpen"))
assert((positions.partp1.q*vec3(0,0,1)):dot(f)>.60)
local old=positions.partp1.q*vec3(1,0,0)
pump.yaw=math.pi
assert(worn180(loose(pump),"oilPumpOpen"))
assert((positions.partp1.q*vec3(1,0,0)):dot(old)<-.99)
pump.repair510={w=0}
assert(loose(pump)=="oilPumpOpen513")
S.inspect105=false
assert(loose(pump)=="oilPump")
pump.repair510.w=66
a[77]=0
assert(worn180(loose(pump),"oilPump"))
b.crank=true
a[76]=0
show()
assert(positions.bt_saddle1.p.z<0 and m.bt_crank=="crankshaft" and m.bt_pump=="oilPump")
print("PASS shell set, caps, saddle, pump inspection, turn, release, replacement and no repeated spawns")
for id,suffix in pairs({[3]="",[4]="375",[12]="325",[13]="400"}) do
 local base="crankshaft"..suffix
 local key="crank"..id
 local o={cargo={k="crank",sku=id,wear={{key=key,v={75}}}}}
 assert(worn180(loose(o),base))
 o.cargo.wear=nil
 assert(loose(o)==base)
 S.grip10=nil
 S.carry={kind=3,id=id,refit=true}
 S.inspect105=true
 b.stock[id]=2
 h.shelf[key]={{at=2,v={75}}}
 shadetree_handling.position(S,spawn,move)
 assert(worn180(m.carry_crankshaft,base))
 local before=positions.carry_crankshaft.q*vec3(0,0,1)
 S.carry.angle=math.pi
 shadetree_handling.position(S,spawn,move)
 assert((positions.carry_crankshaft.q*vec3(0,0,1)):dot(before)<-.99)
 S.carry.refit=false
 shadetree_handling.position(S,spawn,move)
 assert(m.carry_crankshaft==base)
end
print("PASS all crank strokes, tagged loose cargo, refit shelf, turn and clean replacement")
""")
''')

def vertices(label):
    p=Path('mod/art/shapes/shadetree_grant')/f'stg_{label}.dae'
    doc=ET.parse(p)
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    assert np.isfinite(v).all() and np.allclose(np.linalg.norm(n,axis=1),1,atol=1e-4),label
    return v

for new,old in ([(f'crankshaft{s}Worn513','crankshaft'+s) for s in ('','325','375','400')]
               +[(f'mainCap{s}Worn513',f'mainCap{s}1100') for s in ('Work','Loose')]
               +[('mainSaddleWorn513','mainSaddle513'),('mainsSetWorn513','mainsSet513'),
                 ('oilPumpOpenWorn513','oilPumpOpen513'),('oilPumpWorn513','oilPump')]):
    a,b=vertices(new),vertices(old)
    for fn in (np.min,np.max):
        assert np.allclose(fn(a,axis=0),fn(b,axis=0),atol=.0001),new
print('PASS 13 lower-end DAE normals, stock extents and pivots')

