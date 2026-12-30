-- Persist only the mechanical record. World poses and mesh masks are session-local.
local M={}
local aim=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
M.run062=extensions and require("stgRun062") or dofile("mod/lua/common/stgRun062.lua")
M.roll070=extensions and require("stgRoll070") or dofile("mod/lua/common/stgRoll070.lua")
local masks={
 barstow_engine_v8_smallblock=true,
 barstow_radhose_v8=true,
 barstow_header_v8_cast_smallblock=true,
 barstow_header_v8_tubular_smallblock=true,
 barstow_valvecover_v8_smallblock_standard=true,
 barstow_valvecover_v8_smallblock_performance=true,
 barstow_valvecover_v8_smallblock_heavyduty=true
}
local function point(S,stage)
 if stage=="stand" and S.loft130 and S.rear1000 then local x,y=M.roll070.coords(S);return S.centre+S.rot*vec3(x,y,1.18) end
 if stage=="hoist" and S.loft130 then return S.centre+S.rot*vec3(0,2.96,1.57) end
 return S.centre+S.rot*(stage=="hoist" and vec3(-1.95,2.40,1.48) or (S.rear1000 and vec3(3.74,4.62,1.18) or vec3(-1.95,.78,1.18)))
end
local function usesGantry(S)
 return S and S.data and S.data.business and (S.data.business.careerSlot==10 or S.loft130 and S.rear1000) and not S.primary1000 and not S.truck700
end
-- The grips on the actual meshes, in local equipment coordinates. Moving a
-- station moves its control too. Avoid ray catches through the crankcase.
function M.handle130(S,eye,f)
 if not S or not S.rear1000 or not S.centre or not (S.transfer or S.loft130 and usesGantry(S)) or S.hand or S.grip10 or S.carry
   or S.computer or S.supplies or S.under and shadetree_direct1000.tied192(S) or S.orbit or S.coach or S.measure or S.tools or S.test806 or S.bench900 or S.cellOrigin
   or S.diagnosis and S.diagnosis.tool or S.fluids1000 and S.fluids1000.held or S.maintenance then return end
 local d=S.data.service
 local wall=shadetree_shortblock and shadetree_shortblock.panDepth099 and shadetree_shortblock.panDepth099(S,eye,f)
 local function hit(stage,x,y,z,r)
  local v=point(S,stage)+S.rot*vec3(x,y,z)-eye
  local t=v:dot(f)
  return t>.06 and t<2.2 and (v-f*t):length()<(stage=="stand" and .056 or r) and not (wall and wall<t)
    and (not castRayStatic or t<castRayStatic(eye,f,3)+.035)
    and not (d.stage=="stand" and aim.engineBetween(S,eye,f,t))
 end
 if d.stage=="stand" and (hit("stand",.232,-.63,-.34,.11) or hit("stand",-.198,-.63,-.34,.104)) then
  return 24,d.index%4==0 and "Flip stand 180°" or "Return stand upright"
 end
 local pendant=S.loft130 and hit("hoist",2.73,.93,-.38,.185)
 if usesGantry(S) and (pendant or not S.loft130 and (hit("hoist",.23,1.15,-.24,.17) or hit("hoist",.14,1.01,-.5,.125))) then
  if d.stage=="vehicle" then return 9,"Lift engine" end
  return 9,d.stage=="stand" and "Hoist engine from stand" or d.toCar130 and "Lower engine into car" or "Lower engine onto stand"
 end
 if usesGantry(S) and d.stage=="hoist" and d.toCar130 and (hit("stand",.232,-.63,-.34,.11) or hit("stand",-.198,-.63,-.34,.104)) then
  return 9,"Return engine to stand",true
 end
end
local function mask(S,v)
 local data=core_vehicle_manager.getVehicleData(S.id)
 local alpha={}
 for _,f in pairs(data and data.vdata and data.vdata.flexbodies or {}) do
   local name=f.mesh
   if masks[name] and not alpha[name] then
     local value=v:getMeshAlpha(name)
     if type(value)=="number" then alpha[name]=value end
   end
 end
 if not alpha.barstow_engine_v8_smallblock then return end
 return alpha
end
-- Rotate about the rear trunnion. Reconstruct from the saved index to avoid drift.
local function pose(S)
 local t,d=S.transfer,S.data.service
 S.standStage=nil
 t.stage,t.index=d.stage,d.index
 t.rot=S.rot
 t.mount=point(S,d.stage)
 if d.stage=="stand" and d.index~=0 then
   local angle=d.index*math.pi/4
   local arm=vec3(0,0,.34)
   local pivot=t.mount-S.rot*arm
   t.rot=quatFromDir(S.rot*vec3(0,1,0),S.rot*vec3(math.sin(angle),0,math.cos(angle)))
   t.mount=pivot+t.rot*arm
 end
end
M.pose070=pose
function M.point183(S) return point(S,"stand") end
function M.finish(S,v)
 if not S or not S.transfer then return end
 local t=S.transfer
 S.transfer=nil
 S.standStage=nil
 if v and t.alpha and v:getJBeamFilename()=="barstow" then
   for name,alpha in pairs(t.alpha) do v:setMeshAlpha(alpha,name,false) end
 end
end
local function attach(S,v)
 if not S.centre then return false,"Return to the garage to service the detached engine" end
 local t=S.transfer or {}
 if v and not t.alpha then
   t.alpha=mask(S,v)
   if not t.alpha then return false,"353 engine mesh unavailable" end
   for name in pairs(t.alpha) do v:setMeshAlpha(0,name,false) end
 end
 S.hold=nil
 S.transfer=t
 pose(S)
 return true
end
-- The crane handle is well away from the grille. Use the existing vehicle
-- latch and lift assist so the driver can see the bay before lowering the V8.
local function openBay(v)
 if v and v.queueLuaCommand and v:getJBeamFilename()=="barstow" then
  v:queueLuaCommand([[for _,name in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
   local latch=controller.getControllerSafe(name)
   if latch and latch.detachGroup then latch.detachGroup() end
  end
  if stgCarb and stgCarb.popHood1000 then stgCarb.popHood1000() end]])
 end
end
function M.resume(S,v)
 if not S or not shadetree_assembly.valid(S.data) then return false,"Check saved engine record" end
 if S.data.service.stage=="vehicle" then M.finish(S,v);return true end
 local ok,msg=attach(S,v)
 if ok and usesGantry(S) and S.data.service.toCar130 then openBay(v) end
 return ok,msg
end
function M.check140(S,v)
 if M.run062.connected(S) then return false,"Disconnect the battery, fuel and radiator on the run stand" end
 if not S or not v or not S.centre then return false,"Open the garage first" end
 if S.hand or S.grip10 or S.carry then return false,"Set down the part first" end
 if v:getVelocity():length()>.15 then return false,"Stop the car first" end
 if not shadetree_assembly.valid(S.data) then return false,"Check saved engine record" end
 local d=S.data.service
 if usesGantry(S) and (d.stage=="stand" or d.stage=="hoist" and (not d.toCar130 or S.return130)) then
  local near,why=M.roll070.reach(S)
  if not near then return false,why end
 end
 if d.stage=="vehicle" or d.stage=="hoist" and (not d.toCar130 or S.return130) then return true end
 if not S.transfer then return false,"Reopen the garage first" end
 if d.index~=0 then return false,"Return the block upright with the silver crossbar" end
 local p=shadetree_performance
 local why=p and p.raised(S.data) and p.clearance(S.data)
 if why then return false,why end
 return true
end
function M.toggle(S,v)
 if not S or not v or not S.centre then return false,"Open the garage first" end
 local ready,why=M.check140(S,v)
 if not ready then return false,why end
 local d=S.data.service
 if d.stage=="vehicle" and S.bay100 then return false,"The hoist is over bay 1. Trade bays first." end
 if d.stage=="vehicle" then
   local allowed,why=shadetree_assembly.canLift(S.data)
   if not allowed then
     S.liftGuide="remove"
     return false,why,true
   end
   d.stage="hoist"
   local ok,msg=attach(S,v)
   if not ok then d.stage="vehicle";return false,msg end
   S.liftGuide=nil
   return true,"353 on hoist / repeat for engine stand"
 end
 if not S.transfer then return false,"Reopen the garage first" end
 if d.stage=="hoist" and (not d.toCar130 or S.return130) then
   d.toCar130=nil
   d.stage="stand"
   pose(S)
   return true,"353 on engine stand / return upright to reinstall"
 end
 if usesGantry(S) and d.stage=="stand" then
   d.toCar130=true
   d.stage="hoist"
   openBay(v)
   pose(S)
   return true,"Engine on the crane   /   E at the red handle to lower into the bay"
 end
 d.toCar130=nil
 d.stage="vehicle"
 M.finish(S,v)
 S.liftGuide="install"
 return true,"353 reinstalled / reconnect and tighten mounts"
end
function M.rotate(S,delta)
 if M.run062.connected(S) then return false,"Disconnect the battery, fuel and radiator on the run stand" end
 if not S or not S.transfer or S.transfer.stage~="stand" then return false,"Mount the engine on the stand first" end
 if S.hand then return false,"Put the tool or part down first" end
 if delta~=1 and delta~=-1 and delta~=4 and delta~=3 then return false,"Use a single index step" end
 local d=S.data.service
 if S.rear1000 and delta==4 and d.index%4~=0 then d.index=0 else d.index=(d.index+delta)%8 end
 pose(S)
 return true,"Stand index "..(45*d.index).." degrees"
end
function M.position(S,v,spawn,move)
 if not S or not S.centre or not S.objects then return end
 if not S.objects.engineStand then
   spawn("engineStand")
   spawn("shopCrane")
   spawn("longblock",S.data and S.data.yardPrice and "yardBlock" or "longblock")
   spawn("liftChains")
   move("engineStand",point(S,"stand"),S.rot)
   move("shopCrane",point(S,"hoist"),S.rot)
 end
 local t=S.transfer
 local stage=t and t.stage or "vehicle"
 local deployed=S.transfer~=nil or not not S.service
 if S.loft130 and shadetree_gantry140 then shadetree_gantry140.draw(S,spawn,move) end
 M.run062.position(S,point(S,"stand"),S.rot,spawn,move)
 if S.standStage==stage and S.equipment901==deployed and not S.hoist140 then return end
 S.equipment901=deployed
 local hidden=S.centre-vec3(0,0,20)
 move("shopCrane",not S.loft130 and deployed and not (S.rear1000 and stage=="stand" and not usesGantry(S)) and point(S,"hoist") or hidden,S.rot)
 move("engineStand",(deployed or S.loft130 and S.rear1000) and point(S,"stand") or hidden,S.rot)
 move("longblock",t and t.mount or hidden,t and t.rot or S.rot)
 move("liftChains",not S.loft130 and stage=="hoist" and t.mount or hidden,S.rot)
 S.standStage=stage
end
return M
