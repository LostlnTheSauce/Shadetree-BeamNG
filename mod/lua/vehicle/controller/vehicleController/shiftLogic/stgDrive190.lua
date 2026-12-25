-- Only selected by the Shadetree vehicle slot. The native controller keeps
-- its shift interlocks, driver modes, downshifts and part-throttle schedule.
local box=powertrain.getDevice("gearbox")
local kind=box and box.type or "dummy"
local native=require("controller/vehicleController/shiftLogic/"..kind)
if kind~="automaticGearbox" then return native end
local function init(data,shared)
 local api=setmetatable({},{__index=shared})
 function api.selectShiftPoints(i)
  shared.selectShiftPoints(i)
  if i<=0 or not stgChassis or not stgChassis.shiftTarget then return end
  local e=powertrain.getDevice("mainEngine")
  local rpm=stgChassis.shiftTarget(e,i)
  if not rpm then return end
  local pedal=electrics.values.throttle_input or 0
  local blend=math.min(1,math.max(0,(pedal-.7)/.22))
  if blend==0 then return end
  -- Native logic compares turbine speed. Convert a tach setting to turbine
  -- speed without ever allowing a free-revving engine to shift at the line.
  local slip=math.max(0,e.outputAV1-box.inputAV)
  local target=rpm*math.pi/30
  local av=math.max(target*.68,target-slip)
  local s=native.shiftBehavior
  s.shiftUpAV=s.shiftUpAV+(av-s.shiftUpAV)*blend
  local ratio=box.gearRatios[i-1]
  if i>1 and ratio and ratio>0 then
   s.shiftDownAV=math.min(s.shiftDownAV,av*box.gearRatios[i]/ratio*.88)
  end
  electrics.values.stgShiftRPM=rpm
 end
 native.init(data,api)
end
-- The controller writes its timers and inputs directly onto the module.
return setmetatable({init=init},{__index=native,__newindex=native})
