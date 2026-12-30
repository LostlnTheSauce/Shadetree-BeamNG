-- Captive front drive fasteners. Legacy installed parts default to tight.
-- The sparse table travels with the top end, including in a stored project.
local M={}
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local groups={
 cover={stem="frontTiming",title="Timing cover",nm=12,outside="balancer",
  points={{-.050,.326,-.106},{.050,.326,-.106},{-.114,.326,-.210},{.114,.326,-.210},
          {-.094,.326,-.302},{.094,.326,-.302},{-.074,.326,-.394},{.074,.326,-.394}}},
 pump={stem="frontPump",title="Water pump",nm=30,outside="belt",
  points={{-.138,.370,-.190},{.138,.370,-.190},{-.138,.370,-.254},{.138,.370,-.254}}},
 alt={stem="frontAlt",title="Alternator bracket",nm=30,
  points={{-.300,.390,-.146},{-.152,.390,-.146}}},
 -- 1.8.6: one centre bolt draws the balancer onto the crank snout. It passes
 -- through, so the pulley hides it. Three bolts hold the gear to the cam.
 -- Both can be buried loose, and the engine then shows it.
 balancer={stem="frontDamper",title="Balancer",nm=110,mesh="damperBolt186",buried=true,
  points={{0,.4145,-.379}}},
 camgear={stem="frontCam",title="Cam gear",nm=25,mesh="camBolt186",buried=true,outside="cover",
  points={{0,.3422,-.231},{.018187,.3422,-.1995},{-.018187,.3422,-.1995}}}
}
local ids={}
for k,g in pairs(groups) do
 for i=1,#g.points do ids[g.stem..i]={k=k,title=g.title.." bolt "..i,nm=g.nm,only=#g.points==1} end
end
local function enabled(d)
 return d.top and (d.bay1000 or d.top.front1100)
end
local function present(d,k)
 if k=="alt" then return not d.aux or d.aux.fitted.alt~=0 end
 return d.top[k]
end
function M.level(d,id)
 local item=ids[id]
 if not item or not enabled(d) or not present(d,item.k) then return end
 return d.top.front1100 and d.top.front1100[id] or 3
end
local function obstructed(t,k,d)
 if k=="balancer" then
  local roots=d and d.performance and d.performance.roots
  return d and (not d.aux or (d.aux.fitted.pulley or 0)~=0) or roots and (roots.crank or 0)>0
 end
 return t[groups[k].outside] or k=="cover" and t.pump
end
local function title(item) return item.only and item.title:gsub(" 1$","") or item.title end
-- The balancer bolt is also where the crank is turned. Its stop while a
-- wrench can reach it, nil with a pulley over it.
function M.centre186(d)
 local n=M.level(d,"frontDamper1")
 return n and not obstructed(d.top,"balancer",d) and n or nil
end
function M.valid(d)
 local state=d.top and d.top.front1100
 if state==nil then return true end
 if type(state)~="table" then return false end
 for id,v in pairs(state) do
  local item=ids[id]
  if not item or type(v)~="number" or v%1~=0 or v<0 or v>3 then return false end
  local buried=groups[item.k].buried
  if not buried and not present(d,item.k) then return false end
  if v<3 and not buried and obstructed(d.top,item.k) then return false end
 end
 return true
end
function M.turn(d,id,delta)
 local n=M.level(d,id)
 if not n or d.service.stage=="hoist" then return false,"Front bolt unavailable" end
 local item=ids[id]
 if obstructed(d.top,item.k,d) then return false,item.k=="balancer" and "The crank pulley covers it" or item.k=="camgear" and "The timing cover is in the way" or item.k=="pump" and "Remove belt first" or d.top.pump and "Remove pump first" or "Remove balancer first" end
 if delta==0 then return false,"Scroll to turn" end
 if n+delta<0 or n+delta>3 then return false,title(item)..(delta>0 and " tight" or " loose") end
 local t=d.top
 t.front1100=t.front1100 or {}
 t.front1100[id]=n+delta
 return true,title(item).."   "..(n+delta).."/3"
end
function M.label(d,id)
 local item=ids[id]
 return M.level(d,id),"front",title(item),item.nm
end
local function waiting(d,k,want)
 local g=groups[k]
 local count=0
 for i=1,#g.points do if M.level(d,g.stem..i)~=want then count=count+1 end end
 if count>0 then
  return g.title.."   /   "..count..(count==1 and " bolt" or " bolts")..(want==0 and " still attached" or " to tighten")
 end
end
-- Called only after all other fit/clearance checks have passed.
function M.change(d,k)
 if not enabled(d) then return end
 if (k=="balancer" or k=="pump") and not d.top[k] then
  local blocked=waiting(d,"cover",3)
  if blocked then return blocked end
 end
 if k=="belt" and not d.top.belt then return waiting(d,"pump",3) end
 local g=groups[k]
 if not g then return end
 local removing=present(d,k)
 if removing then
  local blocked=waiting(d,k,0)
  if blocked then return blocked end
 end
 local t=d.top
 t.front1100=t.front1100 or {}
 for i=1,#g.points do
  if removing then t.front1100[g.stem..i]=nil else t.front1100[g.stem..i]=0 end
 end
 if not next(t.front1100) then t.front1100=nil end
end
function M.fault(d,ignition)
 if not enabled(d) then return end
 -- A running car leaks, slips or rattles instead. Only the test stand asks
 -- for a finished front end.
 if ignition then return end
 for _,k in ipairs({"cover","pump","alt"}) do
  if present(d,k) then
   local why=waiting(d,k,3)
   if why then return why end
  end
 end
end
-- Driving shakes a slack bracket looser. With both bolts backed out the
-- alternator can drop onto the road and take its belt along. Uses distance,
-- so nothing is lost while the car is parked.
local shaken=setmetatable({},{__mode="k"})
M.shakeStep,M.dropStep=500,150
function M.shake119(d,meters,roll)
 if not enabled(d) or not present(d,"alt") or type(meters)~="number" or meters<=0 or meters>1000 then return end
 local a,b=M.level(d,"frontAlt1"),M.level(d,"frontAlt2")
 if math.min(a,b)>1 then shaken[d]=nil;return end
 local x=(shaken[d] or 0)+meters
 shaken[d]=x
 if a+b>0 then
  if x<M.shakeStep then return end
  shaken[d]=x-M.shakeStep
  local id=(a>0 and (b==0 or a<=b)) and "frontAlt1" or "frontAlt2"
  local t=d.top
  t.front1100=t.front1100 or {}
  t.front1100[id]=M.level(d,id)-1
  return "looser"
 end
 if x<M.dropStep then return end
 shaken[d]=x-M.dropStep
 if (roll or math.random())>.3 then return end
 if not shadetree_accessories or not shadetree_accessories.lose119(d) then return end
 shaken[d]=nil
 return "lost"
end
function M.position(S,q,part,at,hidden)
 local d=S.data
 if not d.top then return end
 local interactive=enabled(d) and S.service and d.service.stage~="hoist"
 -- BeamNG applies inverse quaternion rotation. Tip Z of the hex toward local +Y.
 local orientation=quatFromEuler(math.pi/2,0,0)*q
 for k,g in pairs(groups) do
  local installed=present(d,k)
  local exposed=interactive and installed and not obstructed(d.top,k,d)
  local mesh,turned,cx,cz=g.mesh or "hex105"
  if k=="balancer" or k=="camgear" then
   -- These turn with the shaft they are bolted to, like the part itself.
   local angle=S.angle806 or d.bottom and d.bottom.angle or 0
   if k=="camgear" then
    local dots=shadetree_phase260 and shadetree_phase260.profile.dots or 0
    angle=((d.top.chain and angle or dots)-dots+18*(d.top.offset or 0))/2
   end
   turned,cx,cz=quatFromEuler(0,-math.rad(angle),0),0,k=="camgear" and -.21 or -.379
  end
  for i,point in ipairs(g.points) do
   local id=g.stem..i
   if installed or S.objects["svc_"..id] then
    local n=M.level(d,id) or 3
    local y=point[2]+(3-n)*.004
    local x,z,base=point[1],point[3],orientation
    if turned then
     local v=turned*vec3(x-cx,0,z-cz)
     x,z,base=cx+v.x,cz+v.z,quatFromEuler(math.pi/2,0,0)*turned*q
    end
    -- A tight balancer bolt answers as the crank itself, see phase260.
    if exposed and not (id=="frontDamper1" and n==3 and d.bottom and d.bottom.crank) then S.serviceTargets[id]=at(x,y+(k=="balancer" and .014 or .008),z) end
    part(id,mesh,installed and at(x,y,z) or hidden,quatFromEuler(0,0,n*1.5)*base)
   end
  end
 end
 part("frontBracket","frontBracket1100",present(d,"alt") and S.mount or hidden,q)
end
return M
