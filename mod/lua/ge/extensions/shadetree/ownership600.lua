-- Shadetree 0.6.0 whole cars. The active car lives in the save itself: engine
-- keys at the top level, chassis in business.car500, body in d.vehicle600.
-- Parked cars sit flat in business.motor600.cars. Cash, reputation, garage
-- and the engine rack never move.
local M={}
local donor=extensions and require("stgDonor094") or dofile("mod/lua/common/stgDonor094.lua")
local LIMIT=2147483647
local PAGE,MAXCARS,FEE,SHELL,BASE,SHELLBASE=5,8,45,150,5200,1300
local fmt,floor,min,max=string.format,math.floor,math.min,math.max
local globals={stand1000=true,bins=true,business=true,parcel=true,garage=true,eta=true,rack=true,nextSerial=true,tool=true,ship=true,scrap=true,vehicle600=true}
local forbidden={motor600=true,engine=true,car500=true}
for k in pairs(globals) do forbidden[k]=true end
local record={asFound=true,id=true,name=true,paid=true,price=true,engine=true,car500=true,vehicle600=true}
local TRIMS={"Coupe","Custom","Sport","Hardtop","GT","Deluxe"}
-- A seller's story is a lead. Only the engine builder and inspection determine condition.
local stories={
 {"Dale","Kept my time slips in the visor.","Taking the garage back for my boat.","I can show you the receipts."},
 {"Earl","My dad bought it to tow his fishing boat.","It spent two winters outside.","I need the space before Friday."},
 {"Darlene","Gave up my commute last fall.","My boys learned stick in this thing.","I'll leave it cold for you."},
 {"Hank","Got it in a swap for a pickup.","The guy before me did the paint.","Bring your own light."},
 {"Bev","My sister and I split it in high school.","I kept the service book.","I can meet after work."},
 {"Wade","Spent a summer chasing rattles in this thing.","I bought it for Friday nights.","You'll hear it before you see it."},
 {"Rita","Never got around to the upholstery.","Used to take it up the coast.","Happy to let you look it over."},
 {"Gus","Had a radio shop out here.","Needs the space a small garage can't give it.","Cash talks."}
}
local reports={
 rings={"Burns through a quart between trips.","Leaves a blue cloud pulling away."},
 bearing={"Listen again once it's warm.","I noticed a dull knock after a long drive."},
 gasket={"I've been carrying a jug of water.","Gets hot in traffic."},
 cam={"It doesn't pull like it used to.","Seems flat when I get on it."},
 plug={"Runs rough sitting at lights.","Smells gassy at idle."},
 spring={"Pulls fine until I wind it out.","Falls on its face up high."},
 pump={"Oil light flickered once at a light.","Gets noisy after the drive home."},
 beam={"Drove it through standing water last winter.","It cranks in a funny rhythm."},
 pushrod={"Something ticks under the hood.","Sounds like my sewing machine."},
 water={"Small puddle the last time I parked it.","Takes water every few days."},
 healthy={"Drove it over last Thursday.","Still use it on weekends."}
}
local unfinished={
 {"Intake came off for a gasket. All the top pieces go with it.","intake"},
 {"Took the carb off to clean it. Box of parts comes with it.","carb"},
 {"Pulled the radiator and battery last winter. Both included loose.","radiator"}
}
local FAULTS={"rings","bearing","gasket","cam","plug","spring","pump","beam","pushrod","water"}
local CLUES={beam="Uneven cranking after a flooded start. Leak-down checked out.",
 pushrod="Top end ticking. Feels like it dropped a cylinder.",water="Coolant crust below the fan. Needs topping up.",
 healthy="Starts easy, steady oil pressure, no smoke.",rings="Blue smoke on the overrun, oil low on the stick.",
 bearing="Knock at hot idle that follows the throttle.",gasket="Coolant down, sweet smell, plugs on one bank steam cleaned.",
 cam="Flat on top, uneven idle, a lifter tick.",plug="Steady miss at idle, one oily plug.",
 spring="Breaks up past 4500, valve float.",pump="Lazy oil pressure when warm, lifters clatter."}
local armed -- confirmation ticket for permanent actions, never saved

local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function round5(x) return floor(x/5+.5)*5 end
local function clamp(x,a,b) return min(b,max(a,x)) end
local function label(s) return type(s)=="string" and #s>0 and #s<=48 and not s:find("%c") end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end
local function restore(d,backup)
 for k in pairs(d) do d[k]=nil end
 for k,v in pairs(backup) do d[k]=v end
end
local function rng(seed,n)
 local s=(floor(seed)%LIMIT*48271%LIMIT+floor(n)%LIMIT*69621+12345)%LIMIT
 if s==0 then s=1 end
 local function r(a,b)
  s=s*16807%LIMIT
  if a then return a+floor(s/LIMIT*(b-a+1)) end
  return s/LIMIT
 end
 for _=1,3 do r() end
 return r
end
local function fresh()
 local t={}
 for i=1,PAGE do t[i]={step=0,sold=false} end
 return t
end
local function condition(e)
 if shadetree_health and type(e.bottom)=="table" then return shadetree_health.condition(e) end
 return 75
end

-- Validation ---------------------------------------------------------------
local function payment(e)
 return (e.paid==nil or type(e.paid)=="boolean")
   and ((e.yardPrice==nil and e.yardCondition==nil) or (int(e.yardPrice,1,99999) and int(e.yardCondition,0,100)))
end
-- A parked engine: a flat project snapshot, never mid-move.
local function engineOk(e,limit)
 if type(e)~="table" or not int(e.serial,1,limit-1) or not label(e.projectName) or not payment(e) then return false end
 for k in pairs(globals) do if e[k]~=nil then return false end end
 local ok,v=pcall(shadetree_assembly.valid,e,true)
 if not ok or not v or e.delivery~=0 or e.service.stage=="hoist" or e.service.index~=0 then return false end
 for _,n in pairs(e.loc) do if n==-1 then return false end end
 return true
end
local function meta(c,limit)
 return type(c)=="table" and int(c.id,1,limit-1) and label(c.name) and (c.paid==nil or type(c.paid)=="boolean")
   and (c.asFound==nil or int(c.asFound,0,100))
   and (c.price==nil or int(c.price,0,9999999))
end
local function body(v)
 if v==nil then return true end
 if type(v)~="table" or (v.bare~=nil and type(v.bare)~="boolean") or not donor.valid(v.yard094) or not donor.records(v) then return false end
 for k in pairs(forbidden) do if v[k]~=nil then return false end end
 return true
end
local function chassis(c)
 if c==nil then return true end
 return type(c)=="table" and (not shadetree_undercar or shadetree_undercar.valid({business={car500=c}}))
end
function M.valid(d)
 if type(d)~="table" or not body(d.vehicle600) or not donor.records(d.bay1000) then return false end
 local b=d.business
 local m=type(b)=="table" and b.motor600
 if m==nil or m==false then return true end
 if type(m)~="table" or m.v~=1 or not int(m.next,2,LIMIT) or not int(m.seed,1,9999999) or not meta(m.active,m.next) then return false end
 if not int(d.nextSerial,2,LIMIT) or not int(d.serial,1,d.nextSerial-1) then return false end
 if type(m.deals)~="table" or #m.deals~=PAGE or type(m.cars)~="table" or #m.cars>MAXCARS then return false end
 for k,v in pairs(m.deals) do
  if not int(k,1,PAGE) or type(v)~="table" or not int(v.step,0,2) or type(v.sold)~="boolean" or (v.seen~=nil and not int(v.seen,0,15)) or (v.report~=nil and type(v.report)~="boolean")
   or (v.counter080~=nil and (v.step~=2 or not v.bid080 or v.counter080~=true))
   or (v.new080~=nil and type(v.new080)~="boolean")
   or (v.bid080~=nil and (v.step~=2 or not int(v.bid080,1,99999))) then return false end
 end
 local ids,serials={[m.active.id]=true},{[d.serial]=true}
 for _,e in ipairs(type(d.rack)=="table" and d.rack or {}) do
  if type(e)~="table" or not int(e.serial,1,LIMIT) or serials[e.serial] then return false end
  serials[e.serial]=true
 end
 local vins={}
 if d.vehicle600 and d.vehicle600.yard094 then vins[d.vehicle600.yard094.vin]=true end
 for k in pairs(m.cars) do if not int(k,1,#m.cars) then return false end end
 for _,c in ipairs(m.cars) do
  if type(c)~="table" then return false end
  for k in pairs(c) do if not record[k] then return false end end
  if not meta(c,m.next) or ids[c.id] or not engineOk(c.engine,d.nextSerial) or serials[c.engine.serial]
    or not chassis(c.car500) or not body(c.vehicle600) or not donor.records(c.engine.bay1000) then return false end
  local tag=c.vehicle600 and c.vehicle600.yard094
  if tag then
   if vins[tag.vin] then return false end
   vins[tag.vin]=true
  end
  local project={vehicle600=c.vehicle600,business={car500=c.car500}}
  if shadetree_coach600 and not shadetree_coach600.valid(project) then return false end
  if shadetree_running600 and not shadetree_running600.valid(project) then return false end
  ids[c.id],serials[c.engine.serial]=true,true
 end
 return true
end
local function sound(d)
 if not M.valid(d) then return false end
 if not shadetree_assembly then return true end
 local ok,v=pcall(shadetree_assembly.valid,d)
 return ok and v
end

-- State --------------------------------------------------------------------
local function blank(b,d)
 return {v=1,next=2,seed=int(b.seed,1,9999999) and b.seed or 353,active={id=1,name="Original Barstow"},cars={},deals=fresh()}
end
local function view(d)
 local b=type(d.business)=="table" and d.business or {cash=0,economy=false,seed=353}
 return b,b.motor600 or blank(b,d)
end
local function ensure(d,b)
 if not b.motor600 then b.motor600=blank(b,d) end
 return b.motor600
end
local function find(m,id)
 for k,c in ipairs(m.cars) do if c.id==id then return k,c end end
end
local function funds(b,n) return not b.economy or b.cash>=n end
local low="Insufficient cash. Sell a car or project first."
local function post(b,name,amount)
 if b.economy then b.cash=b.cash+amount end
 table.insert(b.journal,1,{name=name:sub(1,120),spec=os.date("%b %d   %H:%M").."    /    "..(b.economy and fmt("%+d USD",amount) or "Sandbox"),
  tip="MotorMart   /   $"..b.cash.." on account"})
 if #b.journal>40 then table.remove(b.journal) end
end

-- MotorMart ----------------------------------------------------------------
local function listing(seed,n,deal)
 local r=rng(seed,n)
 r() -- retain the 0.70 order of the seeded condition and pricing draws
 local contact=stories[(seed+3*n-1)%#stories+1]
 local a={n=n,bare=n==PAGE,seller=contact[1],fault="healthy",sev=0,cyl=1,cond=100}
 a.title=fmt("'%02d Barstow %s",r(68,79),a.bare and "shell" or TRIMS[r(1,#TRIMS)])
 a.miles=r(40,190)*1000+r(0,999)
 a.tire,a.clutch=r(5,70),r(5,80)
 if a.bare then
  a.runs=false
  a.price=round5(r(1150,1650))
  a.cut=round5(a.price*.05)
  a.ad=contact[2].." Stripped shell. Bare 353, rotating kit, cam and heads included. Bring a trailer."
 else
  a.cond=clamp(97-floor(a.miles/2600)+r(-8,8),30,97)
  if r()>.42-(100-a.cond)*.004 then
   a.fault=FAULTS[r(1,#FAULTS)]
   a.sev=clamp(floor((100-a.cond)*.7)+r(4,40),1,100)
  end
  a.cyl=r(1,8)
  a.runs=a.sev<70
  a.price=round5(BASE*(.45+.55*a.cond/100)*(.92+.16*r()))
  a.cut=round5(a.price*(a.fault=="healthy" and ((a.tire>=45 or a.clutch>=55) and .06 or 0) or min(.3,.06+a.sev*.003)))
  a.finish={block=r(1,6),cover=r(1,6),cap=r(1,6),wire=r(1,6)}
  -- Keep a previously examined 0.70 listing intact through settlement.
  local legacy=deal and not deal.new080 and (deal.seen~=nil or deal.step>0)
  local detail=reports[a.fault][r(1,2)]
  if n==4 and not legacy then
   local pack=unfinished[(seed-1)%#unfinished+1]
   a.missing=pack[2]
   a.runs=false
   a.price=round5(a.price*.76)
   a.cut=max(round5(a.price*.05),round5(a.cut*.6))
   detail=pack[1]
  elseif not a.runs then
   detail="Parked after a breakdown. Bring a trailer."
  end
  a.ad=fmt("%s %s %s",contact[r(2,3)],detail,contact[4])
 end
 a.transport=a.runs and 0 or 185
 return a
end
local function asking(a,deal)
 if deal.step<2 then return a.price end
 return clamp(deal.bid080 or a.price-a.cut,a.price-a.cut,a.price)
end
-- A four-bit walkaround, saved with this listing. The seller will discuss
-- evidence found in person. A garage inspection remains available remotely.
local clues069={rings=1,bearing=2,gasket=1,cam=2,plug=2,spring=2,pump=2,beam=2,pushrod=2,water=1}
local function seen(deal,n) return floor((deal.seen or 0)/2^(n-1))%2==1 end
local function leverage(a)
 if a.bare or a.missing then return 1 end
 local tire,clutch=a.tire>=45 and a.tire or 0,a.clutch>=55 and a.clutch or 0
 if max(tire,clutch)>a.sev then return tire>clutch and 4 or 3 end
 return clues069[a.fault]
end
-- Default bids are based on visible clues. The hidden condition determines
-- how far the seller will actually bend. A lowball locks in their counter.
local points080={rings="low oil",bearing="bottom end noise",gasket="coolant down",cam="rough idle",
 plug="uneven idle",spring="weak up high",pump="top end rattle",beam="uneven cranking",pushrod="ticking",water="coolant down"}
local function bargaining(a,deal)
 local issue=leverage(a)
 local hint=issue==4 and "low tread" or issue==3 and "short pedal play" or
  a.bare and "shell" or a.missing and "loose parts" or not a.runs and "no start" or points080[a.fault]
 local share=hint and .9 or 1
 if issue==3 or issue==4 then share=.95 end
 if a.bare or a.missing then share=.96 end
 if a.cut==0 then share=1 end
 a.opening080=round5(a.price*share)
 a.step080=max(10,round5(a.price*.02))
 a.point080=hint or "clean checks"
 a.counter080=deal.counter080
end
-- Model the clearance of the stock mechanical linkage and the depth profile
-- of the original matched tires. The report and tools read the same numbers.
function M.readings080(clutch,wear)
 local free=max(2,floor(26-clutch*.28+.5))
 local depth=max(1,floor((100-wear)*.1+.5))
 return free,depth,depth>1 and wear>=45 and 1 or 0
end
local function evidence(a,k)
 if a.bare then return ({"No radiator or front clip. Bare 353 included.","Empty mounts. Check the block on the stand after purchase.","Transmission out. No pedal test.","No wheels. Plan on a trailer."})[k] end
 if k==2 and not a.runs and not a.missing then return "Starter couldn't get it turning. No idle check." end
 if a.missing then
  if k==1 then return ({intake="Open valley. Intake and carb loose.",carb="Bare carb flange. Cleaner and carb loose.",radiator="Empty battery tray and no radiator."})[a.missing] end
  if k==2 then return "Seller won't run an unfinished motor." end
 elseif k==clues069[a.fault] then return CLUES[a.fault] end
 if k==1 then return a.cond<55 and "Dark oil, old varnish. Coolant level steady." or "Oil at the mark. No crust at the hose ends." end
 if k==2 then return a.runs and "Turns evenly. No unusual noise at idle." or "Turns but won't catch. Check fluids." end
 local free,depth,edge=M.readings080(a.clutch,a.tire)
 if k==3 then return fmt("Free travel %d mm before resistance.",free) end
 return fmt("%d/32 in at centre. %d/32 in at shoulders.",depth,depth-edge)
end
local function notes(a,deal)
 local lines={deal.step>=2 and a.cut>0 and fmt(deal.counter080 and "Asking $%d   /   firm counter $%d" or "Asking $%d   /   will take $%d after what you found",a.price,asking(a,deal)) or fmt("Asking $%d",a.price),
  a.transport>0 and fmt("Flatbed to the garage   /   $%d",a.transport) or a.haul and "Shop trailer   /   collected in person" or "Drives home   /   no transport fee"}
 if deal.seen and deal.step>0 and not deal.report then lines[3]="Walkaround notes"
 elseif deal.step==0 then lines[3]=deal.seen and "Walkaround started" or "Visit the seller to look it over free, or pay for a report."
 elseif a.bare then lines[3]="Solid floors   /   bare 353 on the stand, kit on the rack"
 elseif a.missing then lines[3]=evidence(a,1)
 elseif not a.runs then lines[3]=evidence(a,2)
 else lines[3]=fmt("Engine about %d%%   /   %s",a.cond,CLUES[a.fault]) end
 if deal.step>0 and (not deal.seen or deal.report) then lines[4]=fmt("Tires %d%% worn   /   clutch %d%% worn",a.tire,a.clutch) end
 if deal.seen then
  for i,label in ipairs({"Under hood","Start","Pedal","Tread"}) do
   if seen(deal,i) then lines[#lines+1]=label.."   /   "..evidence(a,i) end
  end
 end
 return lines
end
-- Follows the scenario builds: complete runners, or the Basket Case shell.
local function makeCar(d,b,m,a,total)
 local A=shadetree_assembly
 local T=A.new()
 local e
 if a.bare then
  if not shadetree_fleet.buy(T,1) then return end
  e=T.rack[1]
  if not shadetree_bottom.buy(e,1) then return end
  e.top.stock[1],e.top.stock[9]=1,2
  if shadetree_systems then
   e.systems=shadetree_systems.new()
   for k in pairs(e.systems.links) do e.systems.links[k]=false end
   for k in pairs(e.systems.fitted) do e.systems.fitted[k]=0 end
   e.links.pump=false
  end
 else
  e={}
  for k,v in pairs(T) do if not globals[k] then e[k]=v end end
  if shadetree_systems then e.systems=shadetree_systems.new() end
  e.finish=a.finish
  if shadetree_accessories then e.aux=shadetree_accessories.new() end
  if a.fault=="rings" then e.bottom.oil=3.6 end
  if a.fault=="water" or a.fault=="gasket" then e.bottom.coolant=68 end
  -- Real loose parts, each in a vacant bench slot. No second free engine kit.
  if a.missing=="radiator" then
   local sys=e.systems
   if sys then
    sys.fitted.radiator,sys.fitted.battery=0,0
    sys.links.upperHose,sys.links.lowerHose,sys.links.positive,sys.links.ground=false,false,false,false
    sys.terminal142=nil
   end
   e.bottom.coolant=0
  elseif a.missing then
   for i,k in ipairs(A.stack) do e.loc[k]=i+1 end
   e.loc.carb=1
   e.bolts={0,0,0,0};e.wing=0
   e.links.fuel,e.links.throttle,e.links.vacuum=false,false,false
   if a.missing=="intake" then
    e.loc.iron=12
    e.rail={0,0,0,0,0,0,0,0}
   end
  elseif not a.runs and e.systems then
   -- A real flat battery follows the car to the shop. A charge may be
   -- enough to get it to fire, but cannot cure the underlying wear.
   e.systems.charge=1
  end
  if shadetree_health then
   shadetree_health.new(e,m.seed*10+a.n,a.cond)
   local R=shadetree_parts and shadetree_parts.repair510
   local C=shadetree_systems and shadetree_systems.cool550
   if a.fault=="beam" and shadetree_health.setBend056 then shadetree_health.setBend056(e,a.cyl,math.max(46,a.sev))
   elseif a.fault=="pushrod" and R and R.setPush then R.setPush(e,2*a.cyl-1,math.max(46,a.sev))
   elseif a.fault=="water" and C then C.seed(e,"pump",math.max(46,a.sev))
   else shadetree_health.seedFault(e,a.fault,a.cyl,a.sev) end
  end
 end
 e.serial,e.projectName=d.nextSerial,a.title.." 353"
 local c=shadetree_undercar and shadetree_undercar.new()
 if c then
  for i=1,4 do c.wear[i]=a.tire end
  c.clutchWear=a.clutch
 end
 if not engineOk(e,d.nextSerial+1) then return end
 local body=a.bare and {bare=true} or {}
 if a.bare and shadetree_coach600 and c then
  -- Initialize the parked purchase in isolation so the first inspection,
  -- save and swap all see the same missing body and running gear.
  shadetree_coach600.ensure({vehicle600=body,business={car500=c}})
 end
 -- Completion counts toward resale even if no worn internal needed replacement.
 -- offer() checks the actual fitted car before lifting the as-is resale cap.
 local asFound=a.bare and 0 or max(0,condition(e)-(a.missing and 14 or 0))
 return {id=m.next,asFound=asFound,name=a.title,paid=b.economy,price=total,engine=e,car500=c,vehicle600=body}
end
-- Seller test runs never borrow a live project, allocate a serial or write
-- to its garage. Settlement builds the same seeded parts at the current serial.
-- The yard computes every choice and price again from the immutable
-- roster at handoff. Caller commits the row and ownership together.
function M.adopt094(d,a,total)
 local b=shadetree_business.ensure(d)
 local m=ensure(d,b)
 if #m.cars>=MAXCARS then return false,"Make space in the lot first" end
 if m.next>=LIMIT or not int(d.nextSerial,2,LIMIT-1) then return false,"Serial limit reached" end
 if not funds(b,total) then return false,low end
 local car=makeCar(d,b,m,a,total)
 if not car then return false,"Check title and engine" end
 donor.build(car,a)
 m.cars[#m.cars+1]=car
 m.next,d.nextSerial=m.next+1,d.nextSerial+1
 post(b,"U-Pull   /   "..a.title.."   /   "..a.vin,-total)
 local career=shadetree_career700
 if career and career.truckOnly and career.truckOnly(d) then
  local acquired,result=career.acquire(d,car.id)
  if not acquired then return false,result end
  shadetree_coach600.ensure(d)
  shadetree_undercar.ensure(d).managed=true
  return true,"First project at home   /   "..a.title.."   /   "..a.miles.." mi"
 end
 return true,a.title.." parked   /   #"..car.engine.serial.."   /   "..a.miles.." mi"
end
function M.preview080(d,n,seed)
 local a=M.listing069(d,n)
 if not a or a.seed~=seed then return end
 local b,m=view(d)
 return makeCar(d,b,m,a,a.ask+a.transport)
end
-- A customer's car starts from the same builder as a car for sale. It takes
-- the next serial, never the listing, the lot or the account.
function M.build184(d,a,seed)
 local b,m=view(d)
 return makeCar(d,b,{next=m.next,seed=math.max(1,seed)},a,0)
end
local function purchase(d,b,m,a,total)
 local deal=m.deals[a.n]
 if deal.sold then return false,"Already sold" end
 if #m.cars>=MAXCARS then return false,"Lot full. Sell or salvage a car first" end
 if not int(d.nextSerial,2,LIMIT-1) then return false,"Serial limit reached" end
 if not funds(b,total) then return false,low end
 local car=makeCar(d,b,m,a,total)
 if not car then return false,"Listing unavailable" end
 m.cars[#m.cars+1]=car
 m.next,d.nextSerial,deal.sold=m.next+1,d.nextSerial+1,true
 post(b,"Bought "..a.title,-total)
 return true,fmt("%s parked outside   /   #%d",a.title,car.engine.serial),false
end
local function check(b,m,a)
 local deal=m.deals[a.n]
 if deal.sold then return false,"Already sold" end
 if deal.step==0 then
  if not funds(b,FEE) then return false,low end
  post(b,"Inspection   /   "..a.title,-FEE)
  if not deal.seen then deal.new080=true end
  deal.step,deal.report=1,true
  return true,"Inspection notes added to the listing"
 elseif deal.step==1 then
  -- A remote negotiation trades some of the possible saving for convenience.
  local saving=round5(a.cut*.65)
  deal.step,deal.bid080=2,a.price-saving
  return true,saving>0 and fmt("Seller comes down $%d",saving) or "Clean report. Seller is firm."
 end
 return false,"Nothing more to check"
end
function M.listing069(d,n)
 if not int(n,1,PAGE) then return end
 local b,m=view(d)
 local a,deal=listing(m.seed,n,m.deals[n]),m.deals[n]
 if deal.sold then return end
 a.seed,a.step,a.seen,a.ask=m.seed,deal.step,deal.seen,asking(a,deal)
 if deal.step>0 then bargaining(a,deal) end
 return a
end
function M.space080(d)
 local _,m=view(d)
 return #m.cars<MAXCARS
end
function M.visit069(d,n,seed,k,amount)
 if not sound(d) then return false,"Check project records" end
 local a=M.listing069(d,n)
 if not a or a.seed~=seed then return false,"Listing changed. Meet the current seller." end
 local backup=clone(d)
 local ok,done,msg=pcall(function()
  local b=shadetree_business.ensure(d)
  local m=ensure(d,b)
  local deal=m.deals[n]
  if int(k,1,4) then
   if deal.step==0 and not deal.seen then deal.new080=true end
   if not seen(deal,k) then deal.seen=(deal.seen or 0)+2^(k-1) end
   if deal.step==0 and (k==leverage(a) or deal.seen==15) then deal.step=1 end
   return true,evidence(a,k)
  end
  if k=="bid" and deal.step==1 then
   if amount==nil then return check(b,m,a) end
   if not int(amount,1,a.price) then return false,"Check the offer" end
   if amount<a.price-a.cut then
    local bold=amount<(a.price-a.cut)*.9
    local share=bold and .15 or (.42+((seed+3*n)%4)*.055)
    local counter=a.price-round5(a.cut*share)
    deal.step,deal.bid080,deal.counter080=2,counter,true
    return true,a.seller.."   /   No. $"..counter.." is my final price."
   end
   deal.step,deal.bid080=2,amount
   return true,a.seller.."   /   Deal at $"..amount..". Confirm to buy."
  end
  if k=="reserve" then
   if amount~=a.ask then return false,"Check the current price first" end
   if not funds(b,amount) then return false,low end
   if #m.cars>=MAXCARS then return false,"Make room in Your cars first" end
   return true,"Reserved"
  end
  if k=="collect" or k=="buy" then
   if k=="collect" then a.transport=0 end
   if a.ask+a.transport~=amount then return false,"Check the current price first" end
   local bought,why=purchase(d,b,m,a,amount)
   local career=shadetree_career700
   if bought and career and career.truckOnly and career.truckOnly(d) then
    local acquired,result=career.acquire(d)
    if not acquired then return false,result end
    if shadetree_coach600 then shadetree_coach600.ensure(d) end
    if shadetree_undercar then shadetree_undercar.ensure(d).managed=true end
    return true,"First project ready at home"
   end
   return bought,why
  end
  return false,"Check the car before making an offer"
 end)
 if ok and done and sound(d) then return true,msg end
 restore(d,backup)
 return false,ok and not done and msg or "Sale cancelled. Check project records"
end
local function market(d,b,m,add)
 add({name="Browse more cars",spec=fmt("%d per page   /   %s",PAGE,b.economy and "$"..b.cash.." on account" or "Sandbox"),
  tip="Next page replaces these five listings and their offers. Use Visit seller to inspect for free. Bring your trailer to save the flatbed fee on a nonrunner.",action="Next page"},
  function()
   if shadetree_world700 and shadetree_world700.reserved069 and shadetree_world700.reserved069(d) then return false,"Finish the trailer collection first" end
   m.seed=m.seed%9999999+1;m.deals=fresh();return true,"Fresh listings" end)
 for i=1,PAGE do
  local a,deal=listing(m.seed,i,m.deals[i]),m.deals[i]
  -- Self-collection is quoted at the seller and settled at the garage.
  local total=asking(a,deal)+a.transport
  add({name=a.title,spec=fmt("$%d   /   %s   /   %s",asking(a,deal),a.seller,a.bare and "Stripped shell" or a.miles.." mi"),tip=a.ad,price=total,
   lines=notes(a,deal),action=deal.sold and "Sold" or a.transport>0 and "Buy with flatbed" or "Buy"},function()
    if shadetree_world700 and shadetree_world700.reserved069 and shadetree_world700.reserved069(d,i) then return false,"Return the car on your trailer to settle up" end
    return purchase(d,b,m,a,total)
   end)
  local s=deal.step
  add({name="Look closer   /   "..a.title,spec=s==0 and "Inspection   /   $"..FEE or s==1 and "Show the seller what you found" or "Price agreed",
   tip="A report covers engine, tires and clutch. For a free look or a better deal in person, set the GPS and go see it.",price=s==0 and FEE or nil,
   action=deal.sold and "Sold" or s==0 and "Inspect" or s==1 and "Negotiate" or "Fully checked"},function()
    if shadetree_world700 and shadetree_world700.reserved069 and shadetree_world700.reserved069(d,i) then return false,"Price agreed for trailer collection" end
    return check(b,m,a)
   end)
 end
end

-- Owned cars ---------------------------------------------------------------
-- Re-evaluate the parked build for every quote, including the second click.
-- Keep bare as provenance so stripping a finished project restores shell value.
local function restorationIssue(car)
 local v=car.vehicle600
 if not v or not v.bare then return end
 local e=car.engine
 if not e or not e.service or e.service.stage~="vehicle" then return "Reinstall the engine" end
 local C,U,R,A=shadetree_coach600,shadetree_undercar,shadetree_running600,shadetree_assembly
 if not C or not U or not R or not v.panels or not v.running or not car.car500 then return "Complete the chassis and body" end
 local d=setmetatable({vehicle600=v,business={car500=car.car500}},{__index=e})
 if not C.valid(d) or not R.valid(d) then return "Check body and suspension" end
 local fault=U.fault(d)
 if fault then return fault end
 for _,field in ipairs(C.fields) do
  if field.stock==1 and v.panels[field.k]==0 then return "Fit "..field.name end
 end
 local code,link,msg=A.fault(d)
 if code~=0 or link then return msg or "Check engine connections" end
 -- It drives with a slack or missing alternator. It is not finished.
 if shadetree_front1100 and shadetree_front1100.fault(d) then return "Go over the engine once more" end
 if shadetree_accessories and not shadetree_accessories.belted230(d) then return "Fit the alternator and its belt" end
 local b,s=e.bottom,e.systems
 if not b.filter or (b.filterTurns090 or 3)<3 or not b.pump or not b.pickup or not b.frontSeal or not b.rearSeal or b.drainOpen or b.oil<3 then return "Check oil system" end
 if b.coolant<50 then return "Fill cooling system" end
 if not s then return "Check cooling, electrical and fuel systems" end
 if s.fitted.radiator==0 or s.fitted.thermostat==0 or not s.links.upperHose or not s.links.lowerHose then return "Complete cooling system" end
 if not s.links.chargeCable or s.charge<=0 then return "Check battery and charge lead" end
 local roots=e.performance and e.performance.roots
 if roots and roots.size>0 then
  if not roots.scoop or not roots.belt or roots.wear>=100 then return "Check blower scoop and belt" end
 elseif A.top(d)~=5 or d.wing<3 then return "Secure air cleaner" end
end
-- Check the same physical readiness as a restored shell, regardless of origin.
function M.issue340(car)
 local test={engine=car.engine,car500=car.car500,vehicle600=clone(car.vehicle600 or {})}
 test.vehicle600.bare=true
 return restorationIssue(test)
end
local function offer(car)
 local c,wear=car.car500,0
 if type(c)=="table" then wear=(c.wear[1]+c.wear[2]+c.wear[3]+c.wear[4])*.75+c.clutchWear*1.5 end
 local issue=restorationIssue(car)
 if not issue and car.asFound and car.vehicle600 and car.vehicle600.panels then issue=M.issue340(car) end
 local now=condition(car.engine)
 local base=issue and SHELLBASE or BASE
 local price=max(100,round5(base*(.45+.55*now/100)*.82-wear))
 if car.asFound and car.paid then
  -- Reward an actual turnaround. Simply paging and immediately reselling
  -- must never print money even with the most generous negotiated discount.
  local gain=now-car.asFound
  local cap=max(0,round5((car.price or price)*.9))
  price=min(price,cap)
  if gain>0 and not issue and not M.issue340(car) then
   local e=car.engine
   local coolant=shadetree_systems and shadetree_systems.cool550
   local soundMotor=e.bottom.wear<55 and shadetree_health.pushLoss530(e)==0
    and (not coolant or coolant.wear(e,"pump")<=43)
   for _,w in ipairs(e.health and e.health.damage or {}) do if w>=55 then soundMotor=false;break end end
   for _,w in ipairs(e.bottom.bend056 or {}) do if w>43 then soundMotor=false;break end end
   if soundMotor then
    local factor=min(1,gain/max(1,min(20,100-car.asFound)))
    local restored=BASE*(.56+.49*now/100)-wear
    price=round5(price+factor*max(0,restored-price))
   end
  end
 end
 return price,issue
end
local function describe(e,v)
 local where=e.service.stage=="vehicle" and "Engine fitted" or (v and v.bare and "Shell project   /   " or "").."Engine on "..e.service.stage
 return fmt("#%d  %s   /   %d%%   /   %s",e.serial,e.projectName,condition(e),where)
end
local function busy(d,b)
 if shadetree_visit184 and shadetree_visit184.isProjection(d) then return "Open your own car first. This one belongs to a customer" end
 if shadetree_tow700 and shadetree_tow700.busy410 and shadetree_tow700.busy410() then return "Unload the trailer and stow the cable before switching cars" end
 if shadetree_world700 and shadetree_world700.reserved069 and shadetree_world700.reserved069(d) then return "Complete the trailer collection first" end
 if d.delivery~=0 then return "Unpack the engine delivery first" end
 for _,n in pairs(d.loc) do if n==-1 then return "Free your hands first" end end
 if d.service.stage=="hoist" then return "Set the engine down first" end
 if d.service.stage=="stand" and d.service.index~=0 then return "Return the stand upright" end
 local c=b.career500
 for _,j in ipairs(type(c)=="table" and type(c.jobs)=="table" and c.jobs or {}) do
  if j.serial==d.serial then return "Customer engine #"..d.serial.." stays in the shop" end
 end
end
local function switch(d,b,m,id)
 local k,car=find(m,id)
 if not car then return false,"Choose a car" end
 local why=busy(d,b)
 if why then return false,why end
 local a=m.active
 local old={asFound=a.asFound,id=a.id,name=a.name,paid=a.paid,price=a.price,engine={},car500=b.car500,vehicle600=d.vehicle600}
 for key,v in pairs(d) do if not globals[key] then old.engine[key]=v end end
 for key in pairs(old.engine) do d[key]=nil end
 for key,v in pairs(car.engine) do d[key]=v end
 b.car500,d.vehicle600=car.car500,car.vehicle600
 -- A lift belongs to the building. Carry the legacy flag across car swaps.
 if old.car500 and old.car500.postLift and b.car500 then
  b.car500.postLift=true
  old.car500.postLift=nil
 end
 m.active={asFound=car.asFound,id=car.id,name=car.name,paid=car.paid,price=car.price}
 m.cars[k]=old
 if shadetree_performance and shadetree_performance.clearReadings then shadetree_performance.clearReadings(d) end
 return true,"Driving "..car.name.."   /   #"..d.serial,true
end
local function sell(d,b,m,id,confirm)
 if b.speed340 and b.speed340.job and b.speed340.job.id==id then return false,"Complete or cancel the sale in Performance jobs first." end
 if b.career700 and b.career700.truck==id then return false,"Shop truck stays with the garage" end
 local k,car=find(m,id)
 if not car then return false,"Choose a car" end
 if not b.economy or not car.paid then return false,"Cash purchases only" end
 local price=offer(car)
 local key="sell/"..id.."/"..price
 if confirm~=key then armed=key;return true,fmt("Press again to sell %s for $%d. Engine, chassis and body go with it.",car.name,price) end
 if b.cash+price>LIMIT then return false,"Account limit reached" end
 table.remove(m.cars,k)
 post(b,"Sold "..car.name,price)
 return true,"Sold "..car.name
end
-- The engine becomes a rack project. The shell and its chassis parts are scrap.
local function salvage(d,b,m,id,confirm)
 if b.speed340 and b.speed340.job and b.speed340.job.id==id then return false,"Complete or cancel the sale in Performance jobs first." end
 if b.career700 and b.career700.truck==id then return false,"Shop truck stays with the garage" end
 local k,car=find(m,id)
 if not car then return false,"Choose a car" end
 local e=car.engine
 local key="donor/"..id
 if confirm~=key then armed=key;return true,fmt("Press again to pull #%d and scrap the %s shell",e.serial,car.name) end
 if d.scrap+SHELL>LIMIT then return false,"No salvage capacity" end
 local s=e.service
 if s.stage=="vehicle" then
  s.stage,s.mounts="stand",{0,0}
  for l in pairs(s.links) do s.links[l]=false end
  e.links.fuel=false
 end
 e.paid=car.paid
 if car.paid and car.price and car.price>0 then
  e.yardPrice,e.yardCondition=clamp(round5(car.price*.5),5,99999),condition(e)
 end
 d.rack[#d.rack+1]=e
 table.remove(m.cars,k)
 d.scrap=d.scrap+SHELL
 return true,fmt("#%d on the rack   /   shell scrap $%d",e.serial,SHELL)
end
local function garage(d,b,m,add)
 add({name="Driving   /   "..m.active.name,spec=describe(d,d.vehicle600),
  tip="Engine, chassis parts and body stay with each car. Cash, reputation, the garage and the engine rack stay with the shop.",action="Active"},
  function() return true,"Already driving "..m.active.name end)
 for _,car in ipairs(m.cars) do
  local id,paid=car.id,b.economy and car.paid
  add({name=car.name,spec=describe(car.engine,car.vehicle600),tip=car.vehicle600 and car.vehicle600.yard094 and ("Spearleaf U-Pull   /   "..car.vehicle600.yard094.vin.."   /   "..car.vehicle600.yard094.miles.." mi   /   As pulled") or "Parked outside. Switching parks the current car with its engine and chassis.",action="Switch"},
   function() return switch(d,b,m,id) end)
  local price,issue=offer(car)
  add({name="Sell   /   "..car.name,spec=paid and (issue and "Shell   /   $" or "Offer   /   $")..price or "Cash purchases only",
   lines=paid and car.price and {fmt("Paid $%d   /   $%+d before parts and labor",car.price,price-car.price),
    "The strongest offers go to complete, running cars."} or nil,
   tip=issue and "For full value, finish the build. "..issue..". Sale is permanent." or "Selling is permanent. Engine, chassis parts and body go with the car.",action=paid and "Sell" or "Unavailable"},
   function(t) return sell(d,b,m,id,t) end)
  add({name="Donor   /   "..car.name,spec=fmt("Engine #%d to the rack   /   shell scrap $%d",car.engine.serial,SHELL),
   tip="Pull the engine onto the rack as a project and scrap the shell with its chassis parts.",action="Salvage"},
   function(t) return salvage(d,b,m,id,t) end)
 end
end

local function build(d,b,m,app)
 local rows,ops={},{}
 local function add(r,op) rows[#rows+1]=r;ops[#ops+1]=op end
 if app==1 then market(d,b,m,add) else garage(d,b,m,add) end
 return rows,ops
end
function M.rows(d,app)
 if type(d)~="table" or (app~=1 and app~=2) or not M.valid(d) then return {} end
 local ok,rows=pcall(function() local b,m=view(d);return (build(d,b,m,app)) end)
 return ok and rows or {}
end
-- Every change commits whole or not at all.
function M.buy(d,index,app)
 local confirm=armed
 armed=nil
 if type(d)~="table" or (app~=1 and app~=2) or not int(index,1,999) then return false,"Choose a row" end
 if not sound(d) then return false,"Check garage records" end
 local backup=clone(d)
 local ok,done,msg,switched=pcall(function()
  local b=shadetree_business.ensure(d)
  local _,ops=build(d,b,ensure(d,b),app)
  if not ops[index] then return false,"Choose a row" end
  return ops[index](confirm)
 end)
 if ok and done and sound(d) then return true,msg,switched==true end
 restore(d,backup)
 armed=nil
 return false,ok and not done and msg or "Change rolled back"
end
-- Parked cars for the physical lot. The active car is never listed.
function M.list(d)
 local out={}
 local m=type(d)=="table" and type(d.business)=="table" and d.business.motor600
 if type(m)~="table" or type(m.cars)~="table" then return out end
 for _,c in ipairs(m.cars) do
  out[#out+1]={id=c.id,name=c.name,serial=c.engine.serial,bare=type(c.vehicle600)=="table" and c.vehicle600.bare==true and restorationIssue(c)~=nil}
 end
 return out
end
function M.lab151(d)
 if shadetree_world700 and shadetree_world700.reserved069(d) then return false,"Finish your collection first" end
 local m=ensure(d,d.business)
 m.seed=m.seed%9999999+1;m.deals=fresh()
 return true,"MotorMart listings refreshed"
end
return M
