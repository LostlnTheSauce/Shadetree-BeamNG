"""1.0.0 piston subassembly bench. Stock 353/383 and old saves stay ready, the bench unpacks kits
from bottom stock without duplicating rods or pistons, manual piston/rod/bearing toggles gate
installation through M.ready, and state survives a JSON reload. Run from the project root."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
for k in ('bottom','pistons1000'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local B,P=shadetree_bottom,shadetree_pistons1000
local function engine(style) return {bottom=B.new(style),top={head={0,0},crankgear=false,cover=false},service={stage="stand"}} end
-- The hook bottom.piston should run before fitting a unit.
local function fit(d,i)
 local ok,msg=P.ready(d,i)
 if not ok then return false,msg end
 return B.act(d,"piston"..i,0)
end

-- Stock 353 / 383 and old saves: no field, every cylinder ready.
for _,style in ipairs({"353","383"}) do
 local d=engine(style)
 assert(P.valid(d) and d.bottom.pistons1000==nil)
 for i=1,8 do
  assert(P.ready(d,i) and P.has(d,i,"cap") and P.has(d,i,"piston") and P.has(d,i,"bearing"))
 end
 local rows=P.rows(d)
 assert(#rows==10 and rows[1].active and not rows[2].active and rows[3].spec=="In block")
 assert(P.buy(d,2))
 local c=d.bottom.pistons1000.cyl[1]
 assert(c.rod==5 and c.piston==(style=="383" and 8 or 7) and c.bearing)
 assert(not P.turn(d,1,"rod") and not P.buy(d,3),"installed units stay in the block")
 d=reload_save(d)
 assert(P.valid(d) and P.ready(d,8))
 assert(P.buy(d,1) and d.bottom.pistons1000.kit==true and P.valid(reload_save(d)))
end
local bad=engine("353");bad.bottom.pistons1000={kit=false}
assert(not P.valid(bad),"bench without cylinders")
bad.bottom.pistons1000={kit=false,cyl={}}
for i=1,8 do bad.bottom.pistons1000.cyl[i]={rod=0,piston=7,bearing=false} end
assert(not P.valid(bad),"piston without rod")

-- Bare block with a 353 rebuild kit on the rack.
local d=engine("bare")
local b=d.bottom
assert(B.buy(d,1) and b.stock[5]==8 and b.stock[7]==8)
for i=1,8 do assert(P.ready(d,i)) end
assert(P.buy(d,2))
for i=1,8 do assert(P.ready(d,i),"kits unpack assembled") end
assert(P.rows(d)[3].tip:find("split"))
-- Split cylinder 1 from the laptop and rebuild it by hand.
assert(P.buy(d,3))
assert(not P.has(d,1,"rod") and not P.has(d,1,"piston") and not P.has(d,1,"bearing"))
assert(not P.ready(d,1))
assert(not P.turn(d,1,"piston") and not P.turn(d,1,"bearing"),"rod comes first")
assert(P.turn(d,1,"rod"))
local ok,msg=P.ready(d,1);assert(not ok and msg:find("bearing"))
assert(P.turn(d,1,"bearing"))
ok,msg=P.ready(d,1);assert(not ok and msg:find("Pin"))
assert(P.turn(d,1,"piston") and P.ready(d,1))
assert(not P.turn(d,1,"rod"),"rod locked under piston and bearing")
-- No duplicates: bench parts come only from the rack.
assert(P.turn(d,2,"piston") and P.turn(d,2,"bearing") and P.turn(d,2,"rod"))
assert(B.select(d,6))
ok,msg=P.turn(d,2,"rod");assert(not ok and msg:find("No spare"))
assert(B.select(d,5))
assert(P.buy(d,4) and P.ready(d,2))
-- Changing the selection flags mismatched units and the row splits them.
assert(B.select(d,6))
ok,msg=P.ready(d,3);assert(not ok and msg:find("match"))
assert(P.rows(d)[5].tip:find("split"))
assert(B.select(d,5) and P.ready(d,3))

-- Install with one unit still split.
assert(B.act(d,"crank",0))
for i=1,5 do assert(B.act(d,"main"..i,0)) end
for i=1,10 do for k=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
assert(P.buy(d,6) and not P.has(d,4,"rod"))
ok,msg=fit(d,4);assert(not ok and msg:find("rod 4"))
assert(not b.piston[4])
for i=1,8 do if i~=4 then assert(fit(d,i)) end end
assert(b.stock[5]==1 and b.stock[7]==1 and P.valid(d))
assert(not P.turn(d,1,"bearing") and P.has(d,1,"piston") and not P.has(d,1,"cap"))
assert(B.act(d,"rodCap1",0) and P.has(d,1,"cap"))
assert(P.buy(d,6) and fit(d,4))
assert(b.stock[5]==0 and b.stock[7]==0 and P.valid(d))
-- Pull one back out: the unit returns to the bench assembled.
assert(B.act(d,"rodCap1",0) and fit(d,1) and not b.piston[1])
assert(b.stock[5]==1 and P.ready(d,1) and P.has(d,1,"bearing"))
d=reload_save(d);b=d.bottom
assert(P.valid(d) and P.ready(d,1) and b.pistons1000.cyl[4].rod==5)
-- Rack parts leaving trims bench units instead of duplicating them.
b.stock[7]=0
assert(P.valid(d) and b.pistons1000.cyl[1].piston==0 and b.pistons1000.cyl[1].rod==5)
assert(not P.ready(d,1) and not P.turn(d,1,"piston"))
print("PASS pistons1000 bench subassembly, gating, stock 353/383 and reload")
""")
