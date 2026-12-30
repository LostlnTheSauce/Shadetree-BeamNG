-- The rolling run cradle supplies its own coolant, electrical system and fuel.
-- Only ownership and connected hoses belong to the career. A loaded save is
-- always stopped. In particular, no synthetic packet can enter vehicle Lua.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local M={price=425}
local min,max,abs,sin,fmt=math.min,math.max,math.abs,math.sin,string.format
local function limit(x) return min(1,max(0,x)) end
local labels={power="Battery leads",water="Radiator hoses",feed="Fuel line"}
local order={"power","water","feed"}
local spots={
 panel={.459,.546,-.011,.181},
 power={-.41,.16,-.725,.122},
 water={0,.592,-.686,.138},
 feed={.421,.078,-.711,.118}
}
M.spots=spots
local function kit(d) return d.business and d.business.run062 end
function M.owned(d)
 return d and (not d.business or not d.business.economy or kit(d)~=nil)
end
function M.valid(b)
 local h=b.run062
 if h==nil then return true end
 if type(h)~="table" or h.owned~=true then return false end
 if h.serial~=nil and (type(h.serial)~="number" or h.serial%1~=0 or h.serial<0 or h.serial>2147483647) then return false end
 for k,v in pairs(h) do
  if k~="owned" and k~="serial" and (not labels[k] or v~=true or h.serial==nil) then return false end
 end
 return true
end
function M.buy(d,save)
 local b=d.business
 if M.owned(d) then return false,"Run stand already fitted" end
 if b.cash<M.price then return false,"Need $"..(M.price-b.cash).." more" end
 local cash,ledger=b.cash,b.journal
 b.cash=cash-M.price
 b.run062={owned=true}
 b.journal={{name="Engine run stand",spec=os.date("%b %d   %H:%M").."    /    -"..M.price.." USD",tip="Shop equipment   /   $"..b.cash.." on account"}}
 for i=1,min(39,#ledger) do b.journal[i+1]=ledger[i] end
 local ok,stored=pcall(save,d)
 if not ok or not stored then b.run062,b.cash,b.journal=nil,cash,ledger;return false,"Could not save. No charge." end
 return true,"Blue stand upgraded. Connect the battery, radiator and fuel cell below the engine."
end
local function atStand(S)
 return S and S.centre and S.transfer and S.transfer.stage=="stand" and S.data and S.data.service and
  S.data.service.stage=="stand" and not S.truck700 and not S.hoist140 and M.owned(S.data)
end
local function current(S)
 local d=S.data
 local h=kit(d) or S.sandbox062
 if h and h.serial==(d.serial or 0) then return h end
 return {owned=true,serial=d.serial or 0}
end
function M.connected(S)
 if not atStand(S) then return false end
 local h=current(S)
 return h.power or h.water or h.feed or false
end
function M.need(S)
 local h=current(S)
 for _,key in ipairs(order) do if not h[key] then return key end end
end
function M.target(S,eye,f)
 if not atStand(S) or not S.base062 or S.tripod070 or S.coach or S.orbit or S.measure or S.under and shadetree_direct1000.tied192(S) or S.spray or S.grip10 or S.hand or S.carry
   or S.hold or S.tools or S.computer or S.bench900 or S.supplies or S.crank060
   or S.fluids1000 and S.fluids1000.held or S.maintenance then return end
 -- Clip rays against the approximate block so the underside controls
 -- cannot steal a wrench turn through the cylinder bank.
 local m=S.base062
 local c=m+S.rot*vec3(0,0,-.24)-eye
 local depth=c:dot(f)
 local wall=depth>0 and (c-f*depth):length()<.3 and depth or 2.15
 local best,dist
 for key,a in pairs(spots) do
  local v=m+S.rot*vec3(a[1],a[2],a[3])-eye
  local t=v:dot(f)
  if t>.05 and t<min(wall,2.15) and (not S.diagnosis or key=="panel") then
   local miss=(v-f*t):length()/a[4]
   if miss<1 and (not dist or miss<dist) then best,dist=key,miss end
  end
 end
 return best
end
-- The large panel remains forgiving, but pressing an explicitly labelled
-- button can never do the opposite of its legend.
local function button(S)
 if not core_camera or not S.base062 then return end
 local e,f=core_camera.getPosition(),core_camera.getForward()
 local p=S.base062+S.rot*(vec3(.459,.50,-.035)+quatFromEuler(-.56,0,0)*vec3(0,.073,-.056))
 local r=S.rot*vec3(1,0,0)
 for _,x in ipairs({.105,.016,-.108}) do
  local v=p+r*x-e
  if (v-f*v:dot(f)):length()<(x<0 and .042 or .032) then return x==.105 and "start" or x<0 and "throttle" or "stop" end
 end
end
local cue={power="black battery",water="front radiator",feed="red fuel cell"}
function M.hint(S,k)
 local t=S.live062
 if S.data.service.index~=0 then return "RUN STAND","Return the engine upright" end
 if k~="panel" then
  return labels[k],t and "Stop at the red panel first" or current(S)[k] and "K   Disconnect" or "K   Connect to engine"
 end
 local key=button(S)
 if key=="throttle" then
  if not t then return "THROTTLE","Press the amber starter first" end
  if t.open then return "THROTTLE","Cover off   /   Idle only" end
  return "THROTTLE","Scroll   Set speed   /   K   Blip and release"
 end
 if not t and key=="stop" then return "RUN STAND","Engine off   /   Start at the amber button" end
 if t and key=="start" then return "RUN STAND","Running   /   Stop at the red button" end
 local a=M.need(S)
 if a then return "RUN STAND","Aim at the "..cue[a].." below the engine" end
 if not t then return "RUN STAND",key=="start" and "K   Start V8" or "Aim at the amber starter" end
 if not S.inspect105 then
  return "RUN STAND",key=="stop" and "K   Stop V8" or t.open and "Cover off, idle only   /   Aim at STOP" or "Scroll   Set throttle   /   Aim at STOP"
 end
 local p=t.packet
 return fmt("%d RPM  /  %.1f psi  /  %d F",p.rpm,p.psi,p.coolantTemp),
  t.open and "K   Stop   /   Cover off, idle only" or "K   Stop   /   Scroll   Set throttle"
end
local function sound(k,g,p)
 if shadetree_audio700 then shadetree_audio700.play(k,g,p) end
end
function M.stop(S,msg)
 if S.live062 then
  S.live062=nil;S.run806=nil;S.rest806=nil;S.angle806=nil
  if S.timingLight then S.timingLight,S.ignition,S.rpm=false,false,nil end
  S.wake10=true
  if msg then S.notice,S.noticeTime=msg,3 end
  sound("ratchet",.055,.9)
 end
end
local function packet(S,t,rpm,psi)
 return {stand062=true,id=S.data.serial,rpm=math.floor(rpm+.5),psi=psi,coolantTemp=math.floor(t.temp),oilTemp=math.floor(t.oil),
     fuelPsi=rpm>0 and 5.6 or 0,volts=rpm>475 and 13.8 or 12.5,throttle806=t.gas}
end
function M.use(S,key,delta,save)
 if not atStand(S) then return false,"Fit engine on the stand" end
 local d,t=S.data,S.live062
 if d.service.index~=0 then return false,"Return the engine upright" end
 if key~="panel" then
  if not labels[key] or delta~=0 then return false,"Use the fitting to connect or disconnect" end
  if t then return false,"Stop the engine first" end
  local h=current(S)
  if not h[key] then
   if key=="water" and (not d.top.pump or not shadetree_assembly.manifold(d)) then return false,"Fit the water pump and intake first" end
   if key=="power" and d.aux and d.aux.fitted.starter==0 then return false,"Fit the starter first" end
   if key=="feed" and not shadetree_assembly.installed(d) then return false,"Fit the induction system first" end
  end
  local b=d.business
  local prev=b and b.run062 or S.sandbox062
  local nextKit={owned=true,serial=h.serial}
  for _,k in ipairs(order) do nextKit[k]=h[k] end
  nextKit[key]=not h[key] or nil
  if b then b.run062=nextKit else S.sandbox062=nextKit end
  if save then
   local ok,saved=pcall(save)
   if not ok or not saved then
    if b then b.run062=prev else S.sandbox062=prev end
    return false,"Connection could not be saved"
   end
  end
  sound("ratchet",.07,1.26)
  return true,labels[key]..(nextKit[key] and " connected" or " disconnected")
 end
 local pressed=delta==0 and button(S)
 if delta==0 and not pressed and core_camera and S.base062 then
  return false,t and "Aim at the red STOP button" or "Aim at the amber starter"
 end
 if pressed=="throttle" then
  if not t then return false,"Engine off   /   Use the amber button" end
  if t.open then return false,"Replace both covers to raise RPM" end
  if not d.links.throttle then return false,"Connect the throttle linkage first" end
  t.return080=t.return080 or t.gas
  t.gas=limit(t.return080+.56)
  t.snap080=.47;t.accel=.32;t.beat=0
  return true,"Throttle blip"
 end
 if t and pressed=="start" then return false,"Already running" end
 if not t and pressed=="stop" then return false,"Already stopped" end
 if t then
  if delta==0 then M.stop(S);return true,"Run stand off" end
  if t.open then return false,"Replace both covers to raise RPM" end
  if not d.links.throttle then return false,"Connect the throttle linkage first" end
  t.gas=limit((t.return080 or t.gas)+delta*.10)
  t.return080=nil
  if delta>0 then t.accel=.32 end
  return true
 end
 if delta~=0 then return false,"Press E to start" end
 local need=M.need(S)
 if need then return false,"Connect the "..cue[need].." below the engine" end
 local why=shadetree_assembly.testFault(d,true)
 local cannotFire=why and shadetree_assembly.lowCompression142 and why==shadetree_assembly.lowCompression142(d)
 if why and not cannotFire then return false,why end
 -- A disconnected original hard line is bypassed by the stand’s own supply.
 -- The carb linkage still controls the remote throttle.
 local covers=d.service.covers
 local warm=S.warm062
 local same=warm and warm.engine==d
 t={engine=d,cannotFire=cannotFire,open=not covers[1] or not covers[2],elapsed=0,gas=0,rpm=0,accel=0,beat=0,wave=0,
   oil=same and warm.oil or 74,temp=same and warm.temp or 72}
 t.packet=packet(S,t,0,0)
 S.live062=t
 S.crank060,S.driver105,S.hold=nil,nil,nil
 S.wake10=true
 sound("crank",.12)
 return true,"Cranking"
end
local function damage(d,x,y)
 local a=d.health and d.health.damage or {}
 local w=0
 for i=x,y or x do w=max(w,a[i] or 0) end
 return limit((w-30)/70)
end
-- Short, overlapping, tapered pressure pulse samples. No persistent sound
-- object survives a menu transition or a swap back to the installed car.
local function voice(S,t)
 local rpm=t.rpm
 if t.wave>0 or rpm<450 or not (Engine and Engine.Audio and Engine.Audio.playOnce and core_camera) then return end
 local dist=(S.base062-core_camera.getPosition()):length()
 local band=rpm<1100 and 720 or rpm<2250 and 1560 or 3120
 local pitch=min(1.55,max(.69,rpm/band))
 t.wave=(band==1560 and .300 or .325)/pitch
 local gain=(.114+.057*t.gas)*(1-.14*limit(t.profile and t.profile.misfire or 0))*limit((20-dist)/12)/(1+.072*dist*dist)
 if gain>.004 then
  pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_run062_"..band..".wav",{volume=gain,pitch=pitch})
 end
end
local function response(S,t,d)
 local a=shadetree_pulse806.profile(d)
 local p=shadetree_tune and shadetree_tune.report(d) or {}
 local mix=p.idleLambda or .96
 local trim=d.tune or {}
 local bias=abs((trim.mixL or 1.5)-(trim.mixR or 1.5))*.07
 local timing=d.spark.timing or 10
 local loss=limit(1.6*abs(mix-.96)+bias+abs(10-timing)*.008)
 local rebuild=shadetree_metering900 and shadetree_metering900.rebuild065
 local faults=rebuild and rebuild.symptoms and rebuild.symptoms(d)
 local issue=not faults and rebuild and rebuild.symptom and rebuild.symptom(d)
 local function has(k) return faults and faults[k] or issue==k end
 local e=t.elapsed
 local rough=limit(a.misfire*.66+loss+a.lope*.32+(has("seep") and .2 or 0)+(has("valve") and .28 or 0))
 local idle=max(486,a.idle+23-180*loss+min(40,(timing-10)*4))
 local target=idle+rough*(57*sin(33*e)+87*sin(19*e))
 if t.gas>0 then
  target=target+(min(p.limit or 4450,4450)-idle)*t.gas
  if has("starved") then target=min(target,2350+170*sin(21*e)) end
  if has("pump") and t.accel>0 then target=max(490,min(target*.57,t.rpm-60)) end
 end
 local cool=shadetree_systems and shadetree_systems.cool550
 t.restricted=cool and cool.fault(d,"pump")
 t.rod=damage(d,25,32)
 t.wear=max(damage(d,75,76),t.rod,damage(d,77))
 t.blue,t.white={},{}
 for i=1,2 do
  local n=(i-1)*4
  t.blue[i]=max(damage(d,n+1,n+4),damage(d,n+9,n+12),damage(d,n+17,n+20))
  t.white[i]=damage(d,77+i)
 end
 t.target=max(465,target)
 t.profile=a
end
function M.tick(S,dt)
 local t=S.live062
 if not t then
  local w=S.warm062
  if w and w.engine==S.data then
   w.oil=72+(w.oil-72)*math.exp(-dt/115)
   w.temp=72+(w.temp-72)*math.exp(-dt/85)
  end
  return
 end
 local d=S.data
 if not atStand(S) or t.engine~=d or d.service.index~=0 or M.need(S) or S.computer or S.bench900 or S.supplies or S.under and shadetree_direct1000.tied192(S) or S.coach
  or S.hand or S.grip10 or S.carry or S.maintenance or S.orbit or S.measure or S.spray or S.test806
  or S.fluids1000 and S.fluids1000.held or gameplay_walk and not gameplay_walk.isWalking() then
  M.stop(S,"Stand shut down");return
 end
 dt=min(.15,max(0,dt))
 if dt==0 then return end
 t.elapsed=t.elapsed+dt;t.accel=t.accel-dt;t.beat=t.beat-dt;t.wave=t.wave-dt
 if t.return080 then
  t.snap080=t.snap080-dt
  if t.snap080<=0 then t.gas=t.return080;t.return080=nil;t.beat=0 end
 end
 if t.beat<=0 then
  t.beat=.125
  response(S,t,d)
  if t.rpm>450 and shadetree_audio806 then
   shadetree_audio806.motor(S.id,d,t.rpm,t.packet.psi,t.oil,t.temp,t.profile)
  end
 end
 if t.cannotFire and t.elapsed>=1.6 then M.stop(S,"Turns over   /   No fire");return end
 local target=t.cannotFire and (218+32*sin(24*t.elapsed)) or t.elapsed<.59 and 208 or t.target
 t.rpm=t.rpm+(target-t.rpm)*(1-math.exp(-dt*6.8))
 if t.rpm>450 then
  t.temp=t.temp+dt*((t.restricted and 335 or 181+16*t.gas)-t.temp)*(.024+.02*t.gas)
  t.oil=t.oil+dt*((184+45*t.gas)-t.oil)*(.017+.021*t.gas)
 end
 local pressure=min(69,14+t.rpm*.020)*(1-.37*limit((t.oil-75)/108))*(1-.87*t.wear)*limit(t.rpm/650)*limit((d.bottom.oil-1)/2)*engine186.supply(engine186.starve(d))
 -- Give cold oil time to prime. After that the stand cuts ignition
 -- on sustained loss of pressure, not a stopwatch.
 t.low080=t.rpm>450 and pressure<4 and (t.low080 or 0)+dt or 0
 if t.low080>2.5 then M.stop(S,"Stand shut down   /   Lost oil pressure");return end
 if t.temp>245 then M.stop(S,"Stand shut down   /   High coolant temperature");return end
 S.warm062={engine=d,temp=t.temp,oil=t.oil}
 -- New packets at 8 Hz keep the existing vehicle motion sampler fresh.
 if t.beat==.125 then
  t.packet=packet(S,t,t.rpm,pressure)
  local cool=shadetree_systems and shadetree_systems.cool550
  if pressure>=4 and t.elapsed>=2 and cool and cool.prime141 then cool.prime141(S) end
 end
 voice(S,t)
end
local function haze(m,q,t)
 if not (debugDrawer and debugDrawer.drawSphere and ColorF) or t.rpm<450 then return end
 for i,side in ipairs({-1,1}) do
  local level=max(t.white[i],t.blue[i])
  if level>.15 then
   local water=t.white[i]>=t.blue[i]
   local speed=.87+t.gas*.72
   for n=1,19 do
    local v=(n/19+t.elapsed*speed)%1
    local z=m+q*vec3(side*(.351+.125*v)+.033*sin(7*v+n),-.413-v*.61,-.464-.16*v+.48*v*v)
    local alpha=(1-v)^1.8*.097*level*(.68+.32*sin(n*5.66+t.elapsed*11))
    debugDrawer:drawSphere(z,.034+.127*v,water and ColorF(.94,.96,1,alpha) or ColorF(.36,.53,.72,alpha))
   end
  end
 end
end
function M.position(S,m,q,spawn,move)
 local on=atStand(S)
 if not on and not S.base062 then return end
 local hidden=S.centre-vec3(0,0,20)
 S.base062=on and m or nil
 local function show(id,mesh,p,r)
  if p and not S.objects[id] then spawn(id,mesh) end
  if S.objects[id] then move(id,p or hidden,r or q) end
 end
 show("rig062","rig062",on and m)
 local connections=on and current(S)
 for _,row in ipairs({{"power","power062"},{"water","water062"},{"feed","feed062"}}) do
  show(row[2],row[2],connections and connections[row[1]] and m)
 end
 local bypass=connections and connections.feed and not S.data.links.fuel
 show("union062","union062",bypass and m)
 local t=S.live062
 local p=t and t.packet
 local f=quatFromEuler(-.56,0,0)
 for i,a in ipairs({p and p.rpm/6000 or 0,p and p.psi/80 or 0,p and (p.coolantTemp-60)/200 or 0}) do
  local origin=on and m+q*(vec3(.459,.50,-.035)+f*vec3((2-i)*.111,.054,.037))
  show("dial062"..i,"needle062",origin,quatFromEuler(0,4.34*limit(a)-2.17,0)*f*q)
 end
 local knob=on and m+q*(vec3(.459,.50,-.035)+f*vec3(-.108,.073,-.056))
 show("throttle062","throttle062",knob,quatFromEuler(0,(t and t.gas or 0)*3.5-1.75,0)*f*q)
 local lamp=on and t and t.rpm>450 and m+q*(vec3(.459,.50,-.035)+f*vec3(-.046,.048,-.055))
 show("lamp080","lamp080",lamp,f*q)
 if on and t and t.white then haze(m,q,t) end
end
return M
