-- Sound and effect cues from the saved engine state. Read only, never seeds
-- faults or creates records. Idle and lope mirror the stgCarb idle shaper.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local M={}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local function clip(x) return type(x)=="number" and x==x and min(1,max(0,x)) or 0 end
local function loss(x) return clip(((x or 0)-28)/72) end
-- Vehicle base idle is owned by the jbeam, not the save. Integrator may override.
M.baseIdle=650
local rise={0,25,102,168,234}
local depth={0,16,97,152,196}
local names={"Factory cam","RV cam","Street cam","Street/Strip cam","Competition cam"}
local pipes={"Iron","Shorty","Long"}
local none={}
local function call(f,...)
 if type(f)~="function" then return end
 local ok,v=pcall(f,...)
 if ok then return v end
end
local function peak(a,offset)
 local v=0
 for i=1,8 do v=max(v,tonumber(a[offset+i]) or 0) end
 return v
end
local function blank()
 return {lope=0,idle=M.baseIdle,cam="Unknown",compression=0,exhaust="Unknown",
  knock=0,misfire=0,tick=0,leak=0,oil=0,coolant=0}
end
local function exhaust(t,aux)
 local e=type(t.exhaust)=="table" and t.exhaust or none
 if not (e[1] and e[2]) then return "Open" end
 local f=type(aux)=="table" and type(aux.fitted)=="table" and aux.fitted or none
 local l,r=pipes[f.left or 1],pipes[f.right or 1]
 if not l or not r then return "Open" end
 return l==r and l or "Mixed"
end
local function profile(d)
 local p=blank()
 local t,b=d.top,d.bottom
 if type(t)~="table" or type(b)~="table" then return p end
 local a=type(d.health)=="table" and type(d.health.damage)=="table" and d.health.damage or none
 local cam=tonumber(t.cam) or 0
 local tune=shadetree_tune and call(shadetree_tune.report,d) or none
 local hw=shadetree_engineering and call(shadetree_engineering.report,d) or none
 local ready=tune.ready and true or false

 -- Cam character, matching stgCarb update(): rise, depth and chain tooth error.
 local index=rise[cam] and cam or 1
 local tooth=min(1,abs(tonumber(t.offset) or 0))
 local pulse=type(tune.lope)=="number" and 196*clip(tune.lope)^1.35 or depth[index]
 p.lope=cam>0 and clip((pulse+tooth*96)/196) or 0
 local trim=type(tune.idle)=="number" and tune.idle or 0
 p.idle=floor(M.baseIdle+max(-150,rise[index]+tooth*84+trim)+.5)
 p.cam=cam==0 and "No cam" or type(hw.camName)=="string" and hw.camName or names[cam] or "Series "..cam
 p.compression=type(tune.cr)=="number" and floor(tune.cr*100+.5)/100 or 0
 p.exhaust=exhaust(t,d.aux)

 -- Faults: identical weights to health.factor, listen and symptoms.
 local worst=0
 local spark=type(d.spark)=="table" and d.spark or nil
 local phase=spark and spark.wires and spark.plugs and shadetree_phase260 and shadetree_phase260.state(d)
 for i=1,8 do
  local g=loss(a[i<=4 and 78 or 79])*.40
  local m=min(1,(loss(a[i])*.44+loss(a[8+i])*.27+loss(a[16+i])*.21+(shadetree_health and shadetree_health.burn098 and shadetree_health.burn098(d,i) or 0)+loss(a[32+i])*.55+loss(a[40+i])*.54+g)*.82
   +loss(a[56+i])*.86+loss(a[64+i])*.18+(type(b.bend056)=="table" and (b.bend056[i] or 0)>43 and .31 or 0))
  if phase then
   if phase.miss[i] then m=1 end
  elseif spark and (type(spark.wires)~="table" or spark.wires[i]~=i or type(spark.plugs)~="table" or not spark.plugs[i]) then m=1 end
  worst=max(worst,m)
 end
 local fire=shadetree_firstfire270 and shadetree_firstfire270.reading(d)
 p.misfire=clip(max(worst,engine186.misfire(d),fire and fire.rough or 0))
 local bearing=loss(max(peak(a,24),tonumber(a[75]) or 0,tonumber(a[76]) or 0,tonumber(b.wear) or 0))
 p.knock=clip(max(ready and tune.knock or 0,bearing))
 local loose=0
 if shadetree_instruments700 and shadetree_instruments700.loose then
  for i=1,8 do if call(shadetree_instruments700.loose,d,i) then loose=1;break end end
 end
 local push=shadetree_health and shadetree_health.pushLoss530 and shadetree_health.pushLoss530(d) or 0
 p.tick=clip(max(loose,push,.8*engine186.rattle(d),fire and fire.ticks>0 and .78 or 0,loss(peak(a,64)),loss(a[74])*.6))
 local vacuum=type(d.links)=="table" and d.links.vacuum==false and 1 or 0
 local open=p.exhaust=="Open" and cam>0 and .8 or p.exhaust=="Mixed" and .25 or 0
 p.leak=clip(max(vacuum,open,loss(max(tonumber(a[78]) or 0,tonumber(a[79]) or 0))*.5))
 local oil=tonumber(b.oil) or 0
 local drip=(not b.frontSeal or not b.rearSeal or (t.cover and t.seal==false)) and oil>0 and 1 or 0
 local blue=clip(.92*loss(peak(a,0))+.46*loss(peak(a,16))+.4*loss(peak(a,8)))
 p.oil=clip(max(blue,drip*.6,loss(a[77])*.5,(5-oil)/5*.7))
 local coolant=tonumber(b.coolant) or 0
 p.coolant=clip(max(loss(max(tonumber(a[78]) or 0,tonumber(a[79]) or 0)),(40-coolant)/40))
 return p
end
function M.profile(d)
 if type(d)~="table" then return blank() end
 local ok,p=pcall(profile,d)
 return ok and p or blank()
end
return M
