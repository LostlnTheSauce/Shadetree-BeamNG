-- Additional hardware on the native Barstow arm and steering meshes.
-- The arm, shaft and lever stay single inventory items. Progress lives on
-- the piece being serviced and survives setting it down and saving.
local M={}
local kits={
 {name="Wheel bearing and seal",slot501="hub",mesh="r80bearing",price=24,spec="One hub or axle shaft",tip="Carry the hub to the shop press by the wall, past the parts desk. Use this kit on the loaded press before seating the bearing."},
 {name="Control arm bushings and ball joint",slot501="lower",mesh="r80pivots",price=38,spec="One upper or lower arm",tip="Take the worn arm to the shop press by the wall, past the parts desk. Fit both bushings and the ball joint with this kit."}
}
M.kits=kits
local dress={r50_lowerL='r80lowerL',r50_lowerR='r80lowerR',r50_upperL='r80upperL',r50_upperR='r80upperR',
 r50_tieL='r80tieL',r50_tieR='r80tieR',r50_springL='r80spring',r50_springR='r80spring'}
-- Shock sleeves share the native tube origin in the bay, on the floor
-- and in hand. The paint stripe count identifies the fitted grade.
local tubes={r50_shockL="FL",r50_shockR="FR",r50_rearShockL="RL",r50_rearShockR="RR"}
function M.detail(model,grade)
 local tube=tubes[model]
 if tube then return "gear1500"..tube..(grade or 1) end
 return dress[model]
end
function M.register(bounds)
 if not bounds then return end
 bounds.r80bearing=bounds.r80bearing or {x=0,y=0,z=0,w=.058,l=.058,h=.023}
 bounds.r80pivots=bounds.r80pivots or {x=-.001,y=-.002,z=0,w=.098,l=.096,h=.058}
 for _,model in pairs(dress) do bounds[model]=bounds[model] or bounds.r80pivots end
end
function M.order(d,index,bill)
 local a=kits[index]
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<a.price then return false,"Not enough cash" end
 local o=shadetree_bay1000.item120(a.mesh,a.name)
 o.corner080=index
 o.invoice090=b.economy and a.price or nil
 local invoice=shadetree_delivery170.ship(d,o)
 if not invoice then return false,"Order unavailable" end
 bill(b,a.name,a.price)
 return true,"ST-"..invoice.id.."   /   Collect or wait for delivery"
end
-- A tagged original can be serviced here without granting a project slot.
local function customerHub(v)
 local p=v and v.part090
 return p and (p.owner or p.takeoff142) and p.kind=="hub" and (p.corner==1 or p.corner==2)
end
local function typeOf(v)
 if customerHub(v) then return 1 end
 local slot=v and v.run500
 if type(slot)~="string" then return end
 if slot:match("^hub[12]$") or slot:match("^rearHub[34]$") then return 1 end
 if slot:match("^lower[12]$") or slot:match("^upper[12]$") then return 2 end
end
-- The press stands with its back to the wall and faces the bench.
local PX,PY=6.67,-1.95
M.x,M.y=PX,PY
function M.turn(S)
 return quatFromDir(S.rot*vec3(1,0,0),vec3(0,0,1))
end
local function find(S)
 if not S.data.bay1000 then return end
 for id,o in pairs(S.data.bay1000.items) do
  if o.press080 and S.grip10~=id and typeOf(o) and not o.haul390 then
   -- Older saves left the part where the press used to stand.
   if o.x~=PX or o.y~=PY then o.x,o.y,o.rx,o.ry=PX,PY,PX,PY end
   return o,id
  end
 end
end
local function press(S)
 return S.centre+S.rot*vec3(PX,PY,0)
end
M.place=press
local function at(S)
 return press(S)+S.rot*vec3(0,0,.954)
end
local function mark(S)
 S.dirtyBench1000=true;S.wake10=true
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("metal") end
end
local targets={"Front bushing","Rear bushing","Ball joint"}
local function task(v)
 local kind=typeOf(v)
 local j=v.pressTravel080 or 0
 local done=j==(kind==1 and 2 or 6)
 local caption=kind==1 and "Bearing" or targets[math.floor(j/2)+1]
 if done then return "E   Take assembly off press" end
 if customerHub(v) and not v.service080 then return "Bring a bearing and seal kit   /   E   Lift hub off" end
 if kind==2 and not v.service080 then return "Bring a control arm bushing kit to the ram   /   E   Lift arm off" end
 return caption.."   /   "..(j%2==0 and "Scroll up to line up die" or "Scroll up to seat   /   Down to retract")
end
local function journal(r,v)
 return v.run500..":"..v.drive240:sub(-1)
end
local function load(S,r,v)
 local kind=typeOf(v)
 local customer=customerHub(v)
 local key=not customer and journal(r,v)
 if not customer and (r.parts[v.run500]~=0 or r.fresh[key]) then return false,"Remove the fitted assembly first" end
 local step=v.pressTravel080 or 0
 if kind==1 and step==0 and (customer and v.part090.pressed and v.part090.wear<65 or not customer and r.pressed[tonumber(v.run500:sub(-1))]) then return false,"Bearing already seated" end
 local wear=v.part090 and v.part090.wear or r.wear[key] or 0
 if kind==2 and not v.service080 and wear==0 then return false,"No play in this arm" end
 v.press080=true
 v.sleep,v.vx,v.vy,v.vz=true,0,0,0
 v.x,v.y,v.z,v.yaw=PX,PY,.885,0
 v.rx,v.ry,v.rz=v.x,v.y,v.z
 S.grip10=nil
 mark(S)
 if kind==1 and not customer and wear>0 and not v.service080 then return true,"Use old bearing or bring a new wheel bearing here" end
 return true,task(v)
end
local function apply(S,v,kit)
 local kind=typeOf(v)
 if not kind or not kit or kit.corner080~=kind or kit.model~=kits[kind].mesh then return false,"Need "..kits[kind].name end
 if v.service080 then return false,"Kit already set up" end
 if (v.pressTravel080 or 0)>0 then return false,"Back off the ram first" end
 if v.part090 and v.part090.hurt180 then return false,"It will not sit square under the ram" end
 v.service080=true
 if customerHub(v) then v.invoice090=kit.invoice090 end
 S.data.bay1000.items[S.grip10]=nil;S.grip10=nil
 mark(S)
 return true,task(v)
end
function M.label(S)
 local v=find(S)
 if v then return task(v) end
 local r=S.data.vehicle600 and S.data.vehicle600.running
 if r and M.unboxed then
  local _,slot,corner=M.unboxed(S.data,r)
  if slot then return "E   Set down "..corner.." hub from stock under ram" end
 end
 return "Bring a loose hub, axle shaft or control arm to the ram"
end
function M.use(S,r,delta)
 local v,id=find(S)
 if not v then
  if delta==0 and not S.grip10 and M.stage then
   local stock=M.stage(S,r)
   if stock then return load(S,r,stock) end
  end
  return false,M.label(S)
 end
 if S.grip10 then return false,"Free your hands" end
 local kind=typeOf(v)
 local j=v.pressTravel080 or 0
 local last=kind==1 and 2 or 6
 if delta==0 then
  if j%2==1 then return false,"Release the die   /   Scroll down" end
  v.press080=nil
  if j==last then v.pressTravel080=nil end
  S.grip10=id;mark(S)
  return true,v.label
 end
 if j==last or (kind==2 or customerHub(v)) and not v.service080 then return false,task(v) end
 if delta<0 and j%2==0 then return false,"Die released" end
 j=j+(delta<0 and -1 or 1)
 v.pressTravel080=j>0 and j or nil
 if j==last then
  if v.service080 then
   if not customerHub(v) then r.wear[journal(r,v)]=0 end
   if v.part090 then v.part090.wear=0 end
  end
  if v.part090 then
   local p=v.part090
   p.invoice090,p.refund,p.pressed=p.invoice090 or p.refund,nil,true
  end
  if customerHub(v) then v.part090.invoice090=v.invoice090;v.invoice090=nil end
  v.service080=nil
  if kind==1 and not customerHub(v) then r.pressed[tonumber(v.run500:sub(-1))]=true end
 end
 mark(S)
 return true,task(v)
end
function M.bay(S,eye,f,v,cmd,delta)
 if not (S.rot and S.centre and S.data.vehicle600 and S.data.vehicle600.running) then return end
 if v and not (v.corner080 or typeOf(v)) then return end
 if cmd and cmd~="use" and cmd~="scroll" and cmd~="wheelFallback" then return end
 if (eye-at(S)):length()>2.75 then return end
 if not shadetree_service.aim(S,eye,f,{die=at(S)},.184) then return end
 local r=S.data.vehicle600.running
 if not v then
  if not cmd then return "Shop press",M.label(S) end
  return M.use(S,r,delta)
 end
 if cmd and (cmd~="use" or delta~=0) then return end
 local current=find(S)
 if not cmd then
  return "Shop press",not current and (typeOf(v) and "E   Set down under ram" or "Bring the loose assembly first")
   or (v.corner080 and "E   Fit service kit to press" or "Press occupied")
 end
 if not current and typeOf(v) then return load(S,r,v) end
 if current and v.corner080 then return apply(S,current,v) end
 return false,current and "Press occupied" or "Place the old assembly under the ram first"
end
local function die(kind,v,j)
 local rear=v.run500 and v.run500:match("^rearHub")
 local support=kind==1 and (rear and .889 or .897) or .905
 return j%2==1 and support+.039 or 1.012,support
end
-- How far the jack and ram are down.
function M.travel(S)
 local v=find(S)
 return v and 1.012-(die(typeOf(v),v,v.pressTravel080 or 0)) or 0
end
-- Align the actual working end below the die. The angular symmetry of
-- the hub allows the longer rear axle to hang through the press opening.
function M.pose(S,id,v,p,q,show)
 if not v.press080 or S.grip10==id then return p,q end
 local kind=typeOf(v)
 local base=press(S)
 local j=v.pressTravel080 or 0
 local part=math.min(3,math.floor(j/2)+1)
 local axis=kind==1 and quatFromEuler(0,math.pi/2,0) or part<3 and quatFromEuler(-math.pi/2,0,0) or quatFromEuler(0,0,0)
 local turn=M.turn(S)
 q=axis*turn
 local pivot=vec3(0,0,0)
 if kind==2 then
  local side=v.run500:sub(-1)=="1" and -1 or 1
  local lower=v.run500:match("^lower")
  if v.model:match("^r50_") then
   if lower then pivot=part==1 and vec3(-.115*side,.228,.021) or part==2 and vec3(-.217*side,-.151,.011) or vec3(.211*side,-.100,-.045)
   else pivot=part==1 and vec3(-.126*side,.062,0) or part==2 and vec3(-.126*side,-.131,0) or vec3(.121*side,-.032,-.009) end
  elseif part<3 then pivot=vec3(lower and -.268 or -.232,(part==1 and 1 or -1)*(lower and .151 or .117),.02) end
 end
 local level,support=die(kind,v,j)
 show("r80die"..id,"r80die",base+vec3(0,0,level),turn)
 if v.service080 then
  local m=kits[kind].mesh
  show("service080"..id..m,m,base+turn*vec3(kind==1 and .15 or .143,0,.881),turn)
 end
 return base+S.rot*vec3(0,0,support)-q*pivot,q
end
function M.valid(d)
 if d.bay1000 and (type(d.bay1000)~="table" or d.bay1000.items and type(d.bay1000.items)~="table") then return false end
 local loaded=false
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if type(v)~="table" then return false end
  if v.joints080 then
   if type(v.joints080)~="table" or type(v.drive240)~="string" or not v.drive240:match("^shaft[123]$") then return false end
   local clamped=false
   for k,n in pairs(v.joints080) do
    if (k~="front" and k~="rear") or type(n)~="number" or n%1~=0 or n<1 or n>6 then return false end
    if n<6 then
     if clamped then return false end
     clamped=true
    end
   end
  end
  if v.corner080 and (not kits[v.corner080] or kits[v.corner080].mesh~=v.model) then return false end
  if v.invoice090~=nil then
   local cost=v.invoice090
   if type(cost)~="number" or cost<1 or cost>10000 or cost%1~=0 then return false end
   if not v.corner080 and not (customerHub(v) and v.service080) then return false end
  end
  if v.service080~=nil and v.service080~=true then return false end
  if v.press080 or v.pressTravel080 or v.service080 then
   local kind=typeOf(v)
   if not kind or not customerHub(v) and v.drive240~="run_"..v.run500:sub(1,-2).."1" then return false end
   if v.press080 then
    if loaded or v.press080~=true then return false end
    loaded=true
   end
   local step=v.pressTravel080 or 0
   if type(step)~="number" or step%1~=0 or step<0 or step>(kind==1 and 2 or 6) then return false end
   if kind==2 and step>0 and step<6 and not v.service080 then return false end
  end
 end
 return true
end
return M
