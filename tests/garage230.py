"""Probe real shed geometry, fixture orientation and first-person targets."""
from pathlib import Path
exec(Path("tests/shelf141.py").read_text().split("n=0")[0])
for name in ('clock600','shop','maintenance','diagnosis','hands','stand','handling700','loft130','service','performance','direct1000'):
    vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text(encoding="utf8"))
vm.globals().surface=ray
vm.execute("""
local L=shadetree_loft130
local c,q=vec3(-209.85,-28.45,120.92),quatFromDir(L.dir(),vec3(0,0,1))
local d=assert(shadetree_scenarios.build(10))
local S={data=d,rot=q,centre=c,objects={},loft130=true,rear1000=true,pos={}}
local function at(x,y,z) return c+q*vec3(x,y,z) end
local right,forward=q*vec3(1,0,0),q*vec3(0,1,0)
function castRayStatic(p,f,dist)
 local v=p-c
 return surface(v:dot(right),v:dot(forward),v.z,f:dot(right),f:dot(forward),f.z,dist)
end
local shown={}
local function spawn(k,m) S.objects[k]=m or k end
local function move(k,p,r) shown[k]={p,r} end
local function close(p,t) assert((p-t):length()<.001,tostring(p).." expected "..tostring(t)) end
assert(not L.blocked(5.24,5.13) and not L.blocked(2.35,2.90))
assert(L.blocked(6.46,5.23) and L.blocked(-6.22,7.48) and L.blocked(-6.11,5.73) and not L.blocked(-3.95,5.30) and not L.blocked(-3.55,-3.43))
S.mount=at(3.74,4.62,1.18)
shadetree_shop.place(S,c,spawn,move,d)
assert(not shown.desk and not shown.terminal)
close(shown.manual[1],at(6.44,5.92,.901))
local function hit(eye,p,id)
 local got=shadetree_hands.target(S,eye,(p-eye):normalized())
 assert(got==id,tostring(got).." wanted "..tostring(id))
end
hit(at(5.24,5.13,1.65),at(6.46,5.23,1),19)
hit(at(5.24,5.13,1.65),at(6.44,5.92,.88),20)
hit(at(2.35,2.90,1.65),at(2.73,3.89,1.19),9)
hit(at(-1.94,3.67,1.65),at(-1.94,4.65,1.19),nil)
shadetree_battery130.position(S,spawn,move,q)
shadetree_maintenance.position(S,spawn,move,q)
shadetree_diagnosis.position(S,spawn,move,q)
for _,k in ipairs({"battery130_charge130","p5tray","maintenance_oilJug","maintenance_coolantJug"}) do
 close(shown[k][2]*vec3(0,-1,0),right)
end
for _,k in ipairs({"oilJug","coolantJug"}) do
 local p=S.maintenanceTargets[k]
 for _,dy in ipairs({-.025,0,.025}) do
  local eye=at(-3.35,.77,1.68)
  local aim=(p+forward*dy-eye):normalized()
  assert(shadetree_service.aim(S,eye,aim,S.maintenanceTargets,.052)==k,k)
 end
end
for _,k in ipairs({"compression","leak","plug","timing","magnet","filter"}) do
 local eye=at(-3.55,3.7,1.65)
 local p=S.diagnosisTargets[k]
 close(shown["p5"..k][1],p)
 assert(shadetree_diagnosis.target(S,eye,(p-eye):normalized())==k,k)
end
local C=shadetree_battery130
local v={sku120="m4battery1",w=.25,l=.19,h=.18}
S.data.bay1000.items={unit_m4battery1=v}
S.grip10="unit_m4battery1"
local eye=at(-3.49,2.71,1.68)
local pad=at(-4.78,2.79,.98)
shadetree_systems.sound=function()end
assert(C.stationAction(S,eye,(pad-eye):normalized(),true))
assert(C.onPad(v) and v.yaw==-math.pi/2)
-- Use the standard walking ray to put a loose part down and retrieve
-- it from each tier. The old crosswise bench no longer blocks the aisle.
local B=shadetree_bay1000
S.bench=at(4.46,0,.9)
local piece={model="hex",label="test nut",w=.029,l=.029,h=.02,x=0,y=0,z=0,yaw=0,sleep=true}
S.data.bay1000.items={test=piece}
S.grip10="test"
for _,pos in ipairs({{-5.91,5.30,.9195},{-6.43,6.23,1.30}}) do
 local from=at(-4.86,pos[2],1.64)
 local to=at(unpack(pos))
 core_camera.getPosition=function()return from end
 core_camera.getForward=function()return (to-from):normalized()end
 local ok,why=B.act(S,"use",0,function()end)
 assert(ok and not S.grip10,why)
 close(at(piece.x,piece.y,piece.z),to)
 to=to+vec3(0,0,.01)
 assert(B.act(S,"use",0,function()end) and S.grip10=="test")
end
print("PASS rail bench placement and pickup at both heights")
print('PASS native workbench, manual, one hoist, inward charger and docking, diagnostic instruments, floor jug center and edge aims')
""")
