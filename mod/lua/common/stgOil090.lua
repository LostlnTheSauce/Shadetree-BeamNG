-- The spin-on filter is one physical part shared by fluids, lower end and
-- diagnostics. The old cart sample is still readable on pre-0.90 saves.
local O={}
local F=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local fluid=extensions and require("stgFluid057") or dofile("mod/lua/common/stgFluid057.lua")
local basin=extensions and require("stgBasin070") or dofile("mod/lua/common/stgBasin070.lua")
function O.live(d)
 return d and d.bay1000 and shadetree_bay1000 and shadetree_delivery170 and shadetree_tools1000
end
local function can(o) return o and o.part090 and o.part090.kind=="oilCan" and o.part090 end
local function mounted(S)
 local t=S.maintenanceTargets or {}
 return t.filter or (S.bottomTargets or {}).filter
end
local function wet(S,d,st)
 local outlet=mounted(S)
 if d.bottom.oil<=0 or not outlet then return end
 -- Only the oil retained by the can and pressure passage is lost.
 local q=math.min(.25,d.bottom.oil)
 local tank={bottom={oil=q,coolant=0},business=d.business}
 local sample=fluid.state(tank)
 sample.w,sample.s,sample.m,sample.a=st.w,st.s,st.m,st.a
 sample.pool=st.pool
 local proxy=setmetatable({data=tank,maintenanceTargets={drain=outlet}},{__index=S})
 local _,miss=basin.drain(proxy,"oil",fluid)
 st.pool=sample.pool
 d.bottom.oil=d.bottom.oil-q
 st.q=d.bottom.oil
 return miss
end
-- Convert a previously loose filter in place. A scratch kit includes one
-- supplied can. It must be picked up like any other part in the shop.
function O.prepare(d)
 local b,bag=d.bottom,d.bay1000
 if not b or not bag then return end
 for _,o in pairs(bag.items) do
  if o.minor and o.minor.kind=="shortblock" and o.minor.id=="filter" then
   o.minor=nil
   if not o.part090 then F.record(d,o,"oilCan",nil,0) end
   if not b.filter then b.filterGone090=true end
  end
 end
end
function O.prompt(d)
 local b=d.bottom
 if not b.filter then return "Pick up a spin-on oil filter" end
 local n=b.filterTurns090 or 3
 return n==0 and "E   Lift filter   /   Scroll up to seat" or "Scroll   Oil filter   /   "..n.."/3 by hand"
end
function O.act(S,delta)
 local d=S.data
 local b=d.bottom
 if S.grip10 or S.carry or S.hand then return false,"Set the part down first" end
 if S.live062 and S.live062.packet and (S.live062.packet.rpm or 0)>0 then return false,"Shut off the engine first" end
 local node=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
 if d.service.stage=="vehicle" and node and (node.rpm or 0)>0 then return false,"Shut off the engine first" end
 local n=b.filterTurns090 or 3
 if not b.filter then return false,O.prompt(d) end
 if delta~=0 then
  local ok,msg,step=shadetree_tools1000.check(d,"oil090","filter",delta,n,S.inspect105)
  if not ok then return false,msg end
  b.filterTurns090=n+step
  S.visualChange=true
  return true,O.prompt(d)
 end
 if n>0 then return false,O.prompt(d) end
 local st=fluid.sync(d)
 local v=shadetree_bay1000.item120("oilFilter","Spin-on oil filter")
 if b.oil090 then v.part090=b.oil090 else
  local shop=shadetree_parts and shadetree_parts.repair510
  local ticket=shop and shop.ticket090 and shop.ticket090(d,d.serial)
  F.record(d,v,"oilCan",nil,0,nil,ticket and ticket.."-Filter" or nil)
 end
 local ok,msg=shadetree_bay1000.carry340(S,nil,v)
 if not ok then return false,msg end
 v.part090.sample={t=st.t,w=st.w,s=st.s,a=st.a,cut=false}
 v.part090.wear=math.max(v.part090.wear,st.t*100)
 local miss=not b.dry090 and wet(S,d,st)
 b.dry090=nil
 b.filter,b.filterGone090,b.filterTurns090,b.oil090=false,true,nil,nil
 st.f,st.t=false,0
 S.visualChange=true
 return true,miss and "Filter in hand   /   Oil on the floor" or "Oil filter in hand"
end
-- The sump plug is a bolt like any other. It comes out on the last turn, the
-- oil follows it, and it starts by hand going back in. Left loose it drips.
function O.plug(d)
 local b=d.bottom
 return b.drainOpen and 0 or b.drainTurns096 or 3
end
function O.plugPrompt(d,below)
 if d.bottom.drainOpen then return "E   Start plug by hand" end
 local n=O.plug(d)
 return "Scroll   Sump plug   /   "..n.."/3"..(d.bottom.oil>0 and below or "")
end
-- For the shared bolt panel: where the oil goes when the plug comes out.
function O.below194(S)
 return S.data.bottom.oil>0 and (basin.catches(S,"drain") and "Basin below" or "Will spill on floor") or nil
end
-- True once the plug is out. The caller owns the pour.
function O.turnPlug(S,delta)
 local d=S.data
 local b=d.bottom
 if b.drainOpen then
  if delta<0 then return false,"Plug is already out" end
  if S.grip10 or S.carry or S.hand then return false,"Set the part down first" end
  b.drainOpen,b.drainTurns096=nil,1
  S.visualChange=true
  return true,"Plug started   /   Scroll up to tighten"
 end
 if delta==0 then return false,O.plugPrompt(d,"") end
 local n=O.plug(d)
 local ok,msg,step=shadetree_tools1000.check(d,"oil090","drain",delta,n,S.inspect105)
 if not ok then return false,msg end
 n=n+step
 if n<=0 then b.drainTurns096=nil;return true,msg,true end
 b.drainTurns096=n<3 and n or nil
 S.visualChange=S.visualChange or step~=0
 return true,msg
end
function O.bay(S,o,eye,f,apply)
 local a=can(o)
 local p=mounted(S)
 if not a then return end
 if S.inspect105 then
  local shop=shadetree_parts and shadetree_parts.repair510
  if shop and a.sample and shop.atPallet(S,o,eye,f) then
   if apply then return shop.recycle(S,o) end
   return "Oil filter",S.core510==o and "E   Confirm scrap" or "E   Scrap used filter"
  end
  return
 end
 if not p then return end
 local v=p-eye
 local depth=v:dot(f)
 if depth<=0 or depth>2.35 or (v-f*depth):length()>.087 then return end
 local d=S.data
 local b=d.bottom
 if not apply then return "Oil filter",b.filter and "Already fitted" or a.sample and a.sample.cut and "Can cut open" or "E   Start threads" end
 local shop=shadetree_parts and shadetree_parts.repair510
 local owner=shop and shop.owner090 and shop.owner090(d,o)
 if owner and owner~=d.serial then return false,"Return this filter to customer engine #"..owner end
 if b.filter or a.owner or o~=d.bay1000.items[S.grip10] then return false,"Check the filter mount" end
 if a.sample and a.sample.cut then return false,"Cut filter cannot hold oil" end
 local st=fluid.sync(d)
 st.f,st.t=true,a.sample and a.sample.t or 0
 F.fitted(o)
 b.filter,b.filterGone090,b.filterTurns090,b.oil090,b.dry090=true,nil,0,a,true
 d.bay1000.items[S.grip10]=nil
 S.grip10,S.visualChange,S.dirtyBench1000=nil,true,true
 return true,"Filter started   /   Scroll up to seat"
end
function O.targets(S,t)
 for id,o in pairs(S.data.bay1000.items) do
  local a=can(o)
  if a and not (a.sample and a.sample.cut) and S.grip10~=id and not o.haul390 then t["pleats090_"..id]=S.centre+S.rot*vec3(o.x,o.y,o.z+.044) end
 end
end
function O.cut(S,k)
 local o=S.data.bay1000.items[k:sub(11)]
 local a=can(o)
 if not a or o.haul390 or S.grip10 or a.sample and a.sample.cut then return false,"Aim at a loose, intact oil filter" end
 if not a.sample then
  if S.confirmCan090~=o then S.confirmCan090=o;return false,"Unused filter   /   E again destroys it" end
  a.sample={t=0,w=0,s=0,a=0,cut=false}
 end
 F.fitted(o)
 S.confirmCan090=nil
 a.sample.cut=true
 S.visualChange=true
 return true,"Can cut open   /   Inspect the media"
end
function O.loose(id,o,p,q,show)
 local a=can(o)
 local u=a and a.sample
 if not u or not u.cut then return end
 local base=p-q*vec3(.034,0,.110)
 local function draw(m) show("filter090_"..id..m,m,base,q) end
 draw("fluid057FilterCut")
 local g=fluid.glint(u.t,.05)
 if g then draw("fluid057Pleats"..g) end
 local shade=fluid.shade(u)
 if shade=="Milky" or shade=="Black" then draw("fluid057Pleats"..shade) end
 return true
end
return O
