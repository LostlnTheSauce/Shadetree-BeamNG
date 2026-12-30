"""Target selection and lean lifecycle with isolated BeamNG vector stubs."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
src=Path("tests/place105.py").read_text()
vm.execute(src[src.index('local V={}'):src.index('function look(p)')])
for mod in ['assembly','tools1000','bay1000','wrench105']:
    vm.globals()['shadetree_'+mod]=vm.execute(Path('mod/lua/ge/extensions/shadetree',mod+'.lua').read_text())
vm.execute("""
local mod=shadetree_wrench105
local d={loc={carb=0,iron=0},links={fuel=true,vacuum=true,throttle=true,pump=true},bolts={3,3,3,3},rail={3,3,3,3,3,3,3,3}}
local s={data=d,rear1000=true,pos={},mount=vec3(0,0,0)}
local p=s.pos
p.carb=s.mount
p.fuel=vec3(.17,.1,.06)
for i=1,4 do p['bolt'..i]=vec3(i>2 and .08 or -.08,i%2==0 and .09 or -.09,0) end
local function score(v) return (v-vec3(.126,.09,.01)):length() end
local a,k=mod.target(s,score)
assert(a=="bolt" and k==4,"matching wrench extends reach")
s.bare10=true
assert(mod.target(s,score)~="bolt")
s.bare10=nil
assert(mod.target(s,function(v) return (v-vec3(0,0,.066)):length() end)=="lift")
assert(mod.target(s,function(v) return (v-p.fuel):length() end)=="link")
assert(not mod.target(s,function()return 99 end))
-- On the stand the throttle clip can lie within a nut's hit radius.
-- The exact nut still takes the wheel, and the nearby clip must remain usable.
do
 s.transfer={stage="stand"}
 p.throttle=p.bolt3+vec3(.03,0,0)
 local function hit(pos)
  return mod.target(s,function(v) return (v-pos-vec3(0,0,.01)):length() end)
 end
 local kind,key=hit(p.bolt3)
 assert(kind=="bolt" and key==3)
 kind,key=hit(p.throttle)
 assert(kind=="link" and key=="throttle")
 s.hoist140={};assert(not hit(p.bolt3));s.hoist140=nil
 s.transfer.stage="hoist";assert(not hit(p.bolt3))
 s.transfer=nil;p.throttle=nil
end
d.business={tools1000={v=1,tool="cordless",owned={cordless=true},size="1/2",torque=12}}
local function hit()return "bolt",1,p.bolt1 end
local B=shadetree_bay1000
assert(B.driver105(s,hit,-1)=="bolt/1")
assert(not B.driver105(s,hit,1))
d.bolts[1]=0
assert(not B.driver105(s,hit,-1))
-- Aiming at the rear 3/8 in cover bolt with a rail bolt inside the
-- 34 mm radius behind it must work, including a slightly raised head.
do
 local prev=core_camera
 core_camera={getPosition=function() return vec3(0,0,0) end,getForward=function() return vec3(0,1,0) end}
 s.ready1000=true;s.serviceTargets={}
 local cap={kind="service",id="bolt5",pos=vec3(.004,.46,0),level=3}
 shadetree_direct1000={pick=function()return cap end}
 local function rail()return "rail",5,vec3(.021,.54,0) end
 d.business.tools1000.size="3/8"
 assert(B.driver105(s,rail,-1)=="service/bolt5")
 cap.pos=vec3(.011,.46,0)
 assert(B.driver105(s,rail,-1)=="service/bolt5")
 d.business.tools1000.size="9/16"
 assert(not B.driver105(s,rail,-1))
 cap.pos=vec3(.023,.46,0)
 assert(B.driver105(s,rail,-1)=="rail/5")
 s.ready1000=nil;s.serviceTargets=nil;core_camera=prev
end
local pos=vec3(0,-1.5,0)
local function base(_,data) data.res={pos=pos,rot=Q,fov=55};return true end
local cam={update=base}
be={getPlayerVehicle=function()return {getID=function()return 42 end} end}
core_camera={getPosition=function()return pos end,getContextIdForPlayer=function()return 0 end,
 getCameraDataById=function()return {unicycle=cam} end}
assert(mod.press(s,'lean',true))
local frame={dtReal=.02}
for i=1,10 do cam:update(frame) end
assert(frame.res.fov==32 and frame.res.pos.y>pos.y and frame.res.pos.y<-.67)
mod.press(s,'lean',false);assert(cam.update==base)
local C=dofile("mod/lua/ge/extensions/shadetree/controls800.lua")
shadetree_mode800={active=function()return true end,busy=function()return false end}
gameplay_walk={isWalking=function()return true end}
shadetree_workshop={input800=function()return s end}
assert(C.input("lean",1))
C.input("lean",0)
for i=1,65 do cam:update(frame) end
assert(s.lean105 and frame.res.fov==32)
pos=vec3(0,1.5,0)
for i=1,10 do cam:update(frame) end
assert(frame.res.fov==55 and s.lean105)
pos=vec3(0,-1.5,0)
for i=1,10 do cam:update(frame) end
assert(frame.res.fov==32)
assert(C.input("lean",1) and cam.update==base and not s.lean105)
assert(C.input("lean",1))
pos=vec3(0,-3,0);cam:update(frame)
assert(cam.update==base and not s.lean105)
pos=vec3(0,-1.5,0)
assert(C.input("lean",1));s.tools={};cam:update(frame);s.tools=nil
assert(cam.update==base and not s.lean105)
assert(mod.press(s,'inspect',true));mod.release(s);assert(not s.inspect105)
-- Both shortcuts should reach Bay 2 with a parked jack. Neither changes
-- the project mount or exposes the project's intake fasteners.
local home=s.mount
s.mount=vec3(9,0,0)
s.bayMount090=home;s.bayCar=99;s.under={}
assert(C.input("leanQuick",1),"Q at customer fender")
for i=1,10 do cam:update(frame) end
assert(frame.res.fov==32 and s.mount.x==9 and not mod.target(s,score))
assert(C.input("lean",1) and cam.update==base)
assert(C.input("lean",1))
s.bayMount090=nil;cam:update(frame)
assert(not s.lean105 and cam.update==base)
s.mount=home
assert(C.input("leanQuick",1));assert(C.input("leanQuick",1) and cam.update==base)
s.under.hand="wheel";assert(not C.input("lean",1));s.under.hand=nil
s.posture155={roll={}}
assert(not C.input("leanQuick",1) and s.posture155.roll)

""")
print("PASS working view, tool priority, occlusion, linkage and powered stops")
