-- New stand complaints share installed wear with the player's vehicle. The
-- receipt indices live here only. They never enter the 79-field VM packet.
local M={}
local pumps={"upperHose","lowerHose","radiator","thermostat","pump","frontSeal","rearSeal","panSeal","seal","cover1","cover2","intake1","intake2"}
local names={jetclog={117,117},pumptear={118,118},pvsplit={119,119},wetbowl={120,120},pushrod={80,95},conrod={96,103},waterpump={108,108},frontseal={109,109},panseal={111,111},timingseal={112,112},lidseal={113,114}}
-- Apprentice tips shared by faults that look alike from outside.
local FUEL="Note when it acts up: at idle, on a quick stab or on a long pull. Four corner bolts free the front bowl. Set it on a bench and look over both sides."
local OIL="Oil runs down and blows back. Find the highest wet spot, then check the joint above it. Drain the oil before rolling the engine over."
local extra={
 jetclog={tier=1,hours=1.4,parts=8,name="restricted main circuit",
 say="Idles all day but it won't take a hill.",hint=FUEL,
 left="Still runs out of steam under load.",admit="Lost power climbing a grade.",soft="poor pulling power",run="The mixture goes lean as it comes onto the main circuit."},
 pumptear={tier=1,hours=1.3,parts=12,name="damaged pump diaphragm",
 say="It falls on its face if I stab the gas.",hint=FUEL,
 left="Still bogs on a sudden throttle opening.",admit="Hesitates leaving a light.",soft="a stumble",run="A fast throttle change gives a momentary lean stumble."},
 pvsplit={tier=1,hours=1.4,parts=16,name="power valve leak",
 say="It backfired once. Now it stinks of gas at every stop.",hint=FUEL,
 left="Still loads up at idle.",admit="Runs rich at low speed.",soft="sooty exhaust",run="Heavy fuel smell at idle, clearing as speed rises."},
 wetbowl={tier=1,hours=1.2,parts=4,name="fuel bowl leak",
 say="A wet mark appears below the air cleaner.",hint="Fuel runs down. Follow the wet mark to its highest point before undoing anything. Four corner bolts free the front bowl.",
 left="Still wet along the lower seam.",admit="Fuel smell around the carb.",soft="a fuel smell",run="A damp line forms near the front of the carb."},
 pushrod={tier=0,hours=1.5,parts=15,name="bent pushrod",
  say="Missed a shift. Now it ticks on one side and runs a little rough.",
  hint="Compare rocker travel over two full turns of the crank. Set anything you remove beside its neighbor and compare the two.",
  left="Still ticking on one side.",admit="Developed a tick after a missed shift.",soft="a tick after a missed shift",
  run="A tick near cylinder %d. Compression is a little low but it holds air."},
 lidseal={tier=0,hours=1,parts=14,name="valve cover gasket leak",
  say="Smells like hot oil at a stop. There's never a spot on the driveway.",
  hint=OIL,
  left="Oil is still reaching the exhaust.",admit="Oil smell after a long run.",soft="oil on the exhaust",
  run="Fresh oil on the manifold below a valve cover."},
 waterpump={tier=1,hours=2.1,parts=48,name="water pump leak",
  say="I keep adding coolant. There are green specks all over the front of the engine bay.",
  hint="Coolant dries where it lands. Follow the residue up to where it starts and check the hose joints on the way.",
  left="Coolant is still escaping at the front.",admit="Keeps leaving green spots on the driveway.",soft="a little coolant loss",
  run="A bead forms below the pump shaft."},
 frontseal={tier=1,hours=2.6,parts=9,name="front crank seal leak",
  say="Something slings oil onto the belts. I wipe it off and it's back the next day.",
  hint=OIL,
  left="Still flinging oil from the lower pulley.",admit="Needs a rag under the front pulley.",soft="oil thrown up on a belt",
  run="Oil creeps around the balancer hub."},
 timingseal={tier=1,hours=2.5,parts=12,name="timing cover leak",
  say="Oil runs down the front and collects on the pan lip. I can't see where it starts.",
  hint=OIL,
  left="There's still oil down the front of the block.",admit="Oily at the front.",soft="an oily pan lip",
  run="Oil traces the outside edge of the front cover."},
 panseal={tier=1,hours=1.8,parts=14,name="pan gasket leak",
  say="Leaves a few drops of oil on the driveway. I can't tell where they start.",
  hint=OIL,
  left="Still drips underneath.",admit="Leaves drops of oil under the block.",soft="a few drops under the engine",
  run="Oil beads along the sump rail."},
 conrod={tier=2,hours=6.5,parts=39,name="bent connecting rod",
  say="Got caught in that big storm. Since then it shakes and has less power.",
  hint="Compare compression with leak-down on the same cylinder. If it reads low but holds air, compare what moves: rocker travel, then piston height at the top of the stroke.",
  left="There's still a shake under load.",admit="Doesn't pull like it did before the flood.",soft="a shake under load",
  run="Cylinder %d has low compression but little leakage. Adding oil makes no difference."},
}
-- Keep this sequence stable. Older offers and accepted jobs retain their
-- original generator. Fresh listings mark which selection they rolled.
local regular={{"pushrod","lidseal"},{"waterpump","frontseal","panseal","timingseal"},{"conrod"}}
local used={"pushrod","lidseal","waterpump","frontseal","panseal","timingseal","conrod"}
function M.expand(faults,admit,soft,run,groups)
 for key,f in pairs(extra) do
  faults[key],admit[key],soft[key],run[key]=f,f.admit,f.soft,f.run
 end
 groups[#groups+1]={80,95,"pushrods"}
 groups[#groups+1]={96,103,"connecting rods"}
 groups[#groups+1]={117,120,"carburetor parts"}
 groups[#groups+1]={108,116,"cooling and sealing parts"}
end
function M.ready()
 return shadetree_parts and shadetree_parts.repair510 and shadetree_parts.repair510.setPush
  and shadetree_health and shadetree_health.setBend056 and shadetree_systems and shadetree_systems.cool550
  and shadetree_bay1000 and shadetree_delivery170
end
function M.pick(tier,r)
 local group=tier and regular[tier+1] or used
 return group[r(1,#group)]
end
function M.id(k,cyl,n)
 if k=="pushrod" then return 79+2*cyl-(n or 0)%2 end
 if k=="conrod" then return 95+cyl end
 if k=="lidseal" then return cyl<=4 and 113 or 114 end
 return names[k] and names[k][1]
end
function M.key(s)
 if s and s>79 then
  for k,p in pairs(names) do if s>=p[1] and s<=p[2] then return k end end
 end
end
function M.read(e,s)
 if s>=117 then return shadetree_metering900 and shadetree_metering900.rebuild065 and shadetree_metering900.rebuild065.read(e,s) or 0 end
 if s<=79 then return e.health and e.health.damage[s] or 0 end
 if s<=95 then
  local r=shadetree_parts and shadetree_parts.repair510
  return r and r.pushWear(e,s-79) or 0
 end
 if s<=103 then return shadetree_health and shadetree_health.bend056 and shadetree_health.bend056(e,s-95) or 0 end
 local c=shadetree_systems and shadetree_systems.cool550
 return c and c.wear(e,pumps[s-103]) or 0
end
function M.seed(e,s,w)
 if s>=117 then return shadetree_metering900.rebuild065.seed(e,s,w) end
 if s<=79 then e.health.damage[s]=math.max(e.health.damage[s],w)
 elseif s<=95 then shadetree_parts.repair510.setPush(e,s-79,w)
 elseif s<=103 then shadetree_health.setBend056(e,s-95,w)
 else shadetree_systems.cool550.seed(e,pumps[s-103],w) end
end
function M.capture(e)
 local a={}
 for i=1,120 do a[i]=M.read(e,i) end
 return a
end
function M.suspect(e)
 for i=80,120 do
  if (i<=103 or i>=108) and M.read(e,i)>43 then return true end
 end
end
return M
