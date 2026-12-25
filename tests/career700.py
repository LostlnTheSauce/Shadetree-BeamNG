"""0.7.0 flagship careers: Files 08 and 09, milestones, difficulty, mail, ledger, shop truck and cross-slot safety."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','career500','scenarios','service600','clock600','career700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,C,S,O,K,B=shadetree_assembly,shadetree_career700,shadetree_scenarios,shadetree_ownership600,shadetree_clock600,shadetree_business
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function same(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local files={}
function jsonReadFile(p) if files[p]==nil then error("missing "..p) end;return copy(files[p]) end
function jsonWriteFile(p,d) files[p]=copy(d);return true end
FS={fileExists=function(_,p) return files[p]~=nil end}
guihooks={trigger=function() end}
local function writeChecked(p,d) files[p]=copy(d);return A.valid(files[p]) end
local F8,F9="settings/shadetree_400_slot_8.json","settings/shadetree_400_slot_9.json"
local function contract(rows)
 assert(#rows>0)
 for _,r in ipairs(rows) do
  for _,k in ipairs({"name","spec","tip","action"}) do assert(type(r[k])=="string",k) end
  for _,l in ipairs(r.lines or {}) do assert(type(l)=="string") end
 end
end
local function find(rows,action)
 for i,r in ipairs(rows) do if r.action==action then return i end end
end

-- Legacy saves: no record, one info row per app, nothing writes.
local d=A.new()
assert(C.valid(d) and not C.truckOnly(d) and not C.progress(d) and C.status(d)==nil)
for app=1,4 do local r=C.rows(d,app);assert(#r==1 and r[1].action=="Unavailable") end
assert(#C.rows(d,5)==0 and d.business==nil)
assert(not C.buy(d,1,1) and not C.acquire(d) and d.business==nil)
B.ensure(d).economy=true
assert(C.valid(d) and #C.rows(d,4)==1 and not C.progress(d))

-- Picker: nine files, two flagships, three difficulties.
assert(S.open())
local p=S.payload()
assert(#p.rows==10 and #p.levels==3 and p.rows[8].state=="new" and p.rows[9].state=="new")
assert(p.rows[8].cash==1800 and p.rows[9].cash==3200 and p.rows[8].flagship and not p.rows[7].flagship)

-- File 08: neglected Barstow that does not run.
assert(S.prepare(8,writeChecked))
p=S.payload()
assert(p.rows[8].state=="resume" and p.rows[8].level==2 and p.rows[8].cash==1800)
d=jsonReadFile(F8)
assert(A.valid(d) and C.valid(d) and d.business.careerSlot==8 and not C.truckOnly(d))
assert(A.fault(d)~=0 and d.systems.charge<12 and d.business.car500.wear[1]>=40)
assert(#d.business.career700.ledger==1 and C.status(d):find("Left Out Back"))
local snap=copy(d)
for app=1,4 do contract(C.rows(d,app)) end
assert(same(snap,d),"rows wrote to the save")
local r1=C.rows(d,1)
assert(#r1==10 and r1[3].name=="It runs" and r1[3].action=="Not yet")
local ok,msg=C.buy(d,3,1)
assert(not ok and msg and same(snap,d))

-- Repair it for real, then claim.
d.systems.charge,d.systems.clog=100,0
d.links.vacuum=true
d.bottom.oil,d.bottom.coolant=5,100
assert(A.valid(d) and A.fault(d)==0)
local cash=d.business.cash
ok,msg=C.buy(d,3,1)
assert(ok,msg)
assert(d.business.cash==cash+300 and d.business.career700.claimed.running and d.business.rep500==4)
assert(not C.buy(d,3,1))
ok,msg=C.buy(d,4,1)
assert(not ok and msg:find("tires"),msg)
-- Milestones are optional.
assert(C.buy(d,2,1) and not d.business.career700.goals)
for i=1,4 do d.business.car500.wear[i]=0 end
for k in pairs(d.vehicle600.running.wear) do d.vehicle600.running.wear[k]=0 end
assert(not C.buy(d,4,1) and C.rows(d,1)[4].action=="Off")
assert(C.buy(d,2,1) and d.business.career700.goals)
ok,msg=C.buy(d,4,1)
assert(ok,msg)
assert(d.business.cash==cash+550 and d.business.rep500==7)

-- Difficulty needs a second press. Any other press disarms it.
local r2=C.rows(d,2)
assert(#r2==4 and r2[3].action=="Current")
assert(C.buy(d,4,2) and d.business.career700.level==2)
assert(C.buy(d,1,2))
assert(C.buy(d,4,2) and d.business.career700.level==2)
assert(C.buy(d,4,2) and d.business.career700.level==3)
assert(not C.buy(d,4,2))

-- Mail: day-one letters, conditional arrivals and the loan.
local r3=C.rows(d,3)
contract(r3)
assert(#r3==7)
local li=assert(find(r3,"Take the loan"))
cash=d.business.cash
assert(C.buy(d,li,3))
assert(d.business.cash==cash+1500 and d.business.career700.debt==1800)
assert(not C.buy(d,li,3))
local ri=assert(find(C.rows(d,3),"Mark read"))
assert(C.buy(d,ri,3) and C.rows(d,3)[ri].action=="Filed" and d.business.career700.mail.club==1)
assert(d.business.career700.mail.alive==nil and C.progress(d))
assert(d.business.career700.mail.club==1 and d.business.career700.mail.alive==0)
assert(not C.progress(d))

-- Weekly lease and loan on Hard.
cash=d.business.cash
assert(K.skip(d,168) and C.progress(d))
assert(d.business.cash==cash-140-200 and d.business.career700.debt==1600)
d.business.cash=100
assert(K.skip(d,168) and C.progress(d))
local c=d.business.career700
assert(d.business.cash==0 and c.owed==75 and c.debt==1635,c.owed.." "..c.debt)
assert(B.valid(d) and C.valid(d) and A.valid(d))
d.business.cash=1000
local r4=C.rows(d,4)
contract(r4)
assert(r4[2].action=="Pay $75" and r4[3].action=="Pay $500" and #r4>=3+4)
assert(C.buy(d,2,4) and c.owed==0 and d.business.cash==925)
assert(C.buy(d,3,4) and c.debt==1135 and d.business.cash==425)
assert(not C.buy(d,2,4))

-- A failure mid-claim rolls the whole save back.
d.business.runs={{name="#1",spec="200 hp",tip="Stand",serial=d.serial,plot={peakHP=200,peakNm=300,points={{rpm=2000,nm=300,hp=100}}}}}
assert(B.valid(d))
local award=shadetree_career500.award
shadetree_career500.award=function() error("boom") end
cash=d.business.cash
assert(not C.buy(d,5,1))
shadetree_career500.award=award
assert(d.business.cash==cash and not d.business.career700.claimed.sweep)
assert(C.buy(d,5,1) and d.business.cash==cash+90)

-- Corruption and cross-slot records are refused.
local function bad(f,undo) f();assert(not C.valid(d));assert(not C.buy(d,1,1));undo();assert(C.valid(d)) end
c=d.business.career700
bad(function() c.level=4 end,function() c.level=3 end)
bad(function() c.claimed.project=true end,function() c.claimed.project=nil end)
bad(function() c.mail.hector=0 end,function() c.mail.hector=nil end)
bad(function() c.mail.loan=1 end,function() c.mail.loan=2 end)
bad(function() c.slot=9 end,function() c.slot=8 end)
bad(function() d.business.careerSlot=9 end,function() d.business.careerSlot=8 end)
bad(function() c.truck,c.engine=1,1 end,function() c.truck,c.engine=nil,nil end)
bad(function() c.ledger[#c.ledger+1]=7 end,function() c.ledger[#c.ledger]=nil end)
files[F9]=copy(d)
assert(S.payload().rows[9].state=="locked")
files[F9]=nil

-- File 09: shop truck only, on Relaxed.
assert(S.prepare(9,writeChecked,1))
d=jsonReadFile(F9)
assert(A.valid(d) and C.valid(d) and C.truckOnly(d) and d.business.cash==3200 and d.business.career700.level==1)
assert(C.status(d):find("shop truck only"))
assert(not C.acquire(d))
r1=C.rows(d,1)
assert(#r1==11 and r1[3].name=="Your first project")
assert(not C.buy(d,3,1) and not C.buy(d,4,1))
ok,msg,sw=O.buy(d,10,1)
assert(ok and sw==false,msg)
assert(C.truckOnly(d))
local car=d.business.motor600.cars[1]
local serial,id=car.engine.serial,car.id
ok,msg,sw=C.acquire(d)
assert(ok and sw==true,msg)
assert(not C.truckOnly(d) and d.serial==serial and d.business.motor600.active.id==id and #d.business.motor600.cars==0)
assert(d.vehicle600.bare and d.service.stage=="stand" and d.business.career700.acquired==id)
assert(A.valid(d) and C.valid(d) and O.valid(d) and not C.acquire(d))
cash=d.business.cash
assert(C.buy(d,3,1) and d.business.cash==cash+150)
cash=d.business.cash
assert(K.skip(d,168) and C.progress(d) and d.business.cash==cash and d.business.career700.mail.flatbed==0)

-- The placeholder was already parked by a garage switch.
local e=assert(S.build(9,nil,2))
assert(C.truckOnly(e) and O.buy(e,10,1))
ok,msg,sw=O.buy(e,2,2)
assert(ok and sw and C.truckOnly(e),msg)
ok,msg,sw=C.acquire(e)
assert(ok and sw==false,msg)
assert(#e.business.motor600.cars==0 and not C.truckOnly(e) and A.valid(e) and C.valid(e))

-- A failed acquire leaves the placeholder and the parked car untouched.
local g=assert(S.build(9,nil,3))
assert(O.buy(g,10,1))
local valid=O.valid
O.valid=function(x) if x.business and x.business.motor600 and x.business.motor600.active.id~=1 then return false end;return valid(x) end
local before=copy(g)
ok=C.acquire(g)
O.valid=valid
assert(not ok and same(before,g) and C.truckOnly(g))
print("PASS legacy reads, Files 08 and 09, milestones, difficulty, mail, loan, weekly lease, ledger, rollback, cross-slot refusal and shop truck acquire")
""")
