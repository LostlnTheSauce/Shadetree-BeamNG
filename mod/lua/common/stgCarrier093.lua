-- The carrier is a temporary, named native tilt deck. It never shares
-- an ID, ownership record, fees or tie-downs with the player's tow rig.
local M={}
local NAME="STG093_CustomerCarrier"
local function vacant(p,r)
 for _,v in activeVehiclesIterator() do
  if (v:getPosition()-p):length()<r then return false end
 end
 return true
end
local function trailer(a)
 local v=scenetree.findObjectById(a.id)
 if v and v:getJBeamFilename()=="tiltdeck" and (not v.getName or v:getName()==NAME) then return v end
end
local function remove(S)
 local a=S.towIn093
 if not a then return end
 local v=trailer(a)
 if v and (not be or be:getPlayerVehicleID(0)~=a.id) then v:delete() end
 S.towIn093=nil
end
local function top(v)
 -- Same four native floor nodes used by shadetreeRecovery390.
 local data=core_vehicle_manager and core_vehicle_manager.getVehicleData(v:getID())
 local nodes=data and data.vdata and data.vdata.nodes
 if not nodes then return end
 local pts={}
 for i,n in pairs(nodes) do
  if n.name=="b1l" or n.name=="b1r" or n.name=="b9l" or n.name=="b9r" then
   pts[n.name]=v:getPosition()+v:getNodePosition(n.cid or i)
  end
 end
 if not (pts.b1l and pts.b1r and pts.b9l and pts.b9r) then return end
 local front,back=(pts.b1l+pts.b1r)*.5,(pts.b9l+pts.b9r)*.5
 if (front-back):length()<5 then return end
 return front+(back-front):normalized()*3.14
end
local function begin(S,p,q)
 local job=S.job
 if not (job and job.trailer093 and S.loft130 and activeVehiclesIterator and core_vehicles and core_vehicles.spawnNewVehicle) then return end
 local at=S.centre+q*vec3(-8.8,-20.1,.22)
 if not vacant(at,4.9) then return end
 local ok,v=pcall(core_vehicles.spawnNewVehicle,"tiltdeck",{pos=at,rot=q,autoEnterVehicle=false,
   vehicleName=NAME,cling=true,config="vehicles/tiltdeck/22ft_standard.pc"})
 if not ok or not v then return end
 local a={id=v:getID(),ticket=job.ticket,home=p,age=0}
 S.towIn093=a
 if (v:getPosition()-at):length()>3 then remove(S);return end
 v:queueLuaCommand("input.event('parkingbrake',1,1)")
 return (top(v) or v:getPosition()+vec3(0,0,.8))+vec3(0,0,.59)
end
local function release(S,car,j)
 local a=S.towIn093
 if not a or a.ticket~=j.n or not car or car:getID()~=S.bayCar or car:getJBeamFilename()~="barstow" then return false,"Wait for the carrier" end
 if be and (be:getPlayerVehicleID(0)==a.id or be:getPlayerVehicleID(0)==S.bayCar) then return false,"Step out before unloading" end
 if not vacant(a.home,3.6) then return false,"Move the vehicle in Bay 2 before unloading" end
 car:setPosition(a.home)
 car:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 remove(S)
 j.trailer093=nil
 return true,"Unloaded in Bay 2. The carrier is heading out."
end
function M.unload(S,j)
 return release(S,scenetree.findObjectById(S.bayCar),j)
end
function M.position(S,car,p,q)
 if p then remove(S);return begin(S,p,q) end
 local a=S.towIn093
 if not a then return end
 if not car or not S.job or a.ticket~=S.job.ticket then remove(S);return end
 local j=S.data.business.service600.job
 if not j or j.n~=a.ticket then remove(S);return end
 S.job.onDeck093=true
 -- Spawn finding may move either object to a free spot. Place the wheel
 -- centre once, then let the suspension settle. Never fight the physics.
 if a.seated then return end
 local v=trailer(a)
 local deck=v and top(v)
 a.age=a.age+1
 if deck and car:getWheelCount()==4 then
  local wheel=vec3(0,0,0)
  for i=0,3 do
   local n=car:getWheelAxisNodes(i)
   wheel=wheel+(car:getNodePosition(n[1])+car:getNodePosition(n[2]))*.125
  end
  car:setPosition(deck-wheel+vec3(0,0,.42))
  a.seated=true
 elseif not v or a.age>=16 then release(S,car,j) end
end
return M
