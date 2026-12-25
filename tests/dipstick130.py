"""Inspection off. Replay Uncle Vic's checks through the actual E dispatcher and mounted model positions."""
from pathlib import Path
from xml.etree import ElementTree as ET
import os,json,sys
from lupa.lua51 import LuaRuntime
src=Path('tests/jobs111.py').read_text()
setup=src[src.index('game=Path('):src.index('vm.execute("""\nshadetree_spark.sound')]
setup=setup.replace('scenarios tools1000','undercar performance running600 coach600 ownership600 career500 scenarios service600 clock600 career700 loft130 dipstick130 battery130 tools1000')
vm=LuaRuntime()
exec(setup)
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local A,D,B,M=shadetree_assembly,shadetree_direct1000,shadetree_bay1000,shadetree_maintenance
local S={data=assert(shadetree_scenarios.build(8)),rear1000=true,centre=vec3(0,0,0),
 rot=quatFromEuler(0,0,.6),standStage="vehicle",objects={},pos={},bare10=true}
local d=S.data
assert(d.bottom.oil==3.5 and d.bottom.coolant==55)
S.centre,S.rot=shadetree_loft130.home()
assert(shadetree_loft130.inside(S.centre))
S.loft130=true
S.mount=S.centre+S.rot*vec3(0,1.32,.82)
S.bench=S.centre+S.rot*vec3(2.15,.27,.9)
S.pos.pump=S.mount+S.rot*vec3(.20,.362,.030)
S.pos.nut=S.mount+vec3(0,0,.206*.62)
for i=1,8 do S.pos["rail"..i]=S.mount+S.rot*vec3(i<=4 and -.15 or .15,((i-1)%4-1.5)*.137,-.084) end
local eye,f=vec3(1,0,1),vec3(0,1,0)
core_camera={getPosition=function() return eye end,getForward=function() return f end}
local function aim() return nil end
local p,q,model,report={},{},{},nil
guihooks={trigger=function(name,data) assert(name=="ShadetreeFluid130") report=data end}
local function spawn(k,m) S.objects[k]=k;model[k]=m end
local function move(k,pt,rot) assert(S.objects[k] and pt.x and rot.w,k);p[k]=pt;q[k]=rot end
local function draw()
 assert(D.prepare(S))
 for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance,shadetree_battery130}) do
  mod.position(S,spawn,move,S.rot)
 end
 D.finish(S)
 assert(A.valid(d))
end
local function point(t,x,y,z)
 eye=t+S.rot*vec3(x or -1.03,y or .37,z or .73)
 f=(t-eye):normalized()
end
local n=0
local function use(id,ok,at)
 draw()
 point(at or assert(S.maintenanceTargets[id],id))
 local good,msg=B.act(S,"use",0,aim)
 assert(good==(ok~=false),id.." "..tostring(msg))
 assert(not S.inspect105)
 draw()
 n=n+1
end
draw()
for _,offset in ipairs({{-.9,.1,.73},{-.65,.2,.49},{.9,-.1,.62},{-.32,1.22,.78}}) do
 for _,id in ipairs({"dipstick","oilFill","coolantFill","oilJug","coolantJug"}) do
  local center=S.maintenanceTargets[id]
  for _,dx in ipairs({0,.015,-.015}) do
   for _,dy in ipairs({0,.015,-.015}) do
    point(center,unpack(offset))
    f=(center-eye+S.rot*vec3(dx,dy,0)):normalized()
    local h=D.pick(S,eye,f)
    assert(h and h.id==id,id.." got "..tostring(h and h.id))
   end
  end
 end
end
local t=S.maintenanceTargets
assert(not p.maintenance_trolley,"loft should use the fixed bench")
for id,y in pairs({oilJug=.61,coolantJug=.90}) do
 local base=p["maintenance_"..id]
 assert((base-S.centre-S.rot*vec3(-4.23,y,.003)):length()<.0001)
 assert((t[id]-base-q["maintenance_"..id]*vec3(0,-.058,.128)):length()<.0001)
end
assert((t.oilJug-S.mount):length()>2.25)
assert((p.maintenance_ring130+q.maintenance_ring130*vec3(.009,0,.031)-t.dipstick):length()<.0001)
assert((p.maintenance_oilCap130+q.maintenance_oilCap130*vec3(0,0,.024)-t.oilFill):length()<.0001)
assert((p.maintenance_waterCap130+q.maintenance_waterCap130*vec3(0,0,.004)-t.coolantFill):length()<.0001)
for i=1,4 do
 d.finish=d.finish or {};d.finish.style=i
 draw()
 local k="svc_cover1"
 local h=i==1 and .097 or i==4 and .124 or .099
 assert((p[k]+q[k]*vec3(0,-.216,h)-p.maintenance_oilCap130):length()<.00001)
end
S.fluidReading130={id=d.serial,rpm=860,coolantTemp=202}
use("dipstick",false)
S.fluidReading130.rpm=0
use("dipstick")
assert(S.fluids1000.stick and report.value==3.5 and report.mode=="dipstick")
assert((S.maintenanceTargets.dipstick-t.dipstick):length()>.10)
use("dipstick",true,t.dipstick);assert(not S.fluids1000.stick and not report.kind)
use("dipstick")
D.update(S,7.1);assert(not S.fluids1000.stick)
use("oilFill");assert(report.kind=="oil" and report.value==3.5)
use("oilJug")
assert(S.fluids1000.held=="oil" and not S.maintenanceTargets.coolantFill)
local function wrong(k)
 point(S.otherFluid130[k])
 local title,label=B.hint(S,aim)
 assert(label:find("Check level") or label:find("Swap"),label)
 assert(B.act(S,"use",0,aim))
 draw()
 assert(d.bottom.oil==3.5 and d.bottom.coolant==55)
end
wrong("coolantFill")
assert(S.fluids1000.held=="oil" and report.value==55)
wrong("coolantJug")
wrong("oilFill")
assert(S.fluids1000.held=="coolant" and report.value==3.5)
wrong("oilJug")
wrong("coolantJug")
assert(S.fluids1000.held=="coolant")
wrong("oilJug")
assert(S.fluids1000.held=="oil")
local neck=S.fillNeck130
use("oilFill",true,neck)
assert(S.fluids1000.pouring and not D.update(S,.32) and d.bottom.oil==4)
f=vec3(0,0,1)
assert(B.act(S,"use",0,aim) and not S.fluids1000.pouring)
use("oilFill")
assert(D.update(S,3) and S.fluids1000.held=="oil" and not S.fluids1000.pouring and report.mode=="full" and d.bottom.oil==5)
assert(B.act(S,"drop",1,aim) and not D.busy(S))
use("dipstick");assert(report.value==5)
use("coolantFill");assert(report.value==55)
use("coolantJug")
S.fluidReading130.coolantTemp=220
use("coolantFill",false)
S.fluidReading130.coolantTemp=150
use("coolantFill")
assert(D.update(S,3) and d.bottom.coolant==100 and report.mode=="full")
assert(S.fluids1000.held=="coolant" and not S.fluids1000.pouring)
assert(B.act(S,"drop",1,aim) and not D.busy(S))
use("coolantJug")
use("coolantFill",false)
assert(B.act(S,"drop",1,aim) and not D.busy(S))
assert(d.systems.charge==4 and d.systems.clog==92 and not d.links.vacuum)
assert(A.valid(d))
d.bottom.oil=0
d.bottom.drainOpen=true
use("oilJug")
assert(report.issue=="Replace the drain plug")
use("oilFill",false)
assert(B.act(S,"drop",1,aim))
d.bottom.drainOpen=nil
use("oilJug")
use("oilFill")
D.update(S,.1)
S.fluidReading130.rpm=900
assert(D.update(S,.1) and not S.fluids1000.pouring and report.issue:find("Switch off"))
print("PASS Left Out Back, "..n.." uses / 180 synthetic aim rays, all cap styles, stop, resume, blocked fill, full, no unrelated fixes")
""")
root=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((root/'main.materials.json').read_text())
for name in ('tube','ring','oilCap','waterCap','oilJug','coolantJug'):
    mesh=ET.parse(root/('stg_m4'+name+'130.dae'))
    assert all(tri.get('material') in materials for tri in mesh.findall('.//{*}triangles'))
print('PASS native material bindings for six new meshes')
