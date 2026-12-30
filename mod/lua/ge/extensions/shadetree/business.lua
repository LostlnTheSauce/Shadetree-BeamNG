-- Prices and transactions live in GE. Projects keep their own wear and tune.
local M={}
local function defaults()
 return {cash=6500,economy=false,mode=1,seed=353,sold={},cart={},journal={},sheets={},runs={}}
end
function M.ensure(d)
 if not d.business then d.business=defaults() end
 return d.business
end
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function list(t,n,fn)
 if type(t)~="table" or #t>n then return false end
 for k in pairs(t) do if not int(k,1,#t) then return false end end
 for i=1,#t do if not fn(t[i]) then return false end end
 return true
end
local function part(v)
 return type(v)=="table" and int(v.tab,1,2) and int(v.i,1,v.tab==1 and #shadetree_shop.list or #shadetree_bottom.products)
end
local function entry(v)
 return type(v)=="table" and type(v.name)=="string" and type(v.spec)=="string" and type(v.tip)=="string"
    and (v.lines==nil or list(v.lines,32,function(x) return type(x)=="string" end))
end
local function recent140(v)
 return type(v)=="table" and int(v.key,1001,22999) and int(v.price,1,2147483647) and int(v.qty,1,16)
end
local function reading(x) return type(x)=="number" and x>=0 and x<1e6 end
local function run(r)
 if not entry(r) or type(r.plot)~="table" or not reading(r.plot.peakHP) or not reading(r.plot.peakNm) then return false end
 return list(r.plot.points,100,function(p)
   return type(p)=="table" and reading(p.rpm) and reading(p.nm) and reading(p.hp)
 end) and #r.plot.points>0
end
local function payment(d)
 return type(d)=="table" and (d.paid==nil or type(d.paid)=="boolean")
   and ((d.yardPrice==nil and d.yardCondition==nil) or (int(d.yardPrice,1,99999) and int(d.yardCondition,0,100)))
end
function M.valid(d)
 if shadetree_speedshop340 and not shadetree_speedshop340.valid(d) then return false end
 if shadetree_garage290 and not shadetree_garage290.valid(d) then return false end
 if shadetree_friday220 and not shadetree_friday220.valid(d) then return false end
 if shadetree_learning210 and not shadetree_learning210.valid(d) then return false end
 if shadetree_fuel210 and not shadetree_fuel210.valid(d) then return false end
 if shadetree_history806 and not shadetree_history806.valid(d) then return false end
 if shadetree_machine700 and shadetree_machine700.valid and not shadetree_machine700.valid(d) then return false end
 if shadetree_salvage700 and shadetree_salvage700.valid and not shadetree_salvage700.valid(d) then return false end
 if shadetree_career700 and shadetree_career700.valid and not shadetree_career700.valid(d) then return false end
 if shadetree_motor700 and shadetree_motor700.valid and not shadetree_motor700.valid(d) then return false end
 if shadetree_handling700 and shadetree_handling700.valid and not shadetree_handling700.valid(d) then return false end
 if shadetree_tow700 and shadetree_tow700.valid and not shadetree_tow700.valid(d) then return false end
 if shadetree_world700 and shadetree_world700.valid and not shadetree_world700.valid(d) then return false end
 if d.business~=nil and type(d.business)~="table" then return false end
 if shadetree_coach600 and not shadetree_coach600.valid(d) then return false end
 if shadetree_running600 and not shadetree_running600.valid(d) then return false end
 if shadetree_service600 and not shadetree_service600.valid(d) then return false end
 if shadetree_ownership600 and not shadetree_ownership600.valid(d) then return false end
 if shadetree_visit184 and not shadetree_visit184.valid(d) then return false end
 if shadetree_clock600 and not shadetree_clock600.valid(d) then return false end
 if shadetree_decor500 and not shadetree_decor500.valid(d) then return false end
 if shadetree_undercar and not shadetree_undercar.valid(d) then return false end
 if shadetree_career500 and not shadetree_career500.valid(d) then return false end
 if shadetree_racing and d.business and type(d.business)=="table" and not shadetree_racing.valid(d.business.racing500) then return false end
 if shadetree_parts and (not shadetree_parts.valid(d.parts) or not shadetree_parts.valid(d.bins)) then return false end
 if not payment(d) then return false end
 if type(d.rack)=="table" then
  for _,item in pairs(d.rack) do if type(item)~="table" or not payment(item) then return false end end
 end
 if d.parcel~=nil and (not list(d.parcel,12,part) or #d.parcel==0 or d.delivery~=0 or d.ship~=0) then return false end
 local b=d.business
 if b==nil then return true end
 if type(b)~="table" or not int(b.cash,0,2147483647) or type(b.economy)~="boolean" or not int(b.mode,1,3) or
 b.recent140~=nil and not list(b.recent140,12,recent140) or not int(b.seed,1,9999999) or type(b.sold)~="table" or not list(b.cart,12,part) or not list(b.journal,40,entry) or
 not list(b.sheets,12,entry) or not list(b.runs,8,run) then return false end
 if shadetree_contracts and not shadetree_contracts.valid(b.contracts) then return false end
 for k,v in pairs(b.sold) do if type(k)~="string" or not k:match("^ad[1-6]$") or v~=true then return false end end
 return true
end
local function push(t,r,n)
 table.insert(t,1,r)
 if #t>n then table.remove(t) end
end
local function row(name,spec,tip,action,mesh,price,lines)
 return {name=name,spec=spec,tip=tip,action=action or "Refresh",mesh=mesh or "longblock",price=price,lines=lines}
end
local function post(d,b,name,amount)
 d.business=b
 if b.economy then b.cash=b.cash+amount end
 if shadetree_career500 and shadetree_career500.charge320 and b.economy and amount<0 then shadetree_career500.charge320(d,-amount,name) end
 push(b.journal,row(name,os.date("%b %d   %H:%M").."    /    "..(b.economy and string.format("%+d USD",amount) or "Sandbox"),"Project #"..d.serial.."   /   $"..b.cash.." on account"),40)
end
M.post700=post
local function sku(v)
 return (v.tab==1 and shadetree_shop.list or shadetree_bottom.products)[v.i]
end
local function total(cart)
 local sum=0
 for _,v in ipairs(cart) do sum=sum+sku(v)[2] end
 return sum
end
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function receive(d,parts)
 local nextD=copy(d)
 for _,v in ipairs(parts) do
  local ok,msg
  if v.tab==1 then ok,msg=shadetree_shop.buy(nextD,v.i,true) else ok,msg=shadetree_bottom.buy(nextD,v.i) end
  if not ok then return nil,msg end
 end
 return nextD
end
function M.open(d)
 if not d.parcel then return false,"No delivery" end
 local t,msg=receive(d,d.parcel)
 if not t then return false,msg end
 local n=#d.parcel
 d.top,d.bottom,d.parcel,d.eta=t.top,t.bottom,nil,nil
 return true,n.." items unpacked onto the rack"
end
local modes={"Apprentice","Shadetree","Experienced"}
local function sheet(d)
 local r=shadetree_tune.report(d)
 local lines={string.format("%.1f ci    /    %.2f static    /    %.2f dynamic",r.ci,r.cr,r.dcr),
 string.format("%.1f AFR    /    %.0f CFM at 5000 rpm",r.afr,r.cfm),
 string.format("%.2f rod ratio    /    %.0f ft/min at 5000 rpm",r.rodRatio,r.pistonSpeed),
 "Cam "..d.top.cam.."    /    Heads "..table.concat(d.top.head," + ").."    /    "..(shadetree_assembly.installed(d) or "open intake")}
 for i,v in ipairs(shadetree_tune.rows(d)) do lines[#lines+1]=v.name.."     "..tostring(v.value) end
 return row("#"..d.serial.."  "..d.projectName,os.date("%b %d   %H:%M"),"Keep this build for reference while you experiment.","Save build sheet",nil,nil,lines)
end
local function quote(t)
 local c=shadetree_health.condition(t)
 if not shadetree_dyno.pull(t) then return 150 end
 local value=shadetree_market.offer(t.bottom.crankId==4 and 5 or 4,100-c,c>=78)
 if shadetree_career500 and shadetree_career500.yardCap320 then value=shadetree_career500.yardCap320(t,value) end
 if t.yardPrice then
  -- Don't pay full retail for the same untouched engine. Ease the ceiling
  -- away as repairs restore up to twenty condition points.
  local trade=math.floor(t.yardPrice*.9/5)*5
  local gain=math.min(1,math.max(0,c-t.yardCondition)/math.max(1,math.min(20,100-t.yardCondition)))
  value=math.min(value,trade+math.floor((value-trade)*gain/5+.5)*5)
 end
 return value
end
local function fixedAccount()
 return shadetree_saves800 and shadetree_saves800.current()
end
function M.rows(d,t)
 local b=d.business or defaults()
 local rows={}
 if t==17 then return shadetree_parts.rows(d)
 elseif t==18 then return shadetree_engineering.rows(d)
 elseif t==9 then
  for i=1,6 do
   local a=shadetree_market.list(b.seed,i)
   rows[i]=row(a.title,a.seller.."    /    "..a.miles.." mi",a.ad,b.sold["ad"..i] and "Sold" or "Buy used engine","donorV8",a.price)
  end
  rows[7]=row("More listings","Local classifieds","Pass on the remaining offers and load another six donors.","Next page")
 elseif t==10 then
  rows=shadetree_health.rows(d)
 elseif t==11 then
  rows=shadetree_tune.rows(d)
  rows[#rows+1]=row("Starting calibration","Current build","Set idle speed, jets and ignition for the fuel in the tank.","Apply starting tune")
 elseif t==12 then
  if fixedAccount() then
   rows[1]=row("Workshop account",b.economy and "Cash purchases" or "Sandbox","Account type stays with this garage. Start a separate garage to change it.","View mode","terminal")
  else
   rows[1]=row("Workshop account",b.economy and "Cash purchases" or "Sandbox","Start with $6,500. Paid projects can be sold from the rack. Returning to sandbox removes their resale value.","Switch mode","terminal") end
  rows[2]=row("Workshop help",modes[b.mode],"Change the work card, workshop tips and diagnostic help for this garage.","Change guidance","manual")
  for _,v in ipairs(b.journal) do
   -- Translate old Bay 2 receipts for display without rewriting the save.
   if v.tip and v.tip:find("Book labor at ",1,true) then
    local copy={}
    for k,value in pairs(v) do copy[k]=value end
    copy.tip=v.tip:gsub("Book labor at %$%d+/h plus fitted parts%.","Payment on hand-back.")
    v=copy
   end
   rows[#rows+1]=v
  end
 elseif t==13 then
  rows[1]=row("Send order",#b.cart.." items   /   $ "..total(b.cart),"One delivery to the garage door in 25 seconds. Press K at the parcel.","Place order","parcel")
  for _,v in ipairs(b.cart) do local s=sku(v);rows[#rows+1]=row(s[1],s[3],s[4],"Remove item",nil,s[2]) end
 elseif t==14 then
  rows[1]=sheet(d)
  for _,v in ipairs(b.sheets) do rows[#rows+1]=v end
 elseif t==15 then
  rows[1]=row("Stand sweep","Calculated crank output","Place a complete engine upright on the stand. The simulated sweep includes cylinder losses. Compare to the previous bench run.","Start sweep","engineStand")
  if d.service.stage~="stand" then rows[1].locked="Move engine to stand"
  elseif d.service.index~=0 then rows[1].locked="Rotate stand to upright"
  else
   local plot,why=shadetree_dyno.pull(d)
   if not plot then rows[1].locked=why or "Complete engine assembly" end
  end
  for _,v in ipairs(b.runs) do rows[#rows+1]=v end
  for _,v in ipairs(shadetree_rollers and shadetree_rollers.history() or {}) do
   local r=row("Rollers   /   "..(v.label or "353"),string.format("%.1f whp    /    %.0f lb-ft",v.peakHP,v.peakNm/1.35581795),"Measured at the driven wheels. Torque referred to engine speed.","Refresh","dynoDeck");r.plot=v;rows[#rows+1]=r
  end
  if shadetree_strip and shadetree_strip.history then
   local slips,best=shadetree_strip.history()
   for i,v in ipairs(slips) do
    local r=row(string.format("Alder  /  %.3f s",v.quarter),v.date.."   /   "..v.lane.." lane",v.build)
    r.slip=true
    r.lines={string.format("Reaction     %.3f s",v.rt),string.format("60 feet     %.3f s",v.feet60),
      string.format("Eighth mile     %.3f s    /    %.2f mph",v.eighth,v.eighthSpeed),
      string.format("Quarter mile     %.3f s    /    %.2f mph",v.quarter,v.quarterSpeed),
      string.format("Best     %.3f s     /     Difference   %+.3f s",best.quarter,v.quarter-best.quarter)}
    rows[#rows+1]=r
   end
  end
 elseif t==16 then
  rows[1]=row("Sell a project","Stored engines only","Enable cash purchases in Account. Buy a used engine, diagnose it, repair it and store it back on the rack for appraisal.")
  for _,v in ipairs(d.rack) do
   local eligible=b.economy and v.paid
   rows[#rows+1]=row("#"..v.serial.."  "..v.projectName,eligible and "Offer   /   $"..quote(v) or "Sandbox project","Selling removes this project permanently, including shelf stock. Repairs can raise a used engine's offer.",eligible and "Accept offer" or "Unavailable")
  end
 end
 return rows
end
function M.decorate(data,p)
 local d=p.d;local b=d.business or defaults()
 data.balance=b.economy and ("$"..b.cash) or "Sandbox"
 if b.economy and not d.parcel and d.delivery==0 and d.ship==0 then data.status="Cash purchases   /   Scrap $"..d.scrap end
 if (p.tab==1 or p.tab==19 or p.tab==17) and d.loc and d.loc.dual==8 and d.loc.quad==9 and not d.parcel and d.delivery==0 and d.ship==0 then
  data.status="In your garage   /   4V intake and carb beside the gaskets on the parts bench"
 end
 if p.tab==5 then data.rows[1].price=nil end -- inspection is free
 data.mode=modes[b.mode];data.cart=#b.cart;data.instrument=p.instrument
 if p.tab==17 and p.bins then data.bins=true end
 data.pin=p.pin
 if p.tab==11 or p.tab==14 then data.report=shadetree_tune.report(d) end
 if p.tab==15 then
  if data.rows[p.i].slip then return end
  data.plot=p.run or data.rows[p.i].plot
  -- Compare wheel runs to wheel runs and bench projections to the bench.
  local old
  if p.i>1+#b.runs then
   local first=2+#b.runs
   old=data.rows[p.i==first and first+1 or first]
  else old=b.runs[p.i==2 and 2 or 1] end
  if p.i<=1+#b.runs then
   data.crank=true
   if p.reference and p.reference~=data.plot then old={plot=p.reference} end
   data.pinned=p.reference~=nil
   if p.cell then
    data.rows[1].name="Dyno 01   /   Load console"
    data.rows[1].tip="Calculated crank output. Closing the console returns your engine to the stand."
   end
  end
  if old then data.previous=old.plot end
  data.sweeping=p.run~=nil
 end
end
local function funds(b,n) return not b.economy or b.cash>=n end
local low="Insufficient cash. Earn money or sell a project."
-- One transaction for ordinary rebuild items, including sponsored orders.
function M.order510(d,i)
 local r=shadetree_parts.rows(d)[i]
 if not r or i>shadetree_parts.productCount then return false,"Choose a catalog part" end
 local b=d.business or defaults()
 if not funds(b,r.price) then return false,low end
 local ok,msg=shadetree_parts.buy(d,i)
 if ok and r.price>0 then
  post(d,b,r.name,-r.price)
  local orders=d.delivery170 and d.delivery170.orders
  local o=orders and orders[#orders]
  if b.economy and o and r.repair510 then
   for j,piece in ipairs(o.pieces) do
    local rec=piece.item and piece.item.repair510
    if rec and rec.sku==i then rec.refund090=math.floor((r.price+j-1)/#o.pieces) end
   end
  end
 end
 return ok,msg
end
function M.act(p,a,n,confirm,result)
 local d,t,i=p.d,p.tab,p.i
 local b=d.business or defaults()
 if a=="reference" and t==15 and i>=2 and i<=1+#b.runs then
  p.reference=not p.reference and b.runs[i-1].plot or nil
  return result(true,p.reference and "Reference set. Open another pull or run a sweep." or "Automatic comparison restored.")
 end
 if t==17 and shadetree_parts.repair510 and shadetree_parts.repair510.enabled(d,1) then return result(false,"Order under Parts on the laptop") end
 if t==17 then
  if a=="bins" then p.bins=not p.bins;p.i=1;return result(true,p.bins and "Garage bins" or "Project rack") end
  if (a=="store" and not p.bins) or (a=="use" and p.bins) then
   local ok,msg=shadetree_parts.move(d,i,p.bins)
   if ok and i>shadetree_parts.productCount then p.i=1 end
   return result(ok,msg,true)
  end
 end
 local r=M.rows(d,t)[i]
 if t==17 or t==18 then
  if a~="use" and not (t==18 and r.value and (a=="minus" or a=="reset")) then return result(false,"Select an action") end
  local cost=r.price or 0
  if not funds(b,cost) then return result(false,low) end
  local ok,msg
  if t==17 then ok,msg=shadetree_parts.buy(d,i)
  else ok,msg=shadetree_engineering.change(d,i,a=="minus" and -1 or a=="reset" and 0 or 1) end
  if ok and cost>0 and not (t==18 and d.bay1000) then post(d,b,r.name,-cost) end
  return result(ok,msg,true)
 end
 if p.carb and (i<2 or i>8) then return result(false,"Use the garage laptop for this setting") end
 if t==11 and (a=="minus" or a=="reset" or a=="use") then
  local ok,msg
  if i>#shadetree_tune.rows(d) then ok,msg=shadetree_tune.baseline(d)
  else ok,msg=shadetree_tune.change(d,i,a=="minus" and -1 or a=="reset" and 0 or 1) end
  return result(ok,msg,true)
 end
 if a~="use" then return result(false,"Choose an action") end
 if t==9 then
  if i==7 then b.seed=b.seed%9999999+1;b.sold={};d.business=b;p.i=1;return result(true,"Listings updated",true) end
  if b.sold["ad"..i] then return result(false,"Already sold") end
  local v=shadetree_market.list(b.seed,i)
  if not funds(b,v.price) then return result(false,low) end
  local ok,msg=shadetree_fleet.buy(d,v.style)
  if not ok then return result(false,msg) end
  local item=d.rack[#d.rack]
  item.paid=b.economy;item.projectName="Yard "..(v.style==5 and "383" or "353").." / "..v.miles.." mi"
  shadetree_health.new(item,b.seed*10+i,100-v.wear*.55)
  shadetree_health.seedFault(item,v.fault,v.cylinder,v.severity)
  item.yardPrice,item.yardCondition=v.price,shadetree_health.condition(item)
  b.sold["ad"..i]=true;post(d,b,item.projectName,-v.price)
  return result(true,"Stored on rack  /  #"..item.serial,true)
 elseif t==10 then
  return result(true,"Your own readings. Test again with a tool to add one.")
 elseif t==12 and i<=2 then
  if i==1 and fixedAccount() then return result(false,"Account type is fixed for this garage") end
  if i==1 then
   if b.economy then
    if confirm~="free" then p.confirm="free";return result(true,"Switch again to waive resale for all current projects") end
    d.paid=nil;for _,v in ipairs(d.rack) do v.paid=nil end
   end
   b.economy=not b.economy
  elseif shadetree_learning210 then
   shadetree_learning210.set(d,b.mode%3+1)
   if guihooks then guihooks.trigger("ShadetreeLevel210",b.mode) end
  else b.mode=b.mode%3+1 end
  d.business=b;return result(true,"Preferences saved",true)
 elseif t==13 then
  if i>1 then table.remove(b.cart,i-1);p.i=1;return result(true,"Item removed",true) end
  if #b.cart==0 then return result(false,"Cart empty") end
  if d.delivery~=0 or d.ship~=0 or d.parcel then return result(false,"Open your delivery first") end
  if not funds(b,total(b.cart)) then return result(false,low) end
  local check,msg=receive(d,b.cart);if not check then return result(false,msg) end
  post(d,b,#b.cart.." part order",-total(b.cart))
  d.parcel,b.cart,d.eta=b.cart,{},os.time()+25
  return result(true,"Order placed  /  25 seconds",true)
 elseif t==14 and i==1 then
  r.action="Refresh";push(b.sheets,r,12);d.business=b;return result(true,"Build recorded",true)
 elseif t==15 and i==1 then
  if d.service.stage~="stand" or d.service.index~=0 then return result(false,"Put the engine upright on the stand") end
  local plot,msg=shadetree_dyno.pull(d)
  if not plot then return result(false,msg) end
  local series=shadetree_lab130 and shadetree_lab130.project(d,plot)
  p.source=series and series.points or (plot.sweep or plot).points
  p.run={points={},peakHP=0,peakNm=0,name130=series and series.name};p.time=0
  return result(true,"Simulated load sweep in progress")
 elseif t==16 and i>1 then
  local v=d.rack[i-1]
  if not b.economy or not v.paid then return result(false,"Cash projects only") end
  if confirm~=v.serial then p.confirm=v.serial;return result(true,"Accept again to sell #"..v.serial.." permanently") end
  local price=quote(v)
  if b.cash+price>2147483647 then return result(false,"Account limit reached") end
  if shadetree_contracts then shadetree_contracts.flip(b,v,price) end
  post(d,b,"Sold #"..v.serial,price);table.remove(d.rack,i-1);p.i=1
  return result(true,"Sale complete",true)
 end
 return result(true,"Readings refreshed")
end
function M.step(p,dt)
 p.time=p.time+dt
 local plot=p.run
 if p.time<.22 then return end
 p.time=0
 local v=p.source[#plot.points+1]
 -- The dyno projection already includes wear via the shared tune map.
 local pt=plot.name130 and v or {rpm=v.rpm,hp=v.hp,nm=v.nm}
 plot.points[#plot.points+1]=pt
 plot.peakHP=math.max(plot.peakHP,pt.hp);plot.peakNm=math.max(plot.peakNm,pt.nm)
 if #plot.points<#p.source then return "draw" end
 local b=p.d.business or defaults()
 local r=row("#"..p.d.serial.."   /   "..p.d.projectName,os.date("%b %d   %H:%M"),"Calculated crank power after friction and condition losses.")
 local d=p.d
 local _,family=shadetree_assembly.effect(d)
 r.name=string.format("#%d   /   %s",d.serial,shadetree_shop and shadetree_shop.name(d.top.cam) or d.projectName)
 r.spec=string.format("%.0f hp   /   %s   /   %s",plot.peakHP,family,os.date("%H:%M"))
 r.tip=string.format("%s   /   %.0f ci   /   Heads %d + %d   /   Calculated crank output",d.projectName,shadetree_dyno.spec(d).ci,d.top.head[1],d.top.head[2])
 r.serial=d.serial;r.plot=plot;push(b.runs,r,8);p.d.business=b
 p.run,p.source,p.i,p.message=nil,nil,2,"Sweep complete  /  saved"
 return "save"
end
function M.route(p,a,n,command,items)
 local d,t,i=p.d,p.tab,p.i
 if p.run and a~="close" then return false end
 if (a=="pin" or a=="cart") and (not int(t,1,5) or not int(i,1,#items(d,t))) then return false end
 if t<=5 and a=="pin" then p.pin=copy(items(d,t)[i]);return true end
 if t<=2 and a=="cart" and not p.walkIn then
  local b=d.business or defaults()
  if #b.cart>=12 then p.message="Cart full";return false end
  b.cart[#b.cart+1]={tab=t,i=i};d.business=b;p.message="Added to cart";return true,true
 end
 if a~="use" or (t>3 and t~=5) or (t==5 and i==1) then return command(p,a,n) end
 local r=items(d,t)[i]
 if not r then return false end
 local b=d.business or defaults()
 if not funds(b,r.price) then p.message=low;return false end
 local ok,changed,close,swap=command(p,a,n)
 if ok and changed then
  post(d,b,r.name,-r.price)
  if t==3 then d.rack[#d.rack].paid=b.economy end
 end
 return ok,changed,close,swap
end
return M
