-- Floor saddles act on the live chassis. Physics time is the only lift clock.
-- A contact interpolates the two ends of a structural member. The trolley and
-- stands have no free flying solver nodes or release-on-jolt callbacks.
local M={}
local abs,sqrt,min,max=math.abs,math.sqrt,math.min,math.max
local feet,rails,report,scan,session={},nil,0,0,nil
local force=vec3()
local frame=require("shadetreeRails430")
local function pick(p,origin)
 local best,a,b,t
 for _,pair in ipairs(rails) do
  local x=obj:getNodePosition(pair[1])
  local y=obj:getNodePosition(pair[2])
  local dx,dy=y.x-x.x,y.y-x.y
  local ax,ay=p.x-origin.x-x.x,p.y-origin.y-x.y
  local f=max(0,min(1,(ax*dx+ay*dy)/max(.00001,dx*dx+dy*dy)))
  local dist=(ax-f*dx)^2+(ay-f*dy)^2
  local z=origin.z+x.z+(y.z-x.z)*f-p.floor
  if dist<p.radius^2 and z>.02 and z<.95 and (not best or z<best) then
   best,a,b,t=z,pair[1],pair[2],f
  end
 end
 p.a,p.b,p.t,p.z=a,b,t,best
 if not p.h then p.h=min(p.goal,best or p.goal,p.jack and .10 or .26) end
 -- Never start by thrusting an already intersecting saddle through the car.
 if best and p.h>best+.015 then p.h=max(.02,best) end
end
function M.configure(id,list)
 if session~=id then feet={};session=id;rails=frame(v.data.nodes);enablePhysicsStepHook() end
 local nextFeet={}
 for i,s in ipairs(list) do
  local old=feet[i]
  if old and old.x==s[1] and old.y==s[2] and old.floor==s[3] then
   old.goal=s[4];nextFeet[i]=old
  else
   nextFeet[i]={x=s[1],y=s[2],floor=s[3],goal=s[4],jack=i==1,radius=i==1 and .157 or .124,load=0}
  end
 end
 feet=nextFeet
end
function M.clear()
 feet={};session=nil;rails=nil;report=0;scan=0
end
M.onReset=M.clear
local function push(cid,f)
 force:set(0,0,f)
 obj:applyForceVector(cid,force)
end
local function contact(p,origin,dt,find)
 if p.goal<=0 then p.load=0;p.a=nil;p.h=nil;return end
 if not p.h or find and not p.a then pick(p,origin) end
 local speed=p.jack and (p.goal>p.h and .118 or .145) or .13
 p.h=p.h+max(-speed*dt,min(speed*dt,p.goal-p.h))
 local load=0
 if p.a then
  local a,b,t=p.a,p.b,p.t
  local x,y=obj:getNodePosition(a),obj:getNodePosition(b)
  local dx=origin.x+x.x+(y.x-x.x)*t-p.x
  local dy=origin.y+x.y+(y.y-x.y)*t-p.y
  -- Integrate the contact velocity on the physics clock. A stale world
  -- transform after a focus change must not act as a hydraulic impulse.
  local vz=obj:getNodeVelocityVector(a).z*(1-t)+obj:getNodeVelocityVector(b).z*t
  local measured=origin.z+x.z+(y.z-x.z)*t-p.floor
  p.z=p.z+vz*dt
  p.z=p.z+dt*max(-.032,min(.032,(measured-p.z)*6))
  local gap=p.h-p.z
  if dx*dx+dy*dy>(p.radius+.026)^2 or gap>.07 or gap<-.015 and find and p.load<20 then
   p.a=nil
  elseif gap>0 then
   load=max(0,min(15600,610000*gap-6800*vz))
   push(a,load*(1-t));push(b,load*t)
  end
 end
 p.load=p.load+(load-p.load)*min(1,dt*28)
end
function M.onPhysicsStep(dt)
 if not session or dt<=0 then return end
 dt=min(dt,.001)
 local origin=obj:getPosition()
 scan=scan-dt
 for _,p in ipairs(feet) do contact(p,origin,dt,scan<=0) end
 if scan<=0 then scan=.065 end
end
function M.updateGFX(dt)
 if not session then return end
 report=report-dt
 if report>0 then return end
 report=.055
 local values={}
 for i,p in ipairs(feet) do values[i]={p.h or 0,math.floor(p.load+.5)} end
 obj:queueGameEngineLua(string.format("if shadetree_workshop and shadetree_workshop.support430 then shadetree_workshop.support430(%d,%d,%s) end",obj:getId(),session,serialize(values)))
end
return M

