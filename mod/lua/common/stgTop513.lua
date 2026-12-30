-- Timing, cam and spring appearance derives from existing damage and part
-- identity. Static shape strings on the save never choose an arbitrary mesh.
local M={}
local allowed={chainWorn513=true,springWorn513=true,springSag099=true}
local cams={}
for i=1,5 do
 local base="camshaft"..(i==1 and "" or i)
 cams[i]=base
 allowed[base.."Worn513"]=true
end
function M.visual(model) return allowed[model] end
local function slot(d,i) return d.health and d.health.damage and d.health.damage[i] or 0 end
local used=require("stgCondition080").used
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local function spring(w) return cond180.pick("spring",w,(w or 0)>40 and "springWorn513" or used("spring",w,40)) end
local function chain(w) return cond180.pick("chain",w,(w or 0)>43 and "chainWorn513" or used("chain",w)) end
local function cam(w,sku)
 local model=cams[sku] or cams[1]
 return cond180.pick(model,w,(w or 0)>43 and model.."Worn513" or used(model,w))
end
function M.spring(d,i)
 local r=shadetree_parts and shadetree_parts.repair510
 return spring(r and r.springWear and r.springWear(d,i) or slot(d,48+math.ceil(i/2)))
end
function M.head(values,i)
 -- Each cylinder occupies three slots in detached-head stock.
 return spring(values and values[3*math.ceil(i/2)])
end
function M.chain(d) return chain(slot(d,74)) end
function M.cam(d,sku) return cam(slot(d,73),sku) end
-- Project the flattened nose on each of the four affected lobes. The
-- engine records one aggregate cam condition. This is a display transform.
function M.lift(d,i,lift)
 if i%4~=3 or slot(d,73)<=43 then return lift end
 local inches=({.410,.448,.480,.510,.560})[d.top and d.top.cam or 1] or .410
 return math.min(lift,inches*.0254/1.5*.46)
end
function M.carry(d,item,wear)
 local sku=item.sku or item.id
 local values=wear.values(d,item,"cam",sku,item.group and item.group[1])
 return cam(values and values[1],sku)
end
-- A tired spring stands shorter once nothing holds it down.
local function free(m) return m=="springWorn513" and "springSag099" or m end
function M.loose(d,o,wear)
 if o.cargo and o.cargo.k=="cam" then return M.carry(d,o.cargo,wear) end
 local r=o.repair510
 if o.model=="chain" then
  if r then return chain(r.w) end
  return o.minor and M.chain(d) or "chain"
 end
 if r then return free(spring(r.w)) end
 local i=o.minor and tonumber(o.minor.id:match("^spring(%d+)$"))
 return i and free(M.spring(d,i)) or "spring"
end
return M
