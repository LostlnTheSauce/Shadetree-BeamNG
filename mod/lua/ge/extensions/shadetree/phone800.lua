-- Shadetree 0.8.0 phone. Read-only view of the shop save: clock, account,
-- mail, MotorMart and what is due. Reading never writes, so machine700 and
-- career700 are read from their records or their own read-only rows, never
-- through valid() or busy(), which settle state. Listing ids are MotorMart
-- row indices for shadetree_ownership600.buy(d,id,1).
local M={}
local floor,max,fmt=math.floor,math.max,string.format
local WEEK,DAY=10080,1440
local RACE,NIGHT=4*1440+18*60,4*60 -- Friday 18:00 at Alder, four hours
local DAYS={"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"}
local SHORT={"Mon","Tue","Wed","Thu","Fri","Sat","Sun"}
local CONTACTS={
 {name="Earl's Parts & Machine",detail="Parts counter   /   open six to six"},
 {name="Machine shop",detail="Block, heads and crank work   /   courier or drop-off"},
 {name="MotorMart",detail="Private sellers   /   inspect before you pay"},
 {name="Rita Vance",detail="High Desert Credit Union   /   small business loans",career=true},
 {name="Barstow Owners Club",detail="Friday lights at Alder from six",career=true},
 {name="Marv Delgado",detail="Next door   /   knew Uncle Vic",slot=8},
 {name="Hector Ruiz",detail="MotorMart regular",slot=9}}

local function now(d) return shadetree_clock600 and shadetree_clock600.minutes(d) or 0 end
local function hm(m) return fmt("%02d:%02d",floor(m/60)%24,m%60) end
local function stamp(m) return SHORT[floor(m/DAY)%7+1].." "..hm(m) end
local function wait(n)
 if n<60 then return fmt("in %d min",n) end
 if n<DAY then return fmt("in %dh %02dm",floor(n/60),n%60) end
 return fmt("in %.1f days",n/DAY)
end
local function biz(d)
 local b=type(d)=="table" and d.business
 return type(b)=="table" and b or nil
end
local function safe(fn,...)
 local ok,v=pcall(fn,...)
 if ok then return v end
end
local function panels(d)
 local v=type(d)=="table" and d.vehicle600
 return type(v)=="table" and type(v.orders)=="table" and v.orders or {}
end
local function label(o)
 local C=shadetree_coach600
 local it=C and C.items and C.items[o.i]
 return it and it.label or "Body parts"
end
local function order(d)
 local m=type(d)=="table" and d.machine700
 return type(m)=="table" and type(m.order)=="table" and type(m.order.jobs)=="table" and m.order or nil
end
-- Next Friday race night still to finish, and whether it is on now.
local function race(t)
 local s=floor(t/WEEK)*WEEK+RACE
 if t>=s+NIGHT then s=s+WEEK end
 return s,t>=s
end
local function mailbox(d)
 if not shadetree_career700 or not biz(d) or not d.business.career700 then return {} end
 return safe(shadetree_career700.rows,d,3) or {}
end

-- Payload -------------------------------------------------------------------
local function messages(d)
 local out=shadetree_club900 and shadetree_club900.messages(d) or {}
 -- Wes keeps texting about the last race until you line up again.
 local wes=shadetree_racing and shadetree_racing.talk and shadetree_racing.talk(d)
 if wes then table.insert(out,1,{from="Wes",text=wes.text.."\nOther lane is yours whenever you want it.",time=""}) end
 local visit=shadetree_career500 and shadetree_career500.visit290 and shadetree_career500.visit290(d)
 if visit then table.insert(out,1,{from=visit.name,text=visit.complaint.."  "..visit.action,time="$"..visit.quote}) end
 -- Letters to the shop. The ones that want an answer get it here.
 local mail=shadetree_career500 and biz(d) and safe(shadetree_career500.rows,d,6) or {}
 for i=2,#mail do
  local r=mail[i]
  local subject,status=tostring(r.spec):match("^(.-)%s+/%s+(%a+)$")
  local open=(status=="New" or status=="Read" and r.action~="Filed") and r.action or nil
  out[#out+1]={from=r.name,text=(subject and subject..": " or "")..table.concat(r.lines or {r.tip},"\n"),time=status or "",verb184=open,id184=open and i or nil}
 end
 local rows=mailbox(d)
 for i=2,#rows do
  local r=rows[i]
  local subject,status=tostring(r.spec):match("^(.-)%s+/%s+(%a+)$")
  out[#out+1]={from=r.name,text=(subject and subject..": " or "")..table.concat(r.lines or {r.tip},"\n"),time=status or ""}
 end
 local m=type(d)=="table" and type(d.machine700)=="table" and d.machine700
 for i,v in ipairs(m and type(m.log)=="table" and m.log or {}) do
  if i>3 then break end
  local at,msg=tostring(v):match("^(%a+ %d+:%d+)%s+/%s+(.+)$")
  out[#out+1]={from="Machine shop",text=msg or v,time=at or ""}
 end
 return out
end
local function bank(b)
 local out={}
 for i,v in ipairs(b and type(b.journal)=="table" and b.journal or {}) do
  if i>12 then break end
  local n=tostring(v.spec):match("([%+%-]%d+) USD")
  local amount=n and ((tonumber(n)<0 and "-$" or "+$")..math.abs(tonumber(n))) or "Sandbox"
  out[#out+1]={label=v.name,amount=amount}
 end
 return out
end
local function listings(d)
 local out={}
 if not shadetree_ownership600 then return out end
 for i,r in ipairs(safe(shadetree_ownership600.rows,d,1) or {}) do
  if i>1 and r.action~=nil and not tostring(r.name):find("^Look closer") then
   local lines=r.lines or {}
   local detail=r.spec..(lines[3] and "   /   "..lines[3] or "")
   out[#out+1]={title=r.name,price=r.price,detail=r.action=="Sold" and "Sold   /   "..detail or detail,id=i}
  end
 end
 return out
end
local function events(d,b)
 local out={}
 local t=now(d)
 local s,on=race(t)
 out[#out+1]={title="Race night at Alder",detail=on and "On now   /   until "..hm(s+NIGHT) or "Friday 18:00   /   "..wait(s-t)}
 for _,o in ipairs(panels(d)) do
  if type(o)=="table" and type(o.at)=="number" then
   out[#out+1]={title="Delivery   /   "..label(o),detail=o.at<=t and "Arrived   /   body carton beside the pallet" or "Due "..stamp(o.at).."   /   "..wait(o.at-t)}
  end
 end
 local o=order(d)
 if o then
  local last=o.jobs[#o.jobs]
  local detail
  if o.back then detail=o.back<=t and "Courier delivered" or "Courier due "..stamp(o.back)
  elseif type(last)=="table" and type(last.at)=="number" then
   detail=last.at<=t and "Ready for pickup" or "Ready "..stamp(last.at).."   /   "..wait(last.at-t)
  end
  out[#out+1]={title="Machine shop work order",detail=detail or "In the shop"}
 end
 local c=b and type(b.career700)=="table" and b.career700
 if c and type(c.week)=="number" and (tonumber(c.debt) or 0)>0 then
  out[#out+1]={title="Loan payment",detail="Monday 00:00   /   "..wait(max(0,(c.week+1)*WEEK-t))}
 end
 if shadetree_salvage700 then
  out[#out+1]={title="Pick-n-Pull new rows",detail="Monday 00:00   /   "..wait((floor(t/WEEK)+1)*WEEK-t)}
 end
 return out
end
local function contacts(b)
 local out={}
 local slot=b and b.careerSlot
 local career=b and type(b.career700)=="table"
 for _,c in ipairs(CONTACTS) do
  if (not c.career or career) and (not c.slot or (career and c.slot==slot)) then out[#out+1]={name=c.name,detail=c.detail} end
 end
 return out
end
function M.payload(d)
 local b=biz(d)
 local t=now(d)
 return {time=hm(t),day=DAYS[floor(t/DAY)%7+1],
  cash=b and (b.economy and "$"..tostring(b.cash) or "Sandbox") or "",
  messages=safe(messages,d) or {},bank=bank(b),listings=listings(d),
  events=safe(events,d,b) or {},contacts=contacts(b)}
end

-- Notifications ---------------------------------------------------------------
-- Session only. A new save, or the first poll, primes without a message.
local seen,last,queue=nil,nil,{}
local function snapshot(d)
 local t=now(d)
 local s={day=floor(t/DAY),race=select(2,race(t)),panels=0,jobs=0,back=false,mail=0}
 for _,o in ipairs(panels(d)) do if type(o)=="table" and type(o.at)=="number" and o.at<=t then s.panels=s.panels+1;s.panel=label(o) end end
 local o=order(d)
 if o then
  for _,j in ipairs(o.jobs) do if type(j)=="table" and type(j.at)=="number" and j.at<=t then s.jobs=s.jobs+1 end end
  s.total=#o.jobs
  s.back=type(o.back)=="number" and o.back<=t
 end
 local rows=mailbox(d)
 s.mail=tonumber(rows[1] and tostring(rows[1].spec):match("^(%d+) new")) or 0
 s.new={}
 for i=2,#rows do
  local r=rows[i]
  if tostring(r.spec):find("New$") then
   local key=r.name.."/"..r.spec
   s.new[key]=true
   if last and not last.new[key] then s.from=r.name end
  end
 end
 return s
end
local function push(text)
 queue[#queue+1]=text
 if #queue>8 then table.remove(queue,1) end
end
function M.notify(d)
 if type(d)~="table" then return end
 local s=safe(snapshot,d)
 if not s then return end
 if seen~=d or not last then seen,last,queue=d,s,{};return end
 if s.day>last.day then push("Good morning   /   "..DAYS[s.day%7+1]) end
 if s.race and not last.race then push("Race night at Alder is on until 22:00") end
 if s.panels>last.panels then push("Delivery   /   "..(s.panel or "Body parts").." ready in bay 2") end
 if s.jobs>last.jobs then push(s.jobs==s.total and "Machine shop   /   work order ready" or "Machine shop   /   job finished") end
 if s.back and not last.back then push("Courier   /   machined parts delivered") end
 if s.from then push("Mail   /   new letter from "..(s.from or "the shop")) end
 last=s
 return table.remove(queue,1)
end
function M.onClientEndMission() seen,last,queue=nil,nil,{} end
return M
