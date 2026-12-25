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
-- App 2 rows: header, Relaxed, Standard, Hard. Switching takes two presses.
local function level(d,n)
 assert(C.buy(d,n+1,2) and C.buy(d,n+1,2) and d.business.career700.level==n)
end
local function week(d)
 assert(K.skip(d,168) and C.progress(d))
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
local function letter(d)
 local _,r=named(C.rows(d,3),"Rita Vance, High Desert Credit Union")
 return r.lines[2]
end

-- Signed on Relaxed, then Hard. The loan stays $100 a week with no fees,
-- while rent and its late fee follow Hard.
local d=assert(S.build(8,nil,1))
assert(letter(d):find("repay $1500 at $100",1,true))
sign(d)
local c=d.business.career700
assert(d.business.cash==3300 and c.debt==1500)
assert(c.terms.payment==100 and c.terms.late==0 and c.terms.total==1500)
level(d,3)
assert(c.terms.payment==100 and c.terms.late==0,"switching kept the signed terms")
assert(letter(d):find("repay $1500 at $100",1,true),letter(d))
local _,loan=named(C.rows(d,4),"Loan repayment")
assert(loan.spec:find("$100 a week",1,true),loan.spec)
week(d)
c=d.business.career700
assert(d.business.cash==3300-140-100 and c.debt==1400 and c.owed==0,"Hard rent, Relaxed loan")
d.business.cash=140
week(d)
c=d.business.career700
assert(d.business.cash==0 and c.debt==1400 and c.owed==0,"short loan week adds no Relaxed fee")
week(d)
c=d.business.career700
assert(c.owed==140+35 and c.debt==1400,"rent late fee follows Hard, the loan does not")
-- Terms survive a save round trip.
d=copy(d)
assert(C.valid(d) and d.business.career700.terms.payment==100)

-- Signed on Hard, then Relaxed. The loan stays $200 a week with $35 fees.
d=assert(S.build(8,nil,3))
assert(letter(d):find("repay $1800 at $200",1,true))
sign(d)
c=d.business.career700
assert(c.debt==1800 and c.terms.payment==200 and c.terms.late==35)
level(d,1)
d.business.cash=0
week(d)
c=d.business.career700
assert(c.debt==1835 and c.owed==0,"Hard late fee kept on Relaxed")
d.business.cash=1000
week(d)
c=d.business.career700
assert(c.debt==1635 and d.business.cash==800,"Hard payment kept on Relaxed")
-- A repaid loan keeps its record and stays valid.
d.business.cash=5000
for _=1,4 do local i=named(C.rows(d,4),"Loan repayment");assert(C.buy(d,i,4)) end
c=d.business.career700
assert(c.debt==0 and c.mail.loan==3 and c.terms and C.valid(d))
assert(not C.buy(d,(named(C.rows(d,4),"Loan repayment")),4))

-- Legacy save: an open Standard loan signed before terms were frozen.
d=assert(S.build(8,nil,2))
sign(d)
c=d.business.career700
c.terms=nil
assert(C.valid(d) and B.valid(d) and A.valid(d),"legacy open loan loads")
_,loan=named(C.rows(d,4),"Loan repayment")
assert(loan.spec:find("$1650 left   /   $150 a week",1,true),loan.spec)
-- The first switch freezes the terms it was running under.
level(d,1)
c=d.business.career700
assert(c.terms.payment==150 and c.terms.late==15 and c.terms.total==1650)
d.business.cash=0
week(d)
c=d.business.career700
assert(c.debt==1665,"Standard late fee kept after switching a legacy loan")

-- Legacy save that only bills: the first weekly bill freezes the terms.
d=assert(S.build(8,nil,3))
sign(d)
d.business.career700.terms=nil
week(d)
c=d.business.career700
assert(c.debt==1600 and c.terms.payment==200 and c.terms.late==35)
level(d,2)
week(d)
assert(d.business.career700.debt==1400)

-- Legacy save with no loan: nothing is frozen, nothing changes.
d=assert(S.build(8,nil,2))
week(d)
assert(d.business.career700.terms==nil)
level(d,3)
assert(d.business.career700.terms==nil)
sign(d)
c=d.business.career700
assert(c.debt==1800 and c.terms.payment==200,"unsigned loans follow the current level")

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
print("PASS loan terms frozen on signing across difficulty changes, legacy open loans, repaid loans and corrupt terms")
""")
