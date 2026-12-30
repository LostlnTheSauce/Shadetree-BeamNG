-- West Coast, USA. The workshop retains the only writable project while off-site.
local M={}
local z=vec3(0,0,1)
local rot=quatFromDir(vec3(0,1,0),z)
local sites={
 {name="Alder Motor Works",x=-209.85,y=-28.45,h=120.9,tip="Two blue doors at the commercial warehouse behind Alder. Use the right lane."},
 {name="Spearleaf U-Pull",x=379,y=1656,h=75,tip="Read the donor history. Turn the V8 by the red booth. E examines a part. Scroll on bolts. G sets down a find. Pay at the truck or booth. Aim at a windshield for the title."},
 {name="Harbour parking",x=389,y=1710,h=75},
 {name="Jerry's yard",x=-82,y=-15,h=120},
 {name="Jefferson Motors",x=-392,y=169,h=101},
 {name="Belasco Auto",x=-697,y=799,h=75},
 {name="Rich's lot",x=-812,y=914,h=75},
 {name="Alder dragway",x=-201,y=-204,h=119,tip="Stop before either staging beam to choose Free pass or Race Wes."},
 {name="Bore & Stroke",x=-573,y=159,h=101,tip="The red sign beside Alder Auto Parts. Book machining on the laptop. Pick up completed work here to save the 45-minute trip."},
 {name="Alder Auto Parts",x=-569.5,y=162.4,h=100.55,tip="Bring your car or the shop pickup for reserved parcels beside the blue counter. E takes a box, then E loads it in your trunk or the shop pickup. Counter samples ship straight home."}
}
-- Public IDs are also the phone's saved order. Keep seller slots 4..8 stable.
local destinations={[0]=1,2,9,8,3,4,5,6,7,10}
local function west() return getCurrentLevelIdentifier():lower()=="west_coast_usa" end
local function ground(p)
 local a=p+z*2.6
 local len=castRayStatic(a,-z,7)
 return len<6.95 and a-z*len or p
end
local function point(i)
 local a=sites[i]
 return ground(vec3(a.x,a.y,a.h))
end
local function at(s,x,y,h) return s.centre+s.rot*vec3(x,y,h or 0) end
local function live(k)
 local v=k and scenetree.findObjectById(k.id)
 return v and v:getJBeamFilename()=="barstow" and v:getName()==k.name and v or nil
end
-- A trailer collection is a reservation. No debit and no garage copy until
-- the actual car has arrived. A session exit before handoff costs nothing.
local pickup069
-- Isolated read-only demo. The flexbodies and fuel, ignition, wear and
-- exhaust packets all use the assembly that makeCar will put in My cars.
-- Never switch the player's active engine, bank account or save cursor.
local fluid080=extensions and require("stgFluid057") or dofile("mod/lua/common/stgFluid057.lua")
local function closeGauge(t)
 if t.gauge080 and guihooks then guihooks.trigger("ShadetreeFluid130",{}) end
 t.gauge080,t.stick080=nil,nil
end
-- Mechanical dial tests are local to this stopped seller. We move the
-- Barstow clutch against its slack with the transmission still in neutral.
local function putAway080(t,v)
 if t.meter080 and t.meter080.k==3 and v then
  v:queueLuaCommand("input.event('clutch',0,1)")
 end
 t.meter080=nil
end
local function adjust080(m,dir)
 m.time=8
 if m.k==4 then
  m.index=(m.index+dir+1)%3-1
  m.target=m.contact-(m.index==0 and 0 or m.edge)
 else
  -- Before the release fork loads up, a light push takes up all the slack.
  -- Beyond the contact point extra force produces much smaller movement.
  m.index=math.max(-1,math.min(3,m.index+dir))
  m.target=m.index==-1 and 0 or math.min(30,m.contact+1.6*m.index)
 end
end
local function stop080(t,v)
 putAway080(t,v)
 if t.run080 and v then
  v:queueLuaCommand("input.event('throttle',0,1);electrics.setIgnitionLevel(0)")
 end
 t.run080=nil
end
local function retire080(t,v)
 stop080(t,v)
 closeGauge(t)
 for k,id in pairs(t.props080 or {}) do
  local o=scenetree.findObjectById(id)
  if o and o:getName()=="STG_sale080_"..t.id.."_"..k then o:delete() end
 end
 t.props080=nil
end
local function props080(t,v,q,atCar)
 local spare=t.offer080.missing
 local shown={}
 local function put(key,pos,rotation,scale)
  local id=t.props080[key]
  local o=id and scenetree.findObjectById(id)
  if not o then
   o=createObject("TSStatic")
   o:setField("shapeName",0,"art/shapes/shadetree_grant/stg_"..key..".dae")
   o:setField("collisionType",0,"None")
   o:setField("decalType",0,"None")
   o:registerObject("STG_sale080_"..t.id.."_"..key)
   scenetree.MissionGroup:addObject(o)
   t.props080[key]=o:getID()
  end
  local r=rotation or q
  o:setPosRot(pos.x,pos.y,pos.z,r.x,r.y,r.z,r.w)
  if scale then
   t.scales080=t.scales080 or {}
   if t.scales080[key]~=scale then
    o:setScale(vec3(scale,scale,scale))
    t.scales080[key]=scale
   end
  end
  if not t.shown080 or not t.shown080[key] then
   if o.setHidden then o:setHidden(false) end
  end
  shown[key]=true
 end
 if atCar then
  local meter=t.meter080
  if meter and core_camera.getQuat and core_camera.getFovDeg then
   local cam=core_camera.getQuat()
   local scale=1.42*math.tan(math.rad(math.max(20,math.min(100,core_camera.getFovDeg())))*.5)/.52
   local pos=core_camera.getPosition()+cam*vec3(-.113*scale,.31,.019*scale)
   local view=quatFromDir(pos-core_camera.getPosition(),cam*vec3(0,0,1))
   local clutch=meter.k==3
   local ang=math.rad(132)*(2*meter.value/(clutch and 30 or 12)-1)
   local needle=quatFromDir(view*vec3(0,1,0),view*vec3(math.sin(ang),0,math.cos(ang)))
   local pin=clutch and (30-meter.value)*.001 or meter.value*.0254/32
   put(clutch and "salePedal080" or "saleTread080",pos,view,scale)
   put("saleNeedle080",pos,needle,scale)
   put("salePin080",pos+view*vec3(0,0,-pin*scale),view,scale)
   if not clutch then
    local section=pos+view*vec3(-.024*meter.index*scale,0,0)
    put("saleBlocks080",section,view,scale)
    put("saleGrooves080",section+view*vec3(0,0,-pin*scale),view,scale)
   end
  end
  local origin=v:getPosition()
  if t.hood069 and t.nodes080.airb then
   local mount=origin+v:getNodePosition(t.nodes080.airb)-z*.13
   t.dip080=mount+q*vec3(-.391,.331,-.051+(t.stick080 and .102 or 0))
   t.water080=spare~="radiator" and mount+q*vec3(.202,.65,-.080) or nil
   t.throttle080=mount+q*vec3(0,0,.095)
   put("m4tube130",mount)
   put("m4ring130",t.dip080)
   if t.water080 then put("m4waterCap130",t.water080) end
  end
  if spare and t.trunk080 and t.nodes080.tb4 then
   local floor=origin+v:getNodePosition(t.nodes080.tb4)+q*vec3(0,.51,-.045)
   put("saleBlanket080",floor)
   floor=floor+q*vec3(0,0,.012)
   if spare=="radiator" then
    put("m4battery1",floor+q*vec3(-.43,0,.157))
    put("m4radiator1",floor+q*vec3(.09,0,.044),quatFromEuler(math.pi*.5,0,0)*q)
   else
    put("carb",floor+q*vec3(-.03,0,.01))
    put("base",floor+q*vec3(.345,0,.025))
    put("filter",floor+q*vec3(.345,0,.04))
    put("lid",floor+q*vec3(.345,0,.097))
    if spare=="intake" then put("iron",floor+q*vec3(-.34,0,.012)) end
   end
  end
 end
 for k,id in pairs(t.props080) do
  if not shown[k] and (not t.shown080 or t.shown080[k]) then
   local o=scenetree.findObjectById(id)
   if o and o.setHidden then o:setHidden(true) end
  end
 end
 t.shown080=shown
end
local function prepare080(t,v)
 local I=shadetree_installed
 if not I or not I.ready(v) then return false end
 local engine=t.car080.engine
 I.apply(v,engine,false)
 local info=core_vehicle_manager.getVehicleData(t.id)
 t.nodes080={}
 for id,node in pairs(info.vdata.nodes or {}) do
  if node.name=="airb" or node.name=="tb4" or node.name=="t6" then t.nodes080[node.name]=node.cid or id end
 end
 local b,top=engine.bottom,engine.top
 local fault,blocked=shadetree_assembly.fault(engine)
 local health=shadetree_health
 local first=shadetree_firstfire270 and shadetree_firstfire270.packet(engine,shadetree_dyno.spec(engine).cr) or "nil"
 local smoke=health.symptoms(engine)
 -- Only numbers and serialized packets cross the VM boundary.
 if not shadetree_workshop.plain111(blocked,health.pack(engine),shadetree_systems.packet(engine),first) then return false end
 v:queueLuaCommand(string.format([[
   if not stgCarb then extensions.load("stgCarb") end
   stgCarb.set(%d,%s,%d,%d,%d,%.3f,%.3f,%.3f,%d,%s,%s,nil,nil,nil,nil,%s)
   if not stgSmoke then extensions.load("stgSmoke") end
   stgSmoke.set(%.3f,%.3f,%.3f,%.3f,%.3f,%d,%.3f,%.3f)
  ]],fault,tostring(blocked),top.cam,top.offset,engine.serial,b.oil,b.coolant,b.wear,
    shadetree_dyno.risk(engine),health.pack(engine),shadetree_systems.packet(engine),first,
    smoke.blue,smoke.white,smoke.black,smoke.steam,smoke.blowby,smoke.loose or 0,smoke.drip or 0,b.coolant))
 t.props080={}
 return true
end
local function drop(k)
 if k and k.reserved094 and not k.retire094 and live(k) then return false end
 if pickup069 and k and k.id==pickup069.id and live(k) then return false end
 local v=live(k)
 if not v then if k and k.car080 then retire080(k) end;return true end
 if be:getPlayerVehicleID(0)==k.id or v:getVelocity():length()>.4 then return false end
 if k and k.car080 then retire080(k,v) end
 v:delete()
 return true
end
local cars,route,focus,viewed={},nil,nil,nil
local road,waypoint,active
-- Seller telemetry is restricted to this one vehicle. Never forward its
-- health/wear reports to the player's writable record.
function M.sellerVitals080(id,serial,rpm,psi,oilTemp,coolantTemp)
 local t=cars[5]
 if not t or not t.run080 or t.id~=id or not t.car080 or t.car080.engine.serial~=serial then return end
 local run=t.run080
 run.rpm,run.psi=rpm,psi
 run.max=math.max(run.max or 0,rpm)
 local e=t.car080.engine
 if shadetree_audio700 then shadetree_audio700.motor(id,e,rpm,psi,oilTemp,coolantTemp) end
 if rpm<485 then return end
 local w=e.health.damage
 local knock=math.max(w[75],w[76],unpack(w,25,32))
 local tick=math.max(w[73],shadetree_health.pushLoss530(e)*100,unpack(w,65,72))
 local sound=knock>=55 and "rod" or tick>=53 and "tick"
 if sound and (run.next or 0)<=run.elapsed and Engine and Engine.Audio then
  local dist=(core_camera.getPosition()-run.centre):length()
  local pitch=math.min(1.6,math.max(.7,rpm/860))
  pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..sound..".wav",
   {pitch=pitch,volume=.24/(1+.38*dist*dist)})
  run.next=run.elapsed+.46/pitch
 end
end
local function updateSeller080(t,dt,eye)
 local v=live(t)
 if not v then retire080(t);return end
 if not t.car080 or t.offer080.bare then return end
 if not t.props080 then
  t.delay=(t.delay or 0)-dt
  if t.delay>0 then return end
  if not prepare080(t,v) then t.delay=.25;return end
 end
 local distance=(eye-v:getPosition()):length()
 local ok=not pickup069 and gameplay_walk.isWalking() and v:getVelocity():length()<.45
 local meter=t.meter080
 if meter then
  meter.time=meter.time-dt
  if not ok or distance>4.7 or meter.time<=0 then putAway080(t,v)
  else
   local rate=meter.k==3 and 38 or 20
   local change=math.max(-dt*rate,math.min(dt*rate,meter.target-meter.value))
   if change~=0 then
    meter.value=meter.value+change
    if meter.k==3 and (meter.value==meter.target or math.abs(meter.value-(meter.sent or -10))>1.5) then
     v:queueLuaCommand(string.format("input.event('clutch',%.4f,1)",meter.value/134))
     meter.sent=meter.value
    end
   end
  end
 end
 if t.gauge080 then
  t.gauge080=t.gauge080-dt
  if t.gauge080<=0 or distance>5 or not ok then closeGauge(t) end
 end
 local run=t.run080
 if run then
  run.elapsed=run.elapsed+dt
  if not ok or distance>11 or run.elapsed>70 then stop080(t,v)
  elseif run.start and (run.elapsed>=3.75 or (run.rpm or 0)>=580) then
   v:queueLuaCommand("electrics.setIgnitionLevel(2)")
   run.start=nil
  elseif not run.start and run.elapsed>4.35 and (run.rpm or 0)<400 then stop080(t,v)
  elseif run.gas and run.elapsed>=run.gas then
   v:queueLuaCommand("input.event('throttle',0,1)")
   run.gas=nil
  end
 end
 local close=ok and distance<6 and (t.hood069 or t.trunk080 or t.meter080~=nil)
 if close or t.close080 then props080(t,v,quatFromDir(v:getDirectionVector(),z),close) end
 t.close080=close
end
function M.reading080()
 local t=cars[5]
 if not t or not t.car080 then return end
 local r=t.run080 or {}
 return {rpm=r.rpm,peak=r.max,psi=r.psi,id=t.id,serial=t.car080.engine.serial,
  dial=t.meter080 and t.meter080.value,zone=t.meter080 and t.meter080.index,
  dip=t.dip080,water=t.water080,throttle=t.throttle080,ready=t.props080~=nil}
end
local function clear()
 for i,t in pairs(cars) do if drop(t) then cars[i]=nil end end
 if road then
  for k,id in pairs(road.objects) do
   local v=scenetree.findObjectById(id)
   if v and v:getName()=="STG_road_"..k then v:delete() end
  end
 end
 focus,road=nil,nil
end
function M.setRoute(index,home)
 local id=destinations[index]
 if not id or not west() then return end
 local seller=id>=3 and id<=7 and id-2 or nil
 if pickup069 and seller and seller~=pickup069.n then return end
 if seller~=viewed and cars[5] and drop(cars[5]) then cars[5]=nil end
 viewed,route=seller,id
 waypoint=id==1 and (home or M.home()) or point(id)
 -- Stop beside the booth, not inside the display or a donor.
 return waypoint+(id==2 and vec3(-9,6,0) or id==10 and vec3(1,-4,0) or id==9 and vec3(0,-4,0) or seller and vec3(4,0,0) or vec3(0,0,0))
end
function M.gps(index)
 if not core_groundMarkers or not core_groundMarkers.setPath then return false,"GPS unavailable" end
 local p=M.setRoute(index,index==0 and active and active.centre)
 if not p then return false,"Choose a West Coast destination" end
 core_groundMarkers.setPath(p)
 return true,"GPS   /   "..sites[route].name
end
local function spawnCar(i,p,bare,donor,resume)
 if live(cars[i]) then return end
 local pc=jsonReadFile("vehicles/barstow/353m.pc")
 
 if not pc or not pc.parts then return end
 if i==5 and not bare then pc.parts.barstow_mod="stg400_installed" end
 if bare then
  for _,part in ipairs({"hood","bumper_F","bumper_R","grille","door_L","door_R","engine","trunk"}) do pc.parts["barstow_"..part]="" end
 end
 if donor and donor.title094 then
  shadetree_salvage700.config094(pc.parts,donor.title094)
 elseif donor then
  for _,key in ipairs(donor.missing) do
   if key=="hood" or key=="bumper_F" or key=="grille" or key=="spoiler" or key=="seat_FL" then pc.parts["barstow_"..key]="" end
  end
 end
 local name="STG700_Lot"..i
 local v=core_vehicles.spawnNewVehicle("barstow",{config=pc,pos=p+z*.15,rot=resume or rot,vehicleName=name,autoEnterVehicle=false,cling=not resume})
 if not v then return end
 cars[i]={name=name,id=v:getID(),delay=.65,donor=donor,seller=i==5 and viewed or nil}
 v:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1)")
 local colors={{.35,.12,.08},{.09,.28,.24},{.61,.45,.14},{.22,.23,.25},{.16,.32,.48}}
 local c=donor and ({{.22,.29,.38},{.38,.115,.055},{.105,.24,.19},{.52,.41,.18},{.35,.36,.34},{.19,.23,.28},{.22,.35,.41},{.33,.19,.09},{.16,.15,.14}})[donor.paint] or colors[i]
 v.color=ColorF(c[1],c[2],c[3],1):asLinear4F()
 local a=donor and donor.title094
 if a then
  cars[i].vin094=a.vin
  v:queueLuaCommand("if controller.mainController and controller.mainController.setStarter then controller.mainController.setStarter(false) end; if powertrain then local e=powertrain.getDevice('mainEngine'); if e and e.disable then e:disable() end end")
  local hold=a.reserved and shadetree_salvage700.hold094((road or active or {}).data)
  if hold and hold.blocks and shadetree_crash410 then
   shadetree_crash410.restore420(v,{vehicle600={damage420=hold.blocks}})
  elseif a.impact then
   v:queueLuaCommand("require('shadetreeDamage420').donor094("..string.format("%q",a.impact)..")")
  end
 end
end
local function collection094(d)
 local Y=shadetree_salvage700
 local h=Y and Y.hold094 and Y.hold094(d)
 local t=h and cars[h.row]
 if t and t.vin094==h.vin and live(t) then return t,h end
end
function M.reserved069(d,i)
 return not i and collection094(d)~=nil or pickup069 and (not i or pickup069.n==i) and live(cars[5])~=nil
end
function M.target069(d)
 local yard=collection094(d)
 if yard then return yard.id end
 local t=pickup069
 if not t then return end
 local car=live(cars[5])
 local b=d and d.business
 if not car or car:getID()~=t.id or not b or b.seed~=t.owner or b.careerSlot~=t.slot then return end
 local m=b.motor600
 if not m or m.seed~=t.seed or m.deals[t.n].sold then return end
 return t.id
end
local function seller(d,i)
 local rows=shadetree_ownership600.rows(d,1)
 return rows[i*2],rows[i*2+1]
end
-- Selected hardware stays in the car frame. The native Barstow reference
-- node is offset from its centre line. Align to that node when available.
local function frame(s,v,t)
 local q=quatFromDir(v:getDirectionVector(),z)
 local p=vec3(v:getPosition())
 if not t.ref400 and v.getNodePosition then
  local data=core_vehicle_manager.getVehicleData(v:getID())
  for id,node in pairs(data and data.vdata and data.vdata.nodes or {}) do
   if node.name=="b3r" then t.ref400=node.cid or id;break end
  end
 end
 if t.ref400 then p=p+v:getNodePosition(t.ref400)+q*vec3(-.31,.10,0) end
 p.z=s.yard700 and s.yard700.z or point(2).z
 return p,q
end
local function remaining(a)
 local n=0
 if a.fasteners then
  for j=1,a.fasteners[2] do if not a.turns or a.turns[j]>0 then n=n+1 end end
 end
 return n
end
local function fasteners(a,p,q)
 local result={}
 if not a.fasteners then return result end
 local count=a.fasteners[2]
 for j=1,count do
  local angle=math.pi*2*(j-1)/5
  local dx,dy=j%2==1 and -.09 or .09,j<=2 and -.082 or .082
  local o
  if a.key=="hood" then o=vec3(j==1 and -.56 or .56,-1.115,.087)
  elseif a.key=="bumper_F" then o=vec3(j==1 and -.493 or .493,-.058,-.116)
  elseif a.key=="grille" then o=vec3((j==1 and -.66 or .66)-a.x,-.078,.11)
  elseif a.key=="seat_FL" then o=vec3(j==1 and -.22 or .21,-.061,-.528)
  elseif count==5 then o=vec3(a.x<0 and -.085 or .085,.071*math.sin(angle),.071*math.cos(angle))
  elseif a.lot=="headers" or a.lot=="gearbox" or a.lot=="shaft" then o=vec3(0,dx,0)
  elseif count==4 then o=vec3(dx,dy,a.key=="carb" and -.095 or 0)
  else o=vec3(count==1 and 0 or dx,0,.012) end
  result[j]=p+q*o
 end
 return result
end
local function activePart(s,i,t)
 local focus=s.focus400
 if not focus or focus.row~=i then return end
 for _,a in ipairs(t.parts or {}) do
  if a.key==focus.key and not a.removed and not a.requires and a.inspected then return a end
 end
end
-- The native Barstow stays on its own suspension. Derive the checks from
-- its live local axes, including after it rolls off a tilt deck.
local sites069={{1,0,1.76,.83,.71},{2,0,.65,1.14,.53},{3,.84,-.31,.82,.39},{3,-.84,-.31,.82,.39},
 {5,.84,.28,.91,.38},{5,-.84,.28,.91,.38},
 {4,.83,1.38,.36,.4},{4,-.83,1.38,.36,.4},{4,.83,-1.42,.36,.4},{4,-.83,-1.42,.36,.4},
 {9,0,-1.96,.82,.92}}
local function nearSeller(s,v,t,eye,f)
 local p,q=frame(s,v,t)
 -- Determine floor at the parked car, independent of the player's home map pin.
 p.z=ground(v:getPosition()+q*vec3(1.15,0,0)).z
 local best,dist
 if t.hood069 and not pickup069 then
  local function component(k,centre,r)
   if not centre then return end
   local ray=centre-eye
   local depth=ray:dot(f)
   local miss=(ray-f*depth):length()/r
   if depth>0 and depth<2.35 and miss<1 and (not dist or miss+depth*.11<dist) then best,dist=k,miss+depth*.11 end
  end
  component(6,t.dip080,.101)
  component(7,t.water080,.112)
  component(8,t.throttle080,.203)
  if best then return best end
 end
 for _,r in ipairs(sites069) do
  local ray=p+q*vec3(r[2],r[3],r[4])-eye
  local depth=ray:dot(f)
  local err=(ray-f*depth):length()/r[5]
  if depth>0 and depth<3.15 and err<1 and (not dist or err+depth*.13<dist) then best,dist=r[1],err+depth*.13 end
 end
 return best
end
local function ready069(v)
 return v:getVelocity():length()<.35 and not shadetree_tow700.busy410()
end
local function atHome069(v)
 return (v:getPosition()-pickup069.home):length()<36
end
local function deal069(s,t,k,act,delta)
 local O=shadetree_ownership600
 local d=s.data
 local v=live(t)
 if not v or not k then return end
 local a=O.listing069(d,t.seller)
 if not a or a.seed~=t.seed069 then return false,"Listing expired" end
 local function decide(label,fn)
  if not act then return a.title,"E   "..label end
  return fn()
 end
 if pickup069 then
  if not ready069(v) then
   if act then return false,"Stop the car and free the trailer first" end
   return a.title,"Unload the car and stow the winch"
  end
  local short=d.business.economy and d.business.cash<pickup069.price
  local full=not O.space080(d)
  if atHome069(v) and not (k==9 and (short or full)) then
   if short or full then
    local why=full and "Lot full" or "Short on cash"
    return decide(why.."   /   Cancel at the trunk",function() return false,"Press E at the trunk to cancel without payment" end)
   end
   return decide("Finish collection   /   $"..pickup069.price,function()
    local ok,msg=O.visit069(d,t.seller,a.seed,"collect",pickup069.price)
    if ok then pickup069=nil end
    return ok,msg
   end)
  end
  if k==9 then
   return decide("Cancel collection   /   no charge",function() pickup069=nil;viewed=nil;return true,"Collection cancelled. No charge." end)
  end
  if act then return false,"Unload by the shop doors. Press E on the car to settle up." end
  return "ON APPROVAL   /   $"..pickup069.price,"Winch onto deck   /   Pay on arrival at the shop"
 end
 if k==5 and collection094(d) then return decide("Finish your U-Pull collection first",function() return false,"There is already a car on approval" end) end
 if k~=5 and act then t.confirm069=nil end
 if act and t.meter080 and k~=t.meter080.k then putAway080(t,v) end
 local run=t.run080
 local engine=t.car080 and t.car080.engine
 if not a.bare and (not engine or not t.props080) then
  return decide("Waiting for the 353",function() return false,"The seller is getting the car ready." end)
 end
 if not ready069(v) then return decide("Park first",function() return false,"Stop and free the trailer" end) end
 local function observe(n,msg)
  t.confirm069,t.bid080=nil,nil
  local ok,why=O.visit069(d,t.seller,a.seed,n)
  return ok,ok and msg or why
 end
 if k==1 then
  if a.bare then return decide("Look over mounts and rails",function() return observe(1,"Bare rails   /   Bare 353 and kit included") end) end
  if t.hood069 then
   return decide("Close hood",function()
    closeGauge(t)
    v:queueLuaCommand("if stgCarb then stgCarb.closeHood230() end")
    t.hood069=nil
    return true,"Hood lowered"
   end)
  end
  return decide("Lift hood",function()
   v:queueLuaCommand([[if not stgCarb then extensions.load('stgCarb') end
    for _,name in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
     local latch=controller.getControllerSafe(name)
     if latch and latch.detachGroup then latch.detachGroup() end
    end
    if stgCarb and stgCarb.popHood1000 then stgCarb.popHood1000() end]])
   t.hood069=true
   if a.missing then return observe(1,"Loose parts included   /   Check the trunk") end
   return true,"Yellow dipstick at the fan end   /   Key by windshield"
  end)
 end
 if k==6 or k==7 then
  local oil=k==6
  return decide(oil and (t.stick080 and "Seat dipstick" or "Pull dipstick") or "Check coolant",function()
   if run then return false,"Switch off at the windshield first" end
   if oil and t.stick080 then closeGauge(t);return true,"Dipstick seated" end
   closeGauge(t)
   local st=fluid080.sync(engine)
   t.gauge080,t.stick080=6,oil
   local kind=oil and "oil" or "coolant"
   if guihooks then
    guihooks.trigger("ShadetreeFluid130",{kind=kind,mode=oil and "dipstick" or "coolantFill",
      value=engine.bottom[kind],look=oil and fluid080.look(st) or {sheen=st.k}})
   end
   return observe(1,oil and "Check the mark and the film on the blade" or "Check the level and the surface")
  end)
 end
 if k==8 then
  return decide(run and "Blip throttle" or "Look over intake",function()
   if run then
    if run.start or run.gas then return false,"Let it settle" end
    v:queueLuaCommand("input.event('throttle',.22,1)")
    run.gas=run.elapsed+.34
    return true,"Listen as the revs fall"
   end
   if a.missing then return observe(1,"Check the trunk before pricing the parts") end
   return true,"Key by windshield   /   Return here to blip the throttle"
  end)
 end
 if k==2 then
  if a.bare or a.missing then
   return decide("Ask about starting",function() return observe(1,a.seller.."   /   It came here on a trailer. Look under the hood.") end)
  end
  return decide(run and "Switch off" or "Try the key",function()
   if run then stop080(t,v);return true,"Ignition off" end
   closeGauge(t)
   t.run080={elapsed=0,start=true,centre=v:getPosition()}
   v:queueLuaCommand("input.event('parkingbrake',1,1);controller.mainController.shiftToGearIndex(0);electrics.setIgnitionLevel(3)")
   return observe(2,"Listen at the motor and watch the exhaust")
  end)
 end
 if k==3 or k==4 then
  local pedal=k==3
  if a.bare then
   return decide(pedal and "Look in pedal box" or "Check transport wheels",function()
    return observe(k,pedal and "Empty pedal box" or "Transport wheels stay here")
   end)
  end
  local m=t.meter080
  if m and m.k==k then
   if act and delta~=0 then
    adjust080(m,delta>0 and 1 or -1)
    return true
   end
   local site=pedal and (m.index<0 and "At rest" or m.index>0 and "Spring loaded" or "First resistance") or
    (m.index<0 and "Inner groove" or m.index>0 and "Outer groove" or "Centre groove")
   if not act then
    return site.."   /   "..(pedal and "mm" or "32nds"),"E   Stow   /   Scroll   "..(pedal and "Press or release" or "Move probe")
   end
   putAway080(t,v)
   return true,"Gauge stowed"
  end
  return decide(pedal and "Check clutch pedal play" or "Check tread depth",function()
   closeGauge(t)
   local c=t.car080.car500
   local free,depth,edge=O.readings080(c.clutchWear,c.wear[1])
   local target=pedal and free or depth
   t.meter080={k=k,value=0,contact=target,target=target,index=0,time=8,edge=edge}
   return observe(k,pedal and "Free travel in mm   /   Scroll   Press or release" or "Depth in 32nds   /   Scroll   Compare shoulders")
  end)
 end
 if k==9 then
  if a.bare then return decide("Check rear rails",function() return observe(1,"Shell only   /   Transport wheels removed on arrival") end) end
  return decide(t.trunk080 and "Close trunk" or "Open trunk",function()
   v:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.toggleGroup then c.toggleGroup() end")
   t.trunk080=not t.trunk080
   if t.trunk080 and a.missing then return observe(1,"Loose parts go to your bench and shelves") end
   return true,t.trunk080 and "Talk price at either side mirror" or "Trunk closed"
  end)
 end
 if a.step==1 then
  local cash=t.bid080 or a.opening080
  cash=math.max(5,math.min(a.price,cash))
  if act and delta~=0 then
   t.bid080=math.max(5,math.min(a.price,cash+(delta>0 and a.step080 or -a.step080)))
   return true,"Offer $"..t.bid080.."   /   E   Make offer"
  end
  if not act then
   return a.seller.."   /   "..a.point080.."   /   one offer","E   Offer $"..cash.."   /   Scroll   $"..a.step080.."   /   Asking $"..a.price
  end
  return decide("Make offer",function()
   local ok,msg=O.visit069(d,t.seller,a.seed,"bid",cash)
   return ok,msg
  end)
 end
 local haul=shadetree_tow700.haulAt(v:getPosition())
 local price=a.ask+(haul and 0 or a.transport)
 local key=price..(haul and "deck" or "delivery")
 local label=haul and "Trailer   /   Hold until exit" or a.transport>0 and "$"..a.ask.." + $"..a.transport.." tow" or "Buy and send home"
 if a.counter080 and not act then return a.seller.."   /   final price","E   "..(t.confirm069==key and "Confirm   /   " or "")..label.."   /   $"..price end
 return decide((t.confirm069==key and "Confirm   /   " or "")..label.."   /   $"..price,function()
  if t.confirm069~=key then t.confirm069=key;return true,"Press E again   /   "..label.."   /   $"..price end
  t.confirm069=nil
  if not ready069(v) then return false,"Park and clear the trailer first" end
  local ok,msg=O.visit069(d,t.seller,a.seed,haul and "reserve" or "buy",price)
  if not ok then return false,msg end
  stop080(t,v);closeGauge(t)
  if t.trunk080 then
   t.trunk080=nil
   v:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.toggleGroup then c.toggleGroup() end")
  end
  if not haul then return true,msg end
  local b=d.business
  if t.hood069 and v.queueLuaCommand then
   v:queueLuaCommand("if stgCarb then stgCarb.closeHood230() end")
   t.hood069=nil
  end
  pickup069={id=t.id,owner=b.seed,slot=b.careerSlot,n=t.seller,seed=a.seed,price=price,home=active and active.centre or M.home()}
  M.gps(0)
  return true,"Pay at home after unloading. Exiting cancels the hold at no charge."
 end)
end
-- A weathered engine and a hand crank on a rolling cradle, outside the
-- booth trigger. Coordinates here and in render400 share the same origin.
local function cart064(s)
 return s.yard700+vec3(-10,3.95,0)
end
local function coreTarget(s,eye,f)
 if not s.core064 or not s.yard700 or s.carry400 or s.parcel510 then return end
 local p=cart064(s)
 if (eye-p):length()>3.25 then return end
 local best,k
 for _,r in ipairs({{"tag",.47,.25,.625,.148},{"bar",0,.47,.45,.237},
  {1,.323,.06,.67,.169},{1,-.323,.06,.67,.138},{2,-.229,-.212,.34,.136},{3,0,0,.94,.25},{"block",0,0,.599,.48}}) do
  local ray=p+rot*vec3(r[2],r[3],r[4])-eye
  local depth=ray:dot(f)
  local err=(ray-f*depth):length()/r[5]+(r[1]=="block" and 1 or 0)
  if depth>0 and depth<2.85 and err<(r[1]=="block" and 2 or 1) and (not best or err<best) then k,best=r[1],err end
 end
 return k
end
local function inspect064(s,k,delta)
 local a=s.core064
 local name=a.name.."   /   $"..a.price
 if k=="bar" then
  if not delta then return name,"Scroll   Turn crank by hand" end
  if a.seized then return false,"Hard stop in both directions" end
  if delta==0 then return true,"Scroll to feel compression" end
  s.angle064=((s.angle064 or 0)+(delta>0 and 1 or -1))%48
  local cyl=({1,8,4,3,6,5,7,2})[math.floor(s.angle064/6)+1]
  local weak=false
  for _,t in ipairs(a.faults) do
   if cyl==t.cyl and (t.key=="rings" or t.key=="bore" or t.key=="exvalve") then weak=true end
  end
  return true,s.angle064%6<2 and (weak and "Little resistance" or "Compression rising") or "Turning freely"
 end
 if k=="block" then
  if not delta then return name,"E   Read lot notes   /   Check the crank or yellow tag" end
  return true,a.clue
 end
 if not delta then
  if k=="tag" then return name,s.approve064 and "E   Confirm $"..a.price.." to rack   /   Scroll to cancel" or "E   Buy for rack   /   Scroll down to pass" end
  return name,"E   "..(a.checked and "Review test" or a.methods[k].."   /   One free test")
 end
 if k=="tag" then
  if delta~=0 and s.approve064 then s.approve064=nil;return true,"Keeping this pallet" end
  if delta<0 then
   if s.pass064~=a.id then s.pass064=a.id;return true,"Scroll down again to decline this motor" end
   k="pass"
  elseif delta>0 then s.pass064=nil;return true,"Keeping this pallet"
  elseif s.approve064~=a.id then s.approve064=a.id;s.pass064=nil;return true,"E again   /   $"..a.price.."   /   Deliver to engine rack"
  else k="buy" end
 elseif delta~=0 then return false,"Scroll over the crank handle" end
 s.approve064,s.pass064=nil,nil
 local ok,msg=shadetree_career500.counter064(s.data,a.id,a.checked and type(k)=="number" and a.checked or k)
 if ok then s.core064=nil end
 return ok,msg
end
local function loose094(s)
 if not s.yard700 then return {} end
 if not s.loose094 then
  local items=shadetree_salvage700.loose094(s.data)
  for _,t in ipairs(items) do
   local b=shadetree_bounds1000[t.model]
   t.center=ground(s.yard700+vec3(t.x,t.y,0))+z*(b and b.h*.5 or .1)
  end
  s.loose094=items
 end
 return s.loose094
end
local function floor094(s,eye,f)
 local distance=castRayStatic(eye,f,2.9)
 if not distance or distance>=2.89 or distance<.35 or f.z>-.15 then return end
 local p=eye+f*distance
 local off=p-s.yard700
 if math.abs(off.x)>29 or math.abs(off.y)>29 or math.abs(p.z-ground(p).z)>.12 then return end
 return math.floor(off.x*100+.5),math.floor(off.y*100+.5)
end
local function aim(s)
 if not gameplay_walk.isWalking() then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local closest,best,match,bolt
 if s.yard700 and (eye-s.yard700):length()<45 then
  local target,score
  for _,t in ipairs(loose094(s)) do
   local ray=t.center-eye
   local depth=ray:dot(f)
   local miss=(ray-f*depth):length()
   if (not s.carry400 or t.tag~=s.carry400.tag) and depth>0 and depth<2.75 and miss<.16 and (not score or miss<score) then
    target,score=t,miss
   end
  end
  if target then return 6,target end
 end
 if s.yard700 and (eye-(s.yard700+vec3(-10,0,1.2))):length()<2.7 then return 0 end
 for i,t in pairs(cars) do
  local v=live(t)
  if v and (eye-v:getPosition()):length()<4.8 then
   if i==5 then
    if viewed and t.seller==viewed or pickup069 then
     local k=nearSeller(s,v,t,eye,f)
     if k then return i,k end
    end
    return
   end
   local points,info,blocked={},{},{}
   local origin,q=frame(s,v,t)
   local h=shadetree_salvage700.hold094(s.data)
   if h and h.vin==t.vin094 then
    local ray=v:getPosition()-eye
    if ray:dot(f)>0 and (ray-f*ray:dot(f)):length()<1.55 then return i,{title094=true} end
    return
   end
   local ray=origin+q*vec3(0,.49,1.14)-eye
   if ray:dot(f)>0 and ray:length()<2.85 and (ray-f*ray:dot(f)):length()<.32 then return i,{title094=true} end
   if not t.parts then t.parts=shadetree_salvage700.points(s.data,i) end
   for _,a in ipairs(t.parts) do
    if not a.removed then
     local dst=a.requires and blocked or points
     dst[a.key]=origin+q*vec3(a.x,a.y,a.z);info[a.key]=a
    end
   end
   local locked=activePart(s,i,t)
   if locked then
    local center=points[locked.key]
    local hit,err
    for n,p in ipairs(fasteners(locked,center,q)) do
     local ray=p-eye
     local depth=ray:dot(f)
     local miss=(ray-f*depth):length()
     if depth>0 and depth<2.65 and miss<.062 and (not err or miss<err) then hit,err=n,miss end
    end
    if hit then return i,locked,hit end
    local ray=center-eye
    if ray:length()<2.65 and ray:dot(f)>0 and (ray-f*ray:dot(f)):length()<.10 then return i,locked end
   end
   local k=shadetree_service.aim(s,eye,f,points,.125)
   local b=shadetree_service.aim(s,eye,f,blocked,.09)
   if b and not k then k=b end
   local dist=k and ((points[k] or blocked[k])-eye):length() or 10+(origin-eye):length()
   local line=origin+z*.69-eye
   local depth=line:dot(f)
   if (k or depth>0 and depth<3.1 and (line-f*depth):length()<1.24) and (not best or dist<best) then
    closest,best,match=i,dist,info[k]
   end
  end
 end
 return closest,match
end
local yardProfile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local function hide(d,i,a)
 local v=live(cars[i]);if not v then return end
 local masks={carb="intake_v8",intake="intake",battery="battery",radiator="radiator",fan="fan",shaft="driveshaft",header_L="exhaust_l",header_R="exhaust_r",gearbox="transmission"}
 local k=a.key
 if k=="hood" then cars[i].open400=true end
 if k=="carb" then cars[i].bare400=true end
 local tok=masks[k] or k:lower()
 local data=core_vehicle_manager.getVehicleData(v:getID())
 for _,m in pairs(data and data.vdata and data.vdata.flexbodies or {}) do
  local n=m.mesh
  if n then
   local name=n:lower()
   local match=name:find(tok,1,true)
   if k=="hood" and name:find("intake_v8",1,true) then match=true end
   if k:match("^wheel_") and (name:find("wheel",1,true) or name:find("tire",1,true) or name:find("hubcap",1,true)) and not name:find("steering",1,true) then
    match=yardProfile.corners[yardProfile.corner(m,data.vdata.nodes)]==k:sub(-2)
   end
   if match then v:setMeshAlpha(0,n,false) end
  end
 end
end
local function visit(s,i)
 if not west() then return false,"Load West Coast USA for in-person visits" end
 if not gameplay_walk.isWalking() then return false,"Step out first" end
 if i<3 or i>7 then
  viewed=nil
  if cars[5] and drop(cars[5]) then cars[5]=nil end
 end
 local p=i==0 and at(s,1.46,2.35) or i==9 and point(9)+vec3(-.8,-1.86,0)
  or i==10 and point(10)+vec3(0,-1.75,0) or point(i)+vec3(i==2 and -9 or -2,i==2 and 2.6 or 1.2,0)
 spawn.safeTeleport(be:getPlayerVehicle(0),p+z*.22)
 route,waypoint=i>0 and i or nil,nil
 return true,i==0 and "Back at the garage" or sites[i].name
end
function M.setup(s)
 if not s.centre then return end
 if road or focus and focus~=s.data then clear() end
 focus=s.data
 local truck,truckRot=at(s,3.6,-10,.17),s.rot
 if s.data.business and s.data.business.careerSlot==10 and shadetree_loft130 and shadetree_loft130.inside(s.centre) then
  truck=shadetree_loft130.pickup400(s.centre,s.rot)
  truckRot=quatFromDir(s.rot*vec3(0,-1,0),z)
 end
 shadetree_tow700.setup(s.data,s.id,truck,at(s,3.6,-19,.2),s.rot,s.centre,truckRot)
 if shadetree_career700.truckOnly(s.data) then
  s.truck700=true
  local truck,msg=shadetree_tow700.truck(s.data)
  if not truck then return msg end
  s.truck700=truck:getID()
  local v=scenetree.findObjectById(s.id)
  if v and gameplay_walk.isWalking() then v:setActive(0);s.inactive700=true end
 end
end
function M.bind(s) active=s end
function M.rows(d,page)
 local rows={}
 local function add(n,a,b,c,l) rows[#rows+1]={name=n,spec=a,tip=b,action=c,lines=l} end
 if page==1 then
  add("Home","Garage shuttle","Travel on foot. Your vehicles stay where you parked them.","Return home")
  for _,i in ipairs({2,8,9,10}) do
   local p=sites[i];add(p.name,"West Coast USA",p.tip,"Set GPS");add("Shuttle to "..p.name,"Passenger trip","Only your character travels.","Visit")
  end
  add("Home garage","Return by road","Set the route back to your workshop.","Set GPS")
 elseif page==2 then
  for i=1,5 do
   local r=seller(d,i)
   if r then
     add(r.name,sites[i+2].name.."   /   "..r.spec,r.tip.." Look around first. Talk price at a side mirror.","Visit on foot",r.lines)
     if r.action=="Sold" then rows[#rows].action=nil;rows[#rows].spec="Sold";rows[#rows].tip="This car has been sold." end
    end
  end
 else
  add("Alder Motor Works","West Coast USA   /   Fixed bay","Relocate your stopped project and yourself to the permanent garage. Unpin any custom garage first.","Move to Alder")
  add("Custom location","All maps   /   Sandbox","Use Ctrl Shift P to pin the open workshop at your current spot. Press it again to unpin.",nil)
 end
 return rows
end
function M.buy(d,i,page)
 local s=active
 if not s or s.data~=d or not s.centre then return false,"Open the garage" end
 -- Setting a waypoint leaves the mechanic and the supported vehicle in place.
 local gpsOnly=(page==1 and i>=2 and i<=10 and i%2==0) or (page==2 and i>=6 and i<=10)
 if not gpsOnly and (s.lifting or s.liftBase or s.under or s.carry) then return false,"Lower the lift and put parts away" end
 if page==1 and i==1 then return visit(s,0) end
 if not west() then return false,"Load West Coast USA first" end
 if page==3 and i==1 and pickup069 then return false,"Finish or cancel collection first" end
 if page==3 and i==1 then s.relocate700=true;return true,"Moving to Alder" end
 if page==1 then
  local index=({[2]=1,[3]=1,[4]=3,[5]=3,[6]=2,[7]=2,[8]=9,[9]=9,[10]=0})[i]
  if not index then return false,"Choose a route" end
  if i%2==1 then return visit(s,destinations[index]) end
  return M.gps(index)
 end
 if page==2 and i>=1 and i<=10 then
  local drive=i>5
  if drive then i=i-5 end
  local r=seller(d,i)
  if not r or r.action=="Sold" then return false,"Already sold" end
  if pickup069 then return false,"Finish the trailer collection first" end
  if not drop(cars[5]) then return false,"Park the seller car and step out first" end
  cars[5]=nil;viewed=i
  if drive then
   return M.gps(i+3)
  end
  return visit(s,i+2)
 end
 return false,"Choose a route"
end
function M.atMill()
 if not (west() and gameplay_walk.isWalking()) then return false end
 return (core_camera.getPosition()-vec3(-573,159,102)):length()<3.25
end
-- E at the counter collects finished work first. Otherwise it opens the book.
function M.booking184(d)
 if not d or not M.atMill() or not shadetree_machine700 or not road or road.data~=d or road.busy or road.carry400 or road.parcel510 then return false end
 local r=shadetree_machine700.rows(d,3)[1]
 return not (r and r.action=="Pick up")
end
function M.west184() return west() end
local function office(s)
 if s.road or s.loft130 or not gameplay_walk.isWalking() then return end
 local p=core_camera.getPosition()
 if shadetree_loft130 then p=p-s.rot*shadetree_loft130.offset(s.centre,"office") end
 if (p-at(s,-10.7,.2,1)):length()>5.2 then return end
 local f=core_camera.getForward()
 -- The radio sits directly above the fridge. Give its face priority.
 local radio=at(s,s.loft130 and shadetree_loft130.roomX(-9.23) or -9.23,2.69,1.29)-p
 local depth=radio:dot(f)
 if depth>.05 and depth<2.2 and (radio-f*depth):length()<.21 then return end
 for _,a in ipairs({{-9.05,2.09,1.0,.28,801,"Calendar   /   K review the week"},{-11.44,2.6,.65,.81,26,"Couch   /   K choose time to rest"},{-9.22,-1.1,1.15,.41,34,"Accounts   /   K check the books"},{-10.08,-1.28,.92,.28,33,"Mail   /   K open letters"},{-11.44,3.31,1.94,.54,3,"Alder   /   K enter a race"},{-9.08,2.21,.56,.185,31,"K   Check the milestone list"}}) do
  local x=s.loft130 and shadetree_loft130.roomX(a[1]) or a[1]
  local r=at(s,x,a[2],a[3])-p
  local depth=r:dot(f)
  if depth>.08 and depth<2.65 and (r-f*depth):length()<a[4] then return a[5],a[6] end
 end
end
-- Six countertop samples on the blue stand, left to right in town290.py.
-- Resolve prices, availability and stock IDs from the same catalog as mail order.
local samples={4,5,2,7,6,3}
-- One parcel per collection, separate from the six counter samples. A held
-- box is only a reference to the paid order until cargo loading commits.
local function counter(s,eye)
 if not s.store or (eye-s.store):length()>18 then return end
 local D=shadetree_delivery170
 local o=D and D.counter510 and D.counter510(s.data)
 if not o then return end
 local p=s.store+rot*vec3(2.56,-.30,D.pallet.h)
 local f=core_camera.getForward()
 local _,height=D.carton141(o)
 local ray=p+z*(height*.5)-eye
 local t=ray:dot(f)
 return o,p,t>.04 and t<2.7 and (ray-f*t):length()<.33
end
local function parcel(s)
 local id=s.parcel510
 if not id then return end
 local o=shadetree_delivery170.order(s.data,id)
 if o and o.hold510 then return o end
 s.parcel510=nil
end
local function drawParcel(s,eye,spawn,move)
 if not s.store then return end
 local walking=gameplay_walk.isWalking()
 if not walking or (eye-s.store):length()>85 then s.parcel510=nil end
 local held=parcel(s)
 local o,p=counter(s,eye)
 local q=rot
 local visible=o or held
 if visible then
  if not s.objects.counterPallet510 then
   spawn("counterPallet510","deliveryPallet170",true)
  end
  local model=shadetree_delivery170.carton141(held or o)
  local key=model=="mailer141" and "counterFlat141" or "counterOrder510"
  if not s.objects[key] then spawn(key,model,true) end
  if s.showParcel510 and s.showParcel510~=key then move(s.showParcel510,s.store-z*20,rot) end
  move("counterPallet510",s.store+rot*vec3(2.56,-.1,0),rot)
  if held then
   q=quatFromDir(core_camera.getForward(),z)
   p=eye+q*vec3(.16,.74,-.40)
  elseif walking and (p-eye):length()<9 and debugDrawer and debugDrawer.drawTextAdvanced then
   debugDrawer:drawTextAdvanced(p+z*.51,"PICKUP   /   ST-"..o.id,ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,210))
  end
  move(key,p,q)
  s.showParcel510=key
 elseif s.showParcel510 then
  move("counterPallet510",s.store-z*20,rot)
  move(s.showParcel510,s.store-z*20,rot)
  s.showParcel510=nil
 end
end
local function room(s,eye)
 if shadetree_tow700 and shadetree_tow700.space390 then return shadetree_tow700.space390(s.data,eye) end
 return false,"Bring your shop pickup"
end
local function display(s,eye)
 if not s.store or (eye-s.store):length()>3.6 or not gameplay_walk.isWalking() then return end
 local f=core_camera.getForward()
 local best,hit
 for i,row in ipairs(samples) do
  local r=s.store+rot*vec3((i-3.5)*.54,-.28,1.05)-eye
  local t=r:dot(f)
  local e=(r-f*t):length()
  if t>.04 and t<2.6 and e<.285 and (not best or best>e) then hit,best=row,e end
 end
 if hit then
  if not s.samples or s.refresh then s.samples=shadetree_systems.rows(s.data);s.refresh=nil end
  return hit,s.samples[hit]
 end
 return 0
end
local function checkout(d,row)
 local item=shadetree_systems.rows(d)[row]
 if not item or not item.price then return false,item and (item.name.."   /   "..(item.location or "Owned")) or "Select a part" end
 -- Never accelerate a pending mail order, including another piece in the cart.
 local seq=d.delivery170 and d.delivery170.seq or 0
 local ok,msg=shadetree_systems.buy(d,row)
 if not ok then return false,msg end
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  if order.id>seq and #order.pieces==1 and order.pieces[1].sku==item.mesh then
   order.at=shadetree_clock600.minutes(d)
   return true,item.name.." loaded   /   Unpack at the pallet between the garage doors"
  end
 end
 return true,msg
end
local function copy(t)
 if type(t)~="table" then return t end
 local r={}
 for k,v in pairs(t) do r[k]=copy(v) end
 return r
end
local function restore(d,before)
 for k in pairs(d) do d[k]=nil end
 for k,v in pairs(before) do d[k]=v end
end
local function gate(d,t)
 if not t then return false,"Bring a part here to pay" end
 local r={name=t.label}
 local seq=d.delivery170 and d.delivery170.seq or 0
 local before=copy(d)
 local ok,msg=shadetree_salvage700.pay400(d,t,false)
 if not ok then return false,msg end
 if shadetree_parts120 and d.bay1000 then
  -- Secondary equipment is now physical. Expose this lot at the home
  -- pallet immediately, while cams/heads/body still use their own racks.
  if not shadetree_parts120.reconcile(d) then restore(d,before);return false,"Make room at the shop first" end
  for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
   if o.id>seq then
    o.at=shadetree_clock600.minutes(d)
    msg=r.name.."   /   Unpack at the home pallet"
   end
  end
 end
 return true,msg
end
local function pickup(d)
 local r=shadetree_machine700.rows(d,3)[1]
 if r and r.action=="Pick up" then return shadetree_machine700.buy(d,1,3) end
 if r and r.action=="Courier return" then return false,"Switch delivery to self-haul on the shop order to collect here" end
 return false,r and r.action~="Up to date" and r.spec or "Book block or head work at this counter first"
end
-- The windshield is the title. Quoting never debits cash. Changing the
-- transport method or stripping one more part invalidates confirmation.
local function title094(s,i,act,delta)
 local Y,T,d,t=shadetree_salvage700,shadetree_tow700,s.data,cars[i]
 local v=live(t)
 if not v then return end
 local a=Y.title094(d,i)
 if not a or a.vin~=t.vin094 or a.sold then return false,"Row has changed" end
 local h=Y.hold094(d)
 local money=d.business and d.business.economy
 local label=a.short.."   /   "..a.miles.." mi   /   "..a.removed.." pulled"
 local function message(msg)
  if act then return false,msg end
  return label,msg
 end
 if pickup069 or h and not a.reserved then return message("Finish your other collection first") end
 local home=M.home()
 local near=(v:getPosition()-home):length()<36
 if not ready069(v) then return message("Stop and unload the deck first") end
 local deck=T.haulAt(v:getPosition())
 local arrived=a.reserved and near and h.arrived
 local mode,cost,verb="recover",a.price+a.freight,"Buy + tow"
 if a.reserved then
  if arrived and not t.cancel094 then mode,cost,verb="collect",a.price,"Sign for project"
  else mode,cost,verb="cancel",0,"Cancel collection" end
 elseif deck and not t.recover094 then mode,cost,verb="reserve",a.price,"Tow yourself" end
 if act and delta~=0 then
  if arrived then
   t.cancel094=not t.cancel094;t.confirm094=nil
   return true,t.cancel094 and "Return to the yard" or "Sign for project"
  end
  if a.reserved or not deck then return false,"Bring a hitched tilt deck to tow it yourself" end
  t.recover094=not t.recover094;t.confirm094=nil
  return true,t.recover094 and "Use yard recovery" or "Use your own trailer"
 end
 local key=a.vin..":"..mode..":"..cost
 local confirmed=t.confirm094==key and t.until094 and t.until094>0
 local price=money and (mode=="recover" and "  $"..a.price.." + $"..a.freight or cost>0 and "  $"..cost or "") or ""
 local hint=arrived and (mode=="cancel" and "Scroll   Keep project" or "Scroll   Cancel")
  or mode=="cancel" and "No charge" or deck and "Scroll   Change tow" or "Nonrunner"
 if mode~="cancel" and shadetree_crash410 and not t.sample094 and not t.damage094 then
  t.sample094=shadetree_crash410.request420(v,function(blocks)
   t.sample094=nil
   if live(t)==v then
    t.damage094=blocks or h and h.blocks or {}
   end
  end)
 end
 if not act then return label,"E   "..(confirmed and "Confirm " or "")..verb..price.."   /   "..hint end
 if not confirmed then
  t.confirm094,t.until094=key,6
  return true,verb..price.."   /   E again to confirm"
 end
 if t.sample094 and mode~="cancel" then return false,"Recording damage. Try again in a moment." end
 local ok,msg=Y.settle094(d,a,mode,t.damage094)
 t.confirm094,t.until094=nil,nil
 if ok then
  s.focus400=nil;s.loose094=nil
  if mode=="reserve" then
   t.reserved094=true
   t.damage094=nil
  else
   t.retire094=true
  end
 end
 return ok,msg
end
function M.action(s,delta)
 if not s or not s.centre or s.tools or s.hand or s.carry or s.grip10 or not gameplay_walk.isWalking() then return end
 local page=office(s)
 if page==801 and delta==0 then
   if shadetree_mode800 and shadetree_mode800.active() then
    shadetree_mode800.phone("events")
    return true,"Shop calendar"
   end
   return true,"Office",26,1
 end
 if page and delta==0 then return true,"Office",page,page==26 and 3 or 1 end
 if not west() then return end
 local eye=core_camera.getPosition()
 local held=parcel(s)
 if held then
  if delta~=0 then return false,"G   Leave at the counter" end
  local ok=room(s,eye)
  if not ok then return false,"Carry it to your trunk or the shop pickup   /   G   Leave at counter" end
  local loaded,msg=shadetree_delivery170.load510(s.data,held.id)
  if loaded then s.parcel510=nil end
  return loaded,msg
 end
 local order,_,target=counter(s,eye)
 if target and delta==0 and not s.carry400 then
  order.hold510=true
  s.parcel510=order.id
  return true,shadetree_delivery170.title(order).."   /   Carry to your trunk or the shop pickup"
 end
 local row=display(s,eye)
 if row and row>0 and delta==0 then s.samples=nil;return checkout(s.data,row) end
 if M.atMill() then
  if s.road then return pickup(s.data) end
  return true,"Bore & Stroke",29
 end
 local target=coreTarget(s,eye,core_camera.getForward())
 if target then return inspect064(s,target,delta) end
 local i,p,n=aim(s)
 local Y=shadetree_salvage700
 if s.carry400 then
  if delta~=0 then return false,"G   Set down" end
  local t=s.carry400
  if i==6 then return false,"G   Set down yours first" end
  local bed=i~=0
  if bed then
   local T=shadetree_tow700
   local room,why
   if T and T.space390 then room,why=T.space390(s.data,core_camera.getPosition()) end
   if not room then return false,why or "Take to the pickup bed or red booth" end
  end
  local ok,msg
  if bed then ok,msg=Y.pay400(s.data,t,true) else ok,msg=gate(s.data,t) end
  if ok then s.bill=nil;s.carry400=nil;s.loose094=nil end
  return ok,msg
 end
 if not i then return end
 if i==6 then
  local t=Y.ticket400(s.data,p.row,p.key)
  if not t or p.tag~=t.tag then s.loose094=nil;return false,"Lot no longer available" end
  t.angle=p.angle
  s.carry400=t;s.focus400=nil
  return true,t.owner.."   /   "..t.clue.."   /   $"..t.price
 end
 if i==0 then
  if s.road or delta==0 then return gate(s.data) end
  return true,"Yard counter",30
 end
 if type(p)=="table" and p.title094 then return title094(s,i,true,delta) end
 if i==5 then
  if delta~=0 and p~=5 and not (cars[5].meter080 and cars[5].meter080.k==p) then return end
  return deal069(s,cars[5],p,true,delta)
 end
 if not p then return false,"Aim at a salvage point" end
 if p.requires then return false,"Blocked by "..p.requires end
 local locked=s.focus400 and s.focus400.row==i and s.focus400.key==p.key
 local pull=p.inspected and locked and delta==0 and remaining(p)==0
 local ok,msg
 if delta~=0 then
  if not locked or not n then return false,"Examine the part, then aim at a fastener" end
  ok,msg=Y.turn400(s.data,i,p.key,n,delta)
  if ok then shadetree_systems.sound("socket",.36) end
 elseif pull then
  ok,msg=Y.pull(s.data,i,p.key)
 elseif locked and remaining(p)>0 then
  return false,remaining(p).." still holding   /   Aim at a bolt and scroll down"
 else
  ok,msg=Y.inspect(s.data,i,p.key)
  if ok then s.focus400={row=i,key=p.key} end
 end
 if ok then
  cars[i].parts=nil
  if pull then
   s.focus400=nil;s.bill=nil
   s.carry400=Y.ticket400(s.data,i,p.key)
   if s.carry400 then
    local side=p.x>0 and 1 or -1
    local x=math.floor(((i-2.5)*4.3+side*1.50)*100+.5)
    Y.place094(s.data,s.carry400,x,math.floor(100*p.y+.5),0)
    s.loose094=nil
   end
   if s.road then s.pendingHide={i,p}
   else hide(s.data,i,p);shadetree_systems.sound("socket",.42) end
  end
 end
 return ok,msg
end
local function render400(s,spawn,move,eye)
 local atHand=s.carry400
 if atHand and (not gameplay_walk.isWalking() or (eye-s.yard700):length()>65 or atHand.week~=s.week700) then
  s.carry400=nil;atHand=nil
 end
 local hidden=s.yard700-z*20
 local shown={}
 local function prop(k,m,p,q)
  if not s.objects[k] then spawn(k,m,true) end
  move(k,p,q)
  shown[k]=true
 end
 if s.core064 then
  local p=cart064(s)
  prop("coreCart064","coreCart064",p,rot)
  prop("coreV8064","donorV8",p+rot*vec3(0,0,.829),rot)
  prop("coreBar064","coreBar064",p+rot*vec3(0,.431,.45),rot*quatFromEuler(0,(s.angle064 or 0)*math.pi/12,0))
 end
 -- A stock Barstow combines the air cleaner and carb in one mesh.
 -- Set it aside when opening the donor and show the removable carb instead.
 for i=1,4 do
  local t=cars[i]
  if t and t.open400 and not t.bare400 then
   local v=live(t)
   if v then
    local origin,q=frame(s,v,t)
    prop("yardCarb400_"..i,"quad",origin+q*vec3(0,1.27,.818),q)
   end
  end
 end
 if (eye-s.yard700):length()<45 then
  for _,t in ipairs(loose094(s)) do
   local ray=t.center-eye
   if (not atHand or t.tag~=atHand.tag) and ray:length()<22 then
    local b=shadetree_bounds1000[t.model]
    local q=quatFromEuler(0,0,t.angle*math.pi/12)
    local p=t.center
    if b then p=p-q*vec3(b.x,b.y,b.z+b.h*.5) end
    local shape=shadetree_salvage700.shape180(t.model,t.wear)
    prop("find094_"..t.row.."_"..t.lot.."_"..shape,shape,p,q)
   end
  end
 end
 if atHand then
  local model=atHand.model
  local b=shadetree_bounds1000 and shadetree_bounds1000[model]
  local f=core_camera.getForward()
  local q=quatFromDir(f,z)
  local pos=eye+q*vec3(.14,.68,-.26)
  q=q*quatFromEuler(0,0,(atHand.angle or 0)*math.pi/12)
  if b then pos=pos-q*vec3(b.x,b.y,b.z+b.h*.5) end
  model=shadetree_salvage700.shape180(model,atHand.wear)
  prop("yardPart400_"..model,model,pos,q)
 elseif s.focus400 then
  local i=s.focus400.row
  local t=cars[i]
  local v=live(t)
  if v and (eye-v:getPosition()):length()<4.8 then
   t.parts=t.parts or shadetree_salvage700.points(s.data,i)
   local a=activePart(s,i,t)
   if a then
    local origin,q=frame(s,v,t)
    local center=origin+q*vec3(a.x,a.y,a.z)
    local wheel=a.fasteners and a.fasteners[2]==5
    local under=a.key=="bumper_F" or a.key=="oilpump" or a.key=="oilpan"
    for j,p in ipairs(fasteners(a,center,q)) do
     local level=a.turns and a.turns[j] or 3
     local r=wheel and q*quatFromEuler(0,a.x<0 and -1.57 or 1.57,0) or under and q*quatFromEuler(0,math.pi,0) or q
     local pos=p+r*vec3(0,0,(3-level)*.004)
     prop("yardBolt400_"..j,"u5lug",pos,r)
     if debugDrawer and level>0 then
      local ray=pos-eye
      if ray:length()>.05 and ray:length()<2.65 then debugDrawer:drawSphere(eye+ray:normalized()*.48,.0022,ColorF(1,.68,.23,1)) end
     end
    end
   end
  else s.focus400=nil end
 end
 for k in pairs(s.draw400 or {}) do if not shown[k] then move(k,hidden,rot) end end
 s.draw400=shown
end
-- One live target per title, even when walking switches to driving. Native
-- trucks and trailers resume parked at the shop. A fully restrained donor
-- resumes there too. An abandoned or unstrapped car stays in its row.
local function update094(s,dt)
 local Y,T=shadetree_salvage700,shadetree_tow700
 local h=Y.hold094(s.data)
 local a,rig
 if h and T.targets390 then a,rig=T.targets390() end
 if h and (h.secured or h.arrived) and not live(cars[h.row]) and a and a.deck and not (a.load and a.load.seated)
    and not T.busy410() and a.trailer:getVelocity():length()<.25 and math.abs(a.deck.slope)<.03 then
  local D=a.deck
  spawnCar(h.row,D.at(.31,-3.14,.46),false,Y.list(s.data)[h.row],D.q)
  local t=cars[h.row]
  if t then t.resume094,t.seat094=5,true end
 end
 for i=1,4 do
  local t=cars[i]
  local v=live(t)
  if t and t.until094 then t.until094=t.until094-dt end
  if t then
   t.reserved094=h and h.vin==t.vin094 or false
   if t.retire094 and t.reserved094 then t.retire094=nil end
   if t.retire094 and drop(t) then cars[i]=nil;t=nil end
  end
  if t and v and t.reserved094 and a and rig and a.car==v then
   if t.resume094 then
    t.resume094=t.resume094-dt
    if t.seat094 and a.deck and a.load then
     -- Native spawning may snap to the asphalt below a dynamic bed.
     -- Align actual wheel centres once, before applying restraints.
     local D,c=a.deck,a.load
     local p=v:getPosition()-D.r*c.x+D.f*(c.y-3.14)+D.u*(.428-c.h)
     v:setClusterPosRelRot(-1,p.x,p.y,p.z,0,0,0,1)
     t.seat094=nil
    elseif a.load and a.load.seated and v:getVelocity():length()<.45 then
     rig.ties={2,2};rig.anchor={x=a.load.x,y=a.load.y}
     t.resume094=nil
    elseif t.resume094<0 then t.resume094=nil end
   end
   if rig.anchor and a.load and a.load.seated then
    h.secured=true
    if (v:getPosition()-M.home()):length()<36 then h.arrived=true end
   elseif h.secured and not t.resume094 and not h.arrived and not T.busy410() then
    h.secured=nil
   end
  end
  if t and t.delay then
   t.delay=t.delay-dt
   if t.delay<=0 then
    t.delay=nil
    for _,part in ipairs(Y.points(s.data,i)) do if part.removed then hide(s.data,i,part) end end
    if t.donor and t.donor.title094 and t.donor.title094.missing094.hood then hide(s.data,i,{key="hood"}) end
   end
  end
 end
 return h
end
local function tick(s,dt,spawn,move)
 if not s or not s.centre then return end
 local page,text=office(s)
 if page then return "OFFICE",text end
 if not west() then return end
 local p=core_camera.getPosition()
 local near=(p-vec3(-573,159,101)):length()
 if near<85 and not s.store then
  s.store=point(10)
  spawn("machineDesk700");move("machineDesk700",point(9),rot)
  spawn("town290");move("town290",s.store,rot)
  local stock=shadetree_systems.rows(s.data)
  for i,row in ipairs(samples) do
   local model=stock[row].mesh
   local a=shadetree_bounds1000[model]
   local id="counter290_"..model
   local base=(i>=2 and i<=5) and 1.042 or .982
   spawn(id,model,true)
   move(id,s.store+rot*vec3((i-3.5)*.54-a.x,-.28-a.y,base-a.z),rot)
  end
 end
 if near<95 or s.showParcel510 then drawParcel(s,p,spawn,move) end
 if not s.yard700 and (p-vec3(379,1656,75)):length()<90 then
  s.yard700=point(2)
  spawn("yard700");move("yard700",s.yard700,rot)
 end
 local y=s.yard700
 local dist=y and (p-y):length() or math.huge
 local hold=update094(s,dt)
 if dist<50 then
  s.queue700=(s.queue700 or 0)-dt
  if s.queue700<=0 then
   s.queue700=1.5
   local rows
   for i=1,4 do if not live(cars[i]) then
    rows=rows or shadetree_salvage700.list(s.data)
    local r=rows[i]
    if r and not r.title094.sold then spawnCar(i,y+vec3((i-2.5)*4.3,0,0),false,r);s.queue700=.6;break end
   end end
  end
  local wk=hold and s.data.business.yard700.week or math.floor(shadetree_clock600.minutes(s.data)/10080)
  if s.week700 and s.week700~=wk then
   s.bill=nil;s.focus400=nil;s.carry400=nil;s.loose094=nil
   for i=1,4 do if drop(cars[i]) then cars[i]=nil end end
  end
  s.week700=wk
 elseif dist>95 then
  for i=1,4 do if cars[i] and drop(cars[i]) then cars[i]=nil end end
 end
 if y and dist<48 and shadetree_career500 and shadetree_career500.core064 then
  local b=s.data.business
  local c=b and b.career500
  if not s.core064 or s.core064.id~=(c and c.pallet320 or 1) or s.core064.checked~=(c and c.check320) then
   local a=shadetree_career500.core064(s.data)
   if not a or a.id~=s.last064 then s.angle064,s.approve064,s.pass064=0,nil,nil end
   s.core064=a;s.last064=a and a.id
  end
 else s.core064=nil end
 if y and (dist<60 or s.carry400 or s.focus400 or s.draw400 and next(s.draw400)) then render400(s,spawn,move,p) end
 if pickup069 and not M.target069(s.data) then pickup069=nil end
 if cars[5] and not pickup069 then
  local a=viewed and shadetree_ownership600.listing069(s.data,viewed)
  if (not a or a.seed~=cars[5].seed069 or viewed~=cars[5].seller or (p-(waypoint or point(viewed+2))):length()>95)
   and drop(cars[5]) then cars[5]=nil end
 end
 if viewed then
  local site=waypoint or point(viewed+2)
  if (p-site):length()<36 and not live(cars[5]) then
   local a=shadetree_ownership600.listing069(s.data,viewed)
   if a then
    local preview=shadetree_ownership600.preview080(s.data,viewed,a.seed)
    if preview then
     if cars[5] then retire080(cars[5]) end
     spawnCar(5,site,a.bare)
     if cars[5] then
      local t=cars[5]
      t.seed069,t.offer080,t.car080=a.seed,a,preview
     end
    end
   end
  end
 end
 if cars[5] then updateSeller080(cars[5],dt,p) end
 if s.tools or s.computer or s.hand or s.carry or s.grip10 or s.busy then return end
 if route and waypoint then
  local d=waypoint-p
  if d:length()>9 then
   debugDrawer:drawTextAdvanced(p+d:normalized()*8+z*.6,sites[route].name.."   /   "..math.floor(d:length()).." m",ColorF(1,.8,.42,1),true,false,ColorI(16,22,24,205))
  end
 end
 if not gameplay_walk.isWalking() then return end
 if s.notice290 then
  s.notice290.time=s.notice290.time-dt
  if s.notice290.time>0 then return s.notice290.title or "WEST COAST",s.notice290.text end
  s.notice290=nil
 end
 local held=parcel(s)
 if held then
  local ok=room(s,p)
  return shadetree_delivery170.title(held),(ok and "E   Load pickup" or "Carry to your trunk or the shop pickup").."   /   G   Leave at counter"
 end
 local order,_,target=counter(s,p)
 if target then return "ALDER AUTO PARTS",shadetree_delivery170.title(order).."   /   E   Pick up box" end
 local row,r=display(s,p)
 if r then
  local price=s.data.business and s.data.business.economy and r.price and ("   $"..r.price) or ""
  return "ALDER AUTO PARTS",r.name..(r.price and ("   /   E   Buy"..price.."   /   Home pallet") or ("   /   "..(r.location or "Owned")))
 end
 if M.atMill() then
  return "BORE & STROKE",s.road and "E   Book or collect machine work" or "E   Book machine work"
 end
 if row then return "ALDER AUTO PARTS","Aim at a counter sample to check the price" end
 if near<12 and order then return "ALDER AUTO PARTS","Collect ST-"..order.id.." beside the blue counter" end
 if near<12 then return "SERVICE LOT","Blue counter   /   Parts     Red counter   /   Machine work" end
 if s.carry400 then
  local t=s.carry400
  local i,other=aim(s)
  if i==6 then
   return t.label.."   /   $"..t.price.."   /   "..t.clue,other.label.."   /   $"..other.price.."   /   "..other.clue
  end
  local can=shadetree_tow700 and shadetree_tow700.space390 and shadetree_tow700.space390(s.data,p)
  local verb=can and "E   Pay and load pickup" or (p-y-vec3(-10,0,1.2)):length()<2.7 and "E   Pay at booth" or "Carry to pickup or red booth"
  return t.label.."   /   $"..t.price,verb.."   /   G   Set down   /   Scroll   Turn"
 end
 if dist>45 and not cars[5] and not hold then return end
 local k=coreTarget(s,p,core_camera.getForward())
 if k then return inspect064(s,k) end
 s.pass064,s.approve064=nil,nil
 local i,part,n=aim(s)
 if i==6 then
  return part.label.."   /   $"..part.price,part.owner.."   /   "..part.clue.."   /   E   Pick up"
 elseif i==0 then
  local left=#loose094(s)
  return "U-PULL   /   REGISTER",left>0 and left.." left in yard   /   Bring each part here or to your pickup" or "Bring a part here to pay   /   Titles at windshields"
 elseif type(part)=="table" and part.title094 then
  return title094(s,i,false,0)
 elseif i==5 then
  return deal069(s,cars[5],part,false)
 elseif part then
  local title="ROW 0"..i.."   /   "..(cars[i].donor and cars[i].donor.short or "U-PULL")
  if part.requires then return title,part.label.."   /   Behind "..part.requires end
  if not part.inspected or not s.focus400 or s.focus400.row~=i or s.focus400.key~=part.key then
   return title,part.label.."   /   E   Examine"
  end
  local left=remaining(part)
  if left==0 then return title,part.detail.."   /   E   Lift" end
  local c=shadetree_tools1000.current(s.data)
  if n then
   local turn=part.turns and part.turns[n] or 3
   local text=turn==0 and "Loose" or c.size~=part.fasteners[1] and "No fit" or c.tool=="torque" and "Tighten only" or "Scroll down"
   return part.label.."   /   "..c.label,"#"..n.."   "..turn.."/3   "..text.."   /   Alt wheel   Size   /   Tab   Tool"
  end
  local detail=s.focus400.reading or part.detail
  local check=part.probe and not s.focus400.reading and ("   /   Scroll   "..part.probe) or ""
  return title,detail.."   /   "..left.." fasteners"..check
 elseif i then return "ROW 0"..i,cars[i].donor and cars[i].donor.story or "Aim at a donor part"
 elseif dist<18 then return "U-PULL","E   Examine   /   Scroll on bolts   /   Titles at windshields" end
end
function M.tick(s,dt,spawn,move)
 local title,text=tick(s,dt,spawn,move)
 if title then shadetree_workshop.hint(title,text);return true end
end
-- Driving closes the garage. Keep only off-site scenery and a reference to
-- the active project here. Never open a duplicate bay or create a new save.
local function spawnRoad(k,model)
 local obj=createObject("TSStatic")
 obj:setField("shapeName",0,"art/shapes/shadetree_grant/stg_"..(model or k)..".dae")
 obj:setField("collisionType",0,"None")
 obj:setField("decalType",0,"None")
 obj:registerObject("STG_road_"..k)
 scenetree.MissionGroup:addObject(obj)
 road.objects[k]=obj:getID()
end
local function moveRoad(k,p,q)
 local obj=scenetree.findObjectById(road.objects[k])
 if obj then obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w) end
end
function M.road(d,dt,busy)
 if road and (road.data~=d or not west()) then clear() end
 if not d or not west() then return end
 if not road then road={road=true,data=d,centre=vec3(0,0,0),rot=rot,objects={}} end
 road.busy=busy
 return tick(road,dt,spawnRoad,moveRoad)
end
function M.useRoad(d,delta,write)
 if not road or road.busy or road.data~=d or not gameplay_walk.isWalking() or not west() then return end
 local p=core_camera.getPosition()
 local donor=collection094(d)
 if delta~=0 and not donor and not cars[5] and (not road.yard700 or (p-road.yard700):length()>=45) then return end
 if not (road.carry400 or road.parcel510 or (road.store and (p-road.store):length()<10) or (road.yard700 and (p-road.yard700):length()<45) or donor or cars[5]) then return end
 local before=copy(d)
 local held,focusBefore,box,trip,lotBefore=road.carry400,road.focus400,road.parcel510,pickup069,viewed
 local ran,ok,msg=pcall(M.action,road,delta)
 if ran and ok==nil then return end
 local saved,committed
 if ran and ok then saved,committed=pcall(write) end
 if not ran or ok and not (saved and committed) then
  restore(d,before)
  road.carry400,road.focus400,road.parcel510,pickup069,viewed=held,focusBefore,box,trip,lotBefore
  for _,car in pairs(cars) do car.parts=nil;car.retire094=nil end
  road.loose094=nil
  road.pendingHide,road.samples,road.bill,road.offer=nil,nil,nil,nil
  ok,msg=false,"Change cancelled   /   Check project save"
 elseif ok then
  if road.pendingHide then
   local h=road.pendingHide;road.pendingHide=nil
   hide(d,h[1],h[2]);shadetree_systems.sound("socket",.42)
  end
  road.refresh=true
 end
 if msg then road.notice290={title=cars[5] and cars[5].offer080 and cars[5].offer080.title,text=msg,time=delta~=0 and .42 or 1.55} end
 return ok,msg
end
function M.carry400(s)
 local t=s or road
 return t and (t.carry400 or t.parcel510)
end
-- The box in hand from the counter, and what happens once the car's trunk has it.
function M.parcel184(d)
 return road and road.data==d and gameplay_walk.isWalking() and parcel(road) or nil
end
function M.stowed184() if road then road.parcel510=nil end end
function M.input400(s,W,key,value)
 local a=s or road
 if not a or a.busy or not a.data or not gameplay_walk.isWalking() then return end
 if parcel(a) then
  if key=="store" then
   a.parcel510=nil
   a.notice290={text="Held at the counter   /   Laptop to have it delivered",time=1.65}
  end
  return true
 end
 if key=="cycle" and cars[5] and not pickup069 then
  local i,k=aim(a)
  if i==5 and cars[5].meter080 and cars[5].meter080.k==k then
   adjust080(cars[5].meter080,value>0 and 1 or -1)
   a.notice290=nil
   return true
  end
  if i==5 and k==5 then
   local t=cars[5]
   local item=shadetree_ownership600.listing069(a.data,t.seller)
   if item and item.step==1 and t.seed069==item.seed then
    deal069(a,t,k,true,value>0 and 1 or -1)
    a.notice290=nil
    return true
   end
  end
 end
 if key=="cycle" and collection094(a.data) then
  local i,p=aim(a)
  if type(p)=="table" and p.title094 then title094(a,i,true,value);a.notice290=nil;return true end
 end
 if not a.yard700 then return end
 local near=(core_camera.getPosition()-a.yard700):length()
 if near>45 and not a.carry400 then return end
 if key=="store" then
  if a.carry400 then
   local x,y=floor094(a,core_camera.getPosition(),core_camera.getForward())
   local msg="Aim at clear ground in the yard"
   if x then
    local before=copy(a.data)
    local ok
    ok,msg=shadetree_salvage700.place094(a.data,a.carry400,x,y,a.carry400.angle)
    if ok then
     local ran,saved=pcall(W.save800)
     if ran and saved then a.carry400=nil;a.loose094=nil
     else restore(a.data,before);msg="Could not save. Still in hand." end
    end
   end
   a.notice290={text=msg,time=1.6}
  elseif a.focus400 then a.focus400=nil else return end
  return true
 end
 if a.carry400 then
  if key=="cycle" then a.carry400.angle=((a.carry400.angle or 0)+(value>0 and 1 or -1))%24 end
  return true
 end
 if key=="cycle" then
  local i,p=aim(a)
  if type(p)=="table" and p.title094 then title094(a,i,true,value);a.notice290=nil;return true end
 end
 if not a.focus400 then return end
 local dir=value>0 and 1 or -1
 if key=="cycle" then
  local i,part,n=aim(a)
  if i==a.focus400.row and part and part.key==a.focus400.key and part.probe and not n then
   a.focus400.reading=part.reading
   a.notice290={text=part.reading,time=1.6}
   return true
  end
  if s then W.action(dir) else M.useRoad(a.data,dir,W.save800) end
  return true
 end
 local T=shadetree_tools1000
 local d=a.data
 local ok,msg
 if key=="sizeWheel" then ok,msg=T.next(d,dir)
 elseif key=="combo" then ok,msg=T.select(d,"combo")
 elseif key=="wheel" then
  local c=T.current(d)
  local ids={"combo","ratchet","impact","cordless"}
  local pos=0
  for i,v in ipairs(ids) do if v==c.tool then pos=i end end
  for j=1,#ids do
   ok,msg=T.select(d,ids[(pos+j-1)%#ids+1])
   if ok then break end
  end
 else return end
 a.notice290={text=msg,time=.65}
 return true
end
-- Overlapping warehouse and yard spotlights redraw the bay many times at
-- night. Leave brightness, visibility and the map's day/night switch alone.
-- Never write the map or user settings.
local lamps180=extensions and require("stgLamps180")
local function restore502() if lamps180 then lamps180.restore() end;M.dim502=nil end
function M.shopLights502(s)
 if not lamps180 then return end
 local near=s and s.loft130 and s.centre and shadetree_loft130.inside(s.centre) and gameplay_walk.isWalking()
  and not (editor and editor.active) and (core_camera.getPosition()-s.centre):length()<(M.dim502 and 20 or 16) and west()
 M.dim502=near or nil
 lamps180.step(near and s.centre)
end
M.onExtensionUnloaded=restore502
function M.clear()
 restore502()
 -- A route chosen at the laptop must survive getting into the car.
 clear();active=nil
end
function M.leave()
 for _,t in pairs(cars) do t.reserved094=nil end
 pickup069=nil
 M.clear();route,viewed,waypoint=nil,nil,nil
end
function M.onClientEndMission() pickup069=nil;if lamps180 then lamps180.forget() end;cars={};active=nil;focus=nil;road=nil;route=nil;waypoint=nil;viewed=nil end
function M.home()
 if shadetree_loft130 then return shadetree_loft130.home() end
 return point(1),quatFromDir(vec3(-1,0,0),z)
end
return M
