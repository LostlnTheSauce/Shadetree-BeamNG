"""Offline 0.5.0 career: work orders checked against physical repairs, liability,
classifieds with hidden conditions, private sales, mail progression and saves."""
from pathlib import Path
import json
from lupa.lua51 import LuaRuntime, lua_type

vm = LuaRuntime()
source = Path(__file__).resolve().parents[1] / "mod/lua/ge/extensions/shadetree"
for module in ("top", "bottom", "fleet", "shop", "assembly", "dyno", "health", "tune",
               "market", "business", "parts", "contracts", "career500"):
    vm.globals()["shadetree_" + module] = vm.execute(
        (source / (module + ".lua")).read_text(encoding="utf8"))


def primitive(value):
    if lua_type(value) != "table":
        return value
    data = {k: primitive(v) for k, v in value.items()}
    if data and all(isinstance(k, int) for k in data):
        return [data[i + 1] for i in range(len(data))]
    assert all(isinstance(k, str) for k in data)
    return data


def roundtrip(value):
    text = json.dumps(primitive(value), allow_nan=False)
    return vm.table_from(json.loads(text), recursive=True)


vm.globals().reload_save = roundtrip
vm.execute("CLOCK=1800000000 os.time=function() return CLOCK end")
vm.execute("""
local A,B,C,F,H,P,D=shadetree_assembly,shadetree_business,shadetree_career500,shadetree_fleet,shadetree_health,shadetree_parts,shadetree_dyno
local d=A.new()
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
d.links.fuel=false
assert(A.valid(d))
local c
local function check() assert(A.valid(d),"workshop save invalid");assert(C.valid(d),"career state invalid") end
local function resume() d=reload_save(d);check();c=d.business.career500 end
local function shape(list)
 for _,r in ipairs(list) do
  for _,k in ipairs({"name","spec","tip","action"}) do
   assert(type(r[k])=="string" and #r[k]>0 and not r[k]:find("%%[ds]"),k..": "..tostring(r[k]))
  end
  assert(r.price==nil or (type(r.price)=="number" and r.price>=0 and r.price%1==0))
  if r.lines then for _,l in ipairs(r.lines) do assert(type(l)=="string" and #l>0 and not l:find("%%"),l) end end
 end
 return list
end
local function rows(app) local r=shape(C.rows(d,app));check();return r end
local function find(app,fn)
 for i,r in ipairs(rows(app)) do if fn(r) then return i,r end end
end
local function action(app,name) return find(app,function(r) return r.action==name end) end
local function act(app,i,expect,pattern)
 local ok,msg=C.buy(d,i,app)
 assert(ok==(expect~=false),"app "..app.." row "..tostring(i)..": "..tostring(msg))
 assert(type(msg)=="string" and #msg>0)
 if pattern then assert(msg:find(pattern,1,true),msg) end
 check()
 return msg
end
local function rackIndex(serial) for i,e in ipairs(d.rack) do if e.serial==serial then return i,e end end end
local function sweep()
 local plot=assert(D.pull(d))
 local p={d=d,source=plot.points,run={points={},peakHP=0,peakNm=0},time=0}
 local res
 repeat res=B.step(p,.23) until res=="save"
 assert(d.business.runs[1].serial==d.serial)
end
-- Customer engines are worked on the stand like any other rack project.
local function withEngine(serial,fn)
 local i=assert(rackIndex(serial))
 assert(F.swap(d,i));assert(d.serial==serial)
 fn()
 assert(F.swap(d,i));assert(d.rack[i].serial==serial)
 check()
end

-- Fresh save: status and validation are read-only, rows create the career.
assert(C.valid(d) and C.status(d):find("Driveway mechanic",1,true))
assert(#C.rows(d,3)==0 and #C.rows(d,7)==0 and not C.buy(d,1,9) and not d.business)
local board=rows(4)
c=d.business.career500
assert(d.business.rep500==0 and c.v==1 and #c.offers==3 and #c.ads==4 and #c.jobs==0)
assert(#board==5 and board[1].action=="Refresh" and board[5].action=="Pass on these")
for i=2,4 do assert(board[i].action=="Accept job" and board[i].lines and board[i].work511.range=="Sandbox" and not table.concat(board[i].lines):find("Parts cost") and not board[i].spec:find("book")) end
local again=rows(4)
for i=1,5 do assert(again[i].name==board[i].name and again[i].spec==board[i].spec) end
assert(#rows(5)==14 and #rows(6)==2)
assert(not C.buy(d,0,4) and not C.buy(d,99,4) and not C.buy(d,1.5,5))
resume()

-- Generators are deterministic, bounded and cover every fault family.
local kinds,faults,honesty={}, {}, {0,0,0}
for n=1,1200 do
 for cap=0,3 do
  local j=C.job(d,n,1,cap)
  assert(j.tier<=cap and j.tier>=cap-1 and #j.fix==1 and j.sev[1]>=72 and j.sev[1]<=96)
  assert(j.fix[1]>=1 and j.fix[1]<=79 and (j.style==4 or j.style==5) and j.hours>0)
  assert(j.extra==0 or (j.extra~=j.fix[1] and j.extraSev>=48 and j.extraKey))
  kinds[j.keys[1]]=true
 end
 local a=C.listing(d,n,1)
 assert(a.ask>=180 and a.ask<=3400 and a.ask%5==0 and (a.style==4 or a.style==5))
 honesty[a.honesty]=honesty[a.honesty]+1
 for _,f in ipairs(a.faults) do faults[f.key]=true;assert(f.cyl>=1 and f.cyl<=8 and f.sev>=30) end
 for k,v in pairs(a) do if type(v)~="table" then assert(C.listing(d,n,1)[k]==v) end end
 local y=C.listing(d,n,2)
 assert(y.honesty==2 and #y.faults>=1 and (y.style==3 or y.style==4))
end
for _,k in ipairs({"plug","lifter","spring","invalve","exvalve","gasket","chain","bearing","pump","rings","cam","mains","bore"}) do assert(kinds[k],k) end
for _,k in ipairs({"plug","lifter","spring","invalve","exvalve","gasket","chain","bearing","pump","rings","cam"}) do assert(faults[k],k) end
assert(honesty[1]>0 and honesty[2]>0 and honesty[3]>0)
local fleetJob,resto=C.job(d,7,2,2),C.job(d,1,3,3)
assert(fleetJob.who=="County Road Dept" and fleetJob.style==4 and fleetJob.tier<=2)
assert(#resto.fix==3 and resto.extra==0 and resto.tier==2 and resto.who=="Walt Kessler")

-- A misfire job, repaired by hand with a staged plug.
d.business.economy=true
local plugN
for n=1,4000 do
 local j=C.job(d,n,1,0)
 if j.keys[1]=="plug" and j.extra==0 then plugN=n;break end
end
assert(plugN)
local spec=C.job(d,plugN,1,0)
c.offers[1].n,c.offers[1].cap=plugN,0
local slot=spec.fix[1]
local cyl=slot-56
board=rows(4)
assert(board[2].name==spec.who.."   /   "..spec.vehicle)
local quoted=math.floor(((spec.hours+.4)*60+spec.parts*1.25)/5+.5)*5
local cash=d.business.cash
act(4,2,true,"dropped off")
assert(#d.rack==1 and #c.jobs==1 and d.business.cash==cash)
local jr=c.jobs[1]
local _,e=rackIndex(jr.serial)
assert(jr.quote==quoted and jr.paid==true and not e.paid and e.health.damage[slot]>=72)
assert(jr.base[slot]==e.health.damage[slot] and e.projectName:find(spec.who,1,true))
act(4,(action(4,"Bays full")),false,"bay")
assert(B.rows(d,16)[2].action=="Unavailable")
act(4,(action(4,"Deliver")),false,"misses at idle")
withEngine(jr.serial,function()
 sweep()
 act(4,(action(4,"Deliver")),false,"Store #")
 assert(P.buy(d,6))
 local function hand(k)
  if k:match("^plug") then while (A.plugSeat(d,tonumber(k:sub(5))) or 0)>0 do assert(A.sparkAction(d,k,-1)) end end
  local t=H.beforePart(d,k);assert(A.sparkAction(d,k,0));H.afterPart(d,t) end
 hand("wire"..cyl);hand("plug"..cyl)
 assert(d.health.damage[slot]>=72)
 hand("plug"..cyl)
 assert(d.health.damage[slot]==0)
 for i=1,3 do assert(A.sparkAction(d,"plug"..cyl,1)) end
 hand("wire"..cyl)
end)
-- A stale sweep on file is irrelevant to an ordinary customer.
local di,dr=action(4,"Deliver")
local tick=dr.lines[3]:sub(1,3)
assert(dr.lines[6]:find("Complaint repaired",1,true) and dr.lines[6]:sub(1,3)==tick and dr.lines[9]:sub(1,3)==tick)
local rep0=d.business.rep500
cash=d.business.cash
di,dr=action(4,"Deliver")
assert(dr.spec:find("Ready for pickup",1,true))
act(4,di,true,"Delivered")
assert(d.business.cash==cash+jr.quote and d.business.rep500==rep0+5 and #d.rack==0 and #c.jobs==0)
assert(c.done==1 and c.earned==jr.quote and d.business.journal[1].name=="Work order #"..jr.serial)
board=rows(4)
assert(board[#board].action=="Filed" and board[#board].name:find(spec.who,1,true))
resume()

-- Pickup gates: swapped parts, a changed build, fluids and proof.
act(4,(action(4,"Accept job")))
jr=c.jobs[1]
_,e=rackIndex(jr.serial)
local fix=jr.fix[1]
assert(fix>=57 and fix<=72)
e.health.damage[fix]=0
di=action(4,"Deliver")
local other=fix%8==0 and fix-1 or fix+1
local keep=e.health.damage[other]
e.health.damage[other]=jr.base[fix]
local ok,msg=C.buy(d,di,4)
assert(not ok and msg:find("more wear",1,true),msg)
e.health.damage[other]=keep
local cam=e.top.cam
e.top.cam=cam%5+1
ok,msg=C.buy(d,di,4)
assert(not ok and msg:find("Build differs",1,true),msg)
e.top.cam=cam
e.bottom.oil=3
ok,msg=C.buy(d,di,4)
assert(not ok and msg:find("Fill",1,true),msg)
e.bottom.oil=5
e.spark.wires[1]=0
act(4,di,false,"lead")
e.spark.wires[1]=1
-- Returning unrepaired needs a second press and costs reputation.
e.health.damage[fix]=jr.base[fix]
local ri=action(4,"Return unrepaired")
act(4,ri,true,"Press again")
act(4,1,true)
act(4,ri,true,"Press again")
assert(#c.jobs==1)
act(4,ri,true,"Returned")
assert(#c.jobs==0 and #d.rack==0 and d.business.rep500==0)

-- The salvage action rejects a customer engine without touching the order.
d.business.rep500=40
act(4,(action(4,"Accept job")))
jr=c.jobs[1]
cash=d.business.cash
local value=F.products[jr.style].price
ok,msg=F.salvage(d,(rackIndex(jr.serial)))
assert(not ok and msg:find("customer") and d.business.cash==cash and #c.jobs==1 and rackIndex(jr.serial))
-- A legacy save missing a promised engine still reconciles exactly once.
table.remove(d.rack,(rackIndex(jr.serial)))
ok,msg=C.buy(d,1,4)
assert(not ok and msg:find("left the rack",1,true))
assert(#c.jobs==0 and d.business.cash==math.max(0,cash-value) and d.business.rep500==10)
assert(d.business.journal[1].name:find("Lost",1,true) and c.log[1].spec:find("Lost",1,true))
check()

-- Work accepted in sandbox is never paid, even after switching to cash.
d.business.economy=false
act(4,(action(4,"Accept job")))
jr=c.jobs[1]
assert(jr.paid==false)
d.business.economy=true
_,e=rackIndex(jr.serial)
for _,s in ipairs(jr.fix) do e.health.damage[s]=0 end
withEngine(jr.serial,sweep)
local j=C.job(d,jr.n,jr.k,jr.cap)
local gain=({5,8,12,18})[j.tier+1]-((jr.extra>0 and jr.base[jr.extra]>=55) and 4 or 0)
cash,rep0=d.business.cash,d.business.rep500
di,dr=action(4,"Deliver")
assert(dr.spec:find("sandbox",1,true))
act(4,di,true,"no charge")
assert(d.business.cash==cash and d.business.rep500==rep0+gain)
resume()

-- Offers and listings expire. Passing brings new customers.
local seen={}
for _,o in ipairs(c.offers) do seen[o.n]=true end
for _,o in ipairs(c.ads) do seen[o.n]=true end
CLOCK=CLOCK+86400
rows(4)
for _,o in ipairs(c.offers) do assert(not seen[o.n]) end
for _,o in ipairs(c.ads) do assert(not seen[o.n]) end
seen={}
for _,o in ipairs(c.offers) do seen[o.n]=true end
act(4,(action(4,"Pass on these")),true,"New customers")
rows(4)
for _,o in ipairs(c.offers) do assert(not seen[o.n]) end

-- Classifieds: a liar's ad, checked before buying, then flipped.
d.business.cash=20000
local liarN
for n=1,6000 do
 local a=C.listing(d,n,1)
 local f=a.faults[1]
 if a.honesty==3 and a.style==4 and f and (f.key=="gasket" or f.key=="rings" or f.key=="plug" or f.key=="bearing") then liarN=n;break end
end
assert(liarN)
c.ads[1]={n=liarN,t=CLOCK,k=1,step=0}
local ad=rows(5)
local p0=ad[2].price
assert(ad[2].action=="Buy   /   $"..p0 and ad[3].action=="Call the seller" and ad[3].price==nil)
cash=d.business.cash
act(5,3,true)
assert(d.business.cash==cash and rows(5)[2].price==p0 and c.ads[1].step==1)
act(5,3,true)
ad=rows(5)
assert(d.business.cash==cash-25 and c.ads[1].step==2 and ad[2].price<p0 and ad[2].lines[1]:find("will take",1,true))
act(5,3,true)
assert(d.business.cash==cash-85 and c.ads[1].step==3 and rows(5)[3].action=="No more checks")
act(5,3,false,"Nothing more")
local a=C.listing(d,liarN,1)
local price=rows(5)[2].price
cash=d.business.cash
act(5,2,true,"Stored on rack")
local serial=d.rack[#d.rack].serial
local _,bought=rackIndex(serial)
assert(d.business.cash==cash-price and bought.paid==true and bought.yardPrice==price)
assert(bought.yardCondition==H.condition(bought) and bought.health.damage[a.faults[1].key=="plug" and 56+a.faults[1].cyl
 or a.faults[1].key=="bearing" and 24+a.faults[1].cyl or a.faults[1].key=="rings" and a.faults[1].cyl
 or (a.faults[1].cyl<=4 and 78 or 79)]>=a.faults[1].sev)
assert(c.ads[1].n~=liarN)
local si,sr=action(5,"Sell privately")
assert(sr.spec:find("stand sweep",1,true))
act(5,si,false,"stand sweep")
withEngine(serial,sweep)
si,sr=action(5,"Sell privately")
local untouched=tonumber(sr.spec:match("%$(%d+)"))
assert(untouched<=math.floor(price*.9/5)*5)
_,bought=rackIndex(serial)
for k=1,79 do bought.health.damage[k]=0 end
bought.health.rev=bought.health.rev+1
bought.bottom.wear=0
act(5,si,false,"stand sweep")
withEngine(serial,sweep)
si,sr=action(5,"Sell privately")
local sale=tonumber(sr.spec:match("%$(%d+)"))
assert(sale>untouched)
cash=d.business.cash
local flips=d.business.contracts and d.business.contracts.flips or 0
rep0=d.business.rep500
act(5,si,true,"Press again")
assert(d.business.cash==cash and rackIndex(serial))
act(5,si,true,"Sold")
assert(d.business.cash==cash+sale and c.sold==1 and not rackIndex(serial))
if sale>price then assert(d.business.contracts.flips==flips+1 and d.business.rep500==rep0+3) end
resume()
-- Looking costs nothing in sandbox.
d.business.economy=false
c.ads[2].step=1
cash=d.business.cash
assert(rows(5)[5].action=="Drive out and look")
act(5,5,true)
assert(d.business.cash==cash and c.ads[2].step==2)
d.business.economy=true

-- Mail follows reputation and opens new work.
local m=rows(6)
assert(#m==2 and m[2].action=="Mark read")
act(6,2,true,"filed")
assert(c.mail.welcome==1 and rows(6)[2].action=="Filed")
d.business.rep500=80
assert(#rows(6)==6 and C.status(d):find("4 new letters",1,true))
local function letter(from) return (find(6,function(r) return r.name==from end)) end
act(6,letter("Dale's Salvage"),true,"Yard pulls")
act(6,letter("Dale's Salvage"),false,"Already")
act(6,letter("Barstow Owners Club"),true)
assert(C.invited(d,"cruise") and not C.invited(d,"bracket"))
act(6,letter("County Road Department"),true)
act(6,letter("Pruett family"),true)
rows(5)
local kinds={}
for _,o in ipairs(c.ads) do kinds[o.k]=(kinds[o.k] or 0)+1 end
assert(kinds[1]==4 and kinds[2]==1 and kinds[3]==1 and c.ads[1].k==3)
for j,o in ipairs(c.ads) do
 if o.k==2 then
  o.step=2
  assert(rows(5)[2*j+1].action=="No more checks")
  act(5,2*j+1,false,"Nothing more")
 end
end
local estate=C.listing(d,1,3)
assert(estate.style==5 and #estate.faults==2)
act(5,2,true,"Stored on rack")
assert(c.mail.estate==3 and d.rack[#d.rack].bottom.crankId==4)
rows(5)
for _,o in ipairs(c.ads) do assert(o.k~=3) end
local fi=find(4,function(r) return r.spec:find("County fleet",1,true) end)
assert(fi)
local fo
for _,o in ipairs(c.offers) do if o.k==2 then fo=o end end
local fj=C.job(d,fo.n,2,fo.cap)
act(4,fi,true)
local fleet=c.jobs[#c.jobs]
assert(fleet.k==2 and fleet.quote==math.floor(((fj.hours+.4)*(80*1.2)+fj.parts*1.25)/5+.5)*5)

-- Heavy work and the restoration open up at higher levels.
d.business.rep500=320
rows(6)
act(6,letter("Valley Machine & Balancing"),true)
act(6,letter("Alder Dragway"),true)
act(6,letter("Walt Kessler"),true)
rows(4)
assert(c.offers[1].k==3)
assert(action(4,"Check calls"))
CLOCK=CLOCK+121
act(4,(action(4,"Pass on these")),true)
rows(4)
for _,o in ipairs(c.offers) do if o.k==1 then assert(o.cap==3) end end
assert(c.offers[1].k==3)
act(4,(find(4,function(r) return r.spec:find("Restoration",1,true) end)),true)
local walt=c.jobs[#c.jobs]
assert(c.mail.resto==3 and walt.k==3 and #walt.fix==3 and walt.quote==math.floor((13.9*105+129*1.25+450)/5+.5)*5)
rows(4)
for _,o in ipairs(c.offers) do assert(o.k~=3) end

-- The magazine wants a real 300 hp sheet.
d.business.rep500=600
rows(6)
act(6,letter("Hot Rod Garage magazine"),false,"300")
table.insert(d.business.runs,1,{name="Show build",spec="310 hp",tip="Calculated crank output",action="Refresh",serial=d.serial,
 plot={peakHP=310,peakNm=430,points={{rpm=5000,nm=430,hp=310}}}})
while #d.business.runs>8 do table.remove(d.business.runs) end
cash=d.business.cash
act(6,letter("Hot Rod Garage magazine"),true,"Feature booked")
assert(d.business.cash==cash+750 and c.mail.feature==3 and C.status(d):find("Featured",1,true))
act(6,letter("Hot Rod Garage magazine"),false,"Already")
rep0=d.business.rep500
assert(C.award(d,10,"Won the Saturday bracket final"))
assert(d.business.rep500==rep0+10 and d.business.journal[1].tip=="Won the Saturday bracket final" and C.level(d)==5)
assert(not C.award(d,1.5) and not C.award(d,5000))
resume()

-- Corrupt career records are rejected.
local function bad(fn) local x=reload_save(d);fn(x.business.career500,x.business);assert(not C.valid(x)) end
bad(function(_,b) b.rep500=-1 end)
bad(function(_,b) b.rep500=2.5 end)
bad(function(s) s.v=2 end)
bad(function(s) s.next=0 end)
bad(function(s) s.done=-1 end)
bad(function(s) s.mail.bogus=2 end)
bad(function(s) s.mail.welcome=4 end)
bad(function(s) s.offers[1].k=9 end)
bad(function(s) s.ads[1].step=7 end)
bad(function(s) s.ads[#s.ads+2]={n=1,t=1,k=1,step=0} end)
bad(function(s) s.log[1].name=5 end)
bad(function(s) s.jobs[1].base[3]=101 end)
bad(function(s) s.jobs[1].base[80]=1 end)
bad(function(s) s.jobs[1].paid=1 end)
bad(function(s) s.jobs[1].fix={} end)
bad(function(s) s.jobs[1].cfg.ind=nil end)
bad(function(s) s.jobs[2].serial=s.jobs[1].serial end)
bad(function(s) s.jobs[4]=s.jobs[1] end)
local x=reload_save(d)
x.business.career500=nil
assert(C.valid(x))
x.business=nil
assert(C.valid(x) and C.status(x):find("Driveway",1,true))
print("PASS career 0.5.0: physical plug repair, pickup gates, liability, sandbox pay, expiry, classifieds, flips, mail and saves")
""")

# A reproducible customer case. Replay on the projected stand, including
# returning unfinished work, keeping the follow-up open and saving mid-job.
for module in ("stand1000", "phase260"):
    vm.globals()["shadetree_" + module] = vm.execute(
        (source / (module + ".lua")).read_text(encoding="utf8"))
vm.execute("""
local A,C,H,K,P,D=shadetree_assembly,shadetree_career500,shadetree_health,shadetree_stand1000,shadetree_parts,shadetree_dyno
local function row(d,action,name)
 for i,r in ipairs(C.rows(d,4)) do
  if r.action==action and (not name or r.name:find(name,1,true)) then return i,r end
 end
end
local function customer(fleet)
 local d=A.new()
 C.rows(d,4)
 local b=d.business
 b.economy,b.rep500=true,25
 local c=b.career500
 c.seed=6245616
 c.offers[1].n,c.offers[1].cap=9,1
 if fleet then b.rep500=120;c.mail.fleet=2 end
 local n,r=row(d,"Accept job",fleet and "County" or "Ana Ruiz")
 assert(n and (not fleet or r.lines[5]:find("stand sweep")))
 assert(C.buy(d,n,4))
 assert(C.valid(d) and K.selected(d))
 return reload_save(d)
end
local d=customer()
local b=d.business
local x=K.project(d)
local jr=C.bench290(x)
assert(jr.fix[1]==35 and jr.extra==67 and jr.quote==375 and jr.bonus==230)
local z=H.diagnostic(x,3)
assert(z.source=="Carburetor" and z.percent>40)
local g=C.guide290(x)
assert(g.objective:find("carb") and g.objective:find("tick") and not g.focus)
assert(not g.tip:find("intake") and not g.tip:find("lifter"))
x.business.mode=3
assert(not C.guide290(x).tip:find("leak"))
x.business.mode=1
-- Condition fixtures isolate payment rules from the separate teardown tests.
x.health.damage[35]=29
assert(K.commit(d,x) and row(d,"Work on engine","Ana"))
x.health.damage[35]=28
assert(K.commit(d,x) and row(d,"Work on engine","Follow-up"))
local i,r=row(d,"Deliver","Ana")
assert(i and r.tip:find("tick") and not r.tip:find("$230",1,true) and r.tip:find("4 rep"))
local skipped=reload_save(d)
assert(C.buy(skipped,i,4))
assert(skipped.business.cash==b.cash+jr.quote and skipped.business.rep500==b.rep500+8-4)
x.health.damage[67]=0
assert(C.guide290(x).objective:find("Laptop%s*/%s*Work%s*/%s*Deliver"))
x.top.skew230={1,0}
assert(C.guide290(x).objective:find("head torque"))
x.top.skew230=nil
x.service.torque[1]=2
assert(K.commit(d,x) and not row(d,"Deliver","Ana"))
x.service.torque[1]=3
assert(K.commit(d,x) and not row(d,"Work on engine","Follow-up"))
local old=P.releaseCustomer
local cash,rep=b.cash,b.rep500
local calls=0
P.releaseCustomer=function(root,e)
 calls=calls+1
 assert(root==d and root.rack[1]==e and K.selected(d)==e.serial)
 if calls==1 then return false,"Hold pickup" end
 return old(root,e)
end
i=row(d,"Deliver","Ana")
local ok,msg=C.buy(d,i,4)
assert(not ok and msg=="Hold pickup" and b.cash==cash and b.rep500==rep and #d.rack==1)
assert(C.buy(d,i,4) and calls==2)
assert(b.cash==cash+jr.quote+jr.bonus and b.rep500==rep+8+3 and #d.rack==0 and #b.runs==0)
assert(not row(d,"Deliver","Ana"))
d=customer()
i=row(d,"Return unrepaired")
assert(C.buy(d,i,4) and calls==2)
assert(C.buy(d,i,4) and calls==3 and #d.rack==0)
P.releaseCustomer=old
-- County contracts still require a matching sheet, not merely any saved run.
d=customer(true)
x=K.project(d)
jr=C.bench290(x)
for _,s in ipairs(jr.fix) do x.health.damage[s]=0 end
if jr.extra>0 then x.health.damage[jr.extra]=0 end
assert(K.commit(d,x) and not row(d,"Deliver","County"))
assert(C.guide290(x).objective:find("Stand sweep"))
local curve=assert(D.pull(x))
local p={d=x,source=curve.points,run={points={},peakHP=0,peakNm=0},time=0}
repeat until shadetree_business.step(p,.23)=="save"
local point=x.business.runs[1].plot.points[1]
point.nm=point.nm+1
assert(not row(d,"Deliver","County"))
point.nm=point.nm-1
assert(C.buy(d,row(d,"Deliver","County"),4))
print("PASS Ana feedback, optional repair, used parts, handback, release veto, fleet proof")
""")
