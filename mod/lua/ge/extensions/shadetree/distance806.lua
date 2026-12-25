-- Shadetree 0.8.6 engine mileage. Integrates d.meters806 from the driven
-- vehicle's own position changes. Teleports, jumps, vehicle or engine swaps,
-- stand work and coupled towing reset the anchor instead of counting.
local M={}
local STEP=250
local last

local function coupled(id)
 if not core_trailerRespawn or not core_trailerRespawn.getTrailerData then return false end
 local ok,t=pcall(core_trailerRespawn.getTrailerData)
 if not ok or type(t)~="table" then return false end
 for k,x in pairs(t) do
  if k==id or type(x)=="table" and x.trailerId==id then return true end
 end
 return false
end

local function finite(n) return type(n)=="number" and n==n and n>-math.huge and n<math.huge end

function M.meters(d)
 local m=type(d)=="table" and d.meters806
 return finite(m) and m>0 and m or 0
end

function M.reset() last=nil end

function M.tick(d,v,dtSim)
 if type(d)~="table" then last=nil;return false end
 local m=M.meters(d)
 d.meters806=m
 local ok,id,p=pcall(function() return v:getID(),v:getPosition() end)
 if not ok or not p or not finite(p.x) or not finite(p.y) or not finite(p.z) then last=nil;return false end
 local key=tostring(d.serial)
 local svc=type(d.service)=="table" and d.service.stage
 if not finite(dtSim) or dtSim<=0 or dtSim>.25 or svc~="vehicle" or coupled(id) then last=nil;return false end
 local prev=last
 last={id=id,key=key,x=p.x,y=p.y,z=p.z}
 if not prev or prev.id~=id or prev.key~=key then return false end
 local dx,dy,dz=p.x-prev.x,p.y-prev.y,p.z-prev.z
 local step=math.sqrt(dx*dx+dy*dy)
 if step/dtSim>90 or math.abs(dz)/dtSim>12 then return false end
 local okv,vel=pcall(function() return v:getVelocity() end)
 if okv and vel and finite(vel.x) and finite(vel.y) then
  if step>math.sqrt(vel.x*vel.x+vel.y*vel.y)*dtSim*1.5+.05 then return false end
 end
 d.meters806=m+step
 local r=shadetree_metering900 and shadetree_metering900.rebuild065
 if step>0 and r then r.age(d,step) end
 return math.floor(d.meters806/STEP)>math.floor(m/STEP)
end

return M
