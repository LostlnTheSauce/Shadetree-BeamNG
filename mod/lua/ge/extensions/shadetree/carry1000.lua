-- Portable bench parts. Setting a carried part down off the cart or trays
-- takes its unit off the shelf counts, together with its rack order and wear
-- record, into d.carry1000. Picking it up puts the unit back in the slot a
-- legacy fit consumes, so the parts table, trays and fit rules never see it
-- twice and never lose it. Timing parts and the pan are removed units, not
-- stock, so their record leaves the hand slot of the trays instead.
local M={}
local kinds={"cam","head","crank","piston"}
local number={cam=1,head=2,crank=3,piston=4}
local titles={chain="Timing chain",camgear="Cam gear",crankgear="Crank gear",pan="Oil pan"}
local cams={"Factory cam","RV cam","Street cam","Street/Strip cam","Competition cam"}
local heads={[6]="Factory head",[7]="Street head",[8]="Competition head",[9]="Bare factory head",[10]="Bare street head",[11]="Bare competition head"}
local skus={cam={[1]=1,[2]=1,[3]=1,[4]=1,[5]=1},head={[6]=1,[7]=1,[8]=1,[9]=1,[10]=1,[11]=1},
 crank={[3]=1,[4]=1,[12]=1,[13]=1},piston={[7]=1,[8]=1,[9]=1,[10]=1,[11]=1,[14]=1,[15]=1,[16]=1,[17]=1}}
local rods={[5]=1,[6]=1}
local sizes={cam=1,head=12,crank=1,piston=2,rod=1}
local kits={{3,5,7},{4,5,8}}
local fields={uid=true,k=true,sku=true,rod=true,refit=true,clean=true,seen=true,n=true,angle=true,order=true,wear=true,open510=true}
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
local function copy(v)
 if type(v)~="table" then return v end
 local o={}
 for k,w in pairs(v) do o[k]=copy(w) end
 return o
end
-- Shelf units behind a record: top flag, SKU, health shelf key.
local function units(v)
 if v.k=="cam" or v.k=="head" then return {{true,v.sku,v.k..v.sku}} end
 if v.k=="crank" then return {{false,v.sku,"crank"..v.sku}} end
 if v.k=="piston" then return {{false,v.sku,"piston"..v.sku},{false,v.rod,"rod"..v.rod}} end
 return {}
end
local function name(v)
 if titles[v.k] then return titles[v.k] end
 local b=v.order and v.order.u.blueprint
 if b and shadetree_engineering and shadetree_engineering.cardLabel then return shadetree_engineering.cardLabel(b) end
 if v.k=="cam" then return cams[v.sku] end
 if v.k=="head" then return heads[v.sku] end
 local p=shadetree_bottom and shadetree_bottom.products
 if v.k=="crank" then return p and p[v.sku][1] or "Crankshaft" end
 return p and p[v.sku][1].." + "..p[v.rod][1] or "Piston and rod"
end
local function held(c)
 if not c then return end
 for i,v in ipairs(c.items) do if v.slot==0 then return v,i end end
end
local function trays(d)
 local c=d.cargo700
 if type(c)=="table" and type(c.items)=="table" then return c end
end
local function store(d)
 local s=d.carry1000
 if type(s)=="table" and type(s.items)=="table" then return s end
end
local function reconcile(d)
 if shadetree_handling700 and shadetree_handling700.reconcile then shadetree_handling700.reconcile(d) end
end
local function kitCount(b)
 for i,k in ipairs(kits) do b.stock[i]=math.min(b.stock[k[1]],math.floor(b.stock[k[2]]/8),math.floor(b.stock[k[3]]/8)) end
end

function M.valid(v)
 if type(v)~="table" or type(v.uid)~="string" or not v.uid:match("^p%d+$") then return false end
 for k in pairs(v) do if not fields[k] then return false end end
 if v.open510~=nil then
  if v.k~="head" or type(v.open510)~="table" or not int(v.sku,6,8) or not int(v.n,1,2) then return false end
  for k,on in pairs(v.open510) do
   if on~=true or type(k)~="string" or not k:match("^[vs][1-8]$") then return false end
   if k:sub(1,1)=="v" and not v.open510["s"..k:sub(2)] then return false end
  end
 end
 for _,f in ipairs({"refit","clean","seen"}) do if v[f]~=nil and type(v[f])~="boolean" then return false end end
 if v.angle~=nil and not (type(v.angle)=="number" and v.angle==v.angle and math.abs(v.angle)<=100) then return false end
 if titles[v.k] then return v.sku==nil and v.rod==nil and v.n==nil and v.order==nil and v.wear==nil and v.refit==nil end
 local n=number[v.k]
 if not n or not skus[v.k][v.sku] then return false end
 if (n==4)~=(v.rod~=nil) or v.rod~=nil and not rods[v.rod] then return false end
 if v.n~=nil and not (n==2 and int(v.n,1,2) or n==4 and int(v.n,1,8)) then return false end
 local o=v.order
 if o~=nil then
  if n>2 or type(o)~="table" or not int(o.i,1,2147483647) or type(o.u)~="table" then return false end
  for k in pairs(o) do if k~="i" and k~="u" then return false end end
  local u=o.u
  if u.sku~=v.sku or u.at~="rack" or u.slot~=nil or u.blueprint~=nil and type(u.blueprint)~="table" then return false end
 end
 if v.wear~=nil then
  if type(v.wear)~="table" then return false end
  local keys={}
  for _,u in ipairs(units(v)) do keys[u[3]]=true end
  for i,w in pairs(v.wear) do
   if not int(i,1,#v.wear) or type(w)~="table" or not keys[w.key] or type(w.v)~="table" then return false end
   keys[w.key]=nil
   if #w.v~=sizes[w.key:match("^%a+")] and not (w.key:match("^rod%d+$") and #w.v==2) then return false end
   for j,x in pairs(w.v) do if not int(j,1,#w.v) or type(x)~="number" or not (x>=0 and x<=100) then return false end end
   local H=shadetree_health
   if (w.how097~=nil or w.warp097~=nil) and not H then return false end
   if w.how097~=nil and not H.validHow097(w.how097,#w.v) then return false end
   if w.warp097~=nil and not (w.key:match("^head%d+$") and H.validWarp097(w.warp097)) then return false end
   if w.tags~=nil then
    if type(w.tags)~="table" then return false end
    for key,tag in pairs(w.tags) do
     if type(key)~="string" or not key:match("^p%d+$") or type(tag)~="string" or #tag>40 then return false end
    end
   end
  end
 end
 return true
end
-- Save check for business.valid. Absent on old saves.
function M.check(d)
 local s=type(d)=="table" and d.carry1000
 if s==nil then return true end
 if type(s)~="table" or not int(s.seq,0,2^52) or type(s.items)~="table" then return false end
 for k in pairs(s) do if k~="seq" and k~="items" then return false end end
 for uid,v in pairs(s.items) do
  if not M.valid(v) or v.uid~=uid or tonumber(uid:sub(2))>s.seq then return false end
 end
 return true
end

-- The same slot rules as top.lua transfer and health pop. A plain pick is
-- the front unit, a removed part is the rear unit.
local function bump(h) if type(h.rev)=="number" then h.rev=h.rev%2147483646+1 end end
local function pullOrder(t,sku,slot)
 if type(t.orders)~="table" then return end
 local exact,first
 for i,u in ipairs(t.orders) do
  if u.sku==sku and u.at=="rack" then
   if u.slot==slot then exact=i
   elseif not u.slot then first=first or i
   elseif u.slot>slot then u.slot=u.slot-1 end
  end
 end
 local i=exact or first
 if not i then return end
 local u=table.remove(t.orders,i)
 if #t.orders==0 then t.orders=nil end
 u.slot=nil
 return {i=i,u=u}
end
local function putOrder(t,sku,o,slot)
 for _,u in ipairs(t.orders or {}) do
  if u.sku==sku and u.at=="rack" and u.slot and u.slot>=slot then u.slot=u.slot+1 end
 end
 if not o then return end
 t.orders=t.orders or {}
 local u=o.u
 u.at,u.slot="rack",u.blueprint and slot or nil
 table.insert(t.orders,math.min(o.i,#t.orders+1),u)
end
local function pullWear(d,key,slot)
 local h=d.health
 local q=type(h)=="table" and type(h.shelf)=="table" and h.shelf[key]
 if type(q)~="table" then return end
 local out
 for i=#q,1,-1 do
  local r=q[i]
  if r.at==slot then out=table.remove(q,i) elseif r.at>slot then r.at=r.at-1 end
 end
 if #q==0 then h.shelf[key]=nil end
 bump(h)
 return out and {key=key,v=out.v,tags=out.tags,how097=out.how097,warp097=out.warp097}
end
local function putWear(d,key,w,slot)
 local h=d.health
 if type(h)~="table" or type(h.shelf)~="table" then return end
 local q=h.shelf[key]
 if not q and not w then return end
 q=q or {}
 local at=#q+1
 for i=#q,1,-1 do if q[i].at>=slot then q[i].at=q[i].at+1;at=i end end
 if w then table.insert(q,at,{at=slot,v=w.v,tags=w.tags,how097=w.how097,warp097=w.warp097}) end
 h.shelf[key]=q
 bump(h)
end
-- A grounded timing part or pan is only real while the engine still lacks it
-- and no tray or other grounded record already stands for it.
local function live(d,rec)
 if number[rec.k] then return true end
 local left=(rec.k=="pan" and d.bottom.pan or rec.k~="pan" and d.top[rec.k]) and 0 or 1
 local c=trays(d)
 for _,v in ipairs(c and c.items or {}) do if v.k==rec.k then left=left-1 end end
 local s=store(d)
 for uid,v in pairs(s and s.items or {}) do if uid~=rec.uid and v.k==rec.k then left=left-1 end end
 return left>0
end
function M.live(d,token)
 if not M.valid(token) or type(d)~="table" or not d.top or not d.bottom then return false end
 local s=store(d)
 local rec=s and s.items[token.uid]
 return rec~=nil and live(d,rec)
end

function M.stow(S)
 local d=S and S.data
 if type(d)~="table" or type(d.top)~="table" or type(d.bottom)~="table" then return nil,"No project" end
 local c=trays(d)
 local h,rec=S.carry
 if h then
  local k=kinds[h.kind]
  rec={uid="p0",k=k,sku=h.id,rod=h.kind==4 and (h.rod or d.bottom.wantRod) or nil,refit=h.refit and true or nil,
   clean=h.clean and true or nil,n=(h.kind==2 or h.kind==4) and h.n or nil,angle=h.angle}
  if rec.n~=nil and not int(rec.n,1,h.kind==2 and 2 or 8) then rec.n=nil end
  if rec.angle~=nil and not (type(rec.angle)=="number" and math.abs(rec.angle)<=100) then rec.angle=nil end
  if not k or not M.valid(rec) then return nil,"Unknown part in hand" end
  local list=units(rec)
  for _,u in ipairs(list) do
   local stock=(u[1] and d.top or d.bottom).stock
   if not int(stock[u[2]],1,2147483647) then return nil,name(rec).."   no longer on the shelf" end
  end
  local wear={}
  for _,u in ipairs(list) do
   local stock=(u[1] and d.top or d.bottom).stock
   local slot=rec.refit and stock[u[2]] or 1
   if u[1] then rec.order=pullOrder(d.top,u[2],slot) end
   wear[#wear+1]=pullWear(d,u[3],slot)
   stock[u[2]]=stock[u[2]]-1
  end
  if not list[1][1] then kitCount(d.bottom) end
  rec.wear=#wear>0 and wear or nil
  S.carry=nil
 else
  local v,i=held(c)
  if not v then return nil,"Nothing in hand" end
  rec={k=v.k,clean=v.clean and true or nil,seen=v.seen and true or nil}
  table.remove(c.items,i)
 end
 local s=store(d)
 if not s then s={seq=0,items={}};d.carry1000=s end
 s.seq=s.seq+1
 rec.uid="p"..s.seq
 s.items[rec.uid]=rec
 reconcile(d)
 return copy(rec)
end

-- New parts have the same carry token and blueprint as a part put down
-- during a rebuild. They never enter stock before the parcel is opened.
function M.ship090(d,label,records)
 if not (shadetree_delivery170 and shadetree_bay1000 and d.top and d.bottom) then return false,"Open the garage first" end
 if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
 local s=store(d) or {seq=0,items={}}
 local parts={}
 records=copy(records)
 for i,v in ipairs(records) do
  if type(v)~="table" then return false,"Check the part number" end
  v.uid="p"..(s.seq+i)
  if not M.valid(v) then return false,"Check the part number" end
  local o=shadetree_bay1000.item120(M.model(v),#records==1 and label or name(v))
  o.cargo=copy(v)
  if v.k=="piston" then o.h=.2104 end
  parts[i]={item=o,label=o.label,model=o.model}
 end
 if not parts[1] then return false,"No parts selected" end
 local order=shadetree_delivery170.ship(d,parts[1].item)
 if not order then return false,"Delivery is unavailable" end
 order.title,order.pieces=label,parts
 for _,v in ipairs(records) do s.items[v.uid]=v end
 s.seq=s.seq+#records;d.carry1000=s
 return true,shadetree_delivery170.title(order).."   /   Check Deliveries for pickup or arrival"
end
function M.take(S,token)
 local d=S and S.data
 if not M.valid(token) then return false,"Unknown part" end
 if type(d)~="table" or type(d.top)~="table" or type(d.bottom)~="table" then return false,"No project" end
 local s=store(d)
 local rec=s and s.items[token.uid]
 if not rec or rec.k~=token.k or rec.sku~=token.sku or rec.rod~=token.rod then return false,"Not a part of this project" end
 if rec.open510 and next(rec.open510) then return false,"Refit loose valves and springs before lifting this head" end
 local c=trays(d)
 if S.carry or S.hand or held(c) then return false,"Hands full   /   set the part down first" end
 local n=number[rec.k]
 if n then
  local list=units(rec)
  for _,u in ipairs(list) do
   local stock=(u[1] and d.top or d.bottom).stock
   if not int(stock[u[2]],0,u[1] and 2147483646 or 99999) then return false,"Shelf full" end
  end
  local wear={}
  for _,w in ipairs(rec.wear or {}) do wear[w.key]=w end
  for _,u in ipairs(list) do
   local stock=(u[1] and d.top or d.bottom).stock
   stock[u[2]]=stock[u[2]]+1
   local slot=rec.refit and stock[u[2]] or 1
   if u[1] then putOrder(d.top,u[2],rec.order,slot) end
   putWear(d,u[3],wear[u[3]],slot)
  end
  if n>2 then kitCount(d.bottom) end
  S.carry={kind=n,id=rec.sku,refit=rec.refit,rod=rec.rod,clean=rec.clean,n=rec.n,angle=rec.angle}
  if shadetree_surface280 then shadetree_surface280.shelf(d,S.carry,rec.clean) end
  if d.business and d.business.careerSlot==10 then S.carry.bench130=rec.n end
  if n<3 then d.top.selected=rec.sku
  elseif shadetree_bottom then
   if rec.rod then shadetree_bottom.select(d,rec.rod) end
   shadetree_bottom.select(d,rec.sku)
  end
  local stage=d.service and d.service.stage
  if stage=="stand" or (stage=="vehicle" and n==2 and shadetree_maintenance) then
   S.surgery,S.shortblock=n<3,n>=3
   S.service,S.ignition,S.timingLight=false,false,false
  end
 else
  if not c or not c.on then return false,"Turn on parts bench trays first" end
  if not live(d,rec) then
   s.items[rec.uid]=nil
   return false,name(rec).."   already back on the engine or a tray"
  end
  c.items[#c.items+1]={k=rec.k,slot=0,clean=rec.clean,seen=rec.seen}
 end
 s.items[rec.uid]=nil
 reconcile(d)
 return true,name(rec).."   in hand"
end

-- Mesh without the stg_ prefix. Pistons also return their rod mesh.
function M.model(v)
 if not M.valid(v) then return nil end
 if v.k=="cam" then return v.sku>1 and "camshaft"..v.sku or "camshaft" end
 if v.k=="head" then return "head"..((v.sku-6)%3+1) end
 if v.k=="crank" then return "crankshaft" end
 if v.k=="piston" then return "piston","conrod" end
 if v.k=="pan" then return "sump" end
 return v.k
end
function M.label(v)
 if not M.valid(v) then return nil end
 return name(v)
end
return M
