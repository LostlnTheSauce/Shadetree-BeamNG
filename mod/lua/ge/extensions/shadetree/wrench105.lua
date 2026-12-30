-- Temporary working view and induction targeting. No save fields.
local M={}
local cam,original,wrapped
-- The stock cowl braces cross the camera on the last few inches of a lean.
-- Hide only the near brace during that view. Preserve the original mesh state.
local brace
local function restoreBrace()
 if not brace then return end
 local v=scenetree.findObjectById(brace.id)
 if v and (v==brace.vehicle or v:getJBeamFilename()=="barstow") then v:setMeshAlpha(brace.alpha,brace.key,false) end
 brace=nil
end
local function sightline(s,panel)
 local side
 if s.lean105 and not s.tools and not s.computer and not panel and not s.transfer and s.mount and s.id and gameplay_walk.isWalking() then
  local eye=core_camera.getPosition()
  local r=s.mount-eye
  local v=scenetree.findObjectById(s.id)
  if v and r:length()<2.55 and r:dot(core_camera.getForward())>.1 then
   local offset=(eye-s.mount):dot(v:getDirectionVector():cross(v:getDirectionVectorUp()))
   if math.abs(offset)>.08 then side=offset>0 and "barstow_brace_FR" or "barstow_brace_FL" end
  end
 end
 if brace and (brace.id~=s.id or side~=brace.key) then restoreBrace() end
 if side and not brace then
  local v=scenetree.findObjectById(s.id)
  local a=v:getMeshAlpha(side)
  if a and a>0 then
   brace={id=s.id,vehicle=v,alpha=a,key=side}
   v:setMeshAlpha(0,side,false)
  end
 end
end
local function detach()
 restoreBrace()
 if cam and cam.update==wrapped then cam.update=original end
 cam,original,wrapped=nil,nil,nil
end
function M.release(s)
 detach()
 if s then
  if s.inspect105 then s.visualChange=true end
  s.lean105=nil;s.inspect105=nil;s.driver105=nil;s.view140=nil;s.turn510=nil;s.edge097=nil
 end
end
M.onExtensionUnloaded=detach
M.onClientEndMission=detach
-- A parked stand shares intake picking and lean with the car. No work in transit.
local function inTransit(s)
 local t=s.transfer
 return s.hoist140 or t and (type(t)~="table" or t.stage~="stand")
end
local function available(s)
 return s and s.rear1000 and not (s.tools or s.computer or s.spray or s.orbit or s.measure or s.inspect806 or s.bench900 or s.coach or s.diagnosis or inTransit(s) or s.truck700)
end
local function valid(s)
 return available(s) and s.mount and not s.under
end
-- The camera may lean with a parked jack. Project fastener picking keeps
-- its original rules, and the view never reassigns the project mount.
local function canLean(s)
 return available(s) and not (s.lifting or s.under and (s.under.hand or s.under.machine) or s.posture155 and s.posture155.roll)
end
function M.press(s,key,down)
 if key=="inspect" then
  if s then
   s.inspect105=down and (valid(s) or s.coach~=nil or s.under~=nil) or nil
   if not s.inspect105 then s.view140=nil;s.turn510=nil;s.edge097=nil end
   s.visualChange=true
  end
  return true
 end
 detach()
 if s then s.lean105=nil end
 if not down or not canLean(s) then return false end
 local eye=core_camera.getPosition()
 local customer=s.bayMount090 and (not s.mount or (s.bayMount090-eye):length()<(s.mount-eye):length())
 local anchor=customer and "bayMount090" or "mount"
 local car=customer and s.bayCar
 local v=be:getPlayerVehicle(0)
 if not v or not s[anchor] or (eye-s[anchor]):length()>2.55 then return false end
 if shadetree_posture155 then shadetree_posture155.release(s) end
 local views=core_camera.getCameraDataById(v:getID(),core_camera.getContextIdForPlayer(0))
 cam=views and views.unicycle
 if not cam or not cam.update then detach();return false end
 original=cam.update
 local base=original
 local blend=0
 local facing=false
 wrapped=function(self,data)
  local ok=base(self,data)
  if not ok then return ok end
  local res=data.res
  local mount=s[anchor]
  if not canLean(s) or not s.lean105 or not mount or (customer and s.bayCar~=car) or (mount-res.pos):length()>2.85 then
   s.lean105=nil
   detach()
   return ok
  end
  local f=res.rot*vec3(0,1,0)
  local r=mount-res.pos
  local dist=r:dot(f)
  local reach=math.min(.62,dist-.68,castRayStatic(res.pos,f,1)-.13)
  -- Looking out of the bay eases the view back without cancelling the toggle.
  -- Extra margin on exit prevents flickering while working along the far bank.
  facing=dist>(facing and .3 or .5) and (r-f*dist):length()<(facing and 1.23 or .94)
  blend=math.max(0,math.min(1,blend+(facing and 1 or -1)*math.min(.05,data.dtReal or data.dt or .016)*6))
  res.pos=res.pos+f*(blend*math.max(0,reach))
  res.fov=res.fov+(math.min(res.fov,s.zoom155 or 32)-res.fov)*blend
  return ok
 end
 s.lean105=true;cam.update=wrapped
 return true
end
local links={"fuel","throttle","vacuum"}
local labels={fuel="Fuel union",throttle="Throttle clip",vacuum="Vacuum hose"}
local function group(s)
 local a=shadetree_assembly
 local t=a.top(s.data)
 if t==1 then return "bolt",s.data.bolts,"Carb nuts","1/2" end
 if t==0 and a.manifold(s.data) then return "rail",s.data.rail,"Intake bolts","9/16" end
end
function M.target(s,score,eye)
 if not valid(s) or s.hand or s.carry or s.grip10 then return end
 local kind,levels,_,size=group(s)
 if not kind then return end
 local d=s.data
 local match=not s.bare10 and shadetree_tools1000.current(d).size==size
 local best,which,key,pos=1
 local z=vec3(0,0,.01)
 local function consider(a,k,p,radius)
  if not p then return end
  local cost=score(p+z)/radius
  if cost<best then best,which,key,pos=cost,a,k,p end
 end
 local body=s.mount+vec3(0,0,kind=="bolt" and (.066+(s.rise120 or 0)) or -.04)
 local center=score(body)
 for i=1,#levels do
  consider(kind,i,s.pos[kind..i],match and .068 or .044)
 end
 if kind=="bolt" then
  -- With the nut wrench in hand, a nut beside a clip wins.
  for _,k in ipairs(links) do
   if k~="fuel" or d.links.pump then consider("link",k,s.pos[k],match and k~="fuel" and .04 or .063) end
  end
 end
 -- A dangling clip on the far side can project onto the carb throat.
 -- Keep the near-side fitting accessible, even on the very same ray.
 local behind=which=="link" and eye and center<.028 and (pos+z-eye):length()>(body-eye):length()+.035
 if center<.046 and (not which or best>.32 or behind) then
  local id=kind=="bolt" and shadetree_assembly.installed(d) or shadetree_assembly.manifold(d)
  return "lift",id,s.pos[id]
 end
 return which,key,pos
end
-- Keep inspection dots on the exact line of sight. The runner and carb body
-- can otherwise obscure the far bank even while inspection is held.
local function beacon(eye,point,r,c)
 local ray=point-eye
 local dist=ray:length()
 if dist<.08 or core_camera.getForward():dot(ray)<=0 then return end
 local fraction=math.min(1,.28/dist)
 debugDrawer:drawSphere(eye+ray*fraction,r*fraction,c)
end
local circle={}
for i=0,16 do circle[i]={math.cos(i*math.pi/8),math.sin(i*math.pi/8)} end
-- Two points are reused for every segment. The drawer copies them.
local from,to
local function ring(p,r,c)
 from,to=from or vec3(0,0,0),to or vec3(0,0,0)
 local eye=core_camera.getPosition()
 local vx,vy,vz=eye.x-p.x,eye.y-p.y,eye.z-p.z
 local n=1/(math.sqrt(vx*vx+vy*vy+vz*vz)+1e-30)
 vx,vy,vz=vx*n,vy*n,vz*n
 -- Across the view and level, then square to both.
 local ax,ay=vy,-vx
 n=math.sqrt(ax*ax+ay*ay)
 if n<.01 then ax,ay=1,0 else ax,ay=ax/n,ay/n end
 local bx,by,bz=-vz*ay,vz*ax,vx*ay-vy*ax
 local x,y,z=p.x+vx*.018,p.y+vy*.018,p.z+vz*.018+.011
 for i=0,16 do
  local s,t=circle[i][1]*r,circle[i][2]*r
  to.x,to.y,to.z=x+ax*s+bx*t,y+ay*s+by*t,z+bz*t
  if i>0 then debugDrawer:drawLine(from,to,c) end
  from,to=to,from
 end
end
local tints
local function tint(n)
 tints=tints or {loose=ColorF(1,.56,.12,1),tight=ColorF(.22,.95,.72,1),partial=ColorF(1,.29,.16,1),
  advice=ColorF(1,.51,.13,1),aim=ColorF(.33,1,.80,1)}
 return tints[n] or n==3 and tints.tight or n==0 and tints.loose or tints.partial
end
-- Inspect siblings on this component only. The normal picker still owns selection.
function M.inspectGroup1100(s,h)
 local map=({service=s.serviceTargets,surgery=s.surgeryTargets,shortblock=s.bottomTargets})[h.kind]
 if not map or type(h.id)~="string" then return h.level.."/3" end
 local stem,num=h.id:match("^(%a+)(%d+)$")
 if not stem then return h.level.."/3" end
 local bankSize=h.kind=="service" and stem=="bolt" and 4 or
     (stem=="rocker" or h.kind=="surgery" and stem=="bolt") and 8 or 99
 local bank=math.floor((tonumber(num)-1)/bankSize)
 local counts={[0]=0,0,0,0}
 local eye=core_camera.getPosition()
 for id,p in pairs(map) do
  local i=tonumber(id:match("^"..stem.."(%d+)$"))
  if i and math.floor((i-1)/bankSize)==bank then
   local n=shadetree_direct1000.level1100(s,h.kind,id)
   if n then
    counts[n]=counts[n]+1
    beacon(eye,p,.007,tint(n))
   end
  end
 end
 return counts[3].." tight   /   "..counts[0].." loose   /   "..(counts[1]+counts[2]).." partway"
end
function M.draw(s,aim)
 if not valid(s) or s.hand or s.carry or s.grip10 then return end
 local eye=core_camera.getPosition()
 if (eye-s.mount):length()>2.65 then return end
 -- The same ray has priority in bay1000.act. A fitting behind a
 -- needle or a removable jet must not paint over that part's prompt.
 local cb=shadetree_metering900 and shadetree_metering900.rebuild065
 if cb and s.cbDraw065 and next(s.cbDraw065) and cb.bay(s,eye,core_camera.getForward()) then return end
 local a,k,p=aim(eye,core_camera.getForward())
 local kind,levels,title=group(s)
 if s.inspect105 and kind and (a=="bolt" or a=="rail" or a=="link" or a=="lift") then
  local loose,tight,partial=0,0,0
  local function mark(pt,n)
   if not pt then return end
   local color=tint(n)
   ring(pt,.021,color)
   beacon(eye,pt+vec3(0,0,.01),.009,color)
  end
  for i,n in ipairs(levels) do
   if n==0 then loose=loose+1 elseif n==3 then tight=tight+1 else partial=partial+1 end
   mark(s.pos[kind..i],n)
  end
  local msg=tight.." tight   /   "..loose.." loose"..(partial>0 and "   /   "..partial.." partway" or "")
  if kind=="bolt" then
   local on=0
   for _,id in ipairs(links) do
    local attached=s.data.links[id]
    if attached then on=on+1 end
    mark(s.pos[id],attached and 3 or 0)
   end
   msg=msg.."   /   "..on.." of 3 linked"
  end
  if a=="link" and k=="fuel" then return "Fuel union   /   5/8 in",msg end
  return title.."   /   "..(kind=="bolt" and "1/2 in" or "9/16 in").."   /   Green tight    Amber loose",msg
 end
 if a=="link" or a=="bolt" or a=="rail" then
  local kind=a=="link" and "service" or a
  local state,advice=shadetree_tools1000.feedback111(s,kind,k,a=="rail" and s.data.rail[k] or a=="bolt" and s.data.bolts[k] or nil)
  if a=="link" and k~="fuel" then state,advice="hand",nil end
  s.contact111=state;s.marked111=true
  local color=tint(advice and "advice" or "aim")
  ring(p,.017,color)
  beacon(eye,p+vec3(0,0,.01),.005,color)
  if a=="link" and labels[k] and (k~="fuel" or s.data.links.pump) then
   if k=="fuel" and advice then return labels[k],advice end
   return labels[k],s.data.links[k] and "E   Disconnect" or "E   Reconnect"
  end
 end
end
-- Presentation only. Keep the centre of the view clear and never change the pick ray.
local function handTool(s,panel)
 if panel or s.bare10 or s.grip10 or s.hand or s.carry or s.tools or s.computer or s.supplies
 or s.timingLight or s.spray or s.orbit or s.under and s.under.hand or s.measure or s.bench900 or s.coach and s.coach.held or s.diagnosis
 or inTransit(s) or s.truck700 or s.inspect105 and not s.crank060 or not s.centre or not s.id or not s.data
 or (shadetree_mode800 and shadetree_mode800.busy()) then return end
 if not gameplay_walk.isWalking() or core_camera.getActiveCamName(0)=="free" and not s.crank060 then return end
 local d=s.data
 if shadetree_direct1000 and shadetree_direct1000.busy(s) then return end
 if d.cargo700 then
  for _,item in ipairs(d.cargo700.items or {}) do if item.slot==0 then return end end
 end
 return shadetree_tools1000.current(d).tool
end
function M.held106(s,panel,spawn,dt)
 sightline(s,panel)
 local tool=handTool(s,panel)
 local parked=tool and s.crank060 and shadetree_phase260 and shadetree_phase260.engaged(s,core_camera.getPosition())
 local socketHeight=({ratchet=.119,torque=.157,impact=.077,cordless=.132})[tool]
 if not socketHeight and s.drive140 then
  local o=scenetree.findObjectById(s.drive140)
  if o then o:setPosRot(s.centre.x,s.centre.y,s.centre.z-500,0,0,0,1) end
  s.drive140,s.radius140=nil,nil
 end
 local key=tool and (parked and "park060" or "held106")..tool
 if key~=s.held106 then
  if s.held106 and s.objects[s.held106] then
   local old=scenetree.findObjectById(s.objects[s.held106])
   if old then old:setPosRot(s.centre.x,s.centre.y,s.centre.z-500,0,0,0,1) end
  end
  s.held106=key
  s.scale106=nil
  s.stroke106=nil
 end
 if not key then return end
 if not s.objects[key] then spawn(key,key,true) end
 local obj=scenetree.findObjectById(s.objects[key])
 if not obj then return end
 local stroke=0
 local t=s.stroke106
 if t then
  t.age=t.age+dt
  if t.age>=.19 then s.stroke106=nil else local powered=tool=="impact" or tool=="cordless"
   stroke=t.delta*math.sin(t.age*math.pi/.19)*(powered and (.043+.022*math.sin(t.age*160)) or .21) end
 end
 local cam=core_camera.getQuat()
 local scale=math.tan(math.rad(math.max(20,math.min(100,core_camera.getFovDeg())))*.5)/.52057
 local p=core_camera.getPosition()+cam*vec3((.19-.038*stroke)*scale,.36+.04*math.abs(stroke),(-.178+.024*stroke)*scale)
 local q=quatFromDir(cam*vec3(0,1,-.13),cam*vec3(-.38+stroke,.13,1))
 if parked then
  local frame=s.engineFrame180 or s.rot
  local ratchet=tool=="ratchet"
  local y=shadetree_phase260.turnSeat(s.data)
  local head=s.mount+frame*vec3(0,y+(ratchet and .04 or .004),-.379)
  local roll=.92+stroke
  q=quatFromDir(frame*vec3(0,-1,0),frame*vec3(math.sin(roll),0,-math.cos(roll)))
  scale=1
  p=head-q*vec3(0,0,ratchet and .119 or .117)
 end
 if not s.scale106 or math.abs(s.scale106-scale)>.0001 then
  obj:setScale(vec3(scale,scale,scale))
  s.scale106=scale
 end
 obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
 if socketHeight then
  local id="driveSocket140"
  if not s.objects[id] then spawn(id,id,true) end
  local socket=s.objects[id] and scenetree.findObjectById(s.objects[id])
  if socket then
   local size=shadetree_tools1000.current(s.data).size
   local a,b=string.match(size or "","^(%d+)/(%d+)")
   local radius=scale*(.32+1.22*(a and tonumber(a)/tonumber(b) or 1))
   local depth=scale*(size=="5/8 spark" and 1.52 or 1)
   if s.drive140~=s.objects[id] or s.radius140~=radius or s.depth140~=depth then
    socket:setScale(vec3(radius,depth,radius))
    s.drive140,s.radius140,s.depth140=s.objects[id],radius,depth
   end
   local at=p+q*vec3(0,(tool=="impact" and .089 or .012)*scale,socketHeight*scale)
   socket:setPosRot(at.x,at.y,at.z,q.x,q.y,q.z,q.w)
  end
 end
end
return M
