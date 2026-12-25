-- Test equipment. All couplings and readings belong to the held instrument.
-- No vehicle changes and no persistent probe state in a career.
local M={}
local fmt=string.format
M.names={coolGauge="Cooling pressure tester",oilGauge="Oil pressure gauge",sparkLamp="Inline spark tester"}
local hints={coolGauge="E   Pump at the cold radiator cap",
 compression="Remove a plug, then test at its hole",leak="Remove a plug, then test at its hole",
 plug="Remove a plug, then inspect its cylinder",meter="Test either battery post or the alternator stud",
 timing="Aim at the timing tab above the crank pulley",scope="Listen at the intake bolts, carb base, covers or pan",
 vacuum="Use the brass tap on the intake",fuelGauge="Test at the fuel regulator",
 infrared="Aim at a header tube or coolant outlet",oilGauge="Brass tap beside the distributor",
 sparkLamp="Aim at a plug boot to test its lead",magnet="Open the oil drain first",filter="Remove the filter first"}
local function target(k)
 local n=k:match("^plug(%d)$")
 if n then return "Cylinder "..n end
 n=k:match("^boot(%d)$")
 if n then return "Plug boot "..n end
 return ({pressureCap="Radiator cap",oilTap="Oil gallery",earth="Negative post",posts="Positive post",pointer="Timing tab",pleats="Filter element",drain="Pan drain"})[k]
  or shadetree_instruments700.labels[k] or k
end
function M.label(tool,k)
 if tool=="coolGauge" and k=="pressureCap" then return "E   Pump at the cold radiator cap   /   12 psi" end
 if not k then return hints[tool] or "Aim at the test point" end
 return fmt("E   %s   /   %s",tool=="scope" and "Listen" or "Test",target(k))
end
-- The 353 adapter. Use live mounts for movable, parked and chassis parts.
local function adapter(S,t,at,tool,q,place)
 local d=S.data
 local mt=S.maintenanceTargets or {}
 local st=S.sparkTargets or {}
 local oil=at(-.063,-.285,-.068)
 local manifold=d.loc and shadetree_assembly.manifold(d)
 if manifold then
  place("tap270",oil,q)
  if tool=="oilGauge" then t.oilTap=oil+q*vec3(0,0,.007) end
  local vac=at(-.072,-.067,-.024)
  place("vacTap270",vac,q)
  if tool=="vacuum" then
   t.plenum=vac+q*vec3(0,0,.007)
  end
 elseif tool=="vacuum" then t.plenum=nil end
 if tool=="scope" and manifold and S.pos then
  for i=1,8 do t["rail"..i]=S.pos["rail"..i] end
  if shadetree_assembly.installed(d) then
   for i=1,4 do t["stud"..i]=S.pos["bolt"..i] end
  end
 elseif tool=="sparkLamp" then
  for i=1,8 do
   local point=st["wire"..i] or st["plug"..i]
   if point then t["boot"..i]=point end
  end
 elseif tool=="meter" then
  t.posts=mt.positive or at(.587,.618,.063)
  t.earth=mt.ground or at(.433,.618,.063)
  t.charge=at(-.257,.318,-.082)
 elseif tool=="timing" and shadetree_phase260 and shadetree_phase260.pointer then
  t.pointer=shadetree_phase260.pointer(S) or t.pointer
 elseif tool=="coolGauge" and d.service.stage=="vehicle" then t.pressureCap=mt.coolantFill or at(.202,.65,-.076)
 elseif tool=="fuelGauge" then t.feedPort=mt.regulator or t.feedPort
 elseif tool=="magnet" then t.drain=mt.drain or t.drain
 elseif tool=="filter" then t.pleats=mt.filter or t.pleats
 end
end
function M.layout(S,t,at,tool,q,place,tray,face)
 place("wing270",tray,face)
 adapter(S,t,at,tool,q,place)
 local m=S.diagnosis
 if tool=="oilGauge" then
  local p=m.gaugePos
  if p then
   local v=S.live062 and S.live062.packet or shadetree_workshop.lastVitals()
   local psi=m.contact=="oilTap" and v and v.id==S.data.serial and v.psi or 0
   place("needle270",p+m.gaugeAxis*vec3(0,.032,.032),quatFromEuler(0,0,-(1.25-1.5*math.min(1,math.max(0,psi/100)))*math.pi)*m.gaugeAxis)
  end
 elseif t.oilGauge then
  local resting=S.oilGaugeAxis350 or face
  place("needle270",t.oilGauge+resting*vec3(0,.032,.032),quatFromEuler(0,0,-1.25*math.pi)*resting)
 end
 if tool=="coolGauge" and m.gaugePos then
  local psi=m.bayPsi092 or m.contact=="pressureCap" and m.psi550 or 0
  place("needle550",m.gaugePos+m.gaugeAxis*vec3(0,.032,.032),quatFromEuler(0,0,-(1.25-1.5*psi/15)*math.pi)*m.gaugeAxis)
 end
 if m and m.contact and (m.source~=tool or not t[m.contact] or m.serial~=S.data.serial or (core_camera.getPosition()-t[m.contact]):length()>1.75) then m.contact=nil;m.psi550=nil end
end
function M.read(S,tool,k,v)
 local d=S.data
 if d.service.stage~="vehicle" and not (v and v.stand062 and v.id==d.serial and tool~="coolGauge") then return false,"Start the run stand or fit the engine in the car" end
 if tool=="coolGauge" and k=="pressureCap" then return shadetree_systems.cool550.pump(S,v) end
 if tool=="oilGauge" and k=="oilTap" then
  if not v or v.id~=d.serial or v.psi==nil then return false,"Waiting for an oil pressure reading" end
  return true,fmt("Oil gallery   /   %.1f psi   /   %d rpm%s",v.psi,v.rpm or 0,v.oilTemp and fmt("   /   %.0f F",v.oilTemp) or "")
 end
 local n=tonumber(k:match("^boot(%d)$"))
 if tool=="sparkLamp" and n then
  local dest=d.spark.wires[n]
  if not dest or dest==0 then return false,"Fit lead "..n.." to a plug first" end
  local fire=shadetree_firstfire270
  local ok,timed=fire.spark(d,dest,v and v.stand062)
  local s=d.systems
  local supply=v and v.stand062 or not s or s.fitted.battery~=0 and s.charge>1 and s.links.positive and s.links.ground
  local mode=v and v.rpm and v.rpm>450 and "Running" or "Test pulse"
  return true,fmt("%s   /   Lead %d   /   %s",mode,n,not supply and "No power" or not ok and "No spark" or not timed and "Spark out of sequence" or "Strong spark")
 end
 return false,M.label(tool)
end
-- A compact plug-in hose. Avoid long strands across the engine when the
-- player steps away or swaps instruments.
function M.contact(S,k,ok)
 local m=S.diagnosis
 m.contact=nil
 m.listen092=nil
 if m.tool~="coolGauge" or k~="pressureCap" or not ok then m.psi550,m.peak550=nil,nil end
 if not ok or not ({coolGauge=true,oilGauge=true,compression=true,leak=true,sparkLamp=true,vacuum=true,fuelGauge=true,scope=true})[m.tool] then return end
 m.source,m.serial,m.contact=m.tool,S.data.serial,k
 if m.tool=="scope" then m.listen092=1 end
end
function M.lead(S,show)
 local m=S.diagnosis
 local p=m and m.contact and S.diagnosisTargets[m.contact]
 if not p or not m.gaugePos or not m.gaugeAxis then return end
 if m.tool=="scope" then
  local eye=core_camera.getPosition()
  local target=m.gaugePos+m.gaugeAxis*vec3(0,0,.095)
  local span=target-p
  if span:length()<.07 or span:length()>1.25 then m.contact=nil;return end
  local function axis(dir)
   return quatFromDir(dir:cross(math.abs(dir.x)<.95 and vec3(1,0,0) or vec3(0,1,0)):normalized(),dir)
  end
  local dir=span:normalized()
  show("listen092",p,axis(dir))
  local root=p+dir*.206
  local endpiece=eye+m.gaugeAxis*vec3(.105,.08,-.139)
  local hose=endpiece-root
  if hose:length()>.01 then show("probeLead270",root,axis(hose:normalized()),hose:length()) end
  return
 end
 local a=m.gaugePos+m.gaugeAxis*vec3(0,-.054,.01)
 local span=a-p
 if span:length()<.10 then return end
 local dir=span:normalized()
 local rot=quatFromDir(dir:cross(math.abs(dir.x)<.95 and vec3(1,0,0) or vec3(0,1,0)):normalized(),dir)
 show("coupler270",p,rot)
 show("probeLead270",p+dir*.017,rot,span:length()-.017)
end
return M
