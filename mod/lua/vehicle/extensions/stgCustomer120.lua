-- The Bay 2 customer's car on the road. It is a stock car underneath, so the
-- parts in its bay are applied here: heat, brakes at each corner, wheels off.
local M={}
local rate,warm=0,nil
local corners={"FL","FR","RL","RR"}
local dragged={}
local function wheel(name)
 for _,w in pairs(wheels and wheels.wheels or {}) do if w.name==name then return w end end
end
-- heat: 0 sound, 1 weak cooling, 2 no pump or no coolant.
-- brakes: share of its own torque each corner still makes. -1 means no wheel.
function M.set(heat,fl,fr,rl,rr)
 rate=heat or 0
 local brakes={fl or 1,fr or 1,rl or 1,rr or 1}
 local grounded=false
 for i=1,4 do if brakes[i]<0 then grounded=true end end
 for i,name in ipairs(corners) do
  local w=wheel(name)
  if w then
   if w.initialBrakeTorque then w.brakeTorque=w.initialBrakeTorque*math.max(0,brakes[i]) end
  end
 end
 -- Down on a brake disc. It isn't going anywhere. Each wheel takes its friction
 -- from its own shaft, so that is where the drag goes.
 for name,x in pairs(powertrain and powertrain.getDevices and powertrain.getDevices() or {}) do
  if x.wheel and type(x.friction)=="number" then
   if grounded then
    if not dragged[name] then dragged[name]=x.friction end
    x.friction=6000
   elseif dragged[name] then x.friction,dragged[name]=dragged[name],nil end
  end
 end
end
local function updateGFX(dt)
 if rate==0 and not warm then return end
 local e=powertrain.getDevice("mainEngine")
 local t=e and e.thermals
 if not t or type(t.coolantTemperature)~="number" then return end
 local rpm=math.abs(e.outputAV1 or 0)*9.5493
 if rate==0 or rpm<300 then warm=nil;return end
 local speed=math.abs(electrics.values.airspeed or 0)
 local work=math.min(1,rpm/4500)
 -- Weak cooling keeps up with air coming through the grille. A dead pump never does.
 local gain=rate>=2 and .22+.5*work or speed<8 and .10+.18*work or math.max(-.05,.10*work-.02)
 warm=math.min(rate>=2 and 138 or 126,math.max(warm or 0,t.coolantTemperature)+gain*dt)
 t.coolantTemperature=math.max(t.coolantTemperature,warm)
end
M.updateGFX=updateGFX
M.onReset=function() warm=nil;dragged={} end
return M
