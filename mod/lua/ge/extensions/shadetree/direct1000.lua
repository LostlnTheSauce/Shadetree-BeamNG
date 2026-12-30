-- Direct work. Service, top end, bottom end, ignition and fluid targets are
-- reachable at once, so the player never switches work modes. prepare/finish
-- wrap the workshop position() pass; act borrows the owning mode for one call.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local up=vec3(0,0,1)
M.reach=2.0
local flags={"service","surgery","shortblock","ignition","timingLight"}
-- Any of these means a real mode, a held part or a tool owns the player.
local busy={"service","surgery","shortblock","ignition","timingLight","maintenance","diagnosis","coach",
 "spray","measure","orbit","bench900","tools","test806","carry","hand","truck700"}
local sources={
 -- kind, target table, aim radius, colors
 {"service","serviceTargets",nil},
 {"surgery","surgeryTargets",.029,"surgeryColors"},
 {"shortblock","bottomTargets",.032,"bottomColors"},
 {"spark","sparkTargets",.049},
 {"maintenance","maintenanceTargets",.052},
 {"performance","kitTargets120",.037}
}
local fluidTitles={pan="Catch basin",dipstick="Dipstick",drain="Sump plug",petcock="Coolant petcock",
 filter="Oil filter",oilFill="Oil filler",coolantFill="Coolant filler",oilJug="Oil jug",coolantJug="Coolant jug"}

local function rolling(S)
 return S and S.under and S.posture155 and S.posture155.roll and true or false
end
M.rolling099=rolling
-- A raised car leaves the hands free. Only a part in hand, a running machine,
-- a moving lift or lying on the creeper keeps the player from other work.
function M.tied192(S)
 local u=S and S.under
 return u and (u.hand or u.machine or S.lifting or rolling(S)) and true or false
end
local function eligible(S,creeper)
 if not S or not S.centre or type(S.data)~="table" or type(S.data.service)~="table" or not S.data.top then return false end
 if S.data.service.stage=="hoist" then return false end
 if S.under and (not S.rear1000 or S.under.hand or S.under.machine or S.lifting or rolling(S) and not creeper) then return false end
 for _,k in ipairs(busy) do if S[k] then return false end end
 return true
end
M.eligible=eligible

-- Fluid work keeps its own session table so a held jug or basin survives
-- between frames without leaving S.maintenance (the fluids mode) switched on.
local function fluids(S)
 S.fluids1000=S.fluids1000 or {}
 return S.fluids1000
end
function M.busy(S)
 local m=S and S.fluids1000
 return m~=nil and (m.held~=nil or m.pouring~=nil)
end
local function borrow(S,set,fn)
 local old,maintenance={},S.maintenance
 for _,k in ipairs(flags) do old[k]=S[k];S[k]=false end
 for k,v in pairs(set) do S[k]=v end
 local ok,a,b=pcall(fn)
 for _,k in ipairs(flags) do S[k]=old[k] end
 S.maintenance=maintenance
 if not ok then error(a,0) end
 return a,b
end

function M.restore240(S)
 local old=S and S.saved1000
 if not old then return end
 for _,k in ipairs(flags) do S[k]=old[k] end
 S.maintenance,S.equipment901=old.maintenance,old.equipment901
 S.saved1000=nil
 return true
end
function M.prepare(S)
 M.restore240(S)
 S.ready1000=nil
 -- 1.8.0: the creeper reaches the whole underside. Its targets are laid out
 -- like those of a player on foot, without the rest of the open bay.
 local lying=rolling(S) and eligible(S,true)
 if not eligible(S) then
  local m=S and S.fluids1000
  if m then m.held,m.pouring,m.bayPour090=nil,nil,nil end
  if not lying then return false end
 end
 local d=S.data
 local stage=d.service.stage
 local old={maintenance=S.maintenance,equipment901=S.equipment901}
 for _,k in ipairs(flags) do old[k]=S[k] end
 S.saved1000=old
 S.surgery=true
 S.shortblock=stage=="stand" or under180.live(S)
 S.service=true
 if stage=="vehicle" and not S.transfer then
  -- stand.position deploys crane and stand for S.service. Present the cached
  -- state so it skips; until that cache exists, skip in-car service targets.
  if S.standStage=="vehicle" then S.equipment901=true else S.service=false end
 end
 S.maintenance=fluids(S)
 if lying then return false end
 S.ready1000=true
 return true
end

function M.finish(S)
 if not M.restore240(S) then return end
 if shadetree_parts120 then shadetree_parts120.kitTargets(S) end
 -- The EFI and carb hardware occupy the same fender seats. An empty
 -- alternative must never steal a click on the actual fitted component.
 if shadetree_street120 and not S.grip10 and S.sparkTargets and S.serviceTargets then
  if shadetree_street120.coil(S.data) then S.sparkTargets.coil=nil
  else S.serviceTargets.streetCoil=nil end
 end
 if shadetree_efi120 and not S.grip10 and S.maintenanceTargets and S.serviceTargets then
  for k,id in pairs({regulator="efiReg",fuelFilter="efiFilter",electricPump="efiPump"}) do
   if shadetree_efi120.replaces(S.data,k) then S.maintenanceTargets[k]=nil
   else S.serviceTargets[id]=nil end
  end
 end
end

-- Intake fasteners and the exposed top part win over a direct target at the
-- same depth, matching the radii the workshop intake aim uses with free hands.
-- With an edge, only what lies closer to the crosshair than that counts.
local function intake(S,eye,f,depth,edge)
 local A,d,pos=shadetree_assembly,S.data,S.pos
 if not A or not pos or not d.loc then return false end
 local function near(p,r)
  if not p then return false end
  local v=p-eye
  local t=v:dot(f)
  return t>.05 and t<=depth+.03 and (v-f*t):length()<math.min(r,edge or r)
 end
 local top,exposed=A.top(d)
 for _,k in ipairs({"fuel","pump","throttle","vacuum"}) do
  if k~="pump" and top==1 and pos[k] and near(pos[k]+up*.01,.054) then return true end
 end
 local ratchet=(d.loc.ratchet or 0)>0
 if top==0 and A.manifold(d) and ratchet then
  for i=1,8 do
   local p=pos["rail"..i]
   if p and near(p+up*.009,.036) and shadetree_service.clearIntake180(S,eye,f,p) then return true end
  end
 end
 if top==1 and ratchet then
  for i=1,4 do
   local p=pos["bolt"..i]
   if p and near(p+up*.009,.034) and shadetree_service.clearFender180(S,eye,p) then return true end
  end
 end
 if edge then return false end
 -- Between blower and scoop a carb is only as big as it looks.
 local raised=shadetree_performance and shadetree_performance.raised and shadetree_performance.raised(d)
 if raised and exposed and A.defs[exposed] and pos[exposed] then
  local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
  local at=pos[exposed]
  return (aim130.ray(aim130.box(at+q*vec3(0,0,.043),q,.19,.21,.08),eye,f,.002,depth)
    or aim130.ray(aim130.box(at+q*vec3(0,0,.103),q,.142,.145,.044),eye,f,.002,depth))~=nil
 end
 if top>0 and exposed and pos[exposed] and near(pos[exposed]+up*(A.defs[exposed] and .065 or .012),.07) then return true end
 return false
end

local function level(S,kind,id)
 local d=S.data
 if kind=="maintenance" and shadetree_battery130 and (id=="positive" or id=="ground") then
  return shadetree_battery130.level142(d.systems or shadetree_systems.new(),id)
 end
 if kind=="performance" then return end
 if kind=="service" and shadetree_parts120 and id:match("^fix") then return shadetree_parts120.level(d,id) end
 local name,n=id:match("^(%a+)(%d+)$")
 local i=tonumber(n)
 if not i then return end
 if kind=="service" then
  local s=d.service
  if shadetree_front1100 and name:match("^front") then return shadetree_front1100.level(d,id) end
  if name=="bell" then return shadetree_assembly.bell230(s,i) end
  if name=="mount" then return s.mounts[i] end
  if name=="bolt" then return s.bolts[i] end
  if name=="rocker" and s.rockers[i] then return s.torque[i] end
 elseif kind=="surgery" and name=="bolt" then return d.top.bolt[i]
 elseif kind=="shortblock" and name:match("Bolt$") then return shadetree_bottom.bolt186(d.bottom,name,i)
 -- A fitted plug turns like any fastener; an empty hole takes a loose plug.
 elseif kind=="spark" and name=="plug" and d.spark and d.spark.plugs then return shadetree_assembly.plugSeat(d,i) end
end

M.level1100=level
local function label(S,kind,id)
 if kind=="performance" then return shadetree_parts120.label(S.data,kind,id) end
 if kind=="service" then return shadetree_service.label(S,id) end
 if kind=="surgery" and shadetree_parts120 and id:match("^exhaust") then return shadetree_parts120.label(S.data,kind,id) end
 if kind=="surgery" then return shadetree_surgery.label(S,id) end
 if kind=="shortblock" then return shadetree_shortblock.label(S,id) end
 if kind=="spark" then return shadetree_spark.label(S,id) end
 if fluidTitles[id] then
  local m=fluids(S)
  if m.pouring then return string.format("Pouring %s   %.0f%%   /   E stop",m.held,S.data.bottom[m.held]*(m.held=="oil" and 20 or 1)) end
  if shadetree_maintenance and shadetree_maintenance.label111 then
   return shadetree_maintenance.label111(S,id,m)
  end
  return fluidTitles[id].."   K"
 end
 if shadetree_systems and shadetree_systems.label then return shadetree_systems.label(S.data,id) end
 return id
end

-- Lying down, the bellhousing and the two low fluid outlets come first.
local function bellTarget(S,eye,f)
 local bolts=S.bell099
 if S.grip10 or not bolts or not next(bolts) or S.data.service.stage~="vehicle" then return end
 local id=shadetree_service.aim(S,eye,f,bolts,.045)
 local p=id and bolts[id]
 local distance=p and (p-eye):length()
 if not p or distance>M.reach then return end
 local n=level(S,"service",id)
 return {kind="service",id=id,pos=p,distance=distance,level=n,fastener=n~=nil,label=label(S,"service",id)}
end
-- At a casting edge the cursor may brush the box before it reaches
-- a visible bolt face. Keep the existing 5 mm face only when the centre
-- ray to the installed fastener clears every intervening casting.
local function clearFace(S,eye,f,hit)
 if not hit.level or hit.level==0 or aim130.off(hit.pos,eye,f)>=.005 then return false end
 local ray=(hit.pos-eye):normalized()
 if S.pan099 and aim130.ray(S.pan099,eye,ray,0,hit.distance) then return false end
 for _,box in ipairs(S.solids099 or {}) do
  if aim130.ray(box,eye,ray,0,hit.distance) then return false end
 end
 return true
end
function M.pick(S,eye,f)
 local lying=rolling(S)
 if lying and not (S.grip10 and eligible(S,true)) then
  if not eligible(S,true) or M.busy(S) or S.data.service.stage~="vehicle" then return end
  local bolt=shadetree_service and bellTarget(S,eye,f)
  local drain=shadetree_dipstick130 and shadetree_dipstick130.pick(S,eye,f,S.fluids1000,true)
  if drain and drain.distance<=M.reach and (not bolt or drain.distance<bolt.distance) then return drain end
  if bolt or not shadetree_service then return bolt end
 end
 if not S or not lying and (not S.ready1000 or not eligible(S)) or not shadetree_service then return nil end
 -- From under a raised car the block hides everything bolted on top of it.
 local low=lying or under180.beneath(S,eye)
 if S.grip10 then
  -- Only the matching mount remains active while carrying a purchased unit.
  local o=S.data.bay1000 and S.data.bay1000.items[S.grip10]
  if o and o.sku120 and shadetree_parts120 then
   local p,why,r,box=shadetree_parts120.target(S,o,eye,f)
   if p and r then return {kind=r.kind,id=r.id,pos=p,distance=(p-eye):length(),box=box,label=why or r.label} end
  end
  if o and shadetree_bay1000 and shadetree_bay1000.heldTarget130 then
   return shadetree_bay1000.heldTarget130(S,o,eye,f)
  end
  return nil
 end
 local m=S.fluids1000
 local hands=m and (m.held or m.pouring)
 if shadetree_dipstick130 then
  local h=shadetree_dipstick130.pick(S,eye,f,m)
  if h and h.distance<=M.reach then return h end
 end
 -- Pick the near face of the cylinder while keeping both fittings distinct.
 local kit=S.kitTargets120
 local wet186=shadetree_performance and shadetree_performance.wet186
 if wet186 and not wet186.live(S.data) then wet186=nil end
 if kit and not wet186 and not hands and not S.grip10 and not low then
  local closest,score
  for _,id in ipairs({"valve","coupling230","bottle"}) do
   local point=kit[id]
   if point then
    local v=point-eye
    if id=="bottle" then
     local x=S.rot*vec3(1,0,0)
     local side=x-f*x:dot(f)
     local dx=math.max(-.172,math.min(.172,-v:dot(side)/math.max(.001,side:dot(side))))
     point=point+x*dx;v=point-eye
    end
    local t=v:dot(f)
    local error=(v-f*t):length()/(id=="bottle" and .10 or .052)
    if t>0 and t<2.25 and error<=1 and (not score or error<score) then
     closest,score={kind="performance",id=id,pos=point,distance=t,title=id=="bottle" and "Nitrous bottle" or id=="valve" and "Bottle valve" or "Blue feed union",label=shadetree_parts120.label(S.data,"performance",id)},error
    end
   end
  end
  if closest and (closest.id=="bottle" or score>.01) then
   for id,p in pairs(kit) do
    if id~="bottle" and id~="coupling230" and id~="valve" then
     local v=p-eye
     if v:dot(f)>0 and (v-f*v:dot(f)):length()<.026 then closest=nil;break end
    end
   end
  end
  if closest then return closest end
 end
 local best,score,face
 -- All providers see the same ray, so only query static geometry once.
 local limit=math.min(2.6,castRayStatic(eye,f,3)+.065)
 for _,src in ipairs(sources) do
  local kind,targets=src[1],S[src[2]]
  local skip=hands and kind~="maintenance" or kind=="maintenance" and not shadetree_maintenance
  if targets and not skip then
   local radius=src[3] or (S.data.service.stage=="vehicle" and .083 or .033)
   local colors=src[4] and S[src[4]]
   -- Leave fluid fills to the jug; the shortblock shortcut would fill instantly.
   local skipFills=kind=="shortblock" and shadetree_maintenance
   local id,angle,weighted,direct=shadetree_service.aim(S,eye,f,targets,radius,colors,limit,skipFills,(low or kind=="service") and function(k) return (not low or under180.reaches(kind,k,S,eye)) and not under180.wheel(kind,k,S,eye) end or nil)
   local p=id and targets[id]
   if p then
    local distance=(p-eye):length()
    local depth=(p-eye):dot(f)
    if distance<=M.reach and not intake(S,eye,f,depth) then
     local s=direct and (weighted or (angle or 0)*.18)+distance*.000001 or (weighted or angle or 0)+distance*.004
     -- Near a bolt head a deeper body target (e.g. the exhaust seen
     -- past a pump bolt) can have a smaller screen-space error.
     if (p-eye-f*depth):length()<.006 and level(S,kind,id)~=nil
       and (not face or distance<face.distance) then
      face={kind=kind,id=id,pos=p,distance=distance}
     end
     if not score or s<score then
      best,score={kind=kind,id=id,pos=p,distance=distance,empty=colors and colors[id]==0},s
     end
    end
   end
  end
 end
 if face and best and face.distance+.06<best.distance and level(S,best.kind,best.id)==nil then best=face end
 if best then best.level=level(S,best.kind,best.id) end
 -- The nearest casting owns its surface. Apply the same rule to inset
 -- hardware and empty holes on the stand and over the fender.
 if not hands then
  local solid,front
  local function consider(box,kind,id)
   if not box then return end
   local depth=aim130.ray(box,eye,f,0,math.min(limit,M.reach))
   if not depth or front and depth>=front then return end
   if (kind=="shortblock" or kind=="service") and aim130.blocked141(S,eye,f,depth) or aim130.hidden186(S,eye,eye+f*depth) then return end
   if low and not under180.reaches(kind,id,S,eye) or under180.wheel(kind,id,S,eye) or kind=="shortblock" and not aim130.access(S,kind,id,eye,eye+f*depth) then return end
   if box.drive140 then
    if not aim130.access(S,kind,id,eye,box.origin) then return end
   elseif kind=="surgery" and S.solids099.bay and not (f.z<-.2 and eye.z>box.origin.z+.2) then return end
   front=depth
   solid={kind=kind,id=id,box=box,pos=eye+f*depth,distance=depth}
  end
  for _,box in ipairs(S.coverFaces141 or {}) do
   if S.serviceTargets and S.serviceTargets[box.id] then consider(box,"service",box.id) end
  end
  if S.bottomTargets and S.bottomTargets.pan and S.data.bottom.pan then consider(S.pan099,"shortblock","pan") end
  for _,box in ipairs(S.solids099 or {}) do
   if S.surgeryTargets and S.surgeryTargets[box.id] and not (S.surgeryColors and S.surgeryColors[box.id]==0) then consider(box,"surgery",box.id) end
  end
  if solid and solid.kind=="service" then
   -- An unobstructed cap screw is more precise than the shell face.
   -- A distant manifold or belt has no claim on this visible surface.
   local own=best and best.kind=="service" and best.id:match("^bolt(%d)$")
   local accepted=own and solid.id==(tonumber(own)<=4 and "cover1" or "cover2")
   -- Seated manifold bolts tuck in just under the cover's outer lip. A sight
   -- line straight at the hex that only clips that lip still counts.
   if best and not accepted and best.kind=="service" and best.id:match("^fixexhaust") and aim130.off(best.pos,eye,f)<.016 then
    local a,b=aim130.ray(solid.box,eye,f,0,M.reach)
    accepted=a and b-a<.075
   end
   if not best or (not accepted and (best.id==solid.id or best.distance>front+.012)) then best=solid end
  elseif solid and (not best or not solid.box.drive140 and best.id==solid.id and best.kind==solid.kind
     or aim130.surface(solid.box,eye,f,best,M.reach) and not clearFace(S,eye,f,best)) then
   best=solid
  end
 end
 -- The tank is a continuous surface in front of the accessory drive.
 -- Sparse bolt rays used to reach through the core from the grille.
 local t=S.maintenanceTargets
 if not hands and t and t.radiator and S.data.service.stage=="vehicle" and S.data.systems
    and (S.data.systems.fitted.radiator or 0)>0 and (S.engineFrame180 or S.rot) then
  local q=S.engineFrame180 or S.rot
  local front=q*vec3(0,1,0)
  if (eye-t.radiator):dot(front)>.04 and f:dot(front)<-.08 then
   local box=aim130.box(t.radiator,q,.705,.048,.409)
   local ray=aim130.ray(box,eye,f,0,math.min(limit,M.reach))
   if ray and (not best or best.distance>ray+.063) then
    best={kind="maintenance",id="radiator",pos=eye+f*ray,distance=ray,box=box}
   end
  end
 end
 -- Every face of a blower part counts as that part. A hex in front of it, or
 -- one sunk into it, keeps the crosshair.
 local blower=not hands and not low and shadetree_performance and shadetree_performance.blower186 and shadetree_performance.blower186.pick(S,eye,f,math.min(limit,M.reach))
 if blower and not intake(S,eye,f,blower.distance) then
  -- A pulley is an open wheel: its own bolts show between the spokes.
  local own=best and best.id:match("^fixr6(%a+)")
  local reach=own and (blower.id=="r6"..own and .13 or .05) or .012
  if not best or best.distance>blower.distance+reach or best.kind=="performance" and best.id:sub(1,2)=="r6" then best=blower end
 end
 -- The turbo kit the same way, and from below too.
 local turboKit=not hands and shadetree_turbo130 and shadetree_turbo130.kit186
 local turbo=turboKit and turboKit.pick(S,eye,f,math.min(limit,M.reach),low)
 if turbo and not intake(S,eye,f,turbo.distance) then
  local own=best and best.id:match("^fix(turbo.+)%d$")
  if not best or best.distance>turbo.distance+(own==turbo.id and .10 or own and .04 or .012) or turboKit.index[best.id] then best=turbo end
 end
 local port=turboKit and turboKit.hex(S,eye,f,math.min(limit,M.reach))
 if port and not intake(S,eye,f,port.distance,.01) then best=port end
 -- A bolt under the crosshair beats the piece it holds and everything near it.
 if not hands and not low and shadetree_performance and shadetree_performance.blower186 then
  local hex,edge=shadetree_performance.blower186.hex(S,eye,f,math.min(limit,M.reach))
  if hex and not intake(S,eye,f,hex.distance,edge) then best=hex end
 end
 -- Same for the nitrous kit: a head or a switch under the crosshair first, then
 -- whatever piece is in plain sight there.
 if wet186 and not hands and not low then
  local solid,hand,edge=wet186.pick(S,eye,f,math.min(limit,M.reach))
  if solid and not intake(S,eye,f,solid.distance) and
     (not best or not best.hex186 and (best.distance>solid.distance+.012 or best.kind=="performance" and best.id:sub(1,2)~="r6")) then best=solid end
  if hand and not intake(S,eye,f,hand.distance,edge) then best=hand end
  local hex,miss=wet186.hex(S,eye,f,math.min(limit,M.reach))
  if hex and not intake(S,eye,f,hex.distance,miss) and not (best==hand and hand and edge<miss) then best=hex end
 end
 if not best then return nil end
 best.level=level(S,best.kind,best.id)
 best.fastener=best.level~=nil
 best.label=label(S,best.kind,best.id)
 if best.kind=="performance" and best.id:sub(1,2)=="r6" and shadetree_performance.blower186 then best.title=shadetree_performance.blower186.title(S.data,best.id) end
 if best.kind=="performance" and wet186 then best.title=wet186.title(best.id) or best.title end
 if best.kind=="service" and best.id:match("^turbo") and turboKit then best.title=turboKit.title(best.id) end
 if best.id=="turn" or best.id=="turn260" then
  best.title=shadetree_front1100 and shadetree_front1100.centre186 and shadetree_front1100.centre186(S.data) and "Balancer bolt" or "Crankshaft"
 elseif best.kind=="spark" and best.id:match("^clip%d$") then best.title="Distributor cap" end
 return best
end

local function part(d,id,fn)
 local h=shadetree_health
 local token=h and h.beforePart(d,id)
 local ok,msg=fn()
 if ok and token then msg=h.afterPart(d,token) or msg end
 return ok,msg
end
local actions={
 performance=function(S,id,delta)
  if (id=="coupling230" or id=="jet" or id=="fuel") and S.data.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
   local v=shadetree_workshop.lastVitals()
   if v and (not v.id or v.id==S.data.serial) and (v.rpm or 0)>450 then return false,"Shut engine off first" end
  end
  local wet186=shadetree_performance.wet186
  if wet186 and wet186.live(S.data) then
   if id=="coupling230" and delta==0 then return wet186.couple(S.data) end
   if (id=="wireP" or id=="wireS" or id=="wireT") and delta==0 then return wet186.plug(S.data,id) end
   if (id=="arm" or id=="mode") and delta==0 or id=="retard" or id=="n2heat" or id=="n2button" or id=="n2ramp" then
    if (id=="retard" or id=="n2ramp") and delta==0 then return false,"Scroll to change it" end
    local ok,msg=shadetree_performance.use(S.data,id,delta)
    if ok and id~="retard" and id~="n2ramp" and shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("switch",.22) end
    return ok,msg
   end
  end
  if id=="valve" or id=="coupling230" then
   if delta~=0 then return false,"Press E at the fitting" end
   return shadetree_performance.use(S.data,id,0)
  end
  if id=="jet" or id=="fuel" then return shadetree_performance.use(S.data,id,delta) end
  if id=="n2prog" then return shadetree_performance.use(S.data,id,delta) end
  return false,"Use E at the part"
 end,
 service=function(S,id,delta)
  local bank=id:match("^cover([12])$")
  if bank and delta==0 and S.data.service.covers[tonumber(bank)] then
   local n=0
   for i=tonumber(bank)*4-3,tonumber(bank)*4 do
    if S.data.service.bolts[i]~=0 then n=n+1 end
   end
   if n>0 then return false,"Loosen "..n.." remaining cover bolt"..(n>1 and "s" or "") end
  end
  return part(S.data,id,function() return shadetree_assembly.serviceAction(S.data,id,delta) end)
 end,
 surgery=function(S,id,delta)
  return part(S.data,id,function()
   if shadetree_parts120 and S.data.bay1000 and S.data.aux then
    local a=S.data.aux.fitted
    if id=="pump" and S.data.top.pump and a.fan~=0 then return false,"Remove fan first" end
    if id=="balancer" and S.data.top.balancer and a.pulley~=0 then return false,"Remove crank pulley first" end
   end
   local ok,msg=shadetree_top.act(S.data,id,delta)
   if ok and shadetree_accessories then msg=shadetree_accessories.exhaust(S.data,id) or msg end
   return ok,msg
  end)
 end,
 shortblock=function(S,id,delta)
  local oil=shadetree_maintenance and shadetree_maintenance.oil090
  if id=="filter" and oil and oil.live(S.data) then return oil.act(S,delta) end
  if id=="pan" and delta==0 and S.data.bottom.pan and under180.carried(S) then return false,"The engine is resting on the oil pan   /   Take the jack away first" end
  local spilled=id=="pan" and delta==0 and under180.spill(S,fluids(S))
  local ok,msg=part(S.data,id,function() return shadetree_bottom.act(S.data,id,delta) end)
  if ok and spilled then S.notice170=spilled end
  return ok,msg
 end,
 spark=function(S,id,delta)
  if id:match("^plug") and delta~=0 then delta=delta>0 and 1 or -1 end
  return part(S.data,id,function() return shadetree_assembly.sparkAction(S.data,id,delta) end)
 end,
 maintenance=function(S,id,delta)
  if shadetree_battery130 and (id=="ground" or id=="positive" or id=="clipGround130" or id=="clipPositive130") then
   return shadetree_maintenance.use(S,id,delta)
  end
  if delta~=0 and id~="filter" and id~="drain" and id~="charger" and id~="regulator" and id~="fuelFilter" and id~="upperHose" and id~="lowerHose" then return false,"Use K" end
  return shadetree_maintenance.use(S,id,delta)
 end
}
local modeOf={performance={},service={service=true},surgery={surgery=true},shortblock={shortblock=true},spark={ignition=true},maintenance={}}

-- Focused views use the same manual turn validation as the open bay.
function M.focusTurn1100(S,hit,delta)
 return actions[hit.kind](S,hit.id,delta)
end
function M.act(S,hit,eye,f,delta)
 local held=S and S.data and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 if held and held.repair510 and hit and (S[hit.kind] or hit.kind=="spark" and S.ignition) and actions[hit.kind] and S.data.service.stage~="hoist" then
  return actions[hit.kind](S,hit.id,delta or 0)
 end
 local below=rolling(S) and type(hit)=="table" and type(hit.kind)=="string" and type(hit.id)=="string" and under180.reaches(hit.kind,hit.id)
 if rolling(S) and type(hit)=="table" and hit.kind=="maintenance" and (hit.id=="drain" or hit.id=="petcock") then
  local current=eye and f and M.pick(S,eye,f)
  below=current and current.kind==hit.kind and current.id==hit.id
 end
 if not eligible(S,below) then return false,"Hands or another mode are busy" end
 if type(hit)~="table" or not actions[hit.kind] or type(hit.id)~="string" then return false,"Aim at a marker" end
 delta=delta or 0
 local grip=delta==0 and hit.kind=="service" and shadetree_parts120 and shadetree_parts120.bay186 and shadetree_parts120.bay186.grip(hit.id,level(S,hit.kind,hit.id))
 if grip then hit={kind=grip[1],id=grip[2]} end
 if shadetree_phase260 then
  local ok,msg=shadetree_phase260.action(S,hit,delta)
  if ok~=nil then return ok,msg end
 end
 if shadetree_parts120 and S.rear1000 and not M.busy(S) then
  local ok,msg=shadetree_parts120.act(S,hit.kind,hit.id,delta)
  if ok~=nil then return ok,msg end
 end
 local set={}
 for k,v in pairs(modeOf[hit.kind]) do set[k]=v end
 if hit.kind=="maintenance" then set.maintenance=fluids(S) end
 return borrow(S,set,function() return actions[hit.kind](S,hit.id,delta) end)
end

-- Keep the mechanical lift session alive. Only a chassis part in hand,
-- moving equipment, or an actual target captures input. All other work is
-- still reachable, including work on the engine or at the delivery pallet.
-- A loose panel is picked from a wide area around its middle. The inner fenders
-- have no bolts, so they always count as loose and used to cover the engine
-- mounts, leads and hoses beside them. Whatever is nearer the crosshair wins.
local function panelWins(S,eye,f,k)
 local C=shadetree_coach600
 local face=C.face117 and C.face117(S,k)
 if not face then return true end
 local offset=aim130.off(face,eye,f)
 local h=M.pick(S,eye,f)
 if h and h.pos then
  if h.box then return offset<=.065 end
  return offset<=aim130.off(h.pos,eye,f)
 end
 if offset>.065 and shadetree_bay1000 and shadetree_bay1000.intake118 then
  local on,why=shadetree_bay1000.intake118(S,eye,f,function() end)
  if on and not why then return false end
 end
 return true
end
-- Whether a target holds the crosshair over a loose part. A near miss on the
-- part never wins. A direct hit wins when the target is behind it or well off
-- the aim. Static rays miss the car, so depth comes from the parts themselves.
function M.keeps150(eye,f,p,reach,firm,depth)
 if not p or not firm then return true end
 local miss,t=aim130.off(p,eye,f)
 return miss<=reach and t<=depth+.01
end
function M.chassisKeeps150(S,eye,f,k,firm,depth)
 if k:match("^pickup_") then return true end
 local p=k:match("^run_") and S.spanContact142 or S.underTargets and S.underTargets[k]
 local tools=shadetree_tools1000
 -- A tire covers whatever lies behind it, however wide the aim.
 local reach=(k:match("^wheel") or k:match("^lug")) and 1 or tools and tools.spec and tools.spec("under",k) and .03 or .06
 return M.keeps150(eye,f,p,reach,firm,depth)
end
function M.focus240(S,eye,f,station)
 if not S or not S.rear1000 or not S.centre then return end
 if S.coach then return "body" end
 if S.under and (S.under.hand or S.under.machine or S.lifting) then return "chassis" end
 if S.under and S.posture155 and S.posture155.roll and not S.grip10 then
  if S.fluids1000 and S.fluids1000.held=="basin" then return "bay" end
  -- Allow low customer fittings through the same picker used on foot.
  -- Keep ordinary creeper input local to the chassis everywhere else.
  local t=S.bayEngineTargets090
  if t and S.job and S.job.physical090 and shadetree_coach600 and not M.busy(S)
     and not (S.hand or S.carry or S.diagnosis or S.test806 or S.maintenance)
     and ((t.bayDrain and (t.bayDrain-eye):length()<=M.reach)
       or (t.bayLower and (t.bayLower-eye):length()<=M.reach)) then
   local k=shadetree_coach600.walkup240(S,eye,f)
   if k=="bayDrain" or k=="bayLower" then return "panel",k end
  end
  if shadetree_bay1000 and shadetree_bay1000.creeper150 and not M.busy(S)
     and not (S.hand or S.carry or S.diagnosis or S.test806 or S.maintenance)
     and shadetree_bay1000.creeper150(S,eye,f) then return "bay" end
  -- The chassis keeps anything the player points straight at.
  local bolt=M.pick(S,eye,f)
  if bolt then
   local k=shadetree_undercar and shadetree_undercar.target(S,eye,f)
   local other=k and S.underTargets and S.underTargets[k]
   if not k or other and (bolt.box and under180.wins(S,eye,f,bolt,other)
     or not bolt.box and aim130.off(bolt.pos,eye,f)<aim130.off(other,eye,f)) then return "bay" end
  end
  return "chassis"
 end
 if S.grip10 or S.hand or S.carry or M.busy(S) then return "bay" end
 if S.measure or S.orbit or S.test806 or S.bench900 or S.spray or S.maintenance or S.timingLight then return end
 local id,name,verb,wheel=station()
 if id and not wheel then return "station",id,name,verb end
 if S.diagnosis then return "probe" end
 if S.under and shadetree_undercar then
  local k=shadetree_undercar.target(S,eye,f)
  -- A broad jack handle pick behind Bay 2 must not steal the scroll
  -- from a nut, guide pin or adjuster centered in the crosshair.
  if k and S.job and (S.job.brake080 or S.job.physical090) and shadetree_coach600 then
   local part=shadetree_coach600.walkup240(S,eye,f)
   if part and S.hitRunning090 and S.hitRunning090.key==part then return "panel",part end
   if part and S.bayEngineTargets090 and S.bayEngineTargets090[part] then return "panel",part end
   if part==S.job.task and part and (S.bayLug080 or not S.bayLugs080) then return "panel",part end
   if shadetree_bay1000 and shadetree_bay1000.looseAt240 then
    local loose=shadetree_bay1000.looseAt240(S,eye,f)
    local object=loose and S.data.bay1000 and S.data.bay1000.items[loose]
    if object and (object.ticket080==S.job.ticket or object.part090 or object.trim090) then return "bay" end
   end
  end
  -- A wide pipe or transmission target overlaps the lower bolt pattern
  -- from below. Compare actual offsets before routing the scroll event.
  if k and S.under.lift=="post" and S.mount and eye.z<S.mount.z-.40 and S.bell099 and shadetree_service then
   local bolt=bellTarget(S,eye,f)
   local other=S.underTargets and S.underTargets[k]
   if bolt and other then
    local miss=aim130.off(bolt.pos,eye,f)
    if miss<.019 and miss+.001<aim130.off(other,eye,f) then
     local hit=M.pick(S,eye,f)
     if hit and hit.kind=="service" and hit.id==bolt.id then return "bay" end
    end
   end
  end
  -- The rest of the engine hangs among the same pipes, links and rails.
  if k and under180.beneath(S,eye) then
   local hit=M.pick(S,eye,f)
   if hit and under180.wins(S,eye,f,hit,S.underTargets and S.underTargets[k]) then return "bay" end
  end
  -- A loose driveline piece with a bolt or a part to take off under the
  -- crosshair is bench work, whether the car is up or down.
  if k and k:match("^pickup_") then
   local bench=shadetree_undercar.automatic060
   if bench and bench.bay and bench.bay(S,eye,f) then return "bay" end
  end
  if k and shadetree_bay1000 and shadetree_bay1000.looseAt240 then
   local loose,firm,_,depth=shadetree_bay1000.looseAt240(S,eye,f)
   if loose and not M.chassisKeeps150(S,eye,f,k,firm,depth) then return "bay" end
  end
  if k then return "chassis",k end
 end
 if shadetree_coach600 and shadetree_coach600.walkup240 then
  local k=shadetree_coach600.walkup240(S,eye,f)
  if k and panelWins(S,eye,f,k) then return "panel",k end
 end
 if wheel then
  -- Picking up a loose fender or a part by the wheel takes precedence.
  if M.pick(S,eye,f) or shadetree_bay1000 and shadetree_bay1000.looseAt240 and shadetree_bay1000.looseAt240(S,eye,f) then return "bay" end
  return "station",id,name,verb
 end
 return "bay"
end

-- Advance a direct pour each frame. True once the fill completes.
function M.update(S,dt)
 local m=S and S.fluids1000
 if not m or not (m.pouring or m.return130) or not shadetree_maintenance then return false end
 if m.pouring and gameplay_walk and not gameplay_walk.isWalking() then
  local h=S.hand095
  m.pouring,m.bayPour090=nil,nil
  if h and m.held then shadetree_maintenance.setDown095(S,m,h.eye,h.f,true) end
  return true
 end
 return borrow(S,{maintenance=m},function() return shadetree_maintenance.advance(S,dt) end)
end
function M.message(S)
 local m=S and S.fluids1000
 if m and m.ttl and m.ttl>0 then return m.message end
end
return M
