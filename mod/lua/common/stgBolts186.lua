-- 1.8.6: every bolted joint of the driveline in one table, and the one
-- place where older saves are brought up to it. A missing field always
-- means fitted and tight. Sizes are the hex the wrench goes on.
local B={}
-- fitted(c) says whether the joint is there at all. Without it the part's
-- own slot decides.
local function carrier(c) return c.diff>0 end
local function crank(c) return c.flywheel>0 or (c.plate or 0)>0 end
local function automatic(c) return c.gearbox>3 end
B.groups={
 pipe={part="pipes",label="Dual exhaust",n=6,size="9/16",torque=40},
 strap={part="shaft",label="Rear U-joint",n=4,size="1/2",torque=30},
 crank={part="flywheel",label="Flywheel",n=6,size="9/16",torque=80,lock="clutch",fitted=crank},
 clamp={part="pressure",label="Pressure plate",n=6,size="9/16",torque=50,lock="bearing"},
 flex={part="converter",label="Converter nut",n=4,size="9/16",torque=50},
 cross={part="gearbox",label="Crossmember",n=2,size="5/8",torque=50,fitted=function(c) return c.gearbox>0 and not c.crossOff end},
 mount={part="gearbox",label="Gearbox mount",n=2,size="9/16",torque=45,fitted=function(c) return c.gearbox>0 and not c.crossOff end},
 case={part="gearbox",label="Gearbox flange",n=4,size="3/4",torque=70},
 cooler={part="gearbox",label="Cooler line",n=2,size="1/2",torque=20,fitted=automatic},
 shift={part="gearbox",label="Shifter",n=2,size="9/16",torque=30,fitted=function(c) return c.gearbox>0 and c.gearbox<4 end},
 cap={part="diff",label="Bearing cap",n=4,size="5/8",torque=80,fitted=carrier},
 plug={part="diff",label="Fill plug",n=1,size="1/2",torque=30,fitted=carrier},
 ring={part="ratio",label="Ring gear",n=10,size="5/8",torque=65},
 nut={part="ratio",label="Pinion nut",n=1,size="1",torque=200,fitted=function(c) return B.pinion(c)>0 end}
}
local groups=B.groups
function B.full(id) return 2^groups[id].n-1 end
function B.fitted(c,id)
 local h=groups[id]
 if h.fitted then return h.fitted(c) and true or false end
 return (c[h.part] or 0)>0
end
-- The pinion in the axle. With the carrier in, it is the ring gear's mate.
function B.pinion(c)
 if c.pinion186~=nil then return c.pinion186 end
 return c.ratio or 0
end
function B.key(k)
 local id,j=tostring(k):match("^(%a+)Bolt(%d+)$")
 local h=groups[id]
 j=tonumber(j)
 if h and j>=1 and j<=h.n and k==id.."Bolt"..j then return id,j end
end
function B.left(id,n) return n..(id=="flex" and " nut" or " bolt")..(n==1 and " left" or "s left") end
function B.mask(c,id) return c[id.."160"] or B.full(id) end
function B.level(c,id,j)
 if math.floor(B.mask(c,id)/2^(j-1))%2==1 then return 3 end
 return c.turn068 and c.turn068[id.."Bolt"..j] or 0
end
function B.set(c,id,j,level)
 local bit,key=2^(j-1),id.."Bolt"..j
 local mask=B.mask(c,id)
 if math.floor(mask/bit)%2==1 then mask=mask-bit end
 if level==3 then mask=mask+bit end
 c[id.."160"]=mask~=B.full(id) and mask or nil
 local turns=c.turn068 or {}
 turns[key]=(level==1 or level==2) and level or nil
 c.turn068=next(turns) and turns or nil
end
function B.clear(c,id)
 c[id.."160"]=nil
 if c.turn068 then
  for j=1,groups[id].n do c.turn068[id.."Bolt"..j]=nil end
  if not next(c.turn068) then c.turn068=nil end
 end
end
-- Just seated: every thread still empty.
function B.open(c,id) B.clear(c,id);c[id.."160"]=0 end
-- Bolts with any thread in, from first to last.
function B.threaded(c,id,first,last)
 local n=0
 for j=first or 1,last or groups[id].n do if B.level(c,id,j)>0 then n=n+1 end end
 return n
end
-- The six bellhousing bolts belong to the engine's service record, whether
-- they are turned from above or below. The same rule as assembly.bell230.
function B.bell(s,i)
 return s and s.bell230 and s.bell230[i] or (s and s.links and s.links.gearbox==false and 0 or 3)
end
function B.bellThreaded(s)
 local n=0
 for i=1,6 do if B.bell(s,i)>0 then n=n+1 end end
 return n
end
function B.setBell(s,i,level)
 if not s then return end
 local list={}
 local low,high=3,0
 for j=1,6 do
  list[j]=j==i and level or i==nil and level or B.bell(s,j)
  low,high=math.min(low,list[j]),math.max(high,list[j])
 end
 s.links=s.links or {}
 s.links.gearbox=low==3
 s.bell230=high>0 and low<3 and list or nil
end
-- One flywheel. The car says which one it is, the engine whether it is on the
-- crank right now, on the stand as well as from below.
local function loose(d,sku)
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do if v.drive240==sku then return true end end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,p in ipairs(o.pieces or {}) do if p.item and p.item.drive240==sku then return true end end
 end
end
local function removed(d,drop)
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  local m=type(v)=="table" and v.minor
  if type(m)=="table" and m.kind=="shortblock" and m.id=="flywheel" then
   if drop then d.bay1000.items[id]=nil end
   return true
  end
 end
end
-- Puts an owned flywheel that is nowhere else on the crank.
function B.adopt(d,c)
 if crank(c) then return true end
 if c.gearbox>0 or c.bell>0 or c.converter>0 or c.clutch>0 then return false end
 local first=type(c.staged.flywheel)=="number" and c.staged.flywheel or 0
 for _,row in ipairs({{"flywheel",first},{"flywheel",1},{"flywheel",2},{"flywheel",3},{"plate",1}}) do
  local k,n=row[1],row[2]
  if n>0 and c.owned[k..n] and not loose(d,k..n) then
   c[k],c.staged[k]=n,n
   B.clear(c,"crank")
   return true
  end
 end
 return false
end
function B.wheel(d,on)
 local c,b=d.business and d.business.car500,d.bottom
 if type(b)~="table" or type(c)~="table" or type(b.flywheel)~="boolean" then return end
 if on~=nil then
  removed(d,true)
  b.flywheel=on and b.crank and true or false
 elseif not crank(c) then
  if b.flywheel and not B.adopt(d,c) then b.flywheel=false end
  if not crank(c) then removed(d,true) end
 elseif not b.flywheel and b.crank and d.service and d.service.stage=="vehicle" and not removed(d) then
  b.flywheel=true
 end
end
local function mark(c,old,new,map)
 local mask=c[old.."130"]
 if type(mask)~="number" or mask%1~=0 or mask<0 or mask>3 then return end
 local turns=type(c.turn068)=="table" and c.turn068 or {}
 local level={}
 for j=1,2 do
  level[j]=math.floor(mask/2^(j-1))%2==1 and 3 or turns[old.."Bolt"..j] or 0
  turns[old.."Bolt"..j]=nil
 end
 c[old.."130"]=nil
 if type(c.turn068)=="table" and not next(turns) then c.turn068=nil end
 if new then for j,from in ipairs(map) do B.set(c,new,j,level[from]) end end
 return math.min(level[1],level[2])
end
-- Brings a car up to 1.8.6 by renaming, so it can run any number of times.
-- Nothing the player owns is dropped: a part that the new order takes apart
-- turns up loose or on the shelf instead.
function B.migrate(d,c)
 if type(c)~="table" or type(c.owned)~="table" or type(c.staged)~="table" or type(c.gearbox)~="number"
  or type(c.diff)~="number" or type(c.ratio)~="number" or type(c.bell)~="number"
  or type(c.converter)~="number" or type(c.flywheel)~="number" then return end
 if c.case130~=nil then mark(c,"case","case",{1,2,1,2}) end
 if c.cross130~=nil then
  -- Off the car it kept a zero mask with nothing to hold.
  if c.crossOff or c.gearbox==0 then mark(c,"cross") else mark(c,"cross","cross",{1,2}) end
 end
 local s=d and d.service
 if type(s)=="table" and type(s.links)=="table" then
  if c.housing130~=nil then
   local low=mark(c,"housing")
   if low and low<3 and c.bell>0 and s.links.gearbox then B.setBell(s,nil,low) end
  end
  -- No housing, so no bolts in it either.
  if c.bell==0 and s.links.gearbox and c.gearbox==0 then B.setBell(s,nil,0) end
 end
 if c.plate==nil then
  -- Three bolts became four nuts. The new one is as tight as the loosest.
  if c.converter>0 and type(c.flex160)=="number" then
   local low=3
   for j=1,3 do low=math.min(low,B.level(c,"flex",j)) end
   B.set(c,"flex",4,low)
  end
  c.plate=c.converter>0 and c.flywheel==0 and 1 or 0
  c.staged.plate=0
  for sku in pairs(c.owned) do
   if type(sku)=="string" and sku:match("^converter%d$") then c.staged.plate=1 end
  end
  if c.staged.plate>0 then c.owned.plate1=true end
 end
 if c.converter>0 and c.flywheel==0 and c.plate==0 then c.plate=1 end
 if c.plate==1 and c.flywheel>0 then c.plate=0 end
 if c.plate==1 then c.owned.plate1,c.staged.plate=true,1 end
 if c.diff==0 then
  -- The ring gear rides on the carrier. Only the pinion can stay behind.
  if c.ratio>0 then
   if c.pinion186==nil or c.pinion186==0 then c.pinion186=c.ratio end
   c.staged.ratio,c.ratio=c.ratio,0
  end
  if not c.coverOff then c.coverOff,c.coverMask,c.coverTurns501=true,0,nil end
  B.clear(c,"cap");B.clear(c,"plug")
 end
 if d and d.business and d.business.car500==c then B.wheel(d) end
end
return B
