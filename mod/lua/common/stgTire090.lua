-- A replacement tire stays a loose, paid piece of freight until the bead
-- is seated. Swap the old casing into the same footprint at the machine.
local T={x=2.973,y=-5.134}
local P=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local function info(key)
 if type(key)~="string" then return end
 local a,n=key:match("^([FR])(%d+)_?$")
 if a and P.rubber500(a=="F" and 1 or 3,tonumber(n))==key then
  return P.rim500(a=="F" and 1 or 3,tonumber(n))
 end
end
function T.valid(t,seen)
 if t==nil then return true end
 local a=type(t)=="table" and info(t.key)
 if not (a and a.byId[t.choice] and type(t.wear)=="number" and t.wear>=0 and t.wear<=100 and
   type(t.tag)=="string" and #t.tag>0 and #t.tag<64 and not seen[t.tag] and
   (t.edge==nil or type(t.edge)=="number" and t.edge>=-100 and t.edge<=100)) then return false end
 seen[t.tag]=true
 return true
end
local function label(t)
 local a=info(t.key)
 local name=a.byId[t.choice].name or a.byId[t.choice][3] or a.size
 return (t.key:sub(1,1)=="F" and "Front" or "Rear").." / "..name.." / "..math.floor(t.wear+.5).."% wear"
end
local function send(d,key,id,count)
 local a=info(key)
 if not a or not a.byId[id] or not (shadetree_delivery170 and shadetree_delivery170.ship and shadetree_bay1000) then
  return false,"Check the tire size and shipping address"
 end
 local tires={}
 for i=1,count do
  local t={key=key,choice=id,wear=0}
  local v=shadetree_bay1000.item120("r6tire",label(t))
  v.material,v.tire090="rubber",t
  tires[i]={item=v,label=v.label,model=v.model}
 end
 local o=shadetree_delivery170.ship(d,tires[1].item)
 o.pieces,o.title=tires,tires[1].label.." ("..count..")"
 for i,w in ipairs(tires) do w.item.tire090.tag="rubber-"..o.id.."-"..i end
 return o
end
-- Move prepaid rack inventory from older saves to the normal delivery pallet.
function T.migrate(d,r)
 local changed
 for sku,n in pairs(r.stock or {}) do
  local key,id=sku:match("^([FR]%d+_)(%d+)$")
  if not key then key,id=sku:match("^([FR]%d)(%d+)$") end
  if key and n>0 then
   local o=send(d,key,tonumber(id),n)
   if o then o.at=0;r.stock[sku]=nil;changed=true end
  end
 end
 return changed
end
function T.order(d,r,key,id)
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(order.pieces) do
   local t=piece.item and piece.item.tire090
   if t and t.key==key and t.choice==id then
    return false,"Already ordered   /   Check ST-"..order.id.." in Deliveries"
   end
  end
 end
 local o,msg=send(d,key,id,2)
 if not o then return false,msg end
 r.rubber[key]=id
 return true,"ST-"..o.id.."   /   Set a tire beside the changer, then bring the matching wheel"
end
function T.near(d,key,choice,tag)
 local best,dist
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  local t=v.tire090
  if t and not v.haul390 and v.x and t.key==key and (not tag or t.tag==tag) then
   local q=(v.x-T.x)^2+(v.y-T.y)^2
   if q<=2.25 then
    -- Prefer the requested compound, then a fresh casing over a takeoff.
    q=q+(t.choice~=choice and 6 or 0)+(t.wear>0 and 3 or 0)
    if not dist or q<dist or q==dist and id<best then best,dist=id,q end
   end
  end
 end
 return best and d.bay1000.items[best]
end
function T.swap(S,c,u,r,m)
 local key=P.rubber500(m.i,u.part)
 local v=T.near(S.data,key,m.choice,m.tag)
 if not v or v.tire090.choice~=m.choice then return false,"Bring that tire back beside the changer" end
 local loose=u.looseWheel and S.data.bay1000.items[u.looseWheel]
 local current,wear,edge
 if loose then
  current,wear,edge=loose.rubber090,loose.wear340,loose.edge068
 else
  current,wear,edge=r.rubber090 and r.rubber090[m.slot],c.used[m.slot],r.edge068 and r.edge068[m.slot]
 end
 local _,old=P.resolve(S.data,m.i,u.part)
 local removed={key=key,choice=current and current.choice or old.id,
  wear=wear or 0,edge=edge,
  tag=current and current.tag or "old-"..v.tire090.tag}
 local new=v.tire090
 v.tire090,v.label=removed,label(removed)
 if loose then loose.rubber090=new end
 r.rubber090=r.rubber090 or {}
 if loose then r.rubber090[m.slot]=nil else r.rubber090[m.slot]=new end
 S.dirtyBench1000,S.wake10=true,true
 return true,new
end
return T
