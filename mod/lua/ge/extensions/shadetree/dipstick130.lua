-- The physical controls and the close-up both read the engine's actual sump
-- and cooling system. Stick position and glass overlays are local to a visit.
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local aim140=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local basin=extensions and require("stgBasin070") or dofile("mod/lua/common/stgBasin070.lua")
local up=vec3(0,0,1)
local fluid057=extensions and require("stgFluid057") or dofile("mod/lua/common/stgFluid057.lua")
local limits={oil=5,coolant=100}
local ids={dipstick="oil",oilFill="oil",coolantFill="coolant",oilJug="oil",coolantJug="coolant"}
local function reading(S)
 local r=S.fluidReading130
 if S.data.service.stage=="vehicle" and r and r.id==S.data.serial then return r end
end
-- 0.57 evidence: the stain on the blade, the drained pool and the old filter
-- all come from stgFluid057, which reads engine health and never repairs it.
local function look(S,id)
 local st=fluid057.sync(S.data)
 if not st then return end
 if id=="oil" then return fluid057.look(st) end
 return {sheen=st.k}
end
local function obstacle(S,id)
 if S.data.bottom[id]>=limits[id] then return end
 local ok,msg=M.ready(S,id)
 if not ok then return msg end
 if shadetree_maintenance and shadetree_maintenance.ready130 then
  ok,msg=shadetree_maintenance.ready130(S.data,id)
  if not ok then return msg end
 end
end
local function send(S,id,mode)
 if not guihooks then return end
 if not id then guihooks.trigger("ShadetreeFluid130",{});return end
 local value=S.data.bottom[id]
 if id=="oil" and mode~="pour" then local st=fluid057.state(S.data);value=value+(st and st.wet118 or 0) end
 local r=reading(S)
 local cargo=S.data.business and S.data.business.trunk170
 local jug=id.."Jug"
 local location=cargo and cargo[jug] and "trunk" or cargo and cargo.deployed and cargo.deployed[jug] and "road" or S.road170 and "home" or nil
 guihooks.trigger("ShadetreeFluid130",{kind=id,mode=mode,value=value,jugLocation=location,
   moved=S.data.business and S.data.business.spots350 and S.data.business.spots350[id.."Jug"]~=nil or false,
   temp=r and (id=="oil" and r.oilTemp or r.coolantTemp),issue=mode~="pour" and obstacle(S,id) or nil,
   look=value>0 and look(S,id) or nil})
end
local function seated(m)
 m.stick=nil;m.return130=nil
end
local function active(S)
 local r=reading(S)
 return r and (r.rpm or 0)>100
end
local function cutter(d)
 return not shadetree_garage290 or not shadetree_garage290.owns350 or shadetree_garage290.owns350(d,"filter")
end
-- The basin and the old filter wait on the cart until the player deals
-- with them. Cutting the can needs the cutter from the oil inspection kit.
local function evidence(S,k)
 local st=fluid057.state(S.data)
 if k=="basinOil" then
  fluid057.empty(S.data)
  return true,"Used fluid poured into the drain drum"
 end
 local u=st and st.used
 if not u then return false,"Nothing in the basin" end
 if not u.cut and cutter(S.data) then
  u.cut=true
  return true,"Filter can cut open"
 end
 st.used=nil
 return true,"Old filter in the trash"
end
function M.check(S,m,k,keepJug)
 if k=="pads080" or k and k:match("^spill070") then return basin.clean(S,k,m) end
 if k=="basinOil" or k=="oldFilter" then return evidence(S,k) end
 local id=ids[k]
 if not id then return end
 if k=="dipstick" and m.stick then
  seated(m);send(S)
  return true,"Dipstick seated"
 end
 if m.held and not keepJug or k=="oilJug" or k=="coolantJug" then seated(m);return end
 if active(S) then return false,"Switch off the engine to check fluids" end
 if S.data.service.index~=0 then return false,"Rotate the block upright to read the level" end
 seated(m)
 if k=="dipstick" then m.stick=true;m.return130=7 end
 send(S,id,k)
 local b=S.data.bottom
 if id=="oil" then
  -- Coolant in the sump lifts the oil past the full mark.
  local st=fluid057.state(S.data)
  return true,string.format("Oil    %.1f / 5 qt",b.oil+(st and st.wet118 or 0))
 end
 return true,string.format("Coolant    %.0f%%",b.coolant)
end
function M.ready(S,id)
 if active(S) then return false,"Switch off the engine before filling" end
 if S.data.service.index~=0 then return false,"Rotate the block upright before filling" end
 if id=="coolant" and reading(S) and (reading(S).coolantTemp or 0)>=210 then
  return false,"Coolant hot    /    Wait for the engine to cool"
 end
 return true
end
function M.progress(S,m,dt)
 if m.return130 then
  m.return130=m.return130-dt
  if m.return130<=0 or active(S) then seated(m);send(S) end
 end
 if m.pouring then
  if not m.next130 or m.pouring>=m.next130 then
   m.next130=m.pouring+.09
   send(S,m.held,"pour")
  end
 else m.next130=nil end
end
function M.change(S,m,mode)
 m.next130=nil
 send(S,m.held,mode)
end
function M.label(S,m,k)
 if basin.active(S) then local label=basin.label(S,k);if label then return label end end
 if k=="feed" and S.feedTip130 then return "E   Reconnect fuel inlet" end
 if k=="fuelFilter" and S.filterCup130 then return "E   Fit new element" end
 if k=="basinOil" then return "E   Pour into the drain drum" end
 if k=="oldFilter" then
  local st=fluid057.state(S.data)
  if st and st.used and not st.used.cut then
   return cutter(S.data) and "E   Cut the can open" or "E   Scrap filter    /    Cutter in the oil inspection kit"
  end
  return "E   Scrap filter"
 end
 if k=="pan" then
  local st=fluid057.state(S.data)
  if st and (st.pool or st.used) then return m and m.pan and "E   Slide basin out" or "E   Slide basin under sump" end
  return
 end
 local id=ids[k]
 if not id then return end
 if m and m.pouring then return "E   Stop pouring" end
 if m and m.held and id~=m.held then
  if k=="oilJug" or k=="coolantJug" then return "E   Swap for "..id.." jug" end
  return (id=="oil" and "Oil only" or "Coolant only").."    /    E   Check level"
 end
 if m and m.held and k==m.held.."Fill" and S.data.bottom[m.held]>=limits[m.held] then return "Full    /    E on a clear surface to set down" end
 if m and m.held and k=="dipstick" then return "Oil dipstick    /    E at the funnel to pour" end
 if k=="dipstick" then return m and m.stick and "E   Return dipstick" or "E   Pull dipstick to check oil" end
 if k=="oilFill" then return m and m.held and "E   Pour engine oil" or "E   Check oil    /    Black jug to fill" end
 if k=="coolantFill" then return m and m.held and "E   Pour coolant" or "E   Check coolant    /    Blue jug to fill" end
 return m and m.held and "E   Return jug" or id=="oil" and "E   Take engine oil" or "E   Take coolant"
end
-- maintenance.use calls this just before the sump or radiator empties.
-- The stream shows the colour at the plug for a few seconds.
function M.drain057(S,m,kind)
 local x,miss,index,before=basin.drain(S,kind,fluid057)
 if m and x then m.drip057={kind=kind,miss=miss,before095=before,stain=index and (S.primary1000 or S.data).business.basin070.spills[index],left=4.5,model=kind=="oil" and fluid057.shade(x) or "Coolant",sheen=x.k and x.k>=fluid057.SHEEN} end
 return miss
end
-- Use the customer's own coolant level with the physical workshop basin.
-- Keep a private sample, sharing only the pooled liquid and shop spill record.
function M.drain090(S,outlet,percent)
 local owner=S.data
 local st=fluid057.state(owner)
 if not st then return end
 local tank={bottom={coolant=percent},business=owner.business}
 local fluid=fluid057.state(tank)
 fluid.pool=st.pool
 -- Customer reach is already checked by the Bay 2 tool target. Project
 -- controls (ready1000) are disabled on the creeper, but the pan stays put.
 local proxy=setmetatable({data=tank,ready1000=true,maintenanceTargets={drain=outlet,petcock=outlet}},{__index=S})
 local m=type(S.maintenance)=="table" and S.maintenance or S.fluids1000 or {}
 if m~=S.maintenance then S.fluids1000=m end
 local miss=M.drain057(proxy,m,"coolant")
 if m.drip057 then m.drip057.customer=outlet end
 st.pool=fluid.pool
 return miss
end
function M.wet118(d,percent) return fluid057.soak118(d,percent) end
-- Coolant from a radiator, pump or head removed before draining. The engine
-- already reads empty, so put the level back for as long as it takes to pour.
function M.lost095(S,outlet,percent,keep)
 local proxy=setmetatable({ready1000=true,maintenanceTargets={drain=outlet,petcock=outlet}},{__index=S})
 local m=type(S.maintenance)=="table" and S.maintenance or S.fluids1000 or {}
 local b=S.data.bottom
 local st=keep and fluid057.sync(S.data)
 local k=st and st.k
 b.coolant=percent
 local miss=M.drain057(proxy,m,"coolant")
 b.coolant=keep or 0
 if st then st.c,st.k=b.coolant,k end
 if m.drip057 then m.drip057.customer=outlet end
 return miss
end
-- maintenance.position puts t.pan on the basin handle, .168 ahead of centre.
local function evidence057(S,m,t,place)
 S.evidence057=nil
 local st=fluid057.sync(S.data)
 if not st or not t.pan then return end
 local r=S.basinRot070 or S.rot
 local base=t.pan-r*vec3(0,.168,.054)
 local out=not (m and m.pan)
 local e={}
 local function put(model,p) place(model,p,r,model) end
 local p=st.pool
 if p and p.q>0 then
  put("fluid057Pool"..fluid057.shade(p),base)
  local g=fluid057.glint(p.m,.35)
  if g then put("fluid057Glint"..g,base) end
 elseif p and p.c>0 then
  put("fluid057Coolant",base)
  if p.k>=fluid057.SHEEN then put("fluid057Sheen",base) end
 end
 -- Aim at the pool on the far side from the handle, clear of the filter.
 if p and out then e.basinOil=base+r*vec3(-.08,-.05,.079) end
 local u=st.used
 if u then
  local at=base+r*vec3(.035,-.085,.0785)
  if u.cut then
   put("fluid057FilterCut",at)
   local g=fluid057.glint(u.t,.05)
   if g then put("fluid057Pleats"..g,at) end
   local shade=fluid057.shade(u)
   if shade=="Milky" or shade=="Black" then put("fluid057Pleats"..shade,at) end
  else put("fluid057FilterUsed",at) end
  if out then e.oldFilter=at+r*vec3(.055,0,.04) end
 end
 local drip=m and m.drip057
 if drip and drip.left>0 then
  local from=drip.customer or drip.kind=="oil" and t.drain or t.petcock
  if from then
   local key="fluid057Drip"..drip.model
   local mesh=drip.kind=="oil" and "runoff080Pool"..drip.model or "runoff080Coolant"
   local radius=(drip.left/4.5)^.7*(.96+.04*math.sin(drip.left*18))
   local height=from.z-(drip.miss and (S.road170 and S.road170.floor or S.centre).z+.008 or base.z+.078)
   local fall=drip.left<.58 and (drip.left*5)%1 or 0
   place(key,from-up*(height*fall),r,mesh)
   basin.scale(S,key,radius,radius,math.max(.01,height*(drip.left<.58 and .065 or 1)))
   if drip.sheen then put("fluid057DripSheen",from) end
  end
 end
 if basin.shown095(S) then basin.spills(S,basin.active(S) and e or {},place,fluid057,m) end
 if next(e) and not (m and m.held) then S.evidence057=e end
end
function M.position(S,m,t,q,at,place)
 -- A drain keeps flowing even when rolling disables the maintenance view.
 evidence057(S,m or S.fluids1000,t,place)
 local d=S.data
 -- This guide clears tall covers and the alternator. The blade stays captive.
 if d.bottom and d.bottom.pan then
 place("tube130",S.mount,q)
 local handle=at(-.391,.331,-.051+(m and m.stick and .102 or 0))
 t.dipstick=handle+q*vec3(.009,0,.031)
 S.dipSeat130=m and m.stick and t.dipstick-q*vec3(0,0,.102) or nil
 place("ring130",handle,q)
 end
 local filling=m and limits[m.held] and d.bottom[m.held]<limits[m.held] and m.held
 if d.service.covers[1] then
  -- Match service.lua bank 1, including yaw and optional tall finned covers.
  local tilt=quatFromEuler(0,math.pi/4,0)*q
  local axis=quatFromEuler(0,0,math.pi)*tilt
  local style=d.finish and d.finish.style or 1
  local h=style==1 and .097 or style==4 and .124 or .099
  local seat=at(-.1621,0,-.2169)+tilt*vec3(0,0,.097)+axis*vec3(0,-.216,h)
  t.oilFill=seat+axis*vec3(0,0,.024)
  if filling~="oil" then place("oilCap130",seat,axis) end
 else
  -- No cap to aim at until the cover is fitted. A held jug still exposes the fill seat.
  t.oilFill=m and m.held and at(-.225,.214,-.122) or nil
 end
 if d.service.stage=="vehicle" then
  if not d.systems or d.systems.fitted.radiator~=0 then
   local r=S.rest806
   local cm,cq=r and r.mount or S.mount,r and r.q or q
   t.coolantFill=cm+cq*vec3(.202,.65,-.076)
   if filling~="coolant" then place("waterCap130",cm+cq*vec3(.202,.65,-.080),cq) end
  else t.coolantFill=nil end
 else
  -- Open rolled inlet at the end of the angled neck (front1100.py).
  t.coolantFill=d.top and d.top.pump and at(.149,.371,-.338) or nil
 end
 -- Keep both the neck AND the funnel rim selectable, even from a fender.
 S.fillNeck130=nil
 S.otherFluid130=nil
 if m and limits[m.held] then
  local other=m.held=="oil" and "coolantFill" or "oilFill"
  S.otherFluid130={[other]=t[other],dipstick=t.dipstick}
 end
 if m and m.bayPour090 then
  -- The shared jug is pouring at the customer's radiator.
  t.coolantFill=S.coachTargets and S.coachTargets.bayFill
  if t.coolantFill then t.coolantFill=t.coolantFill+up*.02 end
 elseif filling then
  local key=filling.."Fill"
  if t[key] then
   S.fillNeck130=t[key]
   t[key]=t[key]+up*.164
   place("funnel",t[key])
  end
 end
end
local titles={feed="Fuel line",fuelFilter="Fuel filter",dipstick="Engine oil",oilJug="Black jug",coolantJug="Blue jug",oilFill="Oil filler",coolantFill="Cooling system",
 basinOil="Catch basin",oldFilter="Old oil filter"}
titles.pads080="Absorbent pads"
local reach057={pads080=.139,basinOil=.06,oldFilter=.05,pan=.072}
titles.pan,titles.drain,titles.petcock="Catch basin","Sump plug","Coolant drain"
for i=1,basin.limit095 do titles["spill070"..i]="Spill";reach057["spill070"..i]=.14 end
-- Only bias toward a physical control close to the crosshair. An exact hit
-- on real hardware should never be displaced by a broad intake pickup.
function M.pick(S,eye,f,m,drainsOnly)
 local t=S.maintenanceTargets
 if not t then return end
 m=m or S.fluids1000 or {}
 if m.held=="basin" or m.held=="pad080" then return end
 local best,score
 local low=under180.beneath(S,eye)
 local function test(k,p)
  if not p or low and not under180.reaches("maintenance",k) then return end
  local v=p-eye;local depth=v:dot(f)
  if depth<=.045 or depth>2.12 then return end
  local off=(v-f*depth):length()
  local jug=k=="oilJug" or k=="coolantJug"
  local radius=jug and .094 or k=="dipstick" and .034 or reach057[k] or m.held and .103 or .029
  local inlet=k=="coolantFill" and S.data.service.stage=="stand"
  if inlet and not m.held then radius=.017 end
  if off>radius then return end
  if inlet and (not S.data.top.pump or aim140.engineBetween(S,eye,f,depth)) then return end
  if castRayStatic and depth>castRayStatic(eye,f,3)+.09 or aim140.hidden186(S,eye,p) then return end
  local rank=off/depth
  if not score or rank<score then
   local label=M.label(S,m,k)
   if label then best,score={id=k,kind="maintenance",label=label,pos=p,distance=v:length(),title=titles[k]},rank end
  end
 end
 local function drains()
  if not basin.active(S) then return end
  if S.data.bottom.pan then test("drain",t.drain) end
  test("petcock",t.petcock)
 end
 local function pan()
  if best or not t.pan or not basin.active(S) then return end
  test("pan",t.pan)
  local base=S.basinBase070
  if base and f.z<-.01 then
   local hit=eye+f*((base.z+.076-eye.z)/f.z)
   if (hit-base):length()<.217 then test("pan",hit) end
  end
 end
 if drainsOnly then
  -- 1.8.3: the basin on the floor beside the creeper slides around as well.
  if not m.held then drains();pan() end
  return best
 end
 for k in pairs(ids) do test(k,t[k]) end
 if not best and not m.held and shadetree_bay1000 and shadetree_bay1000.portableAt350 then
  local k=shadetree_bay1000.portableAt350(S,eye,f)
  if (k=="oilJug" or k=="coolantJug") and t[k] and (t[k]-eye):length()<=2.12 then
   best={id=k,kind="maintenance",label=M.label(S,m,k),pos=t[k],distance=(t[k]-eye):length(),title=titles[k]}
  end
 end
 -- A second E without moving the crosshair pushes the raised stick back.
 if m.stick and S.dipSeat130 then test("dipstick",S.dipSeat130) end
 if not m.held then
  -- A downward ray can hit the plug before the catch basin below.
  drains()
  test("feed",S.feedTip130)
  test("fuelFilter",S.filterCup130)
  for k,p in pairs(S.evidence057 or {}) do test(k,p) end
  pan()
 end
 if m.held and S.otherFluid130 then
  for k,p in pairs(S.otherFluid130) do test(k,p) end
 end
 if m.held and S.fillNeck130 then test(m.held.."Fill",S.fillNeck130) end
 return best
end
local function carrying(S)
 local m=S.fluids1000
 local lying=m and m.held=="basin" and S.under and S.posture155 and S.posture155.roll
 if m and m.held and (S.ready1000 or lying) and not S.maintenance and not S.grip10 and not S.hand and not S.carry then return m end
end
-- Checking the other cap never puts down a jug or changes its orientation.
function M.other(S,m,k)
 local id=ids[k]
 if not id or id==m.held and k~="dipstick" then return end
 if id==m.held then return false,"Aim at the funnel on the engine to pour oil" end
 if k=="oilJug" or k=="coolantJug" then
  if shadetree_maintenance and shadetree_maintenance.swap095 then shadetree_maintenance.swap095(S,m,id) end
  m.held=id;m.turn350=nil
  M.change(S,m,"carry")
  return true,"E at the "..id.." funnel to pour"
 end
 return M.check(S,m,k,true)
end
-- After a pour or a swap the jug is wherever the player is standing.
local function back(S,m)
 return m.loose095 and S.loft130 and "Alt X   Set down" or "Alt X   Return jug"
end
function M.action(S,cmd,delta,eye,f)
 local m=carrying(S)
 if m and (cmd=="scroll" or cmd=="wheelFallback") then
  if m.held=="pad080" then
   if cmd=="scroll" then
    local ok,msg=basin.scrub(S,m,eye,f,delta)
    if ok then return ok,msg end
   end
   return true
  end
  if cmd=="scroll" and not m.pouring then m.turn350=((m.turn350 or 0)+delta*math.pi/8)%(2*math.pi) end
  return true
 end
 if not m or (cmd~="drop" and cmd~="use") then return end
 if m.held=="pad080" then
  if cmd=="drop" then
   local dirty=m.scrub095
   m.held,m.scrub095=nil,nil
   return true,dirty and "Dirty pad discarded" or "Pad returned"
  end
  local cool=shadetree_systems and shadetree_systems.cool550
  if cool and cool.wipe140 then
   local ok,msg=cool.wipe140(S,eye,f,m,true)
   if ok~=nil then return ok,msg end
  end
  return basin.cover(S,m,eye,f,true)
 end
 if m.held=="basin" then
  if cmd=="drop" then m.held,m.turn350,S.hand095=nil,nil,nil;return true,"Catch basin returned" end
  return basin.place(S,m,eye,f,true)
 end
 local engine=shadetree_coach600 and shadetree_coach600.engine090
 if engine and (cmd=="use" or m.bayPour090) then
  local ok,msg=engine.fill(S,m,eye,f,true)
  if ok~=nil then return ok,msg end
 end
 if cmd=="drop" and m.loose095 and not m.pouring and S.loft130 and shadetree_maintenance and shadetree_maintenance.setDown095 then
  return shadetree_maintenance.setDown095(S,m,eye,f)
 end
 local h=M.pick(S,eye,f,m)
 if m.pouring then h={id=m.held.."Fill",kind="maintenance"}
 elseif cmd=="drop" then h={id=m.held.."Jug",kind="maintenance"} end
 if not h and shadetree_maintenance and shadetree_maintenance.placeJug then
  local placed,why=shadetree_maintenance.placeJug(S,m,eye,f,true)
  if placed~=nil then return placed,why end
 end
 if not h then return false,"Aim at the funnel or a clear surface    /    "..back(S,m) end
 return shadetree_direct1000.act(S,h,eye,f,0)
end
function M.hint(S,eye,f)
 local m=carrying(S)
 if not m then return end
 if m.held=="pad080" then
  local cool=shadetree_systems and shadetree_systems.cool550
  if cool and cool.wipe140 then
   local ok,msg=cool.wipe140(S,eye,f,m,false)
   if ok~=nil then return "Spill pad",msg end
  end
  local _,msg=basin.cover(S,m,eye,f,false)
  return "Spill pad",msg
 end
 if m.held=="basin" then
  local _,msg=basin.place(S,m,eye,f,false)
  return "Catch basin",msg
 end
 local engine=shadetree_coach600 and shadetree_coach600.engine090
 if engine then
  local title,msg=engine.fill(S,m,eye,f)
  if title then return title,msg end
 end
 local h=M.pick(S,eye,f,m)
 local name=m.held=="oil" and "Engine oil" or "Coolant"
 if m.pouring then return name,"E   Stop pouring    /    Stops at full" end
 if not h and shadetree_maintenance and shadetree_maintenance.placeJug then
  local ok,msg=shadetree_maintenance.placeJug(S,m,eye,f,false)
  if ok~=nil then return name,msg end
 end
 if h and (h.id==m.held.."Jug" or ids[h.id]~=m.held or h.id=="dipstick") then return name,h.label end
 if S.data.bottom[m.held]>=limits[m.held] then return name,"Full    /    E on a clear surface to set down    /    "..back(S,m) end
 local issue=obstacle(S,m.held)
 if issue then return name,issue.."    /    "..back(S,m) end
 if h then return name,h.label end
 return name,(m.held=="oil" and "Find funnel on engine" or S.data.service.stage=="vehicle" and "Find funnel on radiator" or "Find funnel by water pump").."    /    E   Pour    /    "..back(S,m)
end
-- Shop running time feeds the evidence. Miles driven arrive through the
-- saved odometer, so nothing here has to run while the car is away.
function M.update057(S,dt)
 if not S or not S.data or not (dt and dt>0) then return end
 if S.loft130 then basin.wick(S,dt) end
 local r=S.fluidReading130
 if r and r.id==S.data.serial then fluid057.run(S.data,dt,r.rpm) end
 for _,m in ipairs({S.fluids1000 or false,type(S.maintenance)=="table" and S.maintenance~=S.fluids1000 and S.maintenance or false}) do
  local drip=m and m.drip057
  if drip then
   drip.left=drip.left-dt
   if drip.left<=0 then m.drip057=nil end
  end
 end
end
function M.onUpdate(dt,sim)
 if shadetree_workshop and shadetree_workshop.input800 then M.update057((shadetree_workshop.input800()),math.min(.25,sim or dt or 0)) end
end
return M

