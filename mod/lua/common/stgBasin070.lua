-- One shop basin. Floor coordinates live in the shop frame, independent of
-- engine rotation, stand selection, a raised car and the visit's camera.
local M={}
local up=vec3(0,0,1)
local floor=.006
local function shop(S)
 return (S.primary1000 or S.data).business
end
local function record(S,create)
 local b=shop(S)
 if type(b.basin070)~="table" and create then b.basin070={} end
 if type(b.basin070)=="table" then return b.basin070 end
end
local function num(v) return type(v)=="number" and math.abs(v)<100 end
local function valid(p) return type(p)=="table" and num(p.x) and num(p.y) end
local function world(S,p) return S.centre+S.rot*vec3(p.x,p.y,floor) end
-- Amounts are in full sumps or full radiators. One pad holds one of either.
-- Spill ids end in a single digit, so the wet limit stays below ten.
local wetLimit,markLimit,most=8,12,3
M.limit095=wetLimit
-- Swap these two names when the matte meshes in docs/Cleanup095.md exist.
local marks={oil="slick080PoolBlack",coolant="slick080Coolant"}
local function amount(v)
 if num(v.q095) and v.q095>0 then return math.min(most,v.q095) end
 local left=num(v.left080) and v.left080 or 1
 return left*left
end
local function size(q) return math.max(.08,math.min(1.7,math.sqrt(math.max(0,q)))) end
local function marked(v) return valid(v) and num(v.s) and num(v.r) and v.s>0 and v.r>0 end
local function list(t) return type(t)=="table" and t or {} end
local function nearest(t,p,reach)
 local best,at,near
 for i,v in ipairs(list(t)) do
  if valid(v) then
   local r,x=reach(v),(v.x-p.x)^2+(v.y-p.y)^2
   if r and x<r*r and (not near or x<near) then best,at,near=v,i,x end
  end
 end
 return best,at
end
local function wetReach(v) return math.max(.215,.2*size(amount(v))) end
local function markReach(v) return marked(v) and math.max(.2,.2*v.r) end
-- Coolant landing in oil turns the whole puddle milky.
local function blend(a,x,old,new)
 if type(a)~="table" then return x end
 local n=old+new
 if num(a.k) and num(x.k) then return {k=(a.k*old+x.k*new)/n} end
 local oil=x.k==nil and x or a
 for _,k in ipairs({"w","m","s","a"}) do if not num(oil[k]) then return x end end
 if a.k==nil and x.k==nil then
  local t={}
  for _,k in ipairs({"w","m","s","a"}) do t[k]=((num(a[k]) and a[k] or x[k])*old+x[k]*new)/n end
  return t
 end
 local water=(x.k and new or old)/n
 return {w=math.min(1,oil.w+(1-oil.w)*water),m=oil.m,s=oil.s,a=oil.a}
end
-- 1.8.3: puddles that run into each other are one puddle.
local function same(a,b)
 return type(a.sample)=="table" and type(b.sample)=="table" and (a.sample.k~=nil)==(b.sample.k~=nil)
end
local function touching(a,b)
 local r=.19*(size(amount(a))+size(amount(b)))
 return (a.x-b.x)^2+(a.y-b.y)^2<r*r
end
local function absorb(v,o)
 local a,b=amount(v),amount(o)
 if type(v.sample)=="table" and type(o.sample)=="table" then v.sample=blend(v.sample,o.sample,a,b) end
 v.q095,v.left080=math.min(most,a+b),nil
 v.wide095=math.max(num(v.wide095) and v.wide095 or 0,num(o.wide095) and o.wide095 or 0,size(v.q095))
 local s,t=tonumber(v.soak095) or 0,tonumber(o.soak095) or 0
 if s>0 or t>0 then v.soak095=math.max(s,t) end
end
-- v takes in every loose puddle it touches. One still being poured stays put.
local function gather(spills,v,any,busy)
 local i=1
 while i<=#spills do
  local o=spills[i]
  if o~=v and o~=busy and valid(o) and not num(o.pad) and (any or same(v,o)) and touching(v,o) then
   absorb(v,o);table.remove(spills,i);i=1
  else i=i+1 end
 end
end
-- Fluid wiped up promptly leaves bare concrete. Fluid left to soak marks it.
local function mark(st,v,least)
 local oil=type(v.sample)~="table" or v.sample.k==nil
 local soak=type(v.soak095)=="number" and v.soak095 or 0
 local s=math.max(least or 0,math.min(oil and 1 or .6,oil and (soak-30)/240 or (soak-60)/480))
 if s<.1 then return end
 local r,kind=num(v.wide095) and v.wide095 or 1,oil and "oil" or "coolant"
 st.stains=list(st.stains)
 local old=nearest(st.stains,v,function(o) return marked(o) and o.kind==kind and .2 end)
 if old then old.s,old.r=math.max(old.s,s),math.max(old.r,r);return true end
 if #st.stains>=markLimit then
  local faint,slot=nil,1
  for i,o in ipairs(st.stains) do
   local n=marked(o) and o.s or 0
   if not faint or n<faint then faint,slot=n,i end
  end
  table.remove(st.stains,slot)
 end
 st.stains[#st.stains+1]={x=v.x,y=v.y,kind=kind,s=s,r=r}
 return true
end
local function pour(S)
 local m=type(S.maintenance)=="table" and S.maintenance or S.fluids1000
 local drip=m and m.drip057
 return drip and drip.miss and drip or nil
end
-- The basin and floor stay put while another job has the player's hands.
function M.shown095(S)
 return S.loft130 and S.centre and S.rot and S.data and shop(S)~=nil
end
function M.active(S)
 -- Rolling suspends the full bay picker, but the same physical basin
 -- must still catch (or miss) fluid from the two low outlets.
 local rolling=S.under and S.posture155 and S.posture155.roll and S.rear1000
 return S.loft130 and (S.ready1000 or rolling) and S.centre and S.rot and S.maintenanceTargets and S.maintenanceTargets.drain
  and shadetree_dipstick130 and shop(S)~=nil
end
local function aim(S,eye,f)
 if not eye or not f or f.z>=-.02 then return end
 local d=(eye.z-S.centre.z-floor)/-f.z
 if d<.15 or d>3 or castRayStatic and (castRayStatic(eye,f,d) or d)<d-.08 then return end
 local point=eye+f*d
 local p=S.rot:inversed()*(point-S.centre)
 if not valid({x=p.x,y=p.y}) then return end
 return point,p
end
local function under(base,tip)
 if not base or not tip or base.z+.077>tip.z then return false end
 local x,y=base.x-tip.x,base.y-tip.y
 return x*x+y*y<=.184*.184
end
function M.catches(S,k,tip)
 local t=S.maintenanceTargets
 return under(S.basinBase070,tip or t and t[k])
end
function M.pose(S,m,home)
 S.basinBase070,S.basinRot070=nil,nil
 if not M.active(S) and (m and m.pan or not M.shown095(S)) then return home,S.rot end
 local st=record(S)
 local p=st and st.pose
 -- The open loft has no cart shelf. Keep the rim within reach just
 -- beside the two jugs under the left bench, handle toward the aisle.
 local placed=valid(p) and num(p.a)
 local base=placed and world(S,p) or world(S,{x=-4.02,y=1.29})
 local a=placed and p.a or math.pi/2
 if m and m.held=="basin" then
  a=m.turn350 or a
  if core_camera then
   local eye,f=core_camera.getPosition(),core_camera.getForward()
   base=aim(S,eye,f) or eye+f*.54-up*.22
   -- Lying on the creeper the eye is lower than the reach of an arm.
   if base.z<S.centre.z+floor then base=vec3(base.x,base.y,S.centre.z+floor) end
  end
 end
 S.basinBase070,S.basinRot070=base,S.rot*quatFromEuler(0,0,a)
 return base,S.basinRot070
end
function M.pickup(S,m)
 local st=record(S)
 local p=st and st.pose
 m.pan=nil
 m.held,m.turn350="basin",valid(p) and num(p.a) and p.a or math.pi/2
 return true,"Aim at the floor beneath the drain   /   E   Set down"
end
function M.place(S,m,eye,f,commit)
 local base,p=aim(S,eye,f)
 if not base then return false,"Aim at the floor within reach   /   G   Put back" end
 -- A low basin can slide under the stand or the car. A loose wheel
 -- or tool at floor level still occupies the same physical space.
 local items=S.data.bay1000 and S.data.bay1000.items
 if items and shadetree_loose1000 and shadetree_loose1000.probe then
  local body={w=.418,l=.418,h=.077,yaw=0,x=p.x,y=p.y,z=0,sleep=true}
  local ok,_,px,py,z=shadetree_loose1000.probe(items,{},body,p.x,p.y,0,0,{stack=false})
  if not ok or z>.01 or math.abs(px-p.x)>.03 or math.abs(py-p.y)>.03 then
   return false,"Move clear of the loose parts   /   G   Put back"
  end
 end
 local t=S.maintenanceTargets or {}
 local label=under(base,t.drain) and "Below sump" or under(base,t.petcock) and "Below coolant drain" or "On floor"
 if not commit then return true,label.."   /   E   Set down   /   Scroll   Turn   /   G   Put back" end
 record(S,true).pose={x=p.x,y=p.y,a=m.turn350 or 0}
 S.basinBase070=base
 m.held,m.turn350=nil,nil
 S.hand095=nil
 return true,"Catch basin   /   "..label
end
function M.label(S,k)
 if k=="pan" then return "E   Pick up catch basin" end
 if k=="pads080" then
  local b=record(S)
  return b and #list(b.stains)>0 and "E   Take a spill pad   /   Scroll scrubs dried stains" or "E   Take a spill pad   /   Wipe leaks or mop spills"
 end
 if k and k:match("^spill070[1-8]$") then
  local b=record(S)
  local v=b and list(b.spills)[tonumber(k:sub(-1))]
  local wet=v and num(v.pad) and v.pad
  local drip=pour(S)
  if wet and S.wet170 and S.wet170[v] then return "Slide the drain pan underneath" end
  if wet and wet>=.9 and drip and drip.stain==v then
   return "Still draining onto pad   /   E   Lift early"
  end
  if wet then return wet>=1 and "E   Lift soaked pad" or "Wicking up fluid   /   E   Lift early" end
  return "Spill pads are beside the oil jugs"
 end
 if k~="drain" and k~="petcock" then return end
 local oil=k=="drain"
 local b=S.data.bottom
 local plug=oil and shadetree_maintenance and shadetree_maintenance.oil090
 if plug and plug.live(S.data) then return plug.plugPrompt(S.data,M.catches(S,k) and "   /   Basin below" or "   /   Will spill on floor") end
 if oil and b.drainOpen then return "E   Fit sump plug" end
 if not oil and b.petcockOpen then return "E   Close coolant drain" end
 if (oil and b.oil or b.coolant)<=0 then return end
 return (oil and "E   Drain oil" or "E   Drain coolant")..(M.catches(S,k) and "   /   Basin below" or "   /   Will spill on floor")
end

-- The sample is the same one seen on the dipstick or in the basin. A miss
-- leaves any previous contents untouched, including the filter for inspection.
function M.drain(S,kind,fluid)
 local k=kind=="oil" and "drain" or "petcock"
 if not M.active(S) or M.catches(S,k) then return fluid.drain(S.data,kind) end
 local tip=S.maintenanceTargets[k]
 local st=fluid.sync(S.data)
 if not st or not tip then return end
 local pool=st.pool
 local add=kind=="oil" and (st.q+(st.wet118 or 0))/5 or st.c/100
 st.pool=nil
 local x=fluid.drain(S.data,kind)
 st.pool=pool
 if not x then return end
 return M.spill170(S,tip,x,add)
end
-- An impact leak has already left the reservoir. Deposit the measured
-- amount, without calling drain a second time or emptying the engine.
function M.spill170(S,tip,x,add)
 if not tip or not x or add<=0 or not M.shown095(S) or S.road170 then return end
 local state=record(S,true)
 local spills=list(state.spills)
 state.spills=spills
 for i=#spills,1,-1 do if not valid(spills[i]) then table.remove(spills,i) end end
 local p=S.rot:inversed()*(tip-S.centre)
 local v,i=nearest(spills,p,function(o)
  local r=math.max(.2,.17*size(amount(o)))
  return same(o,{sample=x}) and math.max(r,.19*(size(amount(o))+size(add))) or r
 end)
 if v then
  -- The same puddle grows. A pad already down has fresh fluid to soak up.
  local old=amount(v)
  v.sample=blend(v.sample,x,old,add)
  v.q095,v.left080=math.min(most,old+add),nil
  v.wide095=math.max(num(v.wide095) and v.wide095 or 0,size(v.q095))
  if v.pad then v.pad=0 end
  return x,true,i,old
 end
 if #spills>=wetLimit then
  -- Keep active pads. The oldest uncovered puddle dries into the concrete.
  local slot=1
  for n,o in ipairs(spills) do if not o.pad then slot=n;break end end
  mark(state,table.remove(spills,slot),.4)
  S.notice170="The oldest spill dried into the floor"
 end
 spills[#spills+1]={x=p.x,y=p.y,sample=x,q095=add,wide095=size(add)}
 return x,true,#spills,0
end
-- The pad stores its own saturation on the stain, so returning mid-cleanup
-- resumes wicking. A premature lift leaves a smaller stain.
local function spill(S,k)
 local i=tonumber(k:match("^spill070([1-8])$"))
 local st=i and record(S)
 return st and type(st.spills)=="table" and st.spills[i],i,st
end
function M.clean(S,k,m)
 if m.held then return false,"Set down what you are holding first" end
 if k=="pads080" then m.held,m.scrub095="pad080",nil;return true,"E   Wipe a wet spot or cover a spill" end
 local v,i,st=spill(S,k)
 if not valid(v) then return false,"Floor is clean" end
 if not num(v.pad) then return false,"Take a pad beside the oil jugs" end
 if m.drip057 and m.drip057.miss and v==m.drip057.stain and v.pad>=1 then return false,"Still draining" end
 local q=amount(v)
 if v.pad>=1 then
  table.remove(st.spills,i)
  return true,mark(st,v) and "Pad discarded   /   It soaked in and left a stain" or "Soaked pad discarded"
 end
 v.q095=math.max(.0001,q*(1-v.pad*.84)^2)
 v.left080,v.pad=nil,nil
 m.held="pad080"
 return true,"Still wet   /   Lay the pad back down"
end
-- Only open puddles soak in. The clock runs during shop visits, not real time.
function M.wick(S,dt)
 if S.wet170 then
  for v,t in pairs(S.wet170) do S.wet170[v]=t>dt and t-dt or nil end
 end
 local b=S.data.business and record(S)
 if b and type(b.spills)=="table" then
  local drip=pour(S)
  local busy=drip and drip.stain
  -- Puddles stacked by an older version join up as well.
  for i=#b.spills,1,-1 do
   local v=b.spills[i]
   if v and valid(v) and not num(v.pad) then gather(b.spills,v,false,busy) end
  end
  for _,v in ipairs(b.spills) do
   if valid(v) then
    if not num(v.pad) then v.soak095=math.min(600,(type(v.soak095)=="number" and v.soak095 or 0)+dt)
    elseif v.pad<1 then
     v.pad=math.min(drip and drip.stain==v and .9 or 1,v.pad+dt/1.65)
    end
   end
  end
 end
end
-- One wheel notch is one pass of the pad. Wet fluid has to come up first.
function M.scrub(S,m,eye,f,delta)
 local base,p=aim(S,eye,f)
 local st=base and record(S)
 if not st then return false,"Aim at a stain" end
 if nearest(st.spills,p,wetReach) then return false,"Soak up the wet spill first" end
 local v,i=nearest(st.stains,p,markReach)
 if not v then return false,"Aim at a stain" end
 if not delta or delta==0 then return true,"Scroll   Scrub stain   /   G   Return pad" end
 v.s=math.min(1,v.s)-.12*math.min(1,math.abs(delta))
 m.scrub095=true
 if v.s>.04 then return true,string.format("Scrubbing   /   %.0f%% left",v.s*100) end
 table.remove(st.stains,i)
 return true,"Floor clean"
end
function M.cover(S,m,eye,f,commit)
 local base,p=aim(S,eye,f)
 local b=base and record(S)
 if b then
  local v=nearest(b.spills,p,function(o) return not o.pad and wetReach(o) end)
  if v then
   if commit then
    local drip=pour(S)
    gather(b.spills,v,true,drip and drip.stain)
    v.pad=0;m.held=nil
   end
   return true,commit and "Let the pad soak through" or "E   Lay pad over spill"
  end
  local ok,msg=M.scrub(S,m,eye,f)
  if ok then return not commit,msg end
 end
 return false,"Aim at a wet spot or spill   /   G   Return pad"
end
function M.scale(S,key,x,y,z)
 if not scenetree or not scenetree.findObjectById then return end
 local id=S.objects["maintenance_"..key]
 if type(id)~="number" then return end
 local obj=scenetree.findObjectById(id)
 if obj then obj:setScale(vec3(x,y,z)) end
end
function M.spills(S,e,place,fluid,m)
 local st=record(S)
 local pad=world(S,{x=-3.99,y=.87})
 place("pads080",pad,S.rot,"pads080")
 e.pads080=pad+up*.05
 if m and m.held=="pad080" and core_camera then
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local pt=aim(S,eye,f)
  place("dry080",pt and pt+up*.025 or eye+f*.56-up*.19,S.rot,"pad080Dry")
 end
 if not st then return end
 for i=1,markLimit do
  local v=list(st.stains)[i]
  if marked(v) then
   local kind=v.kind=="coolant" and "coolant" or "oil"
   local key="stain095"..i..kind
   local s=math.min(1.7,v.r)*(.4+.6*math.min(1,v.s))
   place(key,world(S,v),S.rot,marks[kind])
   -- Flatter than a wet puddle, so fresh fluid always reads on top.
   M.scale(S,key,s,s,.25)
  end
 end
 if type(st.spills)~="table" then return end
 for i=1,wetLimit do
  local v=st.spills[i]
  if valid(v) and type(v.sample)=="table" then
   local id="spill070"..i
   local point=world(S,v)
   local wet=num(v.pad) and v.pad or 0
   local x=v.sample
   local q=amount(v)
   local drip=m and m.drip057
   if drip and drip.miss and drip.stain==v then
    -- Only the newly poured share spreads out.
    local before=math.min(q,drip.before095 or 0)
    q=before+(q-before)*math.min(1,.21+math.sqrt(math.max(0,4.5-drip.left))*.5)^2
   end
   local s=size(q*(1-wet*.92)^2)
   local function put(model,mesh)
    local key=id..model
    place(key,mesh and point or point-up*.075,S.rot,mesh or model)
    M.scale(S,key,s,s,1)
   end
   if num(x.k) then
    put("fluid057Coolant","slick080Coolant")
    if x.k>=fluid.SHEEN then put("fluid057Sheen") end
   elseif num(x.w) and num(x.a) and num(x.s) and num(x.m) then
    put("fluid057Pool"..fluid.shade(x),"slick080Pool"..fluid.shade(x))
    local g=fluid.glint(x.m,.35)
    if g then put("fluid057Glint"..g) end
   end
   e[id]=point
   if v.pad then
    place(id.."dry",point+up*.005,S.rot,"pad080Dry")
    local key=id..(x.k and "Wet" or "Oil")
    place(key,point+up*.011,S.rot,x.k and "pad080Wet" or "pad080Oil")
    M.scale(S,key,.08+.9*wet,.08+.9*wet,1)
   end
  end
 end
end
return M
