"""Driving copies of broken under-hood parts.

The model groups bake sg4_*_c4 where a driving mesh of the part exists. The
stock radiator and both fans are BeamNG's own meshes on the road, so their
broken copy is made here from the workshop mesh. Then every copy that exists is
listed in the installed-engine part. Level 4 only, and the dented stock
radiator: each one is a flexbody the car carries all the time. Run again after new meshes, before packing."""
import json,re
from pathlib import Path
import numpy as np
ART=Path('mod/art/shapes/shadetree_grant');CAR=Path('mod/vehicles/barstow')
# Workshop seat of the part, from the engine mount (maintenance.lua, accessories.lua).
MADE={'m4radiator1_c3':(0,.65,-.313),'m4radiator1_c4':(0,.65,-.313),'auxFan_c4':(0,.461,-.210),'auxClutch_c4':(0,.461,-.210)}
# The pan is left out: from the road it only shows from under the car, where the
# puddle and the workshop view tell the story.
SHOWN=['alt_c4','m4battery1_c4','m4battery2_c4','m4radiator1_c3','m4radiator1_c4','m4radiator2_c4','m4radiator4_c4','auxFan_c4','auxClutch_c4']
OWN=CAR/'cond180road.materials.json'
known={k for f in CAR.glob('*.materials.json') if f!=OWN for k in json.loads(f.read_text(encoding='utf8'))}
shop={}
for f in ART.glob('*.materials.json'):shop.update(json.loads(f.read_text(encoding='utf8')))
added={}
def finishes(t):
    # A workshop finish the car has no copy of yet goes along under the car's name.
    for name in set(re.findall(r'<triangles[^>]* material="sg4_([^"]+)"',t)):
        if 'sg4_'+name not in known and 'stg_'+name not in shop:print('no finish yet:',name)
        elif 'sg4_'+name not in known:added['sg4_'+name]={**json.loads(json.dumps(shop['stg_'+name]).replace(f'"stg_{name}"',f'"sg4_{name}"')),'castShadows':False}
def bake(key,at):
    src=ART/f'stg_{key}.dae'
    if not src.exists():return print('no workshop mesh yet:',src.name)
    t=src.read_text(encoding='utf8')
    def move(m):
        a=np.array(m[3].split(),float).reshape(-1,3)*[-1,-1,1]
        if m[2]=='pos':a+=np.array([-at[0],-at[1]-1.2,at[2]+.75])
        return m[1]+' '.join(f'{x:.6g}' for x in np.round(a,6).ravel())
    turned={'pos',*re.findall(r'semantic="NORMAL" source="#([^"]+)"',t)}
    t,n=re.subn(rf'(<float_array id="({"|".join(turned)})_arr"[^>]*>)([^<]*)',move,t)
    assert n==len(turned)>1,src.name
    # Each finish is one more draw for as long as the car exists. 89 triangles of deep
    # scratch wear the lighter one.
    t=t.replace('stg_','sg4_').replace('material="sg4_phosphate_score2"','material="sg4_phosphate_score1"')
    (CAR/f'sg4_{key}.dae').write_text(t,encoding='utf8',newline='\n');print('baked',key)
def listed():
    p=CAR/'stg400_installed.jbeam';raw=p.read_bytes().decode('utf8');j=json.loads(raw)
    rows=j['stg400_installed']['flexbodies']
    keep=[r for r in rows if not re.fullmatch(r'sg4_.+_c\d',r[0])]
    keep+=[[f'sg4_{k}',['barstow_engine']] for k in SHOWN if (CAR/f'sg4_{k}.dae').exists()]
    if keep==rows:return
    j['stg400_installed']['flexbodies']=keep
    out=json.dumps(j,indent=1)+('\n' if raw.endswith('\n') else '')
    p.write_bytes(out.replace('\n','\r\n' if '\r\n' in raw else '\n').encode('utf8'));print('listed',len(keep)-len([r for r in rows if not re.fullmatch(r'sg4_.+_c\d',r[0])]),'copies')
if __name__=='__main__':
    for k,at in MADE.items():bake(k,at)
    for k in SHOWN:
        f=CAR/f'sg4_{k}.dae'
        if f.exists():finishes(f.read_text(encoding='utf8'))
    # Copies the game never shows stay out of the package.
    for f in CAR.glob('sg4_*_c?.dae'):
        if f.stem[4:] not in SHOWN:f.unlink()
    if added:OWN.write_text(json.dumps(added,indent=1,sort_keys=True)+'\n',encoding='utf8',newline='\n')
    elif OWN.exists():OWN.unlink()
    listed()
    # Nothing on the car casts a shadow of its own.
    import pack180
    for f in CAR.glob('*180*.materials.json'):
        raw=f.read_bytes();new=pack180.finish('vehicles/barstow/'+f.name,raw)
        if new!=raw:f.write_bytes(new)
