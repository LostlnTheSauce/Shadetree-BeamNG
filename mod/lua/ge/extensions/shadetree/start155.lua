-- First-start cues from live vitals. Presentation only: reads the build and
-- the vehicle's packet, never writes a save. Every cue has a physical cause.
-- Cold vapor is reported apart from real smoke so diagnostics stay honest.
local M={}
local min,max=math.min,math.max
local function clip(x) return min(1,max(0,x)) end
local s={}
-- Raw fuel gets out past a tired bowl gasket or an overfull float bowl.
local function raw096(d)
 if shadetree_efi120 and shadetree_efi120.installed and shadetree_efi120.installed(d) then return 0 end
 local r=shadetree_metering900 and shadetree_metering900.rebuild065
 local x=r and r.symptoms and r.symptoms(d)
 local y=d.systems
 return max(x and x.seep and 1 or 0,y and y.fitted and y.fitted.regulator==2 and clip(((y.pressure or 5.5)-7)/2) or 0)
end
local function chuff096(d)
 local p=shadetree_phase260
 if p and p.chuffs then for i=1,8 do if p.chuffs(d,i) then return .7 end end end
 return 0
end
-- Sounds the car just made, held for a moment between repeats.
local heard099={}
local noise099={"knock","tick","ping","slap"}
function M.hear099(d,k)
 k=noise099[k] or k
 if heard099.d~=d then heard099={d=d} end
 if type(k)=="string" then heard099[k]=.75 end
end
-- Behind the wheel in any camera, or standing close to the car.
local function nose(id,car)
 if be and be.getPlayerVehicleID and be:getPlayerVehicleID(0)==id then return true end
 return (car:getPosition()-core_camera.getPosition()):length()<4
end
local smellWords={sweet="sweet smell",burnt="smell of burnt oil",hot="hot smell from under the hood"}
-- One line when a smell first turns up and one more when it gets strong. A
-- strong one comes back every four minutes, a faint one never nags.
function M.smells(id,d,s,now)
 if not (core_camera and scenetree) or s.run<12 or s.run<(s.nose or 0) then return end
 local car
 for _,k in ipairs({"hot","sweet","burnt"}) do
  local n=now[k] or 0
  local level=n>.5 and 2 or n>.15 and 1 or 0
  s.smelt=s.smelt or {}
  local was=s.smelt[k] or {level=0,at=0}
  if level>was.level or level==2 and s.run-was.at>240 then
   car=car or scenetree.findObjectById(id)
   if not car or not nose(id,car) then return end
   require("stgSay193").say((level==2 and "Strong " or "Faint ")..smellWords[k],4,"shadetreeSmell")
   s.smelt[k]={level=level,at=s.run};s.nose=s.run+8
   M.road(d,k)
   return
  elseif level>0 and level==was.level and d.health and d.health.road0991 and d.health.road0991[k] then d.health.road0991[k]=0 end
 end
end
-- Call with each vitals packet. Returns the cue table, or nil when stopped.
-- cues: catch (one shot as it fires), prime (0..1 lifter clatter while the
-- gauge climbs), light (oil lamp on), cold (0..1 lumpy cold idle),
-- vapor (0..1 harmless condensation), exhaust (0..1 leak tick),
-- drip (0..1 from health symptoms), rough (0..1 from faults).
function M.step(id,d,rpm,psi,oilF,coolF,dt,throttle)
 if type(d)~="table" then s={};return end
 M.changed099=M.age099(d,s,rpm,dt or .125) or false
 for k,n in pairs(heard099) do if type(n)=="number" then heard099[k]=n>0 and n-(dt or .125) or nil end end
 if s.id~=id or s.d~=d then s={id=id,d=d,run=0,peak=0} end
 dt=dt or .125
 local fire=shadetree_firstfire270 and shadetree_firstfire270.reading(d)
 if rpm<450 or fire and not fire.running then
  s.run,s.peak,s.caught=0,0,nil
  s.cues={light=rpm>60 and (psi or 0)<6,fire=fire,d=d}
  return s.cues
 end
 local first=not s.caught
 s.caught=true
 s.run=s.run+dt
 local oilC=((oilF or 190)-32)/1.8
 local coolC=((coolF or 190)-32)/1.8
 -- Expected pressure for this rpm and temperature. A climbing gauge sounds
 -- like dry lifters. A gauge that never rises is not priming: that is a fault.
 local want=min(68,(20+.013*rpm)*max(.33,min(2.25,1+(88-oilC)*.015)))
 s.peak=max(s.peak,psi or 0)
 local prime=s.run<3 and (psi or 0)>0 and clip(1-(psi or 0)/(want*.85)) or 0
 local p=shadetree_pulse806 and shadetree_pulse806.profile(d) or {}
 local y=shadetree_health and shadetree_health.symptoms and shadetree_health.symptoms(d) or {}
 local chill=clip((40-oilC)/35)
 s.cues={
  catch=first or nil,fire=fire,
  prime=prime,
  light=(psi or 0)<6,
  cold=s.run<90 and rpm<1400 and chill or 0,
  vapor=(d.bottom and (d.bottom.coolant or 0)>0) and clip((30-coolC)/25)*clip(1-s.run/60) or 0,
  exhaust=clip(max(p.leak or 0,chuff096(d))),
  raw=raw096(d),
  drip=clip(y.drip or 0),blue=y.blue,white=y.white,black=y.black,steam=y.steam,tick=y.tick,
  rough=clip(max(p.misfire or 0,y.rough or 0)),wide=(tonumber(throttle) or 0)>.6,
  heard=heard099.d==d and heard099 or {},
 }
 if shadetree_spark and shadetree_spark.sound then
  local function sound(key)
   if not (Engine and Engine.Audio and core_camera and scenetree) then return end
   local car=scenetree.findObjectById(id)
   if not car then return end
   local r=(car:getPosition()-core_camera.getPosition()):length()
   if r<22 then pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..key..".wav",{volume=clip((22-r)/10)/(1+.036*r*r)}) end
  end
  if first then sound("155catch");s.tap=0;s.tick=0;s.drop=0 end
  if prime>.15 and s.run>=s.tap then sound("155lift");s.tap=s.run+.32 end
  if s.cues.exhaust>.1 and s.run>=s.tick then sound("155tick");s.tick=s.run+.37 end
  if max(s.cues.drip,s.cues.raw)>.05 and s.run>=s.drop then sound("155drip");s.drop=s.run+3 end
  -- Leaks land on hot iron. Faint first, stronger as the leak grows.
  local weep=shadetree_health and shadetree_health.leaks096 and shadetree_health.leaks096(d) or {}
  local wet=max(weep.water or 0,(d.bottom and d.bottom.coolant or 0)>0 and (y.white or 0) or 0)
  M.smells(id,d,s,{sweet=coolC>75 and wet or 0,burnt=oilC>75 and weep.oilAt~="pan" and weep.oil or 0,hot=clip(((coolF or 190)-222)/16)})
  -- Smell reaches the driver as well as someone leaning over the engine.
  if s.cues.raw>.2 and s.run>=(s.smell or 4) and core_camera and scenetree then
   local car=scenetree.findObjectById(id)
   if car and nose(id,car) then
    require("stgSay193").say("Strong smell of raw gas",4,"shadetreeSmell")
    s.smell=s.run+240
   end
  end
 end
 return s.cues
end
function M.cues() return s.cues end
-- 0.99: the notebook writes a symptom down once the player has been around it
-- for a few seconds, and drops it after three minutes of running without it.
-- Words only, in the player's terms. Nothing here says what causes them.
local felt099={
 {"dead","Nothing happens at the key",crank=true},
 {"slow","Turns over slowly",crank=true},
 {"nogas","Turns over, no fire, no smell of gas",crank=true},
 {"nofire","Turns over, no fire, coughs back now and then",crank=true},
 {"uneven","The starter speeds up and slows down",crank=true},
 {"light","Oil light stays on"},{"flat","Falls flat when you hold it wide open",hard=true},
 {"ping","Metallic rattle when you give it gas",hard=true},{"knock","Deep knock that follows the engine speed"},
 {"slap","Hollow slapping while it is cold"},{"rough","Runs rough, uneven beat"},{"tick","Ticks in time with the engine"},
 {"puff","Sharp puffing that speeds up with the engine"},
 {"blue","Blue smoke"},{"white","White smoke once it is warm"},{"black","Black smoke"},
 {"steam","Steam under the hood"},{"raw","Smells of raw gas"},{"drip","Something drips underneath"},
 -- Noticed on the road. Kept apart so 0.99 still accepts the save.
 {"sweet","Sweet smell once it is warm",road=true},{"burnt","Smells of burnt oil",road=true},{"hot","Hot smell from under the hood",road=true},
 {"brakeHot","Hot brake smell",road=true},{"clutchBurn","Burnt smell as the clutch takes up",road=true},
 {"padSqueal","Squeal when you brake",road=true},{"brakePulse","The brake pedal pulses",road=true},{"pedalSoft","The brake pedal sinks",road=true},
 {"brakeClunk","A clunk when you brake",road=true},{"steerClunk","A clunk when you steer",road=true},{"bumpClunk","A clunk over bumps",road=true},
 {"driveClunk","A clunk as the power comes on and off",road=true},{"shaftWarn","Vibration through the floor under power",road=true},
 {"hubNoise","A growl that rises with road speed",road=true},{"wheelPulse","A rhythmic knock that follows the car's speed",road=true},
 {"axleWhine","A whine from the back axle",road=true},{"autoWorn","The engine flares before the car pulls",road=true},
 {"atfHot","Hot oil smell from under the floor",road=true}
}
local words099,wordsRoad={},{};for _,x in ipairs(felt099) do (x.road and wordsRoad or words099)[x[1]]=x end
-- Unknown names from a later version are ignored, never a broken save.
function M.validRoad(t)
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,n in pairs(t) do if type(k)~="string" or #k>24 or type(n)~="number" or not (n>=0 and n<=400) then return false end end
 return true
end
local freshRoad
-- Something the chassis just did that the driver could feel, hear or smell.
function M.road(d,k)
 if not wordsRoad[k] or type(d)~="table" or not d.health then return end
 local t=d.health.road0991
 if not M.validRoad(t) or not t then t={} end
 if t[k]==nil then freshRoad=d end
 t[k]=0;d.health.road0991=t
end
local held099={}
function M.valid099(t)
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,n in pairs(t) do if not words099[k] or type(n)~="number" or not (n>=0 and n<=400) then return false end end
 return true
end
local function sensed(c,rpm)
 local f=c.fire
 if f and f.cranking then
  return {dead=f.weak>.96,slow=f.weak>.25 and f.weak<=.96,nogas=f.weak<=.25 and (f.dry or f.noFuel) and true,
   nofire=f.weak<=.25 and not f.dry and not f.noFuel and f.blocked and true,uneven=f.weak<=.25 and f.uneven>.22}
 end
 if rpm<450 or c.rough==nil then return {} end
 local warm=(c.vapor or 0)==0
 return {light=c.light and (c.prime or 0)==0,flat=c.heard.flat,ping=c.heard.ping,knock=c.heard.knock,slap=c.heard.slap,
  rough=c.rough>.3,tick=c.heard.tick or f and f.ticks>0 or (c.tick or 0)>.3,
  puff=c.exhaust>.3,blue=(c.blue or 0)>.3,white=warm and (c.white or 0)>.3,black=(c.black or 0)>.3,
  steam=(c.steam or 0)>.3,raw=(c.raw or 0)>.2,drip=c.drip>.3}
end
function M.age099(d,s,rpm,dt)
 local c=s.cues
 if s.d~=d or not c or not d.health then return end
 if held099.d~=d then held099={d=d,t={}} end
 local now=sensed(c,rpm)
 local list=d.health.felt099
 if not M.valid099(list) then list=nil end
 local running=c.rough~=nil and rpm>=450
 local changed=freshRoad==d
 if changed then freshRoad=nil end
 local road=d.health.road0991
 if running and M.validRoad(road) and road then
  for k,n in pairs(road) do
   -- Road noises come and go with the road, so they stay noted for longer.
   n=n+dt*.25
   if n>180 then n=nil;changed=true end
   road[k]=n
  end
 end
 for _,x in ipairs(felt099) do
  local k=x[1]
  if x.road then
  elseif now[k] then
   held099.t[k]=math.min(9,(held099.t[k] or 0)+dt)
   if held099.t[k]>=(x.crank and .6 or x.hard and 1.2 or 3) then list=list or {};changed=changed or list[k]==nil;list[k]=0 end
  else
   held099.t[k]=math.max(0,(held099.t[k] or 0)-dt*.5)
   -- A no-start is over once it runs. A full-throttle symptom only ages
   -- under full throttle.
   if list and list[k] and running and (not x.hard or c.wide) then
    list[k]=list[k]+dt*(x.crank and 18 or x.hard and 6 or 1)
    if list[k]>180 then list[k]=nil;changed=true end
   end
  end
 end
 if running and not list then list={};changed=true end
 d.health.felt099=list
 return changed
end
function M.felt099(d)
 local t=type(d.health)=="table" and d.health.felt099
 if not M.valid099(t) then return end
 local road=type(d.health)=="table" and d.health.road0991
 if not M.validRoad(road or nil) then road=nil end
 local age={}
 for k,n in pairs(t or {}) do age[k]=n end
 for k,n in pairs(road or {}) do if wordsRoad[k] then age[k]=n end end
 t=age
 local out={}
 for _,x in ipairs(felt099) do if t[x[1]] then out[#out+1]=x end end
 table.sort(out,function(a,b) if t[a[1]]~=t[b[1]] then return t[a[1]]<t[b[1]] end return a[2]<b[2] end)
 local s={}
 for i=1,math.min(4,#out) do s[i]=out[i][2].."." end
 return s[1] and table.concat(s,"  ")
end
-- Plain words for the tablet or HUD: what you would hear, see or smell, never
-- the cause. Order: real faults before normal feel.
function M.key096(d)
 local y=d and d.systems
 if not y then return "Nothing happens at the key." end
 if y.fitted.battery==0 or not y.links.positive or not y.links.ground or y.charge<2 then return "Nothing happens at the key. No lights." end
 if y.links.starterCable and (y.charge<12 or shadetree_systems.cable120 and shadetree_systems.cable120.quality(y)<.1) then return "The relay clicks. The engine does not turn." end
 return "The lights come on. The starter does nothing."
end
-- A start the engine cannot attempt. The bench keeps the exact reason.
function M.refused096(d,why)
 why=why or ""
 if why=="No battery power" or why=="Starter cable disconnected" then return M.key096(d) end
 if why:find("^Starter cannot engage") then return "The starter spins. The engine does not turn." end
 if why:find("^Flywheel") or why:find("^Flexplate") then return "The starter grinds and clatters." end
 if why:find("seized") then return "The starter clunks. The engine will not turn." end
 return "Not together enough to crank. Look for what is loose or missing."
end
-- With the key in the seat there is no test panel. A smell comes up once a try.
local smelled
function M.smell194(c)
 local f=c and c.fire
 if not f or not f.cranking then smelled=nil;return end
 local blower=shadetree_performance and shadetree_performance.blower186
 if smelled or not f.noFuel or f.dry or not blower or not blower.spill(c.d) then return end
 smelled=true
 return "Smells like fuel"
end
function M.note(c)
 if not c then return nil end
 local f=c.fire
 if f and f.cranking then
  if f.weak>.96 then return M.key096(c.d) end
  if f.weak>.25 then return "The engine turns over slowly." end
  if f.dry then return "Turns over, no fire. No smell of gas." end
  local blower=shadetree_performance and shadetree_performance.blower186
  if f.noFuel and blower and blower.spill(c.d) then return "Turns over, no fire. Smells like fuel." end
  if f.noFuel then return "Turns over, no fire. No smell of gas." end
  if not f.efi and f.priming then return "Turns over, no fire yet. Keep trying in short bursts." end
  if f.uneven>.22 then return "Uneven crank. The starter speeds up and slows down." end
  if f.blocked then return "Turns over, no fire. It coughs back now and then." end
  if f.psi<3 then return "Turns over. No oil pressure on the gauge yet." end
  return "Oil pressure rising."
 end
 if c.rough==nil then return nil end
 if c.light and (c.prime or 0)==0 then
  return "The oil light stays on."
 elseif f and f.ticks>0 then return "A light tick keeps time with the engine."
 elseif c.rough>.3 then return "Runs rough, with an uneven beat."
 elseif c.exhaust>.3 then return "A sharp puffing tick speeds up with the engine."
 elseif c.drip>.3 then return "Something is dripping under the engine."
 elseif (c.prime or 0)>.1 then return "Lifters clatter until the oil pressure comes up."
 elseif (c.cold or 0)>.2 then return "Cold idle. It settles as the oil warms."
 end
end
return M
