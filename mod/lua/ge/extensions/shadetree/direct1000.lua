-- Direct work. Service, top end, bottom end, ignition and fluid targets are
-- reachable at once, so the player never switches work modes. prepare/finish
-- wrap the workshop position() pass; act borrows the owning mode for one call.
local M={}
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
 if not eligible(S) then
  local m=S and S.fluids1000
  if m then m.held,m.pouring,m.bayPour090=nil,nil,nil end
  return false
 end
 local d=S.data
 local stage=d.service.stage
 local old={maintenance=S.maintenance,equipment901=S.equipment901}
 for _,k in ipairs(flags) do old[k]=S[k] end
 S.saved1000=old
 S.surgery=true
 S.shortblock=stage=="stand"
 S.service=true
 if stage=="vehicle" and not S.transfer then
  -- stand.position deploys crane and stand for S.service. Present the cached
  -- state so it skips; until that cache exists, skip in-car service targets.
  if S.standStage=="vehicle" then S.equipment901=true else S.service=false end
 end
 S.maintenance=fluids(S)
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
local function intake(S,eye,f,depth)
 local A,d,pos=shadetree_assembly,S.data,S.pos
 if not A or not pos or not d.loc then return false end
 local function near(p,r)
  if not p then return false end
  local v=p-eye
  local t=v:dot(f)
  return t>.05 and t<=depth+.03 and (v-f*t):length()<r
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
 if top>0 and exposed and pos[exposed] and near(pos[exposed]+up*(A.defs[exposed] and .065 or .012),.07) then return true end
 return false
end

local function level(S,kind,id)
 local d=S.data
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
 elseif kind=="shortblock" and name:match("Bolt$") and d.bottom[name] then return d.bottom[name][i]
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

-- A casting with nothing left holding it. Its empty holes then only win when
-- the player points right at one.
local function loose099(d,id)
 local kind,b=id:match("^(%a+)([12]?)$")
 b=tonumber(b)
 if kind=="pan" then
  for i=1,8 do if d.bottom.panBolt[i]~=0 then return false end end
  return true,"^panBolt"
 elseif kind=="exhaust" then
  local t=d.bay1000 and d.bay1000.stops120 or {}
  for i=1,4 do if (t["fixexhaust"..b..i] or 3)~=0 then return false end end
  return true,"^fixexhaust"..b
 elseif kind=="head" then
  if d.top.exhaust[b] then return false end
  for i=b*8-7,b*8 do if d.top.bolt[i]~=0 or d.service.rockers[i] or d.service.rods[i] then return false end end
  return true,"^%a+%d+$"
 end
end
local function yields099(S,eye,f,best,id)
 if not best or best.kind=="spark" or best.kind=="maintenance" then return false end
 local free,small=loose099(S.data,id)
 if not free or not best.id:match(small) or best.id:match("^exhaust") or best.id:match("^head") then return false end
 local v=best.pos-eye
 return (v-f*v:dot(f)):length()>.012
end
-- Over the fender a loose casting sits among leads, plugs, mounts and hoses.
-- Those keep a direct aim. Anywhere else on the casting means the casting.
local function bay099(S,eye,f,best,id,front)
 if not loose099(S.data,id) then return false end
 if best.id==id then return false end
 local v=best.pos-eye
 local depth=v:dot(f)
 return (v-f*depth):length()>(depth<front-.05 and .035 or .016)
end
-- From the creeper only the bellhousing bolts are in reach of a wrench.
local function under099(S,eye,f)
 local bolts=S.bell099
 if S.grip10 or not bolts or not next(bolts) or S.data.service.stage~="vehicle" then return end
 local id=shadetree_service.aim(S,eye,f,bolts,.045)
 local p=id and bolts[id]
 local distance=p and (p-eye):length()
 if not p or distance>M.reach then return end
 local n=level(S,"service",id)
 return {kind="service",id=id,pos=p,distance=distance,level=n,fastener=n~=nil,label=label(S,"service",id)}
end
function M.pick(S,eye,f)
 if rolling(S) then return shadetree_service and eligible(S,true) and under099(S,eye,f) or nil end
 if not S or not S.ready1000 or not eligible(S) or not shadetree_service then return nil end
 local m=S.fluids1000
 local hands=m and (m.held or m.pouring)
 if shadetree_dipstick130 then
  local h=shadetree_dipstick130.pick(S,eye,f,m)
  if h and h.distance<=M.reach then return h end
 end
 -- Pick the near face of the cylinder while keeping both fittings distinct.
 local kit=S.kitTargets120
 if kit and not hands and not S.grip10 then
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
 for _,src in ipairs(sources) do
  local kind,targets=src[1],S[src[2]]
  local skip=hands and kind~="maintenance" or kind=="maintenance" and not shadetree_maintenance
  if targets and not skip then
   local radius=src[3] or (S.data.service.stage=="vehicle" and .083 or .033)
   local colors=src[4] and S[src[4]]
   -- Leave fluid fills to the jug; the shortblock shortcut would fill instantly.
   local pool=targets
   if kind=="shortblock" and shadetree_maintenance and (targets.oil or targets.coolant) then
    pool={}
    for k,p in pairs(targets) do if k~="oil" and k~="coolant" then pool[k]=p end end
   end
   local id,angle,weighted,direct=shadetree_service.aim(S,eye,f,pool,radius,colors)
   local p=id and pool[id]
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
      best,score={kind=kind,id=id,pos=p,distance=distance},s
     end
    end
   end
  end
 end
 -- Hardware on the pan keeps its own small target. Anything else behind the
 -- pan wall gives way to the pan.
 local wall=not hands and not S.grip10 and S.bottomTargets and S.bottomTargets.pan
  and shadetree_shortblock.panDepth099 and shadetree_shortblock.panDepth099(S,eye,f)
 if wall and wall<=M.reach then
  local own=best and (best.kind=="shortblock" and best.id:match("^panBolt") or best.kind=="maintenance" and best.id=="drain")
  if not best or not own and (best.pos-eye):dot(f)>wall-.005 or own and yields099(S,eye,f,best,"pan") then
   best={kind="shortblock",id="pan",pos=eye+f*wall,distance=wall}
   face=nil
  end
 end
 -- The big castings take any spot no smaller part claims, and hide whatever
 -- is on their far side.
 if not hands and not S.grip10 and S.surgeryTargets and shadetree_shortblock.rayBox099 then
  local depth=best and (best.pos-eye):dot(f)
  local solid,near
  for _,box in ipairs(S.solids099 or {}) do
   local bay=S.solids099.bay
   if S.surgeryTargets[box.id] and (not bay or f.z<-.2 and eye.z>box.origin.z+.2) then
    local a,b=shadetree_shortblock.rayBox099(box,eye,f)
    if a and a<=M.reach and (not depth or not bay and depth>b+.01 or yields099(S,eye,f,best,box.id) or bay and bay099(S,eye,f,best,box.id,a)) and (not near or a<near) then solid,near=box,a end
   end
  end
  if solid then best={kind="surgery",id=solid.id,pos=eye+f*near,distance=near};face=nil end
 end
 if not best then return nil end
 if face and face.distance+.06<best.distance and level(S,best.kind,best.id)==nil then best=face end
 best.level=level(S,best.kind,best.id)
 best.fastener=best.level~=nil
 best.label=label(S,best.kind,best.id)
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
  if id=="valve" or id=="coupling230" then
   if delta~=0 then return false,"Press E at the fitting" end
   return shadetree_performance.use(S.data,id,0)
  end
  if id=="jet" or id=="fuel" then return shadetree_performance.use(S.data,id,delta) end
  if id=="r6idler" or id=="r6rail" or id=="n2prog" then return shadetree_performance.use(S.data,id,delta) end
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
  return part(S.data,id,function() return shadetree_bottom.act(S.data,id,delta) end)
 end,
 spark=function(S,id,delta)
  if id:match("^plug") and delta~=0 then delta=delta>0 and 1 or -1 end
  return part(S.data,id,function() return shadetree_assembly.sparkAction(S.data,id,delta) end)
 end,
 maintenance=function(S,id,delta)
  if delta~=0 and id~="filter" and id~="drain" and id~="charger" and id~="regulator" and id~="upperHose" and id~="lowerHose" then return false,"Use K" end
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
 local below=rolling(S) and type(hit)=="table" and hit.kind=="service" and type(hit.id)=="string" and hit.id:match("^bell%d$")
 if not eligible(S,below) then return false,"Hands or another mode are busy" end
 if type(hit)~="table" or not actions[hit.kind] or type(hit.id)~="string" then return false,"Aim at a marker" end
 delta=delta or 0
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
local function beside117(S,eye,f,k)
 local C=shadetree_coach600
 local face=C.face117 and C.face117(S,k)
 -- A brace is taken by a wide area round its middle. A freed intake seen
 -- past it is the intake.
 if face and shadetree_bay1000 and shadetree_bay1000.intake118 then
  local v=face-eye
  if (v-f*v:dot(f)):length()>.065 then
   local on,why=shadetree_bay1000.intake118(S,eye,f,function() end)
   if on and not why then return true end
  end
 end
 local h=face and M.pick(S,eye,f)
 if not h or not h.pos then return false end
 if not h.fastener then
  if h.id=="pan" then return false end
  for _,box in ipairs(S.solids099 or {}) do if h.kind=="surgery" and box.id==h.id then return false end end
 end
 local function off(p) local v=p-eye;return (v-f*v:dot(f)):length() end
 return off(h.pos)<off(face)
end
function M.focus240(S,eye,f,station)
 if not S or not S.rear1000 or not S.centre then return end
 if S.coach then return "body" end
 if S.under and (S.under.hand or S.under.machine or S.lifting) then return "chassis" end
 if S.under and S.posture155 and S.posture155.roll and not S.grip10 then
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
  -- The chassis keeps anything the player points straight at.
  local bolt=M.pick(S,eye,f)
  if bolt then
   local k=shadetree_undercar and shadetree_undercar.target(S,eye,f)
   local function off(p)
    local v=p-eye
    return (v-f*v:dot(f)):length()
   end
   local other=k and S.underTargets and S.underTargets[k]
   if not k or other and off(bolt.pos)<off(other) then return "bay" end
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
  if k then return "chassis",k end
 end
 if shadetree_coach600 and shadetree_coach600.walkup240 then
  local k=shadetree_coach600.walkup240(S,eye,f)
  if k and not beside117(S,eye,f,k) then return "panel",k end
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
