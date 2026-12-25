local tires090=extensions and require("stgTire090") or dofile("mod/lua/common/stgTire090.lua")
-- Five-lug storefront. Every key is re-resolved against the current vehicle
-- and inventory before any charge, including on return from another save.
local M={}
local function side(a) return a.corner==1 and "Front" or "Rear" end
local function amount(a,t)
 -- Prices are for pairs. Keep early kits on the existing workshop price scale.
 return math.max(70,math.floor((a.value*.63+t.value*.9)/5+.5)*5)
end
local function tirePrice(t) return math.max(65,math.floor(t.value*.95)) end
local function oversize(a,t)
 return t.radius>.356 or t.halfWidth>(a.corner==1 and .133 or .153)
end
function M.bind(U,P,lookup,hooks)
 local all,opposite,index,byKey={},{},{},{}
 local function sku(a) return (a.corner==1 and "front" or "rear")..a.id end
 local function label(a) return side(a).." / "..a.name.." "..a.size.." "..a.finish end
 for _,a in ipairs(P.wheels500) do
  local key=sku(a)
  local p=lookup[key] or {sku=key,k=a.corner==1 and "front" or "rear",id=a.id,name=label(a),
   price=amount(a,a.options[1]),mesh=a.options[1].service}
  lookup[key]=p
  all[#all+1]=p
  if a.corner==3 then opposite[a.family]=a end
 end
 local function init()
  if index[1] then return end
  for _,a in ipairs(P.wheels500) do
   for _,t in ipairs(a.options) do
    local key=sku(a).."_"..t.id
    local e={a=a,t=t,key=key,search=(label(a).." "..t.name.." "..a.part.." "..t.part):lower(),large=oversize(a,t)}
    index[#index+1],byKey[key]=e,e
   end
  end
  for _,e in ipairs(index) do
   local b=e.a.corner==1 and opposite[e.a.family]
   local tire=b and b.byFamily[e.t.family]
   if tire and b.size==e.a.size and b.finish==e.a.finish then e.rear=byKey[sku(b).."_"..tire.id] end
  end
 end
 local function fitted(d,e)
  local _,t=P.resolve(d,e.a.corner,e.a.id)
  return t and t.id==e.t.id
 end
 local function offer(d,c,e,mode,both)
  local a,t=e.a,e.t
  local p=lookup[sku(a)]
  local own=c.owned[p.sku]
  local r=d.vehicle600 and d.vehicle600.running
  local tireKey=P.rubber500(a.corner,a.id)..t.id
  local count=r and r.stock[tireKey] or 0
  local price=a.id<=6 and t.id==1 and p.price or amount(a,t)
  local used=math.floor(price*.58)
  local status,action,tip,sell="Pair","Order","Two mounted wheels on the delivery pallet between the doors. Fit both on the same axle."
  if both then
   if own or c.owned[sku(e.rear.a)] then return end
   local other=offer(d,c,e.rear,mode,false)
   if not other then return end
   price,used=price+other.price,used+other.used500
   status,tip="Four wheels","Front and rear pairs delivered together. Match the labels to the hubs."
  elseif mode=="Tires" then
   if not own then return end
   price,used=count>0 and 0 or tirePrice(t),nil
   action=count>0 and "Stage" or "Order"
   status=count.." loose"
   tip="Pair for "..a.name.." "..a.size..". Set one delivered tire beside the changer outside and carry the wheel there. Use the changer and balancer or pay $25 per wheel."
  elseif own and c.single094 and c.single094[p.sku] then
   if mode=="Sell" then return end
   if not fitted(d,e) then return offer(d,c,e,"Tires",false) end
   price,used,status,action,tip=math.ceil(price/2),nil,"Missing mate","Order one","One mounted wheel to complete this donor pair."
  elseif own then
   local where,help=hooks.where(d,c,p)
   local first=P.wheel(a.corner,a.id)
   local last=P.wheel(a.corner+1,a.id)
   if fitted(d,e) and hooks.sale(d,c,p.k,p.id)==2 and not c.spare[first] and not c.spare[last] then
    local wear=((c.used[first] or 0)+(c.used[last] or 0))*.5
    sell=math.max(1,math.floor(price*.37*(1-wear/100)))
   end
   if mode=="Sell" and not sell then return end
   if not fitted(d,e) then
    return offer(d,c,e,"Tires",false)
   end
   price,used,status,action,tip=0,nil,where,"Locate",help
   if mode=="Sell" then price,action,tip=sell,"Sell","Trade in both loose wheels from the shop." end
  elseif mode=="Sell" then return end
  if mode=="Used" then
   if not used then return end
   price,action,tip=used,"Order used","35% tire wear. "..tip
  elseif used then tip=tip.." Used pairs have 35% tire wear." end
  local which=both and "Both" or side(a)
  local warning=e.large or both and e.rear.large
  if warning then tip="Oversize. Check fender and steering clearance before driving. "..tip end
  local name=a.name.." "..a.size.." / "..a.finish
  local tires=mode=="Tires"
  if tires then name=t.name.." / "..a.size;action=price==0 and "Stage" or "Order tires" end
  return {name=name,price=price,used500=used,sell500=sell,action=action,tip=tip,
   key500=mode.."_"..(both and "4" or "2").."_"..e.key,mesh=t.service,preview440=t.service,
   spec=which.." / "..(tires and a.name.." "..a.finish or t.name).." / "..status,
   wheel500={rim=a.name,size=a.size,side=which,finish=a.finish,tire=t.name,oversize=warning or false,
    diameter=math.floor(t.radius/.0127*10+.5)/10,mode=mode}}
 end
 local keys={"rim","size","finish","tire","side"}
 function U.wheelPage500(d,f)
  init()
  f=type(f)=="table" and f or {}
  local c=hooks.state(d)
  local mode=f.mode=="Tires" and "Tires" or f.mode=="Sell" and "Sell" or f.used and "Used" or "Pair"
  local both=f.side=="Both" and (mode=="Pair" or mode=="Used")
  local limit=math.max(1,math.min(100,math.floor(tonumber(f.limit) or 18)))
  local query={}
  for word in tostring(f.query or ""):lower():gmatch("%S+") do query[#query+1]=word end
  local result,sets={},{}
  for _,k in ipairs(keys) do sets[k]={} end
  local function consider(e)
   local a=e.a
   if both and not e.rear then return end
   if not f.showAll and mode~="Sell" and (e.large or both and e.rear.large) then return end
   local own=c.owned[sku(a)]
   if both and (own or c.owned[sku(e.rear.a)]) or mode=="Used" and own then return end
   if (mode=="Tires" or mode=="Sell" or f.owned) and not own then return end
   if mode=="Sell" and (not fitted(d,e) or not offer(d,c,e,mode,false)) then return end
   for _,word in ipairs(query) do if not e.search:find(word,1,true) then return end end
   local bad
   for _,k in ipairs(keys) do
    local val=k=="rim" and a.name or k=="tire" and e.t.name or k=="side" and (both and "Both" or side(a)) or a[k]
    if f[k] and f[k]~="" and f[k]~="All" and f[k]~=val then
     if bad then return end
     bad=k
    end
   end
   if not bad or bad=="rim" then sets.rim[a.name]=true end
   if not bad or bad=="size" then sets.size[a.size]=true end
   if not bad or bad=="finish" then sets.finish[a.finish]=true end
   if not bad or bad=="tire" then sets.tire[e.t.name]=true end
   if not bad or bad=="side" then
    sets.side[side(a)]=true
    if e.rear and mode~="Tires" and mode~="Sell" then sets.side.Both=true end
   end
   if not bad then result[#result+1]=e end
  end
  for _,e in ipairs(index) do consider(e) end
  -- Present each finish and rim once. Keep the exact available tires on
  -- its card, so browsing the next design doesn't mean paging past 20 tires.
  local optionsByRim={}
  local combinationCount=#result
  if f.grouped and (mode=="Pair" or mode=="Used") then
   local grouped={}
   for _,e in ipairs(result) do
    local group=optionsByRim[e.a]
    if not group then
     group={};optionsByRim[e.a]=group;grouped[#grouped+1]=e
    end
    group[#group+1]=e
    if c.owned[sku(e.a)] and fitted(d,e) then grouped[#grouped]=e end
   end
   result=grouped
  end
  local pages=math.max(1,math.ceil(#result/limit))
  local page=math.min(pages,math.max(1,math.floor(tonumber(f.page) or 1)))
  local rows,options={},{}
  for j=(page-1)*limit+1,math.min(page*limit,#result) do
   local e=result[j]
   local row=offer(d,c,e,mode,both)
   if row and optionsByRim[e.a] then
    local tires={}
    for _,option in ipairs(optionsByRim[e.a]) do
     local other=offer(d,c,option,mode,both)
     if other then
      tires[#tires+1]={name=option.t.name,price=other.price,key=other.key500,large=other.wheel500.oversize}
     end
    end
    row.tires500=tires
   end
   rows[#rows+1]=row
  end
  for k,set in pairs(sets) do
   local list={}
   for x in pairs(set) do list[#list+1]=x end
   table.sort(list)
   options[k]=list
  end
  return {rows=rows,total=#result,combinations=combinationCount,pages=pages,page=page,filterOptions=options}
 end
 function U.wheelBuy500(d,key,trade,selectOnly)
  init()
  if type(key)~="string" then return false,"Select wheels" end
  local mode,count,id=key:match("^(%a+)_([24])_(%w+_%d+)$")
  local e=id and byKey[id]
  if not e or not ({Pair=true,Used=true,Sell=true,Tires=true})[mode] then return false,"Choose a matching pair" end
  local both=count=="4"
  if trade=="sell" then mode="Sell" elseif trade=="used" then mode="Used" end
  if both and (not e.rear or mode=="Tires" or mode=="Sell") then return false,"Only matched sets can be ordered together" end
  if not shadetree_running600 then return false,"Tire Service unavailable" end
  if not selectOnly then U.ensure(d);U.migrateWheels(d) end
  local c=hooks.state(d)
  local row=offer(d,c,e,mode,both)
  if selectOnly then return row end
  if not row or row.wheel500.mode~=mode then return false,"Selection changed. Check availability." end
  local b=d.business
  if mode~="Sell" and b and b.economy and b.cash<row.price then return false,"Not enough cash" end
  if not b then return false,"Open a project first" end
  local r=shadetree_running600.ensure(d)
  local p=lookup[sku(e.a)]
  local message
  if mode=="Tires" then
   local k=P.rubber500(e.a.corner,e.a.id)
   if row.price>0 then
    local ok,msg=tires090.order(d,r,k,e.t.id)
    if not ok then return false,msg end
    message=msg
   else
    r.rubber[k]=e.t.id
    message="Remaining tires staged at Tire Service outside"
   end
  elseif mode=="Sell" then
   local _,ids=hooks.sale(d,c,p.k,p.id)
   for _,id in ipairs(ids) do d.bay1000.items[id]=nil end
   for i=e.a.corner,e.a.corner+1 do
    local slot=P.wheel(i,e.a.id)
    r.fit[slot],c.used[slot]=nil,nil
    if r.rubber090 then r.rubber090[slot]=nil end
   end
   c.owned[p.sku]=nil
   if c.staged[p.k]==p.id then
    c.staged[p.k]=0
    for _,q in ipairs(all) do if q.k==p.k and c.owned[q.sku] then c.staged[p.k]=q.id;break end end
   end
   message="Pair sold"
  elseif row.action=="Order one" then
   if not hooks.freight(d) then return false,"Open the workshop first" end
   shadetree_delivery170.shipWheels(d,p,1)
   c.single094[p.sku]=nil
   message="One mounted wheel ordered for delivery outside"
  elseif row.action=="Locate" then
   if hooks.rack(d,c,p.k,p.id)>0 then c.staged[p.k]=p.id end
   return true,row.tip
  else
   local prior=d.delivery170
   local seq=prior and prior.seq
   local count=prior and #prior.orders or 0
   local undo={}
   local function ship(x)
    local a,t=x.a,x.t
    local item=lookup[sku(a)]
    local before=c.staged[item.k]
    undo[#undo+1]=function() c.owned[item.sku]=nil;c.staged[item.k]=before end
    c.owned[item.sku],c.staged[item.k]=true,item.id
    for i=a.corner,a.corner+1 do
     local k=P.wheel(i,a.id)
     local fit,wear=r.fit[k],c.used[k]
     local old=r.rubber090 and r.rubber090[k]
     if r.rubber090 then r.rubber090[k]=nil end
     undo[#undo+1]=function()
      r.fit[k],c.used[k]=fit,wear
      if r.rubber090 then r.rubber090[k]=old end
     end
     r.fit[k]=t.id
     c.used[k]=mode=="Used" and 35 or nil
    end
    if hooks.freight(d) then shadetree_delivery170.shipWheels(d,item,2) end
   end
   local ok,why=pcall(function() ship(e);if both then ship(e.rear) end end)
   if not ok then
    for _,restore in ipairs(undo) do restore() end
    if prior then
     prior.seq=seq
     while #prior.orders>count do table.remove(prior.orders) end
    end
    d.delivery170=prior
    if log then log("E","Shadetree","Wheel delivery failed "..tostring(why)) end
    return false,"Delivery failed. No charge."
   end
   message=(both and "Four mounted wheels" or "Mounted pair")..(hooks.freight(d) and " ordered for delivery outside" or " on the yellow rack")
  end
  local amount=mode=="Sell" and row.price or -row.price
  if amount~=0 then
   if b.economy then b.cash=b.cash+amount end
   table.insert(b.journal,1,{name=row.wheel500.side.." / "..row.name,spec=b.economy and string.format("%+d USD",amount) or "Sandbox",tip=message})
   if #b.journal>40 then table.remove(b.journal) end
  end
  return true,message
 end
 return all
end
return M

