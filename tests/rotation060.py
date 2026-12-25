"""Real customer boards, actual seeded offers and old save fixtures."""
from pathlib import Path
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
for n in ("metering900","service600","career500"):
    vm.globals().extensions=vm.table()
    vm.globals()["shadetree_"+n]=vm.execute((src/(n+".lua")).read_text(encoding="utf8"),name=n)
vm.globals().extensions=None
vm.execute("""
local A,C,S,D=shadetree_assembly,shadetree_career500,shadetree_service600,shadetree_desk500
local catalog=require("stgComplaints060")
-- Advance the fixture's wall clock between rounds. Engine calls now
-- take two minutes to refill and the service board keeps its own clock.
local clock=os.time()
os.time=function()return clock end
local function pass(d,m,page)
 if m==C then clock=clock+121 end
 for i,row in ipairs(m.rows(d,page)) do
  if row.action=="Pass on these" then return assert(m.buy(d,i,page)) end
 end
 error("Missing refresh action")
end
local function unique(set,v)
 assert(not set[v],"Duplicate "..tostring(v))
 set[v]=true
end
local function check(d,names,read)
 local b=d.business
 local keys,detail,secondary={},{},{}
 for _,o in ipairs(b.career500.offers) do
  local j=C.job(d,o.n,o.k,o.cap)
  assert(j.tier<=o.cap)
  unique(keys,j.keys[1])
  unique(names,j.who)
  unique(detail,j.say)
  if j.secondary then unique(secondary,j.secondary) end
  if read then read(j,o) end
 end
 for _,row in ipairs(S.rows(d,1)) do
  if row.action=="Accept job" then
   unique(names,row.work511.name)
   unique(detail,row.tip)
  end
 end
 return keys
end
local function equal(a,b)
 assert(#a==#b)
 for i,row in ipairs(a) do
  assert(row.name==b[i].name and row.tip==b[i].tip and row.spec==b[i].spec)
 end
end
local function count(t)
 local n=0
 for _ in pairs(t) do n=n+1 end
 return n
end
local all,shop,voices,serviceVoices,supplement={},{},{},{},{}
for seed=1,12 do
 local d=A.new()
 local b=shadetree_business.ensure(d)
 b.seed=seed*257
 b.rep500=seed<=5 and 0 or 180
 b.cash,b.economy=5000,true
 C.rows(d,4)
 if b.rep500>0 then b.career500.mail.machine=2 end
 local before
 for i=1,34 do
  local preview=D.work511(d)
  local s=S.rows(d,1)
  local t=C.rows(d,4)
  local c=b.career500
  local v=b.service600
  for _,card in ipairs(preview.offers) do
   local row=(card.app==4 and t or s)[card.row]
   assert(card.detail==row.tip and card.name==row.work511.name)
  end
  local latest=check(d,{},function(j,o)
   local k=j.keys[1]
   all[k]=true
   voices[k]=voices[k] or {}
   assert(o.call060 or o.k==3)
   if o.call060 then
    local words=catalog.engine[k][o.call060.voice]
    assert(j.say:find(words,1,true)==1)
    voices[k][words]=true
    if j.extraKey then
     local call=o.call060
     local index=assert(call.detail093)
     supplement[j.secondary]=true
     call.detail093=nil
     local legacy=C.job(d,o.n,o.k,o.cap)
     call.detail093=index
     assert(legacy.say~=j.say and legacy.extra==j.extra and legacy.extraSev==j.extraSev and legacy.fix[1]==j.fix[1])
    end
   end
  end)
  if i>2 then
   local repeats=0
   for k in pairs(latest) do if before[k] then repeats=repeats+1 end end
   assert(repeats==(b.rep500==0 and 2 or 0),"repeats "..repeats)
  end
  before=latest
  for j,o in ipairs(v.offers) do
   shop[o.tpl]=true
   local words=catalog.service[o.tpl][o.voice060]
   assert(s[j+1].tip==words)
   serviceVoices[words]=true
  end
  if i%10==1 then
   local x=reload_save(d)
   assert(C.valid(x) and S.valid(x) and A.valid(x))
   equal(s,S.rows(x,1))
   equal(t,C.rows(x,4))
  end
  pass(d,C,4);pass(d,S,1)
 end
end
for k in pairs(catalog.engine) do assert(all[k],k);assert(count(voices[k])==8,k) end
for i=1,26 do if i<14 or i>18 then assert(shop[i],i) end end
assert(count(supplement)>=30);print("PASS",count(supplement),"distinct extra observations with legacy mechanical rolls preserved")
assert(shop[28]);assert(count(serviceVoices)==208,count(serviceVoices))
print("PASS 408 boards",count(all),"engine cases and all voices",count(shop),"regular service templates and all 208 descriptions")
-- Opening the sponsored plug job after posting a board must not offer
-- another plug job. The county should only have one pending motor.
do
 local d=A.new()
 local b=shadetree_business.ensure(d)
 b.economy,b.careerSlot,b.rep500,d.meters806=true,10,0,0
 C.rows(d,4)
 d.meters806=150
 C.rows(d,4)
 local c=b.career500
 for _,o in ipairs(c.offers) do assert(C.job(d,o.n,1,o.cap).keys[1]~="plug") end
 b.rep500=160
 c.mail.fleet=2
 for i,row in ipairs(C.rows(d,4)) do
  if row.name:find("County Road Dept",1,true) then assert(C.buy(d,i,4));break end
 end
 C.rows(d,4)
 assert(c.jobs[1].k==2)
 for _,o in ipairs(c.offers) do assert(o.k~=2) end
end
-- Simulate the five completed main repairs with their secondary fault
-- deliberately outstanding, and let the real hand-back queue the revisit.
for _,case in ipairs({
 {4,27,4,"radiator"},{3,14,2,"plugs","carb"},{5,15,8,"shockRL","shockRR"},{7,16,9,"brakeFL"},
 {8,17,4,"plugs","belt","brakeRL","brakeRR"},{10,18,12,"carb"}
}) do
 local d=A.new()
 S.rows(d,1)
 local c=d.business.service600
 local wording={}
 for pass=1,16 do
  local j={t=os.time(),n=pass,cust=1,drive093="split",tpl=case[1],quote=250,extra=40,tip=0,paid=false,spent=0,live30=true,proof=true,state={}}
  for i=4,#case do j.state[case[i]]={seen=true,step=3} end
  c.job=j
  c.offers={{n=pass+100,t=os.time(),cust=7,tpl=case[3]}}
  assert(S.valid(d) and S.current(d).ready)
  assert(S.buy(d,2,1))
  local t=S.rows(d,1)
  assert(c.offers[1].tpl==case[2] and c.offers[1].cust==1)
  assert(t[2].tip==catalog.service[case[2]][c.offers[1].voice060])
  unique(wording,t[2].tip)
  for _,o in ipairs(c.offers) do assert(o.tpl~=case[3]) end
  local x=reload_save(d)
  assert(S.valid(x))
  equal(t,S.rows(x,1))
 end
end
print("PASS all 96 return visit descriptions, owner retention and conflicting ordinary jobs")
-- An old overflow of three duplicate plug offers and a customer in both lists.
local d=A.new()
S.rows(d,1)
local b=d.business
local c,v=b.career500,b.service600
c.seed=1
c.offers={{n=1,k=1,cap=0,t=os.time()},{n=2,k=1,cap=0,t=os.time()},{n=3,k=1,cap=0,t=os.time()}}
v.offers={{n=1,t=os.time(),cust=3,tpl=6},{n=2,t=os.time(),cust=3,tpl=11},{n=3,t=os.time(),cust=7,tpl=10}}
C.rows(d,4);S.rows(d,1)
check(d,{})
local first=S.rows(d,1)[2]
assert(S.buy(d,2,1))
local task=S.current(d)
assert(task.fault==first.tip)
local chosen=C.rows(d,4)[2]
assert(C.buy(d,2,4))
local jr=c.jobs[1]
local j=C.job(d,jr.n,jr.k,jr.cap)
assert(j.say==chosen.tip)
assert(j.who~=task.name)
for i=1,5 do
 pass(d,C,4);pass(d,S,1)
 local names={[task.name]=true,[j.who]=true}
 for _,o in ipairs(c.offers) do unique(names,C.job(d,o.n,o.k,o.cap).who) end
 for _,row in ipairs(S.rows(d,1)) do if row.action=="Bay busy" then unique(names,row.name:match("^(.-)   /")) end end
 local x=reload_save(d)
 assert(S.current(x).fault==task.fault and C.job(x,jr.n,jr.k,jr.cap).say==j.say)
 assert(C.valid(x) and S.valid(x) and A.valid(x))
end
print("PASS duplicate legacy tickets, shared customer reservations, accepted jobs and reloads")
""",name="rotation060")
