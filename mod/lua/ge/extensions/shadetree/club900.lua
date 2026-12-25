-- Shadetree 0.9.0 Barstow Owners Club week. Optional weekly events on the
-- clock600 calendar. Objectives are judged only from records other modules
-- already saved: racing500 slips, the shop journal, history806 dyno bests,
-- career700 goals and rep500. Nothing is estimated or set by the player.
-- Everything lives in business.club900. nil means the club was never joined,
-- so legacy saves stay valid and every read below is safe on them.
--
-- Hooks for integration
--  M.rows(d) / M.buy(d,i)  laptop app. Rows 1-7 Monday..Sunday events: skip
--     to the day, sign in during its hours, claim once the objective is met.
--     Row 8 joins the club / turns events on and off (trophies are kept).
--     Rows 9-20 trophy case, buy pins or unpins (three pins max). buy only
--     mutates the save; the caller persists on true. A false return leaves
--     the save unchanged (clone + rollback).
--  M.update(d)  call after each save and whenever clock600.tick returns true.
--     Rolls the club week and latches trophies before bounded records
--     (24 slips) forget them. Returns an array of newly earned trophy names
--     for toasts, empty when nothing changed.
--  M.summary(d)  whiteboard array of {title,detail}. Read-only.
--  M.messages(d)  phone array of {from,text,time}, the phone800 message
--     shape. Read-only, so phone800 can merge it into payload.messages.
--  M.valid(d)  add into business.valid.
-- Signing in for Tue, Wed, Fri and Sat preselects the matching racing.lua
-- event through shadetree_racing.buy. Skipping uses shadetree_clock600.skip.
local M={}
local floor,min,max,fmt=math.floor,math.min,math.max,string.format
local WEEK,DAY,LIMIT,PINS=10080,1440,2147483647,3
local DAYS={"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"}
local SHORT={"Mon","Tue","Wed","Thu","Fri","Sat","Sun"}
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function words(s,n) return type(s)=="string" and #s<=n end
local function mark(ok,s) return (ok and "✓   " or "✗   ")..s end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end
local function biz(d)
 local b=type(d)=="table" and d.business
 return type(b)=="table" and b or nil
end
local function club(b) return b and type(b.club900)=="table" and b.club900 or nil end
local function now(d) return shadetree_clock600 and shadetree_clock600.minutes(d) or 0 end
local function stamp(d)
 if shadetree_clock600 then
  local ok,s=pcall(shadetree_clock600.label,d)
  if ok and type(s)=="string" then return s end
 end
 return os.date("%b %d %H:%M")
end
local function runs(b)
 local r=b and type(b.racing500)=="table" and b.racing500.runs
 return type(r)=="table" and r or {}
end
local function jlist(b) return b and type(b.journal)=="table" and b.journal or {} end
local function skey(v) return type(v)=="table" and (tostring(v.date).."|"..tostring(v.course).."|"..tostring(v.elapsed).."|"..tostring(v.kind)):sub(1,120) or "" end
local function jkey(v) return type(v)=="table" and (tostring(v.name).."|"..tostring(v.spec).."|"..tostring(v.tip)):sub(1,200) or "" end
-- Entries newer than the snapshot taken at sign-in, newest first.
local function since(list,stop,key)
 local out={}
 for i=1,#list do
  if key(list[i])==stop then break end
  out[#out+1]=list[i]
 end
 return out
end
local function amount(v) return type(v)=="table" and tonumber(tostring(v.spec):match("([%+%-]%d+) USD")) end
local function shopLine(x,sign)
 for _,v in ipairs(since(jlist(x.b),x.s.j,jkey)) do
  if type(v)=="table" and not tostring(v.name):find("^Club") then
   local n=amount(v)
   if n and n*sign>0 or not n and not x.b.economy then return true end
  end
 end
end
local function newRun(x,test)
 for _,v in ipairs(since(runs(x.b),x.s.s,skey)) do if type(v)=="table" and test(v) then return true end end
end

-- Events ----------------------------------------------------------------------
local EVENTS={
 {key="mon",name="Monday listings",host="Hector Ruiz",from=8,to=18,cash=50,rep=1,
  goal="Read the fresh MotorMart listings and bring home a car or parts",
  check=function(x) return shopLine(x,-1) end},
 {key="tue",name="Tuesday track day",host="Westline Fuel",from=9,to=17,mode=9,cash=120,rep=2,
  goal="Run a clean lap at West Coast raceway",
  check=function(x) return newRun(x,function(v) return v.kind=="lap" and v.valid==true end) end},
 {key="wed",name="Wednesday test & tune",host="Earl's Parts & Machine",from=12,to=20,mode=1,cash=60,rep=1,
  goal="Make a clean quarter-mile pass at Alder",
  check=function(x) return newRun(x,function(v) return v.kind=="drag" and v.valid==true end) end},
 {key="thu",name="Thursday meet",host="Marv Delgado",from=18,to=22,cash=80,rep=2,
  goal="Bring a car that starts and idles to the meet during its hours",
  check=function(x)
   if not x.open or type(x.d.service)~="table" or x.d.service.stage~="vehicle" or not shadetree_assembly then return false end
   local ok,code=pcall(shadetree_assembly.fault,x.d)
   return ok and code==0
  end},
 {key="fri",name="Friday grudge night",host="Barstow Owners Club",from=18,to=24,mode=19,cash=150,rep=3,
  goal="Beat a live driver in the other lane at Alder",
  check=function(x) return newRun(x,function(v) return v.physical and v.valid==true and v.win==true end) end},
 {key="sat",name="Saturday major",host="Harbor Speed",from=10,to=20,mode=25,cash=300,rep=5,
  goal="Win the Weekend invitational or qualify top three in a Coast Cup",
  check=function(x) return newRun(x,function(v)
   return v.qualifying and int(v.rank,1,3) or v.event=="Weekend invitational" and v.valid==true and v.win==true end) end},
 {key="sun",name="Sunday swap meet",host="Earl's Parts & Machine",from=8,to=14,cash=70,rep=1,
  goal="Sell something, or bring a spare engine on the rack",
  check=function(x) return shopLine(x,1) or type(x.d.rack)=="table" and #x.d.rack>=1 end}}
local EVENT={}
for _,e in ipairs(EVENTS) do EVENT[e.key]=e end

-- Records -----------------------------------------------------------------------
local function stats(d,b,c)
 local s={hp=0,rep=b and tonumber(b.rep500) or 0,total=c and c.total or 0,perfect=c and c.perfect or 0,goals=0,
  rack=type(d)=="table" and type(d.rack)=="table" and #d.rack or 0}
 for _,v in ipairs(runs(b)) do
  if type(v)=="table" then
   if v.valid==true then
    local et=type(v.quarter)=="number" and v.quarter or v.elapsed
    if v.kind=="drag" and type(et)=="number" and et>0 then s.slip=true;s.et=min(s.et or 1e9,et) end
    if v.kind=="lap" and type(v.elapsed)=="number" then s.lap=min(s.lap or 1e9,v.elapsed) end
    if v.physical and v.win==true then s.live=true end
    if v.event=="Weekend invitational" and v.win==true then s.major=true end
    if v.physical and v.win==false and not s.rival and words(v.opponent,24) then s.rival=v.opponent end
   end
   if v.qualifying and int(v.rank,1,3) then s.podium=true;s.pole=s.pole or v.rank==1 end
  end
 end
 local function rec(e)
  local r=type(e)=="table" and e.history806
  if type(r)=="table" and type(r.bestHP)=="number" then s.hp=max(s.hp,r.bestHP) end
 end
 if type(d)=="table" then
  rec(d)
  for _,e in ipairs(type(d.rack)=="table" and d.rack or {}) do rec(e) end
 end
 for _,v in ipairs(b and type(b.runs)=="table" and b.runs or {}) do
  local p=type(v)=="table" and v.plot
  if type(p)=="table" and type(p.peakHP)=="number" then s.hp=max(s.hp,p.peakHP) end
 end
 local k=b and type(b.career700)=="table" and b.career700.claimed
 for _ in pairs(type(k)=="table" and k or {}) do s.goals=s.goals+1 end
 return s
end
local TROPHIES={
 {key="slip",name="First time slip",tip="A clean quarter-mile pass at Alder",test=function(s) return s.slip end},
 {key="thirteen",name="Into the 13s",tip="Quarter mile under 14.000 s",test=function(s) return s.et and s.et<14 end},
 {key="eleven",name="Into the 11s",tip="Quarter mile under 12.000 s",test=function(s) return s.et and s.et<12 end},
 {key="live",name="Beat a live driver",tip="Win a heat against a live Barstow in the other lane",test=function(s) return s.live end},
 {key="major",name="Invitational champion",tip="Win the Weekend invitational",test=function(s) return s.major end},
 {key="podium",name="Coast Cup podium",tip="Qualify top three in a Coast Cup",test=function(s) return s.podium end},
 {key="pole",name="Coast Cup pole",tip="Qualify first in a Coast Cup",test=function(s) return s.pole end},
 {key="hp400",name="400 horsepower",tip="A recorded dyno pull of 400 hp or more",test=function(s) return s.hp>=400 end},
 {key="regular",name="Club regular",tip="Claim ten club events",test=function(s) return s.total>=10 end},
 {key="perfect",name="Perfect week",tip="Claim all seven club events in one week",test=function(s) return s.perfect>=1 end},
 {key="name",name="Known by name",tip="Reach 25 reputation",test=function(s) return s.rep>=25 end},
 {key="career",name="Career milestones",tip="Claim five career milestones",test=function(s) return s.goals>=5 end}}
local TROPHY={}
for _,t in ipairs(TROPHIES) do TROPHY[t.key]=t end

-- Validation ----------------------------------------------------------------------
local function snap(v) return type(v)=="table" and int(v.at,0,1e10) and words(v.s,120) and words(v.j,200) end
function M.valid(d)
 if type(d)~="table" then return false end
 local b=d.business
 if type(b)~="table" or b.club900==nil then return true end
 local c=b.club900
 if type(c)~="table" or c.v~=1 or type(c.on)~="boolean" or not int(c.week,0,LIMIT) or not int(c.total,0,LIMIT) or not int(c.perfect,0,LIMIT) then return false end
 for _,k in ipairs({"entered","claimed","trophies","pinned"}) do if type(c[k])~="table" then return false end end
 for k,v in pairs(c.entered) do if not EVENT[k] or not snap(v) then return false end end
 for k,v in pairs(c.claimed) do if not EVENT[k] or v~=true or not c.entered[k] then return false end end
 for k,v in pairs(c.trophies) do if not TROPHY[k] or not words(v,40) then return false end end
 if c.last~=nil and not (type(c.last)=="string" and c.trophies[c.last]) then return false end
 if #c.pinned>PINS then return false end
 local seen={}
 for k,v in pairs(c.pinned) do
  if not int(k,1,#c.pinned) or type(v)~="string" or not c.trophies[v] or seen[v] then return false end
  seen[v]=true
 end
 return true
end

-- Calendar ----------------------------------------------------------------------
local function start(i) return (i-1)*DAY+EVENTS[i].from*60 end
local function open(t,i) local m=t%WEEK;return m>=start(i) and m<(i-1)*DAY+EVENTS[i].to*60 end
local function wait(t,i) return (start(i)-t%WEEK)%WEEK end
local function current(c,t) return c.week==floor(t/WEEK) end
local function waitText(n)
 if n<DAY then return fmt("in %dh %02dm",floor(n/60),n%60) end
 return fmt("in %.1f days",n/DAY)
end
local function met(d,b,c,i,t)
 local s=c.entered[EVENTS[i].key]
 if not s then return false end
 local ok,v=pcall(EVENTS[i].check,{d=d,b=b,s=s,open=open(t,i)})
 return ok and v and true or false
end
-- off, claimed, ready, entered, open or skip
local function status(d,b,c,i,t)
 if not c or not c.on then return "off" end
 local k=EVENTS[i].key
 if current(c,t) and c.claimed[k] then return "claimed" end
 if current(c,t) and c.entered[k] then return met(d,b,c,i,t) and "ready" or "entered" end
 return open(t,i) and "open" or "skip"
end

-- Personal lines ------------------------------------------------------------------
local function car(d)
 local n=type(d)=="table" and d.projectName
 return type(n)=="string" and n~="" and n:sub(1,40) or "your build"
end
local function lapTime(t) return fmt("%d:%06.3f",floor(t/60),t%60) end
local function host(i,s) return i==5 and s.rival or EVENTS[i].host end
local function quote(i,d,b,s)
 if i==1 then return "Fresh listings went up this morning. "..(b.economy and fmt("You've got $%d to work with. ",tonumber(b.cash) or 0) or "")..
  "Inspect before you pay. Hector" end
 if i==2 then return s.lap and fmt("Track day until 17:00. Your best lap is %s. Beat it and the pumps are on us.",lapTime(s.lap))
  or "Track day until 17:00. Nobody has seen you on the raceway yet. Cross start heading west." end
 if i==3 then return s.et and fmt("Test and tune from noon. Your best pass is %.3f s. Let's see the %s go quicker. Earl",s.et,car(d))
  or fmt("Test and tune from noon. Bring the %s and get a slip on the wall. Earl",car(d)) end
 if i==4 then return fmt("Meet at Alder tonight from six. Bring the %s. It has to start in the lot, no trailers. Marv",car(d)) end
 if i==5 then return s.rival and fmt("Heard you're calling last time luck. Lane's open from six. %s",s.rival)
  or "Grudge night from six. Wes says his factory 353 still has your number." end
 if i==6 then return fmt("Saturday major from ten. Invitational or Coast Cup, your pick. %d reputation and climbing.",s.rep) end
 return s.rack>0 and fmt("Swap meet until two. Bring one of the %d engines on your rack. Earl",s.rack)
  or "Swap meet until two. Bring anything you can sell. Earl"
end

-- Laptop --------------------------------------------------------------------------
local SPEC={off="Club events off",claimed="Claimed",ready="Objective met",entered="Signed in",open="Open now"}
function M.rows(d)
 local b=biz(d)
 local c=club(b)
 local t=now(d)
 local s=stats(d,b,c)
 local rows={}
 local done=0
 if c and current(c,t) then for _ in pairs(c.claimed) do done=done+1 end end
 for i,e in ipairs(EVENTS) do
  local st=status(d,b,c,i,t)
  local hours=fmt("%s %02d:00–%02d:00",SHORT[i],e.from,e.to)
  local prize=b and b.economy and fmt("$%d and %d reputation",e.cash,e.rep) or fmt("%d reputation",e.rep)
  rows[i]={name=e.name,spec=st=="skip" and hours.."   /   "..waitText(wait(t,i)) or SPEC[st],
   tip=e.goal..". Skipping past Sunday starts a new club week and clears unclaimed sign-ins.",
   action=({open="Sign in",ready="Claim prize",skip="Skip to "..DAYS[i]})[st] or st=="claimed" and not open(t,i) and "Skip to "..DAYS[i] or nil,
   lines={mark(st=="ready" or st=="claimed",e.goal),"Hours   /   "..hours,"Prize   /   "..prize,
    (b and quote(i,d,b,s) or e.host),fmt("This week   /   %d of 7 claimed",done)}}
 end
 rows[8]={name="Club events",spec=c and (c.on and "On" or "Off") or "Not joined",
  tip="Optional. Seven events a week on the shop clock. Turning them off keeps your trophy case.",
  action=c and c.on and "Turn off" or "Join the club"}
 for i,tr in ipairs(TROPHIES) do
  local when=c and c.trophies[tr.key]
  local pinned=false
  for _,k in ipairs(c and c.pinned or {}) do if k==tr.key then pinned=true end end
  rows[8+i]={name=tr.name,spec=when and "Earned "..when..(pinned and "   /   Pinned" or "") or "Locked",tip=tr.tip,
   action=when and (pinned and "Unpin" or "Pin") or nil}
 end
 return rows
end
function M.update(d)
 local new={}
 local b=biz(d)
 local c=club(b)
 if not c or not c.on then return new end
 local wk=floor(now(d)/WEEK)
 if c.week~=wk then c.week,c.entered,c.claimed=wk,{},{} end
 local s=stats(d,b,c)
 for _,tr in ipairs(TROPHIES) do
  if not c.trophies[tr.key] then
   local ok,v=pcall(tr.test,s)
   if ok and v then c.trophies[tr.key]=stamp(d):sub(1,40);c.last=tr.key;new[#new+1]=tr.name end
  end
 end
 return new
end
-- The journal is rebuilt, never edited in place, so rollback can restore it.
local function journal(b,name,spec,tip)
 local j={{name=name:sub(1,120),spec=spec:sub(1,120),tip=tip:sub(1,240)}}
 for i,v in ipairs(jlist(b)) do if i<40 then j[i+1]=v end end
 b.journal=j
end
local function award(d,b,n,why)
 if shadetree_career500 and shadetree_career500.award then
  local ok,done=pcall(shadetree_career500.award,d,n,why)
  if ok and done then return end
 end
 b.rep500=max(0,min(LIMIT,(tonumber(b.rep500) or 0)+n))
end
local function act(d,b,i)
 local c=b.club900
 if i==8 then
  if not c then
   b.club900={v=1,on=true,week=floor(now(d)/WEEK),total=0,perfect=0,entered={},claimed={},trophies={},pinned={}}
   M.update(d)
   return true,"Joined the Barstow Owners Club   /   Seven events a week"
  end
  c.on=not c.on
  M.update(d)
  return true,c.on and "Club events on" or "Club events off   /   Trophy case kept"
 end
 if not c then return false,"Join the club first" end
 M.update(d)
 if i>8 then
  local tr=TROPHIES[i-8]
  if not c.trophies[tr.key] then return false,"Locked   /   "..tr.tip end
  for j,k in ipairs(c.pinned) do
   if k==tr.key then table.remove(c.pinned,j);return true,"Unpinned   /   "..tr.name end
  end
  if #c.pinned>=PINS then return false,"Three pinned already. Unpin one first." end
  c.pinned[#c.pinned+1]=tr.key
  return true,"Pinned to the whiteboard   /   "..tr.name
 end
 if not c.on then return false,"Club events are off" end
 local e,t=EVENTS[i],now(d)
 local st=status(d,b,c,i,t)
 if st=="skip" or st=="claimed" and not open(t,i) then
  if not shadetree_clock600 then return false,"Shop clock unavailable" end
  local ok,msg=shadetree_clock600.skip(d,wait(t,i)/60)
  if not ok then return false,msg end
  M.update(d)
  return true,e.name.." is open   /   "..tostring(msg)
 end
 if st=="claimed" then return false,"Already claimed this week" end
 if st=="entered" then return false,"Objective   /   "..e.goal end
 if st=="open" then
  c.entered[e.key]={at=t,s=skey(runs(b)[1]),j=jkey(jlist(b)[1])}
  local note=""
  if e.mode and shadetree_racing and shadetree_racing.buy then
   local ok,picked=pcall(shadetree_racing.buy,d,e.mode)
   note=ok and picked and "   /   Event selected on Racing" or "   /   Pick the event on Racing"
  end
  return true,"Signed in   /   "..e.name..note
 end
 c.claimed[e.key]=true
 c.total=min(LIMIT,c.total+1)
 local n=0
 for _ in pairs(c.claimed) do n=n+1 end
 if n==#EVENTS then c.perfect=min(LIMIT,c.perfect+1) end
 local cash=0
 if b.economy then cash=max(0,min(e.cash,LIMIT-b.cash));b.cash=b.cash+cash end
 journal(b,"Club   /   "..e.name,stamp(d).."    /    "..(b.economy and fmt("%+d USD",cash) or "Sandbox"),
  "Barstow Owners Club   /   $"..tostring(b.cash).." on account")
 award(d,b,e.rep,e.name)
 local new=M.update(d)
 return true,fmt("Claimed   /   %s%s",b.economy and fmt("$%d   /   ",cash) or "",e.name)..(new[1] and "   /   Trophy  "..new[1] or "")
end
function M.buy(d,i)
 if type(d)~="table" or not int(i,1,8+#TROPHIES) then return false,"Unknown row" end
 local b=shadetree_business.ensure(d)
 local keep={club=clone(b.club900),cash=b.cash,rep=b.rep500,journal=clone(b.journal),racing=clone(b.racing500),career=clone(b.career700),
  mode=type(b.racing500)=="table" and b.racing500.mode,time=clone(b.time600)}
 local ok,done,msg=pcall(act,d,b,i)
 if ok and done then return true,msg end
 b.career700=keep.career
 b.club900,b.cash,b.rep500,b.journal,b.racing500,b.time600=keep.club,keep.cash,keep.rep,keep.journal,keep.racing,keep.time
 if keep.mode then b.racing500.mode=keep.mode end
 return false,ok and msg or "Club record unchanged"
end

-- Whiteboard and phone -------------------------------------------------------------
function M.summary(d)
 local out={}
 local b=biz(d)
 local c=club(b)
 if not c then return out end
 local t=now(d)
 if c.on then
  local i=floor(t/DAY)%7+1
  local e=EVENTS[i]
  local st=status(d,b,c,i,t)
  local done=0
  if current(c,t) then for _ in pairs(c.claimed) do done=done+1 end end
  out[#out+1]={title="Club week",detail=fmt("%d of 7 events claimed",done)}
  out[#out+1]={title="Today   /   "..e.name,detail=mark(st=="ready" or st=="claimed",e.goal).."   /   "..(SPEC[st] or (open(t,i) and "Open now" or fmt("%02d:00–%02d:00",e.from,e.to)))}
  for j,v in ipairs(EVENTS) do
   if j~=i and current(c,t) and c.entered[v.key] and not c.claimed[v.key] then
    out[#out+1]={title=v.name,detail=mark(met(d,b,c,j,t),v.goal)}
   end
  end
  local j=i%7+1
  out[#out+1]={title="Tomorrow   /   "..EVENTS[j].name,detail=fmt("%02d:00   /   %s",EVENTS[j].from,EVENTS[j].goal)}
 end
 local n=0
 for _ in pairs(c.trophies) do n=n+1 end
 out[#out+1]={title="Trophy case",detail=fmt("%d of %d earned",n,#TROPHIES)}
 for _,k in ipairs(c.pinned) do
  local tr=TROPHY[k]
  if tr then out[#out+1]={title="Pinned   /   "..tr.name,detail=tr.tip.."   /   "..tostring(c.trophies[k])} end
 end
 return out
end
function M.messages(d)
 local out={}
 local b=biz(d)
 if not b then return out end
 local c=club(b)
 if not c then
  if runs(b)[1] then out[1]={from="Barstow Owners Club",text="Saw your slip at Alder. We run something every day of the week. Join the club on the laptop.",time=""} end
  return out
 end
 if not c.on then return out end
 local t=now(d)
 local s=stats(d,b,c)
 local i=floor(t/DAY)%7+1
 out[#out+1]={from=host(i,s),text=EVENTS[i].name..": "..quote(i,d,b,s),time=fmt("%s %02d:00",SHORT[i],EVENTS[i].from)}
 if status(d,b,c,i,t)=="ready" then
  out[#out+1]={from="Barstow Owners Club",text=EVENTS[i].name..": objective met. Claim your prize on the laptop.",time="Now"}
 end
 local j=i%7+1
 out[#out+1]={from=host(j,s),text="Tomorrow   /   "..EVENTS[j].name..". "..EVENTS[j].goal..".",time=fmt("%s %02d:00",SHORT[j],EVENTS[j].from)}
 local tr=c.last and TROPHY[c.last]
 if tr then out[#out+1]={from="Barstow Owners Club",text="Trophy case   /   "..tr.name..". "..tr.tip..". Pin it on the whiteboard.",time=tostring(c.trophies[c.last])} end
 return out
end
return M
