"""Walk-up equipment. Real Lua pickers and collision solver, mocked camera, save and renderer."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json,os,sys

vm=LuaRuntime()
src=Path('tests/jobs111.py').read_text()
setup=src[src.index('game=Path('):src.index('vm.execute("""\nshadetree_spark.sound')]
setup=setup.replace('scenarios tools1000','undercar performance running600 coach600 ownership600 career500 garage290 scenarios service600 clock600 career700 loft130 dipstick130 battery130 tools1000 diagnosis instruments700 probe270')
exec(setup)
vm.compile(Path('tests/portable350.inc').read_text())
vm.globals().reload350=lambda t:vm.table_from(json.loads(json.dumps(to_python(t))),recursive=True)
def to_python(t):
    if not hasattr(t,'items'): return t
    if len(t)>0: return [to_python(t[i]) for i in range(1,len(t)+1)]
    return {k:to_python(v) for k,v in t.items()}
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
shadetree_workshop={lastVitals=function()return nil end}
local G,D,B,M,P=shadetree_garage290,shadetree_direct1000,shadetree_bay1000,shadetree_maintenance,shadetree_diagnosis
local d=assert(shadetree_scenarios.build(8))
local b=d.business
local S={data=d,id=123,rear1000=true,standStage="vehicle",objects={},pos={},bare10=true,loft130=true}
S.centre,S.rot=shadetree_loft130.home()
local R=S.rot
local function at(x,y,z) return S.centre+R*vec3(x,y,z) end
S.mount=at(0,1.32,.82);S.bench=at(4.46,1.06,.9)
local eye,f=at(1,0,1),vec3(0,1,0)
core_camera={getPosition=function()return eye end,getForward=function()return f end}
local function aim()end
local function point(t)
 eye=t+R*vec3(.65,.03,.69)
 f=(t-eye):normalized()
end
local poses={}
local function spawn(k,m) S.objects[k]=m end
local function move(k,p,q) assert(S.objects[k] and p.x and q.w,k);poses[k]=p end
local function draw()
 D.prepare(S)
 M.position(S,spawn,move,R)
 P.position(S,spawn,move,R)
 D.finish(S)
 assert(not S.inspect105 and G.valid(d))
end
local function save(x) return x==d and G.valid(x) end
local function fail()return false end
local function crash()error("disk")end
local scratch=assert(shadetree_scenarios.build(10))
assert(not G.owns350(scratch,"fuelGauge"))
local sandbox=assert(shadetree_scenarios.build(6))
assert(G.owns350(sandbox,"oilGauge") and not G.buy(sandbox,8,save))
local legacy={business={economy=true}}
assert(G.owns350(legacy,"leak") and G.owns350(legacy,"oilGauge") and G.valid(legacy))
draw()
local basic={"meter","plug","compression","sparkLamp","lining141"}
for _,k in ipairs(basic) do assert(S.diagnosisTargets[k],k) end
assert(not S.diagnosisTargets.oilGauge and not poses.p5needle270)
local cash,ledger=b.cash,b.journal
assert(not G.buy(d,8,fail) and not G.buy(d,8,crash))
assert(b.cash==cash and b.journal==ledger and not G.owns350(d,"fuelGauge"))
b.cash=0;assert(not G.buy(d,8,save))
b.cash=cash
for _,row in ipairs(G.view(d).tools350) do
 if row.starter then assert(row.owned)
 else
  local start=b.cash
  assert(not row.owned and G.buy(d,row.id,save))
  assert(not G.buy(d,row.id,save) and b.cash==start-row.price)
 end
end
assert(#b.journal==#ledger+10 and b.cash==cash-619)
draw()
local keys={"meter","sparkLamp","plug","compression","leak","timing","vacuum","fuelGauge","oilGauge","scope","infrared","magnet","filter","coolGauge","dial092","remote092","lining141","caliper183"}
for i,k in ipairs(keys) do
 point(assert(S.diagnosisTargets[k],k))
 assert(P.tray240(S,eye,f)==k,k)
 assert(P.take240(S,eye,f))
 draw()
 assert(S.diagnosis.tool==k and not S.diagnosisTargets[k])
 assert(P.act(S,eye,f,1) and S.diagnosis.tool==k)
 local p=i==1 and at(-4.43,3.15,.84) or i==2 and at(6.39,5.54,.901) or at(-2,-4.5+i*.36,0)
 point(p)
 assert(B.portable350(S,k,eye,f,S.diagnosis.turn350,false),k)
 assert(P.act(S,eye,f,0))
 assert(not S.diagnosis.tool,k)
 S.diagnosis=nil
 local saved=b.spots350[k]
 assert(saved and math.abs(saved[3]-(i==1 and .84 or i==2 and .901 or 0))<.001,k)
 draw()
 local placed=S.diagnosisTargets[k]
 assert((placed-p):length()<.05,k)
 point(placed)
 assert(P.take240(S,eye,f) and S.diagnosis.tool==k)
 if k=="meter" then
  draw()
  point(S.diagnosisTargets.earth)
  assert(P.act(S,eye,f,0) and S.diagnosis.black092=="earth")
  draw()
  point(S.diagnosisTargets.posts)
  assert(P.act(S,eye,f,0) and S.testLog[1]:find("V DC"))
 end
 S.diagnosis=nil
 draw()
 assert((S.diagnosisTargets[k]-placed):length()<.001)
end
-- 1.8.3: the caliper measures an engine on the stand, never one in a car.
do
 local measured=0
 shadetree_workshop.measure=function() measured=measured+1;return true end
 point(S.diagnosisTargets.caliper183);assert(P.take240(S,eye,f) and S.diagnosis.tool=="caliper183")
 local stage=d.service.stage
 local function look() eye=S.mount+R*vec3(1.2,0,.5);f=(S.mount-eye):normalized() end
 d.service.stage="vehicle";draw();look()
 assert(P.target(S,eye,f)=="engine183")
 local ok,why=P.act(S,eye,f,0);assert(not ok and why:find("stand") and measured==0)
 d.service.stage="stand"
 assert(P.act(S,eye,f,0) and measured==1 and S.diagnosis.tool=="caliper183")
 f=vec3(0,0,-1);assert(P.target(S,eye,f)~="engine183")
 d.service.stage=stage;S.diagnosis=nil;draw()
end
for _,k in ipairs({"oil","coolant"}) do
 local id=k.."Jug"
 point(S.maintenanceTargets[id]);assert(B.act(S,"use",0,aim))
 assert(S.fluids1000.held==k)
 draw()
 assert(B.act(S,"scroll",1,aim))
 local p=k=="oil" and at(-4.34,2.91,.84) or at(-3.43,3.09,0)
 point(p)
 local _,msg=B.hint(S,aim)
 assert(msg:find("Set down"),msg)
 assert(B.act(S,"use",0,aim) and not D.busy(S))
 draw()
 assert((poses["maintenance_"..id]-p):length()<.01)
 point(S.maintenanceTargets[id])
 assert(B.act(S,"use",0,aim) and S.fluids1000.held==k)
 draw()
 point(S.maintenanceTargets[k.."Fill"])
 assert(B.act(S,"use",0,aim) and S.fluids1000.pouring)
 local original=b.spots350[id]
 assert(D.update(S,4) and D.busy(S) and not S.fluids1000.pouring and S.fluids1000.held==k)
 draw()
 assert((poses["maintenance_"..id]-p):length()>.4 and not S.maintenanceTargets[id])
 assert(not S.fillNeck130 and b.spots350[id]==original)
 assert(not D.update(S,1) and S.fluids1000.held==k)
 -- A miss after fill cannot lose the bottle or overwrite its last safe spot.
 f=vec3(0,0,1)
 assert(not B.act(S,"use",0,aim) and S.fluids1000.held==k and b.spots350[id]==original)
 assert(B.act(S,"scroll",1,aim))
 local nextSpot=k=="oil" and at(-3.52,1.52,0) or at(-3.12,2.22,0)
 point(nextSpot)
 local _,prompt=B.hint(S,aim)
 assert(prompt:find("Set down"),prompt)
 assert(B.act(S,"use",0,aim) and not D.busy(S))
 assert(b.spots350[id]~=original)
 b.spots350=reload350(b.spots350)
 draw()
 assert((poses["maintenance_"..id]-nextSpot):length()<.01)
 point(S.maintenanceTargets[id])
 assert(B.act(S,"use",0,aim) and S.fluids1000.held==k)
 assert(B.act(S,"drop",0,aim) and not D.busy(S))
 draw()
 assert((poses["maintenance_"..id]-nextSpot):length()<.01)
end
assert(d.bottom.oil==5 and d.bottom.coolant==100)
-- The older fluids view must allow a new placement after topping off, too.
assert(M.toggle(S))
d.bottom.oil=4
draw()
point(S.maintenanceTargets.oilJug)
assert(M.act(S,eye,f,0))
draw()
point(S.maintenanceTargets.oilFill)
assert(M.act(S,eye,f,0))
assert(M.advance(S,1) and S.maintenance.held=="oil")
draw()
local afterFill=at(-3.84,1.82,0)
point(afterFill)
assert(M.act(S,eye,f,0) and not S.maintenance.held)
assert(M.toggle(S))
draw()
assert((poses.maintenance_oilJug-afterFill):length()<.01)
-- Ordinary loose pieces avoid placed equipment too, with matching preview.
local v={x=0,y=0,z=0,yaw=0,w=.12,l=.12,h=.08,sleep=true,model="lid",label="Lid"}
d.bay1000.items.test=v
S.grip10="test"
debugDrawer={drawLine=function()end}
ColorF=function()return 0 end
local a=b.spots350.coolantJug
point(at(a[1],a[2],0))
local clear,kind,x,y=B.preview105(S)
assert(clear and kind=="floor" and math.abs(x-a[1])+math.abs(y-a[2])>.11)
assert(B.act(S,"use",0,aim))
assert(v.x==x and v.y==y and not S.grip10)
d.bay1000.items.test=nil
b.spots350=reload350(b.spots350)
b.tools350=reload350(b.tools350)
assert(G.view(d).moved350 and G.valid(d))
draw()
for _,k in ipairs(keys) do
 point(S.diagnosisTargets[k])
 assert(P.tray240(S,eye,f)==k,k)
end
local before=b.spots350
assert(not G.buy(d,99,fail) and b.spots350==before)
assert(G.buy(d,99,save) and not b.spots350 and G.owns350(d,"leak"))
b.spots350={invalid={0,1,2,3}}
assert(not G.valid(d))
print("PASS 5 starter tools, 8 upgrades, 17 pickup/rotate/place/retrieve cycles, meter reading, both pours with post-fill placement, persistence, recovery, old saves, failed purchases")
""")

