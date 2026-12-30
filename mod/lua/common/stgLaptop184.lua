-- The laptop. Five pages over the shops, plus the plain sheets that open at
-- the machine shop, the calendar and the benches. Nothing here sets a price.
local M={}
local fmt=string.format
M.tabs={parts=60,work=4,cars=17,racing=3,tune=61}
-- Where everything lives. The browser shows a section only when it has rows.
local PAGE={
 parts={{52,"On your shelves"},{24,"Paint"},{38,"Removed parts"},{54,"Head bench"},{55,"Piston bench"}},
 work={{4,"Engine jobs"},{19,"Car jobs"},{32,"Local work"}},
 cars={{40,"Cars for sale"},{17,"Listings"},{18,"Your cars"},{5,"Used engines"},{41,"Truck and trailer"},{39,"Getting around"},{42,"Your garage"},{46,"Engine records"}},
 racing={{3,"Racing"},{49,"Track days"},{48,"Club week"},{20,"Sponsors"},{51,"Pit settings"},{50,"Track oil"},{47,"Dyno pulls"}}
}
local COMING={{170},{25},{43}}
local SHEET={
 [29]={"Bore & Stroke",{{29,"Block and crank"},{44,"Heads"},{45,"Your order"}}},
 [26]={"Shop clock",{{26,"Shop clock"}}},[34]={"Accounts",{{34,"Accounts"}}},[33]={"Letters",{{33,"Letters"}}},
 [31]={"Milestones",{{31,"Milestones"}}},[30]={"Barstow Pick-n-Pull",{{30,"In the yard"},{43,"Yard truck"}}},
 [56]={"Engine rack",{{56,"Engine rack"}}}
}
SHEET[44],SHEET[45]=SHEET[29],SHEET[29]
M.sheets=SHEET
-- An old page number, from a physical shortcut, to its new place.
local HOME={[0]={"parts"},[60]={"parts"},[22]={"parts","wheels"},[53]={"parts","hand"},[63]={"parts","fuelcan"},[7]={"parts","fittings"},
 [170]={"parts"},[25]={"parts"},[43]={"parts"},[17]={"cars",40},[61]={"tune"},[8]={"racing",3},[62]={"racing",47}}
-- Shops the parts store took over. Their numbers still name the same shelves.
for _,n in ipairs({1,2,6,9,21,23,27,28,35,36,37,57,58}) do HOME[n]={"parts"} end
for page,list in pairs(PAGE) do for _,v in ipairs(list) do HOME[v[1]]=HOME[v[1]] or {page,v[1]} end end
function M.home(n)
 local h=HOME[n]
 if h then return h[1],h[2] end
 if SHEET[n] then return nil,n end
end
-- Customer engines, new cars and moves need an owned project or the car.
local truck={[40]=true,[39]=true,[41]=true,[42]=true,[17]=true,[32]=true}

-- Shop goods that never had a place in the parts index.
local function kit(id,name,spec,tip,price,action,image,shelf,hide)
 return {id=id,name=name,spec=spec,tip=tip,price=price,action=action,image140=image,shelf184=shelf,hide180=hide or nil,department="shop"}
end
-- The shape on the bench, and its picture in the store.
local SHAPE={[4]="p5meter",[5]="p5sparkLamp",[6]="p5plug",[7]="p5compression",[8]="p5fuelGauge",[9]="p5timing",[10]="p5leak",[11]="p5scope",[12]="p5magnet",[13]="p5coolGauge",
 [16]="p5dial092",[17]="p5remote092",[18]="edge097",[19]="p5lining141",[20]="p5caliper183",[2]="dynoDeck",[94]="dynoDeck",[1]="dynoDeck",[3]="u5post",[93]="u5post",[14]="rig062",[15]="tripod430"}
local HAND={"held106combo","held106flat","held106spark","held106torque","held106ratchet","held106cordless","held106impact"}
-- Fixed length. A purchase must never move another row in the same order.
local function gear(d)
 local out,g={},shadetree_garage290
 local b=d.business
 if not g or not b then return out end
 local v=g.view(d)
 local function add(id,...)
  local r=kit(id,...)
  r.own184=SHAPE[id>100 and id-100 or id];r.image140=r.own184
  out[#out+1]=r
 end
 for _,t in ipairs(v.tools350) do
  add(t.id,t.name,t.owned and "In your shop" or t.due and "On its way" or "",t.tip,not t.owned and not t.due and t.price>0 and b.economy and t.price or nil,
   t.owned and "In your shop" or t.due and "On its way" or b.economy and "Order" or "In your shop",nil,"testers")
 end
 for _,t in ipairs(v.tools350) do
  add(t.id+100,"Second "..t.name:lower(),t.spare and "In your shop" or t.dueSpare and "On its way" or "","For the other bench or a helper. "..t.tip,not t.spare and not t.dueSpare and t.again or nil,
   t.spare and "In your shop" or t.dueSpare and "On its way" or "Order",nil,"testers",not (t.owned and t.again and t.again>0) or not b.economy)
 end
 add(3,"Two-post lift","","Raises the whole car so you can stand under it.",not v.lift and v.liftPrice or nil,v.lift and "In your shop" or "Order",nil,"equipment")
 local f=v.lift093
 add(93,"Two-post lift, in payments",f and fmt("$%d down, then $%d a week",f.down,f.weekly) or "",f and fmt("$%d left after the deposit, including a $%d fee. Paid every Monday.",f.left,f.fee) or "",f and f.down or nil,"Order",nil,"equipment",v.lift or not f)
 add(2,"Roller dyno","","Unlimited pulls in your own garage. Pulls you already paid for come off the price.",not v.owned and v.price or nil,v.owned and "In your shop" or "Order",nil,"equipment")
 f=v.dyno093
 add(94,"Roller dyno, in payments",f and fmt("$%d down, then $%d a week",f.down,f.weekly) or "",f and fmt("$%d left after the deposit, including a $%d fee. Paid every Monday.",f.left,f.fee) or "",f and f.down or nil,"Order",nil,"equipment",v.owned or not f)
 add(1,"One dyno pull",v.credit and "Paid for" or "","One run on the rollers. Only a saved run uses it up.",not v.owned and not v.credit and v.fee or nil,v.credit and "Paid for" or "Order",nil,"equipment",v.owned)
 add(14,"Engine run stand","","Fire an engine up before it goes back in the car.",not v.stand062 and v.price062 or nil,v.stand062 and "In your shop" or "Order",nil,"equipment")
 add(15,"Work light",v.light070 and "Out on the floor" or "Put away","A tripod light for the bay. Grab the mast to move it.",nil,v.light070 and "Put it away" or "Bring it out",nil,"equipment")
 f=v.equipment093
 add(95,"Pay off the "..(f and f.name:lower() or "equipment"),f and fmt("$%d left, $%d a week",f.left,f.weekly) or "","Clears the whole balance now.",f and f.left or nil,"Pay off",nil,"equipment",not f)
 add(99,"Put the testers back","","Everything goes back on the red tray, oil and coolant under the left bench.",nil,"Tidy up",nil,"testers",not v.moved350)
 return out
end
local function gearBuy(d,i)
 local r=gear(d)[i]
 if not r then return false,"Choose equipment" end
 return shadetree_garage290.buy(d,r.id,function() return true end)
end
local function cans(d)
 local out,F={},shadetree_finish
 if not F then return out end
 local f=d.finish or {}
 local dress=F.rows(d)
 local locked=F.isCustomer142(d)
 for i=3,8 do
  local key=F.keys[i]
  local title=dress[i].label
  for n,label in ipairs(F.options[key]) do
   local now=(f[key] or F.defaults[key])==n
   local p=F.prices[key][n]
   local owned=p==0 or F.defaults[key]==n or f.paid and f.paid[key..n]==true
   local sample=key..n
   if key=="style" and (n==1 or n==2 or n==4) then sample=sample.."_"..(f.cover or F.defaults.cover) end
   local r=kit(i*100+n,title..", "..label:lower():gsub(" • ",", "),now and "On your engine" or owned and "Yours" or "",
    dress[i].detail or "Changes the look of the part you have. You can swap back any time.",not owned and p or nil,
    now and "On your engine" or owned and "Put it on" or "Order",nil,"enginepaint",locked)
   r.picture184="trim150/"..sample..".jpg"
   out[#out+1]=r
  end
 end
 for c,v in ipairs(F.colors) do
  local n=f.cans and f.cans[c] or 0
  local r=kit(1000+c,v[1].." spray can",n>0 and n.." on the rack" or "","Block and valve covers. Take the can from the paint rack and spray at the stand.",F.can,"Order",nil,"enginepaint",locked)
  r.picture184="trim150/can"..c..".jpg";r.color184=c
  out[#out+1]=r
 end
 return out
end
local function canBuy(d,i)
 local r=cans(d)[i]
 local F=shadetree_finish
 if not r then return false,"Choose a finish" end
 if r.color184 then return F.adjust(d,8+r.color184,0) end
 local k,n=math.floor(r.id/100),r.id%100
 local f=F.ensure(d)
 local old=f[F.keys[k]]
 if old==n then return false,"Already on your engine" end
 F.cancel150(d)
 local ok,msg=F.adjust(d,k,n-old)
 if ok then ok,msg=F.adjust(d,k,0) end
 if not ok then F.cancel150(d) end
 return ok,msg
end
local function jugs(d)
 local F=shadetree_fuel210
 local S=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 local out={}
 if not F then return out end
 for i,r in ipairs(F.view(d,S).rows) do
  local jug=r.action=="Buy jug"
  out[i]=kit(r.id,r.name:gsub("  /  ",", "),jug and "" or r.value,r.tip,jug and tonumber(r.value:match("%d+")) or nil,jug and "Order" or "Set GPS",nil,"fuelcan")
  if not jug then out[i].shot185="pump1" end
  if jug then out[i].own184="fuelJug210100";out[i].image140=out[i].own184 end
 end
 return out
end
local function jugBuy(d,i)
 local S=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 return shadetree_fuel210.act(d,S,i,function() return true end)
end
local function hand(d)
 local T=shadetree_tools1000
 local out=T and T.rows(d) or {}
 for i,r in ipairs(out) do
  r.shelf184="hand";r.department="shop"
  r.price=(r.price or 0)>0 and r.price or nil
  if r.action=="Buy" then r.action="Order" elseif r.action=="Equipped" then r.action="In your hand" elseif r.action=="Equip" then r.action="Take it" end
  r.own184=HAND[i];r.image140=HAND[i]
 end
 return out
end
local function fittings(d)
 local D=shadetree_decor500
 local out=D and D.rows(d) or {}
 for _,r in ipairs(out) do
  r.shelf184="fittings";r.department="shop";r.image140=r.mesh
  r.price=(r.price or 0)>0 and r.action~="Locked" and r.price or nil
  if r.action=="Install" then r.action="Order" end
 end
 return out
end
local BODY={hood="hoods",fender_L="fenders",fender_R="fenders",innerfender_L="fenders",innerfender_R="fenders",brace_L="fenders",brace_R="fenders",subframe_brace_F="fenders",
 trunk="trunks",spoiler="trunks",wheeliebar="launch",bumper_F="bumpers",bumper_R="bumpers",grille="lights",taillight_L="lights",taillight_R="lights",flashers="lights",
 seat_FL="seats",seat_FR="seats",seats_R="seats",steer="steer",shiftlight="gauges",cluster="gauges",rollcage="gauges",interior="gauges",gps="gauges",
 door_L="doors",door_R="doors",mirror_L="doors",mirror_R="doors",doorpanel_L="doors",doorpanel_R="doors",glass_F="doors",glass_R="doors",doorglass_L="doors",doorglass_R="doors",quarterglass_L="doors",quarterglass_R="doors"}
local function body(d)
 local C=shadetree_coach600
 local out=C and C.rows(d,1) or {}
 local mine={}
 for _,r in ipairs(out) do if r.spec=="Installed" and r.slot501 then mine[r.slot501]=tonumber((r.weight183 or ""):match("([%d%.]+) lb")) end end
 for _,r in ipairs(out) do
  r.shelf184=BODY[r.slot501 or ""] or r.slot501 and "extras" or "battery"
  r.department="body"
  r.price=(r.price or 0)>0 and r.price or nil
  if r.spec=="Installed" then r.on184=true end
  r.mine184=r.slot501 and mine[r.slot501] or nil
 end
 return out
end
-- Same shape as the sources in desk500: rows, buy, page.
M.sources={
 {rows=body,buy=function(d,i) return shadetree_coach600.buy(d,i,1) end},
 {rows=hand,buy=function(d,i) return shadetree_tools1000.buy(d,i) end},
 {rows=gear,buy=gearBuy,place=true},
 {rows=cans,buy=canBuy},
 {rows=jugs,buy=jugBuy},
 {rows=fittings,buy=function(d,i) return shadetree_decor500.buy(d,i) end,place=true}
}
local SHELF={fuel="fuel",cooling="cooling",electric="battery",nitrous="boost",boost="boost",turbo="boost",efi="efi",exhaust="exhaust",carb="carb",intake="intake",cams="cams",heads="heads",bottom="bottom",gears="rear",tires="tires",launch="launch"}
local UNDER={gearbox="trans",autoService="trans",converter="trans",shaft="rear",bell="clutch",clutch="clutch",pressure="clutch",flywheel="clutch",bearing="clutch",
 disc="brakes",caliper="brakes",pad="brakes",shoe="brakes",drum="brakes",cylinder="brakes",master="brakes",hose="brakes",rearHose="brakes",axle="rear",rearHub="rear"}
function M.shelve(r)
 if r.shelf184 then return end
 r.shelf184=UNDER[r.slot501 or r.family or ""] or SHELF[r.department] or r.department=="trans" and "trans" or "susp"
end

-- Selling and used parts go through the shop that owns the record.
local function used(d,r,sell)
 if not r or not r.offer500 or not r[sell and "sell500" or "used500"] then return false,"Check the part again" end
 if r.department=="body" then
  local C=shadetree_coach600
  return (sell and C.sell500 or C.used500)(d,r.offer500)
 end
 if r.running500 then return shadetree_running600.trade500(d,r.offer500,not sell) end
 return false,"Check the part again"
end
local function same(a,b) return a and a.name==b.name and a.price==b.price and a.action==b.action and a.spec==b.spec and a.used500==b.used500 and a.sell500==b.sell500 end
function M.fresh(d,row)
 for _,r in ipairs(shadetree_desk500.market(d)) do if r.source==row.source and r.slot==row.slot then return same(r,row) and r or nil end end
end

local function portable(r) return r.repair510 or r.spare090 or r.tray090 or r.element090 end
-- One order for the whole store. The browser sends row numbers from the
-- quoted list, wheel keys and the prices it showed. Everything is looked up
-- again here, and one bad line cancels the whole order.
local function transact(S,a,n,save)
 local d,b,D=S.data,S.data.business,shadetree_delivery170
 if not (b and D and d.bay1000) then return false,"Open a workshop first" end
 if S.under and S.under.hand then return false,"Set down the part first" end
 local pickup=n[2]==1
 local lines,seen,total,units={},{},0,0
 for j=3,#n do
  local x=n[j]
  local key=x[1]
  local line={qty=x[2],used=x[3]==1}
  if type(key)=="string" then
   if not key:match("^[%w_]+$") or #key>90 or not shadetree_undercar.wheelBuy500 then return false,"Check the wheels again" end
   local row=shadetree_undercar.wheelBuy500(d,key,nil,true)
   if not row then return false,"Check the wheels again" end
   if S.primary1000 then return false,"Leave the stand to order "..row.name end
   line.wheel,line.name,line.price=key,row.name,line.used and row.used500 or not line.used and row.price
   line.max=1
  else
   local row=a.market[key]
   if not row then return false,"Check the parts again" end
   if S.primary1000 and not portable(row) then return false,"Leave the stand to order "..row.name end
   if pickup and not row.alder510 then return false,"Pickup unavailable for "..row.name end
   line.row,line.name,line.price=row,row.name,line.used and row.used500 or not line.used and row.price
   line.max=row.limit140 or 1
  end
  if pickup and (line.wheel or line.used) then return false,"Pickup unavailable for "..line.name end
  if seen[key] or line.qty<1 or line.qty>line.max then return false,"Check the parts and quantities" end
  if not line.price or line.price<=0 or line.price~=x[4] then return false,"The price of "..line.name.." changed" end
  seen[key]=true
  total,units=total+line.price*line.qty,units+line.qty
  lines[#lines+1]=line
 end
 if units>32 then return false,"Maximum 32 items per checkout" end
 if b.economy and b.cash<total then return false,"Not enough cash for this order" end
 local prior=d.delivery170 and d.delivery170.seq or 0
 local oldJournal={}
 for _,entry in ipairs(b.journal) do oldJournal[entry]=true end
 local place,last=false,nil
 for _,line in ipairs(lines) do
  for q=1,line.qty do
   local before,seq=b.cash,d.delivery170 and d.delivery170.seq or 0
   local ok,msg
   if line.wheel then ok,msg=shadetree_undercar.wheelBuy500(d,line.wheel,line.used and "used" or nil)
   elseif line.used then ok,msg=used(d,line.row)
   else ok,msg=shadetree_desk500.order(d,line.row) end
   b=d.business
   if not ok then return false,line.name.." / "..(msg or "Unavailable") end
   last=msg
   if shadetree_parts120 and not shadetree_parts120.reconcile(d,S) then return false,"Clear space on the shelves" end
   if b.cash~=before-(b.economy and line.price or 0) then return false,"Check the current listing for "..line.name end
   if line.row and line.row.limit140 and not line.used and (not d.delivery170 or d.delivery170.seq<=seq) then return false,"Check the current listing for "..line.name end
   if d.delivery170 and #d.delivery170.orders>100 then return false,"Collect existing orders first" end
  end
  local shop=line.row and M.sources[line.row.source-22]
  place=place or shop and shop.place or false
  if line.row and line.row.limit140 and not line.used then shadetree_desk500.store140.recent(d,line.row,line.qty) end
 end
 local count=0
 if d.delivery170 and d.delivery170.seq>prior then
  local ok
  ok,count=D.pack140(d,prior,pickup,oldJournal)
  if not ok or not D.valid(d) then return false,"Check delivery space and pickup availability" end
 end
 if not save() or S.primary1000 and S.held1000 then return false,"Could not save the order" end
 if units==1 and count==0 then return true,last or "Ordered",place end
 return true,fmt("%d %s   /   %s   /   %s",units,units==1 and "item" or "items",b.economy and "$"..total or "Sandbox",pickup and "Held at Alder" or "On the way"),place
end
local function whole(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
function M.checkout(S,a,n,save)
 if type(n)~="table" or n[1]~=a.marketVersion or not (n[2]==0 or n[2]==1) or #n<3 or #n>34 then return false,"Review the order again" end
 for j=3,#n do
  local x=n[j]
  if type(x)~="table" or not (type(x[1])=="string" or whole(x[1],1,1e6)) or not whole(x[2],1,32) or not (x[3]==0 or x[3]==1) or not whole(x[4],1,1e7) then return false,"Check the parts and quantities" end
 end
 if not S.data.business then return false,"Open the workshop first" end
 local restore=shadetree_desk500.store140.checkpoint(S)
 local success,ok,msg,place=pcall(transact,S,a,n,save)
 if not success or not ok then
  restore()
  if not success and log then log("E","Shadetree","Checkout rolled back: "..tostring(ok)) end
  return false,(success and msg or "Checkout unavailable").."   /   No charge"
 end
 return true,msg,place
end
-- One click on something that is not for sale: take a tool, choose a part you
-- already own, or sell one of yours.
function M.pick(S,a,n,save)
 local row=type(n)=="table" and n[1]==a.marketVersion and a.market and a.market[n[2]]
 if not row then return false,"Check the part again" end
 if S.primary1000 and not portable(row) or S.under and S.under.hand then return false,"Set down what you hold and leave the stand project first" end
 local sell=n[3]=="sell"
 local wheel=sell and type(n[4])=="string"
 local d=S.data
 if not M.fresh(d,row) then return false,"That changed. Check it again." end
 if not sell and row.price and row.price>0 then return false,"Add it to the order form" end
 local restore=shadetree_desk500.store140.checkpoint(S)
 local success,ok,msg=pcall(function() if sell then return used(d,row,true) end;return shadetree_desk500.order(d,row) end)
 if success and ok then
  if shadetree_parts120 then shadetree_parts120.reconcile(d,S) end
  if save() then
   local shop=M.sources[row.source-22]
   if row.source<=22 and shadetree_parts120 and row.part120 then msg=row.name.."   /   "..shadetree_parts120.location(d,row.part120) end
   return true,msg or "Saved",shop and shop.place
  end
  msg="Could not save"
 end
 restore()
 return false,success and msg or "Unavailable"
end

-- Parcels, body panels and the yard truck in one list.
local function coming(S,rowsOf)
 local d=S.data
 local out={}
 local function add(app,i,r,when,here) out[#out+1]={app=app,i=i,name=r.name,when=when,here=here,action=r.action,method=r.method514,hold=r.canHold514,id=r.id,tip=r.tip,lines=r.lines} end
 for i,r in ipairs(rowsOf(170)) do if r.id then add(170,i,r,r.spec,r.action==nil) end end
 local C=shadetree_coach600
 for _,o in ipairs(C and C.orders184 and C.orders184(d) or {}) do
  add(25,1,{name=o.name,action=not o.here and "Skip to delivery" or nil},o.here and "On the carton by the pallet" or o.when,o.here)
 end
 local truckRows=rowsOf(43)
 if truckRows[1] and not (truckRows[1].spec or ""):match("^0 at the garage door   /   0 on the road") then for i,r in ipairs(truckRows) do if r.action then add(43,i,r,r.spec) end end end
 return out
end
-- What the browser gets for the open page. rowsOf(app) reads the live shop.
function M.payload(S,a,rowsOf)
 local d=S.data
 local out={page=a.page184,at=a.at184,sheet=a.sheet184,sections={}}
 a.sections184={}
 local function rows(app)
  local r=rowsOf(app)
  a.sections184[app]=r
  return r
 end
 local list=a.sheet184 and SHEET[a.sheet184][2] or PAGE[a.page184] or {}
 if a.sheet184 then out.title=SHEET[a.sheet184][1]
 elseif a.page184=="parts" and shadetree_world700 and not shadetree_world700.west184() then
  -- No Bore & Stroke on this map, so the book stays here.
  list={list[1],list[2],list[3],list[4],list[5],{29,"Machine shop, block"},{44,"Machine shop, heads"},{45,"Machine shop order"}}
 end
 for _,v in ipairs(list) do
  local app=v[1]
  if (not S.truck700 or truck[app]) and not (S.primary1000 and (app==4 or app==19 or app==5)) then
   local ok,r=pcall(rows,app)
   if ok and r and #r>0 then out.sections[#out.sections+1]={app=app,title=v[2],rows=r}
   elseif not ok and log then log("E","Shadetree","Laptop section "..app..": "..tostring(r)) end
  end
 end
 if a.page184=="parts" and not a.sheet184 then
  for _,v in ipairs(COMING) do pcall(rows,v[1]) end
  local ok,c=pcall(coming,S,function(app) return a.sections184[app] or {} end)
  out.coming=ok and c or {}
 end
 if a.page184=="racing" and not a.sheet184 and shadetree_racing then
  -- Slips can be pinned, and the strip is one GPS button away.
  pcall(rows,8)
  local ok,roads=pcall(rows,39)
  for i,r in ipairs(ok and roads or {}) do
   if r.name=="Alder dragway" and r.action=="Set GPS" then out.strip={app=39,i=i} end
  end
  out.race=shadetree_racing.board184 and shadetree_racing.board184(d) or nil
  local runs={}
  for i,t in ipairs(shadetree_racing.history(d) or {}) do
   if i>12 then break end
   local r={};for k,v in pairs(t) do if k~="samples" or i==1 then r[k]=v end end
   runs[i]=r
  end
  out.runs=runs
  out.pinned=shadetree_racing.pinned130 and shadetree_racing.pinned130(d) or nil
  out.chart=shadetree_sheets900 and shadetree_sheets900.chart(d) or nil
 end
 if a.page184=="work" and not a.sheet184 then
  local g=shadetree_garage290
  out.speed=not S.truck700 and shadetree_speedshop340 and d.business and d.business.economy and shadetree_speedshop340.view(d) or nil
 end
 return out
end
return M
