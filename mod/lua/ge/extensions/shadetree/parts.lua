-- Regular parts catalog. Paid physical replacements use the freight manifest.
local M={}
local R=extensions and require("stgRepair510") or dofile("mod/lua/common/stgRepair510.lua")
M.repair510=R
M.lifterWear510=R.lifterWear
function M.releaseCustomer(d,engine,S,completed)
 R.transfer(engine,d)
 local kept={}
 -- The stand and the car share the shop floor. Collect only the ticket's
 -- own takeoffs, leaving the player's parcels, loose stock and other jobs.
 local function collect(x)
  for id,v in pairs(x.bay1000 and x.bay1000.items or {}) do
   if engine.serial and R.owner090(d,v)==engine.serial then
    local r=v.repair510 or v.cb065
    if completed and r and r.w>=55 then
     if v.cb065 then r.owner090,r.paid093=nil,nil
     else r.used,r.refund090=true,nil end
     kept[r.tag]=true
    else
     x.bay1000.items[id]=nil
     if S and S.data==x then
      if S.grip10==id then S.grip10=nil end
      if S.core510==v then S.core510=nil end
      S.dirtyBench1000,S.visualChange=true,true
     end
    end
   end
  end
 end
 S=S or shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 collect(d)
 if S and S.primary1000==d and S.data and S.data~=d then collect(S.data) end
 local count=0
 for _ in pairs(kept) do count=count+1 end
 return true,nil,count
end
local fmt=string.format
local products={
 [24]={"Factory connecting rod",39,"conrod","One 5.700 in rod. Set the removed piston down and aim at it to swap the rod. Keep its original bearing.","Length %.3f in",5.7,0},
 [25]={"Long H-beam connecting rod",69,"conrod600","One 6.000 in rod. Set the removed piston down and aim at it to swap the rod. Keep its original bearing.","Length %.3f in",6,0},
 [13]={"Front crank seal",9,"crankSeal","Remove the balancer and expose the crank nose.","Factory fit",0,0},
 [14]={"Rear main seal",12,"crankSeal","Expose the crank flange behind the flywheel.","Factory fit",0,0},
 [15]={"Oil pan gasket",14,"sumpSeal","Remove the pan and lift its old gasket. Fit to the bare rail.","Factory fit",0,0},
 [16]={"Timing cover gasket",12,"timingSeal","Expose the timing cover flange and lift out the old gasket.","Factory fit",0,0},
 [17]={"Water pump assembly",48,"waterPump","Release the hoses, belt and four pump bolts. Check the pump vent.","Factory fit",0,0},
 [18]={"Upper radiator hose",18,"m4upperHoseFree150","Loosen the radiator clamp with a screwdriver. Lift the hose by its bend.","Factory fit",0,0},
 [19]={"Lower radiator hose",22,"m4lowerHoseFree150","Loosen the lower radiator clamp. Take the rubber section below the alternator.","Factory fit",0,0},
 [20]={"Valve cover gasket",14,"cool550CoverSeal","One bank. Peel the old gasket from the removed cover before seating the new one on the lip.","Factory fit",0,0},
 [21]={"Intake gasket",16,"seal","One bank. Set a removed intake gasket down to exchange it for this replacement.","Factory fit",0,0},
 [22]={"Radiator repair core",82,"cool550Core","Disconnect both hoses. Set the leaking radiator down and fit this core to its tanks.","Factory fit",0,0},
 [23]={"Thermostat insert",15,"cool550Wax","Set the removed thermostat housing down. Fit this valve to the housing.","Factory fit",0,0},
 {"High Plains ring pack",32,"ringPack","One piston. Pull the piston and refit it through the deck.", "Ring gap %.4f in",.017,.00036},
 {"Rod bearing pair",18,"bearingPair","Remove and refit the rod cap at the journal.","Oil clearance %.4f in",.0018,.000041},
 {"Intake valve",26,"valve","Remove spring and odd-numbered valve, then install.","Stem clearance %.4f in",.0012,.00004},
 {"Exhaust valve",29,"valve","Remove spring and even-numbered valve, then install.","Stem clearance %.4f in",.0016,.00004},
 {"Stock valve springs (pair)",34,"spring","Remove both springs on one cylinder before fitting either.","Seat force %.0f lb",105,-.47},
 {"Spark plug",6,"plug","Disconnect the lead and remove the plug before fitting.","Electrode gap %.3f in",.035,0},
 {"Hydraulic lifters  /  pair",42,"lifter","Remove both lifters on one cylinder before fitting either.","Plunger travel loss %.4f in",0,.00042},
 {"Timing chain",68,"chain","Expose the timing drive and refit the chain.","Stretch %.2f%%",0,.017},
 {"Main bearing set",96,"mainsSet","Pull the crankshaft. The full set fits as the crank goes back in.","Main clearance %.4f in",.002,.000037},
 {"Oil pump",105,"oilPump","Remove the pan and pickup. Replace the pump from below.","End play %.4f in",.002,.00009},
 {"Head gasket",38,"headSeal","Lift one head and remove the gasket. Fit on the bare deck.","Estimated leak %.1f%%",0,.40},
 [12]={"Pushrod",15,"pushLoose530","One pushrod. Lift the rocker and seat the rod in the guide above the lifter.","Runout %.2f mm",0,.08},
}
M.productCount=#products
local function integer(v,lo,hi) return type(v)=="number" and v%1==0 and v>=lo and v<=hi end
local function state(d)
 if not d.parts then d.parts={next=1,stock={},used={},selected={},tags={}} end
 return d.parts
end
local function key(i) return "s"..i end
local function validSku(k)
 local n=type(k)=="string" and tonumber(k:match("^s(%d+)$"))
 return n and products[n] and key(n)==k
end
function M.valid(p)
 if p==nil then return true end
 if type(p)~="table" or not integer(p.next,1,2147483647) or not R.validState(p) then return false end
 for _,k in ipairs({"stock","used","selected","tags"}) do if type(p[k])~="table" then return false end end
 for k,n in pairs(p.stock) do if not validSku(k) or not integer(n,0,999) then return false end end
 for k,n in pairs(p.tags) do
  if type(k)~="string" or not k:match("^p%d+$") or type(n)~="string" or #n>40 then return false end
 end
 for j,r in pairs(p.used) do
  if not integer(j,1,#p.used) or type(r)~="table" or not integer(r.sku,1,#products)
    or (r.oil512~=nil and (r.sku~=6 or type(r.oil512)~="boolean"))
    or type(r.w)~="number" or not (r.w>=0 and r.w<=100)
    or (r.seat~=nil and (type(r.seat)~="number" or not (r.seat>=0 and r.seat<9999)))
    or type(r.tag)~="string" or #r.tag>40 or not integer(r.slot,1,79) then return false end
 end
 for j=1,#p.used do if not p.used[j] then return false end end
 for k,n in pairs(p.selected) do
  if not validSku(k) or not integer(n,1,#p.used) or key(p.used[n].sku)~=k then return false end
 end
 return true
end
-- Bin contents stay in the garage across project swaps. Tags and measurements
-- belong to the part, even after moving it across multiple engine records.
local function bin(d)
 if not d.bins then d.bins={next=1,stock={},used={},selected={},tags={}} end
 return d.bins
end
local function removeUsed(p,n)
 local r=table.remove(p.used,n)
 for k,v in pairs(p.selected) do
  if v==n then p.selected[k]=nil elseif v>n then p.selected[k]=v-1 end
 end
 return r
end
function M.recover(d,item)
 local p=item.parts
 local shelf=bin(d)
 for k,n in pairs(p.stock) do
  if (shelf.stock[k] or 0)+n>999 then return false,"Clear some room in the garage bins" end
 end
 for k,n in pairs(p.stock) do shelf.stock[k]=(shelf.stock[k] or 0)+n end
 for _,r in ipairs(p.used) do shelf.used[#shelf.used+1]=r end
 if R.enabled(d,1) then R.migrate(d) end
 return true
end
function M.move(d,i,fromBin)
 local p=state(d)
 local src,dst=p,bin(d)
 if fromBin then src,dst=dst,src end
 if not integer(i,1,#products+#src.used) then return false,"Choose a stored part" end
 if products[i] then
  local k=key(i)
  if (src.stock[k] or 0)<1 then return false,"No loose parts on this shelf" end
  if (dst.stock[k] or 0)>=999 then return false,"Shelf full" end
  src.stock[k]=src.stock[k]-1
  dst.stock[k]=(dst.stock[k] or 0)+1
 else
  local take=removeUsed(src,i-#products)
  dst.used[#dst.used+1]=take
 end
 if R.enabled(d,1) then R.migrate(d);return true,"See Coming to you on the laptop" end
 return true,fromBin and "Moved to active engine stock" or "Stored in garage bins"
end
function M.rows(d,fromBin)
 local p=(fromBin and d.bins or not fromBin and d.parts) or {stock={},used={},selected={}}
 local rows={}
 for i,v in ipairs(products) do
  local k=key(i)
  rows[i]={name=v[1],price=v[2],stock=p.stock[k] or 0,mesh=v[3],spec="New   /   "..fmt(v[5],v[6]),tip=v[4].." New stock is used on the next matching installation.",action="Buy & stage"}
  if not fromBin and R.enabled(d,i) then
   rows[i].repair510=true
   if i==2 then rows[i].mesh="rodCap" end
   rows[i].alder510=getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil
   local fit=({[3]="Intake side. Remove the rocker and spring to reach the valve.",[4]="Exhaust side. Remove the rocker and spring to reach the valve.",[1]="Set the removed piston down and fit rings to its crown.",[2]="Fit at the exposed rod journal.",[5]="Fit the springs individually.",[6]="Fit and tighten in an empty plug hole.",[7]="Two lifters. Fit each to its empty bore.",[9]="Pull the crank and aim at an exposed main saddle."})[i] or v[4]
   rows[i].tip=fit
   if i==6 and shadetree_career500 and shadetree_career500.sponsor510 and shadetree_career500.sponsor510(d) then
    rows[i].price=0;rows[i].spec="Rae covers one plug"
   end
   rows[i].action="Order"
   if i==22 then rows[i].price,rows[i].action,rows[i].tip=nil,"Locked","Radiators are sold complete." end
  end
 end
 for j,r in ipairs(p.used) do
  local v=products[r.sku]
  local measure=(r.seat or v[6])+r.w*v[7]
  if r.sku==6 then measure=select(3,shadetree_health.plug512(d,nil,r.w,r.oil512)) end
  rows[#rows+1]={name=v[1].."   /   "..r.tag,price=0,wear=r.w,mesh=v[3],spec=fmt(v[5],measure),tip=v[4].." Staged takeoffs take priority over new stock.",action=p.selected[key(r.sku)]==j and "Unstage" or "Stage used"}
  if not fromBin and R.enabled(d,r.sku) then
   rows[#rows].action="Send to pallet"
   rows[#rows].tip="Collect this takeoff outside. It keeps its original wear."
  end
 end
 if fromBin then
  for i,r in ipairs(rows) do
   r.price=nil;r.action="Take to project"
   r.tip=i<=#products and "Available to any project. Move one to the current rack before refitting." or "Take this tagged part to your project, then stage it from the project rack."
  end
 end
 return rows
end
function M.buy(d,i)
 if not integer(i,1,#products+(d.parts and #d.parts.used or 0)) then return false,"Unknown component" end
 local p=state(d)
 if products[i] then
  local k=key(i)
  if (p.stock[k] or 0)>=999 or p.next>=2147483647 then return false,"Rack full" end
  if R.enabled(d,i) then
   local ok,msg=R.order(d,i)
   if ok and i==6 and shadetree_career500 and shadetree_career500.sponsor510 then shadetree_career500.sponsor510(d,true) end
   return ok,msg
  end
  p.stock[k]=(p.stock[k] or 0)+1;p.selected[k]=nil
  return true,"Staged  /  "..products[i][4]
 end
 local n=i-#products
 local k=key(p.used[n].sku)
 if R.enabled(d,p.used[n].sku) then
  local ok,msg=R.order(d,p.used[n].sku,p.used[n])
  if ok then removeUsed(p,n) end
  return ok,msg
 end
 if p.selected[k]==n then p.selected[k]=nil;return true,"Returned to shelf" end
 p.selected[k]=n
 return true,"Staged used part  /  "..products[p.used[n].sku][4]
end
-- Return the stock SKU, packet index and current installed state. The
-- physical valve count is 16, while spring and lifter wear is paired by bore.
local function resolve(d,k,i)
 local c=math.ceil(i/2)
 if k=="piston" then return 1,i,d.bottom.piston[i] end
 if k=="rodCap" then return 2,24+i,d.bottom.rodCap[i] end
 if k=="valve" then return i%2==1 and 3 or 4,(i%2==1 and 32 or 40)+c,d.top.valve[i] end
 if k=="spring" or k=="lifter" then
  local a=k=="spring" and d.top.spring or d.service.lifters
  return k=="spring" and 5 or 7,(k=="spring" and 48 or 64)+c,a[c*2-1] or a[c*2]
 end
 if k=="plug" then return 6,56+i,d.spark.plugs[i] end
 if k=="chain" then return 8,74,d.top.chain end
 if k=="crank" then return 9,75,d.bottom.crank end
 if k=="pump" then return 10,77,d.bottom.pump end
 if k=="gasket" then return 11,77+i,d.top.gasket[i] end
end
function M.before(d,k,i)
 if not d.parts then return end
 local sku,slot,on=resolve(d,k,i)
 if R.enabled(d,sku) then return end
 if sku and on==false and (d.parts.selected[key(sku)] or (d.parts.stock[key(sku)] or 0)>0) then
  return {k=k,i=i,sku=sku,slot=slot}
 end
end
function M.after(d,h,t)
 if not t then return end
 local _,_,fitted=resolve(d,t.k,t.i)
 if not fitted then return end
 local p=d.parts
 local k,slot=key(t.sku),t.slot
 local tag="p"..slot
 local old={tag=p.tags[tag] or fmt("%d-O%02d",d.serial or 0,slot),w=h.damage[slot],sku=t.sku,slot=slot}
 if t.sku==6 then old.oil512=select(4,shadetree_health.plug512(d,t.i)) end
 if t.sku==5 and shadetree_engineering and shadetree_engineering.seat then old.seat=shadetree_engineering.seat(d,slot-48) end
 local index=p.selected[k]
 if index then
  local take=table.remove(p.used,index)
  p.selected[k]=nil
  for s,n in pairs(p.selected) do if n>index then p.selected[s]=n-1 end end
  p.tags[tag]=take.tag;h.damage[slot]=take.w
 else
  if (p.stock[k] or 0)<1 then return end
  p.stock[k]=p.stock[k]-1
  p.tags[tag]=fmt("%d-N%04d",d.serial or 0,p.next)
  p.next=p.next+1;h.damage[slot]=0
 end
 p.used[#p.used+1]=old
 h.rev=h.rev%2147483646+1
 return "Fitted "..products[t.sku][1].."  /  "..p.tags[tag].."   •   Takeoff "..old.tag
end
return M
