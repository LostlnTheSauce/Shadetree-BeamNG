-- The Barstow has a different sump capacity to the 353. Transfer usable
-- fractions, not litres. The last native mass is a heat solver floor.
local M={}
local min,max,abs=math.min,math.max,math.abs
local o0,c0=.25*.87,1.5
local function clip(x) return min(1,max(0,x)) end
local function valid(x) return type(x)=="number" and x>=0 and x<10000 end
-- This engine exposes the coolant setter, but no public oil setter. Inspect
-- only the named reservoir on this instance. Never replace a function, reset
-- thermals, edit global files or assume upvalue positions. Unknown builds
-- retain read-only loss tracking and report that mode to the inspector.
local function reservoir(t)
 if not (debug and debug.getupvalue and type(t.getPartConditionRadiator)=="function") then return end
 for i=1,16 do
  local k,r=debug.getupvalue(t.getPartConditionRadiator,i)
  if not k then break end
  if k=="fluidReservoirs" and type(r)=="table" and type(r.oil)=="table" and type(r.coolant)=="table"
   and valid(r.oil.currentMass) and valid(r.coolant.currentMass)
   and valid(r.oil.initialMass) and r.oil.initialMass>o0 and valid(r.coolant.initialMass) and r.coolant.initialMass>c0 then return r end
 end
end
function M.unbind(m)
 local n=m and m.bridge170
 if not n then return end
 if n.safe and n.r then n.r.oil.minimumSafeMass=n.safe end
 m.bridge170=nil
end
-- A shop repair happens before the native body rebuild. Stop the
-- matching old leak on that transition. Never zero an unrelated cooler,
-- ring leak or head gasket leak. No override survives a new collision.
local function repaired(t,n,pan,rad)
 if pan and debug and debug.getupvalue and type(t.applyDeformGroupDamageOilpan)=="function" then
  for i=1,16 do
   local name,f=debug.getupvalue(t.applyDeformGroupDamageOilpan,i)
   if not name then break end
   if name=="fluidLeakRates" and type(f)=="table" and type(f.oil)=="table" and valid(f.oil.oilpan) then
    f.oil.oilpan=0
    if damageTracker and damageTracker.setDamage then damageTracker.setDamage("engine","oilpanLeak",false) end
    break
   end
  end
 end
 if rad and t.getPartConditionRadiator and t.setPartConditionRadiator then
  local _,state=t.getPartConditionRadiator()
  if type(state)=="table" and valid(state.coolantMass) and valid(state.radiatorDamage) then
   t.setPartConditionRadiator(0,{radiatorDamage=0,coolantMass=state.coolantMass})
   if damageTracker and damageTracker.setDamage then damageTracker.setDamage("engine","radiatorLeak",false) end
  end
 end
end
function M.bind(m,t,oil,water,config)
 if oil==nil then return end -- continuation after a reset, not a second fill
 if oil<0 then M.unbind(m);return end
 local n=m.bridge170
 if not n or t~=n.t then
  M.unbind(m)
  local ok,r=pcall(reservoir,t)
  if not ok then r=nil end
  config=config or {}
  local fullOil=r and r.oil.initialMass or (config.oilVolume or 5)*.87
  local fullWater=r and r.coolant.initialMass or config.coolantVolume
  if not valid(fullOil) or fullOil<=o0 or not valid(fullWater) or fullWater<=c0 then m.bridge170=nil;return end
  n={t=t,r=r,oc=fullOil-o0,cc=fullWater-c0,elapsed=0,ol=0,cl=0,po=0,pc=0}
  -- Native 10 L engine flags its last litre at ~90%. The 353 has
  -- a one-quart ADD interval on a five-quart dipstick. Retain the
  -- native warning and G model but calibrate them to that same mark.
  -- Remount and engine swaps can reuse a partially empty native
  -- reservoir. Its old deficit belongs to the previous binding. Record
  -- a baseline before writing this engine's saved levels, once.
  if r then
   n.lastO=clip((r.oil.currentMass-o0)/n.oc)
   n.lastC=clip((r.coolant.currentMass-c0)/n.cc)
  end
  if r and valid(r.oil.minimumSafeMass) then
   n.safe=r.oil.minimumSafeMass
   r.oil.minimumSafeMass=o0+.8*n.oc
  end
  m.bridge170=n
 end
 local fixPan=(n.pan or 0)>0 and oil==0
 local fixRad=(n.rad or 0)>0 and water==0
 if fixPan or fixRad then
  if n.r then pcall(repaired,t,n,fixPan,fixRad) end
  n.fixPan,n.fixRad=fixPan,fixRad
  if fixPan then n.po=0 end
  if fixRad then n.pc=0 end
 end
 n.pan,n.rad=clip(oil),clip(water or 0)
end
-- A removed and replaced engine may run in the same vehicle VM before
-- Beam rebuilds the vehicle. Latches belong to the native thermals instance.
local latched=setmetatable({},{__mode="k"})
local function failure(m,n,t)
 local seen=latched[t]
 if not seen then seen={};latched[t]=seen end
 local g=t.headGasketBlown and 1 or 0
 local r=t.pistonRingsDamaged and 2 or 0
 local b=t.connectingRodBearingsDamaged and 4 or 0
 local z=(t.engineBlockMelted or t.cylinderWallsMelted) and 8 or 0
 local a=m.damage
 -- Native faults apply a floor ONCE. Never charge wear per packet for
 -- a latched flag, or transfer an old failure to a replacement component.
 if a then
  if g>0 and not seen.g then local i=a[79]>a[78] and 79 or 78;a[i]=max(a[i],89);seen.g=true end
  if r>0 and not seen.ring then for i=1,8 do a[i]=max(a[i],70) end;seen.ring=true end
  if b>0 and not seen.b then for i=25,32 do a[i]=max(a[i],84) end;seen.b=true end
 end
 if z>0 and not seen.z then m.wear=100;seen.z=true end
 if g==0 then seen.g=nil end
 if r==0 then seen.ring=nil end
 if b==0 then seen.b=nil end
 if z==0 then seen.z=nil end
 n.flags=g+r+b+z
end
local function masses(n,d)
 local r=n.r
 if r then return r.oil.currentMass,r.coolant.currentMass end
 return d.oilMass,d.coolantMass
end
function M.begin(m,t,dt)
 local n=m.bridge170
 if not n or n.t~=t then return end
 local d=t.debugData and t.debugData.engineThermalData
 if not d then return end
 local o,c=masses(n,d)
 if not valid(o) or not valid(c) or o<o0-1e-6 or c<c0-1e-6 then return end
 local of,cf=clip((o-o0)/n.oc),clip((c-c0)/n.cc)
 n.panRate=max(0,d.oilLeakRateOilpan or 0)
 n.radRate=max(0,d.coolantLeakRateRadiator or 0)
 -- The pre-repair debug counters can be one physics frame old.
 if n.fixPan then n.panRate=0;if dt>0 then n.fixPan=nil end end
 if n.fixRad then n.radRate=0;if dt>0 then n.fixRad=nil end end
 n.critical=o<(n.r and n.r.oil.minimumSafeMass or d.miniumSafeOilMass or 0)
 n.starve=valid(d.oilMass) and d.oilMass>=o0-1e-6 and clip(1-(d.oilLubricationCoef or 1)) or 0
 n.ot,n.ct=t.oilTemperature or 0,t.coolantTemperature or 0
 failure(m,n,t)
 n.beforeOil,n.beforeCool=m.oil,m.coolant
 -- A native reset may add mass. Only a workshop action can add fluid.
 -- A physical hole can also be known from saved geometry on a sleeping
 -- vehicle. Cover just the gap between that loss and Beam's measured loss.
 local op=max(0,(n.lastO or 1)-of)
 local cp=max(0,(n.lastC or 1)-cf)
 local function drain(delta,rate,capacity,fallback)
  local native=rate/capacity
  return delta+max(0,fallback-native)*dt
 end
 m.oil=max(0,m.oil-5*drain(op,n.panRate,n.oc,n.pan))
 m.coolant=max(0,m.coolant-100*drain(cp,n.radRate,n.cc,n.rad))
 n.po=n.po+min((n.beforeOil-m.oil)/5,max(n.pan,n.panRate/n.oc)*dt)
 n.pc=n.pc+min((n.beforeCool-m.coolant)/100,max(n.rad,n.radRate/n.cc)*dt)
 n.ringLoss=min(op,(d.oilLeakRatePistonRingDamage or 0)*dt/n.oc)*5
 n.headLoss=min(cp,(d.coolantLeakRateHeadGasket or 0)*dt/n.cc)*100
 if dt>0 and extensions then
  local oil=m.oil>0 and clip(max(n.pan*130,n.panRate*12)) or 0
  local water=m.coolant>0 and clip(max(n.rad*100,n.radRate*8)) or 0
  if not stgSmoke and (oil>0 or water>0) and not n.tried then n.tried=true;extensions.load("stgSmoke") end
  if stgSmoke and stgSmoke.damage170 then stgSmoke.damage170(dt,oil,water,n.ct,n.radRate>0) end
 end
 n.lastO,n.lastC=of,cf
 n.nativeOil,n.nativeCool=o,c
 return n
end
function M.finish(m,n,dt,starve,heat)
 local r=n.r
 n.elapsed=n.elapsed+dt
 n.ol=n.ol+max(0,n.beforeOil-m.oil)*20
 n.cl=n.cl+max(0,n.beforeCool-m.coolant)
 n.worst=max(n.worst or 0,starve)
 n.hot=max(n.hot or 0,heat)
 if not r then return end
 n.lastO,n.lastC=clip(m.oil/5),clip(m.coolant*.01)
 -- Beam updates heat capacity only below nominal full. Stay ten
 -- micrograms below that boundary so topping up a dry engine also
 -- restores its thermal inertia on the next integration step.
 n.nativeOil=o0+min(n.oc*n.lastO,n.oc-1e-8)
 n.nativeCool=c0+min(n.cc*n.lastC,n.cc-1e-8)
 n.lastO,n.lastC=(n.nativeOil-o0)/n.oc,(n.nativeCool-c0)/n.cc
 if abs(r.oil.currentMass-n.nativeOil)>1e-9 then r.oil.currentMass=n.nativeOil end
 if abs(r.coolant.currentMass-n.nativeCool)>1e-9 then r.coolant.currentMass=n.nativeCool end
end
function M.command(m,n,id)
 if not n or n.elapsed<=0 then return "" end
 local x=string.format(";if shadetree_workshop and shadetree_workshop.fluids170 then shadetree_workshop.fluids170(%d,%d,%.5f,%.5f,%.6f,%.6f,%.5f,%.5f,%.6f,%.6f,%.4f,%.4f,%.2f,%.2f,%d,%q,%s,%.8f,%.8f) end",
  id,m.serial,100*n.lastO,100*n.lastC,n.nativeOil,n.nativeCool,n.ol/n.elapsed,n.cl/n.elapsed,n.panRate,n.radRate,n.worst,n.hot,n.ot,n.ct,n.flags,n.r and "Linked" or "Read only",tostring(n.critical),n.po,n.pc)
 n.po,n.pc=0,0
 n.elapsed,n.ol,n.cl,n.worst,n.hot=0,0,0,0,0
 return x
end
return M
