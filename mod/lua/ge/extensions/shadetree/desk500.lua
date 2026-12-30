local M={}
local store=extensions and require("stgStore140") or dofile("mod/lua/common/stgStore140.lua")
M.store140=store
local laptop=extensions and require("stgLaptop184") or dofile("mod/lua/common/stgLaptop184.lua")
M.laptop184=laptop
local spares=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
M.spares186=spares
-- The boards refresh expiring offers and reconcile missing engines when
-- opened. Preview them on private tickets so opening Home does neither.
local function copy511(v)
 if type(v)~="table" then return v end
 local t={}
 for key,value in pairs(v) do t[key]=copy511(value) end
 return t
end
local function preview511(d,stand)
 local b=d.business
 local x={serial=d.serial,meters806=d.meters806,service=d.service,rack={}}
 if not b then return x end
 x.business={seed=b.seed,rep500=b.rep500,economy=b.economy,careerSlot=b.careerSlot,
  cash=b.cash,mode=b.mode,journal={},runs=b.runs,time600=copy511(b.time600),career500=copy511(b.career500),service600=copy511(b.service600),visit184=b.visit184}
 -- Only customer engines need an assembly check. Do not copy the rest
 -- of the vehicle, its saved damage, the parts inventory or other builds.
 local wanted={}
 for _,jr in ipairs(b.career500 and b.career500.jobs or {}) do wanted[jr.serial]=true end
 if wanted[d.serial] then
  for k,v in pairs(d) do if k~="business" and k~="rack" and k~="vehicle600" then x[k]=copy511(v) end end
 end
 for _,e in ipairs(d.rack or {}) do
  if wanted[e.serial] then
   local engine=e
   if stand and stand.serial==e.serial then
    engine={}
    for k in pairs(e) do engine[k]=stand[k] end
   end
   x.rack[#x.rack+1]=copy511(engine)
  end
 end
 return x
end
function M.work511(d,stand)
 local out={stand=stand~=nil,standSerial=stand and stand.serial,offers={}}
 local preview=preview511(d,stand)
 local function board(key,app,provider,page)
  if not (provider and provider.rows) then return end
  local n=0
  for i,row in ipairs(provider.rows(preview,page)) do
   local card=row.work511
   if card and card.pay and n<3 then
    n=n+1
    out.offers[#out.offers+1]={app=app,row=i,name=card.name,detail=row.tip,pay=card.pay,range=card.range}
   elseif card and not card.pay then
    local active=out[key]
    if not active then active={count=0};out[key]=active end
    active.count=active.count+1
    local current=key=="engine" and stand and stand.serial
    if active.count==1 or current and card.serial==current or card.ready and not active.ready and (not current or current~=active.serial) then
     active.name,active.ready,active.row=card.name,card.ready==true,i
     active.serial,active.due,active.optional,active.say=card.serial,card.due,card.optional,card.say
    end
   end
  end
 end
 board("engine",4,shadetree_career500,4)
 board("service",19,shadetree_service600,1)
 if out.engine then
  local own=d.service and d.service.stage~="vehicle"
  out.engine.where=stand and stand.serial==out.engine.serial and "On the blue stand" or own and "On the rack. Your own engine has the stand." or "On the rack. Walk up to the blue stand to start on it."
 end
 return out
end
-- Newest valid quarter-mile trap speed and the axle it ran with.
local function lastTrap(d,box)
 local r=d.business and d.business.racing500
 local runs=type(r)=="table" and type(r.runs)=="table" and r.runs or {}
 for _,x in ipairs(runs) do
  local mph=type(x)=="table" and x.kind=="drag" and x.valid and (tonumber(x.quarterSpeed) or tonumber(x.mph))
  if mph and mph>0 and mph<=600 then
   local setup=type(x.setup)=="table" and x.setup or {}
   local line=tonumber(x.lineMph)
   local gear=setup.gearbox==box and tonumber(x.finishGear)
   return mph,tonumber(setup.ratio),line and line>0 and line<=600 and line or nil,gear or nil
  end
 end
end
-- One row per ring and pinion in the chassis catalog. Live fields come from
-- the car's native driveline when stgChassis has reported it.
function M.plan(d)
 local u=shadetree_undercar
 local c=d.business and d.business.car500 or u.new()
 local tire=shadetree_running600 and shadetree_running600.diameter130 and shadetree_running600.diameter130(d,c.wheels[3]) or ({25.4,26.0,25,26,27,25})[c.wheels[3]]
 local live=shadetree_chassis and shadetree_chassis.driveline and shadetree_chassis.driveline(d)
 local gears=live and live.gears and #live.gears>0 and live.gears or nil
 local top=gears and gears[#gears]
 local mph,ran,line,gear=lastTrap(d,c.gearbox)
 local finish=gears and gear and gears[gear]
 local sets={}
 for _,p in ipairs(u.items) do if p.k=="ratio" then sets[#sets+1]=p end end
 table.sort(sets,function(a,b) return a.id<b.id end)
 local function rpm(speed,x,g) return tire and g and math.floor(speed*336.135*x*g/tire+.5) end
 local out={}
 for i,p in ipairs(sets) do
  local x=p.id*.01
  local owned=c.owned[p.sku]==true
  local row={name=string.format("%.2f : 1",x),spec=c.ratio==p.id and "Installed" or owned and "Ring & pinion   /   Owned" or "Ring & pinion   /   $"..p.price,
   ratio=x,diameter=tire,active=c.ratio*.01,sku=p.sku,price=p.price,owned=owned,installed=c.ratio==p.id,staged=c.staged.ratio==p.id,
   native=u.native and u.native[p.id]==true or false}
  if gears then row.gears,row.top,row.cruiseRpm=gears,top,rpm(65,x,top) end
  if live and live.final then row.liveFinal=live.final end
  if live and live.limit then row.limit=live.limit end
  if mph then
   row.trapMph,row.trapRatio=mph,ran and ran*.01
   row.lineMph,row.finishGear,row.finishRatio=line,finish and gear,finish
   row.trapRpm=rpm(line or mph,x,finish or top)
   if row.trapRpm and row.limit then row.overLimit=row.trapRpm>row.limit end
  end
  out[i]=row
 end
 return out
end
-- One read-only index over the shops. Keep source row IDs independent of
-- search, sort, or grouping. Checkout always goes through the owning shop.
local function sources()
 local cb=shadetree_metering900 and shadetree_metering900.rebuild065
 local power=shadetree_race120 and require("power120")
 local m,r,u=shadetree_motor700,shadetree_running600,shadetree_undercar
 local function rebuild(d,i)
  return shadetree_business.order510(d,i)
 end
 local list={
  {"carb",m.rows,m.buy,4},{"intake",m.rows,m.buy,5},
  {"cams",m.rows,m.buy,1},{"heads",m.rows,m.buy,2},{"bottom",m.rows,m.buy,6},
  {{pump="fuel",exhaust="exhaust",starter="electric",alt="electric",pulley="cooling",fan="cooling"},shadetree_accessories.rows,shadetree_accessories.action},
  {{electricPump="fuel",fuelFilter="fuel",regulator="fuel",battery="electric",radiator="cooling",thermostat="cooling",electricFan="cooling"},shadetree_systems.rows,shadetree_systems.buy},
  {{nitrous="nitrous",roots="boost",rocker="cams",spring="cams",piston="bottom",rod="bottom",gasket="heads",runner="intake",carb="carb",collector="exhaust"},shadetree_performance.rows,shadetree_performance.buy},
  {function(row,i)
    local k=row.slot501 or u.items[i].k
    if k=="pipes" then return "exhaust" end
    if k=="ratio" or k=="diff" then return "gears" end
    if k=="front" or k=="rear" then return "tires" end
    if k~="postLift" then return "trans" end
   end,u.rows,u.buy},
  {"launch",r.trackRows,r.trackBuy,nil,4},
  {"chassis",r.rows,r.buy,1},
  -- Loose tires are not sold. Wheels come as mounted sets from the wheel pages.
  {"tires",function() return {} end},
  {function(v)
    return ({plug="electric",valve="heads",spring="cams",lifter="cams",chain="cams",headSeal="heads",
     pushLoose530="cams",timingSeal="cams",cool550CoverSeal="heads",seal="intake",waterPump="cooling",
     m4upperHoseFree150="cooling",m4lowerHoseFree150="cooling",cool550Core="cooling",cool550Wax="cooling"})[v.mesh] or "bottom"
   end,shadetree_parts.rows,rebuild,nil,shadetree_parts.productCount},
  {"bottom",shadetree_trackheat900.rows,shadetree_trackheat900.buy,nil,1},
  {"efi",shadetree_efi120 and shadetree_efi120.rows or function() return {} end, shadetree_efi120 and shadetree_efi120.buy},
  {{spacer="intake",coil="electric",element="intake"},shadetree_street120 and shadetree_street120.rows or function() return {} end,shadetree_street120 and shadetree_street120.buy},
  {{roots="boost",nitrous="nitrous"},power and power.rows or function() return {} end,power and power.buy},
  {"turbo",shadetree_turbo130 and shadetree_turbo130.rows or function() return {} end,shadetree_turbo130 and shadetree_turbo130.buy},
  {'carb',cb and cb.rows or function() return {} end,cb and cb.buy},
  {function(v) return v.department end,spares.rows,spares.buy},
  {"electric",spares.trayRows,spares.buyTray},
  -- Shop spares. The factory carb is already listed with the freight parts.
  {{sport="carb",quad="carb",iron="intake",dual="intake",filter="intake",lid="intake",base="intake"},
   function(x)
    local out={}
    for i,r in ipairs(shadetree_bay1000 and shadetree_bay1000.rows(x) or {}) do
     if r.id or r.none119 then break end
     r.family=r.mesh
     if r.mesh=="quad" or r.mesh=="dual" then r.name="Spare shop "..(r.mesh=="quad" and "4V carburetor" or "4V dual plane") end
     out[i]=r
    end
    return out
   end,function(x,i) return shadetree_bay1000.buy(x,i) end}
 }
 for i,v in ipairs(laptop.sources) do list[22+i]={"shop",v.rows,v.buy} end
 return list
end
local function devPrice(row)
 local dev=shadetree_dev151
 local scale=dev and (dev.setting("cash") and 0 or dev.setting("price")) or 1
 if scale~=1 and row.price and row.price>0 then
  row.original151=row.price
  row.price=math.floor(row.price*scale+.5)
 end
end
function M.market(d)
 local stock={}
 for src,shop in ipairs(sources()) do
  local category=shop[1]
  local plain=src>22
  for i,row in ipairs(shop[2](d,shop[4])) do
   if shop[5] and i>shop[5] then break end
   local group=category
   if plain then group=row.department
   elseif type(category)=="function" then group=category(row,i)
   elseif type(category)=="table" then group=category[row.family] end
   if group then
    -- Prefer the installed model over the legacy shared menu icons.
    if src==2 and row.mesh=="dual" and i>1 then row.mesh="inlet900"..i end
    if not plain and row.mesh=="quad" and row.spec:find("vacuum") then row.mesh="vac900" end
    local models=shadetree_performance.packageMesh140 or {}
    if not plain then row.mesh=models[row.family] or row.mesh end
    if row.element090 then row.mesh="m4fuelFilter1" end
    if row.name=="Baffled oil pan" then row.mesh="sump" end
    if shadetree_parts120 and row.mesh and (group=="boost" or group=="nitrous" or group=="turbo") and row.name~="Bottle exchange" and not row.kit186 and not row.spare186 then
     row.part120=row.mesh
     row.location=shadetree_parts120.location(d,row.mesh)
    end
    row.department=group
    row.source=src
    row.slot=i
    if not plain then spares.again(d,row) end
    local show
    if plain then show=not row.hide180 else show=store.list(d,row) end
    if show then laptop.shelve(row);devPrice(row);stock[#stock+1]=row end
   end
  end
 end
 -- A conversion needs all seven physical parts. Quote only what is still missing.
 local due,needed=0,0
 for _,row in ipairs(stock) do
  if row.department=="efi" and row.price and not row.again186 and not row.alternative and not row.covered then due=due+row.price;needed=needed+1 end
 end
 for _,row in ipairs(stock) do
  if row.department=="efi" then row.efiDue=due;row.efiMissing=needed;row.efiOwned=7-needed end
 end
 return stock
end
-- Buying advice for the parts store. Timeslip advice stays on the Racing page.
-- Cards reference the live item list, never the position in a filtered menu.
function M.project210(d,stock)
 local a=d.loc or {}
 local c=d.catalog900 or {}
 local installed=a.quad==0 and (c.carb==11 and "EFI" or "4V") or a.carb==0 and "2V" or a.sport==0 and "Sport 2V" or "Intake open"
 local stage=d.service and d.service.stage or "vehicle"
 local out={induction=installed,stage=stage,items={}}
 if not stock then return out end
 local function suggest(title,why,ids,steps)
  local cost=0
  for _,id in ipairs(ids) do
   if not id then return end
   local r=stock[id]
   if not r or r.action=="Locked" then return end
   cost=cost+(r.price or 0)
  end
  out.title=title;out.why=why;out.items=ids;out.steps=steps;out.cost=cost
 end
 local id={}
 for i,r in ipairs(stock) do id[r.source*1000+r.slot]=i end
 local p=d.performance or {}
 local blower=p.roots and p.roots.base
 if stage~="vehicle" then
  out.title="Build with the parts on hand"
  out.why="Finish the engine on the stand first. Check the parts shelves before placing an order."
  if d.business and d.business.careerSlot==10 then out.why="All the stock parts for your first 353 came with the garage. You can finish it without spending a dollar." end
  out.app=64
 elseif installed=="Intake open" then
  out.title="Finish the induction system"
  out.why="Match the carb to its intake flange. Check the bench for parts you already own."
  out.app=64
 elseif a.iron==0 and (a.carb==0 or a.sport==0) and not blower and (c.intake or 1)==1 and (c.carb or 1)==1 and id[1001] and id[2001] then
  suggest("Try a four-barrel","Your 2V limits high-rpm airflow. The shop dual-plane intake and matching 4V carb work together.",{id[2001],id[1001]},"Lift the air cleaner, disconnect the lines and linkage, then remove the carb and intake. Fit the 4V intake first. Reconnect everything and compare a pull.")
 elseif installed=="4V" and a.dual==0 and (c.intake or 1)==1 and not blower and not p.plate and d.top and d.top.cam==1 and id[3003] then
  suggest("Street 268 cam","With a dual-plane 4V, this cam moves more air at higher rpm. It changes the idle too.",{id[3003]},"Save a baseline pull. This is an engine-out job. Check valve springs and timing before the next run.")
 end
 return out
end
function M.order(d,row)
 if not row then return false,"Select an item first" end
 local shop=sources()[row.source]
 local live=shop and shop[2](d,shop[4])[row.slot]
 if live and row.source<=22 then live.again186=nil;spares.again(d,live) end
 if live then devPrice(live) end
 -- Two of a part in one order: the first is on its way when the second is asked for.
 local sent186=live and live.spec:find("In transit",1,true)
 if not live or live.name~=row.name or live.price~=row.price or live.action~=row.action or live.spec~=row.spec and not sent186 then
  return false,"Listing changed. Check the current item and price."
 end
 if live.action=="Locked" then return false,live.spec end
 if live.again186 then return spares.orderAgain(d,live) end
 if live.original151 and d.business.economy then
  local b=d.business
  local old=b.cash
  if old<live.price then return false,"Not enough cash" end
  b.cash=math.max(old,live.original151)
  local ok,done,msg=pcall(shop[3],d,row.slot,shop[4])
  b.cash=old-(ok and done and live.price or 0)
  if not ok then return false,"Store unavailable" end
  return done,msg
 end
 return shop[3](d,row.slot,shop[4])
end
return M
