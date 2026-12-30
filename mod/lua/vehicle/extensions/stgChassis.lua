-- Rolling chassis for the workshop car: tires, clutch and driveshaft.
-- Gearbox, converter, diff and rubber stay native. Borrows tread friction,
-- clutch lock torque, flywheel inertia and the driveshaft mode, then gives them back.
-- Track pit (running.track from running600): line lock needs the armed
-- solenoid, two-step uses the engine's temporary rev limiter, the rear valve
-- scales rear brakeTorque and traction bar preload scales rear tread grip.
-- Rotor and drum wear are reported back with pads, lines, bearings and dampers.
local M={}
local abs,max,min=math.abs,math.max,math.min
local function clip(x) return max(0,min(1,x)) end
local function finite(x,d) return type(x)=="number" and x==x and abs(x)<1e9 and x or d end
local corners={"FL","FR","RL","RR"}
local compound=extensions and require("stgTread150") or dofile("mod/lua/common/stgTread150.lua")
-- Holding power relative to the native clutch, wear %/J of slip, fade onset C.
local discs={{cap=1,wear=7e-7,fade=250},{cap=1.28,wear=5e-7,fade=290},
 {cap=1.55,wear=3.5e-7,fade=420},{cap=1.9,wear=3e-7,fade=380}}
local rank={bumpClunk=2,bumpFloat=1,bumpBottom=2,steerClunk=2,brakeClunk=2,brakePulse=2,pedalSoft=5,padSqueal=1,driveClunk=2,exhaustTick=1,axleWhine=1,seatClunk=1,tireSquirm=1,
 wheelPulse=3,hubNoise=3,brakeHot=3,releaseWhine=2,chirp=1,clutchSlip=2,burnout=3,clutchBurn=4,tirePop=5,shaftBreak=6,axleKnock=4,axleBreak=6,shaftWarn=3,atfHot=3,autoWorn=4,autoBurn=6}
local run
local function ambient()
 local k=obj.getEnvTemperature and finite(obj:getEnvTemperature(),nil)
 if not k then return 20 end
 local c=k>150 and k-273.15 or k
 return c>=-100 and c<=120 and c or 20
end
-- The dyno owns rear tread friction while a pull is armed.
local function rollersBusy()
 local x=rawget(_G,"stgRollers")
 if x and x.locked then return x.locked() end
 local f=type(x)=="table" and x.onPhysicsStep
 if type(f)~="function" then return false end
 if not debug or not debug.getupvalue then return true end
 for i=1,30 do
  local k,val=debug.getupvalue(f,i)
  if not k then return false end
  if k=="run" then return val~=nil end
 end
 return false
end
local function cue(r,name,gap)
 if (r.wait[name] or 0)>0 then return end
 r.wait[name]=gap
 if not r.cue or rank[name]>rank[r.cue] then r.cue=name end
end
-- Restore a field only while it still holds the value written here.
local function borrow(r,name,dev,field,factor)
 local o=r.owned[name]
 if o and (o.dev~=dev or o.dev[o.field]~=o.applied) then
  if o.dev[o.field]==o.applied then o.dev[o.field]=o.base end
  r.owned[name]=nil;o=nil
 end
 if not dev or type(dev[field])~="number" then return end
 if factor==1 then
  if o then dev[field]=o.base;r.owned[name]=nil end
  return
 end
 if not o then o={dev=dev,field=field,base=dev[field]};r.owned[name]=o end
 local value=o.base*factor
 if o.applied and abs(value-o.applied)<=abs(o.base)*.005 then return end
 o.applied=value;dev[field]=value
end
local function intact(w)
 return w and w.hasTire~=false and not w.isBroken and not w.isPunctured and not w.isTireDeflated
end
local function tread(w)
 local nodes={}
 local data=v and v.data and v.data.nodes or {}
 for _,id in pairs(w.treadNodes or {}) do
  local n=data[id]
  if n then
   local f=finite(n.frictionCoef,1)
   nodes[id]={f,finite(n.slidingFrictionCoef,f)}
  end
 end
 return nodes
end
local function grip(t,m)
 if not obj.setNodeFrictionSlidingCoefs or t.mult and abs(t.mult-m)<.004 then return end
 t.mult=m
 for id,co in pairs(t.nodes) do obj:setNodeFrictionSlidingCoefs(id,co[1]*m,co[2]*m) end
end
local function release(t)
 -- beamstate.deflateTire sets its own nearly frictionless tread. Never undo it.
 if t.mult and intact(t.w) and not t.popped and obj.setNodeFrictionSlidingCoefs then
  for id,co in pairs(t.nodes or {}) do obj:setNodeFrictionSlidingCoefs(id,co[1],co[2]) end
 end
 t.mult=nil
end
-- Wheel groups use absolute Pa. Apply a cold setpoint once per change/reset,
-- letting the native simulation subsequently own leakage and pressure evolution.
local function releaseAir(t)
 if t.air and intact(t.w) and not t.popped and obj.getGroupPressure and obj.setGroupPressure then
  local p=finite(obj:getGroupPressure(t.air.id),0)
  if abs(p-t.air.set)<100 then obj:setGroupPressure(t.air.id,t.air.original) end
 end
 t.air=nil
end
local function inflate(t)
 if not t.spec or not intact(t.w) or t.popped then releaseAir(t);return end
 local groups=v and v.data and v.data.pressureGroups
 local id=groups and groups[t.w.pressureGroup]
 if id==nil or not obj.getGroupPressure or not obj.setGroupPressure then return end
 local pa=101325+6894.757*t.psi
 if t.air and t.air.id==id and t.air.set==pa then return end
 local current=finite(obj:getGroupPressure(id),0)
 if current<=102000 then return end
 local same=t.air and t.air.id==id and abs(t.air.set-current)<100
 t.air={id=id,original=same and t.air.original or current,set=pa}
 obj:setGroupPressure(id,pa)
end
-- Inflation is set cold. Gauge pressure follows absolute temperature.
local function hot(t,amb) return (t.psi+14.7)*(t.temp+273.15)/(amb+273.15)-14.7 end
-- Deviation from the hot pressure reached when set to spec and run in the window.
local function pressure(t,amb)
 local s=t.spec
 local target=(s.psi+14.7)*((s.lo+s.hi)*.5+273.15)/293.15-14.7
 return (hot(t,amb)-target)/(target+14.7)
end
local function factor(t,amb)
 local s=t.spec
 local g=1-s.cold*clip((s.lo-t.temp)/45)^1.3-s.hot*clip((t.temp-s.hi)/70)^1.5
 g=g*max(.82,1-s.sens*pressure(t,amb)^2)
 g=g*(1-.1*clip(t.wear/100)-.12*clip((t.wear-85)/15))
 return max(.62,min(1,g))
end
local function reconnect(r)
 local x=r.cut
 r.cut=nil
 if x and x.dev.mode=="disconnected" and not x.dev.isBroken and not x.dev.isPhysicallyDisconnected then
  x.dev:setMode(x.mode)
 end
end
local function disconnect(r)
 local d=r.shaft
 if r.cut and r.cut.dev~=d then reconnect(r) end
 if not d or d.isBroken or d.isPhysicallyDisconnected or d.mode=="disconnected" or type(d.setMode)~="function" then return end
 local mode,available=d.mode,d.availableModes
 if mode~="connected" then return end
 -- Stock Barstow shaft.lua implements disconnected physics, but does not
 -- list it as a user-selectable mode. Restrict the temporary list to one
 -- entry for this call only, leaving the control UI and damage state alone.
 if d.type=="shaft" and type(available)=="table" and #available==1 and available[1]=="connected" then
  d.availableModes={"disconnected"}
 end
 local ok=pcall(d.setMode,d,"disconnected")
 d.availableModes=available
 if ok and d.mode=="disconnected" then r.cut={dev=d,mode=mode} end
end
local function capacity(r)
 local d,c=discs[r.cfg.clutch],r.clutch
 if not c or not d then borrow(r,"lock");borrow(r,"angle");return end
 local fade=clip((r.clutchTemp-d.fade)/180)
 -- A rod set too long holds the clutch partly open.
 local worn=(1-.5*(r.loose096 and r.loose096.tight or 0))*(1-.44*clip(((r.pressure068 or 0)-50)/50))*(1-.35*clip((r.clutchWear-50)/50))*(r.clutchWear>=100 and .55 or 1)
 borrow(r,"lock",c,"lockTorque",max(.3,d.cap*(r.cfg.pressure==2 and 1.22 or 1)*worn*(1-.45*fade)))
 -- The native squared-to-linear clutch clamps travel before computing torque.
 -- Raising its torque ceiling alone leaves the original travel stop in place.
 local spring=finite(c.lockSpring,0)
 if spring>0 and r.owned.lock and finite(c.maxClutchAngle,0)>0 then
  local ratio=c.lockTorque/spring
  local travel=math.sqrt(max(0,ratio))+max(0,ratio-1)
  local old=r.owned.angle
  local base=old and old.dev==c and old.applied==c.maxClutchAngle and old.base or c.maxClutchAngle
  borrow(r,"angle",c,"maxClutchAngle",travel/base)
 else borrow(r,"angle") end
end
local function flywheel(r,e,mult)
 -- stgCarb owns the rod/piston inertia. Scale the two coefficients used by
 -- combustionEngine's AV and energy integrators without multiplying its base
 -- mass on each workshop sync. A rebuild may update only the first inverse.
 if not e or finite(e.inertia,0)<=0 then
  borrow(r,"invEngInertia");borrow(r,"halfInvEngInertia");return
 end
 borrow(r,"invEngInertia",e,"invEngInertia",1/mult)
 local half=finite(e.halfInvEngInertia,0)
 local inv=finite(e.invEngInertia,0)
 if half<=0 or inv<=0 then borrow(r,"halfInvEngInertia");return end
 local o=r.owned.halfInvEngInertia
 local base=o and o.dev==e and o.applied==half and o.base or half
 borrow(r,"halfInvEngInertia",e,"halfInvEngInertia",inv*.5/base)
end
-- The gearing calculator reads the native forward ratios, the final drive the
-- jbeam actually produced and the rev limit. Read once per configuration.
local function driveline(e)
 local gears={}
 local box=powertrain.getDevice("gearbox")
 if box and type(box.gearRatios)=="table" then
  for i=1,8 do
   local x=finite(box.gearRatios[i],nil)
   if not x or x<.3 or x>8 then break end
   gears[#gears+1]=string.format("%.4f",x)
  end
 end
 local diff=powertrain.getDevice("differential_R")
 local final=diff and finite(diff.gearRatio,nil)
 if not final and type(powertrain.getDevices)=="function" then
  for _,dev in pairs(powertrain.getDevices() or {}) do
   if type(dev)=="table" and dev.type=="differential" and finite(dev.gearRatio,0)>1 then final=dev.gearRatio;break end
  end
 end
 local limit=e and finite(e.maxRPM,nil)
 if #gears==0 and not final then return "" end
 return string.format(",drive={gears={%s}%s%s}",table.concat(gears,","),
  final and string.format(",final=%.4f",final) or "",limit and string.format(",limit=%d",math.floor(limit+.5)) or "")
end
local function apply(r)
 local found={}
 for k,w in pairs(wheels and wheels.wheels or {}) do
  for i,n in ipairs(corners) do if w.name==n then found[i]={w,k} end end
 end
 local busy=rollersBusy()
 for i,t in ipairs(r.tires) do
  local f=found[i]
  if not f or f[1]~=t.w then
   if not (busy and t.w and t.w.isPropulsed) then release(t) end
   releaseAir(t)
   t.mult=nil
   t.w,t.key=f and f[1],f and (f[1].wheelID or f[2])
   t.nodes=f and tread(f[1]) or {}
  end
  if not t.spec and not busy then release(t) end
  inflate(t)
 end
 local cfg=r.cfg
 local manual=cfg.gearbox<=3 and discs[cfg.clutch] and cfg.pressure>0
 local cl=manual and powertrain.getDevice("clutch")
 r.clutch=cl and cl.type=="frictionClutch" and cl or nil
 local e=powertrain.getDevice("mainEngine")
 -- Only modify the real auto while a shift-kit three-speed is fitted.
 -- The transmission controller may still ask for a longer shift.
 local auto=cfg.gearbox==6 and powertrain.getDevice("gearbox")
 if not auto or auto.type~="automaticGearbox" then auto=nil end
 borrow(r,"valveBodyTime",auto,"minimumGearChangeTime",.46)
 borrow(r,"valveBodyLoss",auto,"shiftEfficiency",1.24)
 -- Drag high-stall only. Model a smaller pump with firmer coupling at
 -- speed. The fluid model still determines stall from actual input torque.
 local fluid=cfg.gearbox==5 and cfg.converter==2 and powertrain.getDevice("torqueConverter")
 if not fluid or fluid.type~="torqueConverter" then fluid=nil end
 borrow(r,"stallPump",fluid,"kFactorCoef",(.265/.305)^5)
 borrow(r,"stallCoupling",fluid,"converterStiffness",18/12)
 local light=manual and (cfg.flywheel==3 and .64 or cfg.flywheel==2 and .72) or 1
 flywheel(r,e,light)
 r.shaft=powertrain.getDevice("driveshaft")
 if r.cfg.shaft==0 or r.snapped or r.autoWear>=100 or (r.axleWear or 0)>=100 or (r.loose096 and r.loose096.noGear or 0)>0 then disconnect(r) else reconnect(r) end
 capacity(r)
 r.drive=driveline(e)
end
local function limiterOff(r)
 local e=r.limiter
 r.limiter,r.limitAV=nil,nil
 if e and type(e.resetTempRevLimiter)=="function" then pcall(e.resetTempRevLimiter,e) end
end
-- Distribute removable cargo across Barstow rear structure, never tank or
-- wheel nodes. A reset or repeated GE packet must not compound the weight.
local function payload170(r,kg,force)
 kg=min(90,max(0,finite(kg,0)))
 if not force and (r.cargo170 or 0)==kg or not (v and v.data and v.data.nodes and obj and obj.setNodeMass and obj.getOriginalNodeMass) then return end
 if not r.rack170 then
  local ids={}
  for _,n in pairs(v.data.nodes) do
   if n.name=="b8rr" or n.name=="b8" or n.name=="b9rr" or n.name=="b9" then ids[#ids+1]=n.cid end
  end
  if #ids~=4 then return end
  r.rack170=ids
 end
 for _,cid in ipairs(r.rack170) do
  obj:setNodeMass(cid,obj:getOriginalNodeMass(cid)+kg*.25)
 end
 r.cargo170=kg
end
local function stop()
 local r=run
 if not r then return end
 payload170(r,0)
 run=nil
 local busy=rollersBusy()
 for _,t in ipairs(r.tires) do
  if not (busy and t.w and t.w.isPropulsed) then release(t) end
  releaseAir(t)
 end
 for k in pairs(r.owned) do borrow(r,k) end
 reconnect(r)
 limiterOff(r)
end
-- A value below every recent report is a repair or replacement. Otherwise
-- GE is echoing an older snapshot and local wear is kept.
local function merge(now,incoming,sent)
 if not now then return incoming end
 local low=now
 for _,x in ipairs(sent) do low=min(low,x) end
 if incoming<low-.001 then return incoming end
 return max(now,incoming)
end
local function remember(sent,x)
 sent[#sent+1]=x
 if #sent>3 then table.remove(sent,1) end
end
local function int(x,lo,hi,d) return type(x)=="number" and x%1==0 and x>=lo and x<=hi and x or d end
local function num(x,lo,hi,d) return max(lo,min(hi,finite(x,d))) end
-- Native brake thermals still calculate fade. Pad and rotor wear follow work
-- at each wheel and accelerated fluid-line and damper wear follows heat and load.
-- The pit proportioning valve trims rear brake torque 2% per click.
local service={{"edge","edge"},{"tie","tie"},{"lower","lower"},{"upper","upper"},{"spring","spring"},{"hydraulic","hydraulic"},{"brake","pad"},{"bearing","bearing"},{"damper","damper"},{"line","line"},{"rotor","rotor"}}
-- Joint noises belong to the moment that loads the joint: a bump, a change of
-- lock, the pedal, the throttle. Quiet while cruising, like the real thing.
local function jointStep(r,speed,busy)
 local ev=electrics.values
 local steer,brake,gas=finite(ev.steering_input,0),finite(ev.brake_input or ev.brake,0),finite(ev.throttle_input or ev.throttle,0)
 local side=steer>.12 and 1 or steer<-.12 and -1 or nil
 local turned=side and r.side096 and side~=r.side096
 r.side096=side or r.side096
 local stab=brake>.15 and not r.brake096
 r.brake096=brake>.15 or brake>.05 and r.brake096 or false
 local on=gas>.35
 local swap=r.gas096~=nil and on~=r.gas096 and (on or gas<.1)
 if on or gas<.1 then r.gas096=on end
 if busy then return end
 local tie,brakes,bad,squeal,pulse=0,0,false,0,0
 for _,t in ipairs(r.tires) do
  if t.tie then
   tie=max(tie,t.tie096 or 0,clip((t.tie-43)/57))
   brakes=max(brakes,t.brake096 or 0)
   bad=bad or t.airCircuit or t.line>=100
   squeal=max(squeal,t.pad);pulse=max(pulse,t.rotor)
  end
 end
 if turned and speed>1 and tie>.12 then cue(r,"steerClunk",4) end
 if stab and speed>2 then
  if bad then cue(r,"pedalSoft",12) elseif brakes>.12 then cue(r,"brakeClunk",4) end
 end
 if brake>.05 and brake<.7 and speed>3 and squeal>=75 then cue(r,"padSqueal",6) end
 if brake>.1 and speed>8 and pulse>=70 then cue(r,"brakePulse",20) end
 local l=r.loose096 or {}
 if swap and speed<25 and (max(l.strap or 0,l.cross or 0,l.case or 0)>.05 or r.fatigue>.35) then cue(r,"driveClunk",5) end
 if swap and (l.play or 0)>.4 then cue(r,"driveClunk",5) end
 if (swap or stab) and (l.seat or 0)>.12 then cue(r,"seatClunk",9) end
 if on and (l.pipe or 0)>.05 then cue(r,"exhaustTick",14) end
 if speed>12 and (l.cover or 0)>.12 then cue(r,"axleWhine",30) end
end
-- The rear gears live on oil and on being held in line. Dry or loose they
-- whine, then knock, and in the end the teeth strip and nothing drives.
local function axleStep(r,dt,speed,busy)
 if r.axleWear>=100 then disconnect(r);return end
 if busy or r.cfg.shaft==0 then return end
 local l=r.loose096 or {}
 local dist=speed*dt
 if (l.gearLeak or 0)>0 then r.gearLow=min(100,r.gearLow+dist*l.gearLeak*.012) end
 local dry=clip((r.gearLow-30)/70)
 local loose=l.gears or 0
 if speed>12 and max(dry,r.axleWear*.012)>.12 then cue(r,"axleWhine",30) end
 if speed<1 or dry<=0 and loose<.02 then return end
 local gas=finite(electrics.values.throttle_input or electrics.values.throttle,0)
 r.axleWear=min(100,r.axleWear+dist*(.35+gas)*(dry^2*.009+loose^2*.02))
 if r.axleWear>=100 then disconnect(r);cue(r,"axleBreak",8)
 elseif loose>.12 and gas>.3 or r.axleWear>55 then cue(r,"axleKnock",16) end
end
local function runningStep(r,t,i,dt,speed,busy)
 local a,w=r.running,t.w
 if not a or not w or busy then borrow(r,"serviceBrake"..i);t.wobble=0;return end
 local av=abs(finite(w.angularVelocity,0))
 local torque=abs(finite(w.brakingTorque,0))
 local work=min(600000,torque*av)*dt
 local temperature=finite(w.brakeSurfaceTemperature,r.amb)
 local stress=clip((temperature-360)/340)
 -- You smell hot linings before the pedal goes long.
 if stress>.12 then cue(r,"brakeHot",60) end
 local impact=clip((finite(w.downForceRaw or w.downForce,3500)-7400)/18000)
 local dist=min(120,speed)*dt
 -- Worn piston / slide assemblies rub even off pedal. The wheel physics hook
 -- applies the residual torque. Account for it once in the lining heat work.
 t.hydraulic=min(100,t.hydraulic+dist*.000008+work*(.000000008+stress*.00000019))
 t.bind=clip((t.hydraulic-50)/50)^2
 work=max(work,t.bind*92*av*dt)
 t.spring=min(100,t.spring+dist*(.000012+impact*.0014))
 if i<=2 then
  local steer=abs(finite(electrics.values.steering_input,0))
  t.tie=min(100,t.tie+dist*(.000015+impact*.0011+.00011*steer+.000031*a.scrub))
  t.lower=min(100,t.lower+dist*(.000017+impact*.0018+.000038*steer))
  t.upper=min(100,t.upper+dist*(.000013+impact*.0012+.000054*steer))
 end
 -- Bolts that let a joint move also wear it.
 local arm,tie,shock=t.arm096 or 0,t.tie096 or 0,t.shock096 or 0
 if arm>0 then
  if i<=2 then t.lower=min(100,t.lower+dist*arm*.0009);t.upper=min(100,t.upper+dist*arm*.0009)
  else t.spring=min(100,t.spring+dist*arm*.0009) end
 end
 if tie>0 then t.tie=min(100,t.tie+dist*tie*.0009) end
 t.play=max(clip((t.tie-43)/57),clip((max(t.upper,t.lower)-43)/57),clip((t.spring-60)/40),arm,tie)
 if impact>.05 and speed>2 then
  if max(arm,shock,clip((max(t.upper,t.lower)-43)/57))>.12 then cue(r,"bumpClunk",4)
  elseif t.damper>=60 then cue(r,"bumpFloat",22)
  elseif t.spring>=60 and impact>.15 then cue(r,"bumpBottom",9) end
 end
 if i<=2 then
  local load=a.camber+(a.toe+(i==1 and 1 or -1)*a.crossToe080)*.8-t.play*.52
  -- Keep shoulder damage on the same tire after correcting alignment.
  local sign=(t.edge<0 or t.edge==0 and load<0) and -1 or 1
  t.edge=sign*min(100,abs(t.edge)+dist*.0018*max(0,abs(load)-.065))
 end
 if t.bind>.001 and speed>.8 then r.drag068=true end
 t.pad=min(100,t.pad+work*1.6e-7*(1+3*stress))
 t.rotor=min(100,t.rotor+work*.5e-7*(1+4*stress))
 t.line=min(100,t.line+dist*.000009+work*stress*1.1e-7)
 -- Each loaded revolution frets an underclamped flange and hammers
 -- a loose bearing. Stock service wear stays unchanged at full clamp.
 local clamp=t.clamp092 or 0
 local play=t.slack092 or 0
 local side=clip(abs(finite(electrics.values.steering_input,0))*speed/10)
 local cycles=dist*(.45+side+impact+stress*.4+clip(torque/1800))
 local pulse=0
 if clamp+play>0 then
  t.phase092=((t.phase092 or 0)+av*dt)%6.283185
  pulse=min(.42,(.5+.5*math.sin(t.phase092))*(clamp*.036+play*.075))
  t.rotor=min(100,t.rotor+cycles*(clamp*.0028+play*.0006))
  if speed>4 then cue(r,"wheelPulse",18/(1+.35*(clamp+play-1))) end
 elseif t.bearing>=60 and speed>6 then cue(r,"hubNoise",25) end
 t.bearing=min(100,t.bearing+dist*(.000016+impact*.001+.000018*a.scrub)+cycles*(clamp*.002+play*.007))
 t.damper=min(100,t.damper+dist*(.000021+impact*.002))
 local failed=t.airCircuit or t.line>=100
 local factor=failed and .015 or t.pad>=100 and .19 or 1-.36*clip((t.pad-80)/20)
 factor=factor*(1-.3*clip((t.rotor-85)/15))*(1-.34*t.bind)*(1-.3*(t.brake096 or 0))
 if t.rotor>=70 and speed>2 then
  t.pulse096=((t.pulse096 or 0)+av*dt)%6.283185
  factor=factor*(1-.12*clip((t.rotor-70)/30)*(1+math.sin(t.pulse096)))
 end
 if i>2 and a.track then factor=factor*(1+.02*a.track.valve) end
 borrow(r,"serviceBrake"..i,w,"brakeTorque",factor)
 t.wobble=(pulse+.16*t.play+.08*clip((t.bearing-70)/30)+.12*max(clip((t.damper-75)/25),shock))*clip(speed/13)
end
local function tires(r,dt,speed,busy)
 local amb=r.amb
 local burning=false
 r.drag068=nil
 for i,t in ipairs(r.tires) do
  runningStep(r,t,i,dt,speed,busy)
  local w,s=t.w,t.spec
  if not s or not intact(w) or t.popped then
   t.temp=t.temp+(amb-t.temp)*min(1,dt*.01)
   if not busy then release(t) end
  else
   local surface=abs(finite(w.angularVelocity,0))*finite(w.dynamicRadius,finite(w.radius,.33))
   -- On the drums, rear surface speed is rolling speed, not slip.
   local drum=busy and w.isPropulsed
   local roll=drum and surface or speed
   -- Prefer contact slip. Wheel speed minus chassis speed alone overstates
   -- slip on turns or whenever the effective rolling radius changes.
   local slip=drum and 0 or min(90,abs(finite(w.lastSlip,surface-speed)))
   local load=min(15000,max(0,finite(w.downForceRaw or w.downForce,3600)))
   if load<50 then slip=0 end
   local power=slip>.03 and min(5e5,max(0,finite(w.slipEnergy,load*slip*(t.mult or 1)))) or 0
   local psi=hot(t,amb)
   local dev=pressure(t,amb)
   if t.psi<s.psi*.72 and speed>9 and abs(finite(electrics.values.steering_input,0))>.2 then cue(r,"tireSquirm",40) end
   -- Most slip energy leaves with the road and debris. A share heats the tread.
   local rolling=s.roll*(32/max(8,psi))^.6*load*roll*.6
   t.temp=min(280,t.temp+dt*(power*.12+rolling-(4+.55*roll)*(t.temp-amb))/s.heat)
   local abuse=(1+(i<=2 and r.running and r.running.scrub or 0)+(r.running and (t.play or 0)*4 or 0))*(1+3*clip((t.temp-s.hi-10)/60)^1.5)*(1+4*dev*dev)
   t.wear=min(100,t.wear+min(.5*dt,(s.slipWear*power+s.roadWear*roll)*dt*abuse))
   if w.isPropulsed then
    r.peak=max(r.peak,clip(slip/max(1,surface,speed)))
    if speed<3 and slip>6 then burning=true
    elseif speed>=3 and slip>.25*speed then cue(r,"chirp",1.5) end
   end
   -- Bald and overheated under wheelspin. The carcass lets go once.
   if t.wear>=100 and t.temp>170 and slip>8 then t.cord=t.cord+dt else t.cord=max(0,t.cord-dt*.5) end
   if t.cord>2.5 and not t.popped then
    t.popped=true
    if beamstate and beamstate.deflateTire and (not v or not v.data or not v.data.wheels or v.data.wheels[t.key]) then beamstate.deflateTire(t.key) end
    cue(r,"tirePop",0)
   end
   -- Traction bars stop rear axle wrap: less hop, more bite at launch.
   local rear=w.isPropulsed and not drum
   local m=factor(t,amb)*(1-(t.wobble or 0)*(rear and r.hop or 1))*(rear and r.bite or 1)
   if drum or t.popped then t.mult=nil else grip(t,m) end
  end
 end
 if burning then cue(r,"burnout",1.2) end
end
local function clutchStep(r,dt,speed)
 local d=r.clutch
 local power=0
 r.clutchRpm=0
 if d then
  local av=finite(d.inputAV,0)-finite(d.outputAV1,0)
  -- Accumulated physics-step work is cleared in powertrain.updateGFX,
  -- immediately AFTER the extension hook. A single torque sample can
  -- otherwise make a locked clutch wear from torsional oscillations.
  local loss=finite(d.frictionLossPerUpdate,nil)
  local sample=av*finite(d.torqueDiff,finite(d.outputTorque1,0))
  power=min(3e5,max(0,loss and loss/dt or sample))
  r.clutchRpm=abs(av)*9.549296586
 end
 local mass=r.cfg.flywheel==3 and 1600 or r.cfg.flywheel==2 and 1900 or 2600
 r.clutchTemp=min(650,r.clutchTemp+dt*(power*.5-(12+.4*speed)*(r.clutchTemp-r.amb))/mass)
 local disc=discs[r.cfg.clutch]
 if not d or not disc then return end
 local fade=clip((r.clutchTemp-disc.fade)/180)
 r.clutchWear=min(100,r.clutchWear+min(2*dt,disc.wear*power*dt*(1+6*fade^1.5)))
 local rpm=abs(finite(electrics.values.rpm,0))
 local travel=clip(finite(electrics.values.clutch_input,0))
 r.pressure068=min(100,r.pressure068+min(.75*dt,power*dt*2e-7*(1+9*fade)))
 local tight=r.loose096 and r.loose096.tight or 0
 if tight>0 and rpm>100 then
  -- No free play: the bearing never gets a rest.
  r.release068=min(100,r.release068+dt*tight*(.0014+rpm*.000003))
  if r.release068>60 then cue(r,"releaseWhine",1.4) end
 end
 if travel>.08 and rpm>100 then
  r.release068=min(100,r.release068+dt*travel*(.0007+rpm*.000002))
  if r.release068>60 then cue(r,"releaseWhine",1.4) end
 end
 if power>15000 and r.clutchRpm>500 then cue(r,"clutchSlip",1.5) end
 if fade>0 then cue(r,"clutchBurn",3) end
 capacity(r)
end
-- Estimate converter heat from both sides of the fluid coupling. Multiplying
-- speed difference by torque alone overstates loss during torque multiplication.
-- Game calibration, C, W, Nm. The drag box has a larger cooler and stronger packs.
function M.boostLimit(gear)
 local t=run and run.running and run.running.track
 if t and gear and gear>0 then return t["cap"..min(gear,4)] end
end
function M.shiftTarget(e,gear)
 if not run or not e or not e.maxRPM then return end
 local g=run.cfg.gearbox
 if g~=5 and g~=6 then return end
 local tr=run.running and run.running.track
 local rpm=tr and (gear and tr["up"..gear] or tr.shift) or 0
 -- Without its rod the box shifts up on road speed alone.
 if run.loose096 and (run.loose096.kick or 0)>0 then return min(e.maxRPM-200,3400) end
 if rpm<3600 then
  rpm=(run.cfg.boostPeak or e.torqueData and e.torqueData.maxPowerRPM or 4600)+450
 end
 return min(e.maxRPM-200,max(3400,rpm))
end
local function autoStep(r,dt,speed,busy)
 local g=r.cfg.gearbox
 local d=g>3 and powertrain.getDevice("torqueConverter")
 if not d or d.type~="torqueConverter" then borrow(r,"packLimit");return end
 if r.autoWear>=100 then disconnect(r);return end
 local drag=g==5
 local torque=finite(d.torqueDiff,0)
 local input=torque*finite(d.inputAV,0)
 local output=finite(d.outputTorque1,0)*finite(d.outputAV1,0)
 local heat=busy and 0 or min(360000,max(0,input-output))
 -- Friction debris restricts the pickup. Used fluid reduces heat margin.
 -- Filter and fluid history travel separately from the clutch pack.
 local restriction=clip(((r.cfg.filter060 or 0)-52)/48)
 local oxidized=clip(((r.cfg.atf060 or 0)-58)/42)
 local cooling=(95+5*min(50,speed))*(drag and 1.45 or 1)*(1-.22*restriction-.13*oxidized)
 r.atf=min(220,r.atf+dt*(heat-cooling*(r.atf-r.amb))/(drag and 46000 or 36500))
 local hot=clip((r.atf-120)/55)
 local overload=clip(abs(torque)/(drag and 930 or g==6 and 675 or 540)-1)
 local power=clip(heat/85000)
 if not busy then
  r.autoWear=min(100,r.autoWear+dt*power*(.008+hot*hot*1.3+overload^2*.76+restriction^2*.085))
 end
 -- Fluid past a loose pan starves the pump long before the case runs dry.
 local l=r.loose096 or {}
 if (l.leak or 0)>0 then r.low096=min(100,(r.low096 or 0)+speed*dt*l.leak*.02) end
 local dry=clip(((r.low096 or 0)-35)/55)
 if dry>0 and not busy then
  r.autoWear=min(100,r.autoWear+dt*power*dry^2*.12)
  if dry>.25 and power>.05 then cue(r,"autoWorn",20) end
 end
 local fade=clip((r.autoWear-60)/40)
 -- Native sizes the coupling once, before the workshop engine exists.
 -- Retain diameter, stall ratio, fluid slip and thermal fade. Stronger
 -- packs have finite headroom for nitrous and boost above the NA rating.
 local e=d.parent
 local scale=1
 if e and e.torqueData and e.inertia and e.maxAV and d.converterTorque then
  local original=r.owned.packLimit
  local base=original and original.dev==d and original.base or d.converterTorque
  local nominal=e.torqueData.maxTorque*1.25+e.maxAV*e.inertia
  local cap=drag and 1530 or g==6 and 1040 or 790
  if drag or g==6 then nominal=max(nominal,(e.maxTorqueRating or 0)*(drag and 1.23 or 1.08)) end
  if base>0 then scale=max(1,min(cap,nominal)/base) end
 end
 borrow(r,"packLimit",d,"converterTorque",scale*(1-.32*hot-.55*fade)*(1-.15*restriction)*(1-.92*dry))
 if r.autoWear>=100 then disconnect(r);cue(r,"autoBurn",8)
 elseif r.atf>=112 then cue(r,"atfHot",18)
 elseif r.autoWear>=70 and power>.1 then cue(r,"autoWorn",35) end
end
-- Fatigue is the accumulated damage of a specific shaft. A single pulse
-- cannot cost more than 1.2% even on a low-frame-rate physics update.
local rating={2900,3900,5350}
local function shaftStep(r,dt)
 if r.cfg.shaft==0 then return end
 if r.snapped then r.snapAge=r.snapAge+dt;return end
 local d=r.shaft
 if not d or d.isBroken or d.isPhysicallyDisconnected or d.mode=="disconnected" then return end
 local load=abs(finite(d[d.outputTorqueName or "outputTorque1"],0))/rating[r.cfg.shaft]
 local strap=r.loose096 and r.loose096.strap or 0
 r.fatigue=min(1,r.fatigue+dt*(min(.12,.25*max(0,load-.9)^2)+.0035*strap*min(1.5,load)))
 if strap>.12 and load>.25 then cue(r,"shaftWarn",15) end
 if r.fatigue>=1 then
  disconnect(r)
  if not r.cut then r.fatigue=.999;return end
  r.snapped,r.acked,r.snapAge=true,false,0
  cue(r,"shaftBreak",0)
 elseif r.fatigue>.55 and load>.6 then cue(r,"shaftWarn",15) end
end
local function runningReport(r)
 if not r.running then return "" end
 local out={",running={revision="..r.running.revision}
 for _,pair in ipairs(service) do
  local a={}
  for i,t in ipairs(r.tires) do a[i]=string.format("%.5f",t[pair[2]]) end
  out[#out+1]=","..pair[1].."={"..table.concat(a,",").."}"
 end
 return table.concat(out).."}"
end
local function send(r)
 local wear,temp={},{}
 for i,t in ipairs(r.tires) do
  wear[i]=string.format("%.4f",t.wear)
  temp[i]=string.format("%.1f",t.temp)
  remember(t.sent,t.wear)
 end
 remember(r.clutchSent,r.clutchWear)
 obj:queueGameEngineLua(string.format("if shadetree_workshop and shadetree_workshop.rolling then shadetree_workshop.rolling(%d,{wear={%s},temp={%s},clutchWear=%.4f,broken=%s,slip=%.3f,clutchTemp=%.1f%s}) end",
  obj:getID(),table.concat(wear,","),table.concat(temp,","),r.clutchWear,tostring(r.snapped),r.peak,r.clutchTemp,(r.cue and string.format(",cue=%q",r.cue) or "")..runningReport(r)..(r.drive or "")..
   string.format(",pressure068=%.5f,release068=%.5f",r.pressure068,r.release068)..string.format(",low096=%.3f,gearLow186=%.3f,axleWear186=%.4f",r.low096 or 0,r.gearLow or 0,r.axleWear or 0)..string.format(",driveRev160=%d,shaftWear160=%.5f,autoWear160=%.5f,atf160=%.1f",r.driveRev,r.fatigue*100,r.autoWear,r.atf)))
 r.cue,r.peak=nil,0
end
-- Two-step: the native temporary rev limiter holds launch rpm while staged,
-- clutch pedal down on a manual or foot brake on an automatic.
local function launchStep(r,speed,busy)
 local tr=r.running and r.running.track
 local ev=electrics.values
 local staged=tr and tr.launch>0 and not busy and not r.snapped and speed<1 and (ev.throttle_input or 0)>.5
  and (r.cfg.gearbox<=3 and (ev.clutch_input or 0)>.5 or r.cfg.gearbox>3 and (ev.brake_input or 0)>.3)
 local e=staged and powertrain.getDevice("mainEngine")
 if not e or type(e.setTempRevLimiter)~="function" then limiterOff(r);return end
 local av=tr.launch*math.pi/30
 if r.limiter~=e or r.limitAV~=av then
  if r.limiter~=e then limiterOff(r) end
  if pcall(e.setTempRevLimiter,e,av,av*.015) then r.limiter,r.limitAV=e,av end
 end
end
-- Traction bar preload: up to 7% more rear bite off the line, fading out by
-- 18 m/s, and a bound axle that gives up to 5% rear grip mid-corner.
local function tractionStep(r,speed)
 local tr=r.running and r.running.track
 local p=tr and tr.preload or 0
 local ev=electrics.values
 r.hop=1-.08*p
 if p==0 then r.bite=1
 elseif speed<18 and (ev.throttle_input or 0)>.5 then r.bite=1+.012*p*(1-speed/18)
 elseif speed>8 and abs(ev.steering_input or 0)>.15 then r.bite=1-.008*p
 else r.bite=1 end
end
local function update(dt)
 local r=run
 if not r or not (dt>0) then return end
 dt=min(dt,.1)
 for k,x in pairs(r.wait) do r.wait[k]=x-dt end
 local busy=rollersBusy()
 local motor=powertrain.getDevice("mainEngine")
 if motor and motor.maxRPM~=r.driveRPM then
  r.driveRPM=motor.maxRPM
  r.drive=driveline(motor)
 end
 local speed=max(0,finite(obj:getVelocity():length(),0))
 r.amb=ambient()
 tractionStep(r,speed)
 tires(r,dt,speed,busy)
 if r.running then jointStep(r,speed,busy) end
 clutchStep(r,dt,speed)
 autoStep(r,dt,speed,busy)
 if not busy then shaftStep(r,dt) end
 axleStep(r,dt,speed,busy)
 local staged120=stgRace120 and stgRace120.staged()
 if not staged120 then launchStep(r,speed,busy) else limiterOff(r) end
 -- Line lock: holding the brake with throttle at a stop releases the rears.
 -- With running gear data it needs the pit solenoid, armed on the laptop.
 local ev=electrics.values
 local a,b=r.tires[1].w,r.tires[2].w
 local tr=r.running and r.running.track
 r.lock=not staged120 and not busy and (not tr or tr.lock) and a and b and not a.isPropulsed and not b.isPropulsed and speed<1.5
  and (ev.gearIndex or 0)>0 and (ev.brake_input or 0)>.3 and (ev.throttle_input or 0)>.5 or false
 r.elapsed=r.elapsed+dt
 if r.elapsed>=.4 then
  r.elapsed=r.elapsed%.4
  send(r)
 end
end
function M.onPhysicsStep()
 local r=run
 if not r or not (r.lock or r.drag068) then return end
 for _,t in ipairs(r.tires) do
  local d=t.w and t.w.coreData
  if d then
   local b=d.brakingTorque or 0
   if r.lock then d.brakingTorque=t.w.isPropulsed and min(b,40) or max(b,4000)
   elseif (t.bind or 0)>0 then d.brakingTorque=max(b,t.bind*92) end
  end
 end
end
function M.set(c)
 if type(c)~="table" then stop();return end
 local amb=ambient()
 local r=run
 if not r then
  r={owned={},tires={},wait={},elapsed=0,fatigue=0,over=0,peak=0,amb=amb,clutchTemp=amb,
   clutchSent={},snapped=false,acked=false,snapAge=0,clutchRpm=0,bite=1,hop=1}
  run=r
 end
 r.amb=amb
 payload170(r,c.cargo170)
 local old=r.cfg
 -- An explicit zero is a removed shaft. Older packets omit the field entirely.
 local cfg={filter060=num(c.filter060,0,100,0),atf060=num(c.atf060,0,100,0),converter=int(c.converter,1,4,1),boostPeak=int(c.boostPeak,2000,7000,nil),gearbox=int(c.gearbox,1,6,1),shaft=c.shaft==0 and 0 or int(c.shaft,1,3,1),clutch=int(c.clutch,0,4,1),
  pressure=int(c.pressure,0,2,1),flywheel=int(c.flywheel,0,3,1)}
 local a=type(c.running)=="table" and c.running
 local revision=a and int(a.revision,0,1e9,0)
 local reset=a and (not r.running or revision~=r.running.revision)
 local k=a and type(a.track)=="table" and a.track
 r.running=a and {revision=revision,camber=num(a.camber,-1,1,0),toe=num(a.toe,-2,2,0),crossToe080=num(a.crossToe080,-2,2,0),scrub=num(a.scrub,0,3,0),
  track=k and {shift=int(k.shift,0,6800,0),lock=k.lock==true,launch=int(k.launch,0,8000,0),preload=int(k.preload,0,6,0),valve=int(k.valve,-10,10,0)} or nil} or nil
 if k then
  for i=1,3 do r.running.track["up"..i]=int(k["up"..i],3600,6800,nil) end
  for i=1,4 do r.running.track["cap"..i]=int(k["cap"..i],4,14,nil) end
 end
 local kinds=type(c.wheels)=="table" and c.wheels or {}
 local psi=type(c.psi)=="table" and c.psi or {}
 local wear=type(c.wear)=="table" and c.wear or {}
 for i=1,4 do
  local t=r.tires[i] or {temp=amb,sent={},cord=0}
  r.tires[i]=t
  local kind=int(kinds[i],0,6,0)
  if a then
   kind=int(type(a.compound)=="table" and a.compound[i],0,6,kind)
   t.clamp092=num(type(a.clamp092)=="table" and a.clamp092[i],0,8,0)
   t.slack092=num(type(a.slack092)=="table" and a.slack092[i],0,3,0)
   for _,key in ipairs({"arm096","tie096","shock096","brake096"}) do t[key]=num(type(a[key])=="table" and a[key][i],0,1,0) end
   t.airCircuit=type(a.air)=="table" and a.air[i] or false
   for _,pair in ipairs(service) do
    local incoming=type(a[pair[1]])=="table" and a[pair[1]][i]
    if pair[1]=="edge" then
     local v=num(incoming,-100,100,0)
     if reset or not t.edge or abs(v)>abs(t.edge) then t.edge=v end
    else t[pair[2]]=max(reset and 0 or t[pair[2]] or 0,num(incoming,0,100,0)) end
   end
  end
  local w=num(wear[i],0,100,0)
  -- Fresh rubber starts at ambient.
  if kind~=t.kind then
   t.kind,t.temp,t.wear,t.sent,t.cord,t.popped=kind,amb,w,{},0,nil
  else t.wear=merge(t.wear,w,t.sent) end
  t.spec=compound(i,kind)
  t.psi=num(psi[i],12,45,32)
 end
 local rev=int(c.driveRev160,0,2147483647,0)
 local serviced=rev~=r.driveRev
 r.driveRev=rev
 local auto=num(c.autoWear160,0,100,0)
 if serviced or not old or old.gearbox~=cfg.gearbox then
  r.autoWear=auto
  if not old or old.gearbox~=cfg.gearbox then r.atf=amb end
 else r.autoWear=max(r.autoWear,auto) end
 for _,key in ipairs({"pressure068","release068"}) do
  local w=num(c[key],0,100,0)
  r[key]=serviced and w or max(r[key] or 0,w)
 end
 local cw=num(c.clutchWear,0,100,0)
 if serviced or not old or old.clutch~=cfg.clutch then
  r.clutchWear,r.clutchTemp,r.clutchSent=cw,amb,{}
 else r.clutchWear=merge(r.clutchWear,cw,r.clutchSent) end
 -- GE echoes broken=false until it reads the break. Treat a later false as a repair.
 local newShaft=serviced or old and old.shaft~=cfg.shaft
 if c.broken==true then
  if not r.snapped then r.snapAge=0 end
  r.snapped,r.acked=true,true
 elseif r.snapped and (newShaft or c.driveRev160==nil and (r.acked or r.snapAge>1)) then
  r.snapped,r.acked,r.fatigue,r.over=false,false,0,0
 end
 local wear160=num(c.shaftWear160,0,100,0)*.01
 if newShaft then r.fatigue=wear160 else r.fatigue=max(r.fatigue,wear160) end
 r.cfg=cfg
 local l=type(c.loose096)=="table" and c.loose096 or {}
 r.loose096={}
 for _,key in ipairs({"strap","cross","pipe","cover","leak","seat","case","gears","gearLeak","tight","play","noGear","kick"}) do r.loose096[key]=num(l[key],0,2,0) end
 local low=num(l.low,0,100,0)
 r.low096=serviced and low or max(r.low096 or 0,low)
 local dry,gears=num(l.gearLow,0,100,0),num(c.axleWear186,0,100,0)
 r.gearLow=serviced and dry or max(r.gearLow or 0,dry)
 r.axleWear=serviced and gears or max(r.axleWear or 0,gears)
 apply(r)
 if enablePhysicsStepHook then enablePhysicsStepHook() end
end
function M.onReset()
 local r=run
 if not r then return end
 r.amb=ambient()
 if r.cargo170 and r.cargo170>0 then payload170(r,r.cargo170,true) end
 for _,t in ipairs(r.tires) do t.temp,t.mult,t.cord,t.popped,t.air=r.amb,nil,0,nil,nil end
 r.clutchTemp,r.over,r.lock=r.amb,0,false
 limiterOff(r)
 apply(r)
end
M.onExtensionUnloaded=stop
M.updateGFX=update
return M
