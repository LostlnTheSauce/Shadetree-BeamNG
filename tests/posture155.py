"""0.15.5 postures over a simulated walking camera: fender lean, crouch, creeper, safe exit, clear aim and stuck recovery.
Run from project root with lupa."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute("""
local v={}
v.__index=v
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},v) end
function v.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function v.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function v.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function v:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function v:length() return math.sqrt(self:dot(self)) end
-- Identity rotation: forward is +y.
rot={}
setmetatable(rot,{__mul=function(a,b) return b end})
-- Walls: a plane at y=wallY blocks rays heading +y; a ceiling at ceilZ blocks rays heading up.
wallY,ceilZ=nil,nil
function castRayStatic(o,d,max)
 local best=max
 if wallY and d.y>0 then local t=(wallY-o.y)/d.y if t>0 and t<best then best=t end end
 if ceilZ and d.z>0 then local t=(ceilZ-o.z)/d.z if t>0 and t<best then best=t end end
 if shelfZ and d.z<0 and o.z>shelfZ then local t=(shelfZ-o.z)/d.z if t>0 and t<best then best=t end end
 if d.z<0 then local t=(0-o.z)/d.z if t>0 and t<best then best=t end end
 return best
end
walk=true
local uni={pos=vec3(0,0,0),moved=0}
function uni:getJBeamFilename() return self.jbeam or "unicycle" end
function uni:getID() return 7 end
function uni:getPosition() return self.pos end
function uni:setPositionNoPhysicsReset(p) self.pos=p;self.moved=self.moved+1 end
player=uni
be={getPlayerVehicle=function() return player end}
gameplay_walk={isWalking=function() return walk end}
cam={update=function(self,data) data.res.pos=vec3(0,0,1.7);data.res.rot=rot;data.res.fov=70;return true end}
stock=cam.update
eye=vec3(0,0,1.7)
zoomToggles=0
core_camera={getPosition=function() return eye end,getContextIdForPlayer=function() return 0 end,
 getCameraDataById=function() return {unicycle=cam} end,unicycleZoomToggle=function() zoomToggles=zoomToggles+1 end}
function frame(n)
 local last
 for i=1,n or 1 do
  local data={res={},dt=.05}
  cam.update(cam,data)
  last=data.res
 end
 return last
end
""")
folder=Path('mod/lua/ge/extensions/shadetree')
src=(folder/'posture155.lua').read_text()
assert 'jsonWrite' not in src and 'business' not in src and 'setActive' not in src, "posture must not touch saves or the car"
lua.globals().M=lua.execute(src)
lua.execute('''
local function near(a,b,e) return math.abs(a-b)<(e or 1e-4) end
local S={mount=vec3(0,1.6,.9),centre=vec3(0,0,0),zoom=true}
-- Gating.
walk=false;assert(not M.set(S,"crouch"));walk=true
S.hand="nut";assert(not M.set(S,"crouch"));S.hand=nil
S.lean105=true;assert(not M.set(S,"fender"));S.lean105=nil
assert(not M.set(S,"prone"))
local far={mount=vec3(0,9,1),centre=vec3(0,0,0)};assert(not M.set(far,"crouch"))
far.bayMount090=S.mount
assert(M.set(far,"crouch") and far.posture155.focus==S.mount)
M.release(far)
-- Crouch: eye lowers to .95 m, stock zoom dropped, wrapper installed once.
assert(M.set(S,"crouch") and cam.update~=stock and zoomToggles==1 and S.zoom==nil)
local r=frame(40)
assert(near(r.pos.z,.95) and near(r.pos.y,0),r.pos.z)
local p,f,k=M.eye();assert(k=="crouch" and near(p.z,.95) and f.y==1)
-- Creeper falls back to crouch with nothing raised, then goes low with stands.
assert(M.cycle(S) and M.active(S)==nil)
r=frame(40);assert(cam.update==stock and near(r.pos.z,1.7),"stood back up and restored")
assert(M.set(S,"creeper") and M.active(S)=="crouch")
S.stands=true;assert(M.set(S,"creeper") and M.active(S)=="creeper")
r=frame(40);assert(near(r.pos.z,.38) and r.fov<=60)
-- Safe exit: picking up a part blends out and restores the stock camera, clearing state.
S.carry={};frame(1);assert(cam.update~=stock,"blends, no snap")
r=frame(40);assert(cam.update==stock and S.posture155==nil and near(r.pos.z,1.7));S.carry=nil
-- A fender top below the standing eye holds the creeper eye above it, going down and coming back up.
shelfZ=1.2
assert(M.set(S,"creeper"))
for i=1,10 do r=frame(1);assert(r.pos.z>=1.32-1e-6,r.pos.z) end
S.posture155=nil
for i=1,10 do r=frame(1);assert(r.pos.z>=1.32-1e-6,r.pos.z) end
assert(cam.update==stock);shelfZ=nil
-- Fender lean: eye eases toward focus but is held .12 m off a wall in front.
S.stands=nil
assert(M.toggleFender(S) and M.active(S)=="fender")
r=frame(40);assert(r.pos.y>.3 and r.fov==30 and r.pos.z>=1.05-1e-6,r.pos.y)
wallY=.4;r=frame(1);assert(r.pos.y>.2 and r.pos.y<.4-.1,r.pos.y);wallY=nil
-- Walking away more than 3.2 m releases.
S.mount=vec3(0,5,.9);S.posture155.focus=S.mount;frame(40);assert(cam.update==stock and M.eye()==nil)
S.mount=vec3(0,1.6,.9)
-- Leaving walking mid-posture releases.
assert(M.set(S,"crouch"));frame(5);walk=false;frame(40);assert(cam.update==stock);walk=true
-- Unload restores immediately.
assert(M.set(S,"crouch"));M.onExtensionUnloaded();assert(cam.update==stock)
M.release(S);assert(S.posture155==nil)
-- In chassis mode the floor jack has to be loaded. Rolling does not require stands.
function rot:inversed() return self end
shadetree_chassis={hubs=function() return {} end}
local car={under={rig350={}},centre=S.centre,rot=rot}
assert(not M.set(car,"creeper"))
car.under.lift="jack"
assert(M.set(car,"creeper") and car.posture155.roll)
M.key160("w",1)
r=frame(20)
assert(r.pos.y>.3 and near(r.pos.z,.225))
car.under.stands=true
car.grip10="newgear";car.data={bay1000={items={newgear={drive240="ratio410"}}}}
M.key160("w",0);M.key160("s",1)
r=frame(380)
assert(r.pos.y< -2.7 and car.posture155.roll,"rear of car reachable with gear")
M.key160("s",0);M.key160("d",1)
r=frame(140)
assert(r.pos.x>2 and car.posture155.roll,"can clear side of car")
local parked=car.board501
M.release(car)
assert(near(parked.x,r.pos.x) and near(parked.y,r.pos.y-.27),"board stays parked")
assert(cam.update==stock and not car.posture155)
-- Stuck watch.
assert(M.tick(S,.1,false)==nil)
for i=1,14 do assert(M.tick(S,.1,true)==nil) end
assert(M.tick(S,.2,true)=="stuck")
player.pos=vec3(0,.1,0);assert(M.tick(S,.1,true)==nil,"moving resets")
player.pos=vec3(0,0,-.5);assert(M.tick(S,.1,false)=="stuck","fell through floor")
-- Unstick: moves only the unicycle, onto the floor, away from a wall.
wallY=.5
S.under={lift="jack",hand="front"}
assert(not M.unstick(S))
S.under.hand=nil
assert(M.unstick(S));assert(S.under.lift=="jack");assert(player.moved==1 and near(player.pos.z,.05) and player.pos.y<.5)
-- Never moves a car.
player.jbeam="barstow";local ok=M.unstick(S);assert(not ok and player.moved==1);player.jbeam=nil
walk=false;assert(not M.unstick(S));walk=true
''')
print("posture155 ok")
