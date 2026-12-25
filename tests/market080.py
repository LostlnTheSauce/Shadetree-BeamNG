"""Private seller previews, saved bids, transport and real project handoff."""
from pathlib import Path
exec(Path("tests/market069.py").read_text().split('vm.execute("""')[0])
for name in ("finish","installed"):
 vm.globals()["shadetree_"+name]=vm.execute((src/(name+".lua")).read_text(encoding="utf8"))
vm.execute("""
local A,B,O,H,I=shadetree_assembly,shadetree_business,shadetree_ownership600,shadetree_health,shadetree_installed
local function fresh(seed)
 local d=A.new()
 local b=B.ensure(d)
 b.seed,b.cash,b.economy=seed,30000,true
 return d
end
local function quote(d)
 return tonumber(O.rows(d,2)[3].spec:match("%$(%d+)"))
end
local function equal(a,b)
 assert(a.finish.cover==b.finish.cover and a.finish.block==b.finish.block and a.finish.wire==b.finish.wire)
 assert(a.bottom.oil==b.bottom.oil and a.bottom.coolant==b.bottom.coolant)
 for k,x in pairs(a.loc) do assert(x==b.loc[k],k) end
 for k,x in pairs(a.systems.fitted) do assert(x==b.systems.fitted[k],k) end
 for k,x in pairs(a.health.damage) do assert(x==b.health.damage[k],k) end
end
local function check(d,kind)
 local m=I.selection(d)
 if kind=="radiator" then
  assert(not m.m4battery1 and not m.necks150 and not d.systems.links.ground and d.bottom.coolant==0)
  assert(d.systems.staged.battery==1 and d.systems.staged.radiator==1)
 else
  assert(not d.links.throttle and d.loc.carb>0 and not m.carb)
  assert((d.loc.iron>0)==(kind=="intake"))
  for _,part in ipairs(A.stack) do assert(d.loc[part]>0) end
 end
end
local prevFree,prevDepth=30,12
for wear=0,100 do
 local free,depth,edge=O.readings080(wear,wear)
 assert(free<=prevFree and free>=2 and depth<=prevDepth and depth-edge>=1)
 assert((wear<45 and edge==0) or wear>=45)
 prevFree,prevDepth=free,depth
end
print("PASS free-play and tread dial range and monotonicity over 101 wear values")
local faults,nonrunner,profitable={},0,0
local fixed,margins=0,{}
for seed=353,370 do
 local d=fresh(seed)
 local original=d.nextSerial
 local sellers={}
 for n=1,4 do
  local l=O.listing069(d,n)
  assert(not sellers[l.seller])
  sellers[l.seller]=true
  local p=assert(O.preview080(d,n,seed))
  assert(not O.preview080(d,n,seed+1))
  local e=p.engine
  faults[l.fault]=true
  assert(A.valid(e,true))
  assert(e.serial==original and not d.business.motor600)
  if n==4 then check(e,l.missing)
  elseif not l.runs then
   nonrunner=nonrunner+1
   assert(e.systems.charge==1 and l.transport==185)
  else assert(l.transport==0) end
 end
 assert(d.nextSerial==original and d.business.cash==30000)
 local l=O.listing069(d,4)
 assert(l.missing and not l.runs and l.transport==185 and l.cut>0)
 local p=O.preview080(d,4,seed)
 assert(O.visit069(d,4,seed,1))
 local walk=reload_save(d)
 assert(O.visit069(walk,4,seed,"bid",l.price-l.cut-1))
 walk=reload_save(walk)
 local c=O.listing069(walk,4)
 assert(c.counter080 and c.step==2 and c.ask>l.price-l.cut and c.ask<=l.price)
 assert(not O.visit069(walk,4,seed,"bid",c.ask-1))
 assert(O.listing069(walk,4).ask==c.ask and walk.business.cash==30000)
 local low=reload_save(d)
 assert(O.visit069(low,4,seed,"bid",5))
 assert(O.listing069(low,4).ask>c.ask)
 assert(not O.visit069(d,4,seed,"bid",0))
 assert(O.listing069(d,4).step==1)
 local bid=l.price-math.floor(l.cut*.5)
 assert(O.visit069(d,4,seed,"bid",bid))
 d=reload_save(d)
 assert(O.valid(d) and O.listing069(d,4).ask==bid)
 assert(not O.visit069(d,4,seed,"buy",bid))
 local self=seed%2==0
 local total=bid+(self and 0 or 185)
 assert(O.visit069(d,4,seed,self and "collect" or "buy",total))
 assert(not O.visit069(d,4,seed,"buy",total))
 assert(d.business.cash==30000-total and d.nextSerial==original+1)
 local car=d.business.motor600.cars[1]
 equal(car.engine,p.engine)
 assert(quote(d)<total)
 assert(O.buy(d,2,2))
 shadetree_coach600.ensure(d)
 shadetree_running600.ensure(d)
 check(d,l.missing)
 assert(A.valid(d) and O.valid(d))
 d=reload_save(d)
 check(d,l.missing)
 equal(d,p.engine)
 assert(O.buy(d,2,2))
 assert(quote(d)<total)
 assert(O.valid(d))
 -- Isolate the value of fitting only the actual missing assemblies.
 local stored=d.business.motor600.cars[1]
 assert(O.issue340(stored))
 local baseline=A.new()
 local e=stored.engine
 for _,k in ipairs({"links","loc","bolts","wing","rail"}) do e[k]=baseline[k] end
 e.systems=shadetree_systems.new()
 e.bottom.coolant=100
 assert(not O.issue340(stored))
 if quote(d)>total then profitable=profitable+1 end
 if l.fault=="pushrod" or l.fault=="water" then assert(quote(d)<total) end
 -- A best-case upper bound, not a sale or an estimate of net profit.
 e.bottom.wear=0
 e.bottom.bend056=nil
 e.service.push530=nil
 for i=1,79 do e.health.damage[i]=0 end
 local margin=quote(d)-total
 if margin>0 then fixed=fixed+1 end
 margins[#margins+1]=margin
end
table.sort(margins)
print("Ceiling if wear repaired, before parts & labor",fixed,margins[1],margins[9],margins[18])
assert(nonrunner>0 and profitable>0 and profitable<18)
print("PASS",profitable,"of 18 projects profitable after reassembly alone, damaged motors still need work")
local count=0
for k in pairs(faults) do count=count+1 end
assert(count>=8)
print("PASS 72 previews,",count,"conditions,",nonrunner,"flat batteries, 18 saved bids and round trips")
for _,step in ipairs({0,1,2}) do
 local d=fresh(355)
 assert(O.visit069(d,4,355,1))
 local deal=d.business.motor600.deals[4]
 deal.new080=nil
 deal.step=step
 assert(not O.listing069(d,4).missing)
 if step==0 then assert(O.buy(d,9,1)) end
 assert(not O.listing069(d,4).missing)
 assert(O.preview080(d,4,355).engine.loc.iron==0)
end
local d=fresh(353)
local a=O.listing069(d,4)
assert(O.visit069(d,4,a.seed,"reserve",a.ask))
d.business.cash=0
assert(not O.visit069(d,4,a.seed,"collect",a.ask))
assert(#d.business.motor600.cars==0 and O.listing069(d,4))
d.business.cash=90000
for i=1,8 do
 local idx=(i-1)%3+1
 if not O.listing069(d,idx) then assert(O.buy(d,1,1)) end
 local v=O.listing069(d,idx)
 assert(O.visit069(d,idx,v.seed,"buy",v.ask+v.transport))
end
assert(not O.space080(d))
local full=O.listing069(d,4)
local money=d.business.cash
assert(not O.visit069(d,4,full.seed,"collect",full.ask))
assert(d.business.cash==money and #d.business.motor600.cars==8)
print("PASS one offer per car, final counters, no expense or asset on failed collection")
print("PASS legacy examined, inspected and negotiated projects retain their original assemblies")
""")
