"""Exercise the workshop terminal against real project records."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
for k in ('top','bottom','fleet','shop','assembly','dyno','desktop'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text())
lua.execute("""
local A,M=shadetree_assembly,shadetree_desktop
local probe=shadetree_bottom.new("383")
probe.pin=1.43000000000000016
assert(shadetree_bottom.valid(probe) and probe.pin==1.43)
probe.pin=1.43001
assert(not shadetree_bottom.valid(probe))
local d=A.new()
local p={d=d,i=1,tab=1}
local function cmd(a,n,expect)
 local ok,changed,close,swap=M.command(p,a,n)
 assert(ok==(expect~=false),p.message or a)
 assert(type(changed)=='boolean' and type(close)=='boolean' and type(swap)=='boolean')
 assert(A.valid(d),a)
 return changed,close,swap
end
for t,count in ipairs({11,17,5,1,6,1,shadetree_shop.pages}) do
 cmd('tab',t)
 local v=M.payload(p)
 assert(#v.rows==count and v.tab==t)
 for i,r in ipairs(v.rows) do
   assert(r.name and r.tip and r.spec)
   cmd('row',i)
   if t<=2 then cmd('check'); assert(p.message and not p.message:find("nil")) end
   if t==7 then assert(#r.lines==5) end
 end
 cmd('next',1); assert(p.i==1)
 cmd('next',-1); assert(p.i==count)
 cmd('row',count+1,false)
end
cmd("tab",9,false)
cmd("tab",8)
cmd("row",3);cmd("use",nil,false)
cmd("row",1);cmd("use");assert(d.garage.level==1 and d.garage.tripod==1)
cmd("row",2);cmd("use");assert(d.garage.light==2)
cmd("row",3);cmd("use");assert(d.garage.tripod==2)

cmd('tab',2);cmd('row',2);assert(cmd('use'))
assert(d.ship==2 and d.bottom.stock[2]==0)
cmd('tab',1);cmd('use',0,false)
assert(not M.unpack(d) and M.payload(p).wait>0);d.eta=os.time()-1
assert(M.unpack(d) and d.bottom.stock[2]==1 and d.ship==0)
cmd('row',7);assert(cmd('use'));assert(d.delivery==7)
cmd('tab',2);cmd('use',0,false)
assert(not M.unpack(d) and M.payload(p).wait>0);d.eta=os.time()-1
assert(M.unpack(d) and d.top.stock[7]==1 and d.delivery==0)
assert(not M.unpack(d))
p.walkIn=true
cmd('tab',3,false)
cmd('row',9);cmd('use');assert(d.bottom.stock[9]==8)
cmd('row',4);local changed,close=cmd('select');assert(changed and close and d.bottom.wantCrank==4)
cmd('tab',1);cmd('row',8);cmd('use');assert(d.top.stock[8]==1)
p.walkIn=false
cmd('tab',3);cmd('row',1);cmd('use');cmd('row',5);cmd('use')
cmd('tab',6)
assert(M.payload(p).plot)
cmd('row',2);assert(not M.payload(p).plot)
cmd('row',3);assert(M.payload(p).plot)
cmd('tab',4);cmd('rename');cmd('row',2);cmd('use',0,false)
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
d.links.fuel=false
local changed,close,swap=cmd('use');assert(changed and close and swap and d.serial==2 and d.garage.level==1)
cmd('tab',5);assert(not cmd('use'))
cmd('row',2);assert(cmd('use'));cmd('row',3);assert(cmd('use'))
cmd('tab',2);cmd('row',2);cmd('check');assert(p.message:find("fits"))
cmd('tab',4);cmd('row',3);assert(not cmd('scrap'))
cmd('row',3);assert(not cmd('scrap'));assert(cmd('scrap') and #d.rack==1)
assert(select(2,cmd('close')))
""")
print("desktop12 ok")
