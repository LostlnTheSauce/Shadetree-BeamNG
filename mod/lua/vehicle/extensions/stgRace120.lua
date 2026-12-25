-- In-car launch controls (0.12.0). One Launch mode switch, one Launch button.
-- Hold the button to stage, let go to launch. Nothing here writes throttle,
-- and every hold is dropped on button up, reset, unload, set(nil), a mode
-- change, leaving the seat, ignition off, gear, speed and a timeout.
--   burnout  front brakes held at full line pressure each physics step.
--   launch   native transbrake controller (stock Barstow 4A drag) plus the
--            engine's temporary rev limiter as a two-step.
-- A native transbrake the player engaged with its own binding is never
-- released here. A limiter set by another controller is never cancelled.
local M={}
local abs,max,min=math.abs,math.max,math.min
local function finite(x,d) return type(x)=="number" and x==x and abs(x)<1e9 and x or d end
-- Seconds a hold may last before it lets go by itself.
local timeout={burnout=15,launch=20}
-- Engage only at rest. Once staged, let go above these speeds (m/s).
local creep={burnout=4,launch=1.5}
local cfg
local mode="off"
local held=false
local s={age=0}
local sent
local event=""
local function rollersBusy()
 local x=rawget(_G,"stgRollers")
 if type(x)=="table" and type(x.locked)=="function" then
  local ok,v=pcall(x.locked)
  return ok and v==true
 end
 return false
end
-- The 4A drag JBeam names "transbrake". Current BeamNG relocates it to
-- braking/transbrake. Its getState table reflects the gearbox immediately,
-- while the matching electrics signal only updates on the next GFX tick.
local function findNative()
 local ctl=rawget(_G,"controller")
 if type(ctl)~="table" then return end
 local c
 if type(ctl.getController)=="function" then
  c=ctl.getController("braking/transbrake") or ctl.getController("transbrake")
 end
 if not c and type(ctl.getControllersByType)=="function" then
  local a=ctl.getControllersByType("braking/transbrake")
  if a and #a==1 then c=a[1] end
 end
 if type(c)=="table" and type(c.setTransbrake)=="function" then return c end
end
local function nativeState(c)
 if type(c.getState)=="function" then
  local ok,t=pcall(c.getState)
  if ok and type(t)=="table" then
   local active=t[(c.name or "transbrake").."Active"]
   if type(active)=="boolean" then return active end
  end
 end
 if type(c.isTransbrakeActive)=="function" then
  local ok,v=pcall(c.isTransbrakeActive)
  if ok and type(v)=="boolean" then return v end
 end
end
local function nativeSet(c,on)
 -- setLock takes a Lua boolean. In Lua the number zero means true.
 local ok=pcall(c.setTransbrake,on,true)
 return ok and nativeState(c)==on
end
local function fronts()
 local a={}
 for _,w in pairs(wheels and wheels.wheels or {}) do
  if (w.name=="FL" or w.name=="FR") and not w.isPropulsed and not w.isBroken then a[#a+1]=w end
 end
 return #a==2 and a or nil
end
local function engine()
 local e=powertrain and powertrain.getDevice and powertrain.getDevice("mainEngine")
 if e and type(e.setTempRevLimiter)=="function" then return e end
end
local function limiterOn(av)
 local e=engine()
 if not e then return false end
 local now=finite(e.tempRevLimiterAV,nil)
 if e.isTempRevLimiterActive and now then
  -- Ours, or the same limit already held by stgChassis (left for it to clear).
  -- Any other controller's launch strategy stays in charge.
  if abs(now-av)<1 then s.engine=e;return true end
  return false
 end
 if pcall(e.setTempRevLimiter,e,av,av*.015) then s.engine=e;e.stgRace120=av;return true end
 return false
end
local function limiterOff()
 local e=s.engine
 s.engine=nil
 if not e then return end
 local av=e.stgRace120
 e.stgRace120=nil
 local now=finite(e.tempRevLimiterAV,nil)
 if av and type(e.resetTempRevLimiter)=="function" and (not now or abs(now-av)<1) then pcall(e.resetTempRevLimiter,e) end
end
local function status()
 return {mode=mode,held=held,staged=s.staged==true,lock=s.lock~=nil,brake=s.brake~=nil,limit=s.engine~=nil,
  native=findNative()~=nil,event=event}
end
local function report(force)
 local x=status()
 local key=string.format("%s%s%s%s%s%s%s",x.mode,tostring(x.held),tostring(x.lock),tostring(x.brake),tostring(x.limit),tostring(x.native),x.event)
 if key==sent and not force then return end
 sent=key
 if obj and obj.queueGameEngineLua then
  obj:queueGameEngineLua(string.format("if shadetree_race120 then shadetree_race120.report(%d,{mode=%q,held=%s,staged=%s,lock=%s,brake=%s,limit=%s,native=%s,event=%q}) end",
   obj:getID(),x.mode,tostring(x.held),tostring(x.staged),tostring(x.lock),tostring(x.brake),tostring(x.limit),tostring(x.native),x.event))
 end
end
-- Drops every hold this extension owns. Safe to call at any time.
local function release(why)
 local was=s.staged
 if s.lock then for _,w in ipairs(s.lock) do w.stgFrontTorque130=nil end end
 s.lock=nil
 if s.brake then
  local n=s.brake
  s.brake=nil
  if not nativeSet(n,false) then
   -- One more attempt next frame from updateGFX if the controller refused.
   s.stuck=n
  end
 end
 limiterOff()
 s.staged,s.age=nil,0
 if why and (was or why~="") then event=why end
end
M.release=function(why) held=false;release(why or "released");report() end
local function speed()
 local v=obj and obj.getVelocity and obj:getVelocity()
 return v and finite(v:length(),math.huge) or math.huge
end
local function blocked(v)
 local ev=electrics and electrics.values or {}
 if not cfg or mode=="off" then return "off" end
 if rollersBusy() then return "on the dyno" end
 local p=rawget(_G,"playerInfo")
 if type(p)~="table" or not p.anyPlayerSeated then return "driver left" end
 if finite(ev.ignitionLevel,0)<2 then return "ignition off" end
 local gear=finite(ev.gearIndex,0)
 if gear<=0 then return cfg.manual and "select first gear" or "select Drive" end
 -- A forward auto upshift during tire spin must leave the front brakes clamped.
 if s.staged and s.gear~=gear and (mode~="burnout" or cfg.manual) then return "gear changed" end
 if mode=="launch" and not cfg.brake then
  if cfg.manual and finite(ev.clutch_input,0)<.5 then return "press clutch" end
  if not cfg.manual and finite(ev.brake_input,0)<.3 then return "hold foot brake" end
 end
 if s.brake and (nativeState(s.brake)~=true or s.brake~=findNative()) then return "transbrake released" end
 if v>(s.staged and creep[mode] or 1) then return s.staged and "rolling" or "stop first" end
end
local function stage()
 local ev=electrics and electrics.values or {}
 s.gear=ev.gearIndex
 if mode=="burnout" then
  local f=cfg.lock and fronts()
  if not f then return "no line lock" end
  s.lock=f
 else
  if cfg.brake and not cfg.manual then
   local n=findNative()
   if not n or nativeState(n)==nil then return "transbrake refused"
   elseif nativeState(n)==true then event="transbrake already on"
   elseif nativeSet(n,true) then s.brake=n
   else nativeSet(n,false);return "transbrake refused" end
  end
  if cfg.launch>0 then limiterOn(cfg.launch*math.pi/30) end
  if not s.brake and not s.engine then return event~="" and event or "nothing fitted" end
 end
 s.staged,s.age=true,0
 if s.lock and enablePhysicsStepHook then enablePhysicsStepHook() end
end
local function update(dt)
 if not held and not s.staged and not s.stuck then return end
 if s.stuck then
  local n=s.stuck
  s.stuck=nil
  if not nativeSet(n,false) then event="transbrake release failed" end
 end
 dt=max(0,finite(dt,0))
 local why=blocked(speed())
 if not held or why then
  if s.staged then
   release(not held and "launched" or why)
   -- An automatic release needs a fresh press before it stages again.
   held=false
  elseif held then event=why or "";held=false end
  report()
  return
 end
 if not s.staged then
  event=""
  why=stage()
  if why then release();event=why;held=false end
 else
  s.age=s.age+dt
  if s.age>timeout[mode] then release("timed out");held=false
  -- Put the two-step back if another controller cleared the limiter.
  elseif mode=="launch" and cfg.launch>0 and (not s.engine or s.engine.isTempRevLimiterActive==false) then
   limiterOn(cfg.launch*math.pi/30)
  end
 end
 report()
end
function M.onPhysicsStep()
 local f=s.lock
 if not f then return end
 for _,w in ipairs(f) do
  local d=w.coreData
  if d then
   d.brakingTorque=max(d.brakingTorque or 0,finite(w.brakeTorque,4000))
   -- Beam clears coreData after integration. Capture the last pressure at the physics tick.
   w.stgFrontTorque130=d.brakingTorque
  end
 end
end
-- Launch button. Bind onDown to hold(true) and onUp to hold(false).
function M.hold(on)
 held=on==true and cfg~=nil and mode~="off"
 if not held and s.staged then release("launched") end
 report()
end
local function usable(m)
 if m=="off" then return true end
 if not cfg then return false end
 if m=="burnout" then return cfg.lock==true end
 if m=="launch" then return cfg.brake==true or (cfg.launch or 0)>0 end
end
local function notify()
 if obj and obj.queueGameEngineLua then
  obj:queueGameEngineLua(string.format("if shadetree_race120 then shadetree_race120.switched(%d,%q) end",obj:getID(),mode))
 end
end
-- Launch mode switch. A change always drops the current hold first.
function M.setMode(m,quiet)
 if not usable(m) then return false end
 if m~=mode then
  release(s.staged and "switched" or "")
  held=false
  mode=m
  event=""
  if not quiet then notify() end
 end
 report(true)
 return true
end
function M.cycle()
 local order={"off","burnout","launch"}
 local i=1
 for j,m in ipairs(order) do if m==mode then i=j end end
 for _=1,#order do
  i=i%#order+1
  if usable(order[i]) then return M.setMode(order[i]) end
 end
 return M.setMode("off")
end
-- Config from shadetree_race120.command. nil removes everything.
function M.set(c)
 if type(c)~="table" or c.v~=1 then
  release("")
  held,cfg,mode,event=false,nil,"off",""
  report(true)
  return
 end
 local new={brake=c.brake==true,lock=c.lock==true,manual=c.manual==true,
  launch=type(c.launch)=="number" and c.launch>=2500 and c.launch<=8000 and math.floor(c.launch) or 0}
 local old=cfg
 cfg=new
 if s.staged and (not old or old.brake~=new.brake or old.lock~=new.lock or old.launch~=new.launch or old.manual~=new.manual) then
  release("hardware changed");held=false
 end
 local m=type(c.mode)=="string" and c.mode or "off"
 if not usable(m) then m="off" end
 M.setMode(m,true)
end
function M.status() return status() end
function M.staged() return s.staged==true end
function M.onPlayersChanged(seated)
 if seated==false and (held or s.staged) then M.release("driver left") end
end
function M.onReset()
 release("")
 event=""
 held=false
 report(true)
end
function M.onExtensionUnloaded()
 release("")
 event=""
 held=false
end
M.updateGFX=update
return M
