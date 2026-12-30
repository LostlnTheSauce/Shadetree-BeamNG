-- Projection only. Corner wear follows the slot *and* kit, even on a loose
-- part. No independent condition data or mesh names are added to saves.
local M={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local detail,replace,models={},{},{}
local function add(mesh,kind,full)
 local art="wear513"..kind
 models[art]=true
 if full then replace[mesh]=art else detail[mesh]=art end
end
for n=1,4 do
 add("r6pad"..n,"Pad"..n,true)
 add("r6shoe"..n,"Shoe"..n,true)
 add("r6shock"..n,"Damper")
end
for n=1,8 do add("r6rearShock"..n,n<=2 and "Damper" or n<=6 and "Coilover" or "Adjustable") end
for n=1,2 do add("r6disc"..n,"Rotor") end
for n=1,3 do add("r6drum"..n,"Drum") end
add("r6hub1","Hub")
add("r6rearHub1","Hub")
add("r6hose1","Hose")
add("r6rearHose1","Hose")
add("r50_disc","Solid")
add("r50_raceDisc","Drilled")
for side,name in pairs({L="Left",R="Right"}) do
 add("r50_shock"..side,name.."Damper")
 add("r50_rearShock"..side,name.."RearDamper")
 add("r50_coil"..side,"Spring")
 add("r50_hub"..side,name.."Hub")
 add("r50_drum"..side,name.."Drum")
end
local function overlay(mesh,tag)
 local key="wear068"..tag
 models[key]=true
 detail[mesh]=key
end
for _,side in ipairs({"L","R"}) do
 overlay("r50_lower"..side,"Lower"..side)
 overlay("r50_upper"..side,"Upper"..side)
 overlay("r50_tie"..side,"Tie"..side)
 overlay("r50_spring"..side,"Spring")
 overlay("r50_leaf"..side,"Leaf")
 overlay("r50_link"..side,"Link")
 overlay("r50_caliper"..side,"Cast")
 overlay("r50_raceCaliper"..side,"Big")
end
overlay("r6lower1","Arm")
overlay("r6upper1","Arm")
overlay("r6tie1","Tie")
overlay("r6cylinder1","Cup")
for i=1,2 do
 overlay("r6caliper"..i,"Pot")
 overlay("r6leaf"..i,"Back")
end
overlay("r6leaf3","Link")
overlay("r6leafLH","Link")
for i=1,4 do overlay("r6spring"..i,"Coil") end
models.wear068Shoulder=true
function M.visual(model) return models[model] end
local aged,damaged={},{}
for i=1,2 do
 aged["r6disc"..i]="r80Rust"..i
 damaged["r6disc"..i]="r80Score"..i
 aged["r6caliper"..i]="r80stain1"
 damaged["r6caliper"..i]="r80stain2"
 aged["r80caliperL"..i]="r80stain1"
 damaged["r80caliperL"..i]="r80stain2"
end
for _,k in ipairs({"lower","upper","tie"}) do
 for _,side in ipairs({"L","R"}) do aged["r50_"..k..side]="r80aged"..k..side end
end
for _,k in ipairs({"r6hub1","r6rearHub1"}) do
 aged[k]="r80grease1";damaged[k]="r80grease2"
end
aged.r6rearHose1="r80flex1";damaged.r6rearHose1="r80flex2"
for _,suffix in ipairs({"","L"}) do
 aged["r6hose1"..suffix]="r80frontFlex1"..suffix;damaged["r6hose1"..suffix]="r80frontFlex2"..suffix
end
for i=1,3 do
 aged["r6drum"..i]="r80bell1";damaged["r6drum"..i]="r80bell2"
end
for _,side in ipairs({"L","R"}) do
 for axle,prefix in pairs({F="r50_shock",R="r50_rearShock"}) do
  aged[prefix..side]="gear1500"..axle..side.."Dust"
  damaged[prefix..side]="gear1500"..axle..side.."Oil"
 end
end
for _,t in ipairs({aged,damaged}) do for _,tag in pairs(t) do models[tag]=true end end
function M.level1(model) return cond180.mesh(model,1) end
function M.variant(model,wear)
 -- A listed shape carries its own dirt and damage, no overlay on top.
 local worse=cond180.pick(model,wear)
 if worse~=model then return worse end
 if wear<65 then return model,wear>=25 and aged[model] or nil end
 if damaged[model] then return model,damaged[model] end
 return replace[model] or model,detail[model]
end

-- Use the same camera distance, wheel rotation and FOV handling as the
-- engine parts. Orient the swept faces broadside, regardless of wear.
function M.inspect(S,o,p,q,wear)
 local running=o.run500 or o.part090 and o.part090.owner and o.part090.corner and o.part090.kind~="plug"
 if not running and o.sku120~="m4fuelFilter1" and o.sku120~="m4fuelFilter2" then return p,q end
 if not S.inspect105 then S.turn510=nil;return p,q end
 local model=o.model
 local art=detail[model] or replace[model]
 local part=art and art:sub(8)
 local view,shift,face
 if not running then view="serviceSmall"
 elseif not part then return p,q
 elseif part:find("^Tie") or part=="Arm" or part:find("^Lower") or part:find("^Upper") or part=="Link" then
  view="serviceDamper"
 elseif part=="Leaf" or part=="Back" then return p,q
 elseif part=="Cup" or part=="Cast" or part=="Big" or part=="Pot" then view="servicePad"
 elseif part:find("^Pad") then view="servicePad"
 elseif part=="Hose" then view="serviceBrake";shift=vec3(-.1145,-.0302,.086)
 elseif part:find("Damper") or part=="Spring" or part=="Adjustable" or part=="Coilover" then
  view="serviceDamper"
  if model:find("^r6") then shift=vec3(0,0,.168) end
 elseif model=="r6rearHub1" then
  view="serviceDamper";shift=vec3(-.2415,0,0)
 else view="serviceBrake";face=true end
 local pos,rot=wear.inspect(S,o,view,o.yaw)
 if not pos then return p,q end
 if face then rot=quatFromEuler(0,0,math.pi*.43)*rot end
 if shift then pos=pos-rot*shift end
 return pos,rot
end

-- systems.fit120 saves the restriction on the removed unit. Replacing
-- its element at the empty cup clears the matching entry immediately.
models.wear513FilterDirty=true
models.wear513FilterBlocked=true
function M.filter(clog)
 if (clog or 0)>85 then return "wear513FilterBlocked" end
 if (clog or 0)>60 then return "wear513FilterDirty" end
end
function M.service(d,s,t,q,place)
 if s.fitted.fuelFilter>0 then
  local model=M.filter(s.clog)
  if model then
   local turns=3-(s.twist183 or 3) -- hangs with the loosened canister
   if turns>0 then place(model,t.fuelFilter-q*vec3(0,0,.003*turns),quatFromEuler(0,0,turns*1.8)*q,model)
   else place(model,t.fuelFilter,q,model) end
  end
 end
 local n=s.fitted.radiator
 if n>0 and cond180.broken(d,"cooling") and cond180.mesh("m4radiator"..n,4)=="m4radiator"..n and not (shadetree_systems and shadetree_systems.cool550 and shadetree_systems.cool550.fault(d,"radiator")) then place("wetTank",t.radiator,q,"wear513Tank") end
end

-- Bay 2 is a separate vehicle. A ticket carries the faults even before
-- testing. Clear each witness as soon as the corresponding part is changed.
local evidence={
 battery={"crud",.587,1.818,.795,3},ground={"crud",.433,1.818,.795,2},
 radiator={"TankStock",0,0,0,2},pumpBelt={"PumpBelt",0,1.56,.540,1},belt={"Belt",0,1.20,.750,1}
}
function M.customer(S,spawn,move,pose,origin)
 local active=S.evidence513
 if pose and S.job then
  local function show(id,a)
   -- Every ticket gets its own amount of crust, steady for that car.
   local model="wear513"..a[1]
   if a[1]=="crud" then model="crud120_"..(2+(S.job.ticket or 0)%2)..(a[2]<.5 and "a" or "b");id=id..model:sub(-2) end
   local key="bay513_"..id
   if not S.objects[key] then spawn(key,model) end
   move(key,origin+pose*vec3(a[2],a[3],a[4]),pose)
   active=active or {}
   active[key]=true
  end
  local e=S.job.physical090 and S.job.engine090
  if e and e.worn090 then
   -- Installed condition wins even when the player fitted a worse spare
   -- on a corner the customer did not originally complain about.
   for k in pairs(e.worn090) do
    local a=evidence[k]
    if k=="radiator" then a=cond180.mesh("bayRad090",2)=="bayRad090" and {"Tank",0,1.85,.437} or nil end
    if k=="bayGround" then a=e.turns.bayMinus==0 and {"crud",.433,1.710,.776} or evidence.ground end
    if a and not e.off[k] then show("090"..k,a) end
   end
  else
   for _,r in ipairs(S.job.faults) do
    local a=evidence[r.id]
    if a and not r.done and not (S.job.task==r.id and (S.job.phase or 0)>a[5]) then show(r.id,a) end
   end
  end
 end
 if active then
  for key,shown in pairs(active) do
   if shown then active[key]=false
   else
    if S.objects[key] then move(key,S.centre-vec3(0,0,32),S.rot) end
    active[key]=nil
   end
  end
  S.evidence513=next(active) and active or nil
 end
end

-- Missing and worn seals leave tracks at the same seats on a wet engine.
-- Head gasket seams and weathering are dry evidence and draw without oil.
function M.seep(S,spawn,move,q)
 require("stgCondition080").place(S,spawn,move,q)
 local d=S.data
 local b,t=d.bottom,d.top
 local wet=b and b.crank and b.pan and (b.oil or 0)>0 and S.mount
 if not wet and not S.seep513 then return end
 local any=false
 local function draw(name,on)
  local key="wear513"..name
  if on then
   if not S.objects[key] then spawn(key,key) end
   move(key,S.mount+q*vec3(0,0,-.379),q)
   any=true
  elseif S.objects[key] then
   move(key,S.bench-vec3(0,0,30),q)
  end
 end
 local covered=t and t.cover
 local c=shadetree_systems and shadetree_systems.cool550
 local front=wet and (b.frontSeal==false or c and c.fault(d,"frontSeal"))
 draw("Front",front and not covered)
 draw("Covered",front and covered)
 draw("Rear",wet and (b.rearSeal==false or c and c.fault(d,"rearSeal")))
 draw("Timing",wet and covered and (t.seal==false or c and c.fault(d,"seal")))
 S.seep513=any
end
return M

