"""0.7.0 career loan: terms frozen on signing survive difficulty changes, legacy open loans keep working."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','career500','scenarios','service600','clock600','career700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,C,S,K,B=shadetree_assembly,shadetree_career700,shadetree_scenarios,shadetree_clock600,shadetree_business
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function find(rows,action)
 for i,r in ipairs(rows) do if r.action==action then return i end end
end
local function named(rows,name)
 for i,r in ipairs(rows) do if r.name==name then return i,r end end
end
local function sign(d)
 local i=assert(find(C.rows(d,3),"Take the loan"))
 assert(C.buy(d,i,3))
end
local function week(d)
 assert(K.skip(d,168) and C.progress(d))
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
local function letter(d)
 local _,r=named(C.rows(d,3),"Rita Vance, High Desert Credit Union")
 return r.lines[2]
end

-- One set of terms, no rent beside it.
local d=assert(S.build(8))
assert(letter(d):find("repay $1650 at $150",1,true),letter(d))
week(d)
assert(d.business.cash==1800 and d.business.career700.terms==nil,"no loan, no bill")
sign(d)
local c=d.business.career700
assert(d.business.cash==3300 and c.debt==1650 and c.terms.payment==150 and c.terms.late==15)
week(d)
c=d.business.career700
assert(d.business.cash==3150 and c.debt==1500 and c.owed==0)
d.business.cash=0
week(d)
c=d.business.career700
assert(c.debt==1515 and c.owed==0,"short week adds only the loan fee")
d=copy(d)
assert(C.valid(d))
-- A loan signed on the old Hard terms keeps them, without the rent.
d=assert(S.build(8))
sign(d)
c=d.business.career700
c.level,c.debt,c.terms=3,1800,{payment=200,late=35,total=1800}
week(d)
c=d.business.career700
assert(c.debt==1600 and d.business.cash==3100,"signed payment kept, rent dropped")
-- A repaid loan keeps its record and stays valid.
d.business.cash=5000
for _=1,4 do local i=named(C.rows(d,4),"Loan repayment");assert(C.buy(d,i,4)) end
c=d.business.career700
assert(c.debt==0 and c.mail.loan==3 and c.terms and C.valid(d))
assert(not C.buy(d,(named(C.rows(d,4),"Loan repayment")),4))
-- Open loan from before terms were frozen.
d=assert(S.build(8))
sign(d)
d.business.career700.terms=nil
assert(C.valid(d) and B.valid(d) and A.valid(d),"legacy open loan loads")
week(d)
c=d.business.career700
assert(c.debt==1500 and c.terms.payment==150)
c.debt,c.terms=1800,{payment=200,late=35,total=1800}

-- Corrupt terms are refused.
local function bad(f,undo) f();assert(not C.valid(d));assert(not C.buy(d,1,1));undo();assert(C.valid(d)) end
local t=c.terms
bad(function() c.terms=7 end,function() c.terms=t end)
bad(function() t.payment=0 end,function() t.payment=200 end)
bad(function() t.payment=1.5 end,function() t.payment=200 end)
bad(function() t.late=-1 end,function() t.late=35 end)
bad(function() t.total=nil end,function() t.total=1800 end)
bad(function() t.rate=1 end,function() t.rate=nil end)
bad(function() c.debt,c.mail.loan=0,0 end,function() c.debt,c.mail.loan=1800,2 end)
print("PASS loan terms frozen on signing, no rent, older Hard loans, legacy open loans, repaid loans and corrupt terms")
""")
