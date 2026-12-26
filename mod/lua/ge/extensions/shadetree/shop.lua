-- One active project, one pending shipment. Only checked records are committed by the workshop.
local M={}
local list={
 {"Factory hydraulic",129,"194/202    .410    114 LSA","Smooth idle, factory heads and 2V"},
 {"Tow & RV",169,"204/214    .448    112 LSA","Early torque for street gearing"},
 {"Street 268",229,"218/224    .480    110 LSA","Try with street heads and 4V"},
 {"Street / Strip",289,"230/236    .510    108 LSA","Rough idle, needs airflow at speed"},
 {"Competition",379,"244/252    .560    106 LSA","High RPM, weak with restrictive intake"},
 {"Factory iron",295,"76 cc    180 cfm    8.5:1","Low speed response"},
 {"Street alloy",545,"64 cc    240 cfm    9.6:1","Balanced street and strip"},
 {"Competition alloy",795,"60 cc    305 cfm    10.0:1","High lift and a large carb recommended"}
}
for i=6,8 do
 local h=list[i]
 list[i+3]={h[1],h[2]-90,h[3],"Loose kit with eight valves and springs"}
end
local pages={
 {"Welcome","K at laptop    Browse and order","Delivery takes 25 seconds. K at parcel.","Use the parts table beside the stand","U / O choose stock. K carry or return.","Aim at the matching engine marker. K fits."},
 {"Measuring","Put the engine on the stand","Ctrl Shift C   Open measurement panel","U / O   Choose a reading","K   Compare fitted and selected parts","Ctrl Shift C   Put the tool away"},
 {"Workshop","Laptop > Garage   Upgrade this bay","Choose a lighting preset for the room","Move the tripod between work areas","The counter offers immediate pickup","Pin with Ctrl Shift P before visiting it"},
 {"Removal","Ctrl Shift V    Free the four connectors","Fuel, coolant, harness, transmission","Hold U on both engine mounts until zero","Ctrl Shift E twice    Crane to stand","Keep the stand upright for top end work"},
 {"Strip a bank","Intake mode    Remove air cleaner and carb","Remove manifold using 9/16 in socket","Ctrl Shift V    Four bolts, then cover","Loosen rocker pivots, lift arms and rods","Ctrl Shift T    Exhaust, bolts, then head"},
 {"Head installation","K    Fit gasket, then selected head","Bare kit    Valves first, then springs. Laptop > Heads > Quick assembly works by row.","Head bolts 65 ft-lb, one pass","Both banks     1   2   3   4   5   6   7   8","Bolt 1 is in the middle. Aim at a bolt to see its number."},
 {"Camshaft","Remove all 16 lifters in valve mode","Ctrl Shift T    Work at the front","Belt > pump > balancer > cover > seal","Remove chain, then both sprockets","K to lift the cam. Return it to the parts table. Pick up the new cam and use K at the empty bore."},
 {"Indexing","Fit cam, then both sprockets","Gold dots face at 6 and 12 o’clock","Scroll the cam gear before installing the chain","One tooth off costs power. Two prevent firing.","One crank turn from dots facing gives #1 compression."},
 {"Final checks","Connect exhaust and refit intake","V mode    Lifters, pushrods, rockers","Tighten rocker pivots, then covers","Ctrl Shift E    Reinstall, tighten both mounts","Reconnect all four lines and test"},
 {"Parts desk","Ctrl Shift B    Pick top or bottom end","U / O browse, K buys with sandbox credit","Select and close to change the fitted choice","K beside a parcel to unpack it","Counter pickup puts purchases on the rack"},
 {"Stand controls","K at the red handle turns the stand 45 degrees. Ctrl Shift N selects Bottom end.","Ctrl Shift F    Toggle stand orbit","Ctrl + arrows    Move camera","Ctrl Shift A    Cycle ratchets and torque wrench","Ctrl Shift X    Show or hide vital signs"},
 {"Short block","Remove the heads and front drive first","Release eight pan bolts and lift the sump","Remove gasket, pickup and pump","Rod caps off before lifting pistons","Remove mains, seals and flywheel for crank"},
 {"Stroker build","Buy a bare block and put it on the stand","Machine shop    Bore to 4.030 and clearance","Order the 383 kit, unpack it and fit crank","Mains 65 ft-lb, rods 35 ft-lb, pan tight","Balance once all mains and rods are tight"},
 {"Project rack","Storage    Select a spare to exchange","Clear hands, unpack orders, stand upright","Spares keep their own stock and bench","Salvage twice permanently scraps a spare","Dyno is an estimate with the engine assembled"}
}
pages[#pages+1]={"First build","Keep it simple with assembled heads and a rebuild kit.","Pistons go in as units. The bench fits pins, rings and bearings.","Start with the factory carb and small cam.","Keep a baseline pull before changing parts.","Save your recipe in My Builds > Build log."}
pages[#pages+1]={"Listen first","Slow crank or silence? Check starter and ignition.","A regular miss? Follow each wire from cap to plug.","Blue haze? Compare compression across the banks.","Steam or falling oil pressure? Shut down and check levels.","A deep knock under load calls for a bearing inspection."}
pages[#pages+1]={"Dyno 01","Leave the engine upright on its stand.","Open Test cell on the laptop.","Run the crank sweep.","Compare saved pulls on the laptop.","Roller pulls are wheel power. Compare like with like."}
pages[#pages+1]={"Bolt-ons","Parts Store > Bolt-ons stages a part for this engine.","Use Service to remove the original and fit the new one.","Use Top end for both exhaust banks.","Match the same header on both sides.","An empty starter or fuel pump mount stops the engine."}
-- Named garages: line overrides by page. The player picks tool and size; the wheel turns.
local named={
 [1]={"Tab opens the toolbox. Choose a tool, size and Equip.",
 "Aim at a part. E picks it up, fits it or sets it down.",
 "Wheel down loosens, up tightens. Alt Scroll changes size.",
 "Tap Alt J to lean. Hold Alt I to identify a target.",
 "Shift P opens the phone. Notebook tracks the next job."},
 [2]={"Put the engine on the stand. Leave your hands free.",
 "Tab > Work on car > Measure opens the panel.",
 "Use RMB / LMB to move through the readings.",
 "E compares fitted parts with the proposed build.",
 "Esc puts the gauge away."},
 [3]={"The laptop on the right wall bench has the parts catalogue.",
 "Check each listing for its location and fit.",
 "The diagnostic tray holds the test probes.",
 "The fluid station holds oil, coolant and the drain pan.",
 "Use the laptop clock to advance shop time."},
 [4]={"Aim at the hose necks, wiring terminals and fittings. Press E to connect.",
 "Disconnect fuel, coolant, harness and transmission.",
 "5/8 in. Wheel down on both engine mounts until zero.",
 "Use the crane to lift the engine and lower it onto the stand.",
 "Keep the stand upright for top end work."},
 [5]={"Wheel down loosens, up tightens. E never picks a tool.",
 "Alt C, then Alt Scroll   1/2 in carb nuts, 9/16 in intake bolts",
 "3/8 in on all four cover bolts, then E lifts the cover",
 "5/8 in on each rocker nut, then E lifts the arm",
 "Release both exhaust banks and the eight head bolts per bank."},
 [6]={"E seats the gasket, then the matching head.",
 "Build bare heads at the bench before installation.",
 "Final stop   Alt V, Alt Scroll 5/8 in, Alt N / M to 65 ft-lb",
 "Both banks     1   2   3   4   5   6   7   8",
 "Bolt 1 is in the middle. Aim at a bolt to see its number."},
 [7]={"Put the V8 on the stand. Remove all 16 lifters.",
 "Face the pulley end. Aim at the front of the block.",
 "Remove belt, pump, balancer, timing cover and seal.",
 "Lift the chain and both sprockets.",
 "E lifts the cam. Carry its replacement to the empty bore."},
 [8]={[3]="Chain off. Scroll cam dot down. Crank dot up."},
 [9]={"Connect the exhaust and refit the intake.",
 "E seats lifters, pushrods, then rockers.",
 "Wheel up   Rockers 5/8 in    Covers 3/8 in",
 "Use the crane to install the engine. Tighten both mounts.",
 "Reconnect all four lines. Check fluids and battery before starting."},
 [10]={"E at the laptop on the right wall bench opens the catalogue.",
 "Search by part or open a department. Check the mount first.",
 "For a shipped order, send the cart. E opens the parcel outside.",
 "For shelf stock, pick up the part and carry it to the engine.",
 "Remove the old component first. E seats its replacement."},
 [11]={"E at the red handle turns the stand by 45 degrees.",
 "Press E on the stand grip to turn the sump toward you.",
 "Use Flip 180° to turn the block over in one move.",
 "Alt R cycles tools. Alt V selects the torque wrench.",
 "Calipers are in the toolbox while an engine is on the stand."},
 [17]={[3]="E at the monitor docks the engine. Start a sweep."},
 [18]={"Buy upgrades at the laptop. Check each part's location.",
 "Disconnect the original, undo its bolts and use E to lift it.",
 "Carry the replacement to the exposed mount. E seats it.",
 "Tighten its bolts. Reconnect the lines at their fittings.",
 "Check fuel pressure and battery voltage before the first start."}
}
M.list,M.book,M.named=list,pages,named
function M.name(i) return (i<=5 and "Cam  " or i<=8 and "Head  " or "Bare  ")..list[i][1] end
function M.store(c,q) if (c-vec3(-318,-115,119)):length()<3 then return c+q*vec3(-16,1,0) end;return c+q*vec3(12,-55,0) end
function M.box(c,q) return c+q*vec3(2.15,-5.92,0) end
function M.remaining(d)
 return math.max(0,(d.eta or 0)-os.time())
end
function M.place(S,c,spawn,move,d)
 local q=S.rot
 local function put(k,p,r)
   if not S.objects[k] then spawn(k) end
   move(k,p,r or q)
 end
 if not S.loft130 then put("store",M.store(c,q),q*quatFromEuler(0,0,math.pi)) end
 local root=c
 if S.loft130 then
  put("manual",c+q*vec3(shadetree_loft130.computer230(.72,3.58,.929)),quatFromEuler(0,0,math.pi/2)*q)
  if not S.objects.radio118 then spawn("radio118","d5stereo160") end
  move("radio118",c+q*vec3(6.50,4.62,.917),quatFromEuler(0,0,-math.pi/2)*q)
 else
  put("desk",c+q*vec3(1.1,3.6,0))
  put("terminal",c+q*vec3(1.41,3.6,.929))
  put("manual",c+q*vec3(.72,3.58,.929))
 end
 if not S.loft130 then put("rack",c+q*vec3(-.75,3.65,0)) end
 c=root
 if d and M.remaining(d)==0 and (d.parcel or d.delivery>0 or (d.ship or 0)>0) then put("parcel",M.box(c,q))
 elseif S.objects.parcel then move("parcel",c-vec3(0,0,25),q) end
end
function M.buy(d,i,walkIn)
 if not list[i] then return false,"Unknown part" end
 local t=d.top
 if t.stock[i]>=999 then return false,"Shelf full" end
 if not walkIn and (d.parcel or d.delivery~=0 or (d.ship or 0)~=0) then return false,"Unpack the parcel outside first" end
 t.orders=t.orders or {}
 t.orders[#t.orders+1]={sku=i,at=walkIn and "rack" or "box"}
 t.selected=i
 if walkIn then t.stock[i]=t.stock[i]+1 else d.delivery=i end
 return true,"RL-"..#t.orders.."   "..M.name(i)..(walkIn and " added to rack" or " delivered outside door")
end
function M.open(d)
 local i=d.delivery
 if i==0 then return false,"No delivery" end
 d.top.stock[i]=d.top.stock[i]+1
 for _,u in ipairs(d.top.orders or {}) do if u.at=="box" then u.at="rack" end end
 d.delivery=0
 d.top.selected=i
 return true,M.name(i).." unpacked and selected"
end
M.pages=#pages
return M
