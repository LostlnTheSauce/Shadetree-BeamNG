"""Validate v9 flat rack swaps, serials, scrapping and storage regressions."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json

lua=LuaRuntime()
for k in ('top','bottom','fleet','shop','assembly'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text())
lua.execute("""
local A,F,B=shadetree_assembly,shadetree_fleet,shadetree_bottom
d=A.new()
assert(A.valid(d) and d.serial==1 and d.nextSerial==2)
for i=1,5 do
 local ok,msg=F.buy(d,i)
 assert(ok and A.valid(d),msg)
 local p=d.rack[i]
 assert(p.serial==i+1 and not p.rack and not p.nextSerial and not p.tool)
 assert((p.bottom.crank)==(i~=1))
 assert((p.top.head[1]>0)==(i>2))
 assert((p.loc.iron==0 or p.loc.dual==0)==(i>3))
end
assert(not F.swap(d,1))
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
d.links.fuel=false
d.ship=2;assert(not F.swap(d,2));d.ship=0
d.service.index=1;assert(not F.swap(d,2));d.service.index=0
d.loc.ratchet=-1;assert(not F.swap(d,2));d.loc.ratchet=2
d.tool=3
local first=d.bottom
for i=1,5 do
 assert(F.swap(d,i) and d.serial==i+1 and d.tool==3 and A.valid(d))
 assert(d.rack[i].bottom==first)
 assert(F.rename(d))
 local name=d.projectName
 assert(F.swap(d,i) and d.bottom==first and d.rack[i].projectName==name)
end
assert(F.swap(d,5))
assert(d.bottom.stroke==3.75 and d.loc.quad==0 and d.top.cam==3)
assert(shadetree_shop.buy(d,8,true))
assert(F.swap(d,5))
assert(F.salvage(d,5))
assert(d.scrap==125 and d.top.stock[7]==2 and d.top.stock[8]==1 and d.top.stock[3]==1)
assert(d.top.orders[1].donor==6 and d.bottom.stock[2]==1 and A.valid(d))
d.rack[4].bottom.wear=100
assert(F.salvage(d,4) and d.scrap==170 and d.bottom.stock[1]==0)
assert(not F.salvage(d,4))
for _,k in ipairs({"serial","projectName"}) do
 local value=d[k];d[k]=nil;assert(not A.valid(d));d[k]=value
 local item=d.rack[1]
 value=item[k];item[k]=nil;assert(not A.valid(d));item[k]=value
end
d.rack[2].serial=1;assert(not A.valid(d));d.rack[2].serial=3
d.rack[1].rack={};assert(not A.valid(d));d.rack[1].rack=nil
d.rack[1].bottom.angle=-1;assert(not A.valid(d));d.rack[1].bottom.angle=0
d.rack[7]=d.rack[1];assert(not A.valid(d));d.rack[7]=nil
assert(F.buy(d,1) and d.rack[4].serial==7)
assert(A.valid(d))
""")
def native(t):
    if not hasattr(t,'items'):return t
    if len(t)>0 and len(list(t.keys()))==len(t):
        return [native(t[i]) for i in range(1,len(t)+1)]
    return {k:native(v) for k,v in t.items()}
def check(d):
    data=json.loads(json.dumps(native(d)))
    assert lua.globals().shadetree_assembly.valid(lua.table_from(data,recursive=True))
check(lua.globals().d)
check(lua.globals().shadetree_assembly.new())
print('PASS factory to crate swaps, serials, salvage, empty and populated save roundtrips')
