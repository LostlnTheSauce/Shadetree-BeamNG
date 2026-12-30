-- Illustrated supplement for the named workshop. Read-only, no inspection,
-- purchases, automatic tool choices or state changes when reading a page.
local M={}
local function chart(group,id)
 local tool=shadetree_tools1000
 local s=tool.spec(group,id)
 local size=s.size=="flat" and "Screwdriver" or s.size=="5/8 spark" and "5/8 in plug socket" or s.size.." in"
 return size..(tool.critical105(group,id) and "   /   "..tool.lb(s.torque).." ft-lb   •   click" or "")
end

-- 0.99: how things work and how to test them. Every page lists all the usual
-- causes and never looks at the player's engine.
local function theory099(add)
 add("What it needs to run","How it works","firing","Fuel, spark at the right moment, and compression. Take one away and it will not run right. Test for each before you take anything apart.",{
  {"Fuel","Fuel gauge at the regulator. Then look for a wet carb and smell for gas."},
  {"Spark","Spark tester on a plug lead while it cranks. Then check the timing."},
  {"Compression","Compression tester in a plug hole. Compare all eight."},
  {"Which one","All eight cylinders act up: look at what they share. One acts up: look at that cylinder."}
 },"More than one thing can be wrong. Fix what you proved, then test again.")
 add("Tank to cylinder","How it works","fuel","Tank, line, filter, pump, regulator, carb bowl, jets, cylinder. A restriction anywhere shows up downstream.",{
  {"The bowl","A small tank in the carb. A hard pull drains it if the supply is poor."},
  {"Running low","The mix goes lean and rattles, then the car falls flat."},
  {"Fuel gauge","About 5.5 psi at the regulator. Fading on a hard pull means supply."},
  {"Steady gauge","Look past the supply: float, jets, power valve or an air leak."},
  {"Filter and carb","Separate jobs. A filter fills with fuel used, a carb gets dirty with miles."}
 },"Lift at the first rattle and the bowl refills. Holding it there again and again burns pistons.")
 add("Rich and lean","How it works","fuel","Lean is too little gas for the air, rich is too much. The plugs keep a record.",{
  {"Lean","Rattles under load, runs hot, surges. White plug tips."},
  {"Rich","Black smoke, smells of gas, lazy. Black, sooty plug tips."},
  {"Oil","A wet, shiny tip is oil. It comes past rings, a scored bore or a hurt piston."},
  {"Going lean","Small jets, low bowl, weak fuel supply, or air leaking in below the carb."}
 },"A little lean makes good power, which is why racers go close to it. Too lean melts the top of a piston.")
 add("It cranks badly","Symptoms","gauge","Listen to the starter first. How it turns tells you where to begin.",{
  {"Nothing at all","Battery charge, both clips, starter cable, harness."},
  {"Slow or clicking","Low battery, a poor connection, or an engine that is hard to turn."},
  {"Even, no fire","Fuel or spark is missing. Test both."},
  {"Speeds up and slows","Cylinders are not squeezing alike. Compression test. Can be valves, rings, gasket or rocker set too tight."},
  {"Kicks or coughs","Spark at the wrong time. Timing, crossed leads or cam timing."}
 },"Meter at the battery posts: about 12.7 V is full at rest, under 12 V is low.")
 add("It runs badly","Symptoms","gauge","Write down when it happens. Idle, light gas and full throttle use different parts of the engine.",{
  {"Rough at idle","Dead cylinder, air leak, mixture, tight rocker or worn cam."},
  {"Flat at full throttle","Fuel supply, small jets, weak spark, late timing or tired springs."},
  {"Flat everywhere","Late timing, cam a tooth out or low compression."},
  {"Runs hot","Low coolant, stuck thermostat, belt, fan, late timing, lean mix or head gasket."},
  {"Oil light","Shut it off. Check the level, then use the oil gauge."}
 },"Change one thing at a time. If nothing changed, put it back.")
 add("Smoke and noise","Symptoms","cam","Colour tells you what is burning. Rhythm tells you how fast the noisy part moves.",{
  {"Blue smoke","Oil. Rings, bore or a hurt piston."},
  {"White, stays warm","Coolant. Head or intake gasket, or a head that no longer seals. A little steam on a cold start is normal."},
  {"Black smoke","Too much gas. Jets, float, pump shot or idle mixture."},
  {"Light tick","Half engine speed. Rocker, pushrod, lifter or cam. A loose manifold or plug puffs."},
  {"Deep knock","Bottom end. Rod or main bearings. Stop and check oil pressure."}
 },"Rattling only under load is knock. Lift off, then check timing and mixture.")
 add("Find a tick","Testing","cam","Warm engine at idle. Work from the whole engine down to one part.",{
  {"Stethoscope","Listen at each valve cover for the loudest spot, then the sump and timing cover."},
  {"Sharp chuff","That is gas escaping. Look at exhaust bolts and plug seats."},
  {"Under the cover","Turn the crank by hand. Watch for a gap or a rocker that moves less."},
  {"Take it down","Rocker loose? Then pushrod, then lifter, then the cam lobe under it."}
 },"Roll a pushrod on the bench to see a bend. Look at the foot of a lifter for wear.")
 add("Vacuum and air leaks","Testing","gauge","The engine pulls against a closed throttle. Unmetered air makes the idle wander and the mix lean.",{
  {"Healthy, stock cam","About 19 inHg, steady. A bigger cam reads lower."},
  {"Low and steady","Air leak, late timing, or a cam out of step."},
  {"Regular dip","One cylinder. Dead plug, or a valve that does not seal."},
  {"Where is it","Stethoscope along the carb base, intake edge and vacuum hose. Listen for the hiss."}
 },"Tighten first, then test again. A leak that stays needs a gasket or hose.")
 add("Battery or alternator","Testing","gauge","The battery starts the car. The alternator runs it and fills the battery back up.",{
  {"Engine off","Meter on the posts. About 12.7 V full, 12.1 V half, 11.6 V empty."},
  {"Engine running","About 14 V at the posts. Low at idle? Raise the revs and read it again."},
  {"No rise","Meter on the alternator stud. Voltage there but not at the battery means the cable."},
  {"Nothing there","Look at the belt and its tension, then the alternator."}
 },"Charge a flat battery on the bench first. If it goes flat again, look at the charging side.")
 add("Plugs and springs","Testing","piston","Lay parts out in order. The odd one out tells you more than any single part.",{
  {"Plug loupe","Dry and pale is good. Black is gas, wet is oil, chalk white is heat."},
  {"Plug gap","It grows as the tip wears round. A wide gap misses under load."},
  {"Brown stain","A thin brown film is baked oil. That is age, not wear."},
  {"Worn spring","Rough brown over the lower coils, bare rubbed metal above, and it stands shorter."},
  {"Good spring","Same height as its neighbours. A weak one floats at high rpm."}
 },"Stand two parts side by side on the bench to compare height and finish.")
end
function M.extend(d,rows,book)
 local function add(title,kicker,art,intro,lines,tip)
  book[#book+1]={title=title,kicker=kicker,art=art,intro=intro,rows=lines,tip=tip}
 end
 -- 1.9.6: the first four pages are for somebody who has never opened a hood.
 -- Rows with a third value are links to the page of that name.
 local first=rows[1] and rows[1].art805
 if first and d.business and d.business.careerSlot==10 and d.service and d.service.stage=="stand" then
  first.art="stand"
  first.intro="You have a bare block on the blue stand and every stock part in the shop. This book takes you from here to the first start."
  first.rows={
   {"1","Build it in this order. Every step has its own page.","Build order"},
   {"2","Three kinds of bolts need the torque wrench. The rest just get tight.","Torque wrench jobs"},
   {"3","How to pick a tool, change its size and turn a bolt.","Tools & sizes"},
   not d.bottom.crank and {"First job","Press E on the silver crossbar of the blue stand to flip the block over. Then lay in the crankshaft."} or {"First job","Press Esc. It shows the next step for your engine."}
  }
  first.tip="Stuck? Press Esc for your next step. This book is there too, under Build guide."
 elseif first then
  first.rows={
   {"1","How to pick a tool, change its size and turn a bolt.","Tools & sizes"},
   {"2","Three kinds of bolts need the torque wrench. The rest just get tight.","Torque wrench jobs"},
   {"3","The whole engine, in order.","Build order"},
   {"4","It will not start, runs badly, smokes or makes noise.","It cranks badly"},
   {"Next step","Press Esc. It shows what your car needs next."}
  }
  first.tip="This book is also in the Esc menu, under Build guide."
 end
 add("Build order","From bare block to first start","block","Click a step to open its page.",{
  {"1","Block upside down. Crank, five main caps, torque.","From a bare block"},
  {"2","Block upright. Eight pistons in from the top.","Pistons & rods"},
  {"3","Upside down again. Rod caps, torque.","Pistons & rods"},
  {"4","Rear seal, flywheel, oil pump, pan, filter, starter.","Seal the block"},
  {"5","Upright. Cam, gears, chain, front cover, pump.","Set the cam"},
  {"6","Head gaskets, heads, torque. Then the exhaust.","Seat the heads"},
  {"7","Lifters, pushrods, rockers, valve covers.","Follow the lift"},
  {"8","Intake and carburetor.","Seal the intake"},
  {"9","Distributor, coil, plugs and wires.","Trace the leads"},
  {"10","Engine into the car. Mounts and bellhousing.","Into the car"},
  {"11","Fuel line, hoses, cables, battery.","Trace the lines"},
  {"12","Oil, coolant, gas. Start it.","Before first fire"}
 })
 add("Tools & sizes","Your hands","bolt","Look at a bolt. The panel at the bottom shows its name, your tool and how tight it is.",{
  {"Pick a tool","Tab opens the toolbox."},
  {"Change size","Alt Scroll. NO FIT means wrong size. It tells you which one you need."},
  {"Turn it","Scroll up to tighten, down to loosen. Three bars is tight."},
  {"Parts","E picks up, fits and sets down. A part only sits there until you bolt it."},
  {"Look closer","Alt I, held down. Q leans over the engine."}
 },"Will a part not come off? Something is still bolted to it, plugged into it or in front of it.")
 if shadetree_tools1000 then
  add("Bolt sizes","Fasteners","bolt","Pick the matching size with Alt Scroll. Where you see ft-lb, finish with the torque wrench at that number.",{
   {"Main caps",chart("bottom","mainBolt1")},{"Rod caps",chart("bottom","rodBolt1")},
   {"Oil pan",chart("bottom","panBolt1")},{"Head bolts",chart("surgery","bolt1")},
   {"Rocker nuts",chart("service","rocker1")},{"Valve covers",chart("service","bolt1")},
   {"Spark plugs",chart("spark","plug1")}
  },"Undo a torqued bolt with a regular wrench, not the torque wrench.")
  add("Bay hardware","Fasteners","bolt","No torque wrench here. Use the matching size and turn each one until it is tight.",{
   {"Timing cover",chart("service","frontTiming1")},{"Water pump",chart("service","frontPump1")},
   {"Cam gear",chart("service","frontCam1")},{"Balancer",chart("service","frontDamper1")},{"Crank pulley",chart("service","fixauxpulley1")},
   {"Oil pump",chart("bottom","pumpBolt1")},{"Oil pickup",chart("bottom","pickupBolt1")},
   {"Engine mounts",chart("service","mount1")},{"Bellhousing",chart("service","bell1")},
   {"Fuel union",chart("service","fuel")},{"Intake rails",chart("rail",1)},{"Carb nuts",chart("bolt",1)}
  },"Use the screwdriver on the clamps and harness. Turn the air cleaner wing nut by hand.")
 end
 add("Pistons & rods","Short block","piston","Each piston arrives with its rod, pin, rings and bearing. The eight complete units sit together on the center bench.",{
  {"Top side","Flip the block upright after all ten main bolts are torqued."},
  {"Pistons","E lifts one assembly. E seats it in any open bore of the correct size. Repeat for all eight."},
  {"Underneath","Flip the block over. Fit a cap to each rod at the crank journal. Any new cap fits any rod."},
  {"Rod bolts","1/2 in. Finish both on each cap with the torque wrench at 35 ft-lb.","Torque wrench jobs"}
 },"The rack numbers identify assemblies. They do not assign cylinders.")
 add("Seal the block","Short block","oil","The flywheel end faces the stand upright. The timing gears go at the opposite end.",{
  {"Rear","Fit the rear seal around the crank, then seat the flywheel. Fit the front crank seal."},
  {"Sump","Bolt the oil pump to the rear main cap and the pickup bracket to the cap ahead of it. Fit the pan gasket and seat the oil pan. Tighten all eight bolts with 3/8 in."},
  {"Filter","Find the round pad on the side of the block near the flywheel. Seat the white canister."},
  {"Starter","Fit the barrel low on the passenger side beside the flywheel. Use 9/16 in on both ears."}
 },"Fit the starter while you can still see its two bolt heads. The exhaust runs close to them.")
 add("Into the car","Installation","stand","Finish the engine upright. Leave the air cleaner off.",{
  {"Alternator belt","Loop the second belt over the alternator and crank pulley."},
  {"Lift","Press E at the red hoist control to lift, then again to lower."},
  {"Mounts","Use 5/8 in on both rubber mounts under the exhaust ports."},
  {"Back of V8","Use 9/16 in on six bellhousing bolts. Connect the harness by the driver-side head."}
 },"Tap Alt J to lean over the fender. Tap again to stand up.")
 add("Trace the lines","Installation","hose","Follow each loose end to its matching fitting. Start with the fuel union while the cleaner is off.",{
  {"Fuel","5/8 in at the carb. Connect the loose inlet to the brass fitting on the fuel filter."},
  {"Hoses","Screwdriver on the loose ends. Upper to radiator by the cap, lower below alternator."},
  {"Charge lead","Find the ring with the red sleeve at the alternator. Use 1/2 in."},
  {"Starter cable","Follow the thick red cable down the passenger side. Use 1/2 in on the stud."}
 },"Connect the battery last. Check the oil and coolant before starting.")
 add("Compare rocker travel","Diagnosis","stand","Compare two intakes or two exhausts over a full cycle.",{
  {"Get a clear view","Engine off, covers off. Press E on the crank bolt with a 3/4 in wrench."},
  {"Watch a bank","Look along the springs. Scroll two full crank turns. Compare how far each spring compresses."},
  {"Check a reading","Alt I over a rocker reads travel in mm. E releases the crank wrench."},
  {"Check the rod","Remove the rocker. Roll its pushrod on the bench with the wheel. Watch the ends."}
 },"A short stroke has several possible causes. The lifters sit under the intake at the lower ends of the pushrods.")
 add("Automatic service","Transmission","bolt","Compare hot and cold shifts. Check the ATF at the red cap.",{
  {"In the car","Raise the car. Keep the transmission cradle clear. Drain the ATF and loosen all eight pan bolts."},
  {"Inspect","Lift off the pan and look at the sediment. Compare the filter with a clean one."},
  {"On the bench","Remove the transmission. Find the valve body behind the filter. The pump and drum come out the converter end."},
  {"Refill","Fit the filter and pan. Tighten the bolts and drain plug. Add ATF at the red cap."}
 },"New fluid can improve cooling. A worn clutch pack can still slip under load.")
 add("Trace a leak","Diagnosis","hose","Trace a drip back to its highest wet point. Inspect both faces of a loose gasket.",{
  {"Cold test","Engine off. Use the pressure tester at the cold radiator cap. E pumps to 12 psi."},
  {"Gauge falls","Look for wet clamps, split hoses or drops under the pump."},
  {"Hot but holds","Use the IR thermometer. Compare the thermostat housing and lower hose."},
  {"Hose change","Loosen the clamp with a screwdriver. Press E at the bend to lift the hose off."}
 },"Refill and repeat the same test after repair.")
 add("Wet plate kit","Nitrous","hose","A new bottle holds 10 lb. Shot size is the nominal gain in hp.",{
  {"Bottle","Cradle bolts to the trunk floor. Lay the bottle in, scroll its valve 45° to the front, then the clamps."},
  {"Carb flange","Carb off, long studs in. Gasket, plate, gasket, carb. Solenoids, lines and plugs follow."},
  {"Exchange","Reserve on laptop. Valve shut, blue line and clamps loose, bottle out. E at the cradle swaps it."},
  {"Jets","Valve shut. Undo the nut on each tube and press E to swap the jet under it. Match both."}
 },"Arm on the dash. Select Auto WOT or hold Alt B at full throttle above 3000 rpm.")
 add("Service a carb","Fuel","bolt","Stop the engine. Remove the air cleaner and its base.",{
  {"Fuel bowl","3/8 in at four corners. Press E on the body and place it rim up."},
  {"On the bench","Lift the float or front pump. Grip the rim to carry the bowl."},
  {"Compare","Inspect the twin jets, round valve and gasket. Wash both bowl and jets."},
  {"Jet size","With bowl off, scroll on the jets with a screwdriver. Larger runs richer."}
 },"Find the rebuild kit or individual parts under Parts on the laptop.")
 add("Run the stand","Shop equipment","stand","Buy the run stand upgrade on the laptop. Start with an upright engine and enough oil.",{
  {"Connect","Use E on the battery, radiator and red fuel cell below the motor."},
  {"Test","E at the console starts or stops. Scroll there to change rpm."},
  {"Compare","With a cover off, watch the rockers at idle. With both fitted, tap E on the throttle lever to test a quick opening."}
 },"Stop the engine and disconnect all three leads before flipping or lifting.")
 add("Move shop gear","Garage","stand","Use E with empty hands. Look at the object you want to move.",{
  {"Blue stand","Engine upright and off. Use a caster, walk under the crane, E to park."},
  {"Light","Bring it out from Lift, dyno and stand on the laptop. E at the mast. Turn with the wheel."},
  {"Drain pan","Look under the left bench by the jugs. Grab the rim. Aim below the drain."}
 },"Take a pad beside the oil jugs. Lay it on the spill and let it darken before lifting.")
 add("Check wheel play","Running gear","bolt","Lift the wheel. Compare both sides of the car.",{
  {"Wheel","Test at the sides for spin or play. Try the bottom for vertical play."},
  {"Brake","Scroll during a play test to repeat with the brakes applied."},
  {"Linkage","Check the joints for play and split boots. Use 11/16 to trim toe."}
 },"Bleeding in game takes a 3/8 wrench. Fill, scroll down to open, E to pump and scroll up to close.")
 add("Trace a clunk","Driveline","bolt","Start at the back of the driveshaft. Check the joint for play.",{
  {"Remove","Loosen all four strap bolts. Set the shaft down."},
  {"Joints","Use a new U-joint pair on the loose shaft. Replace broken shafts."},
  {"Clutch","Compare the sound with the clutch pedal pressed and released."}
 },"Look for heat marks on the pressure plate if the clutch slips.")
 add("Shop the yard","Used engines","piston","Look for a V8 on a cradle near the red booth at the salvage yard.",{
  {"Block","Press E for lot notes. Scroll the crank to feel for compression."},
  {"Inspect","Choose one free test. Compare the result with the seller's notes."},
  {"Tag","Press E twice to buy. Scroll down twice to pass."}
 },"Bought engines go to your engine rack. Leave room for the next project.")
 add("Visit a seller","MotorMart","stand","Check the dipstick, intake and trunk. Try the key at the windshield and blip the carb.",{
  {"Gauge","Check pedal play at the door and tread at a tire. Scroll to compare."},
  {"Price","Bid at a side mirror. A low offer locks in their counter."},
  {"Haul","Bring a trailer or pay for a flatbed. A reservation ends on exit."}
 },"Unload at home. Stow the cable and press E at the car to pay. Cancel at the trunk.")
 add("Pinging","Fuel","grade","The mixture goes off too early when it is squeezed too hard or too hot. It eats pistons.",{
  {"Boost","Faster pulleys or a higher turbo setting ping sooner."},
  {"Compression","Small chambers squeeze harder. Dished pistons leave room for boost."},
  {"Timing","Less total timing stops it. With boost a few degrees cost no power."},
  {"Heat and mixture","A lean carb and hot intake air make all of it worse."}
 },"Hear metallic rattling when you open the throttle? Lift off before you go looking.")
 add("Fill the tank","Fuel","pump","Open Fuel on the laptop to find a pump or buy a five-gallon jug.",{
  {"Station","Park at the pump, turn off the engine and get out. Face the dispenser."},
  {"Pump","E fills the tank, or as far as your cash goes."},
  {"Jugs","Look behind your car. Take the jug with E. Aim at the rear plate and press E to pour."}
 },"Every pump sells the same gas.")
 add("Read a dyno pull","Tuning","dyno","Record a baseline. Repeat in the same gear after changing one thing. Keep the engine at a similar temperature.",{
  {"Wheel power","The rollers measure power delivered at the tires. Compare roller pulls with other roller pulls."},
  {"Useful range","Check rpm just after a shift. Follow the curve from that point to the next shift."},
  {"Peak vs area","A cam can move the peak higher and leave less power where the gearbox drops you."},
  {"Check the slip","Try another clean pass at Alder. Look for a change in trap speed."}
 },"The drawing is an example. Compare your own measurements on the laptop.")
 add("Read a timeslip","Alder drag strip","slip","Separate what happened at the tree from what happened down the lane. Open Run book to compare two clean runs.",{
  {"Reaction","Time between green and leaving the line. Compare elapsed times separately."},
  {"60 ft","A slow first split can mean wheelspin or a bog. Check wheel slip and RPM together."},
  {"1/8 mile","Compare shifts and acceleration from the launch through the middle of the run."},
  {"1/4 mile","Lower elapsed time wins a solo test. Higher trap speed suggests a stronger finish."}
 },"Change just one setting. If the launch improves, see how much of that lead is still there at the finish.")
 add("Fuel under load","Tuning","duty","Compare measured lambda to target. A higher number means a leaner mixture.",{
  {"Target","Cruising and accelerating hard need different mixtures."},
  {"Duty","The fraction of a cycle the injector stays open. Near 100% there is little time left to add fuel."},
  {"Pressure","Check rail pressure minus boost. A drop under load can leave the injectors short of fuel."},
  {"Knock","Back off. Check mixture, timing and temperature before adding power."}
 },"A carburetor has no injector duty reading. Compare the mixture and fuel pressure instead.")
 theory099(add)
end

-- Keep paging from the wheel, the on-screen buttons and the index identical.
-- Vic's letter remains item 5 for the physical note in Left Out Back.
local contents={
 {"New here? Start here","Start here","Build order","Torque wrench jobs","Tools & sizes","A note from Vic","Bolt sizes","Bay hardware","The factory 353"},
 {"Build the V8","From a bare block","Pistons & rods","Seal the block","Set the cam","Seat the heads","Follow the lift","Seal the intake","Trace the leads"},
 {"Install & start","Into the car","Trace the lines","Battery & charger","Oil & coolant","Before first fire"},
 {"Fuel & tune","Pinging","Fill the tank","Read the carb","Service a carb","Check the curve","Fuel under load","Wet plate kit"},
 {"How it works","What it needs to run","Tank to cylinder","Rich and lean"},
 {"Symptoms","It cranks badly","It runs badly","Smoke and noise"},
 {"Solve a problem","Find a tick","Vacuum and air leaks","Battery or alternator","Plugs and springs","First diagnosis","Won't start","Find a weak hole","Compare rocker travel","Trace a leak","Automatic service","Check wheel play","Trace a clunk"},
 {"Around the shop","Move shop gear","Run the stand","Shop the yard","Visit a seller"},
 {"Test & tune","Read a dyno pull","Read a timeslip"}
}
function M.arrange(rows)
 local sorted,chapters={},{}
 for _,r in ipairs(rows) do if r.art805 then chapters[r.name]=r end end
 for _,group in ipairs(contents) do
  for i=2,#group do
   local r=chapters[group[i]]
   if r then r.section210=group[1];sorted[#sorted+1]=r end
  end
 end
 for _,r in ipairs(rows) do
  if not r.section210 then r.section210="Bench notes";sorted[#sorted+1]=r end
 end
 return sorted
end
return M
