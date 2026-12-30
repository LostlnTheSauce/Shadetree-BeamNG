-- One loose object per purchased variant. The engine's fitted slots remain
-- authoritative for physics. Neither laptop selection nor an empty socket
-- can turn a stock item into an upgrade.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local M={}
local spare090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local wear513=extensions and require("stgServiceWear513")
local mount180=extensions and require("stgMount180") or dofile("mod/lua/common/stgMount180.lua")
M.mount180=mount180
local bay186=extensions and require("stgBay186") or dofile("mod/lua/common/stgBay186.lua")
M.bay186=bay186
local track186=extensions and require("stgTrack186") or dofile("mod/lua/common/stgTrack186.lua")
M.track186=track186
local blower186=extensions and require("stgBlower186") or dofile("mod/lua/common/stgBlower186.lua")
M.blower186=blower186
local wet186=extensions and require("stgNitrous186") or dofile("mod/lua/common/stgNitrous186.lua")
local specs={}
local kits={}
function kits.parts120(d)
 local p=d.performance
 local a={}
 if not p then return a end
 if shadetree_performance.packages090 then shadetree_performance.packages090(p,a) end
 local function add(id,label,model,on,field,variant)
  local r={kind="performance",id=id,model=model,key=model,label=label,installed=on,owned=true,field=field,variant=variant}
  a[#a+1]=r
  return r
 end
 if p.kit then
  wet186.rows(d,add)
  if p.exchange090 then
   a[#a+1]={kind="performance",id="bottle",key="p9exchange",model="p5bottle",label="Full nitrous bottle   /   10 lb",installed=false,owned=true,exchange090=true}
   wet186.dress(p,a[#a])
  end
  if p.n120 then
   local x=require("power120")
   for _,r in ipairs(x.parts) do
    if p.n120.owned[r[1]] and shadetree_bounds1000[r[5]] then wet186.dress(p,add("n2"..r[1],r[2],r[5],p.n120[r[1]])) end
   end
  end
 end
 blower186.rows(d,add)
 return a
end
function kits.fit120(d,r,on)
 local p=d.performance
 local b=p.roots
 if r.wet186 then
  local why=wet186.block(d,r.wet186,on)
  if why then return false,why end
  return wet186.set(d,r.wet186,on,r.exchange090)
 end
 if r.r186 then
  local why=blower186.block(d,r.r186,on,r.variant,r.spare186)
  if why then return false,why end
 end
 local old
 if on and r.field then old=b[r.field];b[r.field]=r.variant end
 local ok,msg=shadetree_performance.use(d,r.id,0,r.exchange090)
 if not ok and on and r.field then b[r.field]=old end
 return ok,msg
end
-- Diagnosis publishes mount positions in both direct and focused work.
-- Empty sockets stay selectable with the corresponding part in hand.
function M.kitTargets(S)
 local t,p=S.diagnosisTargets,S.data.performance
 S.kitTargets120=nil
 if not t or not p or not shadetree_performance then return end
 local out={}
 if p.kit then
  for _,r in ipairs(wet186.all) do if wet186.on(p,r[1]) then out[r[1]]=t[r[1]] end end
  for k in pairs(wet186.addons) do if wet186.on(p,k) then out[k]=t[k] end end
  for _,k in ipairs({"valve","coupling230","wireP","wireS","wireT","arm","retard","mode","n2heat","n2button","n2ramp"}) do out[k]=t[k] end
 end
 if p.roots then
  for _,s in ipairs(blower186.shapes(p.roots)) do
   local k="r6"..s[1]
   out[k]=out[k] or t[k]
  end
 end
 if next(out) then S.kitTargets120=out end
end
-- The turbo kit brings its own seats and rules, the blower kit has the others.
local function kitOf(r) return r.kit186 or blower186 end
local function bolt(r,i) return "fix"..r.id..i end
local function uid(r) return "unit_"..r.key end
local function rows(d,only)
 local out={}
 for _,name in ipairs({"accessories","systems","efi120","street120","turbo130","kits","mount180","bay186","track186"}) do
  local m=name=="mount180" and mount180 or name=="bay186" and bay186 or name=="track186" and track186 or name=="kits" and shadetree_performance and kits or _G["shadetree_"..name]
  if m and m.parts120 and (not only or only==name) then
   for _,r in ipairs(m.parts120(d)) do
    r.provider=m
    for i in ipairs(r.bolts or {}) do
     local k=bolt(r,i)
     -- A 177 and a 6-71 share seats but not wrench sizes.
     local o=r.r186 and r.bolts[i]
     if o and (r.installed or not specs[k]) then specs[k]=o
     elseif not specs[k] then specs[k]={size=r.size or "1/2",torque=r.torque or 20,label=r.each and bay186.spec(k).label or (r.title or r.label).." bolt "..i} end
    end
    out[#out+1]=r
   end
  end
 end
 return out
end
local function provider(key)
 if key:match("^aux") or key:match("^exhaust") then return "accessories" end
 if key:match("^m4") then return "systems" end
 if key:match("^efi") then return "efi120" end
 if key:match("^turbo") then return "turbo130" end
 if key:match("^street") then return "street120" end
 if key:match("^p%d") or key:match("^r6") or wet186.owns(key) then return "kits" end
 if key:match("^bay") then return "bay186" end
 if key:match("^track") then return "track186" end
 if key:match("^mount") or key:match("^rubber") then return "mount180" end
end
local function find(d,key)
 for _,r in ipairs(rows(d,provider(key))) do if r.key==key then return r end end
end
local function slot(d,kind,id)
 local empty
 local owner=kind=="surgery" and "accessories" or kind=="maintenance" and "systems" or kind=="performance" and "kits" or provider(id)
 for _,r in ipairs(rows(d,owner)) do
  if r.kind==kind and r.id==id then
   if r.installed then return r end
   if not empty or r.owned and not empty.owned then empty=r end
  end
 end
 return empty
end
-- Manifold and starter bolts are named before any row pass so a reloaded
-- save can inspect or turn them on the first frame.
local function fixed(id)
 local neck=id:match("^fixthermostat([12])$")
 if neck then return {size="1/2",torque=20,label="Thermostat bolt "..neck} end
 neck=id:match("^fixradiator([12])$")
 if neck then return {size="1/2",torque=15,label="Radiator bolt "..neck} end
 local b,i=id:match("^fixexhaust([12])([1-4])$")
 if b then return {size="9/16",torque=30,label="Exhaust bank "..b.." bolt "..i} end
 i=id:match("^fixauxpulley([1-3])$")
 if i then return {size="9/16",torque=40,label="Crank pulley bolt "..i} end
 i=id:match("^fixauxstarter([12])$")
 if i then return {size="9/16",torque=50,label="Starter motor bolt "..i} end
end
function M.spec(id) return specs[id] or fixed(id) or bay186.spec(id) or track186.spec(id) end
function M.level(d,id)
 if not d.bay1000 then return end
 if id:match("^fixtrack") then return track186.level(d,id) end
 for _,r in ipairs(rows(d,(id:match("^fixthermostat") or id:match("^fixradiator")) and "systems" or provider(id:sub(4)))) do
  if r.installed then
   for i in ipairs(r.bolts or {}) do
    if bolt(r,i)==id then return d.bay1000.stops120 and d.bay1000.stops120[id] or 3 end
   end
  end
 end
end
-- The blower's crank pulley sits over the bolts of the V-belt pulley.
local function under186(d,id)
 local b=d.performance and d.performance.roots
 return b and b.crank>0 and id:sub(1,12)=="fixauxpulley"
end
function M.turn(d,id,delta)
 local n=M.level(d,id)
 if not n or d.service.stage=="hoist" then return false,"Mount unavailable" end
 if delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 if under186(d,id) then return false,"The blower crank pulley covers it" end
 if n+delta<0 or n+delta>3 then return false,n==0 and "Already loose" or "Already tight" end
 if id:match("^fixtrack") then return track186.turn(d,id,delta) end
 local b=d.bay1000
 b.stops120=b.stops120 or {}
 if n+delta==3 then
  b.stops120[id]=nil
  if not next(b.stops120) then b.stops120=nil end
 else b.stops120[id]=n+delta end
 return true,M.spec(id).label.."   "..(n+delta).."/3"
end
local function pending(d,r,want)
 local t=d.bay1000.stops120 or {}
 local count=0
 for i,o in ipairs(r.bolts or {}) do if (t[bolt(r,i)] or 3)~=want and not (o.keep and want==0) then count=count+1 end end
 if count>0 then return r.label.."   /   "..count..(count==1 and " bolt" or " bolts")..(want==0 and " still attached" or " to tighten") end
end
-- On the bench this lists whatever is not tight yet. A car in the bay never
-- refuses to start over a loose bolt: what is loose rattles, leaks or slips
-- (see M.slack). Only a starter that hangs off its bolts cannot reach the ring.
function M.fault(d,ignition)
 if not (d.bay1000 and d.bay1000.stops120) then return end
 for _,r in ipairs(rows(d)) do
  if r.installed then
   if not ignition then
    local why=not r.soft and pending(d,r,3)
    if why then return why end
   elseif r.id=="auxstarter" then
    for i in ipairs(r.bolts or {}) do if (d.bay1000.stops120[bolt(r,i)] or 3)<2 then return pending(d,r,3) end end
   end
  end
 end
end
-- Fitted parts with bolts that are not tight: id -> 0 (snug) to 1 (hand loose).
function M.slack(d)
 local stops,out=d.bay1000 and d.bay1000.stops120,{}
 if not stops then return out end
 for _,r in ipairs(rows(d)) do
  local n=r.bolts and #r.bolts or 0
  if r.installed and n>0 then
   local open=0
   for i=1,n do open=open+3-(stops[bolt(r,i)] or 3) end
   if open>0 then out[r.id]=open/(3*n) end
  end
 end
 return out
end
-- BeamNG applies inverse quaternion rotation: forward tips the hex to local
-- +Y, side tips it to local +X (manifold flange faces away from the head).
local function point(r,p,q,o,n)
 local lift=(3-n)*.004
 local side,forward=r.side or o.side,r.forward or o.forward
 -- A yaw turns a sideways hex round the compass, counted from +X.
 local yaw=o.yaw
 local delta=yaw and vec3(math.cos(yaw),math.sin(yaw),0) or side and vec3(1,0,0) or forward and vec3(0,1,0)
  or o.left and vec3(-1,0,0) or o.back and vec3(0,-1,0) or vec3(0,0,1)
 local a=p+q*(vec3(o[1],o[2],o[3])+delta*lift)
 local rot=yaw and quatFromEuler(0,-math.pi/2,0)*quatFromEuler(0,0,-yaw)*q or side and quatFromEuler(0,-math.pi/2,0)*q or forward and quatFromEuler(math.pi/2,0,0)*q
  or o.left and quatFromEuler(0,math.pi/2,0)*q or o.back and quatFromEuler(-math.pi/2,0,0)*q or q
 return a,quatFromEuler(0,0,n*1.5)*rot,a+q*(delta*.008)
end
-- Reusing the shell's transform keeps fan hardware attached during spin.
function M.hardware(S,r,p,q,part,hidden)
 local b=S.data.bay1000
 if not b then return end
 for i,o in ipairs(r.bolts or {}) do
  local id=bolt(r,i)
  local p,q=p,q
  if type(p)=="function" then p,q=p(o) end
  if p then
   local x,a,tip=point(r,p,q,o,b.stops120 and b.stops120[id] or 3)
   part(id,o.mesh or "hex105",x,a)
   if S.service and S.data.service.stage~="hoist" and not under186(S.data,id) and not wet186.trunkShut(S,id) then S.serviceTargets[id]=tip end
  elseif S.objects["svc_"..id] then part(id,o.mesh or "hex105",hidden,q) end
 end
end
function M.efiHardware(S,q,part,hidden,provider)
 -- The blower's bolts go up with the last of these calls.
 if not provider then blower186.hardware(S,q,part,hidden,S.data.performance and S.data.performance.roots and rows(S.data,"kits") or {},M.hardware) end
 if not provider and (S.wetHard186 or S.data.performance and S.data.performance.kit) then wet186.hardware(S,q,rows(S.data,"kits"),M.hardware,part,hidden) end
 -- Optional pump variants share their captive bolts. Draw each seat once.
 local seats={}
 for _,r in ipairs(rows(S.data,provider or "efi120")) do
  if r.bolts and (r.installed or not seats[r.id]) then seats[r.id]=r end
 end
 for _,r in pairs(seats) do
  M.hardware(S,r,r.installed and S.serviceTargets[r.id] or nil,q,part,hidden)
 end
end
local presentations=setmetatable({},{__mode="k"})
function M.loose(d,id,v,p,q,show)
 if wear513 and (v.sku120=="m4fuelFilter1" or v.sku120=="m4fuelFilter2") then
  local values=d.systems and d.systems.values120
  local mesh=wear513.filter(values and values[v.sku120])
  if mesh then show(mesh.."_"..id,mesh,p,q) end
 end
 if v.sku120 and v.sku120:match("^r6") then blower186.ride(id,v,p,q,show) end
 local r=presentations[v]
 if r==nil then
  local row=find(d,v.sku120)
  r=row and row.bolts and row or false
  presentations[v]=r
 end
 if not r or r.id=="battery" or r.id=="radiator" then return end
 if r.id=="auxpump" then show("bracket"..id,"pumpBracket120",p,q) end
 for i,o in ipairs(r.bolts or {}) do
  -- Some hardware belongs to the flange on the car, not to this piece.
  if not o.fixed186 then
   local x,a=point(r,p,q,o,0)
   show("fix"..id.."_"..i,o.mesh or "hex105",x,a)
  end
 end
end
function M.location(d,key)
 local o=d.bay1000 and d.bay1000.items["unit_"..key]
 if o then
  if shadetree_battery130 and shadetree_battery130.onPad(o) then return "On charger" end
  if o.chest095 and type(o.chest095)=="table" and o.chest095.n then return "Tool chest   /   Drawer "..o.chest095.n end
  if o.y>6.63 and o.z>.15 then return "Back shelves" end
  if o.z<.1 then return "Shop floor" end
  return "In bay"
 end
 local neck=key:match("^m4thermostat(%d)$")
 if neck and M.riding184(d.bay1000,tonumber(neck)) then return "On the removed intake" end
 if key=="r6Front" and blower186.plate195.riding(d.bay1000) then return "On the loose carb plate" end
 local shipped=shadetree_delivery170 and shadetree_delivery170.status(d,key)
 if shipped then return shipped end
 if d.bay1000 and d.bay1000.issued090 and d.bay1000.issued090[key] then return "Issued   /   Order a spare" end
 local r=find(d,key)
 if not r or not r.owned then return "In stock" end
 return r.installed and "Installed" or "Awaiting space"
end
function M.recover(d,key)
 local b=d.bay1000
 local id="unit_"..key
 local o=b and b.items[id]
 if not o then return false,"No loose part" end
 if shadetree_battery130 and shadetree_battery130.onPad(o) then return false,"Lift the battery from the orange charger" end
 if o.chest095 and type(o.chest095)=="table" and o.chest095.n then return false,"Open drawer "..o.chest095.n.." on the rolling chest" end
 if not shadetree_bay1000.recover120(b,o,id) then return false,"Clear space on the back shelves" end
 o.yaw=0
 return true,o.label.."   /   "..M.location(d,key)
end
local function create(b,r)
 local v=shadetree_bay1000.item120(r.model,r.label)
 v.sku120=r.key
 if r.id=="auxbelt230" then v.material="rubber" end
 if not shadetree_bay1000.recover120(b,v) then return end
 b.items[uid(r)]=v
 return v
end
function M.riding184(b,n)
 for _,o in pairs(b and b.items or {}) do if o.neck184 and o.neck184.n==n then return o end end
end
-- Unbolted from an intake on the bench, straight into the hand.
function M.freeNeck184(d,o)
 local r=find(d,"m4thermostat"..o.neck184.n)
 local b=d.bay1000
 if not r or not b.items[uid(r)] and not create(b,r) then return end
 o.neck184=nil
 return uid(r)
end
function M.freeSpacer192(d,o,rise)
 local s=d.catalog900 and d.catalog900.street
 local r=find(d,"streetSpacer")
 if not s or not s.spacer or not r or d.loc.dual==0 then return end
 s.spacer=false
 local v=d.bay1000.items[uid(r)] or create(d.bay1000,r)
 if not v then s.spacer=true;return end
 v.x,v.y,v.z,v.yaw=o.x,o.y,o.z+rise,o.yaw
 v.rx,v.ry,v.rz=v.x,v.y,v.z
 return v
end
-- Run on first entry, after a purchase and before save, never in a draw loop.
-- Pre-0.12 saves can have empty slots, a paid upgrade, and a loose header
-- with an old minor id. Preserve existing shelf coordinates across migration.
function M.reconcile(d,S,stock170)
 local b=shadetree_bay1000.bag120(d)
 blower186.migrate(d,S)
 wet186.migrate(d)
 if shadetree_turbo130 and shadetree_turbo130.kit186 then shadetree_turbo130.kit186.migrate(d) end
 -- Older games left the thermostat floating in space after lifting the
 -- manifold. Recover the original on the shelf without creating a shipment.
 if d.loc and shadetree_systems and not shadetree_assembly.manifold(d) and (not d.systems or d.systems.fitted.thermostat>0) then
  local sys=d.systems or shadetree_systems.new()
  local r=slot(d,"maintenance","thermostat")
  if r and r.installed then
   if not b.items[uid(r)] and not create(b,r) then return false end
   d.systems=sys
   sys.fitted.thermostat,sys.links.upperHose=0,false
   if sys.clamp550 then sys.clamp550.upperHose=nil end
   if b.stops120 then b.stops120.fixthermostat1,b.stops120.fixthermostat2=nil,nil end
   sys.revision=sys.revision%1000000000+1
  end
 end
 if b.stops120 then b.stops120.fixbattery1=nil end
 bay186.tidy(d)
 if shadetree_accessories and shadetree_accessories.migrate230 then shadetree_accessories.migrate230(d) end
 if shadetree_accessories and shadetree_accessories.line117 then shadetree_accessories.line117(d,S) end
 local ok=true
 -- 0.17.0: a newly owned unit ships in a delivery box instead of appearing on the shelf.
 local D=not stock170 and shadetree_delivery170
 local batch=D and D.begin(d)
 if not blower186.ship(d,batch) then ok=false end
 if batch and shadetree_turbo130 and shadetree_turbo130.kit186 then shadetree_turbo130.kit186.ship(d,batch) end
 for _,r in ipairs(rows(d)) do
  local id=uid(r)
  if r.id=="thermostat" and M.riding184(b,r.variant) then
   -- Still bolted to an intake that is off the engine.
   b.items[id]=nil
  elseif r.r186=="second" and blower186.plate195.riding(b) then b.items[id]=nil
  elseif not r.installed and r.owned then
   if not b.items[id] and r.kind=="surgery" then
    for k,v in pairs(b.items) do
     if v.minor and v.minor.kind==r.kind and v.minor.id==r.id and v.model==r.model then
      v.minor=nil;v.sku120=r.key
      b.items[k]=nil;b.items[id]=v
      if S and S.grip10==k then S.grip10=id end
      break
     end
    end
   end
   local issued=b.issued090 and b.issued090[r.key]
   if not issued and not b.items[id] and not (batch and not r.stock230 and D.hold(batch,r)) and not create(b,r) then ok=false end
   local loose=r.alt and b.items[id]
   if loose and loose.model~=r.model then
    -- The 177 has its own shorter carb plate and scoop.
    local v=shadetree_bay1000.item120(r.model,r.label)
    loose.model,loose.w,loose.l,loose.h=v.model,v.w,v.l,v.h
   end
   if b.items[id] and r.kind=="performance" and r.id:match("^n2") then
    local x=require("power120")
    x.take(d,r.id:sub(3))
   end
  else
   b.items[id]=nil
   if S and S.grip10==id then S.grip10=nil end
  end
 end
 if batch then D.finish(batch,S) end
 return ok
end
function M.valid(d)
 local b=d.bay1000
 if not b then return true end
 if not spare090.validUnits(b) then return false end
 local parts,bolts={},{}
 for _,r in ipairs(rows(d)) do
  if r.owned and not r.installed then parts[uid(r)]=r end
  if r.installed then for i in ipairs(r.bolts or {}) do bolts[bolt(r,i)]=true end end
 end
 for id,o in pairs(b.items) do
  if o.sku120 or id:match("^unit_") then
   local r=parts[id]
   -- The blower manifold was a loose kit part until 1.8.6. See stgBlower186.migrate.
   if id=="unit_r6Base" and d.performance and d.performance.roots then r={key="r6Base",model="r6Base"} end
   if not blower186.plate195.valid(o) then return false end
   if not r or o.sku120~=r.key or o.model~=r.model and o.model~=r.alt or o.minor or o.source or o.key or o.cargo or o.bundle then return false end
  end
 end
 if b.stops120~=nil then
  if type(b.stops120)~="table" then return false end
  for id,n in pairs(b.stops120) do
   if (not bolts[id] and id~="fixbattery1" and not bay186.known(id)) or type(n)~="number" or n%1~=0 or n<0 or n>3 then return false end
  end
 end
 return true
end
local function change(S,r,on)
 local d=S.data
 if (r.stock230 or r.kind=="performance" or r.id:match("^turbo") or r.id=="efiPump" or r.id=="efiHarness" or r.id=="radiator" or r.id=="thermostat") and d.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
  local v=shadetree_workshop.lastVitals()
  if v and (not v.id or v.id==d.serial) and (v.rpm or 0)>450 then return false,"Shut engine off first" end
 end
 local b=d.bay1000
 if not on then
  if r.id=="thermostat" and d.service.stage=="vehicle" and d.systems and d.systems.links.upperHose then return false,"Release upper hose" end
  if r.id=="auxpulley" and d.performance and d.performance.roots and d.performance.roots.crank>0 then return false,"The blower crank pulley is bolted to it" end
  local why=shadetree_battery130 and r.id=="battery" and shadetree_battery130.check(d,"battery")
   or r.r186 and kitOf(r).block(d,r.r186,false) or pending(d,r,0)
  if why then return false,why end
  if r.id=="fuelFilter" and not (d.systems and d.systems.links.feed) and shadetree_systems.twist183(d)>0 then return false,"Unscrew the fuel filter first" end
 end
 if not on and r.kind=="surgery" and r.id:match("^exhaust") and shadetree_turbo130 and shadetree_turbo130.has(d,"turboHot130") then
  return false,"The turbo crossover is clamped to it"
 end
 local ok,msg=r.provider.fit120(d,r,on,S)
 if not ok then return false,msg end
 -- Forget the car's own bent beams with the part. Its damage stays on it.
 if not on and shadetree_crash410 and shadetree_crash410.done then
  local hit=r.id=="auxalt" and "alt" or r.id=="auxfan" and "fan" or r.id=="battery" and "battery"
  if hit then shadetree_crash410.done(d,hit) end
 end
 if r.bolts then
  b.stops120=b.stops120 or {}
  for i in ipairs(r.bolts) do b.stops120[bolt(r,i)]=on and 0 or nil end
  if not next(b.stops120) then b.stops120=nil end
 end
 if not on and r.kind=="performance" and r.id:match("^n2") then require("power120").take(d,r.id:sub(3)) end
 S.visualChange=true
 return true,msg
end
function M.label(d,kind,id)
 if kind=="performance" and wet186.live(d) and (wet186.title(id)) then
  local text=wet186.label(d,id)
  if text then return text end
  local r=slot(d,kind,id)
  return r and pending(d,r,0) or "E   Take off"
 end
 if kind=="service" and id:match("^track") then
  local text=track186.label(d,id)
  if text then return text end
 end
 if id=="turboInlet186" then return "Oil inlet on top of the turbo   /   E   Pour in fresh oil" end
 local r=slot(d,kind,id)
 if kind=="performance" and d.performance then
  local p=d.performance
  local shots=shadetree_performance.shot
  local fill=string.format("%.1f/10 lb   /   %d shot   /   %s",p.lb,(wet186.shots(p)),p.open and "Open" or "Closed")
  local lock=p.armed and "Disarm first" or p.open and "Close red valve first"
  if id=="valve" then
   local action=p.armed and "Disarm first" or p.open and "E   Close valve" or p.free230 and "E on blue union first" or not p.line and "Fit blue feed first" or "E   Open valve"
   return fill.."   /   "..action
  end
  if id=="coupling230" then return lock or not p.bottle and "Seat bottle first" or p.free230 and "E   Connect blue feed" or "E   Disconnect blue feed" end
  if id=="bottle" then
   local why=p.n120 and require("power120").blocks(p,id)
   local nextStep=lock or why or p.line and not p.free230 and "E on blue union first" or p.refill and "E   Lift for exchange" or "E   Lift bottle"
   return fill.."   /   "..nextStep
  end
  if id=="jet" or id=="fuel" then
   return (id=="jet" and "Nitrous" or "Fuel").." jet   /   "..shots[p[id]].." hp   /   "..(lock or (p.jet~=p.fuel and "Mismatch   /   " or "").."Scroll to swap")
  end
 end
 if r then
  if r.installed then
   if id=="thermostat" and d.service.stage=="vehicle" and d.systems and d.systems.links.upperHose then return "Thermostat   /   Release upper hose" end
   if id=="fuelFilter" and shadetree_systems.twist183(d)>0 then return shadetree_systems.label(d,id) end
   local own=r.kit186 and r.kit186.label(d,r)
   if own then return own end
   if r.r186 and not r.kit186 then
    local b=d.performance.roots
    if r.r186=="belt" and b.wear<100 and b.tension>1 then return r.label.."   /   E   Push on it" end
    if r.r186=="idler" and blower186.stop(d,"idler",3)<2 then return r.label.."   /   Scroll   Slide the pulley" end
    if r.r186=="upper" and not b.belt and blower186.loose(d,"upper",1,#r.bolts)==0 then return r.label.."   /   Scroll   Turn by hand" end
    if r.r186=="crank" and blower186.loose(d,"crank",1,3)==0 then return r.label.."   /   Scroll   Turn the engine" end
    if r.r186=="rail" and blower186.loose(d,"rail",1,4)==0 then return r.label.."   /   Boost fuel +"..b.enrich.."   /   Scroll   Adjust" end
   end
   local why=d.bay1000 and (r.r186 and kitOf(r).block(d,r.r186,false) or pending(d,r,0))
   return why or r.label.."   /   E   Remove"
  end
  return (r.title or r.label).."   /   "..(r.owned and "Bring matching part" or "Order at laptop")
 end
end
function M.act(S,kind,id,delta)
 local d=S.data
 if not d.bay1000 then return end
 if kind=="service" and delta==0 and wet186.live(d) then
  local ok,msg=wet186.nut(d,id)
  if ok~=nil then return ok,msg end
 end
 if kind=="performance" and delta~=0 and wet186.live(d) then
  local ok,msg=wet186.scroll(d,id,delta)
  if ok~=nil then return ok,msg end
 end
 if kind=="service" and not id:match("^aux") and not id:match("^efi") and not id:match("^turbo") and not id:match("^street") and not id:match("^rubber") and not id:match("^track") then return end
 if kind=="surgery" and not id:match("^exhaust") then return end
 if kind~="service" and kind~="maintenance" and kind~="surgery" and kind~="performance" then return end
 if kind=="service" and id:match("^track") then
  local ok,msg=track186.act(S,id,delta)
  if ok~=nil then return ok,msg end
 end
 if id=="turboInlet186" then
  if S.grip10 or S.hand or S.carry then return false,"Set down the part first" end
  return shadetree_turbo130.prime(S,delta)
 end
 local r=slot(d,kind,id)
 if not r then return end
 if id=="auxline230" then return false,"The fuel line stays with its pump" end
 if r.package090 then return false,"Bring the matching set to the mount" end
 if S.grip10 or S.hand or S.carry then return false,"Set down the part first" end
 if r.kit186 and r.installed then
  if delta~=0 then return r.kit186.scroll(S,r.r186,delta) end
  local ok,msg=r.kit186.use(S,r)
  if ok~=nil then return ok,msg end
 elseif r.r186 and r.installed then
  if delta~=0 then return blower186.scroll(S,r.r186,delta) end
  if r.r186=="belt" and d.performance.roots.tension>1 and d.performance.roots.wear<100 then return blower186.push(S) end
 end
 if delta~=0 then
  if kind=="performance" or (id=="regulator" or id=="fuelFilter") and r.installed then return end
  return false,"Use E at the part"
 end
 if not r.installed then
  if id=="fuelFilter" and d.systems and d.systems.element then return shadetree_systems.act(d,id,0) end
  return false,r.owned and "Pick up a matching part first" or "Order at laptop"
 end
 local b=d.bay1000
 local o=create(b,r)
 if not o then return false,"Clear space on the back shelves" end
 -- 1.9.5: carbs still bolted to the plate come up with it.
 local load,undo
 if r.r186=="adapter" and not pending(d,r,0) then load,undo=blower186.plate195.lift(S) end
 local ok,msg=change(S,r,false)
 if not ok then
  if undo then undo() end
  b.items[uid(r)]=nil;return false,msg
 end
 if load then blower186.plate195.dress(o,load) end
 spare090.detach(d,o)
 if r.provider==mount180 then
  -- Mounts belong to the car, not to the engine whose shelf this is.
  spare090.releaseUnit(d,o)
  b.items[uid(r)]=nil
  S.grip10=shadetree_bay1000.key170(b)
  b.items[S.grip10]=o
  return true,r.label.."   /   In hand"
 end
 S.grip10=uid(r)
 if r.id=="battery" and shadetree_battery130 then return true,"Battery   /   E on the orange charger to dock" end
 return true,r.label.."   /   In hand"
end
function M.mountHint(S,o)
 if o.sku120 and (o.sku120:match("^r6") or o.sku120:match("^turbo")) then
  local r=find(S.data,o.sku120)
  if r then kitOf(r).outline(S,r) end
  return
 end
 local own=o.sku120 and (o.sku120:match("^p5") or o.sku120:match("^p12") or o.sku120=="p9exchange") and find(S.data,o.sku120)
 if own and own.wet186 then
  if o.sku120=="p5bottle" and S.data.performance.exchange090 then return "Return at delivery pallet   /   Hold Alt I and press E twice" end
  local c=core_camera
  wet186.outline(S,wet186.slot(S.data,own.wet186,S,c and c.getPosition(),c and c.getForward and c.getForward()))
  return wet186.carryTip(S,own.wet186)
 end
 if o.sku120 and o.sku120:match("^m4thermostat") then
  return shadetree_assembly.manifold(S.data) and "Seat on the round outlet at the front of the intake" or "Fit the intake manifold first"
 end
 if o.sku120=="auxBelt" then return "E between the crank and alternator pulleys" end
 return track186.hint(o.sku120)
end
function M.target(S,o,eye,f)
 local r=find(S.data,o.sku120)
 if not r then return end
 if r.r186 then
  local p,why,box=kitOf(r).seat(S,r,eye,f)
  if not p then return end
  local on=slot(S.data,r.kind,r.id)
  if on and on.installed then why=on.key==r.key and "Already fitted" or on.label.." is already there";box.near=nil end
  return p,why,r,box
 end
 if r.wet186 then
  local k=wet186.slot(S.data,r.wet186,S,eye,f)
  if k~=r.id then for _,x in ipairs(rows(S.data,"kits")) do if x.wet186==k then r=x;break end end end
  local p,why,box=wet186.seat(S,k,eye,f)
  if not p then return end
  local on=slot(S.data,r.kind,r.id)
  if on and on.installed then why=on.label.." is already there";box.near=nil
  elseif r.exchange090 and S.data.performance.exchange090~="returned" then why="Return the old bottle at the delivery pallet first";box.near=nil end
  return p,why,r,box
 end
 local points=({service=S.serviceTargets,surgery=S.surgeryTargets,maintenance=S.maintenanceTargets,performance=S.diagnosisTargets})[r.kind]
 local p=points and points[r.id]
 if not p or not aim130.mountClear(S,r.kind,r.id,eye,f,p) then return end
 local v=p-eye;local t=v:dot(f)
 local box=r.kind=="surgery" and S.bankSeats130 and S.bankSeats130[r.id]
 if box then
  if not aim130.ray(box,eye,f,.055) then return end
 elseif t<.02 or t>2.25 or (v-f*t):length()>.15 then return end
 local current=slot(S.data,r.kind,r.id)
 local why=not r.package090 and current and current.installed and ("Remove "..current.label.." first") or nil
 if r.exchange090 and S.data.performance.exchange090~="returned" then why="Return the old bottle at the delivery pallet first" end
 return p,why,r,box
end
function M.fit(S,r)
 local d=S.data
 local b=d.bay1000
 if r and r.wet186 and S.grip10~=uid(r) then wet186.regrip(S,r.key) end
 if not r or not r.owned or S.grip10~=uid(r) or not b.items[S.grip10] then return false,"Pick up a matching part first" end
 local current=slot(d,r.kind,r.id)
 if r.package090 then
  if not current or not current.installed or current.key==r.key or b.items[uid(current)] then return false,"Check the current set" end
  local ok,msg=shadetree_performance.install090(d,r)
  if not ok then return false,msg end
  local v=b.items[S.grip10]
  local old=shadetree_bay1000.item120(current.model,current.label)
  old.x,old.y,old.z,old.sku120=v.x,v.y,v.z,current.key
  b.items[S.grip10]=nil
  S.grip10=uid(current)
  b.items[S.grip10]=old
  S.visualChange,S.dirtyBench1000=true,true
  return true,msg.."   /   Old set in hand"
 end
 if current and current.installed then return false,"Remove "..current.label.." first" end
 local exchange=r.id=="bottle" and d.performance.refill and (r.exchange090 or not d.performance.exchange090)
 local ok,msg=change(S,r,true)
 if not ok then return false,msg end
 spare090.mount(d,b.items[S.grip10],r.key)
 local load=b.items[S.grip10].plate195
 b.items[S.grip10]=nil;S.grip10=nil
 if load then
  local on,why=blower186.plate195.seat(S,load)
  if not on then return false,why end
 end
 if r.spare186 then kitOf(r).swapBelt(d,r.spare186) end
 if r.r186 then return true,r.label.."   /   In place"..(r.bolts and "   /   Loose" or "") end
 if exchange then return true,"Bottle exchanged   /   10 lb".."   /   Loose" end
 if r.wet186 then return true,r.label.."   /   In place"..(r.bolts and "   /   Loose" or "") end
 if r.id=="battery" and shadetree_battery130 then return true,"Battery seated   /   Hold-down nuts and both clamps, 1/2 in" end
 if r.id=="fuelFilter" then return true,"Fuel filter started   /   Scroll up to tighten" end
 return true,pending(d,r,3) or r.label.." fitted"
end
function M.spare090(S,r,o)
 local d=S.data
 local b=d.bay1000
 if not o.part090 or o.part090.owner or o.model~=r.model or b.items[S.grip10]~=o then return false,"Check the part" end
 local current=slot(d,r.kind,r.id)
 if r.package090 then
  -- Matched sets trade places. The same set again needs no paperwork.
  if current and current.key==r.key then return true,"Sets swapped   /   Old set in hand" end
  local twin=b.items[uid(r)]
  if twin and (twin.haul390 or twin.dock130) then return false,"Collect and set down the other unit first" end
  local held=S.grip10
  local seq=b.next
  b.items[held]=nil
  if twin then b.items[uid(r)]=nil;b.items[held]=twin end
  o.sku120,b.items[uid(r)],S.grip10=r.key,o,uid(r)
  local ok,msg=M.fit(S,r)
  if ok then
   if twin then spare090.releaseUnit(d,twin) end
   if b.issued090 then b.issued090[r.key]=nil end
   return true,msg
  end
  o.sku120,b.items[uid(r)]=nil,twin
  b.items[held],b.next,S.grip10=o,seq,held
  return false,msg
 end
 if current and current.installed then return false,"Remove "..current.label.." first" end
 local old=b.items[uid(r)]
 if old and (old.haul390 or old.dock130) then return false,"Collect and set down the other unit first" end
 local ok,msg=change(S,r,true)
 if not ok then return false,msg end
 if old then
  spare090.releaseUnit(d,old)
  b.items[uid(r)]=nil
  b.items[shadetree_bay1000.key170(b)]=old
 end
 if r.id=="battery" then d.systems.charge=o.part090.charge or 100 end
 spare090.mount(d,o,r.key)
 b.items[S.grip10]=nil;S.grip10=nil
 return true,r.label.." fitted"
end
function M.shape186(d,o) 
 if o.sku120 and o.sku120:match("^turbo") and shadetree_turbo130 then return shadetree_turbo130.kit186.shape186(d,o) end
 return o.sku120 and blower186.shape(d,o)
end
return M
