local M={}
M.dependencies={"core_camera"}
local platform=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local mesh=platform.intake
-- 0.95 light circuits and the rolling tool chest.
M.under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
M.aim186=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
M.fitout095=extensions and require("stgGarage095") or dofile("mod/lua/common/stgGarage095.lua")
local folder="art/shapes/shadetree_grant/"
local A=shadetree_assembly
local legacy="settings/shadetree_grant_353_v2.json"
local v3="settings/shadetree_grant_353_v3.json"
local file="settings/shadetree_grant_353_v11.json"
local backup="settings/shadetree_grant_353_v11_backup.json"
local S,panel
local shop=shadetree_shop
local function managed800()
 return shadetree_mode800 and shadetree_mode800.active()
end
local auto800
local function named800()
 return shadetree_saves800 and shadetree_saves800.current and shadetree_saves800.current()
end
local prompt800
-- Bolts turned, tools changed and parts picked up show in the bottom panel or
-- the hands. They get no message on top.
local function note(txt)
 local tools=shadetree_tools1000
 if S and S.data and tools and tools.quiet194 then
  txt=tools.quiet194(txt,S.data,S.turn194)
  if not txt then return end
 end
 require("stgSay193").say(prompt800 and prompt800(txt) or txt,3,"shadetree_grant")
end
local function logmsg(txt) log("I","Shadetree",txt) end
local function vehicle() return S and scenetree.findObjectById(S.id) end
local z=vec3(0,0,1)
local order,parts=A.stack,A.parts
local label={iron="Cast iron 2V intake",dual="Aluminum 4V intake",quad="Performance 4V",sport="Street 2V",carb="Two-barrel carb",base="Base plate",filter="Filter",lid="Lid",nut="Wing nut",ratchet="Ratchet"}
local socket={"7/16","1/2","9/16"}
local height={iron=-.108,dual=-.108,quad=0,sport=0,carb=0,base=.12,filter=.129,lid=.186,nut=.206}
local size={iron=.23,dual=.23,quad=.13,sport=.128,carb=.118,base=.176,filter=.174,lid=.176,nut=.048,ratchet=.115}
for k,side in pairs(A.seals) do
  label[k]=(k:sub(1,3)=="new" and "Fresh" or "Original").." gasket / bank "..(side<0 and "A" or "B")
  height[k]=-.112
  size[k]=.23
end
local stud={vec3(-.083,-.089,.012),vec3(-.083,.089,.012),vec3(.083,-.089,.012),vec3(.083,.089,.012)}
-- A fault belongs to this particular live vehicle, even with the bench closed.
local activeId,activeBuild,record,reading
local showVitals,dirty,elapsed=false,false,0
-- Seat transitions choose the default once. Only a fresh sample from the
-- current vehicle can light the gauges after entering or switching cars.
local meter140={}
function meter140.update(fresh)
 local walking=gameplay_walk and gameplay_walk.isWalking()
 local car=not walking and be and be:getPlayerVehicle(0)
 local seat=car and car:getID() or nil
 if seat~=meter140.seat then
  meter140.seat=seat
  showVitals=seat~=nil
  meter140.ready=false
 end
 if fresh then
  meter140.source=activeId
  meter140.ready=true
 end
 local current=reading and record and reading.id==record.serial and meter140.source==activeId and activeId
 local visible=showVitals and current and (not seat or seat==current and meter140.ready)
 if visible and (fresh or not meter140.lit) then
  guihooks.trigger("ShadetreeVitals",reading)
 elseif not visible and meter140.lit then guihooks.trigger("ShadetreeVitals",false) end
 meter140.lit=visible
end
local function clearMeter()
 if shadetree_audio806 then shadetree_audio806.stop() end
 if shadetree_distance806 then shadetree_distance806.reset() end
 if meter140.lit then guihooks.trigger("ShadetreeVitals",false) end
 meter140.lit,meter140.source,meter140.ready=nil,nil,nil
 reading,record,dirty=nil,nil,false
end
function M.gauges()
 meter140.update()
 showVitals=not showVitals
 meter140.update()
 if showVitals and not meter140.seat and not meter140.lit then note("Connect the workshop to a 353 first") end
 return true
end
function M.lastVitals() return reading end
-- A friend's record never becomes a command unless every value is plain.
function M.plain111(...)
 local Y=extensions and require("stgSync100") or dofile("mod/lua/common/stgSync100.lua")
 for i=1,select("#",...) do
  if not Y.plain((select(i,...))) then log("E","Shadetree","Refused a car setting that was not plain values");return false end
 end
 return true
end
local lastSmoke
local function symptoms(id,d)
 if not shadetree_health then return end
 local a=shadetree_health.symptoms(d)
 local key=string.format("%.2f,%.2f,%.2f,%.2f,%.2f,%d,%.2f,%.1f",a.blue,a.white,a.black,a.steam,a.blowby,a.loose or 0,a.drip or 0,d.bottom.coolant or 0)
 if key==lastSmoke then return end
 local car=scenetree.findObjectById(id)
 if car then
  car:queueLuaCommand("if not stgSmoke then extensions.load('stgSmoke') end;stgSmoke.set("..key..")")
  lastSmoke=key
 end
end
function M.rolling(id,r)
 if id~=activeId or not record or not shadetree_chassis or S and S.under then return end
 M.liveChassis=r
 if shadetree_chassis.receive(record,r) then dirty=true end
end
-- A bump with something loose under the hood.
function M.jolt186(id,force)
 local bay=shadetree_parts120 and shadetree_parts120.bay186
 if id~=activeId or not record or not bay or type(force)~="number" then return end
 if bay.jolt(record,force) then dirty=true;pending310=pending310 or {project=record,id=id} end
end
-- Physics reports and completed hand actions cross Lua VMs. Drop reports
-- sampled before the latest engine sync, including an old level after a fill.
local syncEpoch130=0
local pending310
function M.applied130(id,token)
 if S and id==S.id and token==S.wait130 then S.wait130=nil end
end
function M.vitals(id,serial,rpm,psi,oilTemp,coolantTemp,oil,coolant,wear,healthPacket,sysReport,perfReport,efiReport)
 if activeId~=id and shadetree_world700 and shadetree_world700.sellerVitals080 then
  return shadetree_world700.sellerVitals080(id,serial,rpm,psi,oilTemp,coolantTemp)
 end
 if activeId~=id or not record or record.serial~=serial or S and S.id==id and S.wait130 then return end
 -- The empty car can still report the last sampled fluid levels. While the
 -- engine is out, the stand owns its fluids, condition and wear.
 if record.service and record.service.stage~="vehicle" then return end
 if shadetree_efi120 and efiReport and shadetree_efi120.receive(record,efiReport) then dirty=true end
 if shadetree_performance and perfReport and shadetree_performance.receive(record,perfReport) then dirty=true end
 if shadetree_systems and sysReport and shadetree_systems.receive(record,sysReport,id,rpm) then dirty=true end
 if shadetree_health and shadetree_health.receive(record,healthPacket) then dirty=true end
 local b=record.bottom
 -- During a pour the workshop owns that fluid. The vehicle may still
 -- report the previous quantity until it receives the completed fill.
 if S and S.data==record then
  local m=S.maintenance or S.fluids1000
  if type(m)=="table" and m.pouring then
   if m.held=="oil" then oil=b.oil elseif m.held=="coolant" then coolant=b.coolant end
  end
 end
 -- The car keeps its old level until it is next set up. Coolant that has left
 -- through a loose seam must not come back and run out a second time.
 if A and A.holds118 and coolant>b.coolant then
  local hold=A.holds118(record)
  if hold<100 and coolant>hold and b.coolant<=hold then coolant=b.coolant end
 end
 local previousLoad=reading and reading.id==serial and reading.throttle806
 reading={id=serial,rpm=rpm,psi=shadetree_trackheat900 and shadetree_trackheat900.pressure(psi) or psi,oilTemp=oilTemp,coolantTemp=coolantTemp,oil=oil,coolant=coolant,wear=wear}
 if shadetree_systems then reading.charge,reading.volts,reading.fuelPsi=shadetree_systems.readings(record) end
 if shadetree_efi120 and shadetree_efi120.reading130 then
  local ecu=shadetree_efi120.reading130(record)
  if ecu then reading.efi130=ecu;reading.fuelPsi=ecu.psi end
 end
 if shadetree_turbo130 then reading.turbo130=shadetree_turbo130.reading(record) end
 local fire=shadetree_firstfire270 and shadetree_firstfire270.reading(record)
 if shadetree_turbo130 and (not fire or fire.running) then
  local used,again=shadetree_turbo130.step(record,rpm)
  if used then dirty=true end
  -- A coupler that blew off or a dead bearing changes the engine at once.
  if again then
   pending310=pending310 or {project=record,id=id}
   if S and S.data==record then S.visualChange=true end
  end
 end
 if rpm>=500 and (not fire or fire.running) then
  local cool=shadetree_systems and shadetree_systems.cool550
  if shadetree_systems and shadetree_systems.age096 then
   local devdt=.125*(shadetree_dev151 and shadetree_dev151.wear() or 1)
   local used,step=shadetree_systems.age096(record,rpm,previousLoad,devdt)
   local aged,grew=shadetree_systems.cable120.age(record.systems,devdt)
   if used or aged then dirty=true end
   if step or grew then
    if S and S.data==record then S.visualChange=true end
    pending310={project=record,id=id}
   end
  end
  if cool then
   local aged,leak=cool.age(record,rpm,coolantTemp,.125*(shadetree_dev151 and shadetree_dev151.wear() or 1))
   if aged then dirty=true end
   if leak then
    if S and S.data==record then S.visualChange=true end
    pending310={project=record,id=id}
   end
  end
  local failed=shadetree_top and shadetree_top.heat230 and shadetree_top.heat230(record,rpm,coolantTemp)
  local c=shadetree_consequences1000
  local moved,warn
  if c and c.slip then moved,warn=c.slip(record,rpm,previousLoad) end
  local tick=shadetree_service and shadetree_service.stress530 and shadetree_service.stress530(record,rpm,.125)
  if failed or moved or tick then
   dirty=true
   pending310={project=record,id=id,failed=failed,warn=warn,tick=tick}
  end
 elseif shadetree_service and shadetree_service.stress530 then
  shadetree_service.stress530(record,0,0)
 end
 if shadetree_health and shadetree_health.listen then shadetree_health.listen(id,record,rpm,psi,oilTemp,coolantTemp,S) end
 if shadetree_start155 and record then
  local cue=shadetree_start155.step(id,record,rpm,psi,oilTemp,coolantTemp,.125,previousLoad)
  if shadetree_start155.changed099 then dirty=true end
  reading.note155=shadetree_start155.note(cue)
  local smell=shadetree_start155.smell194(cue)
  if smell and not (S and S.test806) then require("stgSay193").say(smell,4,"smell194") end
  reading.oilLamp155=cue and cue.light and rpm>450 and (cue.prime or 0)==0
 end
 reading.fire270=fire
 if rpm>400 and (not reading.fire270 or reading.fire270.running) then
  symptoms(id,record)
  if shadetree_surface280 and shadetree_surface280.run(record,.125,rpm) then dirty=true;if S then S.visualChange=true end end
 end
 if shadetree_performance then reading.kit=shadetree_performance.status(record) end
 if shadetree_performance and shadetree_performance.needles then shadetree_performance.needles(id,record,reading) end
 if M.liveChassis then reading.rolling=M.liveChassis end
 if rpm>=400 and shadetree_parts120 and shadetree_parts120.bay186 then shadetree_parts120.bay186.drive(scenetree.findObjectById(id),record) end
 if not reading.fire270 or reading.fire270.running then
  if shadetree_learning210 and shadetree_learning210.observe(record,reading,.125) then dirty=true end
  if shadetree_friday220 and rpm>=500 and shadetree_friday220.advance(record) then dirty=true end
 elseif shadetree_learning210 then
  -- A failed crank should also clear the continuous-run lesson timer.
  shadetree_learning210.observe(record,{rpm=0},.125)
 end
 meter140.update(true)
 if b.oil~=oil or b.coolant~=coolant or b.wear~=wear then
  -- What a missing gasket loses while running mostly ends up in the oil.
  if coolant<b.coolant and rpm>=450 and A.holds118 and shadetree_dipstick130 then
   local _,inside=A.holds118(record)
   if inside>0 and shadetree_dipstick130.wet118(record,(b.coolant-coolant)*inside) then pending310=pending310 or {project=record,id=id} end
  end
  b.oil,b.coolant,b.wear=oil,coolant,wear
  dirty=true
 end
end
function M.fluids170(id,serial,oilPct,coolantPct,oilKg,coolantKg,oilLoss,coolantLoss,panRate,radRate,starve,heat,oilTemp,coolantTemp,flags,mode,critical,spilledOil,spilledCoolant)
 if activeId~=id or not record or record.serial~=serial or not reading or reading.id~=serial
  or record.service and record.service.stage~="vehicle" or S and S.id==id and S.wait130 then return end
 reading.native170={oilPct=oilPct,coolantPct=coolantPct,oilKg=oilKg,coolantKg=coolantKg,oilLoss=oilLoss,coolantLoss=coolantLoss,
  panRate=panRate,radRate=radRate,starve=starve,heat=heat,oilTemp=oilTemp,coolantTemp=coolantTemp,flags=flags,mode=mode,critical=critical}
 if critical then reading.oilLamp155=true end
 if extensions and ((spilledOil or 0)>0 or (spilledCoolant or 0)>0) then
  require("stgTrail170").deposit(S and S.data==record and S,scenetree.findObjectById(id),spilledOil or 0,spilledCoolant or 0)
 end
 local c=shadetree_crash410
 if c and c.native170 and (panRate>0 or radRate>0) and c.native170(record,panRate,radRate) then
  dirty=true;pending310=pending310 or {project=record,id=id}
  if S and S.data==record then S.visualChange=true end
 end
end
local shell
-- With a customer's whole car here, two cars of ours can be in pieces at once.
-- Set aside what was hidden on the one being left, and take up the other's.
local shells184={}
local function hold184(id)
  if not shadetree_visit184 or not shadetree_visit184.id then return end
  if shadetree_coach600 and shadetree_coach600.hold184 then shadetree_coach600.hold184(id) end
  if shell and shell.id~=id then shells184[shell.id]=shell;shell=nil end
  if not shell then shell=shells184[id] end
  shells184[id]=nil
end
local function restoreShell()
  if shadetree_coach600 then shadetree_coach600.restore() end
  if not shell then return end
  local v=scenetree.findObjectById(shell.id)
  if v and v:getJBeamFilename()==platform.id then
    shadetree_stand.finish(shell,v)
    v:setMeshAlpha(shell.alpha,mesh,false)
  end
  shell=nil
end
local function release()
  if package.loaded.stgTrail170 then package.loaded.stgTrail170.clear() end
  if shadetree_fuel210 then shadetree_fuel210.release() end
  lastSmoke=nil
  restoreShell()
  local car=activeId and scenetree.findObjectById(activeId)
  if car and shadetree_race120 then shadetree_race120.clear(car) end
  if car then car:queueLuaCommand("if stgChassis then stgChassis.set(nil) end;if stgSmoke then stgSmoke.set() end;if stgCarb then stgCarb.set(0) end;if stgPerformance then stgPerformance.apply('stock') end") end
  activeId=nil
end
function M.signal806(id,x,serial,rev,dose,oil,lean,heat,hard)
 if not reading or activeId~=id then return end
 reading.throttle806=x
 if oil and record and record.serial==serial and record.service.stage=="vehicle" and not (S and S.wait130)
  and shadetree_health and shadetree_health.blame097 and shadetree_health.blame097(record,rev,oil,lean,heat,hard) then dirty=true end
 if dose and dose>0 and record and record.serial==serial and record.health and record.health.rev==rev
  and record.service.stage=="vehicle" and not (S and S.wait130)
  and shadetree_health and shadetree_health.overload056 and shadetree_health.overload056(record,dose) then dirty=true end
end
local function sync()
  if S.primary1000 then return end
  local d=S.data
  if shadetree_fuel210 then shadetree_fuel210.prepare(d) end
  local _,profile,factor=A.effect(d)
  local value,blocked,reason=A.fault(d,S.inspect806)
  if S.transfer then value,blocked,reason=-1,true,"Engine removed" end
  -- Air in a brake line still blocks workshop handoff and line lock use.
  -- A stationary engine can run while the brakes await bleeding.
  local chassisIssue=shadetree_undercar and shadetree_undercar.blocked(d,"ignition") or shadetree_coach600 and shadetree_coach600.fault(d,"ignition")
  if chassisIssue then value,blocked,reason=-1,true,chassisIssue end
  local t=d.top
  local spec,b,risk=shadetree_dyno.spec(d),d.bottom,shadetree_dyno.risk(d)
  local fire270=shadetree_firstfire270 and shadetree_firstfire270.packet(d,spec.cr) or "nil"
  local tune=shadetree_tune and shadetree_tune.packet(d) or ""
  local health=shadetree_health and shadetree_health.pack(d) or "nil"
  local systems=shadetree_systems and shadetree_systems.packet(d) or "nil"
  local extra=shadetree_performance and shadetree_performance.packet(d) or "nil"
  local rolling=shadetree_chassis and shadetree_chassis.packet(d) or "nil"
  local flow900=shadetree_dyno.physics and shadetree_dyno.physics(d) or ""
  local efi=shadetree_efi120 and shadetree_efi120.packet(d) or "nil"
  local power=d.performance and d.performance.kit and require("power120").packet(d) or "nil"
  local launch=shadetree_race120 and shadetree_race120.command(d) or ""
  local pan170,rad170=0,0
  if S.transfer or d.service and d.service.stage~="vehicle" then pan170=-1
  elseif shadetree_crash410 and shadetree_crash410.leaks170 then pan170,rad170=shadetree_crash410.leaks170(d) end
  local fluids170=string.format(",%.8f,%.8f",pan170,rad170)
  local key=table.concat({fluids170,fire270,shadetree_performance and shadetree_performance.strength(d) or 0,launch,power,efi,flow900,extra,rolling,tune,health,systems,spec.ci,spec.cr,spec.stroke,d.serial,b.oil,b.coolant,b.wear,risk,profile,factor,t.cam,t.head[1],t.head[2],t.offset},"/")
  if value==S.fault and key==S.key and blocked==S.blocked and reason==S.reason then return end
  if activeId and activeId~=S.id then
   -- Both cars stay set up. The one left behind is not put back to stock.
   if shadetree_visit184 and shadetree_visit184.pair(activeId,S.id) then
    hold184(S.id);lastSmoke=nil
    if shadetree_fuel210 then shadetree_fuel210.release() end
   elseif shadetree_crew100 and shadetree_crew100.on() then restoreShell();lastSmoke=nil else release() end
  end
  activeId=S.id;record=d;lastSmoke=nil
  if shadetree_visit184 and not shadetree_visit184.isProjection(d) then shadetree_visit184.close() end
  local id=A.installed(d)
  -- A leak, a dead plug or a loose nut costs time. It does not close the strip.
  activeBuild=id and (not reason or value>=0 and not blocked) and A.describe(d,id) or nil
  if shadetree_coach600 and shadetree_coach600.refresh160 then shadetree_coach600.refresh160(vehicle(),d) end
  if activeBuild and shadetree_engineering then
    local r=shadetree_engineering.report(d)
    local name=r.custom and " / "..r.camName or ""
    activeBuild="#"..d.serial.."  "..activeBuild..name
  end
  syncEpoch130=syncEpoch130+1
  S.wait130=syncEpoch130
  local set111=value..","..tostring(blocked)..","..t.cam..","..t.offset..","..table.concat({d.serial,b.oil,b.coolant,b.wear,risk},",")..","..health..","..systems..","..extra..","..string.format("%q",flow900)..","..efi..","..(shadetree_performance and shadetree_performance.strength(d) or "nil")..","..fire270..fluids170
  if not M.plain111(set111,power,tune) or tostring(profile):find("[^%w_ %-]") then S.key,S.fault,S.blocked,S.reason=key,value,blocked,reason;return end
  vehicle():queueLuaCommand("if not stgCarb then extensions.load('stgCarb') end; stgCarb.set("..set111..");if stgCarb.power120 then stgCarb.power120("..power..") end;obj:queueGameEngineLua('if shadetree_workshop and shadetree_workshop.applied130 then shadetree_workshop.applied130("..S.id..","..syncEpoch130..") end')")
  if shadetree_race120 then shadetree_race120.push(d,vehicle()) end
  if shadetree_chassis then vehicle():queueLuaCommand("if not stgChassis then extensions.load('stgChassis') end;if stgChassis then stgChassis.set("..rolling..") end") end
  if key~=S.key then
    vehicle():queueLuaCommand(string.format([[if not stgPerformance then extensions.load("stgPerformance") end
      local ok,msg=stgPerformance.apply("%s",%.5f,%d,%d,%d,%d,%.6f,%.6f,%.6f,{%s})
      if not ok then log("E","Shadetree",msg) end]],profile,factor,t.cam,t.head[1],t.head[2],t.offset,spec.ci,spec.cr,spec.stroke,tune))
    S.key=key
  end
  -- Nothing announces a fault. It shows at the key, on the road or on a gauge.
  S.blocked,S.reason=blocked,reason
  S.fault=value
end
-- Vehicle damage can change the packet revision during a road test.
-- Refresh the live engine even after the player has left the workshop.
function M.refresh310()
 local change=pending310
 if not change then return end
 pending310=nil
 if change.project~=record or activeId~=change.id or not scenetree.findObjectById(activeId) then return end
 if S and S.data==record and not S.primary1000 then sync()
 else
  local restore=S
  S={id=activeId,data=record,transfer=record.service.stage~="vehicle" and {} or nil}
  local ok,why=pcall(sync)
  S=restore
  if not ok then log("E","Shadetree","Engine wear sync failed "..tostring(why));return end
 end
 if change.failed then note("White vapor and the smell of hot coolant")
 elseif change.tick then note("A new tick keeps time with the engine")
 elseif change.warn then note("The engine feels lazy under load") end
end
-- A grade change uses the same calibration path as a workshop edit.
-- Off-site, the record remains the single writable project.
function M.fuelReading210(id,token,liters,capacity,rpm)
 if activeId==id and shadetree_fuel210 and shadetree_fuel210.receive(id,token,liters,capacity,rpm) then dirty=true end
end
function M.fuelInput210(key,delta)
 if not managed800() or panel or not shadetree_fuel210 or not activeId or not record then return false end
 local v=scenetree.findObjectById(activeId)
 return shadetree_fuel210.input(S,v,key,delta,function()
  if not M.save800() then return false end
  if S then sync()
  else
   S={id=activeId,data=record,transfer=record.service.stage~="vehicle" and {} or nil}
   local ok,why=pcall(sync)
   S=nil
   if not ok then log("E","Shadetree","Fuel sync failed "..tostring(why)) end
  end
  return true
 end)
end
local function read(path)
  local ok,data=pcall(jsonReadFile,path)
  if ok then return data end
end
local function loadRecord()
  local copy=shadetree_crew100 and shadetree_crew100.record()
  if copy then return copy end
  if shadetree_scenarios then file,backup=shadetree_scenarios.paths() end
  local current=read(file)
  if A.valid(current) and (not shadetree_scenarios or shadetree_scenarios.matches(current,file)) then return current end
  local previous=read(backup)
  if A.valid(previous) and (not shadetree_scenarios or shadetree_scenarios.matches(previous,file)) then return previous,"Recovered backup" end
  if FS:fileExists(file) or FS:fileExists(backup) then return nil,"Invalid workshop save / preserved on disk" end
  if shadetree_scenarios and shadetree_scenarios.active()~=1 then return nil,"Missing garage file" end
  local alpha="settings/shadetree_grant_353_v10"
  for _,suffix in ipairs({".json","_backup.json"}) do
    local old=read(alpha..suffix)
    if A.valid(old) then return old,"Imported 0.1.0 / original preserved" end
  end
  if FS:fileExists(alpha..".json") or FS:fileExists(alpha.."_backup.json") then return nil,"Invalid v10 save / originals preserved" end
  local prior="settings/shadetree_grant_353_v9"
  for _,suffix in ipairs({".json","_backup.json"}) do
    local old=read(prior..suffix)
    if A.valid(old) then return old,"Imported 0.0.13 / original preserved" end
  end
  if FS:fileExists(prior..".json") or FS:fileExists(prior.."_backup.json") then return nil,"Invalid v9 save / originals preserved" end
  local last="settings/shadetree_grant_353_v8"
  if FS:fileExists(last..".json") or FS:fileExists(last.."_backup.json") then
    local upgraded=A.fromV8(read(last..".json")) or A.fromV8(read(last.."_backup.json"))
    if not upgraded then return nil,"Invalid v8 save / originals preserved" end
    return upgraded,"Bottom end ready / original v8 preserved"
  end
  local last="settings/shadetree_grant_353_v7"
  if FS:fileExists(last..".json") or FS:fileExists(last.."_backup.json") then
    local upgraded=A.fromV7(read(last..".json")) or A.fromV7(read(last.."_backup.json"))
    if not upgraded then return nil,"Invalid v7 save / originals preserved" end
    return upgraded,"Top end ready / original v7 preserved"
  end
  local v6="settings/shadetree_grant_353_v6.json"
  local v6bak="settings/shadetree_grant_353_v6_backup.json"
  if FS:fileExists(v6) or FS:fileExists(v6bak) then
    local upgraded=A.fromV6(read(v6)) or A.fromV6(read(v6bak))
    if not upgraded then return nil,"Invalid v6 save / originals preserved" end
    return upgraded,"Workshop upgraded / original v6 preserved"
  end
  local v5="settings/shadetree_grant_353_v5.json"
  local v5bak="settings/shadetree_grant_353_v5_backup.json"
  if FS:fileExists(v5) or FS:fileExists(v5bak) then
    local upgraded=A.fromV5(read(v5)) or A.fromV5(read(v5bak))
    if not upgraded then return nil,"Invalid v5 save / originals preserved" end
    return upgraded,"Workshop upgraded / original v5 preserved"
  end
  local v4="settings/shadetree_grant_353_v4.json"
  local v4bak="settings/shadetree_grant_353_v4_backup.json"
  if FS:fileExists(v4) or FS:fileExists(v4bak) then
    local upgraded=A.fromV4(read(v4)) or A.fromV4(read(v4bak))
    if not upgraded then return nil,"Invalid v4 save / originals preserved" end
    return upgraded,"Workshop upgraded / original v4 preserved"
  end
  local v3bak="settings/shadetree_grant_353_v3_backup.json"
  if FS:fileExists(v3) or FS:fileExists(v3bak) then
    local upgraded=A.fromV3(read(v3)) or A.fromV3(read(v3bak))
    if not upgraded then return nil,"Invalid v3 save / originals preserved" end
    return upgraded,"Workshop upgraded / original v3 preserved"
  end
  if FS:fileExists(legacy) then
    local migrated=A.migrate(read(legacy))
    if not migrated then return nil,"Invalid legacy save / move the v2 file out of settings to start fresh" end
    return migrated,"Legacy save migration"
  end
  return A.new()
end
-- The customer's car opens from its own record. The save on disk is still ours.
do
 local ours=loadRecord
 loadRecord=function(id)
  local data,status=ours()
  local visit=shadetree_visit184
  if not data or not visit or not visit.is(id) then return data,status end
  local x,why=visit.open(data)
  return x,x and status or why
 end
end
-- Validate what actually reached disk. A failed write can leave an older valid file.
local function equal(a,b)
  if type(a)~=type(b) then return false end
  if type(a)=="number" then return math.abs(a-b)<1e-7 end
  if type(a)~="table" then return a==b end
  for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
  for k in pairs(b) do if a[k]==nil then return false end end
  return true
end
local save180=extensions and require("stgSave180")
local function writeChecked(path,data,checked180)
  if save180 and (checked180 or A.valid(data)) then
    local done=save180.write(path,data)
    if done~=nil then return done end
  end
  local ok,result=pcall(jsonWriteFile,path,data,true)
  if not ok or result==false then return false end
  local stored=read(path)
  return A.valid(stored) and equal(stored,data)
end
local function persistFile(data)
  if S and S.primary1000 and data==S.data then return false end
  if shadetree_visit184 and shadetree_visit184.isProjection(data) then return false end
  if shadetree_history806 then shadetree_history806.capture(data) end
  if shadetree_scenarios and not shadetree_scenarios.matches(data,file) then return false end
  if not A.valid(data) then return false end
  local done=save180 and save180.advance(file,backup,data)
  if done~=nil and save180 then return done end
  local previous=read(file)
  if A.valid(previous) then
    if equal(previous,data) then return true end
    if not writeChecked(backup,previous,true) then return false end
  end
  return writeChecked(file,data,true)
end
local function persist(data)
  if S and S.road170 and S.data==data then shadetree_roadside170.capture(S) end
  local visit=shadetree_visit184
  if visit and visit.isProjection(data) then
    -- Only our own record is ever written, with the customer's car inside it.
    local ours,undo=visit.commit(data)
    if not ours then if undo then logmsg(tostring(undo)) end;return false end
    if persistFile(ours) then return true end
    undo()
    return false
  elseif visit then visit.wrote(data) end
  local crew=shadetree_crew100
  if not crew or not crew.on() then return persistFile(data) end
  -- A friend's record goes back to its owner. Only the owner writes it down.
  if not A.valid(data) then return false end
  if crew.before(data) then return true end
  if not persistFile(data) then return false end
  crew.after(data)
  return true
end
local function flushMeter()
 if dirty and record and not (S and S.primary1000) and persist(record) then dirty=false end
end
-- Stand1000 projection: S.data is a rack engine, S.primary1000 the car's engine.
-- S.base1000 is the last committed copy, restored when a forced exit cannot commit.
local link1000={}
function link1000.copy(t)
 if type(t)~="table" then return t end
 local c={}
 for k,v in pairs(t) do c[k]=link1000.copy(v) end
 return c
end
-- Keep the live car, panel handles and shared ledger references intact if
-- a physical action cannot be persisted. Never reopen the garage to undo E.
function link1000.before140()
 local repair=shadetree_parts and shadetree_parts.repair510
 return {data=link1000.copy(S.data),primary=link1000.copy(S.primary1000),
  ownership=S.primary1000 and repair and repair.restoreSnapshot140 and repair.restoreSnapshot140(S.data),
  grip=S.grip10,hand=S.hand,carry=link1000.copy(S.carry),held=S.held1000}
end
function link1000.undo140(before)
 local function restore(dst,src)
  for k in pairs(dst) do if src[k]==nil then dst[k]=nil end end
  for k,v in pairs(src) do
   if type(v)=="table" and type(dst[k])=="table" then restore(dst[k],v)
   else dst[k]=v end
  end
 end
 restore(S.data,before.data)
 if before.primary then
  restore(S.primary1000,before.primary)
  if before.ownership then before.ownership() end
 end
 S.grip10,S.hand,S.carry,S.held1000=before.grip,before.hand,before.carry,before.held
 S.visualChange,S.dirtyBench1000=true,true
 note("Save failed. Part action undone.")
end
-- A stand that is indexed or a full hand cannot commit yet. Keep it in memory.
function link1000.store()
 local d=S.primary1000
 if not A.valid(S.data) then return false end
 if not shadetree_stand1000.commit(d,S.data) then S.held1000=true;return true end
 if not persist(d) then return false end
 S.held1000=nil;S.base1000=link1000.copy(d)
 return true
end
function link1000.leave(force,stored)
 local d=S.primary1000
 -- A successful store already validated, committed and persisted this
 -- exact engine. Never skip a deferred or forced-exit commit.
 local ok,msg=stored and not S.held1000
 if not ok then
  ok,msg=shadetree_stand1000.commit(d,S.data)
  if ok and not persist(d) then ok,msg=false,"Save failed" end
 end
 if not ok then
  if not force then return false,msg end
  for k in pairs(d) do d[k]=nil end
  for k,v in pairs(S.base1000) do d[k]=v end
  note("Stand project changes discarded / "..(msg or "save failed"))
 end
 shadetree_stand.finish(S,nil)
 S.data,S.primary1000,S.base1000,S.held1000=d,nil,nil,nil
 return true
end
-- Walking between the car and the stand reopens the scene for the other engine.
-- The car stays up on its lift or stands, customer cars stay where they are, and
-- the engine left behind stays visible on the stand.
link1000.air={"under","raise","liftBase","liftRot","liftTo","ground350","hiddenWheels","native240"}
link1000.bay={"bayCar","parkCar","parkedNumber","bayVisual"}
function link1000.held() return S.air120 or S end
function link1000.pack()
 local w=link1000.swap
 local from=link1000.held()
 for _,k in ipairs(link1000.air) do w[k]=rawget(from,k);from[k]=nil end
 for _,k in ipairs(link1000.bay) do w[k]=S[k];S[k]=nil end
 S.air120=nil
end
function link1000.unpack()
 local w=link1000.swap
 if not w then return end
 link1000.swap=nil
 local to=S
 if S.primary1000 and (w.under or w.liftBase) then
  to=setmetatable({data=S.primary1000,primary1000=false,transfer=false},{__index=S})
  S.air120=to
 end
 for _,k in ipairs(link1000.air) do to[k]=w[k] end
 for _,k in ipairs(link1000.bay) do S[k]=w[k] end
 -- begin() reads a fresh record. Keep subsequent jack adjustments and
 -- load transfers attached to the record that will actually be saved.
 local rig=to.under and to.under.rig350
 local bay=to.data.business
 if rig and bay then
  bay.heights430=bay.heights430 or rig.heights
  bay.support430=bay.support430 or rig.active
  rig.heights,rig.active=bay.heights430,bay.support430
 end
end
-- The scene did not reopen. Put the car back on the floor.
function link1000.abandon(id)
 local w=link1000.swap
 link1000.swap=nil
 if not w or not (w.under or w.liftBase or w.hiddenWheels or w.bayCar or w.parkCar) then return end
 w.id=id
 if shadetree_chassis then
  if shadetree_chassis.jack350 then shadetree_chassis.jack350.clear(w) end
  shadetree_chassis.lower(w);shadetree_chassis.mask(w,true)
 end
 if shadetree_coach600 then shadetree_coach600.stop(w,scenetree.findObjectById(id)) end
end
function link1000.unghost()
 local g=link1000.ghost
 link1000.ghost=nil
 for _,x in ipairs(g and g.list or {}) do
  local obj=scenetree.findObjectById(x.id)
  if obj then obj:delete() end
 end
end
function link1000.haunt()
 link1000.unghost()
 if not S.loft130 or not S.rear1000 or not S.pose805 then return end
 local x,y=shadetree_stand.roll070.coords(S)
 local c=S.centre+S.rot*vec3(x,y,1.1)
 local g={serial=S.data.serial,index=S.data.service.index,list={}}
 for k,id in pairs(S.objects) do
  local p=S.pose805[k]
  local obj=p and p.id==id and not p.buried and math.abs(p.x-c.x)<.72 and math.abs(p.y-c.y)<.72 and math.abs(p.z-c.z)<1.0 and scenetree.findObjectById(id)
  if obj and obj:getClassName()=="TSStatic" then
   g.list[#g.list+1]={id=id,k=k,x=p.x,y=p.y,z=p.z}
   if obj.setName then obj:setName("STG353_left120_"..#g.list) end
  end
 end
 for _,x in ipairs(g.list) do S.objects[x.k]=nil end
 link1000.ghost=g
end
-- The stand itself and anything lying about is drawn by the open scene again.
function link1000.settle()
 local g=link1000.ghost
 if not g then return end
 local keep={}
 for _,x in ipairs(g.list) do
  local p=S.pose805 and S.pose805[x.k]
  if S.objects[x.k] and p and not p.buried and math.abs(p.x-x.x)+math.abs(p.y-x.y)+math.abs(p.z-x.z)<.03 then
   local obj=scenetree.findObjectById(x.id)
   if obj then obj:delete() end
  else keep[#keep+1]=x end
 end
 g.list=keep
end
function M.onStand120(serial)
 return link1000.ghost and link1000.ghost.serial==serial or S and S.primary1000 and S.data.serial==serial or false
end
local function save()
  if S then S.crankSave060=nil;S.dirtyBench1000=true;S.rest410=nil;M.fitout095.sync(S) end
  -- A customer's car earns nothing towards our own car's milestones.
  local theirs=S and shadetree_visit184 and shadetree_visit184.isProjection(S.primary1000 or S.data)
  if shadetree_club900 and S and not theirs then shadetree_club900.update(S.data) end
  if shadetree_catalog900 and S then shadetree_catalog900.sync(S.data) end
  if S and shadetree_bay1000 then shadetree_bay1000.reconcile(S) end
  if S.snap700 then
   local before=S.snap700
   S.snap700=nil
   local ok,msg=shadetree_handling700.after(S,before)
   if msg then note(msg) end
   if ok==false then return false end
  end
  if shadetree_career700 and not theirs then shadetree_career700.progress(S.data) end
  if S.primary1000 then return link1000.store() end
  if not persist(S.data) then return false end
  sync()
  return true
end
-- A parked scene never owns a vehicle, a held item or the live powertrain.
local home,homePath,parked
local function destroy(objects)
  for _,id in pairs(objects) do
    local obj=scenetree.findObjectById(id)
    if obj then obj:delete() end
  end
end
local function clearParked()
  if parked then destroy(parked);parked=nil end
end
local function closeTools()
  if S and S.computer then S.computer=nil;guihooks.trigger("ShadetreeComputer",false) end
  if shadetree_scenarios then shadetree_scenarios.close() end
  if S and S.supplies then
   if shadetree_finish and shadetree_finish.cancel150 then shadetree_finish.cancel150(S.data) end
   S.supplies=nil;guihooks.trigger("ShadetreeSupplies",false) end
 if S and S.tools then S.tools=nil;guihooks.trigger("ShadetreeHands",false) end
end
function M.stop806()
 if not S or not S.test806 then return end
 local v=vehicle()
 if v then v:queueLuaCommand("input.event('throttle',0,1);electrics.setIgnitionLevel(0)") end
 S.test806=nil
 if S.timingLight then S.timingLight,S.ignition=false,false end
 if S.inspect806 then S.inspect806=nil;if v then sync() end end
end
function M.run806(id)
 if not S then return false end
 local t=S.test806
 if t and id==806 then M.stop806();return true end
 if S.hand or S.grip10 or S.carry then note("Set the part down before starting the V8");return false end
 local v=vehicle()
 if not v or S.truck700 or not S.centre or S.transfer or S.liftBase or S.lifting or S.settling or S.under or S.hand or S.carry or S.data.service.stage~="vehicle" or v:getVelocity():length()>.22 then note("Park and lower the Barstow first");return false end
 if id==807 then
  if S.blocked then note("Reconnect the throttle first");return false end
  if not t or t.start or t.gas or S.inspect806 or not reading or reading.rpm<440 then return false end
  v:queueLuaCommand("input.event('throttle',.24,1)");t.gas=.38;return true
 end
 local c=S.data.service.covers
 S.inspect806=(not c[1] or not c[2]) or nil
 sync()
 if S.fault and S.fault<0 and not (shadetree_firstfire270 and shadetree_firstfire270.canCrank(S.data,S.reason,S.inspect806)) then
  S.inspect806=nil;note(shadetree_start155 and shadetree_start155.refused096(S.data,S.reason) or "Will not crank");sync();return false
 end
 if S.hold then S.hold=nil end
 S.test806={start=4,startedWith=reading,left=S.inspect806 and 30 or 120,walk=gameplay_walk.isWalking()}
 v:queueLuaCommand("input.event('parkingbrake',1,1);controller.mainController.shiftToGearIndex(0);electrics.setIgnitionLevel(3)")
 note("Cranking")
 return true
end
function M.tick806(dt)
 local v=vehicle()
 local t=S.test806
 t.left=t.left-dt
 if not v or t.left<=0 or S.transfer or S.lifting or S.liftBase or v:getVelocity():length()>.25 or (t.walk and not gameplay_walk.isWalking()) then M.stop806();return end
 if t.start then
  t.start=t.start-dt
  local f=reading and reading.id==S.data.serial and reading.fire270
  if f and f.cranking and (f.blocked or f.weak>.25 or f.noFuel or f.uneven>.22 or f.priming) then
   t.crankNote=reading.note155
  elseif f and f.cranking then t.crankNote=nil end
  -- Count simulation time, not the length of a frame or a menu animation.
  -- A mechanical pump needs time to fill a dry bowl. Ignore pre-start samples.
  if t.start<=0 or (reading and reading~=t.startedWith and reading.id==S.data.serial and reading.rpm>=580) then
   t.start=nil;t.check155=.7;t.startedWith=nil
   v:queueLuaCommand("electrics.setIgnitionLevel(2)")
  end
 elseif t.check155 then
  t.check155=t.check155-dt
  if t.check155<=0 then
   t.check155=nil
   if not reading or reading.id~=S.data.serial or reading.rpm<450 or reading.fire270 and not reading.fire270.running then
    local hint=t.crankNote
    M.stop806();note("Did not catch   /   "..(hint or "Turns over, no fire."));return
   end
   note(S.inspect806 and "Cover off   /   30 second idle check" or "V8 running   /   Tab to blip or stop")
  end
 end
 if t.gas then
  t.gas=t.gas-dt
  if t.gas<=0 then t.gas=nil;v:queueLuaCommand("input.event('throttle',0,1)") end
 end
end
local function finish()
 if S and link1000.swap then link1000.pack()
 elseif S and S.id then logmsg("Workshop closing"..debug.traceback("",2):gsub("%s+"," "):sub(1,420)) end
 if S and S.crankSave060 and not save() then note("Garage save failed") end
 if shadetree_wrench105 then shadetree_wrench105.release(S) end
 if shadetree_posture155 then shadetree_posture155.release(S) end
 if S and S.sentInspect155 and guihooks then guihooks.trigger("ShadetreeInspection155",false) end
 M.stop806()
 if S and S.primary1000 then link1000.resume=S.data.serial;link1000.leave(true) end
  if S and S.inactive700 and vehicle() then vehicle():setActive(1);S.inactive700=nil end
  if S and shadetree_world700 then shadetree_world700.clear() end
  if S and shadetree_coach600 and shadetree_coach600.stop then shadetree_coach600.stop(S,vehicle()) end
 if S and S.centre and S.id and shadetree_chassis then
  local held=link1000.held()
  if shadetree_chassis.jack350 then shadetree_chassis.jack350.clear(held) end
  shadetree_chassis.lower(held);shadetree_chassis.mask(held,true)
 end
 closeTools()
  if S and S.measure then shadetree_measure.stop(S) end
  flushMeter()
  if S and S.orbit then shadetree_orbit.stop(S) end
  if M.hint and guihooks then M.hint() end
  panel=nil
  if not S then return end
  local v=vehicle()
  if S.zoom then core_camera.unicycleZoomToggle(0) end
  if S.transfer and v and activeId==S.id then
    shell={id=S.id,alpha=S.alpha,transfer=S.transfer}
  elseif v and v:getJBeamFilename()==platform.id then
    shadetree_stand.finish(S,v)
    v:setMeshAlpha(S.alpha,mesh,false)
  end
  if shadetree_installed and v and S.centre then shadetree_installed.apply(v,S.data,false) end
  -- A stand crossing is synchronous. Keep only our own unscaled TSStatic
  -- handles through this one call, never across saves, cars or a crew change.
  if link1000.swap and S.shapes130 and not S.prefix and not (shadetree_crew100 and shadetree_crew100.on()) then
   local pool={}
   for k,shape in pairs(S.shapes130) do
    local id=S.objects[k]
    if id and id==shape.id and not (S.scales800 and S.scales800[id]) then
     pool[k]=shape
     S.objects[k]=nil
    end
   end
   link1000.pool130=pool
  end
  destroy(S.objects)
  clearParked()
  S=nil
end
local showroom=extensions and require("shadetreeShowroom440")
function M.fit500(id,both)
 if type(id)~="string" or #id>64 then return end
 return showroom and showroom.fit500(S.data,id,both==true)
end
function M.preview440(id)
 if type(id)~="string" or #id>64 then return end
 return showroom and showroom.preview(id)
end
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local function spawnProp(k,model,literal)
  if S.data and shadetree_installed and not literal then
    S.visuals=S.visuals or {}
    local raw=model or k
    if shadetree_installed.mutable(raw) then
      model=shadetree_installed.model(S,k,raw)
      S.visuals[k]={raw,model}
    end
    if cond180.tracks(model or k) and k:sub(1,3)~="bay" then
      model=cond180.mesh(model or k,cond180.live(S.data,k,model or k))
      S.visuals[k]={raw,model}
    end
  end
  local raw=model or k
  local stock=extensions and showroom.shape(raw)
  if not stock and showroom then raw=showroom.fallback(raw) or raw end
  local path=stock or folder.."stg_"..raw..".dae"
  S.shapes130=S.shapes130 or {}
  local pool=link1000.pool130
  local old=pool and not S.prefix and pool[k]
  if old then
   pool[k]=nil
   local prev=scenetree.findObjectById(old.id)
   -- Some workshops scale props directly without using move().
   local scale=prev and prev:getScale()
   if scale and scale.x==1 and scale.y==1 and scale.z==1 and old.path==path then
    -- The new scene owns the first pose and visibility, even for a
    -- previously stored part. Never inherit a customer part's transform.
    if prev.setHidden then prev:setHidden(false) end
    S.objects[k],S.shapes130[k]=old.id,old
    if S.pose805 then S.pose805[k]=nil end
    return
   end
   if prev then prev:delete() end
  end
  local obj=createObject("TSStatic")
  obj:setField("shapeName",0,path)
  obj:setField("collisionType",0,"None")
  obj:setField("decalType",0,"None")
  if k:sub(1,7)=="held106" or k=="driveSocket140" then obj:setField("castShadows",0,"0") end
  obj:registerObject((S.prefix or "STG353_")..k)
  scenetree.MissionGroup:addObject(obj)
  if S.loft130 and (k=="office700" or k=="clubRoom900") then obj:setScale(vec3(shadetree_loft130.roomWidth,1,1)) end
  if S.pose805 then S.pose805[k]=nil end
  S.objects[k]=obj:getID()
  S.shapes130[k]={path=path,id=S.objects[k]}
  if S.scales800 then S.scales800[S.objects[k]]=nil end
end
local function move(k,p,q,scale)
  if S.loft130 and (k=="office700" or k=="clubRoom900") then p=p+q*vec3(shadetree_loft130.roomX(0),0,0) end
  local id=S.objects[k]
  local poses=S.pose805
  if not poses then poses={};S.pose805=poses;S.stats805={moved=0,skipped=0} end
  local prev=poses[k]
  -- Stored meshes used to stay in the render and shadow passes below
  -- the slab. Only hide things deliberately parked far below this bay.
  local buried=S.centre and (p.z<(S.road170 and S.road170.floor or S.centre).z-7 or M.fitout095.stored(S,p)) or false
  -- A hidden mesh need not follow the rocking engine. The record keeps the
  -- last written pose, so slow drift still adds up to a write.
  if prev and prev.id==id and (buried and prev.buried or
      (prev.scale==scale or prev.scale and scale and math.abs(prev.scale-scale)<.0004)
      and math.abs(prev.x-p.x)<.00008 and math.abs(prev.y-p.y)<.00008 and math.abs(prev.z-p.z)<.00008
      and math.abs(prev.a-q.x)<.000035 and math.abs(prev.b-q.y)<.000035 and math.abs(prev.c-q.z)<.000035 and math.abs(prev.w-q.w)<.000035) then
    S.stats805.skipped=S.stats805.skipped+1
    return
  end
  local obj=scenetree.findObjectById(id)
  if not obj then return end
  S.stats805.moved=S.stats805.moved+1
  if obj.setHidden and buried~=(prev and prev.buried or false) then obj:setHidden(buried) end
  -- Where a piece stood when this pass began. One stage may lift a carburettor
  -- off the pose another just gave it, every frame, and end where it started.
  local net=S.net180
  if net and net[k]==nil then net[k]={prev and prev.id,prev and prev.scale,prev and prev.x,prev and prev.y,prev and prev.z,prev and prev.a,prev and prev.b,prev and prev.c,prev and prev.w,prev and prev.buried or false,S.panels180 or false} end
  prev=prev or {};poses[k]=prev;prev.buried=buried
  prev.id,prev.scale,prev.x,prev.y,prev.z,prev.a,prev.b,prev.c,prev.w=id,scale,p.x,p.y,p.z,q.x,q.y,q.z,q.w
  if obj and scale then
    S.scales800=S.scales800 or {}
    local id=S.objects[k]
    local applied=S.scales800[id]
    if not applied or math.abs(applied-scale)>=.0004 then
      obj:setScale(k:match("wear068Shoulder$") and vec3(scale,scale,scale) or vec3(1,1,scale))
      S.scales800[id]=scale
    else prev.scale=applied end
  end
  if obj then obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w) end
end

local function slot(i,seal)
  -- Adjacent rows have a 570 mm pitch. Stagger the 596 mm strips.
  if seal then return slot(i)+S.rot*vec3(math.floor(i/2)%2==0 and -.04 or .04,0,0) end
  if i>=8 then return S.bench+S.rot*vec3(i%2==0 and -.223 or .223,-1.04-math.floor((i-8)/2)*.57,.003) end
  if i==7 then return S.bench+S.rot*vec3(.223,.90,.003) end
  return S.bench+S.rot*vec3(i<=3 and -.223 or .223,((i-1)%3-1)*.45,.003)
end
-- The gasket lies flat on the bench. On the engine its upper edge follows
-- the valve-cover side of the inclined intake rail, including on the stand.
local function sealPose241(state,q,side)
  -- Head origin x=162.1, z=-216.9 plus the 4 mm deck spacer. The mating
  -- plane is at -106 in head space. Lift 0.06 mm to avoid coplanar faces.
  local p=state.mount+q*vec3(side*(.1621+(.0505-.10606)*math.sqrt(.5)),0,
                           -.2169+(.0505+.10606)*math.sqrt(.5))
  local r=quatFromEuler(0,side*math.pi/4,0)*q
  if side<0 then r=quatFromEuler(0,0,math.pi)*r end
  return p,r
end
-- Share one seat transform between the fitted mesh and the in-hand preview.
-- A missing part can have a valid seat even when no dummy mesh was spawned.
function M.seat130(state,k,frame)
  local h=height[k]
  if not h or not state.mount then return end
  local q=frame or state.engineFrame180 or state.transfer and state.transfer.rot or state.rot
  if A.seals[k] then
    local pos,rot=sealPose241(state,q,A.seals[k])
    return pos,rot,1
  end
  local scale=h>=0 and (state.stack800 or 1) or 1
  local rise=h>=0 and ((state.rise120 or 0)+(state.twin900 and .138 or 0)) or 0
  return state.mount+q*vec3(0,0,h*scale+rise),q,scale
end
-- Project onto the actual 59 x 596 mm gasket face, including both beads
-- and the web between ports. Keep adjacent loose strips distinct.
function M.sealAim241(state,id,eye,f,loose)
  local p,r
  if loose then
    p=state.pos[id]
    r=state.rot*quatFromEuler(0,0,state.data.yaw[id] or 0)
  else
    p,r=sealPose241(state,state.engineFrame180 or state.rot,A.seals[id])
    local normal=r*vec3(0,0,1)
    local facing=-f:dot(normal)
    if facing>.001 then
      local v=eye-p
      local depth=(v:dot(normal)-.0013)/facing
      local hit=v+f*depth
      local x,y=r*vec3(1,0,0),r*vec3(0,1,0)
      local across=hit:dot(x)
      local edge=x*math.max(-.0295,math.min(.0295,across))
      -- At grazing angles an imperceptible move can shift the ray/plane
      -- crossing by a metre. Project onto the visible edge instead.
      if math.abs(across)>.0295 then
        local lateral=y-f*y:dot(f)
        local along=(v-normal*.0013-edge):dot(lateral)/math.max(.00001,lateral:dot(lateral))
        local point=p+normal*.0013+edge+y*math.max(-.298,math.min(.298,along))
        return point,(point-eye):dot(f)
      end
      return p+normal*.0013+edge+y*math.max(-.298,math.min(.298,hit:dot(y))),depth
    end
  end
  local axis=r*vec3(0,1,0)
  local across=axis-f*axis:dot(f)
  local origin=p+r*vec3(loose and 0 or .0265,0,.0013)
  local y=(eye-origin):dot(across)/math.max(.00001,across:dot(across))
  return origin+axis*math.max(-.292,math.min(.292,y))
end
local fittings={"fuel","pump","throttle","vacuum"}
local names={fuel="Fuel union",pump="Supply end",throttle="Throttle clip",vacuum="Vacuum hose"}
local ends={fuel=vec3(.132,.134,.072),pump=vec3(.20,.362,.030),throttle=vec3(.166,0,.047),vacuum=vec3(.125,-.143,.052)}
function M.fittingPose142(state,k,q,up,hidden)
  local d=state.data
  local pos=state.mount+q*ends[k]+up*(k=="pump" and 0 or state.rise120 or 0)
  if k=="fuel" and not d.links.pump then
    return d.bay1000 and hidden or state.bench+state.rot*vec3(-.25,.78,.069),state.rot
  end
  if d.links[k] or k=="pump" then return pos,q end
  -- Keep the far end fixed. Park the clip and hose outboard of the cleaner.
  local pivot=k=="fuel" and vec3(.068,.228,-.042) or k=="throttle" and vec3(.066,-.228,-.064) or vec3(-.09,-.169,-.061)
  local r=quatFromEuler(k=="fuel" and .22 or .06,0,k=="fuel" and -.33 or .29)*q
  return pos+q*pivot-r*pivot,r
end
local lamp
local function project240(v,d,q,hidden)
  if S.id and shadetree_direct1000 then shadetree_direct1000.prepare(S) end
  shadetree_spark.position(S,spawnProp,move,q)
  if not S.road170 then shadetree_stand.position(S,v,spawnProp,move) end
  if S.centre then
    shadetree_service.position(S,spawnProp,move,q)
    shadetree_surgery.position(S,spawnProp,move,q)
    shadetree_shortblock.position(S,spawnProp,move,q)
    if extensions then require("stgServiceWear513").seep(S,spawnProp,move,q) end
    if shadetree_handling then shadetree_handling.position(S,spawnProp,move) end
    if shadetree_maintenance then shadetree_maintenance.position(S,spawnProp,move,q) end
    if shadetree_battery130 then shadetree_battery130.position(S,spawnProp,move,q,v) end
    if shadetree_finish then shadetree_finish.position(S,spawnProp,move) end
    if shadetree_installed then shadetree_installed.work(S,spawnProp,move,q) end
    -- A blower moves the active carb after the first positioning pass.
    if shadetree_bench900 then
      local k=A.installed(d)
      if k then shadetree_bench900.place(S,k,S.pos[k],q,S.stack800,spawnProp,move,hidden) end
      if shadetree_bench900.mount180 then
        shadetree_bench900.mount180(S,q,spawnProp,move,hidden)
        local carb=shadetree_metering900 and shadetree_metering900.rebuild065
        if carb then carb.render(S,k,q,spawnProp,move,hidden) end
      end
    end
    if shadetree_motion806 then shadetree_motion806.details(S,spawnProp,move,q) end
    if not S.road170 and shadetree_decor500 then shadetree_decor500.position(S,spawnProp,move,lamp) end
    if S.id and shadetree_undercar then
      if S.air120 and v then
       local up=v:getDirectionVectorUp():normalized()
       S.air120.mount=v:getPosition()+v:getNodePosition(S.node)-up*.130
       shadetree_undercar.position(S.air120,spawnProp,move,quatFromDir(v:getDirectionVector():normalized(),up))
      else shadetree_undercar.position(S,spawnProp,move,q) end
      if shadetree_posture155 and shadetree_posture155.board160 then shadetree_posture155.board160(S,spawnProp,move) end
      if shadetree_undercar.hideBare then shadetree_undercar.hideBare(link1000.held(),v) end
      if shadetree_handling700 then shadetree_handling700.position(S,spawnProp,move) end
      if shadetree_coach600 and shadetree_coach600.position then
        local before=S.stats805.moved
        S.panels180=true
        shadetree_coach600.position(S,v,spawnProp,move)
        S.panels180=nil
        S.panelMoves502=S.stats805.moved-before
      end
    end
    if S.id and shadetree_diagnosis then shadetree_diagnosis.position(S,spawnProp,move,q)
    elseif S.loft130 and shadetree_diagnosis and shadetree_diagnosis.park350 then shadetree_diagnosis.park350(S,spawnProp,move) end
    end
 if S.id and shadetree_direct1000 then shadetree_direct1000.finish(S) end
end
local function position(v,dt806)
  if shadetree_bay1000 and shadetree_bay1000.inspect140 then shadetree_bay1000.inspect140.state(S) end
  S.fluidReading130=reading
  S.hood180=nil
  if v and not S.transfer and shadetree_coach600 and shadetree_coach600.hood(S.data)~=0 then
    S.hood180=M.raisedHood180(v) and "open" or "closed"
  end
  if not S.road170 and shadetree_bench900 then shadetree_bench900.office(S,S.centre,spawnProp,move) end
  if S.truck700 then
    S.mount=S.centre+S.rot*vec3(0,1.33,1)
    if not S.inactive700 and gameplay_walk.isWalking() and v then v:setActive(0);S.inactive700=true end
    if not S.road170 and shadetree_decor500 then shadetree_decor500.position(S,spawnProp,move,lamp) end
    return
  end
  local signature=table.concat({S.data.catalog900 and S.data.catalog900.intake or 0,S.data.catalog900 and S.data.catalog900.carb or 0,S.data.loc.dual,S.data.serial or 0,S.data.aux and S.data.aux.fitted.pump or 0,S.spray and S.spray.color or 0,cond180.signature(S.data)},":")
  if S.visuals and (S.visualChange or S.visualSignature~=signature) then
    S.visualChange=nil;S.visualSignature=signature
    for k,x in pairs(S.visuals) do
      local now=x[1]
      if shadetree_installed.mutable(now) then now=shadetree_installed.model(S,k,now) end
      if cond180.tracks(now) and k:sub(1,3)~="bay" then now=cond180.mesh(now,cond180.live(S.data,k,now)) end
      if now~=x[2] then
        local old=scenetree.findObjectById(S.objects[k])
        if old then old:delete() end
        S.objects[k]=nil;spawnProp(k,x[1])
        if S.lengths then S.lengths[k]=nil end
        S.standStage=nil
      end
    end
  end
  local d=S.data
  local up=v and v:getDirectionVectorUp():normalized() or z
  local q=v and quatFromDir(v:getDirectionVector():normalized(),up) or S.rot
  if v then S.mount=v:getPosition()+v:getNodePosition(S.node)-up*(S.centre and .130 or .072) end
  -- Where the engine sits in the car, also while the engine is out of it.
  S.carBay181=v and {mount=S.mount,q=q} or nil
  if S.transfer then S.mount=S.transfer.mount;q=S.transfer.rot or S.rot;up=q*z end
  if shadetree_motion806 then q=shadetree_motion806.step(S,q,dt806,reading);up=q*z end
  -- Match native400 mounted carb and air cleaner clearance.
  S.twin900=shadetree_catalog900 and shadetree_catalog900.twin(d)
  S.stack800=not S.twin900 and S.centre and not S.transfer and not (shadetree_performance and shadetree_performance.raised and shadetree_performance.raised(d)) and .62 or 1
  S.rise120=(shadetree_street120 and shadetree_street120.rise(d) or 0)+(shadetree_performance and shadetree_performance.wet186 and shadetree_performance.wet186.rise(d) or 0)
  local hidden=S.bench-z*20
  local twinPorts=S.twin900 and d.loc.quad==0 and d.catalog900.carb~=11
  move("ports",not twinPorts and A.installed(d) and S.mount+up*S.rise120 or hidden,q)
  if twinPorts and not S.objects.twinPorts180 then spawnProp("twinPorts180","twinPorts180",true) end
  if S.objects.twinPorts180 then move("twinPorts180",twinPorts and S.mount+up*S.rise120 or hidden,q) end
  for _,k in ipairs(fittings) do
    local pos,r=M.fittingPose142(S,k,q,up,hidden)
    if S.transfer and not A.installed(d) and k~="fuel" and k~="pump" then pos=hidden end
    if k=="pump" and d.aux and d.aux.fitted.pump==0 and not (shadetree_efi120 and shadetree_efi120.replaces(d,"pump")) then pos=hidden end
    S.pos[k]=pos
    move(k,pos,r)
  end
  for _,k in ipairs(parts) do
    local n=d.loc[k]
    local p,r
    local scale=1
    -- Named garages have a toolbox. Older saves still list this ratchet.
    if k=="ratchet" and S.rear1000 or n==-2 and shadetree_bay1000 and shadetree_bay1000.hidden(d,k) then p=hidden;r=S.rot
    elseif n==0 then p,r,scale=M.seat130(S,k,q)
    elseif n==-1 and (not v or S.hand~=k and shadetree_crew100 and shadetree_crew100.on()) then p=hidden;r=S.rot
    elseif n==-1 then
      local forward=core_camera.getForward()
      local right=forward:cross(z):normalized()
      p=core_camera.getPosition()+forward*d.distance+right*.20-z*.22
      if shadetree_feel805 then p=shadetree_feel805.grip(S,k,p) end
      r=quatFromEuler(0,0,d.yaw[k])*quatFromDir(vec3(forward.x,forward.y,0):normalized(),z)
      if S.view140 then p,r=shadetree_bay1000.inspect140.pose(S,k,p,r) end
    elseif n==-2 then p=S.bench+S.rot*vec3(unpack(d.floor[k]));r=S.rot*quatFromEuler(0,0,d.yaw[k])
    else p=slot(n,A.seals[k]);r=S.rot*quatFromEuler(0,0,d.yaw[k]) end
    if k=="lid" and n==0 and shadetree_motion806 and shadetree_motion806.rattle then p,r=shadetree_motion806.rattle(S,k,p,r) end
    if k=="nut" and n==0 then
      p=p+up*(3-d.wing)*.002
      -- Twin nuts share one mesh. Rotate neither around the center of the runner.
      if not S.twin900 then r=quatFromEuler(0,0,d.wing*1.6)*q end
    end
    if k=="nut" and d.captive1000 and S.pos.lid then p=S.pos.lid+z*.020 end
    S.pos[k]=p
    move(k,p,r,scale)
    if A.seals[k] and shadetree_systems and shadetree_systems.cool550 then
      local witness="intakeLeak550_"..k
      local torn=shadetree_systems.cool550.fault(d,k)
      if torn and not S.objects[witness] then spawnProp(witness,"cool550Intake",true) end
      if S.objects[witness] then move(witness,torn and p or hidden,r) end
    end
    if (n~=0 or not S.centre) and A.defs[k] and shadetree_bench900 then shadetree_bench900.place(S,k,p,r,scale,spawnProp,move,hidden) end
    if k=="iron" or k=="dual" then
      -- Cast aftermarket runner bosses stand 24 mm above the supplied rails.
      local aftermarket=k=="dual" and d.catalog900 and d.catalog900.intake>1
      local seat=aftermarket and .048 or .024
      local railX=aftermarket and .15 or .136
      for i=1,8 do
        local key=(k==(A.manifold(d) or "iron") and "rail" or "offRail")..i
        local turns=n==0 and d.rail[i] or 0
        S.pos[key]=p+r*vec3(i<=4 and -railX or railX,((i-1)%4-1.5)*.137,seat+(3-turns)*.005)
        move(key,S.pos[key],quatFromEuler(0,0,turns*1.7)*r,1.13)
      end
    elseif A.defs[k] then
      for i=1,4 do
        local current=A.installed(d) or "carb"
        local spare=current=="carb" and "sport" or "carb"
        local key=(k==current and "bolt" or k==spare and "spare" or "extra")..i
        -- Four captive fasteners on the linked pair use the two outer corners per body.
        local offset=stud[i]
        if k=="quad" and S.twin900 and d.catalog900.carb~=11 then
          offset=offset+vec3(0,offset.y>0 and .139 or -.139,0)
        end
        S.pos[key]=p+r*(offset+z*(scale-1)*offset.z+z*(3-(n==0 and d.bolts[i] or 0))*.0045)
        move(key,S.pos[key],quatFromEuler(0,0,(n==0 and d.bolts[i] or 0)*1.7)*r,1.09)
        local lift=(3-(n==0 and d.bolts[i] or 0))*.0045
        move(key.."Stud",S.pos[key]-r*(z*lift),r,1.09)
      end
    end
  end
  if S.centre and not S.transfer then
   if not S.objects.revbox900 then spawnProp("revbox900") end
   move("revbox900",S.mount,q)
  elseif S.objects.revbox900 then move("revbox900",hidden,q) end
  local oldTop,oldBottom=S.surgery,S.shortblock
  if S.carry and not (oldTop or oldBottom or S.ignition or S.service) then
   S.surgery=S.carry.kind<=2
   S.shortblock=S.carry.kind>2
  end
  local ok,err=pcall(project240,v,d,q,hidden)
  if not ok then
   if shadetree_direct1000 and shadetree_direct1000.restore240 then shadetree_direct1000.restore240(S) end
   S.surgery,S.shortblock,S.ready1000=oldTop,oldBottom,nil
   error(err,0)
  end
  S.surgery,S.shortblock=oldTop,oldBottom
  S.panels180="loose"
  if S.centre and shadetree_bay1000 then shadetree_bay1000.position(S,spawnProp,move) end
  if S.centre and not S.road170 and shadetree_surface280 then shadetree_surface280.position(S,spawnProp,move) end
  S.panels180=nil
  if shadetree_roadside170 then shadetree_roadside170.position(S,v,q,spawnProp,move,lamp) end
end
local function has353(tree)
  if type(tree)~="table" then return false end
  if tree.chosenPartName==platform.engine then return true end
  for _,child in pairs(tree.children or {}) do
    if has353(child) then return true end
  end
  return false
end
lamp=function(name,p,radius,brightness,color)
  local light=createObject("PointLight")
  if not light then return end
  light:registerObject((S.prefix or "STG353_")..name)
  scenetree.MissionGroup:addObject(light)
  S.objects[name]=light:getID()
  light:setField("radius",0,tostring(radius))
  if name=="west155" or name=="north155" or name=="tasklight" or name=="worklight" or name=="benchlight" or name=="buildLamp" or name=="strip130" or name=="shelf130" or name=="cabinet130" or name=="stand805" or name=="entrylight" or name=="bin100" or name=="wall100" or name=="rear100" then
    S.switched900=S.switched900 or {}
    S.switched900[name]=brightness
    -- A circuit that is off keeps level 0, so switch 904 and decor respect it.
    if M.fitout095.dark(S,name,brightness) then S.switched900[name]=0;brightness=0 end
    if S.data and S.data.business and S.data.business.dark900 then brightness=0 end
  end
  light:setField("brightness",0,tostring(brightness))
  light:setField("color",0,color)
  light:setField("castShadows",0,"0")
  light:setPosition(p)
end
function M.worklight155()
 if not S or not S.mount or not S.objects then return false,"Walk closer to the engine" end
 local v=(S.port155 or 0)%3+1
 local pos=S.mount+S.rot*vec3(v==1 and -.52 or .52,.29,.52)
 if not S.objects.port155 then lamp("port155",pos,1.88,0,".95 .98 1 1");spawnProp("portable155");spawnProp("cord155") end
 local obj=S.objects.port155 and scenetree.findObjectById(S.objects.port155)
 if not obj then return false,"Light unavailable" end
 S.port155=v
 obj:setField("brightness",0,v==3 and "0" or "1.04")
 obj:setPosition(pos)
 local start=v==3 and pos-z*50 or pos+z*.07
 move("portable155",start,S.rot)
 move("cord155",S.road170 and S.centre or start+z*.067,S.rot,v==3 and 1 or math.max(.2,(S.centre or S.mount).z+6.5-start.z))
 S.lampMount155=vec3(S.mount)
 return true,({"Work light   /   left","Work light   /   right","Work light off"})[v]
end
local function shopStats()
  if shadetree_strip and shadetree_strip.isAlder() then
    local runs,best=shadetree_strip.history()
    if best and runs[1] then return string.format("Alder   /   Last %.3f s   /   Best %.3f s",runs[1].quarter,best.quarter) end
    return "Alder   /   Ctrl Shift J at the strip"
  end
  local data=read("settings/shadetree_runs_v1.json")
  local best,last
  if type(data)=="table" and type(data.runs)=="table" then
    for _,run in ipairs(data.runs) do
      if type(run)=="table" and type(run.quarter)=="number" then
        last=run.quarter
        best=math.min(best or last,last)
      end
    end
  end
  return best and string.format("1/4 mile   Last %.3f s   /   Best %.3f s",last,best) or "No runs yet   /   Close shop and arm Ctrl Shift J"
end
-- Sliding sections move along the jamb and curl under the ceiling.
local travel,target=2.96,2.96
local trial
-- Collision belongs to the home, not the per-frame workshop prop list.
local function removeTrial()
 if not trial then return end
 for _,id in pairs(trial) do
  local obj=scenetree.findObjectById(id)
  if obj then obj:delete() end
 end
 trial=nil
 be:reloadCollision()
end
local function solid901(key,p)
 local q=home.rot
 local o=createObject("TSStatic")
 o:setField("shapeName",0,folder.."stg_"..key..".dae")
 local dedicated=key=="walls130" or key=="bench901" or key=="door901"
 o:setField("collisionType",0,dedicated and "Collision Mesh" or "Visible Mesh Final")
 o:setField("isRenderEnabled",0,"0")
 o:setField("castShadows",0,"0")
 o:setField("decalType",0,"None")
 o:registerObject("STG353_"..key)
 scenetree.MissionGroup:addObject(o)
 o:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
 o:setRenderEnabled(false)
 trial[key]=o:getID()
end
function M.walls()
 if trial then
  if managed800() or named800() then return true end
  removeTrial();note("Wall collision off");return false
 end
 if not home then note("Pin a bay first");return false end
 trial={}
 solid901(shadetree_loft130 and shadetree_loft130.inside(home.centre) and "walls130" or "walls1000",home.centre)
 if not (shadetree_loft130 and shadetree_loft130.inside(home.centre)) then solid901("bench901",home.bench-z*.9) end
 be:reloadCollision()
 return true
end
local function sections(objects,centre,rot)
  local radius=.36
  for i=1,10 do
    local obj=scenetree.findObjectById(objects["shutter"..i])
    if obj then
      local s=travel+(i-.5)*.27-2.28
      local a=math.min(math.pi*.5,math.max(0,s/radius))
      local c,b=math.cos(a),math.sin(a)
      local y=-4.37+radius*(1-c)+math.max(0,s-radius*math.pi*.5)
      local h=2.28+radius*b+math.min(0,s)
      local p=centre+rot*vec3(0,y,h)
      local q=quatFromDir(rot*vec3(0,c,-b),rot*vec3(0,b,c))
      obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
    end
  end
end
local function garageScene()
  if S and S.centre and not S.road170 then return S.objects,S.centre,S.rot end
  if parked and home then return parked,home.centre,home.rot end
end
local function relative(v,centre,rot)
  local d=v:getPosition()-centre
  return d:dot(rot*vec3(1,0,0)),d:dot(rot*vec3(0,1,0)),d.z
end
function M.door()
  if home and shadetree_loft130 and shadetree_loft130.inside(home.centre) then return false end
  local objects,centre,rot=garageScene()
  local v=be:getPlayerVehicle(0)
  if not objects or not v or (v:getPosition()-centre):length()>18 then
    note("Move closer to the garage");return false
  end
  local x,y=relative(v,centre,rot)
  if managed800() and target>0 then
    for _,car in activeVehiclesIterator() do
      if car:getJBeamFilename()~="unicycle" then
        local ax,ay,ah=relative(car,centre,rot)
        if math.abs(ax)<3.4 and math.abs(ay+4.4)<3.15 and math.abs(ah)<3 then
          note("Move the vehicle clear of the door");return false
        end
      end
    end
  elseif target>0 and math.abs(x)<3.7 and math.abs(y+4.4)<3.55 then
    note("Clear the doorway first");return false
  end
  target=target>0 and 0 or 2.96
  if shadetree_spark then shadetree_spark.sound("door") end
  note(target>0 and "Opening bay" or "Closing bay")
  return true
end
local function garageTick(dt)
  local objects,centre,rot=garageScene()
  if shadetree_bay and shadetree_bay.marker then shadetree_bay.marker(centre,rot) end
  if not objects then return end
  if shadetree_health and shadetree_health.clock then shadetree_health.clock(objects,centre,rot,dt,S and S.data or record) end
  local car=be:getPlayerVehicle(0)
  if car and debugDrawer then
    local x,y,h=relative(car,centre,rot)
    if (not managed800() or not gameplay_walk.isWalking()) and math.abs(h)<3 and math.abs(x)<4 and y>-16 and y<-.85 then
      if y>-7.9 or car:getVelocity():length()>.25 then target=2.96 end
    end
    if objects==parked and car:getJBeamFilename()==platform.id and math.abs(h)<2 and math.abs(x)<6 and y>-24 and y<4 then
      local aligned=car:getDirectionVector():dot(rot*vec3(0,1,0))>.96
      local centred=math.abs(x)<.56 and math.abs(y)<.85
      local ready=aligned and centred and car:getVelocity():length()<.25
      local color=ready and ColorF(.21,1,.63,.9) or ColorF(1,.78,.18,.95)
      -- The freight shed threshold is 14 m behind the parking cross.
      -- Continue the existing guide just outside it during approach only.
      local approach=y< -8 and shadetree_loft130 and shadetree_loft130.inside(centre)
        and (not record or not shadetree_learning210 or shadetree_learning210.level(record)~=3)
      for _,sign in ipairs({-1,1}) do
        for i=approach and -20 or -8,2 do
          debugDrawer:drawSphere(centre+rot*vec3(sign*1.25,i,.055),.04,color)
        end
      end
      local msg=ready and (managed800() and "Home   /   Step out to work" or "Home   /   Ctrl Shift G to work") or not aligned and "Home   /   Park nose first"
        or centred and "Home   /   Stop" or math.abs(x)>.56 and string.format("Home   /   %.1f m off centre",math.abs(x))
        or string.format("Home   /   %s %.1f m",y>0 and "Back up" or "Forward",math.abs(y))
      if approach then
        local f=car:getDirectionVector()
        local projected=x+math.max(0,-14-y)*f:dot(rot*vec3(1,0,0))
        msg=not aligned and "Face the bay" or math.abs(projected)<.38 and "Follow the dots" or
          string.format("Line up %.1f m %s",math.abs(projected),projected>0 and "left" or "right")
      end
      debugDrawer:drawTextAdvanced(centre+rot*vec3(0,approach and -12 or 3.85,1.85),msg,color,true,false,ColorI(16,21,25,220))
    end
  end
  if home and (managed800() or named800()) and not trial then M.walls() end
  if trial and home and not (shadetree_loft130 and shadetree_loft130.inside(home.centre)) then
    if target==0 and travel==0 and not trial.door901 then
      solid901("door901",home.centre);be:reloadCollision()
    elseif target>0 and trial.door901 then
      local o=scenetree.findObjectById(trial.door901)
      if o then o:delete() end
      trial.door901=nil;be:reloadCollision()
    end
  end
  if travel~=target and not (shadetree_loft130 and shadetree_loft130.inside(centre)) then
    travel=travel+math.max(-dt*2.4,math.min(dt*2.4,target-travel))
    sections(objects,centre,rot)
  end
end


local function furniture(centre)
  local rot=S.rot
  local function base(k)
   return S.loft130 and centre+rot*shadetree_loft130.offset(centre,k) or centre
  end
  spawnProp("hooks");move("hooks",S.bench,rot)
  if centre then
    if shop then shop.place(S,centre,spawnProp,move,S.data) end
    spawnProp("bench700",S.loft130 and "wash170" or "bench700");move("bench700",centre,rot)
    if shadetree_bench900 then shadetree_bench900.office(S,centre,spawnProp,move) end
    if not S.loft130 then spawnProp("office700");move("office700",base("office"),rot) end
    if not S.loft130 then spawnProp("fascia700");move("fascia700",centre,rot) end
    if not S.loft130 then spawnProp("alder805");move("alder805",centre,rot) end
    lamp("reading805",base("counter")+rot*vec3(1.07,3.52,1.31),1.18,.66,"1 .86 .64 1")
    lamp("stand805",centre+rot*vec3(-1.38,1.52,1.99),2.45,1.27,"1 .90 .79 1")
    if not S.loft130 then lamp("officeLamp",base("office")+rot*vec3(-10.68,.12,2.51),4.5,1.55,"1 .84 .67 1") end
    lamp("washLamp",centre+rot*(S.loft130 and vec3(-5.78,6.35,2.31) or vec3(-6.62,-6,2.31)),3.1,1.37,".81 .91 1 1")
      spawnProp("garage",S.loft130 and "warehouse130" or "garage1000")
    lamp("buildLamp",centre+rot*vec3(.89,6.45,2.72),4.7,1.4,"1 .92 .81 1")
    move("garage",centre,rot)
    if S.loft130 then
      shadetree_furniture140.spawn(S,spawnProp,move)
      lamp("bin100",centre+rot*vec3(-4.30,-1.55,3.02),5.2,1.35,".95 .97 1 1")
      lamp("wall100",centre+rot*vec3(5.05,-.55,2.98),4.6,1.25,"1 .95 .87 1")
      lamp("rear100",centre+rot*vec3(-4.30,2.60,3.02),4.8,1.2,".95 .97 1 1")
      lamp("north155",centre+rot*vec3(-1.74,6.05,2.21),2.45,1.03,"1 .84 .65 1")
      lamp("west155",centre+rot*vec3(3.81,4.14,2.36),2.85,1.18,"1 .91 .78 1")
      shadetree_gantry140.draw(S,spawnProp,move)
    end
    spawnProp("shop130",S.loft130 and "shedTrim130" or "shop130");move("shop130",centre,rot)
    lamp("strip130",centre+rot*vec3(.87,6.76,2.10),1.52,.78,".96 .96 1 1")
    lamp("shelf130",centre+rot*vec3(3.72,6.17,1.94),1.92,.68,"1 .88 .68 1")
    lamp("cabinet130",base("chest")+rot*vec3(4.02,-.72,2.08),1.68,.56,".86 .94 1 1")
    if not S.loft130 and shadetree_health and shadetree_health.decor then shadetree_health.decor(centre,rot,spawnProp,move) end
    spawnProp("switch900",S.loft130 and "switchMain184" or nil);move("switch900",centre+rot*vec3(S.loft130 and 4.19 or 2.86,S.loft130 and -3.59 or -4.335,S.loft130 and 1.48 or 1.643),rot)
    if not S.loft130 then
    spawnProp("loadCell")
    move("loadCell",base("cell")+rot*vec3(-5.60,-.85,0),rot)
    lamp("cellLamp",base("cell")+rot*vec3(-5.6,-1.7,2.66),4.7,1.58,"1 .94 .82 1")
    end
    if not home then travel,target=2.96,2.96 end
    if not S.loft130 then
    for i=1,10 do
      spawnProp("shutter"..i,i==1 and "door_bottom" or i==4 and "door_stripe" or "door_slat")
    end
    sections(S.objects,centre,rot)
    end
    lamp("service600",centre+rot*(shadetree_coach600.parkingPoint(S.loft130,"bayCar")+vec3(0,.84,3.14)),5.3,1.95,"1 .92 .8 1")
    lamp("owned600",centre+rot*(shadetree_coach600.parkingPoint(S.loft130,"parkCar")+vec3(0,-.08,3.14)),5.3,1.83,".8 .92 1 1")
    lamp("tires600",centre+rot*vec3(3.42,-5.36,2.43),3.5,1.2,"1 .92 .81 1")
    lamp("entrylight",centre+rot*vec3(0,-3.85,2.36),4.8,1.28,"1 .84 .67 1")
    lamp("tasklight",centre+rot*vec3(-1.68,1.66,2.48),4.2,1.14,".85 .93 1 1")
    -- The old recovery panel would cover the air filter on the open worktop.
    -- The shed already offers individual recovery on the laptop.
    if not S.loft130 then S.panel=centre+rot*vec3(4.155,.62,1.30) end
    S.stats=shopStats()
    lamp("worklight",centre+rot*vec3(.95,1.55,2.30),4.3,1.45,"1 0.93 0.83 1")
    lamp("benchlight",centre+rot*vec3(3.12,.40,2.64),4.6,1.15,"0.86 0.92 1 1")
  end
  if centre and shadetree_bay then
    shadetree_bay.place(S,centre,spawnProp,move,lamp)
    M.fitout095.place(S,spawnProp,move,lamp)
    if shadetree_handling and S.data then shadetree_handling.position(S,spawnProp,move) end
    S.inTransit=S.data and shop.remaining(S.data)>0
  end
  spawnProp("tray");move("tray",S.bench,rot)
  if not S.loft130 then
    spawnProp("bench");move("bench",S.bench,rot)
    spawnProp("annex");move("annex",S.bench,rot)
  end
end
local function triple(v) return {v.x,v.y,v.z} end
local function point(a)
  if type(a)~="table" or #a~=3 then return end
  for i=1,3 do if type(a[i])~="number" or not (math.abs(a[i])<1e6) then return end end
  return vec3(a[1],a[2],a[3])
end
local function loadHome()
  if homePath or managed800() or named800() then return end
  local level=getCurrentLevelIdentifier()
  if not level or level=="" or getMissionFilename()=="" then return end
  homePath="settings/shadetree_home_"..level:lower():gsub("[^%w_-]","_")..".json"
  if not FS:fileExists(homePath) then return end
  local data=read(homePath)
  if type(data)~="table" or data.schema~=1 or not data.enabled then return end
  local c,b,f=point(data.centre),point(data.bench),point(data.forward)
  if not c or not b or not f or (b-c):length()>5 or math.abs(f.z)>.01 or math.abs(f:length()-1)>.01 then return end
  home={centre=c,bench=b,rot=quatFromDir(f:normalized(),z)}
end
function M.pin()
 if S and S.road170 then note("Park in the bay first");return false end
  if not S or not S.centre then note(managed800() and "Park and step out first" or "Open a garage with Ctrl Shift G first");return false end
  if auto800 and home and (S.chest095 or S.truck700 or S.air120 or S.liftBase or S.transfer or S.lifting) then
    note("Finish or lower the project before moving the garage");return false
  end
  if not homePath then note("Level unavailable");return false end
  local data={schema=1,enabled=not home}
  if data.enabled then
    data.centre=triple(S.centre)
    data.bench=triple(S.bench)
    data.forward=triple(S.rot*vec3(0,1,0))
  end
  local ok,result=pcall(jsonWriteFile,homePath,data,true)
  if not ok or result==false or not equal(data,read(homePath)) then
    note("Could not save garage location");return false
  end
  if not data.enabled then removeTrial() end
  link1000.unghost()
  home=data.enabled and {centre=S.centre,bench=S.bench,rot=S.rot} or nil
  if managed800() or named800() then
    if not home then note("Garage unpinned. Drive to a clear location, then Ctrl Shift G to place.") end
  else note(home and "Garage saved here   /   Ctrl Shift P to unpin" or "Garage unpinned   /   close to move") end
  return true
end
local function spawnAssembly(data)
  for _,k in ipairs(parts) do
    spawnProp(k,A.seals[k] and "seal" or nil)
    if data.loc[k]==-1 then S.hand=k end
  end
  for _,prefix in ipairs({"bolt","spare","extra"}) do
    for i=1,4 do
      spawnProp(prefix..i,"flange180")
      spawnProp(prefix..i.."Stud","stud180")
    end
  end
  for i=1,8 do spawnProp("rail"..i,"hex105");spawnProp("offRail"..i,"hex105") end
  for _,k in ipairs(fittings) do spawnProp(k,({fuel="feed105",vacuum="vac105",throttle="clip105"})[k]) end
  spawnProp("ports")
end
local function displayHome()
  if parked or not home or S then return end
  (extensions and require("stgPaint180") or dofile("mod/lua/common/stgPaint180.lua")).load()
  S={prefix="STG353_parked_",objects={},bench=home.bench,rot=home.rot,rear1000=managed800() or named800()}
  local d=loadRecord()
  S.data=d
  S.centre=home.centre
  S.loft130=shadetree_loft130 and shadetree_loft130.inside(home.centre)
  if S.loft130 then S.bench=S.centre+S.rot*vec3(4.46,1.06,.9) end
  furniture(home.centre)
  if shadetree_decor500 and d then S.centre=home.centre;shadetree_decor500.position(S,spawnProp,move,lamp);shadetree_undercar.position(S,spawnProp,move,S.rot);if shadetree_coach600 then shadetree_coach600.static(S,spawnProp,move) end end
  if d and d.service and d.service.stage~="vehicle" then
    S.centre,S.pos,S.data=home.centre,{},d
    if shadetree_stand.resume(S,nil) then
      spawnAssembly(d)
      position(nil)
    end
    parked=S.objects;M.parkedPose100=S.pose805;S=nil;return
  end
  if d then
    for _,k in ipairs(parts) do
      local n=d.loc[k]
      if not (k=="ratchet" and S.rear1000) and (n>0 or n==-2 and not (shadetree_bay1000 and shadetree_bay1000.hidden(d,k))) then
        local p=n>0 and slot(n,A.seals[k]) or S.bench+S.rot*vec3(unpack(d.floor[k]))
        spawnProp(k,A.seals[k] and "seal" or nil)
        move(k,p,S.rot*quatFromEuler(0,0,d.yaw[k]))
      end
    end
    if not d.links.pump and not d.bay1000 then
      spawnProp("fuel");move("fuel",S.bench+S.rot*vec3(-.25,.78,.069),S.rot)
    end
  end
  if S.loft130 and S.rear1000 and shadetree_stand and shadetree_stand.point183 then
    -- An engine left on the stand keeps the stand it hangs from.
    local left
    for _,x in ipairs(link1000.ghost and link1000.ghost.list or {}) do left=left or x.k=="engineStand" end
    if not left then spawnProp("engineStand");move("engineStand",shadetree_stand.point183(S),S.rot) end
  end
  if S.loft130 and d then
    -- The driver and the mechanic see the same service island.
    if shadetree_battery130 then shadetree_battery130.position(S,spawnProp,move,S.rot,nil) end
    if shadetree_handling700 then shadetree_handling700.position(S,spawnProp,move) end
    if shadetree_maintenance and shadetree_maintenance.jug350 then
     for _,k in ipairs({"oilJug","coolantJug"}) do
      local mesh="m4"..k.."130"
      local p,r=shadetree_maintenance.jug350(S,k)
      spawnProp(mesh);move(mesh,p,r)
     end
    end
    if shadetree_diagnosis and shadetree_diagnosis.park350 then shadetree_diagnosis.park350(S,spawnProp,move) end
  end
  if d and shadetree_spark then shadetree_spark.stored(S,d,spawnProp,move) end
  if d and shadetree_bay1000 then
    S.centre=home.centre
    if shadetree_roadside170 then shadetree_roadside170.home192(S,true) end
    shadetree_bay1000.position(S,spawnProp,move)
  end
  parked=S.objects;M.parkedPose100=S.pose805;M.parkedRoad192=S.road192
  S=nil
end
local pending,refresh
local function begin(v,garage,road)
  flushMeter()
  if not v or v:getJBeamFilename()~=platform.id then return false,"Choose a Barstow 353 manual" end
  if v:getVelocity():length()>.25 then return false,"Park the Barstow first" end
  local d=core_vehicle_manager.getVehicleData(v:getID()).vdata
  if not has353(core_vehicle_manager.getVehicleData(v:getID()).config.partsTree) then return false,"Requires Barstow 353" end
  local node,found
  for _,n in pairs(d.nodes) do if n.name=="airb" then node=n.cid end end
  for _,f in pairs(d.flexbodies) do if f.mesh==mesh then found=true end end
  if not node or not found then return false,"Requires the stock two-barrel intake" end
  (extensions and require("stgPaint180") or dofile("mod/lua/common/stgPaint180.lua")).load()

  local f=v:getDirectionVector()
  local rot=quatFromDir(vec3(f.x,f.y,0):normalized(),z)
  local b=road and v:getPosition()+z*.8 or v:getPosition()+v:getNodePosition(node)+rot*vec3(2.68,0,1)
  local depth=castRayStatic(b,-z,5)
  if depth>=4.99 then return false,"Park on flat open ground" end
  local data,status=loadRecord(v:getID())
  if not data then return false,status or "Cannot load this workshop" end
  local primary1000
  local serial1000=link1000.want or link1000.resume
  link1000.want,link1000.resume=nil,nil
  if serial1000 and garage and shadetree_stand1000 and data.service.stage=="vehicle" and shadetree_stand1000.selected(data)==serial1000 then
    local x=shadetree_stand1000.project(data)
    if x and A.valid(x) then
      primary1000,data=data,x
      if activeId==v:getID() then record=primary1000 end
    end
  end
  S={id=v:getID(),node=node,alpha=v:getMeshAlpha(mesh),objects={},pos={},data=data,bench=b+z*(.9-depth),rot=rot}
  S.rear1000=managed800() or named800()
  -- The post lift and the hoist stand in the first bay.
  S.bay100=shadetree_crew100 and shadetree_crew100.offset(S.id) or nil
  if shadetree_undercar then shadetree_undercar.away100=S.bay100~=nil end
  if S.rear1000 and shadetree_bay1000 then shadetree_bay1000.prepare(data) end
  S.primary1000=primary1000;S.base1000=primary1000 and link1000.copy(primary1000)
  local swap120=link1000.swap~=nil
  loadHome()
  if home then
    local off=v:getPosition()-M.spot100(v:getID())
    if swap120 then off.z=0 end
    local distance=off:length()
    if road then
      if data.service.stage~="vehicle" then S=nil;return false end
      if not shadetree_roadside170.begin(S,v) then S=nil;return false end
    elseif distance<=2.15 then
      S.bench,S.rot,S.centre=home.bench,home.rot,home.centre
      clearParked()
    elseif garage then
      S=nil
      return false,string.format("Home garage %.0f m away • park in the bay or use Ctrl Shift H",distance)
    end
  elseif garage then
    S.centre=v:getPosition()
    S.centre.z=S.bench.z-.90
    if S.bay100 then S.centre=S.centre-S.rot*S.bay100 end
  end
  if not S.road170 and S.centre and shadetree_loft130 and shadetree_loft130.inside(S.centre) then
    S.loft130=true
    S.bench=S.centre+S.rot*vec3(4.46,1.06,.9)
  end
  if data.service.stage~="vehicle" and not S.centre then S=nil;return false,"Engine detached / open the full garage" end
  if garage and shadetree_installed and not pending and not gameplay_walk.isWalking() and not shadetree_installed.ready(v) then
    local context=S;S=nil
    local ok,why=shadetree_installed.prepare(v)
    if ok then
      S=nil
      pending={delay=.35,ttl=8}
      return true,"Fitting the Shadetree engine package..."
    elseif why then note(why.." / retaining original driving visuals") end
    S=context
  end
  hold184(S.id)
  restoreShell()
  if shadetree_coach600 and data.vehicle600 then shadetree_coach600.ensure(data) end
  S.alpha=v:getMeshAlpha(mesh)
  local ready,why=shadetree_stand.resume(S,not S.primary1000 and v or nil)
  if not ready then S=nil;return false,why end
  -- Preserve the old lift's cleanup state until all early exits are past.
  link1000.unpack()
  if not road and shadetree_world700 then shadetree_world700.setup(S) end
  if not S.truck700 then spawnAssembly(data) end
  if S.transfer and not S.hand and not shadetree_bay1000 then S.service=true end
  if road and parked and M.parkedRoad192 then
    -- The car's own session draws these from here on.
    local old={}
    for k in pairs(M.parkedRoad192) do old[k]=parked[k];parked[k]=nil end
    destroy(old)
  end
  M.parkedRoad192=nil
  if not road and shadetree_roadside170 then shadetree_roadside170.home192(S) end
  if not road then
    furniture(S.centre)
    if data.business and data.business.trunk170 then data.business.trunk170.spent=nil end
  end
  position(v)
  if not S.primary1000 then v:setMeshAlpha(0,mesh,false) end
  if shadetree_visit184 and shadetree_visit184.is(S.id) then shadetree_visit184.stands(not road and S.centre and "bay" or "yard") end
  if not save() then finish();return false,"Save failed" end
  if S.centre and shadetree_installed then shadetree_installed.apply(v,S.primary1000 or S.data,true,S.primary1000~=nil) end
  if road and home then
    -- Inside the shop but not on the spot the bay works from.
    local dx,dy=relative(v,M.spot100(S.id),home.rot)
    if math.abs(dx)<3.2 and math.abs(dy)<6 then
      note(dy>1.45 and "Too far forward for the bay" or dy<-1.45 and "Not all the way in the bay" or math.abs(dx)>1.1 and "Off to one side of the bay" or "Crooked in the bay")
    end
  end
  if garage and not managed800() and not named800() then
    v:queueLuaCommand([[for _,name in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
      local latch=controller.getControllerSafe(name)
      if latch and latch.detachGroup then latch.detachGroup() end
    end]])
  end
  if shadetree_crash410 and managed800() and not (shadetree_crew100 and shadetree_crew100.ghost(S.id)) then shadetree_crash410.scan(S,v) end
  if shadetree_crew100 and shadetree_crew100.on() then shadetree_crew100.bind(S.primary1000 or S.data) end
  logmsg("Carb workshop attached "..S.id)
  return true,status or (garage and (home and "Home garage • Ctrl Shift P unpins" or "Alt T   Tools and help   /   Ctrl Shift P   Pin garage"))
end
-- What keeps you from walking over to the engine stand, in plain words. A car
-- back on the floor puts its lift tools away by itself.
function link1000.busy118()
 if S.fluids1000 and S.fluids1000.held or S.coach and S.coach.held or S.diagnosis and S.diagnosis.tool
   or S.maintenance and (S.maintenance.held or S.maintenance.pouring) then return "Set down what you're holding first" end
 if S.primary1000 then
  if S.chest095 or S.hoist140 or S.roll070 or S.crank060 or S.live062 or S.grip10 or S.hand or S.carry or S.spray or S.under or S.lifting or S.liftBase or S.settling or S.test806 then return "Free your hands first" end
  return
 end
 if S.chest095 or S.grip10 or S.hand or S.carry or S.spray then return "Set down what you're holding first" end
 if S.test806 then return "Shut your engine off first" end
 if S.hoist140 or S.roll070 then return "Wait for the hoist" end
 if S.lifting or S.settling or S.shared100 then return "Wait for the lift to stop" end
 if S.under and (S.under.hand or S.under.machine) or S.posture155 then return "Finish the job under your car first" end
end
function M.secondary1000()
 local v=vehicle()
 if not shadetree_stand1000 or not S or not S.centre or not v or S.truck700 then note("Open the full garage first");return false end
 local busy118=link1000.busy118()
 if busy118 then note(busy118);return false end
 if v:getVelocity():length()>.25 then note("Wait for the car to settle");return false end
 if S.primary1000 then
  if not save() then note("Save failed");return false end
  link1000.haunt()
  local ok,msg=link1000.leave(false,true)
  if not ok then
   for _,x in ipairs(link1000.ghost and link1000.ghost.list or {}) do S.objects[x.k]=x.id end
   link1000.ghost=nil
   note(msg or "Settle the stand project first");return false
  end
 else
  local serial=shadetree_stand1000.selected(S.data)
  if not serial then note("Choose a rack engine for the stand first");return false end
  if S.data.service.stage~="vehicle" then note("Reinstall the active engine first");return false end
  if not save() then note("Save failed");return false end
  link1000.want=serial
 end
 closeTools()
 local id=S.id
 local raised=(link1000.held().raise or 0)>.001
 link1000.swap={}
 finish()
 local ran,ok,msg=pcall(begin,v,true)
 -- Delete leftover handles even if the new garage failed to reopen.
 local pool=link1000.pool130
 link1000.pool130=nil
 for _,shape in pairs(pool or {}) do
  local obj=scenetree.findObjectById(shape.id)
  if obj then obj:delete() end
 end
 link1000.want=nil
 if link1000.swap then link1000.abandon(id) end
 if not ran then error(ok,0) end
 if ok and S and S.primary1000 then
  local g=link1000.ghost
  if g and g.serial==S.data.serial and (g.index or 0)~=0 and S.data.service.stage=="stand" and S.transfer then
   S.data.service.index=g.index;shadetree_stand.pose070(S);position(v)
  end
  link1000.unghost()
 elseif ok and S then link1000.settle() end
 if ok and not S then return true end
 note(ok and (S.primary1000 and string.format("Engine stand   /   Engine #%d",S.data.serial) or raised and "Your car   /   Still in the air" or "Your car") or msg or "Reopen the garage")
 return ok
end
-- Work on whatever you walk up to. Nothing changes hands while you hold a part.
function link1000.auto(dt)
 local g=link1000.ghost
 if g and not S.primary1000 and (S.data.service.stage~="vehicle" or shadetree_stand1000.selected(S.data)~=g.serial) then
  link1000.unghost();S.visualChange=true
 end
 link1000.rest=(link1000.rest or 0)-dt
 if link1000.rest>0 then return end
 link1000.rest=.15
 if not S.loft130 or not S.rear1000 or not S.centre or S.truck700 or not shadetree_stand1000 then return end
 if not S.primary1000 and (S.data.service.stage~="vehicle" or not shadetree_stand1000.selected(S.data)) then return end
 local v=vehicle()
 if not v or v:getVelocity():length()>.25 then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 -- A button or floor tool can be within reach before the player is
 -- beside the body. Never start a second rig on the stand projection.
 local equipment=shadetree_undercar and shadetree_undercar.equipment130(S,eye,f)
 local flat=vec3(f.x,f.y,0)
 if flat:length()<.05 then
  if not equipment then return end
 else flat=flat:normalized() end
 local function facing(p,n)
  local to=vec3(p.x-eye.x,p.y-eye.y,0)
  return to:length()<.25 or to:normalized():dot(flat)>n
 end
 local x,y=shadetree_stand.roll070.coords(S)
 local stand=S.centre+S.rot*vec3(x,y,0)
 local s=math.max(0,vec3(stand.x-eye.x,stand.y-eye.y,0):length()-.5)
 -- Distance to the body, not to its middle.
 local c,at=math.huge,nil
 for i,id in ipairs({S.id,S.bayCar or false}) do
  local car=id and scenetree.findObjectById(id)
  if car then
   local dir=car:getDirectionVector();dir=vec3(dir.x,dir.y,0):normalized()
   local side=vec3(dir.y,-dir.x,0)
   local mid=i==1 and (S.bay100 and S.centre+S.rot*S.bay100 or S.centre) or S.centre+S.rot*shadetree_coach600.parkingPoint(S.loft130,"bayCar")
   local o=vec3(eye.x-mid.x,eye.y-mid.y,0)
   local a,b=math.max(-.95,math.min(.95,o:dot(side))),math.max(-2.6,math.min(2.6,o:dot(dir)))
   local near=mid+side*a+dir*b
   local n=vec3(near.x-eye.x,near.y-eye.y,0):length()
   if n<c then c,at=n,near end
  end
 end
 local go
 if S.primary1000 then go=equipment or c<1.0 and c<s and facing(at,.35)
 else go=not equipment and s<1.0 and s<c and facing(stand,.6) end
 if not go then link1000.told=nil;return end
 if S.computer or S.tools or S.supplies or S.measure or S.orbit or S.coach or S.bench900 or S.cellOrigin or S.scan420
   or S.test806 or S.live062 or S.hold or S.flipDelay or S.snap700 or S.relocate700 or S.tripod070 or S.zoom or link1000.told=="stuck" then return end
 local hands=S.grip10 or S.hand or S.carry or S.spray or S.diagnosis and S.diagnosis.tool or S.maintenance and (S.maintenance.held or S.maintenance.pouring)
   or S.fluids1000 and S.fluids1000.held
 if hands then
  if link1000.told~="hands" then
   link1000.told="hands"
   note(S.primary1000 and "Set that down first to work on the car" or "Set that down first to work on the stand engine")
  end
  return
 end
 if link1000.busy118() then return end
 link1000.rest=.6
 if not M.secondary1000() then link1000.told="stuck" end
 return true
end
-- Friends in the garage (crew100). Everything below is idle in solo play.
function M.ghost100(id) return shadetree_crew100 and shadetree_crew100.on() and shadetree_crew100.ghost(id) or false end
function M.spot100(id)
 local o=shadetree_crew100 and shadetree_crew100.offset(id)
 return o and home.centre+home.rot*o or home.centre
end
function M.scene100()
 if S then return S.objects,S.pose805,S end
 return parked,M.parkedPose100,nil
end
function M.home100() if home then return home.centre,home.rot,home.bench end end
function M.write100(d) return persistFile(d) end
function M.leave100()
 if not S then return end
 local crew=shadetree_crew100
 crew.echo=true
 local ok,e=pcall(finish)
 crew.echo=nil
 if not ok then logmsg("Leaving a friend's car "..tostring(e)) end
end
function M.own100(d,v)
 if S or not d or not v then return end
 record=d;activeId=v:getID();dirty=false;pending310=nil
 M.reopen100,M.resync100=nil,nil
end
-- Someone else changed the record of the car that is open here.
function M.touch100(d,ops)
 if not S then
  if record==d and activeId then pending310={project=d,id=activeId} end
  return
 end
 if S.data~=d and S.primary1000~=d then return end
 if S.primary1000 then S.base1000=link1000.copy(d);return end
 link1000.unghost()
 local stage=d.service.stage
 local shown=S.transfer and S.transfer.stage or "vehicle"
 if stage~=shown or S.serial100 and S.serial100~=d.serial then M.reopen100=.05;return end
 S.serial100=d.serial
 if S.grip10 and not (d.bay1000 and d.bay1000.items[S.grip10]) then S.grip10=nil end
 S.visualChange=true;S.rest410=nil;S.dirtyBench1000=true;S.wake10=true
 M.resync100=true
end
function M.tick100(dt)
 if M.reopen100 then
  M.reopen100=M.reopen100-dt
  if M.reopen100<=0 and S and not S.hoist140 then
   M.reopen100=nil
   local v=vehicle()
   local k=shadetree_crew100.carProject(S.id)
   M.leave100()
   shadetree_crew100.want=k~=shadetree_crew100.me() and k or nil
   local ok,why=begin(v,true)
   shadetree_crew100.want=nil
   if not ok then note(why) end
  end
 elseif M.resync100 and S then
  M.resync100=nil
  local ok,why=pcall(sync)
  if not ok then logmsg("Shared sync "..tostring(why)) end
 end
end
function M.switch100(v)
 if not v or not S or pending then return false end
 if not save() then return false,"Could not save the workshop" end
 local from,crew=vehicle(),shadetree_crew100
 local want=crew.want
 crew.want=nil
 local d=S.data
 local own=from and not crew.ghost(from:getID())
 M.leave100()
 if from and own and shadetree_coach600 then shadetree_coach600.park(from,d) end
 crew.want=want
 local ok,why=begin(v,true)
 crew.want=nil
 if not ok then
  if from then crew.want=crew.carProject(from:getID());if crew.want==crew.me() then crew.want=nil end;begin(from,true);crew.want=nil end
  return false,why
 end
 return true
end
-- Roll this player's car to the bay it has just been given.
function M.move100()
 local v=shadetree_mode800.project901()
 if not v or not home then return false end
 if S and (S.grip10 or S.hand or S.carry or S.under or S.lifting or S.liftBase or S.settling or S.transfer and S.transfer.stage~="stand" or S.test806 or S.primary1000) then
  local why={};for _,k in ipairs({"grip10","hand","carry","under","lifting","liftBase","settling","transfer","test806","primary1000"}) do if S[k] then why[#why+1]=k end end
  M.stuck100=table.concat(why," ")
  return false,"Lower the car and free your hands so the cars can trade bays"
 end
 if S and not save() then return false end
 M.leave100()
 spawn.safeTeleport(v,M.spot100(v:getID())+z*.18,home.rot,true,nil,false,false,false)
 v:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 if auto800 then auto800.delay=1.2;auto800.walked=true end
 return true
end
function M.run100(what,id)
 local crew=shadetree_crew100
 crew.echo=true
 pcall(what=="run" and M.run806 or M.stop806,id)
 crew.echo=nil
end
-- A loose part changes hands only when both records still check out.
function M.give100(d,id)
 local b=d.bay1000
 local o=b and b.items[id]
 if not o then return nil,"Someone already took it" end
 if S and S.data==d and S.grip10==id or shadetree_crew100.claimed(d,id) then return nil,"That part is in someone's hands" end
 if o.cargo or o.haul390 or o.press080 or o.ticketPart080 then return nil,"That part stays with its owner" end
 b.items[id]=nil
 if not A.valid(d) then b.items[id]=o;return nil,"That part belongs to its owner's car" end
 return o
end
function M.take100(o)
 if not S or S.primary1000 or S.grip10 or S.hand or S.carry then return false,"Free your hands first" end
 local b=S.data.bay1000
 if not b then return false,"Open your own car first" end
 local id=shadetree_bay1000.key100(b)
 b.items[id]=o
 if not A.valid(S.data) then b.items[id]=nil;return false,"That part only fits its owner's car" end
 S.grip10=id;S.wake10=true;S.dirtyBench1000=true
 return save()
end
function M.back100(d,o)
 local b=d.bay1000;if not b then return end
 local id=shadetree_bay1000.key100(b)
 b.items[id]=o
end
function M.holdKey100(s)
 for k in pairs(s.meshes10 or {}) do if k:sub(1,4+#s.grip10)=="part"..s.grip10 then return k end end
end
do
 local vitals,signal,run,stop=M.vitals,M.signal806,M.run806,M.stop806
 -- The owner's or driver's game does the wearing. Others only read gauges.
 function M.vitals(id,...)
  local crew=shadetree_crew100
  if not crew or not crew.watching(id) or not record then return vitals(id,...) end
  local r,flag,later=record,dirty,pending310
  record=link1000.copy(r)
  local ok,why=pcall(vitals,id,...)
  record,dirty,pending310=r,flag,later
  if not ok then logmsg("Shared gauges "..tostring(why)) end
 end
 function M.signal806(id,x,...)
  if shadetree_crew100 and shadetree_crew100.watching(id) then if reading and activeId==id then reading.throttle806=x end;return end
  return signal(id,x,...)
 end
 function M.run806(id)
  local before=S and S.test806
  local ok=run(id)
  if ok and shadetree_crew100 and S and (S.test806 and not before or id==807) then shadetree_crew100.run(S,"run",id) end
  return ok
 end
 function M.stop806(...)
  local before=S and S.test806
  stop(...)
  if before and S and shadetree_crew100 then shadetree_crew100.run(S,"stop") end
 end
end
-- The mode owns one address per named save. Never repoint the normal Freeroam pin.
function M.home800(path)
 local address=path or "settings/shadetree_home800.json"
 if homePath~=address then
  removeTrial()
  if S then return end
  link1000.resume,link1000.want=nil,nil
  clearParked()
  home,homePath=nil,nil
  local data=read(address)
  if data and data.schema==1 and data.enabled then
   local c,b,f=point(data.centre),point(data.bench),point(data.forward)
   if c and b and f and not (shadetree_loft130 and shadetree_loft130.old(c)) and (b-c):length()<=5 and math.abs(f.z)<=.01 and math.abs(f:length()-1)<=.01 then
    home={centre=c,bench=b,rot=quatFromDir(f:normalized(),z)}
   end
  end
  homePath=address
 end
 local host=shadetree_crew100 and shadetree_crew100.home()
 -- A guest works in the host's garage. Their own address stays as saved.
 if host then home={centre=host.centre,bench=host.bench,rot=host.rot} end
 if home then return home.centre,home.rot end
end
-- The scrap man, called from the phone, at home or away.
function M.haul184()
 local bin=extensions and require("stgBin100") or dofile("mod/lua/common/stgBin100.lua")
 if S then
  local ok,msg=bin.haul(S)
  if not ok then return false,msg end
  S.visualChange=true
  if not save() then finish();return false,"Garage save failed   /   Scrap still on the pile" end
  return true,msg
 end
 if not record or not activeId then return false,"No garage open" end
 local function copy(t) if type(t)~="table" then return t end;local n={};for k,v in pairs(t) do n[k]=copy(v) end;return n end
 local before=copy(record)
 local ok,msg=bin.haul({data=record})
 if not ok then return false,msg end
 if not persist(record) then record=before;return false,"Garage save failed   /   Scrap still on the pile" end
 return true,msg
end
function M.state800()
 return S,S and S.data or record,activeId,panel
end
function M.support430(id,token,t)
 if S and shadetree_chassis then shadetree_chassis.jack350.receive(link1000.held(),id,token,t) end
end
function M.input800() return S,panel end
-- Checkpoints only write verified data. Unlike a completed work action,
-- they cannot commit a tray transfer, grant milestones or resync the V8.
-- The dev console uses the same validation, projection commit and sync as a wrench turn.
local function devSave151()
 if S then S.key=nil;S.visualChange=true;S.wake10=true;return save() end
 if not record or not activeId or not persist(record) then return false end
 pending310={project=record,id=activeId}
 M.refresh310()
 return true
end
function M.devEdit151(fn)
 local data=S and S.data or record
 if not data or S and (S.snap700 or S.wait130 or S.test806 or S.live062) then return false,"Wait for the workshop to settle" end
 local before=link1000.copy(data)
 local primary=S and S.primary1000
 local old=primary and link1000.copy(primary)
 local ok,result,why=pcall(function()
  local changed,msg=fn(data,S)
  if not changed then return false,msg end
  if not A.valid(data) or not devSave151() or S and S.held1000 then return false,"Edit rejected by the garage validator" end
  return true,msg
 end)
 if ok and result then return true,why end
 local function restore(dst,src)
  for k in pairs(dst) do if src[k]==nil then dst[k]=nil end end
  for k,v in pairs(src) do
   if type(v)=="table" and type(dst[k])=="table" then restore(dst[k],v) else dst[k]=v end
  end
 end
 restore(data,before)
 if primary then restore(primary,old);S.held1000=nil end
 if not ok then log("E","Shadetree151",tostring(result)) end
 return false,ok and why or "Could not apply edit"
end
function M.save800()
 local data=S and (S.base1000 or S.data) or record
 if not data then return false end
 local ok,saved=pcall(persist,data)
 return ok and saved==true
end
function M.autoSave800()
 if S and (S.chest095 or S.drawer095 or S.hoist140 or S.held1000 or S.hand or S.carry or S.grip10 or S.under and S.under.hand or S.coach and S.coach.held) then return nil end
 if S and shadetree_direct1000 and shadetree_direct1000.busy(S) then return nil end
 -- Rebinding and handling actions can span multiple simulation frames.
 -- Nil asks the mode to retry once the operation settles.
 if pending or M.moving700 or M.rebind or (not S and (refresh or not activeId or not record)) then return nil end
 if panel and panel.run then return nil end
 if S and (S.snap700 or S.relocate700 or S.lifting or S.settling or S.hold or S.flipDelay
    or S.spray and S.spray.on or S.maintenance and S.maintenance.pouring) then return nil end
 return M.save800()
end
function M.open800(v,path)
 if S then return S.id==v:getID(),"Workshop already open" end
 M.home800(path)
 refresh,M.rebind,pending=nil,nil,nil
 local ok,msg=begin(v,true)
 if not ok or not S then return false,msg end
 if not home and not M.pin() then finish();return false,"Could not save workshop location" end
 auto800={id=S.id,own=shadetree_visit184 and shadetree_visit184.is(S.id) and auto800 and auto800.own or S.id,delay=.5,walked=gameplay_walk.isWalking()}
 return true,msg,S.data
end
-- Developer preview only. Brings a whole customer car to the yard, or sends it home.
function M.visit184(what)
 local visit=shadetree_visit184
 if shadetree_crew100 and shadetree_crew100.on() then return false,"Single player only for now" end
 local d=S and (S.primary1000 or S.data) or record
 if not d or visit.isProjection(d) then return false,"Open your own car first" end
 local before=link1000.copy(d)
 local ok,msg
 if what=="arrive" then ok,msg=visit.arrive(d,{seed=math.random(1,2147483000)}) else ok,msg=visit.depart(d) end
 if not ok then return false,msg end
 if not M.save800() then
  for k in pairs(d) do d[k]=nil end
  for k,v in pairs(before) do d[k]=v end
  return false,"Save failed"
 end
 if what=="arrive" then return true,msg end
 local car=visit.id and scenetree.findObjectById(visit.id)
 visit.forget()
 if car then car:delete() end
 return true,msg.owner.." has their car back"
end
function M.close800(wheelsOnly)
 if S and S.scan420 then return false,"Checking impact damage" end
 if S and S.hoist140 then return false,"Wait for the hoist" end
 if not S then return true end
 if S.road170 and (S.under and S.under.lift or (S.raise or 0)>.001) then return false,"Lower the car and clear the jack first" end
 if S.air120 and not M.secondary1000() then return false,"Free your hands first" end
 if S.liftBase or S.lifting then return false,"Lower the lift first" end
 if S.under then
  local why=shadetree_undercar.blocked(S.data)
  if why and not (wheelsOnly and shadetree_chassis.wheelsOnly142(vehicle(),S.data)) then return false,why end
 end
 if not save() then return false,"Could not save the workshop" end
 if S.primary1000 then
  local serial=S.data.serial
  local ok,msg=link1000.leave(false)
  if not ok then return false,msg end
  link1000.resume=serial
 end
 local v,d,out,rebuilt=vehicle(),S.data,S.transfer,S.refinish410
 finish()
 if v and shadetree_coach600 then shadetree_coach600.park(v,d) end
 if v and not out and shadetree_chassis and shadetree_chassis.fit(v,d,rebuilt) then M.rebind=v:getID();refresh=.75 end
 if auto800 then auto800.delay=1;auto800.walked=false end
 return true
end
function M.release800()
 auto800=nil
 pending,refresh,M.rebind,M.moving700,M.dispatch700=nil,nil,nil,nil,nil
 finish();release();clearMeter();clearParked();removeTrial();link1000.unghost()
 shells184={}
 if shadetree_visit184 then shadetree_visit184.forget() end
  if shadetree_world700 and shadetree_world700.leave then shadetree_world700.leave() end
 link1000.resume,link1000.want=nil,nil
 home,homePath=nil,nil
end
function M.timer()
  if shadetree_strip and shadetree_strip.isAlder() then return shadetree_strip.toggle() end
  local timer=shadetree_timer
  if timer.active() then timer.cancel();note("Timer cancelled");return false end
  local v=be:getPlayerVehicle(0)
  if S or not v or activeId~=v:getID() then note("Open and close the workshop in this car first");return false end
  if not activeBuild then note("Fit and tighten a carb first");return false end
  if v:getVelocity():length()>.15 then note("Stop before arming");return false end
  return timer.arm(activeId,activeBuild)
end
function M.straighten410(s)
 if not S or s~=S or not home or not spawn or not spawn.safeTeleport or S.liftBase then return false end
 local v=vehicle()
 if not v or v:getID()~=S.id then return false end
 -- BeamNG rebuilds the mesh and physics together. Keep the shop record,
 -- running gear and captured bent panels across the rebind.
 local c,q=home.centre,home.rot
 local ok,result=pcall(spawn.safeTeleport,v,c+z*.18,q,true,nil,false,false,true)
 if not ok or result==false then return false end
 v:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1)")
 if S==s then finish() end
 refresh=.75
 return true
end
-- Use the career project even when the controlled vehicle is a unicycle.
function M.roadInfo()
 if S and S.centre and not S.road170 and not S.truck700 then return {why="Project already at the shop.",home410=true} end
 if S and (not S.road170 or S.jump170 or S.grip10 or S.hand or S.carry or S.under and (S.under.hand or S.under.lift) or S.fluids1000 and S.fluids1000.held) or panel or pending then return {why="Close workshop tools before calling."} end
 loadHome()
 local walk=gameplay_walk.isWalking()
 local v=walk and managed800() and shadetree_mode800.project901() or be:getPlayerVehicle(0)
 if not (home and v and v:getID()==activeId and record and v:getJBeamFilename()==platform.id) then
  return {why="Stop your project or step out beside it."}
 end
 local dist=(v:getPosition()-home.centre):length()
 if dist<30 then return {why="Project already at the shop."} end
 local near=walk and (be:getPlayerVehicle(0):getPosition()-v:getPosition()):length()<12
 local r={walk=near,gps=walk,project=activeId}
 if v:getVelocity():length()>.25 then r.why="Stop the project first."
 elseif walk and not near then r.why="Stand beside the project to call a flatbed."
 elseif shadetree_tow700.busy410() then r.why="Unload the trailer and stow the cable first."
 else
  for _,car in activeVehiclesIterator() do
   if car:getID()~=activeId and not M.ghost100(car:getID()) and (car:getPosition()-home.centre):length()<4 then r.why="Clear the home bay first." end
  end
 end
 if not r.why then
  r.price=shadetree_tow700.price410(dist)
  r.sandbox=not record.business.economy
  if not r.sandbox and record.business.cash<r.price then r.why="Flatbed $"..r.price.."   /   Not enough cash" end
 end
 return r
end
function M.roadside(ticket)
 local r=M.roadInfo()
 if r.why then M.dispatch700=nil;note(r.why);return false end
 if ticket and (ticket.project~=activeId or ticket.price~=r.price or ticket.why) then
  note("Quote changed   /   check Roadside again");return false
 end
 local d,T=record,shadetree_tow700
 local confirm=M.dispatch700
 if not ticket and (not confirm or confirm.id~=activeId or confirm.price~=r.price or confirm.exp<os.time()) then
   M.dispatch700={id=activeId,price=r.price,exp=os.time()+10}
   note("Alt Y again within 10 s   /   flatbed home "..(r.sandbox and "free" or "$"..r.price))
   return true
 end
 M.dispatch700=nil
 if S and S.road170 then
  local ok,why=M.close800()
  if not ok then note(why);return false end
 end
 local ok,msg=T.book410(d,activeId,home.centre,home.rot,r.price,r.walk and be:getPlayerVehicleID(0))
 note(msg or "Flatbed unavailable")
 return ok
end
function M.toggle(garage)
  if named800() and (not auto800 or not managed800()) then return end
  if auto800 and managed800() then
    if S and not home then
     local ok,msg=M.close800()
     if not ok then note(msg) end
    elseif not S and not home then
     local v=scenetree.findObjectById(auto800.id)
     if not v then return end
     local ok,msg=M.open800(v,homePath)
     if not ok then note(msg) end
    else note("The workshop opens automatically when you park and step out") end
    return
  end
  panel=nil
  shadetree_timer.cancel()
  if S then
    if link1000.held().liftBase or S.lifting then note("Lower the car before leaving");return end
    local out=S.transfer
    local ok,why=M.close800()
    if not ok then note(why);return end
    note(out and "Workshop closed / engine stays detached" or "Workshop closed");return end
  local v=be:getPlayerVehicle(0)
  if gameplay_walk.isWalking() then
    local limit=5
    for _,car in activeVehiclesIterator() do
      if car:getJBeamFilename()==platform.id and not M.ghost100(car:getID()) then
        local dist=(core_camera.getPosition()-car:getPosition()):length()
        if dist<limit then v=car;limit=dist end
      end
    end
  end
  local ok,why=begin(v,garage)
  if not ok then logmsg(tostring(why)) end
  note(why or "Shadetree 353   /   K use  /  U & O turn  /  I socket")
end

local function empty(i)
  for _,n in pairs(S.data.loc) do if n==i then return false end end
  return true
end
local function aim(eye,f)
  if S.hood180=="closed" and shadetree_service.throughHood180(S,eye,f) then return end
  local d,h=S.data,S.hand
  -- Nothing on top of the block can be reached from under a raised car.
  local below=not h and M.under180.beneath(S,eye)
  local limit=math.min(2.6,castRayStatic(eye,f,3)+.055)
  local function score(p)
    local v=p-eye
    local t=v:dot(f)
    if t<0 or t>limit then return 99 end
    local miss=(v-f*t):length()
    -- The air cleaner and the carb hang under a rolled over block.
    if not h and miss<.33 and M.aim186.hidden186(S,eye,p) then return 99 end
    return miss
  end
  if not h and not below then
    if S.panel and score(S.panel)<.32 then return "panel","panel",S.panel end
    if shadetree_wrench105 then
      local a,k,p=shadetree_wrench105.target(S,score,eye)
      if a then
        local low=a=="rail" or a=="lift" and (k=="iron" or k=="dual")
        if low and shadetree_service.clearIntake180(S,eye,f,p)
          or not low and shadetree_service.clearFender180(S,eye,p) then return a,k,p end
      end
    end
    local closest,which=.054
    local top=A.top(d)
    for _,k in ipairs(fittings) do
      local p=S.pos[k]
      if top>1 and (k=="throttle" or k=="vacuum") and S.rear1000 and not S.twin900 and p and A.installed(d) then
        local tip=p+z*.01
        local dist=score(tip)
        if dist<math.min(.030,closest) and shadetree_service.clearIntake180(S,eye,f,tip)
          and not shadetree_service.cleaner141(S,eye,f,(tip-eye):dot(f)-.004) then closest,which=dist,k end
      elseif d.bay1000 and k~="pump" and top==1 or not d.bay1000 and (k=="pump" or k=="fuel" and not d.links.pump or top==1) then
        local dist=score(p+z*.01)
        if dist<closest and shadetree_service.clearFender180(S,eye,p) then closest,which=dist,k end
      end
    end
    if which and top==1 and score(S.mount+z*.066)<closest then which=nil end
    if which then return "link",which,S.pos[which] end
  end
  if not h and S.rear1000 and shadetree_bay1000 and shadetree_bay1000.stockAt130 then
    local k,p=shadetree_bay1000.stockAt130(S,eye,f,limit)
    if k then return "take",k,p end
  end
  local best,index=.209,nil
  for i=1,15 do
    local s=score(slot(i)+z*.025)
    if s<best then best=s;index=i end
  end
  if not h then
    local strip,point
    for id in pairs(A.seals) do
      if d.loc[id] and d.loc[id]>0 and S.pos[id] then
        local p=M.sealAim241(S,id,eye,f,true)
        local dist=score(p)
        if dist<.042 and dist<best then strip,point,best=id,p,dist end
      end
    end
    if strip then return "take",strip,point end
  end
  if index then
    if empty(index) and h then return "bench",index,slot(index) end
    if not h then
      for _,k in ipairs(parts) do if d.loc[k]==index and not (k=="ratchet" and S.rear1000) then return "take",k,slot(index,A.seals[k]) end end
    end
  end
  if below then return end
  local t,exposed=A.top(d)
  if t==0 then
    local m=A.manifold(d)
    if m and (h=="ratchet" or not h and S.centre and d.loc.ratchet>0) then
      local bolt
      best=h and .075 or .036
      for i=1,8 do
        local s=score(S.pos["rail"..i]+z*.009)
        if s<best and shadetree_service.clearIntake180(S,eye,f,S.pos["rail"..i]) then best=s;bolt=i end
      end
      if bolt then return "rail",bolt,S.pos["rail"..bolt] end
      if not h and score(S.mount-z*.04)<.23 and shadetree_service.clearIntake180(S,eye,f,S.pos[m]) then return "lift",m,S.pos[m] end
    elseif m and not h and score(S.mount-z*.04)<.23 and shadetree_service.clearIntake180(S,eye,f,S.pos[m]) then
      return "lift",m,S.pos[m]
    elseif not m and not h then
      local seal,point
      best=math.min(limit,2.25)
      for id in pairs(A.seals) do
        if d.loc[id]==0 then
          local p,depth=M.sealAim241(S,id,eye,f)
          if depth and depth>.025 and depth<best and score(p)<math.min(.012,.004+.011*depth)
             and shadetree_service.clearIntake180(S,eye,f,p) then seal,point,best=id,p,depth end
        end
      end
      if seal then return "lift",seal,point end
    elseif not m and A.seals[h] then
      local point=M.sealAim241(S,h,eye,f)
      if score(point)<.105 then return "fit",h,point end
    end
  end
  if (h=="ratchet" or not h and S.centre and d.loc.ratchet>0) and t==1 then
    local bolt
    best=h and .088 or .034
    for i=1,4 do
      local s=score(S.pos["bolt"..i]+z*.009)
      if s<best and shadetree_service.clearFender180(S,eye,S.pos["bolt"..i]) then best=s;bolt=i end
    end
    if bolt then return "bolt",bolt,S.pos["bolt"..bolt] end
  end
  local blower=shadetree_performance and shadetree_performance.raised and shadetree_performance.raised(d)
  local single=blower and d.performance.roots.size==3
  local mount=S.mount+z*((S.rise120 or 0)+(height[order[t+1]] or .21)*(S.stack800 or 1)+(blower and .185 or S.twin900 and .138 or 0))+(blower and not single and S.rot*vec3(0,-.116,0) or vec3(0,0,0))
  if h and h~="ratchet" and score(mount)<.24 then return "fit",t==0 and h or order[t+1],mount end
  if not h and t>0 then
    local k=exposed
    local centre=S.pos[k]+z*(A.defs[k] and .065 or .012)
    if score(centre)<.195 and shadetree_service.clearFender180(S,eye,centre) and not M.aim186.hidden186(S,eye,S.pos[k]) then return "lift",k,S.pos[k] end
  end
  if not h then
    for _,k in ipairs(parts) do
      if d.loc[k]==-2 and score(S.pos[k]+z*.02)<math.max(.1,size[k]) then return "take",k,S.pos[k] end
    end
  elseif f.z<-.30 and limit<2.6 then
    local p=eye+f*(limit-.055)+z*.003
    local x=S.rot*vec3(1,0,0)
    local rel=p-S.bench
    if math.abs(rel:dot(x)-.223)<.41 and math.abs(rel:dot(S.rot*vec3(0,1,0))-.9)<.44 then return end
    if math.abs(rel:dot(x))<.55 and math.abs(rel:dot(S.rot*vec3(0,1,0))+1.12)<1.93 then return end
    if math.abs((p-S.mount):dot(x))<1.12 and (p-S.mount):length()<3.8 then return end
    if math.abs(rel.z+.9)>.18 or rel:length()>7 then return end
    for _,k in ipairs(parts) do
      if d.loc[k]==-2 and (p-S.pos[k]):length()<size[h]+size[k] then return end
    end
    return "floor",h,p
  end
end
function M.measure()
 if not S or panel or S.hand or S.carry or not gameplay_walk.isWalking() then note("Step up to the stand with free hands");return false end
 M.stop()
 M.hint()
 local ok,msg=shadetree_measure.toggle(S)
 if msg then note(msg) end
 return ok
end
local function available()
 if S and S.test806 then note("Stop the V8 in Tools first");return false end
 if panel then return false end
 if S then S.maintenance=nil end
 if S and S.spray then note("Return paint to the rack");return false end
 if S and S.grip10 then note("Set the part down first");return false end
 if S and S.carry then note("Fit the part or set it on the parts table");return false end
 if S and S.measure then shadetree_measure.stop(S) end
 return true
end
function M.shortblock()
  if not available() then return false end
 if panel or not S or S.hand or not S.transfer or S.transfer.stage~="stand" then note("Put the engine on the stand and free your hands");return false end
 M.stop()
 S.shortblock=not S.shortblock
 S.surgery,S.service,S.ignition,S.timingLight=false,false,false,false
 position(vehicle())
 note(S.shortblock and "Bottom end    K parts    U / O fasteners    Alt T tools" or "Intake work")
 return true
end
function M.tool()
  if not available() then return false end
 if not S or panel then return false end
 M.stop()
 S.data.tool=S.data.tool%3+1
 note(({"Hand ratchet","Cordless ratchet","Torque wrench"})[S.data.tool])
 return save()
end
function M.orbit()
 if not S or panel then return false end
 M.stop()
 local ok,msg=shadetree_orbit.toggle(S)
 if msg then note(msg) end
 return ok
end
function M.adjust(kind,delta)
 if not S or panel then return false end
 return shadetree_orbit.adjust(S,kind,delta)
end
function M.surgery()
  if not available() then return false end
  if not S or S.hand or not S.centre or S.data.service.stage=="hoist" or S.data.service.index~=0 then
    note("Free your hands and put the stand upright");return false
  end
  panel=nil;M.stop()
  S.shortblock=false;S.surgery=not S.surgery;S.service=false;S.ignition=false;S.timingLight=false
  position(vehicle())
  note(S.surgery and "Top end   K parts   U / O bolts and timing   K at laptop" or "Intake work")
  return true
end
function M.lift(settled140)
 if S and S.road170 then note("Engine hoist at home");return false end
  -- Beside the stand, the use key can land here with the tool chest in hand.
  if S and S.chest095 then return M.action(0) end
  if S and S.hoist140 then return false end
  if S and (S.liftBase or S.lifting or S.settling or S.under and S.under.lift) then
    note("Lower the car before using the hoist");return false
  end
  if S and (S.diagnosis and S.diagnosis.tool or S.hand or S.held1000 or S.fluids1000 and S.fluids1000.held or
     S.coach and S.coach.held or S.under and S.under.hand or S.maintenance and (S.maintenance.held or S.maintenance.pouring)) then
    note("Set down what you are holding before using the hoist");return false
  end
  if not available() then return false end
  if not S or not vehicle() then note("Open the garage first");return false end
  if S.primary1000 then note("Walk up to your car first");return false end
  M.stop()
  if settled140~=true and shadetree_gantry140 then
   local started,why=shadetree_gantry140.begin(S,vehicle())
   if started~=nil then if why then note(why) end;return started end
  end
  local d=S.data.service
  local stage,toCar,servicing,guide=d.stage,d.toCar130,S.service,S.liftGuide
  local origin350=S.mount
  local ok,msg,blockedByFitting=shadetree_stand.toggle(S,vehicle())
  if ok then
    S.ignition,S.timingLight=false,false
    S.shortblock=false;S.surgery=false;S.service=not S.rear1000;S.key=nil
    if shadetree_installed then shadetree_installed.apply(vehicle(),S.data,true) end
    if shadetree_systems then shadetree_systems.sound("lift") end
    if not save() then
     d.stage,d.toCar130,S.service,S.liftGuide=stage,toCar,servicing,guide
     local v=vehicle()
     if v and shadetree_stand.resume(S,v) then
      if shadetree_installed then shadetree_installed.apply(v,S.data,true) end
      position(v)
     else finish() end
     note("Could not save. Lift cancelled and previous mount restored.")
     return false
    end
    if stage=="vehicle" and shadetree_gantry140 and shadetree_gantry140.extract350 then
     shadetree_gantry140.extract350(S,vehicle(),origin350)
     if S.hoist140 then msg=nil end
    end
    position(vehicle())
  end
  if (ok or blockedByFitting) and S and S.liftGuide and shadetree_story800 then
   local g=shadetree_story800.transferGuide(S)
   if g then msg=g.objective.."   "..g.tip end
  end
  if msg then note(msg) end
  return ok
end
local function turnStand(steps)
  if S and S.hoist140 then return false end
  if not available() then return false end
  if not S or not S.transfer or S.transfer.stage~="stand" then note("Put the engine on the stand first");return false end
  M.stop()
  local ok,msg=shadetree_stand.rotate(S,steps)
  if ok then
    S.surgery=false;S.service=not S.shortblock and not S.rear1000;S.ignition=false;S.timingLight=false
    if not save() then finish();note("Stand save failed");return false end
    position(vehicle())
  end
  note(msg)
  return ok
end
function M.rotate() return turnStand(1) end
function M.flip()
  if S and S.chest095 then return M.action(0) end
  return turnStand(4)
end
function M.releaseUse() if S then S.flipDelay=nil end end
function M.maintenance()
 if not S or not shadetree_maintenance then return false end
 local ok,msg=shadetree_maintenance.toggle(S)
 if ok then position(vehicle()) elseif msg then note(msg) end
 return ok
end
function M.service()
  if not available() then return false end
  if not S or not S.centre or S.hand then note("Open the garage and free your hands");return false end
  if S.transfer and (S.transfer.stage=="hoist" or S.data.service.index~=0) then
    note("Use the upright stand to switch to intake work");return false
  end
  M.stop()
  S.shortblock=false;S.surgery=false;S.service=not S.service;S.ignition=false;S.timingLight=false
  position(vehicle())
  note(S.service and (S.transfer and "Valvetrain & accessories   K use   U / O torque   Alt T rotate" or "Disconnect fuel, coolant, harness and gearbox / release both mounts") or "Intake work")
  return true
end
function M.inspect()
  if not S or not gameplay_walk.isWalking() then return false end
  core_camera.unicycleZoomToggle(0)
  S.zoom=not S.zoom
  return true
end
function M.ignition()
  if not available() then return false end
  if not S or S.hand or S.transfer and (S.transfer.stage~="stand" or S.data.service.index~=0) then note("Free your hands / return stand upright");return false end
  M.stop();S.shortblock=false;S.surgery=false;S.service=false;S.ignition=not S.ignition;S.timingLight=false
  note(S.ignition and "Ignition   K part   U / O route lead   Ctrl Shift L timing" or "Intake work")
  return true
end
function M.light()
  if S and not S.timingLight and shadetree_garage290 and shadetree_garage290.owns350 and not shadetree_garage290.owns350(S.data,"timing") then
   note("Order a timing light under Testers on the laptop");return false
  end
  if S and S.test806 then
   if S.inspect806 or S.test806.start or panel then return false end
  elseif not available() then return false end
  if not S or S.transfer and not S.live062 or S.hand then return false end
  S.ignition=true;S.shortblock=false;S.surgery=false;S.service=false;M.stop()
  S.timingLight=not S.timingLight
  S.rpm=nil;S.sample=0
  if not S.timingLight and S.rear1000 then S.ignition=false end
  note(S.timingLight and "Timing light   /   Read ignition advance" or "Light off")
  return true
end
function M.rpm(id,rpm)
  if S and S.id==id and S.timingLight then S.rpm=rpm end
end
function M.wheel(value)
  if not S or not gameplay_walk.isWalking() or not value or value==0 then return false end
  if panel then return false end
  if S.orbit then return M.adjust("zoom",value>0 and 1 or -1) end
  return M.action(value>0 and 1 or -1)
end
local function baseAct(eye,f,delta)
  if S.coach or S.under or S.diagnosis then
    local provider=S.coach and shadetree_coach600 or S.diagnosis and shadetree_diagnosis or shadetree_undercar
    local ok,msg=provider.act(S,eye,f,delta)
    if S.diagnosis and S.diagnosis.physical and not S.diagnosis.tool then
     S.diagnosis=nil
     if msg then note(msg) end
    end
    if provider==shadetree_coach600 and ok then
     if msg then note(msg) end
     if S.coach.sound and shadetree_sound500 then shadetree_sound500.play(S.coach.sound) else shadetree_systems.sound("socket",.28) end
    end
    if S.coach and S.coach.physical and not S.coach.held then S.coach=nil end
    if ok then
     if not save() then finish();return false,"Save failed" end
     position(vehicle())
    end
    return ok,msg
  end
  if S.centre and shadetree_finish and not S.maintenance then
    local ok,msg=shadetree_finish.action(S,eye,f,delta)
    if ok~=nil then
      if ok then
        if not save() then finish();return false,"Save failed" end
        if S.spray and S.spray.on then shadetree_systems.sound("paint") end
        position(vehicle())
      end
      return ok,msg
    end
  end
  if S.maintenance then
    local ok,msg=shadetree_maintenance.act(S,eye,f,delta)
    if ok then
      if not save() then finish();return false,"Save failed" end
      position(vehicle())
    end
    return ok,msg
  end
  if shadetree_handling then
    local handled,msg=shadetree_handling.act(S,eye,f,delta)
    if handled~=nil then
      if handled then
        if S.hand=="ratchet" then S.surgery=false;S.shortblock=false;S.service=false;S.ignition=false;S.timingLight=false end
        if not save() then finish();return false,"Part transfer save failed" end
        position(vehicle())
      end
      return handled,msg
    end
  end
  local d,h=S.data,S.hand
  if S.transfer and S.transfer.stage=="hoist" then return false,"Ctrl Shift E to place on stand" end
  if not h and not S.carry and S.transfer and S.data.service.index==0 and aim(eye,f)=="take" then
    S.surgery=false;S.shortblock=false;S.service=false;S.ignition=false;S.timingLight=false
  end
  if S.shortblock then
    local id=shadetree_shortblock.target(S,eye,f)
    if not id then return false,"Aim at a bottom end marker" end
    if shadetree_maintenance and (id=="oil" or id=="coolant") then return M.maintenance(),"Take a jug from the fluid station" end
    local token=shadetree_health and shadetree_health.beforePart(d,id)
    local oil=shadetree_maintenance and shadetree_maintenance.oil090
    local ok,msg
    if id=="filter" and oil and oil.live(d) then ok,msg=oil.act(S,delta) else ok,msg=shadetree_bottom.act(d,id,delta) end
    if ok and token then msg=shadetree_health.afterPart(d,token) or msg end
    if not ok then return false,msg end
    if not save() then finish();return false,"Bottom end save failed" end
    if shadetree_feel805 and S.bottomTargets then shadetree_feel805.turn(S,S.bottomTargets[id],delta) end
    position(vehicle())
    if d.tool==3 and delta==1 and id:match("Bolt") and shadetree_bottom.bolt186(d.bottom,id:match("^%a+"),tonumber(id:match("%d+")))==3 then shadetree_spark.sound("click") end
    if delta==0 then note(msg) end
    return true
  end
  if S.surgery then
    local id=shadetree_surgery.target(S,eye,f)
    if not id then return false,"Aim at a top end marker" end
    local token=shadetree_health and shadetree_health.beforePart(d,id)
    local ok,msg=shadetree_top.act(d,id,delta)
    if ok and shadetree_accessories then msg=shadetree_accessories.exhaust(d,id) or msg end
    if ok and token then msg=shadetree_health.afterPart(d,token) or msg end
    if not ok then return false,msg end
    if not save() then finish();return false,"Top end save failed" end
    if shadetree_feel805 and S.surgeryTargets then shadetree_feel805.turn(S,S.surgeryTargets[id],delta) end
    position(vehicle());note(msg);return true
  end
  if S.service then
    local id=shadetree_service.target(S,eye,f)
    if not id then return false,"Aim at a service marker" end
    local token=shadetree_health and shadetree_health.beforePart(d,id)
    local ok,msg=A.serviceAction(d,id,delta)
    if ok and token then msg=shadetree_health.afterPart(d,token) or msg end
    if not ok then return false,msg end
    if not save() then finish();return false,"Service save failed" end
    if shadetree_feel805 and S.serviceTargets then shadetree_feel805.turn(S,S.serviceTargets[id],delta) end
    position(vehicle())
    if msg then note(msg) end
    return true
  end
  if S.ignition then
    local id=shadetree_spark.target(S,eye,f)
    if not id then return false,"Aim at an ignition marker" end
    local before=link1000.before140()
    local token=shadetree_health and shadetree_health.beforePart(d,id)
    local ok,msg
    if shadetree_bay1000 and shadetree_bay1000.plugAct170 then ok,msg=shadetree_bay1000.plugAct170(S,id,delta,function() return A.sparkAction(d,id,delta) end)
    else ok,msg=A.sparkAction(d,id,delta) end
    if ok and token then msg=shadetree_health.afterPart(d,token) or msg end
    if not ok then return false,msg end
    if not save() then link1000.undo140(before);return false,"Ignition action undone" end
    position(vehicle())
    note(msg or shadetree_spark.label(S,id))
    return true
  end
  local a,k,p=aim(eye,f)
  if (a=="rail" or a=="bolt") and not h then
    if S.rear1000 then return false,"Alt R   Cycle tools    /    Alt Scroll   Size" end
    if delta~=0 then return false,"K to take the ratchet and matching socket" end
    local ok,msg=shadetree_handling.ratchet(S)
    if not ok then return false,msg end
    d.socket=a=="rail" and 3 or 2
    note("Ratchet   "..socket[d.socket].." in   /   Hold U or O")
  elseif delta==2 and not h and (a=="take" or a=="lift") and A.defs[k] then
    local item=d.owned[k]
    item.jet=item.jet%#A.jets+1
    note(A.describe(d,k))
  elseif delta==2 then
    if h~="ratchet" then return false,"Pick up the ratchet first" end
    d.socket=d.socket%3+1
    note("Socket  "..socket[d.socket].." in")
  elseif delta==3 and h then
    d.distance=d.distance>.86 and .48 or d.distance+.14
  elseif delta~=0 then
    if a=="rail" then
      local ok,why=A.turnRail(d,k,delta)
      if not ok then return false,why end
      if shadetree_feel805 then shadetree_feel805.turn(S,p,delta) end
      S.turnStop=d.rail[k]==0 or d.rail[k]==3
    elseif (a=="lift" and k=="nut") or a=="bolt" then
      local ok,why=A.turn(d,a=="bolt" and k or 0,delta)
      if not ok then return false,why end
      if shadetree_feel805 then shadetree_feel805.turn(S,p,delta) end
      local n=a=="bolt" and d.bolts[k] or d.wing
      S.turnStop=n==0 or n==3
    elseif h and delta~=3 then d.yaw[h]=d.yaw[h]+delta*math.pi/8
    else return false,"Aim at a fastener" end
  elseif a=="panel" then
    local count=0
    for _,id in ipairs(parts) do
      if d.loc[id]==-2 and not (shadetree_bay1000 and shadetree_bay1000.hidden(d,id)) then
        for i=1,15 do
          if empty(i) then
            d.loc[id]=i;d.floor[id]=nil;count=count+1;break
          end
        end
      end
    end
    if count==0 then note(S.stats);return true end
    note("Back on the bench: "..count)
  elseif a=="link" then
    if S.rear1000 and k=="fuel" and d.links.pump then
      local fits,msg=shadetree_bay1000.fitting1100(S,"service","fuel")
      if not fits then return false,msg end
    end
    if k=="pump" and d.bay1000 then return false,"The fuel line stays with its pump"
    else
      if not d.links.pump then
        if d.bay1000 and k=="fuel" then return false,"Fit the fuel pump first" end
        if k=="fuel" then k="pump" end
      end
      if k=="fuel" and S.transfer and d.links.pump then return false,"Connect fuel after installation" end
      if k=="fuel" and not d.links.fuel and d.carb065 then
       local body=d.carb065[A.installed(d)]
       if body and not body.bowl1 then return false,"Refit the primary fuel bowl" end
      end
      local ok,why=A.connect(d,k)
      if not ok then return false,why end
    end
  elseif a=="lift" and k=="nut" and d.wing>0 and managed800() then
    -- Finger-tight wing nut. Interact turns once, pickup remains a separate press.
    local ok,why=A.turn(d,0,-1)
    if not ok then return false,why end
    if shadetree_feel805 then shadetree_feel805.turn(S,p,-1) end
  elseif a=="lift" or a=="take" then
    if a=="lift" then
      local ok,why=A.lift(d,k)
      if not ok then return false,why end
    end
    d.loc[k]=-1;S.hand=k
    if a=="lift" and A.intakes[k] and S.rear1000 and shadetree_bay1000 and shadetree_bay1000.grip184 then shadetree_bay1000.grip184(S) end
  elseif a=="fit" then
    local ok,why=A.fit(d,h,A.mount(d))
    if not ok then return false,why end
    S.hand=nil
  elseif a=="bench" then d.loc[h]=k;S.hand=nil
  elseif a=="floor" then
    local rel=p-S.bench
    d.floor[h]={rel:dot(S.rot*vec3(1,0,0)),rel:dot(S.rot*vec3(0,1,0)),rel.z}
    d.loc[h]=-2;S.hand=nil
  else return false,"Aim at a part, an empty bench square or clear ground" end
  if not save() then finish();return false,"Save failed / workshop closed" end
  position(vehicle())
  return true
end
local function act(eye,f,delta)
 if S and S.test806 then note("Stop the V8 in Tools first");return end
 if shadetree_machine700 and shadetree_machine700.busy(S.data) and not (S.coach or S.under) then return false,"Machine shop has the parts. Check the work order." end
 if S.truck700 and not S.coach then return false,"Buy your first car on MotorMart" end
 if S.bench900 then
  local hit=shadetree_bench900.target(S,eye,f)
  if not hit then return false,"Aim at a tuning point" end
  if S.rear1000 and (hit.id:match("^bowl") or hit.id:match("^jets") or hit.id=="valve") then
   local k=A.installed(S.data)
   local legacy=S.data.meter900 and S.data.meter900[k]
   if not (legacy and next(legacy)) then
    if delta==0 or hit.id:match("^bowl") then
     S.bench900=nil
     return false,"Tune closed   /   Scroll on the bowl corner bolts with a 3/8 in wrench"
    end
   end
  end
  -- The advanced bowl view uses the same turn direction as the screwdriver.
  if hit.id=="mixL" or hit.id=="mixR" then delta=-delta end
  local ok,msg=shadetree_metering900.act(S.data,hit.id,delta)
  if ok then
   if not save() then finish();return false,"Save failed" end
   position(vehicle());shadetree_systems.sound("switch")
  end
  return ok,msg
 end
 local H=shadetree_handling700
 if H and S.centre then
  local used,ok,msg=H.act(S,eye,f,delta)
  if used then
   if ok then
    if not save() then finish();return false,"Save failed" end
    position(vehicle())
   end
   return ok,msg
  end
  S.snap700=H.before(S)
 end
 local ok,msg=baseAct(eye,f,delta)
 if S then S.snap700=nil end
 return ok,msg
end
local page=1
local function nearCounter()
  return home and gameplay_walk.isWalking() and (core_camera.getPosition()-shop.store(home.centre,home.rot)):length()<4
end
local function commitShop(d)
  local ok
  if S then ok=save() else ok=persist(d);if ok and record then record=d end end
  if not ok then panel=nil;finish();note("Order save failed / reopen shop");return false end
  if S then
    shop.place(S,S.centre,spawnProp,move,d)
    S.inTransit=shop.remaining(d)>0
    if panel and (panel.tab==8 or panel.tab==3 or panel.tab==4 or panel.tab==9 or panel.tab==20 or panel.tab==16) then shadetree_bay.place(S,S.centre,spawnProp,move,lamp);M.fitout095.place(S,spawnProp,move,lamp) end
  end
  return true
end
local drawn,revision=nil,0
local function atLaptop()
 return S and S.centre and not S.hand and not S.carry and not S.orbit and gameplay_walk.isWalking() and
 (core_camera.getPosition()-(S.centre+S.rot*(vec3(1.41,3.6,1.08)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"counter") or vec3(0,0,0))))):length()<2.25
end
local function atCell(aim)
 if S and S.loft130 then return false end
 if not S or not S.centre or S.hand or S.carry or S.orbit or not gameplay_walk.isWalking() then return false end
 local r=S.centre+S.rot*(vec3(-6.84,-3.22,1.42)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"cell") or vec3(0,0,0)))-core_camera.getPosition()
 return r:length()<2.15 and (not aim or r:normalized():dot(core_camera.getForward())>.955)
end
-- A session-local fixture. Leaving the console returns the complete assembly to its original stand.
local function fixture(on)
 if not S or not S.transfer or not S.cellOrigin and not on then return end
 local t=S.transfer
 if on then
  S.cellOrigin=t.mount
  t.mount=S.centre+S.rot*(vec3(-5.6,-.85,1.18)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"cell") or vec3(0,0,0)))
 else
  t.mount=S.cellOrigin; S.cellOrigin=nil
 end
 S.standStage=nil
 position(vehicle())
end
local function accessible(p)
 if p.mill184 then return (not S or S.road170) and p.d==record and shadetree_world700.atMill() end
 if p.cell then return atCell(false) and S.data==p.d end
 if p.walkIn then return not S and nearCounter() end
 if not S or S.data~=p.d then return false end
 if p.carb or p.shelf then
  local anchor=p.carb and S.mount or S.centre+S.rot*(vec3(S.loft130 and 1.12 or -.75,3.44,1.24)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"counter") or vec3(0,0,0)))
  return gameplay_walk.isWalking() and (core_camera.getPosition()-anchor):length()<2.75
 end
 return p.book or atLaptop()
end
local function repaint()
 drawn=panel
 if link1000.mill184 and not (panel and panel.mill184) then link1000.mill184=nil;guihooks.trigger("ShadetreeComputer",false) end
 local data=panel and not panel.mill184 and shadetree_desktop.payload(panel) or false
 if data then revision=revision+1;data.revision=revision;panel.ready=false end
 guihooks.trigger("Shadetree12",data)
end
function M.desktop(action,n)
 local p=panel
 if not p or p.mill184 or not accessible(p) then return false end
 if action=="supplies" and S and S.centre and not (p.cell or p.book or p.carb or p.shelf) then panel=nil;repaint();return M.supplies("open") end
 if action=="ready" then if n==revision then p.ready=true end;return true end
 if p.cell and action~="close" and action~="row" and action~="use" and action~="next" and action~="reference" then return false end
 if p.book and action=="tab" and n~=p.tab then return false end
 if p.shelf and (action=="bins" or action=="tab" or action=="store") then return false end
 if p.carb then
  if action=="tab" or (action=="row" and (type(n)~="number" or n<2 or n>8)) then return false end
  if action=="next" then action,n="row",2+(p.i-2+(n==-1 and -1 or 1))%7 end
 end
 if S and not p.carb and p.tab==11 and p.i==1 and action=="use" and shadetree_fuel210 then
  panel=nil;repaint()
  return M.computer("open") and M.computer("app",63)
 end
 local ok,changed,close,swapped=shadetree_desktop.command(p,action,n)
 if changed and not commitShop(p.d) then return false end
 if p.tab==7 then if page~=p.i and shadetree_foley805 then shadetree_foley805.event(S,"page") end;page=p.i end
 if close then if p.cell then fixture(false) end;panel=nil end
 repaint()
 if swapped then
   local v=vehicle();finish()
   local success,msg=begin(v,true)
   if not success then note(msg);return false end
 end
 return ok
end
function M.screenReady() return panel and panel.ready or false,panel and panel.tab,panel and panel.i end
local function blocked(text)
 note(text)
 return false
end
local function gate()
 if panel then return "Close the current screen first" end
 if not S or not S.centre then return "Park a 353 and press Ctrl Shift G for the garage" end
 if not gameplay_walk.isWalking() then return "Step out of the car, then press Alt T for tools" end
 if S.spray then return "Return the spray can to the rack" end
 if S.hand then return "K on a free bench square to set down the "..(label[S.hand] or "part") end
 if S.carry then return "K at the parts table to return the part" end
end
function M.catalog()
  if S and S.truck700 then return M.computer("open") end
 if S and S.measure then shadetree_measure.stop(S) end
 M.stop()
 if panel then return M.desktop(panel.tab<=2 and "select" or "close") end
 if atLaptop() then return M.computer(S.computer and "close" or "open") end
 local d
 if S and (S.hand or S.carry or not gameplay_walk.isWalking()) then return blocked(gate()) end
 if not S and nearCounter() then flushMeter();d=record or loadRecord()
 else note("Walk up to the laptop on the right wall bench");return false end
 if not d then note("Check workshop save");return false end
 panel={tab=1,d=d,i=d.top.selected,walkIn=not S}
 repaint()
 return true
end
function M.instruments()
 if panel then return M.desktop("close") end
 local reason=gate();if reason then return blocked(reason) end
 if S.rear1000 then
  note("E   Pick up a probe from the red tray beside the charger. More testers on the laptop.")
  return true
 end
 M.stop()
 panel={tab=10,i=1,d=S.data,book=true,instrument=true}
 repaint()
 return true
end
function M.manual(first805)
 if S and S.measure then shadetree_measure.stop(S) end
 if not S or not S.centre then note("Open the full garage");return false end
 M.stop()
 if panel then return M.desktop("close") end
 if shadetree_foley805 then shadetree_foley805.event(S,"page") end
 if first805=="vic" then page=shadetree_desktop.vicPage130
 elseif first805==true then page=1
 elseif page==1 and not S.rear1000 then page=2 end
 panel={tab=7,d=S.data,i=page,book=true}
 repaint()
 return true
end
local function browse(delta)
 return M.desktop(delta==0 and "use" or "next",delta)
end
function M.supplies(action,n)
 if not S or not S.centre then return false end
 if action=="open" then S.supplies={tab=1,i=1};S.tools={rows={},selection=1}
 elseif not S.supplies then return false end
 local a=S.supplies
 if action=="close" then closeTools();return true end
 if action=="tab" then a.tab=n==2 and 2 or 1;a.i=1;a.message=nil end
 local provider=a.tab==1 and shadetree_systems or shadetree_finish
 local rows=provider.rows(S.data)
 if action=="row" then a.i=math.max(1,math.min(#rows,tonumber(n) or 1));a.message=nil end
 if action=="use" or action=="browse" then
   local ok,msg
   if a.tab==1 then
     if action~="use" then return false end
     ok,msg=provider.buy(S.data,a.i)
   else
     ok,msg=provider.adjust(S.data,a.i,action=="use" and 0 or n==-1 and -1 or 1)
   end
   a.message=msg
   if ok and action=="use" then
     if not save() then finish();return false end
     S.visualChange=true;position(vehicle());shadetree_systems.sound("switch")
   end
 end
 a.rows=provider.rows(S.data)
 a.cash=S.data.business and S.data.business.economy and S.data.business.cash or nil
 a.charge,a.volts,a.psi=shadetree_systems.readings(S.data)
 guihooks.trigger("ShadetreeSupplies",a)
 return true
end
local function shopMode(mode,provider)
 if not S or not S.centre or S.hand or S.carry or S.spray or panel or not gameplay_walk.isWalking() then return blocked("Step out and free your hands") end
 if S.coach and mode~="coach" then return blocked("Stow body tools first") end
 if S.under and mode~="under" then return blocked("Stow the chassis tools first") end
 local ok,msg=provider.toggle(S)
 if ok then
  M.stop()
  if mode=="under" then
   S.diagnosis=nil;shadetree_chassis.mask(S,not S.under)
  end
  position(vehicle())
  if not save() then finish();return false end
 end
 if msg then note(msg) end
 return ok
end
function M.under()
 -- A quick press can beat the walking check. Refocus first and verify
 -- the same equipment is still in the crosshair before acting on it.
 if S and S.primary1000 then
  local U=shadetree_undercar
  local k=U.equipment130(S,core_camera.getPosition(),core_camera.getForward())
  if not k then return blocked("Face the car to work on its chassis") end
  if not M.secondary1000() or not S or S.primary1000 then return false end
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  if k~=U.equipment130(S,eye,f) then return false end
  if S.under then
   if U.target(S,eye,f)~=k then return false end
   return M.action(0)
  end
 end
 return shopMode("under",shadetree_undercar)
end
-- Returning a probe only ends the temporary view. It must not run the
-- entry checks, change parts or clear the last readings.
function M.returnProbe()
 if not S or not S.diagnosis then return false end
 M.stop()
 S.diagnosis=nil
 S.diagnosisTargets=nil
 S.notice=nil
 position(vehicle())
 return true
end
function M.diagnosis()
 if M.returnProbe() then note("Tools returned");return true end
 return shopMode("diagnosis",shadetree_diagnosis)
end
local marketVersion=0
-- The parts list is long and rarely changes between two clicks. It is sent
-- again only when a row reads differently.
local function sheet186(stock,engine)
 local t={type(engine)=="table" and jsonEncode and jsonEncode(engine) or tostring(engine)}
 for _,r in ipairs(stock) do
  t[#t+1]=table.concat({r.source,r.slot,r.name,tostring(r.price),tostring(r.action),tostring(r.spec),tostring(r.tip),tostring(r.location),
   tostring(r.sell500),tostring(r.used500),tostring(r.on184),tostring(r.limit140),tostring(r.offer500),tostring(r.alder510),tostring(r.shelf184),tostring(r.efiDue)},"\1")
 end
 return table.concat(t,"\2")
end
-- The browser never supplies a SKU or a price for checkout. It can select
-- only an offer in the currently displayed page, then redeem its quote once.
local serial500=0
function M.wheelFilter500(filter)
 if not S or not S.computer or S.computer.page184~="parts" or type(filter)~="table" then return false end
 S.computer.app=22
 local f={}
 for _,k in ipairs({"side","mode","query","rim","size","finish","tire"}) do
  if type(filter[k])=="string" then f[k]=filter[k]:sub(1,128) end
 end
 f.page=math.max(1,math.min(9000,math.floor(tonumber(filter.page) or 1)))
 f.showAll=filter.showAll==true
 f.owned=filter.owned==true
 f.used=filter.used==true
 S.computer.filter500=f
 return M.computer("filter500")
end
-- Preserve the live profile's identity on a failed receipt write. Both the
-- Work shortcut and Engine jobs detail use this transaction.
function link1000.deliver512(n)
 local d=S.data
 local before=link1000.copy(d)
 local ok,msg=shadetree_career500.deliver512(d,n)
 if ok and not save() then
  for k in pairs(d) do d[k]=nil end
  for k,v in pairs(before) do d[k]=v end
  return false,"Delivery could not be saved. The engine stays on the rack."
 end
 return ok,msg
end
-- The stand is a projection, not a second owner of the customer contract.
-- Commit it through the same path as Tab before touching the primary rack.
function link1000.work512(action,n)
 local a=S.computer
 local w=a and a.page184=="work" and a.work511
 local finishJob=action=="deliver512"
 if not w or S.truck700 or type(n)~="number" or n%1~=0 or n<1 then return false end
 if S.under and shadetree_direct1000.tied192(S) or S.lifting or S.settling or S.test806 or S.fluids1000 and S.fluids1000.held then
  return false,"Finish the current task and free your hands first."
 end
 if S.primary1000 then
  if w.standSerial~=n or S.data.serial~=n or shadetree_stand1000.selected(S.primary1000)~=n then return false,"Stand selection changed. Check Work again." end
 elseif w.stand or not finishJob then return false end
 if finishJob then
  local ticket=w.engine
  if not ticket or not ticket.ready or ticket.serial~=n then return false,"Select a completed engine in Work." end
  local current=shadetree_desk500.work511(S.primary1000 or S.data,S.primary1000 and S.data).engine
  if not current or not current.ready or current.serial~=n or current.due~=ticket.due or current.optional~=ticket.optional then
   return false,"The order changed. Review the engine in Work."
  end
 end
 if S.primary1000 and (not M.secondary1000() or not S or S.primary1000) then
  return false,"Could not leave the stand. Check the engine before continuing."
 end
 if not finishJob then return true,"Engine #"..n.." saved on the rack. You can resume it later." end
 local ok,msg=link1000.deliver512(n)
 if ok then
  S.bayScan=0
  position(vehicle())
  shadetree_systems.sound("switch")
 end
 return ok,msg
end
-- Which shop answers for a page number, and with which of its own pages.
function link1000.provider184(app,step)
 if app==3 then return shadetree_racing,3 end
 if app==170 then return shadetree_delivery170,1 end
 if app==51 then
  local U=shadetree_running600
  return {rows=U.trackRows,buy=function(d,i) return U.trackBuy(d,i,(step==1 or step==-1) and step or nil) end},1
 end
 local early=({[1]=shadetree_undercar,[2]=shadetree_diagnosis,[4]=shadetree_career500,[5]=shadetree_career500,[6]=shadetree_career500,[7]=shadetree_decor500})[app]
 if early then return early,app end
 local m=({[35]=1,[36]=2,[37]=6,[57]=4,[58]=5})[app]
 if m then return shadetree_motor700,m end
 local v=({
  [17]={shadetree_ownership600,1},[18]={shadetree_ownership600,2},[19]={shadetree_service600,1},[20]={shadetree_service600,2},
  [21]={shadetree_running600,1},[22]={shadetree_running600,2},[23]={shadetree_coach600,1},[24]={shadetree_coach600,2},[25]={shadetree_coach600,3},
  [26]={shadetree_clock600,1},[27]={shadetree_coach600,4},[28]={shadetree_coach600,5},
  [29]={shadetree_machine700,1},[44]={shadetree_machine700,2},[45]={shadetree_machine700,3},[30]={shadetree_salvage700,1},[43]={shadetree_salvage700,2},
  [31]={shadetree_career700,1},[32]={shadetree_career700,2},[33]={shadetree_career700,3},[34]={shadetree_career700,4},[38]={shadetree_handling700,1},
  [39]={shadetree_world700,1},[40]={shadetree_world700,2},[42]={shadetree_world700,3},[41]={shadetree_tow700,1},
  [47]={shadetree_sheets900,1},[48]={shadetree_club900,1},[49]={shadetree_circuit900,1},[50]={shadetree_trackheat900,1},
  [52]={shadetree_bay1000,1},[53]={shadetree_tools1000,1},[54]={shadetree_heads1000,1},[55]={shadetree_pistons1000,1},[56]={shadetree_stand1000,1}})[app]
 if v then return v[1],v[2] end
end
-- The counter at Bore & Stroke. The car and the shop can be miles away, so it
-- works on the saved project, one booking at a time.
function M.mill184(action,n)
 local laptop=shadetree_desk500.laptop184
 if action=="open" then
  if panel or not record or S and not S.road170 or not gameplay_walk.isWalking() then return false end
  panel={mill184={page184="parts",sheet184=29},d=record,tab=0,i=1};drawn=panel
  link1000.mill184=true
  M.stop()
 end
 local a=panel and panel.mill184
 if not a then return false end
 if action=="close" then panel=nil;repaint();return true end
 local d=record
 if action=="row184" then
  local list=type(n)=="table" and n[1]==a.version184 and a.sections184 and a.sections184[n[2]]
  local row=list and list[n[3]]
  local shop,page=link1000.provider184(row and n[2] or 29)
  local now=row and shop.rows(d,page)[n[3]]
  if not now or now.name~=row.name or now.action~=row.action or now.price~=row.price then a.message="That changed. Check it again."
  else
   local before=link1000.copy(d)
   local ran,ok,msg=pcall(shop.buy,d,n[3],page)
   if ran and ok and not M.save800() then ok,msg=false,"Could not save. Nothing was booked." end
   if not ran or not ok then
    if not ran then log("E","Shadetree","Machine shop: "..tostring(ok));msg="The counter is closed" end
    for k in pairs(d) do d[k]=nil end
    for k,v in pairs(before) do d[k]=v end
   end
   a.message=msg or "Booked"
  end
 end
 serial500=serial500+1;a.version184=serial500
 local lap=laptop.payload({data=d},a,function(app) local shop,page=link1000.provider184(app);return shop.rows(d,page) end)
 guihooks.trigger("ShadetreeComputer",{app=29,i=1,rows={},lap=lap,version184=a.version184,message=a.message,
  cash=d.business and d.business.economy and d.business.cash or nil,time=shadetree_clock600 and shadetree_clock600.label(d)})
 return true
end
function M.computer(action,n)
 if panel and panel.mill184 then return M.mill184(action,n) end
 if S and S.road170 then note("Laptop at home   /   Phone for roadside help");return false end
 if not S or not S.centre or not gameplay_walk.isWalking() or S.hand or S.carry or S.spray then return false end
 if S.grip10 then note("Set down the part first");return false end
 local receipt512
 if action=="deliver512" or action=="return512" then
  local ok,msg=link1000.work512(action,n)
  if not ok then
   if msg and S and S.computer then S.computer.message=msg;M.computer("refresh")
   elseif msg then note(msg) end
   return false
  end
  action,receipt512="open",msg
 end
 if action=="open" then
  S.bench900=nil
  M.returnProbe()
  if panel then panel=nil;repaint() end
  closeTools();M.stop()
  S.computer={app=60,i=1,page184="parts"};S.tools={rows={},selection=1}
  action,n="page184",receipt512 and "work" or S.truck700 and "cars" or "parts"
 elseif not S.computer then return false end
 local a=S.computer
 local laptop=shadetree_desk500.laptop184
 if action=="market184" then a.sent186=nil;action="refresh" end
 if shadetree_world700 then shadetree_world700.bind(S) end
 if action=="close" then closeTools();return true end
 -- Five pages, and the old page numbers that physical shortcuts still use.
 if action=="page184" or action=="app" then
  local page,at,sheet=n,nil,nil
  if action=="app" then
   if n==64 then closeTools();return M.manual(true) end
   page,at=laptop.home(n)
   if not page then
    if not at then return false end
    page,at,sheet=a.page184,nil,at
   end
  else n=laptop.tabs[n] end
  if not n then return false end
  if S.primary1000 and (n==4 and action=="app" or n==5 or n==19) then
   a.message="Return to the car before changing customer jobs. Your stand work is saved."
   guihooks.trigger("ShadetreeComputer",a);return false
  end
  if S.truck700 and not (page=="cars" and not sheet or sheet==26 or sheet==31 or sheet==33 or sheet==34) then
   a.message="Buy your first car to open the rest."
   guihooks.trigger("ShadetreeComputer",a)
   return false
  end
  a.app,a.page184,a.at184,a.sheet184=n,page,at,sheet
  a.i=1;a.message=receipt512;a.filter500=nil;a.page500=nil
  action="app"
 end
 -- One click on a row the page showed. The numbers name a row of that page,
 -- and the row is read again before anything happens.
 local step184
 if action=="row184" then
  local list=type(n)=="table" and n[1]==a.version184 and a.sections184 and a.sections184[n[2]]
  local row=list and list[n[3]]
  if not row then a.message="That changed. Check it again.";action="refresh"
  else
   a.app,a.rows,a.i,a.message=n[2],list,n[3],nil
   step184=n[4]
   if step184=="hold514" or step184=="resume514" or step184=="skip514" then action,n=step184,row.id
   elseif step184=="route069" or step184=="pinSlip" then action,n=step184,a.i
   elseif step184=="rename" then action,n="rename",n[5]
   else action="use" end
  end
 end
 local d=S.data
 local provider
 local page=a.app
 if page==17 or page==18 or page==24 then shadetree_coach600.capture(d,S.id) end
 a.lab130=nil
 if action=="order340" and a.page184=="work" and shadetree_speedshop340 then
  if S.primary1000 or S.truck700 then a.message="Return to your project car first."
  else
   local ok,msg,confirm=shadetree_speedshop340.act(d,n,save,S.confirm340)
   S.confirm340=confirm;a.message=msg
   if ok then S.bayScan=0 end
  end
 else S.confirm340=nil end
 if page==61 then
   provider=nil
   if S.truck700 or not shadetree_efi120 then return false end
   if type(action)=="string" and action:sub(1,3)=="fi_" then
    local ok,msg
    if action=="fi_set" then ok,msg=shadetree_efi120.set184(d,type(n)=="table" and n[1],type(n)=="table" and n[2])
    else ok,msg=shadetree_efi120.adjust(d,action:sub(4),n) end
    a.message=msg
    if ok then
      if not save() then finish();return false end
      S.visualChange=true;S.bayScan=0
    end
   end
   a.efi120=shadetree_efi120.view(d)
 else provider,page=link1000.provider184(a.app,step184 or n) end
 local rows
 local source184=function(app)
  local own,ownPage,ownApp=provider,page,a.app
  if app==ownApp then return rows() end
  provider,page=link1000.provider184(app,step184)
  a.app=app
  local ok,list=pcall(rows)
  provider,page,a.app=own,ownPage,ownApp
  if not ok then error(list,0) end
  return list
 end
 rows=function()
  if a.app==22 and shadetree_undercar.wheelPage500 then
   local f=a.filter500 or {side="Front"}
   f.grouped=true
   a.filter500=f
   local result=shadetree_undercar.wheelPage500(d,f)
   local visible=result.rows
   result.rows=nil
   a.page500=result
   return visible
  end
  if provider then return provider.rows(d,page) end
  if a.app==46 and shadetree_history806 then return shadetree_history806.rows(d) end
  if a.app==8 and shadetree_racing then return shadetree_racing.history(d) or {} end
  return {}
 end
 if action=="app" or action=="open" then
  a.rows=rows()
  a.body119=d.vehicle600 and d.vehicle600.orders and #d.vehicle600.orders>0 or nil
  if a.app==52 then for i,r in ipairs(a.rows) do if r.id or r.none119 then a.i=i;break end end end
  if a.app==19 and a.rows[2] and a.rows[2].action=="Hand back" then a.i=2 end
  if a.app==17 then
   for i=2,#a.rows,2 do if a.rows[i].action~="Sold" then a.i=i;break end end
  end
 end
 if action=="filter500" and a.app==22 then
  a.rows=rows();a.i=1;a.message=nil
 end
 if action=="row" then a.i=math.max(1,math.min(#a.rows,math.floor(tonumber(n) or 1)));a.message=nil end
 if action=="tire500" and a.app==22 and type(n)=="number" and a.quote500 then
  local row=a.rows[a.i]
  local option=row and row.tires500 and row.tires500[n-a.quote500*1000]
  if not option then return false end
  local new=shadetree_undercar.wheelBuy500(d,option.key,nil,true)
  if not new then return false end
  new.tires500=row.tires500;a.rows[a.i]=new;a.message=nil
 end
 local trade500
 if action=="used500" or action=="sell500" or action=="buy500" then
  if not a.quote500 or n~=a.quote500 or S.truck700 or S.primary1000 then return false end
  local row=a.rows[a.i]
  if not row or action=="used500" and not row.used500 or action=="sell500" and not row.sell500 then return false end
  a.quote500=nil
  trade500=action=="used500" and "used" or action=="sell500" and "sell" or nil
  action="use"
 end
 -- The order form is one order for every shop. A quote is good for one click.
 a.cartPaid140=nil
 if action=="order184" or action=="pick184" then
  if a.page184~="parts" or S.truck700 or not a.market then return false end
  local ok,msg,place=laptop[action=="order184" and "checkout" or "pick"](S,a,n,save)
  a.message=msg
  if ok then
   if action=="order184" then a.cartPaid140=a.marketVersion end
   S.bare10=nil
   S.bayScan=0;S.visualChange=true
   if place then
    shadetree_bay.place(S,S.centre,spawnProp,move,lamp)
    M.fitout095.place(S,spawnProp,move,lamp)
   end
   position(vehicle());shadetree_systems.sound("switch")
  end
 end
 local yard320=S.primary1000 and (d.yardPrice or shadetree_career500.bench290(d)) and d.delivery==0 and
  (a.app==29 or a.app==35 or a.app==36 or a.app==37 or a.app==44 or a.app==45)
 if action=="route069" and a.app==40 and n==a.i and not S.primary1000 and a.rows[a.i] and a.rows[a.i].action then
  local ok,msg=shadetree_world700.buy(d,a.i+5,2)
  a.message=msg
 end
 local freight=action=="hold514" or action=="resume514" or action=="skip514"
 if freight then
  if a.app~=170 or not a.rows[a.i] or type(n)~="number" or a.rows[a.i].id~=n then return false end
  freight=action
  action="use"
 end
 local unsafe1000=action=="use" and (S.primary1000 and not yard320 and (a.app<52 or a.app>=56 and a.app~=170) or
  (a.app>=52 or yard320) and (S.hand or S.carry or S.under and S.under.hand or S.fluids1000 and S.fluids1000.held))
 if unsafe1000 then a.message="Set down what you hold and leave the stand project first" end
 if action=="use" and provider and a.rows[a.i] and not unsafe1000 then
  if a.app==170 then
   local fresh=rows();local r=fresh[a.i]
   if not r or r.id~=a.rows[a.i].id or r.action~=a.rows[a.i].action or
      (freight=="hold514" and not (r.canHold514 and a.rows[a.i].canHold514)) or
      (freight and freight~="hold514" and freight~=r.method514) then
    a.rows=fresh;a.i=1;a.message="Delivery changed   /   Check the order again";M.computer("refresh");return true
   end
  end
  if a.app~=170 and a.app~=22 then
    local fresh=rows()
    local now,was=fresh[a.i],a.rows[a.i]
    if not now or now.price~=was.price or now.name~=was.name or now.action~=was.action then
     a.rows=fresh;a.message=a.app==17 and "Transport changed   /   check total again" or "That changed. Check it again.";M.computer("refresh");return true
    end
  end
  local row=a.rows[a.i]
  local ok,msg,swapped
  local handback512=a.app==4 and row.action=="Deliver" and row.work511 and row.work511.ready
  if freight=="hold514" then
   ok,msg=provider.hold514(d,row.id)
  elseif handback512 then
   ok,msg=link1000.deliver512(row.work511.serial)
  elseif a.app==22 and row.key500 then
   ok,msg=shadetree_undercar.wheelBuy500(d,row.key500,trade500)
  elseif trade500 and row.offer500 and row.running500 and (a.app==1 or a.app==21) then
   ok,msg=shadetree_running600.trade500(d,row.offer500,trade500=="used")
  elseif trade500 and row.offer500 and a.app==23 then
   local trade=trade500=="used" and shadetree_coach600.used500 or shadetree_coach600.sell500
   ok,msg=trade(d,row.offer500)
  elseif not trade500 then ok,msg,swapped=provider.buy(d,a.i,page) end
  if ok and not handback512 and shadetree_parts120 and shadetree_delivery170 and a.app~=170 then
   local old=d.delivery170 and d.delivery170.seq or 0
   shadetree_parts120.reconcile(d,S)
   local manifest=d.delivery170
   if manifest and manifest.seq>old then
    msg=shadetree_delivery170.title(manifest.orders[#manifest.orders]).."   /   On its way"
   end
  end
  if ok and a.app==53 then S.bare10=nil end
  if ok and (provider==shadetree_stand1000 and not (S.loft130 and S.rear1000) or provider==shadetree_career500 and swapped=="work290") then
    if not save() then finish();return false end
    -- The engine is safe on the rack. Say what is in the way instead of
    -- shutting the laptop on an empty stand.
    local busy118=link1000.busy118()
    if not busy118 then closeTools();return M.secondary1000() end
    local serial=shadetree_stand1000.selected(d)
    a.message=string.format("Engine #%d is on the rack. %s. Then press E at the head of the blue stand to mount it.",serial or 0,busy118)
    S.bayScan=0;position(vehicle())
    a.i=1;M.computer("refresh")
    return true
  end
  if ok and a.app==26 and a.i==3 and managed800() and S.centre then
    if not gameplay_walk.isWalking() or S.hand or S.grip10 or S.carry or S.under and shadetree_direct1000.tied192(S) or S.fluids1000 and S.fluids1000.held then
     msg="Morning   /   Stayed here. Walk with empty hands to wake at the workbench."
    else
    local c,q=S.centre,S.rot
    if not save() then finish();return false end
    closeTools()
    spawn.safeTeleport(be:getPlayerVehicle(0),c+q*(S.loft130 and vec3(5.24,5.13,.22) or vec3(-10.7,.08,.22)))
    if gameplay_walk.setRot then gameplay_walk.setRot(q*vec3(0,1,0),z) end
    note("Good morning   /   "..shadetree_clock600.label(d));return true
    end
  end
  if a.app>=29 then swapped=false end
   if ok and a.app==17 and a.i%2==0 and shadetree_career700 and shadetree_career700.truckOnly(d) then
    local acquired,why,change=shadetree_career700.acquire(d)
    msg=why;swapped=acquired and change
   end
   if swapped then shadetree_coach600.ensure(d);shadetree_undercar.ensure(d).managed=true end
  a.message=msg or (ok and "Saved" or "Unavailable")
  -- Body work starts here. The tools go in hand and the laptop closes.
  if ok and a.app==24 and a.i>=5 and a.i<=8 then
   if not save() then finish();return false end
   closeTools()
   if S.coach or S.diagnosis then return true end
   return shopMode("coach",shadetree_coach600)
  end
  if ok then
    if not handback512 and not save() then finish();return false end
    if swapped then
      local v=vehicle();closeTools();finish();release();clearMeter()
      local ready,why=begin(v,true);note(ready and msg or why);return ready
    end
    if a.app==56 then shadetree_bay.place(S,S.centre,spawnProp,move,lamp);M.fitout095.place(S,spawnProp,move,lamp) end
    S.bayScan=0;position(vehicle());shadetree_systems.sound("switch")
    a.rows=rows()
    if a.app==4 and (row.action=="Deliver" or row.action=="Return unrepaired" and
      (not a.rows[a.i] or a.rows[a.i].name~=row.name)) then
     -- The old ticket's index may now point at Accept job.
     for i,r in ipairs(a.rows) do if r.action=="Refresh" then a.i=i;break end end
    end
    if a.app==19 and a.rows[2] and a.rows[2].action=="Hand back" then a.i=2 end
    a.i=math.min(a.i,math.max(1,#a.rows))
  end
 end
 a.cash=d.business and d.business.economy and d.business.cash or nil
 if action=="rename" and a.app==47 and a.i>2 and type(n)=="string" then
   local sheet=d.sheets900 and d.sheets900.sheets[a.i-2]
   local old=sheet and sheet.name
   local ok,msg=shadetree_sheets900.rename(d,a.i-2,n)
   if ok and not save() then if sheet then sheet.name=old end;finish();return false end
   a.message=msg;a.rows=rows()
 end
 if action=="pinSlip" and a.app==8 and shadetree_racing.pin130 then
  local index=n==0 and 0 or a.i
  if n~=0 and n~=a.i then return false end
  local ok,msg=shadetree_racing.pin130(d,index)
  a.message=msg
  if ok then
   if not save() then finish();return false end
   S.decor500Signature=nil
   position(vehicle())
  end
 end
 serial500=serial500+1;a.quote500=serial500;a.version184=serial500
 a.rep=d.business and d.business.rep500 or 0
 local body=d.vehicle600
 a.finish600=body and {paint=body.paint,tint=body.tint,accent=body.accent,stripes=body.stripes} or nil
 a.time=shadetree_clock600 and shadetree_clock600.label(d)
 a.truck700=shadetree_career700 and shadetree_career700.truckOnly(d)
 a.project=d.projectName
 a.stand140=S.primary1000 and true or nil
 a.work511=a.page184=="work" and not S.truck700 and shadetree_desk500.work511(S.primary1000 or d,S.primary1000 and d) or nil
 a.efi120=not S.truck700 and shadetree_efi120 and shadetree_efi120.view(d) or nil
 a.car=d.business and d.business.car500
 -- Browsing wheels never resends the parts list.
 local light=action=="filter500" or action=="row" or action=="tire500"
 if not light then
  a.lap=laptop.payload(S,a,source184)
  a.market=nil;a.engine140=nil;a.same184=nil
  if a.page184=="parts" and not a.sheet184 and not S.truck700 then
   marketVersion=marketVersion+1
   local indexed,stock=pcall(shadetree_desk500.market,d)
   if indexed then a.market=stock;a.engine140=shadetree_desk500.store140.engine(d)
   else
    log("E","Shadetree","Parts index unavailable: "..tostring(stock))
    a.message="The parts store is closed. Check the log."
   end
   a.marketVersion=marketVersion
   local sheet=indexed and sheet186(stock,a.engine140)
   a.same184=sheet and sheet==a.sent186 or nil
   a.sent186=sheet or nil
  end
  -- Turning pages changes nothing worth a second save.
  if action=="app" and a.app~=61 and not a.saved186 then
   if not save() then finish();return false end
   a.saved186=true
  end
 end
 local out={}
 for k,v in pairs(a) do if k~="sections184" and k~="sent186" and k~="saved186" and not (k=="market" and a.same184) and not (light and (k=="market" or k=="lap" or k=="engine140")) then out[k]=v end end
 out.light184=light or nil
 guihooks.trigger("ShadetreeComputer",out)
 return true
end
function M.toolbox(radial)
 -- One menu in the garage. The old key opens the same toolbox as Tab.
 if radial~=true and managed800() and S and S.rear1000 and shadetree_controls800 and shadetree_controls800.input then
  return shadetree_controls800.input("wheel",1)
 end
 if S and S.tools then closeTools();return true end
 local reason=gate();if reason then return blocked(reason) end
 S.notice=nil
 M.stop();M.hint()
 if S.measure then shadetree_measure.stop(S) end
 S.tools=shadetree_hands.options(S,core_camera.getPosition(),core_camera.getForward())
 if S.truck700 then
  S.tools.rows={{id=29,name="Garage computer"},{id=16,name="Pin garage"},{id=15,name="Door"}}
  S.tools.selection=1;S.tools.tip=managed800() and "Open Local sellers to view a Barstow or buy one through MotorMart." or "Open Local sellers to view a Barstow or buy one through MotorMart. Garage files switches careers."
  S.tools.focus="Garage computer";S.tools.mode="Shop truck"
 end
 if S.live062 then
  if shadetree_garage290 and shadetree_garage290.owns350(S.data,"timing") then
   local found=false
   for _,row in ipairs(S.tools.rows) do if row.id==13 then found=true end end
   if not found then table.insert(S.tools.rows,1,{id=13,name=S.timingLight and "Return timing light" or "Timing light"}) end
  end
  table.insert(S.tools.rows,1,{id=806,name="Stop run stand"})
  S.tools.selection=1
 elseif S.test806 then
  S.tools.rows={{id=806,name="Stop V8"}}
  if not S.inspect806 and not S.blocked then table.insert(S.tools.rows,{id=807,name="Blip throttle"}) end
  if S.rear1000 and not S.inspect806 and not S.test806.start and
   (not shadetree_garage290 or not shadetree_garage290.owns350 or shadetree_garage290.owns350(S.data,"timing")) then
   table.insert(S.tools.rows,{id=13,name=S.timingLight and "Return timing light" or "Timing light"})
  end
  S.tools.selection=1;S.tools.focus="V8 test";S.tools.tip=S.inspect806 and "Stop the engine to resume work" or "Work on car to stop or blip. Use the screwdriver at the carb or loosen the distributor hold-down to tune."
 elseif S.centre and not S.truck700 and not S.transfer and not S.liftBase and not S.under and S.data and S.data.service and S.data.service.stage=="vehicle" then
  table.insert(S.tools.rows,math.min(2,#S.tools.rows+1),{id=806,name="Test start"})
 end
 if not S.test806 and not S.truck700 and not S.under and not S.coach and not S.hand and not S.carry and not S.surgery and not S.shortblock and shadetree_bench900 and A.installed(S.data) and not (shadetree_efi120 and shadetree_efi120.installed(S.data)) then
  table.insert(S.tools.rows,S.bench900 and 1 or math.min(3,#S.tools.rows+1),{id=900,name=S.bench900 and "Finish tuning" or "Tune carb"})
 end
 if not S.test806 and S.centre and shadetree_radio900 and not S.tools.walk240 then
  table.insert(S.tools.rows,{id=901,name="Radio / "..shadetree_radio900.station(S)})
  table.insert(S.tools.rows,{id=905,name="Sound captions / "..(shadetree_radio900.captions() and "On" or "Off")})
 end
 if shadetree_bay1000 and S.centre and not S.test806 and not S.truck700 and not S.tools.walk240 then
  table.insert(S.tools.rows,{id=1001,name="Tool chest"})
  table.insert(S.tools.rows,{id=1002,name="Lift intake assembly"})
  if not (S.loft130 and S.rear1000) then table.insert(S.tools.rows,{id=1003,name=S.primary1000 and "Return to car" or "Engine stand"}) end
  if S.primary1000 and shadetree_career500 and shadetree_career500.bench290 and shadetree_career500.bench290(S.data) then
   table.insert(S.tools.rows,{id=1006,name="Stand sweep"})
  end
 end
 if S.rear1000 and shadetree_controls800 and shadetree_controls800.help130 then
  S.tools.tip=shadetree_controls800.help130(S.tools.tip)
 else S.tools.tip=prompt800(S.tools.tip) end
 if managed800() then
  for _,row in ipairs(S.tools.rows) do
   if row.id==16 then row.name=home and "Unpin garage" or "Pin garage" end
  end
 end
 if radial==true then
  if S.rear1000 and not (S.truck700 or S.under and S.under.hand or S.coach and S.coach.held or S.grip10 or S.bench900) and shadetree_tools1000 then
   S.tools.picker=shadetree_tools1000.picker(S.data,S.bare10)
   S.tools.picker.diagnosis=S.diagnosis~=nil
   S.tools.picker.walk240=S.tools.walk240
   S.tools.picker.keys=shadetree_controls800.labels()
  end
  return S.tools
 end
 S.tools.named111=managed800() and S.rear1000 or false
 guihooks.trigger("ShadetreeHands",S.tools)
 return true
end
function M.wheel800()
 if S and not S.tools then return M.toolbox(true) end
end
function M.cancel800()
 if S and S.jump170 and not (panel or S.tools) then S.jump170=nil;note("Jump pack stowed");return true end
 if panel then
  if panel.cell then fixture(false) end
  panel=nil;repaint();return true
 end
 if S and S.roll070 then shadetree_stand.roll070.cancel(S,shadetree_stand.pose070);note("Stand returned");return true end
 if S and S.tripod070 and shadetree_tripod070 then shadetree_tripod070.cancel(S,move);note("Work light put back");return true end
 if S and S.chest095 then M.fitout095.cancel(S,move);note("Tool chest put back");return true end
 if S and (S.tools or S.computer or S.supplies) then closeTools();return true end
 if S and S.bench900 then S.bench900=nil;M.stop();return true end
 if S and S.measure then shadetree_measure.stop(S);return true end
 if S and S.orbit then shadetree_orbit.stop(S);return true end
 if S and S.diagnosis and S.diagnosis.physical and S.diagnosis.tool then
  if not shadetree_diagnosis.unhook118(S) then return false end
  M.stop();S.notice=nil;position(vehicle())
  return true
 end
 if M.returnProbe() then note("Tools returned");return true end
 return false
end
local function trayHeld800(d)
 local c=d.cargo700
 if c and c.on then
  for _,item in ipairs(c.items) do if item.slot==0 then return true end end
 end
end
function M.putAway800()
 if S and not (S.tools or S.computer or S.supplies or panel) and S.diagnosis and S.diagnosis.physical and S.diagnosis.tool then
  M.returnProbe();note("Tool put away");return true
 end
 if M.cancel800() then return true end
 if not S or not gameplay_walk.isWalking() then return false end
 if S.fluids1000 and S.fluids1000.held then return M.sandbox1000("drop",0) end
 M.stop()
 if S.hand then
  local n
  for i=1,15 do if empty(i) then n=i;break end end
  if not n then return blocked("No free bench square") end
  S.data.loc[S.hand]=n
  S.hand,S.cartHome=nil,nil
 elseif trayHeld800(S.data) or S.carry then
  if trayHeld800(S.data) then
   local ok,msg=shadetree_handling700.buy(S.data,3,1)
   if not ok then return blocked(msg) end
  end
  S.carry=nil
 elseif S.under then
  if S.under.hand then
   if S.under.hand=="cover501" or S.under.hand=="board501" then return M.action(0) end
   if S.under.looseWheel then S.under.looseWheel=nil;S.dirtyBench1000=true;S.wake10=true end
   S.under.hand,S.under.part,S.under.machine,S.under.tireSide,S.under.balanced=nil,nil,nil,nil,nil
  else return M.under() end
 elseif S.coach then return shopMode("coach",shadetree_coach600)
 elseif S.maintenance then return M.maintenance()
 elseif S.spray then return blocked("Return the spray can to its rack")
 else
  S.service,S.surgery,S.shortblock,S.ignition,S.timingLight=false,false,false,false,false
 end
 position(vehicle())
 return save()
end
local function control(id)
 if id==1004 then S.liftGuide=nil;return true end
 if id~=900 and id~=0 then S.bench900=nil end
 -- Keep a physical instrument connected across Test start, blip and stop.
 -- The legacy diagnostic menu also edits parts, so only preserve a held probe.
 local liveProbe=S.diagnosis and S.diagnosis.physical and S.diagnosis.tool and (id==806 or id==807)
 if not liveProbe and id~=28 and id~=0 then M.returnProbe() end
 if id>=1411 and id<=1417 and S.drawers140 and S.drawers140.open==5 then
  return M.sandbox1000("equip112",{tool=1,size=id-1410})
 end
 if id>=1401 and id<=1406 and S.drawers140 then return shadetree_furniture140.toggle(S,id-1400) end
 if id==1001 then M.computer("open");return M.computer("app",53) end
 if id==1002 then return M.sandbox1000("bundle",0) end
 if id==1006 then
  if not S.primary1000 or not shadetree_career500.bench290(S.data) then return false end
  if S.hand or S.carry or S.spray or (id==1006 and S.grip10) then note("Set the part down first");return false end
  closeTools();M.stop()
  panel={tab=15,i=1,d=S.data,book=true}
  repaint();return true
 end
 if id==1003 then
  if S.primary1000 then return M.secondary1000() end
  M.computer("open");return M.computer("app",56)
 end
 if id==904 then
  local b=shadetree_business.ensure(S.data)
  b.dark900=not b.dark900
  if not save() then finish();return false end
  for k,level in pairs(S.switched900 or {}) do
   local o=scenetree.findObjectById(S.objects[k])
   if o then o:setField("brightness",0,tostring(b.dark900 and 0 or level*(shadetree_decor500 and shadetree_decor500.dimmer(S.data) or 1))) end
  end
  if shadetree_decor500 then shadetree_decor500.position(S,spawnProp,move,lamp) end
  M.fitout095.levers184(S)
  shadetree_systems.sound("switch")
  return true
 end
 if id==902 or id==903 then M.computer("open");return M.computer("app",id==902 and 48 or 47) end
 if id==901 then S.radio=false;shadetree_radio900.cycle(1);return true end
 if id==905 then shadetree_radio900.toggleCaptions();return true end
 if id==900 then
  if not S.bench900 and shadetree_efi120 and shadetree_efi120.installed(S.data) then return blocked("Use the EFI controller") end
  if not S.bench900 and A.top(S.data)>1 then return blocked("Take off the air cleaner first") end
  S.bench900=not S.bench900;M.stop();return true
 end
 S.bench900=nil
 if id==806 and S.live062 then shadetree_stand.run062.stop(S);return true end
 if id==806 or id==807 then return M.run806(id) end
 if S.truck700 and id~=29 and id~=21 and id~=15 and id~=16 and id~=17 and id~=20 then return blocked("Buy your first Barstow on MotorMart") end
 if (id==20 or id==21) and S.rear1000 then return M.manual(true) end
 if id==9 and S.liftBase then return M.lift() end
 -- Turning the engine on its stand has nothing to do with the car in the air.
 if (id==10 or id==24) and S.under and S.transfer and not shadetree_direct1000.tied192(S) then
  if id==24 then return M.flip() end
  return M.rotate()
 end
 if id>3 and id~=29 and id~=21 then
  if S.under and id~=27 then
   if S.under.hand then return blocked("Return the part to its shelf first") end
   if not M.under() then return false end
  end
  if S.coach and id~=30 and not shopMode("coach",shadetree_coach600) then return false end
 end
 if id==27 then return M.under() end
 if id==28 then return M.diagnosis() end
 if id==30 then return shopMode("coach",shadetree_coach600) end
 if id==29 then return M.computer("open") end
 if S.coach and id>3 then return blocked("Stow body tools first") end
 if S.under and id>3 then return blocked("Stow the chassis tools first") end
 if id>3 then S.diagnosis=nil end
 if id==22 then return M.computer("open") end
 if id==23 then
  M.stop()
  panel={tab=11,i=6,d=S.data,book=true,carb=true}
  repaint();return true
 end
 if id==26 then S.maintenance=nil;return M.supplies("open") end
 if id==25 then return M.maintenance() end
 if id>3 then S.maintenance=nil end
 if id==18 then return M.toolbox() end
 if id==21 then
  if S.rear1000 then return M.manual(true) end
  M.toolbox();guihooks.trigger("ShadetreeGuide",true);return true
 end
 if id<=3 then
  S.data.tool=id;M.stop()
  if not save() then finish();return false end
  return true
 end
 if id==4 then
  M.stop();S.service=false;S.surgery=false;S.shortblock=false;S.ignition=false;S.timingLight=false
  position(vehicle());return true
 end
 if id==24 then return M.flip() end
 if id==10 then
  if not M.rotate() then return false end
  local index=S.data.service.index
  S.shortblock=(index>=2 and index<=6);S.service=not S.shortblock
  position(vehicle());return true
 end
 if id==6 and S.service or id==7 and S.surgery or id==8 and S.shortblock or id==5 and S.ignition and not S.timingLight then return true end
 if id==5 and S.timingLight then return M.light() end
 local actions={[5]=M.ignition,[6]=M.service,[7]=M.surgery,[8]=M.shortblock,[9]=M.lift,[11]=M.measure,[12]=M.orbit,
 [13]=M.light,[14]=M.instruments,[15]=M.door,[16]=M.pin,[19]=function() return M.computer("open") end,[20]=M.manual}
 if actions[id] then return actions[id]() end
 return false
end
function M.choose(id)
 if not S or not S.tools then return false end
 local menu=S.tools;closeTools()
 if id==0 or not gameplay_walk.isWalking() or panel then return false end
 for _,row in ipairs(menu.rows) do if row.id==id then if shadetree_foley805 and id<=3 then shadetree_foley805.event(S,"drawer") end;return control(id) end end
 return false
end
-- The same hit test feeds the walking prompt and the interaction.
function M.raisedHood180(v)
 local data=core_vehicle_manager and core_vehicle_manager.getVehicleData(v:getID())
 if data and M.hoodData130~=data then
  M.hoodData130=data
  M.hoodNodes130={}
  for _,n in pairs(data.vdata and data.vdata.nodes or {}) do
   if n.name==platform.hood.edge or n.name==platform.hood.base then M.hoodNodes130[n.name]=n.cid end
  end
 end
 local nodes=data and M.hoodNodes130
 return nodes and nodes[platform.hood.edge] and nodes[platform.hood.base] and (v:getNodePosition(nodes[platform.hood.edge])-v:getNodePosition(nodes[platform.hood.base])):length()>platform.hood.openGap
end
local function grille901(v)
 local d=S and (S.primary1000 or S.data) or record
 if not d or shadetree_coach600.hood(d)==0 then return false end
 if not v or v:getJBeamFilename()~=platform.id or v:getVelocity():length()>.35 then return false end
 local front=v:getDirectionVector():normalized()
 local nose=v:getPosition()+front*platform.hood.nose+v:getDirectionVectorUp()*platform.hood.height
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local offset=nose-eye
 local depth=offset:dot(f)
 local raised=M.raisedHood180(v)
 if raised then
  local edge=v:getPosition()+v:getNodePosition(M.hoodNodes130[platform.hood.edge])-eye
  local reach=edge:dot(f)
  -- Follow the lifted leading edge. Looking past the grille at the air
  -- cleaner must not close the hood or steal a turn of the wing nut.
  return reach>.05 and reach<platform.hood.reach and (edge-f*reach):length()<.235
 end
 return offset:dot(front)<.35 and depth>.02 and depth<2.45 and (offset-f*depth):length()<.65
end
function M.releaseHood901(v)
 if not grille901(v) then return false end
 if M.raisedHood180(v) then
  if S and not S.transfer and shadetree_performance and shadetree_performance.raised(S.data) and shadetree_coach600.hood(S.data)~=3 then
   note("Hood blocked by blower");return true
  end
  v:queueLuaCommand("if stgCarb and stgCarb.closeHood230 then stgCarb.closeHood230() end")
  return true
 end
 v:queueLuaCommand([[for _,n in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
   local c=controller.getControllerSafe(n)
   if c and c.detachGroup then c.detachGroup() end
 end
 if stgCarb and stgCarb.popHood1000 then stgCarb.popHood1000() end]])
 return true
end
function M.blockedHood180()
 return S and S.hood180=="closed" and shadetree_service.throughHood180(S,core_camera.getPosition(),core_camera.getForward())
end
local function station800()
 if S and S.fluids1000 and S.fluids1000.held then return end
 if not auto800 or not S or not S.centre or S.chest095 or S.hand or S.carry or S.grip10 or S.hold or S.measure or S.orbit or S.spray or S.maintenance or S.under and (not S.rear1000 or S.under.hand or S.lifting) or S.coach or not gameplay_walk.isWalking() then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local function hit(x,y,h,r,group)
  if S.loft130 then
   if group=="office" then return false end
   if group then local off=shadetree_loft130.offset(S.centre,group);x,y=x+off.x,y+off.y end
   if not group and y>=3.48 and y<=3.60 then x,y,h=shadetree_loft130.computer230(x,y,h)
   elseif x==2.34 and y==2.68 then x,y=-4.78,3.65 end
  end
  local v=S.centre+S.rot*vec3(x,y,h)-eye
  local depth=v:dot(f)
  return depth>.05 and depth<2.2 and (v-f*depth):length()<r
 end
 if S.diagnosis then
  if hit(1.41,3.58,1.08,.21) then return 29,"REDLINE","Open laptop" end
  if not S.loft130 and hit(-2.61,-3.19,.94,.34) or shadetree_bay1000 and shadetree_bay1000.atToolChest(S,eye,f) then return 1001,"TOOLBOX","Choose tools" end
  return
 end
 if hit(-9.23,2.69,1.29,.21,"office") then return 901,"KBST 900","Change station" end
 if hit(-10.59,3.4,1.92,.61,"office") or hit(-11.96,3.4,1.87,.68,"office") then return 902,"ALDER CLUB","See the week and trophies" end
 if S.objects and S.objects.station900 and hit(10.87,1.32,1.82,.45,"rollers") then return 903,"APEX","Compare roller pulls" end
 if hit(S.loft130 and 4.19 or 2.86,S.loft130 and -3.52 or -4.263,S.loft130 and 1.48 or 1.643,.104) then return 904,"WORK LIGHTS","Toggle bay lights" end
 local plate,circuit,flip=M.fitout095.plate(S,hit)
 if plate then return plate,circuit,flip end
 if not S.loft130 and hit(2.86,-4.37,1.33,.19) then return 15,"BAY DOOR",target>0 and "Close door" or "Open door" end
 if hit(1.41,3.58,1.08,.21) then return 29,"REDLINE","Open laptop" end
 if S.drawers140 then
  local id,label,cmd=shadetree_furniture140.pick(S,eye,f)
  if id then return id,label,cmd end
 end
 if not S.loft130 and hit(-2.61,-3.19,.94,.34) then return 1001,"TOOLBOX","Choose tools" end
 if hit(1.04,3.5,.96,.119) then
  if S.data.business and S.data.business.careerSlot==8 then return 805,"VIC’S NOTE","Read letter" end
  return 805,"SHOP NOTES","Start here"
 end
 if hit(.72,3.58,.99,.2) then return 20,"353 SERVICE MANUAL","Open book" end
 if S.truck700 then return end
 if S.rear1000 and shadetree_diagnosis and shadetree_diagnosis.tray240 then
  local k,verb=shadetree_diagnosis.tray240(S,eye,f)
  if k then return 2401,"TEST TOOLS",verb end
 elseif hit(2.34,2.68,.89,.3) then return 28,"TEST TOOLS","Use diagnostic tools" end
 if shadetree_tripod070 then
  local id,title,action=shadetree_tripod070.station(S,eye,f)
  if id then return id,title,action end
 end
 if S.rear1000 then
  local id,title,action,parts=M.fitout095.station(S,eye,f)
  if id then return id,title,action,parts end
 end
 if shadetree_undercar and shadetree_undercar.station290 then
  local id,title,action=shadetree_undercar.station290(S,eye,f)
  if id then return id,title,action end
 end
 if S.rear1000 and not (S.under or S.test806 or S.data.service.stage=="hoist") and shadetree_chassis and shadetree_chassis.hubs then
  -- Use the live wheel nodes, including non-stock ride heights and track widths.
  local cache=S.parkHubs240
  if not cache or cache.ttl<=0 then
   cache={hubs=shadetree_chassis.hubs(S),ttl=24};S.parkHubs240=cache
  end
  cache.ttl=cache.ttl-1
  local right=S.rot*vec3(1,0,0)
  for i,hub in ipairs(cache.hubs) do
   local side=i%2==1 and -1 or 1
   local v=hub+right*(side*(shadetree_chassis.wheelFace240 or .067))-eye
   local depth=v:dot(f)
   if depth>.05 and depth<2.2 and v:dot(right)*side<-.08 and (v-f*depth):length()<.30 then
    return 27,({"FRONT LEFT","FRONT RIGHT","REAR LEFT","REAR RIGHT"})[i].." WHEEL","Check wheel · use jack",true
   end
  end
 end
 -- The car is still there with its engine on the stand. Leave the hood alone
 -- only while the engine hangs over it.
 if not (S.data.service and S.data.service.stage=="hoist") and grille901(vehicle()) and shadetree_coach600.hood(S.data)~=0 then return 801,"HOOD",M.raisedHood180(vehicle()) and "Close hood" or "Release both latches" end
end
-- A mode left switched on with nothing in hand must never leave the lift
-- buttons dead. Drop it, and log which one it was.
local logged119
local quiet119=0
function M.freeLift119()
 if not S or S.under or not S.rear1000 or not S.centre or S.test806 or S.live062 or S.lifting or not gameplay_walk.isWalking() then return end
 local U=shadetree_undercar
 if not U or not U.postAt119 or not U.postAt119(S,core_camera.getPosition(),core_camera.getForward()) then return end
 local left={}
 local function drop(k,stale)
  if S[k] and stale then left[#left+1]=k;S[k]=nil end
 end
 local items=S.data.bay1000 and S.data.bay1000.items or {}
 drop("hold",true)
 drop("maintenance",type(S.maintenance)~="table" or not (S.maintenance.held or S.maintenance.pouring))
 drop("coach",type(S.coach)~="table" or not S.coach.held)
 drop("diagnosis",type(S.diagnosis)~="table" or S.diagnosis.physical and not S.diagnosis.tool)
 drop("grip10",not items[S.grip10])
 if #left>0 then logmsg("Lift freed from "..table.concat(left," ")) end
end
-- Aimed at the buttons with no prompt at all: note what is holding it, once.
function M.quietLift119()
 if not S or not S.centre or not gameplay_walk.isWalking() then return end
 local U=shadetree_undercar
 if not U or not U.postAt119 or not U.postAt119(S,core_camera.getPosition(),core_camera.getForward()) then logged119=nil;return end
 local on={}
 for _,k in ipairs({"hold","orbit","measure","maintenance","coach","diagnosis","grip10","hand","carry","spray","bench900","timingLight",
  "tools","computer","supplies","chest095","tripod070","lifting","settling","under","transfer","truck700","fluids1000"}) do
  local v=S[k]
  if k=="fluids1000" then v=v and v.held end
  if v then on[#on+1]=k end
 end
 local text=table.concat(on," ")..(panel and " panel" or "")
 if logged119~=text then logged119=text;logmsg("Lift buttons quiet / "..text) end
end
-- All realtime input paths and the HUD use this same priority. Re-pick
-- on key down so moving the crosshair never acts on last frame's part.
function M.focus240()
 if not S then return end
 M.freeLift119()
 -- Do not enable the general workshop picker while the motor is under test.
 -- A physical probe can still be taken or used at its own connection.
 if S.test806 or S.live062 then
  if S.diagnosis and S.diagnosis.physical and S.diagnosis.tool then return "probe" end
  if S.rear1000 and not S.timingLight and shadetree_diagnosis and shadetree_diagnosis.tray240 then
   local k,verb=shadetree_diagnosis.tray240(S,core_camera.getPosition(),core_camera.getForward())
   if k then return "station",2401,"TEST TOOLS",verb end
  end
  return "test"
 end
 if S.rear1000 and S.centre and shadetree_direct1000 and shadetree_direct1000.focus240 then
  return shadetree_direct1000.focus240(S,core_camera.getPosition(),core_camera.getForward(),station800)
 end
 if S.coach then return "body" end
 if S.under then return "chassis" end
 if S.diagnosis then return "probe" end
end
-- Is a part, bolt or control under the crosshair? "bay" is also the answer for
-- empty floor, so ask what it would take there.
function M.aimed183()
 local route=M.focus240()
 if route~="bay" then return route~=nil end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 return shadetree_direct1000.pick(S,eye,f)~=nil or shadetree_bay1000~=nil and shadetree_bay1000.looseAt240(S,eye,f)~=nil
end
-- 0.70 work light in hand: K sets it down, the wheel turns it.
local function tripod070(delta)
 local ok,msg=shadetree_tripod070.act(S,delta,save)
 if msg then note(msg) end
 return ok
end
-- 0.95 lamp heads, light circuits and tool chest, by station id.
function M.use095(id)
 local F,ok,msg=M.fitout095
 M.stop()
 S.crank060=nil
 if id==2072 then ok,msg=shadetree_tripod070.switch095(S,save)
 elseif id==F.overhead095 or id==F.bench095 then ok,msg=F.switch(S,id,save)
 else ok,msg=F.use(S,id,core_camera.getPosition(),save) end
 if ok and (id==2072 or id==F.overhead095 or id==F.bench095) then shadetree_systems.sound("switch") end
 if msg then note(msg) end
 return ok
end
function M.station240(id)
 if S and S.test806 and id~=2401 then return false end
 if id==2072 or id==2090 or id==2091 or id and id>=2080 and id<=2086 then return M.use095(id) end
 if id==2071 and shadetree_tripod070 then
  M.stop()
  local ok,msg=shadetree_tripod070.lift(S)
  if msg then note(msg) end
  return ok
 end
 if id==2401 then
  M.stop()
  local ok,msg=shadetree_diagnosis.take240(S,core_camera.getPosition(),core_camera.getForward())
  if ok then position(vehicle()) end
  if msg then note(msg) end
  return ok
 end
 if id==1001 then return M.openTools112() end
 if id==805 then
  if S.data.business and S.data.business.careerSlot==8 then return M.manual("vic") end
  if shadetree_story800 and shadetree_story800.notes142 then
   shadetree_story800.notes142(S)
   return true
  end
  return M.manual(true)
 end
 if id==801 then return M.releaseHood901(vehicle()) end
 return control(id)
end
function M.openTools112()
 if S.rear1000 and not (S.truck700 or S.under and (S.under.hand or S.lifting) or S.coach or S.test806 or S.grip10 or S.bench900) and shadetree_controls800 and shadetree_controls800.input then
  M.returnProbe()
  if shadetree_controls800.input("wheel",1) then return true end
 end
 return control(1001)
end
-- Re-pick the red panel on input, even with a probe in hand. A running
-- engine still exposes its idle screws, distributor and physical test tray.
function M.runInput062(cmd,delta)
 if not S or not S.base062 or S.tripod070 or S.chest095 or panel or S.computer or S.tools or S.supplies or S.bench900
   or (cmd~="use" and cmd~="scroll" and cmd~="wheelFallback") or not gameplay_walk.isWalking() then return end
 local rig=shadetree_stand.run062
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local k=rig.target(S,eye,f)
 if k then
  local ok,msg=rig.use(S,k,delta,save)
  if ok then S.notice=nil;position(vehicle()) end
  if msg then note(msg) end
  return true
 end
 if not S.live062 or S.diagnosis then return end
 if delta~=0 and S.adjust180 and shadetree_bench900 then
  local ok,msg=shadetree_bench900.wheel180(S,cmd,delta)
  if ok~=nil then
   if ok and not save() then finish();note("Garage save failed");return true end
   if msg then note(msg) end
   return true
  end
 end
 if delta==0 and M.focus240()=="station" then return M.station240(2401) end
 if delta==0 then note("Stop at the red run panel before removing parts") end
 return true
end
function M.sandbox1000(cmd,delta)
 if S then S.turn194=type(delta)=="number" and delta~=0 and S.contact111~=nil end
 if S and S.roll070 then return true end
 if S and S.inspect105 and not panel and (cmd=="scroll" or cmd=="wheelFallback") and shadetree_bay1000 and shadetree_bay1000.inspect140 and shadetree_bay1000.inspect140.wheel(S,delta) then return true end
 if S and S.chest095 then
  if not panel and (cmd=="scroll" or cmd=="wheelFallback") then
   local _,msg=M.fitout095.turn(S,delta)
   if msg then note(msg) end
  end
  return true
 end
 if M.runInput062(cmd,delta) then return true end
 if S and S.tripod070 and shadetree_tripod070 and not panel and (cmd=="scroll" or cmd=="wheelFallback" or cmd=="use" or cmd=="drop") then
  tripod070(cmd=="drop" and 0 or delta);return true
 end
 if S and S.crank060 and not panel and gameplay_walk.isWalking() and shadetree_phase260 then
  if cmd=="use" or cmd=="scroll" or cmd=="wheelFallback" then
   local ok,msg=shadetree_phase260.follow(S,core_camera.getPosition(),delta)
   if ok~=nil then
    if ok and delta~=0 then
     -- Rapid wheel bursts move every notch, but only persist when the player pauses.
     S.crankSave060=.45;S.rest410=nil;S.wake10=true
     position(vehicle())
    elseif ok and S.crankSave060 then
     if not save() then finish();note("Garage save failed");return true end
    elseif msg then note(msg) end
    return true
   end
  else S.crank060=nil end
 end
 if S and S.hoist140 then return true end
 if S and not panel and (cmd=="use" or cmd=="scroll") and shadetree_radio900 and shadetree_radio900.aimed(S) then
  local ok,msg,keep=shadetree_radio900.use(S,delta)
  if keep and not save() then finish();note("Garage save failed");return true end
  if msg then note(msg) end
  return true
 end
 if cmd=="scroll" and not panel and managed800() and gameplay_walk.isWalking() and not (S and (S.tools or S.computer)) then
  if shadetree_tow700 and shadetree_tow700.input390 and shadetree_tow700.input390(S,record,delta,S and S.primary1000 and save or M.save800,note) then return true end
 end
 if not S or not S.id or not S.centre or not shadetree_bay1000 or panel or S.truck700 or S.tools or S.computer or S.supplies or S.bench900 or S.measure or S.orbit or S.spray or not gameplay_walk.isWalking() then return false end
 if not S.coach and not S.under and shadetree_machine700 and shadetree_machine700.busy(S.data) then return false end
 local equip=cmd=="equip112" or cmd=="nextTool" or cmd=="size" or cmd=="adjustTorque" or cmd=="combo" or cmd=="torque" or cmd=="hands"
 local route,key
 if not equip then route,key=M.focus240() end
 if route=="station" and (cmd=="scroll" or cmd=="wheelFallback") then
  if key==2072 then
   local ok,msg=shadetree_tripod070.tilt095(S,delta)
   if ok then S.crankSave060=.45 elseif msg then note(msg) end
  end
  return true
 end
 if S.under and (equip or route=="chassis") then
  if cmd=="scroll" or cmd=="wheelFallback" then
   key=key or shadetree_undercar.target(S,core_camera.getPosition(),core_camera.getForward())
   if not shadetree_undercar.scroll130(key) then return false end
   M.action(delta)
   return true
  end
  if not equip or S.under.hand then return false end
 end
 if S.coach or route=="panel" then
  if cmd=="drop" and S.coach and S.coach.held then S.coach.drop350=true;M.action(0);return true end
  if cmd=="scroll" or cmd=="wheelFallback" then
   if cmd=="wheelFallback" and not shadetree_coach600.fastener120(S) then return false end
   M.action(delta)
   return true
  end
  if not equip or S.coach and S.coach.held then return false end
 end
 if S.diagnosis then
  if S.diagnosis.physical and S.diagnosis.tool and cmd=="scroll" then
   if shadetree_diagnosis and shadetree_diagnosis.scroll092 and shadetree_diagnosis.scroll092(S,delta) then dirty=true;S.visualChange=true;return true end
   S.diagnosis.turn350=((S.diagnosis.turn350 or 0)+delta*math.pi/8)%(2*math.pi)
   S.diagnosis.ttl=0
   return true
  end
  if not equip then return false end
  M.returnProbe()
 end
 if not equip and cmd~="drop" and M.blockedHood180() then
  M.stop()
  if cmd=="use" and delta==0 then M.releaseHood901(vehicle()) end
  return true
 end
 if equip then M.stop() end
 local jug=S.fluids1000
 local turn=jug and jug.turn350
 local before=cmd=="use" and delta==0 and link1000.before140()
 local ok,msg
 if S.adjust180 and shadetree_bench900 then ok,msg=shadetree_bench900.wheel180(S,cmd,delta) end
 if ok==nil then
  if S.test806 and not equip then return false end
  ok,msg=shadetree_bay1000.act(S,cmd,delta,aim)
 end
 if ok==nil then return false end
 if ok and jug and jug.held and turn~=jug.turn350 and cmd=="scroll" then S.visualChange=true;return true end
 if ok and (cmd=="equip112" or cmd=="nextTool" or cmd=="size" or cmd=="adjustTorque") then S.bare10=nil end
 if equip and ok then
  S.notice=nil
  if S.timingLight then S.timingLight,S.ignition=false,false end
  if cmd~="hands" and shadetree_spark then shadetree_spark.sound(cmd=="adjustTorque" and "111dial" or "111socket") end
 end
 if ok=="shop" then return M.openTools112() end
 if ok=="pickup" then ok,msg=act(core_camera.getPosition(),core_camera.getForward(),0)
 elseif ok then
  if not save() then
   if before then link1000.undo140(before) else finish();note("Garage save failed") end
   return true
  end
  position(vehicle())
 end
 if msg and not ok and not equip and M.refuse099 then M.refuse099(msg) end
 if msg and not (ok and equip) then note(msg) end
 return true
end
function M.action(delta)
  if S then S.turn194=type(delta)=="number" and delta~=0 and S.contact111~=nil end
  if delta==0 and S and S.trunk170 and not (panel or S.tools or S.supplies or S.computer or S.measure) and gameplay_walk.isWalking() then
   local ok,msg=shadetree_roadside170.use(S,vehicle(),M.worklight155)
   if ok~=nil then
    if ok then
     if not save() then finish();note("Could not save trunk");return false end
     position(vehicle())
    end
    if msg then note(msg) end
    return true
   end
  end
  if delta==0 and S and shadetree_crew100 and shadetree_crew100.on() and not panel and gameplay_walk.isWalking() then
   local done=shadetree_crew100.act(core_camera.getPosition(),core_camera.getForward())
   if done~=nil then return done end
  end
  if M.runInput062("use",delta) then return true end
  if S and S.crank060 and math.abs(delta)<=1 and M.sandbox1000("use",delta) then return true end
  if S and S.hoist140 then return false end
  if S and S.test806 and not S.tools then
   local route,id=M.focus240()
   if delta==0 and route=="station" and id==2401 then return M.station240(id) end
   if delta==0 and route=="probe" and not S.coach and not S.under then
    local eye,f=core_camera.getPosition(),core_camera.getForward()
    -- The trunk latch is the sole non-meter action that also has a target
    -- with a tool selected. Never let a running probe toggle it.
    if shadetree_diagnosis.target(S,eye,f)=="latch" then return false end
    return baseAct(eye,f,0)
   end
   note("Stop the V8 in Tools first");return false
  end
  if S then S.notice=nil end
  -- The laptop is worked with the mouse. E and the wheel never buy anything.
  if S and S.computer or panel and panel.mill184 then return false end
  if S and S.supplies then return M.supplies(delta==0 and "use" or "row",S.supplies.i+delta) end
  if S and S.tools and shadetree_scenarios and shadetree_scenarios.opened() then return false end
  if S and S.computer then return false end
  if S and S.tools then
    local m=S.tools
    if delta==0 then return M.choose(m.rows[m.selection].id) end
    m.selection=(m.selection-1+delta)%#m.rows+1
    guihooks.trigger("ShadetreeHands",m);return true
  end
  if S and S.measure then return shadetree_measure.action(S,delta) end
  if panel then return browse(delta) end
  if S and S.roll070 then
  if delta==0 then local ok,msg=shadetree_stand.roll070.park(S,save);note(msg);return ok end
  return true
 end
 if S and S.chest095 then
  if delta~=0 then return true end
  local ok,msg=M.fitout095.park(S,save)
  if msg then note(msg) end
  return ok
 end
 if S and S.tripod070 and shadetree_tripod070 then return tripod070(delta) end
 if delta==0 and S and shadetree_stand1000 and shadetree_stand1000.target090 and gameplay_walk.isWalking() then
  local i=shadetree_stand1000.target090(S,core_camera.getPosition(),core_camera.getForward())
  if i==0 then return M.secondary1000() end
  if i==-2 then
   local rack=shadetree_stand1000
   local serial=rack.selected(S.primary1000 or S.data)
   if not serial or not M.onStand120(serial) or link1000.busy118() then return false end
   if S.primary1000 and not M.secondary1000() then return false end
   if not S or S.primary1000 or not rack.park140(S.data,serial) then return false end
   if not save() then
    (S.data.business and S.data.business.stand1000 or S.data.stand1000).parked140=nil
    note("Rack save failed. Engine remains on the stand.")
    return false
   end
   link1000.unghost();S.visualChange=true
   note("Engine back on the rack   /   E at this handle to remount")
   return true
  end
  if i==-3 then
   local slot,last=shadetree_stand1000.parked140(S.data)
   if not slot or link1000.busy118() or not shadetree_stand1000.buy(S.data,slot) then return false end
   if M.secondary1000() then return true end
   if S and not S.primary1000 then shadetree_stand1000.park140(S.data,last.serial) end
   return false
  end
  if i==-1 then return control(1003) end
  if i then
   local ok,msg=shadetree_stand1000.buy(S.data,i)
   if ok and not save() then finish();return false end
   note(msg)
   return ok
  end
 end
 if delta==0 and S and shadetree_stand and shadetree_stand.roll070 and gameplay_walk.isWalking() and
  shadetree_stand.roll070.begin(S,core_camera.getPosition(),core_camera.getForward(),M.aimed183) then return true end
  if managed800() and gameplay_walk.isWalking() and not (shadetree_world700 and shadetree_world700.carry400 and shadetree_world700.carry400(S)) and shadetree_tow700 and shadetree_tow700.input390 and shadetree_tow700.input390(S,record,delta,S and S.primary1000 and save or M.save800,note) then return true end
  local route,key=M.focus240()
  if route=="station" then
   if delta==0 then return M.station240(key) end
   return false
  end
  if (route=="body" or route=="panel" or route=="chassis" or route=="probe") and gameplay_walk.isWalking() and vehicle() then
   if route=="panel" then
    S.coach={physical=true}
    shadetree_undercar.ensure(S.data).managed=true
   end
    local ok,msg=baseAct(core_camera.getPosition(),core_camera.getForward(),delta)
    if not ok and msg then return blocked(msg) end
    return ok
  end
  if M.blockedHood180() then
    M.stop()
    if delta==0 then return M.releaseHood901(vehicle()) end
    return false
  end
  if delta==0 and (not S or S.road170) and managed800() and shadetree_world700 and shadetree_world700.booking184 and shadetree_world700.booking184(record) then return M.mill184("open") end
  if (not S or S.road170) and managed800() and shadetree_world700 and shadetree_world700.useRoad then
    local ok,msg=shadetree_world700.useRoad(record,delta,M.save800)
    if ok~=nil then if msg then note(msg) end;return ok end
  end
  if S and not S.road170 and shadetree_world700 then
    local ok,msg,app,i=shadetree_world700.action(S,delta)
    if ok~=nil then
      if app then
       M.computer("open");M.computer("app",app)
       if i then M.computer("row",i) end
      else
       if ok and not save() then finish();return false end
       if ok and S.truck700 and not shadetree_career700.truckOnly(S.data) then
        local v=vehicle();closeTools();finish();release();clearMeter()
        local ready,why=begin(v,true);note(ready and msg or why);return ready
       end
       note(msg)
      end
      return ok
    end
  end
  if S and math.abs(delta)<=1 and M.sandbox1000("use",delta) then return true end
  if not route and delta==0 then
   local id=station800()
   if id then return M.station240(id) end
  end
  if S and S.truck700 and gameplay_walk.isWalking() and delta==0 then
    return M.computer("open")
  end
  if shop and not S and delta==0 and nearCounter() then return M.catalog() end
  if S and S.centre and not S.coach and not S.under and not S.diagnosis and not S.spray and not S.maintenance and delta==0 and not S.hand and not S.carry and gameplay_walk.isWalking() then
    local eye=core_camera.getPosition()
    if atCell(true) then
      if not S.transfer or S.transfer.stage~="stand" or S.data.service.index~=0 then return blocked("Place an engine upright on the stand in the main bay") end
      local plot,msg=shadetree_dyno.pull(S.data)
      if not plot then return blocked(msg or "Complete engine assembly") end
      M.stop();fixture(true)
      panel={tab=15,i=1,d=S.data,book=true,cell=true}
      repaint();return true
    end
    if (S.data.parcel or S.data.delivery>0 or S.data.ship>0) and (eye-shop.box(S.centre,S.rot)):length()<2.55 then
      local ok,msg=shadetree_desktop.unpack(S.data)
      if ok and not commitShop(S.data) then return false end
      note(msg);return ok
    end
    local function pointing(x)
      local r=S.centre+S.rot*(S.loft130 and vec3(shadetree_loft130.computer230(x,3.58,.99)) or vec3(x,3.58,.99))-eye
      return r:length()<2.1 and r:normalized():dot(core_camera.getForward())>.988
    end
    if shadetree_hands then
      local hit=shadetree_hands.target(S,eye,core_camera.getForward())
      if hit and not (shadetree_handling and (shadetree_handling.cartHit(S,eye,core_camera.getForward()) or shadetree_handling.overEngine(S,eye,core_camera.getForward()))) then
        local ok=control(hit)
        if ok and S and hit==10 then S.flipDelay=.52 end
        return ok
      end
    end
    local scope=S.centre+S.rot*(S.loft130 and vec3(-4.78,3.65,.91) or vec3(3.82,1.63,1.10))-eye
    if not S.rear1000 and scope:length()<2.15 and scope:normalized():dot(core_camera.getForward())>.962 then return M.instruments() end
    if pointing(.72) then return M.manual() end
    if pointing(1.41) then return M.computer("open") end
  end
  if S and not gameplay_walk.isWalking() and delta==0 then return blocked("Step out of the car to work on the engine") end
  if not S or not gameplay_walk.isWalking() or not vehicle() then return end
  local held805=shadetree_foley805 and shadetree_foley805.held(S)
  local ok,why=act(core_camera.getPosition(),core_camera.getForward(),delta)
  if not ok then
    if why then return blocked(why) end
  else
    if shadetree_systems and S and not S.maintenance and not S.spray and not S.coach and not S.under and not S.diagnosis then
      if not (shadetree_foley805 and shadetree_foley805.action(S,delta,held805)) then
        shadetree_systems.sound(delta==2 and "socket" or delta==0 and "metal" or S.data.tool==2 and "impact" or "socket",.26)
      end
    end
    local turning=math.abs(delta)==1
    -- A short, distinct click at either stop, also when holding the key.
    if turning and S and S.turnStop then turning=false; S.turnStop=nil end
    shadetree_spark.sound(turning and "turn" or "click")
  end
  return ok
end
function M.stop(delta)
  if S and S.driver105 and (not delta or delta==S.driver105.delta) then S.driver105=nil end
  if S and S.hold and (not delta or delta==S.hold.delta) then S.hold=nil end
end
function M.fastener901()
 if M.blockedHood180() then return false end
 if not S or S.hand and S.hand~="ratchet" or S.carry or S.hold or S.measure or S.orbit or S.test806 or S.transfer or S.bench900 or S.tools or S.coach or S.under and M.focus240()=="chassis" or S.diagnosis or S.maintenance or S.service or S.surgery or S.shortblock or S.ignition or S.spray then return false end
 if S.rear1000 and shadetree_bay1000 and shadetree_bay1000.driver105 and shadetree_bay1000.driver105(S,aim,-1) then return true end
 local a,k=aim(core_camera.getPosition(),core_camera.getForward())
 return (a=="lift" and k=="nut" and S.data.wing>0) or (S.hand=="ratchet" and (a=="rail" or a=="bolt"))
end
function M.start(delta)
  if M.runInput062("use",delta) then return true end
  if S and (S.tripod070 or S.roll070 or S.chest095) and not panel then return false end
  if not panel and S and not (S.tools or S.computer or S.supplies) and M.blockedHood180() then M.stop();return false end
  if S and S.rear1000 and S.timingLight and not S.tools then return M.sandbox1000("use",delta) end
  if S and S.test806 and not S.tools then note("Stop the V8 in Tools first");return false end
  if S and S.bench900 then return M.action(delta) end
  if S and (S.tools or S.coach or S.diagnosis or S.under and M.focus240()=="chassis") then return M.action(delta) end
  if S and (S.measure or S.carry or S.maintenance) then return M.action(delta) end
  if panel then return browse(delta) end
  if not S or not gameplay_walk.isWalking() then return end
  M.stop()
  if S.rear1000 and shadetree_bay1000 and shadetree_bay1000.driver105 then
   local id=shadetree_bay1000.driver105(S,aim,delta)
   if id then
    S.driver105={id=id,delta=delta,delay=.2}
    return M.sandbox1000("scroll",delta)
   end
  end
  if S.shortblock then
    local id=shadetree_shortblock.target(S,core_camera.getPosition(),core_camera.getForward())
    local ok=M.action(delta)
    if ok and S and id and (id:match("Bolt%d+") or id=="turn") then S.hold={key=id,delta=delta,delay=.30} end
    return ok
  end
  if S.surgery then
    local id=shadetree_surgery.target(S,core_camera.getPosition(),core_camera.getForward())
    local ok=M.action(delta)
    if ok and S and id and id:match("^bolt") then S.hold={key=id,delta=delta,delay=.30} end
    return ok
  end
  local a,k=aim(core_camera.getPosition(),core_camera.getForward())
  if S.service then
    local id=shadetree_service.target(S,core_camera.getPosition(),core_camera.getForward())
    local ok=M.action(delta)
    if ok and S and id then S.hold={key=id,delta=delta,delay=.30} end
    return ok
  end
  local ok=M.action(delta)
  if ok and S and not S.ignition and (a=="rail" or a=="bolt" or (a=="lift" and k=="nut")) then
    S.hold={kind=a,key=k,delta=delta,delay=.30}
  end
  return ok
end
local hint
-- Tool and hint text alternate within a frame. Keep both, and drop the texts
-- together with the key labels so a rebound control shows up within two seconds.
local prompts800,labels800,labelsUntil800
prompt800=function(text)
 if type(text)~="string" or not managed800() then return text end
 local now=os.time()
 if not prompts800 or now>labelsUntil800 or now<labelsUntil800-1 then
  local function labelFor(action,fallback)
   return shadetree_controls800 and shadetree_controls800.label and shadetree_controls800.label(action) or fallback
  end
  prompts800={};labelsUntil800=now+1
  labels800={wheel=labelFor("wheel","TAB"),lean=labelFor("lean","Alt J"),inspect=labelFor("inspect","Alt I"),
   quick=labelFor("leanQuick","Q").."   Lean in",
   tags={K=labelFor("use","E"),O=labelFor("tight","LMB"),U=labelFor("loose","RMB")}}
 end
 local out=prompts800[text]
 if not out then
  local l=labels800
  out=text:gsub("%f[%a]Tab%f[%A]",l.wheel):gsub("Alt J",l.lean):gsub("Alt I",l.inspect):gsub("Alt %+ right click",l.wheel):gsub("Alt T",l.wheel):gsub("%f[%a]([KOU])%f[^%a%-]",l.tags):gsub("%f[%a]Q   Lean in",l.quick)
  prompts800[text]=out
 end
 return out
end
local refused099,pointed099,action130
-- A refused E or scroll answers in the label the player is already reading.
local function refuse099(msg)
 local tools=shadetree_tools1000
 if S and S.contact111 and tools and tools.quiet194 and not tools.quiet194(msg,S.data,S.turn194) then return end
 refused099={name=pointed099,action=action130,text=msg,t=os.clock()+3}
end
M.refuse099=refuse099
function M.hint(name,text,tuning180,toolOverride210)
 -- Carrying one assembly can yield several actions with the same title.
 -- Retire a refusal immediately when the aim moves to a different action.
 pointed099,action130=name,text
 if refused099 then
  if not name or refused099.name~=name or refused099.action~=text or os.clock()>refused099.t then refused099=nil
  else text=refused099.text end
 end
 if S and S.notice and not panel and not S.tools and name then name,text="WORKSHOP",S.notice end
 local tool=S and S.data and ({"Hand ratchet","Cordless","Torque wrench"})[S.data.tool] or ""
 if name and S and S.rear1000 and shadetree_tools1000 then
  tool=(S.grip10 and not S.contact111 or S.hand or S.carry or S.bare10 or S.coach and S.coach.held or S.under and S.under.hand
    or S.fluids1000 and S.fluids1000.held or S.maintenance and S.maintenance.held) and "Hands" or shadetree_tools1000.current(S.data).label
 end
 if name and S and S.timingLight and name=="IGNITION" then tool="Timing light"
 elseif name and S and S.test806 and reading and tuning180 then name=name..string.format("   /   %d RPM",reading.rpm or 0)
 elseif name and S and S.test806 and reading and not S.diagnosis and name~="TEST TOOLS" and name~="HOOD CLOSED" then
  local r=reading
  local run=r.fire270
  name=string.format("V8 TEST   /   %d RPM",r.rpm or 0)
  tool=prompt800(S.inspect806 and "Tab   Stop" or "Tab   Stop or blip")
  if run and run.cranking then
   text=string.format("Oil %.1f psi   /   %.1f V",r.psi or 0,r.volts or 0)
   if run.weak>.25 or run.noFuel or run.uneven>.22 or run.blocked then text=text.."\n"..(r.note155 or "") end
  elseif run and run.running then
   text=string.format("Oil %.1f psi   /   %.1f V",r.psi or 0,r.volts or 0)
   if r.note155 then text=text.."\n"..r.note155 end
  else text=S.test806.start and "Starting" or "Checking for idle" end
 end
 if S and S.inspect105 and name and name:find("Green tight",1,true) then tool="" end
 if name=="WORKSHOP" or name=="AIR CLEANER" or name=="IN HAND" then tool="" end
 if name=="REDLINE" then tool="Garage computer" end
 if name=="Catch basin" or name=="Spill" or name=="Spill pad" or name=="Absorbent pads" or name=="Coolant drain" or name=="THROTTLE" or name=="RUN STAND" or name=="Two-post lift" or name=="TWO-POST LIFT" then tool="Hands" end
 if toolOverride210 then tool=toolOverride210 end
 text=prompt800(text)
 local contact=S and S.rear1000 and not S.notice and (not S.inspect105 or S.contact111=="card") and S.contact111 or nil
 local key=text and name..text..tool..(contact or "")
 if hint~=key then
  hint=key
  guihooks.trigger("ShadetreeHint",key and {name=name,text=text,tool=tool,fit=contact,keys=contact=="card" and shadetree_controls800.labels() or nil} or false)
 end
end
-- What the prompt said last, for the picture tours.
function M.prompt186() return pointed099,action130 end
function M.inBay184(v)
 local x,y,h=relative(v,M.spot100(v:getID()),home.rot)
 return not (math.abs(h)>1.1 or math.abs(x)>1.1 or math.abs(y)>1.45 or v:getDirectionVector():dot(home.rot*vec3(0,1,0))<.93)
end
-- Bind whichever of the two cars the player is driving. Its own record then
-- takes the wear, and the car itself is set up from that record.
local function bind184(car)
 if not shadetree_installed.ready(car) then return false end
 flushMeter()
 local data,why=loadRecord(car:getID())
 if not data then note(why or "Cannot load this workshop");return false end
 hold184(car:getID())
 restoreShell()
 shadetree_installed.apply(car,data,false)
 S={id=car:getID(),data=data,transfer=data.service.stage~="vehicle" and {} or nil}
 local ok,e=pcall(sync)
 S=nil
 if not ok then log("E","Shadetree","Customer car sync failed "..tostring(e));return false end
 if shadetree_visit184.is(car:getID()) then shadetree_visit184.stands("yard") end
 if shadetree_coach600 then shadetree_coach600.park(car,data) end
 return true
end
-- Whichever car was driven in is the car in the bay. Nothing moves by itself.
local function turn184(a,walk)
 local visit=shadetree_visit184
 a.own=a.own or a.id
 if not visit or not visit.ready() then a.id=a.own;return end
 local driven=not walk and be:getPlayerVehicleID(0)
 if driven and (driven==a.own or visit.is(driven)) then
  if S and S.id~=driven then
   if S.lifting or S.liftBase or S.settling or S.hoist140 then return true end
   local ok,why=M.close800()
   if not ok then if a.told184~=why then note(why);a.told184=why end;a.delay=1 end
   return true
  end
  a.told184=nil
  if not S and activeId~=driven then
   if not bind184(scenetree.findObjectById(driven)) then a.delay=1 end
   a.id=driven
   return true
  end
  a.id=driven
 elseif not S and home then
  a.id=activeId==visit.id and visit.id or a.own
  for _,id in ipairs({a.own,visit.id}) do
   local v=scenetree.findObjectById(id)
   if v and M.inBay184(v) then a.id=id;break end
  end
 elseif S then a.id=S.id end
end
-- The controlled project is identified by the vehicle received at launch.
-- A donor, another Barstow or the D-series must never inherit its saved engine.
local function autoBay800(dt)
 local a=auto800
 if not a or not managed800() or pending or M.moving700 or panel then return end
 -- Walking-mode resets can arrive after entry. Only a detached project
 -- needs rebinding. An active bay cannot consume a pending refresh.
 if refresh and S and S.id==a.id and not M.rebind then refresh=nil end
 if refresh then return end
 a.delay=math.max(0,a.delay-dt)
 local walk=gameplay_walk.isWalking()
 if walk then
  a.walked=true
  -- A quick re-entry must bind the wheels before the moving-car cleanup.
  if S then a.delay=0 end
 end
 if S and S.road170 and walk and a.delay<=0 then
  local distance=(core_camera.getPosition()-S.road170.floor):length()
  if distance>30 or distance>11 and not (S.grip10 or S.hand or S.carry or S.under and (S.under.lift or S.under.hand) or S.fluids1000 and S.fluids1000.held) then
   if not M.close800() then a.delay=1 end
   return
  end
 end
 if a.delay>0 or S and walk then return end
 if (shadetree_visit184 and shadetree_visit184.id or a.own and a.id~=a.own) and turn184(a,walk) then return end
 local v=scenetree.findObjectById(a.id)
 if not v or v:getJBeamFilename()~=platform.id then return end
 if S then
  if S.id~=a.id or S.truck700 or walk or not a.walked or be:getPlayerVehicleID(0)~=a.id then return end
  if S.lifting or S.liftBase or S.transfer or S.settling then return end
  if S.diagnosis and v:getVelocity():length()<.25 then return end
  local why=shadetree_undercar and shadetree_undercar.blocked(S.data)
  local rolling=why and shadetree_chassis and shadetree_chassis.wheelsOnly142(v,S.data)
  if why then
   if a.unready090~=why then note((rolling and "No drive   /   " or "Workshop open   /   ")..why);a.unready090=why end
   if not rolling then a.delay=1;return end
  end
  a.unready090=nil
  local ok,msg=M.close800(rolling)
  if not ok then a.delay=2;note(msg) end
  return
 end
 if not home or not walk or v:getVelocity():length()>.2 then return end
 local spot=M.spot100(a.id)
 if not M.inBay184(v) then
  if not shadetree_roadside170 or not record or activeId~=a.id or record.service.stage~="vehicle" or
   (core_camera.getPosition()-v:getPosition()):length()>4.6 or
   (shadetree_crew100 and shadetree_crew100.on()) or
   (shadetree_mode800 and shadetree_mode800.busy()) or
   (shadetree_world700 and shadetree_world700.carry400 and shadetree_world700.carry400() and not shadetree_world700.parcel184(record)) then return end
  local ok,msg=begin(v,false,true)
  if not ok then if msg then note(msg) end;a.delay=3 end
  return
 end
 if (core_camera.getPosition()-spot):length()>13 then return end
 local ok,msg=begin(v,true)
 if not ok then note(msg);a.delay=3 end
end
local lastSwitch120,hold120,wait120,seen193=nil,nil,0
function M.launch120(id,button)
 if button==0 and hold120 and id==hold120 then
  local v=scenetree.findObjectById(id)
  hold120=nil
  if v then v:queueLuaCommand('if stgRace120 then stgRace120.hold(false) end') end
  return true
 end
 if not record or id~=activeId or not shadetree_race120 then return false end
 local v=be:getPlayerVehicle(0)
 if not v or v:getID()~=id then return false end
 if button==2 then
  v:queueLuaCommand('if stgRace120 then stgRace120.cycle() end')
 elseif button==1 and not hold120 then
  hold120=id
  v:queueLuaCommand('if stgRace120 then stgRace120.hold(true) end')
 end
end
function M.nitrous170(what)
 local v=record and activeId and be:getPlayerVehicle(0)
 if not v or v:getID()~=activeId or not shadetree_performance then return end
 local ok,msg=shadetree_performance.cabin(record,what,activeId)
 if ok then dirty=true end
 if msg then note(msg) end
end
local function hud120(dt)
 if not shadetree_race120 then return end
 wait120=wait120-dt
 if wait120>0 then return end
 wait120=.12
 local v=record and activeId and be:getPlayerVehicle(0)
 local ui=false
 if v and v:getID()==activeId then
  local h=shadetree_race120.status(activeId) or {}
  local cap=shadetree_race120.capability(record)
  local available=cap.lineLock==true or cap.transbrake==true or cap.twoStep==true
  local p=record.performance
  local X=require("power120")
  local list=p and (p.n120 or p.roots and p.roots.size>0) and X.warnings(record) or {}
  local n2o=p and p.kit and p.switch and shadetree_performance.indicator(record) or nil
  local running=record.vehicle600 and record.vehicle600.running
  local kit=running and running.track and running.track.own
  if kit and kit.lineLock and cap.lineLock~=true then
   list[#list+1]={2,"The line lock does not hold","lock"}
  end
  if not seen193 or seen193.id~=activeId then seen193={id=activeId} end
  local text=reading and (reading.rpm or 0)>400 and X.notice193(list,seen193,os.clock(),reading.rpm)
  if text then require("stgSay193").say(text,5,"stgPower") end
  if available or n2o then
   ui={id=activeId,switches=available,transbrake=cap.transbrake==true,brake=h.brake,limit=h.limit,lock=h.lock,mode=h.mode or "off",held=h.held or false,event=h.event,n2o=n2o,purge=p and p.n120 and p.n120.purge or false,heat=p and p.n120 and p.n120.heater and (p.n120.on and "on" or "off") or false,armed=p and p.armed or false,auto=p and p.auto or false}
  end
 end
 if not ui and hold120 then M.launch120(hold120,0) end
 local key=ui and table.concat({ui.id,ui.mode,tostring(ui.held),tostring(ui.transbrake),tostring(ui.brake),tostring(ui.limit),tostring(ui.lock),tostring(ui.switches),ui.event or "",ui.n2o or "",tostring(ui.purge),tostring(ui.heat)},"/") or nil
 if key~=lastSwitch120 then
  lastSwitch120=key
  guihooks.trigger("ShadetreeLaunch120",ui)
 end
end
-- Leave input, aim, tool tracking and physics at full rate. Only reuse the
-- last placement pass for stationary work with the engine stopped.
-- The Bay 2 car, its hardware and targets still update on every frame. A jack
-- session reads both cars, and an open drain animates its stream, so
-- either one keeps the whole shop awake while a customer is in.
function M.place410(s,v,dt,sim)
 local u=s.under
 local drip=s.fluids1000 and s.fluids1000.drip057
 local idle=s.centre and s.rear1000 and not (s.transfer or s.truck700 or s.coach or s.coachChanged or s.spray or
  s.carry or s.hand or s.held1000 or s.hold or s.orbit or s.measure or s.diagnosis or s.test806 or
  s.lifting or s.settling or s.test370 or s.surgery or s.shortblock or s.visualChange or s.bench900 or s.roll070 or
  s.maintenance or s.posture155 and s.posture155.roll or s.fluids1000 and s.fluids1000.held or
  u and (u.hand or u.machine or u.descending or u.rig350 and shadetree_chassis.jack350.carrying(u)) or
  reading and (reading.rpm or 0)>0 or s.run806 and (s.run806.rpm or 0)>0 or s.wake10 or
  s.bayCar and (u or drip and drip.left>0))
 -- A loose part in the hands moves by itself. Only the floor and bench items
 -- have to follow the view, the engine and the shop keep their slow pace.
 local grip=s.grip10
 if grip and (s.road170 or s.bayCar or not shadetree_bay1000) then idle=false end
 local last=idle and s.rest410
 if last and last.mode==u and last.car==s.bayCar and last.grip==grip and last.time+dt<.105 and (v:getPosition()-last.pos):length()<.00025 then
  last.time=last.time+dt
  last.sim=last.sim+sim
  -- A swinging door can keep moving its hinge bolts long after unloading.
  -- Track the panel at full rate without waking the rest of the shop.
  if last.panels or s.bayCar then shadetree_coach600.position(s,v,spawnProp,move) end
  if grip then
   shadetree_bay1000.position(s,spawnProp,move)
   if shadetree_surface280 then shadetree_surface280.position(s,spawnProp,move) end
  end
  return
 end
 local before=s.stats805 and s.stats805.moved
 s.panelMoves502=0
 s.net180=idle and {} or nil
 position(v,sim+(last and last.sim or 0))
 local parts,panels=before and s.stats805.moved-before-s.panelMoves502 or 0,s.panelMoves502
 if idle and parts~=0 then parts,panels=M.net180(s,grip) end
 s.net180=nil
 s.rest410=idle and before and parts==0
   and {mode=u,car=s.bayCar,grip=grip,pos=v:getPosition(),time=0,sim=0,panels=panels>0} or nil
end
-- Did anything end the pass somewhere else, and was it only a body panel?
function M.net180(s,grip)
 local parts,panels=0,0
 if not next(s.net180) then return 1,0 end
 for k,a in pairs(s.net180) do
  local b=s.pose805 and s.pose805[k]
  -- A parked car creeps on its springs. A quarter of a millimetre is no motion:
  -- the next pass, a tenth of a second on, takes it up.
  if not b or a[1]~=b.id or a[10]~=b.buried or not b.buried and (a[2]~=b.scale or math.abs(a[3]-b.x)>=.00025 or math.abs(a[4]-b.y)>=.00025 or math.abs(a[5]-b.z)>=.00025
   or math.abs(a[6]-b.a)>=.00015 or math.abs(a[7]-b.b)>=.00015 or math.abs(a[8]-b.c)>=.00015 or math.abs(a[9]-b.w)>=.00015) then
   if a[11]=="loose" then if not grip then parts=parts+1 end elseif a[11] then panels=panels+1 else parts=parts+1 end
  end
 end
 return parts,panels
end
local function tick(dt,dtSim)
 if package.loaded.stgTrail170 then package.loaded.stgTrail170.age(dtSim or dt) end
 meter140.update()
 if S and (S.live062 or S.warm062) then shadetree_stand.run062.tick(S,dtSim or dt) end
 if S and S.crankSave060 then
  S.crankSave060=S.crankSave060-dt
  if S.crankSave060<=0 and not save() then finish();note("Garage save failed");return end
 end
  if pending310 then M.refresh310() end
  if S and S.lampMount155 and S.port155~=3 and S.mount and (S.lampMount155-S.mount):length()>.8 then S.port155=2;M.worklight155() end
  if S and guihooks and S.sentInspect155~= (not not S.inspect105) then
   S.sentInspect155=not not S.inspect105
   guihooks.trigger("ShadetreeInspection155",S.sentInspect155)
  end
  hud120(dt)
  local build=S and S.data or record
  if build and build.performance and build.performance.kit and activeId then
    local power=require("power120")
    local car=scenetree.findObjectById(activeId)
    local wet186=shadetree_performance.wet186
    if car and wet186 then
     wet186.rattle(build,reading and reading.rpm or 0,dtSim or dt)
     wet186.knock(build,car:getVelocity():length(),dtSim or dt)
    end
    if power.update(build,dtSim or dt) then
     if car and M.plain111(power.packet(build)) then car:queueLuaCommand("if stgCarb and stgCarb.power120 then stgCarb.power120("..power.packet(build)..") end") end
     dirty=true
    end
  end
  if S and S.test806 then M.tick806(dtSim or dt) end
  if shadetree_foley805 then shadetree_foley805.update(S,dt) end
  if shadetree_feel805 then shadetree_feel805.tick(S,dt) end
  if shadetree_tow700 and shadetree_tow700.poll then
    local ok,msg,d,undo=shadetree_tow700.poll(dt,dtSim or dt,build)
    if ok and ((S and S.data~=d) or not persist(d)) then
      if undo then undo() end
      msg="Flatbed save failed   /   fee waived"
    end
    if msg then note(msg) end
  end
  if shadetree_radio900 then shadetree_radio900.update(S,dt) end
  if shadetree_clock600 and shadetree_clock600.tick(S and S.data or record,dtSim or dt) then
    if shadetree_club900 and (S or record) then shadetree_club900.update(S and S.data or record) end
    -- Named garages already checkpoint the clock. Bound legacy clock-only writes.
    if not auto800 then
      M.clockWrites805=(M.clockWrites805 or 0)+1
      if M.clockWrites805>=6 then dirty=true;M.clockWrites805=0 end
    end
  end
  if M.moving700 then
    local r=M.moving700;r.t=r.t-dt
    if r.t>0 then return end
    M.moving700=nil
    local v=scenetree.findObjectById(r.id)
    if v and (v:getPosition()-r.p):length()<2 and v:getVelocity():length()>.22 and (r.tries or 0)<8 then
     r.tries=(r.tries or 0)+1;r.t=.4;M.moving700=r;return
    end
    logmsg("Alder delivery "..(v and tostring(v:getPosition()) or "missing"))
    if v and (v:getPosition()-r.p):length()<2 then
     local ok,msg=begin(v,true)
     if ok then M.pin() else logmsg("Alder "..tostring(msg));note(msg) end
    else note("Bay occupied. Reopen at a clear location.") end
    return
  end
  if pending then
    pending.delay=pending.delay-dt;pending.ttl=pending.ttl-dt
    if pending.delay<=0 then
      local car=be:getPlayerVehicle(0)
      if car and shadetree_installed.ready(car) then
        car:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
        local ok,why=begin(car,true)
        if ok or pending.ttl<0 then pending=nil;note(why or "Garage ready") end
      elseif pending.ttl<0 then
        pending=nil;note("Choose the Shadetree 353 in Additional Modification and reopen the garage")
      end
    end
    return
  end
  if refresh and not S and shadetree_installed and (auto800 or not named800()) then
    refresh=refresh-dt
    if refresh<=0 then
      local rebinding=M.rebind
      local wanted=rebinding or auto800 and auto800.id
      local car=wanted and scenetree.findObjectById(wanted)
      if not wanted then car=be:getPlayerVehicle(0) end
      M.rebind=nil
      if car and shadetree_installed.ready(car) then
        local data=loadRecord(car:getID())
        if data then
          local setup=data.business and data.business.car500
          if not rebinding and setup and setup.managed and shadetree_chassis and car:getVelocity():length()<.2 and data.service.stage=="vehicle" and shadetree_chassis.fit(car,data) then
            M.rebind=car:getID();refresh=.75;return
          end
          shadetree_installed.apply(car,data,false)
          S={id=car:getID(),data=data,transfer=data.service.stage~="vehicle" and {} or nil}
          sync(); S=nil
          if shadetree_coach600 then shadetree_coach600.park(car,data) end
          if managed800() and shadetree_crash410 then shadetree_crash410.restore420(car,data) end
        end
      end
      refresh=nil
    end
  end
  autoBay800(dt)
  if shadetree_visit184 and managed800() and home and not pending and not refresh and not M.moving700 and shadetree_mode800.status()=="play"
   and not (shadetree_crew100 and shadetree_crew100.on()) then
   local ours=shadetree_visit184.main() or S and (S.primary1000 or S.data) or record
   local why=ours and shadetree_visit184.tick(dt,ours,home.centre,home.rot)
   if why then note(why) end
  end
  local fuelTitle,fuelText
  if shadetree_fuel210 and managed800() then
    fuelTitle,fuelText=shadetree_fuel210.tick(record,activeId and scenetree.findObjectById(activeId),S,dt,panel or shadetree_mode800.busy())
  end
  if S and S.flipDelay then
    S.flipDelay=S.flipDelay-dt
    if S.flipDelay<=0 then
      S.flipDelay=nil
      if not panel and not S.tools and not S.carry and gameplay_walk.isWalking() then turnStand(3) end
    end
  end
  if S and S.notice then
    S.noticeTime=S.noticeTime-dt
    if S.noticeTime<=0 or panel or S.tools then S.notice=nil;M.hint() end
  end
  local townTitle,townText
  if (not S or S.road170) and managed800() and shadetree_world700 and shadetree_world700.road then
    townTitle,townText=shadetree_world700.road(record,dt,panel or shadetree_mode800.busy())
  end
  local rt390,ri390
  if not S and not panel and managed800() and not shadetree_mode800.busy() and shadetree_tow700 and shadetree_tow700.hint390 and not (shadetree_world700 and shadetree_world700.carry400 and shadetree_world700.carry400()) then
   rt390,ri390=shadetree_tow700.hint390(nil,record)
  end
  if rt390 then M.hint(rt390,ri390,nil,"Hands")
  elseif not S and fuelTitle then M.hint(fuelTitle,fuelText)
  elseif not S and townTitle then M.hint(townTitle,townText)
  elseif not S and not panel and managed800() and gameplay_walk.isWalking() and shadetree_mode800.project901 and grille901(shadetree_mode800.project901()) then
    M.hint("HOOD",M.raisedHood180(shadetree_mode800.project901()) and "E   Close hood" or "E   Release both latches")
  elseif hint and (not S or panel) then M.hint() end
  if not activeId and record then flushMeter();clearMeter() end
  elapsed=elapsed+dt
  if elapsed>2 then elapsed=0;flushMeter() end
  if S and S.orbit then shadetree_orbit.tick(S,dt) end
  garageTick(dt)
  if shadetree_radio900 then shadetree_radio900.am(S,dt);if S then shadetree_radio900.draw(S,spawnProp,move) end end
  if shadetree_strip then
    local player=be:getPlayerVehicle(0)
    local build=activeId and player and player:getID()==activeId and activeBuild or nil
    if record and player and player:getID()==activeId and not S and shadetree_crash410 and shadetree_crash410.live170 and shadetree_crash410.live170({id=activeId,data=record},player,dtSim or dt) then
     dirty=true;pending310=pending310 or {project=record,id=activeId}
    end
    local gone119=shadetree_distance806 and record and shadetree_distance806.meters(record)
    if shadetree_distance806 and shadetree_distance806.tick(activeId and player and player:getID()==activeId and not S and reading and reading.rpm>400 and record or nil,player,dtSim or dt) then dirty=true end
    local shook=gone119 and not S and shadetree_front1100 and shadetree_front1100.shake119 and shadetree_front1100.shake119(record,shadetree_distance806.meters(record)-gone119)
    if shook then
     dirty=true
     pending310=pending310 or {project=record,id=activeId}
     if shook=="lost" then
      if shadetree_systems then shadetree_systems.sound("metal",.6,.7) end
      note("Something heavy just clattered down the road behind you")
     end
    end
    if shadetree_scale160 then shadetree_scale160.tick(dtSim or dt,home,S,player,activeId,record) end
    shadetree_strip.location(home and home.centre,home and home.rot,S~=nil,build)
    if shadetree_racing then shadetree_racing.bind(record,activeId,S~=nil or panel~=nil,persist,activeBuild,reading) end
  end
  if home and parked and parked.tied900 and shadetree_rollers and shadetree_rollers.locked then
    local on=shadetree_rollers.locked()
    if home.tie900~=parked.tied900 or home.on900~=on then
      local obj=scenetree.findObjectById(parked.tied900)
      if obj then
        local q=home.rot
        local p=home.centre+q*vec3(9,0,on and 0 or -30)
        if shadetree_loft130 then p=p+q*shadetree_loft130.offset(home.centre,"rollers") end
        obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
        home.tie900,home.on900=parked.tied900,on
      end
    end
  end
  if shadetree_rollers then shadetree_rollers.location(home and home.centre,home and home.rot,S~=nil,activeBuild,record,persist,activeId) end
  if panel and not accessible(panel) then if panel.cell then fixture(false) end;panel=nil end
  if S and S.inTransit and shop.remaining(S.data)==0 then
    S.inTransit=false
    shop.place(S,S.centre,spawnProp,move,S.data)
    if panel then panel.message="Parcel ready outside the door";repaint() end
    shadetree_spark.sound("click")
  end
  if panel and panel.run then
    local state=shadetree_business.step(panel,dt)
    if state=="save" then commitShop(panel.d) end
    if state then repaint() end
  end
  if panel~=drawn then repaint() end
  if shop and (S and S.centre or home) and not (panel or S and S.road170) then
    local c,q=(S and S.centre or home.centre),(S and S.centre and S.rot or home.rot)
    local eye=core_camera.getPosition()
    local p=shop.store(c,q)
    if (p-eye):length()<16 then
      debugDrawer:drawTextAdvanced(p+z*3.6,"REDLINE    /    "..math.floor((p-eye):length()).." m    /    K at counter",ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,230))
    end
    if S and S.centre and not S.inTransit and (S.data.parcel or S.data.delivery>0 or S.data.ship>0) then
      debugDrawer:drawTextAdvanced(shop.box(c,q)+z*.38,"Delivery   K unpack",ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,230))
    end
  end
  if not S then
    if not parked and scenetree.MissionGroup and be:getPlayerVehicle(0) then
      loadHome()
      displayHome()
    end
    return
  end
  local v=vehicle()
  if S.relocate700 then
    S.relocate700=nil
    if home then S.computer.message="Unpin garage with Ctrl Shift P before moving"; M.computer("refresh");return end
    if not v or v:getVelocity():length()>.2 or not gameplay_walk.isWalking() or not save() then note("Park and step out first");return end
    local p,q=shadetree_world700.home()
    for _,car in activeVehiclesIterator() do
     if car:getID()~=S.id and car:getID()~=be:getPlayerVehicleID(0) and not M.ghost100(car:getID()) and (car:getPosition()-p):length()<4 then note("Clear the Alder bay first");return end
    end
    local id=S.id
    finish();shadetree_tow700.clear()
    spawn.safeTeleport(v,p+z*.16,q,true,nil,false,false,false)
    v:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1)")
    spawn.safeTeleport(be:getPlayerVehicle(0),p+q*vec3(1.46,2.36,.2))
    logmsg("Alder dispatch "..id.." / "..tostring(p));M.moving700={id=id,t=1.9,p=p};return
  end
  local held120=link1000.held()
  if v and shadetree_chassis and shadetree_chassis.jack350 and not held120.liftBase then shadetree_chassis.jack350.tick(held120,dtSim or dt) end
  if held120.liftBase and shadetree_chassis then shadetree_chassis.tick(held120,dt) end
  if S.settling then S.settling=S.settling-dt;if S.settling<=0 then S.settling=nil end end
  local jack=S.under
  if S.rear1000 and jack and jack.descending and not (jack.lift or jack.hand or jack.machine or S.liftBase or S.lifting or S.settling or S.grip10 or S.hand or S.carry or S.posture155 and S.posture155.roll) then
   jack.descending=nil
   if shadetree_undercar.toggle(S) then shadetree_chassis.mask(S,true);S.parkHubs240=nil end
  elseif jack and jack.board183 and shadetree_undercar.standUp183(S) then
   shadetree_chassis.mask(S,true);S.parkHubs240=nil
  end
  if not v or not held120.liftBase and not S.settling and v:getVelocity():length()>.8 and not (S.shared100 or shadetree_crew100 and shadetree_crew100.watching(S.id) and shadetree_crew100.lifting100(S)) then finish();return end
  if shadetree_bay1000 and S.centre and not S.truck700 and shadetree_bay1000.step(S,dt) and not save() then finish();return end
  if S.notice170 then note(S.notice170);S.notice170=nil end
  if S.strips170 then shadetree_furniture140.tick(M.fitout095.strips(S),dt,move) end
  if S.drawer095 then
    local warning=M.fitout095.slide(S,dt,move,save)
    if warning then note(warning) end
  end
  if S.hoist140 then
    local warning=shadetree_gantry140.tick(S,dtSim or dt,v)
    if warning then note(warning) end
    if not S then return end
    if S.hoist140 then
      position(v,dtSim or dt)
      M.hint("CHAIN HOIST",S.hoist140.label)
      return
    end
  end
  if S.roll070 then
   if panel or S.tools or not gameplay_walk.isWalking() or not shadetree_stand.roll070.live(S) then
    shadetree_stand.roll070.cancel(S,shadetree_stand.pose070)
   else
    local hint=shadetree_stand.roll070.tick(S,shadetree_stand.pose070,core_camera.getPosition(),dt,save)
    M.place410(S,v,dt,dtSim or dt)
    M.hint("ENGINE STAND",hint)
    return
   end
  end
  if S.chest095 then
   if panel or S.tools or S.computer or not gameplay_walk.isWalking() then M.fitout095.cancel(S,move)
   else
    local hint=M.fitout095.roll(S,move,core_camera.getPosition(),dt,save)
    M.place410(S,v,dt,dtSim or dt)
    if S.chest095 then M.hint("TOOL CHEST",hint) else note(hint) end
    return
   end
  end
  M.place410(S,v,dt,dtSim or dt)
  if S.tools and (panel or not gameplay_walk.isWalking()) then closeTools() end
  quiet119=hint and 0 or quiet119+dt
  if quiet119>1 then quiet119=0;M.quietLift119() end
  if panel or S.tools then return end
  if not S.road170 and shadetree_world700 and shadetree_world700.tick(S,dt,spawnProp,move) then return end
  if not gameplay_walk.isWalking() then
    if managed800() then M.hint() else M.hint("WORKSHOP",S.centre and "Step out to work   /   Alt T tools   /   Ctrl Shift G close" or "Step out to work   /   Ctrl Shift H close") end
    if S.measure then shadetree_measure.stop(S) end
    -- A loose item already has a saved resting position. Release the
    -- temporary grip when entering the car, keeping its identity intact.
    S.crank060=nil
    if S.grip10 then S.grip10=nil;S.grip805=nil;S.dirtyBench1000=true end
    if S.tripod070 and shadetree_tripod070 then shadetree_tripod070.cancel(S,move) end
    if S.under and S.under.rig350 and shadetree_chassis.jack350.carrying(S.under) then S.under.hand=nil end
    if S.coach then S.coach.held,S.coach.yaw=nil,nil end
    S.carry=nil;S.maintenance=nil
    if S.zoom then core_camera.unicycleZoomToggle(0);S.zoom=nil end
    M.stop();return
  end
  S.contact111=nil;S.marked111=nil
  if S.trunk170 then
   local title,help=shadetree_roadside170.hint(S)
   if title then M.hint(title,help,nil,"Hands");return end
   if townTitle and shadetree_world700.parcel184 and shadetree_world700.parcel184(S.data) then M.hint(townTitle,townText,nil,"Hands");return end
  end
  if not S.road170 and link1000.auto(dt) then return end
  if shadetree_crew100 and shadetree_crew100.on() then
   local title,text=shadetree_crew100.hint(core_camera.getPosition(),core_camera.getForward())
   if title then M.hint(title,text);return end
  end
  if S.tripod070 and shadetree_tripod070 then M.hint(shadetree_tripod070.draw(S,move));return end
  if shadetree_stand1000 and shadetree_stand1000.target090 then
   local i,text=shadetree_stand1000.target090(S,core_camera.getPosition(),core_camera.getForward())
   if i then M.hint("ENGINE STAND",text);return end
  end
  if shadetree_stand and shadetree_stand.roll070 and shadetree_stand.roll070.handle(S,core_camera.getPosition(),core_camera.getForward(),M.aimed183) then
   M.hint("ENGINE STAND","K   Roll stand");return
  end
  if S.crank060 and shadetree_phase260 then
   local title,text=shadetree_phase260.look(S,core_camera.getPosition(),core_camera.getForward())
   if title then S.notice=nil;M.hint(title,text);return end
  end
  if fuelTitle then M.hint(fuelTitle,fuelText,nil,shadetree_fuel210.held() and "Fuel jug" or "Hands");return end
  if shadetree_tow700 and shadetree_tow700.hint390 then
   local title,info=shadetree_tow700.hint390(S,record)
   if title then M.hint(title,info,nil,"Hands");return end
  end
  if S.base062 then
   local rig=shadetree_stand.run062
   local k=rig.target(S,core_camera.getPosition(),core_camera.getForward())
   if k then
    local label,help=rig.hint(S,k)
    M.hint(label,help,nil,"Hands");return
   end
  end
  local route,station,name,cmd=M.focus240()
  if not route then station,name,cmd=station800()
  elseif route~="station" then station=nil end
  if station then M.hint(name,"K   "..cmd);return end
  if route=="panel" then shadetree_coach600.draw(S,dt);return end
  if route=="chassis" then shadetree_undercar.draw(S,dt);return end
  if route=="probe" then shadetree_diagnosis.draw(S,dt);return end
  if M.blockedHood180() then
    M.stop()
    M.hint("HOOD CLOSED","Release both latches at the center of the grille")
    return
  end
  if S.truck700 then
    M.hint("SHOP TRUCK",managed800() and "K   Open MotorMart   /   Alt T   Garage computer" or "K   Open MotorMart   /   Alt T   Garage computer and files")
    return
  end
  if shadetree_feel805 then shadetree_feel805.draw(S) end
  if S.timingLight and S.rear1000 then shadetree_spark.draw(S,v,dt);return end
  if S.adjust180 and shadetree_bench900 then
   local id,tool=shadetree_bench900.pick180(S,core_camera.getPosition(),core_camera.getForward())
   if id then
    shadetree_bench900.focus180(S,id,tool)
    local label,help=shadetree_bench900.prompt180(S,id,tool)
    if S.live062 then label=label..string.format("  /  %d RPM",S.live062.packet.rpm) end
    M.hint(label,help,true)
    return
   end
  end
  if S.test806 then M.hint("V8 TEST","Starting");return end
  if S.live062 then
   local eye,f=core_camera.getPosition(),core_camera.getForward()
   local rel=S.mount-vec3(0,0,.18)-eye
   if S.inspect105 and rel:length()<2.35 and rel:dot(f)>0 and (rel-f*rel:dot(f)):length()<.5 then
    local p=S.live062.packet
    M.hint("RUN STAND",string.format("%d RPM   /   Oil %.1f psi   /   Water %d F",p.rpm,p.psi,p.coolantTemp))
   else M.hint() end
   return
  end
  if shadetree_bay1000 and S.centre and not (S.truck700 or S.test806 or S.bench900 or S.coach or S.diagnosis or S.measure or S.orbit or S.spray) then
   local bay=shadetree_bay1000
   if S.driver105 then
    local run=S.driver105
    run.delay=run.delay-dt
    if bay.driver105(S,aim,run.delta)~=run.id then S.driver105=nil
    elseif run.delay<=0 then
     run.delay=.14
     if not M.sandbox1000("scroll",run.delta) then M.stop() end
     if not S then return end
    end
   end
   if bay.preview105 then bay.preview105(S) end
   if shadetree_wrench105 then
    local title,info=shadetree_wrench105.draw(S,aim)
    if title then M.hint(title,info);return end
   end
   local name,text=shadetree_bay1000.hint(S,aim)
   if name then M.hint(name,text);return end
  end
  if S.coach then shadetree_coach600.draw(S,dt);return end
  if shadetree_handling700 and shadetree_handling700.draw(S) then return end
  if S.under and S.rear1000 and not shadetree_direct1000.tied192(S) and shadetree_stand and shadetree_stand.handle130 then
   local id,name=shadetree_stand.handle130(S,core_camera.getPosition(),core_camera.getForward())
   if id then M.hint(id==24 and "Engine stand" or "Chain hoist","K   "..name);return end
  end
  if S.under and not S.hand and not S.grip10 and not S.carry then shadetree_undercar.draw(S,dt);return end
  if S.measure then shadetree_measure.tick(S);return end
  if S.maintenance then
    if shadetree_maintenance.draw(S,dt) then
      if not save() then finish();return end
      position(vehicle())
    end
    return
  end
  if S.centre and shadetree_finish then
    local active,changed=shadetree_finish.draw(S,dt)
    if changed then
      S.visualChange=true
      if not save() then finish();return end
      position(vehicle())
    end
    if active then M.stop();return end
  end
  if shadetree_handling and shadetree_handling.draw(S) then M.stop();return end
  if shadetree_hands and S.centre and not S.hold then
    local id,name=shadetree_hands.target(S,core_camera.getPosition(),core_camera.getForward())
    if id and not shadetree_handling.overEngine(S,core_camera.getPosition(),core_camera.getForward()) then
      if id==24 then M.hint("Engine stand","K   "..name)
      elseif id==9 then M.hint("Chain hoist","K   "..name)
      elseif id==19 or id==20 then M.hint("Workbench","K   "..name)
      else M.hint(name,id==10 and "Tap K   45°    /    Hold K   180°" or id==14 and "K   Choose diagnostic tool" or "K   Interact") end
      return
    end
  end
  if shadetree_radio900 then
   local radio,help=shadetree_radio900.hint(S)
   if radio then M.hint(radio,help,nil,"Hands");M.stop();return end
  end
  if atCell(true) then M.hint("DYNO 01","K   Dock stand engine and open console");M.stop();return end
  if atLaptop() then
    local eye=core_camera.getPosition()
    local dir=S.centre+S.rot*(vec3(1.41,3.6,1.06)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"counter") or vec3(0,0,0)))-eye
    if dir:normalized():dot(core_camera.getForward())>.985 then
      M.hint("REDLINE","K   Open parts catalog");M.stop();return
    end
  end
  if S.transfer and not S.hand and not S.carry and S.data.service.index==0 and not S.hold then
    local a,k=aim(core_camera.getPosition(),core_camera.getForward())
    if a=="take" then M.hint("BENCH","K   Take "..label[k].."   /   Intake");return end
  end
  if S.surgery then
    local k=shadetree_surgery.target(S,core_camera.getPosition(),core_camera.getForward())
    if k and k:match("^spring") then
      if not S.objects.compressor then spawnProp("compressor") end
      move("compressor",S.surgeryTargets[k]-z*.026,S.rot)
    elseif S.objects.compressor then move("compressor",S.bench-z*30,S.rot) end
  elseif S.objects.compressor then move("compressor",S.bench-z*30,S.rot) end
  if S.service or S.surgery or S.shortblock then
    local mode=S.shortblock and shadetree_shortblock or S.surgery and shadetree_surgery or shadetree_service
    local hold=S.hold
    if hold then
      local key=mode.target(S,core_camera.getPosition(),core_camera.getForward())
      local t=S.data.service
      local i=tonumber(hold.key:match("%d+"))
      local n=i and (hold.key:match("^mount") and t.mounts or hold.key:match("^bolt") and t.bolts or t.torque)[i]
      if S.shortblock then n=i and S.data.bottom[hold.key:match("^%a+")][i] or 1 end
      if S.surgery then n=S.data.top.bolt[i] end
      if key~=hold.key or not n or n==(hold.delta==1 and 3 or 0) then M.stop()
      else
        hold.delay=hold.delay-dt
        if hold.delay<=0 then
          hold.delay=S.data.tool==2 and .08 or .17
          if not M.action(hold.delta) then M.stop() end
          if not S then return end
        end
      end
    end
    mode.draw(S);return
  end
  if S.ignition then shadetree_spark.draw(S,v,dt);return end
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  if S.bench900 then
    local hit=shadetree_bench900.target(S,eye,f,true)
    local help=hit and "Use to inspect   /   Turn to adjust" or "Aim at a dot   /   Tools to finish"
    if hit and S.rear1000 and hit.id:match("^bowl") then help="E   Finish tuning to wrench on bowl bolts" end
    M.hint(hit and hit.label or "CARBURETOR",help)
    return
  end
  local a,k,p=aim(eye,f)
  local d,h=S.data,S.hand
  local hold=S.hold
  if hold then
    local n=a=="rail" and d.rail[k] or a=="bolt" and d.bolts[k] or d.wing
    if hold.kind~=a or hold.key~=k or n==(hold.delta==1 and 3 or 0) then M.stop()
    else
      hold.delay=hold.delay-dt
      if hold.delay<=0 then
        hold.delay=S.data.tool==2 and .08 or .17
        if not M.action(hold.delta) then M.stop() end
        if not S then return end
      end
    end
  end
  local txt
  local title=h and "IN HAND" or "INTAKE"
  if a=="panel" then
    txt="K   Recover dropped parts"
    debugDrawer:drawTextAdvanced(eye+f*.62+z*.106,S.stats,ColorF(.55,1,.84,1),true,false,ColorI(16,21,25,230))
    local carb=A.installed(d)
    local title=carb and A.describe(d,carb) or "Carburetor off"
    debugDrawer:drawTextAdvanced(eye+f*.62+z*.136,title,ColorF(1,1,1,1),true,false,ColorI(16,21,25,230))
  elseif a=="link" then
    if not d.links.pump and k=="fuel" then txt=d.bay1000 and "Fit the fuel pump first" or "K   Fit line to supply"
    elseif k=="pump" and not d.links.pump then txt="Line stored on wood tray"
    elseif k=="pump" and not d.links.fuel then txt="K   Store line on wood tray"
    else txt="K   "..(d.links[k] and "Release " or "Connect ")..names[k] end
  elseif a=="lift" and k=="nut" then
    title="AIR CLEANER"
    txt="Wing nut "..d.wing.."/3   "..(d.wing==0 and "K lift   O tighten" or managed800() and "K turn   /   Hold U loosen   O tighten" or "Hold U loosen   O tighten")
  elseif a=="rail" then txt="Intake bolt "..k.."   "..d.rail[k].."/3   U loosen   O tighten"
  elseif a=="bolt" then txt="Nut "..k.."   "..d.bolts[k].."/3   U loosen   O tighten"
  elseif (a=="take" or a=="lift") and A.defs[k] then txt=A.describe(d,k).."    K take   I jet"
  elseif a=="take" or a=="lift" then txt="K   Take "..label[k]
  elseif a=="bench" then txt="K   Bench "..k.."   /   "..label[h]
  elseif a=="floor" then txt="K   Set down "..label[h]
  elseif a=="fit" then txt=h==k and "K   Fit "..label[h] or "Next   "..(label[k] or "complete")
  end
  if not h and (a=="rail" or a=="bolt") then
    txt="K   Take ratchet + "..socket[a=="rail" and 3 or 2].." in socket"
  elseif h=="ratchet" then
    local needed=a=="bolt" and 2 or a=="rail" and 3
    txt=(txt or "K at cart to stow").."   /   "..(needed and d.socket~=needed and "I   Switch to "..socket[needed] or "I   "..socket[d.socket]).." in"
  elseif h and not txt then txt=label[h].."   K at bench to stow   U/O turn   Y reach" end
  if S.panel and (eye-S.panel):length()<3.0 then
    debugDrawer:drawSphere(S.panel,.022,ColorF(.4,1,.68,.9))
  end
  if A.top(d)==0 and not A.manifold(d) and not h then
    if a=="lift" and A.seals[k] then debugDrawer:drawSphere(p,.005,ColorF(1,.74,.22,.95)) end
  elseif A.top(d)==0 and A.manifold(d) and h=="ratchet" then
    for i,n in ipairs(d.rail) do
      local c=n==3 and ColorF(.22,.95,.45,.85) or n==0 and ColorF(.3,.69,1,.85) or ColorF(1,.55,.12,.9)
      debugDrawer:drawSphere(S.pos["rail"..i]+z*.022,.009,c)
    end
  elseif A.top(d)==1 then
    if not h then
      for _,id in ipairs(fittings) do
        local l=d.links[id]
        local c=l and ColorF(.18,.75,1,.75) or ColorF(1,.48,.06,.95)
        if id==k or not l then debugDrawer:drawSphere(S.pos[id]+z*.022,id==k and .008 or .005,c) end
      end
    elseif h=="ratchet" then
      for i,n in ipairs(d.bolts) do
        local c=n==3 and ColorF(.22,.95,.45,.85) or n==0 and ColorF(.3,.69,1,.85) or ColorF(1,.55,.12,.9)
        debugDrawer:drawSphere(S.pos["bolt"..i]+z*.022,.007,c)
      end
    end
  end
  debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
  if p then
    local ready=a~="fit" or h==k
    local color=ready and ColorF(.28,1,.63,.94) or ColorF(1,.6,.15,.94)
    debugDrawer:drawSphere(p+z*.016,.009,color)
    -- A small halo separates the selected fastener from its neighbours.
    if a=="rail" or a=="bolt" or a=="lift" and k=="nut" then
      for i=1,8 do
        local angle=i*math.pi*.25
        debugDrawer:drawSphere(p+vec3(math.cos(angle)*.021,math.sin(angle)*.021,.016),.0025,color)
      end
    end
  end
  if not txt then return M.hint() end
  M.hint(title,txt)
end
-- Requires an open workshop, free hands and no pending operation.
function M.scenarios()
 if managed800() or named800() then note("Use Load Game in the pause menu");return false end
 if not S or not S.centre or not S.tools or panel or S.carry or S.hand then return false end
 return shadetree_scenarios.open()
end
function M.switchScenario(i)
 if managed800() or named800() then return false end
 local C=shadetree_scenarios
 if i==0 then C.close();return true end
 if not S or not S.tools or S.under or S.liftBase or panel or S.hand or S.carry or not S.centre or not gameplay_walk.isWalking() then C.close();return false end
 local v=vehicle()
 if not v or v:getVelocity():length()>.15 then C.close();note("Park the Barstow first");return false end
 local old=C.active()
 if old==i then C.close();return true end
 if not save() then C.close();note("Save failed. Current garage kept open.");return false end
 local ok,why=C.prepare(i,writeChecked)
 C.close()
 if not ok then note(why);return false end
 v:queueLuaCommand("electrics.setIgnitionLevel(0)")
 shadetree_timer.cancel()
 finish();release();clearMeter()
 if shadetree_tow700 then shadetree_tow700.clear() end
 C.select(i)
 local ready,msg=begin(v,true)
 if ready and shadetree_undercar then shadetree_undercar.ensure(S.data).managed=true end
 if not ready then
  if S then finish() end
  release();clearMeter()
  C.select(old)
  begin(v,true)
  note(msg or "Could not open this workshop")
  return false
 end
 if not C.remember() then note("Workshop loaded. Select it again on the next launch.")
 else note("Garage open   /   "..S.data.projectName) end
 return true
end

-- The engine paints the map over every page, so hiding its element does
-- nothing. Switch the map itself off behind the laptop, a race result, and on
-- foot with the clean HUD. The page asks for it back when the last one closes.
function M.bayBlocked119()
 if not S or not S.centre or not activeVehiclesIterator then return false end
 local p=S.centre+S.rot*shadetree_coach600.parkingPoint(S.loft130,"bayCar")
 for _,v in activeVehiclesIterator() do
  local q=v:getPosition()-p
  if v:getID()~=S.bayCar and math.abs(q.z)<2 and q:length()<3 then return true end
 end
 return false
end
local mapOff119,cleanFoot119=false,false
function M.cleanMap119(on) cleanFoot119=on==true end
function M.map119()
 local r=shadetree_racing
 local dev=shadetree_dev151
 local off=S~=nil and S.computer~=nil or cleanFoot119 or dev and dev.opened and dev.opened() or r~=nil and r.card119~=nil and r.card119()
 if off then
  local map=ui_apps_minimap_minimap
  if map and map.onUpdate and map.hide then map.hide() end
 elseif mapOff119 then guihooks.trigger("ShadetreeMap119",true) end
 mapOff119=off and true or false
end
M.onUpdate=function(...) M.map119();return tick(...) end
-- core_camera finalizes walking, lean, and FOV in onPreRender. Sample that
-- pose once per rendered frame so the held tool never trails the previous view.
function M.onPreRender(dtReal)
  if shadetree_world700 then shadetree_world700.shopLights502(S) end
  if S and S.rear1000 and shadetree_wrench105 then
    if shadetree_fuel210 then shadetree_fuel210.render(S,spawnProp,move) end
    shadetree_wrench105.held106(S,panel or (shadetree_fuel210 and shadetree_fuel210.held()),spawnProp,dtReal)
  end
end
local function clearMarker() if shadetree_bay and shadetree_bay.marker then shadetree_bay.marker(nil) end end
function M.onExtensionUnloaded() if shadetree_foley805 then shadetree_foley805.stop() end; clearMarker();removeTrial();release();finish();clearParked() end
function M.onClientEndMission() (extensions and require("stgPaint180") or dofile("mod/lua/common/stgPaint180.lua")).forget(); if package.loaded.stgTrail170 then package.loaded.stgTrail170.clear() end; if shadetree_foley805 then shadetree_foley805.stop() end; auto800=nil;M.dispatch700=nil;M.moving700=nil;pending=nil;refresh=nil;clearMarker();restoreShell();trial=nil;travel,target=2.96,2.96;activeId=nil;link1000.pool130=nil;link1000.swap=nil;finish();clearMeter();clearParked();link1000.unghost();link1000.resume,link1000.want=nil,nil;home=nil;homePath=nil;loaded=false;record,reading,activeBuild,dirty,M.liveChassis=nil,nil,nil,false,nil end
function M.onVehicleSpawned(id) if shadetree_coach600 then shadetree_coach600.reset(id) end;if not S and (not activeId or id==activeId or id==be:getPlayerVehicleID(0)) then refresh=.55 end;if shell and shell.id==id then shell=nil end;if activeId==id then if shadetree_fuel210 then shadetree_fuel210.release() end;activeId=nil end;if S and S.id==id then finish() end end
function M.onVehicleResetted(id)
 if activeId==id then flushMeter() end
 if id==activeId or (not named800() and id==be:getPlayerVehicleID(0)) or auto800 and auto800.id==id then refresh=.5 end
 if activeId==id then release() end
 if S and S.id==id then finish() end
end
function M.onVehicleDestroyed(id) if shadetree_coach600 then shadetree_coach600.reset(id) end;if shell and shell.id==id then shell=nil end;if id==activeId then activeId=nil end;if S and S.id==id then finish() end end
return M
