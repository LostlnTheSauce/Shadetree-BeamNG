"""Bake additional in-car groups without replacing the 353 instrument slots."""
from pathlib import Path
import json
native=Path("native400.py").read_text()
ns={'__name__':'bake'}
exec(native[:native.index("    j={'stg400_installed'")].replace("('carb','quad'", "('efiBody120','efiHarness120','element120','elementRace120','carb','quad'").replace("step=.0001 if name.startswith","step=.0003 if '120' in name else .0001 if name.startswith"),ns)
add=ns['add']
for k,xyz in {'efiBody120':(0,0,0),'efiPump120':(.45,-.205,-.115),'efiFilter120':(.413,.324,.024),'efiReg120':(.462,-.068,-.135),'efiHarness120':(-.111,-.075,.046),'efiO2120':(-.335,.12,-.17),'efiScreen120':(.405,-.335,-.02),'efiSupply120':(.20,.362,.03),'coil120':(.235,-.32,-.097),'spacer120':(0,0,0),'element120':(0,0,.129),'elementRace120':(0,0,.129)}.items():add(k,k,*xyz)
add('r6Harness177','efiHarness120',-.111,-.075,(.185+.046)/.62)
for k in 'Case3 Snout3 Snout4 Belt13 Belt14 Belt23 Belt24'.split():add('r6'+k,'r6'+k)
for k in ['quad','efiBody120']:
 # The workshop blower is above hood level, with the full height carburetor.
 add('r6Rear177' if k=='quad' else 'r6Efi177',k,0,0,.185)
 for v in ns['parts']['r6Rear177' if k=='quad' else 'r6Efi177'][0]:v[2]=.75+(v[2]-.75)/.62
for k,z in {'quad':0,'vac900':0,'efiBody120':0,'base':.12,'lid':.186,'lidChrome':.186,'lidBlack':.186,'lidOpen':.186,'filter':.129,'filterOpen':.129,'element120':.129,'elementRace120':.129,'nut':.206}.items():
 add('rise120'+k,k,0,0,z+.019/.62)
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
j=json.loads(p.read_text())
bodies=j['stg400_installed']['flexbodies']
names={x[0] for x in bodies if isinstance(x,list)}
bodies.extend(x for x in ns['meshes'] if x[0] not in names)
p.write_text(json.dumps(j,indent=1))

