"""Index the installed five-lug wheel and tire slots without copying geometry or textures.

Run from Shadetree400 with the common.zip location as an optional argument.
IDs derive from native part names. Reordering the archive won't renumber saves.
"""
from pathlib import Path
import collections
import json
import re
import sys
import zipfile
import zlib

common = Path(sys.argv[1] if len(sys.argv)>1 else 'C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/content/vehicles/common.zip')
z = zipfile.ZipFile(common)

def parts(path):
    for fn in sorted(z.namelist()):
        if not (fn.startswith('vehicles/common/'+path+'/') and fn.endswith('.jbeam')):
            continue
        # The game's reader tolerates missing separators in several older wheels.
        s = re.sub(r'//[^\n]*','',z.read(fn).decode("utf-8-sig"))
        s = re.sub(r',\s*([}\]])',r'\1',s)
        s = re.sub(r'("\w+")\s+\[',r'\1,[',s)
        s = re.sub(r'(\d+)\s+("\w+":)',r'\1,\2',s)
        yield from json.loads(s).items()

def tire_slot(v):
    for row in v.get('slots',v.get('slots2'))[1:]:
        if row[0].startswith('tire_'):
            return row[0],row[1 if 'slots' in v else 3]
    raise ValueError(v['information'])

def name(x):
    if isinstance(x,str):
        return re.sub(r'^ui\.vehicleconfig\.(?:information\.(?:type|name|color)|brand)\.', '', x)
    ctx=x['ctx']
    if 'type' in ctx:
        return ctx['size']+' '+name(ctx['type'])
    return name(x['txt']).replace('BRAND',name(ctx['brand1']))

def label(x):
    return re.sub(r'\s+(?:Front|Rear) (?:Wheels?|Tires?)$', '',name(x)).strip()

def fit_id(k):
    body=re.sub('_[FR](?=_|$)','',k)
    n=100+(zlib.crc32(body.encode())%99999900)
    assert names.setdefault(n,body)==body, 'part ID collision'
    return n

def flex(v):
    right,left=v["flexbodies"][1:3]
    assert left[1][0].endswith("L") and right[1][0].endswith("R")
    scale=[left[-1]['scale'][k] for k in 'xyz']
    assert meshes[left[0]] and meshes[right[0]]
    if left[0]!=right[0]:
        assert meshes[left[0]]==meshes[right[0]]
        assert left[-1]['rot']['z']==0 and right[-1]['rot']['z']==180
        assert left[-1]['scale']==right[-1]['scale']
    return left[0],right[0],scale

def compound(k):
    if "drag" in k: return 4
    if "race" in k: return 6 if "race" in k and re.search(r'_(17|18|19|20|21|22)_',k) else 5
    if "sport" in k or "drift" in k: return 3
    if "rally" in k: return 2
    return 1

def encode(x):
    if isinstance(x,(tuple,list)):
        return '{'+','.join(map(encode,x))+'}'
    return json.dumps(x,ensure_ascii=False)

W={k:v for k,v in parts('wheels') if v.get('slotType') in ('wheel_F_5','wheel_R_5')}
slots={tire_slot(v)[0] for v in W.values()}
T={k:v for k,v in parts('tires') if v.get('slotType') in slots}
meshes={}
extents={}
needed={v['flexbodies'][2][0] for group in (W,T) for v in group.values()}
for x in z.namelist():
    if not x.endswith('.dae') or not x.startswith(('vehicles/common/tires/','vehicles/common/wheels/')):
        continue
    data=z.read(x)
    for nm in re.findall(rb'<node [^>]*name="([^"]+)"',data[data.find(b"<library_visual_scenes"):]):
        meshes[nm.decode()]='/'+x
    scene=data[data.find(b"<library_visual_scenes"):]
    geometries={m[1]:m.end() for m in re.finditer(rb'<geometry id="([^"]+)"',data)}
    for node in re.finditer(rb'<node [^>]*name="([^"]+)"[^>]*>(.*?)</node>',scene,re.S):
        mesh=node[1].decode()
        if mesh not in needed: continue
        m=list(map(float,re.search(rb'<matrix[^>]*>([^<]+)',node[2])[1].split()))
        oid=re.search(rb'<instance_geometry [^>]*url="#([^"]+)"',node[2])[1]
        start=data.find(b'<float_array',geometries[oid])
        xyz=list(map(float,data[data.find(b'>',start)+1:data.find(b'<',start+1)].split()))
        # Store scalar bounds only. No vertices, faces or material data are exported.
        x=[m[0]*a+m[1]*b+m[2]*c+m[3] for a,b,c in zip(xyz[::3],xyz[1::3],xyz[2::3])]
        extents[mesh]=round(max(map(abs,x)),5)
names={}
wheels,tires,paths=[],[],{}
for k,v in W.items():
    info=v["information"]
    ctx=info['name']['ctx']
    finish=name(ctx.get('color','Factory')).replace('Two-tone','Two-Tone').replace('Two Tone','Two-Tone')
    slot,default=tire_slot(v)
    left,right,scale=flex(v)
    paths[left]=meshes[left]
    wheels.append([fit_id(k), k, v['slotType'][6],label(ctx['type']),ctx['size'],finish,
                   slot,default,left,right,scale,info['value'],round(extents[left]*scale[0],5)])
for k,v in T.items():
    info=v["information"]
    left,right,scale=flex(v)
    paths[left]=meshes[left]
    pw={a:b for row in v['pressureWheels'] if isinstance(row,dict) for a,b in row.items()}
    tires.append([fit_id(k),k,v['slotType'],label(info['name']),left,right,scale,pw['radius'],
                  pw['tireWidth']/2,compound(k),info['value'],round(extents[left]*scale[0],5)])
assert slots==set(x[2] for x in tires)
wheels.sort(key=lambda x:(x[3],x[4],x[5],x[2],x[1]))
tires.sort(key=lambda x:(x[2],x[3],x[1]))
out=['-- Generated by wheels500.py from the installed common.zip. Identifiers and fitment metadata only.',
     'return {paths={']
for k,path in sorted(paths.items()):
    out.append(' ['+encode(k)+']='+encode(path)+',')
for kind,rows in [('wheels',wheels),('tires',tires)]:
    out.append('},'+kind+'={')
    out.extend(' '+encode(row)+',' for row in rows)
out.append('}}')
result='\n'.join(out)+'\n'
dest=Path('mod/lua/common/shadetreeWheelData500.lua')
if '--check' in sys.argv:
    assert result==dest.read_text(encoding='utf-8'), 'Wheel index differs from installed archive'
else:
    dest.write_text(result,encoding='utf-8',newline='\n')
print(len(wheels),'wheels',len(tires),'tires',len(slots),'slots',len(paths),'meshes')

