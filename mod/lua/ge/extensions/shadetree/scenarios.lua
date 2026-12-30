-- Isolated careers share the physical garage address but never workshop files.
local M={}
local profiles={
 {"Original garage","Your existing workshop",0,"The original 353 save and its rack. Return here whenever you like."},
 {"Ran When Parked","Diagnosis",1200,"The seller swears it ran last winter. Check for fuel and spark and listen before buying any parts."},
 {"Project Car","Assembly",2500,"A rolling shell and a 353 long block on the stand. Finish the intake, fill the cooling system and fit the engine."},
 {"Basket Case","Full rebuild",3500,"A stripped casting on the stand. The rotating kit, stock cam and two bare heads are on the rack. Start with the crank."},
 {"Rough Runner","Runs, but badly",900,"You've got a Barstow that starts and drives, but it doesn't run worth a damn. What's wrong is different every new game. Track it down, fix it, then take it racing."},
 {"Sandbox","Open workshop",6500,"Start with a running car. Buy parts without spending cash and try as many builds as you like."},
 {"Bare Shell","Free build",6500,"Start with a stripped shell and a bare 353 on the stand. Stock parts are on the rack. Build the running gear on the lift or start with the crank. Orders are free."},
 -- 0.7.0 flagship careers. Milestones, mail and the ledger live in career700.
 {"Uncle Vic's Barstow","Won't start",1800,"It hasn't started in nine years, and the whole car has aged with it. Bring it back to life, then make it safe to drive. You get paid for reaching goals along the way."},
 {"Shop Truck","Buy a project",3200,"Only the shop truck and $3,200. Choose your first project on MotorMart, inspect it and bring it home."},
 {"From Scratch","Bare block   /   Guided build",1200,"Start with a bare 353 on the blue stand. Build the V8, lower it into the Barstow and hear it fire for the first time."}
}
local pointer="settings/shadetree_400_active.json"
local current
local function paths(i)
 local name=i==1 and "settings/shadetree_grant_353_v11" or "settings/shadetree_400_slot_"..i
 return name..".json",name.."_backup.json"
end
local function read(p)
 local ok,d=pcall(jsonReadFile,p)
 if ok and type(d)=="table" then return d end
end
local function owner(d)
 return type(d)=="table" and type(d.business)=="table" and d.business.careerSlot or 1
end
local function valid(d,i)
 if not d or owner(d)~=i then return false end
 local ok,value=pcall(shadetree_assembly.valid,d)
 if not ok or not value then return false end
 if not shadetree_career700 then return true end
 ok,value=pcall(shadetree_career700.valid,d)
 return ok and value
end
-- Nine years behind the shop: a flat battery, a plugged fuel filter, a loose
-- vacuum line, a fouled plug, low fluids and tired rubber.
local function neglect(d)
 local b=d.business
 d.projectName="Uncle Vic's Barstow"
 if shadetree_health then
  shadetree_health.new(d,b.seed,58)
  shadetree_health.seedFault(d,"plug",3,84)
 end
 d.bottom.oil,d.bottom.coolant=3.5,55
 d.links.vacuum=false
 if d.systems then d.systems.charge,d.systems.clog=4,92 end
 if shadetree_undercar then
  local c=shadetree_undercar.ensure(d)
  for i=1,4 do c.wear[i],c.psi[i]=72,19 end
  c.clutchWear=46
 end
 if shadetree_running600 then
  local r=shadetree_running600.ensure(d)
  for k in pairs(r.wear) do r.wear[k]=(k:match("^pad") or k:match("^shoe")) and 66 or 44 end
 end
end
-- Runs, badly. The faults differ from save to save and nothing lists them.
-- Every one can be found with the tools in the shop and none stops it starting.
local function rough098(d)
 local b=d.business
 local n=b.seed
 local function roll(k) n=(n*48271)%2147483647;return math.floor(n/7)%k+1 end
 for i=1,3 do roll(8) end
 local H=shadetree_health
 if H then
  H.new(d,b.seed,76)
  H.seedFault(d,"plug",roll(8),74)
  if roll(2)==1 then H.seedFault(d,"rings",roll(8),66) else H.seedFault(d,"gasket",roll(8),50) end
 end
 d.spark.timing=({2,4,13})[roll(3)]
 if roll(2)==1 then d.links.vacuum=false end
 d.bottom.oil,d.bottom.coolant=4.1,84
 if d.systems then d.systems.charge,d.systems.clog=64,42+roll(10) end
 if shadetree_undercar then
  local c=shadetree_undercar.ensure(d)
  for i=1,4 do c.wear[i],c.psi[i]=54+roll(14),20+roll(7) end
  c.clutchWear=44+roll(12)
 end
 -- Rolled last so the faults above stay the same for a given seed.
 local C=shadetree_systems and shadetree_systems.cable120
 if C and d.systems then
  local crust=roll(3)
  C.set(d.systems,"ground",crust==1 and 54+roll(26) or 10+roll(20))
  C.set(d.systems,"positive",crust==2 and 54+roll(26) or 10+roll(20))
 end
 if shadetree_running600 then
  local r=shadetree_running600.ensure(d)
  for k in pairs(r.wear) do r.wear[k]=45 end
 end
end
-- A save written with the engine on the crane resumes with it back where
-- the lift started: on the stand when it was heading for the car, otherwise
-- in the bay with its mounts and connectors still free. Both are the exact
-- pre-lift states, so nothing else in the record changes.
function M.settle(d)
 local s=type(d)=="table" and d.service
 if type(s)~="table" or s.stage~="hoist" then return false end
 s.stage=s.toCar130 and "stand" or "vehicle"
 s.toCar130=nil
 return true
end
function M.legacy(i)
 if not profiles[i] then return end
 local f,g=paths(i)
 -- Read fresh tables. Settling the copy never touches the originals.
 local d=read(f)
 M.settle(d)
 if valid(d,i) then return d end
 d=read(g)
 M.settle(d)
 if valid(d,i) then return d end
end
function M.validStory(d,i)
 return profiles[i] and valid(d,i) or false
end
local function named()
 return shadetree_saves800 and shadetree_saves800.current()
end
local function status(i)
 local a,b=paths(i)
 if valid(read(a),i) or valid(read(b),i) then return "resume" end
 if FS:fileExists(a) or FS:fileExists(b) then return "locked" end
 return "new"
end
function M.active()
 local save=named();if save then return save.story end
 if not current then
  local saved=read(pointer)
  local n=saved and saved.slot
  current=profiles[n] and n~=1 and status(n)=="resume" and n or 1
 end
 return current
end
function M.paths()
 local save=named()
 if save then return shadetree_saves800.paths(save.id) end
 return paths(M.active())
end
-- Reject delayed telemetry and tow callbacks carrying a previously loaded
-- table, even if the new garage starts from the same story. Weak keys keep
-- the identity outside the save data and let discarded projects expire.
local bound=setmetatable({},{__mode="k"})
function M.matches(d,path)
 if type(d)~="table" or path~=M.paths() or owner(d)~=M.active() then return false end
 local session=named() or path
 if bound[d] and bound[d]~=session then return false end
 bound[d]=session
 return true
end
-- Rent and difficulty were dropped in 1.1.4.
-- Ten is the stock, affordable rebuild. The car keeps its wheels, brakes
-- and transmission. All removable service parts start off the engine.
local function scratch(d)
 local s=d.systems
 for k in pairs(s.links) do s.links[k]=false end
 for k in pairs(s.fitted) do s.fitted[k]=0 end
 d.links.pump=false
 d.bottom.pistons1000={kit=true}
 -- New stock heads arrive complete. Never convert in-progress bench claims on load.
 d.top.stock[6],d.top.stock[9]=d.top.stock[6]+d.top.stock[9],0
 d.heads1000={}
 local B,P,N=shadetree_bay1000,shadetree_parts120,shadetree_minors1000
 if not (B and P and N) then return end
 B.prepare(d,true)
 local bag=d.bay1000
 if not bag then return end
 bag.buildBench142=true
 local function place(v,x,z,turn)
  if not v then return end
  v.x,v.y,v.z,v.yaw=x,z==1.39 and 6.82 or 6.95,z,turn and math.pi/2 or 0
 end
 local function loose(kind,id,x,z,turn)
  local r=N.part(d,kind,id)
  if not r or r.on then return end
  local o=B.item120(r.model,r.label)
  o.minor={kind=kind,id=id}
  bag.items["crate_"..kind.."_"..id]=o
  place(o,x,z,turn)
 end
 -- Arranged in build order. Keep the small pieces at eye level, away
 -- from the front edges of the shelving uprights. No piles on the floor.
 local function lower(id,x,z,turn) loose("shortblock",id,x,z,turn) end
 for i=1,5 do lower("main"..i,2.52+i*.21,1.04) end
 for i=1,8 do lower("rodCap"..i,3.61+i*.148,1.04) end
 lower("pan",2.98,.69,true);lower("panSeal",3.71,.69,true)
 lower("pump",4.19,.69);lower("pickup",4.36,.69);lower("filter",4.56,.69)
 local oil=shadetree_maintenance and shadetree_maintenance.oil090
 if oil and oil.live(d) then oil.prepare(d) end
 lower("flywheel",2.78,1.39)
 for i,id in ipairs({"frontSeal","rearSeal"}) do
  lower(id,1.66+i*.17,.934)
  local seal=bag.items["crate_shortblock_"..id]
  if seal then seal.y=6.49 end
 end
 for i,id in ipairs({"crankgear","camgear","chain","seal","cover","balancer","pump","belt"}) do
  local x=({2.71,2.93,3.17,3.44,3.75,4.03,4.36,4.69})[i]
  loose("surgery",id,x,.18)
 end
 for i=1,2 do
  loose("surgery","gasket"..i,.492+i*.16,.934)
  local sheet=bag.items["crate_surgery_gasket"..i]
  if sheet then sheet.y=6.675 end
  loose("service","cover"..i,-2.6+i*.25,1.04)
  -- New garages only. The same tagged cork strip can be used on either
  -- detached cover. A loaded project retains its existing seals and wear.
  local repair=shadetree_parts and shadetree_parts.repair510
  if repair and repair.enabled(d,20) then
   local strip=B.item120("cool550CoverSeal","Valve cover gasket")
   if repair.detach(d,strip,"bench","cover"..i,true) then
    strip.material,strip.label="rubber","Valve cover gasket"
    bag.items["crate_coverSeal"..i]=strip
    place(strip,-3.1+i*.24,1.04)
   end
  end
 end
 for i,id in ipairs({"dist","rotor","cap","coil"}) do loose("spark",id,-2.12+i*.21,1.04) end
 local function part(id,x,z) place(bag.items["unit_"..id],x,z) end
 part("auxAlternator",3.53,1.39);part("auxStarter",3.83,1.39)
 part("auxPump",4.07,1.39);part("auxPulley",4.32,1.39);part("auxFan",4.64,1.39)
 part("auxBelt",-1.62,1.39)
 part("auxIron1",-2.78,.69);part("auxIron2",-2.52,.69)
 part("m4fuelFilter1",-1.97,.69);part("m4regulator1",-1.73,.69);part("m4thermostat1",-1.49,.69)
 part("m4battery1",-1.06,.69);part("m4radiator1",-2.04,.18)
end
function M.build(i,variant)
 if i==1 or not profiles[i] then return end
 if (i==8 or i==9) and not shadetree_career700 then return end
 local A=shadetree_assembly
 local d=A.new()
 if i==3 or i==4 or i==7 or i==10 then
  local F=shadetree_fleet
  if not F.buy(d,i==3 and 3 or 1) then return end
  d.service.stage="stand"
  d.service.mounts={0,0}
  for k in pairs(d.service.links) do d.service.links[k]=false end
  d.links.fuel=false
  if not F.swap(d,1) then return end
  d.rack={}
  if i==4 or i==7 or i==10 then
   if not shadetree_bottom.buy(d,1) then return end
   -- 0.17.0: normal builds start with assembled heads. Basket Case keeps
   -- its two bare castings. Springs and rockers stay bench upgrades.
   d.top.stock[1]=1
   if i==4 then d.top.stock[9]=2 else d.top.stock[6]=2 end
  end
 elseif i==2 then
  -- A single no-start and a second, reversible driveability issue.
  local fault=variant or math.random(1,4)
  if fault==1 then d.links.fuel=false
  elseif fault==2 then d.spark.coil=false
  elseif fault==3 then d.spark.rotor=false
  else d.spark.wires={0,0,0,0,0,0,0,0} end
  if math.random(1,2)==1 then d.links.vacuum=false else d.spark.timing=0 end
 end
 d.projectName=profiles[i][1]
 d.business={careerSlot=i,cash=profiles[i][3],economy=i~=6 and i~=7,mode=1,seed=math.random(1,9999999),sold={},cart={},journal={},sheets={},runs={}}
 if d.business.economy and i~=10 and shadetree_garage290 then d.business.tools350={basic=true} end
 if shadetree_systems and not d.systems then d.systems=shadetree_systems.new() end
 if i==7 then
  d.vehicle600={bare=true}
  d.links.pump=false
  for k in pairs(d.systems.links) do d.systems.links[k]=false end
  for k in pairs(d.systems.fitted) do d.systems.fitted[k]=0 end
  local body=shadetree_coach600.ensure(d)
  -- New stock on the shelf. Keep everything loose, including brakes and tires.
  for k in pairs(body.running.wear) do body.running.wear[k]=0 end
  d.business.car500.postLift=true
 end
 if i==10 then scratch(d);if shadetree_garage290 then shadetree_garage290.fresh(d) end end
 if i==5 then rough098(d)
 elseif i==8 then neglect(d)
 elseif i==9 then d.projectName="Shop truck" end
 if (i==8 or i==9) and not shadetree_career700.start(d,i) then return end
 A.trim182(d)
 if valid(d,i) then return d end
end
function M.payload()
 local p={active=M.active(),rows={}}
 for i,v in ipairs(profiles) do
  local state=status(i)
  local file,bak=paths(i)
  local d=read(file)
  if not valid(d,i) then d=read(bak) end
  local b=d and valid(d,i) and d.business
  local cash=v[3]
  if b then cash=b.economy and b.cash or 0 elseif state=="resume" or i==6 or i==7 or i==10 then cash=0 end
  p.rows[i]={id=i,name=v[1],kind=v[2],defaultCash=v[3],cash=cash,description=v[4],state=state,flagship=(i==8 or i==9)}
 end
 return p
end
local opened
function M.opened() return opened end
function M.open()
 if named() then return false end
 opened=true
 guihooks.trigger("ShadetreeCareers",M.payload())
 return true
end
function M.close()
 if opened then opened=nil;guihooks.trigger("ShadetreeCareers",false) end
end
function M.prepare(i,writeChecked)
 if named() or not opened or not profiles[i] then return false,"Open Starting scenarios first" end
 local state=status(i)
 if state=="locked" then return false,"Save unreadable. Both files have been preserved." end
 if i==1 and state=="new" then return false,"Return to the original garage to initialize it first." end
 if state=="new" then
  local data=M.build(i)
  local file=paths(i)
  if not data or not writeChecked(file,data) then return false,"Could not create workshop file" end
 end
 return true
end
function M.select(i)
 if named() then return false end
 if not profiles[i] then return false end
 current=i
 return true
end
function M.remember()
 if named() then return true end
 local ok=pcall(jsonWriteFile,pointer,{slot=M.active()},true)
 local saved=read(pointer)
 return ok and saved and saved.slot==M.active()
end
return M
