"""Compact mesh data for the in-game terminal. Coordinates are in local micrometres."""
from xml.etree import ElementTree as ET
from pathlib import Path
import json
base=Path('mod/art/shapes/shadetree_grant')
meshes={}
for part in 'camshaft camshaft2 camshaft3 camshaft4 camshaft5 head1 head2 head3 crankshaft piston conrod longblock engineStand flywheel workTripod machinist toolWall raceArt dynoDeck analyzer terminal parcel manual donorV8 crateV8 ringPack bearingPair mainsSet rodCap valve spring plug lifter chain mainCap oilPump headSeal compressor auxFan auxClutch auxAlternator auxStarter auxPump auxFuel auxPulley auxRace auxShort auxLong auxIron'.split():
    tree=ET.parse(base/f'stg_{part}.dae')
    nums=list(map(float,tree.find('.//{*}float_array').text.split()))
    coords=list(zip(*[iter(nums)]*3))
    if part in ('toolWall','raceArt','workTripod','machinist'):
        coords=[(-x,-y,z) for x,y,z in coords]
    groups={}
    points={}
    for tri in tree.findall('.//{*}triangles'):
        ids=map(int,tri.find('{*}p').text.split()[::2])
        ids=list(ids)
        if part=='raceArt':ids=[i for i in ids if coords[i][2]>1 and coords[i][0]<0]
        if ids:groups[tri.get('material')[4:]]=[points.setdefault(coords[i],len(points)) for i in ids]
    meshes[part]={'v':[[round(x*1000000) for x in xyz] for xyz in points],'f':groups}
Path('mod/ui/modModules/shadetree12/geometry.js').write_text('export const meshes='+json.dumps(meshes,separators=(',',':'))+'\n')
print({k:(len(v['v']),list(v['f'])) for k,v in meshes.items()})
