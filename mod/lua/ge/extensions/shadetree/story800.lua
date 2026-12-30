-- Story cards for the starting files and a quiet notebook guide.
-- Read only: nothing here writes to the save.
local M={}
local customer=extensions and require("stgGuide091") or dofile("mod/lua/common/stgGuide091.lua")
local fmt=string.format
local function t(x) return type(x)=="table" and x or nil end
local function n(x,default) return type(x)=="number" and x or default end
local function words(x,default) return type(x)=="string" and x:match("%S") and x or default end

-- story index matches scenarios.lua profiles. %s is the player, %c the car.
local STORIES={
 {title="The Garage",subtitle="Your existing workshop",spot="office",car="the 353",
  intro="The radio still hums on the bench. Your tools are where you left them, and %c is waiting under the lamp.",
  objective="Open the notebook at the laptop and pick up where you left off.",
  tip="Nothing here is on the clock. Wander the rack before you spend a dollar."},
 {title="Ran When Parked",subtitle="Diagnosis",spot="nose",car="the Barstow",
  intro="The seller swore it fired last winter. The tyres say otherwise. %s, the truth is under the hood.",
  objective="Pop the hood and see what it does when you turn the key.",
  tip="Test before you buy anything. The shop manual explains each test."},
 {title="Project Car",subtitle="Assembly",spot="stand",car="the project",
  intro="Someone got halfway and lost heart. A rolling shell, a 353 long block on the stand and a box of good intentions.",
  objective="Walk to the engine stand and fit the intake and carb to the long block.",
  tip="Fill the cooling system only once the engine is in and the hoses are on."},
 {title="Basket Case",subtitle="Full rebuild",spot="stand",car="the 353",
  intro="A bare casting, a rotating kit and two naked heads. Every number in this engine will be one you checked, %s.",
  objective="At the stand, turn the block over and lay the crankshaft in its main saddles.",
  tip="Measure before you torque. A clean bore and the right clearance beat a fat cam every time."},
 {title="Rough Runner",subtitle="Street",spot="door",car="the Barstow",
  intro="It starts, but it doesn't run worth a damn. Something in there is wrong, %s, maybe more than one thing. Find it, fix it, then take it to the strip and race it.",
  objective="Open Tab > Work on car > Test start. Listen at idle, then try Blip throttle. Does it smooth out or stumble?",
  tip="Choose Stop V8 before working. The manual beside the laptop has a page called It runs badly. Try one change and listen again."},
 {title="Sandbox",subtitle="Open workshop",spot="office",car="the car",
  intro="No bills, no landlord, no seller lying about the mileage. Just a running car and an open parts book.",
  objective="Walk to the laptop on the right wall bench, press E and open MotorMart.",
  tip="Orders are free here. Swap freely and compare runs on the dyno."},
 {title="Bare Shell",subtitle="Free build",spot="stand",car="the shell",
  intro="A painted shell on the lift and a bare 353 on the stand. Everything else is on the shelf, still in its box.",
  objective="Start at the stand with the crank, or roll under the lift and hang the running gear first.",
  tip="Brakes and tyres are loose too. Nothing leaves the bay on bare hubs."},
 {title="Uncle Vic's Barstow",subtitle="Revival",spot="nose",car="Uncle Vic's Barstow",
  intro="Nine years behind the shop. Vic always said it would outlast him, and it did. The town still asks about it, %s.",
  objective="Open the hood of %c. Loosen the black clamp first, then red, with a 1/2 in wrench. Press E on the yellow dipstick ring to check the oil.",
  tip="Nine years is a long time for oil, coolant, gas and a battery. Look before you turn the key."},
 {title="Shop Truck",subtitle="Buy a project",spot="truck",car="the shop truck",
  intro="Three thousand two hundred dollars, a tired shop truck and an empty bay. Somewhere out there is the right car, %s.",
  objective="Climb into the shop truck and browse MotorMart for your first project.",
  tip="Inspect before you pay. A cheap car with a bad block is the most expensive car on the list."},
 {title="From Scratch",subtitle="Build your own 353",spot="stand",car="the Barstow",
  intro="The last owner stripped the V8 and ran out of weekends. Every stock part is here, %s. You get to hear it fire for the first time.",
  objective="Find the silver crossbar on the blue stand in front of you. Press E on it to flip the bare block upside down.",
  tip="Start at the center workbench under the torque chart. Read Shop Notes or press Esc for your next step."},
}
M.stories=STORIES

local function fill(s,player,car)
 return (s:gsub("%%([sc])",function(k) return k=="s" and player or car end))
end
function M.get(story,player,name)
 local s=STORIES[story] or STORIES[1]
 player=words(player,"friend")
 local car=words(name,s.car)
 return {title=s.title,subtitle=s.subtitle,intro=fill(s.intro,player,car),
  objective=fill(s.objective,player,car),tip=fill(s.tip,player,car),spot=s.spot}
end

-- Guide ---------------------------------------------------------------------
local function say(title,objective,tip,focus) return {title=title,objective=objective,tip=tip,focus=focus} end
local function bellTip(i)
 local row=({"upper","middle","lower"})[(i-1)%3+1]
 return "9/16 in spanner. Look up from the transmission toward the engine. "..(i<=3 and "Driver" or "Passenger").." side, "..row.." bolt."
end
-- 0.99: the notebook never reads a hidden fault. It lists unfinished work the
-- player can see and, from start155, what they noticed themselves.
local LINK={coolant="the coolant hoses",harness="the engine harness",gearbox="the bellhousing"}
local function career(d)
 local b=t(d.business)
 local c=b and t(b.career700)
 if not c then return end
 if c.truck~=nil then
  return say("Find a project","Take the shop truck out and browse MotorMart.","Inspect before you pay.")
 end
end
local function service(d)
 local s=t(d.service)
 if not s then return end
 if s.stage=="hoist" then
  return say("Engine on the crane","Lower the engine onto the stand or into the bay.","Never leave it hanging overnight.")
 end
 if s.stage=="vehicle" then
  local m=t(s.mounts)
  if m and (n(m[1],3)<3 or n(m[2],3)<3) then
   return say("Mounts loose","Tighten both engine mounts.","Loose mounts let the engine walk under load.")
  end
  local l=t(s.links)
  if l then
   for _,k in ipairs({"gearbox","harness"}) do
    if l[k]==false then return say("Connection open","Connect "..LINK[k]..".","Work around the engine before you reach for the key.") end
   end
  end
 end
end
local function loose230(d,w)
 local id="unit_auxBelt"
 if w and w.grip10==id then
  return say("Front drive","E   Loop the alternator belt over both pulleys.",
   "Slacken the pivot and adjuster. Aim from the alternator to the outer crank groove.","auxbelt230")
 end
 local v=d.bay1000 and d.bay1000.items[id]
 local where=v and v.z<.1 and "Check the shop floor." or v and math.abs(v.y-6.97)<.34 and (v.x<0 and "Check the left rear shelf." or "Check the right rear shelf.") or "Pick it up where you left it."
 local g=say("Front drive","E   Pick up the alternator belt.",where)
 g.looseKey=id
 return g
end
local function engine(d)
 local tp=t(d.top)
 local h=tp and t(tp.head)
 if h and (n(h[1],1)==0 or n(h[2],1)==0) then
  return say("Heads off","Fit both cylinder heads and torque them down.","Fresh head gaskets, clean decks.")
 end
 local s=t(d.spark)
 if s then
  for _,k in ipairs({"coil","dist","rotor","cap"}) do
   if s[k]==false then
    local part=({coil="coil",dist="distributor",rotor="rotor",cap="distributor cap"})[k]
    return say("Ignition apart",fmt("Fit the %s.",part),"Coil, distributor, rotor, cap, then the leads.")
   end
  end
 end
end
local function lines099(d)
 local l=t(d.links)
 if l and l.pump==false then return say("Fuel pump","Fit the fuel pump beside the timing cover.","The fuel line comes with it. Use 1/2 in on both bolts.") end
end
local function tuneup(d)
 local rack=t(d.rack)
 if rack and next(rack) then return say("Engine on the rack","A complete engine is stored on the rack.","Swap it at the stand or salvage it at the laptop.") end
 local b=t(d.business)
 local cart=b and t(b.cart)
 if d.parcel or n(d.delivery,0)>0 or n(d.ship,0)>0 then
  if n(d.eta,0)>os.time() then return say("Order in transit","Your parcel is on its way.","Keep building while you wait.") end
  return say("Parcel ready","Press E at the delivery box.","Check the contents before fitting the parts.")
 end
 if cart and next(cart) then return say("Cart","Items in your cart. Send the order from the laptop.","Check fit and cost before you buy.") end
end
local function missed(a,want)
 for i,x in ipairs(a) do if x~=want then return i end end
end
-- These assemblies are indexed by bank from the flywheel forward.
-- Keep row lengths at the engine definition, not in the interaction text.
local function seat220(index,row)
 local slot=(index-1)%row+1
 local bank=math.floor((index-1)/row)+1
 return fmt("Bank %d, %s.",bank,slot==1 and "flywheel end" or slot==row and "pulley end" or fmt("position %d from the flywheel",slot))
end
local function tighten(name,a,size,nm)
 local j=missed(a,3)
 if j then
  local n=0
  for _,v in ipairs(a) do if v==3 then n=n+1 end end
  local tip=({["Fuel pump bolts"]="The raised silver bracket beside the water pump.",["Engine mounts"]="Look below each exhaust manifold.",["Starter bolts"]="On the two ears by the flywheel.",["Water pump"]="Follow the casting behind the fan hub.",["Timing cover"]="Work around the perimeter of the black cover.",["Fan bolts"]="On the round hub at the center of the blades.",["Alternator bolts"]="One on each silver mounting ear.",["Intake rails"]="Follow both outside edges of the intake.",["Carb nuts"]="One at each corner of the carburetor."})[name]
  if name=="Rocker nuts" then tip=seat220(j,#a/2)
  elseif name=="Valve covers" then tip=fmt("Bank %d, %s end.",math.ceil(j/(#a/2)),(j-1)%(#a/2)<#a/4 and "flywheel" or "pulley")
  elseif name=="Oil pan" then tip="Follow the silver bolt heads around the pan lip." end
  local fastener=(name=="Carb nuts" or name=="Rocker nuts") and "nut" or "bolt"
  local action=say(name,fmt("Tighten %s %d   /   %s in",fastener,j,size),
   nm and fmt("Tab   Click torque wrench at %d ft-lb. Alt Scroll changes size, Alt N / M the setting. Scroll up to the click.",shadetree_tools1000 and shadetree_tools1000.lb(nm) or nm)
    or (tip and tip.." " or "").."Use the spanner. Scroll up until all three marks fill.")
  action.progress=fmt("%d of %d secured",n,#a)
  return action
 end
end
local function front(d,name,stem,count,size)
 local a={}
 for i=1,count do a[i]=d.top.front1100 and d.top.front1100[stem..i] or d.bay1000 and d.bay1000.stops120 and d.bay1000.stops120[stem..i] or 3 end
 local action=tighten(name,a,size)
 if action then action.focus=stem..missed(a,3) end
 return action
end
-- Only an engine that was just built and never filled. A level that drops
-- later is for the dipstick and the radiator cap to tell.
local function fluid130(d)
 local b=d.bottom
 local h=t(d.health)
 if h and h.felt099 then return end
 local moved=d.business and d.business.spots350 or {}
 if b.oil<.5 then return say("Fill the oil","Pour in 5 qt at the gold oil cap.",
 (moved.oilJug and "E takes the black jug where you left it." or "E takes the black jug from under the left bench.").." E at the funnel pours. E stops the flow.") end
 if b.coolant<5 then return say("Fill the coolant",moved.coolantJug and "Take the blue jug where you left it with E." or "Take the blue jug from under the left bench with E.",
 "Aim at the funnel on the blue and silver radiator cap. Press E to pour.") end
end
local function revived(d)
 local s=d.systems
 if shadetree_battery130 and shadetree_battery130.guide then
  local b=shadetree_battery130.guide(d)
  if b then return b end
 end
 if s.fitted.fuelFilter==0 then
  if s.element then return say("New element","Press E on the empty filter mount with free hands.","Pick up the filter again after changing its element.") end
  return say("Fuel filter","Bring the filter back to the mount and press E.","Connect the inlet last.")
 end
 if shadetree_systems.twist183(d)<3 then return say("Fuel filter","Scroll up on the filter to screw it on by hand.","Connect the inlet last.") end
 if not s.links.feed then return say("Fuel inlet","Reconnect the line to the filter with E.","Check for a secure connection.") end
 if not d.links.vacuum then return say("Carb hoses","Look over each hose around the carb. Press E at any open end.","Lift the cleaner to expose the carb. Use empty hands and scroll down on the wing nut.") end
end
-- w is the optional live workshop state. Without it the card assumes free hands.
local function scratch(d,w)
 local b,s,t,sy,a=d.bottom,d.service,d.top,d.systems,d.aux
 local v,issue=s.stage
 if v=="hoist" then
  if s.toCar130 then return say("On the chains","Press E on the red hoist control beside the stand to lower the engine into the car.","Changed your mind? Press E on either black grip on the stand to return it.") end
  return say("Engine out","Press E on the red hoist control to set the V8 on the stand.","Free your hands first.")
 end
 if v=="stand" then
  -- The crossbar refuses to turn while anything is in hand (stand.handle130).
  local full=w and (w.carry or w.grip10 or w.hand)
  local function flip(to)
   return say("Blue engine stand",(full and "Set down what you are holding. Then press E" or "Press E").." on the silver crossbar to flip the block "..to..".",
    full and "The stand will not turn with full hands." or "The crossbar grip sticks out behind the upright post. Each press turns the block 180°.")
  end
  local right="E   Take from the right rear shelf, beside the blue engine stand. E   Fit it on the block."
  local left="E   Take from the left rear shelf. E   Fit it on the engine."
  local main=d.bay1000 and d.bay1000.buildBench142
  if not b.crank or missed(b.main,true) or missed(b.mainBolt,3) then
   if s.index==0 then return flip("upside down") end
   if not b.crank then return say("Crankshaft","Lift the crank with E. Press E between the five main saddles.",main and "Center workbench, just in front of the numbered pistons." or "Look for the long black mat beside the orange charger on the left bench.") end
   local i=missed(b.main,true)
   if i then
    -- Main caps are numbered. The player can start with any open seat.
    local held=w and w.grip10 and d.bay1000 and d.bay1000.items[w.grip10]
    local m=held and held.minor
    local cap=m and m.kind=="shortblock" and tonumber(m.id:match("^main([1-5])$"))
    if cap and not b.main[cap] then
     return say("Main caps",fmt("Fit main cap %d of 5 over the crank journals.",cap),
      "In hand   /   Press E at the matching seat on the crank.",m.id)
    end
    return say("Main caps",fmt("Fit main cap %d of 5 over the crank journals.",i),right)
   end
   return tighten("Main bolts",b.mainBolt,"5/8",90)
  end
  for i=1,8 do
   if not b.piston[i] then
    if s.index~=0 then return flip("upright") end
    return say("Piston and rod","E   Take any assembly. Fit it in any empty bore.",
     "Look under PISTONS on the center workbench. Rack numbers only identify the parts.")
   end
  end
  if not b.pan or missed(b.panBolt,3) then
   if s.index==0 then return flip("upside down") end
   local i=missed(b.rodCap,true)
   if i then return say("Rod caps",fmt("Fit rod cap %d of 8. Any cap fits any rod on the crank.",i),right) end
   issue=tighten("Rod bolts",b.rodBolt,"1/2",45)
   if issue then return issue end
   for _,q in ipairs({{"rearSeal","rear crank seal"},{"flywheel","flywheel"},{"frontSeal","front crank seal"},{"pump","oil pump"," under the rear main cap. Two 9/16 in bolts hold it"},{"pickup","oil pickup"," to the pump. One 1/2 in bolt holds its bracket"},{"panSeal","oil pan gasket"},{"pan","oil pan"}}) do
    if not b[q[1]] then return say("Lower end","Fit the "..q[2]..(q[3] or "")..".",main and q[1]:find("Seal") and q[1]~="panSeal" and "Look beside the crankshaft on the right end of the center workbench." or right) end
   end
   return tighten("Oil pan",b.panBolt,"3/8")
  end
  if not b.filter then
   return say("Lower end","Fit the oil filter.","Pick up the white canister from the shelves or order a spin-on oil filter. Fit it to the round pad near the flywheel end of the block.")
  elseif (b.filterTurns090 or 3)<3 then
   return say("Oil filter","Seat the filter by hand.","Aim at the white canister. Scroll up to seat it.")
  end
  -- Get the starter ears in the open before the exhaust wraps around them.
  if a and a.fitted.starter==0 then
   return say("Starter motor","E   Fit the starter beside the flywheel.", "Take it from the right shelf. Aim low on the passenger side, at the back of the block.","auxstarter")
  end
  issue=front(d,"Starter bolts","fixauxstarter",2,"9/16")
  if issue then
   issue.tip="9/16 in spanner. Look back toward the flywheel along the starter barrel and scroll up on both silver bolts."
   return issue
  end
  if s.index~=0 then return flip("upright") end
  if t.cam==0 then return say("Camshaft",main and "Lift the lobed shaft at the front of the center workbench." or "E   Take the long lobed shaft from the parts bench.","Slide it into the bore above the crank at the front of the block with E.") end
  for _,q in ipairs({{"crankgear","crank gear"},{"camgear","cam gear"},{"chain","timing chain"},{"seal","timing cover gasket"},{"cover","timing cover"},{"balancer","balancer"},{"pump","water pump"},{"belt","inner water pump belt"}}) do
   if q[1]=="chain" and shadetree_phase260 then
    if not t.chain and d.bottom.angle%360~=shadetree_phase260.profile.dots then
     return say("Crank dot","Turn the small gear's gold dot to 12 o'clock.","3/4 in spanner. Scroll the crank snout until the dot points straight up.","turn")
    elseif not t.chain and t.offset~=0 then
     return say("Cam dot","Scroll the large gear until its gold dot points down.","The two dots should face each other before you fit the chain.","camgear")
    elseif not t.chain then
     return say("Front drive","Fit the timing chain over both gears.",right.." Gold dots face each other at #6 compression.","chain")
    end
   end
   if q[1]=="seal" and not t.cover and not t.seal then
    return say("Front drive","Fit the timing cover gasket at the front of the block.",
     "Three 1/2 in bolts hold the cam gear under it. Pick up the thin gasket from the right shelf. Press E over the chain.")
   end
   if not t[q[1]] and q[1]~="seal" then return say("Front drive","Fit the "..q[2].." at the front of the block."..(q[1]=="balancer" and " One 3/4 in bolt in the middle holds it." or ""),right) end
   if q[1]=="cover" then issue=front(d,"Timing cover","frontTiming",8,"7/16")
   elseif q[1]=="pump" then issue=front(d,"Water pump","frontPump",4,"9/16") end
   if issue then return issue end
  end
  for i=1,2 do
   if t.head[i]==0 then
    local H=shadetree_heads1000
    for j=1,8 do
     if H and not H.has(d,i,j,"spring") then
      if shadetree_heads160 and shadetree_heads160.quick(d) then
       return say("Head bench",fmt("Bank %d   /   Fit the %s row.",i,H.has(d,i,j,"valve") and "spring" or "valve"),
        "E on an empty position under HEADS. Seat the valves first, then fit the springs.")
      end
      return say("Head bench",fmt("Bank %d   /   Fit %s %d of 8.",i,H.has(d,i,j,"valve") and "spring" or "valve",j),
       "E at each valve seat, then E for its spring. For whole rows, use Parts, Head bench, Quick assembly on the laptop.")
     end
    end
    if not t.gasket[i] then return say("Head gasket","Lay the head gasket on bank "..i..".",main and "The two thin sheets lie between the heads and the numbered piston rack." or left) end
    return say("Head "..i,"E   Lift the assembled head from the center workbench.","E at the gasket to lower the casting onto the block.")
   end
   local j=shadetree_top.nextBolt(t,i)
   if j then return say("Head bolts",fmt("Bank %d   /   Torque all eight bolts.",i),"Tab   5/8 in torque wrench at 65 ft-lb. One pass, bolt 1 to bolt 8. The shop manual has the drawing under Seat the heads.") end
   if not t.exhaust[i] then return say("Exhaust","Fit the cast manifold on the outside of bank "..i..".",left) end
   issue=front(d,"Exhaust bolts / bank "..i,"fixexhaust"..i,4,"9/16")
   if issue then return issue end
  end
  for i=1,16 do
   local name=not s.lifters[i] and "lifter" or not s.rods[i] and "pushrod" or not s.rockers[i] and "rocker"
   if name then
    local tip=name=="lifter" and "Look between the heads for two rows of silver rings."
     or name=="pushrod" and "Aim at the small guide inside the head, just above the lifter."
     or "Set the rocker over the stud beside the pushrod."
    local goal=w and w.grip10 and "E   Fit the %s at position %d of %d." or "Pick up a %s for position %d of %d."
    return say("Valvetrain",fmt(goal,name,i,#s.lifters),seat220(i,#s.lifters/2).." "..tip,(name=="pushrod" and "rod" or name)..i)
   end
  end
  issue=tighten("Rocker nuts",s.torque,"5/8")
  if issue then return issue end
  if shadetree_phase260 and d.phase260 then
   for i=1,16 do
    if shadetree_phase260.preload(d,i)~=0 then
     local bank=i<=8 and 1 or 2
     -- With the cover on nobody can see it. Hear it, then look.
     if s.covers[bank] then break end
     local _,rise=shadetree_shortblock.lift(d,i)
     if rise>0.00001 then return say("Preload","Rocker "..i.." is lifted.","3/4 in spanner. Scroll the crank bolt until the rocker rests.","turn") end
     return say("Preload","Set rocker "..i.." at rest.","Select the screwdriver. Scroll the small brass screw above the pushrod to Set.","lash"..i)
    end
   end
  end
  local j=missed(s.covers,true)
  if j then
   if d.parts and d.parts.empty510 and d.parts.empty510["bench:cover"..j] then
    return say("Cover gasket","Seat a gasket on the loose cover for bank "..j..".","Look beside the covers on the left shelf. With the cover resting lip up, press E with the strip in hand.")
   end
   return say("Valve covers","Fit the cover on bank "..j..".",left)
  end
  issue=tighten("Valve covers",s.bolts,"3/8")
  if issue then return issue end
  for _,q in ipairs({{"pump","fuel pump beside the timing cover","fixauxpump",2,"1/2"},{"alt","alternator at the front bracket","frontAlt",2,"1/2"},{"pulley","crank pulley. Three 9/16 in bolts hold it to the balancer"},{"fan","fan on the water pump","fixauxfan",4,"7/16"}}) do
   if a and a.fitted[q[1]]==0 then return say("Accessories","Fit the "..q[2]..".",right) end
   if q[3] and (q[1]~="alt" or shadetree_accessories.belted230(d)) then issue=front(d,({pump="Fuel pump bolts",alt="Alternator bolts",fan="Fan bolts"})[q[1]],q[3],q[4],q[5]);if issue then return issue end end
  end
  if a and not shadetree_accessories.belted230(d) then return loose230(d,w) end
  if d.loc.newL~=0 and d.loc.oldL~=0 then return say("Intake gaskets","Fit the new left intake gasket.","E   Take the long narrow strip from the parts bench. Aim along the inside of the head.") end
  if d.loc.newR~=0 and d.loc.oldR~=0 then return say("Intake gaskets","Fit the new right intake gasket.","E   Take the matching strip and lay it on the other bank.") end
  if not shadetree_assembly.manifold(d) then return say("Intake","Choose a 2V or 4V intake.","E   Lift either manifold from the parts bench and seat it between the heads. Match the carb to your intake.") end
  issue=tighten("Intake rails",d.rail,"9/16")
  if issue then return issue end
  local k=d.spark
  for _,q in ipairs({{"coil","coil beside the distributor"},{"dist","distributor at the back of the block. A clamp with one 9/16 in bolt holds it"},{"rotor","rotor on the distributor"},{"cap","distributor cap"}}) do
   if q[1]=="cap" and not k.cap and shadetree_phase260 then
    if d.phase260 and d.phase260.index~=0 then return say("Distributor","Scroll the rotor to zero.","At #1 compression the brass tip points to the gold tower.","rotor") end
    return say("Ignition","Fit the distributor cap. Two spring clips hold it.",left.." At #1 compression the rotor points to the gold tower.")
   end
   if not k[q[1]] then return say("Ignition","Fit the "..q[2]..".",left) end
  end
  j=missed(k.plugs,true)
  if j then return say("Spark plugs","Hand-start a plug in any open hole.","Take a plug from the ignition organizer and press E at the open hole between the exhaust ports. Start the whole bank, then tighten.") end
  for i=1,#(k.seat or {}) do
   if k.seat and k.seat[i]~=3 then return say("Spark plugs","Tighten plug "..i..".",seat220(i,#k.seat/2).." Tab   Spark plug socket. Scroll up until it seats.") end
  end
  for i,w in ipairs(k.wires) do
   local target=shadetree_phase260 and shadetree_phase260.expected(d,i) or i
   -- A crossed lead is the player's to find. An open end is plain to see.
   if w==0 then
    local tip="Clockwise from gold 1 / 1 5 4 2 6 3 7 8. "
    if d.phase260 and d.phase260.index~=0 then tip=tip.."Scroll to route, or release all leads and re-index the rotor."
    elseif w==0 then tip=tip.."E on the loose boot. Free any crossed leads first."
    else tip=tip.."E releases a crossed lead. Reconnect both boots." end
    return say("Ignition leads","Connect lead "..i.." to plug "..target..".",tip,"wire"..i)
   end
  end
  if not shadetree_assembly.installed(d) then return say("Carburetor",d.loc.iron==0 and "Fit the factory 2V on the manifold." or "Fit the 4V on the dual plane manifold.","Take the carb from the parts bench and aim at the center pad.") end
  issue=tighten("Carb nuts",d.bolts,"1/2")
  if issue then return issue end
  if not d.links.throttle then return say("Throttle","E   Connect the throttle clip at the carb.","Follow the linkage to the lever on the side of the carb.") end
  if not d.links.vacuum then return say("Vacuum","E   Fit the vacuum hose behind the carb.","Follow the small rubber hose from the distributor.") end
  if d.systems and d.systems.fitted.thermostat==0 then
   return say("Ready for the crane","E on the red hoist control, or fit the thermostat here.","Use the round opening at the front of the intake. Leave the air cleaner off for the fuel line.")
  end
  return say("Ready for the crane","Press E on the red hoist control beside the stand.","Leave the air cleaner off until you have connected the fuel line.")
 end
 if not b.crank or not b.pan or missed(b.piston,true) or t.cam==0 then
  local ok,why=shadetree_assembly.canLift(d)
  return say("Back to the stand",ok and "Tab   Choose Lift engine to raise the unfinished V8 out of the car." or why,
    "Return to the stand to finish the crank, pistons, pan and cam.")
 end
 issue=tighten("Engine mounts",s.mounts,"5/8")
 if issue then issue.focus="mount"..missed(s.mounts,3);issue.tip="Look down each fender beside the middle exhaust ports. Scroll up on the silver bolt on each rubber mount." end
 if issue then return issue end
 if not s.links.gearbox then
  local i=shadetree_assembly.nextBell230(s,true)
  return say("Bellhousing","Tighten bolt "..i.." of 6 behind the V8.",bellTip(i),"bell"..i)
 end
 if not s.links.harness then
  return say("Engine connections","E   Connect the harness plug by the rear of the driver-side head.","Tab   Select the screwdriver.","harness")
 end
 if a and a.fitted.alt>0 and a.fitted.pulley>0 and t.belt and a.belt230==false then return loose230(d,w) end
 -- The intake can be changed in the car after the first build. Only
 -- offer removal when the player has actually freed all four corners.
 if not shadetree_assembly.manifold(d) then
  return say("Intake","Choose a compatible intake.","E   Fit it between the heads, then tighten the rails.")
 end
 if not shadetree_assembly.installed(d) then
  issue=tighten("Intake rails",d.rail,"9/16")
  if issue then return issue end
  return say("Carburetor",d.loc.iron==0 and "Fit the matching 2V." or "Fit the matching 4V.","E   Fit it on the pad at the center of the intake.")
 end
 if not missed(d.bolts,0) and not d.links.fuel then
  if d.links.throttle then return say("Carburetor","E   Unclip the throttle linkage.","Follow the spring to the lever on the carb.") end
  if d.links.vacuum then return say("Carburetor","E   Disconnect the vacuum hose.","Look behind the carb, toward the distributor.") end
  return say("Carburetor","E   Lift the carb by its center.","To keep this carb, tighten its nuts with the 1/2 in spanner.")
 end
 issue=tighten("Carb nuts",d.bolts,"1/2")
 if issue then return issue end
 if not d.links.throttle then return say("Throttle","E   Connect the throttle clip.","Follow the spring to the lever on the carb.") end
 if not d.links.vacuum then return say("Vacuum","E   Connect the vacuum hose.","Look behind the carb, toward the distributor.") end
 if not d.links.pump then return say("Fuel pump","Fit the fuel pump beside the timing cover.","The fuel line comes with it. Use 1/2 in on both bolts.") end
 if not d.links.fuel then return say("Fuel union","E   Connect the fuel line to the carb.","Tab   Select the 5/8 in spanner. Lift off the air cleaner first if you fitted it early.","fuel") end
 if sy.fitted.thermostat>0 and d.bay1000 and d.bay1000.stops120 then
  for i=1,2 do
   if (d.bay1000.stops120["fixthermostat"..i] or 3)<3 then
    return say("Thermostat","Tighten the two housing bolts.","1/2 in. Look on either side of the water neck at the front of the intake.","fixthermostat"..i)
   end
  end
 end
 for _,q in ipairs({{"radiator","radiator behind the grille"},{"thermostat","thermostat on the round intake outlet"},{"regulator","regulator beside the fuel filter"},{"fuelFilter","fuel filter by the battery tray"}}) do
  if sy.fitted[q[1]]==0 then return say("Engine bay","Install the "..q[2]..".","Collect it with E at the left rear shelf. Press E on its mount in the car.") end
 end
 if sy.fitted.radiator>0 and d.bay1000 and d.bay1000.stops120 then
  for i=1,2 do
   if (d.bay1000.stops120["fixradiator"..i] or 3)<3 then
    return say("Radiator","Tighten the two radiator bolts.","1/2 in. One at each top corner of the radiator.","fixradiator"..i)
   end
  end
 end
 if sy.fitted.fuelFilter>0 and shadetree_systems.twist183(d)<3 then return say("Fuel filter","Scroll up on the filter to screw it on by hand.","It hangs by the battery tray.") end
 for _,q in ipairs({
  {"upperHose","upper radiator hose","Screwdriver. Find the silver clamp on the loose hose beside the blue radiator cap."},
  {"lowerHose","lower radiator hose","Screwdriver. Look between the radiator and engine, below the alternator. Aim at the loose silver clamp."},
  {"feed","fuel inlet","Follow the loose line to the brass fitting at the filter."},
  {"chargeCable","alternator lead","1/2 in spanner. Find the red sleeve and brass ring beside the alternator."},
  {"starterCable","starter cable","1/2 in spanner. Follow the thick red cable down the passenger side to its brass ring."}
 }) do
  if sy.bare550 and sy.bare550[q[1]] then
   local upper=q[1]=="upperHose"
   return say("Engine bay","Fit the "..q[2]..".",upper and "E at the thermostat outlet. Then tighten the clamp by the radiator cap." or "E at the water pump inlet. Then tighten the clamp below the alternator.",upper and "upperRubber" or "lowerRubber")
  end
  if not sy.links[q[1]] then return say("Engine bay","E   Connect the "..q[2]..".",q[3],q[1]) end
  if sy.clamp550 and sy.clamp550[q[1]] then return say("Engine bay","Tighten the "..q[2].." clamp.","Scroll up with the screwdriver until the clamp seats.",q[1]) end
 end
 if shadetree_battery130 and shadetree_battery130.guide then
  local g=shadetree_battery130.guide(d)
  if g then return g end
 end
 if sy.fitted.battery==0 then return say("Battery","Fit the battery from the left rear shelf.","E   Fit on the tray. Two hold-down nuts, then both clamps.") end
 if not sy.links.positive or not sy.links.ground then return say("Battery","Tighten both battery clamps.","1/2 in wrench. Scroll up at each post.") end
 issue=fluid130(d)
 if issue then return issue end
 for _,q in ipairs({{"base","air cleaner base"},{"filter","round air filter"},{"lid","air cleaner lid"}}) do
  if d.loc[q[1]]~=0 then
   local card=say("Air cleaner","Fit the "..q[2]..".","Take it from the parts bench with E.")
   for key,o in pairs(d.bay1000 and d.bay1000.items or {}) do
    if o.source==q[1] then
     card.looseKey=key
     card.tip=(o.z or 0)<.28 and "E   Pick it up from the shop floor." or "E   Pick it up where you set it down."
     break
    end
   end
   if w and (w.hand==q[1] or card.looseKey and w.grip10==card.looseKey) then
    card.looseKey=nil
    card.tip="In hand   /   Aim at the center stud and press E."
   end
   return card
  end
 end
 if d.wing<3 then return say("Wing nut","Tighten the wing nut on the air cleaner.","Select empty hands. Scroll up at the center of the lid.") end
end
-- Keep the detailed work card available on demand. Do not save stale step
-- numbers or click through steps when the player takes a different route.
-- Direction belongs to this workshop session. Never infer a removal from a
-- loose bolt during ordinary assembly, or save a stale step number.
local fittings={
 fuel={"carb fuel union","5/8 in spanner. Follow the fuel line to the carb."},
 harness={"harness plug","Screwdriver. Look behind the driver-side head."}
}
function M.transferGuide(w)
 if not w or not w.liftGuide or w.primary1000 or w.data.service.stage~="vehicle" then return end
 local d=w.data
 local install=w.liftGuide=="install"
 local k,left=shadetree_assembly.transferStep(d,install)
 if not k then
  if install then return end
  return say("Ready to lift","Tab   Work on car   /   Lift engine","Choose Lower onto stand once the chains settle.")
 end
 local title=(install and "Refitting engine" or "Removing engine").."   /   "..left.." left"
 if k=="gearbox" then
  local i=shadetree_assembly.nextBell230(d.service,install)
  return say(title,(install and "Tighten" or "Loosen").." bellhousing bolt "..i.." of 6.",bellTip(i),"bell"..i)
 end
 local fit=fittings[k]
 if not fit then
  local action=install and "Tighten" or "Loosen"
  local side=k=="mount1" and "driver" or "passenger"
  return say(title,action.." the "..side.."-side engine mount.",
   "5/8 in spanner. Scroll "..(install and "up" or "down").." on the silver bolt below the middle exhaust ports.",k)
 end
 if k=="fuel" then
  if install and not shadetree_assembly.installed(d) then return say(title,"Fit the carb before reconnecting the fuel line.","Seat the carb on the intake and tighten its four nuts.") end
  if install and not d.links.pump then return say(title,"Fit the fuel pump beside the timing cover.","The fuel line comes with it. Use 1/2 in on both bolts.") end
  if shadetree_assembly.top(d)>1 then
   return say(title,"Expose the carb fuel union.","Remove the air cleaner first. Use empty hands on the wing nut.")
  end
 end
 local verb=install and "Connect" or "Disconnect"
 return say(title,"E   "..verb.." the "..fit[1]..".",fit[2],k)
end
local function job(d,w)
 local id=d.business and d.business.careerSlot
 if id==10 and d.service then return scratch(d,w) end
 if id==8 and d.systems and d.service and d.service.stage=="vehicle" then
  local first=revived(d)
  if first then return first end
  if d.loc.base~=0 or d.loc.filter~=0 or d.loc.lid~=0 or d.wing<3 then
   return say("Air cleaner","Refit the base, filter and lid over the carb.","Select empty hands and scroll up on the wing nut.")
  end
 end
end
function M.guide(d,w)
 if type(d)~="table" then return say("Notebook","Open the laptop to choose a workshop.","") end
 -- Opening the notebook pauses the simulation, but leaves the trolley's
 -- own pause switch unchanged. Describe that switch when play resumes.
 local lift=w and w.hoist140
 if type(lift)=="table" then
  local title=lift.goal==0 and not lift.manual and "Returning to the starting point" or lift.title
  return say("Chain hoist",title or "Engine on the chains",lift.manual and "Press E to resume travel." or "Press E to pause travel.")
 end
 -- The notebook follows the same held part, but only for an Apprentice.
 if w and w.data==d and (not shadetree_learning210 or shadetree_learning210.level(d)==1) then
  local part=customer.card(w)
  if part then return part end
 end
 local ok,out=pcall(function()
  local order=shadetree_career500 and shadetree_career500.guide290 and shadetree_career500.guide290(d,w)
  if order then return order end
  return M.transferGuide(w) or career(d) or job(d,w) or service(d) or engine(d) or lines099(d) or tuneup(d)
 end)
 if ok and out then return out end
 -- What the player has seen, heard or smelled on this engine, newest first.
 local felt=shadetree_start155 and shadetree_start155.felt099 and shadetree_start155.felt099(d)
 if felt then return say("What you noticed",felt,"The shop manual lists what can cause it and how to test. It may be more than one thing.") end
 local b=t(d.business)
 if b and b.careerSlot==10 and shadetree_learning210 then
  local card=shadetree_learning210.handoff(d)
  if card then return card end
 end
 local runs=b and t(b.runs)
 if not (runs and next(runs)) then
  return say("Ready to run","Tab   Work on car   /   Test start","Let the carb fill. Watch oil pressure before heading to the dyno.")
 end
 return say("Ready to run","Make another pass and compare it to your best.","Change one thing at a time.")
end
-- The stand and crane grips name their own action. The crane hoists an
-- unfinished engine too, so say what is still missing before it goes.
function M.equipment130(d,w,id,msg)
 local tip="Wait for the chains to settle before the next move."
 if id==24 then
  tip=d.service and d.service.index==0 and "The silver crossbar turns the block so you can fit the crank." or "Use the silver crossbar again to flip the engine back."
 elseif msg=="Return engine to stand" then tip="The engine will go back on the blue stand." end
 if id==9 and d.service and d.service.stage=="stand" then
  local p=shadetree_performance
  local reason=p and p.raised(d) and p.clearance(d)
  if reason then return say("Hood clearance",reason,"Make room for the blower before lifting.") end
  if d.service.index~=0 then return say("Engine stand","Return the block upright first.","Press E on the silver crossbar.") end
  local ok,g=pcall(job,d,w)
  if ok and g and g.title~="Ready for the crane" then tip="Not ready for the car. Next on the stand: "..g.title.."." end
 end
 return say("Equipment","E   "..msg,tip)
end

-- A hollow chevron above the next fitting. Draw only while the player has
-- the notebook card enabled. The reticle and actual hit tests are unchanged.
local mark,markers
function M.hints150(on) markers=on==true end
function M.guided119() return markers==true end
local function drawMark()
 if not markers or not mark or not debugDrawer then return end
 local eye=core_camera.getPosition()
 local v=mark-eye
 local distance=v:length()
 if distance>.15 and distance<2.65 then
  local n=v:normalized()
  local f=core_camera.getForward()
  if n:dot(f)<.78 then return end
  local side=f:cross(vec3(0,0,1))
  if side:length()<.01 then return end
  side=side:normalized()
  local up=side:cross(f)
  local tip=eye+n*math.min(distance*.9,.32)+up*.005
  for _,sign in ipairs({-1,1}) do
   local wing=up*.0035+side*(.0038*sign)
   debugDrawer:drawLine(tip-up*.0008,tip+wing-up*.0008,ColorF(.04,.07,.09,1))
   debugDrawer:drawLine(tip,tip+wing,ColorF(1,.64,.15,1))
   debugDrawer:drawLine(tip+up*.0005,tip+wing+up*.0005,ColorF(1,.86,.43,1))
  end
 end
end
local nextCheck,shown,shownLevel=0,nil,nil
local function show(g)
 if not g then mark=nil end
 local id=g and tostring(g.transfer170)..g.title..g.objective..g.tip..(g.bearing or "")..(g.progress or "") or nil
 if id==shown then return end
 shown=id
 local ctl=shadetree_controls800
 if g and ctl and ctl.help130 then
  local keys=ctl.labels()
  g.objective=ctl.help130(g.objective,keys)
  g.tip=ctl.help130(g.tip,keys)
 end
 guihooks.trigger("ShadetreeJob130",g or false)
end
function M.notes142(s)
 if s.notes142 then s.notes142=nil else s.notes142=12 end
 nextCheck=0
end
function M.onUpdate(dt)
 -- The lower hoist prompt owns the controls until the load settles. Clear
 -- the old card and its marker even between the slower notebook updates.
 local W=shadetree_workshop
 local s,panel
 if W and W.input800 then s,panel=W.input800() end
 if s and s.hoist140 then nextCheck=0;return show(nil) end
 drawMark()
 nextCheck=nextCheck-dt
 if nextCheck>0 then return end
 nextCheck=.165
 local mode=shadetree_mode800
 if not (mode and W and mode.active() and not mode.busy() and gameplay_walk and gameplay_walk.isWalking()) then return show(nil) end
 if panel or not s or s.tools or s.computer or s.measure or s.test806 or s.under or s.diagnosis or s.supplies or s.coach or s.orbit then return show(nil) end
 local d=s.data
 local id=d and d.business and d.business.careerSlot
 local guide=M.transferGuide(s)
 if s.notes142 then
  s.notes142=s.notes142-.165
  if s.notes142<=0 then s.notes142=nil end
  mark=nil
  local step=M.guide(d,s) or {title="Garage",objective="No active job.",tip="See Work on the laptop."}
  return show({notes142=true,title="Shop Notes   /   "..step.title,objective=step.objective,tip=(step.tip or "").."   Esc for next step."})
 end
 if guide then guide.transfer170=true end
 if s.liftGuide=="install" and not guide and not s.primary1000 then s.liftGuide=nil end
 -- The pause notebook remains available at every level. Only the
 -- Apprentice card gets a pointer. Shadetree keeps transfer counts.
 local level=d and shadetree_learning210 and shadetree_learning210.level(d) or 1
 if shownLevel~=level then
  shownLevel=level
  if shown then shown=false end
 end
 if level~=1 then
  mark=nil
  if level==2 and id==10 and d.bottom and not d.bottom.crank and not s.primary1000 and not s.carry and not s.grip10 and not s.hand and not guide then
   s.first142=(s.first142 or 0)+.165
   if s.first142<=8 then return show({intro142=true,title="From Scratch",objective="Press Esc to see your next step.",tip="Shop Notes shows it here. The 353 manual has specs and diagrams."}) end
  end
  return show(level==2 and guide or nil)
 end
 -- The part in hand leads the card, even across the shop from Bay 2.
 local eye=core_camera and core_camera.getPosition()
 local part,ours=customer.card(s,eye,core_camera and core_camera.getForward and core_camera.getForward())
 local own=(id==10 or id==8 or s.liftGuide) and customer.project(s)
 if part and not (ours and s.job and s.job.task) then mark=nil;return show(part) end
 if eye and not own and not s.primary1000 and shadetree_service600 and shadetree_service600.guide and customer.fresh(s) then
  local card,point=shadetree_service600.guide(s.job,s.coachTargets,eye,s,core_camera.getForward and core_camera.getForward())
  card,point=customer.service(card,point,s.job)
  if card then mark=point;return show(card) end
 end
 if part then mark=nil;return show(part) end
 if s.primary1000 then
  local order=shadetree_career500 and shadetree_career500.guide290 and shadetree_career500.guide290(d,s)
  if not order then return show(nil) end
  mark=order.focus=="plugLoupe" and (s.diagnosisTargets or {}).plug or (s.sparkTargets or {})[order.focus]
  if shadetree_finder130 then shadetree_finder130.point(s,order) end
  return show(order)
 end
 if id~=10 and id~=8 and not s.liftGuide then return show(nil) end
 if (s.transfer or s.loft130) and shadetree_stand and shadetree_stand.handle130 then
  local hid,msg=shadetree_stand.handle130(s,core_camera.getPosition(),core_camera.getForward())
  -- The lower reticle already labels the grip. Keep the actual assembly
  -- step visible after a flip, even if the player hasn't moved their aim.
  if msg and not (id==10 and hid==24 and d.service and d.service.stage=="stand") then
   mark=nil
   return show(guide or M.equipment130(d,s,hid,msg))
  end
 end
 local ok,g=true,guide
 if not g then ok,g=pcall(job,d,s) end
 if ok and not g and id==10 and shadetree_learning210 then
  -- The build card covers the initial fill. Later symptoms belong to the
  -- player's notebook, not a second diagnosis at the first start.
  g=shadetree_learning210.handoff(d)
 end
 if not ok or not g then return show(nil) end
 mark=g.focus and ((s.serviceTargets or {})[g.focus] or (s.maintenanceTargets or {})[g.focus] or (s.pos or {})[g.focus])
 if g.focus=="feed" and s.feedTip130 then mark=s.feedTip130 end
 if shadetree_finder130 then pcall(shadetree_finder130.point,s,g) end
 show(g)
end
function M.onClientEndMission() markers=nil;show(nil) end
return M
