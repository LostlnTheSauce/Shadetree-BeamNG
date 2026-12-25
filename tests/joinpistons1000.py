"""1.0.0 bottom.lua + pistons1000.lua join. bottom.piston gates installs through M.ready only
when the bench is active, pulled units return to the bench assembled, kit mode, old saves and an
unloaded module keep 0.9 behaviour, and a malformed bench never blocks removal. Run from the project root."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}
def runtime(mods):
    vm=LuaRuntime()
    vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
    for k in mods:
        vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
    vm.execute("""
B=shadetree_bottom
function engine(style) return {bottom=B.new(style),top={head={0,0},crankgear=false,cover=false},service={stage="stand"}} end
function mains(d)
 assert(B.act(d,"crank",0))
 for i=1,5 do assert(B.act(d,"main"..i,0)) end
 for i=1,10 do for k=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
end
-- Loosen both rod bolts, pull the cap and the piston.
function pull(d,i)
 for j=2*i-1,2*i do for k=1,3 do assert(B.act(d,"rodBolt"..j,-1)) end end
 assert(B.act(d,"rodCap"..i,0))
 return B.act(d,"piston"..i,0)
end
-- Assembled engines: drop the pan and oil pump before the rods are reachable.
function strip(d)
 local b=d.bottom
 for i=1,8 do for k=1,3 do assert(B.act(d,"panBolt"..i,-1)) end end
 for _,k in ipairs({"pan","panSeal","pickup","pump"}) do assert(B.act(d,k,0)) end
 assert(not b.pan and not b.pump and b.oil==0 and B.valid(b))
end
function splitBench()
 local c={}
 for i=1,8 do c[i]={rod=0,piston=0,bearing=false} end
 return {kit=false,cyl=c}
end
""")
    return vm

# Module not loaded: bench data in a save is ignored and 0.9 installs work.
runtime(['bottom']).execute("""
local d=engine("bare")
local b=d.bottom
assert(B.buy(d,1))
mains(d)
b.pistons1000=splitBench()
assert(B.act(d,"piston1",0) and b.piston[1] and b.stock[5]==7 and b.stock[7]==7)
assert(B.act(d,"piston1",0) and not b.piston[1] and b.stock[5]==8)
assert(b.pistons1000.cyl[1].rod==0,"bottom leaves bench data alone without the module")
""")

runtime(['bottom','pistons1000']).execute("""
local P=shadetree_pistons1000
-- Stock 353/383 and old saves: no field, pull and refit as in 0.9.
for _,style in ipairs({"353","383"}) do
 local d=engine(style)
 local b=d.bottom
 local id=b.pistonId
 local ok,msg=B.act(d,"rodBolt1",-1)
 assert(not ok and msg=="Remove oil pan" and b.rodBolt[1]==3,"pan still guards the rods")
 strip(d)
 assert(pull(d,1) and b.pistons1000==nil and b.stock[5]==1 and b.stock[id]==1)
 assert(B.act(d,"piston1",0) and b.piston[1] and b.stock[5]==0 and b.pistons1000==nil)
 -- Explicit kit mode behaves the same.
 b.pistons1000={kit=true}
 assert(pull(d,2) and B.act(d,"piston2",0) and b.stock[id]==0)
 -- Switch to the bench: a pulled unit comes back assembled and refits.
 assert(P.buy(d,2))
 assert(pull(d,3) and b.stock[5]==1 and b.stock[id]==1)
 local c=b.pistons1000.cyl[3]
 assert(c.rod==5 and c.piston==id and c.bearing and P.ready(d,3))
 d=reload_save(d);b=d.bottom
 -- Split it on the laptop: install is gated with no side effects.
 assert(P.buy(d,5))
 local ok,msg=B.act(d,"piston3",0)
 assert(not ok and msg:find("rod 3") and not b.piston[3] and b.stock[5]==1 and b.stock[id]==1)
 assert(P.turn(d,3,"rod") and P.turn(d,3,"piston"))
 ok,msg=B.act(d,"piston3",0);assert(not ok and msg:find("bearing"))
 assert(P.turn(d,3,"bearing"))
 assert(B.act(d,"piston3",0) and b.piston[3] and b.stock[5]==0 and b.stock[id]==0)
 assert(P.valid(d) and B.valid(b) and P.valid(reload_save(d)))
end

-- Bare block on the bench from the start.
local d=engine("bare")
local b=d.bottom
assert(B.buy(d,1) and P.buy(d,2))
mains(d)
assert(P.buy(d,4))
local ok,msg=B.act(d,"piston2",0);assert(not ok and msg:find("rod 2") and b.stock[5]==8)
for i=1,8 do if i~=2 then assert(B.act(d,"piston"..i,0)) end end
assert(b.stock[5]==1 and b.stock[7]==1 and P.valid(d))
assert(P.buy(d,4) and B.act(d,"piston2",0) and b.stock[5]==0 and b.stock[7]==0)
-- A selection change is still refused by the 0.9 matching rule.
assert(B.act(d,"piston2",0) and b.stock[5]==1)
assert(B.buy(d,6) and b.stock[6]==8)
ok,msg=B.act(d,"piston2",0);assert(not ok and msg:find("Match") and not b.piston[2])
assert(B.select(d,5) and B.act(d,"piston2",0))
-- Malformed bench: removal still works, install refuses.
b.pistons1000.cyl[2]={rod=0,piston=7,bearing=false}
assert(not P.valid(d))
assert(B.act(d,"piston1",0) and not b.piston[1] and b.stock[5]==1)
ok,msg=B.act(d,"piston1",0);assert(not ok and msg:find("Invalid"))
b.pistons1000={kit=true}
assert(B.act(d,"piston1",0) and b.stock[5]==0,"kit mode restores 0.9 installs")
print("PASS joinpistons1000 bottom gating, removal, legacy and kit mode")
""")
