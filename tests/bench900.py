"""0.9.0 comparative benchmark against the Chevrolet Performance SP350/357 rating cited in docs/Combinations806.md:
357 hp at 5,500 rpm and 407 lb-ft at 4,000. Engines are bought, assembled on the stand, reloaded, given the
starting calibration, fitted with catalog900 induction through the normal bench swap and pulled on the GE dyno
with vehicle VM parity on the legacy points. The bench raises the limiter to 6,000 so 5,500 is on the sheet.
Identities and catalog trends are hard asserts. Plausibility gaps print as KNOWN; STRICT900=1 fails on them.
See docs/Benchmark900.md. Run from the project root."""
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
for k in ('top','bottom','shop','assembly','fleet','dyno','engineering','business','health','tune','performance','motor700','shortblock','handling','handling700','metering900','catalog900'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.globals().stgPerformance=vm.execute(Path('mod/lua/vehicle/extensions/stgPerformance.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,B,M,E,T,D,P,C=shadetree_assembly,shadetree_bottom,shadetree_motor700,shadetree_engineering,shadetree_tune,shadetree_dyno,stgPerformance,shadetree_catalog900
local fmt=string.format
known,notes={},{}
local function probe(ok,msg) if not ok then known[#known+1]=msg end end
local function note(msg) notes[#notes+1]=msg end
local function close(x,y,tol,msg) assert(math.abs(x-y)<(tol or .00001),(msg or "")..": "..x.." vs "..y) end
local function pct(a,b) return 100*(a/b-1) end

-- Published reference and unit identities. 1 lb-ft = 1.35581795 Nm.
local LBFT,HPK=1.35581795,5252.113
local SP={hp=357,hpRPM=5500,lbft=407,lbftRPM=4000}
close(HPK*LBFT,7120.91,.01,"hp constant in Nm")
SP.lbftAtHP=SP.hp*HPK/SP.hpRPM
SP.hpAtTQ=SP.lbft*SP.lbftRPM/HPK
assert(SP.lbftAtHP<SP.lbft and SP.hpAtTQ<SP.hp,"published peaks are not self-consistent")
assert(SP.hpRPM>SP.lbftRPM)
print(fmt("SP350/357 published  %d hp @%d  %d lb-ft @%d   implied %.1f lb-ft @%d  %.1f hp @%d",
 SP.hp,SP.hpRPM,SP.lbft,SP.lbftRPM,SP.lbftAtHP,SP.hpRPM,SP.hpAtTQ,SP.lbftRPM))

-- Catalog trim trends straight from the tables.
local shop={lowTrim=0,highTrim=0,secondary="vacuum",cfm=650}
assert(C.trim(shop,1500)==0 and C.trim(shop,6500)==0)
for i,n in ipairs(C.intakes) do
 local x={lowTrim=n[14],highTrim=n[15],secondary="vacuum",cfm=600}
 if n[4]=="single" then assert(C.trim(x,1500)<0 and C.trim(x,6200)>0,n[1].." single plane must trade low for high") end
 if n[6] then assert(C.trim(x,6200)>C.trim(x,1500),n[1].." air gap must favour rpm") end
end
local a,b=C.intakes[5],C.intakes[4]
assert(a[15]>b[15] and a[14]<b[14],"tall single plane must move the band up from the low single")
-- Persistent IDs are append-only. desk500.cjs checks visible CFM order.
for i,cfm in ipairs({570,600,650,750,850,950,500,600,750}) do
 assert(C.carbs[i+1][4]==cfm,"saved carb identity changed")
end
local seenCarbs={}
for i=2,#C.carbs do
 local c=C.carbs[i]
 local spec=c[4]..c[5]
 assert(not seenCarbs[spec],"duplicate flow and secondary type")
 seenCarbs[spec]=true
end
local mech={lowTrim=0,highTrim=0,secondary="mechanical",cfm=950}
assert(C.trim(mech,1500)<C.trim({lowTrim=0,highTrim=0,secondary="mechanical",cfm=650},1500) and C.trim(mech,4500)==0,"double pumper bog")

-- Vehicle VM stub for parity.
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
 for _,p in ipairs(r.points) do close(p.rpm>=r.calibration.limit and 0 or e.torqueCurve[p.rpm],p.nm,.00001,"vehicle parity "..p.rpm) end
 return r
end
local blank=A.new()
local KIT,CAM,HEAD={},{},{}
for i,r in ipairs(M.rows(blank,3)) do KIT[i]=r.name end
for i,r in ipairs(M.rows(blank,1)) do CAM[i]=r.name end
for i,r in ipairs(M.rows(blank,2)) do HEAD[i]=r.name end
local KITS=#KIT-#C.carbs-#C.intakes
assert(KITS==8)

-- Stand procedure from tests/combinations806.py, then catalog induction through the bench swap.
local function assemble(j,cam,head,inlet,carb,intake)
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
 d.top.offset=0
 if inlet=="quad" and (carb or 1)+(intake or 1)>2 then
  assert(M.buy(d,KITS+(carb or 1),3))
  assert(M.buy(d,KITS+#C.carbs+(intake or 1),3))
  d.loc.quad=9;C.sync(d);d.loc.quad=0
  d.loc.dual=8;C.sync(d);d.loc.dual=0
 end
 d=reload_save(d)
 assert(A.installed(d)==(inlet=="quad" and "quad" or inlet=="street" and "sport" or "carb"))
 assert(M.valid(d) and C.valid(d) and E.valid(d) and B.valid(d.bottom) and A.valid(d))
 local x=assert(C.spec(d))
 if inlet=="quad" then assert(x.carbId==(carb or 1) and x.intakeId==(intake or 1),x.carb.." / "..x.intakeName) end
 local p=E.report(d)
 if p.issue then return d,nil,p,x end
 assert(T.baseline(d))
 d.tune.limit=math.max(d.tune.limit,6000)
 return d,run(d),p,x
end

-- One pull with identities, SP350 deltas and the catalog trim projection.
local all={}
local function build(label,j,cam,head,inlet,carb,intake)
 local d,r,p,x=assemble(j,cam,head,inlet,carb,intake)
 local name=fmt("%s / %s / %s / %s + %s",KIT[j],CAM[cam],HEAD[head],x.carb,x.intakeName)
 if not r then
  print(fmt("%-6s %s\\n       no pull: %s",label,name,p.issue))
  probe(false,label..": "..name.." cannot pull ("..p.issue..")")
  return nil
 end
 local s=r.sweep
 for _,set in ipairs({r.points,s.points}) do
  for _,q in ipairs(set) do
   close(q.hp,q.nm*q.rpm/7120.91,1e-6,"hp from Nm")
   local lbft=q.nm/LBFT
   close(q.hp,lbft*q.rpm/HPK,.01,"hp from lb-ft")
   if q.nm>0 and q.rpm<=5250 then assert(q.hp<lbft,"hp above lb-ft below 5,252 rpm at "..q.rpm) end
   if q.nm>0 and q.rpm>=5500 then assert(q.hp>lbft,"lb-ft above hp past 5,252 rpm at "..q.rpm) end
  end
 end
 assert(s.peakHP>=r.peakHP and s.peakNm>=r.peakNm)
 assert(s.hpRPM>=s.nmRPM,label..": peak power below peak torque")
 local at={}
 for _,q in ipairs(s.points) do at[q.rpm]=q end
 assert(at[4000] and at[5500],label..": sweep must reach 5,500 (limit "..s.limit..", safe "..s.safeRPM..")")
 assert(at[5500].hp<=s.peakHP and at[4000].nm<=s.peakNm)
 local y={label=label,name=name,ci=r.ci,cr=r.cr,cfm=x.cfm,intake=x.intake,
  nm=s.peakNm,nmRPM=s.nmRPM,hp=s.peakHP,hpRPM=s.hpRPM,lbft=s.peakNm/LBFT,
  tq4000=at[4000].nm/LBFT,hp5500=at[5500].hp,t2000=at[2000].nm/LBFT,h6000=at[6000] and at[6000].hp,
  trimLow=C.trim(x,2000),trimHigh=C.trim(x,6000),carbId=x.carbId,intakeId=x.intakeId,demand=r.calibration.cfm,
  projected=0}
 for _,q in ipairs(s.points) do y.projected=math.max(y.projected,q.hp*(1+C.trim(x,q.rpm))) end
 y.dTQ,y.dHP=pct(y.tq4000,SP.lbft),pct(y.hp5500,SP.hp)
 y.dPeakTQ,y.dPeakHP=pct(y.lbft,SP.lbft),pct(y.hp,SP.hp)
 y.score=math.sqrt((y.dTQ^2+y.dHP^2)/2)
 all[#all+1]=y
 return y
end

print("\\n== Builds")
local factory=assert(build("F",1,1,1,"stock"))
local ref=assert(build("R",2,4,4,"quad"))
local rows={
 {"R600",2,4,4,"quad",3,2},{"R750",2,4,4,"quad",5,3},{"R850",2,4,4,"quad",6,5},{"R950",2,4,4,"quad",7,5},
 {"R500v",2,4,4,"quad",8,2},{"R600m",2,4,4,"quad",9,2},{"R750v",2,4,4,"quad",10,3},
 {"C268",2,3,4,"quad"},{"C292",2,5,4,"quad"},
 {"H3",2,4,3,"quad"},{"H5",2,4,5,"quad"},
 {"S383",4,4,5,"quad"},{"S383x",4,4,5,"quad",5,3},
 {"Q353",3,4,4,"quad",5,3}
}
local by={F=factory,R=ref}
for _,q in ipairs(rows) do by[q[1]]=build(unpack(q)) end

-- Trends the GE model must hold.
assert(ref.hp>factory.hp*1.15 and ref.hpRPM>=factory.hpRPM,"street 4V build must clearly out-pull the factory 353")
assert(factory.hp5500<SP.hp and factory.tq4000<SP.lbft,"factory 353 cannot beat the SP350 rating")
if by.S383 then assert(by.S383.nm>ref.nm,"383 must make more peak torque than the 353 on the same cam") end
probe(math.abs(ref.dPeakHP)<20 and math.abs(ref.dPeakTQ)<20,fmt("R: peak %+.1f%% hp, %+.1f%% torque against SP350; outside the 20%% band",ref.dPeakHP,ref.dPeakTQ))
if by.C268 and by.C292 then
 probe(by.C268.nmRPM<=ref.nmRPM and ref.nmRPM<=by.C292.nmRPM,"cam: torque peak should climb with duration")
 probe(by.C292.t2000<by.C268.t2000,fmt("cam: Strip 292 keeps %.1f lb-ft at 2,000 against %.1f for the Street 268",by.C292.t2000,by.C268.t2000))
end
if by.H3 and by.H5 then probe(by.H3.hp5500<ref.hp5500 and ref.hp5500<by.H5.hp5500,"heads: 5,500 rpm power should rise with port flow") end
-- Catalog induction against the shop 4V on the identical engine.
for _,k in ipairs({"R600","R750","R850","R950"}) do
 local y=by[k]
 if y then
  y.ge=pct(y.hp,ref.hp)
  if math.abs(y.ge)<.01 and (y.trimHigh~=0 or y.trimLow~=0) then
   note(fmt("%s: GE pull unchanged by %s (%d cfm). catalog900 trim %+.1f%% @2,000 / %+.1f%% @6,000 is not yet in the GE torque path; projected peak %.1f hp.",
    k,y.name:match("[^/]+$"),y.cfm,100*y.trimLow,100*y.trimHigh,y.projected))
  end
 end
end
if by.R950 and by.R600 then
 probe(by.R950.hp>by.R600.hp,fmt("induction: 950 / tall air-gap single pulls %.1f hp against %.1f for the 600 / street dual in the GE model",by.R950.hp,by.R600.hp))
 assert(by.R950.trimLow<by.R600.trimLow and by.R950.trimHigh>by.R600.trimHigh,"race induction must trade low speed for top end")
end
for _,y in ipairs(all) do
 if y.carbId>1 and y.demand>y.cfm*1.1 then note(fmt("%s: %.0f cfm demand at 5,000 against a %d cfm %s",y.label,y.demand,y.cfm,"carb")) end
 if y.carbId>1 and y.cfm>y.demand*1.6 then note(fmt("%s: %d cfm carb on %.0f cfm demand. Expect weak signal; see the %+.1f%% low-speed trim.",y.label,y.cfm,y.demand,100*y.trimLow)) end
end

print("\\n== Comparison with SP350/357 (357 hp @5,500, 407 lb-ft @4,000)")
print(fmt("%-6s %4s %5s %4s | %13s %13s | %7s %7s | %7s %7s | %6s %6s | %s","build","ci","cr","cfm","peak lb-ft","peak hp","TQ@4k","dTQ","HP@5.5k","dHP","trimLo","trimHi","combination"))
for _,y in ipairs(all) do
 print(fmt("%-6s %4.0f %5.2f %4d | %6.1f @%5d %6.1f @%5d | %7.1f %+6.1f%% | %7.1f %+6.1f%% | %+5.1f%% %+5.1f%% | %s",
  y.label,y.ci,y.cr,y.cfm,y.lbft,y.nmRPM,y.hp,y.hpRPM,y.tq4000,y.dTQ,y.hp5500,y.dHP,100*y.trimLow,100*y.trimHigh,y.name))
end
local rank={}
for i,y in ipairs(all) do rank[i]=y end
table.sort(rank,function(p,q) return p.score<q.score end)
print("\\nClosest to the SP350/357 rating points (RMS of TQ@4000 and HP@5500 error):")
for i=1,math.min(3,#rank) do print(fmt("  %d. %-6s %5.1f%%  %s",i,rank[i].label,rank[i].score,rank[i].name)) end
for _,s in ipairs(notes) do print("NOTE "..s) end
print(fmt("PASS %d benchmark pulls with vehicle parity, hp/torque identities, catalog swaps and SP350 deltas",#all))
""")
issues=[vm.globals().known[i] for i in range(1,len(vm.globals().known)+1)]
for s in issues:
    print("KNOWN",s)
if os.environ.get("STRICT900")=="1":
    assert not issues,f"{len(issues)} plausibility findings"
print(f"{len(issues)} plausibility findings")
