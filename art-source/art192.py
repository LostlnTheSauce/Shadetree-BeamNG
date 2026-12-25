"""Race hardware shares mounting dimensions with its standard replacement."""
from pathlib import Path
import json,re
art=Path('mod/art/shapes/shadetree_grant')
veh=Path('mod/vehicles/barstow')
bounds=Path('mod/lua/ge/extensions/shadetree/bounds1000.lua')
j=veh/'stg400_installed.jbeam'
geo=Path('mod/ui/modModules/shadetree12/geo500.js')
s=geo.read_text().rstrip()
data=json.loads(s.split('=',1)[1])
b=bounds.read_text()
js=j.read_text()
for src,dest,paint in [
 ('efiPump120','efiRacePump120',{'steel807':'oxide','oxide':'zinc'}),
 ('efiHarness120','efiRacePack120',{'phosphate':'oxide','oxide':'plated'}),
 ('r6Harness177','r6RacePack177',{'phosphate':'oxide','oxide':'plated'}),
 ('m4radiator2','m4radiator4',{'alloy':'phosphate','paper':'oxide'})]:
 for root,prefix in ((veh,'sg4_'),(art,'stg_')):
  if root==art and src=='r6Harness177':continue
  source=(root/(prefix+src+'.dae')).read_text()
  result=source.replace(src,dest)
  result=re.sub(prefix+'('+'|'.join(paint)+r')(?=_|["<])',lambda m:prefix+paint[m[1]],result)
  assert dest in result
  (root/(prefix+dest+'.dae')).write_text(result,encoding='utf8')
 if '"sg4_'+dest+'"' not in js:
  old=next(t for t in json.loads(js)['stg400_installed']['flexbodies'] if t[0]=='sg4_'+src)
  block=json.dumps(old,indent=1).replace('\n','\n   ')
  assert block in js
  js=js.replace(block,block+',\n   '+block.replace(src,dest))
 if src=='r6Harness177':continue
 if '["'+dest+'"]' not in b:
  old=next(line for line in b.splitlines() if '["'+src+'"]' in line)
  b=b.replace(old,old+'\n'+old.replace(src,dest))
 if dest in data:
  start=s.index(',"'+dest+'":')
  end=start+len(',"'+dest+'":')+json.JSONDecoder().raw_decode(s[start+len(',"'+dest+'":'):])[1]
  s=s[:start]+s[end:]
 if src in data:
  d=data[src]
  d['f']={paint.get(k,k):v for k,v in d['f'].items()}
  s=s[:-1]+',"'+dest+'":'+json.dumps(d,separators=(',',':'))+'}'
for p,value in [(geo,s+'\n'),(bounds,b),(j,js)]:
 with p.open('w',encoding='utf8',newline='\n') as f:f.write(value)
