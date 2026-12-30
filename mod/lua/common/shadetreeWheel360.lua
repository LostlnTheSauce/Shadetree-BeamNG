-- A wheel remains the same loose part through carrying, rolling and settling.
-- Only the local rolling animation is transient. Every intermediate x,y also
-- has room for the wheel to lie flat, including after a save/reload.
local M={}
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local function carrier()
 return shadetree_coach600 and shadetree_coach600.carrier360 and shadetree_coach600.carrier360()
end
local function matches(o,s)
 if type(s)~="table" or type(s.corner)~="number" or not profile.corners[s.corner] or type(o.wheel2302)~="string" then return end
 local i=s.corner
 local n=tonumber(o.wheel2302:match(i<=2 and "^front(%d+)$" or "^rear(%d+)$"))
 if not n then return end
 local rim=profile.rim500(i,n)
 if not rim then return end
 local mesh=i%2==1 and rim.mesh or rim.right
 local tread
 for _,t in ipairs(rim.options) do if o.model==(i%2==0 and t.rightService or t.service) then tread=i%2==1 and t.tread or t.right end end
 if not tread then return end
 local seen={}
 for _,f in ipairs(s.flex) do
  if seen[f.mesh] or (f.mesh~=mesh and f.mesh~=tread and (n~=1 or f.mesh~=profile.capMesh)) then return end
  seen[f.mesh]=true
 end
 return seen[mesh] and seen[tread]
end
function M.bounds500(key)
 local spec=profile.service500[key]
 return spec and spec.bounds
end
function M.valid(o)
 if o.wheel2302 and (type(o.wheel2302)~="string" or not profile.service500[o.model]) then return false end
 if o.wheel2302 then
  local sku=o.wheel2302
  local i=sku:match("^front") and 1 or 3
  local n=tonumber(sku:match("^front(%d+)$") or sku:match("^rear(%d+)$"))
  local rim=n and profile.rim500(i,n)
  if not rim or sku~=(i==1 and "front" or "rear")..n then return false end
  local t=rim.byId[profile.service500[o.model].tire.id]
  if not t or t.service~=o.model and t.rightService~=o.model then return false end
 end
 local s=o.cage360
 if not s then return s==nil end
 local c=carrier()
 return c and c.valid(s,true) and matches(o,s)
end
local function capture(S,o,i,n)
 if not S.id or not core_vehicle_manager or not core_vehicles or not carrier() then return end
 local car=scenetree.findObjectById(S.id)
 local data=core_vehicle_manager.getVehicleData(S.id)
 if not car or car:getJBeamFilename()~=profile.id or not data or not data.vdata then return end
 local spec=profile.parts(S.data,i,n)
 if not spec then return end
 local names={}
 for _,f in pairs(data.vdata.flexbodies or {}) do
  local name=f.originalMesh or f.mesh and f.mesh:gsub("D+$","")
  -- A stock hubcap is already a separate loose part before the wheel comes off.
  if (name==spec.mesh or name==spec.tread)
   and profile.corner(f,data.vdata.nodes)==i then names[f.mesh]=true end
 end
 local shape=carrier().capture(car,data,{},S.rot,nil,{},names)
 if not shape then return end
 shape.corner=i
 if matches(o,shape) then o.cage360=shape end
end
function M.capture(S,o,i,n)
 -- A custom or unavailable native rim always leaves a usable service model.
 local ok,msg=pcall(capture,S,o,i,n)
 if not ok and log then log("W","Shadetree","Wheel fallback "..tostring(msg)) end
end
local up=vec3(0,0,1)
-- Roll phase only offsets the tread and valve visually, keeping a round
-- tire's occupied floor area independent of the angle of its spokes.
local resting=setmetatable({},{__mode="k"})
-- Returns center, orientation in the service model's local +Z rim frame.
local function pose(S,id,o,p,q)
 local r=S.roll360
 if r and id==r.id and r.item==o and S.grip10~=id then
  local dir=S.rot*vec3(r.dx,r.dy,0)
  local a=r.tip*r.tip*math.pi*.5
  local axis=dir:cross(up)*math.cos(a)+up*math.sin(a)
  local height=r.radius*math.cos(a)+o.h*.5*math.sin(a)+r.lift
  local tangent=dir*math.cos(r.spin)+axis:cross(dir)*math.sin(r.spin)
  return (S.road170 and S.road170.floor or S.centre)+S.rot*vec3(o.x,o.y,height),quatFromDir(tangent,axis)
 end
 return p+up*(o.h*.5),resting[o] and quatFromEuler(0,0,resting[o])*q or q
end
function M.show(S,id,o,p,q,show,key)
 local pos,rot=pose(S,id,o,p,q)
 local shape=o.cage360
 if shape and S.id and core_vehicles and carrier() and matches(o,shape) then
  -- The native Barstow mesh uses a transverse axle. The outer rim points
  -- left on FL/RL and right on FR/RR. Leave the exposed wheel face up.
  local front=rot*vec3(0,1,0)
  local normal=rot*up
  local side=shape.corner%2==1 and -1 or 1
  local actual=quatFromDir(front,normal:cross(front)*side)
  local origin=pos-actual*vec3(unpack(shape.center))
  local it={sku="wheel360_"..id,wheel360=true}
  if carrier().show(S,it,shape,origin,actual) then return end
 end
 local g=shadetree_bounds1000[o.model] or M.bounds500(o.model)
 if g then show(key,o.model,pos-rot*vec3(g.x,g.y,g.z+g.h*.5),rot) end
end
function M.finish(S)
 if S.panelActors350 and carrier() then carrier().sweep(S,true) end
end
local function obstructed(r,a,x,y)
 if a==r.item or a.haul390 or a.z>=r.radius*2+.02 then return end
 local c,s=math.abs(math.cos(a.yaw or 0)),math.abs(math.sin(a.yaw or 0))
 return math.abs(a.x-x)<r.radius+.5*(c*a.w+s*a.l) and math.abs(a.y-y)<r.radius+.5*(c*a.l+s*a.w)
end
local function clear(S,r,x,y,items,surfaces)
 local radius=r.radius
 if math.abs(x)>3.85 or y< -5.75 or y>5.62 or math.abs(x)<1.1+radius and math.abs(y)<2.74+radius then return false end
 for _,b in pairs(surfaces) do if obstructed(r,b,x,y) then return false end end
 for _,b in pairs(items) do if obstructed(r,b,x,y) then return false end end
 if S.mount then
  local rel=(S.road170 and S.road170.floor or S.centre)+S.rot*vec3(x,y,0)-S.mount
  if rel.x*rel.x+rel.y*rel.y<(.53+radius)^2 then return false end
 end
 if S.rigAim350 then
  local p=(S.road170 and S.road170.floor or S.centre)+S.rot*vec3(x,y,0)
  for _,target in ipairs(S.rigAim350) do
   local d=p-target[2]
   if d.x*d.x+d.y*d.y<(radius+target[3])^2 then return false end
  end
 end
 if S.underTargets then
  local p=(S.road170 and S.road170.floor or S.centre)+S.rot*vec3(x,y,0)
  for k,t in pairs(S.underTargets) do
   if k=="transJack" or not S.rigAim350 and (k=="jack" or k:match("^stand[1-4]$")) then
    local d=p-t
    if d.x*d.x+d.y*d.y<(radius+(k=="jack" and .5 or .21))^2 then return false end
   end
  end
 end
 return true
end
local function rest(o,x,y)
 o.x,o.y,o.z=x,y,0
 o.rx,o.ry,o.rz=x,y,0
 o.yaw,o.sleep,o.vx,o.vy,o.vz,o.guard=0,true,0,0,0,nil
end
function M.release(S,o,f,x,y,z,items,surfaces)
 local dx=f:dot(S.rot*vec3(1,0,0))
 local dy=f:dot(S.rot*vec3(0,1,0))
 local len=math.sqrt(dx*dx+dy*dy)
 if len<.23 then return end
 if S.roll360 and S.roll360.id~=S.grip10 then return false,"Catch the rolling wheel or wait for it to stop" end
 local r={item=o,id=S.grip10,dx=dx/len,dy=dy/len,spin=0,radius=.5*math.max(o.w,o.l),speed=.5+len*1.12,tip=0,vz=0}
 if not clear(S,r,x,y,items,surfaces) then return false,"Find clear floor to roll or use E to lay flat" end
 rest(o,x,y)
 r.lift=math.max(0,z+o.h*.5-r.radius)
 S.roll360=r
 if shadetree_roadside170 then shadetree_roadside170.placed(S,S.grip10,o) end
 S.grip10=nil
 return true,"E   Catch wheel"
end
function M.step(S,dt,items,surfaces)
 local r=S.roll360
 if not r then return end
 local o=r.item
 if items[r.id]~=o or o.haul390 or S.grip10==r.id or S.under and S.under.looseWheel==r.id then S.roll360=nil;return end
 -- Substep for uneven frame times. Invert the wheel's angular speed with
 -- the direction of travel. Stopping dissipates speed before it falls flat.
 local left=math.min(.2,dt)
 while left>0 do
  local h=math.min(left,1/60);left=left-h
  local ds=h*r.speed
  local x,y=o.x+r.dx*ds,o.y+r.dy*ds
  if r.speed>0 and clear(S,r,x,y,items,surfaces) then
   rest(o,x,y)
   r.spin=r.spin-ds/r.radius
   if r.lift<=0 then r.speed=math.max(0,r.speed-h*.61) end
  else r.speed=0 end
  if r.lift>0 then
   r.vz=r.vz-9.81*h
   r.lift=math.max(0,r.lift+h*r.vz)
   if r.lift==0 and r.vz< -1 then r.vz=-r.vz*.24;r.lift=.001 end
  elseif r.speed<.28 then
   r.tip=math.min(1,r.tip+h*2)
   if r.tip==1 then
    resting[o]=math.atan2(r.dx,r.dy)-r.spin
    S.roll360=nil
    if shadetree_foley805 then shadetree_foley805.event(S,"floor") end
    return true
   end
  end
 end
end
return M
