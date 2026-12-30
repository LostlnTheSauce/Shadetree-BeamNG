-- Crash assessment belongs to the project, never a customer car or the tow rig.
local M={}
local C=extensions and require("stgCrash170") or dofile("mod/lua/common/stgCrash170.lua")
local K=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
M.cond180=K
local inspect,upgrade
local live=setmetatable({},{__mode="k"})
local structure={support=true,pan=true,mounts=true,transmission=true,exhaust=true,tank=true,fan=true,alt=true,battery=true}
for i=1,4 do structure["wheel"..i]=true end
local panels={hood="hood",trunk="deck lid",door_L="left door",door_R="right door",fender_L="left fender",fender_R="right fender",
 bumper_F="front bumper",bumper_R="rear bumper",grille="grille",glass_F="windshield",glass_R="back glass",taillight_L="left tail lamp",taillight_R="right tail lamp",
 quarterglass_L="left quarter glass",quarterglass_R="right quarter glass",brace_FL="left fender brace",brace_FR="right fender brace",
 doorglass_L="left door glass",doorglass_R="right door glass"}
-- These records live with the unit that was hit, see stgCond180.
-- Nothing on this car can replace the last three, so they never break.
local spared={transmission=true,exhaust=true,tank=true}
local units={pan={"pan"},alt={"alt"},fan={"fan"},battery={"battery"},cooling={"cooling"},mounts={"mountL","mountR"}}
local corners={"front left","front right","rear left","rear right"}
local gear={}
for i=1,4 do
 for _,k in ipairs(i<3 and {"hub","shock","disc","upper","lower","tie","spring"} or {"rearHub","rearShock","drum","leaf"}) do gear[k..i]=i end
end
local function severe(d,k)
 local n=0
 for _,what in ipairs(units[k]) do
  local key=K.seat(d,what)
  n=math.max(n,key and K.hurt(d,key) or 0)
 end
 return n
end
local function state(d) return d and d.vehicle600 and d.vehicle600.impact410 end
local function validJob(k,n)
 return type(n)=="number" and n>=1 and n%1==0 and ((k=="frame" or structure[k]) and n<=100 or panels[k] and n<=10 or (gear[k] or k=="cooling") and n<=10)
end
-- Requests are vehicle-bound. Driving checks the sparse tracker only.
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
 if a and a.preImpact170~=nil then
  if type(a.preImpact170)~="table" then return false end
  for k,n in pairs(a.preImpact170) do
   if not (gear[k] or k=="cooling" or structure[k] and k:match("^wheel")) or type(n)~="number" or not (n>=0 and n<=100) then return false end
  end
 end
 if a and a.mountSeat170~=nil then
  if type(a.mountSeat170)~="table" then return false end
  for k,v in pairs(a.mountSeat170) do if (k~="1" and k~="2") or v~=true then return false end end
 end
 if a and a.core170~=nil and not (type(a.core170)=="number" and a.core170>0 and a.core170<=100) then return false end
 if type(d)=="table" and not K.valid(d) then return false end
 local x=state(d)
 if x==nil then return true end
 if type(x)~="table" then return false end
 for k,n in pairs(x) do if not validJob(k,n) then return false end end
 return true
end
function M.request420(v,fn,poll)
 token=token+1
 requests[token]={id=v:getID(),fn=fn,ttl=5}
 v:queueLuaCommand("require('shadetreeDamage420')."..(poll and "poll170" or "send").."("..token..")")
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
function M.onClientEndMission() requests={};C.clear();live=setmetatable({},{__mode="k"}) end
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
 upgrade(d)
 -- A native reset or wheel configuration change cannot fix a wreck. A
 -- serviced area is removed explicitly before the next rebuild.
 local nextBlocks={}
 for k,v in pairs(a.damage420 or {}) do nextBlocks[k]=v end
 for k,v in pairs(C.split(blocks)) do nextBlocks[k]=v end
 -- An older record of a section that is now read as straight would not match.
 if blocks.pose==nil and next(blocks) then nextBlocks.pose=nil end
 if not validBlocks(nextBlocks) then return false end
 a.damage420=next(nextBlocks) and nextBlocks or nil
 rails420(a)
 inspect(d,a)
 return true
end
function M.restore420(v,d)
 upgrade(d)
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
  local intact=use.support and severe(d,"cooling")==0
  v:queueLuaCommand("require('shadetreeDamage420').restore("..serialize(use)..(intact and ",true" or "")..")")
 end
end
function M.scan(s,v)
 if not s or not s.centre or s.truck700 or s.primary1000 or s.transfer or not v or not s.data.business then return end
 local d=s.data
 s.scan420=M.request420(v,function(blocks,hits)
  s.scan420=nil
  if shadetree_workshop.input800()~=s or s.data~=d then return end
  if not blocks then require("stgSay193").say("Damage scan failed. Keep the car here.",5,"stgCrash");return end
  local changed=M.keep420(d,blocks)
  -- One yielded bumper support can put a whole corner out of line.
  for _,k in ipairs({"bumper_F","bumper_R","fender_L","fender_R","glass_F","glass_R","grille"}) do
   if blocks[k] then hits[k]=math.max(hits[k] or 0,3) end
  end
  local found=M.apply(s,hits)
  local a=d.vehicle600
  if changed and a and a.impact410 and shadetree_coach600.snapshot410 then shadetree_coach600.snapshot410(s,a,a.impact410) end
  if changed or found then
   local ok=shadetree_workshop.save800()
   if not ok then require("stgSay193").say("Impact record could not be saved",6,"stgCrash")
   elseif found then require("stgSay193").say("That was a hard hit",6,"stgCrash") end
  end
 end)
end
function M.apply(s,hits)
 local d=s.data
 K.migrate(d)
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
   elseif gear[key] then
    local r=shadetree_running600.ensure(d)
    local id=r.parts[key] or 0
    if id>0 then
     -- Something that let go is scrap. Something that only bent still
     -- carries the car, badly, until it is replaced or hit again.
     local _,snapped=C.read(key,a.damage420 and a.damage420[key])
     local was=r.wear[key..":"..id] or 0
     local now=((snapped or 0)>0 or not snapped and count>=6) and 100 or math.max(was,80)
     if x[key]~=id or now>was then
      a.preImpact170=a.preImpact170 or {}
      if x[key]~=id then a.preImpact170[key]=was end
      r.wear[key..":"..id]=now
      r.revision=(r.revision+1)%1000000000
      x[key]=id;touched=true
     end
    end
   elseif key=="cooling" then
    if M.core170(d,a,x,math.min(100,10+count*4)) then touched=true end
   elseif units[key] then
    -- Only a count of yielded beams, with no shape to judge it by.
    if M.hit180(d,key,math.min(K.SPLIT-1,10+count*4)) then touched=true end
   elseif key:match("^wheel%d$") then
    if M.hit180(d,key,math.min(100,10+count*4)) then touched=true end
   elseif structure[key] and not spared[key] and not x[key] then
    x[key]=math.min(100,10+count*4);touched=true
   end
  end
 end
 if touched then
  if next(x) then a.impact410=x end
  if next(x) and s.centre and shadetree_coach600.snapshot410 then shadetree_coach600.snapshot410(s,a,x) end
 end
 return touched
end
-- Mark the unit fitted at that place. A split needs a real tear, a dent is
-- permanent too but the part goes on working.
function M.hit180(d,key,n)
 local changed=false
 local i=tonumber(key:match("^wheel(%d)$"))
 if i then
  local c=d.business and d.business.car500
  if not c or (c.wheels[i] or 0)==0 then return false end
  local k=tostring(i)
  if n<=(c.hurt180 and c.hurt180[k] or 0) then return false end
  c.hurt180=c.hurt180 or {}
  c.hurt180[k]=math.max(1,math.min(100,math.floor(n)))
  if n>=K.SPLIT and c.psi then c.psi[i]=12 end
  return true
 end
 for _,what in ipairs(units[key] or {}) do
  local unit=K.seat(d,what)
  if unit and K.hit(d,unit,n) then changed=true end
 end
 return changed
end
-- A bent core keeps its water. A torn one leaks, and the wear record that
-- feeds the gauge and the pressure tester goes with it.
function M.core170(d,a,x,n)
 local key=K.seat(d,"cooling")
 if not key or not K.hit(d,key,n) then return false end
 local cool=shadetree_systems and shadetree_systems.cool550
 local id=tonumber(key:sub(-1))
 if cool and n>=K.SPLIT then
  local before=cool.wear(d,"radiator",id)
  a.preImpact170=a.preImpact170 or {}
  if a.preImpact170.cooling==nil then a.preImpact170.cooling=before end
  cool.seed(d,"radiator",math.max(before,math.floor(48+.52*n)),id)
 end
 return true
end
-- Compare front carrier points to their rest positions relative to b3r.
-- Ratios alone cannot distinguish a corner folded back toward the battery
-- from a similar-looking break that peeled the support forward.
local function contact(d,scores,cross,rows)
 local ok,t=pcall(jsonDecode,rows)
 if not ok or type(t)~="table" or type(t.shape)~="table" then return end
 local function aft(node,depth)
  local p=t.shape["barstow_radsupport/"..node]
  local y=type(p)=="table" and p[2]
  return type(y)=="number" and y< -1 and y> -3 and y+depth+.1 or 0
 end
 local middle=math.max(aft("ra1",1.99),aft("ra3",1.99))
 local left=math.max(aft("ra1l",1.99),aft("ra3l",1.99))
 local right=math.max(aft("ra1r",1.99),aft("ra1rr",2.03),aft("ra3rr",2.03))
 local inCar=not d.service or d.service.stage=="vehicle"
 -- Parts behind the carrier are only touched once it has closed the gap to
 -- them. First contact marks a part, a few centimetres more breaks it.
 local function reach(k,gap,depth)
  if depth>gap then scores[k]=math.min(100,math.floor(30+500*(depth-gap))) end
 end
 if inCar then
  reach("fan",.17,middle)
  reach("alt",.24,left)
 end
 reach("battery",.18,right)
 return middle>.12
end
local checked=setmetatable({},{__mode="k"})
inspect=function(d,a)
 K.migrate(d)
 checked[a]=a.damage420 or false
 if not a.damage420 then return end
 local x=a.impact410 or {}
 local scores,counts={},{}
 local cross=0
 for k,v in pairs(a.damage420) do
  local n,b,bent,intrusion=C.read(k,v)
  if n and n>0 then
   scores[k]=n
   if k=="support" then cross=intrusion end
   if panels[k] or gear[k] or k=="frame" then
    if b>0 or not gear[k] or bent>=3 then counts[k]=math.max(3,b*2+bent) end
   end
  end
  -- Door glass is stored with its door but breaks and is replaced alone.
  local side=n and k:match("^door_([LR])$")
  if side then
   local cracked=C.cracked(v)
   if cracked>0 then counts["doorglass_"..side]=math.max(3,cracked*2) end
   -- Older saves blamed the door for a broken window.
   if n==0 and x[k] then
    x[k]=nil
    if a.shapes350 and a.panels then a.shapes350[k..(a.panels[k] or 0)]=nil end
   end
  end
 end
 local support=scores.support or 0
 -- A superficial wrinkle is independent of the radiator. Actual intrusion
 -- into a crushed carrier can puncture the core even on a native shell
 -- whose only radiator damage groups are in the support itself.
 -- Suspension settling and JSON round-trips can change the measured
 -- contour slightly. Only trigger collateral on the first crush or a
 -- clearly worse impact. A previously repaired unit stays repaired.
 local previous=x.support or 0
 local fresh=support>=68 and (previous<68 or support>=previous+18)
 local induced=fresh and (contact(d,scores,cross,a.damage420.support) or cross>=.08)
 local n=induced and math.floor(support*.72) or nil
 if scores.cooling then
  local _,torn=C.read("cooling",a.damage420.cooling)
  n=math.max(n or 0,(torn or 0)>0 and math.max(scores.cooling,K.SPLIT) or math.min(scores.cooling,K.SPLIT-1))
 end
 if n then M.core170(d,a,x,n) end
 for k,value in pairs(scores) do
  local i=tonumber(k:match("^wheel(%d)$"))
  if units[k] and k~="cooling" then
   -- Bent metal alone is a dent, however far it moved. A split takes a tear.
   local _,torn=C.read(k,a.damage420[k])
   if torn==0 and value>=K.SPLIT then value=K.SPLIT-1 elseif torn and torn>0 then value=math.max(value,K.SPLIT) end
   if (k=="pan" or k=="mounts") and d.service and d.service.stage~="vehicle" then value=0 end
   if value>0 then M.hit180(d,k,value) end
  elseif structure[k] and not spared[k] and (i and M.hit180(d,k,value) or not i and value>(x[k] or 0)) then
   if not i then x[k]=value end
   local c=i and d.business and d.business.car500
   if c and c.wheels[i]>0 then
    a.preImpact170=a.preImpact170 or {}
    a.preImpact170[k]=a.preImpact170[k] or c.wear[i]
    c.wear[i]=math.max(c.wear[i],math.min(100,value+25))
   end
  end
 end
 if next(x) then a.impact410=x end
 if next(counts) and a.panels and d.business and shadetree_coach600 then M.apply({data=d},counts) end
end
upgrade=function(d)
 local a=d and d.vehicle600
 if a then
  K.migrate(d)
  -- The engine took its pan and mounts along. The marks are on those parts.
  local t=a.damage420
  if t and d.service and d.service.stage~="vehicle" and (t.pan or t.mounts) then
   t.pan,t.mounts=nil,nil
   a.damage420=C.trim(t)
  end
 end
 if not a or checked[a]==(a.damage420 or false) then return end
 if a.damage420 and validBlocks(a.damage420) then
  local old=a.damage420
  local split=C.split(old)
  if split~=old and validBlocks(split) then
   a.damage420=split
  end
  rails420(a)
 end
 inspect(d,a)
end

-- The native car reports oil or coolant leaving a real hole.
function M.native170(d,panRate,radRate)
 local a=d and d.vehicle600
 if not a then return false end
 upgrade(d)
 local changed=false
 if (panRate or 0)>0 and d.bottom and d.bottom.pan and (not d.service or d.service.stage=="vehicle") then changed=M.hit180(d,"pan",K.SPLIT) end
 if (radRate or 0)>0 and severe(d,"cooling")<K.SPLIT then changed=M.core170(d,a,a.impact410 or {},K.SPLIT) or changed end
 return changed
end
function M.leaks170(d)
 upgrade(d)
 if not d or not d.vehicle600 then return 0,0 end
 local pan=d.bottom and d.bottom.pan and (not d.service or d.service.stage=="vehicle") and K.flow(severe(d,"pan"))
 local core=K.flow(severe(d,"cooling"))
 return pan and .0008+.014*pan^2 or 0,core and .0015+.032*core^2 or 0
end

-- A fresh vehicle may have inherited the original ID. Check the captured
-- record and request token, and ignore replies after a service operation.
function M.live170(s,v,dt)
 local d=s and s.data
 if not d or not d.vehicle600 or s.truck700 or s.primary1000 or s.transfer or s.refinish410 or not v or v:getID()~=s.id then return false end
 upgrade(d)
 local w=live[d]
 if not w or w.id~=s.id then
  if w and w.token then M.cancel420(w.token) end
  w={id=s.id,delay=0};live[d]=w
 end
 w.delay=w.delay-(dt or 0)
 if w.delay<=0 and not w.token then
  w.delay=.32
  w.token=M.request420(v,function(blocks,hits)
   w.token=nil
   if live[d]~=w or s.data~=d or s.refinish410 or not blocks or not next(blocks) then return end
   local changed=M.keep420(d,blocks)
   if M.apply({data=d},hits) or changed then w.dirty=true end
  end,true)
 end
 local dirty=w.dirty;w.dirty=nil
 return dirty==true
end
function M.severity170(d,key)
 upgrade(d)
 local x=state(d)
 if units[key] then return d and severe(d,key) or 0 end
 local i=key:match("^wheel(%d)$")
 if i then
  local c=d and d.business and d.business.car500
  return c and c.hurt180 and c.hurt180[i] or 0
 end
 local n=x and x[key]
 if n and (structure[key] or key=="frame") then return n end
 local t=d and d.vehicle600 and d.vehicle600.damage420
 return t and t[key] and C.read(key,t[key]) or n and 100 or 0
end
local function name(k)
 if gear[k] or k:match("^wheel[1-4]$") then
  local i=tonumber(k:sub(-1))
  local part=(k:match("^rear(%a+)") or k:match("^(%a+)")):lower()
  return corners[i].." "..(({lower="lower arm",upper="upper arm",tie="tie rod",leaf="leaf spring"})[part] or part)
 end
 return (C.names[k] or panels[k] or k:gsub("^part_barstow_",""):gsub("_"," "))
end
function M.report170(d)
 upgrade(d)
 local a=d and d.vehicle600 or {}
 local list,keys={},{}
 for k in pairs(a.impact410 or {}) do keys[k]=true end
 for k in pairs(a.damage420 or {}) do if k~="pose" then keys[k]=true end end
 for k in pairs(units) do if severe(d,k)>0 then keys[k]=true end end
 for i=1,4 do if M.severity170(d,"wheel"..i)>0 then keys["wheel"..i]=true end end
 for k in pairs(keys) do
  local _,b,bend=C.read(k,a.damage420 and a.damage420[k])
  local n=M.severity170(d,k)
  local text=name(k)
  list[#list+1]={key=k,name=text:sub(1,1):upper()..text:sub(2),severity=n,broken=b or 0,bent=bend or 0,pos=C.pos[k] or {0,0,.5}}
 end
 table.sort(list,function(a,b) if a.severity==b.severity then return a.key<b.key end return a.severity>b.severity end)
 return list
end
function M.damaged(d,key,id)
 if units[key] then
  K.migrate(d)
  local unit=K.seat(d,units[key][1])
  return (severe(d,key)>0 and (not id or unit=="radiator"..id)) or nil
 end
 if key:match("^wheel%d$") then return M.severity170(d,key)>0 or nil end
 local x=state(d)
 return x and x[key] and (not id or x[key]==id)
end
-- A part left the car. Drop the car's own record of its bent beams, which
-- the next rebuild would otherwise put on the replacement. What happened to
-- the part itself stays with the part.
function M.done(d,key)
 K.migrate(d)
 local x=state(d)
 local a=d.vehicle600
 if a and a.preImpact170 then
  a.preImpact170[key]=nil
  if not next(a.preImpact170) then a.preImpact170=nil end
 end
 if not a or not (x and x[key] or a.damage420 and a.damage420[key]) then return end
 local pending=live[d]
 if pending and pending.token then M.cancel420(pending.token);pending.token=nil end
 local native=a.damage420
 if native then
  local side,glass=key:match("^doorglass_([LR])$"),key:match("^door_[LR]$")
  if side then native["door_"..side]=C.pane(native["door_"..side])
  elseif glass then native[key]=select(2,C.pane(native[key]))
  else
   -- What is still bent was measured on the bent rails. Note how they lay.
   if key=="frame" and native.frame and native.pose then
    local ok,p=pcall(jsonDecode,native.pose)
    local fine,f=pcall(jsonDecode,native.frame)
    if ok and fine and type(p)=="table" and type(f)=="table" and type(f.shape)=="table" then p.rails=f.shape;native.pose=jsonEncode(p) end
   end
   native[key]=nil
  end
  d.vehicle600.damage420=C.trim(native)
 end
 if x then x[key]=nil end
 if x and not next(x) then d.vehicle600.impact410=nil end
 local s=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 if s and s.data==d and key~="frame" then s.refinish410=true end
end
-- Running gear keeps its wear with the piece. Once a corner is empty or holds
-- another one, the car's record of the old part's bent beams is spent.
function M.fitted(d)
 local a=d.vehicle600
 local r=a and a.running
 local x=state(d)
 if not r or not (x or a.damage420) then return end
 for k in pairs(gear) do
  local id=r.parts[k] or 0
  if x and x[k] and x[k]~=id or id==0 and a.damage420 and a.damage420[k] then
   M.done(d,k)
   x=state(d)
   if not (x or a.damage420) then return end
  end
 end
end
-- Clear collision damage only. Normal wear, fluids and loose take-offs are
-- never reset by a developer repair.
function M.repair170(d,key)
 upgrade(d)
 local a=d and d.vehicle600
 if not a or type(key)~="string" then return false,"No project selected" end
 local changed=false
 for _,row in ipairs(M.report170(d)) do
  local k=row.key
  if key=="all" or key==k then
   local x=a.impact410
   local before=a.preImpact170 and a.preImpact170[k]
   if before and x and x[k] then
    if gear[k] and a.running and a.running.parts[k]==x[k] then
     local r=a.running
     r.wear[k..":"..x[k]]=before
     if r.mounted090 and r.mounted090[k] then r.mounted090[k].hurt180=nil end
     r.revision=(r.revision+1)%1000000000
    end
   elseif before and k=="cooling" and severe(d,k)>0 and shadetree_systems and shadetree_systems.cool550 then
    shadetree_systems.cool550.seed(d,"radiator",before)
   elseif before and k:match("^wheel[1-4]$") and d.business and d.business.car500 then
    d.business.car500.wear[tonumber(k:sub(-1))]=before
   end
   if panels[k] and x and x[k] and a.shapes350 then a.shapes350[k..x[k]]=nil end
   for _,what in ipairs(units[k] or {}) do
    local unit=K.seat(d,what)
    if unit then K.set(d,unit,nil) end
   end
   local c=k:match("^wheel%d$") and d.business and d.business.car500
   if c and c.hurt180 then
    c.hurt180[k:sub(-1)]=nil
    if not next(c.hurt180) then c.hurt180=nil end
   end
   M.done(d,k)
   changed=true
  end
 end
 if key=="all" then a.damage420=nil end
 if not changed then return false,"No collision damage there" end
 local w=shadetree_workshop
 local s=w and w.input800 and w.input800()
 if s and s.data==d then s.refinish410=true;s.coachChanged=true;s.visualChange=true end
 return true,"Collision repair recorded. Body updates on vehicle rebuild."
end

-- Shane's Frames lives in shane180. These names stay for the phone.
local function shane()
 if not extensions and not shadetree_shane180 then shadetree_shane180=dofile("mod/lua/ge/extensions/shadetree/shane180.lua") end
 return shadetree_shane180
end
function M.refresh180(d) upgrade(d);rails420(d and d.vehicle600) end
function M.status(s,d) return shane().status(s,d) end
function M.hire(s,d,quote,save,picks) return shane().hire(s,d,quote,save,picks) end
return M
