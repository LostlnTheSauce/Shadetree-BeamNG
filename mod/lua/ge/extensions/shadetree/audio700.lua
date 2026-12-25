-- Short transients complement native BeamNG combustion and blower audio.
-- 8 Hz vehicle packets gate playback, and the garage uses camera distance.
local M={}
local min,max=math.min,math.max
local gain={ratchet=.18,beep=.085,rocker=.21,probe=.28,vacuum=.11,flange=.14,
 labour=.13,skip270=.13,crank=.13,cold=.16,lope=.089,short=.071,long=.068,flutter=.14,compressor=.11,wash=.18,rain=.12}
function M.play(key,volume,pitch)
 if not gain[key] or not Engine or not Engine.Audio or not Engine.Audio.playOnce then return false end
 return pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5rel700"..key..".wav",
  {volume=max(0,min(.5,volume or gain[key])),pitch=max(.61,min(1.75,pitch or 1))})
end
function M.probe(tool,msg)
 if tool=="scope" then
  if msg:find("knock") then return M.play("probe",.38,.79) end
  if msg:find("tick") or msg:find("rattle") or msg:find("clatter") then return M.play("rocker",.31,1.11) end
  return M.play("probe",.098,1.2)
 end
 if tool=="infrared" or tool=="meter" then return M.play("beep",nil,tool=="meter" and .86 or 1.08) end
 if shadetree_systems then return shadetree_systems.sound("hose",.15) end
end
local ear={}
local function distance(id)
 if not (scenetree and scenetree.findObjectById and core_camera and core_camera.getPosition) then return 0 end
 local obj=scenetree.findObjectById(id)
 if not obj then return 100 end
 return (obj:getPosition()-core_camera.getPosition()):length()
end
-- Drive belt slip, called with each 8 Hz packet by whoever simulates the belt.
-- slip runs 0 to 1. Light slip chirps now and then, heavy slip nearly holds a squeal.
-- p is an optional world position for an engine out of its car.
local strap={}
function M.belt(id,rpm,slip,p)
 if not id then return end
 slip=max(0,min(1,tonumber(slip) or 0))
 if slip<.08 or not rpm or rpm<=30 then strap[id]=nil;return end
 strap[id]=(strap[id] or 0)-1
 if strap[id]>0 then return end
 local dist=p and core_camera and core_camera.getPosition and (p-core_camera.getPosition()):length() or distance(id)
 if dist>28 then return end
 strap[id]=math.ceil(10-7*slip)
 local near=1/(1+.029*dist*dist)
 if not (shadetree_systems and shadetree_systems.sound("beltSlip091",(.12+.37*slip)*near,1.37+.32*min(1,rpm/3000))) then return end
 local key=slip<.5 and "chirp" or "squeal"
 if shadetree_radio900 then shadetree_radio900.heard(key,near) end
 return key
end
function M.motor(id,d,rpm,psi,oilF,coolF,tune,voice806)
 if rpm>30 and shadetree_radio900 and distance(id)<12 then shadetree_radio900.running() end
 if ear.id~=id or ear.d~=d then ear={id=id,d=d,rpm=rpm,delay=0,ticks=0} end
 local last=ear.rpm
 ear.rpm=rpm
 ear.ticks=ear.ticks+1
 ear.delay=ear.delay-1
 if rpm<=30 then ear.delay=0;ear.ticks=0;return end
 local fire=shadetree_firstfire270 and shadetree_firstfire270.reading(d)
 local starting=last<450 and rpm>=450
 if not starting and ear.delay>0 then return end
 local function cue(k,ticks,pitch,level)
  ear.delay=ticks
  local dist=distance(id)
  if dist>34 then return end
  local near=1/(1+.014*dist*dist)
  if M.play(k,(level or gain[k])*near,pitch) and shadetree_radio900 then shadetree_radio900.heard(k,near) end
  return k
 end
 if fire and fire.cranking and rpm>=40 then
  local pitch=max(.64,min(1.44,.79+.0012*rpm-.19*fire.weak))
  if fire.weak>.12 then return cue("labour",math.ceil(3.8/pitch),pitch,.132) end
  if fire.uneven>.18 then return cue("skip270",math.ceil(3.15/pitch),pitch,.14) end
 end
 if rpm<450 then
  if last<450 and rpm>=75 then
   local charge=d.systems and d.systems.charge or 100
   local strength=max(0,min(1,charge/45))
   return cue("crank",6,rpm/230*(.79+.21*strength),.09+.04*strength)
  end
  return
 end
 if starting and (oilF or 190)<130 then return cue("cold",6,.94) end
 if not voice806 and shadetree_instruments700 then
  for i=1,8 do
   if shadetree_instruments700.loose(d,i) then
    local pitch=max(.72,min(1.68,rpm/780))
    return cue("rocker",math.ceil(4.8/pitch),pitch)
   end
  end
 end
 if not voice806 and d.links and not d.links.vacuum and rpm<2100 then return cue("vacuum",9,1.03) end
 local t=d.top or {}
 local a=d.aux and d.aux.fitted
 local header=a and max(a.left,a.right) or 1
 if t.exhaust and not (t.exhaust[1] and t.exhaust[2]) or a and a.left~=a.right then
  return cue("flange",5,rpm/1450)
 end
 local perf=shadetree_performance and d.performance and shadetree_performance.status(d)
 if perf and perf.float>.14 or tune and tune.floatRPM and rpm>tune.floatRPM+130 then return cue("flutter",5,1.08) end
 if header>1 and rpm>1570 and math.abs(rpm-last)>115 then
  return cue(header==3 and "long" or "short",5,rpm/2900)
 end
 local overlap=tune and tune.overlap or 0
 if not voice806 and overlap>=34 and rpm<1300 and ear.ticks%14==0 then
  return cue("lope",10,rpm/780,min(.117,.056+(overlap-34)*.0018))
 end
end
local function rain()
 if not scenetree or not scenetree.findClassObjects then return false end
 for _,name in ipairs(scenetree.findClassObjects("Precipitation") or {}) do
  local obj=scenetree.findObject(name)
  if obj and not obj.hidden and (tonumber(obj.numDrops) or 0)>0 then return true end
 end
 return false
end
local motorWait,rainWait=44,2
function M.garage(centre,rot,dt)
 if not dt or dt<=0 or not centre or not core_camera or not core_camera.getPosition then return end
 motorWait=motorWait-dt;rainWait=rainWait-dt
 if motorWait>0 and rainWait>0 then return end
 local dist=(centre-core_camera.getPosition()):length()
 if motorWait<=0 then
  motorWait=93
  if dist<8 then M.play("compressor",.105/(1+.14*dist)) end
 end
 if rainWait<=0 then
  rainWait=2.2
  if dist<9 then
   local ok,wet=pcall(rain)
   if ok and wet then M.play("rain",.116/(1+.085*dist)) end
  end
 end
end
return M
