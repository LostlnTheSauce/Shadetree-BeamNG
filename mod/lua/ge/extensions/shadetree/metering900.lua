-- Shadetree 0.9.0 physical carb bench. Settings live in d.tune and d.spark,
-- so the dyno, packet and health readings follow without extra wiring.
-- Bowl and jet removal is stored per carb in d.meter900[carbId]={bowl1=true,...}.
--
-- Interface (the caller owns world visuals, aiming and input):
--  M.targets(d)      -> array of {id,x,y,z,label,value,off}. Metres from the carb
--                       base centre, +Y forward, +Z up. Empty without a carb.
--                       jets/valve targets appear only while their bowl is off.
--  M.act(d,id,dir)   -> ok,message. dir -1/1 cycles a setting, 0 removes or refits
--                       bowl1, bowl2, jets1, jets2, valve, or reads any other target.
--  M.open(d)         -> nil without a carb, else {carb,quad,bowl1,bowl2,jets1,jets2,valve}
--                       where true means removed, plus current readings for gauges.
--  M.fault(d)        -> nil or the reason the engine cannot run. tune.report sets
--                       ready=false and issue to it, and the packet drops to idle torque.
--  M.valid(m)        -> save check for d.meter900. nil is valid for older saves.
local M={}
M.rebuild065=extensions and require('stgCarb065') or dofile('mod/lua/common/stgCarb065.lua')
local removable={bowl1=true,bowl2=true,jets1=true,jets2=true,valve=true}
local rear={bowl2=true,jets2=true,float2=true}
-- Inner parts sit behind their bowl. Tune field index for shadetree_tune.change.
local behind={jets1="bowl1",valve="bowl1",jets2="bowl2"}
local field={jets1=2,jets2=3,valve=4,pump=5,mixL=6,mixR=6,idle=7,float1=8,timing=9,advance=10,curve=11,vac=12,limit=13}
local parts={
 {"bowl1",0,.085,.045,"Primary fuel bowl"},
 {"jets1",0,.062,.035,"Primary main jets"},
 {"valve",0,.062,.018,"Power valve"},
 {"float1",-.045,.09,.072,"Primary float adjuster"},
 {"pump",.05,.095,.008,"Accelerator pump cam"},
 {"squirt",0,.025,.088,"Pump squirter nozzle"},
 {"mixL",-.055,.055,.022,"Left idle mixture screw"},
 {"mixR",.055,.055,.022,"Right idle mixture screw"},
 {"idle",.075,.015,.012,"Idle speed screw"},
 {"bowl2",0,-.085,.045,"Secondary fuel bowl"},
 {"jets2",0,-.062,.035,"Secondary main jets"},
 {"float2",-.045,-.09,.072,"Secondary float adjuster"},
 {"spring",-.088,-.038,.078,"Secondary opening"},
 {"timing",0,-.315,-.016,"Distributor timing"},
 {"advance",-.046,-.294,-.045,"Advance weights"},
 {"curve",.046,-.294,-.045,"Advance springs"},
 {"vac",.065,-.347,-.055,"Vacuum advance"},
 {"limit",.32,-.52,.02,"Rev limiter box"}
}
local names={}
for _,p in ipairs(parts) do names[p[1]]=p[5] end
local function carb(d)
 if shadetree_efi120 and shadetree_efi120.installed(d) then return end
 local id=shadetree_assembly.installed(d)
 return id,id=="quad"
end
local function state(d,id,make)
 if make then d.meter900=d.meter900 or {};d.meter900[id]=d.meter900[id] or {} end
 return d.meter900 and d.meter900[id] or {}
end
local function tune(d)
 d.tune=d.tune or shadetree_tune.new()
 return d.tune
end
local function reading(d,id)
 local t=tune(d)
 if id=="jets1" then return string.format("#%d",t.primary) end
 if id=="jets2" then return string.format("#%d",t.secondary) end
 if id=="valve" then return string.format("%.1f inHg",t.valve) end
 if id=="float1" then return string.format("%+d steps",t.float) end
 if id=="float2" then return string.format("%+d steps",t.float2 or t.float) end
 if id=="pump" then return string.format("%d cc",t.pump) end
 if id=="squirt" then return string.format("%.3f in",(t.squirt or 31)*.001) end
 if id=="mixL" or id=="mixR" then return string.format("%.4g turns",t[id] or t.mix) end
 if id=="idle" then return string.format("%+d rpm",t.idle) end
 if id=="timing" then return string.format("%d° BTDC",d.spark.timing) end
 if id=="spring" then return ({"Early","Standard","Late"})[(t.spring900 or 0)+2] end
 if id=="advance" then return t.mechanical.."°" end
 if id=="curve" then return t.curve.." rpm" end
 if id=="vac" then return t.vacuum.."°" end
 if id=="limit" then return string.format("%d rpm",t.limit) end
 return ""
end
function M.fault(d)
 local why=M.rebuild065.fault(d)
 if why then return why end
 local id,quad=carb(d)
 if not id then return end
 local s=state(d,id)
 if s.bowl1 then return "Primary fuel bowl removed" end
 if s.jets1 then return "Primary main jets missing" end
 if s.valve then return "Power valve missing" end
 if quad and s.bowl2 then return "Secondary fuel bowl removed" end
 if quad and s.jets2 then return "Secondary main jets missing" end
end
function M.targets(d)
 local list={}
 local id,quad=carb(d)
 if not id then return list end
 local s=state(d,id)
 local fresh=d.carb065 and d.carb065[id]
 if fresh then s={bowl1=not fresh.bowl1,bowl2=not fresh.bowl2,valve=not fresh.valve1,jets1=not fresh.jets1,jets2=not fresh.jets2} end
 for _,p in ipairs(parts) do
  local k=p[1]
  if (k~="spring" or quad) and (quad or not rear[k]) and (not behind[k] or s[behind[k]]) then
   local value=removable[k] and s[k] and "Removed" or reading(d,k)
   if k:sub(1,4)=="bowl" then value=s[k] and "Removed" or "Fitted" end
   list[#list+1]={id=k,x=p[2],y=p[3],z=p[4],label=p[5].."   "..value,value=value,off=s[k] and true or false}
  end
 end
 return list
end
local function cycle(d,id,dir)
 local t=tune(d)
 if id=="mixL" or id=="mixR" then
  local ok,msg=shadetree_tune.needle(d,id,dir)
  if not ok then return false,msg end
 elseif id=="spring" then
  local a=(t.spring900 or 0)+dir
  if a< -1 or a>1 then return false,"Adjustment limit" end
  t.spring900=a
 elseif id=="float2" then
  local x=(t.float2 or t.float)+dir
  if x<-4 or x>4 then return false,"Adjustment limit" end
  t.float2=x
 elseif id=="squirt" then
  local x=(t.squirt or 31)+3*dir
  if x<25 or x>37 then return false,"No other nozzle size" end
  t.squirt=x
 else
  return shadetree_tune.change(d,field[id],dir)
 end
 return true,names[id].."   "..reading(d,id)
end
function M.act(d,id,dir)
 if not names[id] or dir~=-1 and dir~=0 and dir~=1 then return false,"Choose a part" end
 local c,quad=carb(d)
 if not c then return false,"Fit a carburetor first" end
 if (id=="spring" or rear[id]) and not quad then return false,"This carburetor has no secondary circuit" end
 local s=state(d,c)
 if behind[id] and not s[behind[id]] and not (d.carb065 and d.carb065[c] and not d.carb065[c][behind[id]]) then return false,"Remove the "..names[behind[id]]:lower().." first" end
 if dir==0 then
  if not removable[id] then return true,names[id].."   "..reading(d,id) end
  s=state(d,c,true)
  -- A bowl may go back over missing jets. fault() reports it as a no-start.
  if s[id] then s[id]=nil;return true,names[id].." refitted" end
  s[id]=true
  if (id=="bowl1" or id=="bowl2") and shadetree_firstfire270 then shadetree_firstfire270.drain(d) end
  return true,names[id].." removed"
 end
 if id:sub(1,4)=="bowl" then return false,"Remove or refit the bowl" end
 if id=="squirt" and shadetree_assembly.top(d)>1 then return false,"Remove the air cleaner first" end
 -- Jets and the power valve cycle through the parts box whether fitted or out.
 return cycle(d,id,dir)
end
function M.open(d)
 local id,quad=carb(d)
 if not id then return end
 local s=state(d,id)
 local fresh=d.carb065 and d.carb065[id]
 if fresh then s={bowl1=not fresh.bowl1,bowl2=not fresh.bowl2,valve=not fresh.valve1,jets1=not fresh.jets1,jets2=not fresh.jets2} end
 local t=tune(d)
 return {carb=id,quad=quad,bowl1=s.bowl1 or false,bowl2=s.bowl2 or false,jets1=s.jets1 or false,
  jets2=s.jets2 or false,valve=s.valve or false,primary=t.primary,secondary=t.secondary,power=t.valve,
  float1=t.float,float2=t.float2 or t.float,pump=t.pump,squirt=t.squirt or 31,mix=t.mix,mixL=t.mixL or t.mix,mixR=t.mixR or t.mix,idle=t.idle,
  timing=d.spark.timing,limit=t.limit,fault=M.fault(d)}
end
function M.valid(m)
 if m==nil then return true end
 if type(m)~="table" then return false end
 for k,s in pairs(m) do
  if type(k)~="string" or type(s)~="table" then return false end
  for part,v in pairs(s) do
   if not removable[part] or v~=true then return false end
  end
 end
 return true
end
return M
