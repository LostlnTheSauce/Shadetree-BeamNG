"""0.7.0 composition: career700, tow700, motor700, salvage700 and handling700 on real saves alongside
ownership600, fleet, business and scenarios. Engine, car and shop storage, old and new files, yard
inventory, motor selection, milestones, difficulty and a JSON round trip after every phase.
Known composition issues print as KNOWN lines. Set STRICT700=1 to make them fail the run."""
import json,os
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','career500','scenarios','service600','clock600','career700','tow700','motor700','tools1000','bounds1000','salvage700','handling700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(v) for k,v in pairs.items()}
# The same trip a save takes through jsonWriteFile and jsonReadFile.
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute("""
local A,C,S,O,K,B=shadetree_assembly,shadetree_career700,shadetree_scenarios,shadetree_ownership600,shadetree_clock600,shadetree_business
local Y,T,M,H,F=shadetree_salvage700,shadetree_tow700,shadetree_motor700,shadetree_handling700,shadetree_fleet
local fmt=string.format
known={}
local function probe(ok,msg) if not ok then known[#known+1]=msg end end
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
local files={}
function jsonReadFile(p) if files[p]==nil then error("missing "..p) end;return copy(files[p]) end
function jsonWriteFile(p,d) files[p]=copy(d);return true end
FS={fileExists=function(_,p) return files[p]~=nil end}
guihooks={trigger=function() end}
local function writeChecked(p,d) files[p]=copy(d);return A.valid(files[p]) end
local function slot(i) return i==1 and "settings/shadetree_grant_353_v11.json" or "settings/shadetree_400_slot_"..i..".json" end
local function all(x) return A.valid(x) and C.valid(x) and Y.valid(x) and T.valid(x) and H.valid(x) and M.valid(x) and O.valid(x) end
-- Work always continues on the reloaded copy.
local function persist(x,label)
 local r=reload_save(x)
 local at=diff(x,r,"save")
 assert(not at,label..": reload changed "..tostring(at))
 assert(all(r),label..": reloaded save rejected")
 return r
end

-- Rows and actions ---------------------------------------------------------
local function find(rows,fn) for i,r in ipairs(rows) do if fn(r) then return i,r end end end
local function named(rows,name) return find(rows,function(r) return r.name==name end) end
local function prefixed(rows,s) return find(rows,function(r) return r.name:sub(1,#s)==s end) end
local function acting(rows,a) return find(rows,function(r) return r.action==a end) end
local function claim(x,name)
 local i=assert(named(C.rows(x,1),name),"no milestone "..name)
 local ok,msg=C.buy(x,i,1)
 assert(ok,name.." "..tostring(msg))
end
-- Difficulty needs a second press.
local function level(x,i)
 assert(C.buy(x,i+1,2))
 local ok,msg=C.buy(x,i+1,2)
 assert(ok and x.business.career700.level==i,tostring(msg))
end
local function week(x) assert(K.skip(x,168));assert(C.progress(x),"weekly bill") end

-- Storage ------------------------------------------------------------------
local function count(t) local n=0;for _,v in pairs(t or {}) do if v==true then n=n+1 end end;return n end
local function stock(t) local n=0;for i=1,11 do n=n+t.stock[i] end;return n end
local function designs(t) local n=0;for _,u in ipairs(t.orders or {}) do if u.blueprint and u.blueprint.motor700 then n=n+1 end end;return n end
-- Shelves that belong to one car: its engine plus its own chassis and body.
local function owned(e,car500,v)
 v=v or {}
 return stock(e.top)+count(e.performance and e.performance.owned)+count(e.systems and e.systems.paid)+count(e.aux and e.aux.paid)
  +count(car500 and car500.owned)+count(v.running and v.running.owned)+count(v.owned)
end
local function mine(x) return owned(x,x.business.car500,x.vehicle600) end
local function parked(car) return owned(car.engine,car.car500,car.vehicle600) end
local function inv(x) return mine(x)+#(x.bins and x.bins.used or {})+#(x.business.yard700 and x.business.yard700.ship or {}) end
local function held(x,sku)
 local n=x.top.stock[sku]
 for _,e in ipairs(x.rack) do n=n+e.top.stock[sku] end
 for _,car in ipairs(x.business.motor600.cars) do n=n+car.engine.top.stock[sku] end
 return n
end

-- Yard ---------------------------------------------------------------------
local function point(x,i,key) for _,p in ipairs(Y.points(x,i)) do if p.key==key then return p end end end
-- Inspect, then pull. Anything in the way comes off first.
local function take(x,i,key,depth)
 assert((depth or 0)<12,"dependency loop at "..key)
 if point(x,i,key).removed then return end
 local ok,msg=Y.inspect(x,i,key)
 local tries=0
 while not ok do
  tries=tries+1;assert(tries<=12,key)
  local label=assert(msg:match("^Remove (.+) first$"),key.." "..tostring(msg))
  for _,p in ipairs(Y.points(x,i)) do if p.label==label then take(x,i,p.key,(depth or 0)+1) end end
  ok,msg=Y.inspect(x,i,key)
 end
 local h=point(x,i,key).fasteners
 if h then
  assert(not Y.pull(x,i,key))
  assert(shadetree_tools1000.select(x,"combo",h[1]))
  for n=1,h[2] do for turn=1,6 do assert(Y.turn400(x,i,key,n,-1)) end end
 end
 ok,msg=Y.pull(x,i,key)
 assert(ok,key.." "..tostring(msg))
end
local CAMS={["Factory hydraulic cam"]=1,["Tow & RV cam"]=2,["Street 268 cam"]=3,["Street / Strip cam"]=4}
local function camOf(r) return CAMS[r.name:match("^(.-)   /") or ""] end

-- 1. A pre-0.6 engine save. Every 0.7.0 page reads it and nothing writes.
local old=A.new()
local snap=copy(old)
assert(all(old))
for app=1,4 do local r=C.rows(old,app);assert(#r==1 and r[1].action=="Unavailable") end
assert(#Y.rows(old,1)==5 and #Y.rows(old,2)==2 and #Y.list(old)==4 and #Y.points(old,1)>8)
assert(#T.rows(old,1)==6 and #M.rows(old,1)==6 and #M.rows(old,2)==7 and #M.rows(old,3)==8 and #H.rows(old,1)==3)
assert(#O.rows(old,1)==11 and #O.rows(old,2)==1)
assert(same(snap,old) and old.business==nil and old.cargo700==nil,"browsing wrote to a legacy save")
assert(not C.buy(old,1,1) and not C.acquire(old) and old.business==nil)
old=persist(old,"legacy engine save")
print("ok   legacy engine save reads clean")

-- 2. A 0.6.0 garage with two cars and pre-0.7 bottom stock on the parked engine.
local g=A.new()
local gb=B.ensure(g);gb.economy=true;gb.cash=20000
local ok,msg,sw=O.buy(g,10,1);assert(ok and not sw,msg)
ok,msg,sw=O.buy(g,2,2);assert(ok and sw,msg)
assert(g.vehicle600.bare and #g.business.motor600.cars==1)
snap=copy(g)
for app=1,4 do assert(C.rows(g,app)[1].action=="Unavailable") end
for app=1,2 do assert(#Y.rows(g,app)>0 and #O.rows(g,app)>0) end
assert(#T.rows(g,1)==6 and #H.rows(g,1)==3 and #M.rows(g,3)==8)
assert(same(snap,g),"browsing wrote to a 0.6.0 garage")
assert(g.business.yard700==nil and g.business.tow700==nil and g.business.career700==nil)
g=persist(g,"0.6.0 garage")
local e=g.business.motor600.cars[1].engine
for j=12,17 do e.bottom.stock[j]=nil end
assert(O.valid(g) and #e.bottom.stock==17,"pre-0.7 bottom stock not upgraded on a parked engine")
ok,msg,sw=O.buy(g,2,2);assert(ok and sw,msg)
assert(g.serial==1 and not (g.vehicle600 and g.vehicle600.bare))
-- 0.7.0 actions on the legacy engine: a 408 kit uses the new SKUs, trays go on, the gate opens.
local cash=g.business.cash
ok,msg=M.buy(g,5,3);assert(ok,msg)
assert(g.business.cash==cash-2150 and g.bottom.stock[13]==1 and g.bottom.stock[6]==8 and g.bottom.stock[15]==8)
assert(H.buy(g,1,1) and Y.inspect(g,1,"wheel_FL") and g.business.cash==cash-2150)
assert(all(g))
ok,msg,sw=O.buy(g,2,2);assert(ok and sw,msg)
assert(g.cargo700==nil and g.business.motor600.cars[1].engine.cargo700.on,"trays travel with the engine")
assert(g.business.motor600.cars[1].engine.bottom.stock[13]==1,"rotating kit travels with the engine")
assert(g.business.yard700.gate,"the yard gate belongs to the shop")
g=persist(g,"0.6.0 garage after 0.7.0 actions")
print("ok   0.6.0 garage upgrades, parks and reloads")

-- 3. Old and new files side by side in the picker.
assert(S.open())
files[slot(1)]=copy(g)
for i=2,7 do
 local s=S.build(i)
 assert(s,"File 0"..i.." does not build with the 0.7.0 modules loaded")
 assert(all(s) and s.business.career700==nil,"File 0"..i.." rejected")
 files[slot(i)]=copy(s)
end
local p=S.payload()
for i=1,7 do assert(p.rows[i].state=="resume" and p.rows[i].level==nil and not p.rows[i].flagship,"File 0"..i) end
assert(p.rows[1].cash==g.business.cash and p.rows[8].state=="new" and p.rows[9].state=="new")
print("ok   Files 01 to 07 resume beside the flagships")

-- 4. File 08 on Hard. Milestones and the loan follow the difficulty.
assert(S.prepare(8,writeChecked,3))
local d=jsonReadFile(slot(8))
assert(all(d) and d.business.career700.level==3 and d.business.cash==1800)
snap=copy(d)
for app=1,4 do assert(#C.rows(d,app)>0) end
assert(#Y.rows(d,1)==5 and #T.rows(d,1)==6 and #M.rows(d,1)==6 and #H.rows(d,1)==3 and #O.rows(d,2)==1)
assert(same(snap,d),"browsing wrote to File 08")
d.systems.charge,d.systems.clog=100,0
d.links.vacuum=true
d.bottom.oil,d.bottom.coolant=5,100
assert(A.fault(d)==0)
local _,road=named(C.rows(d,1),"Roadworthy")
assert(road.spec:find("$150",1,true),road.spec)
cash=d.business.cash
claim(d,"It runs")
assert(d.business.cash==cash+180 and d.business.rep500==4,"Hard pays 60%")
level(d,1)
for i=1,4 do d.business.car500.wear[i]=0 end
for k in pairs(d.vehicle600.running.wear) do d.vehicle600.running.wear[k]=0 end
_,road=named(C.rows(d,1),"Roadworthy")
assert(road.spec:find("$375",1,true) and road.action=="Claim",road.spec)
cash=d.business.cash
claim(d,"Roadworthy")
assert(d.business.cash==cash+375 and d.business.rep500==7,"Relaxed pays 150%")
local li=assert(acting(C.rows(d,3),"Take the loan"))
cash=d.business.cash
assert(C.buy(d,li,3))
assert(d.business.cash==cash+1500 and d.business.career700.debt==1500,"Relaxed loan is interest free")
cash=d.business.cash
week(d)
local c=d.business.career700
assert(d.business.cash==cash-100 and c.debt==1400 and c.owed==0 and c.rent==0,"Relaxed week")
assert(c.mail.alive==0 and c.mail.club==0,"running letters delivered")
level(d,3)
cash=d.business.cash
week(d)
c=d.business.career700
local paid=1400-c.debt
assert(d.business.cash==cash-140-paid and c.rent==140 and c.owed==0,"Hard week")
probe(paid==100,fmt("career700: a loan signed on Relaxed ($100 a week, no fees) is billed at $%d a week after switching to Hard. The difficulty tip says an open loan keeps its terms.",paid))
d=persist(d,"File 08 after two weekly bills")
print("ok   File 08 milestones, difficulty, loan and lease")

-- 5. A second car, matched motor parts and the parts bench on Vic's engine.
cash=d.business.cash
ok,msg=O.buy(d,10,1);assert(ok,msg)
local m=d.business.motor600
local carB,serialB=m.cars[1].id,m.cars[1].engine.serial
assert(d.business.cash==cash-m.cars[1].price and m.cars[1].vehicle600.bare)
cash=d.business.cash
claim(d,"Second car on the lot")
assert(d.business.cash==cash+120 and d.business.rep500==9)
-- Earl settles Vic's old parts account, so Hard still affords the counter.
d.business.cash=d.business.cash+6000
cash=d.business.cash
local s0,o0=stock(d.top),designs(d.top)
assert(M.buy(d,3,1) and M.buy(d,3,2))
assert(d.business.cash==cash-279-698 and stock(d.top)==s0+3 and designs(d.top)==o0+3)
assert(H.buy(d,1,1) and d.cargo700.on and all(d))

-- 6. Pick-n-Pull on Vic's car: pull everything, reload, pay for one heavy and one light part.
cash=d.business.cash
for i=1,4 do for _,q in ipairs(Y.points(d,i)) do take(d,i,q.key) end end
assert(d.business.cash==cash,"free admission and disassembly")
local rows=#Y.rows(d,1)
d=persist(d,"File 08 yard pulled, unpaid")
assert(#Y.rows(d,1)==rows,"pulled parts lost on reload")
local inv0=inv(d)
local k,row=acting(Y.rows(d,1),"Pay + yard truck")
assert(k,"nothing heavy to haul")
cash=d.business.cash
ok,msg=Y.buy(d,k,1);assert(ok,msg)
assert(d.business.cash==cash-row.price and #d.business.yard700.ship==1 and inv(d)==inv0+1)
k,row=find(Y.rows(d,1),function(r) return r.action=="Pay & carry" and camOf(r) end)
if not k then k,row=acting(Y.rows(d,1),"Pay & carry") end
assert(k,"nothing light to carry")
cash=d.business.cash
ok,msg=Y.buy(d,k,1);assert(ok,msg)
assert(d.business.cash==cash-row.price and inv(d)==inv0+2)
local cam=camOf(row)
if cam then
 local pct=tonumber(row.spec:match("^(%d+)%%"))
 local q=d.health and d.health.shelf["cam"..cam]
 probe(pct>=95 or (q~=nil and #q>0),fmt("salvage700: a %d%% yard cam lands on the shelf with no health.shelf wear record, so it fits as a new part.",pct))
end
print("ok   yard pulls, counter and yard truck on File 08")

-- 7. Engine, car and shop storage. Switch to the shell before the truck arrives.
local before={career=copy(d.business.career700),yard=copy(d.business.yard700),cash=d.business.cash,rep=d.business.rep500,
 serial=d.serial,top=stock(d.top),designs=designs(d.top),mine=mine(d),bins=#(d.bins and d.bins.used or {})}
ok,msg,sw=O.buy(d,2,2);assert(ok and sw,msg)
m=d.business.motor600
local carA=m.cars[1]
assert(d.serial==serialB and m.active.id==carB and d.vehicle600.bare and d.cargo700==nil)
assert(carA.engine.serial==before.serial and carA.engine.cargo700.on and stock(carA.engine.top)==before.top and designs(carA.engine.top)==before.designs)
assert(parked(carA)==before.mine,"parts left the parked car")
assert(same(before.career,d.business.career700) and same(before.yard,d.business.yard700),"shop records moved with the car")
assert(d.business.cash==before.cash and d.business.rep500==before.rep and #(d.bins and d.bins.used or {})==before.bins)
-- Monday midnight: the lease bills, the rows turn over, paid freight survives.
cash=d.business.cash
local debt=d.business.career700.debt
week(d)
assert(d.business.cash==cash-140-(debt-d.business.career700.debt))
for _,v in ipairs(Y.list(d)) do assert(v.pulled==0,"unpaid pulls survived turnover") end
assert(Y.rows(d,2)[1].spec:find("^1 at the garage door"))
local mineB=mine(d)
ok,msg=Y.buy(d,1,2);assert(ok,msg)
assert(#d.business.yard700.ship==0 and d.business.yard700.week==3 and not d.business.yard700.gate)
assert(mine(d)==mineB+1 and parked(d.business.motor600.cars[1])==before.mine,"the yard truck unloads onto the car in the bay")
-- A rack swap under the shell: trays go with the engine, body and chassis stay with the car.
assert(F.buy(d,4))
local crate=d.rack[#d.rack].serial
assert(H.buy(d,1,1) and d.cargo700.on)
local body,chassis=d.vehicle600,d.business.car500
ok,msg=F.swap(d,#d.rack);assert(ok,msg)
local shelved=d.rack[#d.rack]
assert(d.serial==crate and d.cargo700==nil and d.vehicle600==body and d.business.car500==chassis)
assert(shelved.serial==serialB and shelved.cargo700.on and all(d))
ok,msg,sw=O.buy(d,2,2);assert(ok and sw,msg)
assert(d.serial==before.serial and d.cargo700.on and stock(d.top)==before.top and mine(d)==before.mine)
local back=d.business.motor600.cars[1]
assert(back.engine.serial==crate and back.vehicle600.bare and d.rack[1].serial==serialB)
assert(C.status(d):find("3 of 8 milestones",1,true))
d=persist(d,"File 08 final")
files[slot(8)]=copy(d)
p=S.payload()
assert(p.rows[8].state=="resume" and p.rows[8].level==3 and p.rows[8].cash==d.business.cash)
print("ok   engine, car and shop storage across MotorMart and rack swaps")

-- 8. A corrupt 0.7.0 record stops every committed page.
local z=copy(d)
z.business.tow700={v=2,owned={},flatbeds=0}
assert(not B.valid(z) and not A.valid(z))
snap=copy(z)
assert(not C.buy(z,2,1) and not Y.buy(z,1,1) and not O.buy(z,1,1) and not T.buy(z,1,1))
assert(same(snap,z),"a refused action wrote to a corrupt save")
cash=z.business.cash
probe(not M.buy(z,1,1),fmt("motor700.buy never validates the save. It charged $%d on a save with a corrupt tow700 record.",cash-z.business.cash))
print("ok   corrupt records refused")

-- 9. File 09: tow yard, a cam on the shop truck, the first project.
assert(S.prepare(9,writeChecked,2))
local n=jsonReadFile(slot(9))
assert(all(n) and C.truckOnly(n) and n.business.cash==3200 and n.business.career700.level==2)
local ti=assert(prefixed(T.rows(n,1),"Tilt-deck"))
assert(not T.buy(n,ti,1) and n.business.cash==3200)
assert(not (n.business.tow700 and n.business.tow700.owned.tiltdeck))
ti=assert(prefixed(T.rows(n,1),"D15"))
assert(T.buy(n,ti,1) and n.business.tow700.owned.d15 and n.business.tow700.truck=="d15" and n.business.cash==3200)
assert(not M.buy(n,3,1) and n.business.cash==3200,"reserve engine purchases for an owned project")
ok,msg=O.buy(n,10,1);assert(ok,msg)
ok,msg,sw=C.acquire(n);assert(ok and sw,msg)
assert(n.business.tow700.owned.d15,"the tow yard belongs to the shop")
cash=n.business.cash
claim(n,"Your first project")
assert(n.business.cash==cash+100 and n.business.rep500==2)
assert(select(2,named(C.rows(n,1),"Second car on the lot")).action=="Not yet")
n=persist(n,"File 09 after the first project")
files[slot(9)]=copy(n)
p=S.payload()
assert(p.rows[9].state=="resume" and p.rows[9].level==2 and p.rows[8].level==3)
-- The placeholder can reach the donor bay once it is parked.
local e9=assert(S.build(9,nil,2))
ok,msg=O.buy(e9,10,1);assert(ok,msg)
ok,msg,sw=O.buy(e9,2,2);assert(ok and sw,msg)
assert(C.truckOnly(e9))
local di=assert(acting(O.rows(e9,2),"Salvage"))
assert(not O.buy(e9,di,2) and not O.buy(e9,di,2),"the shop truck cannot be salvaged")
assert(C.acquire(e9) and not C.truckOnly(e9))
print("ok   File 09 tow yard, MotorMart and first project")

local road=assert(S.build(9,nil,2))
local ad=O.listing069(road,5)
assert(C.truckOnly(road))
local ok,msg=O.visit069(road,5,ad.seed,"buy",ad.ask+ad.transport)
assert(ok,msg)
assert(not C.truckOnly(road) and road.business.motor600.active.asFound==0 and all(road))
assert(#road.business.motor600.cars==0 and road.business.cash==3200-ad.ask-ad.transport)
print("PASS seller hands off first project to truck-only career")

-- 10. Sandbox File 07: every 0.7.0 page works without an account.
local x=assert(S.build(7))
assert(not x.business.economy)
cash=x.business.cash
assert(M.buy(x,3,1) and x.business.cash==cash)
ti=assert(prefixed(T.rows(x,1),"Tilt-deck"))
assert(T.buy(x,ti,1) and x.business.tow700.owned.tiltdeck and x.business.cash==cash)
assert(Y.inspect(x,1,"wheel_FL") and x.business.cash==cash)
for app=1,4 do assert(C.rows(x,app)[1].action=="Unavailable") end
assert(not C.buy(x,1,1))
x=persist(x,"sandbox")
print("ok   sandbox pages are free")
""")
issues=[vm.globals().known[i] for i in range(1,len(vm.globals().known)+1)]
for s in issues:
    print("KNOWN",s)
assert not issues,f"{len(issues)} known composition issues"
print("PASS legacy and 0.6.0 saves, Files 01 to 09, milestones, difficulty, loan, lease, MotorMart, motor parts, yard, tow yard, trays, rack swaps and JSON reloads")
