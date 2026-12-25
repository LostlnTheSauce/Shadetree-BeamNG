"""0.8.6 naturally aspirated combinations. Catalog rotating kits, cams and heads are bought, assembled on the
stand, reloaded, given the starting calibration and pulled on the GE dyno with vehicle VM parity. Sweeps cover
cam, induction, stroke, compression, head airflow and cam timing. Engineering identities are hard asserts.
Plausibility findings print as KNOWN lines; set STRICT806=1 to fail on them. NOTE lines are caveats only.
Quarter mile figures are Hale rule-of-thumb estimates from dyno peak hp at an assumed weight (STG_WEIGHT lb,
default 3550). They are not Alder results. Run from the project root."""
import json,os
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute(Path("tests/handling13.py").read_text().split('"""')[3])
for k in ('top','bottom','shop','assembly','fleet','dyno','engineering','business','health','tune','performance','motor700','shortblock'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.globals().stgPerformance=vm.execute(Path('mod/lua/vehicle/extensions/stgPerformance.lua').read_text(encoding='utf-8-sig'))
vm.globals().WEIGHT=float(os.environ.get("STG_WEIGHT","3550"))
vm.execute("""
local A,B,M,E,T,D,P=shadetree_assembly,shadetree_bottom,shadetree_motor700,shadetree_engineering,shadetree_tune,shadetree_dyno,stgPerformance
local fmt=string.format
known,notes={},{}
local function probe(ok,msg) if not ok then known[#known+1]=msg end end
local function note(msg) notes[#notes+1]=msg end
local function close(x,y,tol) assert(math.abs(x-y)<(tol or .00001),x.." vs "..y) end
local e={torqueCurve={}}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do e.torqueCurve[750+i*250]=x end
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
local function run(d)
 local r=assert(D.pull(d))
 local _,id,factor=A.effect(d)
 local t=d.top
 local packet=assert(loadstring("return {"..T.packet(d).."}"))()
 assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,r.stroke,packet))
 for _,p in ipairs(r.points) do close(p.rpm>=r.calibration.limit and 0 or e.torqueCurve[p.rpm],p.nm) end
 close(P.tuning().limit,r.calibration.limit)
 return r
end
local blank=A.new()
local KIT,CAM,HEAD={},{},{}
for i,r in ipairs(M.rows(blank,3)) do KIT[i]=r.name end
for i,r in ipairs(M.rows(blank,1)) do CAM[i]=r.name end
for i,r in ipairs(M.rows(blank,2)) do HEAD[i]=r.name end
local INLET={stock="Factory 2V",street="Street 2V",quad="650 4V"}

-- Same stand procedure as tests/motor700.py, with the induction and chain tooth chosen.
local function assemble(j,cam,head,inlet,offset)
 local d=A.new()
 local t=d.top
 local s=d.service
 assert(M.buy(d,j,3))
 assert(M.buy(d,cam,1))
 local camSku=t.selected
 assert(M.buy(d,head,2))
 local headSku=t.selected
 local parts=d.bottom
 d.bottom=B.new("bare")
 local b=d.bottom
 for _,k in ipairs({"stock","wantCrank","wantRod","wantPiston","selected"}) do b[k]=parts[k] end
 s.stage="stand"
 t.cam,t.head=0,{0,0}
 t.camgear,t.crankgear,t.cover,t.seal,t.pump,t.chain,t.belt,t.balancer=false,false,false,false,false,false,false,false
 t.exhaust={false,false};s.covers={false,false};s.bolts={0,0,0,0,0,0,0,0}
 d.loc.iron=8
 for i=1,16 do
  s.lifters[i],s.rods[i],s.rockers[i]=false,false,false
  t.bolt[i],t.valve[i],t.spring[i]=0,false,false
 end
 if B.cranks[b.wantCrank]>3.51 then
  assert(not B.act(d,"crank",0))
  assert(B.machine(d,3))
 end
 if B.crowns[b.wantPiston][1]>4 then assert(B.machine(d,2)) end
 assert(B.act(d,"crank",0))
 for i=1,5 do assert(B.act(d,"main"..i,0)) end
 for i=1,10 do for k=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
 for i=1,8 do assert(B.act(d,"piston"..i,0));assert(B.act(d,"rodCap"..i,0)) end
 for i=1,16 do for k=1,3 do assert(B.act(d,"rodBolt"..i,1)) end end
 assert(B.machine(d,5))
 for _,k in ipairs({"pump","pickup","filter","frontSeal","rearSeal","flywheel","panSeal","pan"}) do assert(B.act(d,k,0)) end
 for i=1,8 do for k=1,3 do assert(B.act(d,"panBolt"..i,1)) end end
 b.oil=5;b.coolant=100
 assert(B.valid(b))
 t.selected=camSku
 assert(shadetree_top.act(d,"cam",0))
 t.selected=headSku
 assert(shadetree_top.act(d,"head1",0))
 assert(shadetree_top.act(d,"head2",0))
 local fresh=A.new()
 fresh.top.cam,fresh.top.head,fresh.top.orders=t.cam,t.head,t.orders
 fresh.bottom=b
 d=reload_save(fresh)
 if inlet=="quad" then d.loc.carb=6;d.loc.quad=0;d.loc.iron=8;d.loc.dual=0
 elseif inlet=="street" then d.loc.carb=7;d.loc.sport=0 end
 d.top.offset=offset or 0
 assert(A.installed(d)==(inlet=="quad" and "quad" or inlet=="street" and "sport" or "carb"))
 assert(M.valid(d) and E.valid(d) and B.valid(d.bottom) and A.valid(d))
 local p=E.report(d)
 assert(p.runner and p.catalogCam)
 local label=fmt("%s / %s / %s / %s%s",KIT[j],CAM[cam],HEAD[head],INLET[inlet],(offset or 0)~=0 and fmt(" / %+d tooth",offset) or "")
 if p.issue then return d,nil,label,p end
 assert(p.clearanceIn>0 and p.clearanceEx>0)
 assert(T.baseline(d))
 return d,run(d),label,p
end

local FUEL={"87","93","100","E85"}
local function measure(d,r,label,p)
 local c=r.calibration
 local at={}
 for _,q in ipairs(r.points) do at[q.rpm]=q end
 -- Identities: swept volume, mean piston speed, hp from torque, peak order.
 close(math.pi/4*r.bore^2*r.stroke*8,r.ci,1e-6)
 close(c.pistonSpeed,r.stroke*5000/6)
 close(c.rodRatio,d.bottom.rod/r.stroke)
 for _,q in ipairs(r.points) do close(q.hp,q.nm*q.rpm/7120.91) end
 assert(r.hpRPM>=r.nmRPM,"peak power below peak torque")
 local x={label=label,ci=r.ci,cr=r.cr,dcr=c.dcr,overlap=c.overlap,knock=c.knock,fuel=d.tune.fuel,
  flow=p.flow,float=p.floatRPM,limit=c.limit,capacity=c.capacity,ve=c.ve,stroke=r.stroke,
  nm=r.peakNm,nmRPM=r.nmRPM,hp=r.peakHP,hpRPM=r.hpRPM,t2000=at[2000].nm,t3000=at[3000].nm,
  t4000=at[4000].nm,t5000=at[5000].nm,h5000=at[5000].hp}
 x.litres=r.ci*.016387064
 x.bmep=4*math.pi*x.nm/x.litres/100
 x.speed=r.stroke*x.hpRPM/6
 x.limitSpeed=r.stroke*x.limit/6
 x.demand=r.ci*x.hpRPM/3456*c.ve
 x.perCyl=x.hp/(8*x.flow)
 local sum,n=0,0
 for rpm=3000,5000,250 do sum=sum+at[rpm].hp;n=n+1 end
 x.band=sum/n
 x.et=5.825*(WEIGHT/x.hp)^(1/3)
 x.mph=234*(x.hp/WEIGHT)^(1/3)
 print(x.label)
 print(fmt("   %3.0f ci %5.2f:1 dcr %4.2f  ovl %3.0f  fuel %s knock %3.0f%%  | %5.1f Nm @%4d  %5.1f hp @%4d  | Nm 2k %5.1f 3k %5.1f 4k %5.1f 5k %5.1f",
  x.ci,x.cr,x.dcr,x.overlap,FUEL[x.fuel],100*x.knock,x.nm,x.nmRPM,x.hp,x.hpRPM,x.t2000,x.t3000,x.t4000,x.t5000))
 print(fmt("   BMEP %4.1f bar  %4.0f fpm @peak hp  %4.0f fpm @limit %d  | %3.0f cfm demand / %3.0f carb  %.3f hp/cfm/cyl  float %d  | band %5.1f hp  ET %.2f s @ %.1f mph",
  x.bmep,x.speed,x.limitSpeed,x.limit,x.demand,x.capacity,x.perCyl,x.float,x.band,x.et,x.mph))
 return x
end
local all={}
local function build(j,cam,head,inlet,offset)
 local d,r,label,p=assemble(j,cam,head,inlet,offset)
 if not r then
  print(label.."\\n   no pull: "..p.issue..fmt("  (P/V %.3f in / %.3f ex)",p.clearanceIn,p.clearanceEx))
  return nil
 end
 local x=measure(d,r,label,p)
 all[#all+1]=x
 return x
end
local function pct(a,b) return 100*(a/b-1) end
-- A catalog combination that cannot pull is itself a finding.
local function pulled(x,label)
 probe(x~=nil,label.." reports valve contact with catalog parts at straight-up timing.")
 return x~=nil
end
local function each(list,n,f) for i=2,n do if list[i-1] and list[i] then f(list[i-1],list[i],i) end end end

print("== Cam sweep: 353 stock bottom, pocket port iron, 650 4V")
local cams={}
for i=1,5 do cams[i]=build(2,i,3,"quad");pulled(cams[i],"cam: "..CAM[i].." on the 353 stock bottom") end
each(cams,5,function(a,b,i)
 probe(b.nmRPM>=a.nmRPM,fmt("cam: %s peaks torque at %d rpm, below %s at %d. Longer duration should move the peak up.",CAM[i],b.nmRPM,CAM[i-1],a.nmRPM))
 probe(b.t2000<=a.t2000*1.005,fmt("cam: %s makes %.1f Nm at 2,000 against %.1f for %s. A longer cam should not gain low-speed torque.",CAM[i],b.t2000,a.t2000,CAM[i-1]))
 probe(b.hpRPM>=a.hpRPM,fmt("cam: %s peaks power at %d rpm, below %s at %d.",CAM[i],b.hpRPM,CAM[i-1],a.hpRPM))
 if i<=4 then
  probe(b.h5000>a.h5000,fmt("cam: %s makes %.1f hp at 5,000 against %.1f for %s on the same heads and carb.",CAM[i],b.h5000,a.h5000,CAM[i-1]))
 end
end)
if cams[1] and cams[5] then
 probe(cams[5].t2000<cams[1].t2000*.95,fmt("cam: %s keeps %.0f%% of the factory cam's 2,000 rpm torque. A 242° cam on a 353 should give up more than 5%%.",CAM[5],100*cams[5].t2000/cams[1].t2000))
end
for i=1,5 do
 if cams[i] then
  probe(cams[i].float>=cams[i].limit,fmt("cam: %s float estimate %d rpm sits below its %d rpm limiter with %s springs.",CAM[i],cams[i].float,cams[i].limit,HEAD[3]))
 end
end

print("== Mismatch: Strip 292 on factory iron with the factory 2V")
local base=assert(build(1,1,1,"stock"),"the factory 353 must pull")
local strip=build(1,5,1,"stock")
if pulled(strip,"mismatch: "..CAM[5].." on the factory 353") then
 probe(strip.t3000<base.t3000,fmt("mismatch: %s on factory iron and 2V makes %.1f Nm at 3,000 against %.1f with the factory cam.",CAM[5],strip.t3000,base.t3000))
 probe(strip.hp<=base.hp*1.08,fmt("mismatch: %s on factory iron and 2V gains %.1f%% peak power. Restricted ports and carb should cap the gain.",CAM[5],pct(strip.hp,base.hp)))
end

print("== Induction: factory combination, then Hot Street 280 + street alloy")
local quadStock=assert(build(1,1,1,"quad"))
local g=pct(quadStock.h5000,base.h5000)
probe(g>=0 and g<=12,fmt("induction: a 650 4V on the factory 353 changes 5,000 rpm power by %+.1f%%. Expect a small gain.",g))
local inlets={}
for _,k in ipairs({"stock","street","quad"}) do inlets[k]=build(2,4,4,k);pulled(inlets[k],"induction: "..CAM[4].." with "..INLET[k]) end
if inlets.stock and inlets.street and inlets.quad then
 probe(inlets.street.h5000>=inlets.stock.h5000 and inlets.quad.h5000>=inlets.street.h5000,
  fmt("induction: 5,000 rpm power %.1f / %.1f / %.1f hp for factory 2V / street 2V / 4V should rise with carb capacity.",inlets.stock.h5000,inlets.street.h5000,inlets.quad.h5000))
 for _,k in ipairs({"street","quad"}) do
  local dl=pct(inlets[k].t2000,inlets.stock.t2000)
  probe(math.abs(dl)<=6,fmt("induction: %s changes wide-open 2,000 rpm torque by %+.1f%% over the factory 2V. Carb size should matter little there.",INLET[k],dl))
 end
end
for _,k in ipairs({"stock","street","quad"}) do
 local x=inlets[k]
 if x and x.demand>x.capacity*1.1 then note(fmt("%s: %.0f cfm demand at %d rpm against a %d cfm carb.",x.label,x.demand,x.hpRPM,x.capacity)) end
end

print("== Stroke: Hot Street 280, high flow alloy, 650 4V")
local strokes={}
for i,j in ipairs({6,3,4,5}) do strokes[i]=build(j,4,5,"quad");pulled(strokes[i],"stroke: "..KIT[j]) end
each(strokes,4,function(a,b)
 probe(b.nm>a.nm,fmt("stroke: %.0f ci makes %.1f Nm peak, not above %.0f ci at %.1f.",b.ci,b.nm,a.ci,a.nm))
 probe(b.nmRPM<=a.nmRPM,fmt("stroke: %.0f ci peaks torque at %d rpm, above %.0f ci at %d. More stroke with the same heads should not raise the torque peak.",b.ci,b.nmRPM,a.ci,a.nmRPM))
end)
local lo,hi=math.huge,0
for i=1,4 do local x=strokes[i];if x then lo=math.min(lo,x.nm/x.litres);hi=math.max(hi,x.nm/x.litres) end end
if hi>0 then probe(hi/lo<=1.15,fmt("stroke: torque per litre spans %.1f to %.1f Nm/L with the same cam and heads.",lo,hi)) end
if strokes[1] and strokes[4] then
 probe(strokes[1].hpRPM>=strokes[4].hpRPM,fmt("stroke: the 327 peaks power at %d rpm, below the 408 at %d.",strokes[1].hpRPM,strokes[4].hpRPM))
end
if strokes[3] and strokes[4] then
 local rise=strokes[4].h5000/strokes[3].h5000
 probe(rise<=strokes[4].ci/strokes[3].ci,fmt("stroke: 383 to 408 raises 5,000 rpm power by %.1f%%, more than the %.1f%% displacement on the same 280 cfm heads and 650 carb.",100*(rise-1),100*(strokes[4].ci/strokes[3].ci-1)))
end

print("== Compression: Street 268, pocket port iron, 650 4V; dish against flat 353 pistons")
local dish=build(2,3,3,"quad")
local flat=build(3,3,3,"quad")
if pulled(dish,"compression: dish 353") and pulled(flat,"compression: flat 353") then
 local per=pct(flat.nm,dish.nm)/(flat.cr-dish.cr)
 probe(per>=1 and per<=5,fmt("compression: %.2f%% peak torque per point (%.2f to %.2f:1). Expect roughly 2 to 4%%.",per,dish.cr,flat.cr))
end

print("== Airflow: 383 street stroker, Hot Street 280, 650 4V, every naturally aspirated head")
local heads={}
for i=1,6 do heads[i]=build(4,4,i,"quad");pulled(heads[i],"airflow: "..HEAD[i].." on the 383") end
each(heads,6,function(a,b,i)
 if b.flow>a.flow then
  probe(b.h5000>=a.h5000,fmt("airflow: %s (%d cfm) makes %.1f hp at 5,000 against %.1f for %s (%d cfm).",HEAD[i],b.flow,b.h5000,a.h5000,HEAD[i-1],a.flow))
 end
end)
if heads[3] and heads[6] then
 probe(heads[6].t2000<heads[3].t2000,fmt("airflow: %s 225 cc runners keep %.1f Nm at 2,000 against %.1f for %s. Large runners should lose low-speed velocity.",HEAD[6],heads[6].t2000,heads[3].t2000,HEAD[3]))
end

print("== Cam timing: 353 stock bottom, Street 268, pocket port iron, 650 4V")
local timing={}
for _,o in ipairs({-1,0,1}) do timing[o]=build(2,3,3,"quad",o) end
local straight=assert(timing[0])
if timing[1] then
 probe(timing[1].nmRPM<=straight.nmRPM,fmt("timing: one tooth advanced peaks torque at %d rpm, above straight up at %d.",timing[1].nmRPM,straight.nmRPM))
 note(fmt("timing: one tooth (18 crank degrees) advanced changes peak power %+.1f%% and 2,000 rpm torque %+.1f%%.",pct(timing[1].hp,straight.hp),pct(timing[1].t2000,straight.t2000)))
end
if timing[-1] then
 probe(timing[-1].nmRPM>=straight.nmRPM,fmt("timing: one tooth retarded peaks torque at %d rpm, below straight up at %d.",timing[-1].nmRPM,straight.nmRPM))
 note(fmt("timing: one tooth retarded changes peak power %+.1f%% and 2,000 rpm torque %+.1f%%.",pct(timing[-1].hp,straight.hp),pct(timing[-1].t2000,straight.t2000)))
end

-- Reference only. Chevrolet SP350/357 specifications, cited in docs/Combinations806.md.
local referenceCount=0
for _,x in ipairs(all) do
 if x.label:find("353 boulevard / Hot Street 280 / Street alloy / 650 4V",1,true) then
  referenceCount=referenceCount+1
  local poundFeet=x.nm/1.35581795
  print(fmt("SP350/357 reference difference: %+.1f%% power, %+.1f%% torque, %+d rpm hp peak, %+d rpm torque peak",100*(x.hp/357-1),100*(poundFeet/407-1),x.hpRPM-5500,x.nmRPM-4000))
  probe(math.abs(x.hp/357-1)<.20 and math.abs(poundFeet/407-1)<.20,"Street 353 outside broad SP350 reference band")
 end
end
assert(referenceCount==1,"Missing street reference combination")
-- Whole-matrix checks.
local capped,fast=0,0
for _,x in ipairs(all) do
 if x.hpRPM==5000 then capped=capped+1 end
 probe(x.bmep>=8 and x.bmep<=14.5,fmt("%s: %.1f bar BMEP at peak torque. Naturally aspirated two-valve pump-gas engines sit near 9 to 13.5.",x.label,x.bmep))
 probe(x.perCyl<=.30,fmt("%s: %.3f hp per head cfm per cylinder. About .26 to .28 is a strong naturally aspirated result.",x.label,x.perCyl))
 probe(x.knock==0,fmt("%s: %.0f%% knock risk after the starting calibration picked %s octane (%.2f dynamic).",x.label,100*x.knock,FUEL[x.fuel],x.dcr))
 if x.limitSpeed>4500 then fast=fast+1;note(fmt("%s: %.0f ft/min mean piston speed at the %d rpm limiter.",x.label,x.limitSpeed,x.limit)) end
end
note(fmt("%d of %d pulls peak power at 5,000 rpm, the last dyno point. Cams rated past 5,500 cannot show their peak, and peak-hp ET estimates understate them.",capped,#all))
local byPeak,byBand={},{}
for i,x in ipairs(all) do byPeak[i],byBand[i]=x,x end
table.sort(byPeak,function(a,b) return a.hp>b.hp end)
table.sort(byBand,function(a,b) return a.band>b.band end)
if byPeak[1]~=byBand[1] then
 note(fmt("quarter mile: highest peak hp is %s, highest 3,000 to 5,000 average is %s. Hale ET ranks by peak only.",byPeak[1].label,byBand[1].label))
end
note(fmt("quarter mile: ET and mph use dyno peak hp at %.0f lb, no gearing, traction or converter. Compare only against each other, never against an Alder slip.",WEIGHT))
for _,s in ipairs(notes) do print("NOTE "..s) end
print(fmt("PASS %d naturally aspirated pulls with vehicle parity and engineering identities",#all))
""")
issues=[vm.globals().known[i] for i in range(1,len(vm.globals().known)+1)]
for s in issues:
    print("KNOWN",s)
if os.environ.get("STRICT806")=="1":
    assert not issues,f"{len(issues)} plausibility findings"
print(f"{len(issues)} plausibility findings")
