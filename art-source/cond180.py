"""Write mod/lua/common/stgCondList180.lua from tests/cond180/*.json.
Only meshes with a file make the list. core.json holds the older hand-made
variants and gives way to any group that has made its own."""
import json,sys
from pathlib import Path
art=Path('mod/art/shapes/shadetree_grant')
car=Path('mod/vehicles/barstow')
def exists(m):
    return (car/f'{m}.dae').exists() if m.startswith('sg4_') else (art/f'stg_{m}.dae').exists()
def build():
    out,missing={},[]
    files=sorted(Path('tests/cond180').glob('*.json'),key=lambda p:(p.stem!='core',p.stem))
    for f in files:
        for base,row in json.loads(f.read_text(encoding='utf8')).items():
            alias=row.get('alias') or {}
            for n in sorted({*row.get('levels',[]),*(int(k) for k in alias)}):
                if n==1 and not exists(f"{base}_c1"):continue
                if n not in (1,2,3,4):missing.append(f'{f.name}: {base} level {n}');continue
                own=f'{base}_c{n}'
                m=own if exists(own) else alias.get(str(n))
                if m and exists(m):out.setdefault(base,{})[n]=m
                else:missing.append(f'{f.name}: {base} level {n}')
    return out,missing
if __name__=='__main__':
    out,missing=build()
    lines=['-- Written by cond180.py. Do not edit.','return {']
    for base in sorted(out):
        lines.append(f' ["{base}"]={{'+','.join(f'[{n}]="{m}"' for n,m in sorted(out[base].items()))+'},')
    Path('mod/lua/common/stgCondList180.lua').write_text('\n'.join(lines+['}',''] ),encoding='utf8',newline='\n')
    print(len(out),'parts',sum(map(len,out.values())),'meshes')
    for m in missing:print('no file:',m)
    sys.exit(bool(missing) and '--strict' in sys.argv)
