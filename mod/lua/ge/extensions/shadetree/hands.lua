-- Freeroam keeps its normal vehicle and walking keymaps. Only the open workshop
-- takes modified mouse input. All targets are positions in the placed bay.
local M={}
local labels={"Hand ratchet","Cordless","Torque wrench","Intake","Ignition","Connections","Heads & cam","Bottom end","Lift engine","Rotate stand","Measure","Inspect","Timing light","Diagnostics","Door","Pin garage","Work light","Tools","Open laptop","Read manual","Start here","Parts store","Adjust carb","Flip 180°","Fluids & systems","Parts & finishes","Chassis & lift","Engine lab","Computer","Body & bay 2"}
local function stage(S) return S.data.service.stage end
local function label(S,id)
 if id==6 and stage(S)=="stand" then return "Valvetrain & accessories" end
 if stage(S)=="vehicle" and shadetree_maintenance then
  if id==6 then return "Bay & accessories" end
  if id==7 then return "Heads & front drive" end
 end
 if id==9 and S.data.business and S.data.business.careerSlot==10 and not S.primary1000 then
  if S.data.service.toCar130 then return "Lower into car" end
  if stage(S)=="stand" then return "Hoist from stand" end
 end
 if id==9 then return ({vehicle="Lift engine",hoist="Lower onto stand",stand="Return to car"})[stage(S)] end
 return labels[id]
end
function M.target(S,eye,f)
 if not S or not S.centre or S.hand or S.carry or S.orbit then return end
 local best,hit=1
 local function at(id,x,y,z,r)
  if S.loft130 then
   if id==15 or id==18 or id==21 or id==22 then return end
   if id==19 or id==20 then x,y,z=shadetree_loft130.computer230(x,y,z)
   elseif id==14 then x,y=-4.78,3.65 end
  end
  local p=S.centre+S.rot*vec3(x,y,z)-eye
  local t=p:dot(f)
  if t<.06 or t>2.12 then return end
  local score=(p-f*t):length()/r
  if score<best then hit=id;best=score end
 end
 if not S.rear1000 then at(18,-2.61,-3.19,.94,.32) end
 at(15,2.86,-4.37,1.33,.135)
 if shadetree_stand and shadetree_stand.handle130 then
  local id,name=shadetree_stand.handle130(S,eye,f)
  if id then return id,name end
 end
 if S.loft130 then at(9,2.73,3.89,1.19,.185)
 elseif not S.transfer or not (S.data.business and S.data.business.careerSlot==10) then at(9,-2.37,2.12,1.04,.14) end
 if stage(S)=="stand" and not S.rear1000 then at(10,-2.42,.29,.92,.126) end

 if not S.rear1000 then at(14,3.81,1.63,1.1,.20) end
 at(19,1.41,3.58,1.08,.17)
 at(20,.72,3.58,.99,.16)
 at(21,-2.87,-3.19,1.53,.225)
 if hit then return hit,label(S,hit) end
end
-- Suggest an area without turning a near miss into an unscrew command.
local function focus(S,eye,f)
 if not eye or not f or not S.mount or stage(S)=="hoist" then return end
 local q=S.transfer and S.transfer.rot or S.rot
 local target,best=nil,1
 local function at(id,p,r)
  local v=p-eye
  local t=v:dot(f)
  if t>.06 and t<2.5 then
   local w=(v-f*t):length()/r
   if w<best then best=w;target=id end
  end
 end
 local function localHit(id,x,y,z,r) at(id,S.mount+q*vec3(x,y,z),r) end
 if S.data.service.index~=0 then localHit(8,0,0,-.38,.47);return target end
 localHit(4,0,0,.10,.17)
 localHit(5,0,-.315,-.02,.105)
 localHit(5,.235,-.32,-.082,.076)
 for _,sign in ipairs({-1,1}) do
  for i=1,4 do
   local y=(i-2.5)*.137
   localHit(5,sign*.255,y,-.203,.049)
   localHit(6,sign*.286,y,-.095,.085)
   if stage(S)=="stand" or shadetree_maintenance then localHit(7,sign*.226,y,-.161,.08) end
  end
  if stage(S)=="vehicle" then localHit(6,sign*.39,.06,-.21,.12) end
 end
 if stage(S)=="stand" then
  localHit(7,0,.36,-.214,.16)
  localHit(8,0,0,-.53,.26)
 else
  if shadetree_maintenance then localHit(7,0,.36,-.214,.16);localHit(25,.53,.31,-.06,.13);localHit(25,0,.65,-.3,.19) end
  localHit(6,.19,.39,-.1,.125)
  localHit(6,-.24,-.32,-.055,.12)
  localHit(6,0,-.435,-.17,.093)
 end
 return target
end
-- Next physical step on a bare or part-built engine, in assembly order.
-- Each returns nil once that area is complete.
local function bottomTip(d)
 local b,t=d.bottom,d.top
 local open=b.pan or b.panSeal or b.pump
 for i=1,5 do
  if not b.main[i] or b.mainBolt[2*i-1]<3 or b.mainBolt[2*i]<3 then
   if open then return "Remove the pan, pan gasket and oil pump to reach the mains." end
   return b.main[i] and "Torque main cap "..i.." to 65 ft-lb. Hold O on each bolt." or "K fits main cap "..i.."."
  end
 end
 for i=1,8 do
  if not b.piston[i] or not b.rodCap[i] or b.rodBolt[2*i-1]<3 or b.rodBolt[2*i]<3 then
   if open then return "Remove the pan, pan gasket and oil pump to reach rod "..i.."." end
   local bank=i<=4 and 1 or 2
   if b.piston[i] then return b.rodCap[i] and "Torque rod cap "..i.." to 35 ft-lb. Hold O on each bolt." or "K fits rod cap "..i.."." end
   if t.head[bank]~=0 then return "Remove head "..bank.." before fitting piston "..i.."." end
   if b.stock[b.wantRod]==0 or b.stock[b.wantPiston]==0 then return "Order rods and pistons at the laptop." end
   return "Pick up a piston from the bench for cylinder "..i..". The crank turns its journal down."
  end
 end
 if not b.pump then return b.pan and "Remove the pan to fit the oil pump." or "K fits the oil pump." end
 if not b.pickup then return b.pan and "Remove the pan to fit the pickup." or "K fits the oil pickup." end
 if not b.rearSeal then return b.flywheel and "Remove the flywheel to fit the rear seal." or "K fits the rear main seal." end
 if not b.flywheel then return "K fits the flywheel." end
 if not b.frontSeal then return t.cover and "Remove the timing cover to fit the front seal." or "K fits the front crank seal." end
 if not b.filter then return "K fits the oil filter." end
 if not b.panSeal then return "K fits the pan gasket." end
 if not b.pan then return "K fits the oil pan." end
 for i=1,8 do if b.panBolt[i]<3 then return "Tighten pan bolt "..i.."." end end
end
local function fluidTip(d)
 local b=d.bottom
 if b.oil<5 then return shadetree_maintenance and "Take the black jug in Fluids & systems. K at the oil filler pours up to 5 qt." or "K at the oil filler fills the sump to 5 qt." end
 if b.coolant<100 then
  local sealed,why=shadetree_assembly.jacket118(d)
  if not sealed then return "Coolant waits for a sealed jacket • "..why.."." end
  return shadetree_maintenance and "Take the blue jug in Fluids & systems. K at the coolant neck pours." or "K at the coolant neck fills the block."
 end
end
local front={{"camgear","cam gear"},{"crankgear","crank gear"},{"chain","timing chain"},{"seal","cover gasket"},
 {"cover","timing cover"},{"balancer","balancer"},{"pump","water pump"},{"belt","belt"}}
local function owned(t,lo,hi)
 for i=lo,hi do if t.stock[i]>0 then return true end end
end
local function topTip(d)
 local t=d.top
 if t.cam==0 then
  return owned(t,1,5) and "Take the camshaft from the bench and aim at the cam tunnel." or "Order a camshaft at the laptop."
 end
 for _,p in ipairs(front) do
  if not t[p[1]] then
   if p[1]=="crankgear" and not d.bottom.crank then return "Fit the crankshaft in Bottom end before the crank gear." end
   return "K fits the "..p[2].."."
  end
 end
 for bank=1,2 do
  if t.head[bank]==0 then
   if not t.gasket[bank] then return "K fits head gasket "..bank.."." end
   return owned(t,6,11) and "Take a head from the bench for bank "..bank.."." or "Order cylinder heads at the laptop."
  end
  local n=shadetree_top.nextBolt(t,bank)
  if n then return "Torque the head bolts to 65 ft-lb. Hold O. The shop manual has the pattern." end
  for i=bank*8-7,bank*8 do
   if not t.valve[i] then return "K fits valve "..i.."." end
   if not t.spring[i] then return "K fits spring "..i.."." end
  end
  if not t.exhaust[bank] then return "K connects exhaust "..bank.."." end
 end
end
local aux={{"starter","starter"},{"pump","fuel pump"},{"pulley","crank pulley","balancer"},{"alt","alternator"},{"fan","fan","pump"}}
local function valveTip(d)
 local t,s=d.top,d.service
 for i=1,16 do
  if not s.lifters[i] or not s.rods[i] or not s.rockers[i] or s.torque[i]<3 then
   local bank=i<=8 and 1 or 2
   if s.covers[bank] then return "Remove valve cover "..bank.." to reach rocker "..i.."." end
   if t.cam==0 then return "Lifters ride on the cam • fit it in Heads & cam first." end
   if not s.lifters[i] then return "K fits lifter "..i.."." end
   if t.head[bank]==0 then return "Fit head "..bank.." in Heads & cam before pushrod "..i.."." end
   if not s.rods[i] then return "K fits pushrod "..i.."." end
   if not t.spring[i] then return "Fit valve spring "..i.." in Heads & cam first." end
   if not s.rockers[i] then return "K seats rocker "..i.."." end
   return "Tighten rocker "..i..". Hold O."
  end
 end
 for bank=1,2 do if not s.covers[bank] then return "K fits valve cover "..bank.."." end end
 for i=1,8 do if s.bolts[i]<3 then return "Tighten cover bolt "..i.."." end end
 local a=d.aux
 if not a then return end
 for _,r in ipairs(aux) do
  if a.fitted[r[1]]==0 then
   if r[3] and not t[r[3]] then return "Fit the "..(r[3]=="pump" and "water pump" or "balancer").." in Heads & cam before the "..r[2].."." end
   return "K at the "..r[2].." mount fits the staged part."
  end
 end
end
-- Misrouted leads stay a diagnosis job. Only missing hardware is named.
local function sparkTip(d)
 local s,t=d.spark,d.top
 if t.head[1]==0 and t.head[2]==0 then return "No heads yet • coil, distributor and plugs wait on the ignition tray." end
 if not s.coil then return "K at the coil bracket fits the coil from the tray." end
 if not s.dist then
  return t.cam==0 and "The distributor drives off the cam • fit it in Heads & cam first." or "K fits the distributor, then the rotor and cap."
 end
 if not s.rotor then return "K fits the rotor." end
 if not s.cap then return "K fits the distributor cap." end
 for i=1,8 do
  if not s.plugs[i] then
   local bank=i<=4 and 1 or 2
   return t.head[bank]==0 and "Plug "..i.." needs head "..bank.." first." or "E starts plug "..i.." by hand. Tighten with the 5/8 spark socket."
  end
 end
 for i=1,8 do if s.wires[i]==0 then return "Lead "..i.." hangs loose • K attaches it, U / O select the plug." end end
end
-- A walk-up workshop only needs tools and a few actions without physical controls.
-- Keep legacy mode selectors for older non-walkable bays.
local function walkKit(S)
 local d=S.data.service
 local rows={}
 local function offer(id,title) rows[#rows+1]={id=id,name=title or label(S,id)} end
 if S.coach then offer(30,"Finish body work")
 elseif S.under then
  if not (S.lifting or S.liftBase or S.under.hand) then offer(27,"Leave chassis work") end
 else
  if S.timingLight then offer(13,"Put timing light away") end
  if not (S.loft130 or S.road170) then offer(27,"Floor jack") end
  -- The newer garage has a pendant on the hoist itself.
  if not (S.primary1000 or S.loft130 or S.road170) then offer(9) end
 end
 -- 1.1.8: the book, laptop, test tray, radio, hoist and tool chest are all
 -- things you walk up to. Paint and finishes start at the laptop.
 if not (S.loft130 or S.road170) then offer(15);offer(16) end
 local tip="Use E at a part, a diagnostic tool or a wheel. Scroll on a fastener to turn it."
 if S.diagnosis then tip="E tests a fitting or sets the probe down. Esc returns it."
 elseif S.under then tip="E rolls the jack. Scroll to pump. Place red stands, then scroll down."
 elseif d.stage=="stand" then tip="E on the silver grip flips the block. Pick up parts with E and aim at the matching mount." end
 local slot=S.data.business and S.data.business.careerSlot
 if S.liftGuide and shadetree_story800 then
  local g=shadetree_story800.transferGuide(S)
  if g then tip=g.title.."   /   "..g.objective.."   "..g.tip;offer(1004,"Stop engine guide") end
 elseif not (S.diagnosis or S.under) and (slot==8 or slot==10) and shadetree_story800 and shadetree_story800.guide then
  local g=shadetree_story800.guide(S.data)
  if g then tip=g.objective end
 end
 if S.road170 and not S.under then
  tip="E above the rear plate opens the trunk. Bring a jug or jack from the shop before setting out."
 end
 return {rows=rows,selection=1,stage=d.stage,angle=(d.index or 0)*45,mode="Workshop",tip=tip,walk240=true}
end
function M.options(S,eye,f)
 if S.rear1000 and S.centre and not S.truck700 then return walkKit(S) end
 local ids={1,2,3}
 local stand=stage(S)=="stand"
 local upright=S.data.service.index==0
 if stage(S)~="hoist" and upright then
  for _,i in ipairs({4,5,6}) do ids[#ids+1]=i end
  if stand or shadetree_maintenance then ids[#ids+1]=7 end
  if not stand then ids[#ids+1]=13 end
  if shadetree_maintenance then ids[#ids+1]=25 end
  ids[#ids+1]=26
  ids[#ids+1]=27;ids[#ids+1]=28;ids[#ids+1]=29;ids[#ids+1]=30
 end
 if stand then for _,i in ipairs({8,10,24,11}) do ids[#ids+1]=i end end
 for _,i in ipairs(S.loft130 and {9,12,14,16,21} or {9,12,14,15,16,21}) do ids[#ids+1]=i end
 local mode=S.coach and 30 or S.under and 27 or S.diagnosis and 28 or S.maintenance and 25 or S.shortblock and 8 or S.surgery and 7 or S.service and 6 or S.timingLight and 13 or S.ignition and 5 or 4
 local rows={}
 local selected=focus(S,eye,f)
 if selected==4 and shadetree_assembly.installed(S.data) then ids[#ids+1]=23 end
 local index=S.data.tool
 for n,id in ipairs(ids) do
  rows[n]={id=id,name=label(S,id),active=id==mode or id==S.data.tool}
  if selected==id then index=n end
 end
 local d=S.data.service
 local nextStep
 if d.stage=="hoist" and d.toCar130 then nextStep="E at the crane handle to lower into car. E at the stand handle to return to stand."
 elseif d.stage=="hoist" then nextStep="Use the hoist again to lower onto the stand."
 elseif mode==30 then nextStep="Tab selects tools. Scroll over the bolts, then E to carry, fit or place. Spare panels lean by the roll-up door."
 elseif mode==25 then nextStep="E takes a jug from the fluid station. E on the funnel pours. Set the catch basin under the sump before draining."
 elseif stand and not S.data.bottom.crank then
  local b=S.data.bottom
  if b.pan or b.panSeal or b.pump then nextStep="Remove the pan, gasket and oil pump to uncover the main saddles."
  elseif b.stock[b.wantCrank]==0 then nextStep="Order a rotating kit at the laptop. Collect the parcel before fitting the crank."
  else nextStep=(upright and "Flip the stand 180° first. " or "").."Take the crank from the bench and aim between the main saddles." end
 elseif stand and mode==8 then
  nextStep=bottomTip(S.data) or fluidTip(S.data) or "Bottom end complete • U / O at the crank nose turns it 15° a step."
 elseif not upright then nextStep="Work on the bottom end or return to 0° for the heads."
 elseif mode==7 and not stand then nextStep="Remove valve covers in Bay & accessories to reach the heads. Pull the engine to change the cam."
 elseif stand and mode==7 then nextStep=topTip(S.data) or "Top end complete • Valvetrain & accessories next."
 elseif stand and mode==6 then nextStep=valveTip(S.data) or "Valvetrain and accessories complete. K at a mount swaps a staged part."
 elseif stand and mode==5 and sparkTip(S.data) then nextStep=sparkTip(S.data)
 elseif stand and mode==4 and not shadetree_assembly.manifold(S.data) then
  local t=S.data.top
  if not S.data.bottom.piston[1] then nextStep="Install the main caps, torque their bolts, then pick up pistons from the bench."
  elseif t.head[1]==0 or t.head[2]==0 then nextStep="Select Heads & cam for head gaskets. Take the castings from the bench."
  else nextStep="Fit both intake gaskets, then bring the manifold from the bench." end
 elseif mode==4 then
  local top=shadetree_assembly.top(S.data)
  if S.rear1000 and top==5 then nextStep="Tap Alt J to lean. Scroll down to free the wing nut. E lifts the lid and nut together."
  elseif S.rear1000 and top==1 then nextStep="Hold Alt I to inspect. Disconnect fuel, throttle and vacuum. Scroll on each 1/2 in nut."
  elseif S.rear1000 and top==0 and shadetree_assembly.manifold(S.data) then nextStep="Eight 9/16 in intake bolts. Hold Alt I to inspect."
  elseif top==0 and not shadetree_assembly.manifold(S.data) then nextStep="Fit both intake gaskets and the manifold. The 9/16 in socket fits the rails."
  elseif top==5 then
   nextStep=S.data.wing==0 and "Aim at the loose wing nut. K lifts it. Set it on a free bench square with K."
    or "Air cleaner • Aim at the wing nut. Hold U to loosen or O to tighten. K lifts the loose nut."
  elseif top==4 then nextStep="K lifts the lid. Set it on the bench before lifting the filter. Refit the wing nut last."
  elseif top==3 then nextStep="K lifts the air filter. Refit the filter, lid and wing nut in that order."
  elseif top==2 then nextStep="Lift the base to reach the carb, or refit the filter with K."
  elseif top==1 then nextStep="To remove the carb, release its lines and use the bench ratchet with a 1/2 in socket."
  else nextStep="Aim the ratchet at an intake bolt. Hold U to loosen or O to tighten." end
 elseif d.stage=="vehicle" and mode==6 then
  local can,msg=shadetree_assembly.canLift(S.data)
  nextStep=can and "Ready to lift. Use the red hoist control." or "Before lifting • "..msg
 elseif mode==5 then nextStep="Aim at a lead and use K to disconnect. U and O select the plug."
 elseif mode==13 then nextStep="Loosen the 9/16 in hold-down and scroll on the distributor. Tighten it after checking timing."
 else nextStep="Aim at a fastener. Hold U to loosen or O to tighten." end
 if S.rear1000 then
  local slot=S.data.business and S.data.business.careerSlot
  if S.diagnosis then nextStep="Choose Return diagnostic tools to free your hands. Esc also puts the probes away."
  elseif (slot==8 or slot==10) and mode==4 and shadetree_story800 and shadetree_story800.guide then
   local g=shadetree_story800.guide(S.data)
   if g then nextStep=g.objective end
  elseif mode==4 and shadetree_assembly.top(S.data)==3 then nextStep="E lifts the filter. Refit the filter and lid, then scroll up on the wing nut."
  elseif mode==6 and stand then nextStep=valveTip(S.data) or "Pick up each replacement from the shelves. E seats it at its mount." end
 end
 if S.liftGuide and shadetree_story800 then
  local g=shadetree_story800.transferGuide(S)
  if g then
   nextStep=g.title.."   /   "..g.objective.."   "..g.tip
   rows[#rows+1]={id=1004,name="Stop engine guide"}
  end
 end
 return {rows=rows,selection=index,focus=selected and label(S,selected),stage=d.stage,angle=d.index*45,tool=labels[S.data.tool],mode=label(S,mode),tip=nextStep}
end
return M
