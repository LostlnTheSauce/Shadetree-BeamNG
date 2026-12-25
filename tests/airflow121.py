"""Independent 0.12.1 flow regression against matched engine-dyno sweeps.

Run in the Shadetree project directory with Python, Lupa and Lua 5.1.
The fixture uses an in-memory garage with inspection off. All catalog
perturbations are local to this VM. No game files or user saves are written.
"""
from pathlib import Path

# Reuse the physical 4V -> EFI install, inspection-off ray checks, wizard and
# save/load, stopping before the existing EFI test deliberately mistunes it.
source = Path("tests/efi120.py").read_text(encoding="utf-8-sig")
fixture, marker, _ = source.partition("local practice=reload_save(d)")
assert marker, "EFI setup fixture changed"
exec(fixture + '""")')
vm.globals().shadetree_street120 = vm.execute(
    Path("mod/lua/ge/extensions/shadetree/street120.lua").read_text(encoding="utf-8-sig")
)

vm.execute("""
local fmt, abs = string.format, math.abs
local ECU = require("stgEfi120")
local function close(x,y,t,label)
 assert(abs(x-y)<=t,fmt("%s got %.9g, expected %.9g +/- %.2g", label,x,y,t))
end

-- Match the EFI fixture with cleaner removed. Use a complete 4V catalog
-- record so the supplied 650 carb exercises the induction catalog, too.
local carb = A.new()
carb.loc.iron,carb.loc.dual,carb.loc.carb,carb.loc.quad=8,0,9,0
for _,k in ipairs({"nut","lid","filter","base"}) do carb.loc[k]=d.loc[k] end
carb.wing=d.wing
carb.tune,carb.catalog900=T.new(),C.new()
assert(A.valid(carb))
local function engine(src,build)
 local v=reload_save(src)
 v.top.cam=build[2]
 v.top.head={build[3],build[3]}
 if build[4] then v.bottom=shadetree_bottom.new(build[4]) end
 -- Keep knock and spark out of the comparison.
 v.tune.fuel=3
 if E.installed(v) then
  assert(E.adjust(v,"setup"))
  -- Converge the actual ECU's full-load learning without assuming a
  -- hardcoded trim. Test fixture uses the same hot learner as the car.
  local e=ECU.decode(assert(loadstring("return "..E.packet(v)))())
  for i=1,2000 do ECU.step(e,4200,1,true,true,1/30) end
  assert(e.learning and e.zone==3)
  v.catalog900.efi.trims[3]=e.trims[3]
 end
 assert(A.valid(v))
 local report=T.report(v)
 close(report.lambda,.875,.00001,"matched full-load lambda")
 close(report.advance,34,.00001,"matched timing")
 close(report.knock,0,.00001,"matched knock margin")
 return v
end

local pulls=0
local function dyno(v)
 local r=assert(D.pull(v))
 assert(#r.points==17 and #r.sweep.points>17)
 assert(r.sweep.physics==D.physics(v))
 for _,q in ipairs(r.sweep.points) do
  assert(q.nm>=0 and q.nm<1e4 and q.rpm<r.sweep.limit and q.rpm<=r.sweep.safeRPM)
  close(q.nm*q.rpm/7120.91,q.hp,.00001,"torque to hp")
 end
 pulls=pulls+1
 return r
end
local function at(r,rpm)
 for _,q in ipairs(r.sweep.points) do if q.rpm==rpm then return q.hp end end
 error("Missing point at "..rpm)
end

local rating=C.efi[4]
assert(rating==800)
local builds={
 {"353 stock 4V",1,1},
 {"353 Street 268",3,1},
 {"353 cam and heads",3,2},
 {"383 cam and heads",3,2,"383"}
}
local first,last
for _,build in ipairs(builds) do
 local c,e=engine(carb,build),engine(d,build)
 local r=dyno(c)
 local learned=dyno(e)
 assert(learned.calibration.efi.rpm==5000,"sweep overwrote ECU readout")
 C.efi[4]=650
 local matched=dyno(e)
 C.efi[4]=rating
 local comparison=fmt("%-20s 650 carb %7.3f   650 EFI %7.3f   800 EFI %7.3f   gain %+.3f",
   build[1],r.sweep.peakHP,matched.sweep.peakHP,learned.sweep.peakHP,learned.sweep.peakHP-r.sweep.peakHP)
 print(comparison)
 close(matched.peakHP,r.peakHP,.001,"matched 650 CFM, peak hp")
 close(matched.sweep.peakHP,r.sweep.peakHP,.001,"matched 650 CFM through limiter, peak hp")
 close(at(matched,4500),at(r,4500),.001,"matched 650 CFM, 4,500 rpm")
 -- A high-RPM injector limit must not be interpolated down to a
 -- normal engine speed while the EFI is still within its fuel budget.
 for i,q in ipairs(matched.sweep.points) do
  if q.rpm<=6250 then
   assert(q.hp>=r.sweep.points[i].hp-.001,fmt("EFI penalty at equal flow at %d",q.rpm))
  end
 end
 assert(learned.sweep.peakHP>matched.sweep.peakHP,"800 EFI loses to smaller matched EFI: "..comparison)
 assert(learned.sweep.peakHP<matched.sweep.peakHP*1.04,"implausible 650 to 800 jump: "..comparison)
 for _,rpm in ipairs({1750,3000,4500,5000,5500}) do
  assert(at(learned,rpm)>=at(matched,rpm)-.001,fmt("larger EFI lost torque at %d",rpm))
 end
 local gain=at(learned,5000)-at(matched,5000)
 first=first or gain
 last=gain
end
assert(last>first,"extra throttle capacity should help more on a higher-demand build")

-- Verify smooth response on the installed carburetors as well as an
-- isolated EFI capacity sweep, where there is no mechanical booster.
local hot=engine(d,builds[4])
local mild=engine(d,builds[1])
local nominal=dyno(mild)
local function flow(engine,rpm)
 local p=T.report(engine)
 local f=T.airflow(p,rpm)
 for _,k in ipairs({"demand","cfm","drop","ratio","ratedDrop","signal"}) do
  assert(type(f[k])=="number" and abs(f[k])<1e5,"invalid "..k)
 end
 assert(f.drop>=0 and f.demand>=0 and f.cfm>=0 and f.ratio>0)
 assert(f.signal<=0 and (not p.efi or f.signal==0),"EFI inherits a carb signal adjustment")
 close(f.ratedDrop,p.quad and 1.5 or 3,.00001,"rating depression in inches Hg")
 -- Check the pressure and mass balances independently of how the
 -- production solver obtains its equilibrium (quadratic or iterative).
 close(f.drop,f.ratedDrop*(f.cfm/p.capacity)^2,.00001,"restriction loss")
 close(f.cfm,f.demand*(1-f.drop/29.92),.00001,"pressure-adjusted CFM")
 assert(f.drop<29.92 and f.cfm<=f.demand)
 return f
end
local previous
for _,size in ipairs({400,500,570,600,650,750,800,950,1200}) do
 C.efi[4]=size
 local low=flow(hot,2000)
 local high=flow(hot,5000)
 local result=dyno(hot)
 assert(high.demand>low.demand and high.drop>2*low.drop)
 if size==400 then assert(high.cfm>size,"rated CFM treated as a hard ceiling") end
 if size==650 then
  close(low.ratio,1,.00001,"650 correction at 2000")
  close(high.ratio,1,.00001,"650 correction at 5000")
 end
 if previous then
  assert(high.drop<previous.drop,"larger body no longer relieves pressure drop")
  assert(high.ratio>previous.ratio,"pressure ratio inverted or clipped")
  assert(at(result,5000)>previous.hp,"full-load output did not respond to larger EFI")
 end
 previous={drop=high.drop,ratio=high.ratio,hp=at(result,5000)}
end
C.efi[4]=rating
local small=reload_save(carb)
small.catalog900.carb,small.catalog900.stageCarb=8,8
small.catalog900.owned.c8=true
assert(A.valid(small))
local large=reload_save(carb)
large.catalog900.carb,large.catalog900.stageCarb=7,7
large.catalog900.owned.c7=true
assert(A.valid(large))
assert(flow(large,2000).signal<0,"oversized carb lost its low-speed signal penalty")
assert(flow(small,5000).drop>flow(large,5000).drop)
assert(at(dyno(large),2000)<at(dyno(carb),2000),"oversized carb makes free power below its usable band")
-- Preserve factory profiles and avoid charging the Roots inlet loss twice.
local two=A.new()
close(flow(two,4500).ratio,1,.00001,"stock two barrel")
local boosted=reload_save(mild)
local perf=shadetree_performance
boosted.performance=perf.new()
local roots=perf.newRoots()
boosted.performance.roots=roots
roots.owned.s3=true;roots.staged=3;roots.size=3;roots.base=true;roots.adapter=true
roots.crank=1;roots.upper=3;roots.idler=true;roots.belt=true;roots.tension=3
assert(perf.valid(boosted) and E.canMount(boosted) and not E.fault(boosted))
local boostedAir=T.airflow(T.report(boosted),4500)
assert(boostedAir.boosted and boostedAir.signal==0)
close(boostedAir.ratio,1,.00001,"double-counted blower restriction")
assert(perf.rootEstimate(boosted,4500).psi>0)
assert(perf.rootPacket(boosted)[18]==rating)
-- Metering errors must still cost real power. The delivery limit is
-- distinct from the inlet limit, so changing fuel cannot change airflow.
local fuel=reload_save(mild)
for i=1,20 do assert(E.adjust(fuel,"pressure",-1)) end
assert(T.report(fuel).lambda>1 and dyno(fuel).peakHP<nominal.peakHP)
close(flow(fuel,4500).drop,flow(mild,4500).drop,.00001,"fuel pressure leaked into throttle loss")
local ecu=ECU.decode(assert(loadstring("return "..E.packet(hot)))())
ECU.step(ecu,6000,1,true,true,0)
local psi,duty,lambda=ecu.psi,ecu.duty,ecu.lambda
ECU.step(ecu,6000,1,true,true,0,0,15)
assert(psi==60 and duty<100 and ecu.duty>duty and ecu.differential<psi and ecu.lambda>lambda and not ecu.learning)
close(ecu.psi-15,ecu.differential,.0001,"boost reference")
assert(ecu.pumpLimited)
ECU.step(ecu,7200,1,true,true,0,0,16)
assert(ecu.duty==100 and ecu.pumpLimited and ecu.lambda>lambda and not ecu.learning)
-- Previously selected carb metering stays in the save after an EFI swap.
-- It must not affect lambda, spark or power in electronic mode.
local legacy=reload_save(mild)
legacy.tune.primary=80; legacy.tune.secondary=66
legacy.tune.valve=2.5; legacy.tune.spring900=-1
legacy.owned.quad.jet=1
assert(A.valid(legacy) and T.valid(legacy.tune))
local stale=dyno(legacy)
for i,q in ipairs(stale.sweep.points) do
 close(q.hp,nominal.sweep.points[i].hp,.00001,"legacy jet/spring leaked into EFI at "..q.rpm)
end
close(dyno(reload_save(mild)).sweep.peakHP,nominal.sweep.peakHP,.00001,"EFI reload drift")
print("PASS",pulls,"dyno sweeps, learned EFI, equal flow, restriction, blower, mixture and capacity")
""")

