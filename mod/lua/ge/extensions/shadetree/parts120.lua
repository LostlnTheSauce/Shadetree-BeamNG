-- One loose object per purchased variant. The engine's fitted slots remain
-- authoritative for physics. Neither laptop selection nor an empty socket
-- can turn a stock item into an upgrade.
local M={}
local spare090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local wear513=extensions and require("stgServiceWear513")
local specs={}
local kits={}
local wet={bottle="Trunk bottle",plate="Wet plate",blue="Nitrous solenoid",red="Fuel solenoid",line="Blue feed",feedT="Fuel tee",switch="Switch panel"}
local roots={{"base","Base","Blower manifold"},{"size","Case1","Cascade 6-71",1,"staged","s1"},
 {"size","Case2","Cascade 8-71",2,"staged","s2"},{"size","Case3","Cascade 177",3,"staged","s3"},
 {"crank","Crank1","32T crank",1,"lower"},{"crank","Crank2","40T crank",2,"lower","drive"},
 {"upper","Snout1","44T snout",1,"top","large"},{"upper","Snout2","38T snout",2,"top","quick"},
 {"upper","Snout3","177 street snout",3,"top3","s3"},{"upper","Snout4","177 hot snout",4,"top3","small"},
 {"belt","Belt","Gilmer belt"},{"idler","Idler","Belt idler"},{"adapter","Adapter","Carb adapter"},
 {"second","Front","Front four-barrel",nil,nil,"large"},{"rail","Rail","Fuel distribution block",nil,nil,"large"},
 {"scoop","Scoop","Air scoop"}}
function kits.parts120(d)
 local p=d.performance
 local a={}
 if not p then return a end
 if shadetree_performance.packages090 then shadetree_performance.packages090(p,a) end
 local function add(id,label,model,on,field,variant)
  a[#a+1]={kind="performance",id=id,model=model,key=model,label=label,installed=on,owned=true,field=field,variant=variant}
 end
 if p.kit then
  for _,k in ipairs(shadetree_performance.items) do
   if k~="bottle" or p.exchange090~="returned" then add(k,wet[k],k=="line" and "p5lineLoose120" or "p5"..k,p[k]) end
  end
  if p.exchange090 then
   a[#a+1]={kind="performance",id="bottle",key="p9exchange",model="p5bottle",label="Full nitrous bottle   /   10 lb",installed=false,owned=true,exchange090=true}
  end
  if p.n120 then
   local x=require("power120")
   for _,r in ipairs(x.parts) do
    if p.n120.owned[r[1]] and shadetree_bounds1000[r[5]] then add("n2"..r[1],r[2],r[5],p.n120[r[1]]) end
   end
  end
 end
 local b=p.roots
 if b then
  for _,r in ipairs(roots) do
   local need=r[6]
   if not need or b.owned[need] or need=="large" and (b.owned.s1 or b.owned.s2) then
    add("r6"..r[1],r[3],"r6"..r[2],b[r[1]]==(r[4] or true),r[5],r[4])
   end
  end
 end
 return a
end
function kits.fit120(d,r,on)
 local p=d.performance
 local b=p.roots
 if on and (r.id=="plate" or r.id=="r6base") and shadetree_street120 and shadetree_street120.rise(d)>0 then return false,"Lift the spacer first" end
 if on and r.id=="r6upper" and ((b.size==3)~=(r.variant>2)) then return false,"Choose a snout matching the blower case" end
 if r.id:match("^n2") and on then
  local x=require("power120")
  local k=r.id:sub(3)
  if p.n120.loose[k] then return x.fitHeld(d,k) end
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
  for k in pairs(wet) do if p[k] then out[k]=t[k] end end
  for _,k in ipairs({"valve","coupling230","jet","fuel"}) do out[k]=t[k] end
  if p.n120 then
   for k,r in pairs(require("power120").loose) do
    if p.n120[k] and shadetree_bounds1000[r.model] then out["n2"..k]=t["n2"..k] end
   end
  end
 end
 if p.roots then
  for _,r in ipairs(roots) do
   local k="r6"..r[1]
   if p.roots[r[1]]==(r[4] or true) then out[k]=t[k] end
  end
 end
 if next(out) then S.kitTargets120=out end
end
local function bolt(r,i) return "fix"..r.id..i end
local function uid(r) return "unit_"..r.key end
local function rows(d,only)
 local out={}
 for _,name in ipairs({"accessories","systems","efi120","street120","turbo130","kits"}) do
  local m=name=="kits" and shadetree_performance and kits or _G["shadetree_"..name]
  if m and m.parts120 and (not only or only==name) then
   for _,r in ipairs(m.parts120(d)) do
    r.provider=m
    for i in ipairs(r.bolts or {}) do
     local k=bolt(r,i)
     if not specs[k] then specs[k]={size=r.size or "1/2",torque=r.torque or 20,label=(r.title or r.label).." bolt "..i} end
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
 if key:match("^p%d") or key:match("^r6") then return "kits" end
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
 local b,i=id:match("^fixexhaust([12])([1-4])$")
 if b then return {size="9/16",torque=30,label="Exhaust bank "..b.." bolt "..i} end
 i=id:match("^fixauxstarter([12])$")
 if i then return {size="9/16",torque=50,label="Starter motor bolt "..i} end
end
function M.spec(id) return specs[id] or fixed(id) end
function M.level(d,id)
 if not d.bay1000 then return end
 for _,r in ipairs(rows(d,provider(id:sub(4)))) do
  if r.installed then
   for i in ipairs(r.bolts or {}) do
    if bolt(r,i)==id then return d.bay1000.stops120 and d.bay1000.stops120[id] or 3 end
   end
  end
 end
end
function M.turn(d,id,delta)
 local n=M.level(d,id)
 if not n or d.service.stage=="hoist" then return false,"Mount unavailable" end
 if delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 if n+delta<0 or n+delta>3 then return false,n==0 and "Already loose" or "Already tight" end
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
 for i in ipairs(r.bolts or {}) do if (t[bolt(r,i)] or 3)~=want then count=count+1 end end
 if count>0 then return r.label.."   /   "..count..(count==1 and " bolt" or " bolts")..(want==0 and " still attached" or " to tighten") end
end
function M.fault(d,ignition)
 if not (d.bay1000 and d.bay1000.stops120) then return end
 for _,r in ipairs(rows(d)) do
  if r.installed then
   local why=pending(d,r,3)
   if why and ignition and r.id=="auxfan" then
    local engaged=true
    for i in ipairs(r.bolts) do if (d.bay1000.stops120[bolt(r,i)] or 3)<2 then engaged=false end end
    if engaged then why=nil end
   end
   if why then return why end
  end
 end
end
-- BeamNG applies inverse quaternion rotation: forward tips the hex to local
-- +Y, side tips it to local +X (manifold flange faces away from the head).
local function point(r,p,q,o,n)
 local lift=(3-n)*.004
 local delta=r.side and vec3(1,0,0) or r.forward and vec3(0,1,0) or vec3(0,0,1)
 local a=p+q*(vec3(o[1],o[2],o[3])+delta*lift)
 local rot=r.side and quatFromEuler(0,-math.pi/2,0)*q or r.forward and quatFromEuler(math.pi/2,0,0)*q or q
 return a,quatFromEuler(0,0,n*1.5)*rot,a+q*(delta*.008)
end
-- Reusing the shell's transform keeps fan hardware attached during spin.
function M.hardware(S,r,p,q,part,hidden)
 local b=S.data.bay1000
 if not b then return end
 for i,o in ipairs(r.bolts or {}) do
  local id=bolt(r,i)
  if p then
   local x,a,tip=point(r,p,q,o,b.stops120 and b.stops120[id] or 3)
   part(id,"hex105",x,a)
   if S.service and S.data.service.stage~="hoist" then S.serviceTargets[id]=tip end
  elseif S.objects["svc_"..id] then part(id,"hex105",hidden,q) end
 end
end
function M.efiHardware(S,q,part,hidden,provider)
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
 local r=presentations[v]
 if r==nil then
  local row=find(d,v.sku120)
  r=row and row.bolts and row or false
  presentations[v]=r
 end
 if not r or r.id=="battery" then return end
 if r.id=="auxpump" then show("bracket"..id,"pumpBracket120",p,q) end
 for i,o in ipairs(r.bolts or {}) do
  local x,a=point(r,p,q,o,0)
  show("fix"..id.."_"..i,"hex105",x,a)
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
 if r.id=="auxline230" then
  -- Seat on both hooks of the existing wood tray. Never stack on a player's part.
  v.x,v.y,v.z=4.2413,1.95,.9224
  for _,other in pairs(b.items) do
   if math.abs(other.x-v.x)<(v.w+other.w)*.5+.01 and math.abs(other.y-v.y)<(v.l+other.l)*.5+.01 and other.z+other.h>v.z and other.z<v.z+v.h then
    if not shadetree_bay1000.recover120(b,v) then return end
    break
   end
  end
 elseif not shadetree_bay1000.recover120(b,v) then return end
 b.items[uid(r)]=v
 return v
end
-- Run on first entry, after a purchase and before save, never in a draw loop.
-- Pre-0.12 saves can have empty slots, a paid upgrade, and a loose header
-- with an old minor id. Preserve existing shelf coordinates across migration.
function M.reconcile(d,S,stock170)
 local b=shadetree_bay1000.bag120(d)
 if b.stops120 then b.stops120.fixbattery1=nil end
 if shadetree_accessories and shadetree_accessories.migrate230 then shadetree_accessories.migrate230(d) end
 local ok=true
 -- 0.17.0: a newly owned unit ships in a delivery box instead of appearing on the shelf.
 local D=not stock170 and shadetree_delivery170
 local batch=D and D.begin(d)
 for _,r in ipairs(rows(d)) do
  local id=uid(r)
  if not r.installed and r.owned then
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
   if not r or o.sku120~=r.key or o.model~=r.model or o.minor or o.source or o.key or o.cargo or o.bundle then return false end
  end
 end
 if b.stops120~=nil then
  if type(b.stops120)~="table" then return false end
  for id,n in pairs(b.stops120) do
   if (not bolts[id] and id~="fixbattery1") or type(n)~="number" or n%1~=0 or n<0 or n>3 then return false end
  end
 end
 return true
end
local function change(S,r,on)
 local d=S.data
 if (r.stock230 or r.kind=="performance" or r.id:match("^turbo") or r.id=="efiPump" or r.id=="efiHarness" or r.id=="radiator") and d.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
  local v=shadetree_workshop.lastVitals()
  if v and (not v.id or v.id==d.serial) and (v.rpm or 0)>450 then return false,"Shut engine off first" end
 end
 local b=d.bay1000
 if not on then
  local why=shadetree_battery130 and r.id=="battery" and shadetree_battery130.check(d,"battery") or pending(d,r,0)
  if why then return false,why end
 end
 if not on and r.kind=="surgery" and r.id:match("^exhaust") and shadetree_turbo130 and shadetree_turbo130.has(d,"turboHot130") then
  return false,"Remove the turbo collector bridge first"
 end
 local ok,msg=r.provider.fit120(d,r,on)
 if not ok then return false,msg end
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
 local r=slot(d,kind,id)
 if kind=="performance" and d.performance then
  local p=d.performance
  local shots=shadetree_performance.shot
  local fill=string.format("%.1f/10 lb   /   %d shot   /   %s",p.lb,shots[p.jet],p.open and "Open" or "Closed")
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
   local why=d.bay1000 and pending(d,r,0)
   return why or r.label.."   /   E   Remove"
  end
  return (r.title or r.label).."   /   "..(r.owned and "Bring matching part" or "Order at laptop")
 end
end
function M.act(S,kind,id,delta)
 local d=S.data
 if not d.bay1000 then return end
 if kind=="service" and not id:match("^aux") and not id:match("^efi") and not id:match("^turbo") and not id:match("^street") then return end
 if kind=="surgery" and not id:match("^exhaust") then return end
 if kind~="service" and kind~="maintenance" and kind~="surgery" and kind~="performance" then return end
 local r=slot(d,kind,id)
 if not r then return end
 if r.package090 then return false,"Bring the matching set to the mount" end
 if S.grip10 or S.hand or S.carry then return false,"Set down the part first" end
 if delta~=0 then
  if kind=="performance" or id=="regulator" and r.installed then return end
  return false,"Use E at the part"
 end
 if not r.installed then
  if id=="fuelFilter" and d.systems and d.systems.element then return shadetree_systems.act(d,id,0) end
  return false,r.owned and "Pick up a matching part first" or "Order at laptop"
 end
 local b=d.bay1000
 local o=create(b,r)
 if not o then return false,"Clear space on the back shelves" end
 local ok,msg=change(S,r,false)
 if not ok then b.items[uid(r)]=nil;return false,msg end
 spare090.detach(d,o)
 S.grip10=uid(r)
 if r.id=="battery" and shadetree_battery130 then return true,"Battery   /   E on the orange charger to dock" end
 return true,r.label.."   /   In hand"
end
function M.mountHint(S,o)
 local tips={auxLine230="E at the brass union above the fuel pump",auxBelt="E between the crank and alternator pulleys",p5plate="Lift the carb or EFI body. Aim at the single 4V flange.",
  p5blue="Blue solenoid   /   Left edge of the wet plate",p5red="Red solenoid   /   Right edge of the wet plate",
  p5line="Follow the blue feed to the union beside the engine",p5feedT="Aim at the brass tee beside the fuel line",
  p5bottle="Open the trunk and aim at the bottle cradle",p9exchange="Open the trunk and aim at the bottle cradle"}
 if o.sku120=="p5bottle" and S.data.performance.exchange090 then return "Return at delivery pallet   /   Hold Alt I and press E twice" end
 if tips[o.sku120] then return tips[o.sku120] end
 if o.sku120~="p5switch" then return end
 if S.data.service.stage~="vehicle" then return "Put the V8 back in the car first" end
 return "Driver's door open, below the dash right of the steering column"
end
function M.target(S,o,eye,f)
 local r=find(S.data,o.sku120)
 if not r then return end
 local points=({service=S.serviceTargets,surgery=S.surgeryTargets,maintenance=S.maintenanceTargets,performance=S.diagnosisTargets})[r.kind]
 local p=points and points[r.id]
 if not p then return end
 local v=p-eye;local t=v:dot(f)
 if t<.02 or t>2.25 or (v-f*t):length()>.15 then return end
 local current=slot(S.data,r.kind,r.id)
 local why=not r.package090 and current and current.installed and ("Remove "..current.label.." first") or nil
 if r.exchange090 and S.data.performance.exchange090~="returned" then why="Return the old bottle at the delivery pallet first" end
 return p,why,r
end
function M.fit(S,r)
 local d=S.data
 local b=d.bay1000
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
 b.items[S.grip10]=nil;S.grip10=nil
 if r.id=="auxline230" then return true,d.service.stage=="vehicle" and "Pump end seated   /   E at carb union with 5/8 in spanner" or "Pump end seated   /   Connect carb after lowering the engine into the car" end
 if exchange then return true,"Bottle exchanged   /   10 lb"..(d.performance.free230 and "   /   E on blue union to connect" or "") end
 if r.id=="battery" and shadetree_battery130 then return true,"Battery seated   /   Red clip first, then black" end
 return true,pending(d,r,3) or r.label.." fitted"
end
function M.spare090(S,r,o)
 local d=S.data
 local b=d.bay1000
 if not o.part090 or o.part090.owner or o.model~=r.key or b.items[S.grip10]~=o then return false,"Check the part" end
 local current=slot(d,r.kind,r.id)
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
return M
