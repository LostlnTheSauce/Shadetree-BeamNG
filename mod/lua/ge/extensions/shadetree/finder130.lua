-- Optional orientation on the notebook card, never changes aim or tool.
local M={}
local function loose(S,key)
 local b=S.data.bay1000
 local o=b and b.items[key]
 if not o or S.grip10==key then return end
 local c=S.spot095
 local n=type(o.chest095)=="table" and o.chest095.n
 if c and type(n)=="number" and n>=1 and n<=6 and o.z< -4 then
  local offset=quatFromEuler(0,0,c.t*math.pi*.5)*vec3(.26,0,0)
  return S.centre+S.rot*(vec3(c.x,c.y,.105+n*.115)+offset),"Tool chest / Drawer "..n
 end
 local p=S.centre+S.rot*vec3(o.x,o.y,o.z+o.h*.5)
 if math.abs(o.y-6.97)>.34 then return p,"Loose part" end
 if S.loft130 and math.abs(o.z-1.04)<.1 then
  local main=tonumber(key:match("^crate_shortblock_main(%d+)$"))
  local rod=tonumber(key:match("^crate_shortblock_rodCap(%d+)$"))
  if main and math.abs(o.x-(2.52+.21*main))<.07 then return p,"Main M"..main end
  if rod and math.abs(o.x-(3.61+.148*rod))<.07 then return p,"Rod R"..rod end
 end
 local n=math.floor((o.z-.18)/.51+.5)*3+2
 if S.loft130 then n=o.z>1.22 and 11 or o.z>.86 and 8 or o.z>.42 and 5 or 2 end
 local dx=o.x-(o.x<0 and -1.85 or 3.73)
 return p,(o.x<0 and "Shelf L" or "Shelf R")..(n+(dx<-.45 and -1 or dx>.45 and 1 or 0))
end
local lower={["rear crank seal"]="rearSeal",flywheel="flywheel",["front crank seal"]="frontSeal",["oil filter"]="filter",["oil pump"]="pump",pickup="pickup",["oil pickup"]="pickup",["oil pan gasket"]="panSeal",["oil pan"]="pan"}
local front={["cam gear"]="camgear",["crank gear"]="crankgear",["timing chain"]="chain",["timing cover gasket"]="seal",["timing cover"]="cover",["water pump"]="pump",balancer="balancer",belt="belt",["inner water pump belt"]="belt"}
local bolt={["Main bolts"]="mainBolt",["Rod bolts"]="rodBolt",["Oil pan"]="panBolt"}
local function target(S,g)
 if S.primary1000 and g.focus then
  if g.focus=="plugLoupe" then return (S.diagnosisTargets or {}).plug,"Plug loupe" end
  return (S.sparkTargets or {})[g.focus],"Blue stand"
 end
 local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 local title=g.title
 local jug=S.fluids1000 and S.fluids1000.held
 if jug=="basin" then
  g.title="Catch basin"
  g.objective="Slide the basin beneath the drain you want to open."
  g.tip="Aim at the floor. E sets it down and G puts it back."
  return
 end
 if jug=="coolant" or jug=="oil" then
  local oil=jug=="oil"
  local pouring=S.fluids1000.pouring
  g.title=oil and "Engine oil" or "Coolant"
  g.objective=pouring and "E   Pause the flow." or oil and "E   Pour into the oil filler." or "E   Pour into the radiator."
  g.tip=pouring and "Flow stops at full. Set the jug down with E." or "Aim at the funnel. Press E again to pause."
  return (S.maintenanceTargets or {})[oil and "oilFill" or "coolantFill"],"Filler"
 end
 if g.looseKey then return loose(S,g.looseKey) end
 if title=="Valvetrain" and g.focus then
  local name=g.focus:match("^%a+")
  local sku=({lifter=7,rod=12})[name]
  local spare,skip=nil,{}
  local R=shadetree_parts and shadetree_parts.repair510
  for key,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
   local m=o.minor
   local matching=m and m.kind=="service" and m.id:match("^%a+")==name
   if matching then skip[m.id]=true
   elseif sku and o.repair510 and o.repair510.sku==sku then
    local owner=R and R.owner090(S.data,o)
    matching=not owner or owner==S.data.serial
   end
   if matching then
    if S.grip10==key then return (S.serviceTargets or {})[g.focus],"Fit to V8" end
    if not spare or key<spare then spare=key end
   end
  end
  local pockets=S.tray140 or {}
  if pockets[g.focus] and not skip[g.focus] then return pockets[g.focus],"Parts tray" end
  for i=1,16 do
   local key=name..i
   if pockets[key] and not skip[key] then return pockets[key],"Parts tray" end
  end
  if spare then return loose(S,spare) end
 end
 local i=tonumber(g.objective:match("%d+"))
 local b,cart,items,sys=S.bottomTargets or {},S.cartTargets or {},S.fixtures1000Targets or {},S.maintenanceTargets or {}
 if S.liftGuide and g.focus then
  local p=(S.serviceTargets or {})[g.focus] or (S.pos or {})[g.focus]
  if p then return p,"Fitting" end
 end
 local engine=S.transfer and S.transfer.mount or S.mount
 local function minor(key,targets)
  if S.grip10==key then
   g.tip="In hand   /   Aim at its seat and press E."
   return targets[key:match("([^_]+)$")] or engine,"Fit to V8"
  end
  return loose(S,key)
 end
 if title=="Blue engine stand" then
  local x,y=3.74,4.62
  if shadetree_stand and shadetree_stand.roll070 then x,y=shadetree_stand.roll070.coords(S) end
  return at(x+.232,y-.63,.84),"Stand grip"
 end
 if title=="Crankshaft" or title=="Camshaft" then
  local id=title=="Crankshaft" and 3 or 1
  if S.carry and S.carry.kind==id then
   g.objective=id==3 and "E   Fit the crank across the five main saddles." or "E   Slide the cam into the front bore."
   g.tip="Hold the part over the opening until the fit prompt appears."
   return id==3 and b.crank or (S.surgeryTargets or {}).cam or engine,"Blue stand"
  end
  return cart[id] or S.handlingTargets and S.handlingTargets[id],cart.build142 and "Center workbench" or S.loft130 and "Parts bench" or "Parts cart"
 end
 if title=="Main caps" then
  if g.focus then return b[g.focus] or engine,"Fit to V8" end
  return minor("crate_shortblock_main"..i,b)
 end
 if title=="Rod caps" then
  -- Any cap fits any rod: point at the open seat, or at whichever cap is left.
  local all=S.data.bay1000 and S.data.bay1000.items or {}
  local function cap(o) return o and (o.repair510 and o.repair510.sku==2 or o.minor and tostring(o.minor.id):find("^rodCap")) end
  if S.grip10 and cap(all[S.grip10]) then
   g.tip="In hand   /   Aim at any open rod and press E."
   return b["rodCap"..i] or engine,"Fit to V8"
  end
  local key="crate_shortblock_rodCap"..i
  if not all[key] then
   key=nil
   for k,o in pairs(all) do if cap(o) and not o.box170 and (not key or tostring(k)<tostring(key)) then key=k end end
  end
  return key and loose(S,key)
 end
 if bolt[title] then return b[bolt[title]..i],"Bolt "..i end
 if title=="Lower end" then
  local id=lower[g.objective:match("Fit the (.-)%.")]
  if id then return minor("crate_shortblock_"..id,b) end
 elseif title=="Front drive" then
  local id=front[g.objective:match("Fit the (.-) at the")]
  if id then return minor("crate_surgery_"..id,S.surgeryTargets or {}) end
 elseif title=="Piston and rod" then
  if S.carry and S.carry.kind==4 then
   g.objective="E   Fit the assembly in any empty bore."
   g.tip="Aim at a bore to check the fit. The rack number can differ from the bore number."
   return engine,"Blue stand"
  end
  for slot=1,8 do
   local item=items["piston"..slot]
   if item then return item.pos,"Piston rack" end
  end
  for key,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
   if o.cargo and o.cargo.k=="piston" then
    g.objective="E   Pick up an assembly where you left it."
    g.tip="Fit it in any empty bore on the blue stand."
    return loose(S,key)
   end
  end
  return at(1.535,6.83,1.16),"Piston rack"
 elseif title=="Head bench" then return at(.23,6.6,1.07),"Head cradles"
 elseif (title=="Head gasket" or title=="Cover gasket") and i then
  -- Strips and sheets are interchangeable. Follow the physical part, even
  -- after it changes shelf or the first one was fitted to the other bank.
  local head=title=="Head gasket"
  local sku=head and 11 or 20
  local all=S.data.bay1000 and S.data.bay1000.items or {}
  local spare,lid
  local R=shadetree_parts and shadetree_parts.repair510
  for k,o in pairs(all) do
   local m=o.minor
   if m and m.kind=="service" and m.id=="cover"..i then lid=k end
   if not o.box170 and (o.repair510 and o.repair510.sku==sku or head and m and m.kind=="surgery" and m.id=="gasket"..i) then
    local owner=R and R.owner090(S.data,o)
    if (not owner or owner==S.data.serial) and (not spare or k==S.grip10 or spare~=S.grip10 and k<spare) then spare=k end
   end
  end
  if not head and lid and lid==S.grip10 then
   g.tip="Set the cover down with E, then pick up a gasket."
  end
  if spare and spare==S.grip10 then
   if head then
    g.tip="Aim at the flat face of the block and press E."
    return (S.surgeryTargets or {})["gasket"..i] or engine,"Fit to V8"
   end
   g.tip="Aim at the loose cover and press E to seat the gasket."
   if lid then return loose(S,lid) end
  elseif spare then
   local p,label=loose(S,spare)
   if head and p and math.abs(all[spare].x-.73)<.19 and math.abs(all[spare].y-6.675)<.16 then label="Center workbench" end
   return p,label
  end
 elseif title=="Ready for the crane" or title=="On the chains" or title=="Engine out" or title=="Ready to lift" and S.loft130 then
  if S.loft130 then
   return at(2.73,3.89,1.19),"Red hoist control"
  end
  return at(-1.72,3.55,1.24),"Red crane"
 elseif title:find("Charging",1,true) or title:find("Battery charged",1,true) or title:find("Battery out",1,true) and S.grip10 and g.objective:find("orange",1,true) then
  local a=shadetree_battery130.site(S)
  return at(a.x,a.y,1.03),"Charger"
 elseif title:lower():find("battery",1,true) and S.data.vehicle600 and S.data.vehicle600.rear160 and S.batteryAccess160 and S.batteryAccess160.latch then
  g.tip="Press E above the rear plate, then look inside on the right."
  return S.batteryAccess160.latch,"Trunk latch"
 elseif title:lower():find("battery",1,true) and sys.battery then return sys.battery,"Battery tray"
 elseif title=="Oil low" or title=="Coolant low" then
  local oil=title=="Oil low"
  if S.fluids1000 and S.fluids1000.held then
   g.objective=oil and "E   Pour into the oil filler." or "E   Pour into the radiator."
   g.tip="E pauses the flow. Aim at a clear surface to set the jug down."
   return sys[oil and "oilFill" or "coolantFill"],"Filler"
  end
  local key=oil and "oilJug" or "coolantJug"
  local b=S.data.business
  return sys[key],b and b.spots350 and b.spots350[key] and (oil and "Oil jug" or "Coolant jug") or S.loft130 and "Under left bench" or "Fluid cart"
 elseif title=="Old fuel filter" then return at(S.loft130 and -3.24 or 1.41,S.loft130 and -3.43 or 3.6,1.08),"Laptop" end
end
function M.point(S,g)
 local p,label=target(S,g)
 if not p or not label then return end
 local v=p-core_camera.getPosition()
 local meters=v:length()
 if meters<.05 or meters>45 then return end
 local f=core_camera.getForward()
 local dir=v:normalized()
 local dot=dir:dot(f)
 local side=dir:dot(f:cross(vec3(0,0,1)))
 local word=dot>.98 and "Ahead" or dot<-.68 and "Turn around" or math.abs(side)>.14 and (side>0 and "Right" or "Left") or dir.z<f.z and "Look down" or "Look up"
 g.bearing=string.format("%s    /    %s   %.1f m",label,word,math.floor(meters*5+.5)/5)
end
return M
