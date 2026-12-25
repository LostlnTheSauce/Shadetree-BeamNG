-- Fuel belongs to the car, even while the engine is on the stand. Quantities in
-- liters match the Barstow's native mainTank. Only the UI uses US gallons.
local M={}
local gal=3.785411784
local grades={"Regular 87","Premium 93","Race 100","E85"}
local price={4,5,12,3}
local fmt=string.format
local live,token,pumps=nil,0,nil
local function within(x,hi) return type(x)=="number" and x>=0 and x<=hi end
local function tank(d) if type(d)=="table" and type(d.business)=="table" then return d.business.fuel210 end end
function M.valid(d)
 local a=tank(d)
 if a==nil then return true end
 return type(a)=="table" and within(a.capacity,200) and a.capacity>=1 and within(a.liters,a.capacity)
  and type(a.grade)=="number" and grades[a.grade]~=nil
  and ((a.jug==nil and a.left==nil) or ((a.jug==3 or a.jug==4) and within(a.left,5*gal+.00001) and a.left>.0001))
end
function M.fresh(d)
 local b=shadetree_business.ensure(d)
 if not b.fuel210 then b.fuel210={liters=8*gal,capacity=80,grade=d.tune and d.tune.fuel or 1} end
end
function M.prepare(d)
 local a=tank(d)
 if a and (d.tune and d.tune.fuel or 1)~=a.grade then
  d.tune=d.tune or shadetree_tune.new()
  d.tune.fuel=a.grade
 end
end
local function west() return (getCurrentLevelIdentifier() or ""):lower()=="west_coast_usa" end
local function stations()
 if pumps then return pumps end
 local items={}
 if west() then
  for _,s in ipairs({{"apex_commercial","Apex Commercial",true},{"apex","Apex",true},
   {"nodeline","Nodeoline"},{"tyranos_island","Tyrannos Island"},
   {"trilobite_city_garage","Trilobite City"},{"trilobite_garage","Trilobite"}}) do
   for i=1,24 do
    local obj=scenetree.findObject("fuel_"..s[1].."_pump_area_"..i)
    if not obj then break end
    items[#items+1]={pos=obj:getPosition(),name=s[2],e85=s[3]}
   end
  end
 end
 if #items>0 then pumps=items end
 return items
end
local function nearest(pos,ethanol)
 local best,dist=nil,math.huge
 for _,t in ipairs(stations()) do
  local m=(t.pos-pos):length()
  if m<dist and (not ethanol or t.e85) then best,dist=t,m end
 end
 return best,dist
end
local function label(key,fallback)
 return shadetree_controls800 and shadetree_controls800.label(key) or fallback
end
local function charge(d,n,title)
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<n then return false end
 shadetree_business.post700(d,b,title,-n)
 return true
end
local function quote(a,g,fromJug)
 local drain=a.grade~=g and a.liters>.0001
 -- Avoid charging a whole dollar for a displayed 0.0 gal top-off after idle.
 local room=a.capacity-(drain and 0 or a.liters)
 local amount=room<.05*gal and 0 or math.min(fromJug and a.left or 5*gal,room)
 return amount,fromJug and 0 or math.ceil(amount*price[g]/gal-1e-7),drain
end
function M.view(d,S)
 local a=tank(d)
 local rows={}
 for i,g in ipairs({1,2,4}) do
  rows[i]={id=i,name=grades[g],value=fmt("$%d / gal",price[g]),action="Route",
   tip=({"The stock 353 starts here. Use the pump on foot with the engine off.",
   "More knock margin. Higher octane alone may give no extra power.",
   "At Apex pumps. Check fuel capacity and retune for the higher fuel demand."})[i]}
 end
 for i,g in ipairs({3,4}) do
  rows[i+3]={id=i+3,name=grades[g].."  /  5 gal jug",value=fmt("$%d",5*price[g]),action="Buy jug",
   tip=g==3 and "For high compression or boost when you need extra knock margin." or "Check your tune and injector capacity first."}
 end
 return {grade=grades[a and a.grade or d.tune and d.tune.fuel or 1],gallons=a and a.liters/gal or 0,
  capacity=(a and a.capacity or 80)/gal,ready=not not a,jug=a and grades[a.jug] or nil,left=a and a.left and a.left/gal or 0,
  held=not not (live and live.d==d and live.held),rows=rows}
end
function M.act(d,S,i,commit)
 if i==1 or i==2 or i==3 then
  if not core_groundMarkers or not west() then return false,"Travel to West Coast USA first" end
  local p,m=nearest(S and S.centre or core_camera.getPosition(),i==3)
  if not p then return false,"No pump nearby" end
  core_groundMarkers.setPath(p.pos)
  return true,fmt("%s   /   %.0f m   /   Park at a pump and step out",p.name,m),false
 end
 if i~=4 and i~=5 then return false,"Choose a fuel" end
 local a=tank(d)
 if not a or not S or S.primary1000 then return false,"Return to the Barstow in the main bay" end
 if a.jug then return false,"Use the jug behind the rear bumper first" end
 local g=i-1
 if a.grade==g and a.capacity-a.liters<.05*gal then return false,"Tank full" end
 local b=d.business
 local cash,journal=b.cash,{}
 for k,row in ipairs(b.journal) do journal[k]=row end
 if not charge(d,5*price[g],grades[g].." jug") then return false,"Not enough cash for that jug" end
 a.jug,a.left=g,5*gal
 if commit and not commit() then
  a.jug,a.left,b.cash,b.journal=nil,nil,cash,journal
  return false,"Could not save. No jug purchased."
 end
 return true,grades[g].."   /   Pick up behind the rear bumper",true
end

-- Probe once on legacy saves. Restore on vehicle rebind, never on a normal
-- sample. A monotonically increasing token rejects pre-fill/old-car replies.
local function request(v,liters)
 token=token+1
 live.delay=.45
 local cmd=[[
 local t=energyStorage and energyStorage.getStorage("mainTank")
 if t and t.setRemainingVolume and t.capacity and t.capacity>0 then
  local amount=VALUE
  if amount then t:setRemainingVolume(amount) end
  local liters=amount or t.remainingVolume
  if liters then
   obj:queueGameEngineLua("if shadetree_workshop then shadetree_workshop.fuelReading210("..obj:getID()..",TOKEN,"..liters..","..t.capacity..","..(electrics.values.rpm or 0)..") end")
  end
 end]]
 v:queueLuaCommand((cmd:gsub("VALUE",liters and fmt("%.8f",liters) or "nil"):gsub("TOKEN",tostring(token))))
end
function M.receive(id,k,liters,cap,rpm)
 if not live or live.id~=id or k~=token or not within(cap,200) or cap<1 or not within(liters,200) then return false end
 local d=live.d
 live.rpm=rpm
 local b=shadetree_business.ensure(d)
 local a=b.fuel210
 liters=math.min(cap,liters)
 if not a then
  b.fuel210={liters=liters,grade=d.tune and d.tune.fuel or 1,capacity=cap}
  return true
 end
 if math.abs(a.liters-liters)>.0001 or a.capacity~=cap or a.liters>cap then
  if a.liters>gal*2 and liters<=gal*2 then ui_message("Low fuel   /   Park at a pump and step out",4,"stgFuel") end
  a.liters,a.capacity=liters,cap
  return true
 end
 return false
end
function M.release()
 live=nil
end
function M.onClientEndMission()
 live,pumps=nil,nil
end
local function update(d,v,dt)
 if not live or live.id~=v:getID() or live.d~=d then
  live={id=v:getID(),d=d,delay=0}
  local a=tank(d)
  request(v,a and a.liters)
 else
  live.delay=live.delay-dt
  if live.delay<=0 then request(v) end
 end
end
local function hit(p,r,limit)
 local delta=p-core_camera.getPosition()
 local f=core_camera.getForward()
 local h=delta:dot(f)
 return h>0 and h<limit and (delta-f*h):length()<r
end
local function available(S)
 return not S or not (S.computer or S.primary1000 or S.tools or S.supplies or S.grip10 or S.hand or S.carry or
  S.fluids1000 and S.fluids1000.held or S.coach or S.under or S.measure or S.surgery or S.test806 or S.hoist140 or
  S.bench900 or S.posture155 and S.posture155.roll)
end
local function nearPump(v)
 if v:getVelocity():length()>.25 then return end
 local eye=core_camera.getPosition()
 local pos=v:getPosition()
 local best,dist=nil,math.huge
 for _,t in ipairs(stations()) do
  local m=(eye-t.pos):length()
  if m<3.45 and m<dist and (pos-t.pos):length()<5.8 and hit(t.pos+vec3(0,0,.8),1.32,3.5) then
   best,dist=t,m
  end
 end
 return best
end
local function placement(v)
 local up=vec3(0,0,1)
 local f=v:getDirectionVector():normalized()
 local q=quatFromDir(f,up)
 local p=v:getPosition()+q*vec3(.68,-3.02,.35)
 local h=castRayStatic(p,up*(-1),1.7)
 local floor=h and h<1.68 and p-up*h or p-up*.65
 return floor,q,v:getPosition()+q*vec3(0,-2.63,.59)
end
local function target(S,v)
 if not live or not available(S) or not gameplay_walk.isWalking() or v:getVelocity():length()>.25 then return end
 local a=tank(live.d)
 if not a then return end
 if a.jug and S and S.centre then
  local p,q,plate=placement(v)
  if live.held then return hit(plate,.52,2.65) and "pour" or "held" end
  if hit(p+vec3(0,0,.21),.27,2.56) then return "jug" end
 end
 local pump=nearPump(v)
 if pump then return "pump",pump end
end
local function choose(pump)
 if live.pump~=pump then
  live.pump,live.select,live.confirm=pump,nil,nil
 end
end
function M.selecting()
 return live and live.select~=nil or false
end
function M.held() return live and live.held or false end
local function summary(a,g,fromJug)
 local n,cost,drain=quote(a,g,fromJug)
 if n<.0001 then return "Tank full" end
 local msg=n<.05*gal and "<0.1 gal" or fmt("%.1f gal",n/gal)
 if cost>0 then msg=msg.."   $"..cost end
 if drain and live.confirm==g then return fmt("K   Drain %.1f gal, add %s   /   %s cancel",a.liters/gal,msg,label("store","G")) end
 return "K   "..(drain and "Review change" or fromJug and "Pour" or "Buy").."   "..msg
end

-- Only update the saved record after an explicit purchase or pour. Save the
-- project before touching native fuel. Keep a journal snapshot for rollback.
local function fill(a,g,fromJug,v,commit)
 local d=live.d
 local b=d.business
 local n,cost,drain=quote(a,g,fromJug)
 if n<.0001 then return "Tank full" end
 if drain and live.confirm~=g then
  live.confirm=g
  return "Grade change discards the fuel left in your tank. Confirm or cancel."
 end
 local before={liters=a.liters,grade=a.grade,jug=a.jug,left=a.left,cash=b.cash,tune=d.tune,journal={}}
 for k,x in ipairs(b.journal) do before.journal[k]=x end
 if cost>0 and not charge(d,cost,grades[g].." pump") then return "Not enough cash" end
 a.liters,a.grade=math.min(a.capacity,(drain and 0 or a.liters)+n),g
 if fromJug then
  a.left=a.left-n
  if a.left<.00011 then a.left,a.jug=nil,nil end
 end
 M.prepare(d)
 if not commit() then
  a.liters,a.grade,a.jug,a.left,b.cash,d.tune,b.journal=before.liters,before.grade,before.jug,before.left,before.cash,before.tune,before.journal
  M.prepare(d)
  return "Could not save. No fuel or cash changed."
 end
 live.held,live.select,live.confirm=nil,nil,nil
 request(v,a.liters)
 return fmt("%s   /   %.1f gal in tank",grades[g],a.liters/gal)
end
function M.input(S,v,key,delta,commit)
 if not live or not v or live.id~=v:getID() or (S and live.d~=S.data) then return false end
 local a=tank(live.d)
 local t,p=target(S,v)
 if not t then return false end
 choose(p)
 local function msg(text) ui_message(text,3,"stgFuel");return true end
 if key=="store" and (live.held or live.select) then
  local held=live.held
  live.held,live.select,live.confirm=nil,nil,nil
  return msg(held and "Jug stowed behind the bumper" or "Pump cancelled")
 elseif key=="cycle" and live.select and p then
  local list=p.e85 and {1,2,4} or {1,2}
  local i=live.select==4 and 3 or live.select
  live.select,live.confirm=list[(i-1+(delta>0 and 1 or -1))%#list+1],nil
  return true
 elseif key~="use" then return live.held or live.select~=nil end
 if t=="jug" then
  live.held=true
  live.confirm=nil
  return true
 end
 if t=="held" then return msg("Aim at the center of the rear license plate") end
 if live.rpm==nil then return msg("Checking fuel tank") end
 if live.rpm>40 then
  v:queueLuaCommand("electrics.setIgnitionLevel(0)")
  return msg("Stopping engine. Wait for it to stop before filling.")
 end
 if p and not live.select then
  live.select=(a.grade==4 and p.e85 or a.grade<=2) and a.grade or 1
  return true
 end
 return msg(fill(a,p and live.select or a.jug,not p,v,commit))
end
function M.tick(d,v,S,dt,idle)
 if not d or not v then live=nil;return end
 update(d,v,dt)
 if idle or not gameplay_walk.isWalking() or not available(S) then
  live.held,live.confirm,live.select,live.pump=nil,nil,nil,nil
  if not idle and not gameplay_walk.isWalking() and v:getVelocity():length()<2 then
   local p,m=nearest(v:getPosition())
   if p and m<5.8 and live.parking~=p.name then
    live.parking=p.name
    ui_message(p.name.."   /   Park and step out. Face a pump to choose fuel.",4,"stgFuel")
   elseif m>9 then live.parking=nil end
  end
  return
 end
 local t,p=target(S,v)
 choose(p)
 if not t then live.held,live.confirm=nil,nil;return end
 local a=tank(d)
 local store=label("store","G")
 if t=="jug" then return fmt("%s   /   %.1f gal",grades[a.jug],a.left/gal),"K   Pick up jug" end
 if t=="held" then
  live.confirm=nil
  return grades[a.jug],"Aim at rear plate   /   "..store.."   Stow jug"
 end
 if not live.rpm then return "Fuel","Checking tank" end
 if live.rpm>40 then return "Fuel","K   Stop engine before filling" end
 if t=="pour" then return grades[a.jug],summary(a,a.jug,true) end
 if not live.select then
  return p.name,fmt("K   Choose fuel   /   %s   %.1f gal",grades[a.grade],a.liters/gal)
 end
 local g=live.select
 return fmt("%s   $%d/gal   /   %s grade   %s cancel",grades[g],price[g],label("cycle","Wheel"),store),summary(a,g,false)
end
-- Props are owned and removed by the workshop. Reuse the mesh while the jug
-- is carried. In a moving car it goes back into storage until the next stop.
function M.render(S,spawn,move)
 local a=tank(S.data)
 local v=scenetree.findObjectById(S.id)
 if not S.centre or not v then return end
 local key=a and a.jug and not S.primary1000 and (a.jug==3 and "fuelJug210100" or "fuelJug210E85")
 if S.lastJug210 and S.lastJug210~=key then
  move(S.lastJug210,S.centre-vec3(0,0,150),S.rot)
 end
 S.lastJug210=key
 if not key then return end
 if not S.objects[key] then spawn(key,key,true) end
 if live and live.held and live.d==S.data then
  local q=core_camera.getQuat()
  local fov=math.max(35,math.min(100,core_camera.getFovDeg()))
  local scale=math.tan(math.rad(fov*.5))/.58
  move(key,core_camera.getPosition()+q*vec3(.31*scale,.59,-.20*scale-.31),q)
 else
  local p,q=placement(v)
  move(key,p,q)
 end
end
return M
