"""Offline routing tests for the 1000 sandbox wheel and keyboard shortcuts."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json

ge=Path('mod/lua/ge/extensions')
actions=json.loads((ge/'core/input/actions/shadetree1000.json').read_text())
old=json.loads((ge/'core/input/actions/shadetree800.json').read_text())
keys=json.loads(Path('mod/settings/inputmaps/keyboard_shadetree1000.json').read_text())['bindings']
legacy=json.loads((ge/'core/input/actions/shadetree_grant.json').read_text())
# Every mod keymap (800 and the legacy 353 grant maps) plus native keys the walking
# workshop must never shadow: R reset, C camera, T chat, H horn, brackets sim speed.
taken={r['control'] for f in ['keyboard_shadetree800','mouse_shadetree800','keyboard_shadetree_grant','mouse_shadetree_grant']
       for r in json.loads(Path(f'mod/settings/inputmaps/{f}.json').read_text())['bindings']}
native={'r','c','t','h','x','q','w','a','s','d','e','f','g','i','j','k','l','m','n','o','p','space','enter','insert','home',
        'backspace','tab','lbracket','rbracket','ctrl r','shift r','ctrl c','shift c','shift t','alt enter','alt f4',
        'alt up','alt down','alt left','alt right'}
vm=LuaRuntime()
assert not set(actions)&(set(old)|set(legacy))
assert {r['action'] for r in keys}==set(actions) and len(keys)==len(actions)
for r in keys:
    c=r['control']
    assert c.startswith('alt ') and len(c.split())==2,r
    assert c not in taken and c not in native,r
    taken.add(c)
label={r['action'][8:]:' '.join({'lbracket':'[','rbracket':']'}.get(w,w.upper()) for w in r['control'].split()) for r in keys}
orders={s['order'] for s in old.values()}
for key,spec in actions.items():
    assert key.startswith('stg1000_') and spec['actionMap']=='STGHands' and spec['ctx']=='tlua'
    assert spec['order'] not in orders;orders.add(spec['order'])
    assert set(spec)&{'onDown','onUp','onChange'}==({'onDown','onUp'} if key=='stg1000_inspect' else {'onDown'})
    vm.compile(spec['onDown'])
    assert f"input('{key[8:]}',1)" in spec['onDown']

vm.globals().keymap=vm.table_from(label)
vm.execute("""
local live,busy,onfoot=true,false,true
local garage,panel={},nil
local calls,legacy,consume={},0,true
function getMissionFilename() return "" end
guihooks={trigger=function()end}
core_input_bindings={getControlForAction=function(k) if k=="stg1000_drop" then return "q" end end}
core_input_actionFilter={setGroup=function()end,addAction=function()end}
scenetree={findObject=function() return {enabled=false,push=function(m)m.enabled=true end,pop=function(m)m.enabled=false end} end}
gameplay_walk={isWalking=function()return onfoot end}
shadetree_mode800={active=function()return live end,busy=function()return busy end,sandbox=function()return true end,
 pause=function()end,phone=function()end}
shadetree_workshop={
 input800=function()return garage,panel end,action=function()end,start=function()end,stop=function()end,
 releaseUse=function()end,cancel800=function()end,
 wheel=function(v) legacy=legacy+v;return true end
}
local W=shadetree_workshop
local C=dofile('mod/lua/ge/extensions/shadetree/controls800.lua')
local function step(dt) C.onUpdate(dt or 1);return C.status() end
local function last() local c=calls[#calls];return c and c[1],c and c[2] end
assert(step().maps.Hands)
-- Old workshop without sandbox1000: shortcuts ignored, wheel stays legacy.
assert(C.input("combo",1)==false)
C.input("cycle",1);assert(legacy==1)
W.sandbox1000=function(cmd,d) calls[#calls+1]={cmd,d};return consume end
step()
-- Wheel routes to sandbox before legacy, normalised to one notch.
assert(C.input("cycle",3)==true);local c,d=last();assert(c=="scroll" and d==1 and legacy==1)
step();assert(C.input("cycle",-2)==true);c,d=last();assert(c=="scroll" and d==-1)
-- Fast spin: every notch in one frame reaches the sandbox; zero rests are ignored.
for i=1,12 do assert(C.input("cycle",i%2==0 and 1 or -1)==true,"spam "..i);assert(C.input("cycle",0)==false) end
assert(#calls==14 and legacy==1,"wheel spam reaches sandbox")
calls={}
step();assert(C.input("cycle",1)==true);assert(C.input("cycle",-1)==true and #calls==2)
-- Held parts rotate through the sandbox; unconsumed held scroll stays blocked.
step();garage.hold=true
assert(C.input("cycle",1)==true and #calls==3)
consume=false;step()
assert(C.input("cycle",1)==false and #calls==4 and legacy==1)
garage.hold=nil;step()
assert(C.input("cycle",1)==true and #calls==5 and legacy==2,"falls through to legacy")
consume=true
-- Shortcuts map to sandbox commands and deltas.
local want={bigger={"size",1},smaller={"size",-1},hands={"hands",1},combo={"combo",1},
 torque={"torque",1},nextTool={"nextTool",1},nmDown={"adjustTorque",-1},nmUp={"adjustTorque",1},drop={"drop",1}}
for k,w in pairs(want) do
 step();assert(C.input(k,1)==true,k);c,d=last();assert(c==w[1] and d==w[2],k)
end
step();assert(C.input("drop",1)==true)
local n=#calls
assert(C.input("drop",1)==false and #calls==n,"press debounce")
-- Gates: menus, busy work, driving and the tool radial never reach the sandbox.
step();panel=true;assert(C.input("torque",1)==false and C.input("cycle",1)==false)
panel=nil;step();busy=true;assert(C.input("torque",1)==false)
busy=false;step();onfoot=false;assert(C.input("torque",1)==false)
onfoot=true;step();garage.tools={};assert(C.input("torque",1)==false)
step(0);garage.tools=nil;step(0);step(0.1);assert(C.input("torque",1)==false,"settle after menu")
step();assert(C.input("torque",1)==true)
live=false;assert(C.input("torque",1)==false)
live=true
assert(#calls==n+1)
-- Labels honour remaps, modifiers and bracket names; unbound defaults match the shipped keymap.
assert(C.label("drop")=="Q" and C.label("bigger")=="ALT ]" and C.label("smaller")=="ALT [" and C.label("combo")=="ALT C")
for k,v in pairs(keymap) do if k~="drop" then assert(C.label(k)==v,k.." "..C.label(k)) end end
assert(C.label("launch")=="CTRL SHIFT F8" and C.label("loose")=="RMB")
assert(C.status().bindings.drop=="q" and C.status().bindings.use==false)
""")
print("PASS 1000 alt shortcuts clear of native/legacy keys, wheel spam to sandbox, gates, debounce, legacy fallback and labels")
