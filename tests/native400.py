"""353 visibility matrix, geometry, and assembly validation."""
from pathlib import Path
import json
from xml.etree import ElementTree as ET
exec(Path('tests/finish400.py').read_text().split('local A,F,P')[0].rsplit('lua.execute',1)[0])
for mod in ('systems','installed'):
 lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text(encoding='utf8'))
v=Path('mod/vehicles/barstow')
meshes=json.loads((v/'stg400_installed.jbeam').read_text())['stg400_installed']['flexbodies'][1:]
mapping={m[0]:m[1] for m in meshes}
assert len(mapping)==len(meshes)
mats={}
for lib in v.glob('*.materials.json'):mats.update(json.loads(lib.read_text()))
rear_groups={'sg4_rear160'+k for k in ('tray','m4ground','m4positive','m4battery1','m4battery2')}
assert rear_groups.issubset(mapping)
for k,g in mapping.items():
 tree=ET.parse(v/(k+'.dae'))
 assert g==(['barstow_floor'] if k in rear_groups else ['barstow_engine']),k
 assert tree.find('.//{*}geometry').attrib['name']==k
 n=len(tree.find('.//{*}float_array').text.split())//3
 for t in tree.findall('.//{*}triangles'):
  ids=list(map(int,t.find('{*}p').text.split()))
  wide=1+max(int(x.get('offset')) for x in t.findall('{*}input'))
  seat=next(int(x.get('offset')) for x in t.findall('{*}input') if x.get('semantic')=='VERTEX')
  assert t.attrib['material'] in mats and len(ids)==3*wide*int(t.attrib['count']) and 0<=min(ids) and max(ids[seat::wide])<n,k
lua.globals().models=lua.table_from({k[4:]:True for k in mapping})
lua.execute("""
local A,I,P=shadetree_assembly,shadetree_installed,shadetree_finish
local d=A.new()
local f=P.ensure(d)
local function check()
 local sel=I.selection(d)
 for k,b in pairs(sel) do if b then assert(models[k],k) end end
 return sel
end
local m=check()
assert(m.casting and m.loom3 and m.carb and m.v1_1_1 and m.v2_1_1 and m.m4upperHose)
for c=1,6 do
 f.cover,f.block,f.wire,f.cap=c,c,c,c
 for n=1,4 do
  f.air,f.style=n,n
  for j=1,2 do
   f.intake,f.header=j,j
   d.systems=shadetree_systems.new()
   for k in pairs(d.systems.fitted) do d.systems.fitted[k]=j end
   d.aux={fitted={left=3,right=2,fan=1,alt=1,pulley=1}}
   check()
  end
 end
end
d.loc.carb=2;d.service.covers[1]=false;d.top.cover=false
m=check()
assert(not m.carb and not m.v1_4_6 and not m.timingCover)
f.open={["3"]=.5};f.cans[3]=1
assert(P.valid(d) and f.open[3]==.5)
""")
print('Validated',len(mapping),'native groups and 48 finish combinations')
