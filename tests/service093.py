"""0.93 saved ticket migration, believable measurements, proof and customer careers."""
from pathlib import Path
src = Path('tests/engineBay090.py').read_text(encoding='utf8')
exec(src.split('\nvm.execute(fixture.split')[0])
setup = fixture.split('vm.execute("""')[1].split('-- Empty bay')[0] + src.split('\nvm.execute(fixture.split')[1].split('+"""')[1].split('b.cash=0')[0]
setup += """
local function fit(k,kind,w,owner)
 local v=F.record(d,shadetree_bay1000.item120(kind,"Shop stock"),kind,nil,w or 0,owner)
 local e=j.engine090 or {off={},installed={},replaced={},turns={},coolant=100}
 e.installed[k]=v
 j.engine090=e
 refresh()
 return v
end
b.cash=3000
"""
for template in (13,28):
    vm.globals().template=template
    vm.execute(setup+"""
job(template)
local k=template==13 and "pumpBelt" or "belt"
local note=act(k):lower()
assert(not note:match("charg") and not note:match("slip") and not note:match("slow"))
fit(k,k)
assert(S.job.test and not S.job.recheck)
local drive=B.engine090.drive
local seen={}
B.engine090.drive=function(view,rpm,load,t)
 assert(rpm==720 and load==.85)
 seen[t]=true
 return {fan=t==2 and .83 or 1,alt=t==2 and .64 or 1,volts=t==2 and 12.65 or 14.2}
end
local ok,msg=B.verify30(d,j.n,720)
assert(not ok and not j.proof and not B.buy(d,2,1))
assert(msg:match(template==13 and "Fan" or "Charge"))
assert(seen[0] and seen[1] and seen[2])
B.engine090.drive=drive
verify()
print("PASS",k,"loaded proof refused last-sample drop and no unrelated radiator test")
""")
for legacy in ("untouched","ordered","fitted","apart","inbox"):
    vm.globals().legacy=legacy
    vm.execute(setup+"""
job(13)
j.drive093=nil
if legacy=="ordered" then
 stock("belt","auxBelt",0)
 bag.items[place()].part090.refund=28
elseif legacy=="fitted" then fit("belt","belt")
elseif legacy=="apart" then
 j.engine090={off={belt=true},installed={},replaced={},turns={},coolant=100}
elseif legacy=="inbox" then
 d.delivery170={orders={{pieces={{item={part090={kind="belt",refund=28}}}}}}}
end
reload()
if legacy=="untouched" then
 assert(j.drive093=="split" and S.job.faults[1].id=="pumpBelt")
 fit("belt","belt")
 assert(not S.job.test and not B.verify30(d,j.n,720) and not B.buy(d,2,1))
 fit("pumpBelt","pumpBelt")
 assert(S.job.test and not S.job.recheck)
else
 assert(j.drive093=="outer" and S.job.faults[1].id=="belt")
 if legacy=="apart" then j.engine090.off.belt=nil end
 if legacy~="fitted" then fit("belt","belt") end
end
assert(not B.verify30(d,j.n,0) and not j.rpm30 and not j.proof)
assert(not B.buy(d,2,1))
verify()
""")
vm.execute(setup+"""
job(4)
local meter={tool="coolGauge",engine092=d,serial092=d.serial,customer092=j.n,bayPeak092=12}
S.diagnosis=meter
assert(B.note093(S,"radiator") and not S.job.test)
fit("radiator","radiator")
turn("bayRadL",-1);turn("bayRadL",1)
assert(S.job.recheck=="radiator")
meter.customer092=j.n+1
assert(not B.note093(S,"radiator"))
meter.customer092=j.n;meter.bayPeak092=6
assert(not B.note093(S,"radiator"))
meter.bayPeak092=12
assert(B.note093(S,"radiator") and not S.job.recheck and S.job.test and not S.job.ready)
S.diagnosis=nil
verify()
job(28)
assert(not S.job.advice:lower():find("belt") and not S.job.advice:lower():find("alternator"))
local note=act("bayAlt"):lower()
assert(not note:find("charg") and not note:find("slip"))
assert(select(3,B.touch30(d,"bayStart",0,nil,S))=="diagnose")
S.bayTest30={diagnose=true}
assert(select(2,B.prompt30(S.job,"bayStart",S)):match("Stop engine"))
S.bayTest30=nil
fit("pumpBelt","pumpBelt")
assert(not S.job.test)
fit("belt","belt")
verify()
job(2)
fit("pumpBelt","pumpBelt")
fit("battery","battery")
assert(not S.job.test)
fit("belt","belt")
for k,mutate in pairs({
 battery=function(e)e.turns.bayMinus=0 end,
 bayMinus=function(e)e.turns.bayMinus=1 end,
 radiator=function(e)e.turns.bayDrain=0;e.coolant=0 end,
 bayAlt=function(e)e.off.belt=true;e.installed.belt=nil end,
 bayUnion=function(e)e.turns.bayUnion=0 end
}) do
 local clean=reload_save(j.engine090)
 mutate(j.engine090)
 act(k,0,true)
 assert(not next(j.state) and not j.last and not j.proof)
 j.engine090=clean;refresh()
end
verify()
job(11)
assert(select(3,B.touch30(d,"bayStart",0,nil,S))=="stall")
act("bayCleaner",0,true)
assert(not j.last and not j.proof)
print("PASS split belt migration, wrong belt, open circuits, starter, pressure and idle proofs")
""")

# Use the laptop row action for all permission and settlement changes.
for owner in (1,2):
    vm.globals().owner=owner
    vm.execute(setup+"""
local function choose(action)
 for i,row in ipairs(B.rows(d,1)) do
  if row.action==action then return B.buy(d,i,1) end
 end
 return false,"no such row "..action
end
local function book(n)
 B.rows(d,1)
 c=b.service600
 c.offers={{n=c.offers[1].n,t=os.time(),cust=owner,tpl=n}}
 assert(B.buy(d,2,1))
 refresh()
end
book(6)
assert(S.job and not c.job.trailer093)
local first,id=S.job.odometer093,S.job.id093
act("battery")
local cell=fit("battery","battery",4)
cell.part090.invoice090=118
local serial=cell.part090.serial
verify()
reload()
assert(B.valid(d))
local seen={[serial]=true}
assert(not B.validSeats093(c,seen))
book(4)
local v=j.engine090.installed.battery.part090
assert(S.job.id093==id and S.job.odometer093>first and v.serial==serial)
assert(v.owner==j.n and v.wear>4 and not v.invoice090)
assert(not choose("Request approval"))
act("bayFan1")
assert(choose("Request approval"))
assert(j.approved093==(owner==1))
assert(not choose("Request approval"))
local before=b.cash
local quote=j.quote+j.tip+15
local extra=j.extra
local rad=fit("radiator","radiator")
rad.part090.invoice090=189
if j.approved093 then
 assert(not S.job.test and not B.verify30(d,j.n,720))
 local drive=fit("pumpBelt","pumpBelt")
 drive.part090.invoice090=28
 quote=quote+j.extra
end
act("radiator")
reload()
assert(not B.buy(d,2,1))
verify()
assert(b.cash==before+quote,tostring(b.cash-before).."/"..quote)
local a=b.service600.cars093["c"..owner]
assert(a.engine090.installed.battery.part090.serial==serial)
assert(#a.history==2 and c.repeats==1)
if owner==2 then
 assert(c.offers[1].tpl==27)
 assert(choose("Pass on these"))
 assert(c.offers[1].tpl==27)
 local lastRep=b.rep500
 book(27)
 assert(j.quote<=extra and j.tip==0)
 local old=b.cash
 local drive=fit("pumpBelt","pumpBelt")
 drive.part090.invoice090=28
 assert(not S.job.recheck)
 verify()
 assert(c.repeats==1 and b.cash==old+extra and b.rep500==lastRep)
end
book(2)
assert(j.engine090.installed.battery.part090.serial==serial)
assert(j.engine090.installed.battery.part090.wear>=90 and not S.job.ready)
turn("bayMinus",-1)
assert(choose("Arrange collection"))
assert(c.job)
assert(choose("Arrange collection"))
assert(B.valid(d) and not B.current(d))
reload()
book(11)
assert(B.valid(d) and not S.job.test)
print("PASS customer "..owner.." previous seats, mileage, budget, paid invoice, declined callback and cancellation")
""")

vm.execute(setup+"""
local function fee()
 for i,row in ipairs(B.rows(d,1)) do if row.name=="Diagnostic fee" then return B.buy(d,i,1) end end
 return false
end
job(11)
c.advance090=250
b.cash=0
assert(not fee())
act("battery")
assert(not fee())
act("bayMinus")
assert(fee())
local was=b.cash
assert(was==30 and c.earned==30 and not fee())
reload()
assert(not fee())
local v=fit("bayGround","ground")
v.part090.invoice090=9
b.cash=b.cash-9
local owed=j.quote+j.tip+15
verify()
assert(c.earned==owed and b.cash==50 and b.cash+9+250-c.advance090==owed)
print("PASS empty cash plus full advance, $30 inspection credited once, $50 working float")
""")


vm.execute(setup+"""
local C=shadetree_metering900.rebuild065
local customer=dofile("mod/lua/common/stgCustomer093.lua")
local name="carb"
local body=C.customer(17)
local h=body.carb
h.bowl1,h.jets1,h.mate1=0,0,0
assert(C.receipts093(h)==0)
local source={engine090={installed={},body=h}}
assert(B.engine090.allowance(source,"carb",36)==0)
assert(C.buy(d,1) and C.buy(d,6))
local cart=d.delivery170.orders
local cost=0
for _,p in ipairs(cart[1].pieces) do
 assert(C.validItem(p.item))
 cost=cost+p.item.cb065.paid093
end
assert(cost==38 and b.cash==3000-38-8)
local V={data={bayTicket090=17,bay1000=bag,carb065=body,loc={carb=0},serial=17},bench=S.bench}
h.bowl1,h.jets1,h.mate1=false,false,false
for i,p in ipairs(cart[2].pieces) do
 local k=shadetree_bay1000.key170(bag)
 V.grip10,bag.items[k]=k,p.item
 assert(C.use(V,{i=1,kind="jets",j=i},0,p.item))
 assert(C.receipts093(h)==4*i)
end
assert(B.engine090.allowance(source,name,36)==8/36)
assert(C.use(V,{i=1,kind="jets",j=1},0))
assert(C.receipts093(h)==4)
local part=bag.items[V.grip10]
assert(C.validItem(part) and part.cb065.paid093==4)
assert(C.use(V,{i=1,kind="jets",j=1},0,part))
assert(C.receipts093(reload_save(h))==8)
local arch={seed=71,cars093={c1={history={},miles=9}}}
source.n,source.cust,source.tpl,source.engine090.replaced=17,1,10,{}
customer.finish(arch,source,{need={name}},58,nil,{carb={part="Carb"}})
assert(not h.shop090_jets1 and C.receipts093(h)==0)
assert(C.use(V,{i=1,kind="jets",j=1},0))
assert(bag.items[V.grip10].cb065.owner090==17)
print("PASS $38 kit receipts and $8 jets across remove, refit, hand-back and extraction")
""")
