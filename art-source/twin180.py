"""Tunnel ram side fittings in mm from the standard carb base. Bake this asset only."""
from pathlib import Path
exec(Path('induction900.py').read_text().split('for i in range(2,7):')[0])

# The existing dual feed drops down through the tee to a capped drain.
C('brass',9,34,45,132,134,6)
C('plated',7,32,35,132,134,12)
C('zinc',9,57,87,133,134,12)
for z in (55,82):C('plated',10,z,z+7,133,134,6)
pin('brass',10,(124,134,72),(133,134,72),6)
pin('plated',7,(133,134,72),(139,134,72),12)
for y in (-139,139):
 pin('plated',8,(111,y-7,191),(111,y+7,191),6)
 # Pin the synchronizer link to both throttle levers.
 pin('plated',4,(-85,y,192),(-87,y,174))
 pin('zinc',6,(-89,y,174),(-82,y,174))
 pin('chrome',4,(-92,y,174),(-89,y,174),6)

# Transverse shaft at the waist of the plenum, supported by two cast pedestals.
for x in (-65,65):
 cast('alloy',x,0,112,17,25,35,3)
 pin('zinc',9,(x-9,0,147),(x+9,0,147),14)
 pin('brass',6,(x-10,0,147),(x+10,0,147),12)
pin('steel807',4,(-92,0,147),(113,0,147),12)
for x,z in ((-87,174),(109,122)):
 pin('plated',6,(x,0,147),(x,0,z),8)
 for h in (147,z):
  pin('zinc',7,(x-4,0,h),(x+4,0,h))
  pin('chrome',4,(x-6,0,h),(x+6,0,h),6)
# Arm and swivel at the stock throttle pickup.
T('steel807',3.5,[(109,0,122),(119,0,107),(148,0,47),(166,0,47)],10,2)
pin('plated',7,(149,0,47),(159,0,47),6)
pin('zinc',5,(159,0,47),(166,0,47))
# Manifold vacuum takeoff on the rear runner side, with hose and crimp.
pin('alloy',12,(65,-143,99),(82,-143,99),12)
pin('brass',9,(81,-143,99),(93,-143,99),6)
pin('zinc',6,(93,-143,99),(101,-143,99))
T('epdm',5,[(98,-143,99),(107,-143,99),(114,-143,91),(114,-143,52),(125,-143,52)],12,2)
pin('plated',6,(116,-143,52),(125,-143,52))
save('twinPorts180')

# In drive mode the stock flexbody combines a single-carb bracket and lead.
# Replace that group only for the 2x4, with separately visible removable lines.
import json
source=Path('native400.py').read_text()
source=source[:source.index("    j={'stg400_installed'")]
source=source.replace("(out/'sg4.main.materials.json').write_text(json.dumps({v['name']:v for v in materials.values()},indent=1))","")
source=source.replace('("loom","m4","pump","line807")','("loom","m4","pump","line807","lineTwin")')
native={'__name__':'bake'}
exec(source,native)
add=native['add']
add('lineTwinPorts180','twinPorts180')
add('lineTwinFuel180','feed105',.132,.134,.072)
add('lineTwinThrottle180','clip105',.166,0,.047)
add('lineTwinVac180','vac105',.125,-.143,.052)
native['emit']()
jpath=native['out']/'stg400_installed.jbeam'
vehicle=json.loads(jpath.read_text())
groups=vehicle['stg400_installed']['flexbodies']
groups[:]=[g for g in groups if not g[0].startswith('sg4_lineTwin')]+native['meshes']
jpath.write_text(json.dumps(vehicle,indent=1))
