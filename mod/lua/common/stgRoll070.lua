-- The actual blue stand rolls anywhere on the shop floor. Things you can see
-- stop it. The crane only matters when it lifts. Save a parked pose only.
local M={}
local aim=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local W,L=.45,.61
-- Trolley and bridge travel, as limits for the stand centre underneath.
local CRANE={-.48,4.12,.54,4.97}
local HAND,STEP,SPEED=1.65,.045,3.6
-- Room limits for the stand centre, then the furniture that never moves. The
-- marked bay stays reserved so a parked stand never meets the returning car.
-- Only these decide whether a saved pose is usable, so clutter cannot move it.
local ROOM={-5.15,5.45,-6.04,6.84}
local fixed={
 {0,0,1.03,2.62,"Keep the marked car bay clear"},
 {4.46,-.28,.5,3.37,"Right bench in the way"},
 {.89,6.71,1.405,.44,"Back bench in the way"},
 {-4.78,1.475,.6,2.725,"Left bench in the way"},
 {-4.92,-4.92,.43,1,"Low bench in the way"},
 {-1.85,6.97,1.18,.305,"Shelves in the way"},
 {3.73,6.97,1.18,.305,"Shelves in the way"},
}
local function num(v) return type(v)=="number" and v==v and v>-math.huge and v<math.huge end
local function floorOK(x,y)
 if not num(x) or not num(y) then return false end
 if x<ROOM[1] or x>ROOM[2] or y<ROOM[3] or y>ROOM[4] then return false,"Wall in the way" end
 for _,p in ipairs(fixed) do
  if math.abs(x-p[1])<p[3]+W and math.abs(y-p[2])<p[4]+L then return false,p[5] end
 end
 return true
end
function M.coords(S,saved)
 if S and S.loft130 and S.rear1000 then
  local b=S.data.business
  local r=not saved and S.roll070 or b and b.cart070
  if type(r)=="table" and floorOK(r.x,r.y) then return r.x,r.y end
 end
 return 3.74,4.62
end
-- Can the hook come straight down over the stand?
function M.reach(S)
 local x,y=M.coords(S)
 local eps=1e-6 -- saved positions exactly on a rail can round past its end
 if x>=CRANE[1]-eps and x<=CRANE[2]+eps and y>=CRANE[3]-eps and y<=CRANE[4]+eps then return true end
 return false,"Roll the stand back under the crane first"
end
-- Where the empty hook waits: over the stand, or at the end of its rails.
function M.crane(S)
 local x,y=M.coords(S)
 return math.min(CRANE[2],math.max(CRANE[1],x)),math.min(CRANE[4],math.max(CRANE[3],y))
end

-- Oriented footprints in garage coordinates.
local function box(t,name,x,y,w,l,a)
 if not num(x) or not num(y) then return end
 local ux,uy=1,0
 if num(a) and a~=0 then local u=quatFromEuler(0,0,a)*vec3(1,0,0);ux,uy=u.x,u.y end
 t[#t+1]={x=x,y=y,hx=(w or 0)*.5,hy=(l or 0)*.5,ux=ux,uy=uy,name=name}
end
M.box=box
-- How far two footprints overlap along the easiest way out. 0 is clear.
function M.depth(a,b)
 local dx,dy=b.x-a.x,b.y-a.y
 local best=math.huge
 for i=1,4 do
  local o=i<3 and a or b
  local nx,ny=o.ux,o.uy
  if i%2==0 then nx,ny=-ny,nx end
  local gap=a.hx*math.abs(nx*a.ux+ny*a.uy)+a.hy*math.abs(ny*a.ux-nx*a.uy)
   +b.hx*math.abs(nx*b.ux+ny*b.uy)+b.hy*math.abs(ny*b.ux-nx*b.uy)-math.abs(dx*nx+dy*ny)
  if gap<=1e-6 then return 0 end
  best=math.min(best,gap)
 end
 return best
end
-- Garage equipment that stands on the floor. The work light tests these too.
function M.equipment(S,t)
 t=t or {}
 local b=S.data.business
 if not b or not b.economy or b.car500 and b.car500.postLift then
  box(t,"Lift post in the way",-1.52,0,.39,.46);box(t,"Lift post in the way",1.52,0,.39,.46)
 end
 local inverse=S.rot:inversed()
 for _,v in ipairs(S.rigAim350 or {}) do
  local p=v[2] and inverse*(v[2]-S.centre)
  if p and p.z<1.6 then box(t,v[1]=="jack" and "Move the floor jack first" or "Move the jack stands first",p.x,p.y,.2,.2) end
 end
 local c=b and b.car500 and b.car500.board501
 if type(c)~="table" then c={x=1.09,y=.83,a=0} end
 box(t,"Move the creeper first",c.x,c.y,.422,.89,c.a)
 return t
end
-- Nothing else moves while both hands are on the stand. Gather it once.
local function obstacles(S)
 local t={}
 local d=S.data
 local T,g=shadetree_tripod070,d.garage
 if T and g and type(g.tripod)=="number" and g.tripod>0 then
  local x,y,a=T.pose(S,g,shadetree_bay and shadetree_bay.sites070 and shadetree_bay.sites070[g.tripod])
  if x then
   local m=shadetree_bounds1000 and shadetree_bounds1000.workTripod or {w=.626,l=.839}
   local cx,cy=T.centre(x,y,a)
   box(t,"Move the work light first",cx,cy,m.w,m.l,a)
  end
 end
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if type(v)=="table" and not v.haul390 and v.z and v.z<.24 then box(t,"Clear loose parts from the floor",v.x,v.y,v.w,v.l,v.yaw) end
 end
 local spots=d.business.spots350
 for k,p in pairs(type(spots)=="table" and spots or {}) do
  local m=(k=="oilJug" or k=="coolantJug") and "m4"..k.."130" or "p5"..(k:gsub("_b$",""))
  m=shadetree_bounds1000 and shadetree_bounds1000[m]
  if m and type(p)=="table" and p[3] and p[3]<.24 then box(t,"Move the equipment on the floor first",p[1],p[2],m.w,m.l,p[4]) end
 end
 M.equipment(S,t)
 for i=1,3 do
  if d.rack and d.rack[i] then box(t,"Stored engine in the way",-5.28,-4.584+i*.86,.75,.948) end
 end
 if S.transfer and S.transfer.stage=="hoist" then box(t,"Hanging engine in the way",0,2.96,.6,.75) end
 -- The bench surfaces need the bench datum of an open workshop.
 if S.bench and shadetree_bay1000 and shadetree_bay1000.supports340 then
  for _,v in ipairs(shadetree_bay1000.supports340(S)) do
   if v.z<1.6 then box(t,"Shop furniture in the way",v.x,v.y,v.w,v.l) end
  end
 end
 return t
end
-- How far the frame pokes through the real shell, measured from its middle.
local around={{W,0},{-W,0},{0,L},{0,-L},{W,L},{W,-L},{-W,L},{-W,-L}}
local function wall(S,x,y)
 if not castRayStatic then return 0 end
 local from=S.centre+S.rot*vec3(x,y,.35)
 local deep=0
 for _,p in ipairs(around) do
  local v=S.rot*vec3(p[1],p[2],0)
  local n=v:length()
  deep=math.max(deep,n-(castRayStatic(from,v*(1/n),n) or n))
 end
 return deep>.01 and deep or 0
end
local function pendant(x,y) return math.max(0,.56-math.sqrt((x-2.73)^2+(y-3.89)^2)) end

-- Frame, post and head of the stand, from its floor centre. An empty stand is
-- taken anywhere on these, a loaded one only at its casters and front post.
local frame={
 {.29,-.52,.05,.39,.54,.23},{-.39,-.52,.05,-.29,.54,.23},{-.31,-.48,.12,.31,-.36,.23},
 {-.07,-.50,.21,.07,-.37,1.0},{-.31,-.47,.2,.31,-.38,.42},{-.2,-.62,.68,.2,-.31,.97},{-.27,-.66,.81,.27,-.60,.87},
}
local function onFrame(o,f)
 local best
 for _,b in ipairs(frame) do
  local near,far=0,2.15
  for i,k in ipairs({"x","y","z"}) do
   local p,d=o[k],f[k]
   if math.abs(d)<1e-7 then if p<b[i] or p>b[i+3] then far=-1 end
   else
    local u,v=(b[i]-p)/d,(b[i+3]-p)/d
    near,far=math.max(near,math.min(u,v)),math.min(far,math.max(u,v))
   end
  end
  if near<=far and near>.05 then best=math.min(best or near,near) end
 end
 return best
end
-- Another engine of this garage can wait on the stand while the car is open.
local function occupied(S)
 local W,K=shadetree_workshop,shadetree_stand1000
 local n=W and W.onStand120 and K and K.selected and K.selected(S.data)
 return n and W.onStand120(n) and true or false
end
local function ready(S)
 local d=S.data.service
 if S.transfer then return (S.transfer.stage=="stand" or S.transfer.stage=="hoist") and d.index==0 end
 -- Engine in the car: the empty stand can still be fetched from a far corner.
 return d.stage=="vehicle" and not occupied(S)
end
-- A raised car keeps under-car work open. Walking about with free hands, the
-- stand can still be moved, with or without an engine on it.
local function raised(S)
 local u=S.under
 return u and (u.hand or u.machine or S.posture155 and S.posture155.roll)
end
-- other() tells whether something else is under the crosshair. It wins over the
-- broad frame, never over a caster.
function M.handle(S,eye,f,other)
 if not S or not S.loft130 or not S.rear1000 or not S.centre or not S.data.business or S.hoist140 or S.cellOrigin or S.lifting
 or S.hand or S.carry or S.grip10 or S.bare10 and S.grip805 or S.tripod070 or S.crank060 or S.live062 or S.test806 or S.basin070
 or S.computer or S.tools or S.orbit or S.spray or S.measure or raised(S) or S.coach or S.bench900 or S.maintenance or S.diagnosis
 or S.fluids1000 and S.fluids1000.held or not ready(S) then return false end
 local x,y=M.coords(S)
 for _,v in ipairs({{0,-.435,.49},{0,-.435,.34},{.34,-.44,.122},{-.34,-.44,.122},{.34,.44,.122},{-.34,.44,.122}}) do
  local ray=S.centre+S.rot*vec3(x+v[1],y+v[2],v[3])-eye
  local t=ray:dot(f)
  if t>.05 and t<2.15 and (ray-f*t):length()<.055
     and (not castRayStatic or t<castRayStatic(eye,f,3)+.035)
     and not (S.data.service.stage=="stand" and aim.engineBetween(S,eye,f,t)) then return true end
 end
 if S.data.service.stage=="vehicle" then
  local back=S.rot:inversed()
  local t=onFrame(back*(eye-S.centre)-vec3(x,y,0),back*f)
  if t and (not castRayStatic or t<castRayStatic(eye,f,3)+.05) and not (other and other()) then return true end
 end
 return false
end
-- For the workshop tick: false once the stand can no longer be in hand.
function M.live(S)
 return S~=nil and S.roll070~=nil and not S.hoist140 and ready(S)
end
function M.begin(S,eye,f,other)
 if not M.handle(S,eye,f,other) then return end
 local x,y=M.coords(S)
 local o=S.rot:inversed()*(eye-S.centre)
 S.roll070={x=x,y=y,dx=x-o.x,dy=y-o.y,near=obstacles(S),wall=wall(S,x,y)}
 return true
end
-- Moving deeper into something is refused, moving out never is. A stand that
-- already overlaps new clutter can always be pulled free.
local function blocked(S,r,x,y)
 local ok,why=floorOK(x,y)
 if not ok then return why end
 local old={x=r.x,y=r.y,hx=W,hy=L,ux=1,uy=0}
 local new={x=x,y=y,hx=W,hy=L,ux=1,uy=0}
 for _,p in ipairs(r.near) do
  local deep=M.depth(new,p)
  if deep>0 and deep>M.depth(old,p)+1e-6 then return p.name end
 end
 local deep=pendant(x,y)
 if deep>0 and deep>pendant(r.x,r.y) then return "Crane pendant in the way" end
 deep=wall(S,x,y)
 if deep>0 and deep>r.wall+1e-6 then return "Wall in the way" end
 return nil,deep
end
local function shift(S,r,x,y)
 if math.abs(x-r.x)+math.abs(y-r.y)<1e-5 then return false end
 local why,deep=blocked(S,r,x,y)
 if why then return false,why end
 r.x,r.y,r.wall=x,y,deep
 return true
end
local function reposition(S,pose)
 S.surfaces10,S.standStage,S.dirtyBench1000=nil,nil,true
 if S.transfer and S.transfer.stage=="stand" then pose(S) end
end
-- save is optional. Without it a released stand is kept with the next save.
function M.tick(S,pose,eye,dt,save)
 local r=S.roll070
 if not r then return end
 local o=S.rot:inversed()*(eye-S.centre)
 local dx,dy=o.x+r.dx-r.x,o.y+r.dy-r.y
 local length=math.sqrt(dx*dx+dy*dy)
 if length>HAND then
  -- Stays where the player let go. Losing a long roll would be busywork.
  S.data.business.cart070={x=r.x,y=r.y}
  S.roll070=nil
  reposition(S,pose)
  if save and not save() then return "Stand released here   /   Couldn't save its spot" end
  return "Stand released here"
 end
 local issue
 if length>.001 then
  local go=math.min(length,math.min(dt or 0,.05)*SPEED)
  local n=math.max(1,math.ceil(go/STEP))
  local sx,sy=dx/length*go/n,dy/length*go/n
  local moved
  for _=1,n do
   local ok,why=shift(S,r,r.x+sx,r.y+sy)
   -- Slide along whatever is in the way.
   if not ok then
    issue=why or issue
    ok=shift(S,r,r.x+sx,r.y) or shift(S,r,r.x,r.y+sy)
   end
   if not ok then break end
   moved=true
  end
  if moved then reposition(S,pose) end
 end
 if issue then return issue.."   /   E park here" end
 return (M.reach(S) and "Walk to roll" or "Out of crane reach").."   /   E park   /   Esc return"
end
function M.park(S,save)
 local r=S.roll070
 if not r then return false end
 local b=S.data.business
 local old=b.cart070
 b.cart070={x=r.x,y=r.y}
 if not save() then b.cart070=old;return false,"Couldn't save. Stand still in hand." end
 S.roll070=nil
 return true,M.reach(S) and "Stand parked" or "Stand parked   /   Out of crane reach"
end
function M.cancel(S,pose)
 if not S.roll070 then return false end
 S.roll070=nil
 reposition(S,pose)
 return true
end
return M
