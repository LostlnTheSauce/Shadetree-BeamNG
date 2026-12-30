"""0.12.0 177 street Roots kit, solver parity for the big cases, wet-kit upgrades and the vehicle nitrous gate."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute('package.path="mod/lua/common/?.lua;"..package.path')
lua.execute(Path('tests/surgery11.py').read_text().split('"""')[3])
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance','diagnosis','finish','installed','stand'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
lua.execute("""
local A,P,R,X=shadetree_assembly,shadetree_performance,require("stgRoots600"),require("power120")
local hood=3
shadetree_coach600={hood=function(d)return hood end}
-- 0.11 solver, verbatim, for sizes 1 and 2. Since 1.9.5 it holds for a mild 353 only (power195.py).
local min,max=math.min,math.max
local function sat(x) return min(1,max(0,x)) end
local function old(a,rpm,throttle,feed,lambda,wear,soak)
 local size=a[14];local drive=rpm*a[15]
 local load=sat((throttle-.24)/.76)*sat((rpm-600)/950)
 local strain=sat((drive-2500)/2600)*load
 local slip=sat((3-a[22])*.15+sat((wear-55)/45)*.62+strain*.12-.11)
 if wear>=100 then slip=1 end
 local rotor=drive*(1-slip)
 local supply=(size==1 and 411 or 436)*rotor/1728
 local demand=rpm*a[16]*a[17]/3456
 local inlet=1/(1+.072*(supply/a[18])^2)
 local seal=.605+.109*sat(rotor/3250)-.06*sat((rotor-5100)/1750)
 local boost=load*min(20,max(0,supply*seal*inlet/max(1,demand)-1)*14.7)
 local eff=max(.42,.63-.009*math.abs(boost-7)-.09*sat((rotor-5200)/1500))
 local pressure=1+boost/14.7
 -- Keep the same two rounding steps as the 0.11.1 release.
 local heat=293.15*(pressure^.286-1)/eff
 local iat=20+.63*heat+soak
 local charge=pressure*293.15/(273.15+iat)
 local mix=max(.55,lambda-.009*a[24]*sat(boost/6)+load*sat((5.1-feed)/3)*.25)
 local required=83.2+5.2*(a[20]-7)+boost*.89+.074*(iat-25)+.63*(a[21]-34)+max(0,mix-.89)*44
 local knock=load*sat((required-a[19])/8)
 local parasitic=(1.8+boost*1.58)*rotor/3500
 local gain=charge-1-parasitic/max(100,235*rpm/4500)
 local ratio=1+gain*(1-.4*knock)-knock*.075-load*sat((mix-.93)*4)*.23
 if wear>=100 then ratio=1-.45*load end
 return {ratio=max(.52,min(1.91,ratio)),psi=boost,iat=iat,beltRate=.00028+strain*(.035+.36*math.abs(3-a[22])^2+slip*2)+max(0,drive-5650)*.0015}
end
for size=1,2 do for _,ratio in ipairs({.727,1.053,1.4}) do for _,rpm in ipairs({900,3000,4500,6000}) do for _,wear in ipairs({0,70,100}) do
 local a={[14]=size,[15]=ratio,[16]=353,[17]=.82,[18]=1300,[19]=93,[20]=7.6,[21]=34,[22]=3,[23]=wear,[24]=2,[25]=0}
 local x,y=R.solve(a,rpm,1,5.5,.875,wear,5),old(a,rpm,1,5.5,.875,wear,5)
 for _,k in ipairs({"ratio","psi","iat","beltRate"}) do assert(x[k]==y[k],k.." changed for size "..size) end
end end end end
print("PASS 6-71 and 8-71 solver unchanged on a mild 353")

-- 177 build on the stand.
local d=A.new()
d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
d.wing=0;d.bolts={0,0,0,0}
d.tune=shadetree_tune.new();d.tune.fuel=3
shadetree_health.new(d)
assert(#P.rows(d)==34 and #X.rows(d)==10)
assert(not X.buy(d,3) and not X.buy(d,4))
assert(X.buy(d,1) and A.valid(d) and P.valid(d))
local b=d.performance.roots
assert(b.staged==3 and b.owned.s3 and b.top3==3)
local function use(k,n)
 local ok,msg=P.use(d,"r6"..k,n or 0)
 assert(ok,msg or k)
 assert(A.valid(d),"invalid after "..k)
end
use("base")
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
use("size");assert(b.size==3)
for _,k in ipairs({"crank","idler","upper","belt","adapter"}) do use(k) end
assert(b.upper==3)
assert(not P.use(d,"r6second",0) and not P.use(d,"r6rail",0))
assert(not P.use(d,"r6scoop",0))
use("idler",1);use("idler",1)
d.loc.quad=-1
assert(A.fit(d,"quad"))
d.loc.ratchet=-1;d.socket=2
for i=1,4 do for j=1,3 do assert(A.turn(d,i,1)) end end
d.loc.ratchet=2
assert(A.connect(d,"vacuum") and A.connect(d,"throttle"))
use("scoop")
assert(not P.use(d,"r6adapter",0))
assert(P.fault(d)==nil,P.fault(d))
assert(shadetree_installed.selection(d).r6Case3)
local street=P.rootEstimate(d,4500)
local low=P.rootEstimate(d,3000)
local top=P.rootEstimate(d,5800)
print("177 street",low.psi,street.psi,top.psi,street.iat)
assert(street.psi>3 and street.psi<7.5 and low.psi>=street.psi and top.overspeed==0)
-- Big case on the same engine for comparison.
local a=P.rootPacket(d);a[14]=1;a[15]=32/44;a[18]=a[18]*2
local big=R.solve(a,4500,1,5.5,.875,0,0)
assert(street.psi<big.psi and street.shaftHP<big.shaftHP,"177 should make less boost and take less drive power")
-- Hot snout and 40T crank pass the rotor rating.
use("idler",-1);use("idler",-1)
use("belt")
assert(X.buy(d,3) and b.top3==4 and P.buy(d,31))
use("upper");use("upper");assert(b.upper==4)
use("crank");use("crank");assert(b.crank==2)
use("belt");use("idler",1);use("idler",1)
assert(A.valid(d))
local hot=P.rootEstimate(d,5800)
assert(hot.overspeed>0 and hot.beltRate>top.beltRate,"overdriven 177 wears belts")
local w=X.warnings(d)
local found=false
for _,x in ipairs(w) do if x[3]=="rotor" and x[4]<6000 then found=true end end
assert(found)
-- Saves: invalid snout ownership and legacy tables.
b.owned.small=nil;assert(not P.valid(d));b.owned.small=true
b.top3=5;assert(not P.valid(d));b.top3=4
b.second=true;assert(not P.valid(d));b.second=false
assert(P.valid(d))
local legacy=P.newRoots();legacy.owned.s1=true
d.performance.roots=legacy;assert(P.valid(d));d.performance.roots=b
print("PASS 177 kit install, boost, overspeed and save checks",hot.psi)

-- Wet kit upgrades.
local n=A.new()
n.service.stage="vehicle"
local p=P.new()
p.kit=true;p.lb=10
for _,k in ipairs({"bottle","plate","blue","red","line","feedT","switch"}) do p[k]=true end
n.performance=p
assert(P.valid(n))
assert(X.packet(n)=="nil")
for i=4,9 do assert(X.buy(n,i)) end
assert(P.valid(n) and p.n120)
local function fit(k) local ok,msg=P.use(n,"n2"..k,0);assert(ok,msg);assert(P.valid(n),"invalid after "..k) end
for _,k in ipairs({"prog","purge","heater","blanket","gauge","safety"}) do fit(k) end
local ok,why=P.use(n,"bottle",0);assert(not ok and why:match("heater"),why)
ok,why=P.use(n,"switch",0);assert(not ok and why:match("progressive"),why)
ok,why=P.use(n,"line",0);assert(not ok and why:match("purge"),why)
p.n120.heater=false;p.n120.on=true;assert(not P.valid(n));p.n120.heater=true;p.n120.on=false
local rev=p.rev
assert(P.use(n,"n2heat",0) and p.n120.on and p.rev==rev)
assert(P.use(n,"n2prog",1) and p.n120.start==5)
assert(P.use(n,"n2ramp",-1) and p.n120.ramp==10)
assert(not P.use(n,"n2button",0))
p.open=true
assert(P.use(n,"n2button",0) and p.lb<10 and p.n120.line==1 and p.n120.purges==1)
-- Heater holds near 88 °F, pressure follows.
p.n120.bottleF=60
local changed=X.update(n,1)
for i=1,600 do if X.update(n,1) then changed=true end end
assert(changed and p.n120.bottleF>85 and p.n120.bottleF<89.5,p.n120.bottleF)
assert(X.pressure(70)==745 and X.pressure(88)>900 and X.pressure(88)<965)
local pk=assert(loadstring("return "..X.packet(n)))()
assert(pk:match("^%d+,1,5,10,1,1,%d+$"),pk)
-- Vehicle gate: progressive start, vapor, safety trip and latch.
local v=X.configure(nil,pk)
assert(v and v.prog and v.safety and v.psi>900)
local s={reason=8,psi=900,lb=10,held=true,lambda=.87,knock=0}
local gn,gf,r=X.nitrous(v,s,.05,4500,1,0)
assert(r==8 and gf<.6 and gn<=gf)
for i=1,40 do gn,gf,r=X.nitrous(v,s,.05,4500,1,0) end
assert(gf==1 and gn>.99)
s.lambda=1.01
gn,gf,r=X.nitrous(v,s,.05,4500,1,0);assert(r==11)
s.lambda=.87
gn,gf,r=X.nitrous(v,s,.05,4500,1,0);assert(r==11,"trip latches until lift")
gn,gf,r=X.nitrous(v,s,.05,4500,.3,0);s.reason=8
gn,gf,r=X.nitrous(v,s,.05,4500,1,20);assert(r==12)
-- Purge counter on resend draws from the vehicle bottle.
local again=pk:gsub("^(%d+,%d+,%d+,%d+,)1","%12")
v=X.configure(v,again);s.reason=5;X.nitrous(v,s,.05,4500,1,0)
assert(math.abs(s.lb-9.96)<1e-9 and v.line>.99)
assert(P.reasons[11]=="Safety: lean" and P.receive(n,p.rev..",99000,900,0,875,0,0,11,0"))
assert(P.status(n).reason=="Safety: lean")
-- Carry provision.
fit("blanket")
local took,item=X.take(n,"blanket");assert(took and item.model=="p12blanket" and P.valid(n))
assert(not P.use(n,"n2blanket",0))
assert(X.fitHeld(n,"blanket") and p.n120.blanket and P.valid(n))
-- Legacy wet kit stays at the 900 psi calibration.
local old=A.new();old.service.stage="vehicle";old.performance=P.new();old.performance.kit=true
assert(P.valid(old) and X.packet(old)=="nil" and X.configure(nil,nil)==nil)
print("PASS wet kit heater, purge, progressive, safety, carry and legacy packet")
""")
