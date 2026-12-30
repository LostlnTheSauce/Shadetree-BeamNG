-- Fluids belong to the engine. The bottles and their resting spots belong to the shop.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
M.oil090=extensions and require("stgOil090") or dofile("mod/lua/common/stgOil090.lua")
local basin=extensions and require("stgBasin070") or dofile("mod/lua/common/stgBasin070.lua")
local wear513=extensions and require("stgServiceWear513")
local up=vec3(0,0,1)
local fittings={
 radiator={0,.65,-.313},thermostat={0,.182,-.057},electricFan={0,.704,-.30},
 battery={.53,.31,-.06},fuelFilter={.413,.324,.024},regulator={.462,-.068,-.135},
 electricPump={.45,-.205,-.115}
}
local ends={
 upperHose={.25,.598,-.117},lowerHose={-.238,.598,-.411},positive={.607,.31,-.011},
 ground={.453,.31,-.011},starterCable={.228,-.17,-.293},chargeCable={-.257,.318,-.082},feed={.413,.213,.006}
}
-- One end stays attached until the player lifts the hose off the engine.
-- Scroll the clamp or use the screwdriver shortcut at its free end.
local free150={upperHose={.294,.537,-.065},lowerHose={-.280,.537,-.300},
 starterCable={.386,-.094,-.028},chargeCable={-.288,.382,-.030}}
local jugs={oilJug="oil",coolantJug="coolant"}
local amounts={oil=5,coolant=100}
local function sound(k)
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound(k) end
end
function M.toggle(S)
 if not S or not S.centre or S.hand or S.carry or S.data.service.stage=="hoist" or S.data.service.index~=0 then
  return false,"Use an upright engine with free hands"
 end
 S.maintenance=not S.maintenance and {} or nil
 S.surgery,S.service,S.shortblock,S.ignition,S.timingLight=false,false,false,false,false
 S.hold=nil
 return true
end
local function info(m,msg)
 m.message=msg;m.ttl=2
 return true,msg
end
local function ready(d,k)
 if k=="oil" then
  if not d.bottom.pan then return false,"Fit the oil pan" end
  if d.bottom.drainOpen then return false,"Replace the drain plug" end
  if not d.bottom.filter then return false,"Install the oil filter" end
  if (d.bottom.filterTurns090 or 3)<3 then return false,"Tighten the oil filter by hand" end
 else
  if d.bottom.petcockOpen then return false,"Close the coolant drain first" end
  -- Missing gaskets and loose bolts take the coolant and lose it again.
  local ok,msg=shadetree_assembly.jacket118(d)
  if not ok then return false,msg end
  if d.service.stage=="vehicle" and d.systems then
   local s=d.systems
   if s.fitted.radiator==0 or not s.links.upperHose or not s.links.lowerHose then return false,"Fit radiator and both hoses" end
  end
 end
 if d.bottom[k]>=amounts[k] then return false,"Already full" end
 return true
end
M.ready130=ready
function M.use(S,k,delta)
 local post=shadetree_battery130 and (k=="positive" or k=="ground")
 if shadetree_battery130 then k=shadetree_battery130.key(k) end
 local m,d=S.maintenance,S.data
 local b=d.bottom
 if not m then return false,"Select fluids & systems" end
 if m.pouring then
  m.pouring=nil
  if shadetree_dipstick130 then shadetree_dipstick130.change(S,m,"stop") end
  return info(m,"Pour stopped")
 end
 if m.held=="pad080" then return basin.cover(S,m,core_camera.getPosition(),core_camera.getForward(),true) end
 if m.held then
  if shadetree_dipstick130 then
   local ok,msg=shadetree_dipstick130.other(S,m,k)
   if ok~=nil then return ok,msg end
  end
  if k==m.held.."Jug" then m.held,S.hand095=nil,nil;if shadetree_dipstick130 then shadetree_dipstick130.change(S,m) end;return info(m,"Bottle returned") end
  if k~=m.held.."Fill" then return false,"Aim at the matching filler or bottle spot" end
  if shadetree_dipstick130 then
   local ok,msg=shadetree_dipstick130.ready(S,m.held)
   if not ok then return false,msg end
  end
  local ok,msg=ready(d,m.held)
  if not ok then
   if shadetree_dipstick130 then shadetree_dipstick130.change(S,m,"carry") end
   return false,msg
  end
  sound("pour");m.pouring=0
  return info(m,"Pouring   /   E stop")
 end
 if shadetree_dipstick130 then
  local ok,msg=shadetree_dipstick130.check(S,m,k)
  if ok~=nil then if ok then sound("metal") end;return ok,msg end
 end
 if jugs[k] then
  m.held=jugs[k];m.turn350,m.loose095=nil,nil;sound("metal")
  if shadetree_dipstick130 then shadetree_dipstick130.change(S,m,"carry") end
  return info(m,"E at the "..m.held.." funnel to pour or on a clear surface to set down")
 elseif k=="pan" then
  if basin.active(S) then sound("metal");return basin.pickup(S,m) end
  m.pan=not m.pan;sound("metal")
  return info(m,m.pan and "Catch basin under engine" or shadetree_dipstick130 and "Catch basin on the cart" or "Basin emptied")
 elseif k=="drain" then
  if not b.pan then return false,"Oil pan missing" end
  if not b.drainOpen and b.oil>0 and not m.pan and not basin.active(S) then return false,"Place the catch basin first" end
  if M.oil090.live(d) then
   local ok,msg,out=M.oil090.turnPlug(S,delta or 0)
   if not ok then return false,msg end
   if not out then
    if not b.drainOpen and m.drip057 and m.drip057.kind=="oil" then m.drip057=nil end
    sound("socket")
    return info(m,msg)
   end
  end
  b.drainOpen=not b.drainOpen or nil
  if b.drainOpen then
   if b.oil>0 then m.used=true;sound("pour") end
   local miss=shadetree_dipstick130 and shadetree_dipstick130.drain057(S,m,"oil")
   b.oil=0
   if miss then return info(m,"Oil on the floor   /   Pads beside the jugs") end
  else
   if m.drip057 and m.drip057.kind=="oil" then m.drip057=nil end
   sound("socket")
  end
  return info(m,b.drainOpen and "Oil drained   /   K replace plug" or "Drain plug fitted")
 elseif k=="petcock" then
  if b.petcockOpen then
   b.petcockOpen=nil
   if m.drip057 and m.drip057.kind=="coolant" then m.drip057=nil end
   sound("socket")
   return info(m,"Coolant drain closed")
  end
  if not m.pan and not basin.active(S) then return false,"Place the catch basin first" end
  local miss=shadetree_dipstick130 and shadetree_dipstick130.drain057(S,m,"coolant")
  b.petcockOpen=true
  b.coolant=0;m.used=true;sound("pour")
  if miss then return info(m,"Coolant on the floor   /   Pads beside the jugs") end
  return info(m,"Coolant drained   /   E   Close drain")
 elseif k=="dipstick" then
  m.stick=not m.stick;sound("metal")
  return info(m,string.format("Oil   %.1f / 5 qt   K %s",b.oil,m.stick and "return" or "check"))
 elseif k=="filter" then
  if M.oil090.live(d) then return M.oil090.act(S,delta or 0) end
  if b.filter and b.oil>0 then return false,"Drain the oil first" end
  b.filter=not b.filter;sound("metal")
  return info(m,b.filter and "Clean oil filter fitted" or "Oil filter removed   K fit replacement")
 elseif k=="oilFill" or k=="coolantFill" then
  return false,"Take the jug from the fluid station"
 elseif fittings[k] or ends[k] or k=="charger" or k=="fanPlug186" or shadetree_systems and shadetree_systems.cool550 and shadetree_systems.cool550.rubber(k) then
  if post then return shadetree_systems.turnTerminal142(d,k,delta) end
  local ok,msg=shadetree_systems.act(d,k,delta)
  if not ok then return false,msg end
  if k=="radiator" and d.systems.fitted.radiator==0 then b.coolant=0 end
  return info(m,msg)
 end
 return false,"Aim at a marker or the fluid station"
end
function M.jug350(S,k,p,r)
 if shadetree_roadside170 then
  local a,b=shadetree_roadside170.jug(S,k)
  if a then return a,b end
 end
 if S.loft130 then
  p=S.centre+S.rot*vec3(-4.23,k=="oilJug" and .61 or .90,.003)
  r=quatFromEuler(0,0,-math.pi/2)*S.rot
 end
 if shadetree_bay1000 and shadetree_bay1000.rest350 then return shadetree_bay1000.rest350(S,k,p,r) end
 return p,r
end
-- Another mode can empty the hands without a set down. Leave the container
-- beside the last place it was carried instead of sending it back to its shelf.
local function keep095(S)
 if not S.loft130 then return end
 local m=S.maintenance
 local k=m and m.held
 local h=S.hand095
 if k and k~="pad080" then
  h=h or {}
  h.k,h.turn,h.eye,h.f=k,m.turn350,core_camera.getPosition(),core_camera.getForward()
  S.hand095=h
 elseif h then
  S.hand095=nil
  if S.data.business and M.setDown095(S,{held=h.k,turn350=h.turn},h.eye,h.f,true) then
   S.notice170=(h.k=="basin" and "Catch basin" or "Jug").." set down beside you"
  end
 end
end
-- The parts code empties an opened cooling system wherever it was opened.
-- Watch the level here so that coolant lands in the basin or on the floor.
-- Coolant past a missing gasket runs into the sump and down the front of the
-- block. The level in the engine stays where the open seam leaves it.
function M.escape118(S,amount,inside)
 local d=S.data
 if shadetree_dipstick130 then shadetree_dipstick130.wet118(d,amount*inside) end
 if not S.loft130 or not S.out118 or not shadetree_dipstick130 or not basin.shown095(S) then return end
 if shadetree_dipstick130.lost095(S,S.out118,amount*(1-inside),d.bottom.coolant) then
  S.notice170="Coolant on the floor"
 end
end
local function opened095(S,q)
 local d=S.data
 local b=d.bottom
 if not S.loft130 or not b or not d.top or not shadetree_dipstick130 or not basin.shown095(S) then return end
 local stage,h=d.service.stage,S.cool095
 S.out118=S.mount and S.mount+q*vec3(.043,.335,-.2)
 if b.coolant>0 then
  h=h or {}
  if h.id==d.serial and h.stage==stage and h.left and h.left-b.coolant>2 and not (S.maintenance and S.maintenance.pouring) then
   local hold,inside=shadetree_assembly.holds118(d)
   if hold<100 and b.coolant==hold then sound("pour");M.escape118(S,h.left-hold,inside) end
  end
  if h.id~=d.serial or h.stage~=stage then h.tank=nil end
  local t=S.maintenanceTargets
  h.id,h.stage,h.left,h.tank=d.serial,stage,b.coolant,t and t.petcock or h.tank
  S.cool095=h
  return
 end
 S.cool095=nil
 if not h or h.id~=d.serial or h.stage~=stage or b.petcockOpen then return end
 local t,out=d.top
 if stage=="vehicle" and d.systems and d.systems.fitted.radiator==0 then out=h.tank
 elseif stage=="vehicle" and (not t.pump or t.head[1]==0 or t.head[2]==0) or stage=="stand" and not shadetree_assembly.jacket118(d) then
  out=S.mount+q*vec3(.043,.335,-.2)
 end
 if not out then return end
 sound("pour")
 if shadetree_dipstick130.lost095(S,out,h.left) then
  S.notice170="Coolant on the floor"
 end
end
function M.position(S,spawn,move,q)
 if not S.centre then return end
 keep095(S)
 opened095(S,q)
 local m,d=S.maintenance,S.data
 local v=d.service.stage=="vehicle"
 local t,seen={},{}
 S.maintenanceTargets=t
 S.feedTip130,S.filterCup130=nil,nil
 local function at(x,y,z) return S.mount+q*vec3(x,y,z) end
 local cm,cq=S.mount,q
 if shadetree_motion806 and shadetree_motion806.rest then cm,cq=shadetree_motion806.rest(S,q) end
 local function car(x,y,z) return cm+cq*vec3(x,y,z) end
 local function place(k,p,r,model)
  local key="maintenance_"..k
  if not S.objects[key] then spawn(key,model or "m4"..k) end
  move(key,p,r or q);seen[key]=true
 end
 local c=S.centre+S.rot*(vec3(2.34,2.34,.84)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"fluid") or vec3(0,0,0)))
 local function cart(x,y,z) return c+S.rot*vec3(x,y,z) end
 if not S.loft130 then place("trolley",c,S.rot) end
 if not shadetree_battery130 then place("charger",cart(.206,0,0),S.rot) end
 local filterSeat=at(-.243,-.218,-.395)
 place("oilAdapter143",filterSeat,q,"oilAdapter143")
 -- The neck is part of the engine. A body pick sits on the elbow,
 -- and fitting uses the exposed seat between the two threaded bosses.
 local neck=shadetree_systems and d.loc and (d.loc.iron==0 or d.loc.dual==0)
 if neck then
  local s=d.systems or shadetree_systems.new()
  local n=s.fitted.thermostat
  local seat=at(unpack(fittings.thermostat))
  t.thermostat=n>0 and at(0,.204,-.006) or seat
  if n>0 then place("thermostat"..n,seat,q) end
 end
 if v and shadetree_systems then
  if not shadetree_battery130 then t.charger=cart(.206,0,.075) end
  local s=d.systems or shadetree_systems.new()
  for k,o in pairs(fittings) do
   if k~="thermostat" then
    local point=car(unpack(o))
    t[k]=point
    local n=s.fitted[k]
    local mesh=k=="radiator" and n>0 and cond180.mesh("m4radiator"..n,cond180.unit(d,"radiator"..n))
    if mesh and mesh~="m4radiator"..n then
     place(mesh,point,cq,mesh)
    elseif n>0 and k=="fuelFilter" then
     -- Backed off by hand it hangs lower and turned, like the oil filter.
     local turns=3-shadetree_systems.twist183(d)
     place(k..n,point-cq*vec3(0,0,.003*turns),quatFromEuler(0,0,turns*1.8)*cq)
    elseif n>0 and not (k=="battery" and shadetree_battery130) then place(k..n,point,cq) end
   end
  end
  if s.fitted.radiator>0 then place("necks",cm,cq,"necks150") end
  local aux=d.aux and d.aux.fitted
  if aux and aux.alt>0 then place("altStud",S.mount,q,"altStud150") end
  for k,o in pairs(ends) do
   local fixed=k=="positive" or k=="ground" or k=="feed" or k=="upperHose" or k=="lowerHose"
   local frame,rot,point=fixed and cm or S.mount,fixed and cq or q,fixed and car or at
   t[k]=point(unpack(o))
   if (k=="upperHose" and (not neck or s.fitted.thermostat==0)) or (k=="lowerHose" and not d.top.pump) then
    t[k]=nil
   elseif shadetree_systems.cool550 and shadetree_systems.cool550.bare(d,k) then
    t[k]=nil
   elseif free150[k] then
    if s.links[k] then place(k,frame,rot)
    else
     t[k]=point(unpack(free150[k]))
     place(k.."Free150",frame,rot)
    end
   elseif s.links[k] and not (shadetree_battery130 and (k=="ground" or k=="positive")) and (k~="feed" or d.links.pump) then place(k,frame,rot) end
  end
  place("filterMount130",t.fuelFilter,cq)
  if shadetree_installed and shadetree_installed.bayFuel192 then
   for _,m in ipairs(shadetree_installed.bayFuel192(d)) do place(m,cm,cq,m) end
  end
  if wear513 then wear513.service(d,s,t,cq,place) end
  if not s.links.feed or not d.links.pump then place("feedFree130",cm,cq) end
  if not s.links.feed then S.feedTip130=car(.381,.172,-.027) end
  if s.fitted.fuelFilter==0 and s.element then S.filterCup130=t.fuelFilter+cq*vec3(0,0,-.043) end
  if shadetree_battery130 then t.battery,t.positive,t.ground=nil,nil,nil end
  if d.bottom.filter then
   local turns=3-(d.bottom.filterTurns090 or 3)
   place("filter",filterSeat-q*vec3(0,0,.003*turns),quatFromEuler(0,0,turns*1.8)*q,"oilFilter")
  end
 end
 if shadetree_systems and shadetree_systems.cool550 then
  shadetree_systems.cool550.position(S,v,t,at,q,car,cq,place)
 end
 t.drain=at(0,.335,-.588) -- stamped sump plug at y=335 mm, 98 mm below the pan rail
 if v and (not d.systems or d.systems.fitted.radiator>0) then
  -- The lower tank ends 210 mm below the radiator origin.
  t.petcock=car(.306,.65,-.553)
  place("petcock",t.petcock,d.bottom.petcockOpen and quatFromEuler(0,0,1.45)*cq or cq,"drain070")
 elseif not v and (d.bottom.coolant>0 or d.bottom.petcockOpen) then
  t.petcock=at(.206,-.15,-.322)
  place("petcock",t.petcock,d.bottom.petcockOpen and quatFromEuler(0,0,1.45)*q or q,"drain070")
 end
 local home=m and m.pan and not basin.active(S) and vec3(S.mount.x,S.mount.y,S.centre.z+.01) or cart(0,0,-.693)
 local panPos,panRot=basin.pose(S,m,home)
 t.pan=panPos+panRot*vec3(0,.168,.054)
 place("pan",panPos,panRot,"drainPan080")
 t.filter=at(-.243,-.218,d.bottom.filter and -.45 or -.404)
 if shadetree_dipstick130 then
  shadetree_dipstick130.position(S,m,t,q,at,place)
 else
 t.oilFill=d.service.covers[1] and at(-.257,-.219,-.038) or at(.065,.118,-.115)
 t.coolantFill=v and car(.202,.65,-.082) or d.top and d.top.pump and at(.149,.371,-.338) or nil
 if m and m.held and d.bottom[m.held]<amounts[m.held] then
  local key=m.held.."Fill"
  if t[key] then
   t[key]=t[key]+up*.15
   place("funnel",t[key])
  end
 end
 place("oilMount1100",S.mount,q)
 local handle=at(-.276,.20,-.14+(m and m.stick and .108 or 0))
 t.dipstick=handle+q*vec3(0,0,.024)
 place("dipstick",handle,q)
 end
 -- The plug and crush washer are part of the closed sump mesh.
 for k,kind in pairs(jugs) do
  local p,r=M.jug350(S,k,cart(kind=="oil" and -.2 or 0,0,.003),S.rot)
  -- Aim at the visible label, ahead of the workbench collision volume.
  local moved=d.business and d.business.spots350 and d.business.spots350[k]
  -- A jug swapped into the other one's place under the bench still counts.
  local shelf=not moved or math.abs(moved[1]+4.23)<.01 and moved[3]<.01
  t[k]=p+r*vec3(0,S.loft130 and shelf and -.058 or 0,.128)
  if m and m.held==kind then
   t[k]=nil
   if m.pouring and t[kind.."Fill"] then
    local neck=t[kind.."Fill"]+up*.134
    r=quatFromEuler(0,-2.36,0)*q
    p=neck-r*vec3(-.052,0,.264)
    place(kind.."Stream",t[kind.."Fill"],S.rot,kind=="oil" and "pour080PoolAmber" or "pour080Coolant")
    local width=.91+.09*math.sin(m.pouring*16)
    basin.scale(S,kind.."Stream",width,width,1)
   else
    r=quatFromDir(core_camera.getForward(),up)
    p=core_camera.getPosition()+r*vec3(.212,.47,-.276)
    if m.turn350 then r=quatFromEuler(0,0,m.turn350)*r end
   end
  end
  place(k,p,r,shadetree_dipstick130 and "m4"..k.."130" or nil)
 end
 if m and m.held and m.held~="basin" and m.held~="pad080" and S.otherFluid130 then
  local other=m.held=="oil" and "coolantJug" or "oilJug"
  S.otherFluid130[other]=t[other]
 end
 if m and m.held and m.held~="basin" and m.held~="pad080" then t={[m.held.."Fill"]=t[m.held.."Fill"],[m.held.."Jug"]=t[m.held.."Jug"]} end
 S.maintenanceTargets=t
 for key in pairs(S.maintenanceModels or {}) do if not seen[key] then move(key,c-up*30,q) end end
 S.maintenanceModels=seen
end
function M.target(S,eye,f)
 if shadetree_dipstick130 then
  local h=shadetree_dipstick130.pick(S,eye,f,S.maintenance)
  if h then return h.id end
 end
 return shadetree_service.aim(S,eye,f,S.maintenanceTargets,.052)
end
-- Both walk-up use and the fluids view share this placement transaction.
-- Preview and failed attempts leave the previous safe pose intact.
function M.placeJug(S,m,eye,f,commit)
 local bay=shadetree_bay1000
 if m and m.held=="basin" then return basin.place(S,m,eye,f,commit) end
 if not m or not m.held or m.pouring or not bay or not bay.portable350 then return end
 local ok,why=bay.portable350(S,m.held.."Jug",eye,f,m.turn350,commit)
 if ok then
  if not commit then return true,"E   Set down    /    Scroll   Turn"..(m.loose095 and S.loft130 and "" or "    /    Alt X   Return") end
  m.held,m.turn350,m.loose095,S.hand095=nil,nil,nil,nil
  if shadetree_dipstick130 then shadetree_dipstick130.change(S,m) end
  return info(m,"Bottle set down")
 end
 return ok,why
end
-- Where the player looks first, then the floor within a step. The last safe
-- spot is only used when every one of those is blocked.
function M.setDown095(S,m,eye,f,lost)
 if not lost and M.placeJug(S,m,eye,f,true) then return true,"Bottle set down" end
 local flat=vec3(f.x,f.y,0)
 flat=flat:length()>.05 and flat:normalized() or S.rot*vec3(0,1,0)
 for _,a in ipairs({0,.7,-.7,1.5,-1.5,math.pi}) do
  local at=eye+quatFromEuler(0,0,a)*flat*.55
  local ray=(vec3(at.x,at.y,(S.road170 and S.road170.floor or S.centre).z)-eye):normalized()
  if M.placeJug(S,m,eye,ray,true) then return true,"Set down beside you" end
 end
 m.held,m.turn350,m.loose095,S.hand095=nil,nil,nil,nil
 if shadetree_dipstick130 then shadetree_dipstick130.change(S,m) end
 return not lost,"No clear floor here   /   Bottle back in its last spot"
end
-- Trading jugs leaves the held one where the other stood.
local function spot095(S,k)
 local spots=S.data.business.spots350
 return spots and spots[k] or {-4.23,k=="oilJug" and .61 or .90,.003,-math.pi/2}
end
function M.swap095(S,m,id)
 if not S.loft130 or not S.data.business or not amounts[m.held] or id==m.held then return end
 local b,from,to=S.data.business,m.held.."Jug",id.."Jug"
 local t=b.trunk170
 if t and t[from] then
  -- Swap committed locations rather than cloning the packed jug.
  t[to],t[from]=t[from],nil
  b.spots350=b.spots350 or {}
  b.spots350[from],b.spots350[to]=spot095(S,to),nil
  m.loose095=true
  return
 end
 local free,taken=spot095(S,from),spot095(S,to)
 b.spots350=b.spots350 or {}
 b.spots350[from],b.spots350[to]=taken,free
 m.loose095=true
end
function M.act(S,eye,f,delta)
 local k=M.target(S,eye,f)
 local m=S.maintenance
 local engine=shadetree_coach600 and shadetree_coach600.engine090
 if engine and m and m.held and delta==0 then
  local ok,msg=engine.fill(S,m,eye,f,true)
  if ok~=nil then return ok,msg end
 end
 if m and m.held and not m.pouring then
  if delta~=0 then m.turn350=((m.turn350 or 0)+delta*math.pi/8)%(2*math.pi);return true end
  if not k then
   local ok,msg=M.placeJug(S,m,eye,f,true)
   if ok~=nil then return ok,msg end
  end
 end
 if delta~=0 and k~="filter" and not (k=="drain" and M.oil090.live(S.data)) and k~="charger" and k~="regulator" and k~="fuelFilter" and k~="upperHose" and k~="lowerHose"
  and k~="clipGround130" and k~="clipPositive130" then return false,"Use K" end
 return M.use(S,k,delta)
end
local function label(S,k,session)
 if shadetree_battery130 then k=shadetree_battery130.key(k) end
 local m,d=session or S.maintenance,S.data
 if shadetree_dipstick130 then
  local label130=shadetree_dipstick130.label(S,m,k)
  if label130 then return label130 end
 end
 local b=d.bottom
 if k=="pan" then return m.pan and "K   Empty and stow catch basin" or "K   Slide basin under sump" end
 if k=="dipstick" then return m.stick and string.format("Oil   %.1f / 5 qt    K return",b.oil) or "K   Read dipstick" end
 if k=="drain" then return b.drainOpen and "K   Fit sump plug" or "K   Remove sump plug" end
 if k=="petcock" then return b.petcockOpen and "K   Close coolant drain" or "K   Drain coolant" end
 if k=="filter" and M.oil090.live(S.data) then return M.oil090.prompt(S.data) end
 if k=="filter" then return b.filter and "K   Remove oil filter" or "K   Fit clean oil filter" end
 if k=="oilFill" then return m.held and "K   Pour oil" or string.format("Oil   %.1f qt   /   Take black jug",b.oil) end
 if k=="coolantFill" then return m.held and "K   Pour coolant" or string.format("Coolant   %.0f%%   /   Take blue jug",b.coolant) end
 if jugs[k] then return m.held and "K   Return jug" or "K   Take "..jugs[k].." jug" end
 if fittings[k] or ends[k] or k=="charger" or shadetree_systems and shadetree_systems.cool550 and shadetree_systems.cool550.rubber(k) then return shadetree_systems.label(d,k) end
 return m.held and "Aim at "..m.held.." filler   /   K pour" or "K at a fitting or the fluid station"
end
M.label111=label
function M.advance(S,dt)
 local m=S.maintenance
 if m.pouring then m.loose095=true end
 if m.bayPour090 then
  local e=S.job and S.job.ticket==m.bayPour090 and S.job.engine090
  local p=S.coachTargets and S.coachTargets.bayFill
  local service=S.data.business and S.data.business.service600
  local j=service and service.job
  local tank=j and j.n==m.bayPour090 and j.engine090
  if not e or not tank or not p or not m.pouring or m.held~="coolant" or (core_camera.getPosition()-p):length()>2.6 then
   m.bayPour090,m.pouring=nil,nil
   return true
  end
  -- Same fill rate as the project. Progress belongs to this job, so walking
  -- away or reloading keeps partial fills and never tops up the player's car.
  tank.coolant=math.min(100,tank.coolant+dt*100/3.2)
  e.coolant=tank.coolant
  m.pouring=m.pouring+dt
  if e.coolant>=100 then
   m.bayPour090,m.pouring=nil,nil
   info(m,"Radiator full   /   Jug in hand")
   return true
  end
  return false
 end
 if shadetree_dipstick130 then shadetree_dipstick130.progress(S,m,dt) end
 if not m.pouring then return false end
 if shadetree_dipstick130 and (not shadetree_dipstick130.ready(S,m.held) or S.fillNeck130 and (core_camera.getPosition()-S.fillNeck130):length()>2.6) then
  m.pouring=nil
  shadetree_dipstick130.change(S,m,"stop")
  return true
 end
 local b=S.data.bottom
 local k=m.held
 local max=amounts[k]
 b[k]=math.min(max,b[k]+dt*max/3.2)
 m.pouring=m.pouring+dt
 if k=="coolant" then
  -- Past an open seam the level stops climbing and the rest runs out.
  local hold,inside=shadetree_assembly.holds118(S.data)
  if b.coolant>hold then
   m.over118=(m.over118 or 0)+b.coolant-hold
   b.coolant=hold
   if m.over118>=12 then M.escape118(S,m.over118,inside);m.over118=nil end
  end
 end
 if b[k]>=max then
  if shadetree_dipstick130 then shadetree_dipstick130.change(S,m,"full") end
  -- The fill stops here. The same jug, yaw and last saved landing spot
  -- survive until the player chooses where to put it down.
  m.pouring=nil
  info(m,k.." full   /   E on a clear surface to set the jug down")
  return true
 end
 return false
end
function M.draw(S,dt)
 local m=S.maintenance
 local done=M.advance(S,dt)
 local e,f=core_camera.getPosition(),core_camera.getForward()
 local k=M.target(S,e,f)
 for key,p in pairs(S.maintenanceTargets) do
  local r=p-e
  if r:length()<2.6 and r:dot(f)>.04 then
   if key==k then shadetree_service.focus(e,r) end
   debugDrawer:drawSphere(e+r:normalized()*.49,key==k and .004 or .0023,key==k and ColorF(1,.72,.3,1) or ColorF(.2,.84,.99,.9))
  end
 end
 local msg=label(S,k)
 if m.ttl and m.ttl>0 then msg=m.message;m.ttl=m.ttl-dt end
 if not k and m.held and not m.pouring then
  local ok,place=M.placeJug(S,m,e,f,false)
  if ok~=nil then msg=place end
 end
 if m.pouring then msg=string.format("Pouring %s   %.0f%%   E stop",m.held,S.data.bottom[m.held]/amounts[m.held]*100) end
 local engine=shadetree_coach600 and shadetree_coach600.engine090
 if engine and m.held then
  local title,detail=engine.fill(S,m,e,f)
  if title then msg=detail end
 end
 shadetree_workshop.hint("FLUIDS & SYSTEMS",msg)
 return done
end
return M
