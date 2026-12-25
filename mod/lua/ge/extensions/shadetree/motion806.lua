-- Presentation state is owned by the live vehicle. Never rotate a saved build on disk.
-- 0.38: the block rides on rubber mounts. Idle drag, throttle, the live rpm
-- slope and each cylinder's power stroke drive one damped roll. Belt flutter,
-- a loose air cleaner lid and header knock follow that same motion.
local M={}
local abs,sin,cos,pi,exp,min,max=math.abs,math.sin,math.cos,math.pi,math.exp,math.min,math.max
local beat=extensions and require("stgBeat380") or dofile("mod/lua/common/stgBeat380.lua")
local function clip(x) return min(1,max(0,x)) end
local function rot(a)return quatFromEuler(0,a,0)end
local function belt(r)
 local x,z=-.226,.233
 local theta=math.acos((r-.032)/math.sqrt(x*x+z*z))
 local phi=math.atan2(z,x)
 local path={length=0}
 local function add(x,z)
  local f=path[#path]
  if f then path.length=path.length+math.sqrt((x-f.x)^2+(z-f.z)^2) end
  path[#path+1]={x=x,z=z,d=path.length}
 end
 for _,p in ipairs({{0,0,r,phi+theta,phi+2*pi-theta},{x,z,.032,phi-theta,phi+theta}}) do
  for i=0,20 do
   local a=p[4]+(p[5]-p[4])*i/20
   add(p[1]+p[3]*cos(a),p[2]+p[3]*sin(a))
  end
 end
 add(path[1].x,path[1].z)
 return path
end
local drive091=extensions and require("stgDrives091") or dofile("mod/lua/common/stgDrives091.lua")
local paths={belt(.061),belt(.052)}
-- Roll about the mount elastic axis, below the crank. Rubber natural frequency and damping.
local axis,crank=-.44,-.379
local w,zeta,limit=2*pi*8.5,.32,.035
local files={miss="stg_skip",lid="stg_metal",header="stg_metal"}
-- Clock of the last audible misfire pop, for cues outside the workshop frame.
local voiced
function M.onClientEndMission() voiced=nil end
M.onExtensionUnloaded=M.onClientEndMission
local fresh={rpm=0,phase=0,elapsed=0,slide=0,fan=0,throttle=0,crank=0,roll=0,rate=0,torque=0,slope=0,
 flutter=0,shake=0,belt380=0,lift380=0,tilt380=0}
local function sound(S,h,key,volume,pitch,gap)
 if (h.next380[key] or 0)>h.elapsed then return end
 h.next380[key]=h.elapsed+gap
 h.heard380[key]=(h.heard380[key] or 0)+1
 if key=="miss" then h.voiced380=h.elapsed end
 if not (Engine and Engine.Audio and Engine.Audio.playOnce and core_camera) then return end
 local dist=(S.mount-core_camera.getPosition()):length()
 if dist>=28 then return end
 local g=volume*clip((28-dist)/11)/(1+.029*dist*dist)
 if g<.004 then return end
 if key=="miss" then voiced=os.clock() end
 pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/"..files[key]..".wav",
  {volume=min(.27,g),pitch=min(1.86,max(.6,pitch))})
end
function M.step(S,q,dt,live)
 S.angle806=nil
 if S.live062 then live=S.live062.packet
 elseif S.data.service.stage~="vehicle" or not S.centre or S.transfer or S.truck700 then S.run806=nil;S.rest806=nil;return q end
 local d=S.data
 local h=S.run806 or {}
 for k,v in pairs(fresh) do if h[k]==nil then h[k]=v end end
 h.next380,h.heard380=h.next380 or {},h.heard380 or {}
 S.run806=h
 -- Radiator, battery and body hardware stay on the unrocked frame.
 S.rest806={mount=S.mount,q=q}
 if live~=h.packet then
  local gap=h.stale
  h.packet=live;h.stale=0
  h.profile=shadetree_pulse806 and shadetree_pulse806.profile(d) or {}
  local c=shadetree_start155 and shadetree_start155.cues()
  h.uneven=shadetree_health and shadetree_health.shake096 and live and shadetree_health.shake096(d,live.rpm or 0) or 0
  h.cyl=beat.cylinders(d,h.profile.lope,c and c.cold or 0)
  h.loose=beat.loose(d)
  -- Slope between packets, held until the next one.
  local now=live and live.id==d.serial and math.max(0,live.rpm or 0) or 0
  h.slope=h.last and gap and (now-h.last)/math.max(.06,gap) or 0
  h.last=now
  h.charge=live and tonumber(live.charge)
 end
 dt=math.min(.12,math.max(0,dt or 0))
 h.stale=(h.stale or 0)+dt
 local rpm=live and live.id==d.serial and h.stale<.55 and math.max(0,live.rpm or 0) or 0
 -- A stopping engine still reports its fall. Lost or foreign packets carry nothing.
 if not (live and live.id==d.serial and h.stale<.55) then h.slope,h.last=0,nil end
 local throttle=rpm>0 and live and live.throttle806 or 0
 h.throttle=h.throttle+(throttle-h.throttle)*(1-exp(-23*dt))
 local old=h.rpm
 -- The block rocks on its mounts as it catches, then settles.
 if old<1 and rpm>=450 then h.catch=1 end
 h.catch=(h.catch or 0)*exp(-2.4*dt)
 h.rpm=old+(rpm-old)*(1-exp(-21*dt))
 if h.rpm<1 and rpm==0 then h.rpm=0 end
 local a=d.aux and d.aux.fitted or {}
 h.radius=a.pulley==2 and .052 or .061
 h.drive=d.top.belt and d.top.balancer and a.pulley~=0
 local belted=h.drive and a.alt~=0 and (not d.aux or d.aux.belt230~=false)
 local da=(old+h.rpm)*pi*dt/60
 h.phase=(h.phase+da)%(4*pi)
 h.elapsed=h.elapsed+dt
 if h.drive then
  local o,i=drive091.project(d)
  local outer,inner=drive091.ratios(o,i,h.rpm,clip((100-(h.charge or 100))/50+h.throttle*.5),h.elapsed)
  h.ratio091=(h.ratio091 or 1)+(inner-(h.ratio091 or 1))*(1-math.exp(-dt*14))
  h.fan=(h.fan+da*h.ratio091*(a.fan==2 and .69 or 1))%(2*pi)
  if belted then
   h.rotor=((h.rotor or 0)+da*outer*h.radius/.032)%(2*pi)
   h.slide=(h.slide-da*outer*h.radius)%paths[a.pulley==2 and 2 or 1].length
  end
 end
 -- Torque reaction as the roll the mounts would hold. Smoothed so packet steps never ring them.
 local target=.0032*clip((h.rpm-350)/250)+.017*h.throttle*(1-.45*clip((h.rpm-4200)/2400))
  +max(-.012,min(.012,h.slope*1.5e-6))+.006*h.catch
 if S.live062 and rpm>450 then
  -- Narrow caster frame lets a rough idle rock the block, with less
  -- reaction as firing frequency climbs. Keep the radiator and panel still.
  local rough=S.live062.profile and S.live062.profile.misfire or 0
  target=target+clip((1900-rpm)/1200)*(.0017+.008*clip(rough))*sin(h.phase*1.5)
 end
 h.torque=h.torque+(target-h.torque)*(1-exp(-18*dt))
 -- Power strokes at their real crank angles. Above 2600 rpm the half order is past the mounts.
 local misses=h.cyl and h.rpm>=450 and clip((2600-h.rpm)/1200) or 0
 local n=math.max(1,math.ceil(dt*240))
 local step,hs=math.deg(da)/n,dt/n
 local T=(d.bottom and d.bottom.angle or 0)+h.crank
 local kick=0
 local function hit(_,x) if x>kick then kick=x end end
 for _=1,n do
  local u=h.torque
  if misses>0 then
   beat.events(h.cyl,T,T+step,hit)
   u=u-.006*misses*beat.deficit(h.cyl,T+step)
  end
  h.rate=h.rate+(w*w*(u-h.roll)-2*zeta*w*h.rate)*hs
  local roll=h.roll+h.rate*hs
  -- The snubbers stop the block outright.
  if abs(roll)>limit then h.rate=0 end
  h.roll=max(-limit,min(limit,roll))
  T=T+step
 end
 h.crank=(h.crank+step*n)%(720*4096)
 kick=kick*misses
 -- Envelopes for the belt and loose hardware, kicked by the same events.
 h.flutter=h.flutter*exp(-7*dt)
 h.shake=h.shake*exp(-9*dt)
 local charging=belted and h.charge and .2*clip((96-h.charge)/50) or 0
 h.flutter=max(h.flutter,kick,clip(abs(h.slope)/6000),charging)
 h.shake=max(h.shake,kick,clip((abs(h.rate)-.08)/.5))
 local running=h.rpm>0
 h.belt380=belted and running and .0045*h.flutter*sin(2*pi*13.5*h.elapsed) or 0
 local lid=h.loose and h.loose.lid or 0
 -- Below a twentieth of the gap the lid stays seated.
 h.lift380=lid>0 and running and h.shake>.05 and h.loose.gap*h.shake*abs(sin(2*pi*17*h.elapsed)) or 0
 h.tilt380=6*h.lift380*(sin(2*pi*11*h.elapsed)>0 and 1 or -1)
 if kick>.35 and h.rpm<1800 then sound(S,h,"miss",.05+.13*kick,.8+h.rpm/3600,.12) end
 if lid>0 and running and h.shake>.3 then sound(S,h,"lid",.03+.08*lid*h.shake,1.75+.1*h.shake,.09) end
 local e=d.top.exhaust
 if abs(h.roll)>.026 and type(e)=="table" and (e[1] or e[2]) and (h.roll>0)~=(h.rate>0) then sound(S,h,"header",.09,.62,.45) end
 if not running then
  if abs(h.roll)<1e-5 and abs(h.rate)<1e-4 and abs(h.torque)<1e-5 then
   h.roll,h.rate,h.torque,h.flutter,h.shake=0,0,0,0,0
   return q
  end
 else
  S.angle806=((d.bottom and d.bottom.angle or 0)+math.deg(h.phase))%720
 end
 -- An unbalanced crank blurs the whole block, faster than the mounts can follow.
 local tremor=running and (h.uneven or 0)>0 and .006*h.uneven*sin(2*pi*21*h.elapsed) or 0
 h.tremor=tremor
 local r=rot(h.roll+tremor)*q
 S.mount=S.mount+q*vec3(0,0,axis)-r*vec3(0,0,axis)
 return r
end
-- Unrocked frame for parts bolted to the car rather than the engine.
function M.rest(S,q)
 local r=S.rest806
 if r then return r.mount,r.q end
 return S.mount,q
end
-- Belt and drive marks flutter together about the crank centre.
function M.belt(S,q)
 local h=S.run806
 local a=h and h.belt380 or 0
 if a==0 then return S.mount,q end
 local r=rot(a)*q
 return S.mount+q*vec3(0,0,crank)-r*vec3(0,0,crank),r
end
-- A backed-off wing nut lets the lid hop within the gap under the nut.
function M.rattle(S,k,p,r)
 local h=S.run806
 if k~="lid" or not h or (h.lift380 or 0)<=0 then return p,r end
 return p+r*vec3(0,0,h.lift380),quatFromEuler(h.tilt380,0,0)*r
end
-- True just after a crank-timed misfire pop, so other cues can step aside.
-- Without S, only a pop that was actually played counts.
function M.voiced380(S)
 if not S then return voiced~=nil and os.clock()-voiced<.6 end
 local h=S.run806
 return h and h.voiced380 and h.elapsed-h.voiced380<.6 or false
end
function M.spin(S,k,q)
 local h=S.run806
 if h and (k=="fan" or k=="pulley") then return rot(k=="fan" and h.fan or h.phase)*q end
 return q
end
function M.details(S,spawn,move,q)
 local h=S.run806
 if not h and not S.objects.stamp806 then return end
 local d=S.data
 local a=d.aux and d.aux.fitted or {}
 local at=S.mount
 local hidden=S.bench-vec3(0,0,25)
 local function part(key,model,p,r)
  if not S.objects[key] then spawn(key,model) end
  move(key,p or hidden,r or q)
 end
 local active=h and h.drive and a.alt~=0 and (not d.aux or d.aux.belt230~=false)
 local path=paths[a.pulley==2 and 2 or 1]
 local bat,bq=M.belt(S,q)
 for i=1,3 do
  local p,r
  if active then
   local dist=(h.slide+path.length*(i-1)/3)%path.length
   for j=2,#path do
    local u,v=path[j-1],path[j]
    if v.d>=dist then
     local t=(dist-u.d)/(v.d-u.d)
     p=bat+bq*vec3(u.x+(v.x-u.x)*t,.434,-.379+u.z+(v.z-u.z)*t)
     r=rot(-math.atan2(v.z-u.z,v.x-u.x))*bq
     break
    end
   end
  end
  part(i==1 and "stamp806" or "stamp806_"..i,"belt806",p,r)
 end
 part("rotor806","rotor806",h and a.alt~=0 and at+q*vec3(-.226,.452,-.146),active and rot(h.rotor or 0)*q or q)
 part("lever806","lever806",h and d.links.throttle and shadetree_assembly.installed(d) and at+q*vec3(.166,0,.047),h and quatFromEuler(-1.22*h.throttle,0,0)*q or q)
end
return M
