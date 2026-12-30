-- Wheels are sold mounted since 1.8.4. Loose tires only turn up in older saves:
-- unused ones are paid back, worn ones can go on the scrap pile.
local T={}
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
local PRICE={79,122,175,206,258,229}     -- a pair, by compound
local function half(key,id)
 local a=info(key);local t=a and a.byId[id]
 return t and math.floor((PRICE[t[2]] or 79)/2+.5) or 40
end
-- Older saves: pay back tires that were bought and never mounted.
function T.migrate(d,r)
 local sum,n=0,0
 for sku,count in pairs(r.stock or {}) do
  local key,id=sku:match("^([FR]%d+_)(%d+)$")
  if not key then key,id=sku:match("^([FR]%d)(%d+)$") end
  if key and count>0 then sum,n=sum+half(key,tonumber(id))*count,n+count;r.stock[sku]=nil end
 end
 local gone={}
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  local t=v.tire090
  if t and t.wear==0 and not v.haul390 then gone[#gone+1]=id;sum,n=sum+half(t.key,t.choice),n+1 end
 end
 for _,id in ipairs(gone) do d.bay1000.items[id]=nil end
 if n==0 then return end
 local b=d.business
 if b and b.economy then b.cash=b.cash+sum end
 if b and b.journal then
  table.insert(b.journal,1,{name="Loose tires returned ("..n..")",spec=b.economy and "+"..sum.." USD" or "Sandbox",tip="Wheels now come mounted and balanced"})
  if #b.journal>40 then table.remove(b.journal) end
 end
 return true
end
return T
