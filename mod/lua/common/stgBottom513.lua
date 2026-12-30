-- Lower-end projection. Installed health, shelf entries and loose tags stay
-- authoritative. A bearing set renews the five saddle and cap shells together.
local M={}
local suffix={[3]="",[4]="375",[12]="325",[13]="400"}
local meshes={mainSaddle513=true,mainSaddleWorn513=true,
 mainCapLooseWorn513=true,mainCapWorkWorn513=true,
 oilPumpWorn513=true,oilPumpOpen513=true,oilPumpOpenWorn513=true,
 mainsSet513=true,mainsSetWorn513=true}
for _,s in pairs(suffix) do meshes["crankshaft"..s.."Worn513"]=true end
for _,m in ipairs({"mainCapLoose","mainCapWork","mainSaddle","mainsSet"}) do meshes[m.."Starved097"]=true end
function M.visual(model) return meshes[model] end

local function health(d,i)
 local a=d.health and d.health.damage
 return a and a[i] or 0
end
-- Run dry, the shells smear through to copper. Plain miles only score them.
local function dry(w,v)
 return w>43 and (v or 0)>=20 and v>=.5*w
end
local function mark(d)
 local h=d.health and d.health.how097
 return h and h.s75
end
local used=require("stgCondition080").used
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local function crank(s,w)
 return cond180.pick("crankshaft"..s,w,w>43 and "crankshaft"..s.."Worn513" or used("crankshaft"..s,w))
end
function M.crank(d,s)
 return crank(s,health(d,76))
end
function M.carry(d,item,wear)
 local sku=item.id or item.sku
 local row=wear.values(d,item,"crank",sku)
 return crank(suffix[sku] or "",row and row[1] or 0)
end
function M.cap(d,loose)
 local name=loose and "mainCapLoose" or "mainCapWork"
 local w=health(d,75)
 if dry(w,mark(d)) then return name.."Starved097" end
 return cond180.pick(name.."1100",w,w>43 and name.."Worn513" or used(name.."1100",w))
end
function M.saddle(d)
 local w=health(d,75)
 if dry(w,mark(d)) then return "mainSaddleStarved097" end
 return cond180.pick("mainSaddle513",w,w>43 and "mainSaddleWorn513" or used("mainSaddle513",w))
end
-- A closed used pump looks like a new one. Only the open view shows tracks.
local function pump(w,inside)
 if inside then return cond180.pick("oilPumpOpen513",w,w>43 and "oilPumpOpenWorn513" or used("oilPumpOpen513",w)) end
 return cond180.pick("oilPump",w,w>43 and "oilPumpWorn513" or "oilPump")
end
function M.pump(d)
 return pump(health(d,77))
end
function M.loose(d,o,wear,inside)
 if o.cargo and o.cargo.k=="crank" then return M.carry(d,o.cargo,wear) end
 if o.model=="mainCap" then return M.cap(d,true) end
 local w=o.repair510 and o.repair510.w
 if o.model=="mainsSet" and dry(w or 0,o.repair510 and o.repair510.how097) then return "mainsSetStarved097" end
 if o.model=="mainsSet" then return cond180.pick("mainsSet513",w,(w or 0)>43 and "mainsSetWorn513" or used("mainsSet513",w)) end
 return pump(w or (o.minor and health(d,77) or 0),inside)
end
return M
