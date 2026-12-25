"""Yard cams and heads keep their wear: health.shelf records at the front of the rack, tray refits
keep their own record, the yard truck does the same on unload, nothing is counted twice, and the
freight page names the car the truck unloads onto."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','tools1000','bounds1000','salvage700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(v) for k,v in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute("""
local A,Y,T,B,H,O=shadetree_assembly,shadetree_salvage700,shadetree_clock600,shadetree_business,shadetree_health,shadetree_ownership600
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function diff(a,b,p)
 if type(a)~=type(b) then return p end
 if type(a)~="table" then if a~=b then return p end;return end
 for k,v in pairs(a) do local q=diff(v,b[k],p.."."..tostring(k));if q then return q end end
 for k in pairs(b) do if a[k]==nil then return p.."."..tostring(k) end end
end
local function same(a,b) return diff(a,b,"")==nil end
local function point(d,i,key) for _,p in ipairs(Y.points(d,i)) do if p.key==key then return p end end end
local function take(d,i,key,depth)
 assert((depth or 0)<12,"dependency loop at "..key)
 if point(d,i,key).removed then return end
 local ok,msg=Y.inspect(d,i,key)
 local tries=0
 while not ok do
  tries=tries+1;assert(tries<=12,key)
  local label=assert(msg:match("^Remove (.+) first$"),key.." "..tostring(msg))
  for _,p in ipairs(Y.points(d,i)) do if p.label==label then take(d,i,p.key,(depth or 0)+1) end end
  ok,msg=Y.inspect(d,i,key)
 end
 local h=point(d,i,key).fasteners
 if h then
  assert(not Y.pull(d,i,key))
  assert(shadetree_tools1000.select(d,"combo",h[1]))
  for n=1,h[2] do for turn=1,6 do assert(Y.turn400(d,i,key,n,-1)) end end
 end
 ok,msg=Y.pull(d,i,key)
 assert(ok,key.." "..tostring(msg))
end

-- Castings by counter label, and the damage slots each one fills when fitted.
local SKU={["Factory hydraulic cam"]=1,["Tow & RV cam"]=2,["Street 268 cam"]=3,["Street / Strip cam"]=4,["Factory iron head"]=6,["Street alloy head"]=7}
local HEAD1={}
for j=1,4 do for k=32,48,8 do HEAD1[#HEAD1+1]=k+j end end
local function casting(r) return SKU[r.name:match("^(.-)   /") or ""] end
local function shelfKey(sku) return (sku<=5 and "cam" or "head")..sku end
local function fitKey(sku) return sku<=5 and "cam" or "head1" end
local function slots(sku) return sku<=5 and {73} or HEAD1 end
local function pct(r) return tonumber(r.spec:match("^(%d+)%%")) end

-- 1. A legacy save browses the freight page without writing, and names its one car.
local old=A.new()
local snap=copy(old)
local r1=Y.rows(old,2)[1]
assert(r1.spec:find("^0 at the garage door") and r1.spec:find("For Original Barstow",1,true),r1.spec)
assert(same(snap,old) and old.business==nil,"browsing the freight page wrote to a legacy save")
print("ok   legacy freight page names Original Barstow")

-- 2. A legacy engine with no health record buys its first yard casting.
local d=A.new()
d.health=nil
local b=B.ensure(d);b.economy=true;b.cash=40000
shadetree_coach600.ensure(d);shadetree_running600.ensure(d);shadetree_undercar.ensure(d)
assert(A.valid(d))
for i=1,4 do for _,key in ipairs({"cam","head_L","head_R"}) do take(d,i,key) end end
local function row(want)
 for k,r in ipairs(Y.rows(d,1)) do
  local s=casting(r)
  if s and r.action and r.action:match("^Pay") and want(r,s) then return k,r,s end
 end
end
local function carried(r) return r.action~="Pay + yard truck" end
local exp={}
local function expect(sku,w) exp[sku]=exp[sku] or {};table.insert(exp[sku],1,w) end
local function stock() local n=0;for i=1,11 do n=n+d.top.stock[i] end;return n end
local function offers(r)
 local n=0
 for _,q in ipairs(Y.rows(d,1)) do if q.name==r.name and q.spec:sub(1,4)==r.spec:sub(1,4) and (q.action or ""):match("^Pay") then n=n+1 end end
 return n
end
local function pay(k,r,s)
 local cash,n,ship,o=d.business.cash,stock(),#d.business.yard700.ship,offers(r)
 local ok,msg=Y.buy(d,k,1)
 assert(ok,r.name.." "..tostring(msg))
 assert(d.business.cash==cash-r.price,r.name.." charged wrong")
 assert(A.valid(d) and Y.valid(d) and H.valid(d.health),r.name)
 if carried(r) then
  assert(stock()==n+1 and #d.business.yard700.ship==ship,r.name.." counted twice")
  assert(d.top.selected==s,"the yard casting is selected like a shop buy")
  expect(s,100-pct(r))
 else
  assert(stock()==n and #d.business.yard700.ship==ship+1,r.name.." on the truck")
 end
 -- The lot leaves the counter: one row for a light part, load and truck rows for a heavy one.
 local heavy=r.action~="Pay & carry"
 assert(offers(r)==o-(heavy and 2 or 1),"still offered "..r.name)
end
local k,r,s=row(function(r,s) return carried(r) and s<=5 end)
if not k then k,r,s=row(carried) end
assert(k,"no casting worth buying")
-- A refused purchase writes nothing, not even a health record.
d.business.cash=0
snap=copy(d)
assert(not Y.buy(d,k,1) and same(snap,d) and d.health==nil,"refused purchase wrote")
d.business.cash=40000
pay(k,r,s)
local q=assert(d.health and d.health.shelf[shelfKey(s)],"yard casting has no health.shelf record")
assert(#q==1 and q[1].at==1 and #q[1].v==#slots(s))
for _,v in ipairs(q[1].v) do assert(v==exp[s][1] and v>0) end
print("ok   first yard "..shelfKey(s).." creates its health record at "..exp[s][1].."% wear")

-- 3. A part removed to a tray keeps the rear slot. A yard casting bought meanwhile goes to the
-- front, so the tray refit restores the removed part and the next fit takes the yard part.
local function fit(sku,refit)
 local tok=H.beforePart(d,fitKey(sku))
 if refit then d.top.refit=true end
 d.top.stock[sku]=d.top.stock[sku]-1
 d.top.refit=nil
 H.afterPart(d,tok,refit)
 return d.health.damage[slots(sku)[1]]
end
local function remove(sku,wear)
 for _,i in ipairs(slots(sku)) do d.health.damage[i]=wear end
 local tok=H.beforePart(d,fitKey(sku))
 d.top.stock[sku]=d.top.stock[sku]+1
 H.afterPart(d,tok)
end
k,r,s=row(carried)
if k then
 remove(s,33)
 local rear=d.top.stock[s]
 assert(d.health.shelf[shelfKey(s)][#d.health.shelf[shelfKey(s)]].at==rear)
 pay(k,r,s)
 q=d.health.shelf[shelfKey(s)]
 assert(q[1].at==1 and q[1].v[1]==exp[s][1] and q[#q].at==rear+1 and q[#q].v[1]==33,"tray record lost its rear slot")
 assert(fit(s,true)==33,"tray refit took the yard casting's wear")
 for _,i in ipairs(slots(s)) do assert(d.health.damage[i]==33) end
 assert(A.valid(d) and H.valid(d.health))
 print("ok   tray refit keeps its own record beside a yard "..shelfKey(s))
else
 print("skip tray refit: no second casting on the rows this week")
end

-- 4. Everything else, one heavy head on the yard truck. Its wear lands at unload.
local truckW,truckS
k,r,s=row(function(r) return not carried(r) end)
if k then truckW,truckS=100-pct(r),s;pay(k,r,s) end
for _=1,40 do
 k,r,s=row(carried)
 if not k then break end
 pay(k,r,s)
end
assert(not row(function() return true end),"casting left at the counter")
if truckS then
 local before=d.health.shelf[shelfKey(truckS)] and #d.health.shelf[shelfKey(truckS)] or 0
 assert(T.skip(d,3))
 local tr=Y.rows(d,2)[1]
 assert(tr.spec:find("^1 at the garage door") and tr.spec:find("For Original Barstow",1,true),tr.spec)
 local n=stock()
 local ok,msg=Y.buy(d,1,2)
 assert(ok and msg:find("onto Original Barstow",1,true),tostring(msg))
 expect(truckS,truckW)
 assert(stock()==n+1 and #d.business.yard700.ship==0)
 q=d.health.shelf[shelfKey(truckS)]
 assert(#q==before+1 and q[1].at==1 and q[1].v[1]==truckW,"yard truck dropped the head's wear")
 snap=copy(d)
 assert(not Y.buy(d,1,2) and same(snap,d),"second unload wrote")
 print("ok   yard truck "..shelfKey(truckS).." unloads with "..truckW.."% wear")
end

-- 5. Records survive a save round trip and fit in purchase order, newest first.
d=reload_save(d)
assert(A.valid(d) and Y.valid(d) and H.valid(d.health),"reloaded save rejected")
local fitted=0
for sku,list in pairs(exp) do
 q=d.health.shelf[shelfKey(sku)]
 assert(q and #q==#list,shelfKey(sku).." record count")
 for i,w in ipairs(list) do
  assert(q[i].v[1]==w and (i==1 or q[i].at>q[i-1].at),shelfKey(sku).." order")
  for _,v in ipairs(q[i].v) do assert(v==w) end
 end
 for _,w in ipairs(list) do
  assert(fit(sku)==w,shelfKey(sku).." fitted with the wrong wear")
  for _,i in ipairs(slots(sku)) do assert(d.health.damage[i]==w) end
  fitted=fitted+1
 end
 assert(d.health.shelf[shelfKey(sku)]==nil,shelfKey(sku).." records left behind")
end
assert(fitted>=2 and A.valid(d) and H.valid(d.health))
print("ok   "..fitted.." yard castings fitted with their yard wear")

-- 6. A full rack refuses the casting instead of overflowing the shop's 999 limit.
local f=A.new()
B.ensure(f).economy=false
for i=1,4 do take(f,i,"head_L") end
for i=6,11 do f.top.stock[i]=999 end
local full=false
for _,q in ipairs(Y.rows(f,1)) do
 local s=casting(q)
 if s and s>5 then assert(q.action=="Unavailable",q.name);full=full or q.spec:find("Shelf full",1,true) end
end
assert(full,"no head row reported a full shelf")
print("ok   full rack refuses yard heads")

-- 7. After a MotorMart switch the freight page names the car being driven.
local g=A.new()
local gb=B.ensure(g);gb.economy=true;gb.cash=20000
local ok,msg,sw=O.buy(g,10,1);assert(ok and not sw,msg)
ok,msg,sw=O.buy(g,2,2);assert(ok and sw,msg)
local name=g.business.motor600.active.name
assert(name~="Original Barstow")
snap=copy(g)
local tr=Y.rows(g,2)[1]
assert(tr.spec:find("For "..name,1,true) and tr.tip:find(name,1,true),tr.spec)
assert(same(snap,g),"browsing wrote")
print("ok   freight page names "..name)
""")
print("PASS yard cam and head wear on health.shelf, tray refits, yard truck, round trip, full rack and active car on the freight page")
