-- Physical spare parts. The same item travels through the parcel, hand,
-- floor and vehicle. The ticket owns removed originals until handoff.
local F={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local sockets={
 -- 1.8.0: everything a wreck can break can be bought again, one at a time.
 oilPan={"sump","Oil pan","bottom",64,"Stamped steel   /   353"},
 oilPan2={"sump","Baffled oil pan","bottom",189,"Trap doors   /   windage tray   /   5 qt"},
 mountL={"mountL180","Left engine mount","bottom",24,"Rubber and steel   /   353"},
 mountR={"mountR180","Right engine mount","bottom",24,"Rubber and steel   /   353"},
 alt={"auxAlternator","Alternator","electric",89,"Factory   /   belt drive"},
 fan={"auxFan","Fixed fan","cooling",62,"Factory   /   5 blades"},
 fan2={"auxClutch","Clutch fan","cooling",126,"Thermal clutch   /   7 blades"},
 battery2={"m4battery2","High reserve battery","electric",155,"80 Ah"},
 radiator2={"m4radiator2","Aluminum radiator","cooling",275,"Twin row"},
 radiator4={"m4radiator4","Competition radiator","cooling",545,"High-density core"},
 battery={"m4battery1","Group 24 battery","electric",118,"Factory 55 Ah"},
 radiator={"m4radiator1","Copper / brass radiator","cooling",189,"Complete factory radiator"},
 belt={"auxBelt","Alternator drive belt","electric",28,"Outer V-belt   /   crank to alternator"},
 pumpBelt={"belt","V-belt for water pump and fan","cooling",28,"Inner V-belt   /   crank to pump and fan"},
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
for _,k in ipairs({"oilPan","mountL","mountR","alt","fan","fan2","battery2","radiator2","radiator4"}) do
 catalog[#catalog+1]={kind=k,name=sockets[k][2]}
end
-- A second upgrade is only offered as a spare. The first comes with its row.
local function spared(d,k)
 local a,s=d.aux and d.aux.paid or {},d.systems and d.systems.paid or {}
 if k=="fan2" then return a.auxClutch==true end
 if k=="battery2" then return s.battery==true end
 if k=="radiator2" then return s.radiator==true end
 if k=="radiator4" then return s.raceRadiator==true end
 return true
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
  or p.hurt180~=nil and (not numeric(p.hurt180,100) or p.hurt180==0)
  or p.bend180~=nil and (type(p.bend180)~="string" or #p.bend180>600000)
  or p.takeoff142~=nil and (p.takeoff142~=true or p.owner or p.refund or p.parcel)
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
local air142={"bayAir090","bayAir142_2","bayAir142_3","bayAir142_4"}
function F.cleaner142(job)
 -- Respect an original assembly already handled on an older ticket.
 local old=job and job.engine090 and job.engine090.cleaner142
 if old then
  for _,m in ipairs(air142) do if m==old then return m end end
 end
 local f=job and job.look142
 return type(f)=="table" and air142[f.air] or air142[1]
end
local function part(d,k,i,w,n,job)
 local v
 if gear[k] then
  v=shadetree_running600.item090(k,i,1)
  if n then v.run500,v.drive240=nil,nil end
 else
  local info=sockets[k]
  v=shadetree_bay1000.item120(k=="cleaner" and F.cleaner142(job) or info[1],info[2])
  if k=="belt" or k=="pumpBelt" then v.material="rubber" end
  if k=="carb" then v.info={} end
 end
 return F.record(d,v,k,i,w,n)
end
local copy140={
 oilPan="One stock pan for the 353 with its drain plug. Gasket and oil sold separately.",
 mountL="One rubber mount for the left side of the 353. Engine must be carried by the jack or the crane while it is changed.",
 mountR="One rubber mount for the right side of the 353. Engine must be carried by the jack or the crane while it is changed.",
 alt="One alternator with bracket. Belt sold separately.",
 fan="One five-blade fan for the water pump hub. Belt sold separately.",
 fan2="One spare clutch fan for the water pump hub.",
 battery2="One spare 80 Ah battery. Cables sold separately.",
 radiator2="One spare aluminum radiator with tanks and core. Hoses sold separately.",
 radiator4="One spare competition radiator with tanks and core. Hoses sold separately.",
 belt="One outer rubber V-belt. Drives the alternator from the crankshaft. Inner fan belt sold separately.",
 pumpBelt="One inner V-belt for the 353. Drives the water pump and mechanical fan from the crankshaft. Pump sold separately.",
 battery="One 55 Ah starting battery for the factory tray or trunk kit. Cables sold separately.",
 ground="One negative lead from the battery to the engine block. Includes the terminal clamp.",
 positive="One positive lead from the battery to the junction post. Includes the terminal clamp.",
 radiator="One complete stock radiator with tanks and core. Hoses and fan sold separately.",
 plug="Eight individual spark plugs for the 353 V8. Leads sold separately.",
 carb="One 350 cfm two-barrel carburetor for the stock iron intake. Air cleaner sold separately.",
 oilCan="One full-flow spin-on filter for the 353 oil circuit. Engine oil sold separately.",
 disc="One solid front rotor for the factory single-piston caliper. Pads sold separately.",
 pad="One corner set of factory friction pads. Rotor and caliper sold separately.",
 drum="One stock rear drum. Shoes and wheel cylinder sold separately.",
 shoe="One corner set of lined brake shoes for a stock rear drum. Drum sold separately.",
 shock="One standard front damper to control suspension travel. Coil spring sold separately.",
 rearShock="One standard rear damper for leaf springs. Spring sold separately.",
 hub="One front hub with a bearing. Rotor and wheel sold separately.",
 caliper="One single-piston caliper with slides for the stock solid rotor. Pads sold separately.",
 tie="One tie rod connects the steering linkage to the spindle. Match the side before ordering.",
 hose="One flexible hydraulic line to the front caliper. Brake fluid sold separately."
}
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
   tip=copy140[k] or tip,
   hide180=not spared(d,k) or nil,
   action=price and "Deliver" or "Locked",department=category,spare090=true,alder510=price and alder}
 end
 return rows
end
function F.trayRows(d)
 if not shadetree_coach600 or not shadetree_bay1000 or not shadetree_delivery170 or not d.bay1000 then return {} end
 local a=d.vehicle600
 local owned=a and a.owned and a.owned.cell160
 return {{name="Trunk battery kit",spec=a and a.rear160 and "Installed" or owned and "Ordered" or "Prewired tray",
  tip="One prewired tray for the right trunk rails. Relocates the starting battery behind the rear axle. Battery sold separately.",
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
 return true,shadetree_delivery170.title(o).."   /   See Coming to you on the laptop"
end
-- The pan that used to be a menu choice becomes a real one on the shelf.
function F.migrate180(d)
 local t=shadetree_trackheat900
 if not t or not t.migrate180 or not d.bay1000 then return end
 t.migrate180(d)
 local r=d.business and d.business.trackheat900
 if type(r)~="table" or not r.shelf180 then return end
 local v=part(d,r.shelf180,nil,0)
 if not shadetree_bay1000.recover120(d.bay1000,v) then return end
 d.bay1000.items[shadetree_bay1000.key170(d.bay1000)]=v
 r.shelf180=nil
end
-- A pan or mount off a yard car. It holds, and it looks its age.
function F.yard180(d,k,w)
 local v=part(d,k,nil,0)
 v.part090.hurt180=cond180.yard(w)
 return v
end
function F.shelve180(d,v)
 local b=d.bay1000
 if shadetree_bay1000.recover120(b,v) then b.items[shadetree_bay1000.key170(b)]=v
 else shadetree_delivery170.ship(d,v).at=0 end
end
function F.buyTray(d)
 local a=shadetree_coach600.ensure(d)
 if a.owned.cell160 then return false,a.rear160 and "In trunk" or "On its way or on the loose tray" end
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
  local bay=shadetree_parts120 and shadetree_parts120.bay186
  local why=bay and bay.block(d,"tray")
  if why then return false,why end
  local unit=part(d,"tray160",nil,0)
  unit.part090=a.tray090 or unit.part090
  local ok,msg=shadetree_bay1000.carry340(S,nil,unit,4)
  if ok then a.tray090,a.rear160,a.trayOrder090=nil,nil,true;if bay then bay.fitted(d,"tray",false) end end
  return ok,msg
 end
 if not v or not v.part090 or v.part090.kind~="tray160" then return false,"Bring the prewired tray to the rails" end
 if not apply then return true,"E   Fit tray and run leads" end
 F.fitted(v)
 a.tray090,a.rear160=v.part090,true
 if shadetree_parts120 and shadetree_parts120.bay186 then shadetree_parts120.bay186.fitted(d,"tray",true) end
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true
 return true,"Tray on the rails   /   Four bolts, 1/2 in"
end
function F.buy(d,index)
 local row=F.rows(d)[index]
 if not row or not row.price or row.hide180 then return false,"Choose an available part" end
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
 return true,shadetree_delivery170.title(o).."   /   See Coming to you on the laptop"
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
 local v=original or part(S.data,k,i,w,n,S.job)
 local ok,msg=shadetree_bay1000.carry340(S,nil,v,gear[k] and i or nil)
 if not ok then return false,msg end
 S.visualChange=true
 return true,v
end
local function held(S)
 return S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
end
local systems={belt="pumpBelt",m4battery1="battery",m4radiator1="radiator",auxBelt="belt",
 m4battery2="battery2",m4radiator2="radiator2",m4radiator4="radiator4",
 auxAlternator="alt",auxFan="fan",auxClutch="fan2",mountL180="mountL",mountR180="mountR"}
-- One more of a part that is already on the car or on the shelf. It comes as a
-- loose spare with its own record, like the stock spares above.
-- unit = {model, name, price}
local again={
 auxStarter={"auxStarter","Starter motor",96},auxAlternator={"auxAlternator","Alternator",89},
 auxFan={"auxFan","Fixed fan",62},auxClutch={"auxClutch","Clutch fan",126},
 auxPulley={"auxPulley","Steel pulley",48},auxRace={"auxRace","Underdrive pulley",89},
 auxPump={"auxPump","Fuel pump",45},auxFuel={"auxFuel","Street fuel pump",105},
 auxIron1={"auxIronLeft","Cast manifold   /   Bank 1",60},auxIron2={"auxIron","Cast manifold   /   Bank 2",60},
 auxShort1={"auxShortLeft","Shorty header   /   Bank 1",123},auxShort2={"auxShort","Shorty header   /   Bank 2",122},
 auxLong1={"auxLongLeft","Long tube header   /   Bank 1",218},auxLong2={"auxLong","Long tube header   /   Bank 2",217},
 m4battery1={"m4battery1","Group 24 battery",118},m4battery2={"m4battery2","High reserve battery",155},
 m4radiator1={"m4radiator1","Copper / brass radiator",189},m4radiator2={"m4radiator2","Aluminum radiator",275},
 m4radiator4={"m4radiator4","Competition radiator",545},
 m4thermostat1={"m4thermostat1","Factory thermostat",19},m4thermostat2={"m4thermostat2","Street thermostat",29},
 m4electricFan2={"m4electricFan2","Electric pusher fan",138},m4electricPump2={"m4electricPump2","Electric booster",169},
 m4fuelFilter1={"m4fuelFilter1","Factory fuel filter",22},m4fuelFilter2={"m4fuelFilter2","High flow filter",34},
 m4regulator1={"m4regulator1","Factory regulator",38},m4regulator2={"m4regulator2","Adjustable regulator",74},
 efiPump={"efiPump120","Redline HP electric pump",209},efiFilter={"efiFilter120","Redline EFI filter",48},
 efiReg={"efiReg120","Redline return regulator",109},efiHarness={"efiHarness120","Redline engine harness",79},
 efiO2={"efiO2120","Redline wideband O2",95},efiScreen={"efiScreen120","Redline handheld controller",139},
 efiRacePump={"efiRacePump120","Redline race EFI pump",389},efiRacePack={"efiRacePack120","Redline 4 x 150 injector kit",499},
 streetSpacer={"spacer120","Canyon open spacer",59},streetCoil={"coil120","Summit Valley HE coil",85},
 turboHot130={"turboHot130","Collector bridge + 44 mm wastegate",480},turbo62130={"turbo62130","Apex 62 street turbo",890},
 turbo76130={"turbo76130","Apex 76 street/strip turbo",1250},turbo88130={"turbo88130","Apex 88 race turbo",1695},
 turboDrain130={"turboDrain130","Braided oil supply and return",79},turboDump130={"turboDump130","Stainless turbo downpipe",215},
 turboCool130={"turboCool130","Water-to-air charge cooler and hat",625},turboValve130={"turboValve130","Piston blow-off valve",119},
 turboDial130={"turboDial130","Gate controller",185},
 p9rocker2={"rocker","Rocker set   /   1.60 roller",242},p9rocker3={"rocker","Rocker set   /   1.70 roller",285},
 p9spring2={"spring","Spring set   /   135 lb dual",185},p9spring3={"spring","Spring set   /   165 lb race",259},
 p9rod2={"conrod","Rod set   /   Forged I-beam",525},p9rod3={"conrod","Rod set   /   Light H-beam",810},
 p9piston2={"piston","Piston set   /   Forged flat",574},p9piston3={"piston","Piston set   /   Forged dish",621},
 p9gasket2={"headSeal","Gasket pair   /   .027 steel",94},p9gasket3={"headSeal","Gasket pair   /   .055 steel",121},
 p9runner2={"inlet9002","Runner insert   /   Long",178},p9runner3={"inlet9002","Runner insert   /   Short",225},
 p9collector2={"header","Collector pair   /   2.5 in merge",110},p9collector3={"header","Collector pair   /   3.5 in race",145}
}
for key,r in pairs(again) do
 if not systems[key] then systems[key]=key;sockets[key]={r[1],r[2],"",r[3]} end
end
-- What one listing ships. Loose carburetor bodies and air filters are ordinary bench parts.
local lots={auxIron={"auxIron1","auxIron2"},auxShort={"auxShort1","auxShort2"},auxLong={"auxLong1","auxLong2"}}
local bench186={efiBody={"quad",11,1089},streetCotton={"filter",2,45},streetRace={"filter",3,69}}
local function lot(key)
 if type(key)~="string" then return end
 local set=lots[key] or lots[key:match("^(aux%a+)[12]$") or ""]
 if set then return set end
 return again[key] and {key}
end
-- The listing keeps saying where yours is. The button sells you another one.
function F.again(d,row)
 local key=row.part120
 if row.price or not key or row.action=="Locked" or not d.bay1000 or not shadetree_delivery170 or not shadetree_parts120 then return end
 local price=bench186[key] and bench186[key][3]
 if not price then
  local set=lot(key)
  if not set then return end
  price=0
  for _,k in ipairs(set) do price=price+again[k][3] end
 end
 row.price,row.action,row.again186=price,"Order",true
end
function F.orderAgain(d,row)
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<row.price then return false,"Not enough cash" end
 if d.delivery170 and #d.delivery170.orders>=99 then return false,"Collect existing orders first" end
 local loose=bench186[row.part120]
 local said
 if loose then
  local ok,msg=shadetree_bay1000.deliver120(d,loose[1],row.mesh,row.name,loose[2])
  if not ok then return false,msg end
  said=msg
 else
  for _,k in ipairs(lot(row.part120)) do
   local v=part(d,systems[k],nil,0)
   v.part090.refund=b.economy and again[k][3] or nil
   local o=shadetree_delivery170.ship(d,v)
   if not o then return false,"Delivery unavailable   /   No charge" end
   said=said or shadetree_delivery170.title(o).."   /   See Coming to you on the laptop"
  end
 end
 shadetree_business.post700(d,b,row.name,-row.price)
 return true,said
end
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
-- Transfer only failed originals on a completed repair. Release the existing
-- object in place, preserving its serial, wear and any bench work.
local function release142(v,p)
 if p and p.kind~="cleaner" and p.kind~="pumpFan" and (p.wear>=65 or p.kind=="battery" and (p.charge or 100)<25) then
  p.owner,p.refund,p.invoice090,p.parcel=nil,nil,nil,nil
  p.takeoff142=true
  if gear[p.kind] then
   v.run500,v.drive240=p.kind..p.corner,"run_"..p.kind.."1"
  elseif p.kind=="carb" then
   -- Restore the loose two-barrel mount. The original bowl record keeps
   -- sediment and jet condition separate from casting wear.
   v.key="carb"
   v.info=v.info or {}
   local body=v.info.cb065
   v.info.owned={serial=shadetree_assembly.defs.carb.serial,condition=100-math.floor(body and body.bodyWear080 or 0),jet=2}
  elseif p.kind=="battery" and not p.charge then
   p.charge=9
  end
  return true
 end
 local r=v.cb065
 if r and r.w>=55 then r.owner090,r.paid093=nil,nil;return true end
end
function F.finish(d,j,S,completed)
 S=S or shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 local kept={}
 local function clear(x)
  if not x or not x.bay1000 then return end
  for id,v in pairs(x.bay1000.items) do
   local p=v.part090 or v.trim090
   if p and p.owner==j.n or v.cb065 and v.cb065.owner090==j.n then
    if completed and release142(v,v.part090) then
     kept[(v.part090 or v.cb065).tag]=true
    else x.bay1000.items[id]=nil end
   end
  end
 end
 clear(d)
 if S and S.data and (S.data==d or S.primary1000==d) then
  if S.data~=d then clear(S.data) end
  if S.grip10 and S.data.bay1000 and not S.data.bay1000.items[S.grip10] then
   S.grip10,S.core510,S.dirtyBench1000=nil,nil,true
  end
 end
 local count=0
 for _ in pairs(kept) do count=count+1 end
 return count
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
 if v.part090 then v.part090.refund=nil;v.part090.parcel=nil;v.part090.invoice090=nil;v.part090.takeoff142=nil end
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
 local unit=cond180.skus[k]
 if unit then p.hurt180=cond180.hurt(d,unit) end
 local core=k and k:match("^m4radiator(%d)$")
 if k and k:match("^m4fuelFilter") then
  p.wear=d.systems and d.systems.clog or p.wear
 elseif k=="m4battery1" or k=="m4battery2" then
  local levels=d.systems and d.systems.values120
  p.charge=levels and levels[k] or p.charge or 100
 elseif core then
  local cooling=shadetree_systems and shadetree_systems.cool550
  p.wear=cooling and cooling.wear(d,"radiator",tonumber(core)) or p.wear
 end
end
-- What happened to a unit goes with it when another one takes over its place.
function F.clear180(d,k)
 local unit=cond180.skus[k]
 if unit then cond180.set(d,unit,nil) end
 if d.systems and k:match("^m4fuelFilter") then d.systems.clog=0 end
 local core=k:match("^m4radiator(%d)$")
 if core and shadetree_systems and shadetree_systems.cool550 then shadetree_systems.cool550.seed(d,"radiator",0,tonumber(core)) end
end
function F.releaseUnit(d,v)
 local b=d.bay1000
 local k=v.sku120
 if not systems[k] then return end
 b.issued090=b.issued090 or {}
 b.issued090[k]=true
 if not v.part090 then F.record(d,v,systems[k],nil,0) end
 sync(d,v,k)
 F.clear180(d,k)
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
 -- A unit that already owns this place never lost its record.
 if v.sku120==k then return end
 F.clear180(d,k)
 local unit,core=cond180.skus[k],k:match("^m4radiator(%d)$")
 if d.systems and k:match("^m4fuelFilter") then d.systems.clog=math.min(95,v.part090.wear or 0) end
 if unit and v.part090.hurt180 then cond180.set(d,unit,v.part090.hurt180) end
 if core and shadetree_systems.cool550 then shadetree_systems.cool550.seed(d,"radiator",v.part090.wear,tonumber(core)) end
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
 if p.kind=="oilPan" or p.kind=="oilPan2" then
  if shadetree_bay1000.pan180 then return shadetree_bay1000.pan180(S,o,eye,f,apply) end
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
  if s.links[k] or s.terminal142 and s.terminal142[k] then return false,"Take the old clamp off its post first" end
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
 local id=systems[p.kind]==p.kind and p.kind or sockets[p.kind] and sockets[p.kind][1]
 local set,n=p.kind:match("^p9(%a+)(%d)$")
 if set and S.data.performance then S.data.performance.owned[set..n]=true end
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
