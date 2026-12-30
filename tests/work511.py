"""Offline Work overview. Compare live cards with the actual two job boards."""
from pathlib import Path

exec(Path("tests/career500.py").read_text().split('vm.execute("""')[0])
for module in ("stand1000", "desk500", "service600"):
    vm.globals()["shadetree_" + module] = vm.execute(
        (source / (module + ".lua")).read_text(encoding="utf8"))

vm.globals().same511 = lambda a, b: primitive(a) == primitive(b)
vm.execute("""
local A,C,K,D,V=shadetree_assembly,shadetree_career500,shadetree_stand1000,shadetree_desk500,shadetree_service600
local d=A.new()
local function overview(x)
 local before=reload_save(d)
 local previous=x and reload_save(x)
 local p=D.work511(d,x)
 assert(same511(before,d) and (not x or same511(previous,x)),"preview wrote to the save")
 assert(p.stand==(x~=nil))
 for _,o in ipairs(p.offers) do
  assert(o.detail and o.name and o.pay>0 and not o.fault and not o.fix)
  local shadow=reload_save(d)
  local r=(o.app==4 and C.rows(shadow,4) or V.rows(shadow,1))[o.row]
  assert(r.action=="Accept job" and r.name:find(o.name,1,true) and r.tip==o.detail)
  assert(r.spec:find(o.range or "$"..o.pay,1,true))
 end
 return p
end
local p=overview()
assert(not p.engine and not p.service and not d.business and #p.offers==6)
local b=shadetree_business.ensure(d)
b.economy,b.careerSlot,b.rep500,d.meters806=true,10,75,120
p=overview()
assert(p.offers[1].name=="Rae Porter" and p.offers[1].row==1 and p.offers[1].detail:find("Rough idle"))
assert(p.offers[4].app==19 and p.offers[4].row==2 and p.offers[6].range)
V.rows(d,1)
local svc=b.service600
svc.offers[1].tpl=6
local battery=overview().offers[4]
assert(battery.range=="$100–$240")
svc.offers[1].tpl=11
assert(same511(battery,overview().offers[4]),"price disclosed the faulty component")
svc.offers[1].tpl=6
assert(V.buy(d,2,1))
p=overview()
assert(p.service.count==1 and p.service.row==2 and not p.service.ready and p.service.name==battery.name)
assert(#p.offers==3 and p.offers[3].app==4)
-- Resume a battery job whose previous owner had already paid.
svc.job.state.battery={seen=true,step=0}
svc.job.spent,svc.job.task,svc.job.phase=118,"battery",1
assert(V.valid(d))
for _,id in ipairs({"bayMinus","bayPlus","battery","bayPlus","bayMinus"}) do
 assert(V.touch30(d,id,0))
end
assert(not overview().service.ready and V.verify30(d,svc.job.n,780))
local turnin=overview().service
assert(turnin.ready and turnin.due)
local balance=b.cash
assert(V.buy(d,2,1) and not overview().service)
assert(b.cash==balance+turnin.due)
assert(C.rows(d,4)[1].action=="Accept job" and C.buy(d,1,4))
p=overview()
assert(p.engine.name=="Rae Porter" and p.engine.count==1 and not p.engine.ready and p.engine.row==1)
local o=p.offers[1]
local target=C.rows(d,4)[o.row]
assert(target.action=="Accept job" and o.app==4 and C.buy(d,o.row,4))
local x=assert(K.project(d))
p=overview(x)
assert(p.engine.count==2 and not p.engine.ready and #p.offers==3 and p.offers[1].app==19)
local jr=C.bench290(x)
assert(o.pay==jr.quote and o.range=="$"..jr.quote)
for _,s in ipairs(jr.fix) do x.health.damage[s]=0 end
p=overview(x)
assert(p.engine.ready and p.engine.name==o.name and p.engine.row>1)
assert(not overview().engine.ready)
assert(K.commit(d,x))
assert(overview().engine.ready)
assert(C.rows(d,4)[p.engine.row].action=="Deliver" and C.buy(d,p.engine.row,4))
assert(overview().engine.count==1 and not overview().engine.ready)
CLOCK=CLOCK+86400
assert(#overview().offers==6)
print("PASS work511 - fresh, expiring, ambiguous, occupied, Rae, stand, ready priority and read-only")
""")
