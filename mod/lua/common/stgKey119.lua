-- BeamNG's arcade gearbox keeps the starter engaged once a pedal is touched,
-- until the engine fires. It never expects one that cannot, so the key did
-- nothing and the battery drained. Here the key always wins, and letting go of
-- the pedals ends a crank that does not catch. A fresh pedal press or holding
-- the key tries again.
local M={}
local limit=8
local native,engine
local mine,rest,auto,held
local function pedal()
 return input and ((input.throttle or 0)>.05 or (input.brake or 0)>.05) or false
end
local function cranking(e) return e and (e.starterEngagedCoef or 0)>0 end
local function running(e)
 return e and not cranking(e) and (e.outputAV1 or 0)>(e.starterMaxAV or 60)*.8
end
local function free()
 if mine and engine then engine.starterDisabled=false end
 mine,rest=nil,nil
end
local function stop()
 auto=nil
 if mine or not engine or engine.isDisabled or engine.starterDisabled then return end
 engine.starterDisabled=true
 mine,rest=true,not pedal()
end
local function wrap()
 if native or not electrics or not electrics.setIgnitionLevel or not electrics.toggleIgnitionLevelOnUp then return end
 native={set=electrics.setIgnitionLevel,down=electrics.toggleIgnitionLevelOnDown,up=electrics.toggleIgnitionLevelOnUp}
 native.newSet=function(n)
  local was=cranking(engine)
  native.set(n)
  if n<3 then
   if was then stop() end
  elseif not was then auto=pedal() and not held and limit or nil end
 end
 native.newDown=function() held=true;return native.down() end
 native.newUp=function()
  local was=cranking(engine)
  held=nil
  native.up()
  if was and (electrics.values.ignitionLevel or 0)<3 then stop() end
 end
 electrics.setIgnitionLevel,electrics.toggleIgnitionLevelOnDown,electrics.toggleIgnitionLevelOnUp=native.newSet,native.newDown,native.newUp
end
function M.step(e,dt)
 if e~=engine then free();engine=e;auto=nil end
 wrap()
 if mine then
  if running(e) then free()
  elseif not pedal() then rest=true
  elseif rest then free() end
 end
 if auto then
  if not cranking(e) then auto=nil
  elseif pedal() then auto=limit
  else
   auto=auto-dt
   if auto<=0 then electrics.setIgnitionLevel(2) end
  end
 end
end
function M.reset() free();auto,held=nil,nil end
function M.release()
 M.reset()
 if native then
  if electrics.setIgnitionLevel==native.newSet then electrics.setIgnitionLevel=native.set end
  if electrics.toggleIgnitionLevelOnDown==native.newDown then electrics.toggleIgnitionLevelOnDown=native.down end
  if electrics.toggleIgnitionLevelOnUp==native.newUp then electrics.toggleIgnitionLevelOnUp=native.up end
 end
 native,engine=nil,nil
end
return M
