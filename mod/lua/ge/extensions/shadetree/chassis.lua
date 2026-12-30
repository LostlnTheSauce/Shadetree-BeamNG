-- Standalone Lua fixtures run outside the BeamNG module search path.
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local M={wheelFace240=profile.wheelFace,lugRadius240=profile.lugRadius,valveRadius240=profile.valveRadius}
M.jack350=extensions and require("shadetreeJack350") or dofile("mod/lua/common/shadetreeJack350.lua")
local up=vec3(0,0,1)
local function car(S) return scenetree.findObjectById(S.id) end
function M.hubs(S)
 local v=car(S)
 if not v or v:getWheelCount()~=4 then return {} end
 local a,out={},{}
 local x,y=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 for i=0,3 do
  local n=v:getWheelAxisNodes(i)
  local pos=(v:getNodePosition(n[1])+v:getNodePosition(n[2]))*.5
  a[i+1]={p=v:getPosition()+pos,long=pos:dot(y),side=pos:dot(x)}
 end
 table.sort(a,function(l,r) return l.long>r.long end)
 for j=1,3,2 do
  local l,r=a[j],a[j+1]
  if l.side>r.side then l,r=r,l end
  out[j],out[j+1]=l.p,r.p
 end
 return out
end
local function orientation(v) return quatFromDir(v:getDirectionVector(),v:getDirectionVectorUp()) end
local function pose(v,p,target)
 local id=-1
 local q=orientation(v):inversed()*target
 v:setClusterPosRelRot(id,p.x,p.y,p.z,q.x,q.y,q.z,q.w)

end
function M.lift(S,h,pump)
 local v=car(S)
 -- Rapid scroll ticks may add strokes to the same moving ram, never switch lifts.
 local stroke=pump and h<=.36 and S.under and S.under.lift=="jack" and S.liftBase
 if not v or not S.centre or S.lifting and not stroke or h<0 or h>1.75 then return false,"Check the lifting points" end
 if not S.liftBase then
  if v:getVelocity():length()>.24 then return false,"Set the parking brake first" end
  S.liftRot=orientation(v);S.liftBase=vec3(v:getPosition());S.raise=0
  v:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1);obj:setGravity(0)")
 end
 S.liftTo=h;S.lifting=true
 return true,"Keep clear of the lift"
end
function M.lower(S)
 if not S or not S.liftBase then return end
 local v=car(S)
 if v then
  S.settling=1
  v:queueLuaCommand("obj:setGravity("..tostring(core_environment.getGravity())..")")
 end
 S.raise=0;S.lifting=nil;S.liftBase=nil;S.liftTo=nil;S.ground350=nil
end
function M.tick(S,dt)
 if not S.liftBase then return end
 local v=car(S);if not v then return end
 local delta=S.liftTo-S.raise
 local step=math.min(dt,.05)*.84
 S.raise=S.raise+math.max(-step,math.min(step,delta))
 -- Hand gravity back only once the tires are within a centimetre of the floor.
 if S.liftTo==0 and (S.ground350 or v:getPosition().z-S.liftBase.z<.01) then
  M.lower(S)
  M.jack350.tick(S,dt)
  return
 end
 if math.abs(delta)<=step then
  S.lifting=nil;S.raise=S.liftTo
  if S.raise==0 then S.lifting=true;S.ground350=true end
 end
 local p=S.liftBase+up*S.raise
 pose(v,p,S.liftRot)
 M.jack350.tick(S,dt)
end
local function child(t,id)
 if t.children and t.children[id] then return t.children[id] end
 for k,b in pairs(t.children or {}) do
  if b.id==id then return b end
  local x=child(b,id);if x then return x end
 end
end
local function collect(v,t,out)
 for _,name in ipairs(t.highlightMeshes or {}) do
  if out[name]==nil then
   local alpha=v:getMeshAlpha(name)
   if type(alpha)=="number" then out[name]=alpha;v:setMeshAlpha(0,name,false) end
  end
 end
 for _,b in pairs(t.children or {}) do collect(v,b,out) end
end
function M.mask(S,show)
 local v=car(S);if not v then return end
 if show then
  for name,a in pairs(S.hiddenWheels or {}) do v:setMeshAlpha(a,name,false) end
  S.hiddenWheels=nil;S.native240=nil
 elseif not S.hiddenWheels then
  local data=core_vehicle_manager.getVehicleData(S.id)
  local root=data and data.config and data.config.partsTree
  if not root then return end
  S.hiddenWheels={}
  for _,id in ipairs(profile.maskSlots) do
   local t=child(root,id)
   if t then collect(v,t,S.hiddenWheels) end
  end
 end
end
local function wheelSet(S,data)
 local root=data.config and data.config.partsTree
 local rows=data.vdata.flexbodies
 local cache={snapshot=S.hiddenWheels,rows=rows,root=root,visible={},corners={}}
 local used={}
 for _,body in pairs(rows) do
  local name=body.mesh
  local alpha=name and S.hiddenWheels[name]
  if type(alpha)=="number" and alpha>0 and body.meshLoaded then
   local kind=profile.mesh500[body.originalMesh or name:gsub("D+$","")] or (name:match("^wheel_%d") or name:match("^steelwheel_")) and "rim"
    or name:match("^tire_") and "tread" or name:match("^gavril_hubcap_") and "cap"
   local i=kind and profile.corner(body,data.vdata.nodes)
   if i then
    local slot=cache.corners[i] or {names={},caps={}}
    cache.corners[i]=slot
    if slot[kind] or used[name] then
     slot.invalid=true
     if used[name] then used[name].invalid=true end
    else
     used[name]=slot
     slot[kind]=body.originalMesh or name:gsub("D+$","")
     slot.names[#slot.names+1]=name
     if kind=="cap" then slot.caps[name]=true end
    end
   end
  end
 end
 for i,slot in pairs(cache.corners) do
  local w=root and child(root,profile.wheelSlot(i))
  -- The same tread mesh can represent different compounds. Require the
  -- actual tire choice in addition to matching rim, tire and hubcap meshes.
  if not w or slot.invalid or not slot.rim or not slot.tread then cache.corners[i]=nil
  else slot.wheel=w end
 end
 return cache
end
local function matches(slot,d,i,n)
 local _,option=profile.resolve(d,i,n)
 if slot.option~=option or slot.number410~=n then
  slot.number410=n
  slot.option=option
  slot.spec=profile.parts(d,i,n)
 end
 local spec=slot.spec
 if not spec or spec.mesh~=slot.rim or spec.tread~=slot.tread then return false end
 local w=slot.wheel
 local t=child(w,spec.tireSlot)
 if not t or t.chosenPartName~=spec.tire or w.chosenPartName~=spec.wheel then return false end
 if not spec.cap then return not slot.cap end
 local cap=child(w,spec.capSlot)
 return cap and cap.chosenPartName==spec.cap and slot.cap==profile.capMesh
end
local function reveal(v,slot,hidden,on,bare)
 for _,name in ipairs(slot.names) do
  local want=on and not (bare and slot.caps[name]) and hidden[name] or 0
  v:setMeshAlpha(want,name,false)
  local current=v:getMeshAlpha(name)
  if type(current)~="number" or math.abs(current-want)>.01 then return false end
 end
 return true
end
-- Reuse complete rendered assemblies when remote, including on partially
-- disassembled previews. Native caps and baked lugs cannot be worked on.
-- Switch the whole corner to the authored assembly before any valve or lug
-- can enter the 2.6 m tool reach. Hysteresis avoids flashing at the boundary.
function M.nativeWheels240(S,hubs,c)
 if not S.id or not shadetree_running600 or not core_vehicle_manager then return end
 local v=car(S)
 if not v or not v.getJBeamFilename or v:getJBeamFilename()~=profile.id then return end
 if not S.hiddenWheels or S.underSnapshot~=S.hiddenWheels then
  if shadetree_undercar and shadetree_undercar.hideBare then shadetree_undercar.hideBare(S,v) end
 end
 local cache=S.native240
 if not S.hiddenWheels or S.underSnapshot~=S.hiddenWheels then return end
 local data=core_vehicle_manager.getVehicleData(S.id)
 local rows=data and data.vdata and data.vdata.flexbodies
 if not cache or cache.snapshot~=S.hiddenWheels or cache.rows~=rows or cache.root~=(data and data.config and data.config.partsTree) then
  if cache and cache.snapshot==S.hiddenWheels then
   for i in pairs(cache.visible) do reveal(v,cache.corners[i],S.hiddenWheels,false) end
  end
  S.native240=nil
  if not rows then return end
  cache=wheelSet(S,data)
  S.native240=cache
 end
 local eye=S.under and core_camera and core_camera.getPosition()
 for i,slot in pairs(cache.corners) do
  local shown=cache.visible[i]
  local clear=not S.under or eye and (eye-hubs[i]):length()>(shown and 2.95 or 3.20)
  local uncovered=c.capOff090 and c.capOff090[({"FL","FR","RL","RR"})[i]] and c.wheels[i]==1
  -- A bent wheel is the car's own, bent the way the crash bent it. It stays
  -- up close and while the lugs come off. Once it is replaced, the car keeps
  -- the old shape until its next rebuild, so the new one is a workshop wheel.
  local hurt=c.hurt180 and c.hurt180[tostring(i)] and true or false
  if S.bent240==nil or S.bent240.rows~=rows then S.bent240={rows=rows} end
  if hurt then S.bent240[i]=true end
  local on=not slot.failed and c.wheels[i]>0 and (hurt or not S.bent240[i] and not uncovered and clear and c.mask[i]==31 and c.lugs[i]==5) and matches(slot,S.data,i,c.wheels[i])
  if (on and true or nil)~=shown or on and slot.bare~=uncovered then
   slot.bare=uncovered
   if not reveal(v,slot,S.hiddenWheels,on,uncovered) then
    slot.failed=true;on=false
    for _,name in ipairs(slot.names) do v:setMeshAlpha(0,name,false) end
   end
   cache.visible[i]=on or nil
  end
 end
 return cache.visible
end
local function set(t,id,name)
 t.children=t.children or {}
 local cur=t.children[id]
 if cur and cur.chosenPartName==name then return false end
 t.children[id]={id=id,chosenPartName=name,decisionMethod="user",children={}}
 return true
end
-- A wheel can be fully tightened while BeamNG still has the previous
-- axle config. Keep rendering the fitted set until the driving rebind.
function M.pending410(S,c)
 if not core_vehicle_manager or not c.wheels then return false end
 local data=core_vehicle_manager.getVehicleData(S.id)
 local root=data and data.config and data.config.partsTree
 if not root then return false end
 local cache=S.pair410
 local _,front=profile.resolve(S.data,1,c.wheels[1])
 local _,rear=profile.resolve(S.data,3,c.wheels[3])
 if cache and cache.root==root and cache.front==front and cache.rear==rear and cache.left==c.wheels[1] and cache.back==c.wheels[3] then return cache.pending end
 local pending=false
 for i=1,3,2 do
  local spec=profile.parts(S.data,i,c.wheels[i])
  local w=spec and child(root,spec.wheelSlot)
  local tire=w and child(w,spec.tireSlot)
  if w and (w.chosenPartName~=spec.wheel or not tire or tire.chosenPartName~=spec.tire) then pending=true end
 end
 S.pair410={root=root,front=front,rear=rear,left=c.wheels[1],back=c.wheels[3],pending=pending}
 return pending
end
local function applyPair(root,k,n,d)
 local spec=profile.parts(d,k=="F" and 1 or 3,n)
 local w=spec and child(root,spec.wheelSlot)
 if not w then return false end
 local changed=w.chosenPartName~=spec.wheel
 if changed then w.chosenPartName=spec.wheel;w.children={};w.decisionMethod="user" end
 if spec.cap then changed=set(w,spec.capSlot,spec.cap) or changed end
 return set(w,spec.tireSlot,spec.tire) or changed
end
function M.configure(config,c,d)
 local parts=profile.driveline
 local root=config.partsTree
 local diff=child(root,parts.differential)
 local g=child(root,parts.transmission)
 -- A partially stripped car has no complete native driveline to apply.
 if not diff or not g or not c or not c.diff or c.diff==0 or not parts.gearboxes[c.gearbox]
  or not c.ratio or c.ratio==0 then return false end
 local dirty=false
 local function choose(t,n)
  if t.chosenPartName~=n then t.chosenPartName=n;t.decisionMethod="user";dirty=true end
 end
 -- Only take ownership of the stock / workshop radiator pair.
 local radiator=child(root,parts.radiator)
 local fitted=d and d.systems and d.systems.fitted
 if radiator and fitted and (fitted.radiator==1 or fitted.radiator==2 or fitted.radiator==4)
  and (radiator.chosenPartName==parts.radiator or radiator.chosenPartName==parts.raceRadiator) then
  choose(radiator,fitted.radiator>=2 and parts.raceRadiator or parts.radiator)
 end
 if c.pipes~=nil then
  local pipe=child(root,parts.exhaust)
  local wanted=({[0]="",parts.exhaust,parts.raceExhaust})[c.pipes]
  if pipe and (pipe.chosenPartName or "")~=wanted then choose(pipe,wanted) end
 end
 choose(diff,parts.differential..({"","_LSD","_locked","_welded","_race"})[c.diff])
 -- Only 2.83, 3.08 and 3.37 have native gear sets. 2.73 and up use the race part.
 local native=shadetree_undercar and shadetree_undercar.native or {[283]=true,[308]=true,[337]=true}
 local suffix=native[c.ratio] and tostring(c.ratio) or "race"
 dirty=set(diff,parts.finalDrive,parts.finalDrive.."_"..suffix) or dirty
 config.vars=config.vars or {}
 if suffix=="race" and math.abs((config.vars[parts.ratioVar] or -1)-c.ratio*.01)>.0001 then
  config.vars[parts.ratioVar]=c.ratio*.01;dirty=true
 elseif suffix~="race" then config.vars[parts.ratioVar]=nil end
 local name=parts.transmission.."_"..parts.gearboxes[c.gearbox]
 if g.chosenPartName~=name then g.children={} end
 choose(g,name)
 if c.gearbox<=3 then dirty=set(g,parts.flywheel,c.flywheel==3 and parts.raceWheel or c.flywheel==2 and parts.lightWheel or parts.flywheel) or dirty
 elseif c.gearbox==4 or c.gearbox==6 then dirty=set(g,parts.converter,c.converter==2 and parts.highStall or parts.converter) or dirty
 else dirty=set(g,parts.dragConverter,parts.stalls[c.converter] or parts.stalls[1]) or dirty end
 dirty=applyPair(root,"F",c.wheels[1],d) or dirty
 dirty=applyPair(root,"R",c.wheels[3],d) or dirty
 return dirty
end
-- A parked car with the shaft on the floor can still have a complete wheel
-- swap. Only hand those two axle slots to BeamNG. Keep normal road checks.
function M.wheelsOnly142(v,d)
 local c=d.business and d.business.car500
 if not v or not c or not c.managed or c.shaft~=0 or v:getVelocity():length()>=.2 then return false end
 for i=1,4 do if c.lugs[i]~=5 then return false end end
 return not shadetree_undercar.blocked(d,"wheels142") and shadetree_installed.ready(v)
  and M.pending410({id=v:getID(),data=d},c)
end
-- A rebuilt car takes the player along. Only when they already sit in it.
local function seated190(v)
 if v.setDynDataFieldbyName then v:setDynDataFieldbyName("autoEnterVehicle",0,be:getPlayerVehicleID(0)==v:getID() and "true" or "false") end
end
function M.fit(v,d,rebuilt)
 if not v or not d or not shadetree_undercar or not shadetree_installed.ready(v) then return false end
 local c=d.business and d.business.car500
 if (not c or not c.managed) and not rebuilt then return false end
 local wheelsOnly=shadetree_undercar.blocked(d)
 if wheelsOnly and not M.wheelsOnly142(v,d) then return false end
 local config=deepcopy(core_vehicle_manager.getVehicleData(v:getID()).config)
 if wheelsOnly then
  local front=applyPair(config.partsTree,"F",c.wheels[1],d)
  local rear=applyPair(config.partsTree,"R",c.wheels[3],d)
  if not front and not rear then return false end
  seated190(v)
  v:respawn(serialize(config))
  -- Reapply the cut without waiting for the delayed full engine refresh.
  v:queueLuaCommand("if not stgChassis then extensions.load('stgChassis') end;if stgChassis then stgChassis.set("..M.packet(d)..") end")
  return true
 end
 local dirty=c and c.managed and M.configure(config,c,d)
 if shadetree_running600 then dirty=shadetree_running600.configure(config,d) or dirty end
 if shadetree_coach600 then dirty=shadetree_coach600.configure(config,d) or dirty end
 if not dirty and not rebuilt then return false end
 seated190(v)
 v:respawn(serialize(config))
 return true
end
function M.packet(d)
 local c=d.business and d.business.car500 or shadetree_undercar.new()
 local packet={driveRev160=c.driveRev160 or 0,shaftWear160=c.shaftWear160 or 0,autoWear160=c.autoWear160 or 0}
 for _,k in ipairs({"gearbox","converter","shaft","clutch","pressure","flywheel","wheels","psi","wear","clutchWear","broken","pressure068","release068","axleWear186"}) do packet[k]=c[k] end
 if c.gearbox>3 and shadetree_undercar and shadetree_undercar.automatic060 then
  packet.filter060,packet.atf060=shadetree_undercar.automatic060.condition(c)
 end
 packet.loose096=shadetree_undercar.slack096 and shadetree_undercar.slack096(d) or nil
 if packet.loose096 then packet.loose096.seat=shadetree_coach600 and shadetree_coach600.seat096 and shadetree_coach600.seat096(d) or 0 end
 if shadetree_roadside170 then packet.cargo170=shadetree_roadside170.mass(d) end
 if shadetree_running600 then packet.running=shadetree_running600.packet(d) end
 -- The native torque table is naturally aspirated. For the Redline EFI
 -- turbo, include injector saturation and boost in the automatic schedule.
 if (c.gearbox==5 or c.gearbox==6) and shadetree_turbo130 and shadetree_turbo130.size(d)>0 and shadetree_dyno then
  local plot=shadetree_dyno.pull(d)
  if plot and plot.sweep then packet.boostPeak=plot.sweep.hpRPM end
 end
 return serialize(packet)
end
-- Last driveline reported by stgChassis for the active car. Runtime only,
-- never saved: gear ratios, effective final drive and rev limit.
local live,reportedCar,reportedBox,reportedRev
local function reading(x,lo,hi) return type(x)=="number" and x==x and x>=lo and x<=hi and x or nil end
function M.driveline(d)
 if d then
  local c=d.business and d.business.car500
  if reportedCar~=d or reportedBox~=(c and c.gearbox or 1) or reportedRev~=(c and c.driveRev160 or 0) then return end
 end
 return live
end
function M.receive(d,r)
 local owner=d.business and d.business.car500
 if r.driveRev160 and r.driveRev160~=(owner and owner.driveRev160 or 0) then return false end
 if type(r.drive)=="table" then
  local gears={}
  for i=1,8 do
   local x=reading(type(r.drive.gears)=="table" and r.drive.gears[i],.3,8)
   if not x then break end
   gears[i]=x
  end
  live={gears=gears,final=reading(r.drive.final,1,8),limit=reading(r.drive.limit,1000,15000)}
  reportedCar,reportedBox,reportedRev=d,owner and owner.gearbox or 1,owner and owner.driveRev160 or 0
 end
 local changed=shadetree_running600 and shadetree_running600.receive(d,r)
 local c=d.business and d.business.car500
 if not c then
  if not r.broken and math.max(r.clutchWear,r.shaftWear160 or 0,r.autoWear160 or 0,unpack(r.wear))<=0 then return changed end
  c=shadetree_undercar.ensure(d)
 end
 local dirty=false
 for i=1,4 do
  if c.wheels[i]~=0 and c.wear[i]~=r.wear[i] then c.wear[i]=r.wear[i];dirty=true end
 end
 if c.clutch~=0 and c.clutchWear~=r.clutchWear then c.clutchWear=r.clutchWear;dirty=true end
 if r.broken and not c.broken and c.shaft~=0 then c.broken=true;dirty=true end
 for k,slot in pairs({pressure068="pressure",release068="bearing"}) do
  local w=reading(r[k],0,100)
  if w and w>(c[k] or 0) and c[slot]>0 then c[k]=w;dirty=true end
 end
 if reading(r.low096,0,100) and c.gearbox>3 and shadetree_undercar.automatic060 and shadetree_undercar.automatic060.lose096(c,r.low096) then dirty=true end
 if c.diff>0 then
  local low,worn=reading(r.gearLow186,0,100),reading(r.axleWear186,0,100)
  if low and low*.01>(c.oil186 and 1-c.oil186 or 0)+.0001 then c.oil186=1-low*.01;dirty=true end
  if worn and worn>(c.axleWear186 or 0) then c.axleWear186=worn;dirty=true end
 end
 for _,k in ipairs({"shaftWear160","autoWear160"}) do
  local value=reading(r[k],0,100)
  if value and value>(c[k] or 0) and (k=="shaftWear160" and c.shaft~=0 or k=="autoWear160" and c.gearbox>3) then
   if k=="autoWear160" and shadetree_undercar and shadetree_undercar.automatic060 then
    shadetree_undercar.automatic060.advance(c,value-(c[k] or 0))
   end
   c[k]=value;dirty=true
  end
 end
 if r.cue and shadetree_start155 and shadetree_start155.road then shadetree_start155.road(d,r.cue) end
 if r.cue then
  local warning=({wheelPulse="A rhythmic knock speeds up with the car",hubNoise="A low growl through the floor rises with road speed",
   shaftWarn="A vibration comes up through the floor under power",shaftBreak="A loud bang under the floor. The engine revs but nothing pulls",
   atfHot="Hot oil smell from under the floor",autoWorn="The engine flares before the car pulls",
   autoBurn="In gear, but the car doesn't pull",clutchBurn="Burnt smell as the clutch takes up",brakeHot="Hot brake smell",
   bumpClunk="A clunk over the bump",bumpFloat="The body keeps bobbing after the bump",bumpBottom="One end bangs down over the bump",
   steerClunk="A clunk as the wheel changes direction",brakeClunk="A clunk as the brakes come on",
   brakePulse="The pedal pulses under your foot",pedalSoft="The pedal sinks and the car barely slows",
   driveClunk="A clunk as the power comes on and off",exhaustTick="A ticking under the floor that follows the engine",
   axleWhine="A whine from the back axle",axleKnock="A grinding knock behind the seat under power",axleBreak="A bang from the back. The engine revs but nothing pulls",seatClunk="The seat shifts under you",tireSquirm="The car wallows on its tires"})[r.cue]
  if warning then require("stgSay193").say(warning,4,"shadetreeDriveline") end
 end
 local clunk=({bumpClunk=.9,bumpBottom=.6,steerClunk=1.15,brakeClunk=1.3,driveClunk=.72,axleKnock=.5,seatClunk=1.4})[r.cue]
 if clunk and shadetree_systems and shadetree_systems.sound then
  shadetree_systems.sound("metal",.2,clunk)
 elseif (r.cue=="padSqueal" or r.cue=="exhaustTick" or r.cue=="axleWhine") and shadetree_systems and shadetree_systems.sound then
  shadetree_systems.sound(r.cue=="exhaustTick" and "relay" or "squeal",r.cue=="padSqueal" and .2 or .09,r.cue=="axleWhine" and .6 or 1)
 elseif ({bumpFloat=true,brakePulse=true,pedalSoft=true,tireSquirm=true})[r.cue] then
 elseif (r.cue=="wheelPulse" or r.cue=="hubNoise") and shadetree_systems and shadetree_systems.sound then
  shadetree_systems.sound("metal",.14,r.cue=="wheelPulse" and .82 or .52)
 elseif r.cue=="releaseWhine" and shadetree_systems and shadetree_systems.sound then
  shadetree_systems.sound("squeal",.11,1.28)
 elseif r.cue and shadetree_sound500 then shadetree_sound500.play((r.cue=="shaftBreak" or r.cue=="axleBreak" or r.cue=="tirePop") and "bang" or "slip") end
 return dirty or changed
end
return M
