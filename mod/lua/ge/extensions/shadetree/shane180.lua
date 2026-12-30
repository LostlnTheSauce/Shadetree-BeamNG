-- Shane's Frames. Measures for free, then straightens whatever metal the
-- player ticks: radiator support, rails, body shell and steel panels, on the
-- car or lying loose. Everything else stays exactly as the crash left it.
-- Never name a mechanical part here. The player finds those by looking.
local M={}
local C=extensions and require("stgCrash170") or dofile("mod/lua/common/stgCrash170.lua")
local LIMIT=85      -- a panel this mangled cannot be saved
local UNKNOWN=40    -- marked as bent by an old save that kept no shape
local metal={hood=true,trunk=true,fender_L=true,fender_R=true,door_L=true,door_R=true,bumper_F=true,bumper_R=true}
local measured=setmetatable({},{__mode="k"})
local function crash() return shadetree_crash410 end
local function near(n) return math.floor(n/5+.5)*5 end

function M.word(n,panel)
 if panel and n>=LIMIT then return "Too far gone" end
 return n<35 and (panel and "Light dent" or "Slightly out") or n<70 and "Bent" or panel and "Badly folded" or "Badly bent"
end
-- A light dent is pocket money. From "badly folded" up the work costs more
-- than the same panel used, which sells for 60% of new.
function M.panelPrice(new,n)
 local used=new*.6
 local t=math.max(0,math.min(1,(n-15)/(LIMIT-16)))
 return near(25+math.max(15,used*1.4-25)*t^1.6)
end
-- A wreck should sting, not end a garage: a hard front hit is about $550 of
-- frame work, the very worst about $700. Starting cash can be $900.
function M.supportPrice(n) return near(40+110*math.max(0,math.min(1,(n-15)/85))) end
function M.railPrice(n) return 60+math.ceil(n/5)*15 end
function M.shellPrice(n) return near(40+math.ceil(n/5)*8) end

-- How bent one owned panel is, wherever it is. 0 is straight.
function M.dent(a,it)
 if not a or not it or not metal[it.key] then return 0 end
 local on=a.panels and a.panels[it.key]==it.id
 local off=not on and a.takeoffs500 and a.takeoffs500[it.sku]
 local mark=off and off.bent or a.impact410 and a.impact410[it.key]==it.id
 local block=off and off.block or on and a.damage420 and a.damage420[it.key]
 local n=block and C.read(it.key,block) or 0
 if n>0 then return n end
 return mark and (block and 15 or UNKNOWN) or 0
end
local function list(d)
 local F=crash()
 local a=d and d.vehicle600
 local rows={}
 if not a then return rows end
 local free=not (d.business and d.business.economy)
 local function add(id,name,n,price,no,loose,it)
  rows[#rows+1]={id=id,name=name,word=M.word(n,it~=nil),price=not no and (free and 0 or price) or nil,no=no,loose=loose or nil,n=n,it=it}
 end
 local n=F.severity170(d,"support")
 if n>0 then add("support","Radiator support",n,M.supportPrice(n)) end
 -- The front stub shares its lattice with both rails, so they pull as one.
 n=math.max(F.severity170(d,"frame"),F.severity170(d,"part_barstow_subframe_F"))
 -- A captured rail only gets a token mark. Its record says how far it folded.
 n=math.max(n,(C.read("frame",(d.vehicle600.damage420 or {}).frame)) or 0)
 if n>0 then add("rails","Frame rails",n,M.railPrice(n)) end
 n=F.severity170(d,"part_barstow_body")
 if n>0 then add("shell","Body shell",n,M.shellPrice(n)) end
 if a.panels and shadetree_coach600 then
  for pass=1,2 do
   for _,it in ipairs(shadetree_coach600.stock186 or shadetree_coach600.items) do
    local on=a.panels[it.key]==it.id
    if metal[it.key] and on==(pass==1) and (on or a.owned[it.sku]) then
     n=M.dent(a,it)
     if n>0 then
      local no=it.factor and "Fiberglass does not straighten. Replace it." or n>=LIMIT and "Will not come back straight. Replace it."
      add("panel:"..it.sku,it.label,n,M.panelPrice(it.price,n),no or nil,not on,it)
     end
    end
   end
  end
 end
 return rows
end
M.list=list

local function blocked(s,d,rack)
 if not s or s.road170 or s.primary1000 or s.data~=d or s.transfer or not s.centre or s.truck700 then return "Return the car to its bay first." end
 if s.scan420 then return "Give it a moment." end
 if s.carry or s.hand or s.grip10 or s.held1000 or s.hoist140 or s.under and s.under.hand or s.coach and s.coach.held or s.fluids1000 and s.fluids1000.held then return "Set down the part first." end
 if not gameplay_walk.isWalking() then return "Step out of the car first." end
 if not rack then return end
 if s.liftBase or s.lifting or s.settling or s.under and s.under.lift then return "Lower the car and clear the stands first." end
 local car=scenetree.findObjectById(s.id)
 if not car or car:getVelocity():length()>.25 then return "Wait for the car to stop." end
end
-- One measurement holds until something new is bent. Taking a panel off,
-- selling it or fixing one line does not ask for another.
local function current(d,rows)
 local seen=measured[d]
 if not seen then return false end
 for _,r in ipairs(rows) do if (seen[r.id] or 0)<r.n then return false end end
 return true
end
local function remember(d)
 local seen={}
 for _,r in ipairs(list(d)) do seen[r.id]=r.n end
 measured[d]=seen
end
function M.status(s,d)
 local F=crash()
 if d then F.refresh180(d) end
 local rows=list(d)
 if not d or not current(d,rows) then
  local why=blocked(s,d,true)
  local r={text="Shane measures the car and every loose panel. No charge."}
  if why then r.text=r.text.." "..why else r.price,r.action,r.survey=0,"Measure the car",true end
  return r
 end
 remember(d) -- forget what has been fixed, so the next hit is measured again
 if #rows==0 then return {text="Everything measures straight."} end
 local r={text="Tick what you want straightened. The rest stays as it is.",rows={},done=true}
 local b=d.business
 r.free=not (b and b.economy) or nil
 r.cash=not r.free and b.cash or nil
 r.why=blocked(s,d,false)
 local rack=not r.why and blocked(s,d,true)
 for i,v in ipairs(rows) do
  local no=v.no or not v.loose and rack or nil
  r.rows[i]={id=v.id,name=v.name,word=v.word,price=v.price,no=no,loose=v.loose}
 end
 for _,v in ipairs(rows) do
  if v.id=="rails" then r.note="The rail diagonals are "..math.max(4,math.min(38,math.ceil(v.n*.6))).." mm apart." end
 end
 return r
end

local function shallow(t)
 if not t then return end
 local out={}
 for k,v in pairs(t) do out[k]=v end
 return out
end
local kept={"damage420","impact410","preImpact170","mountSeat170","core170","takeoffs500","shapes350"}
local function mend(s,d,row)
 local F=crash()
 local a=d.vehicle600
 if row.id=="support" then F.done(d,"support");return end
 if row.id=="rails" then F.done(d,"frame");F.done(d,"part_barstow_subframe_F");return end
 if row.id=="shell" then F.done(d,"part_barstow_body");return end
 local it=row.it
 if row.loose then
  local off=a.takeoffs500 and a.takeoffs500[it.sku]
  if off then
   -- Broken window glass travels with the door and is not Shane's trade.
   local _,glass=C.pane(off.block)
   a.takeoffs500[it.sku]=glass and {block=glass} or nil
   if not next(a.takeoffs500) then a.takeoffs500=nil end
  end
  if a.impact410 and a.impact410[it.key]==it.id then
   a.impact410[it.key]=nil
   if not next(a.impact410) then a.impact410=nil end
  end
 else F.done(d,it.key) end
 if a.shapes350 then a.shapes350[it.sku]=nil;if not next(a.shapes350) then a.shapes350=nil end end
 if s.cages350 then s.cages350[it.sku]=nil end
end
function M.hire(s,d,quote,save,picks)
 local info=M.status(s,d)
 if info.survey then
  remember(d)
  return true,"Shane’s Frames • Measured",true
 end
 if not info.rows then return false,info.text end
 if info.why then return false,info.why end
 if type(picks)~="table" or #picks==0 then return false,"Tick at least one line first." end
 local find,shown={},{}
 for _,r in ipairs(list(d)) do find[r.id]=r end
 for _,r in ipairs(info.rows) do shown[r.id]=r end
 local total,jobs,rack=0,{},false
 for i=1,#picks do
  local id=picks[i]
  local r=find[id]
  if not r then return false,"That has changed. Look at the list again." end
  if shown[id].no then return false,r.name..": "..shown[id].no end
  find[id]=nil
  total=total+r.price;jobs[i]=r
  rack=rack or not r.loose
 end
 if total~=quote then return false,"The price has changed. Look at the list again." end
 local a,b=d.vehicle600,d.business
 if b.economy and b.cash<total then return false,"Insufficient funds." end
 -- Only whole entries are removed, so shallow copies are a complete undo.
 local was={}
 for _,k in ipairs(kept) do was[k]=type(a[k])=="table" and shallow(a[k]) or a[k] end
 local cash,journal,basis=b.cash,deepcopy(b.journal),d.core320 and d.core320.parts
 local prior,changed,cages=s.refinish410,s.coachChanged,shallow(s.cages350)
 local function rollback()
  for _,k in ipairs(kept) do a[k]=was[k] end
  s.refinish410,s.coachChanged,s.cages350=prior,changed,cages
  b.cash,b.journal=cash,journal
  if d.core320 then d.core320.parts=basis end
 end
 for _,r in ipairs(jobs) do mend(s,d,r) end
 local what=#jobs==1 and jobs[1].name:lower() or #jobs.." repairs"
 shadetree_business.post700(d,b,"Shane’s Frames • "..what,-total)
 s.refinish410=true;s.coachChanged=true
 if not save() then rollback();return false,"Save failed • no charge" end
 if rack and not shadetree_workshop.straighten410(s) then
  rollback();save()
  return false,"Unable to place car on rack • charge reversed"
 end
 remember(d)
 return true,"Shane’s Frames • "..what:sub(1,1):upper()..what:sub(2).." done"..(total>0 and " • $"..total or "")
end
return M
