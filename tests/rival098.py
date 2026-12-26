"""One local at a time, a part on the line, and a starting car that is rough but always runs."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
L=LuaRuntime();L.execute('package.path="mod/lua/common/?.lua;"..package.path')
L.execute(Path('tests/surgery11.py').read_text().split('"""')[3])
G=Path('mod/lua/ge/extensions/shadetree')
for k in ('top bottom fleet shop business assembly tools1000 loose1000 bounds1000 dyno tune parts health systems engineering performance undercar running600 '
          'garage290 metering900 catalog900 clock600 carry1000 bay1000 delivery170 racing consequences1000 scenarios').split():
    L.globals()['shadetree_'+k]=L.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
L.execute(r"""
local A,H,C,R=shadetree_assembly,shadetree_health,shadetree_scenarios,shadetree_racing
-- Rough start: many saves, always valid, always runs, never healthy, not all the same.
local kinds,low,high={},1,0
for n=1,60 do
 local d=assert(C.build(5),"build "..n)
 assert(A.valid(d) and A.fault(d)>=0,"will not run")
 local ok,why=shadetree_systems.status and shadetree_systems.status(d)
 local f=H.factor(d);low,high=math.min(low,f),math.max(high,f)
 assert(H.condition(d)<75)
 kinds[d.spark.timing..tostring(d.links.vacuum)..tostring(d.health.damage[78]>=50 or d.health.damage[79]>=50)]=true
end
local n=0;for _ in pairs(kinds) do n=n+1 end
print(string.format("rough cars: power %.2f to %.2f of healthy, %d different mixes",low,high,n))
assert(high<.95 and low>.6 and n>=5)
-- The ladder.
local d=assert(C.build(5));local b=d.business
local x=R.rival098(d);assert(x.name=="Wes" and x.target==15 and x.fee==0 and x.prize and not x.rule)
b.racing500={mode=1,dial=16.8,runs={},best={},entries=0,alder130={earned={},drivers={},wes={w=0,l=3}}}
x=R.rival098(d);assert(x.name=="Wes" and x.l==3,"a loss keeps him")
b.racing500.alder130.wes.w=1
x=R.rival098(d);assert(x.name=="Jimmy" and x.fee==45 and x.purse==145 and x.target<15,x.name)
b.cash=10;assert(R.rival098(d).short);b.cash=900
local seen={}
for _,name in ipairs({"Jimmy","Dale","Ray","Tanya","Hank","Eddie"}) do
 x=R.rival098(d);assert(x.id and not seen[x.name]);seen[x.name]=x
 b.racing500.alder130.drivers[x.name]={w=1,l=0,best=13,won=true}
end
assert(R.rival098(d).done and R.valid(b.racing500))
-- Every prize is a real part in a real box, and can be taken back if the save fails.
local V=dofile("mod/lua/common/stgRival098.lua")
d.bay1000=d.bay1000 or shadetree_bay1000.bag120(d)
for i=19,25 do
 local undo=V.hold(d);local had=d.delivery170 and #d.delivery170.orders or 0
 local said=V.prize(i,d);local got=V.pay(d,i);assert(got==said and got,"no prize "..i)
 assert(#d.delivery170.orders>had and shadetree_delivery170.valid(d) and shadetree_carry1000.check(d) and A.valid(d),"bad parcel "..i)
 undo();assert((d.delivery170 and #d.delivery170.orders or 0)==had and shadetree_delivery170.valid(d) and A.valid(d),"not undone "..i)
 assert(V.pay(d,i))
end
-- Jimmy never pays with the shop 4V and dual plane every garage starts with,
-- and skips one already bought. A failed save takes the record back too.
do
 local C9=shadetree_catalog900
 local e=assert(C.build(10));e.bay1000=e.bay1000 or shadetree_bay1000.bag120(e)
 assert(V.prize(20,e)=="Tri-County 600 vacuum and Canyon Air-Gap Dual",V.prize(20,e))
 local undo=V.hold(e);assert(V.pay(e,20) and C9.valid(e) and e.catalog900.owned.c3 and e.catalog900.owned.i3)
 for _,o in ipairs(e.delivery170.orders) do for _,p in ipairs(o.pieces) do assert(p.item.info.variant>1 and p.item.info.paid090,"shop part") end end
 undo();assert(e.catalog900==nil and A.valid(e))
 e.catalog900=C9.new();e.catalog900.owned.i3=true
 assert(V.prize(20,e)=="Tri-County 600 vacuum and Canyon Street Dual",V.prize(20,e))
end
print("prizes boxed:",#d.delivery170.orders)
assert(V.gap({valid=true,quarter=15.84},{name="Wes",target=15}):find("0.84 s away"))
""")
print('PASS')
