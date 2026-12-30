-- Projection only. Health slots, shelf rows and loose tags stay authoritative
-- and nothing here is written to a save. A part shows service patina from the
-- point health.lua starts charging performance (loss knee, 28) up to its own
-- worn threshold. Above that the 0.51 worn meshes take over unchanged.
local M={}
M.knee=28
-- health.condition at or below this reads as an old, neglected engine.
M.weathered=55
local used,names={},{sumpOpenLoose080=true,sumpOpenWork080=true}
local function add(model)
 used[model]=true
 names[model.."Used080"]=true
end
for _,m in ipairs({"piston","bearingPair","rodCapWork1100","rodCapLoose1100","lifter","valve","headSeal",
 "spring","chain","mainCapWork1100","mainCapLoose1100","mainSaddle513","mainsSet513","oilPumpOpen513",
 "camshaft","camshaft2","camshaft3","camshaft4","camshaft5",
 "crankshaft","crankshaft325","crankshaft375","crankshaft400"}) do add(m) end
for i=1,8 do add("valveInstalled250_"..i) end
-- Exterior deck evidence, authored in the head gasket's own frame.
local deck={"Weep","Seam","Weather","WeepWeather","SeamWeather"}
for _,k in ipairs(deck) do names["cond080"..k]=true end
for s=1,4 do for b=1,2 do names["cond080Tin"..s.."_"..b]=true end end
function M.visual(model) return names[model] end
-- limit is the caller's existing worn threshold (springs use 40).
function M.used(model,w,limit)
 w=w or 0
 if used[model] and w>M.knee and w<=(limit or 43) then return model.."Used080" end
 return model
end

local function damage(d,i)
 local a=d.health and d.health.damage
 return a and a[i] or 0
end
-- Same reading as the condition shown on the engine card.
function M.age(d)
 if shadetree_health and shadetree_health.condition then return shadetree_health.condition(d) end
 local a=d.health and d.health.damage
 if not a then return 100 end
 local total,worst=0,0
 for i=1,79 do
  local v=a[i] or 0
  total=total+v;worst=math.max(worst,v)
 end
 return math.floor(100.5-math.max(.65*total/79+.35*worst,d.bottom and d.bottom.wear or 0))
end
-- A weeping gasket wets the seam. A failed one leaves crust, wetness and a
-- soot track at the burnt bridge. Clears as soon as the gasket is renewed.
function M.tin(d,bank)
 -- Distinguish a neglected engine from a good motor with one failed part.
 local a=d.health and d.health.damage
 if not a or not bank or (bank~=1 and bank~=2) then return end
 local count=0
 for i=1,79 do
  if (a[i] or 0)>M.knee then count=count+1 end
  if count>=20 then
   -- Both shop castings share the chrome shell, grommets and rim.
   local style=d.finish and d.finish.style or 1
   return "cond080Tin"..(style>=5 and 3 or style).."_"..bank
  end
 end
end
function M.deck(d,b)
 local t=d.top
 if not t or not t.head or (t.head[b] or 0)<=0 or not t.gasket then return end
 if not t.gasket[b] then
  if d.bottom and (d.bottom.coolant or 0)>0 then return "cond080Weep" end
  return
 end
 local w=damage(d,77+b)
 local leak=w>43 and "Seam" or w>M.knee and "Weep" or ""
 local old=M.age(d)<=M.weathered and "Weather" or ""
 if leak=="" and old=="" then return end
 return "cond080"..leak..old
end
-- Change the mesh on an existing key, as stgWear510.mesh does for parts.
local function swap(S,key,model)
 local last=S.deckModels080
 if not last then last={};S.deckModels080=last end
 if last[key]==model then return end
 if last[key] and S.objects[key] then
  local obj=scenetree and scenetree.findObjectById(S.objects[key])
  if obj then obj:delete() end
  S.objects[key]=nil
  if S.pose805 then S.pose805[key]=nil end
 end
 last[key]=model
end
-- One object per bank at most, posed exactly like surgery.lua's gasket.
function M.place(S,spawn,move,q)
 local d=S.data
 local stage=d and d.service and d.service.stage
 local live=S.mount and S.centre and d and d.top and not (stage=="vehicle" and not shadetree_maintenance)
 if not live and not S.deck080 then return end
 local any=false
 for b=1,2 do
  local key="cond080Deck"..b
  local model=live and M.deck(d,b)
  if model then
   swap(S,key,model)
   if not S.objects[key] then spawn(key,model) end
   local s=b==1 and -1 or 1
   local axis=quatFromEuler(0,-s*math.pi/4,0)*q
   move(key,S.mount+q*vec3(s*.1621,0,-.2169),b==1 and quatFromEuler(0,0,math.pi)*axis or axis)
   any=true
  elseif S.objects[key] then
   move(key,(S.bench or S.mount or S.centre)-vec3(0,0,30),q)
  end
 end
 S.deck080=any or nil
end
return M
