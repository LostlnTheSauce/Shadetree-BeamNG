"""Exercise BeamNG's empty Lua table encoding and the full book's navigation."""
import subprocess
from pathlib import Path
exec(Path("tests/combined700.py").read_text().split('vm.execute("""')[0])
for k in ('desktop','handbook805'):
 vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf8'))
data=plain(vm.execute("""
 local M=shadetree_desktop
 local p={d=shadetree_assembly.new(),i=1,tab=7,book=true}
 local result=M.payload(p)
 for i=1,#result.rows do
   assert(p.i==i)
   assert(M.command(p,'next',1))
 end
 assert(p.i==1)
 return result
"""))
assert len(data['rows'])>=32
js=Path('mod/ui/modModules/shadetree12/manual805.js').read_text(encoding='utf8').replace('export function','function')
js+='\nconst data=JSON.parse(require("fs").readFileSync(0,"utf8"));for(let i=1;i<=data.rows.length;i++){data.i=i;const html=manual805(data,String);if(!html.includes("Next page")||/undefined|NaN/.test(html))throw Error("Page "+i)}'
subprocess.run(['node','-e',js],input=json.dumps(data).encode(),check=True)
print('PASS',len(data['rows']),'Lua manual pages, including the letter and wraparound')
