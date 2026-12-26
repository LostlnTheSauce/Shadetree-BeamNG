"""Check serial identity, parcel exclusivity and migration in the production Lua."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
for mod in ('bottom','fleet','top','shop','assembly'):
    lua.globals()['shadetree_'+mod]=lua.execute(Path('mod/lua/ge/extensions/shadetree',mod+'.lua').read_text())
lua.execute("""
local A,T,B=shadetree_assembly,shadetree_top,shadetree_shop
local old=A.new()
old.schema=7;old.top=nil;old.delivery=nil
local d=A.fromV7(old)
assert(A.valid(d) and not old.top and d.schema==9)
for i=1,11 do
 assert(B.buy(d,i,false) and A.valid(d))
 assert(not B.buy(d,i,false) and A.valid(d))
 assert(B.buy(d,i,true) and A.valid(d))
 assert(B.open(d) and d.top.stock[i]==2 and A.valid(d))
 assert(not B.open(d) and d.top.stock[i]==2)
end
local t=d.top
assert(#t.orders==22)
d.delivery=3;assert(not A.valid(d));d.delivery=0
t.orders[1].at="unknown";assert(not A.valid(d));t.orders[1].at="rack"
d.loc.iron=12
d.loc.oldL,d.loc.oldR=13,14
d.service.stage="stand"
d.service.covers[1]=false
for i=1,8 do d.service.rods[i]=false;d.service.rockers[i]=false;t.bolt[i]=0 end
t.exhaust[1]=false
assert(T.act(d,"head1",0))
t.selected=10
assert(T.act(d,"head1",0))
local unit=t.orders[19]
assert(unit.at=="head1" and unit.sku==10)
for i=1,8 do assert(T.act(d,"valve"..i,0));assert(T.act(d,"spring"..i,0)) end
assert(T.act(d,"head1",0))
assert(unit.at=="rack" and unit.sku==7 and T.valid(t))
print("PASS 22 orders, 11 SKUs, package interlocks, reclassified head and serial identity")
""")
