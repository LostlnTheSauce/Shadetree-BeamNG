-- Shadetree 0.6.0 service. App 1 is the second bay: a customer leaves their
-- Barstow, you inspect and repair it by hand at the car's work points, and
-- they pay the estimate at hand-back. App 2 is performance sponsorship.
-- M.inspect and M.repair are called only from the physical work points, so
-- the laptop deliberately has no repair row.
local M={}
local brake080=extensions and require("stgBayBrake080") or dofile("mod/lua/common/stgBayBrake080.lua")
M.brake080=brake080
local running=extensions and require("stgBayRunning090") or dofile("mod/lua/common/stgBayRunning090.lua")
local engine=extensions and require("stgBayEngine090") or dofile("mod/lua/common/stgBayEngine090.lua")
local freight=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
M.running090,M.engine090=running,engine
local rotation=extensions and require("stgRotation060") or dofile("mod/lua/common/stgRotation060.lua")
local customers=extensions and require("stgCustomer093") or dofile("mod/lua/common/stgCustomer093.lua")
local visits190=extensions and require("stgVisitJobs190") or dofile("mod/lua/common/stgVisitJobs190.lua")
M.visits190=visits190
local instruments092=extensions and require("stgDiagnosis092") or dofile("mod/lua/common/stgDiagnosis092.lua")
local floor,min,max,fmt=math.floor,math.min,math.max,string.format
local LIMIT=2147483647
local armed -- confirmation ticket for permanent actions, never saved
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function list(t,n,fn)
 if type(t)~="table" or #t>n then return false end
 for k in pairs(t) do if not int(k,1,#t) then return false end end
 for i=1,#t do if not fn(t[i]) then return false end end
 return true
end
local function words(s,n) return type(s)=="string" and #s<=(n or 240) end
local function round5(x) return floor(x/5+.5)*5 end
local function now() return floor(os.time()) end
local function stamp() return os.date("%b %d   %H:%M") end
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

-- Keep part keys and legacy three-stage records stable across old careers.
local CORNER={FL="front left",FR="front right",RL="rear left",RR="rear right"}
local COMP,ORDER,INDEX={},{},{}
local function def(id,p) COMP[id]=p;ORDER[#ORDER+1]=id;INDEX[id]=#ORDER;p.id=id end
for _,k in ipairs({"FL","FR","RL","RR"}) do
 local at=CORNER[k]
 def("brake"..k,{label=at:sub(1,1):upper()..at:sub(2).." brake",bad="worn pads and scored rotor",part="pads and rotor",parts=72,hours=1,
  find=function(r) return fmt("Pads down to %d mm and the rotor has a lip you can catch a nail on.",r(1,2)) end,
  ok=function(r) return fmt("Pads at %d mm, rotor smooth and true.",r(6,9)) end,
  why="Under 3 mm the backing plate grinds the rotor. New pads on a fresh rotor restore bite and stop the noise.",
  steps={"Wheel off, caliper unbolted and hung on wire","New rotor on the hub and pads in the bracket","Caliper tightened and wheel refitted"},
  left="Test drive: still grinds from the "..at.." when stopping.",done="Pedal is firm and it stops straight and quiet."})
 if k:sub(1,1)=="R" then
  local dr=COMP["brake"..k]
  dr.bad,dr.part="thin linings and grooved drum","shoes and drum"
  dr.find=function(r) return fmt("Lining depth %d mm. A ridge catches on the inner drum edge.",r(1,2)) end
  dr.ok=function(r) return fmt("Lining depth %d mm. Drum spins smoothly.",r(5,6)) end
  dr.why="Drum brakes use curved shoes. Check both linings and the inner edge of the drum."
  dr.steps={"Drum opened","New linings on the shoes","Drum seated and wheel nuts tight"}
 end
 def("shock"..k,{label=at:sub(1,1):upper()..at:sub(2).." shock",bad="blown shock absorber",part="shock absorber",parts=58,hours=.8,
  find=function(r) return fmt("Oil streaks down the shock body. The corner bounces %d times after a push.",r(3,5)) end,
  ok=function() return "Dry shock body. The corner settles after one bounce." end,
  why="A blown shock lets the tire skip off the road, so the car wallows over dips and stops long.",
  steps={"Wheel off, upper and lower mounts unbolted","New shock in place and bushings seated","Mounts tightened and the corner bounce-tested"},
  left="Test drive: the "..at.." still bounces over the dips.",done="The corner settles in one bounce."})
end
def("belt",{label="Alternator belt",bad="glazed, cracked outer V-belt",part="Alternator drive belt",parts=28,hours=.5,
 find=function(r) return fmt("Glazed sidewalls with %d cracks in an inch.",r(4,7)) end,
 ok=function() return "Outer sidewalls dry and evenly textured. No cracks visible." end,
 why="The outer belt slips on the alternator pulley when the lights draw current. Charging voltage drops.",
 steps={"Adjuster released and the old belt off","Outer belt fitted to the crank and alternator","Alternator secured and belt tracks true at idle"},
 left="It still squeals on a cold start.",done="Quiet at start-up and charging steady."})
def("plugs",{label="Spark plugs",bad="fouled spark plugs",part="set of eight plugs",parts=24,hours=.9,
 find=function(r) return fmt("Black, sooty tips and the gaps have worn out to .0%d in.",r(45,58)) end,
 ok=function() return "Light tan tips, gapped at .035 in." end,
 why="Carbon-fouled plugs leak the spark to ground, so cylinders miss, starting gets hard and raw fuel goes out the tailpipe.",
 steps={"Wires marked and the old plugs pulled","New plugs gapped to .035 in","Plugs tightened and the wires back in firing order"},
 left="It still misses and stumbles under load.",done="Smooth idle and crisp off the line."})
def("battery",{label="Battery",bad="weak battery",part="group 24 battery",parts=118,hours=.4,
 find=function(r) return fmt("Resting %.1f V and it sags to %.1f V cranking. Terminals furred with corrosion.",r(118,121)/10,r(80,89)/10) end,
 ok=function(r) return fmt("Resting %.1f V and it holds above 10 V while cranking.",r(125,128)/10) end,
 why="A weak battery can't hold cranking voltage on a cold morning, so the starter just clicks.",
 steps={"Negative cable off, then the positive","Tray cleaned, new battery in and clamped down","Terminals brushed, cables tightened and the charge tested"},
 left="It still clicks instead of cranking.",done="Cranks fast and charges at 14.2 V."})
def("carb",{label="Carburetor",bad="varnished carburetor",part="carb service supplies",parts=36,hours=1.5,
 find=function(r) return fmt("Varnish in the fuel bowl and a clogged idle circuit. Only %d inHg at idle and it hunts.",r(11,14)) end,
 ok=function(r) return fmt("Clean bowl and a steady %d inHg at idle.",r(17,19)) end,
 why="Varnish starves the idle and transfer circuits, so it stumbles off idle, floods when hot and smells of fuel.",
 steps={"Air cleaner off, lines capped and the carb pulled","Bowl, jets and idle circuit cleaned, rebuild kit fitted","Carb back on, float level and idle mixture set"},
 left="It still stumbles off idle.",done="Clean throttle response and a steady idle."})
def("radiator",{label="Radiator",bad="leaking radiator",part="radiator",parts=189,hours=1.6,
 find=function(r) return fmt("Pressure tester drops from 12 to %d psi. Green crust on the lower tank seam.",r(5,7)) end,
 ok=function() return "Holds 12 psi with no crust on the seams." end,
 why="A leaking radiator loses coolant and pressure, so it boils over in traffic and the heater runs cold.",
 steps={"Coolant drained and the hoses off","New radiator bolted into the core support","Refilled, air bled and pressure tested"},
 left="It still creeps hot at idle.",done="Temperature holds steady in traffic."})
M.COMPONENTS=ORDER
-- A drop across a cable can mimic a dead cell. Check the same two points
-- on either no-crank ticket before choosing a part.
COMP.ground={id="ground",label="Ground cable",bad="high resistance ground",part="ground strap",parts=9,hours=.4,
 find=function() return "Cranking drop 2.1 V between negative post and block." end,
 ok=function() return "Cranking drop 0.1 V between negative post and block." end,
 left="Starter clicks. Compare the post voltage and ground drop.",done="Starts on the first turn.",
 steps={"Lift ground lead","Replace strap","Refit lead"}}
INDEX.ground=#ORDER+1
-- Separate ids preserve existing in-progress wheel and shock procedures.
local D=extensions and require("shadetreeChassis370") or dofile("mod/lua/common/shadetreeChassis370.lua")
local liveOrder={}
for i,k in ipairs(ORDER) do liveOrder[i]=k end
liveOrder[#liveOrder+1]="ground"
local zone={roll="Hub",play="Tire",damp="Arch"}
local function testId(k)
 return k and zone[k:sub(1,-3)] and k:sub(1,-3)
end
for _,side in ipairs({"FL","FR"}) do
 for _,a in ipairs({{"roll","caliper slides",46,.9},{"play","hub and bearing",77,1.2},{"damp","front damper",58,.8}}) do
  local k=a[1]..side
  liveOrder[#liveOrder+1]=k;INDEX[k]=#liveOrder
  COMP[k]={id=k,label=side.." "..zone[a[1]],part=a[2],bad=a[2],parts=a[3],hours=a[4],
   steps={"Release hardware","Seat new part","Secure and test"},left="The front end still feels wrong. Compare both sides."}
 end
end

-- The 353 has a separate inner pump drive behind the alternator belt.
-- Keep the old component indices stable for saved instrument readings.
liveOrder[#liveOrder+1]="pumpBelt"
INDEX.pumpBelt=#liveOrder
COMP.pumpBelt={id="pumpBelt",label="Water pump belt",part="Water pump V-belt",
 bad="slipping inner V-belt",parts=28,hours=.5,
 find=function() return "Both inner sidewalls shine. Narrow cracks cross the rubber." end,
 ok=function() return "Inner sidewalls dull and dry. No cracks visible." end,
 steps={"Inner drive exposed","Pump belt seated","Fan and alternator secured"},
 left="The temperature gauge climbs at a standstill.",done="The fan keeps turning and temperature steadies."}

-- Example jobs. A hidden fault is never in the complaint: found, fixed and
-- approved it is paid, missed it comes back and costs reputation.
local JOBS={
 {fault="Grinds when stopping, loudest from the front.",need={"brakeFL","brakeFR"},
  hint="Pull both front wheels and measure the pads."},
 {fault="Squeals on cold starts and the battery light flickers at idle.",need={"belt","battery"},
  hint="Check the outside V-belt for glazing, then check resting and cranking voltage."},
 {fault="Hard to start, stumbles off idle and smells of raw fuel.",need={"plugs","carb"},hidden="belt",
  hint="Read the plugs, then look into the carb bowl and check idle vacuum."},
 {fault="Runs hot in town traffic and the heater goes cold.",need={"radiator"},hidden="pumpBelt",
  hint="Pressure test the cooling system. A slipping belt also slows the water pump."},
 {fault="Floats over dips and the rear bottoms out with a load.",need={"shockRL","shockRR"},hidden="brakeRL",
  hint="Bounce each rear corner and look for oil on the shock bodies."},
 {fault="Clicks and won't crank on cold mornings.",need={"battery"},
  hint="Measure resting voltage, then watch it while cranking."},
 {fault="Pulls right under braking and the pedal shudders.",need={"brakeFL"},hidden="shockFL",
  hint="Compare both front brakes, and check the front shocks while the wheels are off."},
 {fault="Road trip next week. Wants a tune-up and the rear brakes done.",need={"plugs","belt","brakeRL","brakeRR"},hidden="radiator",
  hint="A tune-up is plugs and belt. Check the cooling system before a desert trip."},
 {fault="Wallows like a boat and the front wanders on the highway.",need={"shockFL","shockFR"},
  hint="Bounce each front corner and look for oil on the shock bodies."},
 {fault="Misses under load and pops back through the carb.",need={"carb"},hidden="plugs",
  hint="Check idle vacuum and the carb bowl. Read the plugs while you're there."},
 {fault="Clicks and won't crank on cold mornings.",need={"ground"},
  hint="Compare cranking voltage at the battery and the drop on the black cable."},
 {fault="Misses under load and pops back through the carb.",need={"plugs"},
  hint="Test spark and check the carburetor for varnish."},
 {fault="Runs hot in town traffic and the heater goes cold.",need={"pumpBelt"},
  hint="Check coolant pressure and the water pump drive."}
}
local callbacks={}
for _,id in ipairs({"belt","brakeRL","shockFL","radiator","plugs"}) do
 JOBS[#JOBS+1]={fault=COMP[id].left,need={id},hint="Check the previous repair notes and isolate the new complaint.",callback=true}
 callbacks[id]=#JOBS
end
-- Templates 1..18 and callback ids are persisted. Same words and quotes
-- for either side and either root cause. Use the car to tell them apart.
local first370=#JOBS+1
local advice370="Compare both fronts. Hub spins, tire rocks, arch checks the damper."
for _,pair in ipairs({
 {"A low growl up front. More noticeable when I coast down the off-ramp.","roll","play"},
 {"Something knocks up front on broken pavement. The steering feels vague.","damp","play"}
}) do
 local base=#JOBS+1
 for _,side in ipairs({"FL","FR"}) do
  for cause=2,3 do
   JOBS[#JOBS+1]={fault=pair[1],need={pair[cause]..side},hint=advice370,axle=true,other=base+(cause==2 and 1 or 0)}
  end
 end
end
JOBS[27]={fault=COMP.pumpBelt.left,need={"pumpBelt"},hint="Compare coolant pressure with pulley movement.",callback=true}
callbacks.pumpBelt=27
JOBS[28]={fault="It starts right up. The charge light flickers and I hear a squeal when I put the lights on.",
 need={"belt"},hint="Watch both pulleys and compare voltage at the posts with and without headlights."}
for _,T in ipairs(JOBS) do
 for _,id in ipairs(T.need) do assert(COMP[id] and id~=T.hidden) end
 assert(T.hidden==nil or COMP[T.hidden])
end
local CUSTOMERS={
 {"Ray Ochoa","'71 Barstow","Needs it back for work by Monday."},
 {"June Park","'73 Barstow","My brother-in-law swears it's the timing. It isn't the timing."},
 {"Earl Whitlock","'70 Barstow","It was Dad's. Take your time and do it right."},
 {"Deb Saldana","'72 Barstow","It's my only ride. Call before you do anything extra."},
 {"Pastor Gene","'74 Barstow","The youth group borrowed it. I'm not asking questions."},
 {"Ana Ruiz","'71 Barstow","The chain shop wanted a fortune just to look at it."},
 {"Wes Banner","'72 Barstow","Cash on pickup. I don't do cards."},
 {"Lupe Herrera","'73 Barstow","Bought it last spring. Ran fine for a month."},
 {"Mrs. Odom","'70 Barstow","My late husband kept it perfect. I'd like to as well."},
 {"Nate Pruitt","'72 Barstow bracket car","Street car on weekdays, bracket car on Saturdays."}
}
local GOALS={
 {key="first",name="First three cars",goal="Hand back three service jobs",stat="done",need=3,bonus=150,rep=2},
 {key="regular",name="Regulars",goal="Three repeat visits from returning customers",stat="repeats",need=3,bonus=400,rep=3},
 {key="eyes",name="Sharp eyes",goal="Find and fix three problems customers never mentioned",stat="found",need=3,bonus=350,rep=3},
 {key="earner",name="Service earner",goal="Collect $2500 from service work",stat="earned",need=2500,bonus=300,rep=2},
 {key="book",name="Full book",goal="Hand back twelve service jobs",stat="done",need=12,bonus=1000,rep=5}
}
local function drag(v) return v.kind=="drag" end
local function win(v) return v.kind=="drag" and v.win==true end
local function under(t) return function(v) return v.kind=="drag" and type(v.elapsed)=="number" and v.elapsed>0 and v.elapsed<t end end
local SPONSORS={
 {key="parts",name="Desert Auto Parts",rep=0,fee=100,bonus=300,gain=3,need=3,goal="Three clean passes at Alder",test=drag,
  pitch="The counter crew wants their decal at the strip. Make clean passes and they'll talk you up."},
 {key="tire",name="Mojave Tire & Wheel",rep=25,fee=150,bonus=500,gain=4,need=1,goal="Win a race at Alder",test=win,
  pitch="Win on our rubber and the photo goes up behind the counter."},
 {key="oil",name="High Desert Oil",rep=75,fee=200,bonus=700,gain=5,need=2,goal="Two clean laps at a West Coast track day",
  test=function(v) return v.kind=="lap" end,pitch="Our oil lives on the road course. Show us two clean laps."},
 {key="speed",name="Route 66 Speed Shop",rep=75,fee=250,bonus=900,gain=6,need=1,goal="A clean quarter under 15.00 s",test=under(15),
  pitch="Fourteens on a street Barstow sells parts. Bring us a time slip."},
 {key="cams",name="Kessler Cam Grinding",rep=160,fee=400,bonus=1500,gain=8,need=3,goal="Win three races at Alder",test=win,
  pitch="We grind cams for winners. Three wins and you're on the catalogue page."},
 {key="fuel",name="Pacific Racing Fuel",rep=300,fee=600,bonus=2500,gain=12,need=1,goal="A clean quarter under 12.50 s",test=under(12.5),
  pitch="Twelve-flat territory needs real fuel. Run it and the drum is on us."}
}
local GOAL,SPONSOR={},{}
for _,g in ipairs(GOALS) do GOAL[g.key]=g end
for _,s in ipairs(SPONSORS) do SPONSOR[s.key]=s end

-- Same reputation ladder and shop rate as the 0.5.0 career.
local LEVELS={0,25,75,160,300,500}
local RATE={60,70,80,90,105,120}
local function rep(b) return type(b)=="table" and int(b.rep500,0,LIMIT) and b.rep500 or 0 end
local function level(b)
 local n=0
 for i=2,#LEVELS do if rep(b)>=LEVELS[i] then n=i-1 end end
 return n
end
local function cost(id,rate) local p=COMP[id];return round5(p.hours*rate+p.parts*1.3) end
-- Half an hour of diagnosis, then book labour plus parts with a 30 percent markup.
local function estimate(T,rate)
 local q=T.callback and 0 or round5(.5*rate)
 for _,id in ipairs(T.need) do q=q+cost(id,rate) end
 local m=shadetree_dev151 and shadetree_dev151.setting("payout") or 1
 return min(99999,round5(q*m)),T.hidden and math.min(99999,round5(cost(T.hidden,rate)*m)) or 0
end
-- A diagnosis is pointless if the exact bill gives away the answer.
-- For ambiguous complaints keep the estimate range until verification. The bill continues to use the actual approved work at intake.
local otherCause={[4]=13,[13]=4,[6]=11,[11]=6,[10]=12,[12]=10}
for i=first370,26 do otherCause[i]=JOBS[i].other end
local function tipOf(q,visits) return round5(q*min(.25,.05*visits)) end
-- Quote the same verified repair as hand-back. Never identify a fault by
-- giving different prices to two customers reporting the same symptoms.
local function payout142(o,rate,visits)
 local T=JOBS[o.tpl]
 local function amount(t)
  local q=estimate(t,rate)
  if t.callback then return min(o.quote or q,o.price093 or q) end
  return q+tipOf(q,visits)+(o.miss and 0 or 15)
 end
 local a=amount(T)
 local other=JOBS[otherCause[o.tpl]]
 local b=other and amount(other) or a
 local lo,hi=min(a,b),max(a,b)
 return lo,lo==hi and "$"..lo or fmt("$%d–$%d",lo,hi)
end
local function faulty(T,id)
 if T.hidden==id then return true end
 for _,x in ipairs(T.need) do if x==id then return true end end
 return false
end
-- Protect partially paid or dismantled outer-belt work in pre-split
-- saves. Never change the required belt halfway through a repair.
local oldDrive={
 [13]={need={"belt"},fault="The charge light flickers. It squeals when I switch the headlights on.",hint="Trace the outside drive from the alternator to the crank."},
 [4]={need={"radiator"},hidden="belt",fault=JOBS[4].fault,hint="Compare the two drive belts and pressure-test the cooling circuit."}
}
local function oldWork(j)
 if not oldDrive[j.tpl] then return false end
 if j.drive093 then return j.drive093=="outer" end
 local e=type(j.engine090)=="table" and j.engine090
 return not j.live30 or j.task=="belt" or j.proof or type(j.state)=='table' and type(j.state.belt)=='table' and (j.state.belt.step or 0)~=0 or
   e and (type(e.off)=='table' and e.off.belt or type(e.installed)=='table' and e.installed.belt or type(e.turns)=='table' and (e.turns.bayAlt or e.turns.bayAltLock))
end
local function profile(j)
 return oldWork(j) and oldDrive[j.tpl] or JOBS[j.tpl]
end
local function migrateDrive(d,j)
 if j.drive093 or not oldDrive[j.tpl] then return end
 local outer=oldWork(j)
 if not outer then
  local function ordered(item)
   local p=item and item.part090
   return p and p.kind=="belt" and not p.owner and (p.refund or p.parcel)
  end
  for _,item in pairs(d.bay1000 and d.bay1000.items or {}) do
   if ordered(item) then outer=true;break end
  end
  for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
   for _,piece in ipairs(order.pieces or {}) do if ordered(piece.item) then outer=true end end
  end
 end
 j.drive093=outer and "outer" or "split"
end
-- Existing, already paid 0.30-0.80 operations finish under the recorded
-- procedure. No new operation can enter that flow. Health overrides stale
-- progress as soon as a player handles the assembly.
local function physical(j) return j.live30 and not j.task end
local function condition(j,id)
 if running.handles(id) then return running.fixed(j,id) end
 return engine.fixed(j,id,function(k) return faulty(profile(j),k) end)
end
local function done(j,id)
 local value=condition(j,id)
 if value~=nil then return value end
 local s=j.state[id]
 return s~=nil and s.step>=#COMP[id].steps
end
local function whole(j)
 local ok,why=running.closed(j)
 if not ok then return false,why end
 return engine.closed(j)
end
local function changed(j)
 j.proof,j.rpm30,j.last,j.checks093=nil,nil,nil,nil
 for _,s in pairs(j.state) do
  s.after370=nil
  if s.read093 then s.prior093=true end
 end
end
local function customerRelease(d,j,completed)
 running.finish(d,j)
 return freight.finish(d,j,nil,completed)
end

local function state(d)
 local b=shadetree_business.ensure(d)
 if type(b.service600)~="table" then
  b.service600={v=1,seed=(b.seed*37+600)%9999991+1,next=1,offers={},customers={},goals={},sponsors={},
   done=0,earned=0,repeats=0,found=0,log={}}
 end
 local c=b.service600
 for i=#c.customers+1,#CUSTOMERS do c.customers[i]=0 end
 if c.job then migrateDrive(d,c.job) end
 if b.rep500==nil then b.rep500=0 end
 return c,b
end
local function get(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business
 local c=b and type(b.service600)=="table" and b.service600
 if c and type(c.job)=="table" then migrateDrive(d,c.job);return c,b,c.job end
end
local function pay(b,n)
 if not b.economy then return 0 end
 local v=max(-b.cash,min(n,LIMIT-b.cash))
 b.cash=b.cash+v
 return v
end
local function money(b,v) return b.economy and fmt("%+d USD",v) or "Sandbox" end
local function journal(b,name,spec,tip)
 if type(b.journal)~="table" then return end
 table.insert(b.journal,1,{name=name:sub(1,120),spec=spec,tip=tip})
 if #b.journal>40 then table.remove(b.journal) end
end
local function remember(c,name,spec,tip)
 table.insert(c.log,1,{name=name:sub(1,120),spec=spec:sub(1,120),tip=tip:sub(1,240)})
 if #c.log>8 then table.remove(c.log) end
end
-- Reputation is the career500 ledger so levels and level-up letters stay shared.
local function award(d,b,n)
 if shadetree_career500 and shadetree_career500.award then shadetree_career500.award(d,n)
 else b.rep500=max(0,min(LIMIT,rep(b)+n)) end
end
local function drop(set,o)
 for i,v in ipairs(set) do if v==o then table.remove(set,i);return end end
end

-- Offers save only their ticket, customer and job template.
local function ticket(c)
 local n=c.next
 c.next=c.next%(LIMIT-1)+1
 return n
end
local function complaint(o)
 if o.tpl==13 and o.drive093=="outer" then return oldDrive[13].fault end
 return rotation.say("service",o.tpl,o.voice060,JOBS[o.tpl].fault)
end
function M.names060(d,names)
 local c=d.business and d.business.service600
 if not c then return end
 if c.job then names[CUSTOMERS[c.job.cust][1]]=true end
 for _,o in ipairs(c.offers) do names[CUSTOMERS[o.cust][1]]=true end
end
-- The same symptom can have different root causes. Do not show two
-- versions of the same complaint together or hint at the fix by wording.
local family={1,2,3,4,5,6,1,8,5,10,6,10,4,
 2,8,5,4,10, -- return visits for squeal, rear brakes, shock, cooling, misfire
 19,19,19,19,23,23,23,23,4,28}
local function minutes(d)
 return d.business.time600 and d.business.time600.minute or 4*1440+9*60
end
local function roll(d,c)
 local t=now()
 for i=#c.offers,1,-1 do
  local o=c.offers[i]
  if not JOBS[o.tpl].callback then
   o.minute093=o.minute093 or minutes(d)
   if minutes(d)-o.minute093>rng(c.seed*3,o.n)(120,300) then table.remove(c.offers,i) end
  end
 end
 local names,seen,parts={},{},{}
 local eng=shadetree_career500
 if eng and eng.names060 then eng.names060(d,names) end
 local axle,called=false,0
 local function reserve(o)
  local v=JOBS[o.tpl]
  names[CUSTOMERS[o.cust][1]]=true
  seen[family[o.tpl]]=true
  for _,id in ipairs(v.need) do parts[id]=true end
 end
 if c.job then reserve(c.job) end
 local function choose(o)
  local r=rng(c.seed,o.n)
  if not o.cust or names[CUSTOMERS[o.cust][1]] then
   local free,regular={},{}
   -- Skip everyone from the last board unless nobody else is free.
   for _,gap in ipairs({3+called,0}) do
    if #free==0 then
     for i,w in ipairs(CUSTOMERS) do if not names[w[1]] and rotation.met(c,i)>gap then
      free[#free+1]=i
      if c.customers[i]>0 then regular[#regular+1]=i end
     end end
    end
   end
   local choices=#regular>0 and r()<.45 and regular or free
   o.cust=choices[r(1,#choices)]
   rotation.meet(c,o.cust)
   called=called+1
  end
  local last,deferred=customers.last(c,o.cust)
  if deferred and not o.tpl and not seen[family[deferred]] then
   o.tpl=deferred
   o.voice060=rotation.next(c,"case"..deferred)
  end
  if not o.tpl or seen[family[o.tpl]] then
   local front=not axle and (o.tpl and JOBS[o.tpl].axle or #c.offers==2)
   local lo,hi=front and first370 or 1,front and 26 or 14
   local start,score=r(lo,hi),-1000
   for i=0,hi-lo do
    local tpl=lo+(start-lo+i)%(hi-lo+1)
    if tpl==14 then tpl=28 end -- 14..18 are saved callback numbers
    local value=rotation.age(c,"case"..tpl)+rotation.age(c,"group"..family[tpl])*2
    if last and family[last]==family[tpl] then value=value-110 end
    if seen[family[tpl]] then value=value-500 end
    for _,id in ipairs(JOBS[tpl].need) do if parts[id] then value=value-100 end end
    if value>score then o.tpl,score=tpl,value end
   end
   local voice=rotation.next(c,"case"..o.tpl)
   local groupVoice=rotation.next(c,"group"..family[o.tpl])
   -- Distinct complaints about a similar symptom can alternate for many
   -- boards. Their scripts need independent counters to reach every line.
   o.voice060=(o.tpl==7 or o.tpl==9 or o.tpl==1 or o.tpl==5) and voice or groupVoice
  end
  reserve(o)
  if JOBS[o.tpl].axle then axle=true end
 end
 -- Return visits stay with their original owner, even if the same name
 -- also appeared in an old, unaccepted engine listing.
 for _,o in ipairs(c.offers) do if JOBS[o.tpl].callback then reserve(o) end end
 for _,o in ipairs(c.offers) do if not JOBS[o.tpl].callback then choose(o) end end
 while #c.offers<3 do
  local o={n=ticket(c),t=t,minute093=minutes(d)}
  choose(o)
  c.offers[#c.offers+1]=o
 end
end

-- Physical work points. Inspection is free and always explains what it finds.
local function reading(c,j,id,bad)
 if id:match("^brake") and physical(j) then
  local w,m=running.values(j,id)
  if not w then w=bad and 90 or 14;m=w end
  return running.check141(j,id,w,m)
 end
 local r=rng(c.seed*5+j.n,INDEX[id])
 return bad and COMP[id].find(r) or COMP[id].ok(r)
end
function M.inspect(d,id)
 local c,_,j=get(d)
 if not j then return false,"Bay 2 is empty. Accept a service job on the laptop." end
 if j.live30 then return M.touch30(d,id,0) end
 local p=COMP[id]
 if not p then return false,"Nothing to inspect there" end
 local T=profile(j)
 local s=j.state[id] or {seen=true,step=0}
 s.seen=true
 j.state[id]=s
 if done(j,id) then return true,fmt("%s passed, new %s fitted. %s %s",p.label,p.part,reading(c,j,id,false),p.done) end
 if s.step>0 then return true,fmt("%s: %s, step %d of %d done. Next: %s.",p.label,p.bad,s.step,#p.steps,p.steps[s.step+1]) end
 if faulty(T,id) then return true,fmt("%s: %s. %s %s",p.label,p.bad,reading(c,j,id,true),p.why) end
 return true,fmt("%s: no fault. %s",p.label,reading(c,j,id,false))
end
local ready
local live={}
function M.repair(d,id)
 local c,b,j=get(d)
 if not j then return false,"Bay 2 is empty. Accept a service job on the laptop." end
 if j.live30 then return false,"Choose the repair at the customer car." end
 local p=COMP[id]
 if not p then return false,"Nothing to repair there" end
 local s=j.state[id]
 if not s or not s.seen then return false,"Inspect the "..p.label:lower().." first" end
 if not faulty(profile(j),id) then return false,p.label.." checks out. Nothing to replace." end
 local n=#p.steps
 if s.step>=n then return false,p.label.." is already repaired" end
 if s.step==0 then
  -- Historical tickets may already have a paid step. Do not charge for a
  -- new one. Upgrade only once every paid component is back together.
  for key,v in pairs(j.state) do
   if v.step>0 and v.step<#COMP[key].steps then return false,"Finish the prepaid work on "..COMP[key].label end
  end
  j.live30=true
  return true,"Work at the component. Use the laptop for parts."
 end
 s.step=s.step+1
 if s.step<n then return true,fmt("%s %d/%d: %s. Next: %s.",p.label,s.step,n,p.steps[s.step],p.steps[s.step+1]) end
 return true,fmt("%s repaired: %s. %s %s",p.label,p.steps[n],p.done,
  ready(j) and "Complaint fixed. Check any other points, then hand back on the laptop." or "The complaint isn't solved yet. Keep checking.")
end

local function approved(j)
 -- Pre-0.93 work orders already included blanket permission.
 return j.budget093==nil or j.approved093==true
end
local function assembled(j)
 local ok,why=whole(j)
 if not ok then return false,why end
 for _,id in ipairs(liveOrder) do
  -- "dampFL" and "shockFL" describe the same physical damper.
  local alias=testId(id)=="damp" and "shock"..id:sub(-2)
  if not faulty(profile(j),alias or id) and condition(j,id)==false then
   return false,COMP[id].left or "A new symptom has appeared"
  end
 end
 if j.task then return false,"Finish the "..COMP[j.task].label:lower().." before road testing" end
 for id,s in pairs(j.state) do
  local p=COMP[id]
  if s.step>0 and s.step<#p.steps then return false,"Finish the "..p.label:lower().." before the customer drives it" end
 end
 for _,id in ipairs(profile(j).need) do if not done(j,id) then return false,COMP[id].left end end
 local extra=profile(j).hidden
 if j.approved093 and not done(j,extra) then return false,"Approved work pending   /   "..COMP[extra].label end
 return true
end
-- Repair work invalidates every result. Recheck both sides in either
-- order and pressure-test cooling repairs before a running check.
local function bounce(id) return id:match("^shock") or id:match("^damp") end
local function testFor(id)
 if testId(id) or id:match("^brake") or bounce(id) then return id end
 if id=="radiator" then return "radiator" end
end
local function checkCorner(j,target)
 local T=profile(j)
 local point,idle
 local function add(id)
  local id2=testFor(id)
  if not id2 or id2=="radiator" then idle=true end
  if id2 and (not target or target==id2) and not (j.checks093 and j.checks093[id2]) then point=point or id2 end
 end
 for _,id in ipairs(T.need) do add(id) end
 if T.hidden and done(j,T.hidden) then add(T.hidden) end
 return point,idle
end
local function cannotCrank(j)
 for _,id in ipairs({"battery","ground"}) do
  if (faulty(profile(j),id) or condition(j,id)==false) and not done(j,id) then return true end
 end
end
-- The customer's car is a stock one underneath. Its own key and engine have to
-- follow the parts in its bay, or a car with no ground cable drives away.
local keyLua=[[local e=powertrain.getDevice("mainEngine")
if e and e.activateStarter then
 local mode,miss,lean="%s",%.3f,%d
 if not e.start119 then
  e.start119=e.activateStarter
  e.activateStarter=function(d,...)
   if d.mode119=="click" then obj:queueGameEngineLua("if shadetree_service600 then shadetree_service600.click119() end") end
   if d.mode119=="click" or d.mode119=="dead" then return end
   return d.start119(d,...)
  end
 end
 -- Remove only our previous changes. A brake or cooling refresh must
 -- never repair a damaged motor or revive one that ran out of fuel.
 local old=e.bay119 or {}
 local state={}
 local function apply(k,stock,change)
  local v=e[k] or stock
  if old[k] and old[k].applied==v then v=old[k].base end
  local n=change(v)
  if n~=v then state[k]={base=v,applied=n} end
  e[k]=n
 end
 local stop=mode=="dead" or mode=="click"
 e.mode119=mode
 if old.stopped and e.isDisabled and not e.isBroken and e.hasFuel~=false then
  if stop then state.stopped=old.stopped
  else e:enable();e.outputTorqueState=old.stopped end
 end
 if not e.isDisabled and not e.isBroken then
  apply("outputTorqueState",1,function(v) return v*(mode=="crank" and .0001 or lean==1 and .82 or 1) end)
  if stop then state.stopped=e.outputTorqueState;e:disable() end
 end
 apply("fastIgnitionErrorChance",0,function(v) return math.max(v,miss) end)
 apply("slowIgnitionErrorChance",0,function(v) return math.max(v,lean==1 and .25 or 0) end)
 e.bay119=state
 if mode=="dead" and electrics.values.ignitionLevel>0 then electrics.setIgnitionLevel(0);electrics.setLightsState(0) end
end]]
function M.click119()
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("relay",.4,1) end
end
function M.dead119(S,car,dt)
 if not car or not S.job then return end
 local _,_,j=get(S.data)
 if not j or j.n~=S.job.ticket or not j.live30 then return end
 local mode,miss,lean=engine.key119(j,function(id) return faulty(profile(j),id) end)
 if mode~="dead" and mode~="click" and cannotCrank(j) then mode="click" end
 local bad=function(id) return faulty(profile(j),id) and not done(j,id) end
 local heat=engine.heat120 and engine.heat120(j,bad) or 0
 local b=running and running.road120 and running.road120(j,bad) or {1,1,1,1}
 local road=fmt("%d,%.3f,%.3f,%.3f,%.3f",heat,b[1],b[2],b[3],b[4])
 local healthy=mode=="run" and miss==0 and lean==0 and road=="0,1.000,1.000,1.000,1.000"
 local k=car:getID()..":"..mode..":"..miss..":"..lean..":"..road
 S.deadTime119=(S.deadTime119 or 0)+(dt or 0)
 -- Say it again now and then: a vehicle reset revives the engine.
 if S.dead119~=k and (S.dead119 or not healthy) or not healthy and S.deadTime119>1 then
  S.dead119,S.deadTime119=k,0
  car:queueLuaCommand(fmt(keyLua,mode,miss,lean).."\nif not stgCustomer120 then extensions.load('stgCustomer120') end if stgCustomer120 then stgCustomer120.set("..road..") end")
 end
end
function ready(j)
 local ok,why=assembled(j)
 if not ok then return false,why end
 if j.live30 and not j.proof then
  local id=checkCorner(j)
  if id then return false,"E   Retest "..COMP[id].label:lower() end
  return false,"E at the driver's window to verify the repair"
 end
 return true
end
-- A supported customer cannot leave with the floor jack or stands.
-- Only this ticket's supports count. Carrying a jack or using one under
-- the project must never block a customer from leaving.
local function onRig(d)
 local jack=shadetree_chassis and shadetree_chassis.jack350
 return jack and jack.customerBusy and jack.customerBusy({data=d})
end
local lowerMessage="Lower the Bay 2 car and move any stands clear."
function M.current(d)
 local c,b,j=get(d)
 if not j or not M.valid(d) then return nil end
 local T,w=profile(j),CUSTOMERS[j.cust]
 local r={name=w[1],vehicle=w[2],fault=complaint(j),aside=w[3],hint=T.hint,quote=j.quote,tip=j.tip,extra=j.extra,paid=j.paid,
  spent=j.spent,faults={},checked={}}
 -- Derived, never saved: a returning owner's car looks the same next visit.
 r.look142=shadetree_finish and shadetree_finish.customer142(w[1],c.seed) or nil
 for _,id in ipairs(j.live30 and liveOrder or ORDER) do
  local s=j.state[id]
  if faulty(T,id) then
   local p,step=COMP[id],s and s.step or 0
   -- Only old prepaid operations use the procedural display.
   r.faults[#r.faults+1]={id=id,label=p.label,fault=p.bad,hidden=T.hidden==id,seen=s~=nil and s.seen,clip=s and s.clip,
    step=step,steps=#p.steps,done=done(j,id),next=p.steps[step+1],part=p.part,price=0}
  end
  if s and s.seen then r.checked[#r.checked+1]=id end
 end
 customers.decorate(c,j,r)
 r.ready=(ready(j))
 r.onRig=onRig(d)
 if j.live30 then live.decorate(r,c,b,j) end
 return r
end

-- Bay 2 tickets issued since 0.30. Keep the act of measuring separate from
-- the decision to order. The record holds one work-in-progress at a time.
-- Step records still describe installed/removed/refitted for the renderer.
local procedures={
 battery={{"bayMinus",0,"Lift black (-)"},{"bayPlus",0,"Lift red (+)"},{"battery",0,"Exchange the battery"},
          {"bayPlus",0,"Fit red (+)"},{"bayMinus",0,"Fit black (-)"}},
 ground={{"bayMinus",0,"Disconnect black (-)"},{"battery",0,"Clean post and replace strap"},{"bayMinus",0,"Clamp black (-)"}},
 belt={{"bayAlt",-1,"Loosen alternator pivot","1/2"},{"belt",0,"Route new belt"},{"bayAlt",1,"Tension at alternator","1/2"}},
 carb={{"carb",0,"Lift air cleaner"},{"bayUnion",-1,"Undo fuel line","5/8"},{"carb",0,"Check flow at carburetor top"},
       {"bayUnion",1,"Attach fuel line","5/8"},{"carb",0,"Seat air cleaner"}},
 plugs={{"plugs",0,"Lift plug boots"},{"plugs",-1,"Unseat plugs","5/8 spark"},{"plugs",0,"Fit gapped plug set"},
        {"plugs",1,"Tighten plug set","5/8 spark"},{"plugs",0,"Reconnect boots"}},
 radiator={{"bayHose",-1,"Drain and release hose clamps","flat"},{"radiator",0,"Exchange radiator"},
           {"bayHose",1,"Clamp hoses and refill","flat"}}
}
local instruments={battery="Cranking meter",ground="Ground drop",belt="Outer drive",pumpBelt="Inner drive",carb="Intake vacuum",
 plugs="Plug reader",radiator="Cooling pressure"}
for _,k in ipairs({"FL","FR","RL","RR"}) do
 local b,s="brake"..k,"shock"..k
 procedures[b]={{b,-1,"Release wheel at hub","3/4"},{b,0,"Fit pads and rotor"},{b,1,"Refit and tighten wheel","3/4"}}
 procedures[s]={{s,-1,"Undo upper mount","9/16"},{b,0,"Fit shock from wheel well"},{s,1,"Tighten upper mount","9/16"}}
 instruments[b]="Brake check"
 instruments[s]="Bounce test"
end
for _,side in ipairs({"FL","FR"}) do
 local wheel,tire,arch="roll"..side,"play"..side,"damp"..side
 local loosen={wheel,-1,"Release wheel nuts","3/4"}
 local tighten={wheel,1,"Tighten wheel nuts","3/4"}
 local off={tire,-1,"Release caliper bracket","11/16"}
 local on={tire,1,"Tighten bracket","11/16"}
 procedures[wheel]={loosen,off,{tire,0,"Fit clean slides and boots"},on,tighten}
 procedures[tire]={loosen,off,{wheel,-1,"Undo hub nut","3/4"},{wheel,0,"Fit hub and bearing"},
  {wheel,1,"Tighten hub nut","3/4"},on,tighten}
 procedures[arch]={loosen,{arch,-1,"Undo upper mount","9/16"},{tire,-1,"Undo lower mount","9/16"},
  {arch,0,"Seat new damper"},{tire,1,"Tighten lower mount","9/16"},{arch,1,"Tighten upper mount","9/16"},tighten}
 instruments[wheel]="Spin";instruments[tire]="Rock tire";instruments[arch]="Check damping"
end
local function workPlan(j,id)
 return j.brake080 and brake080.plan(id) or procedures[id]
end
local function instruction(op,key)
 local dir=op[2]
 local tool=op[4]=="flat" and "screwdriver" or op[4]
 local cue=(dir==0 and (key or "E") or dir<0 and "Scroll down" or "Scroll up")
 return cue.."   "..op[3]..(tool and "   /   "..tool or "")
end
local function measure(j,id,before)
 local T=profile(j)
 local function wear(k)
  local part=k..id:sub(-2)
  local w=not before and running.values(j,part)
  if w then return w end
  if faulty(T,part) then return (before or not done(j,part)) and 90 or 0 end
  return 14
 end
 return D.sample(testId(id),{bearing=wear("play"),drag=wear("roll"),damper=wear("damp"),pad=wear("brake")})
end
local function report(c,j,id)
 -- Never rewrite the notebook when a wrench turns. Only a new test can
 -- replace the original reading, even when a bearing also affected spin.
 if testId(id) then return measure(j,id,not j.state[id].after370).text end
 local bad=(faulty(profile(j),id) or condition(j,id)==false) and not done(j,id)
 if id=="battery" then
  local rest,crank=instruments092.battery(bad,false)
  return fmt("%.2f V at rest, %.1f V cranking. Target over 10 V.",rest,crank)
 end
 if id=="ground" then
  local _,_,_,drop=instruments092.battery(false,bad)
  return fmt("%.1f V lost on the black cable. Target under 0.3 V.",drop)
 end
 if id=="carb" then return bad and "Idle swings 11–14 inHg. Hesitation under load." or "Steady 18 inHg." end
 if id=="pumpBelt" then return bad and COMP.pumpBelt.find() or COMP.pumpBelt.ok() end
 if id=="belt" then return bad and "Cracks across the outer V. Both edges look polished." or COMP.belt.ok() end
 if id=="radiator" then return bad and "Pressure falls from 12 psi. Wet tank seam." or "Holds 12 psi. Seams dry." end
 if id=="plugs" then return bad and "Sooty tips. Gap .051 in. Spec .035 in." or "Tan tips. Gap .035 in. Spec .035 in." end
 return reading(c,j,id,bad)
end
local function keyFor(id) return id=="ground" and "bayMinus" or id end
local function idFor(k) return k=="bayMinus" and "ground" or k=="bayPlus" and "battery" or k end
local function nextClue(j)
 local T=profile(j)
 -- A physical repair can prove the fault without a prior scripted reading.
 -- Never swallow the driver's-window start once the assembly is complete.
 if otherCause[j.tpl] and (not next(j.state) or T.axle) and not assembled(j) then return complaint(j) end
 for _,id in ipairs(T.need) do if not done(j,id) then return COMP[id].left end end
end
local function direction(T)
 if T.axle then return "bayStart",advice370 end
 if T.need[1]=="battery" or T.need[1]=="ground" then return "battery","Compare the battery case and the black terminal. Check cranking volts and cable loss." end
 if T.need[1]=="carb" or T.need[1]=="plugs" then return "carb","Compare intake vacuum on the cleaner and plug readings by the left header." end
 if T.need[1]=="radiator" or T.need[1]=="pumpBelt" then return "radiator","Compare pressure at the radiator with the inner drive behind the fan." end
 if T.need[1]=="belt" then return "belt","Compare both pulleys and voltage at the posts with the headlights off and on." end
 if T.need[1]:sub(1,5)=="brake" then return T.need[1],"Compare both tires, then expose the brakes. The red tray has a lining gauge." end
 if T.need[1]:sub(1,5)=="shock" then return T.need[1],"E on the arch above each wheel. Compare the rebound on both sides." end
 return T.need[1],T.hint
end
function live.decorate(r,c,b,j)
 r.live30,r.task,r.phase,r.report,r.proof,r.last=true,j.task,j.phase,{},j.proof,j.last
 r.ticket,r.rpm30,r.accurate=j.n,j.rpm30,j.paid and b.economy and not j.miss
 r.axle370=profile(j).axle
 r.physical090=physical(j)
 if r.physical090 then
  r.engine090=engine.view(j,function(k) return faulty(profile(j),k) end)
  r.running090=j.running090
  local closed,reason=whole(j)
  if not closed then r.open090=reason end
 end
 r.brake080=j.brake080
 r.lugs080=j.lugs080
 r.carb080=j.carb080
 r.op=j.task and workPlan(j,j.task)[j.phase]
 r.test=assembled(j)
 r.recheck=r.test and not j.proof and checkCorner(j)
 r.first,r.advice=direction(profile(j))
 if r.physical090 and r.first=="carb" then r.first="bayCleaner" end
 for _,id in ipairs(r.checked) do
  r.report[id]={text=j.state[id].read093 or report(c,j,id),paid=j.paid and b.economy and COMP[id].parts or 0,done=done(j,id)}

 end
 local extra=profile(j).hidden
 r.request093=extra and j.budget093 and j.approved093==nil and j.state[extra] and not done(j,extra) or false
 if j.task then
  r.where=COMP[j.task].label
 elseif j.proof then
  local extra=profile(j).hidden
  if extra and not done(j,extra) then r.secondary=COMP[extra].left end
 end
end
local function location(k)
 return ({bayStart="Driver window",bayMinus="Black terminal",bayPlus="Red terminal",bayHose="Upper radiator hose",
          bayAlt="Alternator",bayUnion="Fuel union",battery="Battery case"})[k] or (COMP[k] and COMP[k].label) or k
end
local function location370(id,phase,k)
 if not testId(id) or not testId(k) or phase==1 then return location(k) end
 local zone=({play=id:match("^damp") and "Lower eye" or "Caliper",roll="Hub",damp="Upper eye"})[testId(k)]
 return k:sub(-2).." "..zone
end
function live.guide(job,title,targets)
 local card={title=title,objective=job.fault,tip=job.advice}
 local point=targets[job.first]
 if job.task then
  card.objective=job.where.."   /   "..location(job.op[1])
  if job.axle370 then card.objective=location370(job.task,job.phase,job.op[1]).."   /   "..COMP[job.task].part end
  card.tip=instruction(job.op)
  if job.carb080 then
   card.objective="Fuel flow check"
   card.tip="Inspect the fuel bowl. Clean at the parts washer. Refit and aim at the top to check flow."
  end
  point=targets[job.op[1]]
 elseif job.ready then
  card.objective=job.secondary and "Main repair passed. Another symptom remains." or "Tests passed. Return to the laptop."
  card.tip=(job.secondary and job.secondary.." " or "").."Work   /   Hand back"
  if job.approved093==false then
   card.objective="Authorized work passed. Extra work declined."
   card.tip="Leave the deferred repair for next time. Hand back on the laptop."
  elseif job.request093 then card.tip="Call "..job.name.." from Work on the laptop before doing extra work." end
  point=nil
 elseif job.recheck then
  card.objective="Verify "..location(job.recheck):lower().."."
  card.tip=job.recheck:match("^brake") and "E at the tire to check brake bite after reassembly." or "E at the wheel arch to check rebound."
  if job.recheck=="radiator" then
   card.tip="E at the radiator to check pressure before starting."
  elseif job.axle370 then
   card.objective="Check the new "..COMP[job.recheck].part.."."
   card.tip="E   "..instruments[job.recheck].." at "..location(job.recheck).." and compare."
  end
  point=targets[job.recheck]
 elseif job.test then
  card.objective="Verify at the driver's window."
  card.tip="E   Start the V8 and check idle before hand-back."
  point=targets.bayStart
 elseif job.carb080 then
  card.tip="Inspect the bowl and jets. Use the washer or bring replacement parts. Recheck fuel flow."
  point=targets.carb
 elseif job.open090 then
  card.tip=job.open090.."   /   Use parts on hand or order from the laptop."
  point=nil
 elseif job.last and job.report[job.last] and not job.report[job.last].done then
  card.objective=location(keyFor(job.last)).."   /   "..job.report[job.last].text
  card.tip=job.axle370 and "Compare the other side with the same test." or "Compare a second reading or inspect the part."
  if job.request093 then card.tip="Call "..job.name.." from Work on the laptop before doing extra work."
  elseif job.approved093==false then card.tip="Extra work declined. Finish the original repair only." end
  point=nil
 elseif job.last then
  card.tip=job.request093 and "Call "..job.name.." from Work on the laptop." or "E at the driver's window to reproduce the complaint."
  point=targets.bayStart
 end
 return card,point
end
-- Customer hardware on the same panel as every other bolt.
function M.panel119(job,k,S)
 local tools=shadetree_tools1000
 if not (job and job.live30 and job.physical090 and tools and tools.feedback111) or S.inspect105 or S.bayTest30 then return end
 local kind,id,n,key,more
 if engine.handles(k) then kind,id,n,key,more=engine.bolt119(job,k)
 elseif running.handles(k) then kind,id,n,key,more=running.bolt119(job,k,S) end
 local spec=kind and tools.spec(kind,id)
 if not spec then return end
 local name=running.handles(k) and running.caption142(S.hitRunning090)
 return tools.panel194(S,kind,id,n,{name=name,key=key,tip=more})
end
function M.prompt30(job,k,S)
 local name=job.name.."   /   "..location370(job.task,job.phase,k)
 if k=="bayStart" and S and S.bayTest30 and S.bayTest30.diagnose then return name,"K   Stop engine" end
 if job.ready and job.onRig then return name,lowerMessage end
 if job.ready and job.request093 and k=="bayStart" then return name,"Work verified   /   Laptop > Work > Request approval" end
 if job.axle370 and job.ready then return name,"Passed   /   Laptop > Work > Hand back" end
 if job.task then
  if job.op[1]==k then return name,instruction(job.op,"K") end
  return name,"Next   /   "..location370(job.task,job.phase,job.op[1]).."   /   "..instruction(job.op,"K")
 end
 if k=="bayStart" then
  if job.ready then return name,"Passed   /   Laptop > Work > Hand back" end
  if job.recheck then return name,"K   Retest at the "..location(job.recheck):lower() end
  return name,job.test and "K   Verify repairs" or "K   Reproduce complaint"
 end
 if job.physical090 then
  if engine.handles(k) then return job.name.."   /   "..engine.label(k),engine.prompt(job,k,S) end
  if running.handles(k) then
   local prompt,label=running.prompt(job,k,S)
   if prompt then return label and job.name.."   /   "..label or name,prompt end
   if k:match("^brake") then return name,running.testHint141(job,k) end
  end
 end
 local id=idFor(k)
 local h=job.report[id]
 if job.recheck==id and not job.ready then return name,"K   Verify   /   "..instruments[id] end
 if not h then return name,"K   "..instruments[id] end
 if h.done and job.test then return name,job.ready and "Passed   /   Laptop > Hand back" or job.recheck and "Verify "..location(job.recheck):lower() or "Verify at driver window" end
 return name,"K   Retest   /   "..instruments[id]
end
local function work(d,j,k,delta,tool,S)
 local id=j.task
 local procedure=workPlan(j,id)
 local op=procedure[j.phase]
 if op[1]~=k then return false,"Next   /   "..location370(id,j.phase,op[1]).."   /   "..instruction(op) end
 if op[2]~=delta then return false,instruction(op) end
 if op[4] and (not tool or tool.size~=op[4]
    or (delta<0 and tool.tool=="torque")) then return false,"Tab   /   "..instruction(op) end
 if j.brake080 then
  local ok,msg,remaining=brake080.action(S,j,op)
  if not ok or remaining then return ok,msg end
 end
 if id=="carb" and (j.phase==2 or j.phase==3) then
  local carb=shadetree_metering900 and shadetree_metering900.rebuild065
  if carb and S and S.rear1000 and S.loft130 and not j.carb080 then
   j.carb080=carb.customer(j.n)
   if j.phase==3 then return true,"Compare the fuel bowl and ports. Check flow after refitting." end
  elseif j.phase==3 and j.carb080 then
   if not carb then return false,"Reopen Bay 2" end
   local ok,msg=carb.checkCustomer(j.carb080)
   if not ok then return false,msg end
   j.carb080=nil
  end
 end
 local s=j.state[id]
 if j.phase==#procedure then
  s.step=3
  j.task,j.phase,j.brake080=nil,nil,nil
  local verify=assembled(j) and checkCorner(j)
  if testId(id) then return true,COMP[id].part.." fitted. E to retest at "..location(id) end
  return true,COMP[id].label.." fitted. "..(verify and "E to verify "..COMP[verify].label:lower() or "E at the driver's window to test.")
 end
 s.step=j.phase*2>=#procedure and 2 or 1
 j.phase=j.phase+1
 local nextStep=procedure[j.phase]
 return true,location370(id,j.phase,nextStep[1]).."   /   "..instruction(nextStep)
end
local function recordTest(d,c,j,id)
 local p=COMP[id]
 local T=profile(j)
 if not p or (testId(id)~=nil)~=(T.axle==true) then return false,"Aim at a test point" end
 local s=j.state[id]
 local ok,msg=engine.canTest(j,id)
 if not ok then return false,msg end
 if id=="carb" then
  if cannotCrank(j) then return false,"No idle vacuum. Starter won't turn." end
  local ok=engine.closed(j)
  if not ok then return false,"Finish reassembly before testing idle vacuum" end
 end
 if bounce(id) and onRig(d) then return false,"Put the weight on the wheels to test rebound." end
 local complete=assembled(j)
 -- Nothing was seen or felt, so nothing goes on the ticket.
 local blind=physical(j) and id:match("^brake") and report(c,j,id)
 if blind and running.blind152(blind) then return true,p.label.."   /   "..blind end
 s=s or {step=0,seen=true}
 j.state[id],j.last=s,id
 -- A legacy prepaid repair can finish without setting prior093. Keep the
 -- actual reading from before the first retest, never a synthetic result.
 local firstRetest=T.axle and complete and not s.after370
 if T.axle and complete then s.after370=true end
 -- Store what was actually measured, including a partial repair. The
 -- original complaint is only a fallback for old tickets without readings.
 local sample=T.axle and measure(j,id)
 if sample and s.read093 and (s.prior093 or firstRetest) then s.before130=s.read093 end
 s.read093,s.prior093=sample and sample.text or report(c,j,id),nil
 local call=T.hidden==id and j.budget093 and j.approved093==nil and not done(j,id)
 local followup=call and "   /   Work > Call "..CUSTOMERS[j.cust][1] or ""
 if not j.proof and complete and checkCorner(j,id) then
  j.checks093=j.checks093 or {}
  j.checks093[id]=true
  local nextPoint,idle=checkCorner(j)
  local nextStep
  if nextPoint then nextStep="Verify "..COMP[nextPoint].label:lower()
  elseif idle then nextStep="E at the driver's window for a running check"
  else j.proof=true; nextStep=onRig(d) and lowerMessage or "Laptop > Work > Hand back" end
  return true,s.read093.."   /   "..nextStep,sample or nil
 end
 if physical(j) and id:match("^brake") then
  if shadetree_systems and shadetree_systems.sound and s.read093:find("scrape") then shadetree_systems.sound("squeal",.12,.64) end
  return true,p.label.."   /   "..s.read093..followup
 end
 return true,instruments[id].."   /   "..s.read093..followup,sample or nil
end
-- A handheld test leaves the same reading and proof as a walk-up
-- check. Never synthesize an E press at an unbolted component.
function M.note093(S,id)
 if not (S and S.data and S.job and S.diagnosis) then return false end
 local c,_,j=get(S.data)
 local tool=S.diagnosis
 if not j or not physical(j) or j.n~=S.job.ticket or tool.customer092~=j.n or tool.engine092~=S.data
  or tool.serial092~=S.data.serial then return false end
 if id=="radiator" then
  if tool.tool~="coolGauge" or (tool.bayPeak092 or 0)<11.5 then return false end
 elseif id=="battery" or id=="ground" then
  if tool.tool~="meter" then return false end
  local a,b=tool.red092,tool.black092
  local lead=id=="battery" and "bayPlus" or "bayEarth"
  if not (a==lead and b=="bayMinus" or b==lead and a=="bayMinus") then return false end
 else return false end
 local old=j.state[id]
 if old and old.read093 and not old.prior093 then return true end
 local ok,msg=recordTest(S.data,c,j,id)
 if ok then S.job=M.current(S.data) end
 return ok,msg
end
function M.touch30(d,k,delta,tool,S)
 local c,b,j=get(d)
 if not j or not j.live30 then return false,"No current ticket" end
 if j.task then return work(d,j,k,delta,tool,S) end
 local function fault(id) return faulty(profile(j),id) end
 if S and (S.data~=d or not S.job or S.job.ticket~=j.n) then return false,"Check the current ticket" end
 if k~="bayStart" then
  local isEngine=engine.handles(k)
  local op=isEngine and engine or running
  if op.handles(k) then
   local ok,msg=op.action(d,S,j,k,delta,tool,fault)
   if ok~=nil then
    if ok then changed(j) end
    return ok,msg
   end
   if isEngine then k=engine.test(k) end
  end
 end
 if k=="bayStart" then
  if delta~=0 then return false,"E   Verify at the driver's window" end
  if j.proof then return true,"Test passed. Laptop > Work > Hand back" end
  local together,open=whole(j)
  if not together then
   -- The key answers the way a real one does. Finding the reason is the job.
   local mode=engine.key119(j,fault)
   if mode=="dead" then return true,"Nothing at the key. No lights." end
   if mode=="click" then return true,"One click. Starter won't turn.","stall" end
   if mode=="crank" then return true,"Cranking. Listen for it to catch.","start" end
   -- A loose connection can still let the engine run. Listen to it
   -- without treating an incomplete assembly as a successful retest.
   if physical(j) and running.closed(j) then return true,"Idle test   /   Listen at the car","diagnose" end
   return false,open
  end
  local left=nextClue(j)
  if left then
   j.last=nil
   if cannotCrank(j) then return true,"One click. Starter won't turn.","stall" end
   local _,idle=checkCorner(j)
   return true,left,idle and "diagnose" or nil
  end
  local complete,why=assembled(j)
  if not complete then return false,why end
  local verify=checkCorner(j)
  if verify then return false,"E to verify at the "..COMP[verify].label:lower() end
  return true,"Cranking. Waiting for idle after the starter releases.","start"
 end
 if delta==0 then return recordTest(d,c,j,idFor(k)) end
 return false,"Aim at the hardware to turn it. Order replacement parts on the laptop."
end
function M.verify30(d,ticket,rpm)
 local c,_,j=get(d)
 if not j or not j.live30 or j.n~=ticket or j.proof or checkCorner(j) or not assembled(j) then return false,"Check this ticket again" end
 if not int(rpm,451,15000) then return false,"The V8 did not catch" end
 local T=profile(j)
 local function check(id) return faulty(T,id) and done(j,id) end
 local outer,inner=check("belt"),check("pumpBelt")
 local findings
 if outer or inner then
  local view={engine090=engine.view(j,function(k) return faulty(T,k) end),verifyBelt=outer,verifyPump=inner}
  local ok,msg=engine.proof091(view,rpm)
  if not ok then return false,msg end
  findings=msg
 end
 j.proof,j.rpm30=true,rpm
 -- A successful running check also supplies a current vacuum reading.
 if j.state.carb then j.state.carb.read093,j.state.carb.prior093=report(c,j,"carb"),nil end
 local extra=profile(j).hidden
 local result="Running at "..rpm.." RPM. "..(findings and findings.." " or "")
 if extra and not done(j,extra) then return true,result..COMP[extra].left end
 return true,result.."Laptop > Work > Hand back"
end

-- The two cable operations straddle the existing paid repair steps. Old
-- tickets at step 1 already have both leads off. Step 2 starts disconnected.
function M.batteryAction(r)
 if r.step==0 then return "bayMinus","Disconnect black (-)" end
 if r.step==1 then
  if r.clip then return "bayPlus","Disconnect red (+)" end
  return "battery","Exchange battery on tray"
 end
 if r.clip then return "bayMinus","Attach black (-) and test" end
 return "bayPlus","Attach red (+)"
end
function M.batteryUse(d,r,key)
 local want,label=M.batteryAction(r)
 if key~=want then return false,label.." first" end
 local _,_,j=get(d)
 local s=j and j.state.battery
 if not s or not s.seen or s.step~=r.step or s.clip~=r.clip or s.step>=3 then return false,"Inspect the battery again" end
 if s.step==1 and s.clip then s.clip=nil;return true,"Both leads clear. E on the battery case to exchange it." end
 if s.step==2 and not s.clip then s.clip=true;return true,"Red connected. Attach the black ground lead." end
 local ok,msg=M.repair(d,"battery")
 if not ok then return false,msg end
 s.clip=s.step==1 or nil
 if s.step==1 then return true,"Ground off. Disconnect the red positive lead." end
 if s.step==2 then return true,"New battery seated. Attach the red positive lead." end
 return true,msg
end

-- Only the Apprentice card points at the next check. Do not disclose
-- secondary faults until discovered, or show the player's own build here.
function M.guide(job,targets,eye,S,forward)
 local center=targets and (targets.carb or targets.bayCleaner or targets.bayStart)
 if not center then return end
 local v=center-eye
 local distance=v:length()
 if distance>5.4 then return end
 if S and S.mount and distance>2.8 and (S.mount-eye):length()<2.1 then return end
 local title="Bay 2   /   "..job.name
 if S and S.bayTest30 and S.bayTest30.ticket==job.ticket and S.bayTest30.diagnose then
  return {title=title,objective="Compare idle with the headlights on and off.",
    tip="The lights cycle during this test. E at the driver's window stops the engine."}
 end
 if job.ready and job.onRig then return {title=title,objective="Repair verified.",tip=lowerMessage} end
 if job.live30 then return live.guide(job,title,targets) end
 local nextPart
 for _,r in ipairs(job.faults) do
  if not r.done and r.seen then
   local key,label=r.id,r.next
   if key=="battery" then key,label=M.batteryAction(r) end
   local cost=r.price>0 and fmt("   /   $%d",r.price) or ""
   return {title=title,objective=r.label.."   /   "..r.fault,tip="E   "..label..cost},targets[key]
  elseif not r.done and not r.hidden and not nextPart then nextPart=r end
 end
 if job.ready then
  return {title=title,objective="Repair complete. Return to the laptop.",tip="Work   /   "..job.name.."   /   Hand back"}
 end
 local tip=job.hint
 if nextPart and nextPart.id=="battery" then tip="Front passenger corner beside the radiator. E on the battery case to test voltage."
 elseif nextPart then tip="E   Inspect "..nextPart.label:lower()..". "..tip end
 return {title=title,objective=job.fault,tip=tip},nextPart and targets[nextPart.id]
end

local function accept(d,c,b,o)
 if c.job then return false,"Bay 2 is taken. Hand back the car first." end
 if shadetree_workshop and shadetree_workshop.bayBlocked119 and shadetree_workshop.bayBlocked119() then return false,"Something is parked in Bay 2. Move it first." end
 local T,w=JOBS[o.tpl],CUSTOMERS[o.cust]
 local q,x=estimate(T,RATE[level(b)+1])
 c.job={n=o.n,cust=o.cust,tpl=o.tpl,voice060=o.voice060,t=now(),quote=q,extra=x,tip=tipOf(q,c.customers[o.cust]),paid=b.economy==true,spent=0,state={},live30=true}
 c.job.rate30=RATE[level(b)+1]
 c.job.drive093="split"
 customers.start(c,c.job,T)
 if T.callback then
  c.job.tip=0
  if o.price093 then c.job.quote=math.min(c.job.quote,o.price093) end
 end
 drop(c.offers,o)
 journal(b,"Service   /   "..w[1],stamp().."    /    Bay 2",
  w[2].." in bay 2. "..(c.job.paid and "Payment on hand-back." or "Sandbox work order, no charge."))
 return true,fmt("%s's %s is in bay 2. \"%s\" Walk over to the car marked BAY 2 and check it by hand.",w[1],w[2],complaint(o))
end
local function bonuses(d,b,j,T)
 local lift=j.paid and not T.callback and b.economy and b.car500 and b.car500.postLift and shadetree_speedshop340
  and shadetree_speedshop340.liftBonus(d,j,T.need) or 0
 local accuracy=j.live30 and j.paid and b.economy and not j.miss and not T.callback and 15 or 0
 return lift+accuracy,lift,accuracy
end
-- A single revolving shop advance. The same limit applies to indistinguishable
-- complaints and survives cancellation. Never mint credit by rolling customers.
local advanceLimit=250
local function advance(c,b,j)
 if not b.economy or not j.paid then return 0 end
 return max(0,advanceLimit-(c.advance090 or 0)-b.cash)
end
-- Charge only for what the customer received. The quote is a ceiling.
-- Keep book labor. A tune-up with one replacement plug isn't eight sales.
local function partsCredit(j,id)
 if not physical(j) or not done(j,id) then return 0 end
 local f=running.handles(id) and running.allowance(j,id,COMP[id].parts) or engine.allowance(j,id,COMP[id].parts)
 return math.floor(COMP[id].parts*1.3*(1-(f or 1))+.5)
end
local function assessment(c,b,j,T)
 -- Collect the diagnostic portion early if stuck. Require evidence of
 -- two tests, regardless of which parts were suspect. A cancelled ticket consumes
 -- this privilege until a completed repair restores the shop's credit.
 if not (j.live30 and j.paid and b.economy and b.cash<25 and not T.callback
  and not j.assessment093 and not c.drawn093 and advance(c,b,j)==0) then return end
 local count=0
 for _,s in pairs(j.state) do if s.seen then count=count+1 end end
 return count>=2 and min(j.quote,round5(.5*(j.rate30 or 45))) or 0
end
local function settlement(c,j,T,bonus,b)
 local billExtra=T.hidden and approved(j) and done(j,T.hidden)
 local gross=j.quote+(billExtra and j.extra or 0)+j.tip+bonus
 local credit=0
 for _,id in ipairs(T.need) do credit=credit+partsCredit(j,id) end
 if billExtra then credit=credit+partsCredit(j,T.hidden) end
 gross=max(0,gross-credit-(j.assessment093 or 0))
 -- Leave parts money on a cash-poor invoice. Advances never renew
 -- when a customer cancels, and the balance follows the shop.
 local recovery=min(c.advance090 or 0,max(0,gross-max(0,50-b.cash)))
 return gross-recovery,recovery,credit
end
-- Use the same capped allowance as billing. Existing stock, damaged
-- takeoffs and reused customer parts can make actual margin different.
local function receipt140(j,T,total)
 local parts=0
 local function line(id)
  local price=COMP[id].parts
  parts=parts+max(0,price-partsCredit(j,id)/1.3)
 end
 for _,id in ipairs(T.need) do line(id) end
 if T.hidden and approved(j) and done(j,T.hidden) then line(T.hidden) end
 parts=floor(parts+.5)
 return fmt("Invoice $%d / parts basis $%d / estimated margin $%d before deductions.",total,parts,total-parts)
end
local function handback(d,c,b)
 local j=c.job
 local ok,why=ready(j)
 if not ok then return false,why end
 if onRig(d) then return false,lowerMessage end
 local T,w=profile(j),CUSTOMERS[j.cust]
 local kept=customerRelease(d,j,true)
 local fixed=T.hidden~=nil and done(j,T.hidden)
 local found=fixed and approved(j)
 local missed=T.hidden~=nil and not fixed
 local declined=j.approved093==false
 local back=not T.callback and c.customers[j.cust]>0
 local net,recovery=settlement(c,j,T,bonuses(d,b,j,T),b)
 if j.paid and b.economy then c.advance090=(c.advance090 or 0)-recovery else recovery=0 end
 local paid=j.paid and pay(b,net) or 0
 local gain=T.callback and 0 or 3+(back and 1 or 0)+(found and 2 or 0)-(missed and not declined and 3 or 0)
 award(d,b,gain)
 c.customers[j.cust]=min(LIMIT,c.customers[j.cust]+1)
 c.done=min(LIMIT,c.done+1);c.earned=min(LIMIT,c.earned+paid+recovery)
 if back then c.repeats=min(LIMIT,c.repeats+1) end
 if found then c.found=min(LIMIT,c.found+1) end
 local story=fmt("%s drove it home%s.",w[1],paid>0 and fmt(" and paid $%d",paid) or "")
 if recovery>0 then story=story..fmt(" $%d repaid to shop account. Balance $%d.",recovery,c.advance090) end
 if found then story=story.." Authorized "..COMP[T.hidden].part.."."
 elseif fixed then story=story.." Extra work was not authorized. No extra charge."
 elseif declined then story=story.." Customer deferred extra work." end
 if missed and j.live30 then
  local back=callbacks[T.hidden]
  if back then
   if #c.offers>=3 then table.remove(c.offers) end
   -- Return visits share a symptom family with regular calls, but
   -- cycle independently through their own follow-up wording.
   table.insert(c.offers,1,{n=ticket(c),t=now(),cust=j.cust,tpl=back,price093=j.extra,voice060=rotation.next(c,"case"..back)})
  end
  story=story..(declined and " Follow-up requested. " or " Called back. ")..COMP[T.hidden].left
 elseif missed then story=story.." A week later it came back with a "..COMP[T.hidden].bad..". Word gets around." end
 if paid>0 and j.tip>0 then story=story..fmt(" A regular, tipped $%d.",j.tip) end
 if j.live30 and j.paid then story=story.." "..receipt140(j,T,paid+recovery+(j.assessment093 or 0)) end
 c.drawn093=nil
 customers.finish(c,j,T,paid+recovery+(j.assessment093 or 0),missed and callbacks[T.hidden] or nil,COMP)
 c.job=nil
 remember(c,w[1].."   /   "..w[2],fmt("Handed back   /   %s   /   rep %+d",paid>0 and "$"..paid or "no charge",gain),story)
 journal(b,"Service   /   "..w[1],stamp().."    /    "..money(b,paid),story)
 return true,fmt("%s handed back   /   %s   /   rep %+d",w[2],paid>0 and "+$"..paid or "no charge",gain)
  ..(kept>0 and "   /   Kept "..kept.." worn part"..(kept==1 and "" or "s") or "")
end
local function decline(d,c,b,confirm)
 local j=c.job
 local together,why=whole(j)
 local tow=not together and physical(j)
 if onRig(d) and not (tow and shadetree_chassis.jack350.collect090) then return false,lowerMessage end
 if not together and not tow then return false,why end
 if ready(j) then return false,"Repair complete. Hand back the car for payment." end
 if j.task then return false,"Finish the "..COMP[j.task].label:lower().." first." end
 for id,s in pairs(j.state) do
  if s.step>0 and s.step<#COMP[id].steps then return false,"Finish the "..COMP[id].label:lower().." first. It can't leave in pieces." end
 end
 local w=CUSTOMERS[j.cust]
 local key=(tow and "tow/" or "send/")..j.n
 if tow then
  if confirm~=key then armed={job=j,key=key};return true,"Confirm collection in pieces. All customer parts and fitted replacements leave. No pay, reputation -4." end
  if onRig(d) then shadetree_chassis.jack350.collect090(d) end
 end
 if confirm~=key then armed={job=j,key=key};return true,"Press again to send "..w[1].." home unrepaired. Reputation -4" end
 customerRelease(d,j)
 award(d,b,-4)
 customers.finish(c,j,profile(j),nil,nil,COMP)
 c.job=nil
 local story=w[1].." took the "..w[2].." elsewhere. Parts already fitted went with it."
 remember(c,w[1].."   /   "..w[2],"Sent home   /   rep -4",story)
 journal(b,"Service   /   "..w[1],stamp().."    /    Sent home",story)
 return true,"Sent "..w[1].." home"
end
local function claimGoal(d,c,b,g)
 if c.goals[g.key] then return false,"Already claimed" end
 local have=c[g.stat]
 if have<g.need then
  return false,g.stat=="earned" and fmt("%s   /   $%d of $%d",g.goal,have,g.need) or fmt("%s   /   %d of %d",g.goal,have,g.need)
 end
 c.goals[g.key]=true
 local v=pay(b,g.bonus)
 award(d,b,g.rep)
 journal(b,"Service goal   /   "..g.name,stamp().."    /    "..money(b,v),g.goal..".")
 return true,"Bonus claimed   /   "..g.name
end

local function mark(ok,s) return (ok and "✓   " or "✗   ")..s end
-- Older tickets took payment before the first wrench stroke. Offer to
-- unwind that reservation only while all hardware is still untouched.
local function unusedOrder(j,b)
 if not (j.live30 and j.task and j.phase==1 and j.state[j.task] and j.state[j.task].step==0)
    or j.lugs080 or j.carb080 or j.engine090 or j.running090 then return end
 if not (running.handles(j.task) or engine.handles(j.task)) then return end
 if not j.paid then return 0 end
 local cost=COMP[j.task].parts
 if b.economy and cost>0 and j.spent>=cost and b.cash<=LIMIT-cost then return cost end
end
local function goals(d,c,b,add,skip)
 for _,g in ipairs(GOALS) do if not (skip and skip[g.stat]) then
  local have=c[g.stat]
  local progress=g.stat=="earned" and fmt("$%d of $%d",min(have,g.need),g.need) or fmt("%d of %d",min(have,g.need),g.need)
  add({name=g.name,spec=progress.."   /   "..(b.economy and fmt("bonus $%d",g.bonus) or "Sandbox"),tip=g.goal,
   action=c.goals[g.key] and "Claimed" or have>=g.need and "Claim bonus" or "In progress",
   lines={g.goal,"Progress   /   "..progress,fmt("Bonus $%d and reputation +%d",g.bonus,g.rep)}},
   function() return claimGoal(d,c,b,g) end)
 end end
 for _,v in ipairs(c.log) do add({name=v.name,spec=v.spec,tip=v.tip,action="Filed"},function() return true,"Filed work order" end) end
end
-- A job from an older save is finished the old way. New ones are whole cars.
local function visiting(c) return not c.job and shadetree_visit184~=nil and shadetree_visit184.on() end
local function bay(d,c,b,add)
 local rate=RATE[level(b)+1]
 if visiting(c) then
  add({name="Customer cars",spec=fmt("Reputation %d",rep(b)),tip="",action="Refresh",lines={}})
  visits190.rows(d,c,{rate=rate,economy=b.economy==true,award=function(n) award(d,b,n) end,pay=function(n) return pay(b,n) end,
   arm=function(key) armed={key=key} end,
   log=function(name,spec,tip) remember(c,name,spec,tip);journal(b,"Service   /   "..name,stamp().."    /    "..spec,tip) end},add)
  return goals(d,c,b,add,{repeats=true,found=true})
 end
 add({name="Service bay 2   /   Barstow customers",spec=fmt("Reputation %d",rep(b)),
  tip="Inspect the car in Bay 2. Use your tools or press E to check a part. Retest repaired wheels at the car. For engine checks, use the driver's window. Collect here.",
  action="Refresh",lines={fmt("%d cars handed back   /   %d repeat visits",c.done,c.repeats),fmt("$%d collected from service",c.earned),
   fmt("%d problems found that customers never mentioned",c.found),"Use compatible parts on hand or collect an order. Readings are free."}})
 local j=c.job
 if j then
  local T,w=profile(j),CUSTOMERS[j.cust]
  local lines={complaint(j),"\""..w[3].."\"",j.paid and fmt("Estimate $%d%s   /   See Coming to you for purchases",j.quote,j.tip>0 and fmt(" plus a $%d tip",j.tip) or "")
   or "Sandbox work order, no charge"}
  customers.describe(c,j.cust,lines)
  if j.budget093 and j.paid then
   lines[#lines+1]=fmt("Call before extras   /   up to $%d beyond the estimate",j.budget093)
  end
  local unchecked=0
  local known140=j.proof or ready(j)
  local bonus,lift,accuracy=bonuses(d,b,j,T)
  if known140 and lift>0 then lines[#lines+1]="Priority turnaround with the two-post lift   /   +$"..lift end
  local net,recovery,credit=settlement(c,j,T,bonus,b)
  local collect=j.paid and b.economy and min(net,LIMIT-b.cash) or nil
  if known140 and collect then
   lines[3]=fmt("Collect $%d at hand-back.",collect)
  elseif j.live30 and collect then
   local _,terms=payout142(j,j.rate30 or rate,c.customers[j.cust])
   lines[3]="Estimated payout "..terms.." before adjustments."
  end
  if known140 and j.live30 and j.paid then
   lines[#lines+1]=receipt140(j,T,net+recovery+(j.assessment093 or 0))
  end
  if j.assessment093 then lines[#lines+1]="Diagnosis already paid   /   -$"..j.assessment093 end
  if j.live30 and j.paid then
   lines[#lines+1]=T.callback and "Follow-up   /   no repeat diagnostic fee or bonus" or accuracy>0 and "Includes $15 for verification." or "Accuracy bonus lost"
   if credit>0 and known140 then lines[#lines+1]=fmt("Parts below estimate   /   -$%d on invoice",credit) end
   if (c.advance090 or 0)>0 then
    lines[#lines+1]=fmt("Shop advance $%d outstanding.",c.advance090)..(known140 and fmt(" $%d comes out of this invoice.",recovery) or "")
   end
  end
  if j.rpm30 then lines[#lines+1]=j.rpm30>0 and ("Starter released   /   "..j.rpm30.." RPM") or "Backup test   /   simulated" end
  for _,id in ipairs(j.live30 and liveOrder or ORDER) do
   local s,p=j.state[id],COMP[id]
   if not s or not s.seen then unchecked=unchecked+1
   elseif j.live30 then
    if j.task==id then
     local op=workPlan(j,id)[j.phase]
     lines[#lines+1]=(testId(id) and p.part or p.label).."   /   "..location370(id,j.phase,op[1]).."   /   "..instruction(op)
    else
     local installed=done(j,id)
     local label=installed and (j.proof and "Verified" or "Fitted") or instruments[id]
     if T.axle and installed and s.after370 then
      if s.before130 then lines[#lines+1]="Before   /   "..p.label.."   /   "..s.before130 end
     elseif T.axle and assembled(j) and not s.after370 then label="Before" end
     if s.prior093 then label="Before work" end
     lines[#lines+1]=label.."   /   "..p.label.."   /   "..(s.read093 or report(c,j,id))
    end
   else
    if faulty(T,id) then
     lines[#lines+1]=mark(done(j,id),fmt("%s   /   %s   /   %d of %d steps%s",p.label,p.bad,s.step,#p.steps,
      (T.hidden==id and j.paid) and fmt("   /   +$%d approved",j.extra) or ""))
     if done(j,id) then lines[#lines+1]="Proof   /   "..reading(c,j,id,false).." "..p.done end
    else lines[#lines+1]="•   "..p.label.."   /   checked, no fault" end
   end
  end
  if not next(j.state) then lines[#lines+1]="Start with the complaint. E takes a reading at the car." end
  local ok,why=ready(j)
  if T.axle then lines[#lines+1]="Compare wheel coast, rim movement and rebound. Use the comparison to decide what to remove." end
  if j.live30 then
   if ok and T.hidden and not done(j,T.hidden) then
    lines[#lines+1]=j.approved093==false and "Additional repair declined. Return the verified work without penalty." or
      "Follow-up concern   /   "..COMP[T.hidden].left.." A missed fault costs 3 reputation."
   end
   if T.hidden and done(j,T.hidden) then
    lines[#lines+1]=approved(j) and "Extra work approved   /   +$"..j.extra or "Extra work performed without approval   /   no charge"
   elseif T.hidden and j.budget093 and j.state[T.hidden] and j.approved093==nil then
    lines[#lines+1]="Select Call "..w[1].." under Work to request approval before doing extra work."
   elseif j.approved093==true then lines[#lines+1]="Approved   /   "..COMP[T.hidden].label.."   +$"..j.extra
   elseif j.approved093==false then lines[#lines+1]="Declined   /   "..COMP[T.hidden].label.."   /   Do not bill" end
  elseif unchecked>0 then lines[#lines+1]=fmt("%d of %d points not checked. A missed fault can cost 3 reputation.",unchecked,#ORDER) end
  -- The complaint is on the ticket. Where to look first is for apprentices.
  local _,clue=direction(T)
  local guided=shadetree_story800 and shadetree_story800.guided119 and shadetree_story800.guided119()
  if j.live30 and not ok and not j.task and not assembled(j) then
   local together,reason=whole(j)
   why=together and "Diagnosis and repair" or reason
   lines[#lines+1]="Inspect or remove parts first. Use stock on hand or order on the laptop."
  end
  local lower=ok and onRig(d)
  add({work511={name=w[1],say=complaint(j),ready=ok and not lower,due=ok and collect or nil},name=fmt("Bay 2   /   %s   /   %s",w[1],w[2]),spec=lower and "Repair verified   /   Lower car" or ok and (collect and "Collect $"..collect or "Ready to hand back") or "In the bay   /   "..why,
   tip=lower and lowerMessage or ok and (collect and fmt("Hand back to collect $%d after any shop advance.",collect) or "Hand back to finish this sandbox job.") or guided and clue or "Find it, fix it and check it at the car. Then hand it back.",action="Hand back",lines=lines},function() return handback(d,c,b) end)
  -- Ask only after a test exposed the concern. No retroactive
  -- authorization and no menu that highlights the fault on arrival.
  if j.budget093 and T.hidden and j.state[T.hidden] and not running.blind152(j.state[T.hidden].read093) and not done(j,T.hidden) and j.approved093==nil then
   local label=COMP[T.hidden].label
   add({name="Call "..w[1].." about "..label:lower(),spec=fmt("Extra work   /   $%d",j.extra),
    tip=(j.state[T.hidden].read093 or report(c,j,T.hidden)).." Get permission before replacing additional parts.",action="Request approval",
    lines={fmt("Customer limit   /   $%d extra",j.budget093),"A declined repair does not cost reputation."}},
    function()
     if j.approved093~=nil or done(j,T.hidden) then return false,"Check the work order" end
     j.approved093=j.extra<=j.budget093
     if j.approved093 then changed(j) end
     local msg=j.approved093 and ("Yes, do the "..label:lower()..". I can cover $"..j.extra..".") or
      ("I can only spare $"..j.budget093.." more. Just finish what we agreed on.")
     journal(b,w[1],label.."   /   "..(j.approved093 and "Approved" or "Declined"),msg)
     return true,msg
    end)
  end
  local refund=unusedOrder(j,b)
  if refund then
   add({name="Release unused parts order",spec=COMP[j.task].label.."   /   Keep this job",
    tip="This order came from an earlier version. Cancel the reservation to inspect the car freely. Choose your own parts or order on the laptop.",
    action=refund>0 and fmt("Refund $%d",refund) or "Release order"},
    function()
     j.spent=j.spent-refund
     j.task,j.phase,j.brake080=nil,nil,nil
     if refund>0 then
      journal(b,"Unused parts refunded",stamp().."    /    "..money(b,pay(b,refund)),"Bay 2   /   "..w[1])
     end
     return true,"Reservation released. Job kept. Inspect the car before ordering."
    end)
  elseif not ok then
   local tow=physical(j) and not whole(j)
   add({name=tow and "Return "..w[1].."'s car in pieces" or "Send "..w[1].." home unrepaired",spec="No payment   /   reputation -4",
   tip=tow and "The customer sends a flatbed. All originals and fitted parts leave. Keep unfitted shop stock." or "Parts already fitted stay on the car. The customer will tell people.",action=tow and "Arrange collection" or "Send home"},
   function(t) return decline(d,c,b,t) end) end
  local available=assessment(c,b,j,T)
  if available then
   add({name="Diagnostic fee",spec="Part of this estimate",action=available>0 and "Collect $"..available or "Inspect first",
    tip="Short on parts money? Document the complaint with two readings at different points. Collect the diagnostic fee once, before hand-back."},
    function()
     if available==0 then return false,"Compare the suspect reading with another test on this car." end
     if assessment(c,b,j,T)~=available then return false,"Check the invoice" end
     j.assessment093=pay(b,available)
     c.earned=min(LIMIT,c.earned+j.assessment093)
     c.drawn093=true
     journal(b,w[1],money(b,available),"Diagnosis paid. Credited against the final invoice.")
     return true,"Diagnostic fee +$"..available.."   /   Deducted at hand-back"
    end)
  end
  local funds=advance(c,b,j)
  if not ok and funds>0 then
   add({name="Shop advance",action="Draw $"..funds,spec="For parts   /   $"..advanceLimit.." credit limit",
    tip="Optional. Repay from Bay 2 earnings, even if you send this customer home. No interest.",
    lines={"Funds go into shop cash. Order only what you need.","Refunds and unused parts stay with the shop."}},
    function()
     if c.job~=j or advance(c,b,j)~=funds then return false,"Refresh the invoice" end
     local paid=pay(b,funds)
     c.advance090=(c.advance090 or 0)+paid
     journal(b,"Shop advance",money(b,paid),"Repaid from Bay 2 earnings. Outstanding $"..c.advance090)
     return true,"Shop cash +$"..paid.."   /   Order under Parts"
    end)
  end
 end
 for _,o in ipairs(c.offers) do
  local T,w=JOBS[o.tpl],CUSTOMERS[o.cust]
  local visits=c.customers[o.cust]
  local amount,terms=payout142(o,rate,visits)
  if not b.economy then terms="Sandbox" end
  add({work511=not j and {name=w[1],pay=amount,range=terms} or nil,
   name=(T.callback and "Return visit   /   " or "")..w[1].."   /   "..w[2],
   spec=terms.."   /   "..(visits>0 and "Regular customer" or "First visit"),
   tip=complaint(o),action=j and "Bay busy" or "Accept job",
   lines=customers.describe(c,o.cust,{complaint(o),'"'..w[3]..'"',b.economy and "Estimated payout at hand-back   /   "..terms or "Sandbox. No charge for parts.",
    b.economy and (T.callback and "Previous estimate is the limit." or visits>0 and "Includes the regular’s tip and $15 for verification." or "Includes $15 for verification.") or nil,
    b.economy and "Final payment depends on parts fitted, approved extras and any shop advance." or nil})},
   function() return accept(d,c,b,o) end)
 end
 -- Same wait as the engine board, or cash shops could shop for the best ticket.
 local waiting=b.economy and c.calls150 and now()>=c.calls150 and now()<c.calls150+120
 add({name=waiting and "Calls pending" or "Pass on these customers",spec=#c.offers.." waiting",
  tip=waiting and "New calls arrive after two minutes. You can still take a job here." or "Let new callers go to another shop. Follow-ups stay on the board.",
  action=waiting and "Check calls" or "Pass on these"},
  function()
   if waiting then return false,"No new calls yet. Current customers are still waiting." end
   for i=#c.offers,1,-1 do
    if not JOBS[c.offers[i].tpl].callback then table.remove(c.offers,i) end
   end
   if #c.offers==3 then return false,"These are follow-ups. Accept one to free a slot." end
   if b.economy then c.calls150=now() end
   roll(d,c)
   return true,"New customers on the board"
  end)
 goals(d,c,b,add)
end

-- Sponsors judge only racing500 runs saved after signing.
local DATE="%Y-%m-%d %H:%M:%S"
local function tally(b,s,sp)
 local r=type(b.racing500)=="table" and type(b.racing500.runs)=="table" and b.racing500.runs or {}
 local from,n=os.date(DATE,s.t),0
 for _,v in ipairs(r) do
  if type(v)=="table" and v.valid==true and type(v.date)=="string" and v.date>=from and sp.test(v) then n=n+1 end
 end
 return n
end
local function signed(c)
 local n=0
 for _,s in pairs(c.sponsors) do if s.s==1 then n=n+1 end end
 return n
end
local function sign(c,b,sp)
 if rep(b)<sp.rep then return false,fmt("%s wants a shop with %d reputation",sp.name,sp.rep) end
 if signed(c)>=2 then return false,"Two sponsor decals at a time. Finish a milestone first." end
 c.sponsors[sp.key]={s=1,t=now()}
 local v=pay(b,sp.fee)
 journal(b,"Sponsor   /   "..sp.name,stamp().."    /    "..money(b,v),"Signed. Milestone: "..sp.goal..".")
 return true,"Signed with "..sp.name
end
local function claim(d,c,b,sp)
 local s=c.sponsors[sp.key]
 local n=tally(b,s,sp)
 if n<sp.need then return false,fmt("%s   /   %d of %d since signing",sp.goal,n,sp.need) end
 s.s=2
 local v=pay(b,sp.bonus)
 award(d,b,sp.gain)
 journal(b,"Sponsor   /   "..sp.name,stamp().."    /    "..money(b,v),sp.goal..". Milestone bonus paid.")
 return true,"Milestone bonus from "..sp.name
end
local function sponsors(d,c,b,add)
 add({name="Sponsors   /   Performance",spec=fmt("%d of 2 signed   /   rep %d",signed(c),rep(b)),
  tip="Sponsors pay a retainer to carry their decal and a bonus when you hit their milestone. Only runs after signing count.",
  action="Refresh",lines={"Drag passes at Alder and laps at the West Coast track days count.","Two sponsors at a time. A finished milestone frees the quarter panel."}})
 for _,sp in ipairs(SPONSORS) do
  local s=c.sponsors[sp.key]
  local n=s and s.s==1 and tally(b,s,sp) or 0
  local status=not s and (rep(b)<sp.rep and "Needs "..sp.rep.." rep" or "Open") or s.s==2 and "Complete" or fmt("%d of %d",n,sp.need)
  add({name=sp.name,spec=fmt("%s   /   %s",b.economy and fmt("$%d retainer   /   $%d bonus",sp.fee,sp.bonus) or "Sandbox",status),tip=sp.pitch,
   action=not s and (rep(b)<sp.rep and "Needs "..sp.rep.." rep" or "Sign") or s.s==2 and "Complete" or n>=sp.need and "Claim bonus" or "In progress",
   lines={sp.pitch,"Milestone   /   "..sp.goal,s and s.s==1 and fmt("Progress   /   %d of %d since signing",n,sp.need) or fmt("Reputation %d required",sp.rep),
    fmt("Retainer $%d on signing, $%d and reputation +%d on the milestone",sp.fee,sp.bonus,sp.gain)}},
   function()
    if not s then return sign(c,b,sp) end
    if s.s==1 then return claim(d,c,b,sp) end
    return false,"Milestone complete. Their decal stays on."
   end)
 end
end

local function build(d,c,b,app)
 local rows,ops={},{}
 local function add(r,op)
  rows[#rows+1]=r
  ops[#ops+1]=op or function() return true,"Up to date" end
 end
 if app==1 then bay(d,c,b,add) else sponsors(d,c,b,add) end
 return rows,ops
end
function M.rows(d,app)
 if type(d)~="table" or (app~=1 and app~=2) then return {} end
 local c,b=state(d)
 if not (app==1 and visiting(c)) then roll(d,c) end
 return (build(d,c,b,app))
end
-- Rows never reroll here, so the index matches what the player last saw.
function M.buy(d,i,app)
 local confirm=armed and d and d.business and d.business.service600 and armed.job==d.business.service600.job and armed.key
 armed=nil
 if type(d)~="table" or (app~=1 and app~=2) or not int(i,1,999) then return false,"Choose a row" end
 local c,b=state(d)
 local _,ops=build(d,c,b,app)
 if not ops[i] then return false,"Choose a row" end
 return ops[i](confirm)
end

local function stampOk(t) return int(t,0,4102444800) end
local function validJob(j)
 if type(j)~="table" or not int(j.n,1,LIMIT) or not int(j.cust,1,#CUSTOMERS) or not int(j.tpl,1,#JOBS) or not stampOk(j.t)
   or not int(j.quote,0,99999) or not int(j.extra,0,99999) or not int(j.tip,0,99999) or not int(j.spent,0,99999)
   or type(j.paid)~="boolean" or type(j.state)~="table" then return false end
 if j.rate30~=nil and not int(j.rate30,1,999) then return false end
 if j.assessment093~=nil and (not j.paid or not int(j.assessment093,1,j.quote)
  or j.assessment093~=min(j.quote,round5(.5*(j.rate30 or 45)))) then return false end
 if j.budget093~=nil and not int(j.budget093,0,1000) then return false end
 if j.approved093~=nil and (type(j.approved093)~="boolean" or not j.budget093 or not profile(j).hidden
   or not j.state[profile(j).hidden] or j.approved093~=(j.extra<=j.budget093)) then return false end
 -- Cars that would not start used to wait on a trailer. Older saves still say so.
 if j.trailer093~=nil and (j.trailer093~=true or j.tpl~=6 and j.tpl~=11) then return false end
 if j.drive093~=nil and j.drive093~="split" and (j.drive093~="outer" or not oldDrive[j.tpl]) then return false end
 if (j.engine090~=nil or j.running090~=nil) and not physical(j) then return false end
 if not running.valid(j) or not engine.valid(j,{}) then return false end
 if j.carb080~=nil then
  local carb=shadetree_metering900 and shadetree_metering900.rebuild065
  if not j.live30 or (j.task~="carb" or j.phase~=3) and not j.engine090 or not carb or type(j.carb080)~="table"
    or not j.carb080.carb or not carb.valid({carb065=j.carb080}) then return false end
 end
 if j.lugs080~=nil then
  local steps=j.brake080 and brake080.plan(j.task)
  local op=steps and steps[j.phase]
  if not op or op.id~="loosen" and op.id~="tighten" or type(j.lugs080)~="string" or not j.lugs080:match("^[0-3][0-3][0-3][0-3][0-3]$") then return false end
  if j.lugs080=="33333" or j.lugs080=="00000" then return false end
 end
 if j.brake080~=nil and (j.brake080~=true or not j.live30 or not brake080.plan(j.task)) then return false end
 if not rotation.voice(j.voice060) or profile(j).axle and not j.live30 then return false end
 if j.live30~=nil then
  if j.live30~=true or j.proof~=nil and j.proof~=true or j.miss~=nil and j.miss~=true then return false end
  if j.rpm30~=nil and (not j.proof or j.rpm30~=0 and not int(j.rpm30,451,15000)) then return false end
  if j.last~=nil and not j.state[j.last] then return false end
  if j.task~=nil then
   if not procedures[j.task] or not int(j.phase,1,#workPlan(j,j.task)) or not faulty(profile(j),j.task)
     or not j.state[j.task] then return false end
  elseif j.phase~=nil then return false end
 end
 local after
 for id,s in pairs(j.state) do
  local p=COMP[id]
  if not p or type(s)~="table" or type(s.seen)~="boolean" or not int(s.step,0,#p.steps) then return false end
  if s.read093~=nil and (not j.live30 or not words(s.read093)) or s.prior093~=nil and (s.prior093~=true or not s.read093) then return false end
  if s.before130~=nil and (not testId(id) or not s.read093 or not words(s.before130)) then return false end
  if s.step>0 and (not s.seen or not faulty(profile(j),id)) then return false end
  if s.clip~=nil and (id~="battery" or s.clip~=true or s.step~=1 and s.step~=2) then return false end
  if (testId(id)~=nil)~=(profile(j).axle==true) then return false end
  if s.after370~=nil then
   if not testId(id) or s.after370~=true then return false end
   after=true
  end
  if j.live30 then
   if s.clip or not s.seen then return false end
   if id==j.task then
    local expected=j.phase==1 and 0 or (j.phase-1)*2>=#workPlan(j,id) and 2 or 1
    if s.step~=expected then return false end
   elseif s.step~=0 and s.step~=3 then return false end
  elseif id=="ground" or j.tpl>10 then return false end
 end
 if j.checks093~=nil then
  if type(j.checks093)~="table" or not j.live30 or not assembled(j) then return false end
  for id,v in pairs(j.checks093) do
   if v~=true or not COMP[id] or not j.state[id] or testFor(id)~=id then return false end
  end
 end
 -- Early 0.30 playtests only recorded a boolean proof. Leave that valid.
 if j.live30 and (j.proof or after) and not assembled(j) then return false end
 return true
end
function M.validSeats093(c,seen)
 return customers.valid(c,#CUSTOMERS,int,engine,running,freight,seen or {})
end
function M.valid(d)
 if type(d)~="table" then return false end
 local b=d.business
 if b==nil then return true end
 if type(b)~="table" or (b.rep500~=nil and not int(b.rep500,0,LIMIT)) then return false end
 local c=b.service600
 if c==nil then return true end
 if type(c)~="table" or c.v~=1 or not int(c.seed,1,9999999) or not int(c.next,1,LIMIT) then return false end
 for _,k in ipairs({"done","earned","repeats","found"}) do if not int(c[k],0,LIMIT) then return false end end
 if c.drawn093~=nil and c.drawn093~=true then return false end
 if c.calls150~=nil and not stampOk(c.calls150) then return false end
 if c.advance090~=nil and not int(c.advance090,0,advanceLimit) then return false end
 if not rotation.valid(c) or not list(c.offers,3,function(o) return type(o)=="table" and rotation.voice(o.voice060) and int(o.n,1,LIMIT) and stampOk(o.t) and (o.minute093==nil or int(o.minute093,0,1e10)) and int(o.cust,1,#CUSTOMERS) and int(o.tpl,1,#JOBS) and (o.price093==nil or JOBS[o.tpl].callback and int(o.price093,0,99999)) end)
   or not list(c.customers,#CUSTOMERS,function(v) return int(v,0,LIMIT) end)
   or not list(c.log,8,function(v) return type(v)=="table" and words(v.name) and words(v.spec) and words(v.tip) end)
   or type(c.goals)~="table" or type(c.sponsors)~="table" or (c.job~=nil and not validJob(c.job)) then return false end
 if not M.validSeats093(c) or not visits190.valid(c) then return false end
 for k,v in pairs(c.goals) do if not GOAL[k] or v~=true then return false end end
 for k,v in pairs(c.sponsors) do if not SPONSOR[k] or type(v)~="table" or not int(v.s,1,2) or not stampOk(v.t) then return false end end
 return true
end
function M.lab151(d,k)
 local c,b=state(d)
 if k=="finish" or k=="cancel" then
  if not c.job then return false,"Bay 2 is empty" end
  if k=="finish" then return handback(d,c,b) end
  return decline(d,c,b,(not whole(c.job) and physical(c.job) and "tow/" or "send/")..c.job.n)
 end
 for i=#c.offers,1,-1 do if not JOBS[c.offers[i].tpl].callback then table.remove(c.offers,i) end end
 c.calls150=nil
 roll(d,c)
 return true,"Bay 2 refreshed, follow-ups preserved"
end
return M
