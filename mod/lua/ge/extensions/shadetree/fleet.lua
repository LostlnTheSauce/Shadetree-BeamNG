-- One active project plus a flat rack. Never recursively embed a second rack.
local M={}
local globals={stand1000=true,sheets900=true,vehicle600=true,bins=true,business=true,parcel=true,garage=true,eta=true,rack=true,nextSerial=true,tool=true,ship=true,scrap=true}
local names={"Sunday Driver","Backroad Special","Night Shift","Bench Racer","Second Wind","Shop Truck","Quarter Mile"}
M.products={
 {"Bare 353",525,"4.000 bore / 9.025 deck","Order a rotating kit, heads and cam. Ancillaries included"},
 {"353 short block",1595,"Factory rotating assembly","Choose heads, cam and induction"},
 {"353 long block",2575,"Factory heads and cam","Intake, carb and air cleaner on bench"},
 {"353 crate",3295,"Stock 2V / 8.56 nominal","Factory replacement, ready for hookup"},
 {"383 crate",5495,"Street heads / Street cam / 4V","Balanced 3.750 stroke, 4.030 bore"}
}
for _,r in ipairs(M.products) do r.name,r.price,r.spec,r.tip=unpack(r) end
local function int(x,l,h) return type(x)=="number" and x%1==0 and x>=l and x<=h end
function M.new(d)
 d.serial,d.rack,d.nextSerial,d.projectName=1,{},2,"Original 353"
 d.tool,d.ship,d.scrap=1,0,0
 return d
end
local function project(d,limit)
 return type(d)=="table" and int(d.serial,1,limit-1) and type(d.projectName)=="string" and
   #d.projectName>0 and #d.projectName<=48 and not d.projectName:find("%c")
end
local function free(d)
 for _,n in pairs(d.loc) do if n==-1 then return false end end
 return d.delivery==0 and d.service.stage=="stand" and d.service.index==0
end
local function stored(d,limit)
 if not project(d,limit) then return false end
 for k in pairs(globals) do if d[k]~=nil then return false end end
 return shadetree_assembly.valid(d,true) and free(d)
end
function M.valid(d)
 if type(d)~="table" then return false end
 local g=d.garage
 if g~=nil and (type(g)~="table" or not int(g.level,0,3) or not int(g.light,1,3) or not int(g.tripod,0,3)) then return false end
 if d.eta~=nil and (not int(d.eta,0,4102444800) or (d.eta>0 and not d.parcel and d.ship==0 and d.delivery==0)) then return false end
 if type(d)~="table" or not int(d.nextSerial,2,2147483647) or not project(d,d.nextSerial) or
   not int(d.ship,0,#shadetree_bottom.products) or not int(d.tool,1,3) or not int(d.scrap,0,2147483647) or type(d.rack)~="table" then return false end
 local used={[d.serial]=true}
 for k in pairs(d.rack) do if not int(k,1,#d.rack) then return false end end
 for i=1,#d.rack do
   local item=d.rack[i]
   if not stored(item,d.nextSerial) or used[item.serial] then return false end
   used[item.serial]=true
 end
 return true
end
local function snapshot(d)
 local t={}
 for k,v in pairs(d) do if not globals[k] then t[k]=v end end
 return t
end
local function label(d)
 return string.format("#%04d  %s",d.serial,d.projectName)
end
function M.rename(d)
 if not M.valid(d) then return false,"Check engine rack" end
 local nextName=names[1]
 for i,v in ipairs(names) do if v==d.projectName then nextName=names[i%#names+1];break end end
 d.projectName=nextName
 return true,label(d)
end
local function removeInduction(d)
 d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron=1,3,4,5,6,12
 d.loc.oldL,d.loc.oldR=13,14
 d.links.vacuum,d.links.throttle=false,false
 d.wing=0
 for i=1,4 do d.bolts[i]=0 end
 for i=1,8 do d.rail[i]=0 end
end
local function removeHeads(d)
 local t,s=d.top,d.service
 for _,k in ipairs({"chain","camgear","crankgear","belt","pump","balancer","seal","cover"}) do t[k]=false end
 t.cam=0
 for i=1,2 do
   s.covers[i]=false
   t.head[i],t.gasket[i],t.exhaust[i]=0,false,false
 end
 for i=1,16 do
   if i<=8 then s.bolts[i]=0 end
   t.valve[i],t.spring[i],t.bolt[i]=false,false,0
   s.rockers[i],s.rods[i],s.lifters[i],s.torque[i]=false,false,false,0
 end
end
function M.buy(d,i)
 if not M.valid(d) or not M.products[i] or d.nextSerial>=2147483647 then return false,"Check project order" end
 local t=snapshot(shadetree_assembly.new())
 t.serial,t.projectName=d.nextSerial,M.products[i][1]
 t.links.fuel=false
 t.service.stage="stand"
 t.service.mounts={0,0}
 for k in pairs(t.service.links) do t.service.links[k]=false end
 if i<=3 then removeInduction(t) end
 -- No heads or cam: coil, distributor, plugs and leads ship on the cart.
 if i<=2 then removeHeads(t);shadetree_assembly.looseSpark(t) end
 if i==1 then
   t.bottom=shadetree_bottom.new("bare")
   t.links.pump=false
   if shadetree_accessories then shadetree_accessories.bare(t) end
 end
 if i==5 then
   t.bottom=shadetree_bottom.new("383")
   t.top.head={2,2};t.top.cam=3
   t.loc.iron,t.loc.dual,t.loc.carb,t.loc.quad=8,0,6,0
 end
 -- Without induction the intake crossover is open, so the block ships dry.
 if i<=3 then t.bottom.coolant=0 end
 shadetree_assembly.trim182(t)
 if not stored(t,d.nextSerial+1) then return false,"Invalid project" end
 d.rack[#d.rack+1]=t
 d.nextSerial=d.nextSerial+1
 return true,label(t).." stored"
end
function M.swap(d,i)
 if not shadetree_assembly.valid(d) or not d.rack[i] then return false,"Choose a stored engine" end
 if d.parcel or d.ship~=0 or d.delivery~=0 then return false,"Open your parcel first" end
 if not free(d) then return false,"Free your hands and return the stand upright" end
 local old=snapshot(d)
 local item=d.rack[i]
 if shadetree_parts and shadetree_parts.repair510 then shadetree_parts.repair510.transfer(old,item) end
 d.rack[i]=old
 for k in pairs(old) do d[k]=nil end
 for k,v in pairs(item) do d[k]=v end
 -- Hardware and remaining charge travel with the engine snapshot. Do not
 -- display the previous engine's temporary pressure and power readouts.
 if shadetree_performance then shadetree_performance.clearReadings(d) end
 return true,label(d).." on stand"
end
local function clone(t)
 if type(t)~="table" then return t end
 local copy={}
 for k,v in pairs(t) do copy[k]=clone(v) end
 return copy
end
function M.salvage(d,i)
 if not shadetree_assembly.valid(d) or not d.rack[i] then return false,"Choose a stored engine" end
 local item=d.rack[i]
 if item.machine700 and item.machine700.order then return false,"Collect the machine work first" end
 if d.machine700 and d.machine700.order then return false,"Collect the active project's machine work first" end
 for _,job in ipairs(d.business and d.business.career500 and d.business.career500.jobs or {}) do
  if item.serial and job.serial==item.serial then return false,"Return the customer engine through Engine work" end
 end
 local t,b=clone(d.top),clone(d.bottom)
 local src,short=item.top,item.bottom
 for j,n in ipairs(src.stock) do t.stock[j]=t.stock[j]+n end
 local headSku,installedSlot={},{}
 for bank,h in ipairs(src.head) do
   if h>0 then
     local assembled=true
     for j=bank*8-7,bank*8 do if not src.spring[j] then assembled=false end end
     local sku=h+(assembled and 5 or 8)
     headSku["head"..bank]=sku
     installedSlot["head"..bank]=t.stock[sku]+1
     t.stock[sku]=t.stock[sku]+1
   end
 end
 if src.cam>0 then t.stock[src.cam]=t.stock[src.cam]+1;installedSlot.cam=t.stock[src.cam] end
 for j,u in ipairs(src.orders or {}) do
   t.orders=t.orders or {}
   local slot=u.blueprint and (installedSlot[u.at] or (d.top.stock[u.sku]+u.slot))
   t.orders[#t.orders+1]={slot=slot,sku=headSku[u.at] or u.sku,at="rack",donor=u.donor or item.serial,order=u.order or j,blueprint=u.blueprint}
 end
 for j=3,#short.stock do b.stock[j]=b.stock[j]+short.stock[j] end
 -- A seized assembly forfeits its installed crank, rods and pistons.
 if short.wear<100 then
   if short.crank then b.stock[short.crankId]=b.stock[short.crankId]+1 end
   for _,fitted in ipairs(short.piston) do
     if fitted then
       b.stock[short.rodId]=b.stock[short.rodId]+1
       b.stock[short.pistonId]=b.stock[short.pistonId]+1
     end
   end
 end
 local s=b.stock
 s[1]=math.min(s[3],math.floor(s[5]/8),math.floor(s[7]/8))
 s[2]=math.min(s[4],math.floor(s[5]/8),math.floor(s[8]/8))
 local credit=short.wear<100 and 125 or 45
 if not shadetree_top.valid(t) or not shadetree_bottom.valid(b) or d.scrap+credit>2147483647 then
   return false,"No salvage capacity"
 end
 if item.parts and shadetree_parts then
  local ok,msg=shadetree_parts.recover(d,item)
  if not ok then return false,msg end
 end
 d.top,d.bottom,d.scrap=t,b,d.scrap+credit
 if shadetree_health then shadetree_health.salvage(d,item) end
 table.remove(d.rack,i)
 if d.business and d.business.stand1000 and d.business.stand1000.serial==item.serial then d.business.stand1000=nil end
 return true,label(item).." salvaged / scrap $"..credit
end
return M
