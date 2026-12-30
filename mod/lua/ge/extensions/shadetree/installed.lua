-- 353 native vehicle package. The engine nodes, motor and drivetrain stay stock.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local chassisProfile
local slot="stg400_installed"
local function find(tree,name)
 if not tree then return end
 for k,b in pairs(tree.children or {}) do
   if k==name or b.id==name then return b end
   local sub=find(b,name)
   if sub then return sub end
 end
end
local function info(v)
 if not v or v:getJBeamFilename()~="barstow" then return end
 local a=core_vehicle_manager.getVehicleData(v:getID())
 return a and a.config and a.config.partsTree,a
end
function M.ready(v)
 local tree,a=info(v)
 if not tree then return false end
 for _,b in pairs(a.vdata.flexbodies or {}) do if b.mesh=="sg4_casting" then return true end end
 return false
end
function M.prepare(v)
 local tree,a=info(v)
 if not tree or M.ready(v) then return false end
 local engine=find(tree,"barstow_engine")
 if not engine or engine.chosenPartName~="barstow_engine_v8_353" then return false end
 local c=deepcopy(a.config)
 local mod=find(c.partsTree,"barstow_mod")
 if not mod then return false,"No additional modification slot" end
 if mod.chosenPartName and mod.chosenPartName~="" then return false,"Additional modification occupied" end
 mod.chosenPartName=slot
 v:respawn(serialize(c))
 return true
end
local stock={barstow_engine_v8_smallblock=true,barstow_header_v8_cast_smallblock=true,
 barstow_header_v8_tubular_smallblock=true,barstow_valvecover_v8_smallblock_standard=true,
 barstow_valvecover_v8_smallblock_performance=true,barstow_valvecover_v8_smallblock_heavyduty=true,
 barstow_intake_v8_stock=true}
-- Beam's whole-vehicle visibility reset can restore every coincident finish
-- and both battery tops. Watch only hidden variants, never force a visible
-- mesh back on (damage, fades and detached panels retain ownership).
local hiddenByCar={}
function M.onVehicleDestroyed(id) hiddenByCar[id]=nil end
function M.onVehicleSpawned(id) hiddenByCar[id]=nil end
function M.onClientEndMission() hiddenByCar={} end
function M.onPreRender()
 for id,mask in pairs(hiddenByCar) do
  local v=scenetree.findObjectById(id)
  if not v or v:getJBeamFilename()~="barstow" then hiddenByCar[id]=nil
  else
   for _,name in ipairs(mask.check) do
    local alpha=v:getMeshAlpha(name)
    if alpha==1 and not mask.filters[name] then
     for _,key in ipairs(mask.off) do v:setMeshAlpha(0,key,false) end
     break
    elseif alpha and alpha>0 then
     -- Camera fades can reveal an individual hidden finish mid-transition.
     -- Only re-hide the variant. Leave the selected finish at its current fade.
     v:setMeshAlpha(0,name,false)
    end
   end
  end
 end
end
function M.apply(v,d,work,standProject)
 local tree,a=info(v)
 if not tree then return end
 local native=M.ready(v)
 local mask=native and {check={},off={},filters={}} or nil
 hiddenByCar[v:getID()]=mask
 local function set(k,on)
  v:setMeshAlpha(on and 1 or 0,k,false)
  if mask and not on then
   mask.off[#mask.off+1]=k
   if k:find("clubFilter",1,true) or k=="sg4_filter" or k=="sg4_filterOpen" or k=="sg4_m4fuelFilter1" or k=="sg4_m4fuelFilter2" then
    mask.filters[k]=true
    mask.check[#mask.check+1]=k
   elseif k=="barstow_engbay_radsupport" or k:match("m4battery%d$") or
      k=="sg4_casting" or k=="sg4_casting2" or k=="sg4_v1_1_1" or k=="sg4_v1_1_2" then
    mask.check[#mask.check+1]=k
   end
  end
 end
 -- Only the active engine is drawn with workshop props. While working
 -- on a second motor, keep the car's installed assembly in its own frame.
 -- The tray, battery and cables remain workshop props in both views.
 local active=d.service.stage=="vehicle" and (not work or standProject==true)
 local selected=M.selection(d)
 if d.customer090 then shadetree_coach600.engine090.selection(selected) end
 local rear=d.vehicle600 and d.vehicle600.rear160
 local aDrive=d.aux and d.aux.fitted or {fan=1,pulley=1}
 -- Only touch our 353 props. Beam's deform/break flags still take precedence.
 local fan=active and not d.customer090 and aDrive.fan~=0 and d.top.pump
 -- 1.8.0: a broken unit has its own driving copy. Cars spawned from an
 -- older build do not carry the copies and keep the plain ones.
 local broke,copies=d.customer090 and {} or cond180.road(d),{}
 for _,b in pairs(a.vdata.flexbodies or {}) do
  local base=b.mesh and b.mesh:match("^sg4_(.+_c%d)$")
  if base then copies[base]=true end
 end
 for k,n in pairs(broke) do if not copies[k.."_c"..n] then broke[k]=nil end end
 if broke.auxFan or broke.auxClutch then fan=false end
 local pulleys=active and aDrive.pulley~=0 and d.top.balancer
 v:queueLuaCommand(string.format([[
   for _,p in pairs(v.data.props or {}) do
    local name=p.mesh or ""
    if not p.disabled and type(name)=="string" then
      if name=="barstow_coolingfan_v8" then
       p.hidden=%s
       p.func="stgFanAngle091"
      elseif name:find("^barstow_engine_v8_353_pulley") then p.hidden=%s end
    end
   end
 ]],tostring(not fan),tostring(not pulleys)))
 for _,b in pairs(a.vdata.flexbodies or {}) do
   local k=b.mesh
   local base,level
   if k then base,level=k:match("^sg4_(.+)_c(%d)$") end
   if base then
     local fits=broke[base]==tonumber(level)
     local on=fits and active
     if base:match("^m4battery") and shadetree_battery130 then on=fits and not work and not rear end
     if base:match("^aux") then on=on and d.top.pump end
     set(k,on)
   elseif k and k:sub(1,4)=="sg4_" and broke[k:sub(5)] then
     set(k,false)
   elseif k=="barstow_engbay_radsupport" and shadetree_battery130 then
     -- The original battery and coolant overflow bottle share this mesh.
     set(k,not (work or native))
   elseif k and k:sub(1,11)=="sg4_rear160" then
     set(k,not work and rear and (k=="sg4_rear160tray" or selected and selected[k:sub(12)]))
   elseif shadetree_battery130 and (k=="sg4_batteryTray130" or k=="sg4_m4battery1" or k=="sg4_m4battery2" or k=="sg4_m4positive" or k=="sg4_m4ground") then
     set(k,not work and (k=="sg4_batteryTray130" or not rear and selected and selected[k:sub(5)]))
   elseif k and k:sub(1,4)=="sg4_" then
     set(k,active and (not selected or selected[k:sub(5)]))
   elseif k=="barstow_radhose_v8" then
     set(k,active and not native)
   elseif k=="barstow_radiator_stock" or k=="barstow_radiator_performance" then
     local n=d.systems and d.systems.fitted.radiator or 1
     set(k,d.service.stage~="vehicle" or (active and (not native or n==1 and not broke.m4radiator1)))
   elseif stock[k] then
     set(k,active and not native)
   end
 end
end
-- Bay 2 uses a disposable factory build. Its visual state is derived only from
-- the ticket, including after a reload. Never bind it as the player's project.
function M.customer(v,job)
 if not M.ready(v) then return false end
 local d=shadetree_assembly.new()
 d.aux=shadetree_accessories.new()
 d.systems=shadetree_systems.new()
 if type(job.look142)=="table" and job.physical090 and shadetree_finish then
  -- The service view draws the owner's covers, cleaner and individual
  -- plug leads. Bay 2 checks still identify the native 353 by its casting.
  local f=shadetree_finish.ensure(d)
  for k,n in pairs(job.look142) do if shadetree_finish.options[k] then f[k]=n end end
  f.block=1
  if not shadetree_finish.valid(d) then d.finish=nil end
 end
 if job.physical090 then
  d.customer090=true
  shadetree_coach600.engine090.mask(d,job)
 else
 for _,r in ipairs(job.faults) do
  if r.step>0 and not r.done then
   if r.id=="battery" or r.id=="ground" then
    d.systems.links.positive=r.id=="ground" or r.clip==true or job.live30 and (job.phase==2 or job.phase==5)
    d.systems.links.ground=false
   elseif r.id=="belt" and r.step==1 then
    d.aux.belt230=false
   elseif r.id=="carb" then
    for _,k in ipairs(shadetree_assembly.stack) do
     if k~="carb" or not job.live30 or job.phase==3 then d.loc[k]=-2 end
    end
    d.links.fuel=job.live30 and (job.phase==2 or job.phase==5) or false
   elseif r.id=="radiator" then
    d.systems.links.upperHose=false
    d.systems.links.lowerHose=false
    d.systems.clamp550=nil
   elseif r.id=="plugs" then
    d.spark.wires={}
   end
  end
 end
 end
 M.apply(v,d,false)
 if job.live30 and not job.brake080 and not job.physical090 then
  local _,cfg=info(v)
  local rows=cfg.vdata.flexbodies
  local off=job.task and job.phase>1
  local corner=off and ({FL=1,FR=2,RL=3,RR=4})[job.task:sub(-2)]
  -- Customer cars use their native wheels. Reveal the brake assembly under
  -- the rim only on the corner being worked, then restore the fitted wheel.
  for _,body in pairs(rows) do
   local name=body.mesh
   if name and (name:match("^wheel_%d") or name:match("^steelwheel_") or name:match("^tire_") or name:match("^gavril_hubcap_")) then
    chassisProfile=chassisProfile or (extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua"))
    local i=chassisProfile.corner(body,cfg.vdata.nodes or {})
    if i then v:setMeshAlpha(i==corner and 0 or 1,name,false) end
   end
  end
 end
 return true
end
local function finish(d)
 return shadetree_finish.ensure(d)
end
local function cover(f)
 if f.style==3 then return "coverChrome" end
 if f.style>=5 then return "clubCover"..f.style end
 return "cover"..(f.style==2 and "" or "S"..f.style).."P"..f.cover
end
local function trim(raw,f)
 if f.air>=5 and (raw=="lid" or raw=="filter") then return (raw=="lid" and "clubLid" or "clubFilter")..f.air end
 if raw=="lid" then return ({"lid","lidChrome","lidOpen","lidBlack"})[f.air] end
 if raw=="filter" and f.air==3 then return "filterOpen" end
 if (raw=="iron" or raw=="dual") and f.intake==2 then return raw.."Bright" end
 return raw
end
local mutable={quad=true,base=true,nut=true,pump=true,spraycan=true,longblock=true,cap=true,lead=true,boot=true,cover=true,lid=true,filter=true,iron=true,dual=true}
function M.mutable(raw) return mutable[raw] or raw:find("^aux") end
function M.model(S,k,raw)
 if raw=="filter" and shadetree_street120 and shadetree_street120.element(S.data) and not (shadetree_catalog900 and shadetree_catalog900.twin(S.data)) then return shadetree_street120.element(S.data) end
 if k=="bench900quadpair" then return raw end
 local custom=shadetree_catalog900 and shadetree_catalog900.model(S.data,raw)
 if custom then return custom end
 local f=finish(S.data)
 if raw=="spraycan" then return raw.."P"..(tonumber(k:match("%d+$")) or S.spray and S.spray.color or 1) end
 if raw=="longblock" then return raw.."P"..f.block end
 if raw=="cover" then return cover(f) end -- bank 1 already turns the whole cover by pi in service.position
 if raw=="pump" and shadetree_efi120 and shadetree_efi120.replaces(S.data,"pump") then return "efiSupply120" end
 if raw=="pump" then return S.data.aux and S.data.aux.fitted.pump==2 and "pumpSport807" or "pump" end
 if raw=="cap" then return raw.."P"..f.cap end
 if raw=="lead" or raw=="boot" then return raw.."P"..f.wire end
 if raw:match("^auxIron") or raw:match("^auxLong") or raw:match("^auxShort") then return raw..(f.header==2 and "Ceramic" or "") end
 return trim(raw,f)
end
local function roots(d)
 local b=d.performance and d.performance.roots
 local out={}
 if not b then return out end
 if b.base then out.r6Base=true end
 if b.size>0 then out["r6Case"..b.size]=true end
 if b.crank>0 then out["r6Crank"..b.crank]=true end
 if b.upper>0 then out["r6Snout"..b.upper]=true end
 if b.idler then out.r6Idler=true end
 if b.belt and b.wear<100 then out["r6Belt"..b.crank..b.upper]=true end
 if b.adapter then out["r6Adapter"..(b.size==3 and "3" or "")]=true end
 if b.second then out.r6Front=true end
 if b.adapter and d.loc.quad==0 then out.r6Rear=true end
 if b.rail then out.r6Rail=true end
 if b.scoop then out["r6Scoop"..(b.size==3 and "3" or "")]=true end
 return out
end
-- With a carb on top of a blower the plain engine's lines do not reach. Each
-- has its own shape here: at = the end that is worked, far = the end that stays
-- on the pump line, the firewall or the distributor.
local function lines192(d)
 local b=d.performance and d.performance.roots
 if not b or not b.adapter or d.loc.quad~=0 then return end
 local one=b.size==3
 local s=one and "177" or ""
 local y=one and 0 or -.116
 local W196=shadetree_performance and shadetree_performance.wet186
 return {
  fuel=b.rail and not one and {mesh=W196 and W196.riseFront(d)>0 and "blowFuelRail196" or "blowFuelRail",at=vec3(.179,.070,.205),far=vec3(.200,.362,.030),fixed=true}
   or {mesh=one and "blowFuel177" or "blowFuelRear",at=vec3(.132,y+.134,.257),far=vec3(.200,.362,.030)},
  throttle={mesh="blowThrottle"..s,at=vec3(.166,y,.232),far=vec3(.210,-.409,.112)},
  vacuum={mesh="blowVac"..s,at=vec3(.125,y-.143,.237),far=vec3(.048,-.315,-.054)}
 }
end
M.lines192=lines192
local lineShapes={"blowFuelRail","blowFuelRail196","blowFuelRear","blowFuel177","blowThrottle","blowThrottle177","blowVac","blowVac177"}
local function placeLines(S,spawn,move,q,hidden)
 local d,seen=S.data,{}
 for k,l in pairs(lines192(d) or {}) do
  if S.pos[k] and (k~="fuel" or d.links.pump) then
   local rise=q*vec3(0,0,l.fixed and 0 or S.rise120 or 0)
   local p,r=S.mount+q*l.at+rise,q
   if not d.links[k] then
    -- Loose: it swings aside round the end that stays put.
    local arm=l.at-l.far
    r=quatFromEuler(k=="vacuum" and -.07 or .05,0,k=="fuel" and -.16 or .12)*q
    p=S.mount+q*l.far+rise+r*arm
   end
   S.pos[k]=p
   move(k,hidden,q)
   if not S.objects[l.mesh] then spawn(l.mesh,l.mesh) end
   move(l.mesh,p,r);seen[l.mesh]=true
  end
 end
 for _,m in ipairs(lineShapes) do if S.objects[m] and not seen[m] then move(m,hidden,q) end end
end
local function blowerWork(S,spawn,move,q,hidden)
 local d=S.data
 local b=d.performance and d.performance.roots
 if not b and not S.rootsVisible then placeLines(S,spawn,move,q,hidden);return end
 local B=shadetree_performance and shadetree_performance.blower186
 local visible=B and B.visible(S,q) or {}
 -- The rear four-barrel is still the player's original part with its own
 -- fasteners and linkage targets. The front carb travels with the kit.
 if b and b.adapter and d.loc.quad==0 then
  local shift=q*(b.size==3 and vec3(0,0,.185) or vec3(0,-.116,.185))
  for _,k in ipairs({"quad","bolt1","bolt2","bolt3","bolt4"}) do
   if S.pos[k] then
    S.pos[k]=S.pos[k]+shift
    local i=tonumber(k:match("^bolt([1-4])$"))
    if i then
     -- Fixed posts follow the adapter. Only the nut rises and turns.
     local n=d.bolts[i]
     move(k,S.pos[k],quatFromEuler(0,0,n*1.7)*q,1.09)
     move(k.."Stud",S.pos[k]-q*vec3(0,0,(3-n)*.0045),q,1.09)
    else move(k,S.pos[k],q) end
   end
  end
  move("ports",S.mount+shift+q*vec3(0,0,S.rise120 or 0),q)
 end
 placeLines(S,spawn,move,q,hidden)
 for k,at in pairs(visible) do
  if not S.objects[k] then spawn(k,k) end
  move(k,at[1],at[2])
 end
 for k in pairs(S.rootsVisible or {}) do if not visible[k] then move(k,hidden,q) end end
 S.rootsVisible=visible
end
function M.work(S,spawn,move,q)
 local d=S.data
 local hidden=S.bench-vec3(0,0,20)
 blowerWork(S,spawn,move,q,hidden)
 if not S.transfer and S.objects.longblock then move("longblock",S.mount,q) end
 if not S.objects.breather then spawn("breather","pcv400") end
 local bent=cond180.unit(d,"pan")
 local function shape(k,model)
  model=cond180.mesh(model,bent)
  S.panShape180=S.panShape180 or {}
  if S.panShape180[k]~=model and S.objects[k] then
   local old=scenetree and scenetree.findObjectById(S.objects[k])
   if old then old:delete() end
   S.objects[k]=nil
   if S.pose805 then S.pose805[k]=nil end
  end
  S.panShape180[k]=model
  if not S.objects[k] then spawn(k,model) end
 end
 shape("inPan","sumpLoose1100")
 local pan=not S.transfer and not S.pan180 and d.bottom.pan and S.mount+q*vec3(0,0,-.49)
 move("inPan",pan and not d.bottom.drainOpen and pan or hidden,q)
 if pan and d.bottom.drainOpen then shape("openPan080","sumpOpenLoose080") end
 if S.objects.openPan080 then move("openPan080",pan and d.bottom.drainOpen and pan or hidden,q) end
 move("breather",shadetree_assembly.installed(d) and d.service.covers[1] and S.mount or hidden,q)
end
-- Which hoses run between filter, regulator, booster and the line from the tank.
function M.bayFuel192(d)
 local E=shadetree_efi120
 local r=E and E.replaces and E.replaces(d,"regulator") and "E" or "C"
 local p=E and E.replaces and E.replaces(d,"electricPump") and "E" or d.systems and (d.systems.fitted.electricPump or 0)>0 and "B" or "0"
 return {"bayFuelF"..r,"bayFuel"..r..p}
end
function M.selection(d)
 local f=finish(d)
 local a=d.aux and d.aux.fitted or {left=1,right=1,alt=1}
 local t,s=d.top,d.spark
 local m={starter150=a.starter and a.starter>0,mounts150=true,coil=s.coil,sump=d.bottom.pan and not d.bottom.drainOpen or false,dist=s.dist,alt=a.alt~=0,timingCover=t.cover,waterPump=t.pump,belt=t.belt~=false}
 if m.belt and a.alt~=0 and a.pulley~=0 and (not d.aux or d.aux.belt230~=false) then
  m[a.pulley==2 and "auxSportBelt" or "auxBelt"]=true
 end
 m[f.block==1 and "casting" or "casting"..f.block]=true
 for i=1,2 do
  local n=a[i==1 and "left" or "right"]
  if t.head[i]>0 then m["head"..i.."_"..t.head[i]]=true end
  if t.exhaust[i] then m["x"..i.."_"..n.."_"..f.header]=true end
  if d.service.covers[i] then m["v"..i.."_"..f.style.."_"..((f.style==3 or f.style>=5) and 1 or f.cover)]=true end
 end
 for k,n in pairs(d.loc) do if n==0 and not shadetree_assembly.seals[k] then m[shadetree_catalog900 and shadetree_catalog900.model(d,k) or trim(k,f)]=true end end
 m["cap"..f.cap]=s.cap
 for _,w in ipairs(s.wires) do if w~=0 and s.cap then m["loom"..f.wire]=true end end
 local sys=d.systems or shadetree_systems.new()
 local neck=d.loc.dual==0 or d.loc.iron==0
 for k,n in pairs(sys.fitted) do
  if n>0 and not (k=="radiator" and n==1) and (k~="thermostat" or neck) then m["m4"..k..n]=true end
 end
 m.necks150=sys.fitted.radiator>0
 if t.pump and neck then m.bypass1501=true end
 for k,on in pairs(sys.links) do
  if k=="upperHose" or k=="lowerHose" then
   local cool=shadetree_systems and shadetree_systems.cool550
   if not (cool and cool.bare(d,k)) and ((k=="upperHose" and neck and sys.fitted.thermostat>0) or (k=="lowerHose" and t.pump)) then
    m["m4"..k..((on and m.necks150) and "" or "Free150")]=true
   end
  else m["m4"..k]=on and (k~="feed" or d.links.pump) end
 end
 if m.twins900 then
  -- The standard line807 includes three short branches to a single carb.
  m.lineTwinPorts180=true
  m.lineTwinFuel180=d.links.fuel and d.links.pump
  m.lineTwinThrottle180=d.links.throttle
  m.lineTwinVac180=d.links.vacuum
 else
  m.line807=d.links.fuel and d.links.pump and not m.r6Rear
 end
 if shadetree_efi120 then
  m.efiSupply120=shadetree_efi120.replaces(d,"pump")
  for _,p in ipairs(shadetree_efi120.parts120(d)) do if p.installed then m[p.model]=true end end
 end
 if shadetree_turbo130 then
  for k in pairs(shadetree_turbo130.extras(d)) do m[k]=true end
  for _,p in ipairs(shadetree_turbo130.parts120(d)) do if p.installed then m[p.model]=true end end
 end
 local raised=lines192(d)
 if raised then
  m["blowPorts"..(d.performance.roots.size==3 and "177" or "")]=true
  m[raised.fuel.mesh]=d.links.fuel and d.links.pump
  m[raised.throttle.mesh]=d.links.throttle
  m[raised.vacuum.mesh]=d.links.vacuum
 end
 for _,k in ipairs(M.bayFuel192(d)) do m[k]=true end
 m.pump807=a.pump==1
 m.pumpSport807=a.pump==2
 m.feed=shadetree_assembly.installed(d) and d.service.covers[1] or false
 for k in pairs(roots(d)) do m[k]=true end
 if m.r6Base and d.catalog900 then m["inlet900"..d.catalog900.intake]=nil end
 m.inlet9007=nil
 if m.r6Base then m.dual=nil;m.dualBright=nil end
 if m.r6Rear then
  if d.performance.roots.size==3 then
   m.r6Rear=nil
   if m.efiRacePack120 then m.efiRacePack120=nil;m.r6RacePack177=true end
   if m.efiHarness120 then m.efiHarness120=nil;m.r6Harness177=true end
   m[m.efiBody120 and "r6Efi177" or "r6Rear177"]=true
  end
  m.efiBody120=nil;m.vac900=nil;m.quad=nil;m.feed=nil;m.line807=nil
 end
 if shadetree_street120 then
  if d.loc.filter==0 and shadetree_street120.element(d) and not m.twins900filter then
   m.filter=nil;m.filterOpen=nil;m.clubFilter5=nil;m.clubFilter6=nil;m[shadetree_street120.element(d)]=true
  end
  m.coil120=shadetree_street120.coil(d)
  if shadetree_street120.rise(d)>0 then
   m.spacer120=true
   for _,k in ipairs({"quad","vac900","efiBody120","lid","lidChrome","lidBlack","lidOpen","clubLid5","clubLid6","clubFilter5","clubFilter6","base","filter","filterOpen","element120","elementRace120","nut"}) do
    if m[k] then m[k]=nil;m["rise120"..k]=true end
   end
  end
 end
 return m
end
return M
