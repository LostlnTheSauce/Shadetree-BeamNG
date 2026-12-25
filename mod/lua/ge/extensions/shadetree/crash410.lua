-- Crash assessment belongs to the project, never a customer car or the tow rig.
local M={}
local panels={hood="hood",trunk="deck lid",door_L="left door",door_R="right door",fender_L="left fender",fender_R="right fender",
 bumper_F="front bumper",bumper_R="rear bumper",grille="grille",glass_F="windshield",glass_R="back glass"}
local corners={"front left","front right","rear left","rear right"}
local gear={}
for i=1,4 do
 for _,k in ipairs(i<3 and {"hub","shock","disc"} or {"rearHub","rearShock","drum"}) do gear[k..i]=i end
end
local function state(d) return d and d.vehicle600 and d.vehicle600.impact410 end
local function validJob(k,n)
 return type(n)=="number" and n>=1 and n%1==0 and (k=="frame" and n<=100 or panels[k] and n<=10 or (gear[k] or k=="cooling") and n<=10)
end
-- One request per save or garage arrival. Nothing polls the node graph per frame.
local token,requests=0,{}
local function validBlocks(t)
 if type(t)~="table" then return false end
 local n=0
 for k,x in pairs(t) do
  if type(k)~="string" or not k:match("^[%w_]+$") or #k>180 or type(x)~="string" then return false end
  n=n+#x
  if n>6000000 then return false end
 end
 return true
end
function M.valid(d)
 local a=d and d.vehicle600
 if a and (type(a)~="table" or a.damage420~=nil and not validBlocks(a.damage420)) then return false end
 local x=state(d)
 if x==nil then return true end
 if type(x)~="table" then return false end
 for k,n in pairs(x) do if not validJob(k,n) then return false end end
 return true
end
function M.request420(v,fn)
 token=token+1
 requests[token]={id=v:getID(),fn=fn,ttl=5}
 v:queueLuaCommand("require('shadetreeDamage420').send("..token..")")
 return token
end
function M.cancel420(t) requests[t]=nil end
function M.sample420(id,t,blocks,hits)
 local call=requests[t]
 if not call or call.id~=id then return end
 requests[t]=nil
 if validBlocks(blocks) and type(hits)=="table" then call.fn(blocks,hits) else call.fn(nil) end
end
function M.onUpdate(dt)
 if not next(requests) then return end
 for id,call in pairs(requests) do
  call.ttl=call.ttl-dt
  if call.ttl<=0 then requests[id]=nil;call.fn(nil) end
 end
end
function M.onClientEndMission() requests={} end
-- A captured rail block represents actual deformation, even if few
-- beams yielded or the car was saved away from the workshop. Give these
-- a minimum on-site quote. Keep raw hit-only scans on the stricter rule.
local function rails420(a)
 if a and a.damage420 and a.damage420.frame and not (a.impact410 and a.impact410.frame) then
  a.impact410=a.impact410 or {}
  a.impact410.frame=1
 end
end
function M.keep420(d,blocks)
 if not validBlocks(blocks) then return false end
 local a=d.vehicle600 or {}
 if not next(blocks) and not a.damage420 then return false end
 d.vehicle600=a
 a.damage420=next(blocks) and blocks or nil
 rails420(a)
 return true
end
function M.restore420(v,d)
 local a=d and d.vehicle600
 local blocks=a and a.damage420
 if not v or not blocks or not validBlocks(blocks) then return end
 local use={}
 for k,value in pairs(blocks) do
  if not panels[k] or not a.panels or (a.panels[k] or 0)>0 and (not a.impact410 or not a.impact410[k] or a.impact410[k]==a.panels[k]) then
   use[k]=value
  end
 end
 if next(use) then
  v:queueLuaCommand("require('shadetreeDamage420').restore("..serialize(use)..")")
 end
end
function M.scan(s,v)
 if not s or not s.centre or s.truck700 or s.primary1000 or s.transfer or not v or not s.data.business then return end
 local d=s.data
 s.scan420=M.request420(v,function(blocks,hits)
  s.scan420=nil
  if shadetree_workshop.input800()~=s or s.data~=d then return end
  if not blocks then ui_message("Damage scan failed. Keep the car here.",5,"stgCrash");return end
  local changed=M.keep420(d,blocks)
  -- One yielded bumper support can put a whole corner out of line.
  for _,k in ipairs({"bumper_F","bumper_R","fender_L","fender_R","glass_F","glass_R","grille"}) do
   if blocks[k] then hits[k]=math.max(hits[k] or 0,3) end
  end
  local found=M.apply(s,hits)
  if changed or found then
   local ok=shadetree_workshop.save800()
   if not ok then ui_message("Impact record could not be saved",6,"stgCrash")
   elseif found then ui_message("That was a hard hit",6,"stgCrash") end
  end
 end)
end
function M.apply(s,hits)
 local d=s.data
 local x=state(d) or {}
 local a=shadetree_coach600.ensure(d)
 local touched=false
 for key,count in pairs(hits) do
  if type(count)=="number" and count>=((key=="frame" and 5) or (key=="glass_F" or key=="glass_R") and 2 or 3) and count%1==0 then
   if key=="frame" then
    local n=math.min(count,100)
    if n>(x.frame or 0) then x.frame=n;touched=true end
   elseif not x[key] and panels[key] and (a.panels[key] or 0)>0 then
    x[key]=a.panels[key];touched=true
   elseif not x[key] and gear[key] then
    local r=shadetree_running600.ensure(d)
    local id=r.parts[key] or 0
    if id>0 then
     r.wear[key..":"..id]=100
     r.revision=(r.revision+1)%1000000000
     x[key]=id;touched=true
    end
   elseif key=="cooling" and not x.cooling and d.systems and d.systems.fitted.radiator>0 then
    x.cooling=d.systems.fitted.radiator;d.bottom.coolant=0;touched=true
   end
  end
 end
 if touched then
  a.impact410=x
  if shadetree_coach600.snapshot410 then shadetree_coach600.snapshot410(s,a,x) end
 end
 return touched
end
function M.damaged(d,key,id)
 local x=state(d)
 return x and x[key] and (not id or x[key]==id)
end
function M.done(d,key)
 local x=state(d)
 if not x or not x[key] then return end
 local native=d.vehicle600.damage420
 if native then
  native[key]=nil
  if not next(native) then d.vehicle600.damage420=nil end
 end
 x[key]=nil
 if not next(x) then d.vehicle600.impact410=nil end
 local s=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 if s and s.data==d and key~="frame" then s.refinish410=true end
end
function M.fitted(d)
 local x=state(d)
 local r=d.vehicle600 and d.vehicle600.running
 if not x or not r then return end
 for k in pairs(x) do
  if gear[k] and r.parts[k]>0 and not r.loose[k] and (r.wear[k..":"..r.parts[k]] or 0)<100 then M.done(d,k) end
 end
end
local function available(s,d)
 if not s or s.primary1000 or s.data~=d or s.transfer or not s.centre or s.truck700 then return "Return the car to its bay first." end
 if s.liftBase or s.lifting or s.settling or s.under and s.under.lift then return "Lower the car and clear the stands first." end
 if s.carry or s.hand or s.grip10 or s.held1000 or s.hoist140 or s.under and s.under.hand or s.coach and s.coach.held or s.fluids1000 and s.fluids1000.held then return "Set down the part first." end
 if not gameplay_walk.isWalking() then return "Step out of the car first." end
 local car=scenetree.findObjectById(s.id)
 if not car or car:getVelocity():length()>.25 then return "Wait for the car to stop." end
end
-- Bent rails are found with a string and a tape, not by a phone. Shane pulls
-- the diagonals for free and only then can quote.
local strung=setmetatable({},{__mode="k"})
function M.status(s,d)
 rails420(d and d.vehicle600)
 local x=state(d)
 local r={text="Shane can string the rails and measure the diagonals. No charge."}
 if not strung[d] or strung[d].frame~=(x and x.frame or 0) then
  local why=available(s,d)
  if why then r.text=r.text.." "..why else r.price,r.action=0,"Measure the rails" end
  return r
 end
 if x and x.frame then
  local price=d.business.economy and math.min(900,200+math.ceil(x.frame/5)*35) or 0
  local why=available(s,d)
  if not why and d.business.cash<price then why="Insufficient funds." end
  r.text="The diagonals are "..math.max(4,math.min(38,math.ceil(x.frame*.6))).." mm apart. A pull costs $"..price..". "..(why or "On-site pull. Parts and glass are your job.")
  if not why then r.price=price end
 else r.text="The diagonals match. The rails are straight." end
 return r
end
function M.hire(s,d,quote,save)
 local info=M.status(s,d)
 if not info.price or info.price~=quote then return false,info.text end
 if info.action then
  local n=state(d)
  strung[d]={frame=n and n.frame or 0}
  return true,"Shane’s Frames • "..M.status(s,d).text
 end
 local b=d.business
 local x=state(d)
 local frame,cash,journal,basis=x.frame,b.cash,deepcopy(b.journal),d.core320 and d.core320.parts
 local original=d.vehicle600.damage420 and deepcopy(d.vehicle600.damage420)
 M.done(d,"frame")
 shadetree_business.post700(d,b,"Shane’s Frames • rail straightening",-quote)
 local function rollback()
  d.vehicle600.damage420=original
  x.frame=frame;d.vehicle600.impact410=x
  b.cash,b.journal=cash,journal
  if d.core320 then d.core320.parts=basis end
 end
 if not save() then rollback();return false,"Save failed • no charge" end
 local ok=shadetree_workshop.straighten410(s)
 if not ok then rollback();save();return false,"Unable to place car on rack • charge reversed" end
 return true,"Shane’s Frames • rails pulled. Check remaining parts before driving."
end
return M
