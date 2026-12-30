-- Vehicle-relative mechanical work away from the shop. A garage item remains
-- one bay1000 item throughout transport. No shadow inventory or copied parts.
local M={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local up=vec3(0,0,1)
local function business(S) return S.data.business end
local function bag(S) return S.data.bay1000.items end
local function storage(S)
 local b=business(S)
 b.trunk170=b.trunk170 or {}
 return b.trunk170
end
local function other(d) return d.business and d.business.trunk170 or {} end
local tools={jack=true,stand1=true,stand2=true,stand3=true,stand4=true}
local jugs={oilJug="oil",coolantJug="coolant"}
local function name(k)
 if jugs[k] then return k=="oilJug" and "Oil jug" or "Coolant jug" end
 return k=="jack" and "Floor jack" or "Jack stand"
end
local function finite(x) return type(x)=="number" and math.abs(x)<1e6 end
local function world(p) return type(p)=="table" and finite(p[1]) and finite(p[2]) and finite(p[3]) end
local function validSlot(n) return finite(n) and n%1==0 and n>=1 and n<=9 end
-- Cargo adds ballast only while packed. Approximate filled US gallon jugs,
-- low profile trolley and stock wheel assemblies. Do not touch engine tune.
function M.mass(d)
 local kg=0
 for k in pairs(other(d)) do
  if tools[k] then kg=kg+(k=="jack" and 23 or 3.4)
  elseif jugs[k] then kg=kg+(k=="oilJug" and 3.6 or 4.1) end
 end
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do
  if o.trunk170 then
   local m=o.model or ""
   local w=o.wheel2302 and 20 or m=="plug" and .055 or m:lower():find("battery") and 16 or
    m:lower():find("belt") and .25 or math.max(.08,math.min(15,(o.w or .1)*(o.l or .1)*(o.h or .1)*230))
   kg=kg+w
  end
 end
 return math.min(90,math.floor(kg*100+.5)/100)
end
function M.valid(d)
 local used={}
 if type(other(d))~="table" or d.business and d.business.trunk170==false then return false end
 for k,v in pairs(other(d)) do
  if k=="spent" then if v~=true then return false end
  elseif k=="deployed" then
   if type(v)~="table" then return false end
   for id,p in pairs(v) do
    if not (jugs[id] or tools[id]) or not world(p) or not finite(p[4]) or p[5] and not finite(p[5]) or other(d)[id] then return false end
   end
  elseif tools[k] or jugs[k] then
   if not validSlot(v) or used[v] then return false end
   used[v]=true
   if tools[k] and v>=3 and v<=7 then
    if used[v+1] then return false end
    used[v+1]=true
   end
  else return false end
 end
 for _,o in pairs(d.bay1000.items) do
  if o.trunk170 then
   if o.road170 or not validSlot(o.trunk170) or used[o.trunk170] then return false end
   used[o.trunk170]=true
  elseif o.road170 and (not world(o.road170) or not finite(o.road170[4]) or not finite(o.road170[5])) then return false end
 end
 return not (used[1] and used[9])
end
local function worldAt(S,x,y,z,yaw)
 local p=S.road170.floor+S.rot*vec3(x,y,z)
 local f=S.rot*vec3(0,1,0)
 return {p.x,p.y,p.z,yaw or 0,math.atan2(f.x,f.y)}
end
local function near(S,a)
 local origin=S.road170 and S.road170.floor or S.centre
 if not origin then return end
 local p=vec3(a[1],a[2],a[3])-origin
 if math.abs(p.z)>3 or p:length()>16 then return end
 local f=S.rot*vec3(0,1,0)
 return p:dot(S.rot*vec3(1,0,0)),p:dot(f),p.z,(a[4] or 0)+(a[5] or 0)-math.atan2(f.x,f.y)
end
function M.begin(S,v)
 local p=v:getPosition()+up*.8
 local h=castRayStatic(p,-up,5)
 if h>=4.99 then return false end
 local floor=p-up*h
 S.road170={floor=floor,near={},known={},spots={},jack350={},support430={},heights430={}}
 -- The existing shop has hundreds of hard points relative to centre/bench.
 -- Put those roots out of reach and leave the real parked garage untouched.
 -- Only the engine mount, hubs, portable equipment and nearby loose pieces
 -- use actual world anchors. Never serialize these two staging origins.
 S.centre=floor-up*48
 S.bench=S.centre+S.rot*vec3(4.46,1.06,.9)
 for id,o in pairs(bag(S)) do
  S.road170.known[id]=true
  if o.road170 then
   local x,y,z,yaw=near(S,o.road170)
   if x then
    S.road170.near[id]=true
    o.x,o.y,o.z,o.yaw=x,y,math.max(0,z),yaw
   end
  end
 end
 for k,a in pairs(other(S.data).deployed or {}) do
  local x,y,z,yaw=near(S,a)
  if x and tools[k] then S.road170.jack350[k]={x,y,yaw}
  elseif x and jugs[k] then S.road170.spots[k]={x,y,z,yaw} end
 end
 return true
end
-- Parts taken off beside the bay lie at a spot in the world. When the bay opens
-- they are on its floor and belong to it. Anything out past its walls is still
-- drawn and in reach, and keeps its own spot until it is picked up. With look
-- set nothing changes hands: the empty garage only shows what lies there.
function M.home192(S,look)
 local L,B=shadetree_loose1000,shadetree_bay1000
 if S.road170 or not S.centre or not S.data or not S.data.bay1000 then return end
 S.near192={}
 local list={}
 for id,o in pairs(bag(S)) do
  if o.road170 and not o.trunk170 then
   local x,y,z,yaw=near(S,o.road170)
   if x and math.abs(z)<1.2 then list[#list+1]={id=id,o=o,x=x,y=y,z=z,yaw=yaw} end
  end
 end
 -- Lowest first, so a part lying on another one finds it there.
 table.sort(list,function(a,b) if a.z~=b.z then return a.z<b.z end return a.id<b.id end)
 for _,a in ipairs(list) do
  local o=a.o
  o.x,o.y,o.z,o.yaw=a.x,a.y,math.max(0,a.z),a.yaw
  S.near192[a.id]=true
  if not look and B.inside192(S,a.x,a.y) then
   o.road170=nil
   S.near192[a.id]=nil
   local x,y,top=a.x,a.y,o.z
   local ok,_,px,py,h=L.probe(B.active192(S),B.supports192(S),o,x,y,o.z+.02,a.yaw,{})
   if ok then x,y,top=px,py,h end
   L.rest130(o,x,y,top,a.yaw)
  end
 end
 local t=other(S.data)
 if look or not t.deployed then return end
 for k,a in pairs(t.deployed) do
  local x,y,z,yaw=near(S,a)
  if x and math.abs(z)<1.2 and math.abs(x)<12 and math.abs(y)<12 then
   local b=business(S)
   yaw=math.atan2(math.sin(yaw),math.cos(yaw))
   if tools[k] then b.jack350=b.jack350 or {};b.jack350[k]={x,y,yaw}
   else b.spots350=b.spots350 or {};b.spots350[k]={x,y,math.max(0,z),yaw} end
   t.deployed[k]=nil
  end
 end
 if not next(t.deployed) then t.deployed=nil end
end
-- Loose-part physics has a planar workshop floor. Don't accept a nominal
-- placement across a curb, through a steep slope or over the edge of a bridge.
function M.safe(S,x,y)
 if not S.road170 then return true end
 if not x or x*x+y*y>=14*14 then return false end
 if not castRayStatic then return true end
 local p=S.road170.floor+S.rot*vec3(x,y,.35)
 local h=castRayStatic(p,-up,.72)
 return h and math.abs(h-.35)<=.115
end
function M.visible(S,id,o)
 if id and (id==S.grip10 or S.under and S.under.looseWheel==id) then return true end
 if o.trunk170 then return false end
 if S.road170 then return S.road170.near[id] or false end
 return not o.road170 or S.near192 and S.near192[id] or false
end
function M.placed(S,id,o)
 o.trunk170=nil
 if S.road170 then
  S.road170.near[id]=true
  S.road170.known[id]=true
  o.road170=worldAt(S,o.x,o.y,o.z,o.yaw)
 else
  o.road170=nil
  if S.near192 then S.near192[id]=nil end
 end
end
function M.capture(S)
 if not S.road170 then return end
 -- A newly detached plug or hose can be in the hand across a save.
 -- Its fallback is beside the mechanic, never a remote shop rack.
 local hand=S.grip10 or S.under and S.under.looseWheel
 local part=hand and bag(S)[hand]
 if part and not S.road170.known[hand] and not (part.trunk170 or part.road170) then
  local p=core_camera.getPosition()-S.road170.floor
  local x,y=p:dot(S.rot*vec3(1,0,0)),p:dot(S.rot*vec3(0,1,0))
  if math.abs(x)<1.12 and math.abs(y)<2.85 then x=x<0 and -1.35 or 1.35 end
  if x*x+y*y>14*14 then x,y=1.35,0 end
  shadetree_loose1000.rest130(part,x,y,0,part.yaw or 0)
  M.placed(S,hand,part)
 end
 for id in pairs(S.road170.near) do
  local o=bag(S)[id]
  if o and not o.trunk170 and o.road170 and id~=S.grip10 then M.placed(S,id,o) end
 end
end
function M.park(S,k,x,y,z,yaw)
 local t=storage(S)
 t[k]=nil
 if S.road170 then
  t.deployed=t.deployed or {}
  t.deployed[k]=worldAt(S,x,y,z,yaw)
  if jugs[k] then S.road170.spots[k]={x,y,z,yaw} end
 elseif t.deployed then t.deployed[k]=nil end
end
function M.showTool(S,k)
 local t=other(S.data)
 if S.road170 then return S.road170.jack350[k]~=nil end
 return not (t[k] or t.deployed and t.deployed[k])
end
function M.jug(S,k)
 if S.fluids1000 and S.fluids1000.held==jugs[k] then return end
 local t=other(S.data)
 local pos=S.road170 and S.road170.spots[k]
 if pos then return S.road170.floor+S.rot*vec3(pos[1],pos[2],pos[3]),quatFromEuler(0,0,pos[4])*S.rot end
 if t[k] or t.deployed and t.deployed[k] or S.road170 then return S.centre-up*28,S.rot end
end
-- Cargo clear of the bottle cradle (forward left), relocated battery
-- (forward right) and latch. Low, flat spare and jack use the two wells.
local slots={
 {-.165,.554,0}, {.338,.566,0}, {.49,.151,0}, {.30,.151,0},
 {.103,.151,0}, {-.091,.151,0}, {-.286,.151,0}, {-.478,.151,0}, {-.127,.49,0}
}
-- Two store boxes sit side by side behind the seat.
local boxes={[9]={-.285,.49,0},[2]={.19,.49,0}}
local function kind(o,k)
 if o and o.wheel2302 then return "large" end
 if k=="jack" then return "jack" end
 if tools[k] or o and math.max(o.w,o.l)>.19 then return "wide" end
 return "small"
end
local function space(S,o,k)
 if o and (o.h>.37 or math.max(o.w,o.l)>.74) then return end
 local used={}
 for _,v in pairs(bag(S)) do if v~=o and v.trunk170 then used[v.trunk170]=true end end
 for id,n in pairs(other(S.data)) do
  if id~=k and (tools[id] or jugs[id]) then
   used[n]=true
   if tools[id] and n>=3 and n<8 then used[n+1]=true end
  end
 end
 local size=kind(o,k)
 local d=S.data
 if d.vehicle600 and (d.vehicle600.rear160 or d.vehicle600.owned and d.vehicle600.owned.cell160) then used[3],used[4],used[5]=true,true,true end
 if d.performance and d.performance.kit then used[1],used[9]=true,true end
 if o and o.box170 and o.model~="mailer141" and o.model~="mailerOpen141" then
  if not used[1] and not used[9] then return 9 end
  if not used[2] then return 2 end
  return
 end
 if size=="large" then
  if not used[1] and not used[9] then return 1 end
 elseif size=="jack" then
  if not used[2] then return 2 end
 elseif tools[k] then
  -- The stand's tripod spans two small positions. Leave the spare and
  -- trolley wells free for a complete roadside kit.
  for _,n in ipairs({7,5,3}) do if not used[n] and not used[n+1] then return n end end
  if not used[1] and not used[9] then return 9 end
 elseif size=="wide" then
  if not used[2] and math.min(o and o.w or .28,o and o.l or .28)<.32 then return 2 end
  if not used[1] and not used[9] then return 9 end
 else
  for n=3,8 do if not used[n] then return n end end
 end
end
local function frame(S,v,q)
 if not S.nodesRoad170 then
  S.nodesRoad170={}
  local data=core_vehicle_manager.getVehicleData(S.id)
  for _,a in pairs(data and data.vdata and data.vdata.nodes or {}) do
   if a.name=="tb4" or a.name=="t6" then S.nodesRoad170[a.name]=a.cid end
  end
 end
 local n=S.nodesRoad170
 local p=n.tb4 and v:getPosition()+v:getNodePosition(n.tb4) or S.mount-q*vec3(0,3.65,.32)
 local off=S.data.vehicle600 and S.data.vehicle600.panels and S.data.vehicle600.panels.trunk==0
 local closed=not off and n.t6 and (v:getPosition()+v:getNodePosition(n.t6)-p):length()<.28
 return p,closed,off
end
local function hit(eye,f,p,r)
 local a=p-eye
 local depth=a:dot(f)
 if depth<.03 or depth>2.45 then return end
 local gap=(a-f*depth):length()
 if gap<r then return gap+.02*depth end
end
local function hands(S)
 local W=shadetree_world700
 local held=S.road170 and W and W.parcel184 and W.parcel184(S.data)
 if held then return nil,shadetree_delivery170.trunk184(held),nil,held.id end
 local u=S.under
 local m=S.fluids1000
 if m and m.held and not m.pouring and jugs[m.held.."Jug"] then return m.held.."Jug" end
 if u and tools[u.hand] then return u.hand end
 local id=S.grip10 or u and u.looseWheel
 if id then return nil,bag(S)[id],id end
 if S.hand or S.carry then return nil,shadetree_bay1000.cargo170(S) end
end
local function can(S)
 return S and S.id and S.rear1000 and S.data and S.data.business and S.data.bay1000 and not
  (S.transfer or S.primary1000 or S.truck700 or S.bayCar==S.id or S.test806 or S.live062 or
   S.shared100 or shadetree_crew100 and shadetree_crew100.on() or S.orbit or S.measure or S.coach and S.coach.held or S.diagnosis and S.diagnosis.tool or
   S.fluids1000 and S.fluids1000.pouring or S.hold or S.crank060 or S.tripod070 or S.roll070)
end
local function label(o,k) return o and (o.label or o.model) or name(k) end
function M.position(S,v,q,spawn,move,lamp)
 if not (v and S.rear1000 and S.data.business and S.data.bay1000 and not S.transfer and not S.primary1000 and not S.truck700) then return end
 local p,closed,off=frame(S,v,q)
 local frame={latch=p+q*vec3(0,-.05,.12),closed=closed,off=off,q=q,p=p,targets={}}
 S.trunk170=frame
 if lamp and not closed and not off and not S.objects.trunkLight170 then
  lamp("trunkLight170",p+q*vec3(0,.3,.19),1.18,1.15,"1 .86 .67 1")
 end
 if S.objects.trunkLight170 then
  local light=scenetree.findObjectById(S.objects.trunkLight170)
  if light then
   local on=not (closed or off)
   if on then light:setPosition(p+q*vec3(0,.3,.19)) end
   if on~=S.trunkLit170 then light:setField("brightness",0,on and "1.15" or "0");S.trunkLit170=on end
  end
 end
 local used={}
 local function draw(id,model,point,rot)
  local key="cargo170_"..id
  if not S.objects[key] then spawn(key,model,true) end
  used[key]=true
  move(key,point,rot)
 end
 local function target(k,pt,r,id) frame.targets[#frame.targets+1]={k=k,p=pt,r=r,id=id} end
 local function piece(id,k,o,n)
  local a=o and o.box170 and boxes[n] or slots[n]
  if not a then return end
  local m=o and o.model or jugs[k] and "m4"..k.."130" or k=="jack" and "trolley430" or "tripod430"
  local b=shadetree_bounds1000[m] or {}
  local pair=tools[k] and n>=3 and n<8
  local pt=p+q*vec3(pair and (a[1]+slots[n+1][1])*.5 or a[1],pair and .092 or a[2],a[3]-.066)
  local r=q
  if k~="jack" and o and o.l>o.w then r=quatFromEuler(0,0,math.pi*.5)*q end
  if k=="jack" or n==2 then r=quatFromEuler(0,0,math.pi*.5)*r end
  local h=o and o.h or b.h or .12
  local origin=pt-r*vec3(b.x or 0,b.y or 0,b.z or 0)
  if o then origin,r=shadetree_bay1000.cargoPose170(o,pt,r) end
  if o and o.bundle then shadetree_bay1000.showBundle170(id,o,origin,r,draw);shadetree_bay1000.showNeck184(S.data,id,o,origin,r,draw)
  else
   local shape=o and cond180.show(S.data,o) or m
   draw(shape==m and id or id.."_"..shape,shape,origin,r)
  end
  if k=="jack" then
   draw("jackPad","pad430",origin+q*vec3(0,0,.058),r)
   draw("jackLift","arms430",origin+r*vec3(-.54,0,.058),r)
  elseif tools[k] then draw(k.."Post","post430",pt+q*vec3(0,0,.27),q) end
  target(k,pt+q*vec3(0,0,h*.55),math.max(.063,math.min(.26,(o and math.max(o.w,o.l) or b.w or .18)*.55)),o and id)
 end
 if not closed then
  local held,_,grip=hands(S)
  for id,o in pairs(bag(S)) do if o.trunk170 and grip~=id then piece(id,nil,o,o.trunk170) end end
  for k,n in pairs(other(S.data)) do if (tools[k] or jugs[k]) and held~=k then piece(k,k,nil,n) end end
  local lamp=p+q*vec3(-.566,.38,.028)
  local pack=p+q*vec3(.573,.388,-.035)
  if not S.port155 or S.port155==3 then draw("light","portable155",lamp,quatFromEuler(0,0,math.pi*.5)*q) end
  target("light",lamp,.082)
  if not S.jump170 then draw("jump","m4charger",pack,q);target("jump",pack+q*vec3(0,0,.06),.09) end
 end
 if S.jump170 then
  local r=quatFromDir(core_camera.getForward(),up)
  draw("jump","m4charger",core_camera.getPosition()+r*vec3(.19,.49,-.24),r)
 end
 for key in pairs(S.cargo170 or {}) do if not used[key] then move(key,S.centre-up*28,q) end end
 S.cargo170=used
end
local function blocked(o,id)
 if not o then return true end
 return o.haul390 or o.press080 or o.dock130 or o.charging130 or
  o.model=="partsTray140" or id=="partsTray" or id=="tray900" or o.model=="tray900"
end
local function prompt(S,e,f)
 if not can(S) or not S.trunk170 then return end
 local t=S.trunk170
 if S.jump170 then
  if S.hood180=="closed" and shadetree_workshop and shadetree_workshop.blockedHood180 and shadetree_workshop.blockedHood180() then return end
  local k=S.jump170==1 and "positive" or "ground"
  local point=S.maintenanceTargets and S.maintenanceTargets[k]
  if point and hit(e,f,point,.075) then return "Jump pack",k=="positive" and "E   Clip red (+)" or "E   Clip black (-) and boost",k end
  if not t.closed and hit(e,f,t.p+t.q*vec3(0,.25,.12),.58) then return "Jump pack","E   Stow","cancel" end
  return "Jump pack",k=="positive" and "Aim at the positive battery post   /   E at trunk to return" or "Aim at the negative battery post   /   E at trunk to return","wait"
 end
 if (e-t.p):length()>3.25 or (e-t.p):dot(t.q*vec3(0,1,0))>.76 then return end
 local k,o,id=hands(S)
 if not t.off and hit(e,f,t.latch,t.closed and .145 or .085) and (t.closed or not (k or o)) then
  return "Trunk",t.closed and "E   Release latch" or "E   Close lid","latch"
 end
 if t.closed then return end
 -- Aimed tray, terminal and wet-kit fittings still own their real sockets.
 local d=S.data
 if S.batteryAccess160 and S.batteryAccess160.point and hit(e,f,S.batteryAccess160.point,.16) then return end
 if d.vehicle600 and d.vehicle600.rear160 then
  for _,key in ipairs({"positive","ground","battery"}) do
   local pos=S.maintenanceTargets and S.maintenanceTargets[key]
   if pos and hit(e,f,pos,key=="battery" and .125 or .058) then return end
  end
 end
 if d.performance and d.performance.kit then
  if o and (o.sku120=="p5bottle" or o.sku120=="p9exchange" or o.sku120=="p5cradle230" or o.sku120=="p12heater" or o.sku120=="p12blanket" or o.sku120=="p12gauge") then return end
  for key,pt in pairs(S.kitTargets120 or {}) do
   if (key=="valve" or key=="coupling230" or key=="bottle" or key=="cradle" or key:sub(1,2)=="n2") and hit(e,f,pt,(key=="bottle" or key=="cradle") and .20 or .072) then return end
  end
  for key,pt in pairs(S.serviceTargets or {}) do
   if (key:match("^fixcradle") or key:match("^fixbottle") or key=="fixline2" or key:match("^fixn2")) and hit(e,f,pt,.05) then return end
  end
 end
 local p=t.p+t.q*vec3(0,.30,.06)
 local over=hit(e,f,p,.58)
 if k or o then
  if not over or id and blocked(o,id) then return end
  local n=space(S,o,k)
  return label(o,k),n and "E   Stow in trunk" or "No clear space in trunk","pack",n
 end
 if S.hand or S.carry or S.under and S.under.hand or S.fluids1000 and S.fluids1000.held then return end
 local best,rank
 for _,a in ipairs(t.targets) do
  local n=hit(e,f,a.p,a.r)
  if n and (not rank or n<rank) then best,rank=a,n end
 end
 if best then
  local key=best.k
  if key=="light" then return "Work light","E   Left / right / off","light" end
  if key=="jump" then return "Jump pack",other(S.data).spent and "Depleted   /   Recharge at home" or "E   Take jumper leads","jump" end
  return label(best.id and bag(S)[best.id],key),"E   Take out of trunk","unpack",best
 end
 if over then return "Trunk","E with a part, jug or lowered jack to stow   /   Tab   Tools","wait" end
end
function M.hint(S)
 if not S.trunk170 then return end
 return prompt(S,core_camera.getPosition(),core_camera.getForward())
end
function M.use(S,v,light)
 local _,help,what,a=M.hint(S)
 if not what then return end
 if what=="wait" then return false,help end
 if what=="latch" then
  v:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.toggleGroup then c.toggleGroup() end")
  return true,"Trunk latch"
 end
 if what=="light" then return light() end
 local t=storage(S)
 if what=="jump" then
  if t.spent then return false,help end
  if S.hood180=="closed" and not (S.data.vehicle600 and S.data.vehicle600.rear160) then return false,"Release the hood at the grille first" end
  S.jump170=1
  return true,"Red to positive first"
 end
 if what=="cancel" then S.jump170=nil;return true,"Jump pack stowed" end
 if what=="positive" or what=="ground" then
  local s=S.data.systems
  if not s or s.fitted.battery==0 or not s.links.positive or not s.links.ground then return false,"Fit the battery and tighten both clamps first" end
  if s.charge>=25 then S.jump170=nil;return false,"Battery has charge. Pack stowed." end
  if what=="positive" then S.jump170=2;return true,"Red connected   /   Black to negative" end
  S.jump170=nil
  if t.spent then return false,"Recharge at home" end
  t.spent=true
  s.charge=s.charge+18
  s.revision=s.revision%1000000000+1
  return true,"Boost delivered. Pack stowed. Check charging voltage."
 end
 if what=="pack" then
  if not a then return false,help end
  local k,o,id,order=hands(S)
  if order then
   local ok,msg=shadetree_delivery170.load510(S.data,order,a)
   if ok then shadetree_world700.stowed184() end
   return ok,msg
  end
  if o and not id and (S.hand or S.carry) then
   local why
   o,id,why=shadetree_bay1000.cargo170(S,true)
   if not id then return false,why or "Set the part down first" end
  end
  if k then
   t[k]=a
   if t.deployed then t.deployed[k]=nil end
   if jugs[k] then
    if S.road170 then S.road170.spots[k]=nil end
    local m=S.fluids1000
    m.held,m.turn350,m.loose095,S.hand095=nil,nil,nil,nil
    if business(S).spots350 then business(S).spots350[k]=nil end
   else
    if S.road170 then S.road170.jack350[k]=nil end
    S.under.hand=nil;S.underParked=nil
   end
  elseif id and o then
   o.trunk170,o.road170=a,nil
   -- Legacy garage-only solvers also search item coordinates directly.
   -- A packed object occupies no rack, charger, scrap bin or floor square.
   shadetree_loose1000.rest130(o,64,64+a,0,o.yaw or 0)
   if S.road170 then S.road170.near[id]=nil end
   if S.roll360 and S.roll360.id==id then S.roll360=nil end
   if S.under and S.under.looseWheel==id then
    local u=S.under
    u.hand,u.part,u.looseWheel,u.tireSide,u.balanced=nil,nil,nil,nil,nil
   end
   S.grip10,S.grip805=nil,nil
  else return false,"Pick the part up first" end
  return true,"Stowed in trunk"
 end
 if what=="unpack" then
  -- Leave the last committed location intact until the player sets it
  -- down or fits it. A save during carry resumes with it in the trunk.
  if a.id then
   local o=bag(S)[a.id]
   if not (o and o.trunk170) then return false,"Part moved" end
   S.grip10=a.id;S.wake10=true;S.dirtyBench1000=true
  elseif jugs[a.k] then
   local m=S.fluids1000 or {}
   S.fluids1000=m
   m.held,m.turn350=jugs[a.k],nil
  elseif tools[a.k] then
   if not S.under then
    local ok,why=shadetree_undercar.toggle(S)
    if not ok then return false,why end
   end
   if not S.under.rig350 then return false,"Jack unavailable" end
   S.under.hand=a.k
   S.underParked=nil
  end
  return true,"E   Set down or fit"
 end
end
return M
