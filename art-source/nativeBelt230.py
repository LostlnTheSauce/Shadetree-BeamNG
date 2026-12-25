"""Independent main and optional alternator belts in the driving view."""
from pathlib import Path
import json
src=Path('native155.py').read_text()
exec(src[:src.index('for name in (')])
add('belt','belt',0,.36,-.21)
add('auxBelt','auxBelt')
add('auxSportBelt','auxSportBelt')
ns['emit']()
path=ns['out']/'stg400_installed.jbeam'
data=json.loads(path.read_text())
rows=data['stg400_installed']['flexbodies']
for r in ns['meshes']:
    if not any(row[0]==r[0] for row in rows): rows.append(r)
path.write_text(json.dumps(data,indent=1))
