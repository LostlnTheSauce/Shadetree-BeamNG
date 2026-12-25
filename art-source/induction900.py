"""Original single-plane and 2x4 castings. Bake only these new vehicle shapes."""
from pathlib import Path
import sys
exec(Path('underhood807.py').read_text().split('hexhead(0,0,0,7.6)')[0].replace("(out/'main.materials.json').write_text(json.dumps(materials,indent=2))",""))
def copy_mesh(key,x=0,y=0,z=0,scale=(1,1,1),repaint={}):
 tree=ET.parse(out/('stg_'+key+'.dae'))
 v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in tree.findall('.//{*}float_array')]
 off=len(verts)
 for g in tree.findall('.//{*}triangles'):
  mat=g.get('material')
  ids=np.fromstring(g.find('{*}p').text,dtype=int,sep=' ')[::2]
  faces.setdefault(repaint.get(mat,mat),[]).extend((ids+off).tolist())
 verts.extend(v*scale+np.array([x,y,z])*.001)
 n=n/scale;normals.extend(n/np.maximum(np.linalg.norm(n,axis=1)[:,None],1e-6))
for i in range(2,7):
 h=[0,0,108,108,108,108,246][i]
 k='alloy' if i==2 else 'steel807' if i==5 else 'zinc'
 if i in [2,4]:cast(k,0,0,12,276,460,20,7)
 for s in [-1,1]:
  cast('teal807',s*149,0,0,34,479,4,3)
  cast(k,s*149,0,4,36,478,32,5)
  for j in [-1.5,-.5,.5,1.5]:
   sy=j*137
   C(k,17,28,47,s*150,sy,16)
   C('nickel',11,47,48,s*150,sy,20)
   C('phosphate',8,46,48,s*150,sy)
   dy=j*(55 if i<6 else 139)
   T(k,27,[(s*120,sy,18),(s*106,sy,30),(s*83,dy,h-46),(s*42,dy,h-33)],16,2)
   T('alloy',3,[(s*133,sy+13,40),(s*112,sy+13,53),(s*80,dy+13,h-21),(s*50,dy+13,h-15)],8,2)
 cast(k,0,0,h-56,151,450 if i==6 else 193,48,11)
 for y in ([-139,139] if i==6 else [0]):
  cast('nickel',0,y,h-10,172,176,9,6)
  cast('dark',0,y,h-1,159,153,1,4)
  if i<4:B('alloy',0,y,h,4,146,1)
  for s in [-1,1]:
   for a in [-1,1]:C('oil',5,h,h+1,67*s,y+67*a,10)
 for y in (-194,194):
  T(k,15,[(-133,y,27),(0,y,32),(133,y,27)],14)
 C(k,27,25,61,0,194);C('nickel',18,61,67,0,194)
 for z in range(3):B('alloy',0,-123,28+z*7,85,6,3)
 save('inlet900'+str(i))
# Rebuild just these shapes without rewriting unrelated material tables or JBeam.
if '--intakes-only' in sys.argv:
 native=Path('native400.py').read_text()
 ns={'__name__':'bake'}
 exec(native[:native.index("    j={'stg400_installed'")].replace("(out/'sg4.main.materials.json').write_text(json.dumps({v['name']:v for v in materials.values()},indent=1))",""),ns)
 for i in range(2,7):ns['add']('inlet900'+str(i),'inlet900'+str(i),0,0,-.108)
 ns['emit']()
 sys.exit()
for s in [-1,1]:
 copy_mesh('quad',0,s*139,0,(1,1,1),{'stg_zinc':'stg_dichromate'})
pin('plated',3,(-87,-155,36),(-87,155,36))
pin('steel807',6,(111,-148,53),(111,148,53))
T('steel807',6,[(111,148,53),(133,149,48),(133,134,-65),(132,134,-102)],10,2)
save('twins900')
for name in ['base','filter','lid','nut']:
 for s in [-1,1]:copy_mesh(name,0,139*s,0,(.65,.65,1))
 if name=='base':B('nickel',0,0,0,64,100,6)
 save('twins900'+name)
# Separate idling diaphragm and stamped linkage visible on vacuum-secondary bodies
copy_mesh('quad')
C('zinc',31,49,64,-88,-38,18);C('phosphate',32,64,66,-88,-38,18);C('alloy',31,66,79,-88,-38,18)
pin('plated',3,(-94,-38,51),(-94,-38,19))
T('epdm',4,[(-87,-38,76),(-85,-34,91),(-64,-19,76)],8,2)
save('vac900')
native=Path('native400.py').read_text()
ns={'__name__':'bake'}
exec(native[:native.index("    j={'stg400_installed'")],ns)
add=ns['add']
for i in range(2,7):add('inlet900'+str(i),'inlet900'+str(i),0,0,-.108)
for name,z in [('',0),('base',.12),('filter',.129),('lid',.186),('nut',.206)]:
 add('twins900'+name,'twins900'+name,0,0,.138+z)
add('vac900','vac900')
# Match the stock workshop height for the vacuum body only.
v,n,_=ns['parts']['vac900']
for a in v:a[2]=.750+(a[2]-.75)*.62
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
j=json.loads(p.read_text())
f=j['stg400_installed']['flexbodies']
f[:]=[a for a in f if not a[0].startswith(('sg4_inlet900','sg4_twins900','sg4_vac900'))]+ns['meshes']
p.write_text(json.dumps(j,indent=1))
