-- Shadetree 0.5.0 career. App 4 is customer work and reputation, app 5 the
-- Barstow Trader classifieds, app 6 the mailbox. Customer engines and used
-- motors are ordinary rack projects. Work is checked against the engine itself
-- at pickup, never against a flag the player can set.
local M={}
local rotation=extensions and require("stgRotation060") or dofile("mod/lua/common/stgRotation060.lua")
local stand530=extensions and require("stgStand530") or dofile("mod/lua/common/stgStand530.lua")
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
-- Park-Miller stream, the same family as the market listings.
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

local LEVELS={{0,"Driveway mechanic"},{25,"Shadetree regular"},{75,"Known around town"},{160,"Trusted shop"},{300,"Regional name"},{500,"Barstow legend"}}
local RATE={60,70,80,90,105,120}
local REP={5,8,12,18}
local DISP={[3]="353 long block",[4]="353 V8",[5]="383 stroker"}
local LOW="Insufficient cash. Sell a project or switch to sandbox."
local function levelOf(r)
 local n=0
 for i=2,#LEVELS do if r>=LEVELS[i][1] then n=i-1 end end
 return n
end
local function rep(b) return type(b)=="table" and int(b.rep500,0,LIMIT) and b.rep500 or 0 end
function M.level(d)
 local r=rep(type(d)=="table" and d.business)
 local n=levelOf(r)
 return n,LEVELS[n+1][2],r,LEVELS[n+2] and LEVELS[n+2][1]
end
local function bays(level) return 1+floor(level/2) end

-- Each fault names the health slot the workshop repairs: 1 rings, 17 walls,
-- 25 rod bearings, 33 intake and 41 exhaust seats, 49 springs, 57 plugs,
-- 65 lifters, 73 cam, 74 chain, 75 mains, 77 pump, 78 and 79 gaskets.
-- Faults an owner would describe alike share one Apprentice tip. It teaches
-- a place or a technique and leaves the player to read the result.
local SEAL="Compare compression across the cylinders. In a leak-down test, listen for where a low one loses its air and watch the radiator."
local OILING="Compare oil pressure at hot idle and with some revs. Check the filter pleats. Under the pan, compare the journals and look over the oil supply."
local BORES="Test compression dry, then wet. With the plug out, use the loupe to look into any cylinder that stands out."
local FAULTS={
 plug={tier=0,hours=.8,parts=6,base=56,name="fouled spark plug",
  say="Shakes at a stoplight and stinks up the garage. A new cap and rotor didn't touch it.",
  hint="Find the weak cylinder first. Compare header heat at idle, then the plugs. Hold Alt I for a close look or use the loupe on the red tray.",
  left="It still misses at idle."},
 lifter={tier=0,hours=2.5,parts=42,base=64,name="collapsed lifter",
  say="Ticks like a sewing machine on one side. Louder once it's hot.",
  hint="Covers off. E with 3/4 in wrench at crank bolt. Watch rockers as you scroll 720°. E releases. Hold Alt I at nuts to compare travel.",
  left="It still ticks when warm."},
 spring={tier=1,hours=2,parts=34,base=48,name="weak valve spring",
  say="Pulls fine, then falls on its face past 4,500 like it hit a wall.",
  hint="Note the rpm where it starts. Listen along both covers just below it and just above. With a cover off, compare like parts.",
  left="It still breaks up at high rpm."},
 invalve={tier=1,hours=4.5,parts=26,base=32,name="leaking intake valve",
  say="Coughs at idle and stumbles off the line. Sounds like it's up by the carb.",
  hint=SEAL,
  left="It still coughs through the carb."},
 exvalve={tier=1,hours=4.5,parts=29,base=40,name="burnt exhaust valve",
  say="Lopes at idle and sounds uneven from behind. Lost power on the grades.",
  hint=SEAL,
  left="It still puffs at the tailpipe."},
 gasket={tier=1,hours=4,parts=38,bank=true,name="leaking head gasket",
  say="Keeps needing coolant and I never find a puddle. Smells sweet out back on cold mornings.",
  hint=SEAL,
  left="Still pushing coolant."},
 chain={tier=1,hours=3,parts=68,at=74,name="stretched timing chain",
  say="Rattles for a few seconds every cold start. It feels lazier than it used to.",
  hint="Follow the noise with the stethoscope before opening anything. Behind the pulleys, compare the timing marks as you turn the crank by hand.",
  left="The front of the engine still rattles."},
 bearing={tier=2,hours=5,parts=18,base=24,name="worn rod bearing",
  say="Knocks at hot idle and the oil light flickers at stoplights.",
  hint=OILING,
  left="It still knocks when hot."},
 pump={tier=2,hours=3.5,parts=105,at=77,name="tired oil pump",
  say="The oil gauge drops near zero at hot idle and the lifters clatter.",
  hint=OILING,
  left="Oil pressure is still weak."},
 rings={tier=2,hours=6,parts=32,base=0,name="worn piston rings",
  say="Leaves a haze behind me and I'm buying a quart of oil every five hundred miles.",
  hint=BORES,
  left="One cylinder still blows by."},
 cam={tier=2,hours=7,parts=0,at=73,name="flat cam lobe",
  say="Lost its pull a little at a time and the idle won't settle.",
  hint="Read manifold vacuum at idle. With the covers off, turn the crank through two full turns and compare how far each rocker moves.",
  left="Still down on power."},
 mains={tier=3,hours=8,parts=96,at=75,name="worn main bearings",
  say="A deep rumble through the floor. The oil gauge sits lower than it used to.",
  hint=OILING,
  left="The bottom end still rumbles."},
 bore={tier=3,hours=10,parts=495,base=16,name="scored cylinder wall",
  say="Overheated last summer. Ever since, it smokes and clatters until it warms up.",
  hint=BORES,
  left="It still smokes on cold starts."}
}
local ORDER={"plug","lifter","spring","invalve","exvalve","gasket","chain","bearing","pump","rings","cam","mains","bore"}
local LISTED={"plug","lifter","spring","invalve","exvalve","gasket","chain","bearing","pump","rings","cam"}
local GROUPS={{1,8,"rings"},{9,16,"pistons"},{17,24,"cylinder walls"},{25,32,"rod bearings"},{33,40,"intake valves"},
 {41,48,"exhaust valves"},{49,56,"valve springs"},{57,64,"spark plugs"},{65,72,"lifters"},{73,73,"camshaft"},
 {74,74,"timing chain"},{75,75,"main bearings"},{76,76,"crankshaft"},{77,77,"oil pump"},{78,79,"head gaskets"}}
local function slot(key,cyl,n)
 local extended=stand530.id(key,cyl,n)
 if extended then return extended end
 local f=FAULTS[key]
 if f.at then return f.at end
 if f.bank then return cyl<=4 and 78 or 79 end
 return f.base+cyl
end
local function keyOf(s)
 if s>79 then return stand530.key(s) end
 for _,k in ipairs(ORDER) do
  local f=FAULTS[k]
  if f.at==s or (f.bank and s>=78) or (f.base and s>f.base and s<=f.base+8) then return k end
 end
 return "plug"
end
local function book(key,style)
 if key~="cam" then return FAULTS[key].parts end
 local cam=shadetree_shop and shadetree_shop.list and shadetree_shop.list[style==5 and 3 or 1]
 return cam and cam[2] or 129
end

local CUSTOMERS={{"Ray Ochoa","'78 C10 shop truck"},{"June Park","'84 Monte Carlo"},{"Earl Whitlock","'72 Nova"},
 {"Deb Saldana","'81 Suburban"},{"Tommy Two-Tone","'86 Camaro"},{"Pastor Gene","church van"},{"Ana Ruiz","'77 Caprice wagon"},
 {"Wes Banner","'89 Silverado"},{"Lupe Herrera","'74 Impala"},{"Cal from the feed store","flatbed"},{"Mrs. Odom","'79 El Camino"},
 {"Nate Pruitt","bracket car"}}
local ASIDES={"I need it back for work.","My brother-in-law has three theories already.",
 "The chain shop wanted to sell me a crate engine. I just want this one fixed.","It's my only ride. Fix anything else you find while you're in there.",
 "Already threw a tune-up at it. Didn't help.","It was Dad's. Take your time and do it right.",
 "Bought it last spring. Ran fine for a month.","Cash on pickup. I don't do cards."}
local SELLERS={"Lonnie in Barstow","Pat off old Route 66","Dwayne out in Needles","Carol, Victorville","Mike behind the Shell in Yermo",
 "Ruben in Hesperia","Glenn, retired","Becky in Daggett","Sal at Ludlow","Hector, Newberry Springs","Vern up in Hinkley",
 "Tina in Apple Valley","Big Jim, Lenwood","The Wilkes boys, Helendale"}
local YARDS={"Dale's Salvage, row 4","Dale's Salvage, row 6","Desert Pick-n-Pull","Adelanto U-Wrench"}
local SOURCES={"'78 C10","'84 Monte Carlo","'72 Nova","'81 Suburban","'86 Camaro","'77 Caprice","'89 Silverado","'74 Impala",
 "'79 El Camino","ski boat","farm truck","wrecked Blazer","'83 Barstow wagon","motorhome"}
local TERMS={"Cash only, no trades.","Can load with the tractor.","On a pallet, bring help.","Firm. Tire kickers ignored.",
 "Make an offer before Sunday.","Comes with the flexplate and mounts."}
local WEAR={"Clean valve covers, recently freshened.","Honest driver miles, normal seepage.","Tired and oily, priced as a core."}
local HEALTHY={"Ran fine when pulled, no smoke.","Good oil pressure, quiet hot or cold.","Have a compression sheet, numbers look even."}
local VAGUE={"Was my late uncle's. Said it ran good.","Came with a house we bought. No idea on miles.","Sat in the barn a while. Turns over by hand."}
local LIES={"Runs and drives, no leaks, no smoke. Strong motor.","Rebuilt not long ago, receipts around here somewhere.",
 "Perfect runner, just out of time for projects."}
local YARDTALK={"Pulled last week from a wreck. No start.","Tagged ran when parked.","Engine row pull, fluids drained."}
local ADMIT={plug="Misses a little at idle and smells rich.",lifter="Has a tick on one side that never pumped up.",
 spring="Breaks up high in the revs, fine around town.",invalve="Coughs through the carb when it's cold.",
 exvalve="Puffs at the tailpipe at idle.",gasket="Loses a little coolant, never found the leak.",chain="Rattles a second on startup.",
 bearing="Knocks at hot idle. That's why it's priced like this.",pump="Oil pressure gets lazy when it's hot.",
 rings="Uses some oil, puffs blue on startup.",cam="Feels flat and the idle isn't what it was."}
local SOFT={plug="a little miss now and then",lifter="a tick once it's hot",spring="a stumble up top",invalve="an odd cough under the hood",
 exvalve="an uneven beat in the exhaust",gasket="a coolant level that keeps dropping",chain="a rattle on startup",bearing="a noise down low when it's hot",
 pump="a flickering oil light",rings="an oil level that keeps dropping",cam="a slow loss of power"}
-- Keep the observation on the written ticket. Only new calls get
-- different wording. Never use the mechanical RNG for dialogue.
local DETAILS093={
 plug={"a skip at idle","a little shudder at stoplights","a hiccup pulling away","a faint smell of raw gas"},
 lifter={"a light tap after a long drive","a ticking sound at idle","a tap up top when warm","a hot idle tick"},
 spring={"a flutter at higher revs","a miss near the shift point","a hesitation when I wind it out","a stutter if I rev it hard"},
 invalve={"a cough through the air cleaner","a puff back through the carb","a pop under the hood","a soft chuff on the intake side"},
 exvalve={"a sputter at the tailpipe","a puff in the exhaust at idle","a little pop out back","a skip in the exhaust note"},
 gasket={"a drop in coolant level","a low radiator level","a sweet smell at the tailpipe","a little steam after warmup"},
 chain={"a clatter on cold starts","a rattle when it first catches","a start-up rattle up front","a brief rattle after sitting"},
 bearing={"a dull knock at hot idle","a deep tap under load","a low knock after a drive","a thump down low when warm"},
 pump={"a flashing oil light at idle","a dip on the oil gauge","a low oil pressure reading","an oil light that winks at stops"},
 rings={"a blue haze when I accelerate","a puff of blue smoke","a burnt oil smell out back","a drop on the dipstick"},
 cam={"a drop in pulling power","a sluggish feel on hills","a lazy throttle response","a lack of power up high"}
}
-- Picked by the ticket number, outside the seeded stream.
local ASWELL={"I also noticed %s.","There's %s too.","Lately there's been %s as well."}
local BENCH={gasket="Dipstick has a milky film and the coolant is low.",bearing="Cut the old filter open: fine bronze glitter in the pleats.",
 rings="Plug %d comes out wet with oil and smells burnt. Oily soot in the tailpipe.",plug="Plug %d is black and smells of raw fuel."}
local RUN={plug="Header %d stays cold at idle while the rest sizzle.",lifter="Steady ticking near cylinder %d, even when hot.",
 spring="Flutter near cylinder %d above 4,500 rpm. Quiet again at idle.",invalve="Cylinder %d: %d psi, leak-down hisses at the carb.",
 exvalve="Cylinder %d: %d psi, leak-down hisses at the tailpipe.",gasket="Leak-down bubbles the radiator on the %s bank.",
 chain="The stethoscope picks up a rattle at the front cover.",bearing="Deep knock at hot idle, pressure sags to %d psi.",
 pump="Hot idle oil pressure only %d psi.",rings="Cylinder %d: %d psi, leak-down hisses at the oil filler.",
 cam="Vacuum barely reaches %d inHg. A dull tap follows engine speed."}
stand530.expand(FAULTS,ADMIT,SOFT,RUN,GROUPS)
local STEPS={{"Call the seller",0,"Ask about miles and history. Costs nothing."},
 {"Drive out and look",25,"Gas money. Pull the dipstick, a plug and the oil cap."},
 {"Run it with gauges",60,"Compression and vacuum gauges plus a stethoscope while it runs."}}
local BENCHED={gasket=true,bearing=true,rings=true,plug=true}

local MAIL={
 {key="welcome",level=0,from="Earl's Parts & Machine",subject="Welcome to the trade",lines={
  "Heard you've been turning wrenches in that garage off the highway.",
  "Folks around here would rather pay a neighbour than the chain shop. Take the small jobs first.",
  "Diagnose before you buy. A six dollar plug fixes more misfires than a new cam.",
  "Check your work before pickup. Only county jobs need a stand sweep on file.",
  "Counter's open six to six. Earl"}},
 {key="salvage",level=1,from="Dale's Salvage",subject="Dealer pass, engine rows",verb="Accept dealer pass",done="Yard pulls now appear in your classifieds",lines={
  "Customers keep mentioning your name, so here's a dealer pass.",
  "Walk the engine rows before the public does. Pulled motors, as-is, no returns.",
  "No batteries out there, so you can't hear them run. Bring a flashlight and a dipstick rag.",
  "One yard pull will show in your classifieds from now on. Dale"}},
 {key="cruise",level=1,from="Barstow Owners Club",subject="Thursday cruise night at Alder",verb="RSVP",done="See you at Alder on Thursday",lines={
  "We meet at Alder the last Thursday of the month. Test-and-tune, burgers, lawn chairs.",
  "Bring something you built. Clean runs get talked about, and talk is reputation.",
  "Show this letter at the gate."}},
 {key="fleet",level=2,from="County Road Department",subject="Bid invitation: fleet engine service",verb="Sign vendor sheet",done="County fleet work added to your board",lines={
  "The county is short a mechanic and the dealer quotes are out of hand.",
  "We would send one engine at a time from the road crew trucks. Stock 353s, worked hard.",
  "We pay a premium. Every engine goes back with a stand sweep on file.",
  "Sign below to join the vendor list. R. Delgado, Fleet Supervisor"}},
 {key="estate",level=2,from="Pruett family",subject="Estate sale: a machinist's 383",verb="Accept invitation",done="The Pruett 383 is in your classifieds",lines={
  "Our father, Harlan Pruett, ran a machine shop in Daggett for forty years.",
  "There is a 383 in the back that was built and never installed. Stored dry under a sheet.",
  "Dad would have wanted it to go to someone who will use it right. We are asking well under its worth.",
  "It stays in your classifieds until it's gone. Marjorie and Ted Pruett"}},
 {key="machine",level=3,from="Valley Machine & Balancing",subject="Referral agreement",verb="Accept referrals",done="Machine work referrals start with the next customers",lines={
  "Your bottom-end work comes through here clean. Bearings measured, journals right.",
  "We're sending you the jobs we don't have bench time for: main bearings and scored cylinders.",
  "The sleeve and line hone still goes over our counter. You do the teardown and the assembly.",
  "Heavy jobs will show on your board. Lou Ferreira"}},
 {key="bracket",level=3,from="Alder Dragway",subject="Saturday bracket series",verb="Enter series",done="Entered in the Saturday bracket series",lines={
  "Your name has been on a few time slips lately.",
  "We'd like you in the Saturday bracket series. Dial-in, consistency, no excuses.",
  "Entry is on us this season."}},
 {key="resto",level=4,from="Walt Kessler",subject="My father's Barstow",verb="Take the job",done="Walt's engine is waiting for a free bay",lines={
  "My father bought this Barstow new in '71. The engine is original down to the casting date.",
  "It smokes, one cylinder reads low and the chain rattles. The dealer said swap in a crate. I said no.",
  "I need it fixed, not replaced. Same crank, same heads, same everything.",
  "I'll pay for doing it right. It goes on your board when you accept. Walt"}},
 {key="feature",level=5,from="Hot Rod Garage magazine",subject="Backyard builders issue",verb="Send the dyno sheet",lines={
  "Readers keep writing in about a shop in Barstow.",
  "We'd like to shoot your best build for the backyard builders issue.",
  "Send a saved stand sweep of 300 hp or better. The feature fee is $750.",
  "The editors"}}
}
local LETTER={}
for _,m in ipairs(MAIL) do LETTER[m.key]=m end

local function state(d)
 local b=shadetree_business.ensure(d)
 if type(b.career500)~="table" then
  b.career500={v=1,seed=(b.seed*31+500)%9999991+1,next=1,offers={},jobs={},ads={},mail={},done=0,sold=0,earned=0,log={}}
 end
 if b.rep500==nil then b.rep500=0 end
 return b.career500,b
end
local function pay(b,n)
 if not b.economy then return 0 end
 local v=max(-b.cash,min(n,LIMIT-b.cash))
 b.cash=b.cash+v
 return v
end
local function money(b,v) return b.economy and fmt("%+d USD",v) or "Sandbox" end
local function journal(b,name,spec,tip)
 table.insert(b.journal,1,{name=name:sub(1,120),spec=spec,tip=tip})
 if #b.journal>40 then table.remove(b.journal) end
end
local function remember(c,name,spec,tip)
 table.insert(c.log,1,{name=name:sub(1,120),spec=spec:sub(1,120),tip=tip:sub(1,240)})
 if #c.log>8 then table.remove(c.log) end
end
local function award(b,n)
 local before=levelOf(rep(b))
 b.rep500=max(0,min(LIMIT,rep(b)+n))
 local after=levelOf(b.rep500)
 if after>before then
  journal(b,"Reputation   /   "..LEVELS[after+1][2],stamp().."    /    "..b.rep500.." rep","Word gets around. Check the mailbox.")
 end
 return b.rep500
end
local function offer(style,wear,healthy)
 if shadetree_market then return shadetree_market.offer(style,wear,healthy~=false) end
 local f=1-max(0,min(75,wear))*.0095
 return round5((style==5 and 3650 or 2200)*f*f*(healthy==false and .42 or 1))
end

-- Preserve the legacy draw order for existing jobs. Fresh calls also
-- remember which customer, complaint and wording the board selected.
local function job(c,n,k,cap,wear530,call)
 if call and call.n~=n then call=nil end
 local r=rng(c.seed*7+k,n)
 local j={n=n,k=k,cap=cap,keys={},fix={},sev={},extra=0}
 if k==4 then
  -- The first customer covers one plug through normal checkout, even at $0 cash.
  j.who,j.vehicle="Rae Porter","Barstow 353"
  j.aside="It's out for a swap. I've got a parts tab at Alder if you need it."
  j.say="Rough idle. It shakes at every light and smells like raw fuel."
  j.hint="Compare header temperatures at idle or inspect the plug tips side by side."
  j.keys,j.fix,j.sev={"plug"},{slot("plug",4)},{84}
  j.style,j.condition,j.tier,j.hours,j.parts=4,99,0,1.5,0
  return j
 end
 if k==3 then
  j.who,j.vehicle="Walt Kessler","numbers-matching '71 Barstow"
  j.aside="My father bought it new. Same crank, same heads, same everything."
  j.keys={"rings","exvalve","chain"};j.style=4;j.condition=82
 else
  local tier=max(0,min(cap,k==2 and 2 or 3)-(r()<.35 and 1 or 0))
  local keys={}
  for _,key in ipairs(ORDER) do if FAULTS[key].tier==tier then keys[#keys+1]=key end end
  j.keys[1]=keys[r(1,#keys)]
  if wear530 and tier<=2 then j.keys[1]=stand530.pick(tier,rng(c.seed*31+k,n*17)) end
  if call then
   j.keys[1]=call.key
   tier=FAULTS[call.key].tier
  end
  if k==2 then
   j.who,j.vehicle="County Road Dept",fmt("Unit %d dump truck",r(11,58))
   j.aside=fmt("Logbook shows %d,000 miles of gravel runs. The supervisor wants it back on the road this week.",r(120,240))
  else
   local index=r(1,#CUSTOMERS)
   local w=CUSTOMERS[call and call.cust or index]
   j.who,j.vehicle,j.aside=w[1],w[2],ASIDES[r(1,#ASIDES)]
   -- No extra RNG draws. An old work order must always roll the same seats.
   if n%6==2 then
    j.aside=({"My neighbor swears the carb needs rebuilding. I'd like a second opinion.",
     "Dad thinks it jumped time. He hasn't seen it in a year.",
     "I'd put money on the distributor. Check it before you order one."})[1+floor(n/6)%3]
   end
  end
  j.style=(k==1 and tier>=2 and r()<.3) and 5 or 4
  j.condition=r(84,94)
 end
 local taken={}
 j.tier,j.hours,j.parts=0,0,0
 for i,key in ipairs(j.keys) do
  local f=FAULTS[key]
  local s=slot(key,r(1,8),n)
  j.fix[i]=s
  j.sev[i]=r(72,96)
  taken[s]=true
  j.tier,j.hours,j.parts=max(j.tier,f.tier),j.hours+f.hours,j.parts+book(key,j.style)
 end
 if k==3 then
  j.say="Burns oil, puffs at the tailpipe and rattles out front on cold starts."
  j.hint="Compare cylinder readings and check the front drive. Keep the original build."
 else
  j.say,j.hint=FAULTS[j.keys[1]].say,FAULTS[j.keys[1]].hint
  j.say=rotation.say("engine",j.keys[1],call and call.voice,j.say)
  -- A quieter symptom alongside the main complaint. Keep the original roll order for saved jobs.
  if r()<.45 then
   local keys={}
   for _,key in ipairs(ORDER) do if FAULTS[key].tier<=min(j.tier,2) and key~=j.keys[1] then keys[#keys+1]=key end end
   local key=keys[r(1,#keys)]
   local s=slot(key,r(1,8),n)
   local sev=r(48,80)
   if not taken[s] then j.extra,j.extraKey,j.extraSev=s,key,sev end
  end
 end
 if j.extraKey then
  local words=DETAILS093[j.extraKey]
  j.secondary=call and words and words[call.detail093] or SOFT[j.extraKey]
  j.say=j.say.." "..fmt(ASWELL[n%#ASWELL+1],j.secondary)
 end
 return j
end
local function quote(j,level)
 local rate=RATE[level+1]*(j.k==2 and 1.2 or 1)
 local q=round5((j.hours+(j.k==4 and 0 or .4))*rate+j.parts*1.25+(j.k==3 and 450 or 0))
 local x=j.extraKey and round5(FAULTS[j.extraKey].hours*rate+book(j.extraKey,j.style)*1.25) or 0
 local m=shadetree_dev151 and shadetree_dev151.setting("payout") or 1
 return min(99999,round5(q*m)),min(99999,round5(x*m))
end
local function merit(j,level)
 if j.k==3 then return 40 end
 local base=REP[j.tier+1]
 -- Familiar work still pays. Scale the reputation gain gradually.
 return max(2,base-2*max(0,level-j.tier-2))+(j.k==2 and 2 or 0)
end
M.merit080=merit
local CFG={cam={0,20},h1={0,20},h2={0,20},crank={1,20},rod={1,20},piston={1,20},bore={3000,5000}}
local function config(e)
 local t,b=e.top,e.bottom
 return {cam=t.cam,h1=t.head[1],h2=t.head[2],crank=b.crankId,rod=b.rodId,piston=b.pistonId,
  bore=floor(b.bore*1000+.5),ind=shadetree_assembly.installed(e) or "",wet=b.coolant>0}
end
local function same(a,b)
 for k in pairs(CFG) do if a[k]~=b[k] then return false end end
 return a.ind==b.ind
end
local function locate(d,serial)
 if d.serial==serial then return d,0 end
 for i,e in ipairs(d.rack or {}) do if e.serial==serial then return e,i end end
end
local function proven(b,e,plot)
 for _,run in ipairs(b.runs or {}) do
  local curve=plot.sweep and #run.plot.points==#plot.sweep.points and plot.sweep.points or plot.points
  if run.serial==e.serial and #run.plot.points==#curve then
   local ok=true
   for i,pt in ipairs(curve) do
    -- The instrumented stand logs crank torque. Compare in the same
    -- units, including on builds with an explicit driveline loss.
    local torque=run.plot.name130 and pt.crankNm or pt.nm
    if math.abs(run.plot.points[i].nm-torque)>.1 then ok=false;break end
   end
   if ok then return true end
  end
 end
 return false
end
-- Compare wear by group against the intake sheet, so pistons refitted in a
-- different order still pass but moving a bad part out of the repaired slot,
-- or fitting worn parts from your own shelf, does not.
local function intact(a,jr)
 if jr.extra>0 and a[jr.extra]>jr.base[jr.extra]+2 then return false,FAULTS[keyOf(jr.extra)].name end
 local skip={[jr.extra]=true}
 for _,s in ipairs(jr.fix) do skip[s]=true end
 for _,g in ipairs(GROUPS) do
  local top,worst,sum,limit,n=0,0,0,0,0
  for s=g[1],g[2] do
   sum,limit=sum+a[s],limit+(jr.base[s] or 0)
   if not skip[s] then n=n+1;top=max(top,jr.base[s] or 0);worst=max(worst,a[s]) end
  end
  if worst>top+2 or sum>limit+n+3 then return false,g[3] end
 end
 return true
end
local function ignitionReady(e)
 for i=1,8 do
  if shadetree_assembly.plugSeat(e,i)~=3 or e.spark.wires[i]~=i then return false end
 end
 return true
end
-- Wear up to 28 has no mechanical loss in health.lua. A sound used
-- replacement counts. Rae's tutorial specifically asks for a new plug.
local function repaired(e,jr)
 local limit=jr.k==4 and 12 or 28
 for _,s in ipairs(jr.fix) do if stand530.read(e,s)>limit then return false,s end end
 return true
end
local function setupFault(e)
 if not e.bottom.frontSeal or not e.bottom.rearSeal then return "Check the crank seals at both ends of the block." end
 if not e.top.seal then return "Refit the timing cover gasket." end
 local empty=e.parts and e.parts.empty510
 if empty and (empty["bench:cover1"] or empty["bench:cover2"]) then return "Check both valve cover seams for oil leaks." end
 if not ignitionReady(e) then return "Seat each plug and reconnect its own lead." end
 if e.top.offset~=0 then return "Check the cam and crank timing marks." end
 local skew=e.top.skew230
 if skew and (skew[1]>0 or skew[2]>0) then return "Uneven head torque. Check the tightening order." end
 for _,n in ipairs(e.service.torque) do if n<3 then return "Check rocker adjustment." end end
 if shadetree_phase260 then return shadetree_phase260.state(e).why end
end
local function inspect(d,b,jr)
 local e,at=locate(d,jr.serial)
 local r={e=e,slot=at}
 if not e then return r end
 local a=stand530.capture(e)
 r.same=same(config(e),jr.cfg)
 r.fixed,r.open=repaired(e,jr)
 r.extra=jr.extra>0 and a[jr.extra]<=28
 r.intact,r.group=intact(a,jr)
 r.why=shadetree_assembly.testFault(e)
 r.setup=setupFault(e)
 -- Stand jobs return a loose engine. The intake crossover empties when
 -- the manifold comes off. Keep cfg.wet for old work orders only.
 r.oilReady=e.bottom.oil>=4.5
 r.proof=not r.setup
 if jr.k==2 then
  -- Only the county pays for a matching curve. Do not simulate a sweep
  -- on every HUD tick while diagnosing or reassembling a regular job.
  r.proof=false
  if not r.why and not r.setup and r.same and r.fixed and r.intact and r.oilReady then
   for _,run in ipairs(b.runs or {}) do
    if run.serial==jr.serial then
     local plot=shadetree_dyno.pull(e)
     r.proof=plot~=nil and proven(b,e,plot)
     break
    end
   end
  end
 end
 r.ready=at>0 and r.same and not r.why and r.fixed and r.intact and r.oilReady and r.proof
 return r
end
local function releaseCustomer(d,e,completed)
 if shadetree_parts and shadetree_parts.releaseCustomer then return shadetree_parts.releaseCustomer(d,e,nil,completed) end
 return true
end
local function drop(set,o)
 for i,v in ipairs(set) do if v==o then table.remove(set,i);return end end
end
local function count(set,k)
 local n=0
 for _,o in ipairs(set) do if o.k==k then n=n+1 end end
 return n
end
-- A customer engine that leaves the rack any other way was lost in your care.
local function reconcile(d,c,b)
 local changed=false
 for i=#c.jobs,1,-1 do
  local jr=c.jobs[i]
  if not locate(d,jr.serial) then
   local j=job(c,jr.n,jr.k,jr.cap,jr.wear530,jr.call060)
   local value=shadetree_fleet.products[jr.style].price
   local charged=jr.paid and -pay(b,-value) or 0
   award(b,-30)
   local story=fmt("%s's engine left the shop without a pickup. Billed for a replacement %s.",j.who,DISP[jr.style])
   if jr.paid and b.economy and charged<value then
    c.claim080=min(LIMIT,(c.claim080 or 0)+value-charged)
    story=story..fmt(" $%d left. 35%% of each paid engine job goes toward it.",c.claim080)
   end
   remember(c,fmt("#%d   /   %s",jr.serial,j.who),"Lost   /   rep -30",story)
   journal(b,"Lost customer engine #"..jr.serial,stamp().."    /    "..money(b,-charged),story)
   table.remove(c.jobs,i);changed=true
  end
 end
 return changed
end
local function cap(c,level) return (level>=3 and c.mail.machine==2) and 3 or min(level,2) end
local function ticket(c)
 local n=c.next
 c.next=c.next%(LIMIT-1)+1
 return n
end
local function issue530(c,t,k,limit)
 local n=ticket(c)
 local o={n=n,t=t,k=k,cap=limit}
 if limit==nil then o.step=0 end
 -- Jobs are balanced together. Used engine ads keep an independent draw.
 if limit then o.fresh060=true
 elseif n>3 and n%3==1 and stand530.ready() then o.wear530=true end
 return o
end
local function expired(c,o,isOffer,t,minute)
 if o.k==3 then return false end
 local r=rng(c.seed*17+(isOffer and 0 or 4)+o.k,o.n)
 local life=isOffer and (o.k==2 and 480 or r(90,240)) or (o.k==2 and r(240,480) or r(60,180))
 local extra=(not isOffer and o.step>=2) and 60 or 0
 if minute then
  o.minute093=o.minute093 or minute
  return minute>o.minute093+life+extra
 end
 return t>o.t+(life+extra)*60
end
local added060={"pushrod","lidseal","frontseal","timingseal","panseal","waterpump","conrod"}
-- What the owner notices, never what is wrong. Faults that sound alike on
-- the phone share a group so one board doesn't read as the same call twice.
local symptom141={plug="gas",pvsplit="gas",lifter="tick",pushrod="tick",bearing="knock",pump="knock",mains="knock",
 gasket="coolant",waterpump="coolant",lidseal="oil",frontseal="oil",timingseal="oil",panseal="oil",
 invalve="uneven",exvalve="uneven",rings="smoke",bore="smoke",cam="weak",conrod="weak",chain="rattle"}
local noise141={tick=true,knock=true,rattle=true}
local function group141(key) return symptom141[key] or key end
local function selectCalls(d,c)
 if shadetree_metering900 and shadetree_metering900.rebuild065 and #added060==7 then
  for _,name in ipairs({"jetclog","pumptear","pvsplit","wetbowl"}) do added060[#added060+1]=name end
 end
 local names,seen={},{}
 local svc=shadetree_service600
 if svc and svc.names060 then svc.names060(d,names) end
 local function preview(o) return job(c,o.n,o.k,o.cap,o.wear530,o.call060) end
 local active,details={},{}
 for _,o in ipairs(c.jobs) do
  local j=preview(o)
  names[j.who],active[j.keys[1]]=true,true
  if j.secondary then details[j.secondary]=true end
 end
 if #c.jobs==0 and M.visit290 and M.visit290(d) then seen.plug=true end
 local physical=stand530.ready()
 local shown,recent,placed={},{},{}
 for i=1,3 do
  local key=c.queue060 and c.queue060.last[i]
  if key then recent[group141(key)]=true end
 end
 -- A machine shop referral should offer a choice of depths. Give one
 -- unposted engine call a bias only when the other cards are light.
 local lead,heavy
 local function assign(o)
  local j=preview(o)
  local key=j.keys[1]
  -- Don't replace a posted ticket merely because another job was
  -- accepted. Resolve existing duplicate offers once, in board order.
  if o.fresh060 or names[j.who] and o.k==1 or seen[key] then
   local r=rng(c.seed*41+o.k,o.n)
   local options={}
   for _,id in ipairs(ORDER) do if FAULTS[id].tier<=o.cap then options[#options+1]=id end end
   if physical then for _,id in ipairs(added060) do if FAULTS[id].tier<=o.cap then options[#options+1]=id end end end
   local start,score=r(1,#options),-200
   local pick
   for i=0,#options-1 do
    local id=options[(start+i-1)%#options+1]
    -- Penalties, not bans. A new shop only has four faults to draw from.
    local group=group141(id)
    local value=rotation.age(c,id)-(active[id] and 40 or 0)-(shown[group] and 60 or 0)-(recent[group] and 12 or 0)
    if o==lead and not heavy and FAULTS[id].tier>=2 then value=value+18 end
    if not seen[id] and value>score then pick,score=id,value end
   end
   if o.fresh060 or pick or names[j.who] and o.k==1 then
    local first,oldest=r(1,#CUSTOMERS),0
    local cust=first
    for i=0,#CUSTOMERS-1 do
     local id=(first+i-1)%#CUSTOMERS+1
     local age=rotation.met(c,id)
     if not names[CUSTOMERS[id][1]] and age>oldest then cust,oldest=id,age end
    end
    if o.k==1 then rotation.meet(c,cust) end
    key=pick or key
    o.call060={n=o.n,key=key,cust=cust,voice=rotation.next(c,key)}
    o.wear530=stand530.id(key,1,o.n) and true or nil
    placed[#placed+1]={o=o,fresh=o.fresh060}
    o.fresh060=nil
    j=preview(o)
    j.extraKey,j.secondary=nil,nil -- settled once every main complaint is known
   end
  end
  if j.secondary then details[j.secondary]=true end
  if j.extraKey then shown[group141(j.extraKey)]=true end
  shown[group141(key)]=true
  if o.k==1 and FAULTS[key].tier>=2 then heavy=true end
  seen[key],names[j.who]=true,true
 end
 -- The second symptom is rolled from the ticket number and always real.
 -- If it repeats a noise already on the board, draw another ticket rather
 -- than hide it. Those numbers sit far above c.next, so ads keep their rolls.
 local function settle(p)
  local o=p.o
  local call,n=o.call060,o.n
  local j=preview(o)
  for i=1,p.fresh and 24 or 0 do
   local group=j.extraKey and group141(j.extraKey)
   if not (noise141[group] and shown[group]) then break end
   o.n=(n+i*(i+7)*10007)%(LIMIT-1)+1
   call.n=o.n
   j=preview(o)
  end
  local words=DETAILS093[j.extraKey]
  if words then
   for i=0,#words-1 do
    local k=(o.n+call.cust+call.voice+i)%#words+1
    if not details[words[k]] then
     call.detail093=k
     j.secondary=words[k]
     break
    end
   end
  end
  if j.secondary then details[j.secondary]=true end
  if j.extraKey then shown[group141(j.extraKey)]=true end
 end
 for _,o in ipairs(c.offers) do if o.k==3 then seen.rings=true end end
 for _,o in ipairs(c.offers) do if o.k~=3 and not o.fresh060 then assign(o) end end
 if not heavy and c.mail.machine==2 then
  local fresh={}
  for _,o in ipairs(c.offers) do
   if o.k==1 and o.fresh060 and o.cap>=2 then fresh[#fresh+1]=o end
  end
  if #fresh>0 then lead=fresh[rng(c.seed*43,c.next)(1,#fresh)] end
 end
 for _,o in ipairs(c.offers) do if o.fresh060 then assign(o) end end
 for _,p in ipairs(placed) do settle(p) end
end
local function roll(d,c)
 local level,t=M.level(d),now()
 local minute=shadetree_clock600 and shadetree_clock600.minutes(d)
 local countyBusy=count(c.jobs,2)>0
 for i=#c.offers,1,-1 do
  local o=c.offers[i]
  if expired(c,o,true,t,minute) or countyBusy and o.k==2 then table.remove(c.offers,i) end
 end
 for i=#c.ads,1,-1 do if expired(c,c.ads[i],false,t,minute) then table.remove(c.ads,i) end end
 while count(c.offers,1)<3 do c.offers[#c.offers+1]=issue530(c,t,1,cap(c,level)) end
 if not countyBusy and c.mail.fleet==2 and count(c.offers,2)==0 then c.offers[#c.offers+1]=issue530(c,t,2,min(level,2)) end
 if c.mail.resto==2 and count(c.offers,3)==0 then table.insert(c.offers,1,{n=1,t=t,k=3,cap=3}) end
 selectCalls(d,c)
 while count(c.ads,1)<4 do c.ads[#c.ads+1]=issue530(c,t,1) end
 if c.mail.salvage==2 and count(c.ads,2)==0 then c.ads[#c.ads+1]=issue530(c,t,2) end
 if c.mail.estate==2 and count(c.ads,3)==0 then table.insert(c.ads,1,{n=1,t=t,k=3,step=0}) end
 if minute then
  for _,o in ipairs(c.offers) do o.minute093=o.minute093 or minute end
  for _,o in ipairs(c.ads) do o.minute093=o.minute093 or minute end
 end
end

-- Service rows opened straight from Work must see exactly the same
-- customer reservations as the private two-board preview.
function M.names060(d,names)
 local c=state(d)
 roll(d,c)
 for _,set in ipairs({c.jobs,c.offers}) do
  for _,o in ipairs(set) do
   local j=job(c,o.n,o.k,o.cap,o.wear530,o.call060)
   names[j.who]=true
  end
 end
end
local function onStand(d,index)
 if not shadetree_stand1000 or not d.service or d.service.stage~="vehicle" then
  return false,"Install your engine first to free the stand."
 end
 local ok,msg=shadetree_stand1000.buy(d,index)
 return ok,msg,ok and "work290" or nil
end
local function freeStand(d)
 return shadetree_stand1000 and d.service and d.service.stage=="vehicle"
end
local function retained(c,b,total)
 return b.economy and min(c.claim080 or 0,floor(total*.35)) or 0
end
local function netNote(c,b,total)
 local v=retained(c,b,total)
 if v>0 then return fmt("Engine replacement balance $%d. $%d withheld, $%d to you.",c.claim080,v,total-v) end
end
local function accept(d,c,b,o)
 local level=M.level(d)
 if #c.jobs>=bays(level) then return false,"Every bay is spoken for. Deliver a job first." end
 local j=job(c,o.n,o.k,o.cap,o.wear530,o.call060)
 local ok,msg=shadetree_fleet.buy(d,j.style)
 if not ok then return false,msg end
 local e=d.rack[#d.rack]
 e.projectName=(j.who.." / "..j.vehicle):sub(1,48)
 -- The owner's dress-up is saved on this engine and leaves with it. Fleet,
 -- restoration and first jobs stay in factory colors.
 if shadetree_finish then e.finish=shadetree_finish.customer142(j.who,c.seed,o.k~=1) end
 local h=shadetree_health.new(e,c.seed*13+o.n*5+o.k,j.condition)
 for i,s in ipairs(j.fix) do stand530.seed(e,s,j.sev[i]) end
 if j.extra>0 then stand530.seed(e,j.extra,j.extraSev) end
 h.rev=h.rev%2147483646+1
 local base,fix={},{}
 for i=1,(o.wear530 and (j.fix[1]>=117 and 120 or 116) or 79) do base[i]=stand530.read(e,i) end
 for i,s in ipairs(j.fix) do fix[i]=s end
 local q,x=quote(j,level)
 c.jobs[#c.jobs+1]={n=o.n,k=o.k,cap=o.cap,serial=e.serial,style=j.style,rate140=RATE[level+1],quote=q,bonus=x,paid=b.economy==true,
  t=now(),fix=fix,extra=j.extra,base=base,cfg=config(e),wear530=o.wear530,call060=o.call060}
 drop(c.offers,o)
 if o.k==3 then c.mail.resto=3 end
 journal(b,"Work order #"..e.serial,stamp().."    /    "..j.who,
  j.vehicle.." engine on the rack. "..(b.economy and (o.k==4 and fmt("Quoted $%d at pickup.",q) or "Diagnosis and repair authorized. Paid at pickup.") or "Sandbox work order, no charge."))
 if freeStand(d) then return onStand(d,#d.rack) end
 return true,fmt("#%d   /   %s dropped off on the rack",e.serial,j.who)
end
-- Previous orders keep their signed quote. Parts here are catalog values,
-- since a part from existing inventory may have cost the shop less.
local function invoice140(j,extra,total)
 local stock=j.parts+(extra and j.extraKey and book(j.extraKey,j.style) or 0)
 return fmt("Invoice $%d / parts at retail $%d / estimated margin $%d before deductions.",total,stock,total-stock)
end
local function deliver(d,c,b,jr)
 local j=job(c,jr.n,jr.k,jr.cap,jr.wear530,jr.call060)
 local r=inspect(d,b,jr)
 if not r.e then return false,"That customer engine is no longer on the rack." end
 if r.slot==0 then return false,"Store #"..jr.serial.." on the rack. Customers collect from storage." end
 if not r.same then return false,"Build differs from the drop-off sheet. Refit the customer's own parts." end
 if r.why then return false,"Check assembly: "..r.why end
 if not r.fixed then return false,FAULTS[keyOf(r.open)].left end
 if not r.intact then return false,"The customer's "..r.group.." show more wear than at drop-off" end
 if not r.oilReady then return false,"Fill engine oil to at least 4.5 qt before pickup" end
 if r.setup then return false,r.setup end
 if not r.proof then return false,"Save a stand sweep of #"..jr.serial.." as it is now" end
 local ok,msg,kept=releaseCustomer(d,r.e,true)
 if ok==false then return false,msg end
 local level=M.level(d)
 local amount=jr.quote+(r.extra and jr.bonus or 0)
 local withheld=jr.paid and retained(c,b,amount) or 0
 if withheld>0 then c.claim080=c.claim080-withheld end
 local paid=jr.paid and pay(b,amount-withheld) or 0
 local missed=jr.extra>0 and not r.extra and jr.base[jr.extra]>=55
 local gain=merit(j,level)+(r.extra and 3 or 0)-(missed and 4 or 0)
 award(b,gain)
 local story=fmt("%s picked it up%s.",j.who,paid>0 and " and paid" or "")
 if jr.paid and jr.k~=4 then story=story.." "..invoice140(j,r.extra,amount) end
 if withheld>0 then story=story..fmt(" $%d to replacement, $%d left.",withheld,c.claim080) end
 if r.extra then story=story.." Approved the extra work on the "..FAULTS[keyOf(jr.extra)].name.."." end
 if missed then story=story.." Two weeks later it came back with a "..FAULTS[keyOf(jr.extra)].name..". Word gets around." end
 if shadetree_stand1000 and shadetree_stand1000.selected(d)==jr.serial then shadetree_stand1000.stop(d) end
 table.remove(d.rack,r.slot)
 drop(c.jobs,jr)
 c.done=min(LIMIT,c.done+1);c.earned=min(LIMIT,c.earned+paid)
 remember(c,fmt("#%d   /   %s",jr.serial,j.who),fmt("Delivered   /   %s   /   rep %+d",paid>0 and "$"..paid or "no charge",gain),story)
 journal(b,"Work order #"..jr.serial,stamp().."    /    "..money(b,paid),story)
 return true,fmt("Delivered #%d   /   %s   /   rep %+d",jr.serial,paid>0 and "+$"..paid or "no charge",gain)
  ..(kept and kept>0 and "   /   Kept "..kept.." worn part"..(kept==1 and "" or "s") or "")
end
-- A Work shortcut identifies the original engine, never a mutable board row.
-- Use exactly the same inspection, release and payment as a normal pickup.
function M.deliver512(d,serial)
 armed=nil
 local b=d and d.business
 local c=b and b.career500
 for _,jr in ipairs(c and c.jobs or {}) do
  if jr.serial==serial and d.serial~=serial then return deliver(d,c,b,jr) end
 end
 return false,"That engine is no longer waiting for pickup."
end
local function giveBack(d,c,b,jr,confirm)
 local j=job(c,jr.n,jr.k,jr.cap,jr.wear530,jr.call060)
 local r=inspect(d,b,jr)
 if r.ready then return false,"Ready for pickup. Deliver the completed engine from Work." end
 if r.slot==0 then return false,"Store #"..jr.serial.." on the rack first" end
 if not r.same or r.why or r.setup or not r.intact then return false,"Put it back together as it came before returning it" end
 local key="return/"..jr.serial
 if confirm~=key then armed=key;return true,"Press again to return #"..jr.serial.." unrepaired. Reputation -6" end
 local ok,msg=releaseCustomer(d,r.e)
 if ok==false then return false,msg end
 award(b,-6)
 if shadetree_stand1000 and shadetree_stand1000.selected(d)==jr.serial then shadetree_stand1000.stop(d) end
 table.remove(d.rack,r.slot)
 drop(c.jobs,jr)
 local story=j.who.." took it back unrepaired and found another shop."
 remember(c,fmt("#%d   /   %s",jr.serial,j.who),"Returned   /   rep -6",story)
 journal(b,"Work order #"..jr.serial,stamp().."    /    Returned",story)
 return true,"Returned #"..jr.serial
end
local function mark(ok,s) return (ok and "✓   " or "✗   ")..s end
local function projected(d)
 return shadetree_stand1000 and shadetree_stand1000.isProjection and shadetree_stand1000.isProjection(d)
end
local function firstOrder(d)
 local c=d.business and d.business.career500
 for _,jr in ipairs(c and c.jobs or {}) do if jr.k==4 then return jr end end
end
function M.visit290(d)
 if not (d and d.business and d.service and shadetree_stand1000) or projected(d) then return end
 local b,c=d.business,d.business.career500
 local jr=firstOrder(d)
 if not jr and (b.careerSlot~=10 or not b.economy or (d.meters806 or 0)<100 or d.service.stage~="vehicle"
   or c and (c.done>0 or #c.jobs>0)) then return end
 local j=job(c or {seed=1},1,4,0)
 local v={stage="offer",customer=j.who,name=j.who.."   /   "..j.vehicle,complaint=j.say,detail=j.aside,
          action="Accept job",quote=jr and jr.quote or quote(j,M.level(d))}
 if jr then
  local e=locate(d,jr.serial)
  if not e then return end
  v.serial,v.stage,v.action=jr.serial,"work","Work on engine"
  v.detail="Use the blue engine stand. Your own car stays together."
  if inspect(d,b,jr).ready then
   v.stage,v.action,v.detail="ready","Deliver","Ignition checked. Return the engine on the laptop to collect payment."
  end
 end
 return v
end

-- Both the stand projection and the main car share this ticket. Old
-- uninstalled "spare290" credits carry over to checkout at the same price.
function M.sponsor510(d,consume)
 local jr=firstOrder(d)
 if not jr or jr.sponsored510 then return false end
 if consume then jr.sponsored510=true;jr.spare290=nil end
 return true
end
local function customer(d)
 local jr=firstOrder(d)
 if jr and jr.serial==d.serial then return jr end
end
function M.bench290(d)
 local c=d.business and d.business.career500
 for _,jr in ipairs(c and c.jobs or {}) do
  if jr.serial==d.serial and jr.k~=4 then return jr end
 end
 if d.yardPrice and projected(d) then return {serial=d.serial,used=true} end
end
-- A loupe is a diagnostic instrument. Studying a removed plug never
-- transforms it into a fresh one or changes the work order.
function M.loupe290(S,eye,f,o)
 if not (o and shadetree_diagnosis and shadetree_diagnosis.tray240) then return end
 if o.model~="plug" or shadetree_diagnosis.tray240(S,eye,f)~="plug" then return end
 local _,face,gap=shadetree_health.loosePlug512(S.data,o)
 if face then
  local tip=shadetree_health.tip512(face)
  local scent=face=="Fouled plug" and "   /   Raw fuel smell" or face=="Oily plug" and "   /   Burnt oil smell" or ""
  return false,fmt("%s   /   %.3f in%s",tip,gap,scent)
 end
end
-- Coach the observed teardown, never the hidden fault index.
local function travelTip(d,S,push)
 local s=d.service
 if not s then return end
 local open=shadetree_assembly.manifold(d)==nil
 local measured,arm,rod,cup=false,false,false,false
 for i=1,16 do
  if not s.covers[i<=8 and 1 or 2] then
   local r=S and S.travel513 and S.travel513[i]
   if r and r.engine==d and r.right-r.left>=720 then measured=true end
   if not s.lifters[i] then cup=true
   elseif not s.rods[i] then rod=true
   elseif not s.rockers[i] then arm=true end
  end
 end
 if cup then return "Hold Alt I on the removed lifter. Compare the cup with another lifter. Order parts on the laptop." end
 if rod then
  if push then return "Set the rod on a flat bench. Aim at it and scroll. Compare the ends with a second rod." end
  if open then return "Follow the pushrod bore into the valley. E lifts the small silver cup. Hold Alt I to press it." end
  local stage=shadetree_assembly.top(d)
  if stage>1 then return "To see the lifters, lift off the air cleaner, carb and intake manifold. Leave the heads on." end
  if stage==1 then return "Release any attached carb lines and linkage. Undo the four 1/2 in nuts, then lift the carb." end
  return "Undo the eight 9/16 in intake bolts. Lift the manifold to see the lifters in the valley."
 end
 if arm then return "Press E at the top of the exposed pushrod. Set it down beside its rocker." end
 if measured then return "Hold Alt I over each rocker nut to compare travel. To check one, loosen its 5/8 in nut, then press E." end
 return FAULTS.lifter.hint
end
local function repairCard(d,jr,S)
 local j=job(d.business.career500,jr.n,jr.k,jr.cap,jr.wear530,jr.call060)
 local function card(a,b) return {title=j.who.."   /   #"..jr.serial,objective=a,tip=b} end
 -- Unlike Rae's tutorial, never mark the failed cylinder or part for the
 -- player. Keep the owner's report visible during diagnosis and teardown.
 local desk="Look under Parts on the laptop. Coming to you shows when it lands."
 -- With the motor open, the observable state of the job must not
 -- change as the player removes a suspect part or tries a spare.
 if not repaired(d,jr) or shadetree_assembly.testFault(d) or not ignitionReady(d) then
  if d.business.mode==1 and (j.keys[1]=="lifter" or j.keys[1]=="pushrod") then return card(j.say,travelTip(d,S,j.keys[1]=="pushrod")) end
  return card(j.say,d.business.mode==1 and j.hint.." "..desk or desk)
 end
 local bonus=j.secondary and stand530.read(d,jr.extra)>28
 if bonus and jr.paid then
  desk=fmt("Optional repair +$%d   /   %s",jr.bonus,desk)
 end
 if d.service.index~=0 then return card("Turn the stand upright.","Use the silver handle to rotate the block.") end
 local x=inspect(d,d.business,jr)
 if x.why then return card(x.why,"Finish reassembly to return the engine.") end
 if x.setup then return card(x.setup,"Check your work before pickup.") end
 if not x.same or not x.intact then return card("Restore the original build.","Check the work order for the drop-off condition.") end
 if not x.oilReady then return card("Check the engine oil.","The dipstick should read at least 4.5 qt for pickup.") end
 if not x.proof then return card("Tab   Work on car   /   Stand sweep","The county wants a matching curve on file.") end
 if bonus then return card("Also reported "..j.secondary..".",jr.paid and fmt("Fix for +$%d or deliver now from Work on the laptop.",jr.bonus) or "Repair it or deliver now from Work on the laptop.") end
 return card("Laptop   /   Work   /   Deliver","Hand back the engine to finish the job and free the bay.")
end
function M.guide290(d,S)
 if S and S.live062 then
  local open=S.live062.open
  return {title="Running on the stand",objective=open and "Compare rocker travel at idle." or "Listen at idle and check the gauges.",
   tip=open and "Use the red STOP button before removing parts." or "Scroll to set RPM or tap the throttle to blip. Red button stops the engine."}
 end
 local jr=customer(d)
 if not jr then
  local other=M.bench290(d)
  if other and other.used then return M.coreGuide320(d) end
  if other then return repairCard(d,other,S) end
  return
 end
 local function card(a,b,k) return {title="Rae's 353   /   Rough idle",objective=a,tip=b,focus=k} end
 local seat=shadetree_assembly.plugSeat(d,4)
 local bad=d.health.damage[60]>12
 local items=d.bay1000 and d.bay1000.items or {}
 local o=S and S.grip10 and items[S.grip10]
 local held=o and o.repair510
 local complaint="It shakes at every light and smells like raw fuel."
 if (bad or not seat) and (d.business.mode or 1)~=1 then
  return card(complaint,"Order replacements under Parts on the laptop.")
 end
 -- Any takeoff can be compared, even one without wear.
 if (held and held.sku==6 and (held.index or held.w>12) or o and o.minor and o.minor.id and o.minor.id:match("^plug%d$")) then
  return card("Compare this tip with its neighbors.","Hold Alt I or aim at the loupe on the red tray to read the gap.","plugLoupe")
 end
 if not seat then
  if held and held.sku==6 and held.w<=12 then return card("E   Start the new plug in hole 4.","At the pulley end of the same head.","plug4") end
  for id,v in pairs(items) do
   local p=v.repair510
   if p and p.sku==6 and not p.index and p.w<=12 then
    local g=card("Pick up the fresh plug.","Fit it in cylinder 4.")
    g.looseKey=id
    return g
   end
  end
  for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
   for _,piece in ipairs(order.pieces) do
    local p=piece.item and piece.item.repair510
    if p and p.sku==6 and p.w<=12 then
     if order.hold510 then return card("Collect the plug at Alder Auto Parts.","Bring the pickup to the blue counter, or resume delivery on the laptop.") end
     local box=order.box and items[order.box]
     if not box then return card("Spark plug on order.","Open Parts on the laptop to see when it lands or wait for it.") end
     if box.haul390 then return card("Unload the spark plug at the garage.","Press E on the box in the pickup bed.") end
     local g=card("Collect the new spark plug.","Scroll down opens the box. Press E to take the plug.")
     g.looseKey=order.box
     return g
    end
   end
  end
  return card("Look for a spark plug under Parts on the laptop.",
    M.sponsor510(d) and "Rae covers one plug. Order here, then wait for it or pick it up at Alder." or "Order a new plug, then wait for it or pick it up at Alder.")
 end
 if bad then
  -- Teach the stroke only after the player chooses a lead to pull.
  for i=1,8 do
   if d.spark.wires[i]==0 then
    local turns=shadetree_assembly.plugSeat(d,i)
    if not turns then return card("Compare tips before buying parts.","Keep track of which plug came from each hole.") end
    if turns>0 then return card("Scroll down to loosen the exposed plug.","Tab   Spark plug socket. Compare the tips before buying a part.") end
    return card("E   Lift out the loose plug.","Keep it in hand for the plug loupe.")
   end
  end
  return card(complaint,"Compare headers with the IR thermometer at idle. Or stop the engine, pull a lead with E and compare plug tips.")
 end
 if seat<3 then return card("Scroll up to seat plug 4.","Use the spark plug socket. Tighten to the third stop.","plug4") end
 if d.spark.wires[4]~=4 then return card("E   Reconnect lead 4.","Aim at the loose boot parked above the plug.","wire4") end
 if not ignitionReady(d) then return card("Check the other plugs and leads.","Seat all eight plugs and match each numbered lead.") end
 if d.bottom.oil<4.5 then return card("Check the engine oil.","The dipstick should read at least 4.5 qt for pickup.") end
 return card("Laptop   /   Work   /   Deliver","Hand back Rae's engine for $"..jr.quote.." and free the bay.")
end

local function work(d,c,b,add)
 local level,title,r,nxt=M.level(d)
 local full=#c.jobs>=bays(level)
 local pickup=false
 local v=M.visit290(d)
 if v and not v.serial then
  add({work511={name=v.customer,pay=v.quote},name=v.name,spec="$"..v.quote.."   /   Engine drop-off",action=v.action,tip=v.complaint,
   lines={v.complaint,v.detail,"The 353 goes on the blue stand. Your car stays intact.",
    "Return it here once it checks out. No dyno run needed."}},
   function() return accept(d,c,b,{n=1,k=4,cap=0}) end)
 elseif v then
  local jr=firstOrder(d)
  local x=inspect(d,b,jr)
  local tip=not x.fixed and v.complaint or not x.proof and "Check that the plugs are tight and the leads are on." or
    not x.same and "Restore the original build." or not x.intact and "Check wear on the "..x.group or
    not x.oilReady and "Check engine oil. Pickup requires 4.5 qt." or x.why or v.detail
  pickup=x.ready
  add({work511={name=v.customer,say=v.complaint,serial=jr.serial,ready=x.ready,due=jr.paid and jr.quote or nil},name=v.name,spec="$"..v.quote.."   /   "..(x.ready and "Ready for pickup" or "Engine #"..v.serial),
   action=x.ready and "Deliver" or "Work on engine",tip=tip,lines={v.complaint,
   mark(x.fixed and x.proof,"Idle checked"),mark(x.proof,"Plugs seated and leads connected"),
   mark(x.same and not x.why and x.intact and x.oilReady,"Complete engine in original condition")}},
   function()
    if x.ready then return deliver(d,c,b,jr) end
    return onStand(d,x.slot)
   end)
  if not x.ready then
   add({name="Return #"..jr.serial.." unrepaired",spec="No payment   /   reputation -6",
    tip="Send it back as it came.",action="Return unrepaired"},function(t) return giveBack(d,c,b,jr,t) end)
  end
 end
 add({name="Shop   /   "..title,spec=fmt("Reputation %d%s",r,nxt and "   /   next level at "..nxt or "   /   top of the trade"),
  tip="Repair the engine on the blue stand. Use Deliver in Work to collect payment and free the bay. Only county jobs require a stand sweep.",
  action="Refresh",lines={fmt("%d of %d engine jobs open",#c.jobs,bays(level)),
   fmt("%d work orders delivered   /   %d private engine sales",c.done,c.sold),fmt("$%d collected from customers",c.earned),
   nxt and fmt("%d more reputation to the next level",nxt-r) or "Every door in town is open."}})
 for _,jr in ipairs(c.jobs) do
  if jr.k~=4 then
  local j=job(c,jr.n,jr.k,jr.cap,jr.wear530,jr.call060)
  local x=inspect(d,b,jr)
  local closed=not x.why and x.e and ignitionReady(x.e)
  local extraDone=closed and x.extra
  local due=jr.quote+(extraDone and jr.bonus or 0)
  local collect=jr.paid and b.economy and min(due-retained(c,b,due),LIMIT-b.cash) or nil
  local lines={j.say,"\""..j.aside.."\"",
   mark(x.slot>0,x.slot>0 and "On the rack for pickup" or "On your stand. Store it on the rack for pickup."),
   mark(x.same,"Same cam, heads, crank, rods, pistons, bore and carb as drop-off"),
   mark(not x.why,x.why and "Not ready: "..x.why or "Assembly complete"),
   mark(closed and x.fixed,closed and "Complaint repaired" or "Reassemble to check the complaint"),
   mark(x.intact,x.intact and "Customer's own parts, no added wear" or "More wear on the "..x.group.." than at drop-off"),
   mark(x.oilReady,"Engine oil at least 4.5 qt"),
   mark(x.proof,x.setup or (jr.k==2 and "County stand sweep on file for this build" or "Plugs, leads and timing checked"))}
  if closed and x.fixed and jr.paid then
   lines[#lines+1]=invoice140(j,extraDone,due)
   if collect then lines[#lines+1]=fmt("Collect $%d at pickup.",collect) end
   lines[#lines+1]=netNote(c,b,due)
  end
  if extraDone then lines[#lines+1]=fmt("+   Extra repair approved: %s   /   +$%d",FAULTS[keyOf(jr.extra)].name,jr.bonus) end
  local resume=freeStand(d) and not x.ready
  if resume then lines[#lines+1]="Order under Parts. Coming to you shows when it lands, or pick it up at Alder Auto Parts." end
  local extra=j.secondary and not extraDone
  local offer=extra and ("Also reported "..j.secondary..". "..(jr.paid and "Extra work authorized." or "Optional repair."))
  if extra then
   if jr.base[jr.extra]>=55 then offer=offer.." Unresolved at pickup costs 4 rep." end
   lines[#lines+1]=offer
  end
  pickup=pickup or x.ready
  add({work511={name=j.who,say=j.say..(j.secondary and " Also reported "..j.secondary.."." or ""),serial=jr.serial,ready=x.ready,due=closed and x.fixed and collect or nil,optional=x.ready and offer or nil},name=fmt("#%d   /   %s   /   %s",jr.serial,j.who,j.vehicle),
   spec=x.ready and fmt("Ready for pickup   /   %s",collect and "$"..collect or "sandbox") or fmt("In the shop   /   %s",collect and "$"..collect or "sandbox"),
   tip=(extra and closed and x.fixed and offer or j.say..(b.mode==1 and "   "..j.hint or "")).."   Shelf stock leaves with the engine.",
   action=resume and "Work on engine" or "Deliver",lines=lines},
   function()
    if resume then return onStand(d,x.slot) end
    return deliver(d,c,b,jr)
   end)
  if extra and x.ready and freeStand(d) then
   add({name=fmt("#%d   /   %s   /   Follow-up",jr.serial,j.who),spec="Optional repair",
    tip=offer,action="Work on engine"},function() return onStand(d,x.slot) end)
  end
  if not x.ready then
   add({name="Return #"..jr.serial.." unrepaired",spec="No payment   /   reputation -6",
    tip="Hand the engine back as it came. The customer will tell people.",action="Return unrepaired"},
    function(t) return giveBack(d,c,b,jr,t) end)
  end
  end
 end
 if full and pickup then return end
 for _,o in ipairs(c.offers) do
  local j=job(c,o.n,o.k,o.cap,o.wear530,o.call060)
  local amount=quote(j,level)
  local payout=amount-retained(c,b,amount)
  local previous
  for _,entry in ipairs(c.log or {}) do
   if entry.name:match(" /   (.+)$")==j.who and entry.spec:find("Delivered",1,true) then
    previous="Returning customer   /   "..entry.name.."   /   "..entry.spec
    break
   end
  end
  local terms=b.economy and "$"..payout or "Sandbox"
  add({work511=not full and {name=j.who,pay=payout,range=terms} or nil,name=j.who.."   /   "..j.vehicle,spec=terms.."   /   "..(o.k==3 and "Restoration" or o.k==2 and "County fleet" or "Diagnosis and repair"),
   tip=j.say,action=full and "Bays full" or "Accept job",
   lines={j.say,"\"" ..j.aside.."\"",b.economy and "Main repair pays "..terms.." at pickup." or "Sandbox work order.",
    fmt("Drops a %s on your %s. %s",DISP[j.style],freeStand(d) and "stand" or "rack",b.economy and "Paid at pickup." or ""),
    o.k==3 and "Restoration premium included." or o.k==2 and "County premium includes a required stand sweep." or "Reported secondary symptoms are authorized for extra pay.",
    amount>payout and fmt("Payout shown after $%d toward your engine replacement balance.",amount-payout) or previous}},
   function() return accept(d,c,b,o) end)
 end
 local waiting=b.economy and c.calls080 and now()>=c.calls080 and now()<c.calls080+120
 add({name=waiting and "Calls pending" or "Pass on these customers",spec=count(c.offers,1).." waiting",
  tip=waiting and "New calls arrive after two minutes. You can still take a job here." or "Give these jobs to another shop and take the next round of calls.",
  action=waiting and "Check calls" or "Pass on these"},
  function()
   if waiting then return false,"No new calls yet. Current customers are still waiting." end
   if b.economy then c.calls080=now() end
   for i=#c.offers,1,-1 do if c.offers[i].k==1 then table.remove(c.offers,i) end end
   roll(d,c)
   return true,"New customers on the board"
  end)
 for _,v in ipairs(c.log) do add({name=v.name,spec=v.spec,tip=v.tip,action="Filed"},function() return true,"Filed work order" end) end
end

-- Classifieds. The engine is generated once from its index: the ad, the call,
-- the bench look and the running test all describe the same hidden truth.
local function listing(c,n,k,wear530)
 local r=rng(c.seed*11+k,n)
 local a={n=n,k=k,faults={}}
 if k==3 then
  a.style,a.honesty,a.seller,a.source=5,2,"Pruett estate, Daggett","machinist's own build"
  a.miles=r(1800,2600)
  a.wear=r(8,14)
  for i,key in ipairs({"spring","plug"}) do
   local f={key=key}
   f.cyl=r(1,8)
   f.sev=r(52,70)+(i-1)*6
   a.faults[i]=f
  end
  a.text="Built by our father, Harlan Pruett, and run in on his own dyno. Stored dry under a sheet since 2011. By appointment, Ted will help you load."
 else
  local yard=k==2
  a.style=yard and (r()<.55 and 3 or 4) or (r()<.68 and 4 or 5)
  a.seller=yard and YARDS[r(1,#YARDS)] or SELLERS[r(1,#SELLERS)]
  local h=r()
  a.honesty=yard and 2 or h<.55 and 1 or h<.8 and 2 or 3
  a.source=SOURCES[r(1,#SOURCES)]
  a.miles=r(28,205)*1000+r(0,999)
  if a.style==5 then a.miles=floor(a.miles*.45) end
  a.wear=max(2,min(75,floor(a.miles/2900)+r(-8,10)+(a.style==5 and 14 or 0)+(yard and 10 or 0)))
  local faults=yard and r(1,2) or (r()<.34 and 0 or r()<.7 and 1 or 2)
  for _=1,faults do
   local f={key=LISTED[r(1,#LISTED)]}
   if wear530 and #a.faults==0 then f.key=stand530.pick(nil,rng(c.seed*37+k,n*19)) end
   f.cyl=r(1,8)
   f.sev=r(stand530.id(f.key,f.cyl,n) and 55 or 30,95)
   if not (a.faults[1] and a.faults[1].key==f.key) then a.faults[#a.faults+1]=f end
  end
  local pitch=r(1,3)
  local term=TERMS[r(1,#TERMS)]
  if yard then a.text=YARDTALK[pitch].." Sold as-is, no returns."
  elseif a.honesty==1 then a.text=WEAR[a.wear<20 and 1 or a.wear<45 and 2 or 3].." "..(a.faults[1] and ADMIT[a.faults[1].key] or HEALTHY[pitch]).." "..term
  elseif a.honesty==2 then a.text=VAGUE[pitch].." "..term
  else a.text=LIES[pitch].." "..term end
 end
 -- Sellers price what they believe or claim. Honest sellers already took
 -- the fault they described off the price.
 local value=offer(a.style==5 and 5 or 4,a.honesty==3 and max(0,a.wear-20) or a.wear)*(.70+r()*.16)
 if a.honesty==1 and a.faults[1] then value=value-(60+a.faults[1].sev*3) end
 if a.honesty==2 then value=value*.88 end
 if a.style==3 then value=value*.78 end
 value=value*(k==2 and .8 or k==3 and .72 or 1)
 a.ask=max(180,min(3400,round5(value+r(-40,40))))
 a.title=k==3 and "Estate sale: 383 stroker, machinist built" or k==2 and fmt("Yard pull: %s from a %s",DISP[a.style],a.source)
  or fmt("%s out of a %s",DISP[a.style],a.source)
 a.mileage=k==3 and fmt("%d mi",a.miles) or a.honesty==1 and fmt("%dk mi",floor(a.miles/1000))
  or a.honesty==3 and fmt("%dk mi",floor(a.miles*.55/1000)) or "miles unknown"
 return a
end
local function seen(f,step) return step>=3 or (step>=2 and BENCHED[f.key]==true) end
local function runs(a) return a.style~=3 and a.k~=2 end
-- Showing a seller what you found brings the price down. A seller caught in a
-- lie comes down further. Reputable mechanics are harder to bluff.
local function asking(a,step,level)
 local off,caught=0,false
 for i,f in ipairs(a.faults) do
  if seen(f,step) and not (a.honesty==1 and i==1) then
   off=off+(60+f.sev*3)*(a.honesty==2 and .6 or 1)
   caught=caught or a.honesty==3
  end
 end
 off=off*(1+.04*level)+(caught and a.ask*.08 or 0)
 return max(150,round5(a.ask-min(off,a.ask*.45)))
end
local function evidence(f,set)
 local line=set[f.key]
 if f.key=="gasket" then return fmt(line,f.cyl<=4 and "driver" or "passenger") end
 if f.key=="bearing" or f.key=="pump" then return fmt(line,max(3,floor(24-f.sev*.2))) end
 if f.key=="cam" then return fmt(line,max(8,floor(19-f.sev*.09))) end
 if f.key=="chain" then return line end
 return fmt(line,f.cyl,floor(150-f.sev*.85))
end
local function call(a)
 if a.k==3 then return "Ted: Dad ran it in on his own dyno in 2011. It hasn't turned since." end
 if a.k==2 then return fmt("Yard office: pulled from a %s. The tag just says ran when parked.",a.source) end
 if a.honesty==1 then
  return fmt("%s: about %dk on it. %s",a.seller,floor(a.miles/1000),a.faults[2] and "Also mentions "..SOFT[a.faults[2].key].." lately." or "Nothing else to mention.")
 end
 if a.honesty==2 then return "Doesn't know the miles. It sat a few years. A dog barks through the whole call." end
 return "Swears it's perfect, then asks twice whether you're bringing cash today."
end
local function notes(a,step)
 local t={}
 if step>=1 then t[#t+1]=call(a) end
 if step>=2 then
  local any=false
  for _,f in ipairs(a.faults) do if BENCHED[f.key] then t[#t+1]=evidence(f,BENCH);any=true end end
  if not any then t[#t+1]="Nothing obvious on the bench. Dipstick, plugs and coolant look ordinary." end
  t[#t+1]=fmt("%s Real mileage looks like %dk.",a.wear<20 and "Clean under the oil cap." or a.wear<45 and "Light varnish under the oil cap."
   or "Black sludge under the oil cap.",floor(a.miles/1000))
 end
 if step>=3 then
  for _,f in ipairs(a.faults) do t[#t+1]=evidence(f,RUN) end
  if #a.faults==0 then t[#t+1]="Even compression, 150 to 158 psi across all eight. Quiet at hot idle." end
 end
 return t
end
-- The yard permits one check before loading. Regenerate the same motor and
-- inspection on every visit, including reloads, until bought or passed on.
local yardTests={"Read plugs","Cut filter","Scope bores"}
local yardStories={
 {"Misses at idle. Sat a winter.","Compare the plugs on the red tray. If they match, compare compression and listen for where a weak cylinder loses its air.","plug","exvalve"},
 {"Oil light on when hot.","Compare hot oil pressure with what the filter caught. Under the pan, check the journals and the oil supply.","bearing","pump"},
 {"Blue smoke. Ran hot last summer.","Compare dry and wet compression. Look at the wall before buying parts. The machine shop can pressure test a suspect block.","rings","bore"},
 {"Old strip motor. Falls flat at speed.","Compare one cylinder's valve gear with the next, by ear and by hand. Check the heads before stripping for spares.","spring","lifter"}
}
local function yardLot(c)
 local n=c.pallet320 or 1
 local r=rng(c.seed*23,n)
 local family=n<=#yardStories and n or r(1,#yardStories)
 local s=yardStories[family]
 local key=s[(n==1 or r(1,2)==1) and 3 or 4]
 local i=r(1,8)
 local a={style=family==4 and 5 or 4,source="Pallet "..n,k=4,seller="Breaker's yard",
  clue=s[1],hint=s[2],wear=r(22,31),price=({325,375,295,975})[family],
  bid=({710,1090,1710,2010})[family],
  faults={{key=key,cyl=i,sev=key=="bore" and 95 or r(72,88)}}}
 -- On later visits a lead fault can mask a second one on the other bank.
 if n>4 then a.price=round5(a.price*(.85+r()*.45)) end
 if n>4 and r(1,3)==1 then
  a.faults[2]={key=family==1 and "bearing" or "plug",cyl=(i+3)%8+1,sev=72}
 end
 local t={"Dry, even plug color.","No metal in the pleats.","Crosshatch still visible."}
 for _,f in ipairs(a.faults) do
  local cylinder="Cylinder "..f.cyl
  if f.key=="plug" then t[1]=cylinder.." has a sooty plug. It smells of raw fuel."
  elseif f.key=="rings" or f.key=="bore" then t[1]=cylinder.." has oil on the plug. It smells burnt."
  elseif f.key=="bearing" then t[2]="Copper glitter in the pleats." end
  if f.key=="bore" then t[3]=cylinder.." has a deep score."
  elseif f.key=="rings" then t[3]=cylinder.." has an oil film but no deep scoring." end
 end
 if n%7==0 then
  a.seized=true
  a.price=195
  a.clue="Oil light came on. Towed off the freeway."
  a.hint="Check the crank and filter. Inspect the journals before booking machine work."
  t[2]="Metal caught in every fold."
  a.bid=max(1500,a.bid)
 end
 a.tests=t
 a.methods=yardTests
 if family==4 then
  a.methods={yardTests[1],yardTests[2],"Check springs"}
  t[3]=key=="spring" and "Weak spring pressure on cylinder "..i.."." or "Springs test even."
 end
 a.evidence=c.check320 and a.methods[c.check320].." / "..t[c.check320] or "Unchecked"
 return a,n
end
local function nextLot(c,n)
 c.pallet320=n%LIMIT+1
 c.check320=nil
end
local function newCore(a,o)
 local cost=0
 for i=1,o.step do cost=cost+STEPS[i][2] end
 return {parts=0,machine=0,checks=cost,bid=a.bid,clue=a.clue or a.text or "",hint=a.hint or "Read plugs, check compression and compare oil pressure before tearing down.",evidence=a.evidence or ""}
end
-- Direct spending while this engine is on the stand. Shared stock and
-- labor are deliberately unpriced, so the offer calls this tracked margin.
function M.charge320(d,amount,name)
 local t=d.core320
 if not (t and d.paid) or amount<=0 then return end
 name=name or ""
 if name:match("^Flatbed") or name:match("^Bought ") or name:match("^Yard ") or name:match(" jug$") or (name:match(" pump$") and name~="Oil pump") then return end
 for _,p in ipairs(shadetree_fleet.products) do if name==p.name then return end end
 t.parts=min(LIMIT,t.parts+amount)
end
function M.basis320(e)
 local t=e.core320
 return (e.yardPrice or 0)+(t and t.parts+t.machine+t.checks or 0)
end
local function validCore(e)
 local t=e.core320
 return t==nil or (type(t)=="table" and int(t.parts,0,LIMIT) and int(t.machine,0,LIMIT) and int(t.checks,0,LIMIT)
  and (t.bid==nil or int(t.bid,1,99999)) and words(t.clue,512) and words(t.hint) and words(t.evidence))
end
local function suspect(e)
 if stand530.suspect(e) then return true end
 for _,v in ipairs(e.health and e.health.damage or {}) do if v>=55 then return true end end
 return false
end
function M.yardCap320(e,value)
 if suspect(e) and e.yardPrice then return min(value,floor(e.yardPrice*.9/5)*5) end
 return min(value,e.core320 and e.core320.bid or value)
end
-- Avoid recomputing a complete dyno curve on every HUD tick. The buyer
-- always requests a fresh comparison when making and accepting an offer.
local guideSample={}
local function currentSheet(e)
 for _,run in ipairs(e.business.runs or {}) do
  if run.serial==e.serial then
   local stamp=now()
   if guideSample.sheet~=run or guideSample.stamp~=stamp then
    local plot=shadetree_dyno.pull(e)
    guideSample={sheet=run,stamp=stamp,matched=plot and proven(e.business,e,plot)}
   end
   return guideSample.matched
  end
 end
end
function M.coreGuide320(e)
 local t=e.core320
 local title="Rebuild #"..e.serial.."   /   $"..M.basis320(e).." invested"
 if suspect(e) then
  local residual=e.yardCondition and shadetree_health.condition(e)>e.yardCondition
  if residual then return {title=title,objective="Check the rest of the engine before selling.",tip="Check plug color and filter debris. A second fault can hold the offer down."} end
  local prefix=t and t.evidence~="" and t.evidence~="Unchecked" and (t.evidence.." ") or ""
  return {title=title,objective=t and t.clue or "Inspect the used engine.",tip=prefix..(e.business.mode==1 and (t and t.hint or "Compare plugs and compression.").." " or "").."Look under Parts on the laptop. Coming to you shows when it lands."}
 end
 if not ignitionReady(e) then return {title=title,objective="Refit the plugs and leads.",tip="Seat each plug to the third stop before reconnecting."} end
 if e.service.index~=0 then return {title=title,objective="Turn the stand upright.",tip="Rotate the block with the silver handle before testing."} end
 if currentSheet(e) then
  return {title=title,objective="Tab   Work on car   /   Return to car",tip=e.paid and "Open Used engines to review the buyer's offer and your margin." or "Sandbox project. Keep the engine or strip it for parts in Used engines."}
 end
 return {title=title,objective="Reassemble and save a stand sweep.",
  tip="Tab for the stand sweep. Return to car, then open Used engines for a private offer."}
end
local function purchase(d,c,b,o,a,price)
 if b.economy and b.cash<price then return false,LOW end
 local ok,msg=shadetree_fleet.buy(d,a.style)
 if not ok then return false,msg end
 local e=d.rack[#d.rack]
 e.projectName=(DISP[a.style].." / "..a.source):sub(1,48)
 local h=shadetree_health.new(e,c.seed*19+o.n*3+o.k,100-a.wear*.55)
 for _,f in ipairs(a.faults) do
  local s=slot(f.key,f.cyl,o.n)
  stand530.seed(e,s,f.sev)
 end
 h.rev=h.rev%2147483646+1
 if a.k==2 then e.bottom.oil,e.bottom.coolant=0,0 end
 if a.seized then e.bottom.wear=100;h.damage[75]=100 end
 e.paid=b.economy==true;e.yardPrice=max(1,price);e.yardCondition=shadetree_health.condition(e)
 e.core320=newCore(a,o)
 if o.k==4 then nextLot(c,o.n) else drop(c.ads,o) end
 if o.k==3 then c.mail.estate=3 end
 local v=pay(b,-price)
 journal(b,e.projectName,stamp().."    /    "..money(b,v),"Bought from "..a.seller..". Stored on the rack as #"..e.serial..".")
 return true,"Stored on rack   /   #"..e.serial.."   /   Choose Work on engine below"
end
-- Spearleaf and Swap meet use the same lot, evidence and invoice. Reading
-- the view never initializes a career or rolls the next jobs.
function M.core064(d)
 if not d or not d.business or projected(d) then return end
 local b=d.business
 if not b.seed then return end
 local c=b.career500 or {seed=(b.seed*31+500)%9999991+1}
 local a,n=yardLot(c)
 a.id,a.checked=n,c.check320
 a.name=DISP[a.style]
 return a
end
function M.counter064(d,id,k)
 local a=M.core064(d)
 if not a or a.id~=id then return false,"Pallet changed. Check the tag." end
 local c,b=state(d)
 if k=="buy" then return purchase(d,c,b,{n=id,k=4,step=0},a,a.price) end
 if k=="pass" then nextLot(c,id);return true,"Next pallet   /   Check the tag" end
 if not int(k,1,3) then return false,"Check the engine" end
 if c.check320 and c.check320~=k then return false,"One bench test per pallet   /   "..a.evidence end
 c.check320=k
 return true,a.methods[k].."   /   "..a.tests[k]
end
local function investigate(c,b,o,a)
 if o.step>=(runs(a) and 3 or 2) then return false,"Nothing more to check before buying" end
 local s=STEPS[o.step+1]
 if b.economy and b.cash<s[2] then return false,LOW end
 o.step=o.step+1
 if s[2]>0 then
  local v=pay(b,-s[2])
  journal(b,"Classifieds   /   "..s[1],stamp().."    /    "..money(b,v),a.title)
 end
 local t=notes(a,o.step)
 return true,t[#t]
end
-- Private buyers pay market value plus a reputation premium, but never more
-- than trade for a motor you have not improved. The same ceiling as Sell.
local function appraise(b,e,level)
 if e.machine700 and e.machine700.order then return nil,"Collect the machine work first" end
 local plot,why=shadetree_dyno.pull(e)
 if not plot then return nil,"Buyers want to hear it run   /   "..(why or "incomplete") end
 local c=shadetree_health.condition(e)
 local value=round5(offer(e.bottom.crankId==4 and 5 or 4,100-c,c>=78)*(1+.03*level))
 value=M.yardCap320(e,value)
 local trade=floor(e.yardPrice*.9/5)*5
 local gain=suspect(e) and 0 or min(1,max(0,c-e.yardCondition)/max(1,min(20,100-e.yardCondition)))
 value=max(0,min(value,trade+floor((value-trade)*gain/5+.5)*5))
 if not proven(b,e,plot) then return nil,"Save a stand sweep of #"..e.serial.." as it is now" end
 return value
end
local function sell(d,c,b,serial,confirm)
 for _,jr in ipairs(c.jobs) do if jr.serial==serial then return false,"This engine belongs to a customer." end end
 local e,i=locate(d,serial)
 if not e or i==0 then return false,"Store the engine on the rack first" end
 if not b.economy or not e.paid then return false,"Cash projects only" end
 local level=M.level(d)
 local price,why=appraise(b,e,level)
 if not price then return false,why end
 local key="sell/"..serial
 if confirm~=key then armed=key;return true,fmt("Press again to sell #%d for $%d. Shelf stock goes with it.",serial,price) end
 if b.cash+price>LIMIT then return false,"Account limit reached" end
 if shadetree_contracts and shadetree_contracts.flip then shadetree_contracts.flip(b,e,price) end
 local gained=shadetree_health.condition(e)-e.yardCondition
 local v=pay(b,price)
 local margin=price-M.basis320(e)
 local story=fmt("Paid $%d plus $%d tracked costs. Sold for $%d. Tracked margin $%d.",e.yardPrice,M.basis320(e)-e.yardPrice,price,margin)
 if margin>0 and gained>=10 then award(b,3);story=story.." Buyers remember a good motor." end
 if shadetree_stand1000 and shadetree_stand1000.selected(d)==serial then shadetree_stand1000.stop(d) end
 table.remove(d.rack,i)
 c.sold=min(LIMIT,c.sold+1)
 remember(c,fmt("#%d   /   %s",serial,e.projectName),fmt("Sold privately   /   $%d",price),story)
 journal(b,"Private sale #"..serial,stamp().."    /    "..money(b,v),story)
 return true,fmt("Sold #%d   /   tracked margin $%d",serial,margin)
end
local function yardRows(d,c,b,add)
 local a,n=yardLot(c)
 local label="Pallet "..n.."   /   "..DISP[a.style]
 add({name=label,spec=fmt("$%d   /   %s",a.price,a.clue),price=a.price,
  tip="Turn this engine by hand at the red cradle beside the salvage booth. Choose one free bench test here or there. The tag and the freight bill cover the same motor.",
  lines={a.evidence,"Buyer budget up to $"..a.bid.." with repairs and a matching sweep.",freeStand(d) and "Choose Work on engine after buying." or "Install your project in the car first to free the stand."},
  action="Buy pallet"},function(confirm)
   if b.economy and b.cash<a.price then return false,LOW end
   local id="pallet/"..n
   if confirm~=id then armed=id;return true,fmt("Press again to buy pallet %d for $%d. %s",n,a.price,a.evidence) end
   return purchase(d,c,b,{n=n,k=4,step=0},a,a.price)
  end)
 for i,method in ipairs(a.methods) do
  add({name="Pallet "..n.."   /   "..method,spec=c.check320 and a.evidence or "Free   /   choose just one",
   tip=b.mode==1 and a.clue.." "..a.hint or a.clue,action=c.check320 and "Read notes" or method},function()
    if not c.check320 then c.check320=i end
    return true,a.methods[c.check320].." / "..a.tests[c.check320]
   end)
 end
 add({name="Pass on pallet "..n,spec="See the next yard motor",tip="Decline this engine and its inspection. The next seller allows one new check.",action="Pass on pallet"},
  function() nextLot(c,n);return true,"New pallet from the yard" end)
end
local function donorRows(d,c,b,add,e,index)
 local serial=e.serial
 local t=e.core320
 local basis=M.basis320(e)
 local costs=t and fmt("$%d paid + $%d checks + $%d parts + $%d machining",e.yardPrice,t.checks,t.parts,t.machine) or "Older project. Only the purchase price is known."
 local label=fmt("#%d   /   %s",serial,e.projectName)
 add({name=label,spec=freeStand(d) and "Used engine   /   stand free" or "Stand occupied",
  tip=freeStand(d) and "Check it with your tools. Look under Parts on the laptop. Coming to you shows when it lands. Save a stand sweep before selling." or "Install your engine in the car first to free the stand.",
  lines={t and t.clue or "Used project",t and t.evidence~="" and t.evidence or "No yard test on file",costs},
  action="Work on engine"},function() return onStand(d,index) end)
 if e.paid and b.economy then
  local price,why=appraise(b,e,M.level(d))
  add({name=label,spec=price and fmt("Buyer $%d   /   margin $%d",price,price-basis) or why,
   tip="Private buyers want proof of repairs. A serious remaining fault caps their offer. Selling includes shelf stock and is permanent.",
   lines={costs,fmt("$%d tracked investment. Excludes labor and pre-owned stock.",basis)},
   action="Sell privately"},function(t) return sell(d,c,b,serial,t) end)
 end
 local seized=e.bottom.wear>=100
 add({name="Strip   /   "..label,spec=seized and "Seized   /   $45 scrap credit" or "Parts   /   $125 scrap credit",
  tip="Retire this engine permanently. Transfer recoverable parts to the active project with their wear. Scrap credit is not cash.",
  lines={seized and "The installed rotating assembly is lost." or "Keep the installed crank, rods and pistons.",costs},
  action="Strip for parts"},function(confirm)
   local key="strip/"..serial
   if confirm~=key then armed=key;return true,"Press again to permanently strip #"..serial.." for parts" end
   local ok,msg=shadetree_fleet.salvage(d,index)
   if ok then journal(b,"Stripped #"..serial,stamp().."   /   Parts recovered",msg) end
   return ok,msg
  end)
end
local function paper(d,c,b,add)
 local level=M.level(d)
 add({name="Barstow Trader   /   Engines",spec=fmt("%d listings   /   %s",#c.ads,b.economy and "$"..b.cash.." on account" or "Sandbox"),
  tip="Call, look and listen before you pay. Search pallet to take a chance on a yard motor. Your used projects are listed below the ads.",
  action="Next paper"},
  function()
   for i=#c.ads,1,-1 do if c.ads[i].k==1 and c.ads[i].step<=1 then table.remove(c.ads,i) end end
   roll(d,c)
   return true,"Fresh listings"
  end)
 for _,o in ipairs(c.ads) do
  local a=listing(c,o.n,o.k,o.wear530)
  local price=asking(a,o.step,level)
  local lines=notes(a,o.step)
  table.insert(lines,1,price<a.ask and fmt("Asking $%d   /   will take $%d after what you found",a.ask,price) or fmt("Asking $%d",a.ask))
  add({name=a.title,spec=fmt("$%d   /   %s   /   %s",price,a.seller,a.mileage),tip=a.text,action="Buy   /   $"..price,price=price,lines=lines},
   function() return purchase(d,c,b,o,a,price) end)
  local top=runs(a) and 3 or 2
  local s=STEPS[o.step+1]
  if o.step>=top then
   add({name="Look closer   /   "..DISP[a.style],spec=o.step>=3 and "Fully checked" or "No running test on a pulled engine",
    tip="Everything you can learn before buying is in the listing notes.",action="No more checks"},
    function() return investigate(c,b,o,a) end)
  else
   add({name="Look closer   /   "..DISP[a.style],spec=s[1]..(s[2]>0 and "   /   $"..s[2] or "   /   free"),tip=s[3],action=s[1],price=s[2]>0 and s[2] or nil},
    function() return investigate(c,b,o,a) end)
  end
 end
 yardRows(d,c,b,add)
 for i,e in ipairs(d.rack or {}) do
  if e.yardPrice then donorRows(d,c,b,add,e,i) end
 end
end

local function letter(c,b,m)
 local s=c.mail[m.key]
 if not m.verb then c.mail[m.key]=1;return true,"Letter filed" end
 if s and s>=2 then return false,"Already accepted" end
 if m.key=="feature" then
  local best=0
  for _,r in ipairs(b.runs or {}) do best=max(best,r.plot.peakHP) end
  if best<300 then return false,fmt("Best saved sweep %.1f hp. The magazine wants 300.",best) end
  local v=pay(b,750)
  c.mail.feature=3
  journal(b,"Hot Rod Garage feature",stamp().."    /    "..money(b,v),"Backyard builders issue. Frame the page.")
  return true,"Feature booked"
 end
 c.mail[m.key]=2
 journal(b,m.from,stamp().."    /    Accepted",m.subject)
 return true,m.done
end
local function mailbox(d,c,b,add)
 local level,title=M.level(d)
 local unread=0
 for _,m in ipairs(MAIL) do if m.level<=level and c.mail[m.key]==nil then unread=unread+1 end end
 add({name="Mailbox",spec=fmt("%d new   /   %s",unread,title),tip="Letters arrive as your reputation grows. Invitations stay open until you accept them.",action="Refresh"})
 for i=#MAIL,1,-1 do
  local m=MAIL[i]
  if m.level<=level then
   local s=c.mail[m.key]
   local status=s==nil and "New" or s==1 and "Read" or s==2 and "Accepted" or "Done"
   add({name=m.from,spec=m.subject.."   /   "..status,tip=m.lines[1],lines=m.lines,
    action=not m.verb and (s and "Filed" or "Mark read") or (s and s>=2) and status or m.verb},
    function() return letter(c,b,m) end)
  end
 end
end

local function build(d,c,b,app)
 local rows,ops={},{}
 local function add(r,op)
  rows[#rows+1]=r
  ops[#ops+1]=op or function() return true,"Up to date" end
 end
 if app==4 then work(d,c,b,add) elseif app==5 then paper(d,c,b,add) else mailbox(d,c,b,add) end
 return rows,ops
end
local function app(n) return n==4 or n==5 or n==6 end
function M.rows(d,n)
 if type(d)~="table" or not app(n) then return {} end
 if projected(d) then return {} end
 local c,b=state(d)
 reconcile(d,c,b)
 roll(d,c)
 return (build(d,c,b,n))
end
-- Rows never reroll here, so the index matches what the player last saw.
function M.buy(d,index,n)
 local confirm=armed
 armed=nil
 if type(d)~="table" or not app(n) or not int(index,1,999) then return false,"Choose a row" end
 if projected(d) then return false,"Tab   Return to car first" end
 local c,b=state(d)
 if reconcile(d,c,b) then return false,"A customer engine left the rack. Check your work orders." end
 local _,ops=build(d,c,b,n)
 if not ops[index] then return false,"Choose a row" end
 return ops[index](confirm)
end

-- Racing shares the same reputation. Positive or negative, clamped at zero.
function M.award(d,n,why)
 if type(d)~="table" or not int(n,-1000,1000) then return false,"Invalid award" end
 local _,b=state(d)
 award(b,n)
 if words(why,100) then journal(b,fmt("Reputation %+d",n),stamp().."    /    "..b.rep500.." rep",why) end
 return true,b.rep500
end
function M.invited(d,key)
 local c=type(d)=="table" and type(d.business)=="table" and d.business.career500
 return type(c)=="table" and type(c.mail)=="table" and (c.mail[key] or 0)>=2
end
-- Deterministic previews of offers and listings, used by tests and tooling.
local function rolled530(set,n,k,cap)
 for _,o in ipairs(set or {}) do if o.n==n and o.k==k and (cap==nil or cap==o.cap) then return o.wear530,o.call060 end end
end
function M.job(d,n,k,cap,wear530)
 local c=state(d)
 local call
 if wear530==nil then
  wear530,call=rolled530(c.jobs,n,k or 1,cap)
  if not wear530 and not call then wear530,call=rolled530(c.offers,n,k or 1,cap) end
 end
 return job(c,n,k or 1,cap or 0,wear530,call)
end
function M.listing(d,n,k,wear530)
 local c=state(d)
 if wear530==nil then wear530=rolled530(c.ads,n,k or 1) end
 return listing(c,n,k or 1,wear530)
end
function M.status(d)
 local level,title,r,nxt=M.level(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business
 local c=b and type(b.career500)=="table" and b.career500
 if not c or type(c.mail)~="table" or type(c.jobs)~="table" then
  local bay=b and b.service600
  return fmt("%s   /   rep %d   /   %s",title,r,bay and bay.job and "Bay 2 busy" or "No active jobs")
 end
 local unread=0
 for _,m in ipairs(MAIL) do if m.level<=level and c.mail[m.key]==nil then unread=unread+1 end end
 -- The service bay holds a car of its own beside the engine jobs.
 local bay=b.service600
 local s=fmt("%s   /   rep %d%s   /   %d of %d bays busy",title,r,nxt and "/"..nxt or "",#c.jobs+(bay and bay.job and 1 or 0),bays(level)+(bay and 1 or 0))
 if unread>0 then s=s..fmt("   /   %d new letter%s",unread,unread>1 and "s" or "") end
 if c.mail.feature==3 then s=s.."   /   Featured in Hot Rod Garage" end
 return s
end

local function stampOk(t) return int(t,0,4102444800) end
local function validCall(o)
 local x=o.call060
 return x==nil or type(x)=="table" and int(x.n,1,LIMIT) and int(x.cust,1,#CUSTOMERS)
  and FAULTS[x.key]~=nil and rotation.voice(x.voice) and (x.detail093==nil or int(x.detail093,1,4))
end
local function validJob(j)
 if type(j)~="table" or not int(j.n,1,LIMIT) or not int(j.k,1,4) or not int(j.cap,0,3) or not int(j.serial,1,LIMIT)
   or (j.sponsored510~=nil and (j.k~=4 or type(j.sponsored510)~="boolean"))
   or (j.spare290~=nil and (j.k~=4 or type(j.spare290)~="boolean"))
   or (j.style~=4 and j.style~=5) or not int(j.quote,0,99999) or not int(j.bonus,0,99999) or type(j.paid)~="boolean"
   or not stampOk(j.t) or not int(j.extra,0,79) or not list(j.fix,4,function(s) return int(s,1,79) or j.wear530 and int(s,80,120) and stand530.key(s)~=nil end) or #j.fix==0
   or not validCall(j) or (j.wear530~=nil and j.wear530~=true)
   or not list(j.base,120,function(x) return type(x)=="number" and x>=0 and x<=100 end)
   or (#j.base~=(j.wear530 and 116 or 79) and not (j.wear530 and #j.base==120)) then return false end
 local g=j.cfg
 if type(g)~="table" or type(g.wet)~="boolean" or not words(g.ind,8) then return false end
 for k,r in pairs(CFG) do if not int(g[k],r[1],r[2]) then return false end end
 return true
end
function M.valid(d)
 if type(d)~="table" then return false end
 if not validCore(d) then return false end
 if d.rack~=nil and type(d.rack)~="table" then return false end
 for _,e in ipairs(d.rack or {}) do if type(e)~="table" or not validCore(e) then return false end end
 local b=d.business
 if b==nil then return true end
 if type(b)~="table" or (b.rep500~=nil and not int(b.rep500,0,LIMIT)) then return false end
 local c=b.career500
 if c==nil then return true end
 if type(c)~="table" or c.v~=1 or not int(c.seed,1,9999999) or not int(c.next,1,LIMIT) then return false end
 if c.claim080~=nil and not int(c.claim080,0,LIMIT) then return false end
 if c.calls080~=nil and not stampOk(c.calls080) then return false end
 if c.pallet320~=nil and not int(c.pallet320,1,LIMIT) then return false end
 if c.check320~=nil and not int(c.check320,1,#yardTests) then return false end
 for _,k in ipairs({"done","sold","earned"}) do if not int(c[k],0,LIMIT) then return false end end
 if not rotation.valid(c) or not list(c.offers,6,function(o) return type(o)=="table" and validCall(o) and (o.wear530==nil or o.wear530==true) and int(o.n,1,LIMIT) and stampOk(o.t) and (o.minute093==nil or int(o.minute093,0,1e10)) and int(o.k,1,3) and int(o.cap,0,3) end)
   or not list(c.ads,8,function(o) return type(o)=="table" and (o.wear530==nil or o.wear530==true) and int(o.n,1,LIMIT) and stampOk(o.t) and (o.minute093==nil or int(o.minute093,0,1e10)) and int(o.k,1,3) and int(o.step,0,3) end)
   or not list(c.jobs,3,validJob)
   or not list(c.log,8,function(v) return type(v)=="table" and words(v.name) and words(v.spec) and words(v.tip) end)
   or type(c.mail)~="table" then return false end
 for k,v in pairs(c.mail) do if not LETTER[k] or not int(v,1,3) then return false end end
 local seen={}
 for _,j in ipairs(c.jobs) do
  if seen[j.serial] then return false end
  seen[j.serial]=true
 end
 return true
end
function M.lab151(d,key,id)
 local c,b=state(d)
 if key=="finish" or key=="cancel" then
  for _,jr in ipairs(c.jobs) do
   if jr.serial==id then
    if key=="finish" then return deliver(d,c,b,jr) end
    return giveBack(d,c,b,jr,"return/"..jr.serial)
   end
  end
  return false,"No matching work order"
 end
 if key~="roll" and not FAULTS[key] then return false,"Unknown complaint" end
 for i=#c.offers,1,-1 do if c.offers[i].k==1 then table.remove(c.offers,i) end end
 if key~="roll" then
  local o=issue530(c,now(),1,3)
  o.call060={n=o.n,key=key,cust=1,voice=rotation.next(c,key)}
  o.fresh060=nil
  table.insert(c.offers,1,o)
 end
 c.calls150=nil
 roll(d,c)
 return true,"Engine board refreshed"
end
return M
