"""What hurt a part is recorded on it, and stays with it on the bench, in a save and in another engine."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
lua.execute(r"""
local H,A=shadetree_health,shadetree_assembly
local d=A.new();H.new(d)
local h=d.health
local function clear() for i=1,79 do h.damage[i]=0 end;h.how097=nil end
assert(H.valid(h) and not H.blame097(d,h.rev,0,0,0) and h.how097==nil,"a healthy car writes nothing")
-- Oil marks shells and journals only.
for i=25,32 do h.damage[i]=60 end;h.damage[75]=45;h.damage[76]=40
for n=1,30 do H.blame097(d,h.rev,2,0,0) end
assert(H.marked097(d,25) and H.marked097(d,75) and not H.marked097(d,9) and not H.marked097(d,78))
assert(h.how097.s25<=60 and H.valid(h))
-- The same wear from plain miles, or from an old save, says nothing.
clear();h.damage[25]=60;assert(not H.marked097(d,25))
H.blame097(d,h.rev,2,0,0);assert(not H.marked097(d,25),"a little oil loss does not claim old wear")
-- Lean marks the crown. Heat marks the gaskets.
clear();h.damage[9],h.damage[78]=70,55
for n=1,60 do H.blame097(d,h.rev,0,1,0) end
assert(H.marked097(d,9) and not H.marked097(d,78))
for n=1,40 do H.blame097(d,h.rev,0,0,1) end
assert(H.marked097(d,78) and not H.marked097(d,25))
-- A new gasket is clean at once.
h.damage[78]=0;H.blame097(d,h.rev,0,0,0);assert(not H.marked097(d,78) and h.how097.s78==nil)
-- Stale or nonsense reports are refused.
assert(not H.blame097(d,h.rev+1,1,1,1) and not H.blame097(d,h.rev,0/0,0,0) and not H.blame097(d,h.rev,-1,0,0) and not H.blame097(d,h.rev,99,0,0))
h.how097.s40=3;assert(not H.valid(h));h.how097.s40=nil;assert(H.valid(h))
-- Off the crank, onto the shelf and back in: the mark goes with the part.
local j=d.bottom.pistonId
local token=H.beforePart(d,"piston1")
d.bottom.stock[j]=(d.bottom.stock[j] or 0)+1
H.afterPart(d,token)
assert(not H.marked097(d,9) and H.valid(h))
local r=h.shelf["piston"..j];r=r[#r]
assert(r.how097 and r.how097.s2>20,"shelf lost the mark")
token=H.beforePart(d,"piston1")
d.bottom.stock[j]=d.bottom.stock[j]-1
H.afterPart(d,token,true)
assert(H.marked097(d,9) and H.valid(h),"refit lost the mark")
""")
carb=Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text()
assert '%.6f,%.6f,%.6f,%.6f' in carb
print("PASS cause recorded for oil, lean and heat, clean car silent, travels with the part, validation")
lua.globals()['shadetree_consequences1000']=lua.execute(Path('mod/lua/ge/extensions/shadetree/consequences1000.lua').read_text(encoding='utf-8-sig'))
lua.execute(r"""
local H,A,C=shadetree_health,shadetree_assembly,shadetree_consequences1000
local d=A.new();H.new(d);local h=d.health
for i=1,79 do h.damage[i]=0 end
H.blame097(d,h.rev,2,2,0);assert(not h.warp097,"only heat warps a head")
for n=1,60 do H.blame097(d,h.rev,0,0,1) end
assert(h.warp097[1]>4 and h.warp097[1]>h.warp097[2] and H.valid(h))
local bow=h.warp097[1]
-- A new gasket does not flatten the head, and goes early on it.
h.damage[78],h.damage[79]=0,0
for n=1,1800 do C.tick(d,1,2500,.5) end
assert(h.warp097[1]==bow and h.damage[78]>5,"new gasket "..h.damage[78])
local flat=A.new();H.new(flat);for i=1,79 do flat.health.damage[i]=0 end
for n=1,1800 do C.tick(flat,1,2500,.5) end
assert(flat.health.damage[78]==0,"a flat head hurt its gasket")
-- The warp leaves with the casting and comes back with it.
local id=d.top.head[1]
local sku=id+5
local tok=H.beforePart(d,"head1")
d.top.stock[sku]=(d.top.stock[sku] or 0)+1;H.afterPart(d,tok)
local q=h.shelf["head"..sku]
assert(h.warp097[1]==0 and q[#q].warp097==bow and H.valid(h))
tok=H.beforePart(d,"head1")
d.top.stock[sku]=d.top.stock[sku]-1;H.afterPart(d,tok,true)
assert(h.warp097[1]==bow and H.valid(h))
h.warp097[1]=99;assert(not H.valid(h))
""")
print("PASS head warp from heat only, survives a new gasket, travels with the casting")
