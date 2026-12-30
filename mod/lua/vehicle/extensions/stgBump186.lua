-- 1.8.6: bumps against whatever was left loose under the hood. The garage
-- side says how loose, this end feels the road. See common/stgBay186.lua.
local M={}
local hold,spark,cable,trim=0,0,0,0
local mean,wait,gap,miss
local function clip(x) return math.max(0,math.min(1,x)) end
function M.set(a,b,c,d)
 hold,spark,cable,trim=clip(a or 0),clip(b or 0),clip(c or 0),clip(d or 0)
end
local function cut(t)
 local e=powertrain and powertrain.getDevice("mainEngine")
 if e and e.cutIgnition and (e.ignitionCutTime or 0)<=0 then e:cutIgnition(t) end
end
function M.updateGFX(dt)
 if hold+spark+cable+trim<=0 then mean=nil;return end
 local g=sensors and (sensors.gz or 0) or 0
 mean=mean or g
 local hit=math.abs(g-mean)
 mean=mean+(g-mean)*math.min(1,dt*3)
 wait=math.max(0,(wait or 0)-dt)
 if hit>3.2 and wait==0 then
  wait=.22
  local f=clip((hit-2)/9)
  -- The spark drops out while a loose lead bounces on its stud.
  if spark>.1 or cable>.6 then cut(.03+.12*math.max(spark,cable-.4)*f) end
  obj:queueGameEngineLua(string.format("if shadetree_workshop and shadetree_workshop.jolt186 then shadetree_workshop.jolt186(%d,%.2f) end",obj:getID(),f))
 end
 -- A terminal that only rests on its stud also misses under load.
 if spark>.3 then
  local load=clip(electrics.values.throttle_input or 0)
  miss=(miss or 0)+dt*spark*(.35+load)
  gap=gap or .5
  if miss>gap then miss=0;gap=.25+.6*math.random();cut(.03+.05*spark) end
 end
end
function M.onReset() mean=nil end
return M
