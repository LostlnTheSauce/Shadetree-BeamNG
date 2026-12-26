-- Physical spare parts. The same item travels through the parcel, hand,
-- floor and vehicle. The ticket owns removed originals until handoff.
local F={}
local sockets={
 battery={"m4battery1","Group 24 battery","electric",118,"Factory 55 Ah"},
 radiator={"m4radiator1","Copper / brass radiator","cooling",189,"Complete factory radiator"},
 belt={"auxBelt","Alternator drive belt","electric",28,"Outer V-belt   /   crank to alternator"},
 pumpBelt={"belt","Water pump V-belt","cooling",28,"Inner V-belt   /   crank to pump and fan"},
 pumpFan={"auxFan","Mechanical fan"},
 ground={"free130ground","Battery ground strap","electric",9,"Negative terminal to engine block"},
 positive={"free130positive","Positive battery cable","electric",14,"Positive terminal to junction post"},
 plug={"plug","Spark plug","electric",24,"Eight plugs, individually packed"},
 cleaner={"bayAir090","Air cleaner"},
 oilCan={"oilFilter","Spin-on oil filter","bottom",8,"353   /   Full-flow filter"},
 tray160={"trayBase160","Trunk battery kit","electric",195},
 fuelElement={"m4fuelFilter1","Fuel filter element","fuel",12},
 spentFilter={"wear513FilterDirty","Used fuel filter element"},
 carb={"carb","Factory two-barrel carburetor","carb",nil,"2V   /   Stock intake"}
}
local corners={"Front left","Front right","Rear left","Rear right"}
local catalog={}
local groups={
 {"disc","brake rotor",1},{"pad","brake pads",1},{"drum","brake drum",3},{"shoe","brake shoes",3},
 {"shock","shock absorber",1},{"rearShock","shock absorber",3},{"hub","hub and bearing",1},
 {"caliper","brake caliper with slides",1},{"tie","tie rod",1},{"hose","brake hose",1}
}
local gear={}
for _,group in ipairs(groups) do
 local k,first=group[1],group[3]
 gear[k]=first
 for i=first,first+1 do
  catalog[#catalog+1]={kind=k,corner=i,name=corners[i].." "..group[2]}
 end
end
for _,k in ipairs({"belt","ground","battery","radiator","plug","carb","oilCan","pumpBelt","positive"}) do
 catalog[#catalog+1]={kind=k,name=k=="plug" and "Spark plugs   /   Set of eight" or sockets[k][2]}
end
local function ticket(d)
 return d.business and d.business.service600 and d.business.service600.job
end
local function current(S)
 local j=ticket(S.data)
 if j and (not S.job or S.job.ticket==j.n) then return j.n end
end
local function cornerOK(k,i)
 if gear[k] then return i==gear[k] or i==gear[k]+1 end
 if k=="plug" then return type(i)=="number" and i%1==0 and i>=1 and i<=8 end
 return sockets[k]~=nil
end
local function numeric(x,max)
 return type(x)=="number" and x>=0 and x<=max
end
local function identity(d)
 local b=shadetree_bay1000.bag120(d)
 -- Reserve a normal bay ID even for a unit still in an unopened parcel.
 return tostring(d.serial or 0).."-S"..shadetree_bay1000.key170(b)
end
function F.record(d,v,k,i,w,owner,tag)
 local id=tag or identity(d)
 v.part090={kind=k,corner=i,wear=w or 0,owner=owner,serial=id,tag=id}
 return v
end
function F.validPart(v,seen)
 if type(v)~="table" then return false end
 local p=v.part090
 if p==nil then
  if seen and type(v.repair510)=="table" and v.repair510.tag then
   if seen[v.repair510.tag] then return false end
   seen[v.repair510.tag]=true
  end
  return true
 end
 if type(p)~="table" or type(p.kind)~="string" or #p.kind>30
  or type(p.serial)~="string" or #p.serial==0 or #p.serial>64 or p.serial~=p.tag
  or not numeric(p.wear,100) or p.charge~=nil and not numeric(p.charge,100)
  or p.parcel~=nil and p.parcel~=true or p.refund~=nil and (not numeric(p.refund,10000) or p.refund%1~=0 or p.owner)
  or p.invoice090~=nil and (not numeric(p.invoice090,10000) or p.invoice090%1~=0 or p.invoice090<=0
    or p.refund or p.owner and not (p.kind=="hub" and p.pressed))
  or p.owner~=nil and (not numeric(p.owner,2147483647) or p.owner%1~=0)
  or p.corner~=nil and (not numeric(p.corner,8) or p.corner%1~=0)
  or gear[p.kind] and not cornerOK(p.kind,p.corner)
  or p.owner and (not (gear[p.kind] or sockets[p.kind]) or v.drive240 or v.run500 or v.sku120 or v.source or v.minor or v.repair510 or v.key)
  or not sockets[p.kind] and not v.run500 and not gear[p.kind] then return false end
 if p.sample then
  if p.kind~="oilCan" or type(p.sample)~="table" or type(p.sample.cut)~="boolean" or p.refund then return false end
  for _,k in ipairs({"w","t","s","a"}) do if not numeric(p.sample[k],1) then return false end end
 end
 if seen then
  if seen[p.serial] then return false end
  seen[p.serial]=true
 end
 return true
end
function F.wear(v)
 return v and (v.part090 and v.part090.wear or v.repair510 and v.repair510.w) or 0
end
-- Seat validation shares the same identity table as the loose inventory
-- and parcels, including an ordinary spark plug fitted to a customer car.
function F.validSeats(d,seen)
 if d.business~=nil and (type(d.business)~="table" or d.business.service600~=nil and type(d.business.service600)~="table")
  or d.vehicle600~=nil and type(d.vehicle600)~="table"
  or d.bottom~=nil and type(d.bottom)~="table"
  or d.bay1000~=nil and (type(d.bay1000)~="table" or d.bay1000.items~=nil and type(d.bay1000.items)~="table") then return false end
 local j=ticket(d)
 local function seats(parts)
  if type(parts)~="table" then return false end
  for _,v in pairs(parts) do
   if v~=false and (not F.validPart(v,seen) or not v.part090 or v.part090.refund
    or v.part090.owner and v.part090.owner~=j.n) then return false end
  end
  return true
 end
 if type(j)=="table" then
  if j.engine090 and not (type(j.engine090)=="table" and seats(j.engine090.installed)) then return false end
  if j.running090 then
   if type(j.running090)~="table" then return false end
   for _,c in pairs(j.running090) do if type(c)~="table" or not seats(c.parts) then return false end end
  end
 end
 local b=d.bay1000
 local c=d.business and d.business.service600
 if c and c.cars093 and shadetree_service600 and shadetree_service600.validSeats093 and not shadetree_service600.validSeats093(c,seen) then return false end
 if b then
  for _,v in pairs(b.items or {}) do
   local tag=type(v)=="table" and v.part090
   if type(tag)=="table" and tag.owner and (type(j)~="table" or tag.owner~=j.n) then return false end
  end
 end
 local can=d.bottom and d.bottom.oil090
 if can and (type(can)~="table" or can.kind~="oilCan" or can.owner or can.refund or not d.bottom.filter
  or not F.validPart({part090=can},seen) or can.sample and can.sample.cut) then return false end
 if b and b.carb090 and not F.validPart({part090=b.carb090},seen) then return false end
 local r=d.vehicle600 and d.vehicle600.running
 local tray=d.vehicle600 and d.vehicle600.tray090
 if tray and (not d.vehicle600.rear160 or not F.validPart({part090=tray},seen) or tray.kind~="tray160" or tray.refund or tray.owner) then return false end
 for _,bag in pairs({bay=b,vehicle=r}) do
  if type(bag)~="table" then return false end
  if type(bag.mounted090)=="table" then
   for k,p in pairs(bag.mounted090) do if not F.validPart({part090=p,run500=bag==r and k or nil},seen) or p.owner or p.refund then return false end end
  end
 end
 return true
end
local function part(d,k,i,w,n)
 local v
 if gear[k] then
  v=shadetree_running600.item090(k,i,1)
  if n then v.run500,v.drive240=nil,nil end
 else
  local info=sockets[k]
  v=shadetree_bay1000.item120(info[1],info[2])
  if k=="belt" or k=="pumpBelt" then v.material="rubber" end
  if k=="carb" then v.info={} end
 end
 return F.record(d,v,k,i,w,n)
end
function F.rows(d)
 if not (shadetree_bay1000 and shadetree_delivery170 and shadetree_running600 and shadetree_running600.item090 and d.bay1000) then return {} end
 local rows={}
 local alder=getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil
 for index,r in ipairs(catalog) do
  local k=r.kind
  local p=sockets[k]
  local price,spec,mesh,category,tip
  if p then
   mesh,category,price,spec=p[1],p[3],p[4],p[5]
   if k=="carb" then price=shadetree_bay1000.stock090(k) end
   tip=(k=="ground" or k=="positive") and "Take the old clamp off its post, then fit the new cable in its place. " or "Fits the stock 353. "
  else
   local v,cost=shadetree_running600.item090(k,r.corner,1)
   mesh,category,price,spec=v.model,"chassis",math.ceil(cost/2),"OE   /   One corner"
   tip="One corner only. Check the side and axle. "
  end
  rows[index]={name=r.name,spec=spec,price=price,mesh=mesh,slot501=k,
   preview440=mesh:match("^r50_") and mesh or nil,
   tip=tip.."Delivery goes to the pallet between the garage doors. Return unused parts there with Alt I and E twice.",
   action=price and "Deliver" or "Locked",department=category,spare090=true,alder510=price and alder}
 end
 return rows
end
function F.trayRows(d)
 if not shadetree_coach600 or not shadetree_bay1000 or not shadetree_delivery170 or not d.bay1000 then return {} end
 local a=d.vehicle600
 local owned=a and a.owned and a.owned.cell160
 return {{name="Trunk battery kit",spec=a and a.rear160 and "Installed" or owned and "Ordered" or "Prewired tray",
  tip="Disconnect and lift the battery. Open the trunk. Carry the tray to the right rails before seating the battery.",
  price=owned and 0 or 195,mesh="trayBase160",action=owned and "Locate" or "Deliver",tray090=true,
  alder510=not owned and getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil}}
end
function F.orderUnit(d,k)
 local info=sockets[k]
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<info[4] then return false,"Insufficient funds" end
 if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
 local v=part(d,k,nil,0)
 v.part090.refund=b.economy and info[4] or nil
 local o=shadetree_delivery170.ship(d,v)
 if not o then return false,"Delivery unavailable   /   No charge" end
 shadetree_business.post700(d,b,info[2],-info[4])
 return true,shadetree_delivery170.title(o).."   /   Check Deliveries"
end
function F.buyTray(d)
 local a=shadetree_coach600.ensure(d)
 if a.owned.cell160 then return false,a.rear160 and "In trunk" or "Check Deliveries or the loose tray" end
 local ok,msg=F.orderUnit(d,"tray160")
 if ok then a.owned.cell160,a.trayOrder090=true,true end
 return ok,msg
end
function F.tray(S,v,apply)
 local d=S.data
 local a=d.vehicle600
 if not a.owned.cell160 then return false,"Order a trunk battery kit" end
 if a.rear160 then
  if v then return false,"Set down the part first" end
  if not apply then return true,"E   Lift tray and return leads to engine bay" end
  local unit=part(d,"tray160",nil,0)
  unit.part090=a.tray090 or unit.part090
  local ok,msg=shadetree_bay1000.carry340(S,nil,unit,4)
  if ok then a.tray090,a.rear160,a.trayOrder090=nil,nil,true end
  return ok,msg
 end
 if not v or not v.part090 or v.part090.kind~="tray160" then return false,"Bring the prewired tray to the rails" end
 if not apply then return true,"E   Fit tray and run leads" end
 F.fitted(v)
 a.tray090,a.rear160=v.part090,true
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true
 return true,"Tray fitted   /   Carry the battery here"
end
function F.buy(d,index)
 local row=F.rows(d)[index]
 if not row or not row.price then return false,"Choose an available part" end
 local r=catalog[index]
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<row.price then return false,"Not enough cash" end
 if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
 local o
 if r.kind=="carb" then
  local price,slot=shadetree_bay1000.stock090(r.kind)
  if not slot or price~=row.price then return false,"Refresh the listing" end
  return shadetree_bay1000.buy(d,slot)
 elseif r.kind=="plug" then
  local R=shadetree_parts and shadetree_parts.repair510
  if not R or not R.enabled(d,6) then return false,"Open the garage first" end
  local ok,msg=R.order(d,6,nil,8)
  if not ok then return false,msg end
  o=d.delivery170.orders[#d.delivery170.orders]
  if b.economy then
   for _,box in ipairs(o.pieces) do box.item.repair510.refund090=row.price/8 end
  end
 else
  local v=part(d,r.kind,r.corner,0)
  v.part090.parcel=true
  v.part090.refund=b.economy and row.price or nil
  o=shadetree_delivery170.ship(d,v)
  if not o then return false,"Delivery unavailable   /   No charge" end
 end
 o.title=row.name
 if b.economy then
  b.cash=b.cash-row.price
  table.insert(b.journal,1,{name=row.name,spec="ST-"..o.id.."   /   -$"..row.price,tip="Balance   $"..b.cash})
  if #b.journal>40 then table.remove(b.journal) end
 end
 return true,shadetree_delivery170.title(o).."   /   Check Deliveries"
end
-- Refit or replace. No charge or invisible inventory change at the vehicle.
function F.take(S,k,i,w,original)
 local n=current(S)
 if not n or not cornerOK(k,i) then return false,"Check the active ticket" end
 if S.grip10 or S.hand or S.carry then return false,"Set down the part first" end
 if original and (not original.part090 or original.part090.kind~=k or
    original.part090.owner and original.part090.owner~=n) then return false,"Check the fitted part" end
 for _,other in pairs(S.data.bay1000.items) do
  local p=other.part090
  if p and (original and p.serial==original.part090.serial or not original and p.owner==n and p.kind==k and p.corner==i) then
   return false,"Part is already loose"
  end
 end
 local v=original or part(S.data,k,i,w,n)
 local ok,msg=shadetree_bay1000.carry340(S,nil,v,gear[k] and i or nil)
 if not ok then return false,msg end
 S.visualChange=true
 return true,v
end
local function held(S)
 return S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
end
local systems={belt="pumpBelt",m4battery1="battery",m4radiator1="radiator",auxBelt="belt"}
function F.validUnits(b)
 if b.issuedCarb090~=nil and b.issuedCarb090~=true then return false end
 if b.carb090 and (not F.validPart({part090=b.carb090}) or b.carb090.kind~="carb" or b.carb090.owner or b.carb090.refund or b.issuedCarb090) then return false end
 if b.issued090~=nil and type(b.issued090)~="table" or b.mounted090~=nil and type(b.mounted090)~="table" then return false end
 for key,v in pairs(b.issued090 or {}) do
  if v~=true or not systems[key] or b.items["unit_"..key] then return false end
 end
 if not b.mounted090 then return true end
 local seen={}
 for _,v in pairs(b.items) do if not F.validPart(v,seen) then return false end end
 for key,p in pairs(b.mounted090 or {}) do
  if not systems[key] or not F.validPart({part090=p},seen) or p.owner or p.refund or p.kind~=systems[key] then return false end
 end
 return true
end
local function matches(v,k,i,n)
 if not v then return false,"Bring the part to the mount" end
 if v.press080 or v.service080 or v.haul390 or v.dock130 then return false,"Finish bench work and pick it up first" end
 local p=v.part090
 if p and p.owner and p.owner~=n then return false,"This belongs to another customer" end
 if k=="pumpFan" then return p and p.owner==n and p.kind==k or false,"Bring the customer fan" end
 if k=="cleaner" then return p and p.owner==n and p.kind==k or false,"Bring the original air cleaner" end
 if gear[k] then
  if p and p.kind==k and p.corner~=i then return false,"Check the side and axle" end
  if p and p.owner==n and p.kind==k then return true end
  return v.run500==k..i and v.drive240=="run_"..k.."1","Use the matching factory part for this corner"
 end
 if p and p.kind==k or k=="plug" and v.repair510 and v.repair510.sku==6 or systems[v.sku120]==k then return true end
 if k=="carb" and v.key=="carb" and not v.bundle and (not v.source or v.source=="carb") then return true end
 return false,"Check fit   /   "..sockets[k][2]
end
function F.match(S,k,i)
 local n=current(S)
 if not n or not cornerOK(k,i) then return false,"Check the active ticket" end
 local v=held(S)
 local repair=shadetree_parts and shadetree_parts.repair510
 if repair and repair.owner090 and repair.owner090(S.data,v) then return false,"Belongs to a customer engine" end
 local ok,msg=matches(v,k,i,n)
 if not ok then return false,msg end
 return true,v
end
function F.install(S,k,i)
 local ok,v=F.match(S,k,i)
 if not ok then return false,v end
 local d=S.data
 if k=="carb" and v.source then
  if v.source~="carb" or d.loc.carb~=-2 then return false,"Check the removed carburetor" end
  d.bay1000.issuedCarb090=true
  v.source=nil
 end
 if not v.part090 then
  local w=F.wear(v)
  if k=="carb" and v.info and v.info.owned then w=100-v.info.owned.condition end
  if gear[k] then
   local r=d.vehicle600 and d.vehicle600.running
   local key=v.run500..":1"
   if r and not r.fresh[key] then w=r.wear[key] or 0 end
  end
  F.record(d,v,k,i,w,nil,v.repair510 and v.repair510.tag)
 end
 if v.sku120 then F.releaseUnit(d,v) end
 if v.run500 then F.withdraw(d,v) end
 -- Only an actual purchase can be billed. An invoice allowance lives on
 -- the unit, so reinstalling it never adds a second line to the same job.
 local p=v.part090
 local price=p.invoice090 or p.refund or v.repair510 and v.repair510.refund090
 F.fitted(v)
 p.invoice090=price
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil
 S.visualChange,S.dirtyBench1000=true,true
 return true,v
end
function F.finish(d,j,S)
 S=S or shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 local function clear(x)
  if not x or not x.bay1000 then return end
  for id,v in pairs(x.bay1000.items) do
   local p=v.part090 or v.trim090
   if p and p.owner==j.n or v.cb065 and v.cb065.owner090==j.n then x.bay1000.items[id]=nil end
  end
 end
 clear(d)
 if S and S.data and (S.data==d or S.primary1000==d) then
  if S.data~=d then clear(S.data) end
  if S.grip10 and S.data.bay1000 and not S.data.bay1000.items[S.grip10] then
   S.grip10,S.core510,S.dirtyBench1000=nil,nil,true
  end
 end
end
-- A physical part can leave an older one-item-per-slot inventory. Remember
-- that its old permission to spawn on an empty mount has been spent.
function F.withdraw(d,v)
 if v.part090 and v.part090.parcel then return end
 local r=d.vehicle600 and d.vehicle600.running
 local n=v.drive240 and v.drive240:match("([1-8])$")
 if r and n and v.run500 then
  local id=v.run500..":"..n
  r.issued090=r.issued090 or {}
  r.issued090[id]=true
  r.fresh[id]=nil
 end
end
function F.fitted(v)
 if v.part090 then v.part090.refund=nil;v.part090.parcel=nil;v.part090.invoice090=nil end
 if v.repair510 then v.repair510.refund090=nil end
end
-- 0.80 marked an installed part as already traded when a new one was paid
-- for. Preserve both and leave the replacement unused wherever it was.
function F.legacy(d,slot,k,n)
 local function visit(v)
  if v and v.run500==slot and v.drive240=="run_"..k..n and not v.part090 then
   F.record(d,v,k,tonumber(slot:match("(%d)$")) or 0,0)
  end
 end
 for _,v in pairs(d.bay1000.items) do visit(v) end
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(order.pieces) do visit(piece.item) end
 end
end
function F.completeSet(d,sku,required)
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(o.pieces) do
   if piece.item and piece.item.drive240=="run_"..sku then return false end
  end
 end
 local slots={}
 local count=0
 for _,v in pairs(d.bay1000.items) do
  if v.drive240=="run_"..sku and v.run500 then
   if slots[v.run500] or v.part090 and v.part090.owner then return false end
   slots[v.run500]=true
   count=count+1
  end
 end
 return count==required
end
local function sync(d,v,k)
 local p=v.part090
 if k=="m4battery1" then
  local levels=d.systems and d.systems.values120
  p.charge=levels and levels[k] or p.charge or 100
 elseif k=="m4radiator1" then
  local impact=d.vehicle600 and d.vehicle600.impact410
  local cooling=shadetree_systems and shadetree_systems.cool550
  p.wear=impact and impact.cooling==1 and 100 or cooling and cooling.wear(d,"radiator",1) or p.wear
 end
end
function F.releaseUnit(d,v)
 local b=d.bay1000
 local k=v.sku120
 if not systems[k] then return end
 b.issued090=b.issued090 or {}
 b.issued090[k]=true
 if not v.part090 then F.record(d,v,systems[k],nil,0) end
 sync(d,v,k)
 if k=="m4radiator1" and shadetree_crash410 then
  local impact=d.vehicle600 and d.vehicle600.impact410
  if impact and impact.cooling==1 then shadetree_crash410.done(d,"cooling") end
 end
 v.sku120=nil
end
function F.mount(d,v,k)
 local b=d.bay1000
 if not systems[k] then return end
 if b.issued090 then b.issued090[k]=nil end
 if not v.part090 then F.record(d,v,systems[k],nil,0) end
 F.fitted(v)
 b.mounted090=b.mounted090 or {}
 b.mounted090[k]=v.part090
 if k=="m4radiator1" and shadetree_systems.cool550 then shadetree_systems.cool550.seed(d,"radiator",v.part090.wear,1) end
end
function F.detach(d,v)
 local b=d.bay1000
 local key=v.sku120
 local record=b.mounted090 and b.mounted090[key]
 if record then
  v.part090=record
  b.mounted090[key]=nil
  sync(d,v,key)
 elseif systems[key] then
  F.record(d,v,systems[key],nil,0)
  sync(d,v,key)
 end
end
-- Spares are ordinary loose units until they reach a project socket. A
-- pre-existing loose unit is retained on the floor after the swap.
function F.project(S,o,eye,f,apply)
 local p=o and o.part090
 if not p or p.owner or o.sku120 then return end
 if p.kind=="pumpBelt" then
  if shadetree_bay1000.pump091 then return shadetree_bay1000.pump091(S,o,eye,f,apply) end
  return
 end
 if p.kind=="ground" or p.kind=="positive" then
  local t=S.maintenanceTargets
  local k=p.kind
  local at=t and (t[k=="ground" and "clipGround130" or "clipPositive130"] or t[k])
  if not at then return end
  local v=at-eye
  local depth=v:dot(f)
  if depth<.02 or depth>2.25 or (v-f*depth):length()>.12 then return end
  local s=S.data.systems
  if not s or s.fitted.battery==0 then return false,"Fit the battery first" end
  if s.links[k] then return false,"Take the old clamp off its post first" end
  if not apply then return true,"E   Swap in "..o.label end
  local old=shadetree_systems.renew120(S.data,k,p.wear)
  if not old then return false,"Take the old clamp off its post first" end
  local used=part(S.data,k,nil,old)
  used.x,used.y,used.z=o.x,o.y,o.z
  S.data.bay1000.items[S.grip10]=used
  S.dirtyBench1000,S.visualChange=true,true
  return true,"New cable on   /   Old one in hand"
 end
 if p.kind=="fuelElement" then
  local _,why,r=shadetree_parts120.target(S,{sku120="m4fuelFilter1"},eye,f)
  if not r then return end
  if why then return false,why end
  local d=S.data
  local s=d.systems
  if not s or s.fitted.fuelFilter~=0 then return false,"Lift the fuel filter first" end
  if s.element then return false,"Fit the previous element first" end
  if not apply then return true,"E   Change fuel filter element" end
  local w=s.clog
  s.element=true
  local ok,msg=shadetree_systems.act(d,"fuelFilter",0)
  if not ok then s.element=false;return false,msg end
  local spent=part(d,"spentFilter",nil,w)
  if w>=70 then spent.model="wear513FilterBlocked" end
  spent.x,spent.y,spent.z=o.x,o.y,o.z
  d.bay1000.items[S.grip10]=spent
  S.dirtyBench1000=true
  return true,"Element replaced   /   Spent element in hand"
 end
 local id=sockets[p.kind] and sockets[p.kind][1]
 if not systems[id] or not shadetree_parts120 then return end
 local _,why,r=shadetree_parts120.target(S,{sku120=id},eye,f)
 if not r then return end
 if why then return false,why end
 if not apply then return true,"E   Fit "..o.label end
 return shadetree_parts120.spare090(S,r,o)
end
-- The pallet doubles as the return point. A refund consumes a real unused
-- unit in hand. No credit for handoffs, free stock, missing or fitted parts.
function F.refund(S,v,eye,f,apply)
 local p=v and v.part090
 local perf=S.data.performance
 local sku=v and v.sku120
 local spent=p and p.kind=="spentFilter" or v and v.coreSku090
 local kit=sku and perf and perf.receipts090 and perf.receipts090[sku]
 local core=sku=="p5bottle" and perf and perf.exchange090=="ordered" and not perf.bottle
 local full=sku=="p9exchange" and perf and perf.exchange090=="ordered" and perf.exchangePaid090
 local price=p and p.refund or v and v.repair510 and v.repair510.refund090 or kit or full
 if not core and not spent and (not price or not S.data.business.economy) or v~=held(S) then return end
 if v.press080 or v.service080 or v.haul390 or v.dock130 or not S.centre or not S.rot then return end
 local a=shadetree_delivery170.origin
 local r=S.centre+S.rot*vec3(a.x,a.y,a.z+.15)-eye
 local depth=r:dot(f)
 if depth<=0 or depth>=2.4 or (r-f*depth):length()>=.63 then return end
 if spent then
  if not S.inspect105 then
   if not apply then return true,"E   Set down   /   Hold Alt I to scrap" end
   return
  end
  if not apply then return true,v.coreSku090 and "E twice   /   Scrap old part" or "E twice   /   Scrap used element" end
  return shadetree_parts.repair510.recycle(S,v)
 end
 if not S.inspect105 then
  if not apply then return true,"E   Set down   /   Hold Alt I to return "..(core and "old bottle" or "$"..price) end
  return
 end
 local line=core and "Return old bottle for exchange" or (S.core510==v and "Confirm return" or "Return unused part").."   /   $"..price
 if not apply then return true,"E   "..line end
 if S.core510~=v then S.core510=v;return true,"E again   /   "..line end
 if core then
  perf.exchange090="returned"
  S.data.bay1000.items[S.grip10]=nil
  S.grip10=nil;S.core510=nil;S.dirtyBench1000=true
  return true,"Bottle returned   /   Fit the new bottle in the trunk"
 end
 local b=S.data.business
 if b.cash+price>2147483647 then return false,"Balance limit" end
 if full then perf.refill,perf.exchange090,perf.exchangePaid090=false,nil,nil end
 if p and p.kind=="tray160" then
  local a=S.data.vehicle600
  if not a or a.rear160 then return false,"Check the trunk tray" end
  a.owned.cell160,a.trayOrder090=nil,nil
 end
 if kit then
  local k,n=sku:match("^p9(%a+)(%d)$")
  if not k or perf.fitted[k]==tonumber(n) then return false,"Check current equipment" end
  perf.receipts090[sku]=nil
  perf.owned[k..n]=nil
  if perf.stage[k]==tonumber(n) then perf.stage[k]=perf.fitted[k] end
 end
 if v.run500 then F.withdraw(S.data,v) end
 S.data.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.core510=nil;S.dirtyBench1000=true
 b.cash=b.cash+price
 table.insert(b.journal,1,{name="Returned "..v.label,spec="+$"..price,tip="Balance   $"..b.cash})
 if #b.journal>40 then table.remove(b.journal) end
 return true,"Returned "..v.label.."   /   +$"..price
end
return F
