local tires090=extensions and require("stgTire090") or dofile("mod/lua/common/stgTire090.lua")
-- 0.17.0 timed deliveries. A purchased physical part is in transit until the
-- shop clock reaches its ETA, then its labeled box is a loose bay item on the
-- pallet outside between the garage doors. Carry the box in one trip, or open it with the
-- wheel and lift pieces out one at a time. The manifest lives in
-- d.delivery170 and survives reloads, including a partially unpacked box.
local M={}
local spares=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local native500=extensions and require("shadetreeRunning500") or dofile("mod/lua/common/shadetreeRunning500.lua")
-- Pallet centre relative to S.centre, in the S.rot frame. Base at z.
-- Front wall y=-13.71. The two jambs leave a 3.5 m wall between openings.
M.origin={x=-2.88,y=-14.51,z=0}
M.minutes=40
M.pallet={w=1.5,l=1.1,h=.14}
M.box={w=.46,l=.38,h=.32}
local function register()
 local b=shadetree_bounds1000
 if type(b)~="table" then return end
 b.deliveryPallet170=b.deliveryPallet170 or {x=0,y=0,z=0,w=M.pallet.w,l=M.pallet.l,h=M.pallet.h}
 b.deliveryBoxOpen170={x=0,y=0,z=0,w=M.box.w,l=M.box.l,h=M.box.h}
 b.deliveryBox170=b.deliveryBox170 or {x=0,y=0,z=0,w=M.box.w,l=M.box.l,h=M.box.h}
end
register()
local function clock() return shadetree_clock600 end
local function now(d)
 local c=clock()
 return c and c.minutes(d) or 0
end
local function state(d)
 local s=d.delivery170
 if not s then s={seq=0,orders={}};d.delivery170=s end
 return s
end
local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function name(o)
 local n=#o.pieces
 if n==0 then return "Empty box" end
 if o.title then return o.title end
 return n==1 and o.pieces[1].label or o.pieces[1].label.." + "..(n-1)
end
function M.title(o) return "ST-"..o.id.."   "..name(o) end
local function find(s,id)
 for i,o in ipairs(s.orders) do if o.id==id then return o,i end end
end
-- Wheels and large drivetrain parts have their own unboxed freight handling.
local function unboxed(p)
 return p and p.drive240 and not (p.run500 and p.part090 and p.part090.parcel)
end
local function parcel(o)
 local p=o.pieces[1].item
 return not o.box and not (p and (unboxed(p) or p.wheel2302))
end
-- Orders that travel with a rack engine must never share a box with
-- engine-specific inventory. Oversize units still unload individually.
function M.pack140(d,after,pickup,oldJournal)
 local queue=d.delivery170
 if not queue then return false,"No parts shipped" end
 local shared=shadetree_parts.repair510.shared140
 local boxes,count={},0
 local i=1
 while i<=#queue.orders do
  local o=queue.orders[i]
  if o.id<=after then i=i+1
  elseif not parcel(o) then
   if pickup then return false,"Oversize freight needs truck delivery" end
   count=count+1;i=i+1
  else
   local group=shared(o.pieces[1].item) and 1 or 2
   local box=boxes[group]
   if not box then
    boxes[group]=o
    if pickup and not M.hold514(d,o.id) then return false,"Pickup unavailable" end
    count=count+1;i=i+1
   else
    box.at=math.max(box.at,o.at)
    -- Freight receipts must point to the surviving parcel.
    for _,entry in ipairs(d.business.journal) do
     if not oldJournal[entry] then entry.spec=entry.spec:gsub("^ST%-"..o.id.." ","ST-"..box.id.." ") end
    end
    for _,p in ipairs(o.pieces) do box.pieces[#box.pieces+1]=p end
    box.title="Parts order   /   "..#box.pieces.." pieces"
    table.remove(queue.orders,i)
   end
  end
 end
 return count>0,count
end
local function num(x) return type(x)=="number" and x==x and x>-1e10 and x<1e10 end
function M.valid(d)
 local s=d.delivery170
 if s==nil then s={seq=0,orders={}} end
 if type(s)~="table" or not num(s.seq) or s.seq<0 or s.seq%1~=0 or type(s.orders)~="table" then return false end
 local seen,skus,serials={},{},{}
 if not spares.validSeats(d,serials) then return false end
 local tags={}
 local cargo={}
 local r=d.vehicle600 and d.vehicle600.running
 if r and type(r.rubber090)=="table" then
  for _,v in pairs(r.rubber090) do if not tires090.valid(v,tags) then return false end end
 end
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if v.cargo then
   if type(v.cargo)~="table" or not v.cargo.uid or cargo[v.cargo.uid] then return false end
   cargo[v.cargo.uid]=true
  end
  if not tires090.valid(v.tire090,tags) or not tires090.valid(v.rubber090,tags) then return false end
  if not spares.validPart(v,serials) then return false end
 end
 for i,o in ipairs(s.orders) do
  if type(o)~="table" or not num(o.id) or o.id<1 or o.id>s.seq or o.id%1~=0 or seen[o.id] or not num(o.at) then return false end
  if o.box~=nil and type(o.box)~="string" or o.open~=nil and type(o.open)~="boolean" or o.title~=nil and type(o.title)~="string" then return false end
  if type(o.pieces)~="table" or #o.pieces~=count(o.pieces) or #o.pieces==0 then return false end
  seen[o.id]=true
  for _,p in ipairs(o.pieces) do
   if type(p)~="table" or type(p.label)~="string" or type(p.model)~="string" or not p.model:match("^[%w_]+$") then return false end
   if (p.sku==nil)==(p.item==nil) then return false end
   if p.sku~=nil then
    if type(p.sku)~="string" or skus[p.sku] then return false end
    skus[p.sku]=true
   elseif type(p.item)~="table" or not (shadetree_loose1000 and shadetree_loose1000.valid(p.item)) then return false
   elseif shadetree_garage290 and not shadetree_garage290.validTool110(p.item) then return false
   elseif not tires090.valid(p.item.tire090,tags) or not tires090.valid(p.item.rubber090,tags) then return false
   elseif not spares.validPart(p.item,serials) or p.item.part090 and p.item.part090.owner then return false
   elseif shadetree_parts and shadetree_parts.repair510 and not shadetree_parts.repair510.validItem(p.item) then return false
   elseif p.item.cargo then
    local token=p.item.cargo
    local carry=shadetree_carry1000
    if not carry or not carry.valid(token) or cargo[token.uid] or not carry.live(d,token) or p.model~=carry.model(token) then return false end
    cargo[token.uid]=true
   elseif p.item.cb065 and not shadetree_metering900.rebuild065.validItem(p.item) then return false
   elseif p.item.at060 and (not shadetree_undercar or not shadetree_undercar.automatic060.validItem(p.item)) then return false
   elseif p.item.wheel2302 and shadetree_bay1000 and shadetree_bay1000.validWheel500 and
    (p.model~=p.item.model or not shadetree_bay1000.validWheel500(p.item)) then return false end
  end
  if o.hold510~=nil and (o.hold510~=true or not parcel(o)) then return false end
  if o.box then
   local v=d.bay1000 and d.bay1000.items[o.box]
   if not v or v.box170~=o.id then return false end
   if v.model=="mailer141" or v.model=="mailerOpen141" then
    if #o.pieces~=1 or v.w~=.66 or v.l~=.241 or v.h~=.071 or (v.model=="mailerOpen141")~=(o.open==true) then return false end
   elseif v.model~="deliveryBox170" and v.model~="deliveryBoxOpen170" then return false end
  end
 end
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if v.box170~=nil and (not num(v.box170) or not find(s,v.box170) or find(s,v.box170).box~=id) then return false end
 end
 return true
end
-- parts120.reconcile asks before creating a loose unit. Known pieces stay in
-- their box; a newly owned unit joins this pass's order.
function M.begin(d)
 return {d=d,pieces={},wanted={}}
end
local function piece(s,sku)
 for _,o in ipairs(s.orders) do
  for _,p in ipairs(o.pieces) do if p.sku==sku then return o,p end end
 end
end
function M.hold(batch,r)
 local s=state(batch.d)
 batch.wanted[r.key]=true
 if piece(s,r.key) then return true end
 batch.pieces[#batch.pieces+1]={sku=r.key,label=r.label,model=r.model}
 return true
end
local function ship(d,pieces,title)
 local s=state(d)
 local c=clock()
 -- Make sure the shop clock is running so the order can arrive by itself.
 if c and not (d.business and d.business.time600) then pcall(c.rows,d) end
 s.seq=s.seq+1
 local o={id=s.seq,at=now(d)+(c and not (shadetree_dev151 and shadetree_dev151.setting("instant")) and M.minutes or 0),pieces=pieces,title=title}
 s.orders[#s.orders+1]=o
 return o
end
local kitNames={p5cradle230="Wet plate kit",p5studsB196="Second wet plate"}
function M.finish(batch,S)
 local d=batch.d
 local s=state(d)
 -- A cancelled or refunded purchase, or a unit that exists loose, leaves the manifest.
 for i=#s.orders,1,-1 do
  local o=s.orders[i]
  for j=#o.pieces,1,-1 do
   local p=o.pieces[j]
   if p.sku and not batch.wanted[p.sku] then table.remove(o.pieces,j) end
  end
  if #o.pieces==0 then
   if o.box and d.bay1000 then
    d.bay1000.items[o.box]=nil
    if S and S.grip10==o.box then S.grip10=nil end
   end
   table.remove(s.orders,i)
  end
 end
 if #batch.pieces>0 then
  local title=batch.title
  for _,p in ipairs(batch.pieces) do title=title or kitNames[p.sku] end
  ship(d,batch.pieces,#batch.pieces>1 and title or nil)
 end
end
-- A whole loose record, e.g. a spare carburetor from the back-shelf shop.
function M.ship(d,v)
 local o=ship(d,{{item=v,label=v.label,model=v.model}})
 return o
end
function M.shipTools110(d,pieces,title) return ship(d,pieces,title) end
function M.cancel110(d,o) for i,x in ipairs(d.delivery170.orders) do if x==o then table.remove(d.delivery170.orders,i);return end end end
-- Mounted pairs are too large for a parcel. Reserve both until a whole
-- stack fits, then expose real bay items to the normal pickup/placement code.
function M.wheelItem340(d,p,side)
 local model=shadetree_running600 and shadetree_running600.wheelModel(d,side,p.id) or p.mesh
 local label=shadetree_running600 and shadetree_running600.wheelLabel500
 local v=shadetree_bay1000.item120(model,label and label(p,model) or p.name)
 v.wheel2302=p.sku;v.material="rubber"
 return v
end
-- The replacement can be wider than the original. Check the mate's spot
-- and a safe reload position for the held wheel before touching either.
function M.exchangeWheels340(S,p,mate)
 local items=S.data.bay1000.items
 local hand=S.grip10
 local side=p.k=="front" and 1 or 3
 local a,b=M.wheelItem340(S.data,p,side),M.wheelItem340(S.data,p,side+1)
 local trial={}
 for id,w in pairs(items) do trial[id]=w end
 local surfaces=shadetree_bay1000.supports340(S)
 local place=shadetree_loose1000.place
 local old,held=items[mate],items[hand]
 trial[hand],trial[mate]=nil,a
 if not place(trial,surfaces,mate,old.x,old.y,old.z,old.yaw) then return false end
 trial[hand]=b
 if not place(trial,surfaces,hand,held.x,held.y,held.z,held.yaw)
   and not place(trial,surfaces,hand,a.x,a.y,a.z+a.h,a.yaw) then return false end
 items[mate],items[hand]=a,b
 S.wake10,S.dirtyBench1000=true,true
 return true
end
function M.shipWheels(d,p,count,immediate)
 local pieces={}
 for i=1,count do
  local side=(p.k=="front" and 0 or 2)+i
  local v=M.wheelItem340(d,p,side)
  pieces[i]={item=v,label=v.label,model=v.model}
 end
 local o=ship(d,pieces,p.name)
 if immediate then o.at=now(d) end
 return o
end
function M.driveItem240(p)
 local key=extensions and native500.key(p.k,p.id)
 if key then native500.register(shadetree_bounds1000) end
 local v=shadetree_bay1000.item120(key or p.mesh,p.name)
 v.drive240=p.sku
 if key then return v end
 -- These models are authored along Z. Lay them across the pallet.
 if p.k=="shaft" or p.k=="gearbox" then v.across240=true;v.w,v.h=v.h,v.w end
 return v
end
function M.shipDrive240(d,p)
 return M.ship(d,M.driveItem240(p))
end
local function eta(d,o)
 local m=math.max(0,o.at-now(d))
 return string.format("%dh %02dm",math.floor(m/60),m%60),m
end
-- Choose the carton once per complete manifest. Existing parcels keep their
-- original shape through partial unpacking, switches between jobs and reload.
local function flat(model) return model=="mailer141" or model=="mailerOpen141" end
function M.carton141(o)
 local m=o and #o.pieces==1 and o.pieces[1].model
 local b=shadetree_bounds1000
 local g=m and b and b[m]
 if g and b.mailer141 and b.mailerOpen141 and g.h<=.041 and math.min(g.w,g.l)<=.155
   and math.max(g.w,g.l)>.35 and math.max(g.w,g.l)<=.615 then return "mailer141",.071 end
 return "deliveryBox170",M.box.h
end
local function slots(v)
 local out={}
 local nx,ny=3,2
 if flat(v.model) then nx,ny=2,4 end
 for layer=0,1 do
  for j=1,nx do for i=1,ny do
   out[#out+1]={M.origin.x+(j-(nx+1)*.5)*(nx==2 and .72 or .49),
    M.origin.y+(i-(ny+1)*.5)*(ny==4 and .266 or .53),M.origin.z+M.pallet.h+layer*(v.h+.005),layer}
  end end
 end
 return out
end
local function footprint(a)
 local c,s=math.abs(math.cos(a.yaw or 0)),math.abs(math.sin(a.yaw or 0))
 return c*a.w+s*a.l,s*a.w+c*a.l
end
local function free(items,x,y,z,v,layer)
 local supported=layer~=1
 for _,a in pairs(items) do
  local w,l=footprint(a)
  local dx,dy=math.abs(a.x-x),math.abs(a.y-y)
  if dx<(v.w+w)*.5 and dy<(v.l+l)*.5 then
   if z<a.z+a.h-.001 and a.z<z+v.h-.001 then return false end
   if dx<.01 and dy<.01 and math.abs(z-a.z-a.h)<.009 and w>=v.w-.002 and l>=v.l-.002 then supported=true end
  end
 end
 return supported
end
local function land(S,v)
 local items=shadetree_bay1000.bag120(S.data).items
 for _,p in ipairs(slots(v)) do
  if free(items,p[1],p[2],p[3],v,p[4]) then v.x,v.y,v.z=p[1],p[2],p[3];return true end
 end
 for k=0,12 do
  local x,y=M.origin.x+M.pallet.w*.5+.35+(k%3)*math.max(.5,v.w+.03),M.origin.y-.4+math.floor(k/3)*.45
  if free(items,x,y,M.origin.z,v) then v.x,v.y,v.z=x,y,M.origin.z;return true end
 end
end
-- At the counter the parcel is still the same paid manifest. No second stock
-- record exists while it's in hand. Leaving on foot or reloading leaves it
-- reserved until the player stows it or switches back to home delivery.
function M.counter510(d)
 local first
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  if o.hold510 then return o end
  if not first and parcel(o) and now(d)<o.at then first=o end
 end
 return first
end
local function pack(o)
 local v=shadetree_bay1000.item120(M.carton141(o),M.title(o))
 v.box170=o.id;v.material=flat(v.model) and "cardboard" or "wood"
 return v
end
-- A trunk slot puts it in the driven car, otherwise it rides in the pickup bed.
function M.trunk184(o) return pack(o) end
function M.load510(d,id,trunk)
 local o=M.order(d,id)
 if not o or not o.hold510 or not parcel(o) then return false,"Order no longer at the counter" end
 local b=shadetree_bay1000.bag120(d)
 local v=pack(o)
 v.x,v.y,v.z=60,60,0
 if trunk then v.trunk170=trunk else v.haul390=true end
 o.box=shadetree_bay1000.key170(b)
 b.items[o.box]=v
 o.hold510=nil
 return true,M.title(o)..(trunk and "   /   In the trunk" or "   /   In the pickup bed   /   E   Unload at home")
end
function M.unload510(S,d,id)
 local v=d.bay1000.items[id]
 local o=v and v.box170 and M.order(d,v.box170)
 if not o or o.box~=id or not v.haul390 then return false,"Already unloaded" end
 -- Reserve a real rest position for save/reload even when lifting directly.
 if not land({data=d},v) then return false,"Clear space on your home pallet first" end
 v.haul390=nil
 if S and S.centre and not S.truck700 then
  return shadetree_bay1000.carry340(S,id,v)
 end
 return true,M.title(o).."   /   On the pallet between the garage doors"
end
local function unloadWheels(b,o)
 local v=o.pieces[1].item
 for i=1,4 do
  local side=i%2==1 and -1 or 1
  local x=M.origin.x+side*math.min(.37,math.max(0,(M.pallet.w-v.w)*.5))
  local y=M.origin.y-(i<=2 and 0 or math.max(.92,(M.pallet.l+v.l)*.5+.015))
  local z=M.origin.z+(i<=2 and M.pallet.h or 0)
  local clear=true
  for _,a in pairs(b.items) do
   local w,l=footprint(a)
   if math.abs(a.x-x)<(w+v.w)*.5 and math.abs(a.y-y)<(l+v.l)*.5 then clear=false;break end
  end
  if clear then
   for _,p in ipairs(o.pieces) do
    local wheel=p.item
    wheel.x,wheel.y,wheel.z=x,y,z
    b.items[shadetree_bay1000.key170(b)]=wheel
    z=z+wheel.h
   end
   return true
  end
 end
end
-- Deliver the actual part. A full pallet leaves the manifest intact.
local function unloadDrive240(b,v)
 -- The complete exhaust is too long for the pallet. Lay it parallel
 -- to the outside wall, beyond the pallet. Leave a blocked order pending.
 if v.drive240 and v.drive240:match("^pipes") then
  local x,y=M.origin.x,M.origin.y-M.pallet.l*.5-v.w*.5-.10
  for _,a in pairs(b.items) do
   local w,l=footprint(a)
   if math.abs(a.x-x)<(w+v.l)*.5 and math.abs(a.y-y)<(l+v.w)*.5 then return false end
  end
  v.x,v.y,v.z,v.yaw=x,y,0,math.pi*.5
  b.items[shadetree_bay1000.key170(b)]=v
  return true
 end
 -- The native steel shaft overhangs the pallet by 10 cm at each end.
 local dx,dy=math.max(0,(M.pallet.w-v.w)*.5),(M.pallet.l-v.l)*.5
 local z=M.origin.z+M.pallet.h
 local nearby={}
 for _,a in pairs(b.items) do
  if M.inside(a.x,a.y) then
   local w,l=footprint(a)
   nearby[#nearby+1]={x=a.x,y=a.y,w=(w+v.w)*.5+.025,l=(l+v.l)*.5+.025}
  end
 end
 for j=0,math.floor(2*dy/.09) do
  for i=0,math.floor(2*dx/.09) do
   local x,y=M.origin.x-dx+i*.09,M.origin.y+dy-j*.09
   local clear=true
   for _,a in ipairs(nearby) do
    if math.abs(a.x-x)<a.w and math.abs(a.y-y)<a.l then clear=false;break end
   end
   if clear then
    v.x,v.y,v.z=x,y,z
    b.items[shadetree_bay1000.key170(b)]=v
    return true
   end
  end
 end
end
-- Per frame from bay1000.step. Returns true when a delivery changes the bay.
function M.update(S)
 local d=S.data
 local migrated
 if d and d.bay1000 and S.wheelLabels340~=d.bay1000 and shadetree_undercar and shadetree_undercar.migrateWheels then
  migrated=shadetree_undercar.migrateWheels(d)
  S.wheelLabels340=d.bay1000
 end
 local s=d and d.delivery170
 if not s or not d.bay1000 and not shadetree_bay1000 then return migrated end
 local t,changed=now(d),migrated
 if not s.outside230 and d.bay1000 then
  for _,o in ipairs(s.orders) do
   local v=o.box and d.bay1000.items[o.box]
   if v and math.abs(v.x-2.9)<.76 and math.abs(v.y+10.6)<.56 and v.z>=.13 and S.grip10~=o.box then
    v.x,v.y=v.x-2.9+M.origin.x,v.y+10.6+M.origin.y
    changed=true
   end
  end
  s.outside230=true
 end
 for i=#s.orders,1,-1 do
  local o=s.orders[i]
  if not o.box and not o.hold510 and t>=o.at and #o.pieces>0 then
   local b=shadetree_bay1000.bag120(d)
   local first=o.pieces[1].item
   if unboxed(first) then
    if unloadDrive240(b,first) then
     table.remove(s.orders,i);changed=true
     S.notice170=M.title(o).."   /   E   Pick up on pallet between the doors"
    end
   elseif first and (first.wheel2302 or first.tire090) then
    if unloadWheels(b,o) then
     table.remove(s.orders,i);changed=true
     S.notice170=M.title(o).."   /   On the pallet between the doors"
    end
   else
    local v=pack(o)
    if land(S,v) then
     local id=shadetree_bay1000.key170(b)
     b.items[id]=v;o.box=id;changed=true
     S.notice170="Delivery arrived   /   "..M.title(o).."   /   Pallet outside between the garage doors"
    end
   end
  end
 end
 if changed then
  S.dirtyBench1000=true;S.visualChange=true
  -- The delivery lands on the bay tick after the clock jump. Rebuild
  -- the visible page once, keeping the same order when earlier loose
  -- freight leaves the manifest. Never replay the delivery action.
  local a=S.computer
  if a and a.page184=="parts" and shadetree_workshop and shadetree_workshop.computer then
   a.message=S.notice170
   shadetree_workshop.computer("refresh")
  end
 end
 return changed
end
function M.order(d,id)
 if d.delivery170 then return find(d.delivery170,id) end
end
-- The pallet is a fixed support, so a box or piece can be set back on it.
function M.supports(S,box)
 box(M.origin.x,M.origin.y,M.origin.z,M.pallet.w,M.pallet.l,M.pallet.h,"wood")
end
function M.inside(x,y)
 return x and math.abs(x-M.origin.x)<=M.pallet.w*.5+1.2 and math.abs(y-M.origin.y)<=M.pallet.l*.5+1.2
end
function M.position(S,show)
 local q=S.rot
 show("pallet170","deliveryPallet170",S.centre+q*vec3(M.origin.x,M.origin.y,M.origin.z),q)
end
-- The piece on top of an open box. Rummaging is not saved.
local shown=setmetatable({},{__mode="k"})
local function piece186(o)
 local n=math.min(shown[o] or 1,#o.pieces)
 return o.pieces[n],n
end
-- Thin parts travel flat. Keep bulky kits inside their packing until lifted.
function M.loose(d,id,v,p,q,show)
 local o=v.box170 and M.order(d,v.box170)
 if not o or not o.open then return end
 -- Show the next loose model, upright when it exceeds the box footprint.
 local piece=piece186(o)
 local m=piece and piece.model
 local g=m and shadetree_bounds1000[m]
 if not g then return end
 local r=q
 if flat(v.model) then
  if g.l>g.w then r=quatFromEuler(0,0,math.pi*.5)*q end
  show("box"..id.."_"..m,m,p+vec3(0,0,.007)-r*vec3(g.x,g.y,g.z),r)
  return
 end
 if g.w>.408 and g.h<.409 and g.l<.35 then
  r=quatFromEuler(0,math.pi/2,0)*q
 elseif g.l>.35 and g.h<.35 and g.w<.408 then
  r=quatFromEuler(math.pi/2,0,0)*q
 elseif g.w>.408 or g.l>.35 then
  return -- Oversized kit stays in its protective packing until lifted.
 end
 local height=r==q and g.h or g.w>.408 and g.w or g.l
 if height>v.h+.04 then return end -- e.g. a long seal inside a pre-update carton
 local center=p+vec3(0,0,.052+height*.5)
 show("box"..id.."_"..m,m,center-r*vec3(g.x,g.y,g.z+g.h*.5),r)
end
-- An optional open-flap model replaces the closed box while it is open.
local function look(v,o)
 if flat(v.model) then v.model=o.open and "mailerOpen141" or "mailer141";return end
 v.model=o.open and shadetree_bounds1000 and shadetree_bounds1000.deliveryBoxOpen170 and "deliveryBoxOpen170" or "deliveryBox170"
end
local function sounds(k) if shadetree_spark and shadetree_spark.sound then shadetree_spark.sound(k) end end
-- Empty hands at a box. Wheel opens or closes the flaps; E on a closed box is
-- the normal pickup, E on an open one lifts out the top piece.
function M.act(S,id,cmd,delta)
 local d=S.data
 local b=d.bay1000
 local v=b and b.items[id]
 local o=v and v.box170 and M.order(d,v.box170)
 if not o then return end
 if cmd=="scroll" then
  if delta<0 and not o.open then o.open=true;look(v,o);sounds("click");shown[o]=nil;return true,M.title(o).."   /   Opened   /   E   Lift out "..o.pieces[1].label end
  local _,n=piece186(o)
  if delta<0 and #o.pieces>1 then shown[o]=n%#o.pieces+1;sounds("click");S.visualChange=true;return true,"E   Lift out "..piece186(o).label end
  if delta>0 and o.open and n>1 then shown[o]=n-1;sounds("click");S.visualChange=true;return true,"E   Lift out "..piece186(o).label end
  if delta>0 and o.open then o.open=nil;look(v,o);sounds("click");return true,M.title(o).."   /   Closed   /   E   Carry box" end
  return false,o.open and "Scroll up   Close flaps" or "Scroll down   Open box"
 end
 if cmd~="use" or delta~=0 or not o.open then return end
 return M.take(S,id)
end
function M.take(S,id)
 local d=S.data
 local b=d.bay1000
 local v=b.items[id]
 if not v or not v.box170 then return false,"Check the delivery box" end
 if S.grip10 or S.hand or S.carry then return false,"Set down the part first" end
 local o,index=M.order(d,v.box170)
 if not o or o.box~=id then return false,"Check the delivery label" end
 local p,at=piece186(o)
 local out,key,tool
 if p.item and p.item.cargo then
  local ok,msg=shadetree_carry1000.take(S,p.item.cargo)
  if not ok then return false,msg end
 elseif p.item and p.item.tool110 then
  if S.diagnosis and S.diagnosis.tool or S.primary1000 then return false,"Set down what you hold first" end
  tool=p.item
 elseif p.sku then
  key="unit_"..p.sku
  if b.items[key] then return false,"Already unpacked   /   Check the loose part" end
  out=shadetree_bay1000.item120(p.model,p.label);out.sku120=p.sku
 else
  out=p.item;key=shadetree_bay1000.key170(b)
 end
 table.remove(o.pieces,at)
 if out then
  out.x,out.y,out.z=v.x,v.y,v.z+v.h;out.yaw=v.yaw or 0;out.sleep=true
  b.items[key]=out;S.grip10=key
 end
 local msg=p.label.."   /   In hand"
 if #o.pieces==0 then
  b.items[id]=nil;table.remove(d.delivery170.orders,index)
  msg=msg.."   /   Box empty, flattened for recycling"
 else
  v.label=M.title(o)
  msg=msg.."   /   "..#o.pieces.." left in box"
 end
 if tool then
  local ok,why=shadetree_garage290.unpack110(S,tool,shadetree_bay1000.beside110(S,tool,v.x,v.y))
  if not ok then msg=why or msg end
 end
 if p.sku and shadetree_parts120 then shadetree_parts120.reconcile(d,S) end
 S.wake10=true;S.visualChange=true
 sounds("click")
 return true,msg
end
function M.hint(S,id)
 local v=S.data.bay1000.items[id]
 local o=v and v.box170 and M.order(S.data,v.box170)
 if not o then return end
 local n=#o.pieces
 local list=n.." "..(n==1 and "piece" or "pieces")
 if o.open then return M.title(o),"E   Lift out "..piece186(o).label.."    /    "..(n>1 and "Scroll   Other pieces" or "Scroll up   Close").."    /    "..list end
 return M.title(o),"E   Carry box    /    Scroll down   Open    /    "..list
end
-- Hands-free labels at the pallet, so the player can read orders on approach.
function M.draw(S)
 local s=S.data.delivery170
 if not s or not debugDrawer or not debugDrawer.drawTextAdvanced or not S.centre then return end
 local eye=core_camera.getPosition()
 local base=S.centre+S.rot*vec3(M.origin.x,M.origin.y,M.origin.z)
 if (base-eye):length()>7 then return end
 local items=S.data.bay1000 and S.data.bay1000.items or {}
 local waiting=0
 for _,o in ipairs(s.orders) do
  local v=o.box and items[o.box]
  if v and not v.haul390 and o.box~=S.grip10 then
   local p=S.centre+S.rot*vec3(v.x,v.y,v.z+v.h+.08)
   if (p-eye):length()<4 then debugDrawer:drawTextAdvanced(p,"ST-"..o.id.."   "..name(o),ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,210)) end
  elseif not o.box and not o.hold510 then waiting=waiting+1 end
 end
 if waiting>0 then
  debugDrawer:drawTextAdvanced(base+vec3(0,0,.6),"DELIVERIES   /   "..waiting.." on the way   /   Laptop for ETA",ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,210))
 end
end
-- One record per paid order. Redirecting a parcel changes its destination
-- in place, including when requested during checkout on a stand engine.
local function canHold(d,o)
 return o and not o.hold510 and parcel(o) and now(d)<o.at
    and getCurrentLevelIdentifier and (getCurrentLevelIdentifier() or ""):lower()=="west_coast_usa"
end
function M.hold514(d,id)
 local o=M.order(d,id)
 if not canHold(d,o) then return false,"Pickup unavailable. Check the order again." end
 o.hold510=true
 return true,"ST-"..id.." held at the blue counter at Alder Auto Parts"
end
local function contents(o)
 local labels,counts={},{}
 for _,p in ipairs(o.pieces) do
  if not counts[p.label] then labels[#labels+1]=p.label end
  counts[p.label]=(counts[p.label] or 0)+1
 end
 local lines={}
 for _,label in ipairs(labels) do
  lines[#lines+1]=counts[label].." × "..label
 end
 return lines
end
function M.rows(d)
 local s=d.delivery170
 local rows={}
 for _,o in ipairs(s and s.orders or {}) do
  local where,action,method
  local tip="Your order will arrive on the pallet outside between the garage doors."
  local pickup=canHold(d,o)
  if o.hold510 then
   where="Pickup at Alder Auto Parts"
   tip="Drive to the blue counter. Press E on the box, then E at your open trunk or the shop pickup."
   action,method="Resume delivery","resume514"
  elseif o.box then
   local v=d.bay1000 and d.bay1000.items[o.box]
   local onPallet=v and math.abs(v.x-M.origin.x)<M.pallet.w*.5+.6 and math.abs(v.y-M.origin.y)<M.pallet.l*.5+.6
   where=(onPallet and "On the pallet outside between the garage doors" or "In the bay")..(o.open and "   /   Open" or "")
   tip=o.open and "Press E to take out a part." or "Scroll down on the box to open it."
   if v and v.haul390 then where="In pickup bed";tip="At home, step out and press E on the box in the bed." end
   if v and v.trunk170 then where="In the trunk";tip="Open the trunk and press E on the box." end
  else
   local text=eta(d,o)
   where="ETA "..text..(clock() and "   /   "..clock().label({business={time600={minute=o.at}}}) or "")
   if clock() then action,method="Skip to arrival","skip514" end
   if pickup then tip=tip.." Switch to pickup at no extra charge." end
   if now(d)>=o.at then
    where="Ready to unload   /   Clear space on the outside pallet"
    tip="Check the pallet between the garage doors. Leave room for the delivery."
    action,method,pickup=nil,nil,nil
   end
  end
  rows[#rows+1]={name=M.title(o),spec=where,tip=tip,action=action,id=o.id,lines=contents(o),
                 canHold514=pickup or nil,method514=method}
 end
 if #rows==0 then rows[1]={name="No orders on the way",spec="Order parts from the shop pages",tip="Physical parts arrive by truck "..M.minutes.." shop minutes after ordering, on the pallet outside between the garage doors."} end
 return rows
end
function M.buy(d,i)
 local r=M.rows(d)[i]
 local o=r and r.id and M.order(d,r.id)
 if not o then return false,"No order selected" end
 if o.box or not r.action then return true,M.title(o).."   /   "..r.spec end
 if o.hold510 then
  o.hold510=nil
  return true,"ST-"..o.id.."   /   Home delivery resumed   /   ETA "..eta(d,o)
 end
 local c=clock()
 if not c then return false,"Shop clock unavailable" end
 local _,m=eta(d,o)
 local ok,msg=c.skip(d,m/60)
 if not ok then return false,msg end
 return true,M.title(o).."   /   Arrives "..msg
end
-- Next arrival in hours, for any clock page that wants a quick skip.
function M.next(d)
 local s=d.delivery170
 local t,best=now(d)
 for _,o in ipairs(s and s.orders or {}) do if not o.box and not o.hold510 and #o.pieces>0 then best=math.min(best or o.at,o.at) end end
 return best and math.max(0,best-t)/60
end
function M.status(d,sku)
 local s=d.delivery170
 if not s then return end
 local o=piece(s,sku)
 if not o then return end
 if o.hold510 then return "Held at Alder Auto Parts   /   ST-"..o.id end
 if o.box then
  local v=d.bay1000 and d.bay1000.items[o.box]
  if v and v.haul390 then return "In pickup bed   /   ST-"..o.id end
  if v and v.trunk170 then return "In the trunk   /   ST-"..o.id end
  return "In delivery box ST-"..o.id
 end
 return "Arrives in "..eta(d,o)
end
return M
