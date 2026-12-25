"""Named manual and introductory guidance, including rebound keys and case-specific notes."""
import json,re,subprocess
from pathlib import Path
exec(Path("tests/combined700.py").read_text().split('vm.execute("""')[0])
for k in ('desktop','handbook805','controls800','story800','systems','battery130','clock600'):
 vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf8'))
vm.execute("""
shadetree_mode800={active=function()return true end}
core_input_bindings={getControlForAction=function(k)
 return ({stg800_use="k",stg800_phone="ctrl p",stg800_wheel="shift t",stg1000_lean="ctrl l",stg111_cycle="shift zaxis"})[k]
end}
local ctl=shadetree_controls800
assert(ctl.help130("E  Alt J  Tab  Shift P  Alt Scroll  ENGINE")=="K  CTRL L  SHIFT T  CTRL P  SHIFT WHEEL  ENGINE")
assert(ctl.help130("E  Tab  K  Alt Scroll",{use="Tab",wheel="E",sizeWheel="Alt N"})=="Tab  E  Tab  Alt N")
function getManual(id)
 local a=shadetree_assembly.new()
 a.systems=shadetree_systems.new()
 a.systems.charge=4
 shadetree_business.ensure(a).careerSlot=id
 local clock=shadetree_clock600.rows(a)
 assert(clock[5].spec=="No panel orders")
 return shadetree_desktop.payload({d=a,tab=7,i=1,book=true})
end
""")
for scenario in (1,7,8,10):
 data=plain(vm.globals().getManual(scenario))
 rows=data['rows']
 assert rows[0]['name']=="Start here"
 assert rows[1]['name']=="Battery & charger"
 assert rows[2]['name']=="Oil & coolant"
 assert rows[3]['name']=="First diagnosis"
 assert any(r['name']=="A note from Vic" for r in rows)==(scenario==8)
 if scenario==8:
  assert rows[4]['art805']['art']=='note'
  assert 'attery' not in rows[0]['art805']['kicker']
 assert 'CTRL L' in rows[0]['art805']['rows'][0][1]
 for r in rows:
  if r['spec'].startswith('353 service'):
   assert not re.search(r'Ctrl Shift|\b[UOE]\b|Alt Scroll|Alt J|\bTab\b',' '.join(r['lines'])),r
 js=Path('mod/ui/modModules/shadetree12/manual805.js').read_text(encoding='utf8').replace('export function','function')
 js+="""
 const data=JSON.parse(require('fs').readFileSync(0,'utf-8'))
 for(let i=1;i<=data.rows.length;i++){
  data.i=i
  const html=manual805(data,String)
  if(/undefined|NaN/.test(html)||!html.includes('SHIFT T &nbsp; Toolbox')||!html.includes('K &nbsp; Use, never equips'))throw Error(i)
  if(i===2&&!html.includes('CLIP RELEASE ORDER'))throw Error('battery')
  if(i===3&&!html.includes('DIPSTICK'))throw Error('oil')
 }
 """
 subprocess.run(['node','-e',js],input=json.dumps(data).encode(),check=True)
print('PASS rebound controls, Start here, Vic only in Left Out Back, charger/dipstick diagrams, story-linked objectives and named manual rendering across four starts')


