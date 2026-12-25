"""Exercise the 0.9.0 physical carb bench against the real tune, dyno and vehicle packet."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
mod = Path(__file__).resolve().parents[1] / "mod/lua"
for key in ("top", "bottom", "fleet", "assembly", "tune", "dyno"):
    lua.globals()["shadetree_" + key] = lua.execute(
        (mod / "ge/extensions/shadetree" / (key + ".lua")).read_text(encoding="utf8"))
meter = lua.execute((mod / "ge/extensions/shadetree/metering900.lua").read_text(encoding="utf8"))
lua.globals().stgPerformance = lua.execute(
    (mod / "vehicle/extensions/stgPerformance.lua").read_text(encoding="utf8"))

lua.globals().meter = meter
lua.execute("""
local A,B,D,T,P,M=shadetree_assembly,shadetree_bottom,shadetree_dyno,shadetree_tune,stgPerformance,meter
local d=A.new();d.bottom=B.new()
local base={}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do base[750+i*250]=x end
local e={torqueCurve=base}
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
local r=assert(D.pull(d))
local function apply()
 local t=d.top
 local _,id,factor=A.effect(d)
 local packet=assert(loadstring("return {"..T.packet(d).."}"))()
 assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,r.stroke,packet))
 return packet
end
local function ids()
 local s={}
 for _,x in ipairs(M.targets(d)) do
  assert(type(x.x)=="number" and type(x.y)=="number" and type(x.z)=="number" and x.label~="")
  assert(not s[x.id]);s[x.id]=x
 end
 return s
end
-- Older saves and an untouched bench produce the identical packet.
local legacy=T.packet(d)
shadetree_metering900=M
assert(T.packet(d)==legacy and M.valid(nil) and M.fault(d)==nil)
d.tune=T.new();legacy=T.packet(d);assert(T.valid(d.tune))
-- Factory two-barrel: no secondary circuit, inner parts hidden until the bowl is off.
local s=ids()
assert(s.bowl1 and s.mixL and s.timing and s.limit and not s.jets1 and not s.valve and not s.bowl2 and not s.float2)
assert(s.bowl1.y>0 and s.timing.y<0 and s.bowl1.z>0)
assert(not M.act(d,"jets1",1) and not M.act(d,"float2",1) and not M.act(d,"nope",1) and not M.act(d,"idle",2))
assert(not M.act(d,"bowl1",1))
assert(M.act(d,"bowl1",0) and M.open(d).bowl1)
assert(M.fault(d)=="Primary fuel bowl removed")
local p=T.report(d);assert(not p.ready and p.issue==M.fault(d))
local packet=apply();for i=1,7 do assert(packet[i]==.23) end
s=ids();assert(s.jets1 and s.valve and s.bowl1.off)
assert(M.act(d,"jets1",1) and d.tune.primary==69)
assert(M.act(d,"valve",-1) and d.tune.valve==5.5)
assert(M.act(d,"jets1",0) and M.act(d,"valve",0))
assert(M.act(d,"jets1",1) and d.tune.primary==70)
assert(M.act(d,"bowl1",0) and M.fault(d)=="Primary main jets missing" and not ids().jets1)
assert(not M.act(d,"jets1",0) and M.act(d,"bowl1",0))
assert(M.act(d,"jets1",0) and M.act(d,"bowl1",0) and M.fault(d)=="Power valve missing")
assert(M.act(d,"bowl1",0) and M.act(d,"valve",0) and M.act(d,"bowl1",0))
assert(M.fault(d)==nil and T.report(d).ready and not M.open(d).bowl1)
assert(M.valid(d.meter900) and T.valid(d.tune))
-- Outside adjustments.
local lean=T.report(d).idleLambda
assert(M.act(d,"mixR",1) and d.tune.mixR==1.625 and d.tune.mixL==1.5 and d.tune.mix==1.5625 and T.report(d).idleLambda<lean)
assert(M.act(d,"idle",1) and T.report(d).idle==25)
local timing=d.spark.timing
assert(M.act(d,"timing",1) and d.spark.timing==timing+1)
assert(M.act(d,"limit",-1) and d.tune.limit==6250)
assert(M.act(d,"float1",1) and d.tune.float==1)
assert(M.act(d,"pump",1) and d.tune.pump==35)
local ok,text=M.act(d,"pump",0);assert(ok and text:find("35"))
-- The squirter sits under the air cleaner.
assert(not M.act(d,"squirt",1))
for _,k in ipairs({"nut","lid","filter","base"}) do d.loc[k]=5 end
local pump=T.report(d).pump
assert(M.act(d,"squirt",1) and d.tune.squirt==34 and T.report(d).pump>pump)
assert(M.act(d,"squirt",1) and not M.act(d,"squirt",1))
for _,k in ipairs({"nut","lid","filter","base"}) do d.loc[k]=0 end
assert(T.valid(d.tune));apply()
-- Performance four-barrel: secondary bowl, jets and float.
d.loc.carb=6;d.loc.sport=7;d.loc.quad=0;d.loc.iron=8;d.loc.dual=0
assert(M.open(d).quad and not M.open(d).bowl1)
s=ids();assert(s.bowl2 and s.float2 and not s.jets2)
local rich=T.report(d).lambda
assert(M.act(d,"float2",1) and d.tune.float2==2 and T.report(d).lambda<rich)
assert(not M.act(d,"jets2",-1))
assert(M.act(d,"bowl2",0) and M.fault(d)=="Secondary fuel bowl removed")
assert(M.act(d,"jets2",-1) and d.tune.secondary==73)
assert(M.act(d,"jets2",0) and M.act(d,"bowl2",0) and M.fault(d)=="Secondary main jets missing")
assert(M.act(d,"bowl2",0) and M.act(d,"jets2",0) and M.act(d,"bowl2",0) and M.fault(d)==nil)
assert(T.valid(d.tune) and M.valid(d.meter900));apply()
-- Bench state is per carb; a removed bowl on the shelf carb does not stop the quad.
d.meter900.carb={bowl1=true};assert(M.fault(d)==nil)
d.loc.quad=6;d.loc.carb=0;d.loc.iron=0;d.loc.dual=8
assert(M.fault(d)=="Primary fuel bowl removed")
d.loc.carb=9;assert(#M.targets(d)==0 and M.open(d)==nil and not M.act(d,"idle",1))
-- Save checks.
assert(not M.valid(4) and not M.valid({carb={bowl1=1}}) and not M.valid({carb={lid=true}}))
d.tune.float2=5;assert(not T.valid(d.tune));d.tune.float2=nil
d.tune.squirt=30;assert(not T.valid(d.tune));d.tune.squirt=nil
assert(T.valid(d.tune))
print("PASS carb bench targets, bowls, jets, power valve, floats, pump, squirter, idle, timing, limiter and packet")
""")
