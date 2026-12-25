"""Walk the Pick-n-Pull: inspect and pull by hand, pay at the counter, haul home, rotate the rows."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','tools1000','bounds1000','salvage700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,Y,T,B=shadetree_assembly,shadetree_salvage700,shadetree_clock600,shadetree_business
local function count(t) local n=0;for _,v in pairs(t or {}) do if v==true then n=n+1 end end;return n end
local function find(d,i,key) for _,p in ipairs(Y.points(d,i)) do if p.key==key then return p end end end
-- Inspect, then pull. Anything in the way comes off first.
local function take(d,i,key,depth)
 assert((depth or 0)<12,"dependency loop at "..key)
 if find(d,i,key).removed then return end
 local ok,msg=Y.inspect(d,i,key)
 local tries=0
 while not ok do
  tries=tries+1;assert(tries<=12,key)
  local label=assert(msg:match("^Remove (.+) first$"),key.." "..tostring(msg))
  for _,p in ipairs(Y.points(d,i)) do if p.label==label then take(d,i,p.key,(depth or 0)+1) end end
  ok,msg=Y.inspect(d,i,key)
 end
 local h=find(d,i,key).fasteners
 if h then
  assert(not Y.pull(d,i,key))
  assert(shadetree_tools1000.select(d,"combo",h[1]))
  for n=1,h[2] do for turn=1,6 do assert(Y.turn400(d,i,key,n,-1)) end end
 end
 ok,msg=Y.pull(d,i,key)
 assert(ok,key.." "..tostring(msg))
 assert(find(d,i,key).removed and Y.valid(d))
end
local function pick(d)
 local first,truck
 for k,r in ipairs(Y.rows(d,1)) do
  if r.action=="Pay + yard truck" then truck=truck or k
  elseif r.action and r.action:match("^Pay") then first=first or k end
 end
 return first,truck
end

local d=A.new()
local function yard() return d.business.yard700 end
local function inv()
 local n=0
 for _,v in ipairs(d.top.stock) do n=n+v end
 local v=d.vehicle600 or {}
 return n+#(d.bins and d.bins.used or {})+count(d.performance and d.performance.owned)+count(d.systems and d.systems.paid)
  +count(d.aux and d.aux.paid)+count(d.business.car500.owned)+count(v.running and v.running.owned)+count(v.owned)+#yard().ship
end

-- Legacy save: browsing works and writes nothing.
assert(Y.valid(d))
local names={}
for i,v in ipairs(Y.list(d)) do names[i]=v.name;assert(#v.story>20 and v.row==i and v.pulled==0 and v.parts>8) end
assert(#names==4)
assert(#Y.rows(d,1)==5 and #Y.rows(d,2)==2)
for i=1,4 do
 local keys={}
 for _,p in ipairs(Y.points(d,i)) do
  assert(type(p.key)=="string" and not keys[p.key],"duplicate point "..tostring(p.key))
  assert(type(p.label)=="string" and type(p.x)=="number" and type(p.y)=="number" and type(p.z)=="number" and p.removed==false)
  keys[p.key]=true
 end
 assert(keys.head_L and keys.cam and keys.wheel_FL and keys.shaft and keys.oilpump)
end
assert(d.business==nil,"browsing must not touch the save")

local b=B.ensure(d);b.economy=true;b.cash=40000
shadetree_coach600.ensure(d);shadetree_running600.ensure(d);shadetree_undercar.ensure(d)
assert(A.valid(d))
-- The used-engine classifieds refresh must not reroll the yard.
b.seed=b.seed+1
for i,v in ipairs(Y.list(d)) do assert(v.name==names[i],"yard rerolled") end

-- No instant pulls: inspect first, and nothing comes off through what covers it.
assert(not Y.pull(d,1,"head_L"))
assert(not Y.inspect(d,1,"head_L"))
assert(not Y.inspect(d,1,"nonsense") and not Y.inspect(d,9,"hood"))
assert(b.cash==40000,"refusals are free")
for i=1,4 do for _,p in ipairs(Y.points(d,i)) do take(d,i,p.key) end end
assert(d.business.cash==40000,"inspect and dismantle before spending")
for i=1,4 do for _,p in ipairs(Y.points(d,i)) do assert(p.removed and p.inspected) end end
for i,v in ipairs(Y.list(d)) do assert(v.pulled==v.parts) end
assert(not Y.pull(d,1,"wheel_FL"),"no second pull")
assert(Y.valid(d) and A.valid(d))

-- The counter: cash checks, one real shelf item per purchase, nothing twice.
local first=assert(pick(d),"something worth buying")
d.business.cash=0
assert(not Y.buy(d,first,1))
d.business.cash=40000
local inv0,bought,trucked,clock=inv(),0,false,T.minutes(d)
for _=1,200 do
 local first,truck=pick(d)
 local k=not trucked and truck or first or truck
 if not k then break end
 local row=Y.rows(d,1)[k]
 local before=d.business.cash
 local ok,msg=Y.buy(d,k,1)
 assert(ok,row.name.." "..tostring(msg))
 assert(d.business.cash==before-row.price,row.name.." charged "..(before-d.business.cash).." for "..row.price)
 bought=bought+1
 assert(inv()==inv0+bought,"real inventory for "..row.name)
 assert(A.valid(d) and Y.valid(d),row.name)
 if row.action=="Pay + yard truck" then
  trucked=true
  assert(not Y.buy(d,1,2),"truck still on the road")
  assert(Y.rows(d,2)[2].action=="Skip time")
 end
end
assert(bought>=8 and trucked,"bought "..bought)
assert(T.minutes(d)>clock+40,"hauling heavy parts takes shop time")
for _,r in ipairs(Y.rows(d,1)) do assert(not (r.action or ""):match("^Pay"),"left at the counter "..r.name) end
assert(not Y.buy(d,#Y.rows(d,1)+1,1))

-- The yard truck.
assert(#yard().ship==1)
if yard().ship[1].at>T.minutes(d) then assert(Y.buy(d,2,2),"wait for the truck") else assert(not Y.buy(d,2,2)) end
local k0=inv()
assert(Y.buy(d,1,2))
assert(#yard().ship==0 and inv()==k0)
assert(not Y.buy(d,1,2))
assert(A.valid(d) and Y.valid(d))
assert(d.bins and #d.bins.used>=1 and d.bins.used[1].w>=0 and d.bins.used[1].tag:match("^Y%d+%-%d+%-%d+%-%d+$"))
assert(d.top.stock[6]+d.top.stock[7]>=1)

-- Corrupt records are rejected.
local y=yard()
y.week=-1;assert(not Y.valid(d));y.week=0
y.donors[1].pulled.bogus=true;assert(not Y.valid(d));y.donors[1].pulled.bogus=nil
local r2=y.roster[2]
y.roster[2]=y.roster[1];assert(not Y.valid(d))
y.roster[2]=r2
y.ship[1]={pool=1,lot=1,w={},price=5,at=0,paid=false};assert(not Y.valid(d));y.ship[1]=nil
assert(Y.valid(d) and A.valid(d))

-- Sandbox: every step works without cash.
local s=A.new()
B.ensure(s).economy=false
shadetree_undercar.ensure(s)
take(s,1,"wheel_FL")
assert(s.business.cash==6500)
local heads,paid=0
for i=1,4 do
 if not paid then
  take(s,i,"head_L")
  for k,r in ipairs(Y.rows(s,1)) do
   if r.action=="Pay & load yourself" and r.name:match("head") and not paid then
    heads=s.top.stock[6]+s.top.stock[7]
    assert(Y.buy(s,k,1))
    paid=true
   end
  end
 end
end
assert(paid and s.top.stock[6]+s.top.stock[7]==heads+1)
assert(s.business.cash==6500 and A.valid(s))

-- Monday midnight: new donors, fresh parts, new gate. Unpaid parts go back on the cars.
local week=s.business.yard700.week
T.skip(s,168)
assert(Y.valid(s))
for i=1,4 do for _,p in ipairs(Y.points(s,i)) do assert(not p.removed and not p.inspected) end end
assert(Y.inspect(s,1,"wheel_FL"))
assert(s.business.yard700.week==week+1 and s.business.yard700.gate==true)
print("PASS hand pulls, gate, counter purchases",bought,"across systems, yard truck, sandbox, rotation and validation")
""")
