"""New orders and exact sale checks using actual ownership, racing and finance modules."""
from pathlib import Path
exec(Path('tests/ownership600.py').read_text().split('vm.execute("""')[0])
for name in ('racing','garage290','clock600','bracket900','speedshop340'):
 vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text(encoding='utf8'))
vm.execute("""
local A,S,G,O=shadetree_assembly,shadetree_speedshop340,shadetree_garage290,shadetree_ownership600
local d=A.new()
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=18000
local c=shadetree_undercar.ensure(d)
c.postLift=true
G.fresh(d)
local function save() assert(A.valid(d),'assembly');assert(S.valid(d),'speed');return true end
local function fail()return false end
assert(save() and not S.act(d,4,save) and not S.act(d,5,save))
assert(S.liftBonus(d,{},{"brakeFL","shockFL","brakeFR"})==70)
local cash=b.cash
assert(not S.act(d,1,save) and not S.act(d,2,save))
local function slip(t)
 local note=S.result(d,{kind="drag",valid=t>0,elapsed=t})
 assert(save());return note
end
assert(not slip(16) and not slip(16) and not S.result(d,nil,240,1100) and b.cash==cash)
assert(S.act(d,3,save) and not b.speed340.job and b.cash==cash)
local first=S.view(d).rival.name
b.time600={minute=10081,pace=1}
assert(S.view(d).rival.name~=first)
assert(O.buy(d,2,1));assert(O.buy(d,2,2))
assert(b.car500.postLift)
shadetree_coach600.ensure(d)
shadetree_running600.ensure(d)
local carID=b.motor600.active.id
assert(not S.act(d,1,fail) and not b.speed340.job)
assert(S.act(d,1,save) and G.buy(d,1,save))
G.consume(d,save,290,700)
assert(not b.speed340.job.proof)
assert(G.buy(d,1,save))
local cash=b.cash
G.consume(d,fail,250,900)
assert(b.cash==cash and not b.speed340.job.proof and b.dyno290.credit)
G.consume(d,save,205,1000)
assert(not b.speed340.job.proof)
assert(G.buy(d,1,save));G.consume(d,save,220,1000)
assert(b.speed340.job.proof==2200 and b.cash==cash-40 and G.view(d).rentCredit==120)
assert(not S.act(d,9,save))
local ok,msg,key=S.act(d,8,save)
assert(not ok and S.act(d,8,save,key))
assert(S.act(d,4,save))
slip(0);slip(16.5);assert(not b.speed340.job.proof)
slip(16.49);assert(b.speed340.job.proof==16490)
local ok,msg,key=S.act(d,8,save)
assert(not ok and S.act(d,8,save,key))
assert(S.act(d,5,save))
slip(13.501);assert(not b.speed340.job.proof)
slip(12.994);assert(b.speed340.job.proof==12994)
assert(not S.act(d,9,save))
assert(O.buy(d,2,2))
assert(b.car500.postLift and b.motor600.active.id==1)
assert(not O.buy(d,3,2) and not O.buy(d,4,2))
b=d.business
local target=b.motor600.cars[1]
local psi=target.car500.psi[3]
target.car500.psi[3]=psi+1
assert(not S.view(d).job.sell)
target.car500.psi[3]=psi
local view=S.view(d).job;assert(view.sell,view.note)
local ok,msg,key=S.act(d,9,save);assert(not ok and key,msg)
local cash=b.cash
assert(not S.act(d,9,fail,key) and b.cash==cash and #O.list(d)==1)
assert(S.act(d,9,save,key) and b.cash==cash+10200 and #O.list(d)==0 and b.speed340.sales==1)
assert(not S.act(d,9,save,key) and b.cash==cash+10200 and save())
-- Four further purchases through the same account, covering the target
-- rotation, old confirmation buttons and returning to the original vehicle.
local earned=10200
local used={[carID]=true}
for ix,case in ipairs({{4,16,6550},{1,260,6350},{5,13,10200},{4,16,6550}}) do
 local n,goal,price=case[1],case[2],case[3]
 assert(O.buy(d,1,1));assert(O.buy(d,2,1));assert(O.buy(d,2,2))
 b=d.business
 local id=b.motor600.active.id
 assert(id~=1 and not used[id])
 used[id]=true
 shadetree_coach600.ensure(d);shadetree_running600.ensure(d)
 assert(S.act(d,n,save) and not b.speed340.job.proof and b.speed340.job.pay==price)
 local before=b.cash
 if n==1 then
  S.result(d,nil,goal-1,850);assert(not b.speed340.job.proof)
  S.result(d,nil,goal,850)
 else
  slip(goal);assert(not b.speed340.job.proof)
  slip(goal-.01)
 end
 assert(b.speed340.job.proof and b.cash==before)
 assert(O.buy(d,2,2));b=d.business
 assert(b.motor600.active.id==1 and b.car500.postLift)
 local sold,note,confirm=S.act(d,9,save,key)
 assert(not sold and confirm and confirm~=key,note)
 assert(S.act(d,9,save,confirm))
 earned=earned+price
 assert(b.cash==before+price and b.speed340.earned==earned and b.speed340.sales==ix+1)
 assert(#O.list(d)==0 and not b.speed340.job and save())
 key=confirm
end
print("PASS five successive project sales with rotating thresholds, stale confirmation rejection and original car preserved")
local B=shadetree_bracket900
local seen={}
for w=0,13 do
 b.time600.minute=w*10080+1
 local card=S.view(d).rival
 assert(card.w==(w<7 and 0 or 1) and card.l==0)
 if w<7 then assert(not seen[card.name]);seen[card.name]=w else assert(seen[card.name]==w-7) end
 assert(S.act(d,3,save))
 local r=b.racing500
 local plan=B.plan(r.b900,r.dial,r.runs,true)
 assert(plan.rival==card.name and plan.kind=='grudge' and plan.fee==50)
 local heat={ticket=r.b900.seq+1,b900=plan}
 r.b900=B.stage(r.b900,heat)
 assert(not S.act(d,3,save) and r.b900.pending)
 local slip={valid=true,win=w<7,physical=true,otherET=14.3}
 local state,payout=B.settle(r.b900,heat,slip,true)
 assert(payout==(w<7 and plan.purse or 0) and B.valid(state))
 local same,again=B.settle(state,heat,slip,true)
 assert(again==0 and B.valid(same))
 r.b900=state
 assert(S.view(d).rival.w==1 and S.view(d).rival.l==(w<7 and 0 or 1))
 assert(save())
end
print("PASS two full weekly rotations, all 7 rematches, pending entry protection and no duplicate purses")
print("PASS no repetition payout, dyno proof, rollback, street setup, weekly grudge, car identity, blocked sale, recheck and delivery")
""")
