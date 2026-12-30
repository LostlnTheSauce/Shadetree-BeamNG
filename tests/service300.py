"""0.30 hands-on Bay 2 tickets. Exercise real walk-up targeting with a fake car."""
import json
from pathlib import Path
from lupa.lua51 import lua_type

fixture=Path("tests/bayservice290.py").read_text(encoding="utf-8")
exec(fixture.split('vm.execute("""')[0])
def plain(v):
    if lua_type(v)!="table":
        return v
    if len(v):
        return [plain(v[i]) for i in range(1,len(v)+1)]
    return {k:plain(t) for k,t in v.items()}
vm.globals().reload_save=lambda v:vm.table_from(json.loads(json.dumps(plain(v))),recursive=True)
vm.globals().shadetree_speedshop340=vm.execute(Path("mod/lua/ge/extensions/shadetree/speedshop340.lua").read_text(encoding="utf8"))
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local T=shadetree_tools1000
d.bay1000={items={},next=1,turned={},equipped={}}
local c
local function load()
 b.service600=reload_save(b.service600)
 c=b.service600
 tick()
end
local function job(tpl)
 b.cash=3000
 B.rows(d,1)
 c=b.service600
 c.offers[1]={n=c.offers[1].n,t=os.time(),cust=3,tpl=tpl}
 local paired=({[4]=13,[6]=11,[10]=12})[tpl]
 if paired then
  local original=B.rows(d,1)[2]
  c.offers[1].tpl=paired
  local other=B.rows(d,1)[2]
  assert(original.tip==other.tip and original.spec==other.spec)
  assert(table.concat(original.lines)==table.concat(other.lines))
  c.offers[1].tpl=tpl
 end
 assert(B.buy(d,2,1))
 -- Historical accepted tickets keep the old implicit extra approval
 -- and the old, paid outer belt. New jobs receive neither privilege.
 c.job.budget093=nil
 if tpl==4 or tpl==13 then c.job.drive093="outer" end
 tick()
 assert(S.job.live30 and not S.job.ready and not S.job.test)
 local card=B.guide(S.job,S.coachTargets,S.coachTargets.bayStart)
 assert(card and card.tip)
end
local function act(k,delta)
 local ok,msg=use(k,delta)
 assert(ok,k.." "..tostring(delta).." / "..tostring(msg))
 load()
 return msg
end
local steps={
 battery={{"bayMinus"},{"bayPlus"},{"battery"},{"bayPlus"},{"bayMinus"}},
 ground={{"bayMinus"},{"battery"},{"bayMinus"}},
 belt={{"bayAlt",-1,"combo","1/2"},{"belt"},{"bayAlt",1,"combo","1/2"}},
 plugs={{"plugs"},{"plugs",-1,"spark"},{"plugs"},{"plugs",1,"spark"},{"plugs"}},
 carb={{"carb"},{"bayUnion",-1,"combo","5/8"},{"carb"},{"bayUnion",1,"combo","5/8"},{"carb"}},
 radiator={{"bayHose",-1,"flat"},{"radiator"},{"bayHose",1,"flat"}}
}
for _,idx in ipairs({"FL","FR","RL","RR"}) do
 local brake,shock="brake"..idx,"shock"..idx
 steps[brake]={{brake,-1,"combo","3/4"},{brake},{brake,1,"combo","3/4"}}
 steps[shock]={{shock,-1,"combo","9/16"},{brake},{shock,1,"combo","9/16"}}
end
local function repair(id)
 local k=id=="ground" and "bayMinus" or id=="carb" and "bayCleaner" or id
 local before=b.cash
 act(k)
 local msg=act(k)
 assert(not c.job.task and c.job.state[id].step==0 and before==b.cash)
 local price=S.job.report[id].paid
 local hint=prompt(k)
 assert(hint and not hint:find("$"..price,1,true),k.." checkout hint missing or leaked price")
 b.cash=0
 assert(not use(k,-1) and not c.job.task)
 -- Load a customer whose old prepaid procedure was saved after checkout.
 b.cash=before-price
 c.job.spent=c.job.spent+price
 c.job.task,c.job.phase=id,1
 load()
 assert(c.job.task==id and b.cash==before-price and not B.buy(d,2,1))
 assert(not B.verify30(d,c.job.n,780))
 c.job.phase=99
 assert(not B.valid(d))
 c.job.phase=1
 assert(B.valid(d))
 assert(not use("bayStart"))
 local row=B.rows(d,1)[3]
 assert(row.name=="Release unused parts order" or row.action=="Send home" and not B.buy(d,3,1))
 for i,s in ipairs(steps[id]) do
  local op=S.job.op
  assert(op[1]==s[1] and op[2]==(s[2] or 0))
  if s[3] then
   assert(T.select(d,"combo","7/16"))
   assert(not use(s[1],s[2]) and c.job.phase==i)
   assert(not op[5],"no torque figure on this job")
   assert(T.select(d,s[3],s[4]))
  end
  act(s[1],s[2])
  if id=="battery" then
   local m=cars[S.bayCar].alpha
   assert(m.sg4_m4positive==((i==1 or i>=4) and 1 or 0))
   assert(m.sg4_m4ground==(i==5 and 1 or 0))
  end
  if i==1 then cars[S.bayCar]=nil;tick();assert(cars[S.bayCar]) end
 end
 assert(not c.job.task and c.job.state[id].step==3 and before-price==b.cash)
 assert(not S.job.ready and not use(k,-1))
end
local function collect(lift,fail)
 assert(not B.buy(d,2,1))
 assert(not B.verify30(d,c.job.n+1,780) and not B.verify30(d,c.job.n,280))
 if S.job.recheck then
  assert(not use("bayStart") and not S.job.ready)
  assert(not B.verify30(d,c.job.n,780))
  for _=1,5 do
   if not S.job.recheck then break end
   act(S.job.recheck)
  end
  assert(not S.job.recheck)
 end
 if S.job.ready then
  assert(c.job.proof and not c.job.rpm30)
 else
 act("bayStart")
 assert(not S.job.ready and not c.job.proof and S.bayTest30)
 local a=S.bayTest30
 for i=1,21 do
  C.onUpdate(.25,.25)
  if a.sample>0 and S.bayTest30 then
   C.read30(a.id+1,a.token,850)
   C.read30(a.id,a.token-1,850)
   if not fail then C.read30(a.id,a.token,780) end
  end
 end
 assert(not S.bayTest30)
 if fail then
  assert(not S.job.ready and not c.job.proof and not B.buy(d,2,1))
  assert(not use("bayStart",1) and not B.verify30(d,c.job.n,0))
  act("bayStart")
  local retry=assert(S.bayTest30)
  for i=1,21 do
   C.onUpdate(.25,.25)
   if retry.sample>0 and S.bayTest30 then C.read30(retry.id,retry.token,780) end
  end
 end
 load()
 assert(S.job.ready and c.job.proof and c.job.rpm30==780)
 end
 local j=c.job
 local eligible=lift and 70 or 0
 local amount=j.quote+j.tip+((j.miss or j.tpl==14) and 0 or 15)+eligible
 for _,r in ipairs(S.job.faults) do if r.done and r.hidden then amount=amount+j.extra end end
 local row=B.rows(d,1)[2]
 assert(row.tip:find("$"..amount.." after",1,true),row.tip.." "..amount)
 local before=b.cash
 assert(B.buy(d,2,1))
 assert(not c.job and b.cash==before+amount)
 tick()
 assert(not S.bayCar)
end
local bank={}
for n=1,13 do
 job(n)
 if n==1 then b.car500={postLift=true} else b.car500=nil end
 assert(act("bayStart") and not c.job.proof)
 if S.bayTest30 and S.bayTest30.diagnose then act("bayStart") end
 if S.bayTest30 then for i=1,21 do C.onUpdate(.25,.25) end end
 local key=S.job.fault
 if n==6 or n==11 then
  bank[n]={key,act("battery"),act("bayMinus")}
  if n==11 then
   local money=b.cash
   assert(not use("battery",-1))
   assert(b.cash==money and not c.job.miss and not c.job.task)
  end
 end
 local todo=S.job.faults
 for _,r in ipairs(todo) do repair(r.id) end
 collect(n==1,n==13)
end
assert(bank[6][1]==bank[11][1] and bank[6][2]~=bank[11][2] and bank[6][3]~=bank[11][3])
job(4)
repair("radiator")
local owner=c.job.cust
collect(false)
assert(c.offers[1].cust==owner and B.rows(d,1)[2].name:find("Return visit"))
assert(B.buy(d,2,1))
tick()
assert(S.job.faults[1].id=="belt")
repair("belt")
collect(false)
for k,n in pairs(panels) do assert(a.panels[k]==n,k) end
print("PASS 13 prepaid Bay 2 cases, no new wheel-order charges, tool mistakes, battery vs ground, visible cables, driver test, callback, lift bonus, reload every action")
""")
