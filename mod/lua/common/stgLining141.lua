-- Sliding lining gauge. The stop rests on the friction face. Measure
-- remaining material only, never the steel backing. No persistent contact.
local M={}
local friction=extensions and require("stgFriction090") or dofile("mod/lua/common/stgFriction090.lua")
local sides={"FL","FR","RL","RR"}
function M.corner(j,i)
 if not j or not j.physical090 then return end
 local c=j.running090 and j.running090[sides[i]]
 if not c or not c.wheelOff or i>2 and c.parts.drum~=false then return end
 local k=i<=2 and "pad" or "shoe"
 if c.parts[k]~=false then return c end
end
local function project(d,i)
 local car=d.business and d.business.car500
 local r=d.vehicle600 and d.vehicle600.running
 if not (car and car.wheels and car.wheels[i]==0 and r and r.parts and r.wear) then return end
 if i>2 and r.parts["drum"..i]~=0 then return end
 local slot=(i<=2 and "pad" or "shoe")..i
 local grade=r.parts[slot]
 if grade and grade>0 then return r.wear[slot..":"..grade] or 0 end
end
local function reading(S,k)
 if type(k)~="string" then return end
 local bay,n=k:match("^lining141_([bp])([1-4])$")
 local i=tonumber(n)
 if not i then return end
 local wear
 if bay=="b" then
  local B=shadetree_service600
  local job=S.job
  local j=S.data.business and S.data.business.service600 and S.data.business.service600.job
  if not (B and M.corner(job,i) and j and j.n==job.ticket and j.running090==job.running090) then return end
  wear=B.running090.values(j,"brake"..sides[i])
 else wear=project(S.data,i) end
 if wear then
  return (i<=2 and 11 or 6)*(100-wear)/100,i,bay=="b"
 end
end
function M.use(S,k)
 local m=S.diagnosis
 local axis=m.axes141 and m.axes141[k]
 local p=S.diagnosisTargets and S.diagnosisTargets[k]
 local mm,i,bay=reading(S,k)
 if not (axis and p and mm) then return false,"Expose the lining first" end
 local v=core_camera.getPosition()-p
 if v:dot(axis)<.01 or v:length()>1.65 then return false,"Move closer to the outside face" end
 m.probe141,m.mm141,m.dwell141=k,mm,.8
 local msg=string.format("%s %s   /   %.1f mm",sides[i],i<=2 and "pad" or "shoe",mm)
 if bay then
  local b=S.data.business.service600
  local j=b.job
  -- Proof still requires the assembled car. Only a measured corner earns
  -- an entry here, never the adjacent wheel or a project car in the bay.
  if not S.job.axle370 then
   local id="brake"..sides[i]
   local r=j.state[id] or {step=0}
   r.seen,r.read093,r.prior093=true,msg,nil
   j.state[id],j.last=r,id
   S.job=shadetree_service600.current(S.data)
  end
  msg="Bay 2   /   "..msg
 end
 return true,msg
end
function M.layout(S,t,m,place)
 m.axes141={}
 local eye=core_camera.getPosition()
 local function point(key,p,axis)
  local v=eye-p
  if v:length()<=1.65 and v:dot(axis)>.01 then t[key],m.axes141[key]=p,axis end
 end
 for i,h in pairs(S.edges141 or {}) do
  if M.corner(S.job,i) then point("lining141_b"..i,h.point,h.axis) end
 end
 local hubs
 for i=1,4 do
  if project(S.data,i) and shadetree_chassis then
   hubs=hubs or shadetree_chassis.hubs(S)
   if hubs[i] then
    local side=i%2==1 and -1 or 1
    local state=friction.stage(S.data.vehicle600.running,i)
    local x,y,z=friction.edge1500(i,state)
    local pos=vec3(side*x,y,z)
    point("lining141_p"..i,hubs[i]+S.rot*pos,S.rot*vec3(side,0,0))
   end
  end
 end
 local key=m.probe141
 local p,r=m.gaugePos,m.gaugeAxis
 if key and t[key] and m.dwell141>0 and reading(S,key)==m.mm141 then
  local axis=m.axes141[key]
  local up=vec3(0,0,1)
  -- Angle out through the jaw opening. Draw from the hooked stop, not
  -- from the centre of the barrel. The backing plate is outside the span.
  if tonumber(key:sub(-1))<=2 then axis=(axis+up:cross(axis)*.52):normalized();up=up*(-1) end
  r=quatFromDir(up:cross(axis),up)
  p=t[key]-r*vec3(-.083,.010,.010)
  place("lining141",p,r)
 else m.probe141=nil end
 place("depthPin141",p+r*vec3(-(m.mm141 or 0)*.001,0,0),r)
end
return M
