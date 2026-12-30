-- Inventory stays authoritative. A carried item reserves one matching unit
-- in this session only. Closing the bay always puts it back on the shelf.
local M={}
local wear510=extensions and require("stgWear510")
local top513=wear510 and require("stgTop513")
local bottom513=wear510 and require("stgBottom513")
local up=vec3(0,0,1)
local anchor=vec3(-2.35,-1.72,.929)
local kinds={"Camshaft","Cylinder head","Crankshaft","Piston and rod"}
local shifts={.033,.058,.104,.124} -- height of rubber mat plus model origin
local function centre(S) return S.centre+S.rot*(S.loft130 and vec3(-3.35,-1.94,.929) or anchor) end
local function at(S,i) return centre(S)+S.rot*vec3((i-2.5)*.32,0,shifts[i]) end
local function same(a,b)
 return a and b and a.kind==b.kind and a.id==b.id and a.rod==b.rod
end
local function describe(S,i,id,rod)
 if i<3 and shadetree_engineering and shadetree_engineering.nextLabel then
   local slot=S.carry and S.carry.refit and S.data.top.stock[id] or 1
   local name=shadetree_engineering.nextLabel(S.data.top,id,slot)
   if name then return name end
 end
 if i<3 then return shadetree_shop.name(id) end
 local list=shadetree_bottom.products
 return list[id][1]..(rod and (" + "..list[rod][1]) or "")
end
local function options(S,i)
 local d=S.data
 local t,b=d.top,d.bottom
 local items={}
 if d.business and d.business.careerSlot==10 and d.service.stage=="stand" and (i==2 or i==4) then return items,1 end
 local function add(id,n,rod)
   local c=d.cargo700
   if c and c.on then
    local kind=({"cam","head","crank","piston"})[i]
    for _,v in ipairs(c.items) do
     if v.k==kind and v.sku==id and (not rod or v.rod==rod) then n=n-1 end
    end
   end
   if n<1 then return end
   if i<3 and shadetree_motor700 and shadetree_engineering and n>1 then
    local groups,present,keys={},{},{}
    for _,u in ipairs(t.orders or {}) do
     if u.at=="rack" and u.sku==id and u.slot and u.slot<=n then
      local name=shadetree_engineering.cardLabel(u.blueprint)
      if not groups[name] then groups[name]={};keys[#keys+1]=name end
      local list=groups[name]
      list[#list+1]=u.slot
      present[u.slot]=true
     end
    end
    if #keys>0 then
     local stock={}
     for j=1,n do if not present[j] then stock[#stock+1]=j end end
     if #stock>0 then groups[""]=stock;keys[#keys+1]="" end
     table.sort(keys)
     for _,name in ipairs(keys) do
      local g=groups[name]
      table.sort(g)
      items[#items+1]={kind=i,id=id,n=#g,group=g}
     end
     return
    end
   end
   items[#items+1]={kind=i,id=id,n=n,rod=rod}
 end
 if i==1 then for j=1,5 do add(j,t.stock[j]) end
 elseif i==2 then for j=6,11 do add(j,t.stock[j]) end
 elseif i==3 then for _,j in ipairs({3,4,12,13}) do add(j,b.stock[j] or 0) end
 else
   for _,j in ipairs({7,8,9,10,11,14,15,16,17}) do
     for r=5,6 do add(j,math.min(b.stock[j] or 0,b.stock[r]),r) end
   end
 end
 local wanted=i<3 and t.selected or i==3 and b.wantCrank or b.wantPiston
 for n,v in ipairs(items) do
   if v.id==wanted and (not v.group or v.group[1]==1) and (not v.rod or b.wantRod==v.rod) then return items,n end
 end
 return items,1
end
local function selectPart(S,item)
 if item.kind<=2 then
   S.data.top.selected=item.id
   if item.group then
    for target,slot in ipairs(item.group) do shadetree_motor700.front(S.data,item.id,slot,target) end
    item.group=nil
   end
 else
   if item.rod then shadetree_bottom.select(S.data,item.rod) end
   shadetree_bottom.select(S.data,item.id)
 end
end
local function benchHit(S,eye,f)
 if S.loft130 or S.orbit or not S.centre then return end
 local v=centre(S)-eye
 if v:length()>2.4 then return end
 local right,forward=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 -- The cam mesh spans the mat. Test its full axis, so looking at a
 -- journal near either end does not select the next slot on an oblique ray.
 if S.pickSlots and S.pickSlots[1] then
   local cam=at(S,1)-eye
   local u=f:dot(forward)
   local offset=(u*f:dot(cam)-forward:dot(cam))/math.max(.000001,1-u*u)
   local closest=cam+forward*math.max(-.30,math.min(.30,offset))
   local depth=f:dot(closest)
   if depth>.06 and depth<2.45 and (f*depth-closest):length()<.07 then return 1 end
 end
 local best,slot=math.huge,nil
 for i=1,4 do
   local p=at(S,i)-eye
   local t=p:dot(f)
   local rel=f*t-p
   if t>.06 and t<2.45 and math.abs(rel:dot(right))<.155 and math.abs(rel:dot(forward))<.32 and math.abs(rel.z)<.14 and rel:length()<best then
     best,slot=rel:length(),i
   end
 end
 if slot then return slot end
 if f.z<-.01 then
   local t=v.z/f.z
   local p=f*t-v
   local x=p:dot(right)
   if t>0 and t<2.45 and math.abs(x)<.659 and math.abs(p:dot(forward))<.315 then return math.max(1,math.min(4,math.floor(x/.32)+3)) end
 end
end
-- The cart and fixed mat are two access points to the same stock.
-- Loose parts and the cart that supports them share the same bay save.
-- When a tool tray sits behind the engine a near fastener must win.
function M.overEngine(S,eye,f)
 if S.hand or not S.transfer and not (shadetree_maintenance and S.centre and S.data.service.stage=="vehicle") then return false end
 local m=S.surgery and shadetree_surgery or S.shortblock and shadetree_shortblock or S.service and shadetree_service or S.ignition and shadetree_spark
 if not m then return false end
 local k,error=m.target(S,eye,f)
 local t=S.surgery and S.surgeryTargets or S.shortblock and S.bottomTargets or S.service and S.serviceTargets or S.sparkTargets
 local p=k and t and t[k]
 if not p or not error or error>.029 then return false end
 return (p-eye):dot(f)<((S.cartTargets and S.cartTargets.centre or S.mount)-eye):length()
end
local function hit(S,eye,f)
 if M.overEngine(S,eye,f) then return end
 if S.orbit or not S.centre then return end
 local t=S.cartTargets
 if t then
   if t.build142 then
     -- Work across the whole shaft, with separate lanes for the two journals.
     local axis=S.rot*vec3(1,0,0)
     local u=f:dot(axis)
     local best,slot=math.huge,nil
     for i=1,3,2 do
       local v=S.pickSlots and S.pickSlots[i]
       if v and v.n>0 then
         local r=t[i]-eye
         local half=i==1 and .303 or .338
         local x=(u*f:dot(r)-axis:dot(r))/math.max(.000001,1-u*u)
         local p=r+axis*math.max(-half,math.min(half,x))
         local depth=f:dot(p)
         local miss=(f*depth-p):length()
         if depth>.04 and depth<2.1 and miss<(i==1 and .055 or .091) and miss<best then best,slot=miss,i end
       end
     end
     if slot then return slot,true end
   end
   local v=t.centre-eye
   local front=S.rot*vec3(1,0,0)
   local side=S.rot*vec3(0,-1,0)
   -- Keep the cart from capturing rays through the engine or old table.
   if f.z<-.08 and (S.loft130 or f:dot(front)<-.08) and v:length()<1.92 and (eye-t.centre):dot(front)<1.37 then
     for _,k in ipairs({"handle","ratchet"}) do if t[k] then
       local r=t[k]-eye
       local depth=r:dot(f)
       local offset=f*depth-r
       if depth>.04 and depth<2.45 and math.abs(offset:dot(side))<.093
           and math.abs(offset:dot(front))<.25 and math.abs(offset.z)<.095 then return k,true end
     end end
     local best,which=math.huge,nil
     for i=1,4 do
       local r=t[i]-eye
       local depth=r:dot(f)
       local offset=f*depth-r
       local error=offset:length()
       if not (t.build142 and (i==1 or i==3)) and depth>.04 and depth<2.45 and math.abs(offset:dot(side))<.155
           and math.abs(offset:dot(front))<.319 and math.abs(offset.z)<.18
           and error<best then best,which=error,i end
     end
     if which then return which,true end
   end
 end
 return benchHit(S,eye,f)
end
function M.cartHit(S,eye,f)
 local _,cart=hit(S,eye,f)
 return cart
end
local function ratchet(S)
 local d=S.data
 if S.carry then return false,"Put the part down first" end
 if S.hand=="ratchet" then
   for j=0,15 do
     local slot=j==0 and S.cartHome or j
     if slot and slot>0 then
       local free=true
       for _,n in pairs(d.loc) do if n==slot then free=false;break end end
       if free then
         d.loc.ratchet=slot
         S.cartHome,S.hand=nil,nil
         return true,"Ratchet stowed"
       end
     end
   end
   return false,"Free a bench slot first"
 end
 if not d.loc.ratchet or d.loc.ratchet<1 then return false,"Return the ratchet to the bench first" end
 if d.service.stage=="hoist" then return false,"Lower the engine first" end
 S.cartHome=d.loc.ratchet
 d.loc.ratchet,S.hand=-1,"ratchet"
 S.shortblock,S.surgery,S.service,S.ignition,S.timingLight=false,false,false,false,false
 return true,"Ratchet   I change socket"
end
M.ratchet=ratchet
function M.position(S,spawn,move)
 if not S.centre or not S.data or not S.data.bottom then return end
 local seen={}
 local function put(k,model,p,q)
   if not S.objects[k] then spawn(k,model) end
   move(k,p,q);seen[k]=true
 end
 if not S.loft130 then put("pickDesk","desk",centre(S)-up*.929,S.rot) end
 local function place(k,v,p,q)
   local id=v.kind
   local model=id==1 and "camshaft" or id==2 and "head"..((v.id-6)%3+1) or id==3 and "crankshaft" or "piston"
   local shift=({vec3(0,.30,0),vec3(0,0,-.053),vec3(0,-.032,0),vec3(0,0,.052)})[id]
   if id==1 and v.id>1 then model=model..v.id end
   local anchor=p+q*shift
   if k=="carry_" and S.view140 then anchor,q=shadetree_bay1000.inspect140.pose(S,v,anchor,q) end
   if k=="carry_" and wear510 then
    local close,turn=wear510.inspect(S,v,({"cam","head","crank","piston"})[id],v.angle)
    if close then anchor,q=close,turn end
   end
   if wear510 and (id==1 or id==3) then
    local condition=id==1 and top513 or bottom513
    put(k..model,wear510.mesh(S,k..model,condition.carry(S.data,v,wear510)),anchor,q)
   elseif id==4 then
    local piston,bearing,beam,length="piston","bearingPair","conrod",.14478
    if wear510 then
     piston,bearing,beam,length=wear510.pair(S.data,v)
     beam=wear510.mesh(S,k.."rod",beam)
     piston=wear510.mesh(S,k..model,piston)
     bearing=wear510.mesh(S,k.."bearing",bearing)
    end
    put(k..model,piston,anchor,q)
    put(k.."rod",beam,anchor-q*vec3(0,0,length),q)
    put(k.."bearing",bearing,anchor-q*vec3(0,0,length),q)
   else
    put(k..model,model,anchor,q)
    if id==2 and k=="carry_" and wear510 then wear510.head(S,v,anchor,q,k..model,put) end
   end
 end
 if S.data.bay1000 then S.cartParked=not S.loft130 and S.data.bay1000.park160 end
 local c=S.centre+S.rot*(vec3(-2.79,S.cartParked and 2.39 or 1.14,.929)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"cart") or vec3(0,0,0)))
 local q=quatFromDir(S.rot*vec3(1,0,0),up)
 local t={centre=c,handle=c+q*vec3(-.77,0,.04),ratchet=c+q*vec3(.747,0,.006)}
 -- Named garages use the toolbox. The first builds' bench ratchet did nothing there.
 if S.rear1000 then t.ratchet=nil end
 S.cartTargets=t
 t.build142=S.loft130 and S.data.bay1000 and S.data.bay1000.buildBench142 and S.data.business and S.data.business.careerSlot==10
 if not S.loft130 then put("rollingCart","serviceCart",c,q) else t.handle=nil end
 if t.ratchet and S.data.loc.ratchet and S.data.loc.ratchet>0 then put("cartTool","ratchet",t.ratchet-up*.037,q) end
 S.pickSlots={}
 for i=1,4 do
   t[i]=c+q*vec3((i-2.5)*.32,0,shifts[i])
   if t.build142 and (i==1 or i==3) then
     t[i]=S.centre+S.rot*vec3(1.331,i==1 and 6.375 or 6.524,i==1 and .960 or 1.0165)
   end
   local items,j=options(S,i)
   local v=items[j]
   if v then
     v.choices=#items
     if same(v,S.carry) then v.n=v.n-1 end
     S.pickSlots[i]=v
     if v.n>0 then
      if not S.loft130 then place("pick_",v,at(S,i),S.rot) end
      place("cart_",v,t[i],q)
     end
   end
 end
 if S.carry and gameplay_walk.isWalking() then
   local eye,f=core_camera.getPosition(),core_camera.getForward()
   local q=quatFromDir(f,up)
   local contact=eye+q*(S.carry.kind==4 and vec3(.136,.415,-.163) or vec3(.16,.65,-.224))
   if shadetree_feel805 then contact=shadetree_feel805.grip(S,S.carry,contact) end
   place("carry_",S.carry,contact,q*quatFromEuler(0,0,1.32+(S.carry.angle or 0)))
 end
 for k in pairs(S.pickModels or {}) do
   if not seen[k] then move(k,S.bench-up*30,S.rot) end
 end
 S.pickModels=seen
end
local function target(S,eye,f,aimed)
 local mode=S.surgery and shadetree_surgery or S.shortblock and shadetree_shortblock
 if not mode then return end
 local k=aimed or mode.target(S,eye,f)
 if not k then return end
 local t,b=S.data.top,S.data.bottom
 if S.surgery then
   if k=="cam" then return 1,k,t.cam>0 end
   if k:match("^head%d$") then return 2,k,t.head[tonumber(k:sub(-1))]>0 end
 else
   if k=="crank" then return 3,k,b.crank end
   if k:match("^piston%d$") then return 4,k,b.piston[tonumber(k:sub(-1))] end
 end
end
local function transfer(module,d,key,refit)
 local h=shadetree_health
 local token=h and h.beforePart(d,key)
 if refit then d.top.refit=true end
 local ok,msg=module.act(d,key,0)
 d.top.refit=nil
 if ok and h then msg=h.afterPart(d,token,refit) or msg end
 return ok,msg
end
local function pick(S,item)
 if shadetree_surface280 then shadetree_surface280.shelf(S.data,item,item.clean) end
 S.carry=item
 selectPart(S,item)
 if S.data.service.stage=="stand" or (S.data.service.stage=="vehicle" and item.kind==2 and shadetree_maintenance) then
   S.surgery,S.shortblock=item.kind<3,item.kind>=3
   S.service,S.ignition,S.timingLight=false,false,false
 end
 if item.kind==4 and item.bench130 then return true,"Piston and rod "..item.bench130.."   /   E   Fit in any empty bore" end
 return true,describe(S,item.kind,item.id,item.rod).."   K fit or return to parts table"
end
-- Only heads are bank-specific. A piston number identifies its rack slot.
function M.fromBench130(S,kind,slot)
 local d=S.data
 if S.carry or S.hand or S.grip10 then return false,"Free your hands first" end
 if d.service.stage~="stand" or d.service.index~=0 then return false,"Flip the stand upright first" end
 local ok,msg
 local item={kind=kind,bench130=slot,n=slot}
 if kind==2 then
  if d.top.head[slot]~=0 then return false,"Head is already fitted" end
  ok,msg=shadetree_heads1000.ready(d,slot)
  if not ok then return false,msg end
  item.id=shadetree_heads1000.sku(d,slot)
 else
  local P=shadetree_pistons1000
  local bore=P.boreFor(d,slot)
  if not bore or d.bottom.piston[bore] then return false,"Piston is already fitted" end
  ok,msg=P.ready(d,bore)
  if not ok then return false,msg end
  item.id,item.rod=d.bottom.wantPiston,d.bottom.wantRod
 end
 if not item.id then return false,"Check bench stock" end
 S.dirtyBench1000=true
 return pick(S,item)
end
-- 1.1.8: any engine's head lifts off its cradle by the casting. With two alike
-- on the bench, the wear and order that go along are those of the one seen.
local function seat118(d,id,b)
 local H=shadetree_heads1000
 return b==2 and H.sku(d,1)==id and d.top.stock[id]>=2 and 2 or 1
end
function M.liftHead118(S,b)
 local d,H=S.data,shadetree_heads1000
 if S.carry or S.hand or S.grip10 then return false,"Free your hands first" end
 local spare=S.cradles118 and S.cradles118[b] and S.cradles118[b].spare195
 if spare then
  if d.top.stock[spare]<1 then return false,"No head on this cradle" end
  local kept=d.heads1000 and d.heads1000.kept195 and d.heads1000.kept195[tostring(b)]
  local mine=kept and kept.sku==spare or nil
  if S.spare195 then S.spare195[b]=nil end
  S.dirtyBench1000=true
  return pick(S,{kind=2,id=spare,refit=mine,n=mine and b}),"Cylinder head   /   In hand"
 end
 local id=H and H.sku(d,b)
 if not id or d.top.stock[id]<1 then return false,"No head on this cradle" end
 local n=0
 for i=1,8 do n=n+(H.has(d,b,i,"valve") and 1 or 0)+(H.has(d,b,i,"spring") and 1 or 0) end
 if n~=16 and (id<=8 or n~=0) then return false,"Refit loose valves and springs before lifting this head" end
 if shadetree_motor700 and shadetree_motor700.front then shadetree_motor700.front(d,id,d.top.stock[id],seat118(d,id,b)) end
 S.dirtyBench1000=true
 local ok=pick(S,{kind=2,id=id,refit=true,n=b})
 return ok,"Cylinder head   /   In hand"
end
-- Back onto the cradle it came from.
function M.cradle118(S,b)
 local d,v=S.data,S.carry
 if not v or v.kind~=2 then return end
 if v.refit and v.n and v.n~=b then return false,"That head goes on the "..(v.n==1 and "front" or "rear").." cradle" end
 S.carry=nil
 S.spare195=S.spare195 or {};S.spare195[b]=v.id
 if v.refit and shadetree_motor700 and shadetree_motor700.front then shadetree_motor700.front(d,v.id,d.top.stock[v.id],seat118(d,v.id,b)) end
 S.dirtyBench1000=true
 return true,"Head on the bench"
end
-- Only translate settled parts supported by this cart. Check the full path
-- before moving anything, so one obstruction cannot leave a partial move.
function M.roll160(S)
 if S.loft130 then return false,"Fixed parts bench" end
 local b=S.data.bay1000
 if b then
  local cx,cy=S.loft130 and -4.92 or -2.79,S.cartParked and 2.39 or 1.14
  local dy=S.cartParked and -1.25 or 1.25
  local load={}
  for _,o in pairs(b.items) do
   local a=math.abs(math.cos(o.yaw or 0))
   local h=math.abs(math.sin(o.yaw or 0))
   local rx,ry=(a*o.w+h*o.l)/2,(a*o.l+h*o.w)/2
   if math.abs(o.x-cx)<.358+rx and math.abs(o.y-1.765)<1.44+ry then
    if o.sleep and math.abs(o.z-.929)<.012 and math.abs(o.x-cx)<.36 and math.abs(o.y-cy)<.815 then
     load[#load+1]=o
    else
     return false,"Clear the cart path   /   "..(o.label or "Loose part")
    end
   end
  end
  for _,o in ipairs(load) do o.y=o.y+dy end
  b.park160=not S.cartParked or nil
 end
 S.cartParked=not S.cartParked
 S.surfaces10=nil
 return true,S.cartParked and "Cart at back bench" or "Cart beside stand"
end
function M.act(S,eye,f,delta,aimed)
 if not S.centre or not S.data.bottom or (S.hand and S.hand~="ratchet") then return nil end
 local carried=S.carry
 -- A casting can be grabbed anywhere, not just at its centre mark.
 -- The shared picker can supply the bank when aiming anywhere on its deck.
 if delta~=0 then aimed=nil end
 local i=not aimed and hit(S,eye,f)
 if i=="ratchet" and delta==0 then return ratchet(S) end
 if S.hand then return nil end
 if i=="handle" then
   if carried then return false,"Stow the part before moving the cart" end
   if delta~=0 then return false,"K to move the cart" end
   return M.roll160(S)
 elseif i=="ratchet" then return false,"K to pick up the ratchet" end
 if i then
   if carried then
     if delta~=0 then return false,"K to set down before browsing" end
     S.carry=nil
     return true,"Returned to parts table"
   end
   local items,j=options(S,i)
   if #items==0 and S.data.business and S.data.business.careerSlot==10 and S.data.service.stage=="stand" and (i==2 or i==4) then
    return false,"Use the head cradles and piston rack on the center workbench"
   end
   if #items==0 then return false,kinds[i]..(S.data.cargo700 and S.data.cargo700.on and "   Check the covered parts bench" or "   No stock") end
   if delta~=0 then
     local v=items[(j-1+delta)%#items+1]
     selectPart(S,v)
     return true,describe(S,i,v.id,v.rod)
   end
   local service=S.data.service
   if service.stage=="hoist" then return false,"Lower onto stand first" end
   if service.stage=="vehicle" and i~=2 then return false,"Use the engine stand for this part" end
   if i<3 and service.index~=0 then return false,"Rotate stand upright first" end
   return pick(S,items[j])
 end
 local kind,key,on=target(S,eye,f,aimed)
 if carried and delta~=0 then
   carried.angle=((carried.angle or 0)+delta*math.pi/8)%(2*math.pi)
   return true
 end
 local bank=carried and (carried.bench130 or carried.refit and carried.n)
 if bank and kind==2 and kind==carried.kind and key and tonumber(key:match("(%d+)$"))~=bank then
   return false,"Aim at bank "..bank
 end
 if carried and carried.kind==4 and (kind~=4 or on) then
   return false,on and kind==4 and "Bore occupied   /   Choose an empty bore" or "Aim at any empty bore"
 end
 if carried and (kind~=carried.kind or on) then return false,"Aim at an empty matching position or K at the parts table" end
 if not kind or delta~=0 then return nil end
 if not carried and not on then return false,"Pick up the "..kinds[kind].." at the parts table" end
 local d=S.data
 local module=kind<3 and shadetree_top or shadetree_bottom
 if carried then
   selectPart(S,carried)
   if shadetree_surface280 then carried.unused280=shadetree_surface280.wear(d,carried)==0 end
   d.top.hand195=kind==2 and {id=carried.id,refit=carried.refit} or nil
   local ok,msg=transfer(module,d,key,carried.refit)
   d.top.hand195=nil
   if ok then
     if shadetree_surface280 then shadetree_surface280.fit(d,key,carried) end
     if kind==4 and carried.bench130 then
       local bore=tonumber(key:sub(-1))
       shadetree_pistons1000.seated(d,carried.bench130,bore)
       if msg=="Piston and rod "..bore.." fitted" then msg="Assembly "..carried.bench130.." fitted in bore "..bore end
       S.dirtyBench1000=true
     end
     S.carry=nil
   end
   return ok,msg
 end
 local stock=kind<3 and d.top.stock or d.bottom.stock
 local before={}
 for n,count in ipairs(stock) do before[n]=count end
 local ok,msg=transfer(module,d,key)
 if not ok then return false,msg end
 local clean=shadetree_surface280 and shadetree_surface280.remove(d,key)
 if kind==4 and d.business and d.business.careerSlot==10 then
   local slot=shadetree_pistons1000.slotFor(d,tonumber(key:sub(-1)))
   S.dirtyBench1000=true
   return pick(S,{kind=4,id=d.bottom.pistonId,rod=d.bottom.rodId,refit=true,clean=clean,n=slot,bench130=slot})
 end
 -- A bare head and a loaded casting have different part numbers. Use the
 -- authoritative returned SKU so the transfer preserves the real stock count.
 local first=kind<3 and 1 or kind==3 and 3 or 7
 for id=first,#stock do
   if stock[id]>before[id] then return pick(S,{kind=kind,id=id,refit=true,clean=clean,n=kind==2 and tonumber(key:sub(-1)) or nil,rod=kind==4 and d.bottom.rodId or nil}) end
 end
 return true,msg
end
function M.draw(S)
 if (S.hand and S.hand~="ratchet") or not S.pickSlots then return false end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local i,cart=hit(S,eye,f)
 if S.hand and i~="ratchet" then return false end
 if not i and not S.carry then return false end
 local function mark(p,selected)
   local v=p-eye
   if v:dot(f)>.04 then debugDrawer:drawSphere(eye+v:normalized()*.48,selected and .004 or .002,selected and ColorF(1,.7,.29,1) or ColorF(.3,.92,.86,1)) end
 end
 if i=="handle" or i=="ratchet" then
   mark(S.cartTargets[i],true)
   local msg=S.hand and "K stow ratchet" or "K take ratchet   /   I change socket in hand"
   if i=="handle" then msg=S.cartParked and "K roll to engine stand" or "K roll to back bench" end
   shadetree_workshop.hint(S.loft130 and "PARTS BENCH" or "TOOL CART",S.carry and "Stow the part first" or msg)
 elseif i then
   local v=S.pickSlots[i]
   local text=kinds[i].."   Empty"
   if not v and i==4 then text="Piston + rod   Stock both to assemble a pair" end
   if not v and S.data.business and S.data.business.careerSlot==10 and S.data.service.stage=="stand" then
    if i==2 then text="Cylinder heads   /   Use the head cradles at the rear bench" end
    if i==4 then text="Pistons   /   Use the numbered rack on the center workbench" end
   end
   if not v and S.data.cargo700 and S.data.cargo700.on then
    for _,part in ipairs(S.data.cargo700.items or {}) do
     if part.k==({"cam","head","crank","piston"})[i] then
      text=kinds[i].."   On the covered bench outside left";break
     end
    end
   end
   if S.carry then text="K   Return "..describe(S,S.carry.kind,S.carry.id,S.carry.rod)
   elseif v then text=describe(S,i,v.id,v.rod).." × "..v.n.."   K lift"..(v.choices>1 and "   U / O browse" or "") end
   for j=1,4 do if j==i or S.pickSlots[j] then mark(cart and S.cartTargets[j] or at(S,j),i==j) end end
   shadetree_workshop.hint(cart and not S.loft130 and "PARTS CART" or "PARTS BENCH",text)
 else
   local item=S.carry
   local kind,key,on=target(S,eye,f)
   local ready=kind==item.kind and not on
   local prefix=({"cam","head","crank","piston"})[item.kind]
   local targets=item.kind<3 and S.surgeryTargets or S.bottomTargets
   local colors=item.kind<3 and S.surgeryColors or S.bottomColors
   for k,p in pairs(targets or {}) do
     if k:match("^"..prefix.."%d*$") and colors[k]==0 then mark(p,k==key) end
   end
   local where=({"cam tunnel","open bank","main saddles","open bore"})[item.kind]
   local text=ready and (describe(S,item.kind,item.id,item.rod).."   K fit") or ("Aim at "..where.."   K fit   /   U O turn   /   K at parts bench to stow")
   shadetree_workshop.hint("IN HAND",text)
 end
 debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
 return true
end
return M
