"""Final shading pass on the installed 353, after the native geometry bake.

The simplifier welds corners on position, leaving the normal of the first
triangle. Split incorrectly lit corners of broad faces without changing the
shape, UVs, number of faces or attachment coordinates.
"""
import copy
import json
from pathlib import Path
import re
import xml.etree.ElementTree as ET

import numpy as np

ROOT = Path('mod/vehicles/barstow')
ENGINES = re.compile(r'sg4_(?:(?:rear160)?m4battery[12]|batteryTray130|casting[2-6]?|v[12]_\d_\d|head[12]_\d|(?:dual|iron)(?:Bright)?|carb|quad|rise120quad|sport|alt|timingCover)')


def shade(path):
    src = path.read_text()
    mesh = ET.fromstring(src)
    pos, norm = [np.fromstring(a.text, sep=' ').reshape(-1, 3)
                 for a in mesh.findall('.//{*}float_array')]
    assert pos.shape == norm.shape
    battery = 'battery' in path.name
    if path.stem.endswith('m4battery2'):
        # The two factory battery options had identical lid and case vertices.
        # Keep the tray contact fixed and give the 80 Ah case a taller lid.
        z_top = .695 if 'rear160' in path.stem else .805
        if abs(pos[:,2].max()-z_top)<1e-6:
            pos[:,2] += np.clip((pos[:,2]-pos[:,2].min())/.14,0,1)*.003
            src = src.replace(mesh.find('.//{*}float_array').text, ' '.join(f'{x:.7g}' for x in pos.ravel()),1)
        assert abs(pos[:,2].max()-z_top-.003)<1e-6
    count = len(pos)
    splits = {}
    def adjust(match):
        ix = np.fromstring(match[1], sep=' ', dtype=int).reshape(-1, 3, 2)
        ids = ix[:, :, 0]
        assert np.array_equal(ids, ix[:, :, 1])
        a,b,c = pos[ids].transpose(1,0,2)
        face = np.cross(b-a,c-a)
        size = np.linalg.norm(face,axis=1)
        face /= np.maximum(size[:,None],1e-12)
        dot = (norm[ids]*face[:,None,:]).sum(axis=2)
        # Preserve curved parts and tiny details. Use 1 cm² for painted
        # castings and 0.25 cm² for plastic box faces.
        bad = (dot < .70) & (size[:,None] > (.00005 if battery else .0002))
        if not bad.any():
            return match[0]
        for tri,corner in zip(*np.nonzero(bad)):
            key = (ids[tri,corner],tuple(face[tri].round(6)))
            ix[tri,corner,:] = splits.setdefault(key,count+len(splits))
        return '<p>'+' '.join(map(str,ix.ravel()))+'</p>'
    src = re.sub(r'<p>([^<]*)</p>',adjust,src)
    if splits:
        for k,rows in [('pos',[pos[i] for i,_ in splits]),('norm',[v for _,v in splits])]:
            n = count+len(rows)
            added = ' '.join(f'{v:.7g}' for row in rows for v in row)
            pat = f'<float_array id="{k}_arr" count="{count*3}">([^<]+)</float_array>'
            src,changed = re.subn(pat,lambda m:f'<float_array id="{k}_arr" count="{3*n}">{m[1]} {added}</float_array>',src)
            assert changed==1
            src = src.replace(f'source="#{k}_arr" count="{count}"',f'source="#{k}_arr" count="{n}"')
    if battery:
        for hue in ('red','blue'):
            src = src.replace('sg4_'+hue,'sg4_cell_'+hue)
    if src!=path.read_text():
        path.write_text(src,encoding='utf8')
    return len(splits)


def bake():
    mats = ROOT/'sg4.main.materials.json'
    data = json.loads(mats.read_text())
    # The colored molded lids were using metallic chassis paint.
    for hue in ('red','blue'):
        k = 'sg4_cell_'+hue
        cell = data[k] = copy.deepcopy(data['sg4_'+hue])
        cell['name']=cell['mapTo']=k
        cell['Stages'][0].update(metallicFactor=0,roughnessFactor=.59)
    for i in range(1,7):
        data['sg4_paint'+str(i)]['Stages'][0].update(metallicFactor=.18,roughnessFactor=.39)
    mats.write_text(json.dumps(data,indent=1),encoding='utf8',newline='\n')
    paths = [p for p in ROOT.glob('sg4_*.dae') if ENGINES.fullmatch(p.stem)]
    print(len(paths),'driving meshes,',sum(shade(p) for p in paths),'hard-edge splits')


if __name__=='__main__':
    bake()
