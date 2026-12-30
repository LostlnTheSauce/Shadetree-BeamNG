"""Bay 2 differential diagnosis and project-car wear. Lua 5.1, offline."""
from pathlib import Path
service=Path('tests/service300.py').read_text(encoding='utf8')
exec(service[:service.index('vm.execute(fixture.split')])
vm.compile(Path('tests/chassis370.inc').read_text())
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local T,R,U=shadetree_tools1000,shadetree_running600,shadetree_undercar
local function board() return B.rows(d,1) end
board()
local c=b.service600
assert(c.offers[3].tpl>=19 and c.offers[3].tpl<=26)
local function reload()
 b.service600=reload_save(b.service600)
 c=b.service600
 tick()
end
local function act(k,delta)
 local ok,msg=use(k,delta)
 assert(ok,k.." / "..tostring(msg))
 reload()
 return msg
end
local rates={{0,60},{25,70},{75,80},{160,90},{300,105},{500,120}}
local function round5(x) return math.floor(x/5+.5)*5 end
for run=1,16 do
 local i=19+(run-1)%8
 local lvl=rates[(run-1)%#rates+1]
 b.rep500=lvl[1]
 b.economy=run<=8
 board()
 local o=c.offers[1]
 o.tpl=i
 local initial=board()[2]
 assert((table.concat(initial.lines):find("Estimated payout at hand-back",1,true)~=nil)==b.economy)
 for j=0,3 do
  o.tpl=(i<23 and 19 or 23)+j
  local other=board()[2]
  assert(initial.spec==other.spec and initial.tip==other.tip and table.concat(initial.lines)==table.concat(other.lines))
 end
 o.tpl=i
 b.cash=1000
 assert(B.buy(d,2,1))
 reload()
 local report=S.job
 assert(report.axle370 and #report.faults==1 and not report.ready and not S.coachTargets.carb)
 local card,p=B.guide(S.job,S.coachTargets,S.coachTargets.playFL)
 assert(card and card.objective==initial.tip and p==S.coachTargets.bayStart)
 local suspect=report.faults[1].id
 local kind,side=suspect:sub(1,-3),suspect:sub(-2)
 local compare=kind..(side=="FL" and "FR" or "FL")
 local alt=(kind=="play" and "roll" or "play")..side
 local opposite=(kind=="play" and "roll" or "play")..compare:sub(-2)
 assert(not use(suspect,-1))
 for repeatTest=1,3 do act(suspect) end
 assert(not use(suspect,-1) and not c.job.miss)
 assert(not B.verify30(d,c.job.n,730) and not B.buy(d,2,1))
 assert(act("bayStart")==initial.tip)
 local bad=S.job.report[suspect].text
 act(compare)
 assert(not use(suspect,-1))
 assert(bad~=S.job.report[compare].text)
 act(alt)
 assert(not B.guide(S.job,S.coachTargets,S.coachTargets[alt]).tip:find("Scroll down"))
 act(opposite)
 -- A wheel can never purchase or bill a part.
 if i%2==0 then
  assert(not use(alt,-1))
  assert(not c.job.miss and not c.job.task and b.cash==1000)
 end
 local price=report.faults[1].price
 local book=({roll={46,.9},play={77,1.2},damp={58,.8}})[kind]
 assert(price==0)
 price=b.economy and book[1] or 0
 assert(c.job.quote==round5(lvl[2]/2)+round5(lvl[2]*book[2]+book[1]*1.3))
 b.cash=0
 if b.economy then assert(not use(suspect,-1) and not c.job.task) end
 b.cash=1000
 assert(not use(suspect,-1))
 -- Old, prepaid axle repairs still resume without paying again.
 c.job.spent,c.job.task,c.job.phase=price,suspect,1
 b.cash=b.cash-price
 reload()
 assert(c.job.task==suspect and c.job.phase==1 and b.cash==1000-price)
 assert(not B.buy(d,2,1))
 -- The prepaid order can be released for its price since 0.80 (service600). Offered, not taken.
 local release=board()[3]
 assert(release.name=="Release unused parts order" and release.action==(price>0 and "Refund $"..price or "Release order"))
 local steps=0
 while c.job.task do
  local phase=c.job.phase
  local op=S.job.op
  assert(op and op[1]:sub(-2)==side)
  assert(not use(op[1],op[2]==0 and 1 or 0))
  if op[4] then
   assert(T.select(d,"combo","1/2"))
   assert(not use(op[1],op[2]) and c.job.phase==phase)
   if op[5] then
    assert(T.select(d,"torque",op[4],op[5]+5))
    assert(not use(op[1],op[2]) and c.job.phase==phase)
   end
   assert(T.select(d,op[5] and "torque" or "combo",op[4],op[5]))
  end
  act(op[1],op[2])
  steps=steps+1;assert(steps<=7)
 end
 assert(steps>=5 and not S.job.ready and S.job.recheck==suspect)
 assert(S.job.report[suspect].text==bad and table.concat(board()[2].lines):find(bad,1,true))
 act(compare)
 assert(not S.job.ready and not B.buy(d,2,1))
 act(suspect)
 assert(S.job.ready and S.job.report[suspect].text~=bad)
 local miss=c.job.miss
 assert(not use(compare,-1) and c.job.miss==miss)
 local note=table.concat(board()[2].lines)
 assert(note:find(bad,1,true) and note:find(S.job.report[suspect].text,1,true))
 local expected=b.cash+(b.economy and (c.job.quote+c.job.tip+(c.job.miss and 0 or 15)) or 0)
 assert(B.buy(d,2,1) and b.cash==expected)
 reload()
 assert(not c.job and not S.bayCar)
end
b.economy=true
local c=U.ensure(d)
local r=R.ensure(d)
local D=dofile("mod/lua/common/shadetreeChassis370.lua")
S.under={stands=true,lift="jack"}
S.raise=.3
S.rear1000=false
for i=1,4 do
 c.wheels[i]=1;c.lugs[i]=5;c.mask[i]=31
 -- A wheel only bolts to a fitted hub, and every check now reads its play.
 r.parts[(i<3 and "hub" or "rearHub")..i]=1
 for k,key in pairs({spin={"disc","drum"},rock={"hub","rearHub"},bounce={"shock","rearShock"}}) do
  local slot=key[i<3 and 1 or 2]..i
  r.parts[slot]=1
  local probe="run_"..k..i
  U.position(S,function(k)S.objects[k]=true end,function()end,S.rot)
  for _,target in ipairs({probe,"lug"..i.."_1","wheel"..i}) do
   local point=assert(S.underTargets[target],target)
   local e,f=look(point)
   local got=U.target(S,e,f)
   assert(got==target,target.." masked by "..tostring(got))
  end
  assert(not U.use(S,probe,1))
  local revision=r.revision
  r.wear[slot..":1"]=0
  local ok,good=U.use(S,probe,0)
  assert(ok)
  r.wear[slot..":1"]=90
  local ok,bad=U.use(S,probe,0)
  assert(ok and good~=bad and r.revision==revision)
  assert(S.test370.index==i and R.label(S,probe):find(S.test370.text,1,true))
  D.step(S,.06)
  local spin,rock=D.rotation(S.test370)
  if k=="spin" then assert(spin~=0) end
  if k=="rock" then assert(rock~=0) end
  for j=1,40 do D.step(S,.1) end
  assert(not S.test370)
  c.lugs[i]=4
  assert(not U.use(S,probe,0))
  c.lugs[i]=5
 end
end
print("PASS 8 comparable jobs (6 rates and sandbox), 3 test types, wrong orders, hand-back gates, reload, all 4 project corners")
""")
