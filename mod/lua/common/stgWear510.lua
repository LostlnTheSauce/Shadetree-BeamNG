-- Projection only. The installed health slots, held stock entry and individual
-- loose part are authoritative. Inspecting a part never changes its wear.
local M={}
local top513=require("stgTop513")
local bottom513=require("stgBottom513")
local service513=require("stgServiceWear513")
local drive513=require("stgDrive513")
local edge097=require("stgEdge097")
M.edge097=edge097
local cond080=require("stgCondition080")
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
M.tin080=cond080.tin
local up=vec3(0,0,1)
-- Only the parent needs placement bounds. Its appearance and children are
-- selected from this closed list, never deserialized from a save.
local visuals={pushLoose530=true,pushBentLoose530=true,pushBent530=true,lifterPressed510=true,lifterWornPressed510=true,
 plugClear512=true,plugOil512=true,plugCarbon512=true,plugWorn512=true}
for _,model in ipairs({"piston","lifter","valve","headSeal","rodCapLoose1100","bearingPair"}) do
 visuals[model]=true
 visuals[model.."Worn510"]=true
end
for i=1,8 do
 local model="valveInstalled250_"..i
 visuals[model]=true
 visuals[model.."Worn510"]=true
end
for _,part in ipairs({"pistonScuffed513","pistonRings513","pistonScuffedRings513","pistonCrackedRings513","ringPackWorn513"}) do visuals[part]=true end
for _,m in ipairs({"conrod","conrod600","conrodBent056","conrod600Bent056"}) do visuals[m]=true end
-- 0.97 parts hurt one particular way show it. The cause itself is never saved
-- in words, only as a dose beside the wear, and never printed.
for _,m in ipairs({"bearingPair","rodCapLoose1100","rodCapWork1100"}) do visuals[m.."Starved097"]=true end
for _,m in ipairs({"pistonLean097","pistonLeanB097","pistonMelted097","pistonMeltedB097"}) do visuals[m]=true end
-- Most of the wear came from this cause.
function M.marked097(dose,w) return (dose or 0)>=20 and dose>=.5*(w or 0) end
-- The hollow faces the exhaust port, outboard on each bank.
local function burnt097(w,left)
 if (w or 0)<=43 then return end
 return "piston"..(w>=85 and "Melted" or "Lean")..(left and "B" or "").."097"
end
function M.beam056(id,w)
 local bent=(w or 0)>43
 local rod=id==6 and "conrod600" or "conrod"
 return cond180.pick(rod,w,rod..(bent and "Bent056" or "")), (id==6 and .1524 or .14478)-(bent and .003 or 0)
end
function M.visual(model) return visuals[model] or cond180.known(model) or top513.visual(model) or bottom513.visual(model) or service513.visual(model) or drive513.visual(model) or cond080.visual(model) end
local function slot(d,i)
 local a=d.health and d.health.damage
 return a and a[i] or 0
end
function M.push(d,i)
 local m=d.service and d.service.push530
 local r=m and m["r"..i]
 return r and r.w or 0
end
function M.lifter(d,i)
 if shadetree_parts and shadetree_parts.lifterWear510 then return shadetree_parts.lifterWear510(d,i) or 0 end
 return slot(d,64+math.ceil(i/2))
end
-- Lost motion is taken up before the rocker opens the valve. The steel
-- tappet shell follows the cam all the way around, even with a weak plunger.
function M.transmit(d,i,cam)
 cam=top513.lift(d,i,cam)
 local w=M.lifter(d,i)
 if w<=43 then return cam end
 return math.max(0,cam-math.min(1,(w-43)/57)*.0035)
end
local function faceSlot(i)
 return (i%2==1 and 32 or 40)+math.ceil(i/2)
end
function M.worn(model,w)
 -- A cracked crown is the same threshold used by health.diagnostic.
 if model=="piston" and w>=85 and w<100 then return "pistonWorn510" end
 if model=="piston" and w>=85 or model~="piston" and w>43 then return cond180.pick(model,w,model.."Worn510") end
 return cond180.pick(model,w,cond080.used(model,w))
end
function M.valve(d,i,model) return M.worn(model,slot(d,faceSlot(i))) end
function M.gasket(d,i) return M.worn("headSeal",slot(d,77+i)) end
function M.bore(d,i) return slot(d,16+i)>55 end
function M.score180(d,i) return cond180.pick("boreScore510",slot(d,16+i),"boreScore510") end
-- The piston carries two independent values. Re-ringing a scored piston
-- changes the ring lands only, never hides a cracked crown or skirt damage.
local function pistonModel(rings,skirt)
 local leaking=(rings or 0)>43
 -- Level 3 has stuck rings and a scored skirt but a whole crown. From 85 the
 -- crown is cracked, and good rings must not look stuck.
 if (skirt or 0)>=100 or (skirt or 0)>=75 and skirt<85 and leaking then
  local worse=cond180.pick("piston",skirt)
  if worse~="piston" then return worse end
 end
 if (skirt or 0)>=85 then return leaking and "pistonCrackedRings513" or "pistonWorn510" end
 if (skirt or 0)>43 then return leaking and "pistonScuffedRings513" or "pistonScuffed513" end
 return leaking and "pistonRings513" or cond080.used("piston",math.max(rings or 0,skirt or 0))
end
local function dose(d,i)
 local h=d.health and d.health.how097
 return h and h["s"..i] or 0
end
M.dose097=dose
function M.piston(d,i)
 local w=slot(d,8+i)
 return M.marked097(dose(d,8+i),w) and burnt097(w,i<=4) or pistonModel(slot(d,i),w)
end
-- A lean burn leaves a clean, pale crown.
function M.clean097(d,i)
 local w=slot(d,8+i)
 return w>43 and M.marked097(dose(d,8+i),w)
end
function M.shell097(model,w,v)
 if (w or 0)>43 and (w or 0)<100 and M.marked097(v,w) then return model.."Starved097" end
 return M.worn(model,w)
end
function M.cap(d,i) return M.shell097("rodCapWork1100",slot(d,24+i),dose(d,24+i)) end

-- Retain the original scene key for tool picking and stains. Rebuild a mesh
-- only when its condition changes or a different unit occupies that spot.
function M.mesh(S,key,model)
 local last=S.wearMeshes510
 if not last then last={};S.wearMeshes510=last end
 if last[key]==model then return model end
 if last[key] and S.objects[key] then
  local obj=scenetree and scenetree.findObjectById(S.objects[key])
  if obj then obj:delete() end
  S.objects[key]=nil
  if S.pose805 then S.pose805[key]=nil end
  if S.bottomScale then S.bottomScale[key]=nil end
 end
 last[key]=model
 return model
end

-- health.afterPart writes tagged sparse stock. A freshly removed assembly
-- lives at the back until it is set down. Loose cargo owns its own record.
function M.values(d,item,kind,sku,at)
 if not sku then return end
 local key=kind..sku
 if item.k then
  for _,r in ipairs(item.wear or {}) do if r.key==key then return r.v,r.how097 end end
  return
 end
 local stock=(kind=="head" or kind=="cam") and d.top.stock or d.bottom.stock
 local idx=at or (item.refit and stock[sku] or 1)
 local shelf=d.health and d.health.shelf
 for _,r in ipairs(shelf and shelf[key] or {}) do if r.at==idx then return r.v,r.how097 end end
end
function M.pair(d,item,at)
 local a,lean=M.values(d,item,"piston",item.id or item.sku,at)
 local b,dry=M.values(d,item,"rod",item.rod,at)
 local crown=a and lean and M.marked097(lean.s2,a[2]) and burnt097(a[2])
 return crown or pistonModel(a and a[1],a and a[2]),M.shell097("bearingPair",b and b[1] or 0,dry and dry.s1),M.beam056(item.rod,b and b[2])
end

-- health.lua stores each head as four intake/exhaust/spring triples.
function M.face(values,i,model)
 local n=3*math.floor((i-1)/2)+(i%2==1 and 1 or 2)
 return M.worn(model,values and values[n] or 0)
end
function M.head(S,item,p,q,key,show)
 local sku=item.id or item.sku
 local bank=item.bench130 or item.n
 local h=bank and S.data.heads1000 and S.data.heads1000["bench"..bank]
 if h and h.sku~=sku then h=nil end
 if shadetree_spark and shadetree_spark.headPlugs140 then shadetree_spark.headPlugs140(h,bank,p,q,key,show) end
 if not sku or sku>8 and not h then return end
 local values=M.values(S.data,item,"head",sku)
 local open=item.open510 or {}
 for i=1,8 do
  if not open["v"..i] and ((h and h.valve[i]) or (not h and sku<=8)) then
   -- Bank A's installed casting is reversed, exactly as in surgery.lua.
   local j=bank==1 and 9-i or i
   local id=key.."Face"..i
   local model=M.face(values,i,"valveInstalled250_"..j)
   local seat=p+q*vec3(.028,(j-4.5)*.068,.095)
   show(id,M.mesh(S,id,model),seat,q)
   if not open["s"..i] and (not h or h.spring[i]) then show(key.."Spring"..i,M.mesh(S,key.."Spring"..i,top513.head(values,i)),seat,q) end
  end
 end
end
local function kind(o)
 if o.cargo then return o.cargo.k end
 local m=o.model
 if o.repair510 then return m end
 if m=="plug" and o.part090 and o.part090.kind=="plug" then return m end
 if o.minor and (m=="spring" or m=="chain" or m=="oilPump" or m=="mainCap" or m=="crankSeal" or m=="sumpSeal" or m=="timingSeal") then return m end
 if m=="plug" and o.minor and o.minor.kind=="spark" then return m end
 if m=="lifter" or m=="valve" or m=="rodCap" or m=="headSeal" or m=="bearingPair" then return m end
end
local function wear(d,o)
 if o.repair510 then return o.repair510.w or 0 end
 if o.part090 then return o.part090.wear or 0 end
 -- Loose parts from an older save still point at the empty seat.
 if o.minor then
  local k,n=o.minor.id:match("^(%a+)(%d+)$")
  local i=tonumber(n)
  if k=="valve" then return slot(d,faceSlot(i)) end
  if k=="lifter" then return M.lifter(d,i) end
  if k=="gasket" then return slot(d,77+i) end
  if k=="rodCap" then return slot(d,24+i) end
 end
 return 0
end
-- A camera-relative view keeps the face in the light even when the player
-- looks straight down at the bench. Wheel turns are relative to pickup yaw.
local views={
 cover550={.66,.96,.045,true},radiator550={.80,-.12,.015},thermostat550={.22,.45,.021},
 waterPump={.38,.13,-.036,true},m4upperHoseFree150={.33,-.84,0,true},m4lowerHoseFree150={.28,-.82,0,true},
 cool550CoverSeal={.425,-.97,0,true},seal={.57,-.93,0,true},cool550Core={.59,-.95,0,true},cool550Wax={.18,-.55,.018},
 conrod={.246,-.26,.067},conrod600={.25,-.26,.070},
 cbBowl={.234,-.86,.023},cbSeal={.194,-.95,.002},cbPart={.136,-.93,.011},
 pushLoose530={.234,0,0,true},serviceSmall={.205,0,-.016},serviceBrake={.45,0,0},servicePad={.22,0,-.002},serviceDamper={.57,0,0},
 valve={.215,.89,-.081},lifter={.175,-.77,.035},headSeal={.54,-.96,0,true},
 head={.55,.99,.04,true},piston={.202,-.68,.002},rodCap={.24,-.62,-.019},
 bearingPair={.24,-.23,0},spring={.185,-.25,.030},plug={.185,.205,-.012},
 crankSeal={.175,0,0,true},sumpSeal={.68,-.96,0,true},timingSeal={.43,0,-.066},
 cam={.57,0,0,true},crank={.50,-.25,0,true},mainCap={.215,-.82,-.01,true},
 oilPump={.184,.86,-.02},chain={.42,-.04,-.066},ringPack={.23,-.82,.013},
 mainsSet={.23,-.64,0,true}
}
function M.inspect(S,token,k,angle)
 if not S.inspect105 or not views[k] then S.turn510=nil;return end
 local start=S.turn510
 if not start or start.token~=token then
  start={token=token,yaw=angle or 0,t=os.clock()};S.turn510=start
 end
 local viewer=S.view140 and shadetree_bay1000 and shadetree_bay1000.inspect140
 if viewer and (S.view140.pick or S.view140.reference) then return nil,nil,k=="lifter" and os.clock()-start.t>=.35 end
 local f=core_camera.getForward()
 local right=f:cross(up)
 if right:length()<.0001 then right=vec3(1,0,0) else right=right:normalized() end
 local high=right:cross(f):normalized()
 local v=views[k]
 local yaw=(angle or 0)-start.yaw
 -- With the bar on, the gasket face stays toward the player and leans back.
 if k=="head" and edge097.state(S) then v,yaw=edge097.view,0 end
 -- The bow is on local X. Start both pushrods broadside so the first
 -- inspection shows the profile instead of looking straight down the bend.
 if k=="pushLoose530" then yaw=yaw+math.pi*.5 end
 local axis=f*v[2]+high*math.sqrt(1-v[2]*v[2])
 local q
 if v[4] then
  q=quatFromEuler(0,yaw,0)*quatFromDir(right,axis)
 else
  q=quatFromEuler(0,0,yaw)*quatFromDir(axis:cross(right),axis)
 end
 local distance=v[1]
 if core_camera.getFovDeg then
  local fov=core_camera.getFovDeg()
  -- When leaning over the stand, keep the full width of a head in frame.
  if fov and fov<42 then distance=distance*math.tan(math.rad(21))/math.tan(math.rad(math.max(18,fov)*.5)) end
 end
 -- Magnify just the firing end without crossing the simulator near plane.
 local p=core_camera.getPosition()+f*distance+right*.010-q*vec3(0,0,v[3]*(k=="plug" and 4 or 1))
 if k=="cam" then p=p+q*vec3(0,.3079,0) end
 if viewer then p,q=viewer.pose(S,token,p,q,true) end
 return p,q,k=="lifter" and os.clock()-start.t>=.35
end
function M.loose(S,id,o,p,q,g,show)
 local k=kind(o)
 if not views[k] then return false end
 local part="part"..id
 local pressed=false
 if id==S.grip10 then
  local close,turn,push=M.inspect(S,o,k,o.yaw)
  pressed=push
  if close then
   p,q=close,turn
   if k=="m4upperHoseFree150" or k=="m4lowerHoseFree150" then p=p-q*vec3(g.x,g.y,g.z+g.h*.5) end
  end
 end
 if k=="pushLoose530" then
  local bent=wear(S.data,o)>43
  local roll=id~=S.grip10 and S.roll530
  if roll and roll.o==o and o.sleep then
   -- One wheel detent rolls steel on its 4 mm radius. The ends rise
   -- when the bowed centre touches down. Avoid altering saved yaw.
   local theta=roll.angle
   p=p+q*vec3(-theta*.004,0,0)
   q=quatFromEuler(0,theta,0)*q
   if bent then p=p+up*math.max(0,-(q*vec3(.0075,0,0)).z) end
  end
  show(part,M.mesh(S,part,bent and "pushBentLoose530" or k),p,q)
 elseif k=="cam" or k=="spring" or k=="chain" then
  show(part,M.mesh(S,part,top513.loose(S.data,o,M)),p,q)
 elseif k=="crank" or k=="oilPump" or k=="mainsSet" or k=="mainCap" then
  show(part,M.mesh(S,part,bottom513.loose(S.data,o,M,id==S.grip10 and S.inspect105)),p,q)
 elseif k=="cool550CoverSeal" then
  show(part,M.mesh(S,part,wear(S.data,o)>43 and "cool550CoverTorn" or k),p,q)
 elseif k=="ringPack" then
  show(part,M.mesh(S,part,cond180.pick("ringPack",wear(S.data,o),wear(S.data,o)>43 and "ringPackWorn513" or "ringPack")),p,q)
 elseif k=="plug" then
  local model=shadetree_health.loosePlug512(S.data,o)
  if not model then return false end
  show(part,M.mesh(S,part,model),p,q)
  local object=S.objects and S.objects[part]
  local zoom=id==S.grip10 and S.inspect105 and not (S.view140 and (S.view140.reference or S.view140.pick))
  if zoom and object and S.plugZoom512~=object or not zoom and object and S.plugZoom512==object then
   local obj=scenetree.findObjectById(object)
   if obj then
    local scale=zoom and 4 or 1
    obj:setScale(vec3(scale,scale,scale))
    S.plugZoom512=zoom and object or nil
   end
  end
 elseif k=="conrod" or k=="conrod600" then
  local beam=M.beam056(k=="conrod600" and 6 or 5,wear(S.data,o))
  show(part,M.mesh(S,part,beam),p,q)
 elseif k=="piston" then
  local model,bearing,beam,length=M.pair(S.data,o.cargo)
  show(part,M.mesh(S,part,model),p,q)
  show("rod"..id,M.mesh(S,"rod"..id,beam),p-q*vec3(0,0,length),q)
  show("bearing"..id,M.mesh(S,"bearing"..id,bearing),p-q*vec3(0,0,length),q)
 elseif k=="head" then
  if o.cargo.n and o.cargo.sku<=8 and g and g.w and not (id==S.grip10 and S.inspect105 or S.view140 and S.view140.reference==o) then
   -- Rest on the long side so both the retainers and the combustion
   -- chambers can be reached. Keep the existing footprint centre.
   local base=p+q*vec3(g.x,g.y,g.z)
   q=quatFromEuler(0,math.pi*.5,0)*q
   p=base-q*vec3(g.x-g.w*.5,0,.0775)
  end
  show(part,o.model,p,q)
  M.head(S,o.cargo,p,q,part,show)
  if id==S.grip10 then edge097.draw(S,o,p,q,show) end
 else
  local w=wear(S.data,o)
  local cool=shadetree_systems and shadetree_systems.cool550
  local detail=cool and cool.detail(o.repair510)
  if detail then show("detail550"..detail..id,detail,p,q) end
  local base=k=="rodCap" and "rodCapLoose1100" or k
  local model=visuals[base] and M.worn(base,w) or base
  if base=="rodCapLoose1100" then
   local n=o.minor and tonumber(o.minor.id:match("^rodCap(%d+)$"))
   model=M.shell097(base,w,o.repair510 and o.repair510.how097 or n and dose(S.data,24+n))
  end
  -- The stain stays put while a sound cup is pressed.
  -- Worn bodies have their own pressed shape. A collapsed one has no travel left.
  if pressed and model=="lifter" then model="lifterPressed510"
  elseif pressed and w>43 and cond180.level(w)<4 then model=cond180.pick("lifterWornPressed510",w) end
  show(part,M.mesh(S,part,model),p,q)
 end
 return true
end
function M.inspectionNote140(S,o)
 local k=kind(o)
 if k=="head" and edge097.owned(S.data) then return "E   Straightedge" end
 if k=="lifter" then
  local a=S.turn510
  if a and a.token==o and os.clock()-a.t>=.35 then
   return wear(S.data,o)>43 and "Cup sinks under pressure" or "Cup holds firm"
  end
  return "Watch the pushrod cup"
 end
end
function M.hint(S,o)
 local k=kind(o)
 if not views[k] then return end
 if S.inspect105 then
  local edge=k=="head" and edge097.hint(S)
  if edge then return edge end
  if k=="lifter" then return M.inspectionNote140(S,o) end
  return "Scroll   Turn   /   Release to lower"
 end
 if k=="lifter" then return "E   Set down   /   Hold Alt I   Press plunger" end
 if k=="pushLoose530" then return "E   Set down on bench   /   Scroll over it to roll   /   Alt I   Inspect" end
 if k=="ringPack" then return "Set the piston down   /   E   Fit rings to piston" end
 if k=="mainsSet" then return "Crank out   /   E   Fit to the main saddles" end
 return "E   Set down   /   Scroll   Turn   /   Alt I   Inspect"
end
return M
