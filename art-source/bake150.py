"""Update bounds and resident laptop assets for changed Barstow geometry only."""
import zipfile,zlib,sys,subprocess,json
from pathlib import Path
from bounds1000 import base,out,positions,num
from viewer500 import mesh,TARGET
with zipfile.ZipFile('../../outputs/Shadetree-v1.4.2/shadetree_grant.zip') as z:
 crc={e.filename:e.CRC for e in z.infolist()}
keys={p.stem[4:] for p in base.glob('stg_*.dae') if zlib.crc32(p.read_bytes())!=crc.get(p.relative_to('mod').as_posix())}
print('Changed meshes',len(keys))
s=out.read_text().splitlines()
i=s.index("local M = {")+1;j=s.index('}',i)
rows={v.split('"')[1]:v for v in s[i:j]}
for key in sorted(keys):
 x,y,z=zip(*positions(base/f'stg_{key}.dae'))
 bounds=[(min(x)+max(x))/2,(min(y)+max(y))/2,min(z),max(x)-min(x),max(y)-min(y),max(z)-min(z)]
 rows[key]='  ["%s"]={%s},'%(key,','.join(k+'='+num(v) for k,v in zip('xyzwlh',bounds)))
out.write_text('\n'.join(s[:i]+[rows[k] for k in sorted(rows)]+s[j:])+'\n',newline='\n')
for f in (TARGET,TARGET.with_name('geometry.js')):
 s=f.read_text()
 m=json.loads(s.split('=',1)[1].strip().rstrip(';'))
 for k in sorted(keys.intersection(m)):
  old=json.dumps(m[k],separators=(',',':'))
  assert s.count('"'+k+'":'+old)==1,k
  s=s.replace('"'+k+'":'+old,'"'+k+'":'+json.dumps(mesh(base/f'stg_{k}.dae',k),separators=(',',':')))
 f.write_text(s,newline='\r\n' if b'\r\n' in f.read_bytes() else '\n')
store=TARGET.parent/'store140'
photos=sorted([k for k in keys if (store/(k+'.png')).exists()]+['r6Case1Kit140','r6Case2Kit140','r6Case3Kit140'])
subprocess.run([sys.executable,'viewer140.py',*photos],check=True)
