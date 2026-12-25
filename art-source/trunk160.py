"""Bolt-in battery tray and cable kit. Geometry relative to the top of the case."""
from pathlib import Path
import json
exec(Path("project700.py").read_text().split("# wash station")[0])
b("dark",0,0,-.169,.305,.212,.013)
for s in (-1,1):
 b("nickel",s*.13,0,-.161,.035,.201,.007)
 for y in (-.082,.082):
  cyl("chrome",.012,-.159,-.149,s*.131,y,6)
sign("BATTERY",0,-.106,-.167,.013)
save("trayBase160")
b("ash",0,0,-.157,.244,.176,.009)
for s in (-1,1):
 b("nickel",s*.116,0,-.142,.007,.177,.042)
 b("nickel",0,s*.085,-.142,.231,.007,.042)
 b("nickel",0,s*.084,-.06,.023,.009,.167)
for side,m in [(1,'red'),(-1,'rubber')]:
 cyl(m,.015,-.161,-.147,side*.136,0,16)
save("trayRear160")
for k,side,m in [('positive',1,'red'),('ground',-1,'rubber')]:
 for free in (True,False):
  x=side*.077
  y=-.108 if free else 0
  z=.016 if free else .035
  pipe(m,[(x,y,z),(x,y-.043,z),(.136*side,y-.04,z-.02),(.136*side,0,-.065),(.136*side,0,-.155)],.008)
  cyl('brass',.019,z-.006,z+.008,x,y,16)
  b(m,x,y-.013,z+.011,.031,.061,.015)
  b('ivory',x,y,z+.020,.019,.004,.003)
  if side>0:b('ivory',x,y,z+.020,.004,.019,.003)
  b('nickel',x,y-.044,z+.002,.021,.009,.020)
  save(('rearFree160' if free else 'rearOn160')+k)
native=Path('native400.py').read_text()
ns={'__name__':'cell'}
native=native[:native.index("    j={'stg400_installed'")]
native='\n'.join(s for s in native.splitlines() if not s.startswith("(out/'sg4.main.materials.json')"))
exec(native,ns)
def add(k,m,y=0,z=0):ns['add']("rear160"+k,m,.335,-3.49+y,-.101+z)
for i in (1,2):
 k='m4battery'+str(i)
 add(k,k)
 add(k,'tie130')
 add(k,'hex105',.066,.036)
for k in ('trayBase160','trayRear160'):add('tray',k)
for k in ('ground','positive'):add('m4'+k,'rearOn160'+k)
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
j=json.loads(p.read_text())
bodies=j['stg400_installed']['flexbodies']
names={x[0] for x in bodies if isinstance(x,list)}
bodies.extend([x[0],["barstow_floor"]] for x in ns['meshes'] if x[0] not in names)
p.write_text(json.dumps(j,indent=1))
print("Trunk battery kit generated")
