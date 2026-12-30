"""Catalog previews from the actual baked workshop meshes. Same deps as modelReview142."""
import sys
from pathlib import Path
sys.argv[1:]=['../trim150']
sys.path.insert(0,'tests')
import modelReview142 as m
import numpy as np,json
from PIL import Image
root=Path('mod/art/shapes/shadetree_grant')
dest=Path('mod/ui/modModules/shadetree12/trim150')
dest.mkdir(exist_ok=True)
mats=json.loads((root/'main.materials.json').read_text())
src=Path('tests/modelReview142.py').read_text()
exec(src[src.index('def model('):src.index('    im=Image.new')]+ '    return x,f,n,a',m.__dict__)
def photo(key,*keys,angle=(1,.56,.72)):
 rows=[];off=0
 for k in keys:
  k,z=k if type(k)==tuple else (k,0)
  p=root/f'stg_{k}.dae'
  x,f,n,a=m.model(p,mats,p.read_bytes())
  rows.append((x+[0,0,z],f+off,n,a));off+=len(x)
 x,f,n,a=map(np.concatenate,zip(*rows))
 im=m.view(x,f,n,a,angle,1120,560)
 im.resize((560,280),Image.Resampling.LANCZOS).save(dest/(key+'.jpg'),quality=93,subsampling=0,optimize=True)
for c in range(1,7):
 for k,t in [('cap','capP'),('can','spraycanP'),('block','longblockP'),('cover','coverS1P')]:photo(k+str(c),t+str(c))
 for j,t in [(1,'coverS1P'),(2,'coverP'),(4,'coverS4P')]:photo(f'style{j}_{c}',t+str(c))
for j,t in [(3,'coverChrome'),(5,'clubCover5'),(6,'clubCover6')]:photo('style'+str(j),t)
for i in range(1,9):photo('wire'+str(i),'loomP'+str(i),angle=(.46,1,.7))
for i,t in enumerate(['lid','lidChrome','lidOpen','lidBlack','clubLid5','clubLid6'],1):
 f='clubFilter'+str(i) if i>=5 else 'filterOpen' if i==3 else 'filter'
 photo('air'+str(i),'base',(f,.009),(t,.066),('nut',.086),angle=(.54,1,.56))
for j in range(2):
 photo('intake'+str(j+1),'dualBright' if j else 'dual')
 photo('header'+str(j+1),'auxLongCeramic' if j else 'auxLong')
