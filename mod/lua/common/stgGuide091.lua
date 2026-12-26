-- Apprentice cards for a customer's part in the hand or under the reticle.
-- Teach where it goes and how to compare it. Never read out wear, name the
-- failed part or change the save.
local G={}
local engineBase=2147483648
local corners={"front left","front right","rear left","rear right"}
-- label, what to look at, how it goes back on
local parts={
 battery={"Battery","Compare the case and both posts.","Red clamp first, black clamp last. 1/2 in on both."},
 positive={"Positive cable","Look at the clamp and where the wire goes into it.","It joins the junction post to the red battery clamp."},
 ground={"Ground strap","Look along the braid and at both lugs.","It joins the block lug to the black battery clamp. 1/2 in on both."},
 pumpBelt={"Inner pump belt","Flex the belt to see between the sidewalls.","It sits behind the outer belt and the fan."},
 pumpFan={"Fan","Check the hub and blade roots.","Refit all four fasteners on the pump flange."},
 belt={"Alternator V-belt","Look at the sidewalls all the way round.","It slips on with both alternator bolts loose. Tighten them after."},
 radiator={"Radiator","Look over the core, tanks and hose necks.","Close the drain and cap before fitting. Bolts, hose clamps, then coolant."},
 cleaner={"Air cleaner","Check the element and the carb seat under it.","Fuel line and carb nuts go tight before it covers them."},
 carb={"Carburetor","Compare both bores and the base.","Four 1/2 in nuts, then the 5/8 in fuel line. The air cleaner goes on last."},
 plug={"Spark plug","Read the tip and gap beside its neighbors.","5/8 in spark socket, then press the boot on."},
 disc={"Brake rotor","Compare both faces with the rotor across the axle.","It seats over a tight hub, before the pads and caliper."},
 pad={"Brake pads","Compare the lining on both pads, then across the axle.","Pads go in after the rotor. The caliper comes off its hook last."},
 drum={"Brake drum","Look at the inside face where the shoes ride.","It goes on after the shoes, springs and cups."},
 shoe={"Brake shoes","Compare the lining on both shoes, then across the axle.","Seat both shoes, then springs and cups. The drum covers them."},
 shock={"Front shock","Compare the body and shaft with the one across the axle.","Start both mounts before tightening either one."},
 rearShock={"Rear shock","Compare the body and shaft with the one across the axle.","Start both mounts before tightening either one."},
 hub={"Front hub","Look at the bearing seats and the studs.","Tighten the spindle nut before the rotor goes on."},
 caliper={"Brake caliper","Look at the piston seal and guide pins.","Hang it on the hook, connect the hose, then bleed the line."},
 tie={"Tie rod end","Compare the joint and boot with the other side.","Tighten both ends before the wheel goes back on."},
 hose={"Brake hose","Look along the whole length and at both ends.","Tighten the union, then bleed at the 3/8 in screw."},
 wheel={"Customer wheel","Look at the tread across its full width.","Five 3/4 in nuts, snugged in a star, then run tight."},
 cap={"Hubcap","Keep it with its wheel.","It clips on after all five nuts are tight."},
}
local cornered={disc=true,pad=true,drum=true,shoe=true,shock=true,rearShock=true,hub=true,caliper=true,tie=true,hose=true,wheel=true,cap=true}
local pieces={
 bowl={"Fuel bowl","Look into the corners for varnish. Lift the float and pump off before washing.","Float, pump and gasket go in first. Then four 3/8 in screws."},
 jets={"Metering jets","Hold Alt I and look through each bore toward a light.","Rinse at the washer spout, dry at the red nozzle. They seat with the screwdriver."},
 seal={"Bowl gasket","Look around the whole edge and each screw hole.","Keep it out of the solvent. Seat it flat before the bowl."},
 pump={"Accelerator pump","Look over the diaphragm and its edge.","Keep it out of the solvent. It seats in the primary bowl."},
 valve={"Power valve","Look at the diaphragm behind the threads.","Keep it out of the solvent. It takes the 1 in wrench."},
 float={"Float","Look at the hinge and along the float body.","Seat it in the loose bowl before the bowl goes back on."},
}
-- The same pieces while they are still on the customer's open carburetor.
local fitted={
 bolt={"Bowl screws","Four 3/8 in screws hold each bowl.","The 5/8 in fuel line comes loose before the primary bowl."},
 bowl={"Fuel bowl","Four 3/8 in screws hold it. Take it off to see the jets.","The 5/8 in fuel line comes loose before the primary bowl."},
 jets={"Metering jets","The screwdriver turns them out. Compare left with right.","Look through each bore toward a light before choosing to wash or replace."},
 seal={"Bowl gasket","It sits between the bowl and the body. Look around its edge.","Lift it clear before using solvent."},
 valve={"Power valve","It threads in between the primary jets. 1 in wrench.","Its diaphragm stays out of the solvent."},
}
-- Service items that only ever belong to the player's own car.
local project={oilCan=true,tray160=true,fuelElement=true,spentFilter=true}
local function t(x) return type(x)=="table" and x or {} end
local function say(title,objective,tip) return {title=title,objective=objective,tip=tip} end
local function ticket(d) return t(t(t(d).business).service600).job end
-- Coach refreshes its copy on a slower beat. Check it against the ticket in
-- the save so a closed or replaced job can't leave its objective behind.
function G.fresh(S)
 local j,job=ticket(S.data),S.job
 if type(j)~="table" or not job or not S.bayCar or S.bayCar==S.id then return false end
 if S.bayData and S.bayData~=S.data then return false end
 return job.ticket==j.n or job.ticket==nil and not j.live30
end
-- Returns the Bay 2 ticket, or the serial of a customer engine.
function G.owner(d,v)
 local shop=shadetree_parts and shadetree_parts.repair510
 local serial=shop and shop.owner090 and shop.owner090(d,v)
 if serial then return nil,serial end
 local n=t(v.cb065).owner090
 if n and n>engineBase then return nil,n-engineBase end
 return n or t(v.part090).owner or t(v.trim090).owner or v.ticket080
end
local function held(S)
 local items=t(t(S.data).bay1000).items
 return S.grip10 and items and items[S.grip10]
end
local function aimed(S,eye,f)
 if S.grip10 or S.hand or S.carry or not eye or not f then return end
 if S.cbCustomer080 and G.fresh(S) then
  local carb=shadetree_metering900 and shadetree_metering900.rebuild065
  local hit=carb and carb.target(S,eye,f)
  if hit and hit.customer and fitted[hit.kind] then return nil,fitted[hit.kind] end
 end
 local bay=shadetree_bay1000
 local id=bay and bay.looseAt240 and bay.looseAt240(S,eye,f)
 return id and S.data.bay1000.items[id]
end
local function describe(v)
 local p,trim=t(v.part090),t(v.trim090)
 local kind=v.cb065 and v.cb065.kind or p.kind or trim.kind or v.ticket080 and not v.ticketPart080 and "wheel"
 local r=v.cb065 and pieces[kind] or parts[kind]
 return r or {v.label or "Customer part","Compare it with the matching part on the car.","Keep it with the Bay 2 car."},kind,p.corner or trim.corner
end
local function other(name,serial)
 if serial then return say("Customer engine   /   "..name,"Return this part to customer engine #"..serial..".","Keep it apart from Bay 2 and your own project.") end
 return say("Customer part   /   "..name,"This came off another customer's car.","Set it aside. It won't fit this job or your own project.")
end
-- True when the hand holds something for the player's own car.
function G.project(S)
 if S.carry then return true end
 local v=held(S)
 if not v then return false end
 local n,serial=G.owner(S.data,v)
 if n or serial or v.cb065 then return false end
 return not v.part090 or project[v.part090.kind]==true
end
-- The second result is true for the open Bay 2 job.
function G.card(S,eye,f)
 if type(S)~="table" or type(S.data)~="table" then return end
 local v,open=held(S)
 local inHand=v~=nil and v~=false
 if not inHand then
  -- A picker without its scene should cost the hint, not the whole HUD.
  local ok,a,b=pcall(aimed,S,eye,f)
  if ok then v,open=a,b end
 end
 local job=G.fresh(S) and S.job or nil
 local bay="Bay 2   /   "..(job and job.name and job.name.."   /   " or "")
 if open then return say(bay..open[1],open[2],open[3]),true end
 if not v then return end
 local n,serial=G.owner(S.data,v)
 if not n and not serial then return end
 local r,kind,i=describe(v)
 if serial then
  -- The stand has its own work card once this engine is on it.
  if serial==S.data.serial then return end
  return other(r[1],serial)
 end
 if n~=t(ticket(S.data)).n then return other(r[1]) end
 if job and job.ready then
  if not inHand then return end
  return say(bay..r[1],"Set the removed part down clear of the car.",job.onRig and "Lower the Bay 2 car and move any stands clear." or "Laptop   /   Service bay   /   Hand back"),true
 end
 local place=""
 if kind=="plug" and i then place="Cylinder "..i..". "
 elseif cornered[kind] and corners[i] then place="Goes "..corners[i]..". " end
 return say(bay..r[1],r[2],place..r[3]),true
end
-- Service cards pick their pointer from the actual fault. Keep readings the
-- player has taken and work already chosen, but don't point at the answer.
function G.service(card,point,job)
 if not card or job.task or job.ready then return card,point end
 if job.live30 then
  if job.recheck or job.test or job.carb080 or job.open090 or job.last then return card,point end
  return card,job.first=="bayStart" and point or nil
 end
 for _,r in ipairs(job.faults or {}) do if r.seen and not r.done then return card,point end end
 card.tip=job.hint or "Compare both sides before taking anything apart."
 return card
end
return G
