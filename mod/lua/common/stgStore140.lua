-- The laptop never sets a price, an inventory flag, or a delivery ID.
local M={}
local fmt=string.format
local repair={
 "One complete ring pack for one piston. Seals combustion pressure and controls oil on the bore.",
 "Two bearing shells for one connecting rod journal. Rod and cap sold separately.",
 "One intake valve admits the incoming charge. Spring sold separately.",
 "One exhaust valve opens the port to the manifold. Spring sold separately.",
 "Two stock springs, one intake and one exhaust, for one cylinder. Retainers and valves sold separately.",
 "One spark plug for a 353-family cylinder head. Lead sold separately. A set of eight is also available.",
 "Two hydraulic lifters for one cylinder. Transfer cam lift to the pushrods. Pushrods sold separately.",
 "One timing chain links the crankshaft to the camshaft. Gears and cover gasket sold separately.",
 "One complete set of crankshaft main bearings for all five saddles. Crankshaft sold separately.",
 "One engine oil pump for the 353 block. Pickup and pan gasket sold separately.",
 "One gasket seals a cylinder head to the block. Order two for both banks.",
 "One pushrod transfers lifter motion to a rocker. Rocker and lifter sold separately.",
 "One front oil seal for the crank snout at the timing cover. Cover gasket sold separately.",
 "One rear oil seal for the crankshaft flange behind the flywheel.",
 "One full perimeter gasket seals the oil pan to the block. Pan sold separately.",
 "One gasket for the timing cover flange. Front crank seal sold separately.",
 "One coolant pump for the 353 V8. Circulates coolant through the engine and radiator. Drive belt, fan and hoses sold separately.",
 "One upper hose carries hot coolant from the engine to the radiator. Lower hose sold separately.",
 "One lower hose returns coolant from the radiator to the pump. Upper hose sold separately.",
 "One valve cover gasket seals the cover lip on either bank. Order two for a full engine.",
 "One intake manifold gasket seals the ports on one bank. Order two for both heads.",
 "One replacement radiator core transfers heat to the air. Reuses the existing tanks.",
 "One temperature-sensitive valve controls coolant flow. Reuses the existing housing.",
 "One 5.700 in connecting rod for a matching piston and crank stroke. Bearing sold separately.",
 "One 6.000 in H-beam rod for a matching short-pin-height piston. Bearing sold separately."
}
local consumables={
 "One rebuild kit for a carburetor. Includes a float, power valve, pump diaphragm and two bowl gaskets. Jets sold separately.",
 "One perimeter gasket seals a fuel bowl to the carburetor. Order two for two bowls.",
 "One diaphragm delivers the accelerator pump shot when the throttle opens.",
 "One power valve enriches the carburetor mixture under load.",
 "One brass float regulates fuel level in the bowl. Bowl gasket sold separately.",
 "Two removable brass main jets meter fuel for one carburetor circuit."
}
local spare={
 sport="One street 500 cfm two-barrel for the iron intake. Air cleaner sold separately.",
 quad="One shop four-barrel carburetor for a 4V flange. Manifold and air cleaner sold separately.",
 iron="One cast-iron 2V intake with a heat crossover. Fits the factory and street two-barrel carburetors.",
 dual="One low-rise dual-plane 4V intake. Splits the runners for low-speed response. Carburetor sold separately.",
 filter="One paper element for the round air cleaner. Lid and base sold separately.",
 lid="One lid for the round air cleaner. Element and base plate sold separately.",
 base="One lower air cleaner plate supports the element above the carburetor. Lid and element sold separately."
}
local maintenance={
 "One high-capacity aluminum radiator for repeated pulls. Hoses and fan sold separately.",
 "One earlier-opening thermostat controls the flow to the radiator. Housing connections reuse the original hoses.",
 "One electric pusher fan supplements the mechanical fan in slow traffic. Adds electrical load.",
 "One high-reserve starting battery for repeated starts and auxiliary loads. Leads sold separately.",
 "One clean high-flow fuel filter reduces pressure drop at full throttle.",
 "One adjustable carburetor regulator controls fuel pressure in 0.5 psi steps.",
 "One electric booster supports the mechanical fuel pump on long pulls. Requires battery power.",
 "One factory radiator with tanks and core. Hoses sold separately.",
 "One stock thermostat controls coolant circulation as the engine warms up.",
 "One factory starting battery. Positive and ground leads sold separately.",
 "One stock inline fuel filter keeps debris out of the carburetor.",
 "One stock regulator limits pressure at the carburetor inlet.",
 "One replacement fuel filter element traps debris in the existing filter cup. Housing sold separately.",
 "One competition radiator for sustained boost or nitrous use. Hoses and coolant sold separately."
}
local pkg={rocker="Matched rocker rails for both banks.",spring="Full engine set for both banks. Individual replacement pairs are separate.",
 rod="Matched beam upgrade for all eight rods.",piston="Eight matched crowns and pins.",gasket="Two head gaskets, one per bank.",
 runner="One insert for the 4V intake.",carb="One main body for the shop four-barrel.",collector="Two collectors for the exhaust banks."}
local chassis={spring="Front coil springs support the car and set its spring rate.",shock="Front dampers control spring rebound and compression.",
 rearShock="Rear dampers control axle movement over bumps.",box="Steering gear converts wheel input into tie rod motion.",
 sway="A front anti-roll bar couples the suspension in corners.",leaf="Leaf springs locate and support the rear axle.",
 disc="Front brake rotors provide the friction surfaces for the pads.",caliper="Hydraulic calipers squeeze the pads against the rotors.",
 pad="Front disc pads provide braking friction.",shoe="Rear brake shoes expand against the drum.",
 drum="Rear drums surround the brake shoes.",rearBar="Reduces rear body roll with the four-link suspension."}
local driveline={
  gearbox="One transmission. ",clutch="One manual clutch assembly. ",pressure="One manual clutch pressure plate. ",
  flywheel="One manual flywheel. ",shaft="One driveshaft. ",diff="One rear differential carrier. ",converter="One automatic converter. ",
  ratio="One matched ring and pinion for the rear axle. ",pipes="One complete dual exhaust. "
 }
local factory={
 gearbox="Four forward gears and a manual clutch.",clutch="Progressive engagement for everyday driving.",
 pressure="Clamps the friction disc against the flywheel.",bearing="One release bearing for the manual clutch fork.",
 flywheel="Cast iron stores energy between power strokes.",bell="One cast housing joins the 353 to the transmission.",
 shaft="Transmits torque from the gearbox to the rear axle.",diff="Allows the wheels to turn at different speeds.",
 ratio="The tall factory gearing keeps cruising rpm low.",pipes="Routes both banks through the stock mufflers.",
 front="Two front steel rims with mounted whitewall tires.",rear="Two rear steel rims with mounted whitewall tires."
}
local original={
 hub="Front hubs support the wheels and brake rotors. Bearings are pressed into the hubs.",
 rearHub="Rear axle shafts transmit torque from the differential to the wheels.",
 knuckle="A pair of steering knuckles supports the front hubs and connects the arms and tie rods.",
 axle="A single rear housing supports the axle shafts and differential.",
 cylinder="Two rear hydraulic cylinders push the shoes against the drums.",
 master="One master cylinder converts brake pedal movement into line pressure.",
 hose="Two flexible lines deliver brake pressure to the front calipers.",
 rearHose="Two rear brake lines carry hydraulic pressure to the wheel cylinders."
}
local function describe(r)
 local s,i,k=r.source,r.slot,r.family
 local t=r.tip or ""
 if s==13 then t=repair[i]
 elseif s==19 then t=consumables[i]
 elseif s==22 then t=spare[k]
 elseif s==7 then t=maintenance[i]
 elseif s==1 then t="One 4V carburetor. "..t
 elseif s==2 then t=(i==6 and "One tunnel ram kit. " or "One manifold. Carburetor sold separately. ")..t
 elseif s==3 then t="One hydraulic flat-tappet camshaft. Lifters sold separately. "..t
 elseif s==4 then t="Two matched heads. Head gaskets sold separately. "..t
 elseif s==5 then t=t:gsub("Crank, rods and pistons only%.","One crank and eight piston and rod assemblies. Cam and heads sold separately.")
 elseif s==6 then
  t=({[5]="One performance mechanical pump with fuel line. Extra delivery at high rpm on a 4V build.",
   [9]="One stock mechanical fuel pump with its carburetor feed line.",
   [10]="One electric starter motor engages the flywheel to turn the engine.",
   [11]="One alternator charges the battery through the outer drive. Belt sold separately."})[i] or
   (k=="exhaust" and "One pair, covering both exhaust banks. " or "One assembly. ")..t:gsub(" Loosen the four .*",""):gsub(" Carry the part.*","")
 elseif s==8 then
  if pkg[k] then t=pkg[k].." "..t:gsub(" Carry the set.*","")
  elseif i==1 then t="One wet kit for a single 4V flange or 177 adapter. Includes a full 10 lb bottle, plate, solenoids, supply line, tee and switches."
  elseif i==2 then t="One full 10 lb nitrous bottle for the wet plate kit. Requires the empty bottle in exchange." end
  r.lines=nil
 elseif s==9 then
  t=t:gsub(" Delivered on the pallet.*",""):gsub(" Pick up beside.*","")
  if t=="Fitted to the car." or t=="Both wheels fitted." then t=factory[r.slot501] or t end
  if i==64 then t="Two universal joints for the driveshaft yokes. Tube sold separately." end
  t=(driveline[r.slot501] or "")..t
 elseif s==11 then
  t=t:gsub(" Collect outside.*",""):gsub(" Remove the wheel and fit each side separately%.","")
  if original[r.slot501] then t=original[r.slot501] end
  if chassis[r.slot501] and i~=45 then t=chassis[r.slot501].." "..t end
  if i==57 then t="One wheel bearing and seal for a front hub. Hub sold separately." end
  if i==58 then t="Two pivot bushings and a ball joint for one control arm. Arm sold separately." end
 elseif s==12 then t=t:gsub(" Set one delivered.*"," Rims sold separately.")
 elseif s==15 then
  if i==3 then t="One high-pressure EFI feed filter replaces the paper carburetor filter." end
  r.lines=i==1 and {"800 cfm   /   Four 1.6875 in throttle bores"} or nil
 elseif s==17 and not r.mesh then t="Select manual or wide-open throttle activation. Both modes keep the bottle, fuel and rpm limits." end
 r.tip=t
 if r.detail then r.detail=t end
end
local function fit(d,r)
 local s,i,k=r.source,r.slot,r.family
 local b,c,p=d.bottom or {},d.catalog900 or {},d.performance or {}
 local dual=d.loc and d.loc.dual==0
 local iron=d.loc and d.loc.iron==0
 local single=dual and c.intake~=6
 local efi=single and c.carb==11 and d.loc.quad==0
 local blower=p.roots and p.roots.base
 local function need(ok,label) return ok and label or "Needs "..label,not not ok end
 if r.department=="chassis" or r.department=="tires" or r.department=="trans" or r.department=="gears" or s==10 or s==21 then return "Barstow",false end
 if s==5 and r.bore140 then
  return need(b.bore==r.bore140 and (r.stroke140<=3.51 or b.clearanced),fmt("%.3f in bore%s",r.bore140,r.stroke140>3.51 and " and stroker clearance" or ""))
 end
 if s==13 and i>=24 then
  local length=i==24 and 5.7 or 6
  return need(length==b.rod,fmt("%.3f in rods",length))
 end
 if s==2 then return need(dual and not blower and (i~=6 or not efi),"a 4V setup") end
 if s==1 or k=="quad" or k=="dual" or k=="runner" or k=="carb" then return need(single and not efi,"a single 4V carburetor setup") end
 if k=="sport" or k=="iron" or r.mesh=="carb" then return need(iron,"a 2V intake") end
 if s==15 then return need(single and (not blower or p.roots.size==3),"a single 4V flange for EFI") end
 if s==18 then return need(efi and not blower,"Redline EFI without a blower") end
 if s==19 then return need(not efi and (iron or dual),"a carburetor") end
 if k=="spacer" then return need(single and not blower and not p.plate,"a single 4V without plate or blower") end
 if k=="roots" then return need(single and not (c.turbo and c.turbo.on.turboHot130) and (not efi or r.mesh=="r6Case3" or blower and p.roots.size==3),"a compatible 4V blower setup") end
 if r.name=="Second wet plate" then return need(single and blower and p.roots.size~=3,"a 6-71 or 8-71 with two carburetors") end
 if k=="nitrous" then return need(single and (not blower or p.roots.size==3),"a single 4V, a 177, or a second plate for a 6-71 or 8-71") end
 if efi and (r.department=="fuel" or s==6 and k=="pump") then return "Carbureted engines",false end
 return "353 V8 family",true
end
function M.engine(d)
 local b,e=d.bottom,shadetree_engineering
 if not b or not d.loc or not shadetree_performance then return end
 local c,p=d.catalog900 or {},d.performance
 local rows={}
 local function line(name,value) rows[#rows+1]={name=name,value=value} end
 local intake=d.loc.dual==0 and (c.intake==6 and "Tunnel ram" or "4V") or d.loc.iron==0 and "2V" or "Intake off"
 if d.loc.quad==0 and c.carb==11 then intake=intake.." with EFI" end
 line("Intake",intake)
 if b.bore and b.stroke then
  line("Bore × stroke",fmt("%.3f × %.3f in",b.bore,b.stroke))
  line("Stroker clearance",b.clearanced and "Machined" or "Standard")
 end
 if b.rod and b.pin then line("Rod length / pin height",fmt("%.3f / %.3f in",b.rod,b.pin)) end
 if e and e.seat and d.top and d.top.head then
  for bank=1,2 do
   if d.top.head[bank]>0 then line("Bank "..bank.." spring rating",fmt("%.0f lb on seat",e.seat(d,bank==1 and 1 or 5))) end
  end
 end
 for _,v in ipairs(shadetree_performance.slots or {}) do
  local k=v[1]
  local index=p and p.fitted[k] or 1
  if k~="carb" and k~="runner" or d.loc.dual==0 and not (k=="carb" and c.carb and c.carb>1) then
   local option=v[index+4]
   if option then line(k=="spring" and "Valve springs" or v[2],option[1]=="As supplied" and "Factory configuration" or option[1]) end
  end
 end
 return rows
end
local function portable(r) return r.repair510 or r.spare090 or r.tray090 or r.element090 end
function M.list(d,r)
 local s,i=r.source,r.slot
 -- A leaking core is not a repair job. The whole radiator is replaced.
 if s==13 and i==22 or r.hide180 then return false end
 -- Keep a real factory takeoff or a donor's priced replacement discoverable.
 if s==8 and not r.price and r.action=="Fitted" and r.part120 and r.part120:match("^p9%a+1$") then return false end
 if (s==8 or s==17) and not r.price and r.spec:find("Kit required") then return false end
 r.fit140,r.compatible140=fit(d,r)
 if (r.spec or ""):lower():find("kit required") or s==8 and i==2 and not (d.performance and d.performance.kit) then r.compatible140=false end
 describe(r)
 r.image140=r.mesh
 if s==10 then r.image140=r.part186 and r.mesh or "pit140"..i
 elseif s==17 and not r.mesh then r.image140="p5switch"
 elseif s==5 then r.image140=r.rod140==6 and "rotatingLong140" or "rotating140"
 elseif s==8 and i==1 or s==17 and r.name=="Second wet plate" then r.image140="wet140"
 elseif s==8 and (i==28 or i==29) or s==17 and i==1 then r.image140=r.mesh.."Kit140"
 elseif s==19 and i==1 then r.image140="rebuild140"
 elseif s==13 and (i==5 or i==7) then r.image140=r.mesh.."Pair140"
 elseif s==20 and r.mesh=="plug" then r.image140="plugs140" end
 if d.bay1000 and shadetree_delivery170 and r.price and r.price>0 and r.department~="tires" and s~=10 and s~=14 and not (s==8 and i==34) then
  r.limit140=(s==3 or s==4 or s==5 or s==13 or s==19 or s==20 or s==22 or r.element090 or s==9 and i>=58 or s==11 and i>=57) and 16 or 1
  r.freight140=(portable(r) or s==19) and "shared" or r.running500 and "pallet" or "project"
 end
 return true
end
function M.recent(d,row,qty)
 if not d.business or not row.price or row.price<=0 then return end
 local a=d.business.recent140 or {}
 local key=row.source*1000+row.slot
 for i,v in ipairs(a) do if v.key==key then table.remove(a,i);break end end
 table.insert(a,1,{key=key,qty=qty,price=row.price})
 if #a>12 then table.remove(a) end
 d.business.recent140=a
end
-- Capture table identities as well as values. Stand projections share the
-- business, and the workshop and car can retain references into both records.
local function checkpoint(S)
 local snapshots={}
 local function capture(t)
  if type(t)~="table" or snapshots[t] then return end
  local saved={};snapshots[t]=saved
  for k,v in pairs(t) do saved[k]=v;capture(v) end
 end
 capture(S.data);capture(S.primary1000)
 local base,held=S.base1000,S.held1000
 local repair=shadetree_parts and shadetree_parts.repair510
 local undo=S.primary1000 and repair and repair.restoreSnapshot140 and repair.restoreSnapshot140(S.data)
 return function()
  for t,saved in pairs(snapshots) do
   for k in pairs(t) do if saved[k]==nil then t[k]=nil end end
   for k,v in pairs(saved) do t[k]=v end
  end
  S.base1000,S.held1000=base,held
  if undo then undo() end
 end
end
M.checkpoint=checkpoint
return M
