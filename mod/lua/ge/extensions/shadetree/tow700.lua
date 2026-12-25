-- Shadetree 0.7.0 tow yard. A native Gavril D-series and tilt-deck trailer,
-- driven and coupled by the player with the stock L coupler toggle. Only
-- vehicles spawned here, by name and jbeam, are ever parked away or deleted.
-- Ownership saves in business.tow700. World handles are session only.
local M={}
local fmt,floor,min,max=string.format,math.floor,math.min,math.max
-- Native jbeam and config paths. Verify against the installed game.
local ITEMS={
 {k="d15",role="truck",name="D15 work truck",model="pickup",config="vehicles/pickup/d15_4wd_M.pc",price=0,
  spec="Half ton   /   4x4   /   manual",tip="The shop truck. Pulls the tilt-deck with an empty Barstow on board."},
 {k="d25",role="truck",name="D25 heavy duty",model="pickup",config="vehicles/pickup/d25_longbed_4wd_A.pc",price=14800,
  spec="Three quarter ton   /   4x4   /   automatic",tip="Stiffer springs and bigger brakes for a loaded deck on long hauls."},
 {k="d35",role="truck",name="D35 dually",model="pickup",config="vehicles/pickup/d35_longbed_dually_A.pc",price=21500,
  spec="One ton   /   dual rear wheels",tip="Most stable under tongue weight. Wide in the yard."},
 {k="tiltdeck",role="trailer",name="Tilt-deck trailer",model="tiltdeck",config="vehicles/tiltdeck/22ft_standard.pc",price=3900,
  spec="Car hauler   /   tilting bed",tip="Hitch with L and align the car. E at the drum hooks the cable. Scroll up at the left lever to tilt, then at the drum to pull. Chock and tension both side ratchets. Scroll down at the lever to level."}
}
local byKey={}
for _,it in ipairs(ITEMS) do byKey[it.k]=it end
local STARTER="d15"
local NAMES={truck="STG700_Truck",trailer="STG700_Trailer"}
local MODELS={truck="pickup",trailer="tiltdeck"}
local ROOM={truck=4.5,trailer=6}
local FLAT,PER,CAP,NEAR,STOPPED=95,.06,650,30,.5
local FIELDS={v=true,owned=true,truck=true,flatbeds=true}
local low="Insufficient cash"
local ctx,live={},{}
local rig
local function equipment()
 rig=rig or (extensions and require("shadetreeRecovery390") or dofile("mod/lua/common/shadetreeRecovery390.lua"))
 return rig
end
local armed -- confirmation ticket for the flatbed, never saved

local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function round5(x) return floor(x/5+.5)*5 end
function M.valid(d)
 local b=type(d)=="table" and d.business
 if type(b)~="table" or b.tow700==nil then return true end
 local s=b.tow700
 if type(s)~="table" or s.v~=1 or type(s.owned)~="table" or not int(s.flatbeds,0,1e6) then return false end
 for k in pairs(s) do if not FIELDS[k] then return false end end
 for k,v in pairs(s.owned) do if not byKey[k] or v~=true then return false end end
 if s.truck~=nil and (not byKey[s.truck] or byKey[s.truck].role~="truck" or not s.owned[s.truck]) then return false end
 return true
end
local function view(d)
 local b=type(d.business)=="table" and d.business or {cash=0,economy=false}
 return b,b.tow700 or {v=1,owned={},flatbeds=0}
end
local function ensure(b)
 if not b.tow700 then b.tow700={v=1,owned={},flatbeds=0} end
 return b.tow700
end

-- World ---------------------------------------------------------------------
local function player() return be and be:getPlayerVehicleID(0) or -1 end
local function mine(car,role)
 return car and car.getJBeamFilename and car:getField("name","")==NAMES[role] and car:getJBeamFilename()==MODELS[role] or false
end
-- Track by id, or adopt a leftover from before a Lua reload by its unique name.
local function owned(role)
 if not scenetree then return end
 local r=live[role]
 local car=r and scenetree.findObjectById(r.id)
 if mine(car,role) then return car end
 car=scenetree.findObject and scenetree.findObject(NAMES[role])
 if not mine(car,role) then live[role]=nil;return end
 live[role]={id=car:getID()}
 return car
end
local function coupled(a,b)
 if not a or not b or not core_trailerRespawn or not core_trailerRespawn.getTrailerData then return false end
 local ok,t=pcall(core_trailerRespawn.getTrailerData)
 if not ok or type(t)~="table" then return false end
 for k,v in pairs(t) do
  local other=type(v)=="table" and v.trailerId
  if (k==a and other==b) or (k==b and other==a) then return true end
 end
 return false
end
local function speed(car)
 local v=car.getVelocity and car:getVelocity()
 return v and v:length() or 0
end
function M.haulAt(p)
 if M.busy410() then return false end
 local truck,deck=owned("truck"),owned("trailer")
 return truck and deck and speed(truck)<STOPPED and speed(deck)<STOPPED
  and (truck:getPosition()-p):length()<30 and (deck:getPosition()-p):length()<30
  and coupled(truck:getID(),deck:getID()) or false
end
local function vacant(at,radius)
 if not activeVehiclesIterator then return true end
 for _,car in activeVehiclesIterator() do
  if (car:getPosition()-at):length()<radius then return false end
 end
 return true
end
local function release(role)
 if rig and rig.busy() then return false,"Unload the car and stow the cable first" end
 local car=owned(role)
 if not car then return true end
 local id,p=car:getID(),player()
 if id==p then return false,"Step out of the truck first" end
 local other=owned(role=="truck" and "trailer" or "truck")
 if coupled(id,p) or other and coupled(id,other:getID()) then return false,"Uncouple with L first" end
 car:delete();live[role]=nil
 return true,"Parked away"
end
-- Spawn stationary at the supplied yard spot, never on top of anything.
local function bring(role,item,current)
 local at=ctx[role]
 if not at or not ctx.rot then return nil,"Open the workshop to call the yard" end
 local car=owned(role)
 if car then
  local k=live[role].k or current
  if role~="truck" or k==item.k then live[role].k=k;return car,item.name.." already at the yard" end
  local ok,msg=release(role)
  if not ok then return nil,msg end
 end
 if not core_vehicles or not core_vehicles.spawnNewVehicle then return nil,"Vehicle spawning unavailable" end
 if not vacant(at,ROOM[role]) then return nil,"Yard spot occupied   /   move the vehicle parked there" end
 local opts={pos=at,rot=role=="truck" and ctx.truckRot or ctx.rot,autoEnterVehicle=false,vehicleName=NAMES[role],cling=true}
 if item.config then
  opts.config=item.config
  if item.model=="pickup" and jsonReadFile then
   local pc=jsonReadFile(item.config)
   -- The heavy-duty D25 already has a ball in its step bumper.
   -- Keep its native hitch instead of adding a second overlapping coupler.
   if pc and pc.parts and (pc.parts.pickup_towhitch_bumper or "")=="" then
    pc.parts.pickup_towhitch="pickup_towhitch"
    opts.config=pc
   end
  end
 end
 local ok,obj=pcall(core_vehicles.spawnNewVehicle,item.model,opts)
 if not ok or not obj then return nil,item.name.." unavailable" end
 live[role]={id=obj:getID(),k=item.k}
 obj:queueLuaCommand(role=="truck" and "input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)" or "input.event('parkingbrake',1,1)")
 return obj,item.name.." parked at the yard"
end

-- Flatbed -------------------------------------------------------------------
function M.busy410() return rig and rig.busy() or false end
function M.price410(dist) return min(CAP,round5(FLAT+dist*PER)) end
function M.ride410(id,c,q,unloaded)
 if not id or player()~=id or not gameplay_walk.isWalking() then return false end
 local me=be:getPlayerVehicle(0)
 local p=c+q*(unloaded and vec3(2.35,2.90,.24) or vec3(.35,-15.65,.24))
 if not me or not vacant(p,1.2) then return false end
 local ok,result=pcall(spawn.safeTeleport,me,p)
 return ok and result~=false
end
local function quote()
 if not ctx.home or not ctx.rot then return nil,"Open the workshop first" end
 local car=ctx.projectId and scenetree and scenetree.findObjectById(ctx.projectId)
 if not car or not car.getJBeamFilename or car:getJBeamFilename()~="barstow" then return nil,"Project car not found" end
 local dist=(car:getPosition()-ctx.home):length()
 if dist<NEAR then return nil,"Already at the garage" end
 return car,M.price410(dist),dist
end
local unloading,haul
-- A loaded deck or extended cable belongs to one car. A new reservation
-- waits until it is free. A cancelled reservation drops its own cable and
-- straps rather than transferring them to the project or a recycled id.
local function haulTarget(d)
 local W=shadetree_world700
 local id=W and W.target069 and W.target069(d)
 local car=id and scenetree.findObjectById(id)
 if not car or not car.getJBeamFilename or car:getJBeamFilename()~="barstow" then id,car=nil,nil end
 if haul and not haul.car and haul.id==id and haul.d==d then return ctx end
 if haul and (haul.id~=id or haul.d~=d or haul.car~=car) then
  if rig then rig.clear() end
  if id==haul.id and haul.d==d then
   -- Keep rejecting a different object on the same reservation.
   haul.car=nil
   return ctx
  end
  haul=nil
 end
 if not haul and id and not M.busy410() then haul={id=id,d=d,car=car} end
 return haul and {projectId=haul.id,home=ctx.home} or ctx
end
function M.space390(d,eye)
 local truck=owned("truck")
 if not truck then return false,"Bring the shop pickup from Tow yard" end
 return equipment().space(d,eye,truck)
end
function M.targets390()
 if rig then return rig.targets() end
end
function M.input390(S,d,delta,save,note)
 if not rig then return false end
 return rig.input(S,S and S.data or d,delta,save,note)
end
function M.hint390(S,d)
 if rig then return rig.hint(S,S and S.data or d) end
end
function M.poll(dt,sim,d)
 if d and sim and ctx.home and (rig or live.truck or live.trailer) then
  local truck,deck=owned("truck"),owned("trailer")
  local hit=truck and deck and coupled(truck:getID(),deck:getID())
  equipment().update(haulTarget(d),d,sim,truck,deck,hit)
 end
 local u=unloading
 if not u then return end
 -- A frame poll carries the current build, even outside the workshop.
 -- Never let a delayed teleport post to a previous career or project.
 if ((sim~=nil or d~=nil) and d~=u.d) or u.d.business~=u.b or u.b.tow700~=u.s or ctx.projectId~=u.id then
  unloading=nil
  return false,"Flatbed cancelled   /   nothing charged"
 end
 local car=scenetree.findObjectById(u.id)
 if car==u.car and car:getJBeamFilename()=="barstow" then
  if (car:getPosition()-u.dest):length()<=6 then
   unloading=nil
   -- Only shut down after the vehicle has actually reached the bay.
   -- A running engine keeps the entire parked workshop updating every frame.
   car:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1)")
   local flatbeds,cash,journal=u.s.flatbeds,u.b.cash,{}
   for i,row in ipairs(u.b.journal or {}) do journal[i]=row end
   u.s.flatbeds=min(u.s.flatbeds+1,1e6)
   shadetree_business.post700(u.d,u.b,"Flatbed   /   project home",-u.price)
   local message="Project unloaded at the garage"
   if u.walker and not M.ride410(u.walker,u.dest,u.rot,true) then message=message.." • Roadside for a ride home" end
   return true,message,u.d,function()
    u.s.flatbeds,u.b.cash,u.b.journal=flatbeds,cash,journal
   end
  end
  u.ttl=u.ttl-dt
  if u.ttl>0 then return end
 end
 unloading=nil
 return false,"Flatbed could not unload   /   nothing charged"
end
local function flatbed(d,b,s,confirm,walker,defer)
 if unloading then return false,"Unloading at the garage" end
 if rig and rig.busy() then return false,"Unload the project first" end
 local car,price=quote()
 if not car then return false,price end
 if speed(car)>STOPPED then return false,"Bring the car to a full stop" end
 if not spawn or not spawn.safeTeleport then return false,"Flatbed unavailable" end
 if b.economy and b.cash<price then return false,low end
 local key="flat/"..car:getID().."/"..price
 if confirm~=key then armed=key;return true,fmt("Press again to flatbed the project home for $%d",price) end
 -- Keep damage and leave traffic alone. Charge only once the car is unloaded.
 local moved,result=pcall(spawn.safeTeleport,car,ctx.home,ctx.rot,nil,nil,false,true,false)
 if not moved or result==false then return false,"Flatbed could not unload   /   nothing charged" end
 unloading={car=car,walker=walker,rot=ctx.rot,id=car:getID(),dest=ctx.home,ttl=2,d=d,b=b,s=s,price=price}
 if not defer then
  local ok,msg=M.poll(0)
  if ok~=nil then return ok,msg end
 end
 return true,"Unloading at the garage"
end

-- Use the normal poll path for immediate and delayed teleports alike, so
-- charging, persistence rollback and returning the player happen exactly once.
function M.book410(d,id,c,q,price,walker)
 if not M.valid(d) or not d.business or unloading then return false,"Check tow records or wait for unloading" end
 ctx.home,ctx.rot,ctx.projectId=c,q,id
 armed=nil
 return flatbed(d,d.business,ensure(d.business),"flat/"..id.."/"..price,walker,true)
end

-- Fleet app -----------------------------------------------------------------
local function purchase(d,b,s,it)
 if b.economy and b.cash<it.price then return false,low end
 s.owned[it.k]=true
 if it.role=="truck" and not s.truck then s.truck=it.k end
 if it.price>0 then shadetree_business.post700(d,b,"Bought "..it.name,-it.price) end
 return true,it.name.." in the yard   /   bring it out when you need it"
end
local function build(d,b,s,add)
 local p=player()
 local truck,trailer=owned("truck"),owned("trailer")
 local out=truck and (live.truck.k or s.truck)
 local hitched=trailer and truck and coupled(trailer:getID(),truck:getID())
 add({name="Tow yard",spec=fmt("%s   /   truck %s   /   trailer %s",b.economy and "$"..b.cash.." on account" or "Sandbox",
   truck and (truck:getID()==p and "driving" or "at the yard") or "away",trailer and (hitched and "coupled" or "at the yard") or "away"),
  tip="Drive the D-series yourself. Reverse the hitch under the tilt-deck coupler and press L to couple, L again to release.",action="Coupling help"},
  function() return true,"Reverse slowly to the coupler   /   L couples and releases" end)
 for _,it in ipairs(ITEMS) do
  local has=s.owned[it.k]
  local here=it.role=="truck" and out==it.k or it.role=="trailer" and trailer
  local spec=not has and (it.price>0 and "$"..it.price or "Free").."   /   "..it.spec
   or here and (it.role=="truck" and truck:getID()==p and "Driving" or "At the yard")
   or it.role=="truck" and s.truck==it.k and "Selected   /   parked away" or "Owned   /   parked away"
  add({name=it.name,spec=spec,tip=it.tip,price=not has and it.price or nil,
   action=not has and (it.price>0 and "Buy   /   $"..it.price or "Claim") or here and "Park away" or "Bring out"},
   function()
    if not has then return purchase(d,b,s,it) end
    if here then
     if it.role=="truck" and rig and rig.cargo(d) then return false,"Unload the bed first" end
     return release(it.role)
    end
    local car,msg=bring(it.role,it,s.truck)
    if car and it.role=="truck" then s.truck=it.k end
    return car~=nil,msg
   end)
 end
 local car,price,dist=quote()
 add({name="Flatbed   /   project home",spec=car and fmt("$%d   /   %.1f km",price,dist/1000) or price,price=car and price or nil,
  tip="A paid flatbed collects the stopped project car and unloads it at the garage. Damage stays with the car.",
  action=car and "Book   /   $"..price or "Unavailable"},
  function(confirm) return flatbed(d,b,s,confirm) end)
end
function M.rows(d,page)
 if type(d)~="table" or page~=1 or not M.valid(d) then return {} end
 local rows={}
 local ok=pcall(function()
  local b,s=view(d)
  build(d,b,s,function(r) rows[#rows+1]=r end)
 end)
 return ok and rows or {}
end
function M.buy(d,i,page)
 local confirm=armed
 armed=nil
 if type(d)~="table" or page~=1 or not int(i,1,99) then return false,"Choose a row" end
 if not M.valid(d) then return false,"Check tow records" end
 local ok,done,msg=pcall(function()
  local b=shadetree_business.ensure(d)
  local ops={}
  build(d,b,ensure(b),function(_,op) ops[#ops+1]=op end)
  if not ops[i] then return false,"Choose a row" end
  return ops[i](confirm)
 end)
 if not ok then armed=nil;return false,"Tow yard unavailable" end
 return done==true,msg
end

-- Workshop ------------------------------------------------------------------
local function at(p)
 local t=type(p)
 if (t=="table" or t=="cdata" or t=="userdata") and type(p.x)=="number" and type(p.y)=="number" and type(p.z)=="number" then return vec3(p.x,p.y,p.z) end
end
function M.setup(d,projectId,truckPos,trailerPos,rot,homePos,truckRot)
 if unloading and (unloading.d~=d or unloading.id~=projectId) then unloading=nil end
 ctx={projectId=type(projectId)=="number" and projectId or nil,truck=at(truckPos),trailer=at(trailerPos),rot=rot,truckRot=truckRot,home=at(homePos)}
 armed=nil
 return ctx.truck~=nil and ctx.trailer~=nil and rot~=nil
end
-- Grants the free starter and brings out the selected truck.
function M.truck(d)
 if type(d)~="table" or not M.valid(d) then return nil,"Check tow records" end
 local s=ensure(shadetree_business.ensure(d))
 s.owned[STARTER]=true
 local it=byKey[s.truck or STARTER]
 local car,msg=bring("truck",it,s.truck)
 if car then s.truck=it.k end
 return car,msg
end
-- A player returning alone cannot use the garage computer until the
-- project returns. Bring out stored equipment, never move a rig in use.
function M.collect410(d)
 if not M.valid(d) or M.busy410() then return "Check the tow equipment first." end
 local s=d.business and d.business.tow700
 if not s or not s.owned.tiltdeck then return "No tilt deck owned. You can ride back to the project from Roadside." end
 local truck,why=owned("truck")
 if not truck then truck,why=M.truck(d) end
 if not truck then return why end
 local trailer=owned("trailer")
 if not trailer then trailer,why=bring("trailer",byKey.tiltdeck,s.truck) end
 if not trailer then return why end
 if (truck:getPosition()-ctx.home):length()>45 or (trailer:getPosition()-ctx.home):length()>45 then return "Your rig is still out. Roadside can route you to the project." end
 return "Truck and deck ready • L to hitch • Roadside for GPS."
end
function M.snapshot800(p)
 local truck=owned("truck")
 if truck then p.truck=true;if player()==truck:getID() then p.inTruck=true end end
 if owned("trailer") then p.trailer=true end
end
function M.restore800(d,p,career)
 local s=d.business and d.business.tow700
 -- Only the first opening of a newly created From Scratch career gets a
 -- default vehicle. Later checkpoints decide what was actually parked out.
 if not p and not s and career and career.story==10 and career.serial==1 and not career.imported then
  local truck,why=M.truck(d)
  return truck~=nil,why
 end
 if not (p and s and s.owned) then return end
 for _,role in ipairs({"truck","trailer"}) do
  local k=role=="truck" and s.truck or "tiltdeck"
  if p[role] and k and s.owned[k] and byKey[k].role==role and not owned(role) then
   bring(role,byKey[k],s.truck)
  end
 end
end
function M.clear()
 unloading,haul=nil,nil
 if rig then rig.clear();rig=nil end
 release("trailer");release("truck")
 ctx,live,armed={},{},nil
end
-- The level takes its vehicles with it.
function M.onExtensionUnloaded() unloading,haul=nil,nil;if rig then rig.clear();rig=nil end end
function M.onClientEndMission() if rig then rig.clear() end;rig=nil;unloading,haul=nil,nil;ctx,live,armed={},{},nil end
M.items=ITEMS
return M
