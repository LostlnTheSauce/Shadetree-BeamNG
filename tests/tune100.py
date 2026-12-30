"""Exercise both BeamNG Lua VMs together against known geometry and the vanilla torque curve."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
mod = Path(__file__).resolve().parents[1] / "mod/lua"
for key in ("top", "bottom", "fleet", "assembly", "tune", "dyno"):
    lua.globals()["shadetree_" + key] = lua.execute(
        (mod / "ge/extensions/shadetree" / (key + ".lua")).read_text(encoding="utf8"))
lua.globals().stgPerformance = lua.execute(
    (mod / "vehicle/extensions/stgPerformance.lua").read_text(encoding="utf8"))

lua.execute("""
local A,B,D,T,P=shadetree_assembly,shadetree_bottom,shadetree_dyno,shadetree_tune,stgPerformance
local d=A.new();d.bottom=B.new()
local base={}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do base[750+i*250]=x end
local e={torqueCurve=base}
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
local function near(a,b) assert(math.abs(a-b)<.0001, tostring(a).." vs "..tostring(b)) end
local function run()
 local r=assert(D.pull(d))
 local c=r.calibration
 local t=d.top
 local _,id,factor=A.effect(d)
 local packet=assert(loadstring("return {"..T.packet(d).."}"))()
 assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,r.stroke,packet))
 for _,p in ipairs(r.points) do
  near(p.rpm>=c.limit and 0 or e.torqueCurve[p.rpm],p.nm)
 end
 near(P.tuning().knock,c.knock)
 near(P.tuning().lambda,c.lambda)
 near(P.tuning().idleLambda,c.idleLambda)
 near(P.tuning().limit,c.limit)
 return r
end
assert(T.valid(nil) and not T.valid({}) and not T.valid(42))
assert(not P.apply("stock",1,nil,nil,nil,nil,nil,nil,nil,{1}))
local stock=run()
local s=stock.calibration
assert(s.ready and s.knock==0 and stock.peakNm==426 and stock.nmRPM==3250)
assert(e.torqueCurve==base)
near(s.ci,352.86368685);near(s.effective,3.0058001154);near(s.ivc,52)
near(s.pistonSpeed,2925);near(s.cfm,418.61722109);near(s.dcr,1+(s.cr-1)*3.0058001154/3.51)
print("353",s.cr,s.dcr,s.lambda,stock.peakHP)
assert(#T.rows(d)==13)
assert(not T.change(d,1,1) and not T.change(d,1,0))
for i=2,13 do
 assert(T.change(d,i,1));assert(T.valid(d.tune));run()
 assert(T.change(d,i,-1));assert(T.change(d,i,0));assert(T.valid(d.tune))
end
assert(not T.change(d,0,1) and not T.change(d,1,99))
d.tune.mix=1.51;assert(not T.valid(d.tune))
d.tune.mix=0/0;assert(not T.valid(d.tune))
assert(T.change(d,6,0))
-- An E85 carb from before 1.9.4 comes back on gas with a mixture that runs.
d.tune.fuel=4;d.tune.primary=88;d.tune.secondary=96;d.tune.mix=3
assert(T.valid(d.tune) and T.report(d).lambda<.7)
T.gas194(d.tune)
assert(T.valid(d.tune) and d.tune.fuel==1 and d.tune.primary==68 and d.tune.secondary==74 and d.tune.mix==1.5)
near(T.report(d).lambda,s.lambda)
d.tune.primary=60;T.gas194(d.tune);assert(d.tune.primary==60,"converted twice")
d.tune.primary=68
assert(T.baseline(d))
assert(d.tune.fuel==1 and d.tune.limit==5500)
d.tune.secondary=90;near(T.report(d).lambda,s.lambda)
d.tune.limit=3500;assert(run().points[11].nm==0)
d.spark.timing=16;local knock=run().calibration.knock
assert(knock==0,"the stock engine is happy with six degrees more")
d.spark.timing=30;knock=run().calibration.knock
assert(knock>0);d.spark.timing=22;assert(run().calibration.knock<knock)
d.top.offset=1;assert(T.report(d).dcr>s.dcr)
d.top.offset=-1;assert(T.report(d).dcr<s.dcr)
d.top.offset=0
d.bottom=B.new("383");d.top.cam=3
local b=T.report(d)
near(b.ci,382.66719096);near(b.effective,3.02501732);near(b.ivc,61);near(b.pistonSpeed,3125)
assert(T.baseline(d));assert(d.tune.limit==6250)
local fresh=run().peakNm
shadetree_health={factor=function() return .84 end}
assert(run().peakNm<fresh)
local n=0
for _,k in ipairs({"carb","sport","quad"}) do
 d.loc.carb=6;d.loc.sport=7;d.loc.quad=9;d.loc[k]=0
 d.loc.iron=k=="quad" and 8 or 0;d.loc.dual=k=="quad" and 0 or 8
 d.tune.fuel=1;d.tune.secondary=90
 if k=="quad" then assert(T.report(d).lambda<s.lambda) else near(T.report(d).lambda,s.lambda) end
 for cam=1,5 do for l=1,3 do for r=1,3 do for tooth=-1,1 do
  d.top.cam=cam;d.top.head={l,r};d.top.offset=tooth
  for _,kit in ipairs({"353","383"}) do
   d.bottom=B.new(kit)
   assert(T.baseline(d))
   for fuel=1,4 do
    d.tune.fuel=fuel
    assert(T.valid(d.tune))
    local p=run()
    assert(p.peakHP>0 and p.calibration.dcr<=p.cr)
    n=n+1
   end
  end
 end end end end
end
P.onReset();assert(e.torqueCurve==base and P.tuning().limit==6500)
print(n,"matching GE and vehicle calibrations, reset OK")
""")
