-- 0.15.5 working postures over the stock walking camera. The creeper parks in garage coordinates. Never moves the car.
-- Fender lean, crouch and creeper only move the eye. Unstick moves the player's unicycle alone.
local M={}
local z=vec3(0,0,1)
local cam,original,wrapped
local view={kind=nil,blend=0,pos=nil,f=nil}
local heights={crouch=.95,creeper=.38}
local function clamp(v,a,b) return math.max(a,math.min(v,b)) end
local function walking() return gameplay_walk and gameplay_walk.isWalking() end
local function floor(S,pos) return S.road170 and S.road170.floor.z or S.centre and S.centre.z or pos.z-1.65 end
local function ridingWithPart(S)
 local o=S.grip10 and S.data and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 local small=shadetree_bay1000 and shadetree_bay1000.small150
 return S.posture155 and S.posture155.roll and o and (o.drive240 or o.at060 or small and small(S,S.grip10,o))
end
local function blocked(S)
 return not S or S.hand or S.carry or S.computer or S.orbit or S.measure or S.spray or S.truck700 or S.grip10 and not ridingWithPart(S) or S.lifting or (S.transfer and (type(S.transfer)~="table" or S.transfer.stage~="stand")) or S.hoist140
end
local function lowOk(S) return S.under and S.under.lift or S.postLift or S.stands or (S.data and S.data.service and S.data.service.stage=="vehicle") end
local keys={}
function M.key160(k,v)
 if k then
  if v~=0 and Engine and Engine.isProgramFocused and not Engine.isProgramFocused() then return end
  keys[k]=v
 else keys={} end
end
local function supported(S)
 local u=S.under
 return u and not S.lifting and (u.lift=="post" or u.stands or u.rig350 and u.lift=="jack")
end
local function garage(S)
 return S.data and shadetree_undercar.ensure(S.data) or S
end
local function board(S)
 return garage(S).board501 or {x=1.09,y=.83,a=0}
end
local function neck(a) return -.27*math.sin(a),.27*math.cos(a) end
local function returnPitch()
 if view.savedPitch and cam and cam.rotVec then cam.rotVec.y=view.savedPitch end
 view.savedPitch,view.deckPitch,view.autoPitch=nil,nil,nil
end
local function detach()
 keys={}
 returnPitch()
 if cam and cam.update==wrapped then cam.update=original end
 cam,original,wrapped=nil,nil,nil
 view.kind,view.blend,view.pos,view.f,view.last=nil,0,nil,nil,nil
end
function M.release(S)
 detach()
 if S then S.posture155=nil end
end
M.onExtensionUnloaded=detach
M.onClientEndMission=detach
local function unicycle()
 local v=gameplay_walk and gameplay_walk.getPlayerUnicycle and gameplay_walk.getPlayerUnicycle() or be:getPlayerVehicle(0)
 if v and v.getJBeamFilename and v:getJBeamFilename()=="unicycle" then return v end
end
-- Keep the eye a hand's width off any surface between the standing eye and the posture eye.
local function clear(from,to)
 local d=to-from
 local n=d:length()
 if n<1e-4 then return to end
 local dir=d*(1/n)
 local hit=castRayStatic(from,dir,n+.12)
 if hit and hit<n+.12 then return from+dir*math.max(0,hit-.12) end
 return to
end
local function shape(S,p,res,dt)
 local pos,f=res.pos,res.rot*vec3(0,1,0)
 local base=floor(S,pos)
 local goal=pos
 local fov=res.fov
 if p.roll then
  local r=p.roll
  local v=S.rot:inversed()*f
  local l=math.sqrt(v.x*v.x+v.y*v.y)
  if l>.05 then r.fx,r.fy=v.x/l,v.y/l end
  local along,side=(keys.w or 0)-(keys.s or 0),(keys.d or 0)-(keys.a or 0)
  local speed=math.min(.06,dt)*.86/math.max(1,math.sqrt(along*along+side*side))
  local dx,dy=speed*(r.fx*along+r.fy*side),speed*(r.fy*along-r.fx*side)
  if dx~=0 or dy~=0 then
   -- Sweep at cushion height against the actual shop walls. The car and
   -- stands do not create an invisible rectangle around the work area.
   local from=r.origin+S.rot*vec3(r.x,r.y,.14)
   local step=S.rot*vec3(dx,dy,0)
   local reach=step:length()+.12
   if (castRayStatic(from,step*(1/step:length()),reach) or reach)>=reach then
    r.x,r.y=r.x+dx,r.y+dy
    local x,y=neck(r.a)
    r.park.x,r.park.y=r.x-x,r.y-y
   end
  end
  goal=r.origin+S.rot*vec3(r.x,r.y,.225)
  return goal,math.min(fov,70),f
 elseif p.kind=="fender" then
  local r=p.focus-pos
  local dist=r:dot(f)
  local reach=clamp(dist-.55,0,.70)
  -- Drop toward the fender line, but never below a stooped head height.
  goal=pos+f*reach
  goal.z=math.max(base+1.05,math.min(goal.z,p.focus.z+.45))
  fov=math.min(fov,30)
 else
  goal=vec3(pos.x,pos.y,math.min(pos.z,base+heights[p.kind]))
  if p.kind=="creeper" then
   local side=vec3(f.x,f.y,0)
   if side:length()>.1 then
    local flat=side*(1/side:length())
    local drop=clear(pos,goal)
    if drop.z<=base+.45 then goal=clear(drop,drop+flat*.38) end
   end
   fov=math.min(fov,60)
  end
 end
 return clear(pos,goal),fov,f
end
local function valid(S,p,pos)
 return walking() and not blocked(S) and p and (p.roll and S.under or not p.roll and (p.focus-pos):length()<=3.2 and (p.kind~="creeper" or lowOk(S)))
end
local function attach(S)
 if cam and cam.update==wrapped then return true end
 local v=be:getPlayerVehicle(0)
 if not v or not core_camera.getCameraDataById then return false end
 local views=core_camera.getCameraDataById(v:getID(),core_camera.getContextIdForPlayer(0))
 cam=views and views.unicycle
 if not cam or not cam.update then cam=nil;return false end
 original=cam.update
 local base=original
 wrapped=function(self,data)
  local ok=base(self,data)
  if not ok then return ok end
  local res=data.res
  local p=S.posture155
  local live=valid(S,p,res.pos)
  local step=math.min(.05,data.dtReal or data.dt or .016)*4
  -- The player normally boards looking down at the cushion. Ease the stock
  -- walking camera up toward the car once. A manual pitch change always wins.
  if live and p.roll and self.rotVec and self.rotVec.y and not data.openxrSessionRunning then
   if not view.savedPitch then
    view.savedPitch=self.rotVec.y
    view.autoPitch=view.savedPitch
    view.deckPitch=math.max(view.savedPitch,S.under.stands and 236 or 252)
   end
   if view.autoPitch and math.abs(self.rotVec.y-view.autoPitch)<.05 then
    view.autoPitch=math.min(view.deckPitch,view.autoPitch+step*34)
    self.rotVec.y=view.autoPitch
   else view.autoPitch=nil end
  elseif view.savedPitch then returnPitch() end
  view.blend=clamp(view.blend+(live and step or -step),0,1)
  if live then view.kind=p.kind;view.last=p end
  local q=live and p or view.last
  if view.blend<=0 or not q then
   view.pos,view.f=nil,nil
   if not live then S.posture155=nil;detach() end
   return ok
  end
  local goal,fov,f=shape(S,q,res,live and (data.dtReal or data.dt or .016) or 0)
  -- Ease in and out. Each blended eye is re-cleared from the standing eye, so it never passes through a fender or sill.
  if q.roll then
   -- Drop beside the rocker before rolling under. Never teleport the vehicle or walking avatar.
   local low=vec3(res.pos.x,res.pos.y,goal.z)
   local b=clamp(view.blend*2,0,1)
   res.pos=res.pos+(low-res.pos)*b+(goal-low)*clamp(view.blend*2-1,0,1)
  else res.pos=clear(res.pos,res.pos+(goal-res.pos)*view.blend) end
  res.fov=res.fov+(fov-res.fov)*view.blend
  view.pos,view.f=res.pos,f
  return ok
 end
 cam.update=wrapped
 return true
end
function M.active(S) return S and S.posture155 and S.posture155.kind or nil end
function M.eye()
 if view.pos and view.blend>0 then return view.pos,view.f,view.kind end
end
function M.set(S,kind,focus,physical)
 if not kind then
  if S then S.posture155=nil end
  return true,"Standing"
 end
 if not heights[kind] and kind~="fender" then return false,"Unknown posture" end
 if not S or not walking() then return false,"Step out of the car first" end
 if blocked(S) then return false,"Set down what you are holding first" end
 if S.lean105 then return false,"Release the engine lean first" end
 if kind=="creeper" and (S.road170 or not S.under and not lowOk(S)) then kind="crouch" end
 local roll
 if kind=="creeper" and S.under then
  if S.under.hand then return false,"Set down the part first" end
  if not physical and not supported(S) then return false,"Raise the car with the floor jack or lift first" end
  local g=garage(S)
  local pose=board(S)
  local x,y=neck(pose.a)
  focus=core_camera.getPosition()
  local eye=S.rot:inversed()*(focus-S.centre)
  if (eye.x-pose.x)^2+(eye.y-pose.y)^2>2.6^2 then
   return false,string.format("Walk closer to the creeper   /   %.1f m away",math.sqrt((eye.x-pose.x)^2+(eye.y-pose.y)^2))
  end
  g.board501=pose
  roll={origin=S.centre,x=pose.x+x,y=pose.y+y,fx=0,fy=1,a=pose.a,park=pose}
 end
 if not focus and S.bayMount090 then
  local pos=core_camera.getPosition()
  if not S.mount or (S.bayMount090-pos):length()<(S.mount-pos):length() then focus=S.bayMount090 end
 end
 focus=focus or S.mount
 if not focus then return false,"Walk up to the car or stand" end
 if (focus-core_camera.getPosition()):length()>3.2 then return false,"Move closer" end
 if S.zoom then core_camera.unicycleZoomToggle(0);S.zoom=nil end
 S.posture155={kind=kind,focus=focus,roll=roll}
 if not attach(S) then S.posture155=nil;return false,"Camera unavailable" end
 if roll then return true,"WASD   Roll   /   Mouse   Look   /   Esc   Roll out" end
 return true,({fender="Leaning over the fender",crouch="Crouching",creeper="On the creeper   /   look up to work"})[kind]
end
function M.board160(S,spawn,move)
 local k="creeper160"
 if not S.centre or not S.rot or not S.data then return end
 if not S.objects[k] then spawn(k,"u5creeper160") end
 local u=S.under
 local held=u and u.hand=="board501"
 local pose=board(S)
 if held then pose=shadetree_undercar.floor501(S) or pose end
 local pos=S.centre+S.rot*vec3(pose.x,pose.y,0)
 local rot=S.rot*quatFromEuler(0,0,pose.a)
 -- The eye is only 5 cm above the cushion. Hide the local rider's board
 -- while the camera is on it so looking down never hides a nearby part.
 local riding=S.posture155 and S.posture155.roll
 move(k,riding and view.pos and pos-z*30 or pos,rot)
 local free=not (u and u.hand or riding)
 S.board160=free and {creeper160=pos+z*.115,handle501=pos+rot*vec3(0,-.34,.10)} or nil
 if S.underTargets then
  S.underTargets.creeper160=free and S.board160.creeper160 or nil
  S.underTargets.handle501=free and S.board160.handle501 or nil
 end
end
function M.cycle(S,focus)
 local k=M.active(S)
 local nxt=k==nil and "crouch" or k=="crouch" and S and lowOk(S) and "creeper" or nil
 return M.set(S,nxt,focus)
end
function M.toggleFender(S,focus)
 if M.active(S)=="fender" then return M.set(S,nil) end
 return M.set(S,"fender",focus)
end
-- Stuck watch: input held but the unicycle does not move, or the feet fell through the floor.
local watch={t=0}
function M.tick(S,dt,moving)
 local v=walking() and unicycle()
 if not v then watch.t,watch.p=0,nil;return end
 local p=v:getPosition()
 if S and S.centre and p.z<(S.road170 and S.road170.floor or S.centre).z-.3 then return "stuck" end
 if not moving or S and S.posture155 and S.posture155.roll then watch.t,watch.p=0,nil;return end
 if not watch.p or (p-watch.p):length()>.04 then watch.t,watch.p=0,p;return end
 watch.t=watch.t+(dt or 0)
 if watch.t>=1.5 then return "stuck" end
end
local directions={}
for i=0,7 do directions[i+1]=vec3(math.sin(i*math.pi/4),math.cos(i*math.pi/4),0) end
local function openRay(p,dir,r)
 return (castRayStatic(p,dir,r) or r)>=r
end
-- Static rays miss the project, truck and customer cars. Snapshot once per
-- request, never per frame. Test a standing player's volume in each box.
local function nearbyVehicles(v)
 local boxes={}
 if be and be.getObjectCount and be.getObject then
  for i=0,be:getObjectCount()-1 do
   local obj=be:getObject(i)
   if obj and obj:getID()~=v:getID() and obj.getSpawnWorldOOBB then
    local b=obj:getSpawnWorldOOBB()
    if b then boxes[#boxes+1]=b end
   end
  end
 end
 return boxes
end
local function landing(S,q,boxes)
 local h=castRayStatic(q+z*1.1,z*-1,1.48)
 if not h or h<1 or h>=1.48 then return end
 q=q+z*(1.15-h)
 if S and S.loft130 and S.centre and S.rot and shadetree_loft130 then
  local rel=q-S.centre
  if shadetree_loft130.blocked(rel:dot(S.rot*vec3(1,0,0)),rel:dot(S.rot*vec3(0,1,0)),S) then return end
 end
 if not openRay(q,z,1.8) then return end
 for _,b in ipairs(boxes) do
  local delta=q+z*.85-b:getCenter()
  local half=b:getHalfExtents()
  local function within(axis,r)
   return math.abs(delta:dot(axis))<r+.29+.85*math.abs(axis.z)
  end
  if within(b:getAxis(0),half.x) and within(b:getAxis(1),half.y) and within(b:getAxis(2),half.z) then return end
 end
 for _,dir in ipairs(directions) do
  local foot=castRayStatic(q+dir*.24+z*.19,z*-1,.44)
  if not foot or foot<.14 or foot>=.40 then return end
  if not openRay(q+z*.24,dir,.30) or not openRay(q+z*1.1,dir,.30) then return end
 end
 return q
end
function M.unstick(S)
 local v=walking() and unicycle()
 if not v then return false,"Only works on foot" end
 if S and (S.hoist140 or S.lifting or S.roll070 or S.chest095 or S.tripod070 or S.under and S.under.hand
    or S.hand or S.carry or S.grip10 or S.spray or S.coach and S.coach.held or S.fluids1000 and S.fluids1000.held
    or S.diagnosis and S.diagnosis.tool or S.maintenance and (S.maintenance.held or S.maintenance.pouring)) then
  return false,"Set down the load and stop moving equipment first"
 end
 local p=v:getPosition()
 if S and S.centre and (p-S.centre):length()<12 then
  p=vec3(p.x,p.y,S.centre.z+.05)
 end
 local boxes=nearbyVehicles(v)
 -- Prefer an ordinary step. A trapped player can clear a low rim on
 -- the second pass, but never cross a full-height wall or a closed door.
 for pass=1,2 do
  for _,r in ipairs(pass==1 and {.55,.95,1.35} or {.95,1.35,1.8,2.25}) do
   for _,dir in ipairs(directions) do
    if openRay(p+z*1.25,dir,r) and (pass==2 or openRay(p+z*.25,dir,r)) then
     local q=landing(S,p+dir*r,boxes)
     if q then
      M.release(S)
      if v.setClusterPosRelRot and v.getRefNodeId and v.applyClusterVelocityScaleAdd then
       local id=v:getRefNodeId()
       v:setClusterPosRelRot(id,q.x,q.y,q.z,0,0,0,1)
       v:applyClusterVelocityScaleAdd(id,0,0,0,0)
      elseif v.setPositionNoPhysicsReset then v:setPositionNoPhysicsReset(q) else v:setPosition(q) end
      watch.t,watch.p=0,nil
      return true,"Moved to clear ground"
     end
    end
   end
  end
 end
 return false,"No clear ground within reach"
end
return M
