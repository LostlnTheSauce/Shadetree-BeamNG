"""Compact mesh data for the in-game terminal. Coordinates are in local micrometres."""
from xml.etree import ElementTree as ET
from pathlib import Path
import json
base=Path('mod/art/shapes/shadetree_grant')
meshes={}
for part in 'camshaft head1 head2 head3 crankshaft piston conrod longblock flywheel'.split():
    tree=ET.parse(base/f'stg_{part}.dae')
    nums=list(map(float,tree.find('.//{*}float_array').text.split()))
    coords=list(zip(*[iter(nums)]*3))
    groups={}
    points={}
    for tri in tree.findall('.//{*}triangles'):
        ids=map(int,tri.find('{*}p').text.split()[::2])
        groups[tri.get('material')[4:]]=[points.setdefault(coords[i],len(points)) for i in ids]
    meshes[part]={'v':[[round(x*1000000) for x in xyz] for xyz in points],'f':groups}
Path('mod/ui/modModules/shadetree12/geometry.js').write_text('export const meshes='+json.dumps(meshes,separators=(',',':'))+'\n')
print({k:(len(v['v']),list(v['f'])) for k,v in meshes.items()})
