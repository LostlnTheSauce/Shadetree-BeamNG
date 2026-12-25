-- Roll-cart instruments. Probe positions are engine-relative, in metres.
-- Read the active project's transient meters and component wear without
-- changing the project or copying readings between engines.
local M={}
local fmt,min,max=string.format,math.min,math.max
local function clip(v) return max(0,min(1,v)) end
local function wear(d,i) return d.health and d.health.damage[i] or 0 end
M.names={vacuum="Vacuum gauge",fuelGauge="Fuel pressure",meter="Multimeter",scope="Stethoscope",infrared="IR thermometer"}
M.labels={plenum="Manifold port",feedPort="Regulator outlet",earth="Negative post",posts="Battery posts",charge="Alternator B+",
 upper="Thermostat housing",lower="Lower hose",front="Timing cover",sump="Pan rail"}
local offsets={vacuum={plenum={.088,-.091,-.036}},fuelGauge={feedPort={.462,-.068,-.135}},
 meter={posts={.51,.618,.056},charge={-.205,.52,-.12}},
 scope={front={0,.402,-.232},sump={.145,.1,-.435}},
 infrared={upper={.06,.29,-.112},lower={-.22,.56,-.45}}}
for i=1,8 do
 local side=i<=4 and -1 or 1
 M.labels["rail"..i]="Intake bolt "..i
 if i<=4 then M.labels["stud"..i]="Carb base "..i end
 local y=((i-1)%4-1.5)*.11
 offsets.scope["lid"..i]={side*.225,y,-.02}
 offsets.infrared["tube"..i]={side*.314,y,-.205}
 M.labels["lid"..i]="Rocker pair "..i
 M.labels["tube"..i]="Header "..i
end
function M.targets(tool,t,at)
 if not offsets[tool] then return false end
 for k,p in pairs(offsets[tool]) do t[k]=at(unpack(p)) end
 return true
end
function M.port(d,i,v)
 local z=shadetree_health.diagnostic(d,i)
 if not z.psi then return nil end
 local firing=d.spark and d.spark.wires[i]==i and d.spark.plugs[i]
 if shadetree_phase260 and d.spark then firing=not shadetree_phase260.state(d).miss[i] end
 local power=firing and (1-clip((wear(d,i+56)-28)/72))*(1-z.percent*.007) or 0
 return min(220,v.coolantTemp or 220)+min((v.rpm or 0)*.21,750)*power
end
function M.loose(d,i)
 local s=d.service
 return s and s.torque and min(s.torque[i*2-1],s.torque[i*2])<3 and true or false
end
function M.vacuum(d)
 local base=max(0,19-2.2*max(0,d.top.cam-1)-4*clip((wear(d,73)-28)/72)-5*(1-shadetree_health.factor(d))-(d.links.vacuum and 0 or 7))
 local swing=0
 local C=shadetree_consequences1000
 if C and C.vacuum and d.loc and d.rail and d.bolts then
  local l,r=C.vacuum(d)
  local hose=d.links.vacuum and 0 or .25
  base=max(0,base-12*max(0,max(l,r)-hose))
  swing=math.abs(l-r)*4
 end
 -- The needle climbs to its highest point at the best mixture and falls
 -- with a lazy spark, the way a carb is set by gauge.
 local tune=not (shadetree_efi120 and shadetree_efi120.installed(d)) and shadetree_tune and shadetree_tune.report(d)
 if tune then
  local l,r=tune.idleLambdaL or tune.idleLambda or .963,tune.idleLambdaR or tune.idleLambda or .963
  base=base-min(5,9*(max(0,math.abs(l-.963)-.004)+max(0,math.abs(r-.963)-.004)))
  base=max(0,base-min(5,.35*max(0,10-(d.spark and d.spark.timing or 10))))
 end
 for i=1,8 do
  local n=max(wear(d,i+32),wear(d,i+40),wear(d,i+64))
  -- A dead plug gives a smaller unsteady dip than a sealing fault.
  swing=max(swing,clip((n-28)/72)*6,M.loose(d,i) and 2.5 or 0,clip((wear(d,56+i)-45)/55)*2.2)
 end
 if shadetree_phase260 then
  local p=shadetree_phase260.state(d)
  base=max(0,base-1.8*math.abs(p.cam)-p.dead*.65)
  swing=max(swing,math.min(7,p.tight*1.5+p.dead*2))
 end
 return base,swing
end
function M.listen(d,k,v)
 if k=="front" then return wear(d,74)>50 and "Metallic rattle" or "Even whirr" end
 if k=="sump" then
  local n=max(wear(d,75),wear(d,76),d.bottom.wear)
  for i=1,8 do n=max(n,wear(d,i+24)) end
  if n>45 then return "Deep knock" end
  if (v.psi or 30)<10 then return "Dry clatter" end
  return "Low hum"
 end
 local i=tonumber(k:sub(4))
 if shadetree_phase260 and shadetree_phase260.chuffs(d,i) then return "Sharp chuff on every beat" end
 if M.loose(d,i) or (shadetree_phase260 and shadetree_phase260.state(d).tickAt[i]) then return "Sharp ticking" end
 if wear(d,i+64)>43 then return "Steady ticking" end
 if wear(d,i+48)>43 and v.rpm>4100 then return "Flutter" end
 return wear(d,73)>50 and "Dull tap" or "Even clicks"
end
function M.read(d,tool,k,v)
 if tool=="meter" and k=="earth" then k="posts" end
 local C=shadetree_consequences1000
 local listen=tool=="scope" and C and C.hiss and M.labels[k] and C.hiss(d,k)
 if not listen and (not offsets[tool] or not offsets[tool][k]) then return false,"Aim at matching component" end
 if v and v.id and v.id~=d.serial then v=nil end
 local stand=v and v.stand062
 if d.service.stage~="vehicle" and not stand then return false,"Start the engine on the run stand or in the car" end
 local running=v and (v.rpm or 0)>450
 if tool=="meter" then
  local s=not stand and d.systems
  if k=="posts" and s and s.fitted.battery==0 then return false,"Battery tray empty" end
  local charge,volts=shadetree_systems.readings(d)
  volts=v and v.volts or volts
  if k=="charge" then
   if d.aux and d.aux.fitted.alt==0 then return false,"Alternator missing" end
   if s and not s.links.chargeCable then volts=shadetree_systems.generator091(d,v and v.rpm) end
  elseif s and not (s.links.positive and s.links.ground and s.links.starterCable) then
   volts=11.6+.011*charge
  end
  return true,fmt("%s   /   %.2f V DC",M.labels[k],volts)
 elseif tool=="fuelGauge" then
  if not stand and d.systems and d.systems.fitted.regulator==0 then return false,"Regulator missing" end
  if not v or not v.fuelPsi then return false,"No fuel pressure signal" end
  return true,fmt("Fuel   /   %.1f psi   /   %d rpm",v.fuelPsi,v.rpm)
 end
 if not running then return false,"Start engine for this test" end
 if tool=="scope" then
  return true,M.labels[k].."   /   "..(listen or M.listen(d,k,v))
 elseif tool=="vacuum" then
  if v.rpm>1550 then return false,"Return to idle" end
  local vacuum,swing=M.vacuum(d)

  return true,fmt("%.1f inHg   /   %s",vacuum,swing>.45 and fmt("Dips to %.1f",max(0,vacuum-swing)) or "Steady")
 elseif tool=="infrared" then
  local i=tonumber(k:match("^tube(%d)$"))
  local temp=v.coolantTemp
  if i then
   if not d.top.exhaust[i<=4 and 1 or 2] then return false,"Header missing" end
   temp=M.port(d,i,v)
  elseif k=="lower" and temp then
   if not stand and d.systems and not d.systems.links.lowerHose then return false,"Hose disconnected" end
   local cool=shadetree_systems and shadetree_systems.cool550
   if not stand and cool and cool.fault(d,"thermostat") then
    temp=min(99,68+max(0,temp-68)*.15)
   else temp=max(68,temp-18-(1-clip((temp-155)/35))*max(0,temp-86)) end
  end
  if not temp then return false,"No temperature signal" end
  return true,fmt("%s   /   ~%.0f F",M.labels[k],temp)
 end
end
return M
