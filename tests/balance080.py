"""Offline 0.80 balance: customer pay, reputation pace, yard flips and abuse.

Run from the Shadetree root. Broken rules fail. Open balance concerns print as
OPEN and only fail with --strict. See docs/Balance080.md.
"""
from pathlib import Path
import sys
from lupa.lua51 import LuaRuntime

vm = LuaRuntime()
source = Path(__file__).resolve().parents[1] / "mod/lua/ge/extensions/shadetree"
for module in ("top", "bottom", "fleet", "shop", "assembly", "dyno", "health", "tune",
               "market", "business", "parts", "contracts", "career500"):
    vm.globals()["shadetree_" + module] = vm.execute(
        (source / (module + ".lua")).read_text(encoding="utf8"))

import re
vm.globals().OPENING = int(re.search(r'"From Scratch","[^"]+",(\d+)',(source / "scenarios.lua").read_text()).group(1))
findings = []
vm.globals().finding = lambda name, still_open, text: findings.append((name, bool(still_open), text))
vm.execute("CLOCK=1800000000 os.time=function() return CLOCK end")
vm.execute("""
local A,B,C,F,H=shadetree_assembly,shadetree_business,shadetree_career500,shadetree_fleet,shadetree_health
local fmt=string.format
local function fresh()
 local d=A.new()
 d.service.stage="stand";d.service.mounts={0,0}
 for k in pairs(d.service.links) do d.service.links[k]=false end
 d.links.fuel=false
 C.rows(d,4)
 d.business.economy=true
 assert(A.valid(d) and C.valid(d))
 return d,d.business,d.business.career500
end
local function find(d,app,name)
 for i,r in ipairs(C.rows(d,app)) do if r.action==name then return i,r end end
end
local function act(d,app,i)
 local ok,msg=C.buy(d,i,app)
 assert(ok,tostring(msg));assert(A.valid(d) and C.valid(d),msg)
 return msg
end
local function dollars(r) return tonumber(r.spec:match("^%$(%d+)")) end

-- Pay: read real board quotes at each reputation level.
local START={0,25,75,160,300,500}
local RATE={45,52,60,68,78,90}
local d,b,c=fresh()
-- Test the From Scratch screen default, separate from the assembly harness.
local opening=assert(OPENING)
local firstPay
for level=0,5 do
 b.rep500=START[level+1];assert(C.level(d)==level)
 for cap=math.min(level,2),level>=3 and 3 or math.min(level,2) do
  local count,pay,hours,parts=0,0,0,0
  for n=1,80 do
   local j=C.job(d,n,1,cap)
   c.offers[1]={n=n,k=1,cap=cap,t=CLOCK}
   for _,r in ipairs(C.rows(d,4)) do
    if r.action=="Accept job" and r.name==j.who.."   /   "..j.vehicle and r.tip==j.say then
     local q=assert(dollars(r))
     assert(math.abs(q-(j.hours*RATE[level+1]+j.parts*1.25))<=2.51,"quote formula at job "..n)
     assert(q>j.parts,"job cannot cover its own parts "..n)
     count,pay,hours,parts=count+1,pay+q,hours+j.hours,parts+j.parts
     break
    end
   end
  end
  assert(count>=40,"too few board matches: "..count)
  if level==0 then firstPay=pay/count end
  print(fmt("level %d cap %d: average quote $%.0f, book parts $%.0f, $%.0f per book hour",level,cap,pay/count,parts/count,(pay-parts)/hours))
 end
end
finding("opening cash",opening/firstPay>20,fmt("$%d opening cash equals %.0f average first-level quotes",opening,opening/firstPay))

-- Pace: mirrors merit() for on-time regular jobs without optional extra work.
local REP={5,8,12,18}
local rep,done,reached,small,atFour=0,0,{},0,0
while rep<500 do
 done=done+1;assert(done<400,"progression stalled")
 b.rep500=rep
 local level=C.level(d)
 local j=C.job(d,done,1,math.min(level,2))
 local gain=C.merit080(j,level)
 if level==4 then atFour=atFour+1;if gain==1 then small=small+1 end end
 rep=rep+gain
 for i,v in ipairs(START) do if rep>=v and not reached[i] then reached[i]=done end end
end
print("jobs needed for levels 1 to 5: "..table.concat(reached,", ",2))
for i=3,6 do assert(reached[i]>reached[i-1],"one job skipped a reputation level") end
finding("level four rep cliff",small>0,fmt("%d of %d level 4 jobs pay 1 rep, where level 3 paid 8",small,atFour))

-- Passing: clock, cash and reputation stay fixed while the board changes.
d,b,c=fresh()
b.rep500=75
local cash0,rep0,firstBest,best,rolls=b.cash,b.rep500,0,0,0
for pass=0,25 do
 for _,r in ipairs(C.rows(d,4)) do
  if r.action=="Accept job" then best=math.max(best,dollars(r) or 0) end
 end
 if pass==0 then firstBest=best end
 local nextCall=find(d,4,"Pass on these")
 if pass<25 and nextCall then act(d,4,nextCall);rolls=rolls+1 end
end
finding("free board rerolls",rolls~=1,fmt("%d of 25 immediate rerolls granted",rolls))
CLOCK=CLOCK+121
act(d,4,assert(find(d,4,"Pass on these")))

-- A zero-reputation shop cannot reset the board by dumping an accepted job.
do
 local d,b,c=fresh()
 act(d,4,assert(find(d,4,"Pass on these")))
 act(d,4,assert(find(d,4,"Accept job")))
 for i=1,2 do act(d,4,assert(find(d,4,"Return unrepaired"))) end
 assert(not find(d,4,"Pass on these") and find(d,4,"Check calls"))
end
-- Losing a customer engine charges its full value when the shop can afford it.
local function lose(cash)
 local d,b,c=fresh()
 b.cash=cash
 act(d,4,assert(find(d,4,"Accept job")))
 assert(b.cash==cash and #c.jobs==1,"accepting a job must not charge the player")
 local jr=c.jobs[1]
 for i,e in ipairs(d.rack) do if e.serial==jr.serial then table.remove(d.rack,i);break end end
 C.rows(d,4)
 assert(#c.jobs==0 and b.cash>=0 and b.rep500==0)
 if cash==0 then
  local _,row=find(d,4,"Accept job")
  assert(table.concat(row.lines," "):find("withheld"),"claim missing in quote")
 end
 return cash-b.cash+(c.claim080 or 0),F.products[jr.style].price
end
local charged,value=lose(100000)
assert(charged==value,"liability must equal the engine's shop price")
charged,value=lose(0)
finding("broke shop liability",charged<value,fmt("a $%d customer engine lost at $0 cash bills $%d including the outstanding claim",value,charged))

-- Yard: buy at the asking price, then compare offers before and after repair.
local function offer(d)
 return assert(tonumber(B.rows(d,16)[#d.rack+1].spec:match("%$(%d+)")))
end
local bought,light,lightPaid,lightGain,gained=0,0,0,0,0
for n=1,60 do
 local d,b,c=fresh()
 c.ads[1]={n=n,t=CLOCK,k=1,step=0}
 local cash=b.cash
 act(d,5,2)
 local e,paid=d.rack[#d.rack],cash-b.cash
 assert(paid>0 and e.yardPrice==paid)
 local before,was=offer(d),e.yardCondition
 assert(before<=paid,fmt("listing %d resells untouched for $%d after costing $%d",n,before,paid))
 -- Stand in for physical repairs by clearing every part worn past 30.
 for i,v in pairs(e.health.damage) do if v>=30 then e.health.damage[i]=0 end end
 e.health.rev=e.health.rev%2147483646+1
 local after,points=offer(d),H.condition(e)-was
 if before>150 then assert(after>=before,"repair lowered the offer on listing "..n) end
 bought=bought+1
 if after>paid then gained=gained+1 end
 if points>0 and points<=5 and after>paid then
  light,lightPaid,lightGain=light+1,lightPaid+paid,lightGain+after-paid
 end
end
print(fmt("yard: %d of %d repaired engines gain value before parts",gained,bought))
finding("light repair flips",light>0 and lightGain/lightPaid>.15,
 fmt("%d of %d engines gained 5 condition points or fewer and returned %.0f%% before parts",light,bought,light>0 and 100*lightGain/lightPaid or 0))
""")

for name, still_open, text in findings:
    print("OPEN" if still_open else "OK  ", name + ":", text)
if "--strict" in sys.argv and any(still_open for _, still_open, _ in findings):
    raise SystemExit(1)
print("PASS balance 0.80 rules")
