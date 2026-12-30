-- Only new From Scratch careers opt into the pay-per-pull bay.
local M={}
local stand=extensions and require("stgRun062") or dofile("mod/lua/common/stgRun062.lua")
-- Shop belongings outlive engines and project-car switches. A missing
-- tools350 record means this career already had the full 0.34 tray.
local kits={
 {4,"Multimeter",0,"Place black and red probes separately. Compare the posts, block and alternator B+.","meter"},
 {5,"Inline spark tester",0,"Check for a pulse at each plug boot.","sparkLamp"},
 {6,"Plug loupe",0,"Inspect a removed plug for deposits or wear.","plug"},
 {7,"Compression tester",0,"Compare dry and wet readings at the plug holes.","compression"},
 {8,"Pressure gauges",85,"Trace a fuel supply problem at the regulator or check oil pressure beside the distributor.","fuelGauge","oilGauge"},
 {9,"Timing light and vacuum gauge",75,"Read ignition advance at the balancer and manifold vacuum at the intake tap.","timing","vacuum"},
 {10,"Leak-down tester",95,"Trace lost compression to the rings, valves or gasket by listening for escaping air.","leak"},
 {11,"Stethoscope and IR thermometer",65,"Locate a tick by ear or compare header temperatures to find a weak cylinder.","scope","infrared"},
 {13,"Cooling pressure tester",78,"Pump to 12 psi at the cold radiator cap. If pressure falls, trace the leak.","coolGauge"},
 {12,"Oil inspection kit",40,"Look for wear debris with a drain magnet and a filter cutter.","magnet","filter"},
 {16,"Dial indicator",56,"Pull and push a raised wheel, then repeat at the bare hub. Compare both sides.","dial092"},
 {18,"Straightedge and feelers",42,"Lay the bar on the gasket face of a removed head. Find the thickest blade that slides under it.","edge097"},
 {19,"Brake lining gauge",0,"Red tray. Remove the wheel and aim at the edge of a pad. Lift the drum off to measure shoes.","lining141"},
 {20,"Dial caliper",45,"With the engine on the stand, measure bores, stroke, rods and bearing gaps before ordering pistons or shells.","caliper183"},
 {17,"Remote starter switch",38,"Clip to battery + and the starter S terminal. Bump the engine while watching rocker travel.","remote092"}
}
local prices,byTool={},{}
for _,row in ipairs(kits) do
 prices[row[1]]=row
 for i=5,#row do byTool[row[i]]=row end
end
local function own(d,k)
 local b=d and d.business
 local kit=byTool[k]
 return not kit or kit[3]==0 or not b or not b.economy or not b.tools350 or b.tools350[kit[5]]==true
end
-- Friends in one garage share whatever any of them bought.
function M.owns350(d,k)
 if own(d,k) then return true end
 local c=shadetree_crew100
 return c and c.any(d,function(x) return own(x,k) end) or false
end
-- A second one of anything, to leave by the other car. The first set is
-- included in some garages, but nobody gives away a second.
local again={[4]=28,[5]=12,[6]=9,[7]=34}
local function spares(d) return d and type(d.business)=="table" and d.business.spare110 end
function M.spare110(d,k)
 local s,kit=spares(d),byTool[k]
 return s and kit and s[kit[5]]==true or false
end
local function pairable(row) return row[1]~=18 and row[1]~=19 and row[1]~=20 end
-- Bought tools travel like any other order: a box on the pallet, and nobody
-- owns what is in it until it comes out.
local kinds={first=true,spare=true,hand=true}
local function tag(v) return type(v)=="table" and type(v.tool110)=="table" and v.tool110 or nil end
function M.coming110(d,set,key)
 for _,o in ipairs(d and d.delivery170 and d.delivery170.orders or {}) do
  for _,p in ipairs(o.pieces) do local t=tag(p.item);if t and t.set==set and t.key==key then return o end end
 end
end
function M.validTool110(v)
 if v.tool110==nil then return true end
 local t=tag(v)
 if not t or not kinds[t.set] or type(t.key)~="string" then return false end
 if t.set=="hand" then return shadetree_tools1000==nil or shadetree_tools1000.name110(t.key)~=nil end
 return byTool[t.key]~=nil and byTool[t.key][5]==t.key and byTool[t.tool]==byTool[t.key]
end
local labels={fuelGauge="Fuel pressure gauge",oilGauge="Oil pressure gauge",timing="Timing light",vacuum="Vacuum gauge",scope="Stethoscope",infrared="IR thermometer",magnet="Drain magnet",filter="Filter cutter"}
function M.ship110(d,set,key,title,list)
 local D,B=shadetree_delivery170,shadetree_bay1000
 if not (D and D.shipTools110 and B and d.bay1000) or d.delivery170 and #d.delivery170.orders>=100 then return end
 local pieces={}
 for i,t in ipairs(list) do
  local v=B.item120(t.model,t.label);v.tool110={set=set,key=key,tool=t.tool}
  pieces[i]={item=v,label=v.label,model=v.model}
 end
 return D.shipTools110(d,pieces,title)
end
local function boxed(d,kit,set)
 local list={}
 for i=5,#kit do local k=kit[i];list[#list+1]={tool=k,model=k=="edge097" and k or "p5"..k,label=(set=="spare" and "Spare " or "")..(#kit>5 and labels[k] or kit[2])} end
 return M.ship110(d,set,kit[5],(set=="spare" and "Spare " or "")..kit[2],list)
end
-- Out of the box and into the hand. It rests by the pallet until set down.
function M.unpack110(S,v,at)
 local t,d=tag(v),S.data
 local b=d.business
 if t.set=="hand" then return shadetree_tools1000.unpack110(d,t.key) end
 if t.set=="first" then b.tools350=b.tools350 or {basic=true};b.tools350[t.key]=true
 else b.spare110=b.spare110 or {};b.spare110[t.key]=true end
 if t.tool=="edge097" then return true end
 local id=t.tool..(t.set=="spare" and "_b" or "")
 b.spots350=b.spots350 or {};b.spots350[id]=at
 S.diagnosis={tool=t.tool,spare=t.set=="spare" and true or nil,physical=true};S.hold=nil
 return true
end
local function catalog(d)
 local cards={}
 for i,row in ipairs(kits) do
  cards[i]={id=row[1],name=row[2],price=row[3],tip=row[4],starter=row[3]==0,owned=M.owns350(d,row[5]),spare=M.spare110(d,row[5]),again=pairable(row) and (again[row[1]] or row[3]) or nil,
   due=M.coming110(d,"first",row[5])~=nil,dueSpare=M.coming110(d,"spare",row[5])~=nil}
 end
 return cards
end
local function toolsValid(b)
 if b.tools350~=nil then
  if type(b.tools350)~="table" or b.tools350.basic~=true then return false end
  for k,v in pairs(b.tools350) do
   local kit=byTool[k]
   if v~=true or k~="basic" and (not kit or kit[5]~=k or kit[3]==0) then return false end
  end
 end
 if b.spare110~=nil then
  if type(b.spare110)~="table" then return false end
  for k,v in pairs(b.spare110) do if v~=true or not byTool[k] or byTool[k][5]~=k then return false end end
 end
 if b.spots350~=nil then
  if type(b.spots350)~="table" then return false end
  for k,p in pairs(b.spots350) do
   if (not byTool[k] and not (type(k)=="string" and byTool[k:match("^(.+)_b$") or 0]) and k~="oilJug" and k~="coolantJug") or type(p)~="table" or #p~=4 then return false end
   for i=1,4 do
    if type(p[i])~="number" or not (math.abs(p[i])<=120) then return false end
   end
   if p[3]<-.01 or p[3]>4 then return false end
  end
 end
 return true
end
local price,fee=1800,40
-- Let a new shop learn the rollers before committing to a purchase.
local function earned(p)
 local count=p and p.rentals or 0
 return math.min(900,20*(count+math.min(4,count)))
end
local function balance(p)
 return price-(p and p.credit and fee or 0)-earned(p)
end
function M.fresh(d)
 d.business.dyno290={owned=false,credit=false,pulls=0}
 d.business.tools350={basic=true}
end
local function plan(d)
 return d and type(d.business)=="table" and d.business.dyno290 or nil
end
-- One agreement, fixed at purchase. The down payment replaces the
-- ordinary cash charge. The shop clock is the only billing clock.
local function week(d) return math.floor(shadetree_clock600.minutes(d)/10080) end
local function terms(d,k,price)
 local b=d.business
 if not (b and b.economy and price and price>0 and not b.equipment093 and shadetree_clock600 and shadetree_clock600.minutes) then return end
 local down=math.ceil(price/20)*5
 local fee=math.ceil((price-down)*.08)
 local left=price-down+fee
 return {name=k,down=down,fee=fee,left=left,weekly=math.ceil(left/8),week=week(d)}
end
local function sound(t)
 if t==nil then return true end
 if type(t)~="table" or t.name~="Lift" and t.name~="Dyno" then return false end
 for _,k in ipairs({"down","fee","left","weekly","week"}) do
  local v=t[k]
  if type(v)~="number" or v<0 or v%1~=0 or v>1e7 then return false end
 end
 if t.due~=nil and (type(t.due)~="number" or t.due<0 or t.due%1~=0 or t.due>t.left) then return false end
 return t.left>0 and t.weekly>0 and t.left<=t.weekly*8
end
local function pay(b,t,amount)
 b.cash,t.left=b.cash-amount,t.left-amount
 if t.left==0 then b.equipment093=nil end
 table.insert(b.journal,1,{name=t.name.." finance",spec="-$"..amount,
  tip=t.left==0 and "Paid in full." or "$"..t.left.." left. Keep $50 aside for parts."})
 if #b.journal>40 then table.remove(b.journal) end
end
function M.bill093(d)
 local b=d and d.business
 local t=b and b.equipment093
 if not t or not sound(t) or not b.economy or not shadetree_clock600 then return false end
 local now=week(d)
 -- Partial installments remain due. Refunding purchases after the
 -- Monday cutoff cannot postpone a bill, even across save and reload.
 local advanced=now>t.week
 if advanced then
  t.due=math.min(t.left,(t.due or 0)+t.weekly*(now-t.week))
  t.week=now
 end
 local amount=math.min(math.max(0,b.cash-50),t.due or 0)
 if amount==0 then return advanced end
 t.due=t.due-amount
 pay(b,t,amount)
 return true
end
local function settle(d)
 -- A purchase can fall on Monday. Finish existing bills before taking
 -- the rollback snapshot so a failed purchase never reverses cash alone.
 if shadetree_career700 and shadetree_career700.progress then shadetree_career700.progress(d)
 else M.bill093(d) end
end
function M.valid(d)
 local b=d and d.business
 if type(b)=="table" and (not sound(b.equipment093) or not toolsValid(b) or not stand.valid(b)) then return false end
 local p=type(b)=="table" and b.dyno290
 return type(b)~="table" or p==nil or type(p)=="table" and type(p.owned)=="boolean"
  and type(p.credit)=="boolean" and not (p.owned and p.credit)
  and (p.rentals==nil or type(p.rentals)=="number" and p.rentals%1==0 and p.rentals>=0 and type(p.pulls)=="number" and p.rentals<=p.pulls)
  and type(p.pulls)=="number" and p.pulls>=0 and p.pulls%1==0
end
function M.access(d)
 local p=plan(d)
 return not p or p.owned or p.credit or not d.business.economy
end
function M.view(d)
 local b=d.business or {}
 local p=plan(d)
 local liftPrice
 for _,part in ipairs(shadetree_undercar and shadetree_undercar.items or {}) do
  if part.k=="postLift" then liftPrice=part.price;break end
 end
 return {road=(d.meters806 or 0)>=100,owned=not p or p.owned or not b.economy,credit=p and p.credit or false,
  pulls=p and p.pulls or 0,price=balance(p),fee=fee,rentCredit=earned(p),
  rival098=shadetree_racing and shadetree_racing.rival098 and shadetree_racing.rival098(d) or nil,
  speed=shadetree_speedshop340 and shadetree_speedshop340.view(d),
  tools350=catalog(d),moved350=b.spots350 and next(b.spots350)~=nil or false,
  stand062=stand.owned(d),price062=stand.price,light070=d.garage and d.garage.tripod>0 or false,
  equipment093=b.equipment093,lift093=terms(d,"Lift",liftPrice),dyno093=p and terms(d,"Dyno",balance(p)),
  liftPrice=liftPrice,lift=not b.economy or b.car500 and b.car500.postLift or false,
  visit=shadetree_career500 and shadetree_career500.visit290 and shadetree_career500.visit290(d) or nil}
end
-- Set the spares out on whatever bench top is clear.
function M.lay110(d)
 local s=spares(d);if not s then return true end
 local S=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 if not S or S.data~=d or not shadetree_bay1000 then return false end
 local b=d.business
 for _,row in ipairs(kits) do if s[row[5]] then
  for i=5,#row do local k=row[i].."_b"
   if not (b.spots350 and b.spots350[k]) then
    local at=shadetree_bay1000.spot110(S,k);if not at then return false end
    b.spots350=b.spots350 or {};b.spots350[k]=at
   end
  end
 end end
 return true
end
local function second(d,n,save)
 local kit=prices[n];local b=d.business
 if not kit or not pairable(kit) then return false,"One is all this shop needs" end
 if not own(d,kit[5]) then return false,"Buy the first one first" end
 if M.spare110(d,kit[5]) then return false,"There is already a spare here" end
 if M.coming110(d,"spare",kit[5]) then return false,"One is already on its way" end
 local cost=b.economy and (again[n] or kit[3]) or 0
 if b.cash<cost then return false,"Need $"..(cost-b.cash).." more" end
 local cash,ledger=b.cash,b.journal
 local o=boxed(d,kit,"spare")
 if not o then return false,"Collect existing orders first. No charge." end
 local function back() b.cash,b.journal=cash,ledger;shadetree_delivery170.cancel110(d,o) end
 b.cash=cash-cost
 b.journal={{name="Spare "..kit[2]:lower(),spec=os.date("%b %d   %H:%M").."    /    -"..cost.." USD",tip="Diagnostic tools   /   $"..b.cash.." on account"}}
 for i=1,math.min(39,#(ledger or {})) do b.journal[i+1]=ledger[i] end
 local ok,saved=pcall(save,d)
 if not ok or not saved then back();return false,"Could not save. No charge." end
 return true,shadetree_delivery170.title(o).."   /   Coming to the pallet between the garage doors"
end
function M.buy(d,n,save)
 if d.business and save and n>=104 and n<=118 then return second(d,n-100,save) end
 local b,p=d.business,plan(d)
 if b and n==15 and save then
  local t=shadetree_tripod070
  local blocked=t and t.blocked1500 and t.blocked1500(d)
  if blocked then return false,blocked end
  local old=d.garage
  local g={level=0,light=1,tripod=0}
  for key,value in pairs(old or {}) do g[key]=value end
  g.tripod=g.tripod>0 and 0 or 1
  d.garage=g
  local ok,written=pcall(save,d)
  if not ok or not written then d.garage=old;return false,"Could not save the work light" end
  if g.tripod==0 then return true,"Work light put away" end
  local where=g.spot070 and "Light back where you left it." or "Light to the left of the car."
  local action=type(g.lamp095)=="table" and g.lamp095.low==true and "raise" or "lower"
  return true,where.." Grab the mast to move it. Use the red clamp to "..action.." it."
 end
 if b and n==99 and save then
  local old=b.spots350
  b.spots350=nil
  M.lay110(d)
  local ok,saved=pcall(save,d)
  if not ok or not saved then b.spots350=old;return false,"Could not save equipment positions" end
  return true,"Probes on the red tray. Oil and coolant under the left bench."
 end
 if not b or not b.economy or not save then return false,"Equipment included in sandbox" end
 settle(d)
 b,p=d.business,plan(d)
 local cash,ledger,lift=b.cash,b.journal,b.car500 and b.car500.postLift
 if n==95 then
  local t=b.equipment093
  if not t or cash<t.left then return false,"Check the payoff balance." end
  local old=t.left
  local entries={}
  for i,v in ipairs(ledger) do entries[i]=v end
  b.journal=entries
  pay(b,t,old)
  local ok,wrote=pcall(save,d)
  if ok and wrote then return true,t.name.." paid off." end
  b.cash,b.journal,b.equipment093,t.left=cash,ledger,t,old
  return false,"Could not save. No charge."
 end
 if n==14 then return stand.buy(d,save) end
 local kit=prices[n]
 if kit then
  if M.owns350(d,kit[5]) then return false,"Already in your shop" end
  if M.coming110(d,"first",kit[5]) then return false,"One is already on its way" end
  if cash<kit[3] then return false,"Need $"..(kit[3]-cash).." more" end
  local box=boxed(d,kit,"first")
  b.cash=cash-kit[3]
  if not box then b.tools350[kit[5]]=true end
  b.journal={{name=kit[2],spec=os.date("%b %d   %H:%M").."    /    -"..kit[3].." USD",tip="Diagnostic tools   /   $"..b.cash.." on account"}}
  for i=1,math.min(39,#ledger) do b.journal[i+1]=ledger[i] end
  local success,saved=pcall(save,d)
  if not success or not saved then
   if box then shadetree_delivery170.cancel110(d,box) else b.tools350[kit[5]]=nil end
   b.cash,b.journal=cash,ledger
   return false,"Could not save. No charge."
  end
  if box then return true,shadetree_delivery170.title(box).."   /   Coming to the pallet between the garage doors" end
  return true,kit[2].." on the red tray beside the orange charger."
 end
 local owned,credit=p and p.owned,p and p.credit
 local ok,msg,loan
 if n==93 or n==94 then
  local h=M.view(d)
  loan=n==93 and h.lift093 or n==94 and h.dyno093
  if not loan or n==93 and h.lift or n==94 and h.owned then return false,"Check equipment and outstanding payments." end
  if cash<loan.down then return false,"Need $"..(loan.down-cash).." more for the deposit." end
  n=n==93 and 3 or 2
 end
 if n==3 then
  if not shadetree_undercar then return false,"Lift unavailable" end
  local j={}
  for i,v in ipairs(ledger) do j[i]=v end
  b.journal=j
  if loan then b.cash=loan.down+loan.left-loan.fee end
  ok,msg=shadetree_undercar.buyLift290(d)
  if not ok then b.journal,b.cash=ledger,cash;return false,msg end
 elseif n==1 or n==2 then
  if not p or p.owned then return false,"Roller dyno installed" end
  if n==1 and credit then return false,"One pull already paid for" end
  local cost=loan and loan.down or n==1 and fee or balance(p)
  if cash<cost then return false,"Need $"..(cost-cash).." more" end
  b.cash=cash-cost
  p.credit,p.owned=n==1,n==2
  b.journal={{name=p.credit and "Roller dyno / single pull" or "Roller dyno / installed",
   spec=os.date("%b %d   %H:%M").."    /    -"..cost.." USD",tip="Shop equipment   /   $"..b.cash.." on account"}}
  for i=1,math.min(39,#ledger) do b.journal[i+1]=ledger[i] end
  msg=p.credit and "One pull paid for. Only a saved run uses it." or "Roller dyno installed. Unlimited pulls."
 else return false,"Choose equipment" end
 if loan then
  b.cash,b.equipment093=cash-loan.down,loan
  msg=loan.name.." installed. $"..loan.down.." down, then $"..loan.weekly.." a week."
  b.journal[1]={name=loan.name.." deposit",spec="-$"..loan.down,tip="$"..loan.left.." left, including a $"..loan.fee.." fee."}
 end
 local saved,written=pcall(save,d)
 if not saved or not written then
  if loan then b.equipment093=nil end
  b.cash,b.journal=cash,ledger
  if b.car500 then b.car500.postLift=lift end
  if p then p.owned,p.credit=owned,credit end
  return false,"Could not save. No charge."
 end
 return true,msg
end
function M.consume(d,save,hp,loaded)
 local p=plan(d)
 local b=d and d.business
 if not b or not b.economy or p and not (p.credit or p.owned) then return "" end
 settle(d)
 b,p=d.business,plan(d)
 local used,rentals=p and p.credit,p and p.rentals
 local old,cash,rep,ledger=b.speed340,b.cash,b.rep500,b.journal
 if p then
  p.credit=false;p.pulls=p.pulls+1
  if used then p.rentals=(p.rentals or 0)+1 end
 end
 local note=hp and shadetree_speedshop340 and shadetree_speedshop340.result(d,nil,hp,loaded)
 if not p and not note then return "" end
 local ok,saved=pcall(save,d)
 if not ok or not saved then
  b.speed340,b.cash,b.rep500,b.journal=old,cash,rep,ledger
  if p then p.credit=used;p.pulls=p.pulls-1;p.rentals=rentals end
  return used and " / Credit retained (save failed)" or ""
 end
 return (used and " / Ticket used" or "")..(note and " / "..note or "")
end
function M.kits151(d)
 local b=d.business
 if b.tools350 then for _,kit in ipairs(kits) do if kit[3]>0 then b.tools350[kit[5]]=true end end end
 local T=shadetree_tools1000
 for _,row in ipairs(T.items) do if row.price>0 then T.unpack110(d,row.id) end end
 shadetree_undercar.ensure(d).postLift=true
 return true,"Lift, diagnostic kits and hand tools available"
end
return M

