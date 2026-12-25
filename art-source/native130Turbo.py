"""Add turbo groups to existing native package. Run art130Turbo.py first."""
from pathlib import Path
import json
native=Path('native400.py').read_text()
ns={'__name__':'turbo'}
native=native[:native.index("    j={'stg400_installed'")].replace("step=.0001 if name.startswith","step=.00024 if name.startswith")
native=native.replace('(("loom","m4","pump","line807"))','(("turbo","loom","m4","pump","line807"))')
native='\n'.join(s for s in native.splitlines() if not s.startswith("(out/'sg4.main.materials.json')"))
exec(native,ns)
for k,xyz in json.loads(Path('mounts130Turbo.json').read_text()).items():
 ns['add'](k,k,*xyz)
 if k in ('turboCool130','turboValve130'):
  for v in ns['parts'][k][0]:
   v[2]=.75+(v[2]-.75)*(.62+.38*min(1,max(0,(v[1]+1.28)/-.14)))
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
j=json.loads(p.read_text())
bodies=j['stg400_installed']['flexbodies']
names={x[0] for x in bodies if isinstance(x,list)}
bodies.extend(x for x in ns['meshes'] if x[0] not in names)
p.write_text(json.dumps(j,indent=1))
