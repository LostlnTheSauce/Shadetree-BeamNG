-- A garage-only presentation layer. The source state stays authoritative
-- throughout the lift. Reloading mid-travel returns the V8 to its last seat.
local M={}
local V=vec3
local function at(s,x,y,z) return s.centre+s.rot*V(x,y,z) end
local function localPoint(s,p)
 local v=p-s.centre
 return V(v:dot(s.rot*V(1,0,0)),v:dot(s.rot*V(0,1,0)),v.z)
end
local function ease(t)
 t=math.min(1,math.max(0,t));return t*t*(3-2*t)
end
-- A guided trolley keeps the engine clear of the hood and stand. The operator
-- can brake anywhere and jog the load both ways without integrating forces.
local function parking(s)
 if shadetree_stand and shadetree_stand.roll070 then return shadetree_stand.roll070.coords(s) end
 return 3.74,4.62
end
local function travel(s,a)
 a.total=0
 for _,step in ipairs(a.path) do a.total=a.total+step[1] end
 a.goal=a.total
 local ctl=shadetree_controls800
 local label=ctl and ctl.label or function(k)return ({use="E",cycle="Wheel",drop="Alt X"})[k] end
 a.use=label("use");a.jog=label("cycle");a.cancel=label("drop")
 a.title=a.label
 s.hoist140=a
 s.notice=nil
 if shadetree_systems then shadetree_systems.sound("lift",.66,.85) end
end
function M.control350(s,key,delta)
 local a=s and s.hoist140
 if not a then return false end
 if key=="cycle" and delta and delta~=0 then
  a.goal=math.min(a.total,math.max(0,(a.manual and a.goal or a.t)+(delta>0 and .09 or -.09)))
  a.manual=true
 elseif key=="use" then
  if a.manual then a.goal=a.total;a.manual=false else a.goal=a.t;a.manual=true end
 elseif (key=="store" or key=="drop") and not a.extract then
  a.goal=0;a.manual=false
 else return false end
 return true
end
-- Extraction starts only after stand.toggle has validated all connections and
-- saved a recoverable pose. The save loader settles an interrupted transfer.
function M.extract350(s,v,origin)
 if not s.loft130 or not s.transfer or not origin or s.primary1000 or not v then return end
 local p=localPoint(s,origin)
 if math.abs(p.x)>.65 or p.y<.8 or p.y>2.55 then return end
 local t=s.transfer
 local path={{.3,V(p.x,p.y+.085,p.z+.035)},{.6,V(p.x,p.y+.33,p.z+.19)},
  {.8,V(p.x,p.y+.62,1.27)},{.75,V(p.x,p.y+.62,1.58)},{.85,localPoint(s,t.mount)}}
 travel(s,{pad=v:getPosition(),t=0,path=path,from=p,origin=t.mount,extract=true,label="Lifting clear of the bay"})
 t.mount=origin
end
function M.begin(s,v)
 if not s.loft130 or s.primary1000 or s.truck700 or not s.data.business or not (s.rear1000 or s.data.business.careerSlot==10) then return end
 if not s.transfer then
  if s.data.service.stage=="vehicle" and s.mount and shadetree_assembly.canLift(s.data) then
   local p=localPoint(s,s.mount)
   if math.abs(p.x)>.65 or p.y<.8 or p.y>2.55 then return false,"Center the car in the marked bay first" end
   if s.hood180=="closed" then return false,"Open the hood before lifting the engine" end
  end
  return
 end
 if s.hoist140 then return false,"Wait for the chain to settle" end
 local t=s.transfer
 local d=s.data.service
 local ok,why=shadetree_stand.check140(s,v)
 if not ok then return false,why end
 local toBay=d.stage=="hoist" and d.toCar130 and not s.return130
 local source=localPoint(s,t.mount)
 local path={}
 local function add(seconds,x,y,z)path[#path+1]={seconds,V(x,y,z)} end
 local x,y=parking(s)
 local toStand=d.stage=="hoist" and not toBay
 if toBay then
  local pad=localPoint(s,v:getPosition()+v:getNodePosition(s.node)-v:getDirectionVectorUp():normalized()*.130)
  if math.abs(pad.x)>.65 or pad.y<.8 or pad.y>2.55 then return false,"Center the car in the marked bay first" end
  -- Drop in front of the hood lip, then ease back under it. Never
  -- traverse over the open hood at full height.
  add(.85,pad.x,pad.y+.62,1.58)
  add(.76,pad.x,pad.y+.62,1.27)
  add(.81,pad.x,pad.y+.33,pad.z+.19)
  add(.57,pad.x,pad.y+.085,pad.z+.035)
  add(.27,pad.x,pad.y,pad.z)
 elseif toStand then
  add(.48,0,2.96,1.87)
  add(.35+.55*math.abs(x),x,2.96,1.87)
  add(.24+.66*math.abs(y-2.96),x,y,1.87)
  add(.92,x,y,1.18)
 else
  add(.18,source.x,source.y,source.z)
  add(.92,x,y,1.87)
  add(.24+.66*math.abs(y-2.96),x,2.96,1.87)
  add(.35+.55*math.abs(x),0,2.96,1.87)
  add(.48,0,2.96,1.57)
 end
 travel(s,{pad=toBay and v:getPosition() or nil,t=0,path=path,from=source,origin=t.mount,returning=s.return130,label=toBay and "Lowering onto the mounts" or toStand and "Returning to the stand" or "Moving to the engine bay"})
 return true
end
function M.tick(s,dt,v)
 local a=s.hoist140
 if not a then return end
 local t=s.transfer
 if not t then s.hoist140=nil;return end
 if not v or v:getVelocity():length()>.15 or a.pad and (v:getPosition()-a.pad):length()>.045 then
  t.mount=a.origin;s.hoist140=nil;s.standStage=nil;s.return130=nil
  return "Car moved. Stop in the marked bay and try again."
 end
 local stride=math.min(.1,math.max(0,dt))
 if a.t<a.goal then a.t=math.min(a.goal,a.t+stride) else a.t=math.max(a.goal,a.t-stride) end
 local reverse=a.goal==0 and not a.manual
 if reverse and a.t==0 then
  t.mount=a.origin;s.standStage=nil;s.hoist140=nil;s.return130=nil
  return "Travel cancelled. Engine back at its starting point."
 end
 a.label=string.format("%s  %d%%   /   %s %s   /   %s jog%s",reverse and "Returning" or a.title,
  math.floor(a.t/a.total*100+.5),a.use,a.manual and "resume" or "pause",a.jog,a.extract and "" or "   /   "..a.cancel.." return")
 local h=a.t;local from=a.from
 for _,k in ipairs(a.path) do
  if h<k[1] and a.t<a.total then
   local v=from+(k[2]-from)*ease(h/k[1])
   t.mount=s.centre+s.rot*v;s.standStage=nil
   return
  end
  h=h-k[1];from=k[2]
 end
 t.mount=a.origin;s.standStage=nil;s.hoist140=nil
 if a.extract then return "Engine clear. Use the hoist again to lower onto the stand." end
 s.return130=a.returning
 shadetree_workshop.lift(true)
 s.return130=nil
end
function M.draw(s,spawn,move)
 local t=s.transfer
 if not s.objects.rails140 then
  for _,id in ipairs({"rails140","trimStand140","bridge140","trolley140","fall140","sling140"}) do spawn(id) end
  move("rails140",s.centre,s.rot)
 end
 local loaded=t and (s.hoist140 or t.stage=="hoist")
 local sx,sy=parking(s)
 local hx,hy=sx,sy
 if shadetree_stand and shadetree_stand.roll070 then hx,hy=shadetree_stand.roll070.crane(s) end
 local p=loaded and localPoint(s,t.mount) or V(hx,hy,2.09)
 local y=p.y+.715
 move("bridge140",at(s,0,y,0),s.rot)
 move("trolley140",at(s,p.x,y,0),s.rot)
 local hidden=at(s,0,0,-22)
 move("trimStand140",(s.rear1000 or t or s.service) and at(s,sx-3.74,sy-4.62,0) or hidden,s.rot)
 move("fall140",loaded and at(s,p.x,y,p.z+.593) or hidden,s.rot,math.max(.01,2.705-p.z-.593))
 move("sling140",loaded and t.mount or hidden,s.rot)
end
return M
