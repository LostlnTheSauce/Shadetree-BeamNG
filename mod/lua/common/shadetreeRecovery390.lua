-- Local recovery rig. Native trailer nodes follow the moving bed. The
-- winch applies a bounded velocity change, never a reset or a teleport.
local M={}
local V,abs,min,max=vec3,math.abs,math.min,math.max
local props,rig={},{}
local folder="art/shapes/shadetree_grant/stg_"
local function clamp(x,a,b) return min(max(a,x),b) end
local function erase(k)
 local t=props[k]
 if t and t.obj and scenetree and scenetree.findObjectById(t.id)==t.obj then t.obj:delete() end
 props[k]=nil
end
local function show(k,name,p,q,length)
 if not createObject then return end
 local t=props[k]
 if t and (t.name~=name or scenetree.findObjectById(t.id)~=t.obj) then erase(k);t=nil end
 if not t then
  local obj=createObject("TSStatic")
  obj:setField("shapeName",0,folder..name..".dae")
  obj:setField("collisionType",0,"None");obj:setField("decalType",0,"None")
  if not obj:registerObject("STG390_"..k) then obj:delete();return end
  scenetree.MissionGroup:addObject(obj)
  t={id=obj:getID(),obj=obj,name=name};props[k]=t
 end
 t.used=true
 if length and (not t.length or abs(length-t.length)>=.0004) then t.obj:setScale(V(1,1,length));t.length=length end
 -- Same tolerance as the workshop props, always from the last written pose.
 if t.x and abs(t.x-p.x)<.00008 and abs(t.y-p.y)<.00008 and abs(t.z-p.z)<.00008
  and abs(t.a-q.x)<.000035 and abs(t.b-q.y)<.000035 and abs(t.c-q.z)<.000035 and abs(t.w-q.w)<.000035 then return end
 t.x,t.y,t.z,t.a,t.b,t.c,t.w=p.x,p.y,p.z,q.x,q.y,q.z,q.w
 t.obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
local function span(k,model,p,to,horiz)
 local a=to-p
 if a:length()<.005 then return end
 local z=a:normalized()
 local y=horiz-z*horiz:dot(z)
 if y:length()<.00001 then return end
 show(k,model,p,quatFromDir(y:normalized(),z),a:length())
end
local maps=setmetatable({},{__mode="k"})
local function nodes(v)
 local t=core_vehicle_manager and core_vehicle_manager.getVehicleData(v:getID())
 local ns=t and t.vdata and t.vdata.nodes
 if not ns then return end
 if maps[ns] then return maps[ns] end
 local m={}
 for i,n in pairs(ns) do if n.name then m[n.name]=n.cid or i end end
 maps[ns]=m
 return m
end
local function middle(v,map,a,b)
 if not map or not map[a] or not map[b] then return end
 return v:getPosition()+(v:getNodePosition(map[a])+v:getNodePosition(map[b]))*.5
end
local function frame(a,b,up)
 local f=(a-b):normalized()
 local right=f:cross(up):normalized()
 local u=right:cross(f)
 local q=quatFromDir(f,u)
 return {p=a,f=f,r=right,u=u,q=q,at=function(x,y,z)return a+right*x+f*y+u*z end}
end
local function deckFrame(v)
 local m=nodes(v)
 local a,b=middle(v,m,"b1l","b1r"),middle(v,m,"b9l","b9r")
 if not a or not b or (a-b):length()<5 then return end
 local t=frame(a,b,v:getDirectionVectorUp())
 t.slope=t.f:dot(v:getDirectionVectorUp())
 t.drum=t.at(0,-.04,.14)
 t.valve=t.at(-.91,-.28,.08)
 return t
end
local function bed(v)
 local m=nodes(v)
 local a,b=middle(v,m,"bd1ll","bd1rr"),middle(v,m,"bd5ll","bd5rr")
 if not a or not b then return end
 local t=frame(a,b,v:getDirectionVectorUp())
 -- Use the native floor nodes rather than a fixed offset from the rails.
 local front,rear=middle(v,m,"bd6l","bd6r"),middle(v,m,"bd10l","bd10r")
 t.c=front and rear and (front+rear)*.5+t.u*.014 or (a+b)*.5-t.u*.446
 return t
end
local function wheelCenter(car)
 local center=V(0,0,0)
 if car:getWheelCount()~=4 then return car:getPosition() end
 for i=0,3 do
  local n=car:getWheelAxisNodes(i)
  center=center+(car:getNodePosition(n[1])+car:getNodePosition(n[2]))*.125
 end
 return car:getPosition()+center
end
local function carFrame(deck,car)
 if not car or car:getJBeamFilename()~="barstow" then return end
 local v=wheelCenter(car)
 local off=v-deck.p
 local f=car:getDirectionVector()
 local dot=f:dot(deck.f)
 local s=dot>=0 and 1 or -1
 local forward=f*s
 local t={x=off:dot(deck.r),y=-off:dot(deck.f),h=off:dot(deck.u),dot=abs(dot),
  hook=v+forward*2.54+car:getDirectionVectorUp()*.09}
 t.aligned=abs(t.x)<.27 and abs(f:dot(deck.r))<.105 and t.dot>.9
 t.seated=t.aligned and abs(t.y-3.14)<.5 and abs(t.h-.34)<.19
 return t
end
local function brake(car,on)
 if car and car:getJBeamFilename()=="barstow" then
  car:queueLuaCommand("input.event('parkingbrake',"..(on and "1" or "0")..",1)")
 end
end
local function halt()
 if rig.pull and rig.car and not rig.car:isPlayerControlled() then brake(rig.car,true) end
 if rig.ramp and rig.deck then rig.deck:queueLuaCommand("electrics.values.ramp=0") end
 rig.pull,rig.ramp=nil,nil
end
local function tickDeck(a,dt)
 local D,c,car=a.deck,a.load,a.car
 if not D then return end
 local v=a.trailer
 if rig.ramp then
  -- The stock hydraulic ram can stall partway home on a loaded bed.
  -- Assist the return stroke only, pulling against the paired chassis rails.
  if rig.ramp<0 and rig.anchor and D.slope>.018 and dt>0 then
   local m=nodes(v)
   if m and m.b1l and m.b1r and m.f1l and m.f1r then
    local force=min(8400,D.slope*88000)
    v:queueLuaCommand(string.format("electrics.values.ramp=-1; local f=vec3(0,0,-%.1f); local t=%.5f; obj:applyForceVectorTime(%d,f,t); obj:applyForceVectorTime(%d,f,t); obj:applyForceVectorTime(%d,-f,t); obj:applyForceVectorTime(%d,-f,t)", force,min(.04,dt),m.b1l,m.b1r,m.f1l,m.f1r))
   end
  end
  rig.timer=rig.timer-dt
  if abs(D.slope-rig.lastAngle)>.003 then rig.lastAngle=D.slope;rig.rest=0 else rig.rest=rig.rest+dt end
  if rig.timer<=0 or rig.rest>(rig.ramp<0 and rig.anchor and 8 or 2.2) or rig.ramp<0 and D.slope<.003 or v:getVelocity():length()>1 then halt() end
 end
 -- A car that leaves before both ratchets are tight cannot strand the
 -- lever in a blocked state with its anchors now out of reach.
 if (not c or not c.seated) and (rig.ties[1] or rig.ties[2]) then rig.ties={} end
 if not c or c.y<1 or c.y>16 or not c.aligned and abs(c.x)>.75 or c.h < -1.2 or c.h>4 then
  if rig.line or rig.anchor then halt();rig.line=nil;rig.anchor=nil;rig.ties={} end
  return
 end
 local anchor=rig.anchor
 if anchor and (not c.seated or car:isPlayerControlled()) then rig.anchor=nil;rig.ties={};anchor=nil end
 if rig.line and (car:isPlayerControlled() or v:getVelocity():length()>.75 or not a.hit) then
  halt();rig.line=nil
 end
 if dt<=0 or not (rig.pull or anchor) then return end
 local offx,offy=0,0
 local vel=car:getVelocity()-v:getVelocity()
 if rig.pull then
  if abs(c.y-rig.lastY)>.08 then rig.lastY=c.y;rig.idle=0 else rig.idle=rig.idle+dt end
  if rig.idle>2 then
   halt();rig.stall=true;return
  end
  if not c.aligned or (rig.pull>0 and c.y<=2.95 or rig.pull<0 and c.y>=9.88) or abs(D.slope)<.055 then
   halt();return
  end
  offx=-c.x*1.6
  offy=rig.pull*.88
 else
  offx=(anchor.x-c.x)*12
  offy=(c.y-anchor.y)*12
 end
 local cap=(anchor and 10 or 6)*min(.05,dt)
 local dx=clamp(offx-vel:dot(D.r),-cap,cap)
 local dy=clamp(offy-vel:dot(D.f),-cap,cap)
 local dv=D.f*dy+D.r*dx
 if dv:length()>.001 then car:applyClusterVelocityScaleAdd(car:getRefNodeId(),1,dv.x,dv.y,dv.z) end
end
local function list(d)
 local b=d and d.business
 local result={}
 for i,o in ipairs(b and b.yard700 and b.yard700.haul400 or {}) do
  result[#result+1]={lot=i,item=o}
 end
 local loaded={}
 for id,o in pairs(d and d.bay1000 and d.bay1000.items or {}) do
  if o.haul390 and (o.wheel2302 or o.box170) then loaded[#loaded+1]=id end
 end
 table.sort(loaded)
 for _,id in ipairs(loaded) do result[#result+1]={id=id,item=d.bay1000.items[id]} end
 return result
end
function M.cargo(d) return #list(d)>0 end
function M.space(d,eye,truck)
 if not truck then return false,"Bring the shop pickup from Tow yard" end
 local t=bed(truck)
 if not t then return false,"Pickup bed missing" end
 if truck:getVelocity():length()>.28 then return false,"Stop the pickup first" end
 if (t.c-eye):length()>3 then return false,"Carry it to the pickup bed" end
 if #list(d)>=4 then return false,"Bed full. Unload at the garage" end
 return true
end
local function cargo(a,d)
 local t=a.bed
 if not t then return end
 local slots=list(d)
 a.slots=slots
 for i,entry in ipairs(slots) do
  local x,y=(i%2==1 and -.37 or .37),(i>2 and -.625 or .625)
  local p=t.c+t.r*x+t.f*y
  local name=entry.item.model
  local bound=name and shadetree_bounds1000 and shadetree_bounds1000[name]
  if not bound or max(bound.w,bound.l)>.77 or bound.h>.68 then
   name="bin390";bound={x=0,y=0,z=0,h=.32}
  elseif entry.lot and shadetree_salvage700 then name=shadetree_salvage700.shape180(name,entry.item.w[1]) end
  show("cargo"..i,name,p-t.q*V(bound.x,bound.y,bound.z),t.q)
  entry.p=p+t.u*min(.26,bound.h*.6)
 end
end
local function paint(a)
 local D=a.deck
 if not D then return end
 show("drum","winch390",D.at(0,-.04,.01),D.q)
 show("valve","clamp390",D.at(-.91,-.28,.005),D.q)
 local c=a.load
 if rig.line and c then span("cable","line390",D.drum,c.hook,D.u) end
 if not c or not c.seated then return end
 a.anchors={}
 for i,s in ipairs({-1,1}) do
  local x=s*1.085
  local y=-c.y
  local p=D.at(x,y,.084)
  show("ratchet"..i,"clamp390",p,D.q)
  a.anchors[i]=p+D.u*.07
  local level=rig.ties[i] or 0
  if level>0 then
   for j,e in ipairs({-1,1}) do
    local dy=y+e*1.425
    show("block"..i..j,"chock390",D.at(c.x+s*.775,dy+e*.29,.008),D.q)
    local hook=D.at(c.x+s*.918,dy,.33-(2-level)*.14)
    span("belt"..i..j,"web390",p+D.u*.07,hook,D.u)
   end
  end
 end
end
local function state(ctx,truck,trailer,hit)
 local car=ctx.projectId and scenetree.findObjectById(ctx.projectId)
 if car and car:getJBeamFilename()~="barstow" then car=nil end
 local D=trailer and deckFrame(trailer)
 if rig.deck~=trailer or rig.car~=car then
  -- Never send commands to a stale object after a player reset.
  if rig.deck==trailer and rig.ramp then trailer:queueLuaCommand("electrics.values.ramp=0") end
  if rig.car==car and rig.pull then brake(car,true) end
  rig={deck=trailer,id=trailer and trailer:getID(),car=car,host=ctx.projectId,ties={}}
 end
 return {truck=truck,trailer=trailer,car=car,home=ctx.home,hit=hit,deck=D,load=D and carFrame(D,car),bed=truck and bed(truck)}
end
local current
function M.update(ctx,d,dt,truck,trailer,hit)
 current=state(ctx,truck,trailer,hit)
 tickDeck(current,dt)
 cargo(current,d)
 paint(current)
 for k,v in pairs(props) do if v.used then v.used=nil else erase(k) end end
end
function M.busy() return rig.line or rig.ramp or rig.anchor or current and current.load and current.load.seated end
function M.clear()
 if rig.deck and scenetree and scenetree.findObjectById(rig.id)==rig.deck then
  if rig.ramp then rig.deck:queueLuaCommand("electrics.values.ramp=0") end
 end
 if rig.pull and rig.car and scenetree and scenetree.findObjectById(rig.host)==rig.car then brake(rig.car,true) end
 for k in pairs(props) do erase(k) end
 rig={};current=nil
end
function M.targets() return current,rig end
local function target(S,d)
 local a=current
 if not a or not d or not core_camera or not gameplay_walk or not gameplay_walk.isWalking() then return end
 if S and (S.tools or S.computer or S.supplies or S.measure or S.carry or S.hand or S.diagnosis or S.fluids1000 and S.fluids1000.held or S.under and S.under.hand or S.coach and S.coach.held) then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local key,score,item,title,help
 local function test(k,p,rad,label,tip,entry)
  local v=p-eye
  local z=v:dot(f)
  if z<0 or z>2.85 then return end
  local dist=(v-f*z):length()/rad
  if dist>1 or score and score<=dist then return end
  key,item,title,help,score=k,entry,label,tip,dist
 end
 if a.bed then
  if S and S.grip10 then
   local o=d.bay1000 and d.bay1000.items[S.grip10]
   if o and o.wheel2302 then
    test("load",a.bed.c,.9,"Pickup bed","E   Load "..(o.label or "wheel"),o)
   end
  else
   for _,e in ipairs(a.slots or {}) do
    test("cargo",e.p,.29,e.item.label or "Truck cargo",(e.lot or e.item.box170) and "E   Unload at home" or "E   Lift wheel at home",e)
   end
  end
 end
 local D,c=a.deck,a.load
 if D and not (S and S.grip10) then
  local tilted=D.slope>.035
  local lever=rig.ramp and "E   Stop bed" or rig.anchor and (tilted and "Scroll down   Continue lowering before towing" or "Level   /   Both sides tight") or "Scroll up   Raise nose    /    Down   Level"
  test("tilt",D.valve,.28,"Hydraulic lever",lever)
  local msg=rig.line and (rig.pull and "E   Stop winch" or "Scroll   Reel in or pay out    /    E   Unhook")
    or "E   Hook cable to aligned project car"
  if rig.anchor then msg=tilted and "Bed raised. Lower at the left lever" or "Ready   /   Release both ratchets to unload" end
  if rig.line and c and c.seated and not rig.pull then msg="Set chocks at each side ratchet" end
  if rig.stall and rig.line then msg="Stalled. Check ramp and clearance. Scroll to retry" end
  test("drum",D.drum,.34,"Trailer winch",msg)
  for i,pt in ipairs(a.anchors or {}) do
   local n=rig.ties[i] or 0
   test("tie",pt,.29,(i==1 and "Left" or "Right").." tie-downs",n==0 and "Scroll up   Set chocks" or n==1 and "Scroll up   Tension    /    Down   Remove blocks" or "Secured    /    Scroll down   Release",i)
  end
 end
 return key,item,title,help
end
function M.hint(S,d)
 local k,_,title,help=target(S,d)
 if k then return title,help end
end
local function service(a,k,i,delta)
 local v,D,c=a.trailer,a.deck,a.load
 if v:getVelocity():length()>.55 then return "Stop the trailer" end
 if k=="tie" then
  if rig.pull or rig.ramp then return "Stop the drum and deck first" end
  local n=clamp((rig.ties[i] or 0)+delta,0,2)
  rig.ties[i]=n
  if rig.ties[1]==2 and rig.ties[2]==2 then
   rig.anchor={x=c.x,y=c.y}
   brake(a.car,true)
   rig.line=nil
   return D.slope>.035 and "Tied down. Level bed at the hydraulic lever" or "Both sides tight. Cable stowed"
  end
  rig.anchor=nil
  return n==2 and "Check opposite ratchet" or n==1 and "Chocks set" or "Blocks removed"
 end
 if rig.pull or rig.ramp then
  if delta==0 then halt();return "Stopped" end
  -- Ignore multiple notches from one flick. Reversing stops the drum.
  if rig.pull and rig.pull*delta<0 or rig.ramp and rig.ramp*delta<0 then halt();return "Stopped" end
  return
 end
 if (rig.ties[1] and rig.ties[1]>0 or rig.ties[2] and rig.ties[2]>0) and not (rig.anchor and k=="tilt" and delta<0) then
  return "Release both tie-downs and blocks"
 end
 if k=="drum" and delta==0 and rig.line then rig.line=nil;return "Cable stowed" end
 if not a.hit then return "Couple the pickup with L first" end
 if k=="tilt" then
  if delta==0 then return "Scroll the hydraulic lever" end
  rig.timer,rig.lastAngle,rig.rest=28,D.slope,0
  rig.ramp=delta>0 and 1 or -1
  v:queueLuaCommand("electrics.values.ramp="..rig.ramp)
  return "Hydraulics running. E to stop"
 end
 if not c or c.y<2.6 or c.y>15 or abs(c.x)>2 or c.h< -1.2 or c.h>4 then return "Back the trailer in front of the project car" end
 if not c.aligned then return "Line up with the bed. Check the tracks from behind" end
 if a.car:isPlayerControlled() then return "Step out of the project car" end
 if not rig.line then
  if delta~=0 then return "Attach cable first" end
  if a.car:getVelocity():length()>.3 then return "Stop the project car" end
  brake(a.car,true)
  rig.stall=nil;rig.line=true
  return "Cable attached. Raise the nose at the side lever"
 end
 if D.slope<.085 then return "Tilt the deck until the ramp meets the road" end
 if delta>0 and c.y<=2.95 or delta<0 and c.y>=9.88 then return "At travel limit" end
 rig.lastY,rig.idle,rig.stall=c.y,0,nil
 rig.pull=delta>0 and 1 or -1
 a.car:queueLuaCommand("electrics.setIgnitionLevel(0);input.event('parkingbrake',0,1);input.event('brake',0,1);if controller.mainController and controller.mainController.shiftToGearIndex then controller.mainController.shiftToGearIndex(0) end")
 return rig.pull>0 and "Winching. E to stop" or "Paying out. E to stop"
end
local function hauling(a,S,d,k,i,save)
 if a.truck:getVelocity():length()>.28 then return "Stop the pickup first" end
 if k=="load" then
  local ok,msg=M.space(d,core_camera.getPosition(),a.truck)
  if not ok then return msg end
 elseif not a.home or (a.home-a.bed.c):length()>30 then return "Bring the pickup back to the garage" end
 if k=="cargo" and not i.item.box170 then
  if not S or not S.centre or S.truck700 or S.primary1000 then return "Open the workshop with your project car at home" end
  if S.grip10 or S.hand or S.carry then return "Free your hands first" end
 end
 -- One transaction for inventory, bed and the saved checkpoint.
 local before=deepcopy(d)
 local held=S and S.grip10
 local worked,ok,msg=pcall(function()
  local result,why=true,nil
  if k=="load" then
   i.haul390=true
   i.x,i.y,i.z=60+#list(d),60,0
   i.sleep=true;i.vx,i.vy,i.vz=0,0,0
   S.grip10=nil;S.grip805=nil;S.dirtyBench1000=true
   why="Wheel loaded"
  elseif i.item.box170 then
   result,why=shadetree_delivery170.unload510(S,d,i.id)
  elseif i.lot then
   result,why=shadetree_salvage700.unload400(d,i.lot,S)
   if result and shadetree_parts120 and not shadetree_parts120.reconcile(d,S) then return false,"Make room at the shop first" end
  else
   local all=d.bay1000.items
   local o=all[i.id]
   if not o or not o.haul390 then return false,"Already unloaded" end
   all[i.id]=nil;o.haul390=nil;o.rx=nil;o.ry=nil
   result,why=shadetree_bay1000.carry340(S,nil,o,1)
  end
  if not result then return false,why end
  if not save() then return false,"Could not save. Load unchanged" end
  return true,why
 end)
 if not worked or not ok then
  for key in pairs(d) do d[key]=nil end
  for key,value in pairs(before) do d[key]=value end
  if S then S.grip10=held end
  return worked and msg or "Could not unload. Load unchanged"
 end
 cargo(a,d)
 return msg
end
function M.input(S,d,delta,save,note)
 local k,i=target(S,d)
 if not k then return false end
 local msg
 if k=="load" or k=="cargo" then
  if delta==0 then msg=hauling(current,S,d,k,i,save) end
 else
  msg=service(current,k,i,delta)
 end
 if msg and note then note(msg) end
 return true
end
return M
