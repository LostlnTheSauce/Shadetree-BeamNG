-- Workshop reference for Shadetree's simulated Gavril 353.
-- Fixed reference data only. Reading a page never inspects the player's engine.
local M={}
-- Named garages: the player picks tool, size and torque. Wheel down loosens, up tightens.
local named={
 [3]={tip="Scroll down loosens, up tightens. Alt C spanner, Alt Scroll size, Alt R tools. Alt V and Alt N / M for torque."},
 [5]={tip="Alt V for the torque wrench, Alt Scroll to 5/8 in, Alt N / M to 65 ft-lb. Scroll up until it clicks."},
 [6]={rows={[4]={"Pivot","5/8 in. Scroll up until all 16 rockers are tight."},[5]={"Valve covers","One gasket per cover. Scroll down on a loose cover to peel it. Fit a gasket to the lip, then tighten four 3/8 in bolts per side."}}},
 [7]={rows={[2]={"Manifold","Alt Scroll to 9/16 in for the eight rail bolts."},[3]={"Carburetor","Match the flange. Alt Scroll to 1/2 in for all four nuts."}}}
}
function M.pages(named1100)
 local book={
  {
   title="The factory 353", kicker="Build sheet", art="block",
   intro="Start with the stock combination. Keep a record of the first clean pull so you can compare each change against it.",
   rows={
    {"Bore x stroke","4.000 x 3.510 in"},
    {"Deck height","9.025 in on an uncut factory block"},
    {"Connecting rods","5.700 in with 1.550 in piston pin height"},
    {"Street baseline","Factory 248 cam, iron heads and two-barrel carb"},
    {"First upgrade","Match the carb flange to the replacement intake."}
   },
   tip="All figures in this book apply only to the simulated Shadetree engine."
  },
  {
   title="From a bare block", kicker="Bottom end", art="block",
   intro="Choose the rotating parts together. A piston can fit the bore and still hit the head if its pin height is wrong.",
   rows={
    {"Check the bore","Both 383 and 408 kits need a 4.030 in bore and clearance."},
    {"Start at the mains","Seat the crank. Fit and tighten every main cap."},
    {"Load the cylinders","Leave the heads off. Fit each piston and rod assembly."},
    {"Close the rods","Fit the matching caps and tighten both bolts on each."},
    {"Finish the rear","Fit the rear seal before the flywheel."}
   },
   tip="Rings, pins and bearings go in with the assemblies. Check crown clearance before committing to a stroker kit."
  },
  {
   title="Torque stops", kicker="Fastener chart", art="torque",
   intro="Only three jobs on this engine need the torque wrench. One pass at the final number is all it takes.",
   rows={
    {"Main caps","65 ft-lb. Center out recommended, either side first."},
    {"Rod caps","35 ft-lb, both bolts on each cap"},
    {"Head bolts","65 ft-lb, 1 to 8 as drawn"},
    {"Wheels, covers, intake","Snug all of them, then tighten criss-cross"},
    {"Loose hardware","Can leak, rattle, wear or come off"}
   },
   tip="Bolts turn in any order and nobody stops you. Anything not listed just needs to be tight."
  },
  {
   title="Set the cam", kicker="Front drive", art="timing",
   intro="Set valve timing before closing the front cover. Moving the distributor changes spark timing only.",
   rows={
    {"Camshaft","Slide in the cam before fitting lifters."},
    {"Sprockets","Either gear can go on as soon as its shaft is in. The chain needs both."},
    {"Timing marks","Chain off. Scroll the cam gear: its dot down, crank dot up."},
    {"Seal the drive","Fit chain, gasket and cover. Dot to dot is #6 compression."},
    {"Finish the front","Tighten the cover. Fit the pump and balancer in either order, then the belt. Turn the center bolt with 3/4 in."}
   },
   tip="One tooth out costs power. Two teeth out prevent firing. Check here if a fresh build cranks without catching."
  },
  {
   title="Seat the heads", kicker="Cylinder heads", art="torque",
   intro="Fit the gasket, then the head. Tighten the bolts in the order they are numbered so the gasket squeezes flat.",
   rows={
    {"Order","1 to 8, the same on both heads. Aim at a bolt to see its number."},
    {"Torque","65 ft-lb. One pass is enough."},
    {"Out of order?","Back all eight off and start over. An uneven head weeps once hot, then loses its gasket."},
    {"Bare castings","Install each valve before its spring."},
    {"Exhaust","Connect the exhaust on both banks."}
   },
   tip="Pulled an end down first? Back all eight off and start over. An uneven head weeps once hot, then loses its gasket."
  },
  {
   title="Follow the lift", kicker="Valve train", art="cam",
   intro="Trace the motion from each cam lobe to the valve. A gap anywhere along that path can leave one cylinder weak.",
   rows={
    {"Lifter","Seat the lifter over the cam lobe."},
    {"Pushrod","With the head fitted, seat the rod on the lifter."},
    {"Rocker arm","Check the spring and seat the arm over the pushrod."},
    {"Pivot","Run it down tight. Repeat for all 16 rockers."},
    {"Valve covers","Seat a gasket inside each cover lip. Fit both covers and tighten all eight bolts."}
   },
   tip="Stand, engine off. Turn the crank until the rocker rests. Scroll its brass screw with the screwdriver to Set. Loose ticks. Too tight leaks compression."
  },
  {
   title="Seal the intake", kicker="Induction", art="stack",
   intro="Build upward from clean head rails. When stripping the intake, work back down from the wing nut.",
   rows={
    {"Gaskets","Fit one on each bank before seating the manifold."},
    {"Manifold","Use the 9/16 in socket on the rail bolts."},
    {"Carburetor","Match the flange. Use a 1/2 in socket on all four nuts."},
    {"Connections","Check the fuel line, throttle and vacuum connection."},
    {"Air cleaner","Base, filter, lid, then three turns on the wing nut."}
   },
   tip="The intake seals the coolant crossover. Forget a gasket and coolant runs into the oil. Milky oil has to be changed."
  },
  {
   title="Trace the leads", kicker="Ignition", art="firing",
   intro="Scroll the 3/4 in crank bolt one turn after aligning the dots for #1 compression. Two turns complete a cycle. Read towers clockwise from the gold lug.",
   rows={
    {"Bank labels","Cylinders 1 through 4, then 5 through 8 on the other bank."},
    {"Firing sequence","1   5   4   2   6   3   7   8"},
    {"Distributor","At #1 compression, the rotor points to the gold lug. Scroll the exposed rotor to zero."},
    {"Coil and plugs","Fit the coil and all eight plugs."},
    {"Lead routing","Lead 1 goes to plug 1, lead 2 to plug 2, and so on."}
   },
   tip="For a steady miss, compare header temperatures. Trace the lead on the coolest cylinder before replacing parts."
  },
  {
   title="Before first fire", kicker="Oil and coolant", art="oil",
   intro="Close the oil system from the inside out. Check the coolant jacket separately before filling either circuit.",
   rows={
    {"Inside the sump","Bolt up the oil pump and pickup before the pan."},
    {"Seal the sump","Fit the filter, pan gasket and pan. Tighten all eight bolts."},
    {"Engine oil","Full capacity is 5 US quarts."},
    {"Coolant","Check the water pump, heads and intake. Fill to 100%."},
    {"Back in the car","Check fuel, coolant, harness, gearbox and both mounts."}
   },
   tip="Watch the gauges after startup. Shut down if oil pressure falls away or steam appears. Recheck levels and seals."
  },
  {
   title="Read the carb", kicker="Fuel settings", art="fuel",
   intro="Begin with the workshop defaults. Change one circuit at a time and repeat the same throttle movement after each change.",
   rows={
    {"Idle mixture","1.5 turns. Turn out to richen."},
    {"Primary jets","#68. Larger jets add fuel at cruise and under load."},
    {"Secondary jets","#74. Only active on a four-barrel."},
    {"Power valve","6.5 inHg. A higher number brings enrichment in sooner."},
    {"Pump shot","30 cc. Too much can cause a stumble on sudden throttle."}
   },
   tip="Check fuel pressure at the regulator under load. A falling supply can mimic small jets."
  },
  {
   title="Check the curve", kicker="Spark advance", art="timing",
   intro="Use the timing light at the balancer pointer. Compare the reading at idle and as speed rises. These are the stock settings.",
   rows={
    {"Initial advance","10 degrees before top dead centre"},
    {"Mechanical travel","24 degrees added by 3,200 rpm"},
    {"Full mechanical","34 degrees including the initial setting"},
    {"Vacuum advance","10 degrees extra at light load. Drops out at full throttle."},
    {"Knock under load","Ease off. Check fuel grade and how early advance comes in."}
   },
   tip="A larger cam can move the useful power higher. Compare the curve at the rpm you use coming out of a turn."
  },
  {
   title="Won't start", kicker="Test cart", art="gauge",
   intro="Listen as you turn the key. After a carb swap, give the pump a moment to refill the bowl while cranking.",
   rows={
    {"Silence","Check both 1/2 in battery clamps, the harness and starter cable."},
    {"Clicks or drags","Read the battery posts. Try the orange charger."},
    {"Spins freely","Check fuel pressure, coil, cap, rotor and plug leads."},
    {"Kicks or pops","Check initial timing. The stock 353 uses 10° BTDC."},
    {"Starts, then taps","Check oil pressure. Switch off if it stays low."}
   },
   tip="No fuel pressure? Trace the line from filter to pump to carb. After a rebuild, check valve timing."
  },
  {
   title="Find a weak hole", kicker="Test cart", art="gauge",
   intro="Compare cylinders under the same conditions. Use a second test to confirm what you hear before ordering parts.",
   rows={
    {"Uneven idle","Watch plenum vacuum for a repeating dip."},
    {"Cold header tube","Compare all eight tubes at the same rpm with the IR tool."},
    {"Rocker tick","Use the stethoscope to find the loudest rocker pair."},
    {"Low compression","Engine off, plug out. Compare with the next cylinder."},
    {"Leak-down","Follow the escaping air to the intake, exhaust or crankcase."}
   },
   tip="A long cam can lower steady idle vacuum across the engine. A rhythmic drop points to an individual cylinder."
  }
 }
 if named1100 then
  for i,o in pairs(named) do
   local p=book[i]
   p.tip=o.tip or p.tip
   for j,r in pairs(o.rows or {}) do p.rows[j]={r[1],r[2]} end
  end
 end
 return book
end
return M
