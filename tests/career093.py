"""Multiweek cash replay in the real economy. No native driving or save writes."""
from pathlib import Path
exec(Path("tests/service093.py").read_text(encoding="utf8").split("for template")[0])
for name in ("racing","garage290","bracket900","career700","career500"):
    vm.globals()["shadetree_"+name]=vm.execute(Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf-8-sig"))
vm.execute("local original=shadetree_ownership600.list;"+setup+"""
shadetree_ownership600.list=original
local A,O,G,K,H=shadetree_assembly,shadetree_ownership600,shadetree_garage290,shadetree_clock600,shadetree_career700
local R=shadetree_speedshop340
local function save()
 assert(A.valid(d),"invalid assembly")
 assert(H.valid(d) and G.valid(d) and B.valid(d))
 return true
end
local function fail() return false end
d.vehicle600.bare=nil
shadetree_running600.ensure(d)
b.careerSlot=8
b.cash=80
G.fresh(d)
assert(H.start(d,8,2))
save()
assert(not G.buy(d,93,save),"short deposit")
local function monday()
 assert(K.skip(d,168))
 H.progress(d)
 local cash=b.cash
 H.progress(d)
 assert(b.cash==cash,"duplicate weekly bill")
 assert(save())
 return cash
end
assert(monday()==80 and monday()==80 and b.career700.owed==0,"no rent")
local moved=-80;b.cash=0
for i,row in ipairs(H.rows(d,3)) do
 if row.action=="Take the loan" then assert(H.buy(d,i,3));break end
end
assert(b.cash==1500)
local h=G.view(d)
local offer=h.lift093
local total=offer.down+offer.left
assert(total==h.liftPrice+offer.fee)
assert(not G.buy(d,93,fail) and b.cash==1500 and not G.view(d).lift)
assert(G.buy(d,93,save))
assert(b.cash==1500-offer.down and b.car500.postLift)
assert(not G.buy(d,93,save) and not G.buy(d,3,save) and not G.buy(d,94,save))
local before=b.cash
-- A write failure after a weekly rollover must leave cash and debt
-- at exactly their post-bill values, without a free kit or free week.
assert(K.skip(d,168))
local function billAndFail() H.progress(d); return false end
assert(not G.buy(d,8,billAndFail))
assert(not b.tools350.fuelGauge and b.cash==before-150-offer.weekly)
assert(b.career700.debt==1500 and b.career700.owed==0 and b.equipment093.left==offer.left-offer.weekly)
local settled=b.cash
H.progress(d)
assert(settled==b.cash and save())
local owed=b.equipment093.left
monday()
assert(owed-b.equipment093.left==offer.weekly)
moved=moved+220-b.cash;b.cash=220
monday()
assert(b.cash==50 and b.equipment093.left>0 and b.equipment093.due>0)
-- An unused part returned after Monday cannot postpone an installment.
local due,left=math.min(28,b.equipment093.due),b.equipment093.left
local previous=b.equipment093.due
local a=shadetree_delivery170.origin
stock("belt","auxBelt",0)
local item=bag.items[S.grip10]
item.part090.refund=28
S.inspect105=true
local eye=S.centre+S.rot*vec3(a.x,a.y,a.z+1.15)
local look=S.rot*vec3(0,0,-1)
for i=1,2 do assert(F.refund(S,item,eye,look,true)) end
assert(b.cash==78)
H.progress(d)
assert(b.cash==78-due and b.equipment093.left==left-due and b.equipment093.due==previous-due)
local paid=b.cash
H.progress(d)
assert(paid==b.cash)
S.inspect105=nil
print("PASS failed save, skipped Monday and real pallet refund catch-up",due)
print("week 5   cash",b.cash,"lease paid",b.career700.rent,"loan",b.career700.debt,"lift",b.equipment093.left)
-- Manually select a mixed service workload. Charge fixture stock at
-- catalog prices and use actual tools for wiring and alternator work.
local gross,cost,count=0,0,0
local function purchase(k,model,price)
 assert(b.cash>=price,price)
 b.cash=b.cash-price;cost=cost+price
 stock(k,model,0)
 local v=bag.items[S.grip10]
 v.part090.refund=price
end
local function service(tpl,owner)
 B.rows(d,1)
 c=b.service600
 c.offers={{n=c.offers[1].n,t=os.time(),cust=owner,tpl=tpl}}
 assert(B.buy(d,2,1));refresh()
 local before=b.cash
 local parts=cost
 if tpl==11 then
  act("bayMinus");turn("bayMinus",-1);turn("bayEarth",-1)
  act("bayGround");place()
  purchase("ground","free130ground",9)
  act("bayGround");turn("bayEarth",1);turn("bayMinus",1)
 elseif tpl==12 then
  local i=assert(S.job.engine090.fouled)
  local k,w="bayPlug"..i,"bayBoot"..i
  act(w);turn(k,-1);act(k);place()
  purchase("plug","plug",3)
  act(k);turn(k,1);act(w)
 elseif tpl==6 then
  turn("bayMinus",-1);turn("bayPlus",-1);act("battery");place()
  purchase("battery","m4battery1",118)
  act("battery");turn("bayPlus",1);turn("bayMinus",1)
 end
 verify()
 gross=gross+b.cash-before+cost-parts
 count=count+1
 assert(save())
end
for week=6,20 do
 for i=1,6 do service(({11,12,6})[1+(i-1)%3],1+(i+week*2)%10) end
 monday()
 print("week",week,"cash",b.cash,"lease paid",b.career700.rent,"loan",b.career700.debt,"lift",b.equipment093 and b.equipment093.left or 0)
end
assert(not b.equipment093 and not G.buy(d,95,save))
assert(b.car500.postLift and b.career700.debt==0 and b.career700.owed==0)
assert(c.repeats>0 and c.done==count)
assert(b.career700.rent==0 and b.cash==80+moved+28+1500+gross-cost-1650-total,"ledger mismatch")
local start=b.cash
assert(G.buy(d,1,save))
assert(G.buy(d,94,save))
assert(b.dyno290.owned and not b.dyno290.credit and b.equipment093)
local payoff=b.equipment093.left
assert(not G.buy(d,95,fail) and b.equipment093.left==payoff)
local fee=b.equipment093.fee
assert(G.buy(d,95,save))
assert(b.cash==start-1800-fee and not b.equipment093)
assert(not G.buy(d,94,save))
print("PASS 20 weeks,",count,"repairs /",c.repeats,"repeats, gross",gross,"parts",cost,"equipment",total+1800+fee,"balance",b.cash)
-- Keep the project while buying a second car, recording a qualifying
-- pass through the normal scoring API and funding the race car by sale.
local balance=b.cash
assert(O.buy(d,2,1))
assert(O.buy(d,2,2))
b=d.business
local racer=b.motor600.active.id
shadetree_coach600.ensure(d)
shadetree_running600.ensure(d)
assert(R.act(d,5,save))
R.result(d,{kind="drag",valid=true,elapsed=12.91})
assert(O.buy(d,2,2));b=d.business
local ok,msg,key=R.act(d,9,save)
assert(not ok and key,msg)
assert(R.act(d,9,save,key))
assert(not R.act(d,9,save,key))
assert(b.car500.postLift and b.motor600.active.id~=racer and b.cash>balance)
print("PASS retained car, sale profit",b.cash-balance,"balance",b.cash)
""")
