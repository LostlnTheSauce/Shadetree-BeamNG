-- Freely placed shop equipment. Coordinates are relative to the slab, never
-- to the moving car. The native post lift remains independent of this rig.
local J={}
local rails=extensions and require("shadetreeRails430") or dofile("mod/lua/common/shadetreeRails430.lua")
-- Serialization sanity limit in local metres, beyond either workshop.
-- Floor placement itself is determined by surface and obstacle checks.
local limit=96
local keys={"jack","stand1","stand2","stand3","stand4"}
local start={jack={-2.28,-2.75,-math.pi*.5},stand1={-3.22,-1.34,0},stand2={-2.89,-1.34,0},
 stand3={-3.22,-1.70,0},stand4={-2.89,-1.70,0}}
local minH,maxH={jack=.10,stand=.27},{jack=.55,stand=.49}
local function kind(k) return k=="jack" and "jack" or "stand" end
local function height(r,k) return r.heights[k] or minH[kind(k)] end
local function origin(S) return S.road170 and S.road170.floor or S.centre end
local function here(S,k) return not shadetree_roadside170 or shadetree_roadside170.showTool(S,k) end
local function at(S,x,y,z) return origin(S)+S.rot*vec3(x,y,z or 0) end
local function xy(S,p)
 local rel=p-origin(S)
 return rel:dot(S.rot*vec3(1,0,0)),rel:dot(S.rot*vec3(0,1,0))
end
local function saved(S,k)
 local b=S.road170 or S.data.business
 local t=b and b.jack350
 return t and t[k] or start[k]
end
function J.valid(d)
 local b=d and d.business or {}
 for _,name in ipairs({"jack350","heights430"}) do
  local t=b[name]
  if t~=nil then
   if type(t)~="table" then return false end
   for k,p in pairs(t) do
    if not start[k] then return false end
    if name=="jack350" then
     if type(p)~="table" then return false end
     for i=1,3 do
      if type(p[i])~="number" or not (math.abs(p[i])<=(i==3 and math.pi+.01 or limit)) then return false end
     end
    elseif type(p)~="number" or not (p>=minH[kind(k)] and p<=maxH[kind(k)]) then return false end
   end
  end
 end
 if b.support430~=nil then
  if type(b.support430)~="table" then return false end
  for k,value in pairs(b.support430) do
   -- Legacy true belongs to the project. A number pins support to a
   -- specific customer ticket, never to a transient BeamNG vehicle id.
   if not start[k] or value~=true and not (type(value)=="number" and value>=1 and value<=2147483647 and value%1==0) then return false end
  end
 end
 return true
end
local function loaded(r,k) return (r.load[k] or 0)>110 end
function J.carrying(u) return u and u.rig350 and start[u.hand]~=nil end
-- Middle of the saddle and its height, for work that needs the engine held.
function J.pad180(S)
 local u=S and S.under
 local r=u and u.rig350
 if r and u.hand=="jack" or not r and not (S and S.data and S.data.business) then return end
 if not here(S,"jack") then return end
 local p=saved(S,"jack")
 local resting=(S.road170 or S.data.business).heights430 or {}
 local h=r and (r.actual.jack or height(r,"jack")) or resting.jack or minH.jack
 local pad=at(S,p[1],p[2])
 return pad,pad.z+h
end
local function engine180() return extensions and require("stgMount180") or dofile("mod/lua/common/stgMount180.lua") end
function J.controls(k) return k=="place350" or start[k]~=nil end
local function ticket(S)
 local b=S.data and S.data.business
 local service=b and b.service600
 if service then return service.job and service.job.n end
 return S.job and S.job.ticket
end
function J.customer(S)
 if not S or not S.bayCar or S.bayCar==S.id or not ticket(S) then return end
 local v=scenetree.findObjectById(S.bayCar)
 if v and (not v.getJBeamFilename or v:getJBeamFilename()=="barstow") then return v end
end
-- An abandoned, dismantled customer car leaves by truck. Drop only that
-- ticket's support requests. The next sync detaches its solver from GE.
function J.collect090(d)
 local n=ticket({data=d})
 local b=d and d.business
 if not n or not b then return end
 for k,owner in pairs(b.support430 or {}) do
  if owner==n then
   b.support430[k]=nil
   if b.heights430 then b.heights430[k]=nil end
  end
 end
end
function J.customerBusy(S)
 if not S then return false end
 local b=S.data and S.data.business
 local n=ticket(S)
 if n then
  for _,owner in pairs(b and b.support430 or {}) do if owner==n then return true end end
 end
 return not not J.carrying(S.under)
end
local function customerHubs(S,car)
 if car and car.getWheelCount then
  local rot=car.getDirectionVector and quatFromDir(car:getDirectionVector(),vec3(0,0,1)) or S.rot
  return shadetree_chassis.hubs({id=S.bayCar,rot=rot})
 end
end
function J.customerSupported(S,i)
 local r=S and S.under and S.under.rig350
 local car=r and J.customer(S)
 if not car or r.baySent~=S.bayCar then return false end
 local n=ticket(S)
 for k,owner in pairs(r.active) do
  if owner==n and loaded(r,k) then
   local hubs=customerHubs(S,car)
   -- The customer's 353 starts with 6.95-14 touring tires, radius .325 m.
   return hubs and hubs[i] and hubs[i].z-origin(S).z>.328 or false
  end
 end
 return false
end
local function nearby(S,pos)
 local car=J.customer(S)
 if not car then return end
 local p=at(S,pos[1],pos[2])-car:getPosition()
 if p.x*p.x+p.y*p.y<12.25 then return car end
end
local function gap(S,r,pos,k)
 local car=nearby(S,pos)
 local id=car and S.bayCar or S.id
 local veh=car or scenetree.findObjectById(id)
 if not veh then return end
 local data=core_vehicle_manager and core_vehicle_manager.getVehicleData(id)
 if not data or not data.vdata then return end
 local cached=car and r.bayFrame or r.projectFrame
 if not cached or cached.nodes~=data.vdata.nodes then
  cached={nodes=data.vdata.nodes,lines=rails(data.vdata.nodes)}
  if car then r.bayFrame=cached else r.projectFrame=cached end
 end
 local p=at(S,pos[1],pos[2])-veh:getPosition()
 local rad=k=="jack" and .157 or .124
 local best
 for _,line in ipairs(cached.lines) do
  local a,b=veh:getNodePosition(line[1]),veh:getNodePosition(line[2])
  local x,y=b.x-a.x,b.y-a.y
  local t=math.max(0,math.min(1,((p.x-a.x)*x+(p.y-a.y)*y)/math.max(.00001,x*x+y*y)))
  if (a.x+t*x-p.x)^2+(a.y+t*y-p.y)^2<rad*rad then
   local h=a.z+t*(b.z-a.z)-p.z
   if not best or h<best then best=h end
  end
 end
 return best,car and ticket(S) or true
end
-- Cushion clearance uses the whole trolley including the handle.
local function footprint(k,p,test)
 if k~="jack" then return test(p[1],p[2],.14,0) end
 local x,y,c,s=p[1],p[2],math.cos(p[3]),math.sin(p[3])
 for j=-7,0 do
  local a=j*.147
  if test(x+a*c,y+a*s,j< -4 and .055 or .15,j) then return true end
 end
end
local function blocked(S,r,k,p)
 local conflict=footprint(k,p,function(x,y,z,j)
  if math.abs(x)>limit or math.abs(y)>limit then return true end
  if r.bayX and j< -5 and math.abs(x-r.bayX)<.93 and math.abs(y-r.bayY)<2.20 then return true end
  if j< -5 and math.abs(x-r.x)<.93 and math.abs(y-r.y)<2.20 then return true end
  if r.post and math.abs(math.abs(x-r.x)-1.52)<.22+z and math.abs(y-r.y)<.22+z then return true end
  for _,hub in ipairs(r.obstacles or r.hubs or {}) do
   local a,b=xy(S,hub)
   if math.abs(x-a)<z+.093 and math.abs(y-b)<z+.25 and hub.z-origin(S).z<.41 then return true end
  end
  if S.loft130 and shadetree_loft130 and shadetree_loft130.blocked(x,y,S) then return true end
  for id,item in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
   if (not shadetree_roadside170 or shadetree_roadside170.visible(S,id,item)) and item.x and item.y and (item.z or 0)<.38 and math.abs(x-item.x)<z+.15 and math.abs(y-item.y)<z+.15 then return true end
  end
  for _,other in ipairs(keys) do
   if other~=k and here(S,other) and footprint(other,saved(S,other),function(a,b,d)
    return (x-a)^2+(y-b)^2<(d+z)^2
   end) then return true end
  end
 end)
 if conflict then return "Find clear floor" end
 local h=gap(S,r,p,k)
 if h and h<height(r,k)-.005 then return k=="jack" and "Lower the saddle" or "Raise the car or shorten the stand" end
end
local function preview(S,u,eye,f)
 local r,k=u.rig350,u.hand
 local depth=(eye.z-origin(S).z)/math.max(.001,-f.z)
 -- Keep rolling while the player looks ahead down the aisle. A downward
 -- glance takes over for exact placement under a frame rail.
 if k=="jack" and depth>=0 and (f.z>-.04 or depth>4.0) then
  local flat=vec3(f.x,f.y,0)
  if flat:length()>.01 then
   local offset=flat:normalized()*1.65+vec3(0,0,origin(S).z-eye.z)
   f,depth=offset:normalized(),offset:length()
  end
 end
 if f.z>-.04 or depth<0 or depth>4.0 then return nil,"Aim at the floor within reach" end
 -- Test the slab itself, including the aisle to Bay 2. Raycast against
 -- static geometry so a visible gap under a car remains usable.
 if castRayStatic then
  local hit=castRayStatic(eye,f,depth+.25)
  if hit and hit<depth-.10 then return nil,"Aim at clear floor" end
  if hit and hit>depth+.10 and hit<=depth+.25 then return nil,"Aim at level floor" end
 end
 local x,y=xy(S,eye+f*depth)
 local p={x,y,math.atan2(f:dot(S.rot*vec3(0,1,0)),f:dot(S.rot*vec3(1,0,0)))}
 return p,blocked(S,r,k,p)
end
function J.aim(S,eye,f)
 local t=S.rigAim350
 if not t or not eye or not f then return end
 local hit,best
 for _,a in ipairs(t) do
  local v=a[2]-eye
  local d=v:dot(f)
  if d>.04 and d<2.75 then
   local gap=(v-f*d):length()
   local score=gap+d*.015
   if gap<a[3] and (not best or score<best) then hit,best=a[1],score end
  end
 end
 return hit
end
function J.station(S,eye,f)
 local k=J.aim(S,eye,f)
 if k then return 27,k=="jack" and "FLOOR JACK" or "JACK STAND",k=="jack" and "Roll jack" or "Pick up" end
end
local serial=0
local function rig(S,u)
 serial=serial+1
 local b=S.road170 or S.data.business
 b.heights430=b.heights430 or {}
 b.support430=b.support430 or {}
 u.rig350={id=serial,heights=b.heights430,active=b.support430,actual={},load={},x=0,y=0}
 return u.rig350
end
local function detach(id)
 local car=id and scenetree.findObjectById(id)
 if car then car:queueLuaCommand("if stgSupport430 then stgSupport430.clear() end") end
end
local function sync(S,u)
 local r=u.rig350
 local n=ticket(S)
 local car=J.customer(S)
 -- Each car gets only its own goals. Preserve foot indices for the
 -- vehicle solver so the jack can move while either set of stands is loaded.
 local function send(owner,v,id,old)
  local t,any={},false
  for i,k in ipairs(keys) do
   local p=saved(S,k)
   local pos=at(S,p[1],p[2])
   local live=r.active[k]==owner and u.hand~=k
   t[i]={pos.x,pos.y,pos.z,live and height(r,k) or 0}
   if live then any=true end
  end
  if old and (not any or id~=old) then detach(old) end
  if not any or not v then return end
  if id~=old then v:queueLuaCommand("input.event('parkingbrake',1,1)") end
  v:queueLuaCommand("if not stgSupport430 then extensions.load('stgSupport430') end; stgSupport430.configure("..r.id..","..serialize(t)..")")
  return id
 end
 for k,owner in pairs(r.active) do
  if owner~=true and owner~=n then r.active[k],r.actual[k],r.load[k]=nil,nil,nil
  elseif owner==n and (not car or r.baySent~=S.bayCar) then r.actual[k],r.load[k]=nil,nil end
 end
 r.ownSent=send(true,scenetree.findObjectById(S.id),S.id,r.ownSent)
 if car then r.baySent=send(n,car,S.bayCar,r.baySent)
 elseif r.baySent then detach(r.baySent);r.baySent=nil end
 r.sent=(r.ownSent or r.baySent) and true or nil
 r.timer=0
 if not r.ownSent and u.lift~="post" and not S.liftBase then u.stands,u.lift,S.raise=nil,nil,0 end
end
function J.clear(S)
 local r=S.under and S.under.rig350
 if r then
  detach(r.ownSent);detach(r.baySent)
  r.sent,r.ownSent,r.baySent=nil,nil,nil
 end
end
function J.receive(S,id,token,t)
 local u=S and S.under
 local r=u and u.rig350
 if not r or r.id~=token or not r.sent then return end
 local owner
 if r.ownSent==id and S.id==id then owner=true
 elseif r.baySent==id and S.bayCar==id then owner=ticket(S) end
 if not owner then return end
 local stands,load,lift=false,false,0
 for i,k in ipairs(keys) do
  local a=t[i]
  if r.active[k]==owner then
   if a and a[1]>0 then
    r.actual[k],r.load[k]=a[1],a[2]
    if loaded(r,k) then
     load=true
     if i>1 then stands=true end
     lift=math.max(lift,a[1]-.215)
    end
   else r.actual[k],r.load[k]=nil,nil end
  end
 end
 -- Customer support never unlocks the project's wheel or lift actions.
 if owner==true then
  u.stands=stands or nil
  u.lift=load and "jack" or nil
  S.raise=load and math.max(.01,lift) or 0
 end
 -- Wait for the solver, including the last load report. A fully retracted,
 -- unloaded jack no longer ties up either the post lift or a customer ticket.
 if r.active.jack==owner and height(r,"jack")<=.105 and (r.actual.jack or 1)<=.105 and not loaded(r,"jack") then
  r.active.jack,r.actual.jack,r.load.jack=nil,nil,nil
  sync(S,u)
 end
end
function J.tick(S,dt)
 local u=S.under
 if not u and not S.liftBase and S.objects and S.centre and S.data and S.data.business and not S.truck700 and not S.primary1000 and not S.transfer then
  local b=S.road170 or S.data.business
  if b.support430 and next(b.support430) and not S.coach then
   u={};S.under=u;rig(S,u)
   shadetree_chassis.mask(S,false)
   sync(S,u)
  end
 end
 local r=u and u.rig350
 if not r then return end
 dt=math.min(.05,math.max(0,dt))
 if r.stroke then r.stroke=math.max(0,r.stroke-dt*4.7) end
 for k in pairs(r.load) do
  if not r.active[k] then r.actual[k],r.load[k]=nil,nil end
 end
 if r.baySent and (r.baySent~=S.bayCar or not ticket(S)) or
    not r.baySent and S.bayCar and next(r.active) and J.customerBusy(S) and not u.hand then
  sync(S,u)
 end
 if r.sent then
  r.timer=r.timer+dt
  if r.timer>.85 then sync(S,u) end
 end
end
function J.enter(S,u)
 rig(S,u)
 local k=J.aim(S,core_camera.getPosition(),core_camera.getForward())
 if k then
  u.hand=k
  return k=="jack" and "Roll the jack   /   E   Let go" or "E   Set down   /   Scroll   Adjust post"
 end
 return "E   Pick up a stand or roll the jack"
end
local function status(u)
 if u.stands then return "Weight on stands   /   Pump the jack to lift clear" end
 if u.lift=="jack" then return "Jack loaded" end
 return "Scroll on the jack handle to pump or lower"
end
J.status=status
function J.caption(S,k,eye,f)
 local u=S.under
 local r=u.rig350
 if J.carrying(u) then
  local _,why=preview(S,u,eye,f)
  return why or (u.hand=="jack" and "E   Let go of jack" or "E   Set down here   /   Scroll   Adjust post")
 end
 if not start[k] then return end
 local h=string.format("%.0f cm",100*(r.actual[k] or height(r,k)))
 if k=="jack" then return "Floor jack   "..h..(loaded(r,k) and "   Loaded" or "   E   Roll").."   /   Scroll   Pump or lower" end
 return "Stand   "..h..(loaded(r,k) and "   Loaded   /   Pump jack to free" or "   E   Pick up   /   Scroll   Adjust post")
end
function J.use(S,k,delta,interlock,sound)
 local u=S.under
 local r=u.rig350
 if not r then return end
 -- A support in Bay 2 has a separate vehicle solver and cannot
 -- carry the project car. Only the project's own pads block its lift.
 if k=="post" and r.ownSent then return false,"Lower the jack and clear the stands first" end
 if not J.carrying(u) and not J.controls(k) then return end
 if S.posture155 and S.posture155.roll then return false,"Esc   Roll clear first" end
 if u.lift=="post" or S.liftBase then return false,"Lower the two-post lift first" end
 if u.hand and not J.carrying(u) then return false,"Set the part down first" end
 if S.settling then return false,"Wait for the car to settle" end
 local key=u.hand or k
 if not start[key] or not u.hand and not here(S,key) then return false,"Aim at the equipment" end
 local jack=key=="jack"
 if delta~=0 then
  if u.hand and jack then return false,"E   Let go to pump" end
  if not jack and loaded(r,key) then return false,"Raise the car to unload this stand" end
  local h=height(r,key)
  local new=math.max(minH[kind(key)],math.min(maxH[kind(key)],h+(delta>0 and 1 or -1)*(jack and .045 or .022)))
  if h==new then return false,delta>0 and "At full height" or "Fully lowered" end
  local g,owner
  if not u.hand then g,owner=gap(S,r,saved(S,key),key) end
  if not jack and g and delta>0 and new>g+.003 then return false,"Post against frame" end
  if jack and not u.hand and S.data and S.data.service and S.data.service.stage=="vehicle" then
   local mount=engine180()
   if delta<0 and mount.held(S) and (mount.off(S.data,1) or mount.off(S.data,2)) then return false,"The engine is resting on the jack   /   Fit the mount first" end
   local pan=delta>0 and not g and mount.stop(S)
   if pan and origin(S).z+new>pan+.055 then return false,"Pad is against the oil pan" end
  end
  if jack and delta<0 and loaded(r,key) and r.active[key]==true and not u.stands then
   local why=interlock()
   if why and not (r.active.stand1==true or r.active.stand2==true or r.active.stand3==true or r.active.stand4==true) then return false,why end
  end
  if jack and delta<0 and r.active[key] and r.active[key]~=true and loaded(r,key) then
   local job=S.job
   local open=job and job.live30 and job.task and (job.phase or 0)>1 and ({FL=1,FR=2,RL=3,RR=4})[job.task:sub(-2)]
   for _,c in pairs(job and job.running090 or {}) do
    if c.wheelOff or c.turn.lug and c.turn.lug~="33333" then open=true;break end
   end
   if open then
    local stand
    for i=2,#keys do if r.active[keys[i]]==r.active[key] then stand=true end end
    if not stand then return false,"Refit the customer wheel or place a stand under the frame" end
   end
  end
  r.heights[key]=new
  if not u.hand then
   if g then r.active[key]=owner end
   if jack then r.stroke=1 end
   sync(S,u)
  end
  sound(jack and "lift" or "metal")
  return true,jack and (delta>0 and "Pumping" or "Lowering") or string.format("Stand   %.1f cm",new*100)
 end
 if not u.hand then
  if loaded(r,key) then return false,jack and "Lower the jack first" or "Pump the jack to take the weight" end
  if jack and math.max(height(r,key),r.actual[key] or 0)>.105 then return false,"Scroll down to retract the jack" end
  r.active[key],r.actual[key],r.load[key]=nil,nil,nil
  u.hand=key
  sync(S,u)
  return true,jack and "E   Let go of jack" or "E   Set down here   /   Scroll   Adjust post"
 end
 local p,why=preview(S,u,core_camera.getPosition(),core_camera.getForward())
 if why then return false,why end
 local b=S.road170 or S.data.business
 b.jack350=b.jack350 or {};b.jack350[key]=p
 if shadetree_roadside170 then shadetree_roadside170.park(S,key,p[1],p[2],0,p[3]) end
 u.hand=nil
 local g,owner=gap(S,r,p,key)
 r.active[key]=not jack and g and owner or nil
 sync(S,u)
 sound("metal")
 if not r.sent and not u.lift and not nearby(S,p) and (math.abs(p[1]-r.x)>1.3 or math.abs(p[2]-r.y)>2.55) then u.descending="jack" end
 if jack and nearby(S,p) then
  return true,g and "Bay 2   /   Scroll on the handle to pump" or "No frame over pad   /   E   Reposition"
 end
 if jack and not g and S.data and S.data.service and S.data.service.stage=="vehicle" and engine180().under(S) then
  return true,"Under the engine   /   Scroll on the handle to pump"
 end
 return true,jack and "Scroll on the handle to pump" or "Stand placed"
end
function J.position(S,u,centre,post,place,t)
 local r=u and u.rig350
 if r then
  r.x,r.y=xy(S,centre or S.centre)
  r.post=post;r.ground=origin(S).z
  r.hubs=shadetree_chassis.hubs(S)
  local fronts=customerHubs(S,J.customer(S))
  r.bayX,r.bayY,r.obstacles=nil,nil,nil
  if fronts and #fronts==4 then
   r.bayX,r.bayY=xy(S,(fronts[1]+fronts[2]+fronts[3]+fronts[4])*.25)
   r.obstacles={fronts[1],fronts[2],fronts[3],fronts[4]}
   for _,hub in ipairs(r.hubs) do r.obstacles[#r.obstacles+1]=hub end
  end
 end
 S.rigAim350={}
 local function add(k,p,rad)
  S.rigAim350[#S.rigAim350+1]={k,p,rad}
  if t and not t[k] then t[k]=p end
 end
 local up=vec3(0,0,1)
 local resting=(S.road170 or S.data.business).heights430 or {}
 for i,k in ipairs(keys) do
  local p=saved(S,k)
  local carrying=u and u.hand==k
  if carrying or here(S,k) then
  if carrying and i==1 then
   local a,b=preview(S,u,core_camera.getPosition(),core_camera.getForward())
   if a and not b then r.drag=a end
   p=r.drag or p
  end
  local rot=quatFromEuler(0,0,-p[3])*S.rot
  local base=at(S,p[1],p[2])
  local h=r and r.actual[k] or resting[k] or minH[kind(k)]
  if i==1 then
   if r and not carrying then r.drag=nil end
   local angle=r and r.stroke and -.39*math.sin(r.stroke*math.pi) or 0
   local tilt=quatFromEuler(0,angle,0)*rot
   local pivot=base+rot*vec3(-.55,0,.109)
   local a=math.asin(math.min(1,math.max(0,(h-.10)/.54)))
   place("trolley","trolley430",base,rot)
   place("lever","lever430",pivot,tilt)
   place("cup","pad430",base+up*(h-.042),rot)
   place("arms430","arms430",base+rot*vec3(-.54*math.cos(a),0,.058),quatFromEuler(0,a,0)*rot)
   for j=6,0,-1 do add(k,pivot+rot*vec3(-.082*j,0,.154*j),.114) end
   for j=0,4 do add(k,base+rot*vec3(-.117*j,0,.07),.122) end
   add(k,base+up*h,.096)
  else
   if carrying then
    local grip=quatFromDir(core_camera.getForward(),up)
    base=core_camera.getPosition()+grip*vec3(.32,.71,-.427)
   end
   place(k,"tripod430",base,rot)
   place("column"..i,"post430",base+up*h,rot)
   add(k,base+up*.179,.114)
   add(k,base+up*.061,.129)
   add(k,base+up*h,.096)
   add(k,base+rot*vec3(.13,-.055,.174),.081)
  end
  end
 end
end
function J.draw(S,dt)
 local u=S.under
 if not J.carrying(u) or not debugDrawer then return end
 local eye=core_camera.getPosition()
 local p,why=preview(S,u,eye,core_camera.getForward())
 if not p then return end
 local centre=at(S,p[1],p[2],.012)
 local c=why and ColorF(1,.26,.13,.85) or ColorF(1,.63,.19,.95)
 -- Project the floor outline towards the viewer to keep it legible behind a sill.
 local function project(a) return eye+(a-eye)*.18 end
 debugDrawer:drawSphere(project(centre),.0038,c)
 if u.hand~="jack" and debugDrawer.drawLine then
  local q=quatFromEuler(0,0,-p[3])*S.rot
  for _,s in ipairs({-1,1}) do
   for _,d in ipairs({-1,1}) do
    local a=project(centre+q*vec3(s*.132,d*.132,0))
    debugDrawer:drawLine(a,project(centre+q*vec3(s*.132,d*.045,0)),c)
    debugDrawer:drawLine(a,project(centre+q*vec3(s*.045,d*.132,0)),c)
   end
  end
 end
end
return J
