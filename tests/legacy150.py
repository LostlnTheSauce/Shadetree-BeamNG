"""Read-only compatibility checks. Supply settings folders with Shadetree 800 saves."""
from pathlib import Path
import sys,json
folders=sys.argv[1:]
exec(Path("tests/scratch130.py").read_text().split('script=Path')[0])
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
# Include the performance kit providers so owned nitrous units validate like they do in the game.
for k in "performance efi120 turbo130".split():
    mod=Path("mod/lua/ge/extensions/shadetree")/(k+".lua")
    if mod.exists():vm.globals()["shadetree_"+k]=vm.execute(mod.read_text())
for folder in folders:
 for p in sorted(Path(folder).glob("shadetree_800_??.json")):
    raw=json.loads(p.read_text(encoding='utf-8-sig'))
    save=vm.table_from(raw,recursive=True)
    vm.globals().d=save
    print(p.name,save.service.stage, '4V' if save.loc.dual==0 else 'other')
    vm.execute("""
local A=shadetree_assembly
assert(A.valid(d,true),"legacy validation")
local copy=reload_save(d)
assert(A.valid(copy,true),"reload")
assert(d.loc.dual==copy.loc.dual and d.loc.quad==copy.loc.quad)
for k,v in pairs(d.systems.links) do assert(copy.systems.links[k]==v) end
for k,v in pairs(d.service.links) do assert(copy.service.links[k]==v) end
for k,v in pairs(d.bay1000 and d.bay1000.stops120 or {}) do assert(copy.bay1000.stops120[k]==v) end
local T=shadetree_tools1000
assert(T.current(d).size==T.current(copy).size and T.current(d).tool==T.current(copy).tool)
""")
print("PASS validation and in-memory reload")

