-- Virtual inertia rollers. Only the two driven wheels lose contact friction.
-- No position, input or gear changes. Retain front lock while slowing the drums.
local M={}
local run
function M.locked() return run~=nil end
local abs,max,min=math.abs,math.max,math.min
local function reply(key,...)
 local values={obj:getID(),key,...}
 obj:queueGameEngineLua("if shadetree_rollers then shadetree_rollers.reading("..table.concat(values,",")..") end")
end
local function trip(r,reason)
 if not r.stop then r.failure=reason end
 r.stop=true
end
local function restore(code)
 local r=run
 if not r then return end
 run=nil
 if r.filter and r.filter.nodeCollision==r.treadFilter then r.filter.nodeCollision=r.original end
 for id,co in pairs(r.nodes) do obj:setNodeFrictionSlidingCoefs(id,co[1],co[2]) end
 reply(r.key,code or 0)
end
function M.begin(key)
 if run or obj:getVelocity():length()>.45 then reply(key,-1);return end
 local engine=powertrain.getDevice("mainEngine")
 if not engine then reply(key,-1);return end
 local r={key=key,engine=engine,nodes={},rear={},front={},elapsed=0,dead=0,age=0,time=0,hp=0,nm=0,av=0,stop=false}
 for _,w in pairs(wheels.wheels) do
  if w.isBroken or not w.coreData then reply(key,-1);return end
  if w.isPropulsed then
   if not w.treadNodes or not next(w.treadNodes) or w.isTireDeflated or w.isPunctured then reply(key,-1);return end
   r.rear[#r.rear+1]=w
   for _,id in pairs(w.treadNodes) do
    local n=v.data.nodes[id]
    local f=n.frictionCoef or 1
    r.nodes[id]={f,n.slidingFrictionCoef or f}
   end
  else r.front[#r.front+1]=w end
 end
 if #r.rear~=2 or #r.front~=2 or not next(r.nodes) then reply(key,-1);return end
 run=r
 local box=powertrain.getDevice("gearbox")
 if box and type(box.gearRatios)=="table" then
  local values={obj:getID(),key}
  for i=1,8 do
   local ratio=box.gearRatios[i]
   if not ratio or ratio<.3 or ratio>8 then break end
   values[#values+1]=ratio
  end
  if #values>2 then obj:queueGameEngineLua("if shadetree_rollers then shadetree_rollers.gears("..table.concat(values,",")..") end") end
 end
 -- Virtual drums sit on the road mesh. Ignore only the locked tire contact
 -- particles. Other collisions, smoke and all physics still run normally.
 if particlefilter and type(particlefilter.nodeCollision)=="function" then
  r.filter,r.original=particlefilter,particlefilter.nodeCollision
  r.treadFilter=function(p,...)
   if run==r and p and r.nodes[p.id1] then return end
   return r.original(p,...)
  end
  r.filter.nodeCollision=r.treadFilter
 end
 for id in pairs(r.nodes) do obj:setNodeFrictionSlidingCoefs(id,0.0001,0.0001) end
 enablePhysicsStepHook()
 reply(key,1,0,0,0,0,0,0)
end
function M.beat(key) if run and run.key==key then run.dead=0 end end
function M.finish(key) if run and run.key==key then run.stop=true end end
function M.onPhysicsStep(dt)
 local r=run
 if not r then return end
 r.dead=r.dead+dt
 r.age=r.age+dt
 local rpm=r.engine.outputAV1*9.549296586
 local power,av=0,0
 for _,w in ipairs(r.front) do w.coreData.brakingTorque=max(w.coreData.brakingTorque,3500) end
 for _,w in ipairs(r.rear) do
  local speed=w.angularVelocity*w.wheelDir
  av=av+abs(speed)*w.radius*1.8
  power=power+w.propulsionTorque*w.angularVelocity
  if w.isBroken or w.isTireDeflated or w.isPunctured then trip(r,-4) elseif speed< -8 then trip(r,-3) end
 end
 local throttle=electrics.values.throttle or 0
 -- A fixed fraction of shaft torque can bog a big cam below its usable band.
 -- Trim only drum resistance using measured acceleration. Wheel work is still
 -- integrated from signed, unmodified torque and angular velocity above.
 local gear=electrics.values.gearIndex or 0
 if throttle<.75 or av<10 or gear<=0 or r.gear160~=gear or r.stop then
  r.gear160,r.anchor160,r.wait160,r.relief160=gear,rpm,0,0
 else
  r.wait160=r.wait160+dt
  if r.wait160>=.22 then
   local rise=(rpm-r.anchor160)/r.wait160
   if rise<160 then r.relief160=min(.16,r.relief160+.011)
   elseif rise>265 then r.relief160=max(0,r.relief160-.006) end
   r.wait160,r.anchor160=0,rpm
  end
 end
 if r.dead>1 then trip(r,-5) elseif r.age>60 or av>240 then r.stop=true end
 for _,w in ipairs(r.rear) do
  local t=w.coreData
  -- Eddy-current style load. Absorb most of the positive axle torque and
  -- ease the load above 60 km/h as tire and driveline losses build.
  local drive=max(0,w.propulsionTorque*w.wheelDir)
  local target=drive*min(.94-r.relief160-max(0,min(20,av-60))*.0006,av*.11)
  local load=r[w] or 0
  r[w]=load+(target-load)*min(1,dt/.012)
  t.brakingTorque=t.brakingTorque+(r.stop and 2800 or r[w])
 end
 r.time=r.time+dt
 r.hp=r.hp+power*dt/745.699872
 r.nm=r.nm+power*dt/max(55,r.engine.outputAV1)
 r.av=r.av+av*dt
 if r.stop then
  if av<1 and throttle<.12 then
   r.elapsed=r.elapsed+dt
   if r.elapsed>.18 then restore(r.failure or 0);return end
  else r.elapsed=0 end
 end
 if r.time>.05 then
  if obj:getVelocity():length()>.9 then trip(r,-6) end
  reply(r.key,r.stop and 2 or 1,math.floor(rpm),r.hp/r.time,r.nm/r.time,r.av/r.time,throttle,electrics.values.gearIndex or 0,electrics.values.throttle_input or throttle)
  r.hp,r.nm,r.av,r.time=0,0,0,0
 end
end
function M.reset() restore(-2) end
M.onReset=M.reset
M.onExtensionUnloaded=M.reset
return M
