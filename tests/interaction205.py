"""0.2.5 interaction checks, without driving the BeamNG desktop."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json

bindings = Path('mod/settings/inputmaps/keyboard_shadetree_grant.json')
keys = [b['control'] for b in json.loads(bindings.read_text())['bindings']]
assert not {'ctrl shift r', 'ctrl shift w', 'shift pageup', 'shift pagedown'}.intersection(keys)
assert len(keys) == len(set(keys))
assert 'alt t' in keys
vm = LuaRuntime()
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
source = Path('mod/lua/ge/extensions/shadetree')
for name in ('hands','parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','desktop'):
    vm.globals()['shadetree_'+name] = vm.execute((source/(name+'.lua')).read_text(encoding='utf8'))
vm.execute("""
vec3=function(...) return {...} end
gameplay_walk={isWalking=function() return walking end}
guihooks={trigger=function(key,data) if key=="ShadetreeHint" then hud=data end end}
ui_message=function(msg) message=msg end
""")
code=(source/'workshop.lua').read_text(encoding='utf8')
vm.execute(code.rsplit('return M',1)[0]+"""
assert(not M.toolbox() and message:find('Ctrl Shift G'))
local d=A.new()
S={centre={},data=d}
local function tip() return shadetree_hands.options(S).tip end
assert(not M.toolbox() and message:find('Step out'))
walking=true
assert(tip():find('wing nut') and not tip():find('fuel'))
S.service=true
assert(tip():find('Before lifting') and tip():find('fuel'))
S.service=false
for i=1,3 do assert(A.turn(d,0,-1)) end
assert(tip():find('loose wing nut'))
assert(A.lift(d,'nut'))
S.hand='nut'
assert(not M.toolbox() and message:find('bench square'))
assert(not M.instruments() and message:find('Wing nut'))
assert(not M.catalog() and message:find('Wing nut'))
S.hand=nil;d.loc.nut=1
assert(tip():find('lid'))
assert(A.lift(d,'lid'))
d.loc.lid=3
assert(tip():find('air filter'))
S.carry={kind=1}
assert(not M.toolbox() and message:find('parts table'))
S.carry=nil
S.data.service.stage="hoist"
assert(tip():find("lower"))
print("PASS workshop controls, context hints, hand restrictions and air cleaner sequence")
""")
