local tires090=extensions and require("stgTire090") or dofile("mod/lua/common/stgTire090.lua")
-- 353 chassis workshop. Parts belong to the car, never the engine on the stand.
local M={}
local caps090=extensions and require("stgBayRunning090") or dofile("mod/lua/common/stgBayRunning090.lua")
local drive513=extensions and require("stgDrive513") or dofile("mod/lua/common/stgDrive513.lua")
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local showroom=extensions and require("shadetreeShowroom440")
local native500=extensions and require("shadetreeRunning500") or dofile("mod/lua/common/shadetreeRunning500.lua")
local function jack(S)
 -- The parked garage has a scenery prefix but no project vehicle ID yet.
 if S and (S.id or S.prefix) and S.objects and shadetree_chassis then return shadetree_chassis.jack350 end
end
local automatic=extensions and require("stgAutomatic060") or dofile("mod/lua/common/stgAutomatic060.lua")
M.automatic060=automatic
M.supported060=profile.supported440
local up=vec3(0,0,1)
local groups={"gearbox","clutch","pressure","bearing","flywheel","bell","converter","shaft","diff","ratio","front","rear"}
local names={pipes="Dual exhaust",postLift="Garage equipment",gearbox="Gearbox",clutch="Clutch",pressure="Pressure plate",bearing="Release bearing",flywheel="Flywheel",bell="Bellhousing",converter="Converter",shaft="Driveshaft",diff="Differential",ratio="Ring & pinion",front="Front pair",rear="Rear pair"}
local items,lookup={},{}
local function add(k,id,name,price,tip)
 local sku=k..id
 local model=k=="postLift" and "post" or k=="front" and (id==4 and "runner" or "wheel"..id) or k=="rear" and "wheel"..id or sku
 local item={k=k,id=id,name=name,price=price,tip=tip,mesh="u5"..model,sku=sku}
 lookup[sku]=item
 items[#items+1]=item
end
add("gearbox",1,"4-speed manual",475,"Factory wide ratios. Fit flywheel, clutch, pressure plate and bearing.")
add("gearbox",2,"5-speed manual",1075,"Overdrive for the highway. Reuse the manual clutch stack.")
add("gearbox",3,"Race 6-speed",2200,"Closer steps for a narrow power band. Requires the manual clutch stack.")
add("gearbox",4,"3-speed automatic",825,"Needs a torque converter instead of the manual clutch stack.")
add("gearbox",5,"Drag 4-speed auto",1900,"Pair with a high stall converter for a high-rpm launch.")
add("clutch",1,"Organic disc",96,"Easy engagement for a stock 353.")
add("clutch",2,"Heavy duty disc",225,"More holding power for a warmed-over street motor.")
add("clutch",3,"Ceramic puck disc",399,"High clamp load and sharper engagement.")
add("clutch",4,"Twin-disc set",790,"Two discs and a floater for big torque.")
add("pressure",1,"Stock pressure plate",109,"Factory diaphragm spring assembly.")
add("pressure",2,"HD pressure plate",245,"Stronger diaphragm spring for a higher torque ceiling.")
add("bearing",1,"Release bearing",29,"Install after the pressure plate, before the bellhousing.")
add("flywheel",1,"Iron flywheel",135,"Factory mass smooths engagement.")
add("flywheel",2,"Light flywheel",369,"Less rotating inertia. Revs rise and fall faster.")
add("bell",1,"353 bellhousing",115,"Common housing. Remove to expose clutch or torque converter.")
add("converter",1,"Street converter",199,"Includes matched flexplate. Fit after removing manual flywheel.")
add("converter",2,"High stall converter",449,"Includes matched flexplate. Lets the engine reach more rpm before coupling.")
add("shaft",1,"Steel driveshaft",125,"Disconnect before dropping the gearbox or opening the differential.")
add("shaft",2,"Alloy driveshaft",349,"Lighter one-piece tube with reinforced joints.")
add("diff",1,"Open carrier",175,"Street manners. The tire with less grip limits drive torque.")
add("diff",2,"Limited slip",590,"Biases drive to the loaded tire while still allowing different wheel speeds.")
add("diff",3,"Locked carrier",325,"Both wheels turn together. Useful at the strip, scrubs tires in tight turns.")
for i,n in ipairs({283,308,337,373,410,456}) do
 add("ratio",n,string.format("%.2f final drive",n*.01),i==1 and 125 or 210+i*25,
 i<3 and "Tall gearing for relaxed cruise rpm." or i<5 and "Shorter gearing trades cruise rpm for wheel torque." or "Short gearing. Watch for an extra shift before the traps.")
end
for _,k in ipairs({"front","rear"}) do
 for i,n in ipairs({"Steel & whitewall","Rally street","Five-spoke sport",k=="front" and "Front runners" or "Drag radials","Slicks","Track tires"}) do
  local size=i==5 and (k=="front" and " 225/50R15" or " 27x10-15") or ""
  add(k,i,(k=="front" and "Front / " or "Rear / ")..n..size,({130,300,470,k=="front" and 320 or 590,720,640})[i],
  "Two mounted wheels. "..({"Original touring rubber.","Street compound on rally rims.","Wider street contact patch.",k=="front" and "Narrow fronts for straight runs." or "Soft rears for a straight-line launch.","Dry competition compound.","For repeated corners and braking."})[i])
 end
end
add("postLift",1,"Two-post lift",1475,"Permanent blue garage lift for standing access. Press E at the buttons on either post to raise or lower the car. The floor jack and four stands stay in the shop.")
add("converter",3,"Low stall / drag 4A",315,"Matched flexplate and tight 322 mm converter for the four-speed automatic. Suits a broad low-speed torque curve. Incompatible with the factory three-speed.")
-- 0.12.0 rows are appended so existing shop slots and salvage SKUs keep their index.
add("converter",4,"Mid stall / drag 4A",365,"Matched flexplate and the native mid-stall drag converter for the four-speed automatic. Between the low and high stall units. Incompatible with the factory three-speed.")
-- Same 322 mm drag housing as the low stall unit.
lookup.converter4.mesh="u5converter3"
for _,x in ipairs({{273,245},{323,270},{355,295},{390,320},{430,345},{488,375},{513,395}}) do
 local n=x[1]
 add("ratio",n,string.format("%.2f final drive",n*.01),x[2],
  n<300 and "Tall gearing for relaxed cruise rpm." or n<=390 and "Shorter gearing trades cruise rpm for wheel torque." or "Short gearing. Watch for an extra shift before the traps.")
end
-- Append-only for existing checkout, salvage and project saves.
add("flywheel",3,"Billet race flywheel",595,"Manual only. Low rotational inertia sharpens throttle response and makes launch rpm easier to lose.")
add("gearbox",6,"Shift-kit 3-speed automatic",1235,"Street three-speed with a firmer valve body. Quicker shifts under load. Takes the street or high-stall converter.")
add("shaft",3,"HD chromoly driveshaft",625,"Thick-wall tube and heavy-duty crosses. More shock margin for sticky tires and high-stall launches. Four captive bolts at the pinion.")
lookup.shaft3.mesh="u5tube1603"
add("pipes",1,"Factory dual exhaust",0,"Twin street mufflers. Loosen four front and two rear bolts under the car. Lift at a muffler.")
add("pipes",2,"Race dual exhaust",480,"Free-flowing dual pipes with a crossover and straight-through mufflers. Pick up beside the delivery pallet and hang under the raised car. Uses the Barstow race exhaust when driving.")
-- Keep prior catalog IDs stable for old orders and salvage.
add("diff",4,"Welded differential",195,"Permanent lock. Both tires scrub in tight turns. Remove the shaft before exchanging the carrier.")
add("diff",5,"Race limited slip",975,"Adjust preload and power and coast locking independently in Pit setup.")
lookup.diff4.mesh,lookup.diff5.mesh="u5diff3","u5diff2"
local supplies060={}
automatic.catalog(supplies060)
M.items=items
-- Gear sets with their own native finaldrive part. Every other ratio uses the
-- race finaldrive and its $finaldrive_R variable.
M.native={[283]=true,[308]=true,[337]=true}
local maxRatio=0
for _,p in ipairs(items) do if p.k=="ratio" then maxRatio=math.max(maxRatio,p.id) end end
-- D2 differential cover: ten captive bolts. nil fields are the legacy, fully closed cover.
local coverBolts,closed=10,1023
local coverModel,boltModel="u5diffCover","u5lug"
local function coverMask(c) return c.coverMask or closed end
M.coverBolts=coverBolts
local function coverLevel(c,j)
 if math.floor(coverMask(c)/2^(j-1))%2==1 then return 3 end
 return c.coverTurns501 and c.coverTurns501["b"..j] or 0
end
local function thread(c,j,level)
 local bit=2^(j-1)
 local mask=coverMask(c)-(coverLevel(c,j)==3 and bit or 0)+(level==3 and bit or 0)
 c.coverMask=mask~=closed and mask or nil
 local turns=c.coverTurns501 or {}
 turns["b"..j]=(level==1 or level==2) and level or nil
 c.coverTurns501=next(turns) and turns or nil
end
local hasPost
hasPost=function(d)
 -- One post lift, in the first bay. A friend's car beside it uses the jack.
 if M.away100 then return false end
 local b=d.business
 if not b or not b.economy or b.car500 and b.car500.postLift==true then return true end
 local c=shadetree_crew100
 return c and c.any(d,hasPost) or false
end
local function axle(i) return i<=2 and "front" or "rear" end
local slots={front=1,rear=3}
local corners={"FL","FR","RL","RR"}
local function new()
 local c={gearbox=1,clutch=1,pressure=1,bearing=1,flywheel=1,bell=1,converter=0,shaft=1,diff=1,ratio=283,
 wheels={1,1,1,1},lugs={5,5,5,5},mask={31,31,31,31},psi={32,32,32,32},wear={0,0,0,0},clutchWear=0,
 pipes=1,owned={pipes1=true},staged={pipes=1},used={},spare={}}
 for _,k in ipairs(groups) do
  local n=c[k] or 1
  c.staged[k]=n
  if n~=0 then c.owned[k..n]=true end
 end
 return c
end
M.new=new
function M.ensure(d)
 local b=shadetree_business.ensure(d)
 if not b.car500 then b.car500=new() end
 local c=b.car500
 if c.pipes==nil then c.pipes,c.owned.pipes1,c.staged.pipes=1,true,1 end
 return b.car500
end
local function state(d) return d.business and d.business.car500 or new() end
local function integer(n,h) return type(n)=="number" and n%1==0 and n>=0 and n<=h end
local function wear(n) return type(n)=="number" and n>=0 and n<=100 end
local function count(mask,bits)
 local n=0
 for j=0,(bits or 5)-1 do if math.floor(mask/2^j)%2==1 then n=n+1 end end
 return n
end
-- Three pairs of accessible, captive fasteners. An old save with a fitted
-- gearbox has a secure crossmember. A shell starts with it parked beside the jack.
local mounts={cross="Crossmember",case="Transmission flange",housing="Bellhousing"}
local function crossOff(c) return c.crossOff or c.gearbox==0 end
local function mask130(c,k)
 if k=="cross" and crossOff(c) or k=="case" and c.gearbox==0 or k=="housing" and c.bell==0 then return 0 end
 return c[k.."130"] or 3
end
local function mountFault(c)
 if c.gearbox>0 and c.crossOff then return "Crossmember off   /   Seat it under the tail housing" end
 for _,k in ipairs({"housing","case","cross"}) do
  if (k=="housing" and c.bell>0 or c.gearbox>0) and mask130(c,k)~=3 then
   return mounts[k].."   /   "..count(mask130(c,k),2).." of 2 secured"
  end
 end
end
local function mountKey(k)
 local name,j=k:match("^(%a+)Bolt([12])$")
 if mounts[name] then return name,tonumber(j) end
end
-- Nil masks mean all fitted fasteners are snug, including pre-0.16.0 saves.
local hardware={
 pipe={part="pipes",label="Dual exhaust",n=6,size="9/16",torque=40},
 strap={part="shaft",label="Rear U-joint",n=4,size="1/2",torque=30},
 crank={part="flywheel",label="Flywheel",n=6,size="9/16",torque=80,lock="clutch"},
 clamp={part="pressure",label="Pressure plate",n=6,size="9/16",torque=50,lock="bearing"},
 flex={part="converter",label="Flexplate",n=3,size="9/16",torque=50,lock="bell"}
}
local joint={shaft="strap",flywheel="crank",pressure="clamp",converter="flex"}
local prerequisite={clutch="crank",bearing="clamp",bell="flex"}
local function driveKey(k)
 local id,j=k:match("^(%a+)Bolt([1-6])$")
 if hardware[id] and tonumber(j)<=hardware[id].n then return id,tonumber(j) end
end
function M.spec160(k)
 if type(k)=="string" and k:match("^union[12]$") then return {size="1/2",torque=30,label="Hose union"} end
 if type(k)=="string" and k:match("^bleed[1-4]$") then return {size="3/8",torque=12,label="Bleeder"} end
 local bolt=automatic.spec(k)
 if bolt then return bolt end
 if k=="rearBar" then return {size="9/16",torque=30,label="Rear sway bar bolts"} end
 local id,j=driveKey(k)
 local h=hardware[id]
 if h then return {size=h.size,torque=h.torque,label=h.label.." bolt "..j} end
end
local function secured(c,id)
 local h=hardware[id]
 return c[id.."160"] or 2^h.n-1
end
local function partialMount(c,id)
 return c.turn068 and (c.turn068[id.."Bolt1"] or c.turn068[id.."Bolt2"])
end
local function partialDrive(c,id)
 if c.turn068 then
  for j=1,hardware[id].n do if c.turn068[id.."Bolt"..j] then return true end end
 end
end
local function incomplete(c,id)
 local h=hardware[id]
 if h and (c[h.part] or 0)>0 and secured(c,id)~=2^h.n-1 then
  return h.label.."   /   "..count(secured(c,id),h.n).." of "..h.n.." secured"
 end
end
function M.scroll130(k)
 return k and (automatic.spec(k) or k=="jack" or k=="place350" or k=="floor501" or k:match("^stand[1-4]$") or k:match("^coverBolt%d+$") or mountKey(k) or driveKey(k) or k=="pipes" or k=="pipeRight" or k:match("^lug[1-4]_[1-5]$") or
  k:match("^valve[1-4]$") or k:match("^rack_") or k:match("^run_"))
end
-- Old saves store fully secured nuts in mask. Only threaded, unfinished
-- nuts need extra state. They block both wheel removal and driving.
local function lugLevel(c,i,j)
 if math.floor(c.mask[i]/2^(j-1))%2==1 then return 3 end
 return c.lug340 and c.lug340["lug"..i.."_"..j] or 0
end
local function setLug(c,i,j,level)
 local k,bit="lug"..i.."_"..j,2^(j-1)
 if lugLevel(c,i,j)==3 then c.mask[i]=c.mask[i]-bit end
 if level==3 then c.mask[i]=c.mask[i]+bit end
 if level==1 or level==2 then
  c.lug340=c.lug340 or {}
  c.lug340[k]=level
 elseif c.lug340 then
  c.lug340[k]=nil
  if not next(c.lug340) then c.lug340=nil end
 end
 c.lugs[i]=count(c.mask[i])
end
local function attached(c,i)
 local n=c.lugs[i]
 if c.lug340 then
  for j=1,5 do if c.lug340["lug"..i.."_"..j] then n=n+1 end end
 end
 return n
end
local yard094=extensions and require("stgDonor094") or dofile("mod/lua/common/stgDonor094.lua")
function M.valid(d)
 if not yard094.records(d and d.business and d.business.car500) then return false end
 if d and d.bay1000 and (type(d.bay1000)~='table' or d.bay1000.items and type(d.bay1000.items)~='table') then return false end
 for _,v in pairs(d and d.bay1000 and d.bay1000.items or {}) do
  if type(v)~="table" then return false end
  if v.coreSku090~=nil or v.coreWear090~=nil or v.coreAuto090~=nil or v.broken090~=nil or v.drive240=="core090" then
   local p=lookup[v.coreSku090]
   if v.drive240~="core090" or not p or not drive513.support(p.k,p.id) or not wear(v.coreWear090)
    or (v.model~=p.mesh and v.model~=native500.key(p.k,p.id))
    or v.broken090~=nil and (v.broken090~=true or p.k~="shaft" or v.coreWear090~=100)
    or v.coreAuto090~=nil and (p.k~="gearbox" or not automatic.valid({owned={[p.sku]=true},auto060={[p.sku]=v.coreAuto090}})) then return false end
  end
 end
 if shadetree_chassis and shadetree_chassis.jack350 and not shadetree_chassis.jack350.valid(d) then return false end
 local c=d and d.business and d.business.car500
 if c==nil then return true end
 if type(c)~="table" or (c.managed~=nil and type(c.managed)~="boolean") or (c.postLift~=nil and type(c.postLift)~="boolean") or (c.broken~=nil and type(c.broken)~="boolean") or not wear(c.clutchWear) then return false end
 if c.single094~=nil then
  if type(c.single094)~="table" or type(c.owned)~="table" then return false end
  for sku,i in pairs(c.single094) do
   local p=lookup[sku]
   if not p or not slots[p.k] or not c.owned[sku] or not integer(i,4) or i<1 or p.k~=axle(i) then return false end
  end
 end
 if c.capOff090~=nil then
  if type(c.capOff090)~="table" then return false end
  for side,v in pairs(c.capOff090) do if not ({FL=true,FR=true,RL=true,RR=true})[side] or v~=true then return false end end
 end
 for _,k in ipairs({"owned","staged","used","spare","mask","psi","wear","lugs","wheels"}) do
  if type(c[k])~="table" then return false end
 end
 for _,k in ipairs({"mask","psi","wear","lugs","wheels"}) do
  for i in pairs(c[k]) do if not integer(i,4) or i==0 then return false end end
 end
 if not automatic.valid(c) then return false end
 if c.coverOff~=nil and c.coverOff~=true or c.coverMask~=nil and not integer(c.coverMask,closed) or c.coverOff and coverMask(c)~=0 then return false end
 if c.coverTurns501~=nil then
  if type(c.coverTurns501)~="table" or c.coverOff then return false end
  for k,n in pairs(c.coverTurns501) do
   local i=type(k)=="string" and tonumber(k:match("^b(%d+)$"))
   if not i or i<1 or i>coverBolts or k~="b"..i or (n~=1 and n~=2) or coverLevel(c,i)~=n then return false end
  end
 end
 for _,k in ipairs({"cover501","board501"}) do
  local v=c[k]
  if v~=nil then
   if type(v)~="table" or k=="cover501" and not c.coverOff then return false end
   for _,axis in ipairs({"x","y","a"}) do
    if type(v[axis])~="number" or not (math.abs(v[axis])<10000) then return false end
   end
  end
 end
 if c.driveRev160~=nil and not integer(c.driveRev160,2147483647) then return false end
 if c.pressure068~=nil and not wear(c.pressure068) or c.release068~=nil and not wear(c.release068) then return false end
 if c.shaftWear160~=nil and not wear(c.shaftWear160) or c.autoWear160~=nil and not wear(c.autoWear160) then return false end
 if c.pipes~=nil then
  if not integer(c.pipes,2) or not integer(c.staged.pipes,2) or c.staged.pipes==0 or not c.owned.pipes1
   or c.pipes~=0 and not c.owned["pipes"..c.pipes] or not c.owned["pipes"..c.staged.pipes] then return false end
 end
 for id,h in pairs(hardware) do
  local mask=c[id.."160"]
  if mask~=nil and (not integer(mask,2^h.n-1) or not integer(c[h.part],6) or c[h.part]==0 or h.lock and c[h.lock]~=0) then return false end
 end
 if c.turn068 then
  if type(c.turn068)~="table" then return false end
  for key,level in pairs(c.turn068) do
   local id,j=driveKey(tostring(key))
   local m,n=mountKey(tostring(key))
   if level~=1 and level~=2 then return false end
   if m then
    if m=="cross" and crossOff(c) or m=="case" and c.gearbox==0 or m=="housing" and c.bell==0
     or math.floor(mask130(c,m)/2^(n-1))%2==1 then return false end
   elseif not id or math.floor(secured(c,id)/2^(j-1))%2==1 then return false end
  end
 end
 if c.crossLoose090~=nil and (c.crossLoose090~=true or not crossOff(c)) then return false end
 if c.crossOff~=nil and c.crossOff~=true then return false end
 for k in pairs(mounts) do
  local mask=c[k.."130"]
  if mask~=nil and (not integer(mask,3) or mask~=mask130(c,k)) then return false end
 end
 if c.gearbox>0 and mask130(c,"housing")~=3 or not crossOff(c) and mask130(c,"case")~=3
  or c.shaft>0 and mountFault(c) then return false end
 for sku,v in pairs(c.owned) do if not lookup[sku] or sku=="postLift1" or v~=true then return false end end
 for k,v in pairs(c.staged) do if not names[k] or k=="postLift" or not integer(v,slots[k] and 99999999 or maxRatio) then return false end end
 for _,k in ipairs(groups) do
  local function fits(n) return integer(n,slots[k] and 99999999 or maxRatio) and (n==0 or (lookup[k..n] and c.owned[k..n])) end
  if not fits(c.staged[k]) or (not slots[k] and not fits(c[k])) then return false end
 end
 for i=1,4 do
  local n=c.wheels[i]
  if not integer(n,99999999) or (n>0 and (not profile.rim500(i,n) or not c.owned[axle(i)..n])) or not integer(c.mask[i],31) or count(c.mask[i])~=c.lugs[i]
   or (n==0 and c.lugs[i]~=0) or not wear(c.wear[i]) or not integer(c.psi[i],45) or c.psi[i]<12 then return false end
 end
 if c.lug340~=nil then
  if type(c.lug340)~="table" then return false end
  for k,v in pairs(c.lug340) do
   if type(k)~="string" then return false end
   local i,j=k:match("^lug([1-4])_([1-5])$")
   if not i or c.wheels[tonumber(i)]==0 or (v~=1 and v~=2) or lugLevel(c,tonumber(i),tonumber(j))~=v then return false end
  end
 end
 for _,t in ipairs({c.used,c.spare}) do
  for id,v in pairs(t) do
   if type(id)~="string" or not (id=="bearing1" or id:match("^pressure[12]$") or id:match("^shaft[1-3]$") or id:match("^gearbox[4-6]$") or id:match("^clutch[1-4]$") or id:match("^t[1-4][1-9]%d*$") and profile.rim500(tonumber(id:sub(2,2)),tonumber(id:sub(3)))) then return false end
   if (t==c.used and not wear(v)) or (t==c.spare and v~=true) then return false end
  end
 end
 if (c.gearbox==4 or c.gearbox==6) and c.converter>=3 then return false end
 if c.gearbox>0 and (c.bell==0 or (c.gearbox>3)~=(c.converter>0)) then return false end
 if c.converter>0 and c.flywheel>0 or c.bearing>0 and c.pressure==0 or c.pressure>0 and c.clutch==0 or c.clutch>0 and c.flywheel==0 then return false end
 -- With the cover off the gear assembly can be out while the carrier and shaft stay.
 local gearsOut=c.ratio==0 and not c.coverOff
 if c.bell>0 and c.converter==0 and c.bearing==0 or c.shaft>0 and (c.gearbox==0 or c.diff==0 or gearsOut) or c.diff>0 and gearsOut then return false end
 return true
end
local function coverFault(c)
 if c.diff==0 then return end
 if c.coverOff then return "Differential cover off" end
 local n=count(coverMask(c),coverBolts)
 if n<coverBolts then return "Diff cover   /   "..n.." of "..coverBolts.." bolts secured" end
end
local function wheelsFault(c)
 for i=1,4 do
  if c.wheels[i]==0 then return corners[i].." wheel missing" end
  if c.lugs[i]~=5 and not (shadetree_running600 and shadetree_running600.seated092 and shadetree_running600.seated092(c,i)) then return corners[i].." / tighten all five lugs" end
  if i%2==0 and c.wheels[i]~=c.wheels[i-1] then return names[axle(i)].." must match" end
 end
end
-- How far a fastener has backed off, by stop. A part with fewer than half its
-- bolts started is not on the car. Anything better drives, and shows it.
local give={[0]=1,.65,.25,0}
M.give096=give
local function slack(c,id)
 local h=hardware[id]
 if h and (c[h.part] or 0)==0 then return 0,h.n,h.n end
 if id=="cover" and (c.diff==0 or c.coverOff) or mounts[id] and mask130(c,id)==0 and (c.gearbox==0 or id=="cross" and crossOff(c)) then return 0,1,1 end
 local n=h and h.n or id=="cover" and coverBolts or 2
 local mask=h and secured(c,id) or id~="cover" and mask130(c,id)
 local sum,threaded=0,0
 for j=1,n do
  local level
  if id=="cover" then level=coverLevel(c,j)
  else level=math.floor(mask/2^(j-1))%2==1 and 3 or c.turn068 and c.turn068[id.."Bolt"..j] or 0 end
  sum=sum+give[level]
  if level>0 then threaded=threaded+1 end
 end
 return sum/n,threaded,n
end
function M.slack096(d)
 local c=state(d)
 local low,leak=automatic.leak096(c)
 return {strap=(slack(c,"strap")),pipe=(slack(c,"pipe")),cover=(slack(c,"cover")),cross=(slack(c,"cross")),leak=leak,low=low}
end
function M.tread096(w)
 return w>=100 and "Cord showing" or w>=75 and "Tread down to the wear bars" or w>=45 and "Shallow tread" or w>=15 and "Good tread" or "Deep tread"
end
local function wheelsOff(c)
 for i=1,4 do
  if c.wheels[i]==0 then return corners[i].." wheel missing" end
  if attached(c,i)<3 then return corners[i].." wheel isn't held on" end
  if i%2==0 and c.wheels[i]~=c.wheels[i-1] then return names[axle(i)].." must match" end
 end
end
local function hanging(c,ids)
 for _,id in ipairs(ids) do
  local _,on,n=slack(c,id)
  if on<n/2 then return (hardware[id] and hardware[id].label or mounts[id] or "Diff cover").." isn't bolted up" end
 end
end
-- What stops the car physically leaving. Loose hardware, worn parts and air
-- in the lines are the driver's to find.
function M.blocked(d,check)
 local c=state(d)
 if check=="ignition" then
  if c.flywheel>0 then return hanging(c,{"crank"}) end
  if c.converter>0 then return hanging(c,{"flex"}) end
  return "Flywheel or flexplate missing"
 end
 local why=wheelsOff(c)
 if why then return why end
 for _,k in ipairs({"gearbox","bell","ratio","diff","shaft"}) do if c[k]==0 then return names[k].." missing" end end
 if c.crossOff then return mountFault(c) end
 if c.coverOff then return coverFault(c) end
 why=hanging(c,{"housing","case","cross","cover","strap","pipe"})
 if why then return why end
 if shadetree_running600 and shadetree_running600.blocked then local issue=shadetree_running600.blocked(d);if issue then return issue end end
 if c.gearbox>3 then
  if c.converter==0 then return "Torque converter missing" end
  return automatic.missing096(c,c.gearbox)
 elseif c.bearing==0 or c.pressure==0 or c.clutch==0 or c.flywheel==0 then return "Manual clutch incomplete" end
end
function M.fault(d,check)
 local c=state(d)
 if check=="ignition" then
  -- The starter needs a ring gear on the crank. Driving still uses the
  -- complete wheels, driveline and brakes check below.
  if c.flywheel>0 then return incomplete(c,"crank") end
  if c.converter>0 then return incomplete(c,"flex") end
  return "Starter cannot engage   /   Flywheel or flexplate missing"
 end
 local why=wheelsFault(c)
 if why then return why end
 for _,k in ipairs({"gearbox","bell","ratio","diff","shaft"}) do if c[k]==0 then return names[k].." missing" end end
 why=mountFault(c) or coverFault(c) or incomplete(c,"strap") or incomplete(c,"pipe")
 if why then return why end
 if c.broken then return "Broken driveshaft" end
 if shadetree_running600 then local issue=shadetree_running600.fault(d,check);if issue then return issue end end
 if c.gearbox>3 then
  if c.converter==0 then return "Torque converter missing" end
  local missing=automatic.fault(c,c.gearbox)
  if missing then return missing end
  if (c.autoWear160 or 0)>=100 then return "Automatic clutch packs burned out   /   Rebuild the drum on the bench" end
 elseif c.bearing==0 or c.pressure==0 or c.clutch==0 or c.flywheel==0 then return "Manual clutch incomplete" end
end
local wear068={pressure="pressure068",bearing="release068"}
local function wearIds(item)
 if slots[item.k] then
  local i=slots[item.k]
  return {"t"..i..item.id,"t"..(i+1)..item.id}
 elseif wear068[item.k] or item.k=="clutch" or item.k=="shaft" or item.k=="gearbox" and item.id>3 then return {item.sku} end
 return {}
end
local function mounted(c,id)
 if id:sub(1,1)=="t" then
  local i=tonumber(id:sub(2,2))
  if c.wheels[i]==tonumber(id:sub(3)) then return c.wear[i] end
 elseif id=="shaft"..c.shaft then return c.shaftWear160 or 0
 elseif id=="bearing"..c.bearing then return c.release068 or 0
 elseif id=="pressure"..c.pressure then return c.pressure068 or 0
 elseif id=="gearbox"..c.gearbox then return c.autoWear160 or 0
 elseif id=="clutch"..c.clutch then return c.clutchWear or 0 end
end
local function cost(c,item)
 if item.sku=="pipes1" then return 0,"Stage" end
 if item.k=="postLift" and c.postLift then return 0,"Installed" end
 if c.broken and item.k=="shaft" and c.shaft==item.id and not c.spare[item.sku] then return item.price,"Replace" end
 if not c.owned[item.sku] then return item.price,"Order" end
 if c.single094 and c.single094[item.sku] then return math.ceil(item.price/2),"Order one" end
 for _,id in ipairs(wearIds(item)) do
  if not c.spare[id] and (mounted(c,id) or c.used[id] or 0)>=1 then
   return math.floor(item.price*(slots[item.k] and .61 or 1)),"Replace"
  end
 end
 return 0,"Stage"
end
-- A new spare and its displaced unit may occupy the same SKU. The old
-- part keeps its own wear and internals while the new one is in the mail.
local function coreRecord(v,p,wear,broken,h)
 v.drive240,v.coreSku090,v.coreWear090,v.broken090,v.coreAuto090="core090",p.sku,wear,broken,h
 v.label=p.name..(broken and " / Broken" or string.format(" / %.0f%% wear",wear))
 return v
end
local function available(c,k,n)
 if slots[k] then
  local i=slots[k]
  local count=c.single094 and c.single094[k..n] and 1 or 2
  return math.max(0,count-(c.wheels[i]==n and 1 or 0)-(c.wheels[i+1]==n and 1 or 0))
 end
 return c[k]==n and 0 or 1
end
local function freight(d)
 return d.bay1000 and shadetree_delivery170 and shadetree_delivery170.shipWheels and shadetree_bay1000
end
local function drive(d,p)
 return p and not slots[p.k] and p.k~="postLift" and freight(d) and shadetree_delivery170.shipDrive240
end
-- A part may be fitted, in transit, loose in the world, or on the
-- chassis rack. Only the remainder may be created by the rack.
local function reserved(d,sku)
 local n,outside,pending=0,0,0
 if not freight(d) then return 0,0,0 end
 for _,v in pairs(d.bay1000.items) do
  if (v.wheel2302 or v.drive240)==sku then
   n=n+1
   if shadetree_delivery170.inside(v.x,v.y) then outside=outside+1 end
  end
 end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,p in ipairs(o.pieces) do
   if p.item and (p.item.wheel2302 or p.item.drive240)==sku then pending=pending+1 end
  end
 end
 return n+pending,outside,pending
end
local function onRack(d,c,k,n)
 local spare=c.spare[k..n] and freight(d) and 1 or 0
 return math.max(0,available(c,k,n)+spare-reserved(d,k..n))
end
-- Loose parts sell from wherever they were set down, as other running gear
-- does. Nothing in the hands, on a machine or in the truck bed is for sale.
local function loose(d,sku)
 local ids={}
 if not freight(d) then return ids end
 local s=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 local held=s and s.data==d and s.grip10
 for id,v in pairs(d.bay1000.items) do
  if (v.wheel2302 or v.drive240)==sku and id~=held and not (v.haul390 or v.press080 or v.service080 or v.joints080 or v.broken090) then ids[#ids+1]=id end
 end
 return ids
end
-- Every piece of this part that could be handed over now, or none if any
-- of it is still coming, in hand or in use.
local function forSale(d,c,k,n)
 local ids=loose(d,k..n)
 if reserved(d,k..n)~=#ids then return 0,{} end
 return #ids+onRack(d,c,k,n),ids
end
local wheelItems500
-- The left member of a directional pair may already be on the floor.
-- Never turn the rack's remaining right wheel into another left wheel.
local function rackSide500(d,c,k,n)
 local first=slots[k]
 if c.wheels[first]==n then return first+1 end
 if c.wheels[first+1]==n then return first end
 local sku=k..n
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if v.wheel2302==sku then
   local e=profile.service500[v.model]
   if v.from340==first or e and e.tire.rightService then return first+1 end
  end
 end
 return first
end
function M.migrateWheels(d)
 local c=d.business and d.business.car500
 if not c or not freight(d) then return end
 -- Old loose items and outstanding deliveries kept the abbreviated axle label.
 local r=d.vehicle600 and d.vehicle600.running
 local changed=r and tires090.migrate(d,r)
 for _,v in pairs(d.bay1000.items) do
  local p=lookup[v.wheel2302]
  local label=p and profile.label500(p,v.model)
  if label and v.label~=label then v.label=label;changed=true end
 end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(o.pieces) do
   local p=piece.item and lookup[piece.item.wheel2302]
   local label=p and profile.label500(p,piece.model)
   if label and piece.label~=label then piece.label,piece.item.label,o.title=label,label,p.name;changed=true end
  end
 end
 if not d.bay1000.pipes090 and shadetree_delivery170.shipDrive240 then
  d.bay1000.pipes090=true
  for i=1,2 do
   local sku="pipes"..i
   if c.owned[sku] and c.pipes~=i and reserved(d,sku)==0 then
    shadetree_delivery170.shipDrive240(d,lookup[sku]).at=0
   end
  end
  changed=true
 end
 if d.bay1000.wheels2302 then return changed end
 d.bay1000.wheels2302=true
 for _,p in ipairs(wheelItems500) do
  if slots[p.k] and p.id>1 and c.owned[p.sku] then
   local n=onRack(d,c,p.k,p.id)
   if n>0 then shadetree_delivery170.shipWheels(d,p,n,true) end
  end
 end
 return true
end
local function whereabouts(d,c,p)
 local n,outside,pending=reserved(d,p.sku)
 if pending>0 then return "In transit","Collect outside between the garage doors when the delivery arrives." end
 if outside>0 then return "On pallet","E   Pick up outside between the garage doors." end
 if n>0 then return "In shop","Pick up where you set the part down." end
 if not slots[p.k] then
  if onRack(d,c,p.k,p.id)==0 then return "Installed","Fitted to the car." end
  return "On rack","Scroll the yellow chassis rack behind the right rear wheel. E   Pick up"
 end
 if available(c,p.k,p.id)==0 then return "Installed","Both wheels fitted." end
 return "On rack","E at the red jack. Scroll the yellow wheel rack behind the right rear tire."
end
local wheelShop500=extensions and require("shadetreeWheelShop500") or dofile("mod/lua/common/shadetreeWheelShop500.lua")
wheelItems500=wheelShop500.bind(M,profile,lookup,{state=state,where=whereabouts,rack=onRack,freight=freight,sale=forSale})
local function rackHint(k)
 local where=k=="rear" and "far end" or k=="front" and "end nearest the car" or "middle"
 return "Press E at a wheel to bring the jack. Yellow rack behind the right rear wheel, "..where.."."
end
function M.rows(d)
 local c=state(d)
 local rows={}
 for i,p in ipairs(items) do
  local price,action=cost(c,p)
  if p.k=="postLift" and hasPost(d) then price,action=0,"Installed" end
  local status=action=="Installed" and "Installed" or price==0 and (c.staged[p.k]==p.id and "Selected" or "Owned") or action=="Replace" and "Fresh friction material" or "New"
  if wear068[p.k] or p.k=="shaft" or p.k=="gearbox" and p.id>3 then
   -- Wear is read off the part, never off the laptop.
   local v=not mounted(c,p.sku) and c.used[p.sku]
   if v and v>0 then status=string.format("%.0f%% worn",v) end
   if c.spare[p.sku] then status="Replacement reserved" end
  end
  local find=c.finds094 and c.finds094[p.sku]
  if find and (p.k=="ratio" or p.k=="diff" or p.k=="converter" or p.k=="gearbox" and p.id<=3) then
   status=string.format("%d%% worn",find.wear)
  end
  if p.k=="pipes" then status=(c.pipes or 1)==p.id and "Installed" or status end
  local tip=action=="Replace" and "Reserve a replacement. Remove the worn part and check the delivery location." or p.tip
  if slots[p.k] and price==0 and c.staged[p.k]==p.id then
   local count=available(c,p.k,p.id)
   status=count==0 and "Installed" or count==1 and "1 on rack" or "Pair on rack"
   if count>0 then tip=rackHint(p.k).." These wheels already have tires." end
  end
  if slots[p.k] and freight(d) or drive(d,p) then
   if price==0 then
    local where,help=whereabouts(d,c,p)
    if status:find("worn") or status=="Broken" then where=where.."   /   "..status end
    status,tip,action=where,help,"Locate"
   elseif action=="Replace" and not slots[p.k] then
    tip="Replacement delivered outside between the doors. Old part traded in on removal."
   elseif action=="Order" then
    tip=p.tip.." Delivered on the pallet outside between the garage doors."
   end
  end
  if p.k=="gearbox" and p.id>3 then
   tip=tip.." Drain at the silver hex. For internal repairs, set the transmission on the bench and lift it by the tail."
  end
  local row={slot501=p.k,name=p.name,spec=names[p.k].."   /   "..status,tip=tip,action=action,mesh=p.mesh,price=price}
  local side=slots[p.k]
  if drive(d,p) then
   row.running500,row.offer500=true,-i
   if not c.owned[p.sku] and #wearIds(p)>0 then
    row.used500=math.floor(p.price*.58)
    row.tip=row.tip.." Used units have 35% wear."
   elseif c.owned[p.sku] and c[p.k]~=p.id and not c.spare[p.sku] and forSale(d,c,p.k,p.id)>0
     and (p.k~="gearbox" or not automatic.fault(c,p.id)) then
    row.sell500=math.max(1,math.floor(p.price*.37*(1-(c.used[p.sku] or find and find.wear or 0)/100)))
   end
  end
  if not side then row.preview440=native500.key(p.k,p.id) end
  if side then
   if action=="Order one" then
    status="Missing mate"
    row.tip="One mounted wheel to complete the pair. Shipped to the pallet outside."
   end
   local rim,t=profile.resolve(nil,side,p.id)
   row.preview440=t.service
   row.spec=names[p.k].."   /   "..rim.mesh:match("_(%d+x%d+)$").."   /   "..t[3].."   /   "..status
  end
  rows[i]=row
 end
 if freight(d) then
  for _,p in ipairs(supplies060) do rows[#rows+1]=automatic.row(p) end
 end
 return rows
end
function M.tradeDrive500(d,i,used)
 local p=items[i]
 if not p or not drive(d,p) then return false,"Choose a driveline part" end
 local row=M.rows(d)[i]
 local c=M.ensure(d)
 local b=d.business
 if used then
  if not row.used500 then return false,"Used part unavailable" end
  if b.economy and b.cash<row.used500 then return false,"Not enough cash" end
  c.owned[p.sku],c.used[p.sku]=true,35
  shadetree_delivery170.shipDrive240(d,p)
 else
  local missing=p.k=="gearbox" and automatic.fault(c,p.id)
  if missing then return false,missing end
  if not row.sell500 then return false,"Take it off the car and set it down first" end
  local _,ids=forSale(d,c,p.k,p.id)
  for _,id in ipairs(ids) do d.bay1000.items[id]=nil end
  automatic.forget(c,p.sku)
  c.owned[p.sku],c.used[p.sku]=nil,nil
  if c.finds094 then c.finds094[p.sku]=nil end
  if c.staged[p.k]==p.id then
   c.staged[p.k]=0
   for _,x in ipairs(items) do if x.k==p.k and c.owned[x.sku] then c.staged[p.k]=x.id;break end end
  end
 end
 local amount=used and -row.used500 or row.sell500
 if b.economy then b.cash=b.cash+amount end
 table.insert(b.journal,1,{name=(used and "Used " or "Sold ")..p.name,spec=b.economy and string.format("%+d USD",amount) or "Sandbox",tip="Driveline   /   $"..b.cash.." on account"})
 if #b.journal>40 then table.remove(b.journal) end
 return true,p.name..(used and "   /   Used unit ordered for delivery" or " sold")
end
function M.buyLift290(d)
 for i,p in ipairs(items) do if p.k=="postLift" then return M.buy(d,i) end end
 return false,"Lift unavailable"
end
function M.buy(d,index)
 local p=items[index]
 if not p then
  local part=type(index)=="number" and supplies060[index-#items]
  if not part then return false,"Choose a chassis part" end
  return automatic.order(d,part)
 end
 local c=state(d)
 if p.k=="postLift" and hasPost(d) then return false,"Lift already installed   /   Press E at the buttons on either blue post" end
 local price,action=cost(c,p)
 if price>0 and d.business and d.business.economy and price>d.business.cash then return false,"Not enough cash" end
 c=M.ensure(d)
 local b=d.business
 if drive(d,p) and action=="Replace" then
  local count,_,pending=reserved(d,p.sku)
  if pending>0 or count>1 then return false,"Locate the existing delivery first" end
  if p.k=="gearbox" and automatic.fault(c,p.id) then return false,"Reassemble the case before exchange" end
  if count==1 then
   for _,v in pairs(d.bay1000.items) do
    if v.drive240==p.sku then
     if v.joints080 or v.haul390 then return false,"Finish work on the loose part first" end
     coreRecord(v,p,c.used[p.sku] or 0,nil,c.auto060 and c.auto060[p.sku])
    end
   end
  elseif not mounted(c,p.sku) and c.used[p.sku] then
   local b=d.bay1000
   local id="core_"..p.sku
   local base=id
   local seq=1
   while b.items[id] do seq=seq+1;id=base.."_"..seq end
   local v=coreRecord(shadetree_delivery170.driveItem240(p),p,c.used[p.sku],nil,c.auto060 and c.auto060[p.sku])
   v.x,v.y,v.z,v.yaw=-2.25,.62,.35,0
   shadetree_loose1000.drop(v,0,0,0)
   b.items[id]=v
  end
 end
 local casing
 if action=="Replace" and slots[p.k] and freight(d) then
  local i=slots[p.k]
  local r=shadetree_running600.ensure(d)
  local _,t=profile.resolve(d,i,p.id)
  local ok,msg=tires090.order(d,r,profile.rubber500(i,p.id),t.id)
  if not ok then return false,msg end
  casing=msg
 end
 if price>0 then
  if b.economy then b.cash=b.cash-price end
  table.insert(b.journal,1,{name=p.name,spec=os.date("%b %d   %H:%M").."    /    "..(b.economy and "-"..price.." USD" or "Sandbox"),tip="Chassis parts   /   $"..b.cash.." on account"})
  if #b.journal>40 then table.remove(b.journal) end
 end
 if p.k=="postLift" then c.postLift=true;return true,"Lift installed   /   Press E at the buttons on either blue post" end
 if action=="Replace" then
  if casing then return true,casing end
  for _,id in ipairs(wearIds(p)) do
   if mounted(c,id) then c.spare[id]=true else
    c.used[id]=nil
    automatic.forget(c,id)
    local r=d.vehicle600 and d.vehicle600.running
    if r and id:sub(1,1)=="t" then r.fit[id]=nil;if r.edge068 then r.edge068[id]=nil end end
   end
  end
 end
 if drive(d,p) then
  if price>0 then
   c.owned[p.sku]=true
   shadetree_delivery170.shipDrive240(d,p)
   return true,p.name.." ordered   /   Pallet outside between the doors"
  end
  local _,where=whereabouts(d,c,p)
  if onRack(d,c,p.k,p.id)>0 then c.staged[p.k]=p.id end
  return true,p.name.."   /   "..where
 end
 if slots[p.k] and freight(d) then
  M.migrateWheels(d)
  if action=="Order one" then
   shadetree_delivery170.shipWheels(d,p,1)
   c.single094[p.sku]=nil
   return true,p.name.."   /   One mounted wheel ordered"
  end
  if action=="Order" then
   c.owned[p.sku]=true
   shadetree_delivery170.shipWheels(d,p,2)
   return true,p.name.."   /   Two mounted wheels ordered   /   Pallet outside between the doors"
  elseif price==0 then
   local _,where=whereabouts(d,c,p)
   return true,p.name.."   /   "..where
  end
 end
 if action=="Order one" then c.single094[p.sku]=nil end
 c.owned[p.sku]=true
 c.staged[p.k]=p.id
 if p.k=="pipes" then return true,p.name.."   /   Lift at either muffler in chassis work" end
 if slots[p.k] and available(c,p.k,p.id)==0 and action~="Replace" then return true,p.name.."   /   Both wheels already installed" end
 return true,p.name.."   /   "..rackHint(p.k)
end
local function sound(k)
 if shadetree_sound500 and (k=="lift" or k=="hose") then return shadetree_sound500.play(k=="hose" and "air" or "lift") end
 if shadetree_systems then shadetree_systems.sound(k) end
end
-- Each post carries the same button box. Either one is the control, in and out of chassis work.
local function postAt(S,eye,f)
 if not eye or not f or not S.centre or not S.rot or not S.data or not hasPost(S.data) then return false end
 for _,s in ipairs({1,-1}) do
  local v=S.centre+S.rot*vec3(1.52*s,-.156*s,1.20)-eye
  local depth=v:dot(f)
  if depth>.05 and depth<2.2 and (v-f*depth):length()<.16 then return true end
 end
 return false
end
-- Older bays also open chassis work from the tool menu, so only the walk-up
-- garage may treat aim at the buttons as a request to raise the car.
local function direct290(S) return S.rear1000 and S.loft130 end
M.postAt119=postAt
local function boardAt(S,eye,f)
 return S.board160 and shadetree_service.aim(S,eye,f,S.board160,.155)
end
function M.station290(S,eye,f)
 if not S or S.under then return end
 local board=boardAt(S,eye,f)
 if board and S.maintenanceTargets and S.ready1000 and shadetree_dipstick130 and shadetree_dipstick130.pick then
  -- The creeper has a generous grab radius. Do not reach past a drain.
  local h=shadetree_dipstick130.pick(S,eye,f)
  if h and (h.id=="drain" or h.id=="petcock" or h.id=="pan" or h.id:match("^spill070")) and
   h.distance<(S.board160[board]-eye):length() then return end
 end
 if board then return 27,"CREEPER",board=="handle501" and "Pick up and move" or "Roll under   /   Aim at foot end to pick up" end
 if postAt(S,eye,f) then return 27,"TWO-POST LIFT",direct290(S) and "Raise car" or "Use chassis tools" end
 if jack(S) then return jack(S).station(S,eye,f) end
end
local raise
-- A friend has this car in the air. Their game holds the lift; this one
-- only needs to know how high it is and what it stands on.
function M.export100(S)
 S=S.air120 or S
 local u=S.under
 -- What this game only copied from a friend is not its own to report.
 if not u or S.shared100 and not S.liftBase or not (S.liftBase or u.lift or u.rig350) then return end
 local clear={}
 for i=1,4 do clear[i]=profile.clear440(S.data,u,i) and true or false end
 return {lift=u.lift or u.rig350 and "jack" or nil,stands=u.stands and true or false,h=math.floor((S.raise or 0)*1000+.5)/1000,moving=S.lifting and true or false,clear=clear}
end
function M.mirror100(S,p)
 if S.liftBase then return end
 if p then
  local lift=(p.lift=="post" or p.lift=="jack") and p.lift or nil
  S.shared100=true;S.raise=math.max(0,math.min(1.8,tonumber(p.h) or 0))
  if S.under then
   S.under.lift,S.under.stands=lift,p.stands==true or nil
   S.under.clear100=type(p.clear)=="table" and p.clear or {}
  end
 elseif S.shared100 then
  S.shared100=nil;S.raise=0
  if S.under then S.under.lift,S.under.stands,S.under.clear100=nil,nil,nil end
 end
end
local function friend100(S)
 local c=shadetree_crew100
 if not c or not c.on() then return end
 return c.lifting100(S),c.beneath100(S)
end
function M.toggle(S)
 if not S or not S.centre or S.hand or S.carry or S.grip10 or S.data.service.stage=="hoist" then return false,"Park in the bay and clear the hoist and hands" end
 if S.lifting or (S.raise or 0)>.001 and not S.shared100 then return false,"Lower the car before leaving chassis work" end
 if S.under then
  if S.under.hand then return false,"Set down the part first" end
  if S.under.rig350 and S.under.rig350.sent then return false,"Clear the stands and roll the jack away" end
  -- On the floor by now. A missing wheel leaves the car on its wood blocks.
  S.under=nil;S.underTargets={};S.underParked=nil
  return true,"Chassis tools stowed"
 end
 local u,note={}
 if jack(S) then note=jack(S).enter(S,u) end
 local boarding=core_camera and boardAt(S,core_camera.getPosition(),core_camera.getForward())
 if boarding=="handle501" then
  u.hand,u.angle501="board501",(M.ensure(S.data).board501 or {}).a or 0
  note="E   Place creeper   /   Scroll   Rotate"
 end
 if direct290(S) and core_camera and postAt(S,core_camera.getPosition(),core_camera.getForward()) then
  u.hand=nil
  -- A refused lift leaves the bay as it was.
  local ok,msg=raise(S,u,"post")
  if not ok then return false,msg end
  note=msg
 end
 M.ensure(S.data).managed=true
 if shadetree_running600 then shadetree_running600.ensure(S.data) end
 S.under=u
 S.surgery,S.service,S.shortblock,S.ignition,S.timingLight,S.maintenance,S.hold=false,false,false,false,false,nil,nil
 if boarding=="creeper160" then
  u.hand=nil
  local ok,msg=shadetree_posture155.set(S,"creeper",nil,true)
  if not ok then S.under=nil;return false,msg end
  return true,msg
 end
 return true,note or hasPost(S.data) and "K at either blue post or the red floor jack" or "K at red jack, then K at red stands"
end
local function switch(c,k,delta)
 local a,j={},0
 for _,p in ipairs(slots[k] and wheelItems500 or items) do
  if p.k==k and c.owned[p.sku] then a[#a+1]=p end
 end
 -- Appended gear sets browse in ratio order on the rack.
 if k=="ratio" then table.sort(a,function(x,y) return x.id<y.id end) end
 for i,p in ipairs(a) do if c.staged[k]==p.id then j=i end end
 if #a==0 then return false,"Order at the laptop first" end
 local nextPart=a[(j-1+(delta>0 and 1 or -1))%#a+1]
 c.staged[k]=nextPart.id
 sound("switch")
 return true,nextPart.name
end
local function storeWear(c,id,n)
 if c.spare[id] then c.spare[id],c.used[id]=nil,nil else c.used[id]=n end
end
local function lowerBlock(d,post)
 -- A bare rolling project has built-in cribs in its parked model. The post
 -- lift sets a car with a wheel off down on the same wood blocks.
 if not post and not (d.vehicle600 and d.vehicle600.bare) then return wheelsOff(state(d)) end
end
local function lower(S,u)
 if u.transJack then return false,"Roll the transmission jack clear" end
 local blocks=u.lift=="post" and wheelsOff(state(S.data))
 local why=lowerBlock(S.data,u.lift=="post")
 if why then return false,why end
 local ok,msg=shadetree_chassis.lift(S,0)
 if ok then u.descending=u.lift;u.lift=nil;sound("lift") end
 return ok,ok and (blocks and "Coming down onto wood blocks   /   "..blocks or "Car coming down   /   Keep clear") or msg
end
-- One support at a time. Name the next step to free the car.
local function otherLift(u,k)
 if not u.lift or u.lift==k then return end
 if u.lift=="post" then return "Car is on the lift   /   Lower it at either blue post first" end
 return u.stands and "Car is on stands   /   Retract the red stands, then lower the red jack" or "Car is on the floor jack   /   Lower the red jack first"
end
raise=function(S,u,k)
 local up100,beneath=friend100(S)
 if up100 then return false,up100.." has this car in the air" end
 if beneath then return false,beneath.." is under the car" end
 if k=="post" and u.lift~="post" and not hasPost(S.data) then return false,"Order the two-post lift at the laptop or use the floor jack" end
 local why=otherLift(u,k)
 if why then return false,why end
 if u.lift then
  if u.stands then return false,"Retract the jack stands first" end
  return lower(S,u)
 end
 local ok,msg=shadetree_chassis.lift(S,k=="jack" and .33 or 1.60)
 if ok then u.lift=k;sound("lift") end
 return ok,ok and (k=="jack" and "Jack loaded   /   Use a stand if needed" or "Car going up   /   K at the same buttons to lower it") or msg
end
local function rack(d,c,u,k,delta)
 if u.hand and delta~=0 then return false,"K   Return the part first" end
 if u.hand then
  if k~=u.hand then return false,"Return to the "..names[u.hand].." shelf" end
  if u.looseWheel then c.staged[k]=u.part end
  u.hand=nil;u.part=nil;sound("metal")
  return true,"Returned to rack"
 end
 if delta~=0 then return switch(c,k,delta) end
 local id=c.staged[k]
 if id==0 then return false,"Order at the laptop first" end
 if reserved(d,k..id)>0 and onRack(d,c,k,id)==0 then
  local _,where=whereabouts(d,c,lookup[k..id]);return false,where
 end
 if onRack(d,c,k,id)==0 then return false,"Already fitted   /   Scroll to browse other parts" end
 u.hand=k;u.part=id;sound("metal")
 return true,lookup[k..id].name.."   /   E to fit or return"
end
local function wheel(c,u,i,j,delta)
 if not i then return false,"Aim at a wheel" end
 local n=c.wheels[i]
 if delta~=0 and j==nil then
  if n==0 then return false,"Fit a wheel first" end
  c.psi[i]=math.min(45,math.max(12,c.psi[i]+(delta<0 and -1 or 1)))
  sound("hose")
  return true,corners[i].."   /   "..c.psi[i].." psi"
 end
 if not profile.supported440(u) then return false,"Lift the car first" end
 if j then
  if n==0 or u.hand then return false,"Fit the wheel first" end
  local remove=lugLevel(c,i,j)>0
  if delta<0 and not remove then return false,"Lug already off" end
  if delta>0 and remove then return false,"Lug already secure" end
  setLug(c,i,j,remove and 0 or 3)
  sound("impact")
  return true,corners[i].."   /   "..c.lugs[i].." of 5 secured"
 end
 local k=axle(i)
 if n>0 then
  if u.hand then return false,"Set down the part first" end
  if attached(c,i)>0 then return false,corners[i].."   /   "..attached(c,i).." of 5 lugs left" end
  storeWear(c,"t"..i..n,c.wear[i])
  c.wheels[i],c.wear[i]=0,0;sound("metal")
  return true,corners[i].." wheel racked   /   Pick a "..names[k].." wheel"
 end
 if u.hand~=k then return false,"Take a wheel from the "..names[k].." shelf" end
 local id="t"..i..u.part
 c.wheels[i]=u.part
 c.wear[i],c.used[id]=c.used[id] or 0,nil
 u.hand,u.part=nil,nil;sound("metal")
 return true,"Seat all five lugs in a star pattern"
end
local function fits(c,k,id)
 if k=="gearbox" then
  if c.bell==0 then return "Fit the bellhousing" end
  if (id==4 or id==6) and c.converter>=3 then return "Drag converter fits the drag four-speed only" end
  if id>3 and c.converter==0 then return "Automatic requires a torque converter" end
  if id<=3 and c.bearing==0 then return "Manual requires the clutch stack" end
 elseif k=="bell" and c.bearing==0 and c.converter==0 then return "Fit release bearing or torque converter"
 elseif k=="converter" and c.flywheel>0 then return "Remove manual flywheel first"
 elseif k=="flywheel" and c.converter>0 then return "Remove converter first"
 elseif k=="clutch" and c.flywheel==0 then return "Fit flywheel first"
 elseif k=="pressure" and c.clutch==0 then return "Fit clutch disc first"
 elseif k=="bearing" and c.pressure==0 then return "Fit pressure plate first"
 elseif k=="diff" and c.ratio==0 then return "Fit ring and pinion first"
 elseif k=="ratio" and c.diff>0 and not c.coverOff then return "Remove the differential cover first"
 elseif k=="shaft" and (c.gearbox==0 or c.diff==0) then return "Fit gearbox and differential first" end
end
-- The gear assembly comes out through the cover (D2). The legacy route, with
-- the shaft and carrier already out, still works.
local blocked={gearbox="shaft",bell="gearbox",converter="bell",bearing="bell",pressure="bearing",clutch="pressure",flywheel="clutch",diff="shaft"}
-- The same floor intersection drives both the placement preview and the saved pose.
function M.floor501(S)
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 if f.z>=-.015 then return end
 local d=(eye.z-S.centre.z)/-f.z
 if d<.12 or d>3 or (castRayStatic(eye,f,d) or d)<d-.08 then return end
 local v=S.rot:inversed()*(eye+f*d-S.centre)
 return {x=v.x,y=v.y,a=S.under.angle501 or 0}
end
local function lift501(c,u,k)
 if u.hand then return false,"Set down the part first" end
 u.hand,u.angle501=k,(c[k] or {}).a or 0
 return true,k=="board501" and "E   Place creeper   /   Scroll   Rotate" or "E   Seat cover or set on floor   /   Scroll   Rotate"
end
local function cover(S,c,u,b,delta)
 if not profile.supported440(u) then return false,"Raise the car for driveline work" end
 if u.hand and u.hand~="cover501" then return false,"Set down the part first" end
 if c.diff==0 then return false,"Fit the carrier first" end
 if b then
  if c.coverOff then return false,"Seat the cover first" end
  if delta==0 then return false,"Scroll to turn the cover bolt" end
  local tools=shadetree_tools1000
  if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
  local key,level="coverBolt"..b,coverLevel(c,b)
  local ok,msg,step=tools.check(S.data,"under",key,delta,level,S.inspect105)
  if ok then
   if step~=0 then thread(c,b,level+step) end
   S.stroke106={age=0,delta=delta,kind="under",id=key}
   sound("socket")
  end
  return ok,msg
 end
 if delta~=0 then return false,"E   Lift or seat the cover" end
 if c.coverOff then
  if c.ratio==0 then return false,"Fit the gear assembly first" end
  if u.hand~="cover501" then return false,"Pick up the differential cover" end
  u.hand,u.angle501=nil,nil
  c.coverOff,c.cover501,c.coverMask=nil,nil,0
  sound("metal")
  return true,"Cover seated   /   Scroll up on each bolt"
 end
 local n=count(coverMask(c),coverBolts)
 for _ in pairs(c.coverTurns501 or {}) do n=n+1 end
 if n>0 then return false,"Loosen all "..coverBolts.." cover bolts   /   "..n.." left" end
 c.coverOff=true
 -- A save made mid-carry needs a recovery point. Placement replaces it.
 local pos=S.rot:inversed()*(core_camera.getPosition()-S.centre)
 c.cover501={x=pos.x,y=pos.y,a=0}
 sound("metal")
 return lift501(c,u,"cover501")
end
local function thread(S,c,k,delta,mask,bit,on)
 local level=on and 3 or c.turn068 and c.turn068[k] or 0
 local ok,msg,step=shadetree_tools1000.check(S.data,"under",k,delta,level,S.inspect105)
 if not ok or step==0 then return nil,ok,msg end
 local stop=level+step
 c.turn068=c.turn068 or {}
 c.turn068[k]=(stop==1 or stop==2) and stop or nil
 if not next(c.turn068) then c.turn068=nil end
 if on~=(stop==3) then mask=mask+(on and -bit or bit) end
 return mask,true,msg
end
local function serviceMount(S,c,u,k,delta)
 local name,j=mountKey(k)
 if not name and k~="cross" then return end
 if u.hand then return false,"Set down the part first" end
 if (not profile.supported440(u)) then return false,"Raise and support the car first" end
 if name=="housing" then
  if c.gearbox>0 or c.bell==0 then return false,"Expose the bellhousing first" end
 else
  if c.shaft>0 then return false,"Remove the driveshaft first" end
  if c.gearbox==0 then return false,"Fit the transmission first" end
  if not u.transJack then return false,"Set the yellow transmission jack first" end
 end
 if k=="cross" then
  if delta~=0 then return false,"K   Lift or seat the crossmember" end
  if c.crossOff then
   if c.crossLoose090 and not u.crossFit090 then return false,"Bring the loose crossmember to the rails" end
   if mask130(c,"case")~=3 then return false,"Secure the transmission flange first" end
   c.crossOff,c.cross130,c.crossLoose090=nil,0,nil
   sound("metal")
   return true,"Crossmember seated   /   Secure both rail bolts"
  end
  if partialMount(c,"cross") then return false,"Finish backing out both bolts" end
  if mask130(c,"cross")~=0 then return false,"Crossmember bolts left   /   "..count(mask130(c,"cross"),2) end
  c.crossOff,c.cross130=true,nil
  sound("metal")
  if S.rear1000 and freight(S.data) then
   local v=shadetree_bay1000.item120("u5cross130","Transmission crossmember")
   v.drive240="cross090"
   c.crossLoose090=true
   return shadetree_bay1000.carry340(S,nil,v)
  end
  return true,"Crossmember clear   /   Release the transmission flange"
 end
 if name=="case" and not crossOff(c) then return false,"Remove the crossmember first" end
 if name=="cross" and crossOff(c) then return false,"Seat the crossmember first" end
 local mask,bit=mask130(c,name),2^(j-1)
 local on=math.floor(mask/bit)%2==1
 if delta==0 then return false,"Scroll to turn this bolt" end
 local tools=shadetree_tools1000
 if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
 local stroke
 if S.rear1000 or partialMount(c,name) then
  local nextMask,ok,msg=thread(S,c,k,delta,mask,bit,on)
  if not nextMask then return ok,msg end
  mask,stroke=nextMask,msg
 else
  local fit,why=tools.feedback111(S,"under",k,on and 3 or 0)
  if fit~="fit" then return false,S.inspect105 and tools.inspect("under",k) or why end
  if on==(delta>0) then return false,on and "Already tight" or "Already loose" end
  mask=mask+(on and -bit or bit)
 end
 S.stroke106={age=0,delta=delta>0 and 1 or -1,kind="under",id=k}
 c[name.."130"]=mask~=3 and mask or nil
 sound("socket")
 return true,stroke or mounts[name].."   /   "..count(mask,2).." of 2 secured"
end
local function turnDrive(S,c,u,k,delta)
 local id,j=driveKey(k)
 local h=hardware[id]
 if not h then return end
 if u.hand then return false,"Put the part back first" end
 if not profile.supported440(u) then return false,"Raise and support the car first" end
 if c[h.part]==0 then return false,"Fit "..names[h.part].." first" end
 if h.lock and c[h.lock]~=0 then return false,"Remove "..names[h.lock].." first" end
 local mask,bit=secured(c,id),2^(j-1)
 local on=math.floor(mask/bit)%2==1
 if delta==0 then return false,"Scroll to turn the "..h.label.." bolt" end
 local tools=shadetree_tools1000
 if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
 local stroke
 if S.rear1000 or partialDrive(c,id) then
  local nextMask,ok,msg=thread(S,c,k,delta,mask,bit,on)
  if not nextMask then return ok,msg end
  mask=nextMask
  stroke=msg
 else
  local fit,why=tools.feedback111(S,"under",k,on and 3 or 0)
  if fit~="fit" then return false,S.inspect105 and tools.inspect("under",k) or why end
  if on==(delta>0) then return false,on and "Already tight" or "Already loose" end
  mask=mask+(on and -bit or bit)
 end
 S.stroke106={age=0,delta=delta>0 and 1 or -1,kind="under",id=k}
 c[id.."160"]=mask~=2^h.n-1 and mask or nil
 sound("socket")
 return true,stroke or h.label.."   /   "..count(mask,h.n).." of "..h.n.." secured"
end
local function wheelBlocked(S,k)
 local u=S.under
 local i=k and tonumber(k:match("^lug([1-4])_") or k:match("^wheel([1-4])$"))
 if not i or profile.clear440(S.data,u,i) then return end
 if u.rig350 then return "Lift this corner until the tire clears the floor" end
 return u.lift=="jack" and "Set the stands first" or "E   Raise with the red jack first"
end
local function work(S,k,delta)
 local u=S.under
 if not u then return false,"Select chassis work" end
 if u.hand=="cover501" or u.hand=="board501" then
  if delta~=0 then
   u.angle501=((u.angle501 or 0)+delta*math.pi/8)%(2*math.pi)
   return true,"E   Place here"
  end
  local c=M.ensure(S.data)
  if u.hand=="cover501" and k=="cover" then return cover(S,c,u,nil,0) end
  local pose=M.floor501(S)
  if not pose then return false,"Aim at the floor within reach" end
  c[u.hand]=pose
  u.hand,u.angle501=nil,nil
  sound("metal")
  return true,"Set down"
 end
 if k=="joint068" then
  local c=state(S.data)
  if c.shaft==0 or u.hand or delta~=0 then return false,"E   Twist yoke by hand" end
  local amount=.08+math.max(0,(c.shaftWear160 or 0)-35)*.035
  sound(amount>.75 and "metal" or "hose")
  if S.rear1000 and not S.inspect105 then return true,amount>.75 and "Clunk   /   Slack at reversal" or "Quiet" end
  return true,string.format("Yoke play   %.2f mm   /   %s",amount,amount>.75 and "Clunk" or "Quiet")
 end
 if k and k:match("^at[456]_") then return automatic.use(S,M.ensure(S.data),k,delta) end
 if k=="coverLoose501" and state(S.data).coverOff and delta==0 then return lift501(M.ensure(S.data),u,"cover501") end
 if k=="handle501" and delta==0 then return lift501(M.ensure(S.data),u,"board501") end
 if u.rig350 then
  local function interlock()
   return u.transJack and "Roll the transmission jack clear" or lowerBlock(S.data,u.lift=="post")
  end
  if k=="stands" then return false,"Pick up one stand at a time" end
  local ok,msg=jack(S).use(S,k,delta,interlock,sound)
  if ok~=nil then return ok,msg end
 end
 if S.lifting then return false,"Lift moving" end
 if u.hand and not k and delta==0 and not u.machine then
  local p=lookup[u.hand..u.part]
  if not u.looseWheel and not drive(S.data,p) then return false,"Aim at the car or yellow parts rack" end
  -- Rack parts and takeoffs stay allocated to the rack until a floor placement succeeds.
  local B,b=shadetree_bay1000,S.data.bay1000
  local id=u.looseWheel or B.key170(b)
  if not u.looseWheel then
   if onRack(S.data,state(S.data),u.hand,u.part)==0 then return false,"Part already reserved" end
   b.items[id]=shadetree_delivery170.driveItem240(p)
  end
  local ok,msg=B.placeWheel(S,id)
  if not ok and not u.looseWheel then b.items[id]=nil end
  if ok then u.hand,u.part,u.looseWheel,u.tireSide,u.balanced=nil,nil,nil,nil,nil end
  return ok,msg or "Part set down"
 end
 if not k then return false,"Aim at the car or yellow parts rack" end
 local cap=k and tonumber(k:match("^cap090([1-4])$"))
 if cap then return caps090.takeProjectCap(S,M.ensure(S.data),cap,delta) end
 local why=wheelBlocked(S,k)
 if why then return false,why end
 local loose=k:match("^pickup_(.+)$")
 if loose then
  local v=S.data.bay1000.items[loose]
  if v and (v.drive240=="core090" or v.drive240=="cross090" or v.at060 or v.run500 and shadetree_running600) then
   if v.haul390 or u.hand or S.grip10 or delta~=0 then return false,"E   Pick up part" end
   return shadetree_bay1000.carry340(S,loose)
  end
  local p=v and lookup[v.wheel2302 or v.drive240]
  if not p or v.haul390 or u.hand or S.grip10 or delta~=0 then return false,"E   Pick up part" end
  u.looseWheel,u.hand,u.part=loose,p.k,p.id
  S.wake10=true;S.dirtyBench1000=true
  return true,p.name..(slots[p.k] and "   /   E on empty hub or clear floor" or "   /   E on matching socket, rack or clear floor")
 end
 if k=="creeper160" then
  if delta~=0 then return false,"E   Roll under" end
  return shadetree_posture155.set(S,"creeper",nil,true)
 end
 if S.posture155 and S.posture155.roll and (k=="jack" or k=="stands" or k=="post") then return false,"Esc   Roll clear first" end
 if k=="jack" or k=="stands" or k=="post" then
  local up100,beneath=friend100(S)
  if up100 then return false,up100.." has this car in the air" end
  if beneath then return false,beneath.." is under the car" end
 end
 local c=M.ensure(S.data)
 local hub=tonumber(k:match("^wheel([1-4])$"))
 if hub and delta==0 and c.wheels[hub]>0 and c.lugs[hub]==0 and attached(c,hub)>0 then
  return false,corners[hub].."   /   Finish loosening "..attached(c,hub).." lug(s)"
 end
 if shadetree_running600 then
  local ok,msg=shadetree_running600.before(S,k,delta)
  if ok~=nil then return ok,msg end
 end
 if k=="pipes" or k=="pipeRight" then
  if u.hand and u.hand~="pipes" then return false,"Set the part down first" end
  if not profile.supported440(u) then return false,"Raise and support the car first" end
  if c.pipes==0 then
   if S.rear1000 and freight(S.data) then
    if u.hand~="pipes" or not u.looseWheel or delta~=0 then return false,"Bring the loose exhaust to the hangers" end
    c.staged.pipes=u.part
    u.hand,u.part=nil,nil
   elseif delta~=0 then return switch(c,"pipes",delta) end
   c.pipes,c.pipe160=c.staged.pipes,0
   sound("metal")
   return true,"Pipes on hangers   /   Secure four front bolts and two rear clamps"
  end
  if u.hand then return false,"Pipes already fitted" end
  if delta~=0 then return false,"Scroll on the exhaust clamps" end
  if partialDrive(c,"pipe") then return false,"Exhaust   /   Finish loosening partially threaded bolts" end
  local left=count(secured(c,"pipe"),6)
  if left>0 then return false,"Dual exhaust   /   "..left.." bolts left   /   9/16 in" end
  local p=lookup["pipes"..c.pipes]
  c.pipes,c.pipe160=0,nil
  sound("metal")
  if S.rear1000 and freight(S.data) then
   return shadetree_bay1000.carry340(S,nil,shadetree_delivery170.driveItem240(p))
  end
  return true,"Pipes down   /   Left floor beside the car"
 end
 local turned,result=turnDrive(S,c,u,k,delta)
 if turned~=nil then return turned,result end
 local handled,info=serviceMount(S,c,u,k,delta)
 if handled~=nil then return handled,info end
 local slot=k:match("^rack_(.+)")
 if slot and slot~="pipes" and names[slot] then return rack(S.data,c,u,slot,delta) end
 local i,j=k:match("^lug([1-4])_([1-5])$")
 i=tonumber(i or k:match("^wheel([1-4])$") or k:match("^valve([1-4])$"))
 if i then
  local equipment=S.data.business.decor500 or {}
  if k:match("^valve") and delta==0 then
   if not equipment.air then return false,"Scroll to change pressure" end
   local mate=i%2==1 and i+1 or i-1
   if c.wheels[i]==0 or c.wheels[mate]==0 then return false,"Fit both wheels first" end
   c.psi[mate]=c.psi[i];sound("hose")
   return true,names[axle(i)].." matched at "..c.psi[i].." psi"
  end
  if not S.rear1000 and k:match("^wheel") and equipment.impact and delta~=0 then
   if not profile.supported440(u) then return false,"Lift the car first" end
   if u.hand or c.wheels[i]==0 then return false,"Fit the wheel first" end
   for nut=1,5 do
    if shadetree_tools1000 then shadetree_tools1000.clearProgress(S.data,"under","lug"..i.."_"..nut) end
    if delta<0 then setLug(c,i,nut,0)
    elseif lugLevel(c,i,nut)<3 then setLug(c,i,nut,3) end
   end
   sound("impact")
   return true,corners[i]..(delta<0 and "   /   Five lugs released" or "   /   Five lugs secured")
  end
  if S.rear1000 and j then
   if delta==0 then return false,"Scroll to turn each lug" end
   if not profile.supported440(u) then return false,"Lift the car first" end
   if u.hand or c.wheels[i]==0 then return false,"Fit the wheel first" end
   j=tonumber(j)
   local level=lugLevel(c,i,j)
   local tools=shadetree_tools1000
   if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
   local ok,msg,step=tools.check(S.data,"under",k,delta,level,S.inspect105)
   if ok then
    if step~=0 then setLug(c,i,j,level+step) end
    sound("socket")
    S.stroke106={age=0,delta=delta,kind="under",id=k}
   end
   return ok,msg
  elseif S.rear1000 and delta~=0 and k:match("^wheel") then
   return false,"Aim at a lug nut or the tire valve"
  end
  local old=c.wheels[i]
  local ok,msg=wheel(c,u,i,tonumber(j),delta)
  if ok and old>0 and c.wheels[i]==0 and freight(S.data) then
   -- Make the takeoff immediately visible, even if an old save selected slicks.
   c.staged[axle(i)]=old
   if S.rear1000 then
    local v=shadetree_delivery170.wheelItem340(S.data,lookup[axle(i)..old],i)
    if shadetree_bay1000.capture360 then shadetree_bay1000.capture360(S,v,i,old) end
    v.wear340,v.psi340,v.from340=c.used["t"..i..old] or 0,c.psi[i],i
    local running=S.data.vehicle600 and S.data.vehicle600.running
    if running and running.rubber090 then
     local slot=profile.wheel(i,old)
     v.rubber090,running.rubber090[slot]=running.rubber090[slot],nil
     if v.rubber090 then v.rubber090.wear=v.wear340 end
    end
    v.edge068=running and running.edge068 and running.edge068["t"..i..old] or nil
    return shadetree_bay1000.carry340(S,nil,v,i)
   end
   msg=corners[i].." wheel on yellow rack   /   E   Pick up replacement"
  end
  return ok,msg
 end
 local bolt=tonumber(k:match("^coverBolt(%d+)$"))
 if k=="cover" or bolt and bolt>=1 and bolt<=coverBolts then return cover(S,c,u,bolt,delta) end
 if delta~=0 then return false,"Use K" end
 if u.hand and u.hand~=k then return false,"Holding "..names[u.hand].."   /   Fit or return to rack" end
 if k=="jack" or k=="post" then return raise(S,u,k) end
 if k=="stands" then
  if u.lift~="jack" then return false,"Raise with red jack first" end
  if u.stands then
   if u.transJack then return false,"Roll the transmission jack clear" end
   local why=wheelsOff(c)
   if why then return false,why end
  end
  u.stands=not u.stands;sound("metal")
  return true,u.stands and "Stands locked" or "Stands clear"
 end
 if not profile.supported440(u) then return false,"Raise the car for driveline work" end
 if k=="transJack" then
  if u.transJack and c.gearbox>0 and mountFault(c) then return false,mountFault(c) end
  u.transJack=not u.transJack;sound("lift")
  return true,u.transJack and "Gearbox supported" or "Transmission jack clear"
 end
 if not names[k] or slots[k] or k=="pipes" then return false,"Aim at drivetrain" end
 if k=="gearbox" and not u.transJack then return false,"Set yellow transmission jack first" end
 if c[k]>0 then
  if u.hand then return false,"Socket occupied" end
  local lock=blocked[k]
  if lock and c[lock]>0 then return false,"Remove "..names[lock].." first" end
  if k=="gearbox" then
   if not c.crossOff then return false,"Remove the crossmember first" end
   if partialMount(c,"case") then return false,"Finish backing out both bolts" end
  if mask130(c,"case")>0 then return false,"Flange bolts left   /   "..count(mask130(c,"case"),2) end
   c.case130,c.crossOff=nil,nil
  elseif k=="bell" then
   if partialMount(c,"housing") then return false,"Finish backing out both bolts" end
  if mask130(c,"housing")>0 then return false,"Bellhousing bolts left   /   "..count(mask130(c,"housing"),2) end
   c.housing130=nil
  end
  if k=="ratio" and c.diff>0 and not c.coverOff then return false,"Remove the differential cover first" end
  local id=joint[k]
  if id then
   if partialDrive(c,id) then return false,hardware[id].label.."   /   Finish loosening partially threaded bolts" end
   local left=count(secured(c,id),hardware[id].n)
   if left>0 then return false,hardware[id].label.."   /   "..left..(left==1 and " bolt left" or " bolts left") end
   c[id.."160"]=nil
  end
  local takeoff=lookup[k..c[k]]
  local exchange=c.spare[takeoff.sku]
  local heldCore
  if drive(S.data,takeoff) and (exchange or k=="shaft" and c.broken) then
   local broken=k=="shaft" and c.broken or nil
   heldCore=coreRecord(shadetree_delivery170.driveItem240(takeoff),takeoff,broken and 100 or mounted(c,takeoff.sku) or 0,broken,c.auto060 and c.auto060[takeoff.sku])
  end
  if k=="shaft" then
   if not c.broken then storeWear(c,k..c[k],c.shaftWear160 or 0) end
   c.shaftWear160=nil
  elseif k=="gearbox" and c[k]>3 then
   if exchange then automatic.forget(c,takeoff.sku) end
   storeWear(c,k..c[k],c.autoWear160 or 0)
   c.autoWear160=nil
  end
  if k=="shaft" and c.broken then
   local sku=k..c[k]
   if not c.spare[sku] then c.owned[sku]=nil end
   c.broken,c.spare[sku]=nil,nil
   if c.staged[k]==c[k] and not c.owned[sku] then
    c.staged[k]=0
    for i=1,3 do if c.owned[k..i] then c.staged[k]=i;break end end
   end
   c[k]=0;sound("metal")
   if heldCore then return shadetree_bay1000.carry340(S,nil,heldCore) end
   return true,"Broken shaft scrapped   /   Fit replacement"
  end
  if wear068[k] then storeWear(c,k..c[k],c[wear068[k]] or 0);c[wear068[k]]=nil end
  if k=="clutch" then storeWear(c,"clutch"..c[k],c.clutchWear);c.clutchWear=0 end
  c[k]=0;sound("socket")
  if drive(S.data,takeoff) then
   if heldCore then return shadetree_bay1000.carry340(S,nil,heldCore) end
   c.staged[k]=takeoff.id
   u.hand,u.part=k,takeoff.id
   return true,takeoff.name.."   /   E   Set down on clear floor"
  end
  return true,names[k].." returned to rack"
 end
 if u.hand~=k then return false,freight(S.data) and "Pick up the "..names[k].." to fit it" or "Take "..names[k].." from yellow rack" end
 if not u.looseWheel and onRack(S.data,c,k,u.part)==0 then return false,"Pick up the actual part first" end
 local why=fits(c,k,u.part) or incomplete(c,prerequisite[k])
 if why then return false,why end
 if k=="gearbox" then
  local missing=automatic.fault(c,u.part)
  if missing then return false,missing end
  if mask130(c,"housing")~=3 then return false,"Secure both bellhousing bolts first" end
  c.case130,c.crossOff=0,true
 elseif k=="bell" then c.housing130=0
 elseif k=="shaft" and mountFault(c) then return false,mountFault(c) end
 c[k]=u.part
 if joint[k] then c[joint[k].."160"]=0 end
 if k=="shaft" or k=="gearbox" and u.part>3 then
  local sku=k..u.part
  c[k=="shaft" and "shaftWear160" or "autoWear160"],c.used[sku]=c.used[sku],nil
 end
 if wear068[k] then
  local id=k..u.part
  c[wear068[k]],c.used[id]=c.used[id],nil
 end
 if k=="clutch" then
  local id="clutch"..u.part
  c.clutchWear,c.used[id]=c.used[id] or 0,nil
 end
 u.hand,u.part=nil,nil;sound("socket")
 if joint[k] then return true,names[k].." seated   /   "..incomplete(c,joint[k]) end
 if k=="gearbox" or k=="bell" then return true,names[k].." seated   /   Secure both bolts" end
 return true,names[k].." secured"
end
function M.use(S,k,delta)
 if S.grip10 then return false,"Fit or set down the part in hand first" end
 local loose=S.under and S.under.looseWheel
 local ok,msg=work(S,k,delta or 0)
 -- Save the serviced wheel itself before a possible floor drop or reload.
 if ok and loose and S.under and S.under.hand and S.under.balanced and k and k:match("^run_") then
  local v=S.data.bay1000.items[loose]
  local p=v and lookup[v.wheel2302]
  if p then
   local i=S.under.balanced
   local fresh=shadetree_delivery170.wheelItem340(S.data,p,i)
   v.label,v.model,v.w,v.l,v.h=fresh.label,fresh.model,fresh.w,fresh.l,fresh.h
   v.cage360=nil
   local t=v.rubber090
   local c=M.ensure(S.data)
   v.from340,v.wear340,v.edge068,v.psi340=i,t and t.wear or 0,t and t.edge,c.psi[i]
   S.dirtyBench1000=true
  end
 end
 if ok and loose and S.under and S.under.looseWheel and not S.under.hand then
  -- Consume a loose record only after a successful fit or rack return.
  local v=S.data.bay1000.items[loose]
  local i=k and tonumber(k:match("^wheel([1-4])$"))
  if v and v.wheel2302 and i and v.from340 and v.wear340 then
   local c=M.ensure(S.data)
   c.wear[i],c.psi[i]=v.wear340,v.psi340
   c.used["t"..v.from340..c.wheels[i]]=nil
   local running=S.data.vehicle600 and S.data.vehicle600.running
   if running then
    local slot=profile.wheel(i,c.wheels[i])
    running.rubber090=running.rubber090 or {}
    running.rubber090[slot]=v.rubber090
    if v.rubber090 then running.fit[slot]=v.rubber090.choice end
   end
   if running and running.edge068 and i<=2 then
    running.edge068["t"..v.from340..c.wheels[i]]=nil
    running.edge068["t"..i..c.wheels[i]]=v.edge068
   end
  end
  if v and v.wheel2302 and not i and v.rubber090 and v.from340 then
   local r=S.data.vehicle600.running
   local slot=profile.wheel(v.from340,lookup[v.wheel2302].id)
   r.rubber090=r.rubber090 or {}
   r.rubber090[slot]=v.rubber090
  end
  S.data.bay1000.items[loose]=nil
  S.under.looseWheel=nil;S.wake10=true;S.dirtyBench1000=true
 end
 if ok and (wear068[k] or k=="shaft" or k=="gearbox" or k=="clutch") then
  local c=M.ensure(S.data)
  c.driveRev160=((c.driveRev160 or 0)+1)%2147483648
 end
 if ok and shadetree_running600 then shadetree_running600.after(S,k) end
 local u=S.under
 if ok and S.rear1000 and u and u.hand and u.part and not u.machine and not u.balanced and freight(S.data)
   and k and (k:match("^pickup_") or k:match("^rack_") or k==u.hand) then
  local p=lookup[u.hand..u.part]
  if p and (slots[p.k] or drive(S.data,p)) then
   local side=slots[p.k]
   if side and not u.looseWheel then side=rackSide500(S.data,state(S.data),p.k,p.id) end
   local id=u.looseWheel
   local v=not id and (side and shadetree_delivery170.wheelItem340(S.data,p,side) or shadetree_delivery170.driveItem240(p))
   u.hand,u.part,u.looseWheel=nil,nil,nil
   local ok,note=shadetree_bay1000.carry340(S,id,v,side)
   local r=S.data.vehicle600 and S.data.vehicle600.running
   if ok and v and side and r and r.rubber090 then
    local slot=profile.wheel(side,p.id)
    local actual=S.data.bay1000.items[S.grip10] or v
    actual.rubber090,r.rubber090[slot]=r.rubber090[slot],nil
    if actual.rubber090 then
     actual.from340,actual.wear340,actual.edge068,actual.psi340=side,actual.rubber090.wear,actual.rubber090.edge,state(S.data).psi[side]
    end
   end
   return ok,note
  end
 end
 if S.under then S.under.resultKey=k;S.under.message=msg;S.under.ttl=ok and .75 or 2 end
 return ok,msg
end
-- Exchange an entire unused delivery at the opposite hub. A single wheel,
-- an in-transit mate or a takeoff never creates a second pair.
local function exchangePair(S,v,p,i,apply)
 local d=S.data
 local c=state(d)
 local q=lookup[axle(i)..p.id]
 local function refuse(why) return not apply,corners[i].." hub   /   "..why end
 if not q or q.price~=p.price then return refuse("Needs a "..axle(i).." wheel") end
 if c.owned[q.sku] then return refuse("Pick up "..q.name) end
 if not c.owned[p.sku] or available(c,p.k,p.id)~=2 or reserved(d,p.sku)~=2 or reserved(d,q.sku)>0 then
  return refuse("Exchange needs both unused wheels") end
 local r=d.vehicle600 and d.vehicle600.running
 for _,part in ipairs({p,q}) do
  for _,id in ipairs(wearIds(part)) do
   if c.used[id] or c.spare[id] or r and r.fit and r.fit[id] then return refuse("Only unused pairs can be exchanged") end
  end
 end
 local mate
 for id,w in pairs(d.bay1000.items) do
  if w.wheel2302==p.sku and w~=v then mate=id end
 end
 if not mate or d.bay1000.items[S.grip10]~=v or v.from340 or d.bay1000.items[mate].from340 then
  return refuse("Exchange needs both unused wheels") end
 if not apply then return true,"E   Exchange both for "..q.name.."   /   Free" end
 if not shadetree_delivery170.exchangeWheels340(S,q,mate) then return refuse("Set the other wheel on clear ground") end
 c.owned[p.sku],c.owned[q.sku]=nil,true
 if c.staged[p.k]==p.id then
  c.staged[p.k]=0
  for _,x in ipairs(wheelItems500) do if x.k==p.k and c.owned[x.sku] then c.staged[p.k]=x.id;break end end
 end
 c.staged[q.k]=q.id
 return true,"Pair exchanged free   /   E   Fit "..q.name
end
-- Where a part in hand goes. The opening is what you look at, so aim is judged
-- from the part's own seat, not from the small point used to grab a fitted one.
local function seatAt(S,eye,f,k)
 local seat=S.underSeats and S.underSeats[k]
 if not seat then return end
 local v=seat-eye
 local depth=v:dot(f)
 return depth>.05 and depth<2.6 and (v-f*depth):length()<.17
end
local function notYet(S,c,p)
 local k=p.k
 if c[k]~=0 then return lookup[k..c[k]].name.." still fitted" end
 if not profile.supported440(S.under) then return "Raise the car for driveline work" end
 if k=="gearbox" and not S.under.transJack then return "Set yellow transmission jack first" end
 return fits(c,k,p.id)
end
-- A failed mechanical check or wrong axle leaves the part in hand.
function M.grip240(S,eye,f,v,apply)
 local u=S.under
 if not u or u.hand then return end
 if v.run500 and shadetree_running600 then return shadetree_running600.grip500(S,eye,f,v,apply) end
 if v.drive240=="cross090" then
  local t=S.underTargets or {}
  if not shadetree_service.aim(S,eye,f,{cross=t.cross},.075) then return end
  if not apply then return true,"E   Seat the crossmember" end
  local c=M.ensure(S.data)
  if not c.crossOff then return false,"Check transmission mounting points" end
  u.crossFit090=true
  local ok,msg=serviceMount(S,c,u,"cross",0)
  u.crossFit090=nil
  if ok then
   S.data.bay1000.items[S.grip10]=nil
   S.grip10=nil;S.dirtyBench1000=true
  end
  return ok,msg
 end
 local p=lookup[v.coreSku090 or v.drive240 or v.wheel2302]
 if not p then return end
 local t=S.underTargets or {}
 local rack="rack_"..p.k
 local choices={[rack]=t[rack]}
 if slots[p.k] then
  for i=1,4 do
   if state(S.data).wheels[i]==0 then choices["wheel"..i]=t["wheel"..i] end
  end
  choices.run_changer=t.run_changer
  choices.run_counter=t.run_counter
 elseif p.k=="pipes" then choices.pipes,choices.pipeRight=t.pipes,t.pipeRight
 else choices[p.k]=t[p.k] end
 local k=shadetree_service.aim(S,eye,f,choices,slots[p.k] and .112 or p.k=="pipes" and .14 or .048)
 if not k and not slots[p.k] and p.k~="pipes" and seatAt(S,eye,f,p.k) then k=p.k end
 if not k then return end
 if k==p.k and p.k~="pipes" and not slots[p.k] and not v.coreSku090 then
  local why=notYet(S,state(S.data),p)
  if not apply and debugDrawer and debugDrawer.drawSphere and ColorF and S.underSeats and S.underSeats[k] then
   debugDrawer:drawSphere(S.underSeats[k],.02,why and ColorF(1,.5,.1,.95) or ColorF(.12,1,.4,.95))
  end
  if why then return not apply,why end
 end
 if v.coreSku090 then
  if v.coreAuto090 then
   local missing=automatic.fault({auto060={[p.sku]=v.coreAuto090}},p.id)
   if missing then return not apply,missing end
  end
  if v.broken090 then return not apply,"Fractured shaft   /   Scrap at delivery pallet" end
  if k==rack then return not apply,"Set down or scrap at the delivery pallet" end
  local c=state(S.data)
  if c[p.k]~=0 or c.spare[p.sku] or c.used[p.sku]~=nil or c.auto060 and c.auto060[p.sku] then
   return not apply,"Remove the fitted part and clear its rack slot first"
  end
 end
 if v.joints080 then return not apply,"Finish both U-joints before refitting or racking" end
 local i=tonumber(k:match("^wheel([1-4])$"))
 if i and axle(i)~=p.k then return exchangePair(S,v,p,i,apply) end
 if i then
  local entry=profile.service500[v.model]
  if entry and (i%2==1 and v.model:match("_R$") or i%2==0 and entry.tire.rightService) then
   return not apply,"Directional wheel   /   Fit to "..corners[i%2==1 and i+1 or i-1]
  end
 end
 if not apply then return true,k==rack and "E   Return to rack" or k=="run_changer" and "E   Use tire changer" or k=="run_counter" and "E   Tire service" or "E   Fit "..p.name end
 local id=S.grip10
 u.hand,u.part,u.looseWheel=p.k,p.id,id
 local entry=profile.service500[v.model]
 if entry then
  u.tireSide=v.from340 or (v.model:match("_R$") and slots[p.k]+1 or entry.tire.rightService and slots[p.k] or nil)
 end
 S.grip10=nil
 local ok,msg=M.use(S,k,0)
 if ok and v.coreSku090 then
  local c=state(S.data)
  c.spare[p.sku]=c.owned[p.sku] or nil
  c.owned[p.sku]=true
  c[wear068[p.k] or (p.k=="clutch" and "clutchWear" or p.k=="shaft" and "shaftWear160" or "autoWear160")]=v.coreWear090
  if v.coreAuto090 then c.auto060=c.auto060 or {};c.auto060[p.sku]=v.coreAuto090 end
 end
 if not ok then
  u.hand,u.part,u.looseWheel,u.tireSide=nil,nil,nil,nil
  S.grip10=id
 end
 return ok,msg
end
-- All moving pieces are keyed by socket + variant. No native wheel mutation here.
local half=math.pi*.5
local shelf={
 front={-1.19,.38},rear={1.18,.38},
 gearbox={-.62,.27},bell={-.04,.34},diff={.35,.295},ratio={.69,.30},
 flywheel={-.62,.834},clutch={-.33,.834},pressure={-.03,.834},bearing={.2,.834},converter={.52,.834},shaft={0,1.36}
}
local depth={.091,.105,.113,.141,.144,.127}
local function tireDepth(i,n) return i<=2 and n==4 and .067 or depth[n] or .10 end
local function model(k,n) return lookup[k..n].mesh end
function M.loose513(S,id,o,p,q,show)
 if automatic.loose(S,id,o,p,q,show) then return true end
 if o.drive240 and not o.broken090 and (o.coreSku090 or o.drive240):match("^shaft[123]$") and id~=S.grip10 and not o.haul390 and o.x and
  not (shadetree_delivery170 and shadetree_delivery170.inside and shadetree_delivery170.inside(o.x,o.y)) then
  S.joint068=S.joint068 or {}
  local box=shadetree_bounds1000[o.model]
  local middle=p+q*vec3(box.x,box.y,box.z+box.h*.5)
  local arm=q*(box.h>box.w and vec3(0,0,box.h*.5-.053) or vec3(box.w*.5-.055,0,0))
  for j=1,2 do
   local anchor=middle+arm*(j==1 and 1 or -1)
   S.joint068[id.."@"..j]=anchor
   local stage=o.joints080 and o.joints080[j==1 and "front" or "rear"]
   if stage then
    local vise=stage==1 and 0 or (stage==2 or stage==3) and 1 or stage==4 and 2
    local axis=quatFromEuler(0,0,o.yaw or 0)*S.rot
    if vise then show("jig080_"..id..j..vise,"r80vise"..vise,anchor,axis) end
    local ring=stage>=6 and anchor+axis*vec3(0,.047,0) or anchor+axis*vec3(j==1 and .095 or -.095,-.025,-o.h*.5+.003)
    local face=stage>=6 and axis or quatFromEuler(-math.pi*.5,0,0)*axis
    show("ring080_"..id..j,"r80circlip",ring,face)
   end
  end
 end
 local spec=lookup[o.coreSku090 or o.drive240]
 if not spec or not drive513.support(spec.k,spec.id) then return false end
 local inside=id==S.grip10 and S.inspect105
 local c=o.coreSku090 and {used={[o.coreSku090]=o.coreWear090}} or state(S.data)
 local m=drive513.model(c,spec.k,spec.id,o.model,false,inside)
 if o.broken090 and not inside then m="u5tube160"..spec.id.."Broken513" end
 if inside then p,q=drive513.inspect(S,spec.k,o,o.yaw)
 elseif id==S.grip10 then S.driveTurn513=nil end
 if not inside and m==o.model then return false end
 show("part"..id.."_"..m,m,p,q)
 return true
end
local function partial(S)
 local d=S.data
 local c=d and d.business and d.business.car500
 return S.id and c and c.managed and (c.gearbox==0 or c.diff==0 or c.shaft==0 or wheelsFault(c)~=nil or coverFault(c)~=nil or automatic.fault(c,c.gearbox)~=nil
  or shadetree_chassis and shadetree_chassis.pending410 and shadetree_chassis.pending410(S,c))
end
-- Native meshes can share a slot, and the wheel flexbodies receive D/DD/DDD
-- suffixes at spawn. Snapshot each resolved name once, alongside chassis.mask.
local runningNames={stg_ladder130=true}
for _,id in ipairs({"upperarm_F","lowerarm_F","hub_F","tierod_F","tierod_M","steeringbox","idler","pitman","idlerbracket",
 "axle_R","axlemounts_R","axlemounts_F","upperarm_R","lowerarm_R","coilover_R","leafmounts","leafblock_R","leaf_R",
 "brakedrum_RR","brakedrum_RL","transmission","transmission_A","driveshaft","spring_F","shock_F","shock_R","swaybar_F","swaybar_R"}) do
 runningNames["barstow_"..id]=true
end
function M.hideBare(S,v)
 if not S or not S.centre or not S.id or not v or not shadetree_chassis then return end
 if not S.under and not partial(S) then
  if S.underSnapshot and S.hiddenWheels==S.underSnapshot then shadetree_chassis.mask(S,true) end
  S.underSnapshot=nil
  caps090.nativeCaps(S,v,false)
  return
 end
 caps090.nativeCaps(S,v,true)
 if not S.hiddenWheels then shadetree_chassis.mask(S,false) end
 local hidden=S.hiddenWheels
 if not hidden or S.underSnapshot==hidden then return end
 local a=core_vehicle_manager.getVehicleData(S.id)
 if not a or not a.vdata or not a.vdata.flexbodies then return end
 S.underSnapshot=hidden
 for _,body in pairs(a.vdata.flexbodies) do
  local name=body.mesh
  if name and hidden[name]==nil and (profile.mesh500[body.originalMesh or name:gsub("D+$","")] or runningNames[name] or name:match("^brake_") or name:match("^steelwheel_") or name:match("^wheel_%d") or name:match("^gavril_hubcap_") or name:match("^tire_")) then
   local alpha=v:getMeshAlpha(name)
   if type(alpha)=="number" then hidden[name]=alpha;v:setMeshAlpha(0,name,false) end
  end
 end
end
function M.position(S,spawn,move,q)
 local preview=not S.under and partial(S)
 local u=S.under or preview and {}
 -- Outside chassis work the floor jack rests against the side wall, clear of the car and foot path.
 local stow=not S.under and not S.lifting and (S.raise or 0)<=.001
 if not S.centre or not S.data or not u and not stow and not S.underModels and not hasPost(S.data) and not shadetree_running600 then return end
 local R=S.rot
 local seen,t={},{}
 local function at(x,y,z) return S.centre+R*vec3(x,y,z) end
 local function place(k,m,p,r,scale)
  local id="und_"..k.."_"..m
  if not S.objects[id] then spawn(id,m) end
  move(id,p,r or R,scale);seen[id]=true
 end
 -- Handle runs to local x=-1, so turn it to lie along the wall.
 local function stowJack()
  if not stow then return end
  if jack(S) then jack(S).position(S,nil,S.centre,hasPost(S.data),place)
  else place("jack","u5jack",at(-2.1,-3.15,0),R*quatFromEuler(0,0,-half)) end
 end
 local function finish()
  for key in pairs(S.underModels or {}) do if not seen[key] then move(key,S.centre-up*35,R) end end
  S.underModels=next(seen) and seen or nil;S.underTargets=t
 end
 if not u then
  local parked=(hasPost(S.data) and "post" or "floor")..(stow and "+jack" or "")
  if S.underParked==parked then return end
  if shadetree_running600 then shadetree_running600.equipment(S,place) end
  stowJack()
  if hasPost(S.data) then
   for _,sign in ipairs({-1,1}) do
    local base=at(sign*1.52,0,0)
    local orient=sign>0 and R or R*quatFromEuler(0,0,math.pi)
    place("post"..sign,"u5post",base,orient)
    place("fold"..sign,"u5fold",base,orient)
   end
  end
  S.underParked=parked
  return finish()
 end
 S.underParked=nil
 local c=state(S.data)
 local h=S.raise or 0
 local hubs=shadetree_chassis.hubs(S)
 if not hubs or #hubs~=4 then
  hubs={at(-.75,1.53,.31+h),at(.75,1.53,.31+h),at(-.75,-1.49,.31+h),at(.75,-1.49,.31+h)}
 end
 local rear=(hubs[3]+hubs[4])*.5
 local front=(hubs[1]+hubs[2])*.5
 local centre=(front+rear)*.5
 local forward,right=R*vec3(0,1,0),R*vec3(1,0,0)
 local function onCar(x,y,z) return centre+R*vec3(x,y,z) end
 local function floor(x,y,z)
  local p=onCar(x,y,0)
  return vec3(p.x,p.y,S.centre.z+z)
 end
 local stub=quatFromDir(up,forward*(-1))
 local horizontal=quatFromEuler(0,-half,0)*R
 if hasPost(S.data) or u.lift=="post" then
 for _,sign in ipairs({-1,1}) do
  local base=floor(sign*1.52,0,0)
  local orient=sign>0 and R or R*quatFromEuler(0,0,math.pi)
  place("post"..sign,"u5post",base,orient)
  place((preview and "fold" or "arms")..sign,preview and "u5fold" or "u5arms",base+up*((u.lift=="post" or S.lifting and not u.lift and u.descending=="post") and h or 0),orient)
  if sign>0 then t.post=base+R*vec3(0,-.156,1.20) end
 end
 end
 if h<.08 and wheelsOff(c) then
  for i=1,4 do place("crib"..i,"r6crib",floor(i%2==1 and -.588 or .588,i<=2 and .691 or -.691,0)) end
 end
 if preview then stowJack() else
 if u.rig350 then
  jack(S).position(S,u,centre,hasPost(S.data),place,t)
 else
 local jack=floor(-.69,-.68,0)
 place("jack","u5jack",jack)
 t.jack=jack+R*vec3(-1,0,.83)
 if u.lift=="jack" or S.lifting and not u.lift and u.descending=="jack" then place("ram","u5ram",jack+up*h) end
 local stand=floor(-1.41,-1.17,0)
 for i=1,4 do
  local p=u.stands and floor(i%2==1 and -.64 or .64,i<=2 and .83 or -.83,0) or stand+R*vec3(i%2==1 and -.12 or .12,i<=2 and .132 or -.132,0)
  place("stand"..i,"u5stand",p)
  if i==1 then t.stands=p+up*.34 elseif not u.stands then t["stand"..i]=p+up*.26 end
 end
 end
 -- Roll the supporting cradle aside with the gearbox so the crank face is reachable.
 local supporting=u.transJack and c.gearbox>0
 -- Park the gearbox lift outside either side-entry path of the rolling jack.
 local tj=supporting and floor(0,.315,0) or u.transJack and floor(.85,.55,0)
  or u.rig350 and floor(2.28,.53,0) or floor(1.69,-.56,0)
 local low=u.lift=="jack" or not hasPost(S.data)
 place("transJack",low and "u5lowJack" or "u5transJack",tj)
 if supporting then place("cradle",low and "u5lowCradle" or "u5cradle",onCar(0,.315,c.gearbox>3 and -.18 or -.093)) end
 t.transJack=tj+R*vec3(.11,0,low and .28 or .91)
 end
 local native=shadetree_chassis.nativeWheels240 and shadetree_chassis.nativeWheels240(S,hubs,c)
 local lugRadius=shadetree_chassis.lugRadius240 or .057
 for i=1,4 do
  local n=c.wheels[i]
  local side=i%2==1 and -1 or 1
  local p=hubs[i]
  local m=S.test370
  if m and not m.customer and m.index==i and m.kind=="damp" then
   local t=math.min(1,m.age/m.period)
   p=p+up*(.049*(1-t)*math.sin(2*math.pi*m.value*t))
   hubs[i]=p
  end
  local r=quatFromEuler(0,-side*half,0)*R
  local face=p+right*(side*(shadetree_chassis.wheelFace240 or .067))
  if not shadetree_running600 then place("stud"..i,"u5hub",p,r) end
  t["wheel"..i]=face
  if n>0 and not (native and native[i]) then
   local mesh,w=model(axle(i),n),tireDepth(i,n)
   if shadetree_running600 then mesh,w=shadetree_running600.wheelModel(S.data,i,n) end
   -- The lug targets and valve must rotate with the rim during a spin
   -- or play check. Keep the bootstrapped workshop pose when stationary.
   local rest=r
   if shadetree_running600 and shadetree_running600.motion370 then r=shadetree_running600.motion370(S,i,r) end
   local inverse=r~=rest and rest.inversed and rest:inversed()
   if inverse then face=p+r*(inverse*(face-p));t["wheel"..i]=face end
   place("wheel"..i,mesh,p,r)
   local running=S.data.vehicle600 and S.data.vehicle600.running
   local edge=i<=2 and running and running.edge068 and running.edge068[profile.wheel(i,n)] or 0
   if math.abs(edge)>15 then
    local _,tire=profile.resolve(S.data,i,n)
    if tire and tire.radius then
     place("scuff"..i,"wear068Shoulder",p+r*vec3(0,0,(edge<0 and -1 or 1)*tire.halfWidth*.58),r,tire.radius)
    end
   end
   local radial=shadetree_chassis.valveRadius240 and shadetree_chassis.valveRadius240(i,n) or .172
   t["valve"..i]=p+R*vec3(side*w,.819*radial,-.574*radial)
   if inverse then t["valve"..i]=p+r*(inverse*(t["valve"..i]-p)) end
   local cover=S.rear1000 and S.under and S.id and caps090.hasCap(c,i)
   if cover then
    local key="cap090"..i
    t[key]=p+right*(side*.09)
    place(key,"hubcap090",p+right*(side*.088),r)
   end
   local seats=showroom and showroom.seats(mesh)
   if seats and seats.valve then
    local a=seats.valve
    t["valve"..i]=p+r*vec3(a.x,a.y,a.z)
   else place("valve"..i,"u5valve",t["valve"..i],r) end
   for j=1,5 do
    local a=(j-1)*math.pi*.4
    local key="lug"..i.."_"..j
    local offset=R*vec3(0,lugRadius*math.sin(a),lugRadius*math.cos(a))
    local nut=seats and seats[j]
    local point=nut and p+r*vec3(nut.x,nut.y,nut.z) or face+(inverse and r*(inverse*offset) or offset)
    local level=lugLevel(c,i,j)
    local on=level>0
    if cover then
     -- The original cap clips over all five lug seats.
    elseif S.rear1000 then
     local axis=(inverse and r*(inverse*right) or right)*side
     if on then point=point+axis*((3-level)*.004) end
     t[key]=point+axis*(on and .011 or -.003)
     place(key,on and "u5lug" or "u5stud160",point,r)
    else
     t[key]=point
     if on then place(key,"u5lug",point,r) end
    end
   end
  end
 end
 S.underSeats={}
 local function fitted(k,p,r,point,visible)
  S.underSeats[k]=p
  local m=({shaft="tube160",pressure="clamp160",flywheel="fly160",converter="pack160"})[k]
  if c[k]>0 then
   local mesh=m and "u5"..m..(k=="converter" and math.min(3,c[k]) or c[k]) or model(k,c[k])
   place(k,drive513.model(c,k,c[k],mesh,true),p,r)
  end
  if visible or u.hand==k then t[k]=point end
 end
 local down=quatFromEuler(math.pi,0,0)*R
 local aft=quatFromDir(up,forward*(-1))
 local function driveBolt(id,j,seat,axis,r)
  local key=id.."Bolt"..j
  local loose=math.floor(secured(c,id)/2^(j-1))%2==0
  local level=c.turn068 and c.turn068[key] or (loose and 0 or 3)
  local p=seat+axis*(.016*(3-level)/3)
  place(key,"u5driveBolt160",p,r)
  if not u.hand then t[key]=p+axis*.014 end
 end
 -- With no pipe fitted, aim at the empty hangers. Only a legacy
 -- non-workshop session owns a permanent floor preview.
 local pipes=c.pipes or 1
 if pipes>0 or not preview then
  local socket=pipes==0 and S.rear1000 and freight(S.data)
  local p=(pipes>0 or socket) and onCar(0,0,0) or floor(-2.25,.62,.116)
  if not socket then place("pipes",model("pipes",pipes>0 and pipes or c.staged.pipes),p,R) end
  for i,s in ipairs({-1,1}) do
   local x=.238*s
   if not u.hand and (not socket or S.grip10) then t[i==1 and "pipes" or "pipeRight"]=p+R*vec3(x,-.702,-.111) end
   if pipes>0 then
    for j,offset in ipairs({-.055,.055}) do
     driveBolt("pipe",2*i-2+j,p+R*vec3(x+offset,.596,-.105),up*(-1),down)
    end
    driveBolt("pipe",4+i,p+R*vec3(x,-.93,-.106),up*(-1),down)
   end
  end
 end
 fitted("shaft",onCar(0,.09,.052),aft,onCar(0,-.55,.014),true)
 local yoke=onCar(0,-1.125,.052)
 if c.diff>0 then place("yoke","u5pin160",yoke,aft) end
 if c.shaft>0 then
  place("straps","u5straps160",yoke,aft)
  if not u.hand and not preview then t.joint068=yoke+forward*.136-up*.031 end
  for i,s in ipairs({-1,1}) do
   for j,a in ipairs({1,-1}) do
    driveBolt("strap",2*i-2+j,yoke+right*(.052*s)+forward*(.035*a)-up*.025,up*(-1),down)
   end
  end
 end
 if c.gearbox>3 then
  automatic.under(S,c,onCar(0,.38,.064),R,place,t)
  t.gearbox=onCar(.065,.22,.014)
  S.underSeats.gearbox=onCar(0,.38,.064)
 else fitted("gearbox",onCar(0,.38,.064),stub,onCar(.09,.37,-.045),true) end
 fitted("bell",onCar(0,.915,.064),stub,onCar(-.088,.79,-.093),c.gearbox==0)
 if c.gearbox>0 then place("ears","u5ears160",onCar(0,.689,.064),aft) end
 local off=crossOff(c)
 local anchor=off and floor(.82,.17,.092) or onCar(0,.156,-.070)
 if not c.crossLoose090 then place("cross","u5cross130",anchor,off and down or R)
 else anchor=onCar(0,.156,-.070) end
 if not u.hand and (not off or c.gearbox~=0) then t.cross=anchor+right*.198-up*.027 end
 local function mount(name,j,p,axis,r,show)
  local key=name.."Bolt"..j
  local on=math.floor(mask130(c,name)/2^(j-1))%2==1
  local level=on and 3 or c.turn068 and c.turn068[key] or 0
  p=p+axis*(.029-level*.006)
  place(key,boltModel,p,r)
  if show and not u.hand then t[key]=p+axis*.009 end
 end
 for j,sign in ipairs({-1,1}) do
  if off then
   if not c.crossLoose090 then place("crossBolt"..j,boltModel,anchor+right*(.424*sign)+up*.013,R) end
  else
   mount("cross",j,anchor+right*(.424*sign)+up*.018,up*(-1),down,true)
  end
  if c.gearbox>0 then
   mount("case",j,onCar(.14*sign,.663,-.011),forward*(-1),aft,true)
  elseif c.bell>0 then
   mount("housing",j,onCar(.105*sign,.901,-.081),forward*(-1),aft,true)
  end
 end
 local open=c.gearbox==0 and c.bell==0
 for _,spec in ipairs({{"flywheel",.91},{"clutch",.877},{"pressure",.854},{"bearing",.796},{"converter",.907}}) do
  local k=spec[1]
  local p=onCar(0,spec[2],.064)
  local clear=open and c[k]>0 and c[blocked[k]]==0
  fitted(k,p,aft,p-forward*.044-up*(k=="bearing" and 0 or k=="flywheel" and .095 or .071),clear)
  local id=joint[k]
  if clear and id then
   local n=hardware[id].n
   local radius=k=="pressure" and .129 or k=="converter" and .149 or .045
   local plane=k=="pressure" and .012 or k=="converter" and .019 or c.flywheel==3 and .023 or .033
   for j=1,n do
    local a=(j-1)*math.pi*2/n-(k=="converter" and half or 0)
    driveBolt(id,j,p-forward*plane+right*(radius*math.cos(a))+up*(radius*math.sin(a)),forward*(-1),aft)
   end
  end
 end
 local back=quatFromDir(up,forward*(-1))
 if c.diff>0 then place("diff","u5carrier120"..({1,2,3,3,2})[c.diff],rear-forward*.121,back) end
 t.diff=rear-forward*.121+right*.154
 S.underSeats.diff=rear-forward*.121
 -- Captive hardware travels with the cover, including during placement.
 local face=rear-forward*.218
 if c.coverOff then
  local held=u.hand=="cover501"
  local pose=held and M.floor501(S) or not held and c.cover501
  local p,rot
  if held and not pose then
   local eye,f=core_camera.getPosition(),core_camera.getForward()
   rot=quatFromDir(f,up)
   p=eye+rot*vec3(.23,.43,-.15)
   p.z=math.max(S.centre.z+.04,p.z)
  else
   -- Upgrade old saves where no ground position was recorded.
   pose=pose or {x=1.4,y=-1.6,a=0}
   p,rot=at(pose.x,pose.y,0),R*quatFromEuler(0,0,pose.a)
  end
  place("cover",coverModel,p,rot)
  for j=1,coverBolts do
   local a=(j-1)*math.pi*2/coverBolts
   place("coverBolt"..j,boltModel,p+rot*vec3(.105*math.sin(a),.105*math.cos(a),.04),rot)
  end
  if held then
   if c.diff>0 then t.cover=face-forward*.06 end
  else t.coverLoose501=p+up*.04 end
 elseif c.diff>0 then
  place("cover",coverModel,face,back)
  t.cover=face-forward*.06
  for j=1,coverBolts do
   local a=(j-1)*math.pi*2/coverBolts
   local point=face-forward*(.040-.017*coverLevel(c,j)/3)+right*(.105*math.sin(a))+up*(.105*math.cos(a))
   place("coverBolt"..j,boltModel,point,back)
   t["coverBolt"..j]=point-forward*.009
  end
 end
 local through=c.diff>0 and c.coverOff
 local gear=rear-forward*.111
 if c.diff==0 or through then
  fitted("ratio",gear,quatFromDir(up,right),gear-forward*.11,c.diff==0 or through)
 end
 if preview then
  if shadetree_running600 then shadetree_running600.position(S,spawn,move,q,{place=place,t=t,hubs=hubs,front=front,rear=rear,preview=true}) end
  t={};return finish()
 end
 local bench=at(2.48,-3.38,0)
 -- Parts are real objects on the floor now. The old shelf only comes out for a
 -- save that still has something on it, or an older garage without a real floor.
 local used=not freight(S.data)
 for _,k in ipairs(groups) do
  -- A part just taken off is in the hands, not on the shelf.
  local n=c.staged[k] or 0
  local held=u.hand==k and u.part==n and not u.looseWheel and 1 or 0
  if n>0 and onRack(S.data,c,k,n)-held>0 then used=true end
 end
 if used then place("shelf","u5shelf",bench) end
 for _,k in ipairs(used and groups or {}) do
  local spec,n=shelf[k],c.staged[k]
  local point=bench+R*vec3(spec[1],0,spec[2])
  local key="rack_"..k
  local avail=n>0 and onRack(S.data,c,k,n) or 0
  if u.hand==k and not u.looseWheel and u.part==n then avail=avail-1 end
  if slots[k] then
   local r=quatFromEuler(half,0,0)*R
   for j=1,avail do
    local offset=j==1 and .143 or -.143
    local i=avail==1 and rackSide500(S.data,c,k,n) or slots[k]+j-1
    local m=shadetree_running600 and shadetree_running600.wheelModel(S.data,i,n) or model(k,n)
    place(key..j,m,point+forward*offset,r)
   end
   t[key]=point+forward*.215
  elseif k=="shaft" then
   if avail>0 then place(key,drive513.model(c,k,n,model(k,n)),point-right*.697,horizontal) end
   t[key]=point
  else
   local r=R
   if k=="gearbox" then r=horizontal
   elseif k=="diff" then r=quatFromEuler(half,0,0)*R
   elseif k=="bell" then r=stub;point=point+forward*.132 end
   if avail>0 then place(key,drive513.model(c,k,n,model(k,n)),point,r) end
   t[key]=point+up*(spec[2]>.8 and .04 or 0)+forward*(spec[2]>.8 and .05 or .1)
  end
 end
 if u.hand then
  local k=u.hand
  if k=="board501" or k=="cover501" then
   if shadetree_running600 then shadetree_running600.position(S,spawn,move,q,{place=place,t=t,hubs=hubs,front=front,rear=rear}) end
   t={cover=k=="cover501" and t.cover or nil}
   return finish()
  end
  if u.rig350 and jack(S).carrying(u) then
   if shadetree_running600 then shadetree_running600.position(S,spawn,move,q,{place=place,t=t,hubs=hubs,front=front,rear=rear}) end
   t={}
   return finish()
  end
  local r=quatFromDir(core_camera.getForward(),up)
  local p=core_camera.getPosition()+r*vec3(.36,.72,-.36)
  if k=="shaft" then p=p-r*vec3(.69,0,0);r=quatFromEuler(0,-half,0)*r
  elseif slots[k] then p=p+r*vec3(.07,.1,-.078);r=quatFromEuler(0,half,0)*r
  elseif k=="gearbox" then r=quatFromEuler(0,-half,0)*r end
  if not u.machine then
   local m=model(k,u.part)
   if drive513.support(k,u.part) then
    m=drive513.model(c,k,u.part,m,false,S.inspect105)
    if S.inspect105 then p,r=drive513.inspect(S,k,k..u.part)
    else S.driveTurn513=nil end
   end
   if slots[k] and shadetree_running600 then
    local i=u.tireSide or u.balanced or slots[k]
    if c.wheels[i]==u.part then i=i+1 end
    m=shadetree_running600.wheelModel(S.data,i,u.part)
   end
   place("hand",m,p,r)
  end
  local only={["rack_"..k]=t["rack_"..k]}
  if slots[k] then
   for i=slots[k],slots[k]+1 do
    if c.wheels[i]==0 then only["wheel"..i]=t["wheel"..i] end
   end
  else only[k]=t[k] end
  t=only
 end
 if shadetree_running600 then shadetree_running600.position(S,spawn,move,q,{place=place,t=t,hubs=hubs,front=front,rear=rear}) end
 finish()
end

function M.target(S,eye,f)
 local u=S.under
 if u and (u.hand=="board501" or u.hand=="cover501") then
  if u.hand=="cover501" and shadetree_service.aim(S,eye,f,S.underTargets,.115)=="cover" then return "cover" end
  return "floor501"
 end
 local rig=S.under and S.under.rig350 and jack(S)
 if rig and rig.carrying(S.under) then return "place350" end
 if u and not u.hand then
  local bench=automatic.target(S,eye,f)
  if bench then return bench end
 end
 if u and not u.hand and S.underTargets and S.rear1000 then
  local covers={}
  for i=1,4 do covers["cap090"..i]=S.underTargets["cap090"..i] end
  if next(covers) then
   local cap=shadetree_service.aim(S,eye,f,covers,.12)
   if cap then return cap end
  end
 end
 local target,angle=shadetree_service.aim(S,eye,f,S.underTargets,.048)
 if target and shadetree_running600 and shadetree_running600.exposed and not shadetree_running600.exposed(S,eye,f,target,angle) then target=nil end
 if u and not u.hand and not target then
  local loose=S.underTargets and S.underTargets.coverLoose501
  target=loose and shadetree_service.aim(S,eye,f,{coverLoose501=loose},.123) or boardAt(S,eye,f)
 end
 if rig and not target and not S.under.hand then target=rig.aim(S,eye,f) end
 if not rig and target and target:match("^stand%d$") then return "stands" end
 if not rig and not target and S.under and S.under.lift=="jack" and not S.under.stands then
  for key,p in pairs(S.underTargets or {}) do
   if key:match("^stand") then
    local v=p-eye
    local t=v:dot(f)
    if t>0 and t<2.6 and (v-f*t):length()<.15 then return "stands" end
   end
  end
 end
 if target and (target=="cover" or target:match("^coverBolt")) then return target end
 if S.under and not S.under.hand and freight(S.data) and S.centre and S.rot then
  local id=shadetree_bay1000.wheelAt(S,eye,f)
  if id then return "pickup_"..id end
 end
 if not target and S.under and not S.under.hand and not (S.posture155 and S.posture155.roll) and postAt(S,eye,f) then return "post" end
 return target
end
function M.act(S,eye,f,delta)
 return M.use(S,M.target(S,eye,f),delta)
end
local function label(S,k)
 local u,c=S.under,state(S.data)
 if S.lifting then return "Lift moving   /   Keep clear" end
 if u.hand=="board501" or u.hand=="cover501" then
  if k=="cover" then return state(S.data).ratio==0 and "Fit the gear assembly first" or "E   Seat differential cover" end
  local name=u.hand=="board501" and "Creeper" or "Diff cover"
  return name..(M.floor501(S) and "   /   E   Set down   /   Scroll   Rotate" or "   /   Aim at clear floor")
 end
 if k=="joint068" then return "E   Twist driveshaft at rear joint" end
 if k and k:match("^at[456]_") then return automatic.label(S,c,k) end
 if k=="handle501" then return "E   Pick up creeper   /   Aim at center to ride" end
 if k=="coverLoose501" then return "E   Pick up differential cover" end
 if u.rig350 then
  local caption=jack(S).caption(S,k,core_camera.getPosition(),core_camera.getForward())
  if caption then return caption end
 end
 if k and k:match("^cap090[1-4]$") then return "Hubcap   /   E   Pull off" end
 local why=wheelBlocked(S,k)
 if why then return why end
 local id=k and k:match("^pickup_(.+)$")
 if id then
  local v=S.data.bay1000.items[id]
  if v.drive240 and v.drive240:match("^gearbox[456]$") then return "E   Lift by tail   /   Work on pan or round pump end" end
  return v.label.."   /   E   Pick up"
 end
 if not k and u.hand and drive(S.data,lookup[u.hand..u.part]) then
  if drive513.support(u.hand,u.part) then
   if S.inspect105 then return ({shaft="Universal joint",gearbox="Automatic clutch pack",clutch="Clutch facing",pressure="Diaphragm",bearing="Release bearing"})[u.hand].."   /   Release Alt I to return" end
   return lookup[u.hand..u.part].name.."   /   E   Fit or place   /   Alt I   Inspect"
  end
  return lookup[u.hand..u.part].name.."   /   E on matching socket or clear floor"
 end
 if not k and u.looseWheel and not u.machine then
  if not profile.supported440(u) then return "E   Set wheel down   /   Raise this corner" end
  return lookup[u.hand..u.part].name.."   /   E on matching hub or clear floor"
 end
 if shadetree_running600 then local s=shadetree_running600.label(S,k);if s then return s end end
 if not k then
  if u.hand then return lookup[u.hand..u.part].name.."   /   K on matching socket or shelf" end
  if S.posture155 and S.posture155.roll then return "WASD   Roll   /   Mouse   Look   /   Esc   Exit" end
  return nil
 end
 if k=="creeper160" then return "E   Ride   /   Aim at foot end to pick up" end
 if k=="post" or k=="jack" then
  local why=otherLift(u,k)
  if why then return why end
 end
 if k=="post" then
  if u.lift~="post" then return "K   Raise car on two-post lift" end
  local why=u.transJack and "Roll the transmission jack clear" or lowerBlock(S.data,u.lift=="post")
  return why and "Before lowering   /   "..why or "K   Lower car"
 end
 if k=="jack" then return u.lift=="jack" and "K   Lower jack" or "K   Raise with floor jack" end
 if k=="stands" then return u.stands and "K   Retract stands" or "K   Position jack stands" end
 if k=="gearbox" and c.gearbox>0 then
  if c.shaft>0 then return "Gearbox   /   Remove the driveshaft" end
  if not u.transJack then return "Gearbox   /   Set the yellow transmission jack" end
  if not crossOff(c) then return "Gearbox   /   Remove the crossmember" end
  if mask130(c,"case")>0 then return "Gearbox   /   Scroll on both flange bolts" end
 end
 if k=="bell" and c.bell>0 and mask130(c,"housing")>0 then return "Bellhousing   /   Scroll on both bolts" end
 if k=="transJack" then return u.transJack and "K   Roll transmission jack clear" or "K   Support transmission" end
 if k=="pipes" or k=="pipeRight" then
  if c.pipes==0 and S.rear1000 and freight(S.data) then return "Exhaust hangers   /   Bring pipes" end
  if c.pipes==0 then return "E   Fit "..lookup["pipes"..c.staged.pipes].name.."   /   Scroll to browse" end
  local n=count(secured(c,"pipe"),6)
  if n==0 then return "E   Lower dual exhaust" end
  return "Dual exhaust   /   "..n.." bolts left   /   9/16 in at front and rear clamps"
 end
 local id,n=driveKey(k)
 if id then
  local h=hardware[id]
  local on=math.floor(secured(c,id)/2^(n-1))%2==1
  local tools=shadetree_tools1000
  if not tools then return "Tab   Choose a wrench" end
  local level=c.turn068 and c.turn068[k] or (on and 3 or 0)
  local fit,advice=tools.feedback111(S,"under",k,level)
  if fit=="fit" and level>0 and level<3 then advice="Stop "..level.." / 3" end
  S.contact111=fit
  if S.inspect105 then return tools.inspect("under",k) end
  return h.label.."   /   "..count(secured(c,id),h.n).." of "..h.n.."   /   "..(advice or (on and "Scroll down   Loosen" or "Scroll up   Secure"))
 end
 local id=joint[k]
 if id and c[k]>0 and secured(c,id)>0 then
  local h=hardware[id]
  return h.label.."   /   "..count(secured(c,id),h.n).." bolts left   /   "..(id=="strap" and "1/2 in at rear axle" or "9/16 in")
 end
 local rackKey=k:match("^rack_(.+)")
 if rackKey then
  if u.hand then return "E   Return "..names[rackKey] end
  local id=c.staged[rackKey]
  if id==0 then return names[rackKey].."   /   Order at laptop" end
  local p=lookup[rackKey..id]
  local status=onRack(S.data,c,rackKey,id)>0 and "E take" or "Fitted"
  if status=="Fitted" and reserved(S.data,p.sku)>0 then status=whereabouts(S.data,c,p) end
  return p.name.."   /   "..status.."   /   Scroll to browse"
 end
 local i,j=k:match("^lug([1-4])_([1-5])$")
 if i then
  i=tonumber(i)
  local level=lugLevel(c,i,tonumber(j))
  local on=level>0
  if S.rear1000 and shadetree_tools1000 then
   local tools=shadetree_tools1000
   local fit,advice=tools.feedback111(S,"under",k,level)
   S.contact111=fit
   S.contactSlot240=k
   if S.inspect105 then return tools.inspect("under",k).."   /   "..level.." of 3" end
   local hint=level==3 and "Scroll down   Loosen" or level==2 and "Up tighten   /   Down loosen" or level==1 and "Up tighten   /   Down loosen" or "Scroll up   Seat"
   if fit=="final" then advice="Up with torque wrench   /   Down loosen" end
   return level.." of 3   /   "..(advice or hint)
  end
  return corners[i].."   /   "..c.lugs[i].." of 5   /   K "..(on and "remove" or "secure").." lug "..j
 end
 i=tonumber(k:match("^wheel([1-4])$") or k:match("^valve([1-4])$"))
 if i then
  if c.wheels[i]==0 then
   if not u.hand and freight(S.data) then
    for _,v in pairs(S.data.bay1000.items) do
     if v.wheel2302 and lookup[v.wheel2302] and lookup[v.wheel2302].k==axle(i) then
      return corners[i].."   /   E   Pick up "..v.label..(shadetree_delivery170.inside(v.x,v.y) and " outside between doors" or " in shop")
     end
    end
   end
   return corners[i].."   /   "..(u.hand and "K fit wheel" or "Yellow rack behind right rear tire, "..(i<=2 and "near end" or "far end"))
  end
  local equipment=S.data.business.decor500 or {}
  if not S.rear1000 and k:match("^wheel") and equipment.impact then
   return corners[i].."   Impact   Scroll down / up   "..(attached(c,i)==0 and "K remove wheel" or c.lugs[i].." of 5 tight")
  end
  if k:match("^valve") and equipment.air then
   return corners[i].."  "..c.psi[i].." psi   Scroll   /   E match opposite tire"
  end
  if k:match("^wheel") and attached(c,i)>0 then
   return string.format("%s   %s   /   Scroll each lug",corners[i],M.tread096(c.wear[i]))
  end
  local w=string.format("%s   %d psi   /   %s",corners[i],c.psi[i],M.tread096(c.wear[i]))
  if k:match("^valve") then return w.."   /   Scroll to adjust" end
  return c.lugs[i]==0 and k:match("^wheel") and "K   Remove wheel   /   "..w or w
 end
 if k and k:match("^caseBolt") and not crossOff(c) then
  local first=c.shaft>0 and "driveshaft" or "crossmember"
  return "Transmission flange   /   The "..first.." comes off first"
 end
 local name,j=mountKey(k)
 if name then
  local tools=shadetree_tools1000
  local on=math.floor(mask130(c,name)/2^(j-1))%2==1
  if not tools then return "Tab   Choose a wrench" end
  local fit,advice=tools.feedback111(S,"under",k,on and 3 or c.turn068 and c.turn068[k] or 0)
  S.contact111=fit
  if S.inspect105 then return tools.inspect("under",k) end
  return mounts[name].."   /   "..count(mask130(c,name),2).." of 2   /   "..(advice or (on and "Scroll down   Loosen" or "Scroll up   Secure"))
 end
 if k=="cross" then
  if crossOff(c) then return c.crossLoose090 and "Crossmember rails   /   Bring the crossmember" or "K   Seat crossmember" end
  if c.shaft>0 then return "Crossmember   /   Remove driveshaft" end
  if not u.transJack then return "Crossmember   /   Set yellow jack" end
  return mask130(c,"cross")==0 and not partialMount(c,"cross") and "K   Lift off crossmember" or "Crossmember   /   Scroll on both rail bolts"
 end
 local bolt=tonumber(k:match("^coverBolt(%d+)$"))
 if k=="cover" or bolt then
  local n=count(coverMask(c),coverBolts)
  if c.coverOff then return c.ratio>0 and "E   Seat differential cover" or "Differential cover   /   Fit the gear assembly first" end
  if bolt then
   local level=coverLevel(c,bolt)
   local tools=shadetree_tools1000
   if not tools then return "Tab   Choose a wrench" end
   local fit,advice=tools.feedback111(S,"under",k,level)
   S.contact111=fit
   if S.inspect105 then return tools.inspect("under",k) end
   return "Bolt "..bolt.."   /   "..level.." of 3   /   "..(advice or (level==3 and "Scroll down   Loosen" or "Scroll   Turn"))
  end
  if c.coverTurns501 then return "Diff cover   /   Bolts still threaded   /   Scroll to turn" end
  return n>0 and "Diff cover   /   "..n.." of "..coverBolts.." secured   /   Scroll on bolts" or "E   Lift off differential cover"
 end
 if names[k] then
  if c[k]==0 then
   if not u.hand and freight(S.data) then
    for _,v in pairs(S.data.bay1000.items) do
     if v.drive240 and lookup[v.drive240] and lookup[v.drive240].k==k then
      return "E   Pick up "..v.label..(shadetree_delivery170.inside(v.x,v.y) and " outside between doors" or " in shop")
     end
    end
   end
   return names[k].."   /   "..(u.hand and "E fit" or freight(S.data) and "Nothing fitted" or "Take from yellow rack")
  end
  if k=="ratio" and c.diff>0 and c.coverOff then return "E   Remove "..lookup[k..c[k]].name.." gear assembly" end
  return "E   Remove "..lookup[k..c[k]].name..(k=="clutch" and S.inspect105 and string.format("   %.0f%% worn",c.clutchWear) or k=="shaft" and c.broken and "   Torn off at the yoke" or "")
 end
 return "K   Inspect"
end
function M.draw(S,dt)
 local u=S.under
 if not u then return end
 if u.rig350 then jack(S).draw(S,dt) end
 local e,f=core_camera.getPosition(),core_camera.getForward()
 local k=M.target(S,e,f)
 for key,p in pairs(S.underTargets or {}) do
  local r=p-e
  if r:length()<2.6 and r:dot(f)>.04 and (S.inspect105 or key==k) then
   if key==k then shadetree_service.focus(e,r) end
   local lug=key:match("^lug")
   local radius=key==k and .0032 or lug and .00155 or .0021
   debugDrawer:drawSphere(e+r:normalized()*.49,radius,key==k and ColorF(1,.72,.3,1) or ColorF(.2,.84,.99,.9))
  end
 end
 S.contact111,S.contactSlot240=nil,nil
 local msg=label(S,k)
 if u.ttl and u.ttl>0 then
  u.ttl=u.ttl-dt
  if k==u.resultKey then msg=u.message else u.ttl=nil end
 end
 if not msg then return shadetree_workshop.hint() end
 local name="Chassis"
 if S.contact111 and k and not S.inspect105 and shadetree_tools1000 and shadetree_tools1000.caption240 then
  name=shadetree_tools1000.caption240(S,"under",S.contactSlot240 or k,S.contactSlot240~=nil) or name
  local i,j=k:match("^lug([1-4])_([1-5])$")
  if i and S.rear1000 then
   local n,dir=shadetree_tools1000.progress(S.data,"under",k)
   name=name.."   "..lugLevel(state(S.data),tonumber(i),tonumber(j)).."/3"..(n>0 and (dir>0 and "   +" or "   -") or "")
  end
  -- The body of the prompt already includes progress. Keep the bolt name once.
  if name~="Chassis" then msg=msg:gsub("^.-   /   (%d+ of %d+)","%1") end
 end
 shadetree_workshop.hint(name,msg)
end
return M
