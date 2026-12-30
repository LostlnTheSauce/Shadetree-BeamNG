-- What shape a part is in, and which mesh shows it.
-- Wear stays in the stores that already own it. This adds one number per
-- unit, how hard it was hit, kept where the unit lives (engine, accessory
-- drive, electrics, chassis) so taking it off and refitting changes nothing.
--   level 1 new, 2 worn, 3 nearly gone or dented but working, 4 broken
local C={}
local ok,list=pcall(function() return extensions and require("stgCondList180") or dofile("mod/lua/common/stgCondList180.lua") end)
C.list=ok and type(list)=="table" and list or {}
-- Some castings only have a broken shape. A dirty or worn one is still whole.
function C.whole(base)
 local row=C.list[base]
 return row and row[4] and not row[2] and not row[3] or false
end
local floor,max,min=math.floor,math.max,math.min
-- A hit of SPLIT or more breaks the part. Anything less leaves a dent.
C.SPLIT=65
local function num(n) return type(n)=="number" and n>0 and n<=100 end
function C.level(w)
 if type(w)~="number" then return 1 end
 return w>=100 and 4 or w>=75 and 3 or w>=40 and 2 or 1
end
function C.worn(base,w)
 local n=C.level(w)
 return n==4 and C.whole(base) and 3 or n
end
function C.dent(n)
 if not num(n) then return 1 end
 return n>=C.SPLIT and 4 or n>=30 and 3 or 2
end
-- Dents on a pan or mount from the yard, from how rough the car it came off is.
function C.yard(w) return w and (w>75 and 70 or w>=55 and 40 or w>=25 and 15) or nil end
function C.mesh(base,level)
 local row=base and level and C.list[base]
 if row then
  for n=min(4,level),1,-1 do if row[n] then return row[n] end end
 end
 return base
end
-- Every variant of a mesh, so callers can preload or clear them.
function C.variants(base)
 local out={}
 for n=1,4 do local m=C.list[base] and C.list[base][n];if m then out[#out+1]=m end end
 return out
end

-- The worse shape of a worn part when there is one, else the mesh the wear
-- code already picked.
function C.pick(base,w,other)
 local m=C.mesh(base,C.worn(base,w))
 if m~=base then return m end
 return other or base
end
local known={}
for base,row in pairs(C.list) do for _,m in pairs(row) do
 -- A shape shared by two parts keeps the name it was made under.
 if not known[m] or m:sub(1,#base+2)==base.."_c" then known[m]=base end
end end
function C.known(mesh) return known[mesh] end

-- Units that can be hit. Key, store, and the loose unit that carries it.
local skus={auxAlternator="alt1",auxFan="fan1",auxClutch="fan2",m4battery1="battery1",m4battery2="battery2",
 m4radiator1="radiator1",m4radiator2="radiator2",m4radiator4="radiator4",mountL180="mountL",mountR180="mountR",pan="pan"}
C.skus=skus
local home={alt1="aux",fan1="aux",fan2="aux",battery1="systems",battery2="systems",
 radiator1="cool",radiator2="cool",radiator4="cool",mountL="car",mountR="car",pan="pan"}
C.keys=home
local function bag(d,key,make)
 local h=home[key]
 if h=="aux" then
  if not d.aux and make and shadetree_accessories then d.aux=shadetree_accessories.new() end
  local a=d.aux
  if a and make and not a.hurt180 then a.hurt180={} end
  return a and a.hurt180,a,"hurt180"
 elseif h=="systems" or h=="cool" then
  if not d.systems and make and shadetree_systems then d.systems=shadetree_systems.new() end
  local s,field=d.systems,h=="cool" and "bentCore170" or "hurt180"
  if s and make and not s[field] then s[field]={} end
  return s and s[field],s,field
 elseif h=="car" then
  local a=d.vehicle600
  if not a and make then a={};d.vehicle600=a end
  if a and make and not a.mount180 then a.mount180={} end
  return a and a.mount180,a,"mount180"
 end
end
function C.hurt(d,key)
 if type(d)~="table" then return end
 if key=="pan" then return d.bottom and d.bottom.pan180 end
 local t=bag(d,key)
 local n=t and t[key]
 return n==true and C.SPLIT or n
end
local function touch(d,key)
 local s=d.systems
 if s and home[key]~="pan" and home[key]~="car" then s.revision=(s.revision or 1)%1000000000+1 end
end
function C.set(d,key,n)
 if not home[key] then return false end
 n=type(n)=="number" and max(1,min(100,floor(n+.5))) or nil
 if C.hurt(d,key)==n then return false end
 if key=="pan" then
  if not d.bottom then return false end
  d.bottom.pan180=n
  return true
 end
 local t,owner,field=bag(d,key,n~=nil)
 if not t then return false end
 t[key]=n
 if not next(t) then owner[field]=nil end
 touch(d,key)
 return true
end
-- A second knock never makes a part better.
function C.hit(d,key,n)
 if not num(n) or n<=(C.hurt(d,key) or 0) then return false end
 return C.set(d,key,n)
end

-- Which unit sits in the car right now.
local slot={cooling="radiator",battery="battery",fan="fan",alt="alt"}
function C.seat(d,what)
 if what=="pan" then return d.bottom and d.bottom.pan and "pan" or nil end
 if what=="mountL" or what=="mountR" then
  local a=d.vehicle600
  return not (a and a.mountOff180 and a.mountOff180[what]) and what or nil
 end
 local k=slot[what]
 if not k then return end
 local f
 if k=="alt" or k=="fan" then f=d.aux and d.aux.fitted or {alt=1,fan=1}
 else f=d.systems and d.systems.fitted or {radiator=1,battery=1} end
 local n=f[k] or 0
 return n>0 and home[k..n] and k..n or nil
end
-- Hide-and-show helper for props that keep one object per mesh.
function C.each(base,fn)
 fn(base)
 for _,m in ipairs(C.variants(base)) do fn(m) end
end
local function radiator(d,key)
 local s=d.systems
 return s and s.cool550 and s.cool550[key] or 0
end
-- Level of one unit, fitted or loose.
function C.unit(d,key)
 local n=C.dent(C.hurt(d,key))
 if home[key]=="cool" then
  local w=radiator(d,key)
  n=max(n,w>=86 and 4 or C.level(w))
 end
 return n
end
-- A fitted accessory, with the wear its own record brought along.
function C.fitted(d,sku)
 local m=d.bay1000 and d.bay1000.mounted090 and d.bay1000.mounted090[sku]
 local n=m and not sku:match("^m4radiator") and C.level(m.wear) or 1
 return skus[sku] and max(n,C.unit(d,skus[sku])) or n
end
-- Level of whatever is fitted at that place.
function C.part(d,what)
 local key=C.seat(d,what)
 return key and C.unit(d,key) or 1
end
function C.broken(d,what)
 local key=C.seat(d,what)
 return key~=nil and (C.hurt(d,key) or 0)>=C.SPLIT
end
-- 0 at a dent, a slow weep at a fresh split, a gush at a crushed one.
function C.flow(n)
 if type(n)~="number" or n<C.SPLIT then return end
 return min(1,max(0,(n-60)/40))
end
-- A fitted running gear part. The wear record already follows the piece.
function C.gear(d,where)
 local r=d.vehicle600 and d.vehicle600.running
 local n=r and r.parts and r.parts[where] or 0
 return n>0 and C.level(r.wear and r.wear[where..":"..n]) or 1
end
-- Wear of a fitted part whose record is kept under another name. Same number
-- the gauges and the shop use, so the shape and the fault always agree.
local cool={m4upperHose="upperHose",m4upperHoseFree150="upperHose",m4lowerHose="lowerHose",m4lowerHoseFree150="lowerHose",
 waterPump="pump",m4thermostat1="thermostat",m4thermostat2="thermostat",timingSeal="seal",sumpSeal="panSeal"}
local belts={belt="belt",auxBelt="auxBelt",auxSportBelt="auxBelt"}
local grime
local function tin(mesh) return mesh:match("^cover[SPC]") or mesh:match("^clubCover") end
function C.tracks(mesh) return C.list[mesh] and (cool[mesh] or belts[mesh] or tin(mesh)) and true or false end
function C.live(d,k,mesh)
 if not C.tracks(mesh) then return 1 end
 if cool[mesh] then
  local s=shadetree_systems and shadetree_systems.cool550
  return s and C.level(s.wear(d,cool[mesh],tonumber(mesh:match("^m4thermostat(%d)$")))) or 1
 elseif belts[mesh] then
  local m=d.bay1000 and d.bay1000.mounted090 and d.bay1000.mounted090[belts[mesh]]
  return m and C.level(m.wear) or 1
 end
 -- A neglected engine has oily, chipped covers.
 grime=grime or (extensions and require("stgCondition080") or dofile("mod/lua/common/stgCondition080.lua"))
 return grime.tin(d,tonumber(k:match("cover(%d)$"))) and 2 or 1
end
-- One number that changes when any of those does.
local watch={"m4upperHose","m4lowerHose","waterPump","m4thermostat1","timingSeal","sumpSeal","belt","auxBelt"}
function C.signature(d)
 local n=0
 for _,m in ipairs(watch) do n=n*4+C.live(d,"",m)-1 end
 return n*2+(C.live(d,"cover1","coverP1")-1)
end
-- Damaged units under the hood that have a driving copy, by that copy's name.
function C.road(d)
 local out={}
 local a=d.aux and d.aux.fitted or {alt=1,fan=1}
 local s=d.systems and d.systems.fitted or {radiator=1,battery=1}
 local function add(on,name,key) if on then local n=C.unit(d,key);if n>2 then out[name]=n end end end
 add(d.bottom and d.bottom.pan,"sump","pan")
 add((a.alt or 0)>0,"alt","alt1")
 add(a.fan==1,"auxFan","fan1");add(a.fan==2,"auxClutch","fan2")
 local n=s.radiator or 0;add(n>0,"m4radiator"..n,"radiator"..n)
 n=s.battery or 0;add(n>0,"m4battery"..n,"battery"..n)
 return out
end
function C.wheel(d,i)
 local c=d.business and d.business.car500
 return C.dent(c and c.hurt180 and c.hurt180[tostring(i)])
end
-- Any loose thing in the shop, on the road or in the trunk.
function C.item(d,o)
 if type(o)~="table" then return 1 end
 if o.at060 then return C.level(o.wear060) end
 local p=o.part090
 if d and o.sku120 and skus[o.sku120] then return max(C.unit(d,skus[o.sku120]),p and not o.sku120:match("^m4radiator") and C.level(p.wear) or 1) end
 local stat=d and o.sku120 and o.sku120:match("^m4thermostat%d$")
 if stat then return C.live(d,"",stat) end
 if d and o.minor and o.minor.id=="pan" and o.minor.kind=="shortblock" then return C.unit(d,"pan") end
 local n=max(C.dent(o.hurt180),C.dent(p and p.hurt180))
 local w=p and p.wear or o.tire090 and o.tire090.wear or o.repair510 and o.repair510.w or 0
 if p and p.kind:match("^radiator") and w>=86 then w=100 end
 if o.run500 and not p then
  local r=d.vehicle600 and d.vehicle600.running
  local v=o.drive240 and o.drive240:match("([1-8])$")
  if r and v and not r.fresh[o.run500..":"..v] then w=r.wear[o.run500..":"..v] or 0 end
 end
 return max(n,C.worn(o.model,w))
end
-- A worn filter or clutch pack is saved under its old worn name.
local renamed={at060Clog="at060Filter",at060Burnt="at060Pack"}
function C.show(d,o,mesh)
 local m=mesh or o.model
 local base=o.at060 and renamed[m] or m
 -- Pans, pumps and valve bodies have no record of their own.
 if o.at060 and o.at060~="clutch" and o.at060~="filter" then return m end
 local n=C.item(d,o)
 return base~=m and n<2 and m or C.mesh(base,n)
end

-- Saves ------------------------------------------------------------------------
local function clean(t,test)
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,n in pairs(t) do if not test(k,n) then return false end end
 return true
end
function C.valid(d)
 local b,a,s,v=d.bottom,d.aux,d.systems,d.vehicle600
 if type(b)=="table" and b.pan180~=nil and not num(b.pan180) then return false end
 if type(a)=="table" and not clean(a.hurt180,function(k,n) return home[k]=="aux" and num(n) end) then return false end
 if type(s)=="table" and not clean(s.hurt180,function(k,n) return home[k]=="systems" and num(n) end) then return false end
 if type(v)=="table" then
  if not clean(v.mount180,function(k,n) return home[k]=="car" and num(n) end) then return false end
  if not clean(v.mountOff180,function(k,n) return home[k]=="car" and n==true end) then return false end
 end
 local c=type(d.business)=="table" and d.business.car500
 if type(c)=="table" and not clean(c.hurt180,function(k,n) return type(k)=="string" and k:match("^[1-4]$") and num(n) end) then return false end
 return true
end
-- 1.7.0 kept one record per place on the car, and any record at all meant the
-- part had failed. Move each to the unit that was hit, still failed. Tank,
-- exhaust and gearbox mount cannot be bought, so those records go.
local function carried(n) return C.SPLIT+floor(n*.35) end
function C.migrate(d)
 for _,v in pairs(type(d)=="table" and type(d.bay1000)=="table" and d.bay1000.items or {}) do
  -- Old take-offs had their condition written on them.
  if type(v)=="table" and v.coreSku090 and type(v.label)=="string" then
   v.label=v.label:gsub(" / Broken$",""):gsub(" / %d+%% wear$","")
  elseif type(v)=="table" and v.tire090 and type(v.label)=="string" then
   v.label=v.label:gsub(" / %d+%% wear$","")
  end
 end
 local a=type(d)=="table" and d.vehicle600
 if type(a)~="table" then return false end
 local x,changed=a.impact410,false
 if type(x)=="table" then
  for _,k in ipairs({"tank","exhaust","transmission"}) do if x[k]~=nil then x[k]=nil;changed=true end end
  for _,k in ipairs({"pan","fan","alt","battery"}) do
   if x[k] then
    -- A pan or alternator that was off the car when it was saved keeps it too.
    local key=C.seat(d,k) or ({pan="pan",alt="alt1"})[k]
    if key then C.hit(d,key,carried(x[k])) end
    x[k]=nil;changed=true
   end
  end
  if x.mounts then
   local seat=a.mountSeat170 or {}
   if not seat["1"] then C.hit(d,"mountL",carried(x.mounts)) end
   if not seat["2"] then C.hit(d,"mountR",carried(x.mounts)) end
   x.mounts=nil;changed=true
  end
  -- Before 1.7.0 a bent radiator support was filed under the radiator.
  local blocks=a.damage420
  if x.cooling and not a.core170 and type(blocks)=="table" and blocks.cooling then
   local split=(extensions and require("stgCrash170") or dofile("mod/lua/common/stgCrash170.lua")).split(blocks)
   if split~=blocks and not split.cooling then x.cooling=nil;changed=true end
  end
  if x.cooling then
   if home["radiator"..x.cooling] then C.hit(d,"radiator"..x.cooling,carried(a.core170 or 65)) end
   x.cooling=nil;changed=true
  end
  for i=1,4 do
   local n=x["wheel"..i]
   if n then
    local c=d.business and d.business.car500
    if c and type(c.wheels)=="table" and (c.wheels[i] or 0)>0 then
     c.hurt180=c.hurt180 or {}
     c.hurt180[tostring(i)]=max(c.hurt180[tostring(i)] or 0,n)
    end
    x["wheel"..i]=nil;changed=true
   end
  end
  if not next(x) then a.impact410=nil end
 end
 if a.core170~=nil then a.core170=nil;changed=true end
 if a.mountSeat170~=nil then a.mountSeat170=nil;changed=true end
 local t=a.damage420
 if type(t)=="table" then
  for k in pairs(t) do
   if k=="tank" or k=="exhaust" or k=="transmission" or k:match("^part_barstow_exhaust") or k:match("^part_barstow_fueltank") then t[k]=nil;changed=true end
  end
  local left for k in pairs(t) do left=left or k~="pose" end
  if not left then a.damage420=nil end
 end
 return changed
end
return C
