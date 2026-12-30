-- A battery is one ordinary parts120 item wherever it goes. The charger is a
-- fixed work surface. Its time stamp is on the loose battery, never on the car.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local bay186=extensions and require("stgBay186") or dofile("mod/lua/common/stgBay186.lua")
if shadetree_parts120 and shadetree_parts120.bay186 then bay186=shadetree_parts120.bay186 end
local freight090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
-- Garage-local service cabinet. The front faces -Y.
M.station={x=-3.28,y=2.62,z=0}
local shed={x=-4.78,y=2.62,z=0}
function M.site(S) return S.loft130 and shed or M.station end
local BX,BY,BZ=.510,.618,.009
local center=.170
local top=.952
local function pad230(S)
 local a=M.site(S)
 if S.loft130 then return a.x,a.y+center,a.z+top,-math.pi/2 end
 return a.x+center,a.y,a.z+top,0
end
local function clock(d) return shadetree_clock600.minutes(d) end
local function cell(o)
 return o and (o.sku120 and o.sku120:match("^m4battery[12]$") or o.part090 and o.part090.kind=="battery")
end
local function docked(d)
 local items=d.bay1000 and d.bay1000.items
 if items then
  for i=1,2 do
   local o=items["unit_m4battery"..i]
   if o and M.onPad(o) then return o end
  end
  for _,o in pairs(items) do if o.dock130 and M.onPad(o) then return o end end
 end
end
function M.onPad(o)
 local a=M.station
 return cell(o) and type(o.dock130)=="number" and ((math.abs(o.x-a.x-center)<.005 or math.abs(o.x-shed.x-center)<.005) and math.abs(o.y-a.y)<.005 or math.abs(o.x-shed.x)<.005 and math.abs(o.y-shed.y-center)<.005) and math.abs(o.z-a.z-top)<.005
end
local function reading(d,o)
 local soc=d.systems and d.systems.values120 and d.systems.values120[o.sku120] or o.part090 and o.part090.charge or 100
 -- Nominal 20 A fast charger with simplified final taper.
 local duration=o.sku120=="m4battery2" and 288 or 198
 local speed=100/duration
 if M.onPad(o) then soc=math.min(100,soc+speed*math.max(0,clock(d)-o.dock130)) end
 return soc,math.max(0,math.ceil((100-soc)/speed-.00001))
end
local function percent(n) return math.floor(n+.00001).."%" end
local function voltage(n) return string.format("%.2f V",n>0 and 11.6+n*.011 or 0) end
local function span(t) return string.format("%dh %02dm",math.floor(t/60),t%60) end
function M.guide(d)
 local s=d.systems
 if not s then return end
 local rear=d.vehicle600 and d.vehicle600.rear160
 local tray=rear and "on the right in the trunk" or "beside the radiator"
 local function line(title,objective,tip) return {title=title,objective=objective,tip=tip} end
 if s.fitted.battery==0 then
  local o=docked(d)
  if o then
   local n,t=reading(d,o)
   if t>0 then return line("Charging   /   "..percent(n),"Use the orange charger face to wait "..span(t).." or keep working.","E on the battery lifts it early. The leads disconnect automatically.") end
   return line("Battery charged","E on the battery at the orange charger to pick it up.","Set it in the empty tray "..tray..". Bolt the hold-down, then both clamps.")
  end
  local key=s.last120 and s.last120.battery or "m4battery1"
  local n=s.values120 and s.values120[key] or 100
  local where=shadetree_parts120 and shadetree_parts120.location(d,key) or "Back shelves"
  return line("Battery out   /   "..where,n<25 and "Find the orange charger on the left bench. E on the pad." or "Carry a battery to the empty tray "..tray..". E seats it.",
    n<25 and "Use E on the charger face to skip the wait." or "The hold-down takes two 1/2 in nuts.")
 end
 if not s.links.positive or not s.links.ground then
  return line("Battery disconnected",not s.links.positive and "Tighten the red positive clamp." or "Tighten the black negative clamp.","1/2 in wrench. Scroll up at the post "..tray..".")
 end
end
function M.key(k)
 if k=="clipGround130" then return "ground" end
 if k=="clipPositive130" then return "positive" end
 return k
end
-- Old saves store just the two endpoints. Only partial turns need extra state.
function M.level142(s,k)
 return s.terminal142 and s.terminal142[k] or (s.links[k] and 3 or 0)
end
function M.hint(d,k)
 if k~="battery" and k~="positive" and k~="ground" and k~="clipGround130" and k~="clipPositive130" then return end
 local s=d.systems or shadetree_systems.new()
 k=M.key(k)
 if k=="battery" then
  if s.fitted.battery==0 then return "Empty battery tray   /   E with battery to seat" end
  local nextStep=(M.level142(s,"ground")>0 or M.level142(s,"positive")>0) and "Cables still clamped" or bay186.block(d,"battery") or "E   Lift"
  return "Battery "..percent(s.charge).."   "..voltage(s.charge).."   /   "..nextStep
 elseif k=="positive" or k=="ground" then
  local name=k=="positive" and "Red (+)" or "Black (-)"
  local turns=M.level142(s,k)
  if turns>0 then return name.." clamp   "..turns.."/3   /   1/2 in   Scroll to turn" end
  local C=shadetree_systems.cable120
  local n=C and C.amount(s,k) or 0
  local eaten=s.eaten120 and s.eaten120[k]
  return name.."   1/2 in   Scroll up at post"..(n>(eaten and 47 or 0) and "   /   Scroll on loose clamp to scrub" or eaten and "   /   Copper strands eaten away" or "")
 end
end
local function running(d)
 local v=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
 return d.service.stage=="vehicle" and v and (not v.id or v.id==d.serial) and (v.rpm or 0)>100
end
function M.check(d,k,delta)
 if running(d) then return "Switch off the engine first" end
 local s=d.systems or shadetree_systems.new()
 if k=="charger" then return "Lift the battery and take it to the orange charger" end
 if s.fitted.battery==0 then return end
 if k=="battery" then
  if M.level142(s,"ground")>0 then return "The black (-) clamp is still on its post" end
  if M.level142(s,"positive")>0 then return "The red (+) clamp is still on its post" end
  return bay186.block(d,"battery")
 end
end
function M.surface(box)
 local a=M.station
 box(a.x,a.y,a.z,.76,.44,.92,"metal")
 box(a.x+center,a.y,a.z+.92,.32,.28,top-.92,"metal")
 box(a.x-.169,a.y,a.z+.92,.32,.293,.25,"metal")
end
local function hit(S,eye,f)
 local a=M.site(S)
 local function near(x,y,z,r)
  if S.loft130 then x,y=-y,x end
  local v=S.centre+S.rot*vec3(x+a.x,y+a.y,z+a.z)-eye
  local t=v:dot(f)
  return t>.025 and t<2.25 and (v-f*t):length()<r
 end
 if near(-.169,-.129,1.057,.177) or near(-.169,.045,1.12,.151) then return "charger" end
 if near(center,0,.985,.157) or near(center,-.13,1.005,.095) then return "pad" end
end
-- Called before generic place/drop. Only E at the charger docks a battery.
-- Looking at the battery itself still gives the regular pickup action.
function M.stationAction(S,eye,f,execute)
 if not S.centre or S.carry or S.hand or S.hold or S.under and shadetree_direct1000.tied192(S) or S.coach or S.diagnosis or S.spray or S.primary1000 or
    shadetree_direct1000.busy(S) then return end
 local d=S.data
 local held=d.bay1000.items[S.grip10]
 -- The same deck-lid pull works for a wet kit without the relocation kit.
 if d.performance and d.performance.kit and (not held or held.sku120 and (held.sku120=="p9exchange" or held.sku120:match("^p5") or held.sku120:match("^p12"))) and S.lock230 then
  local p=S.lock230-eye
  local t=p:dot(f)
  if t>.025 and t<2.3 and (p-f*t):length()<.19 then
   local car=scenetree.findObjectById(S.id)
   if car then
    if execute then car:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.detachGroup then c.detachGroup() end") end
    return true,"E   Release trunk latch","Trunk"
   end
  end
 end
 local tray=held and held.part090 and held.part090.kind=="tray160"
 if held and not cell(held) and not tray then return end
 local z=S.batteryAccess160
 if z then
  local p=(z.latch or z.point)-eye
  local t=p:dot(f)
  if t>.025 and t<2.3 and (p-f*t):length()<(z.latch and .23 or .161) then
   local a=d.vehicle600
   local fitted=d.systems and d.systems.fitted.battery or 1
   if z.latch then
    if execute then
     local car=scenetree.findObjectById(S.id)
     if car then car:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.detachGroup then c.detachGroup() end") end
    end
    return true,"E   Release trunk latch","Battery relocation"
   elseif not a.rear160 or fitted==0 and not held then
    if fitted~=0 then return false,"Lift the front battery first","Battery relocation" end
    if running(d) then return false,"Switch off the engine first","Battery relocation" end
    if a.trayOrder090 or a.rear160 and shadetree_delivery170 then
     local ok,msg=freight090.tray(S,held,execute)
     return ok,msg,"Battery relocation"
    end
    if not execute then
     local why=a.rear160 and bay186.block(d,"tray")
     if why then return false,why,"Battery relocation" end
     return true,a.rear160 and "E   Return leads to engine bay" or "E   Fit tray and run leads","Battery relocation"
    end
    local why=a.rear160 and bay186.block(d,"tray")
    if why then return false,why end
    a.rear160=not a.rear160 or nil
    bay186.fitted(d,"tray",a.rear160)
    if held then return true,"Tray on the rails   /   Four bolts, 1/2 in" end
    return true,a.rear160 and "Tray on the rails   /   Four bolts, 1/2 in" or "Battery leads returned to the engine bay."
   end
  end
 end
 if tray then return end
 local target=hit(S,eye,f)
 if not target then return end
 local item=docked(d)
 if held then
  if item and item~=held then return false,"Lift the other battery first" end
  if not execute then return true,"E   Dock battery and connect charger" end
  local px,py=pad230(S)
  for _,o in pairs(d.bay1000.items) do
   if o~=held and math.abs(o.x-px)<.12+o.w*.5 and math.abs(o.y-py)<.12+o.l*.5 and o.z+o.h>M.station.z+.917 and o.z<M.station.z+1.16 then
    return false,"Clear the charging pad first"
   end
  end
  held.x,held.y,held.z,held.yaw=pad230(S)
  held.rx,held.ry,held.rz=held.x,held.y,held.z
  held.vx,held.vy,held.vz,held.sleep,held.still=0,0,0,true,0
  shadetree_clock600.skip(d,0)
  held.dock130=clock(d);S.grip10=nil
  shadetree_systems.sound("charge")
  local n,t=reading(d,held)
  return true,t==0 and "Battery full" or "Charging   /   E on charger to wait "..span(t)
 end
 if item then
  local v=S.centre+S.rot*vec3(item.x,item.y,item.z+.11)-eye
  local u=v:dot(f)
  if target=="pad" or (u>0 and (v-f*u):length()<.123) then return end
 end
 if not item then return false,"Bring a battery here   /   E on right pad" end
 local n,t=reading(d,item)
 if not execute then return true,percent(n).."   "..voltage(n).."   /   "..(t>0 and "E   Wait "..span(t) or "Full   /   E on battery to lift") end
 if t==0 then return false,"Fully charged   /   E on battery to lift" end
 local ok,msg=shadetree_clock600.skip(d,t/60)
 if not ok then return false,msg end
 shadetree_systems.sound("relay")
 return true,"Battery full   /   "..msg.."   /   E on battery to lift"
end
function M.pickup(d,o)
 if M.onPad(o) then
  local charge=reading(d,o)
  if o.part090 then o.part090.charge=charge end
  if o.sku120 then
   local s=d.systems or shadetree_systems.new()
   s.values120=s.values120 or {}
   s.values120[o.sku120]=charge
   d.systems=s
  end
  o.dock130=nil
  shadetree_systems.sound("switch")
 end
end
function M.looseHint(d,o,held)
 if not cell(o) then return end
 local n,t=reading(d,o)
 local action=held and (n<25 and "E at orange charger" or "E at tray or orange charger") or
   M.onPad(o) and (t>0 and "E   Lift early   /   Use charger to wait" or "Full   /   E   Lift") or "E   Pick up"
 return o.label.."   "..percent(n),action
end
function M.position(S,spawn,move,q,v)
 if not S.centre then return end
 local d=S.data
 local visible={}
 local function part(name,p,r,model)
  local id="battery130_"..name
  if not S.objects[id] then spawn(id,model or name) end
  visible[id]=true
  move(id,p,r)
 end
 local a=M.site(S)
 local p=S.centre+S.rot*vec3(a.x,a.y,a.z)
 local face230=S.loft130 and quatFromEuler(0,0,-math.pi/2)*S.rot or S.rot
 part("charge130",p,face230,S.loft130 and "charger171" or nil)
 -- The charger's clock and loose battery belong to the project car.
 -- A customer's stand has its own loose parts. Project the occupied pad
 -- without copying an item into that job or making its terminals active.
 local owner=S.primary1000 or d
 local item=docked(owner)
 if item then
  if S.primary1000 and not docked(d) then
   local r=quatFromEuler(0,0,item.yaw or 0)*S.rot
   local g=shadetree_bounds1000[item.model]
   local where=S.centre+S.rot*vec3(item.x,item.y,item.z)-r*vec3(g.x,g.y,g.z)
   part("parked_"..item.model,where,r,item.model)
  end
  local n=reading(owner,item)
  part("leads130",p,face230)
  local nint=math.floor(n)
  for i=1,3 do
   if i==3 or nint>=10^(3-i) then
    local j=math.floor(nint/10^(3-i))%10
    part("display"..i.."_"..j,p+face230*vec3(-.1645+i*.0215,-.1468,1.0885),face230,"cell130d"..j)
   end
  end
  part(n>=100 and "full130" or "charging130",p,face230)
 else part("idle184",p,face230) end
 if v and S.node then
  local up=v:getDirectionVectorUp():normalized()
  q=quatFromDir(v:getDirectionVector():normalized(),up)
  p=v:getPosition()+v:getNodePosition(S.node)-up*.130
 elseif S.transfer or S.primary1000 then p=nil
 else p=S.mount end
 S.batteryAccess160,S.bay186=nil,nil
 if p then
  local s=(S.primary1000 and S.base1000 or d).systems or shadetree_systems.new()
  local t=S.maintenanceTargets
  local point=p+q*vec3(BX,BY,BZ)
  local m=S.maintenance or S.fluids1000
  local targets=t and not S.primary1000 and not (m and (m.held or m.pouring)) and d.service.stage~="hoist"
  part("batteryTray130",p,q)
  local a=(S.primary1000 and S.base1000 or d).vehicle600
  local rear=a and a.rear160
  if a and a.owned and a.owned.cell160 then
   local base=p+q*vec3(.335,-3.49,-.101)
   local nodes=S.nodes120 or {}
   if v and nodes.b8rr then base=v:getPosition()+v:getNodePosition(nodes.b8rr)+q*vec3(-.220,-.13,.229) end
   local closed=a.panels.trunk>0 and v and nodes.t6 and nodes.tb4 and (v:getNodePosition(nodes.t6)-v:getNodePosition(nodes.tb4)):length()<.28
   if targets then S.batteryAccess160={latch=closed and base+q*vec3(-.335,-.22,-.035) or nil,point=base-q*vec3(0,0,.155)} end
   part("trayBase160",base,q)
   if rear then
    point=base
    part("trayRear160",point,q)
    if closed then targets=false end
   end
  end
  -- The trim around the front battery is outside the central hood proxy.
  -- Hide both the case and the clips on the closed engine bay, never the
  -- relocated trunk battery or a loose battery on its charger.
  if not rear and S.hood180=="closed" then
   if t then
    t.battery,t.positive,t.ground,t.clipGround130,t.clipPositive130=nil,nil,nil,nil,nil
   end
   targets=false
  end
  S.bay186={seat=point,rear=rear and (S.batteryAccess160 and S.batteryAccess160.latch and "closed" or true) or nil,base=rear and point or nil}
  local function lead(k,attached)
   if rear then part((attached and "rearOn160" or "rearFree160")..k,point,q)
   else part((attached and "m4" or "free130")..k,p,q) end
  end
  -- What has grown on each clamp, fixed to that clamp.
  local C=shadetree_systems.cable120
  local function crud(k,attached)
   local model=C and C.model(C.amount(s,k),k)
   if not model then return end
   local side=k=="ground" and -.077 or .077
   local at=attached and vec3(side,0,.036) or vec3(side,-.108,.017)
   part(model,(rear and point or p+q*vec3(BX,BY,BZ))+q*at,q)
  end
  if s.fitted.battery==0 then
   lead("ground");lead("positive")
   crud("ground");crud("positive")
  end
  if targets then
   -- An empty seat is aimed at on the tray floor. Once occupied the case
   -- sits above the floor and its posts must remain separately selectable.
   t.battery=point+q*(s.fitted.battery==0 and vec3(0,0,-.149) or vec3(0,-.042,.031))
  end
  if s.fitted.battery>0 then
   local model=cond180.mesh("m4battery"..s.fitted.battery,cond180.fitted(S.data,"m4battery"..s.fitted.battery))
   part(model,point,q)
   for _,k in ipairs({"ground","positive"}) do
    local sign=k=="ground" and -1 or 1
    local attached=M.level142(s,k)>0
    lead(k,attached);crud(k,attached)
    if not rear and k=="positive" and attached and cond180.broken(S.data,"battery") then part("crush170Cable",p,q) end
    if targets then
     -- Cross bolt on the split ears. Keep the empty post as the refit target.
     t[k]=point+q*(attached and vec3(sign*.077+.011,.0234,.036) or vec3(sign*.077,0,.054))
     if not attached then t[k=="ground" and "clipGround130" or "clipPositive130"]=point+q*vec3(sign*.077,-.108,.033) end
    end
   end
  end
 end
 local D=S.primary1000 and S.base1000 or d
 local a=D.vehicle600
 bay186.position(S,spawn,move,q,p and S.bay186 and S.bay186.seat,S.bay186 and S.bay186.rear,S.bay186 and S.bay186.base,D)
 for id in pairs(S.batteryModels130 or {}) do if not visible[id] then move(id,S.centre-vec3(0,0,30),S.rot) end end
 S.batteryModels130=visible
end
-- The stock battery is part of front structure mass. Shift that portion
-- proportionally rather than adding ballast. No partial shift on missing nodes.
function M.mass160(vehicle,cfg)
 local id=cfg and cfg.model=="barstow" and cfg.vars and cfg.vars["$stg160Battery"]
 if id~=1 and id~=2 then return end
 local kg=id==1 and 15.1 or 19.5
 local shares={b8rr=.3,b8=.2,b9rr=.3,b9=.2}
 local donors,rear,total,found={},{},0,0
 for _,n in pairs(vehicle.nodes or {}) do
  if n.stgCell160 then return end
  if type(n.nodeWeight)=="number" and n.nodeWeight>=2 then
   if shares[n.name] then rear[n]=shares[n.name];found=found+1
   elseif (n.partOrigin=="barstow_subframe_F" or n.partOrigin=="barstow_radsupport") and n.pos and n.pos.y<-.8 then
    donors[#donors+1]=n;total=total+n.nodeWeight
   end
  end
 end
 if found~=4 or total<kg/.16 then return end
 for _,n in ipairs(donors) do n.nodeWeight=n.nodeWeight*(1-kg/total);n.stgCell160=true end
 for n,k in pairs(rear) do n.nodeWeight=n.nodeWeight+kg*k;n.stgCell160=true end
end
return M
