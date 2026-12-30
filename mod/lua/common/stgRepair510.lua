-- Service replacements live in the same bay and parcel system as the other
-- loose parts. The empty seat is an engine property. The tag belongs to the part.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local R={}
local function kit()
 return extensions and require("stgKit510") or dofile("mod/lua/common/stgKit510.lua")
end
local spec={
 [24]={"kit","beam","conrod",8,0,"Factory connecting rod (5.700)"},
 [25]={"kit","beam","conrod600",8,0,"Long H-beam connecting rod (6.000)"},
 [13]={"shortblock","frontSeal","crankSeal",1,133,"Front crank seal"},
 [14]={"shortblock","rearSeal","crankSeal",1,134,"Rear main seal"},
 [15]={"shortblock","panSeal","sumpSeal",1,135,"Oil pan gasket"},
 [16]={"surgery","seal","timingSeal",1,136,"Timing cover gasket"},
 [17]={"surgery","pump","waterPump",1,137,"Water pump assembly"},
 [18]={"maintenance","upperRubber","m4upperHoseFree150",1,138,"Upper radiator hose"},
 [19]={"maintenance","lowerRubber","m4lowerHoseFree150",1,139,"Lower radiator hose"},
 [20]={"bench","cover","cool550CoverSeal",2,140,"Valve cover gasket"},
 [21]={"bench","intake","seal",1,141,"Intake gasket"},
 [22]={"bench","radiator","cool550Core",1,142,"Radiator repair core"},
 [23]={"bench","thermostat","cool550Wax",1,143,"Thermostat insert"},
 [1]={"kit","ring","ringPack",8,0,"Ring pack"},
 [5]={"surgery","spring","spring",16,48,"Valve spring"},
 [6]={"spark","plug","plug",8,56,"Spark plug"},
 [8]={"surgery","chain","chain",1,73,"Timing chain"},
 [9]={"kit","mains","mainsSet",1,74,"Main bearing set"},
 [10]={"shortblock","pump","oilPump",1,76,"Oil pump"},
 [2]={"shortblock","rodCap","rodCap",8,24,"Rod cap and bearing"},
 [3]={"surgery","valve","valve",16,32,"Intake valve"},
 [4]={"surgery","valve","valve",16,40,"Exhaust valve"},
 [7]={"service","lifter","lifter",16,64,"Hydraulic lifter"},
 [11]={"surgery","gasket","headSeal",2,77,"Head gasket"},
 [12]={"service","rod","pushLoose530",16,79,"Pushrod"},
}
local function slot(sku,i)
 local s=spec[sku]
 if not s or type(i)~="number" or i<1 or i>s[4] or i%1~=0 then return end
 if sku==12 then return 79+i end
 if sku==3 and i%2==0 or sku==4 and i%2==1 then return end
 return s[5]+(s[4]==16 and math.ceil(i/2) or i)
end
local function match(kind,id)
 local name,n=id:match("^(%a+)(%d+)$")
 if id=="chain" or id=="pump" or id=="frontSeal" or id=="rearSeal" or id=="panSeal" or id=="seal" or id=="upperRubber" or id=="lowerRubber" then name,n=id,1 end
 local i=tonumber(n)
 for sku,s in pairs(spec) do
  if kind==s[1] and s[2]==name and slot(sku,i) then return sku,i,slot(sku,i) end
 end
end
local function physical(d)
 return d.bay1000 and shadetree_bay1000 and shadetree_delivery170 and shadetree_minors1000
end
function R.enabled(d,sku) return spec[sku] and physical(d)~=nil end
local function state(d)
 d.parts=d.parts or {next=1,stock={},used={},selected={},tags={}}
 local p=d.parts
 p.empty510=p.empty510 or {}
 p.lift510=p.lift510 or {}
 return p
end
local function wear(v) return type(v)=="number" and v>=0 and v<=100 end
local function tag(v) return type(v)=="string" and #v>0 and #v<=40 end
function R.validState(p)
 if p.empty510~=nil and type(p.empty510)~="table" or p.lift510~=nil and type(p.lift510)~="table" then return false end
 if p.tray142~=nil then
  if type(p.tray142)~="table" then return false end
  local seen={}
  for id,r in pairs(p.tray142) do
   if type(id)~="string" or type(r)~="table" then return false end
   local sku,i,n=match("service",id)
   if not sku or id~=spec[sku][2]..i or r.sku~=sku or r.index~=i or r.slot~=n
      or not tag(r.tag) or seen[r.tag] or not wear(r.w) or r.used or r.refund090 then return false end
   seen[r.tag]=true
  end
 end
 if p.arms142~=nil then
  if type(p.arms142)~="table" or #p.arms142~=16 then return false end
  local seen={}
  for i=1,16 do if not p.arms142[i] then return false end end
  for i,v in pairs(p.arms142) do
   if not slot(7,i) or not slot(7,v) or seen[v] then return false end
   seen[v]=true
  end
 end
 for id,v in pairs(p.empty510 or {}) do
  if type(id)~="string" or v~=true then return false end
  local kind=id:match("^(%a+):")
  if not kind or not match(kind,id:sub(#kind+2)) then return false end
 end
 for id,r in pairs(p.lift510 or {}) do
  local i=type(id)=="string" and tonumber(id:match("^[ls](%d+)$"))
  if not slot(7,i) or type(r)~="table" or not tag(r.tag) or not wear(r.w) or not wear(r.base) then return false end
 end
 return true
end
function R.validItem(o,seen)
 local r=o.repair510
 if r==nil then return true end
 if type(r)~="table" or r.used~=nil and r.used~=true or not spec[r.sku] or not tag(r.tag) or not wear(r.w) or o.minor or o.sku120 or o.cargo or o.box170 or o.source or o.key then return false end
 if o.model~=spec[r.sku][3] or r.index~=nil and (not r.slot or slot(r.sku,r.index)~=r.slot) or r.index==nil and r.slot~=nil then return false end
 if r.how097~=nil and (not ({[2]=true,[9]=true,[11]=true})[r.sku] or not wear(r.how097) or r.how097>r.w) then return false end
 if r.oil512~=nil and (r.sku~=6 or type(r.oil512)~="boolean") then return false end
 if r.refund090 and (type(r.refund090)~="number" or r.refund090%1~=0 or r.refund090<1 or r.refund090>1000 or r.index or r.used) then return false end
 if seen then
  if seen[r.tag] then return false end
  seen[r.tag]=true
 end
 return true
end
local function pairKey(sku,i) return (sku==7 and "l" or "s")..i end
local function paired(sku) return sku==7 or sku==5 end
local function pairWear(d,sku,i)
 local base=d.health and d.health.damage[slot(sku,i)] or 0
 local old=d.parts and d.parts.lift510 and d.parts.lift510[pairKey(sku,i)]
 return old and math.min(100,old.w+math.max(0,base-old.base)) or base
end
function R.lifterWear(d,i) return pairWear(d,7,i) end
function R.springWear(d,i) return pairWear(d,5,i) end
-- The original 79 health entries travel over the vehicle wire. Keep the
-- pushrod history on the engine, with one independent tag per valve.
local function pushRecord(d,i)
 local rods=d.service and d.service.push530
 return rods and rods["r"..i]
end
function R.pushWear(d,i)
 local u=pushRecord(d,i)
 return u and u.w or 0
end
function R.setPush(d,i,w,id)
 if not slot(12,i) or not d.service or not wear(w) or id and not tag(id) then return false end
 local u=pushRecord(d,i)
 local rods=d.service.push530 or {}
 rods["r"..i]={w=w,tag=id or u and u.tag or string.format("%d-R%02d",d.serial or 0,i)}
 d.service.push530=rods
 return true
end
local function history(d,sku,i,n)
 local p=state(d)
 local s=spec[sku]
 if sku>=13 and sku<=20 then
  local cool=shadetree_systems and shadetree_systems.cool550
  return {sku=sku,slot=n,index=i,w=cool and cool.wear(d,sku==20 and "cover"..i or s[2]) or 0,tag=p.tags["p"..n] or string.format("%d-O%02d",d.serial or 0,n)}
 end
 if sku==12 then
  local rod=pushRecord(d,i)
  return {sku=sku,slot=n,index=i,w=rod and rod.w or 0,tag=rod and rod.tag or string.format("%d-R%02d",d.serial or 0,i)}
 end
 local prior=paired(sku) and p.lift510[pairKey(sku,i)]
 local label=prior and prior.tag or p.tags["p"..n] or string.format("%d-O%02d",d.serial or 0,n)
 if paired(sku) and not prior then label=label..(i%2==1 and "A" or "B") end
 local w=paired(sku) and pairWear(d,sku,i) or d.health and d.health.damage[n] or 0
 local how=(sku==2 or sku==9 or sku==11) and d.health and d.health.how097
 how=how and how["s"..n]
 return {sku=sku,slot=n,index=i,tag=label,w=w,how097=how and w>0 and math.min(how,w) or nil}
end
-- Stock laid out for a first build has never been in a cylinder, so its label
-- names none. A part taken off an engine says where it came from.
function R.detach(d,o,kind,id,new117)
 local sku,i,n=match(kind,id)
 if not sku or not physical(d) then return end
 -- A first-build pocket can still contain its original part while a
 -- different part runs on that valve. Only tray pickup consumes the pocket.
 local tray=new117 and kind=="service" and d.parts and d.parts.tray142
 local saved=tray and tray[id]
 o.repair510=saved or history(d,sku,i,n)
 if sku==12 then
  -- Earlier loose rods stood on end and were only 112 mm long.
  o.model="pushLoose530"
  o.w,o.l,o.h=.049,.225,.016
 end
 if sku==6 then o.repair510.oil512=select(4,shadetree_health.plug512(d,i)) end
 if saved then tray[id]=nil else state(d).empty510[kind..":"..id]=true end
 local cyl=spec[sku][4]==16 and math.ceil(i/2) or spec[sku][4]==8 and i
 o.label=spec[sku][6]..(cyl and (new117 and "" or "  /  From cyl "..cyl) or spec[sku][4]>1 and " "..i or "")
 o.minor=nil
 return true
end
function R.missing(d,kind,id)
 return d.parts and d.parts.empty510 and d.parts.empty510[kind..":"..id]
end
-- Rockers have no individual wear SKU. The minor id follows a vacant seat
-- for save compatibility, while the permutation follows the arm itself.
-- Swapping two assignments leaves a tray arm or a loose takeoff in place.
function R.swapArms142(d,from,to)
 local p=state(d)
 if not p.arms142 then
  p.arms142={}
  for i=1,16 do p.arms142[i]=i end
 end
 local a=p.arms142
 a[from],a[to]=a[to],a[from]
end
-- Early builds could put a starter plug into a previously vacated hole
-- without clearing its empty flag or transferring its stamp. The loose
-- takeoff and the seated plug then pointed at the very same original.
-- Keep the live seat and its accumulated wear. A different stamp, a paid
-- spare or an actually vacant seat is never evidence of a duplicate.
local function reconcileSeats(d)
 local p=d.parts
 if not (p and p.empty510) then return end
 for key in pairs(p.empty510) do
  local kind,id=key:match("^(%a+):(.+)$")
  local sku,i,n=match(kind,id)
  local seat=shadetree_minors1000.part(d,kind,id)
  if sku and seat and seat.on then
   local stamp=history(d,sku,i,n).tag
   for uid,o in pairs(d.bay1000.items) do
    local r=o.repair510
    if r and r.sku==sku and r.tag==stamp and r.index and not r.used and not r.refund090 then
     d.bay1000.items[uid]=nil
    end
   end
   p.empty510[key]=nil
  end
 end
end
function R.migrate(d,project)
 if not physical(d) then return end
 reconcileSeats(d)
 for key,o in pairs(d.bay1000.items) do
  local new=tostring(key):find("^crate_")~=nil
  local m=o.minor
  if m then R.detach(d,o,m.kind,m.id,new) end
  local r=o.repair510
  if r and type(o.label)=="string" then o.label=o.label:gsub("  /  Cyl (%d+)$",new and "" or "  /  From cyl %1") end
  if r and r.sku==6 and r.index and r.oil512==nil then
   r.oil512=select(4,shadetree_health.loosePlug512(d,o))
  end
 end
 -- Paid stock from older careers becomes normal parcels, once per unit.
 local function convert(p)
  if not p then return end
  for i=1,#spec do
   local k="s"..i
   while (p.stock[k] or 0)>0 do
    if not R.order(d,i) then return end
    p.stock[k]=p.stock[k]-1
   end
  end
  for j=#p.used,1,-1 do
   local part=p.used[j]
   if not R.order(d,part.sku,part) then return end
   table.remove(p.used,j)
   p.selected["s"..part.sku]=nil
  end
 end
 convert(d.parts)
 if not project then convert(d.bins) end
end
function R.catalog151() return spec end
function R.order(d,sku,used,pack)
 local s,p=spec[sku],state(d)
 if sku==22 and not used then return false,"Radiators are sold complete" end
 local n=sku==6 and not used and pack==8 and 8 or paired(sku) and 2 or 1
 if p.next+n>=2147483647 or d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
 local box
 for i=1,n do
  local label=s[6]
  local o=shadetree_bay1000.item120(s[3],label)
  local stamp=used and used.tag or string.format("%d-N%04d",d.serial or 0,p.next)
  -- The same donor can return next week while the first part is still loose.
  if used and stamp:match("^%u+ %w+$") then stamp=stamp.."-"..p.next end
  if used and n==2 then stamp=stamp..(i==1 and "A" or "B") end
  o.repair510={sku=sku,tag=stamp:sub(-40),used=used and true or nil,w=used and used.w or 0}
  if sku==6 and used then o.repair510.oil512=used.oil512 end
  p.next=p.next+1
  if not box then
   box=shadetree_delivery170.ship(d,o)
   box.title=n==2 and (label.."s (2)") or label
  else box.pieces[#box.pieces+1]={item=o,label=o.label,model=o.model} end
 end
 return true,box.title.."   /   "..shadetree_delivery170.minutes.." game min   /   Pallet between garage doors"
end

-- Only offer visible empty seats of the matching type. In particular never
-- let an intake valve seat in an exhaust port, or a refit consume a spare.
function R.target(S,o,eye,f)
 local sku=o.repair510.sku
 local s=spec[sku]
 if s[1]=="bench" then return shadetree_systems.cool550.target(S,o,eye,f) end
 if s[1]=="kit" then return kit().target(S,o,eye,f) end
 if sku>=3 and sku<=5 then
  local k=kit()
  local hit=k.headTarget and k.headTarget(S,o,eye,f)
  if hit then return hit end
 end
 local targets=({maintenance=S.maintenanceTargets,spark=S.sparkTargets,service=S.serviceTargets,surgery=S.surgeryTargets,shortblock=S.bottomTargets})[s[1]]
 local best,score=nil,.15
 for i=1,s[4] do
  local id=s[4]==1 and s[2] or s[2]..i
  local point=targets and targets[id]
  if point and slot(sku,i) and (sku~=6 or S.data.top.head[i<=4 and 1 or 2]~=0) then
   local part=shadetree_minors1000.part(S.data,s[1],id)
   if part and not part.on and aim130.mountClear(S,s[1],id,eye,f,point) then
    local v=point-eye
    local depth=v:dot(f)
    local error=(v-f*depth):length()
    local box=s[1]=="surgery" and S.bankSeats130 and S.bankSeats130[id]
    if id=="panSeal" and S.sumpSeat130 then
     local a=S.sumpSeat130
     box={origin=a.origin+a[3]*.0705,a[1],a[2],a[3],half={.19,.33,.002}}
    end
    if box then
     local t=aim130.ray(box,eye,f,.048)
     if t and (not best or t<score) then best,score={kind=s[1],id=id,pos=point,box130=box},t end
    elseif depth>.02 and depth<2.25 and error<score then
     best,score={kind=s[1],id=id,pos=point},error
    end
   end
  end
 end
 return best
end
-- Use the original engine stamp, not the current project. A paid spare
-- ordered while working on a customer also starts with that serial.
function R.ticket090(d,serial)
 local c=d and d.business and d.business.career500
 for _,j in ipairs(c and c.jobs or {}) do
  if j.serial==serial then return serial end
 end
end
function R.owner090(d,o)
 if not o then return end
 if o.cb065 then
  -- Carb internals use their existing ticket field. Reserve the upper
  -- namespace for engine contracts, independent of service bay numbers.
  local n=o.cb065.owner090
  if n and n>2147483648 then return n-2147483648 end
  return
 end
 local tag=o.repair510 and o.repair510.tag or o.part090 and o.part090.kind=="oilCan" and o.part090.tag
 if type(tag)~="string" then return end
 local serial=tag:match("^(%d+)%-[OR]%d+[AB]?$") or tag:match("^Rod%-(%d+)%-") or tag:match("^(%d+)%-Filter$")
 if serial then return R.ticket090(d,tonumber(serial)) end
end
function R.fit(S,o,h,eye,f)
 local d,r=S.data,o.repair510
 local owner=R.owner090(d,o)
 if owner and owner~=d.serial then return false,"Return this part to customer engine #"..owner end
 if h.kind=="bench" then return shadetree_systems.cool550.fit(S,o,h,eye,f) end
 if h.kind=="kit" then return kit().fit(S,o,h) end
 local sku,i,n=match(h.kind,h.id)
 if not r or sku~=r.sku or d.bay1000.items[S.grip10]~=o or shadetree_minors1000.part(d,h.kind,h.id).on then return false,"Choose an empty matching seat" end
 local p=state(d)
 local mate=paired(sku) and (i%2==1 and i+1 or i-1)
 local other=mate and history(d,sku,mate,n)
 -- The unissued starter stock used to be derived from vacant seats. Save
 -- it *before* a different tag/condition overwrites this seat. An explicit
 -- empty claim covers picked, removed, scrapped and missing donor parts.
 local pocket
 if (sku==7 or sku==12) and not R.missing(d,h.kind,h.id) and not (p.tray142 and p.tray142[h.id]) then
  pocket=history(d,sku,i,n)
  if pocket.tag==r.tag then pocket=nil end
 end
 local ok,msg=shadetree_direct1000.act(S,h,eye,f,0)
 if not ok then return ok,msg end
 if not shadetree_minors1000.part(d,h.kind,h.id).on then return false,"Seat is still empty" end
 if pocket then
  p.tray142=p.tray142 or {}
  p.tray142[h.id]=pocket
 end
 -- A new plug can replace a starter plug that is still in its organizer.
 for _,v in pairs(d.bay1000.items) do
  if v.minor and v.minor.kind==h.kind and v.minor.id==h.id then R.detach(d,v,h.kind,h.id) end
 end
 local health=d.health or shadetree_health.new(d)
 if sku>=13 and sku<=19 then
  p.tags["p"..n]=r.tag
  shadetree_systems.cool550.seed(d,spec[sku][2],r.w)
 elseif sku==12 then
  R.setPush(d,i,r.w,r.tag)
 elseif mate then
  -- Older saves store one wear number for both lifters. Keep the two
  -- individual records from now on and expose the worse one to the engine.
  local w=math.max(other.w,r.w)
  p.lift510[pairKey(sku,i)]={tag=r.tag,w=r.w,base=w}
  p.lift510[pairKey(sku,mate)]={tag=other.tag,w=other.w,base=w}
  health.damage[n]=w
 else
  p.tags["p"..n]=r.tag
  health.damage[n]=r.w
  if n and (r.how097 or health.how097) then health.how097=health.how097 or {};health.how097["s"..n]=r.how097 end
 end
 p.empty510[h.kind..":"..h.id]=nil
 health.rev=health.rev%2147483646+1
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true;S.visualChange=true
 if sku==18 or sku==19 then return true,"Hose seated   /   Tighten the loose clamp" end
 return true,spec[sku][6].."   /   Fitted "..i
end

-- Move the workshop's physical spares between the active bay and the
-- projected stand. Keep other engines' assembly items and orders private.
local function copy(t)
 if type(t)~="table" then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
function R.head(o)
 local c=o and o.cargo
 return c and c.k=="head" and c.n and c.sku<=8
end
function R.headAction(S,o,eye,f,click)
 if not R.head(o) then return end
 local k=kit()
 local h=k.pullTarget and k.pullTarget(S,eye,f)
 if not h then return end
 if click then return k.pull(S,h) end
 return h.label
end
local function part(o)
 -- The floor and parcels are shared across stand views. Keep ticket
 -- ownership intact so the stand cannot consume a Bay 2 original.
 if not o then return end
 if o.model=="partsTray140" then return {tag="partsTray140"} end
 local t=o.trim090
 if t and t.owner then return {tag="trim090:"..t.owner..":"..t.kind..":"..t.corner} end
 return o.repair510 or o.cb065 or o.part090 and not o.sku120 and not o.source and o.part090
end
R.shared140=part
local function repairOrder(o)
 local p=o.pieces[1]
 return p and part(p.item)
end
local function any(src)
 for _,o in pairs(src.bay1000 and src.bay1000.items or {}) do if part(o) then return true end end
 for _,o in ipairs(src.delivery170 and src.delivery170.orders or {}) do if repairOrder(o) then return true end end
end
-- Keep orders created on the primary car while a stand view is open.
local snapshots=setmetatable({},{__mode="k"})
-- Preserve the exact ownership boundary across a failed checkout. Rebuilding
-- this set from the floor would forget parts already consumed during the job.
function R.restoreSnapshot140(project)
 local prior=snapshots[project]
 return function() snapshots[project]=prior end
end
function R.snapshot(project)
 local tags={}
 for _,v in pairs(project.bay1000 and project.bay1000.items or {}) do
  if part(v) then tags[part(v).tag]=true end
 end
 for _,o in ipairs(project.delivery170 and project.delivery170.orders or {}) do
  for _,piece in ipairs(o.pieces) do
   local r=part(piece.item)
   if r then tags[r.tag]=true end
  end
 end
 snapshots[project]=tags
end
function R.transfer(src,dst,retain,owned)
 if not any(src) then return end
 local bay=shadetree_bay1000
 local b=dst and bay.bag120(dst)
 local function move(o,id)
  if not retain and id then src.bay1000.items[id]=nil end
  if not dst then return end
  if retain then o=copy(o) end
  if not id or b.items[id] then id=bay.key170(b) end
  b.next=math.max(b.next,(tonumber(id:match("^p(%d+)$")) or 0)+1)
  b.items[id]=o
  return id,o
 end
 for id,o in pairs(src.bay1000 and src.bay1000.items or {}) do
  if part(o) and (not owned or owned[part(o).tag]) then move(o,id) end
 end
 local orders=src.delivery170 and src.delivery170.orders or {}
 for i=#orders,1,-1 do
  local o=orders[i]
  local r=repairOrder(o)
  if r and (not owned or owned[r.tag]) then
   if retain then o=copy(o) else table.remove(orders,i) end
   local id,box
   if o.box then id,box=move(src.bay1000.items[o.box],o.box) end
   if dst then
    dst.delivery170=dst.delivery170 or {seq=0,orders={}}
    local queue=dst.delivery170
    if shadetree_delivery170.order(dst,o.id) then o.id=queue.seq+1 end
    queue.seq=math.max(queue.seq,o.id)
    queue.orders[#queue.orders+1]=o
    if box then o.box=id;box.box170=o.id;box.label=shadetree_delivery170.title(o) end
   end
  end
 end
end
function R.commit(c,entry,project)
 if not (any(c) or any(entry)) then return end
 c.bay1000=copy(c.bay1000)
 c.delivery170=copy(c.delivery170)
 R.transfer(c,nil,false,snapshots[project])
 R.transfer(entry,c)
end
-- Keep a deliberate disposal action separate from ordinary placement.
-- Two clicks while inspecting at the delivery pallet return a used core.
function R.atPallet(S,o,eye,f)
 if R.owner090(S.data,o) or o and o.cb065 and o.cb065.owner090 then return end
 if not (o and (o.cb065 or o.part090 and o.part090.kind=="oilCan" and o.part090.sample or o.repair510 and (o.repair510.index or o.repair510.used)) and shadetree_delivery170) then return end
 local a=shadetree_delivery170.origin
 local r=S.centre+S.rot*vec3(a.x,a.y,a.z+.15)-eye
 local depth=r:dot(f)
 return depth>0 and depth<2.4 and (r-f*depth):length()<.63
end
function R.recycle(S,o)
 if R.owner090(S.data,o) or o.cb065 and o.cb065.owner090 then return false,"Return the part to its customer" end
 if S.core510~=o then S.core510=o;return true,"Click again to scrap "..o.label.."   /   Release inspect to keep" end
 S.data.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.core510=nil;S.dirtyBench1000=true
 return true,"Scrapped "..o.label
end
return R

