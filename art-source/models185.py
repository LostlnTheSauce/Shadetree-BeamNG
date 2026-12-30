"""Shapes the laptop can turn around, one small file each in store140/. Nothing is loaded until someone drags a picture.
Run from the project root after a model changes: python models185.py work_dir/jobs.json"""
import json,sys
from pathlib import Path
from viewer500 import ASSETS,mesh
UI=Path('mod/ui/modModules/shadetree12');OUT=UI/'store140'
src=Path('tests/laptop184.py').read_text(encoding='utf-8');exec(src[:src.index('subprocess.run')])
names={'rocker'}
for st in data.values():
    for r in st.get('market') or []:
        if r['source']==23:continue
        for k in (r.get('image140'),r.get('own184'),r.get('mesh')):
            if k:names.add(k);break
made=0
for k in sorted(names):
    f=OUT/(k+'.json');a=ASSETS/f'stg_{k}.dae'
    if not a.exists():continue   # kits and pit parts are drawn by viewer140.py
    if f.exists() and f.stat().st_mtime>a.stat().st_mtime:continue
    m=mesh(a,k)
    # A tenth of a millimetre is plenty on a screen.
    m={'v':[[round(x/100) for x in v] for v in m['v']],'f':m['f']}
    f.write_text(json.dumps(m,separators=(',',':')),encoding='ascii');made+=1
have=sorted(p.stem for p in OUT.glob('*.json'))
(UI/'models185.js').write_text("// Written by models185.py.\nexport const models185=new Set('"+' '.join(have)+"'.split(' '))\n",encoding='ascii',newline='\n')
print(made,'written',len(have),'shapes',sum(p.stat().st_size for p in OUT.glob('*.json'))//1024,'KB')
