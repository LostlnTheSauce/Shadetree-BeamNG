-- Shadetree 0.7.0 flagship careers for Files 08 and 09. App 1 is progression
-- and milestones, app 2 difficulty, app 3 local mail, app 4 the shop ledger.
-- Milestones are checked against the save itself, never a flag the player sets.
-- Everything lives in business.career700 and belongs to one career slot.
local M={}
local LIMIT=2147483647
local floor,min,max,fmt=math.floor,math.min,math.max,string.format
local WEEK=10080
local armed -- confirmation ticket for permanent actions, never saved
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function list(t,n,fn)
 if type(t)~="table" or #t>n then return false end
 for k in pairs(t) do if not int(k,1,#t) then return false end end
 for i=1,#t do if not fn(t[i]) then return false end end
 return true
end
local function words(s,n) return type(s)=="string" and #s<=(n or 240) end
local function round5(x) return floor(x/5+.5)*5 end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end
local function restore(d,backup)
 for k in pairs(d) do d[k]=nil end
 for k,v in pairs(backup) do d[k]=v end
end
local function mark(ok,s) return (ok and "✓   " or "✗   ")..s end

local LEVELS={
 {name="Relaxed",rent=0,late=0,pay=1.5,rate=0,payment=100,
  tip="No rent, generous milestone pay and an interest-free loan. For learning the trade."},
 {name="Standard",rent=60,late=15,pay=1,rate=.1,payment=150,
  tip="Modest weekly rent and fair milestone pay. Missed payments add a small fee."},
 {name="Hard",rent=140,late=35,pay=.6,rate=.2,payment=200,
  tip="Real overhead. Thin milestone pay, steep late fees, and the landlord talks when you fall behind."}}
local LOAN=1500
local STARTS={
 [8]={title="Left Out Back",kind="Revival",
  say="Uncle Vic's Barstow sat behind the shop for nine years. It will not start. Find out why before you buy parts."},
 [9]={title="Shop Truck",kind="First project",
  say="Just the shop truck and a little cash. Inspect before you buy, budget for the flatbed and keep a cushion for parts."}}

-- Checks --------------------------------------------------------------------
local function runs(x)
 local d,c=x.d,x.c
 if c.truck then return false,"Buy a project on MotorMart" end
 if type(d.service)~="table" or d.service.stage~="vehicle" then return false,"Fit the engine in the car" end
 local ok,code,_,msg=pcall(shadetree_assembly.fault,d)
 if not ok then return false,"Check the engine" end
 if code~=0 then return false,msg or "Will not start" end
 if type(d.systems)=="table" and d.systems.charge<25 then return false,"Charge the battery" end
 if d.bottom.oil<4.5 then return false,"Top up the oil" end
 if d.bottom.coolant<95 then return false,"Top up the coolant" end
 return true,"Starts and idles clean with full fluids"
end
local function worn(r,slot)
 if type(r)~="table" or type(r.parts)~="table" or not r.parts[slot] then return 0 end
 return r.wear[slot..":"..r.parts[slot]] or 0
end
local function career(x) return type(x.b.career500)=="table" and x.b.career500 or {} end
local GOALS={
 {key="project",only=9,name="Your first project",cash=100,rep=2,
  tip="Buy a car on MotorMart and bring it home. The shop truck stays the shop truck.",
  check=function(x) local ok=x.c.acquired~=nil;return ok,{mark(ok,"A project of your own in the bay")} end},
 {key="running",name="It runs",cash=300,rep=4,
  tip="Diagnose, repair and start the car with full oil, full coolant and a healthy battery.",
  check=function(x) local ok,why=runs(x);return ok,{mark(ok,why)} end},
 {key="road",name="Roadworthy",cash=250,rep=3,
  tip="A running car on decent tires and brakes with complete running gear.",
  check=function(x)
   local live,why=runs(x)
   local tires,brakes=not x.c.truck,not x.c.truck
   local car=x.b.car500
   if type(car)=="table" then for i=1,4 do if (car.wear[i] or 0)>=40 then tires=false end end end
   local r=type(x.d.vehicle600)=="table" and x.d.vehicle600.running
   for i=1,4 do if worn(r,(i<=2 and "pad" or "shoe")..i)>=60 then brakes=false end end
   local chassis=false
   if not x.c.truck then
    local ok,fault=pcall(function() return shadetree_undercar and shadetree_undercar.blocked(x.d) end)
    chassis=ok and not fault
   end
   return live and tires and brakes and chassis,{mark(live,why),mark(tires,"All four tires under 40% worn"),
    mark(brakes,"Brake friction under 60% worn"),mark(chassis,"Wheels, driveline and brakes complete")}
  end},
 {key="sweep",name="Proven on the stand",cash=150,rep=2,
  tip="Save a stand sweep of an engine you built or repaired.",
  check=function(x)
   local ok=false
   for _,r in ipairs(x.b.runs or {}) do if r.serial and r.serial~=x.c.engine then ok=true end end
   return ok,{mark(ok,"Stand sweep saved")}
  end},
 {key="drag",name="Time slip",cash=150,rep=3,
  tip="Make a clean pass at Alder and keep the slip.",
  check=function(x)
   local ok=false
   local r=x.b.racing500
   for _,v in ipairs(type(r)=="table" and r.runs or {}) do if v.kind=="drag" and v.valid then ok=true end end
   return ok,{mark(ok,"Valid quarter mile at Alder")}
  end},
 {key="customer",name="First customer",cash=200,rep=2,
  tip="Deliver a customer engine, repaired and proven, from your rack.",
  check=function(x) local ok=(career(x).done or 0)>=1;return ok,{mark(ok,"Work order delivered")} end},
 {key="flip",name="Private sale",cash=200,rep=2,
  tip="Buy a used engine, improve it and sell it with a dyno sheet.",
  check=function(x) local ok=(career(x).sold or 0)>=1;return ok,{mark(ok,"Engine sold to a private buyer")} end},
 {key="regular",name="Shadetree regular",cash=400,rep=0,
  tip="Earn 25 reputation through customer work, sales and racing.",
  check=function(x) local r=x.b.rep500 or 0;local ok=r>=25;return ok,{mark(ok,fmt("Reputation %d of 25",min(r,25)))} end},
 {key="lot",name="Second car on the lot",cash=200,rep=2,
  tip="Own a second car alongside your project.",
  check=function(x)
   local m=x.b.motor600
   local ok=not x.c.truck and type(m)=="table" and type(m.cars)=="table" and #m.cars>=1
   return ok,{mark(ok,"Another car parked outside")}
  end}}
local GOAL={}
for _,g in ipairs(GOALS) do GOAL[g.key]=g end
local function fits(v,slot) return v.only==nil or v.only==slot end
local function met(x,key)
 local ok,v=pcall(GOAL[key].check,x)
 return ok and v==true
end

-- Local mail. Letters without an arrival test are waiting on day one.
local function rent(c) return LEVELS[c.level].rent end
local function owing(c) return round5(LOAN*(1+LEVELS[c.level].rate)) end
-- An open loan keeps the terms it was signed under. Saves from before 0.7.0
-- terms were frozen fall back to the current level until they are frozen.
local function terms(c)
 if c.terms then return c.terms end
 local l=LEVELS[c.level]
 return {payment=l.payment,late=l.late,total=owing(c)}
end
local function freeze(c)
 if c.terms==nil and (c.mail.loan or 0)>=2 then c.terms=terms(c) end
end
local MAIL={
 {key="vic",only=8,from="Marv Delgado, next door",subject="About Vic's Barstow",lines={
  "Your uncle parked the Barstow out back the summer he got sick. Nobody has turned the key since.",
  "The battery has been flat for years. Carry it to the orange CHARGE cabinet. Use the charger face to skip time.",
  "Vic always said the fuel filter goes first out here. Pull it and look before you blame the carb.",
  "Check the oil and coolant, and listen once it fires. One side never sounded right to me. Marv"}},
 {key="hector",only=9,from="Hector Ruiz, MotorMart regular",subject="Buying your first project",lines={
  "Saw the shop truck out front. Looking for a project?",
  "Visit a local seller through Trips. Pull the dipstick. Try the key by the windshield. Ask to see any loose parts in the trunk.",
  "Talk price at a side mirror. If it won't run, take your trailer along or set aside $185 for the flatbed.",
  "Keep a cushion for parts. A cheap car with no money left over just sits. Hector"}},
 {key="earl",from="Earl's Parts & Machine",subject="Counter account",lines={
  "Heard somebody's running the old shop again. Counter's open six to six.",
  "Filter elements are twelve dollars and plugs are cheap. Diagnose before you buy.",
  "Bring me a stand sweep and I'll pin it by the register. Earl"}},
 {key="lease",from="Dolores Odom, landlord",subject="Shop lease",lines=function(x)
  local n=rent(x.c)
  return {"The shop and the lot are yours to use as long as the lease is paid.",
   n>0 and fmt("Rent is $%d, taken every Monday from your account.",n) or "Rent is waived while you get on your feet.",
   n>0 and "If the account comes up short I'll carry it, with a fee. Don't make me carry it long." or "Keep the lot tidy. Dolores Odom",
   "The lease follows your difficulty setting."}
 end},
 {key="loan",from="Rita Vance, High Desert Credit Union",subject="Small business loan",verb="Take the loan",done="Loan deposited",lines=function(x)
  local l=terms(x.c)
  return {"We lend to people who fix things.",
   fmt("$%d today. You repay $%d at $%d a week, taken every Monday.",LOAN,l.total,l.payment),
   l.late>0 and fmt("Short weeks add $%d to the balance.",l.late) or "No fees. Pay it back when you can.",
   "One loan per shop. Rita"}
 end},
 {key="alive",only=8,from="Marv Delgado, next door",subject="Heard it from across the street",arrive=function(x) return met(x,"running") end,lines={
  "Heard the Barstow fire from my porch. Vic would have grinned.",
  "The tires were already old when he parked it. Look at the brakes before you go anywhere fast.",
  "The owners club meets at Alder on Fridays. Marv"}},
 {key="flatbed",only=9,from="Hector Ruiz, MotorMart regular",subject="Saw the flatbed",arrive=function(x) return x.c.acquired~=nil end,lines={
  "Saw your project come in. Not bad for the money.",
  "Take a baseline before you change anything. You'll want to know what you started with. Hector"}},
 {key="club",from="Barstow Owners Club",subject="Friday lights at Alder",arrive=function(x) return met(x,"running") end,lines={
  "Friday lights at Alder from six. Test-and-tune, burgers, lawn chairs.",
  "Bring something you built. Clean runs get talked about, and talk is reputation."}},
 {key="name",from="Earl's Parts & Machine",subject="People are asking for you",arrive=function(x) return met(x,"regular") end,lines={
  "Folks at the counter ask for you by name now.",
  "Keep the comebacks at zero and the letters will keep coming. Earl"}}}
local LETTER={}
for _,m in ipairs(MAIL) do LETTER[m.key]=m end
local function text(m,x) return type(m.lines)=="function" and m.lines(x) or m.lines end
local function arrived(x,m) return x.c.mail[m.key]~=nil or (m.arrive~=nil and m.arrive(x)) end

-- Records -------------------------------------------------------------------
local function minutes(d) return shadetree_clock600 and shadetree_clock600.minutes(d) or 0 end
local function stamp(d)
 if shadetree_clock600 then return shadetree_clock600.label(d) end
 return os.date("%b %d   %H:%M")
end
local function journal(b,name,spec,tip)
 table.insert(b.journal,1,{name=name:sub(1,120),spec=spec:sub(1,120),tip=tip:sub(1,240)})
 if #b.journal>40 then table.remove(b.journal) end
end
-- Both the career ledger and the shop journal see every career transaction.
local function ledger(x,name,amount,tip)
 local b,c=x.b,x.c
 local spec=stamp(x.d).."    /    "..(b.economy and fmt("%+d USD",amount) or "Sandbox")
 table.insert(c.ledger,1,{name=name:sub(1,120),spec=spec:sub(1,120),tip=tip:sub(1,240)})
 if #c.ledger>24 then table.remove(c.ledger) end
 journal(b,name,spec,tip.."   /   $"..b.cash.." on account")
end
local function spend(b,n)
 local v=max(0,min(b.cash,n))
 b.cash=b.cash-v
 return v
end
local function earn(b,n)
 local v=max(0,min(n,LIMIT-b.cash))
 b.cash=b.cash+v
 return v
end
local function award(x,n,why)
 if n==0 then return end
 if shadetree_career500 and shadetree_career500.award then shadetree_career500.award(x.d,n,why);return end
 x.b.rep500=max(0,min(LIMIT,(x.b.rep500 or 0)+n))
end
local function view(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business
 local c=b and type(b.career700)=="table" and b.career700
 if c then return {d=d,b=b,c=c} end
end

-- Validation ----------------------------------------------------------------
local function entry(v) return type(v)=="table" and words(v.name) and words(v.spec) and words(v.tip) end
function M.valid(d)
 if type(d)~="table" then return false end
 local b=d.business
 if type(b)~="table" then return true end
 local c=b.career700
 if c==nil then return true end
 if type(c)~="table" or c.v~=1 or not STARTS[c.slot] or b.careerSlot~=c.slot then return false end
 if not int(c.level,1,#LEVELS) or type(c.goals)~="boolean" or not int(c.week,0,LIMIT) or not int(c.since,0,1e10) then return false end
 for _,k in ipairs({"owed","debt"}) do if not int(c[k],0,99999) then return false end end
 for _,k in ipairs({"rent","earned"}) do if not int(c[k],0,LIMIT) then return false end end
 if type(c.claimed)~="table" or type(c.mail)~="table" or not list(c.ledger,24,entry) then return false end
 for k,v in pairs(c.claimed) do if not GOAL[k] or not fits(GOAL[k],c.slot) or v~=true then return false end end
 for k,v in pairs(c.mail) do if not LETTER[k] or not fits(LETTER[k],c.slot) or not int(v,0,3) then return false end end
 if (c.truck==nil)~=(c.engine==nil) or (c.truck~=nil and (c.slot~=9 or not int(c.truck,1,LIMIT) or not int(c.engine,1,LIMIT))) then return false end
 if c.acquired~=nil and (c.truck~=nil or not int(c.acquired,1,LIMIT)) then return false end
 if c.debt>0 and c.mail.loan~=2 then return false end
 local t=c.terms
 if t~=nil then
  if type(t)~="table" or (c.mail.loan or 0)<2 then return false end
  for k in pairs(t) do if k~="payment" and k~="late" and k~="total" then return false end end
  if not int(t.payment,1,99999) or not int(t.late,0,99999) or not int(t.total,1,99999) then return false end
 end
 return true
end
local function sound(d)
 if not M.valid(d) then return false end
 if not shadetree_assembly then return true end
 local ok,v=pcall(shadetree_assembly.valid,d)
 return ok and v
end

-- Start ---------------------------------------------------------------------
function M.levels()
 local t={}
 for i,l in ipairs(LEVELS) do t[i]=l.name end
 return t
end
-- Called by scenarios while building a fresh File 08 or 09.
function M.start(d,slot,level)
 if type(d)~="table" or not STARTS[slot] or type(d.business)~="table" or d.business.careerSlot~=slot then return false end
 level=int(level,1,#LEVELS) and level or 2
 local now=minutes(d)
 local c={v=1,slot=slot,level=level,goals=true,week=floor(now/WEEK),since=now,owed=0,debt=0,rent=0,earned=0,claimed={},mail={},ledger={}}
 for _,m in ipairs(MAIL) do if fits(m,slot) and not m.arrive then c.mail[m.key]=0 end end
 local b=d.business
 if slot==9 then
  -- The shop truck reserves the active project record until the first purchase.
  c.truck=type(b.motor600)=="table" and b.motor600.active.id or 1
  c.engine=d.serial
 end
 b.career700=c
 local x={d=d,b=b,c=c}
 ledger(x,"Opened the shop   /   "..STARTS[slot].title,b.cash,LEVELS[level].name.." career. Starting account.")
 return M.valid(d)
end
function M.truckOnly(d)
 local x=view(d)
 return x~=nil and x.c.truck~=nil
end

-- Weekly bills --------------------------------------------------------------
local function bill(x,week)
 local b,c=x.b,x.c
 local l=LEVELS[c.level]
 if not b.economy or (l.rent==0 and c.owed==0 and c.debt==0) then return end
 local due=l.rent+c.owed
 local paid=spend(b,due)
 c.owed=min(99999,due-paid)
 c.rent=min(LIMIT,c.rent+paid)
 local fee=0
 if c.owed>0 and l.late>0 then fee=l.late;c.owed=min(99999,c.owed+fee) end
 local lent,loaned=0,c.debt>0
 if loaned then
  local t=terms(c)
  local part=min(c.debt,t.payment)
  lent=spend(b,part)
  c.debt=c.debt-lent
  if lent<part and t.late>0 then c.debt=min(99999,c.debt+t.late);fee=fee+t.late end
  if c.debt==0 then c.mail.loan=3 end
 end
 local tip=fmt("Rent $%d paid%s.",paid,c.owed>0 and fmt(", $%d carried",c.owed) or "")
 if loaned then tip=tip..fmt(" Loan $%d paid, $%d left.",lent,c.debt) end
 if fee>0 then tip=tip..fmt(" Late fees $%d.",fee) end
 ledger(x,fmt("Week %d   /   Lease and loan",week),-(paid+lent),tip)
 if c.level==3 and l.rent>0 and c.owed>=l.rent*3 then award(x,-2,"Behind on the lease. The landlord talks.") end
end
local function pending(x)
 local w=shadetree_clock600 and floor(minutes(x.d)/WEEK) or x.c.week
 local mail={}
 for _,m in ipairs(MAIL) do
  if fits(m,x.c.slot) and x.c.mail[m.key]==nil and m.arrive and m.arrive(x) then mail[#mail+1]=m.key end
 end
 return w,mail
end
local function advance(x)
 local w,mail=pending(x)
 for _,k in ipairs(mail) do x.c.mail[k]=0 end
 freeze(x.c)
 if w>x.c.week then
  for n=max(x.c.week+1,w-51),w do bill(x,n) end
  x.c.week=w
 end
 return true
end
-- Call before saving. Bills elapsed weeks and delivers new letters. Returns
-- true when the record changed.
local function progress(d)
 local x=view(d)
 if not x then return false end
 local ok,w,mail=pcall(pending,x)
 if not ok or (w<=x.c.week and #mail==0) or not sound(d) then return false end
 local backup=clone(d)
 local ok,changed=pcall(function() return advance(view(d)) end)
 if ok and sound(d) then return changed end
 restore(d,backup)
 return false
end

function M.progress(d)
 local changed=progress(d)
 local shop=shadetree_garage290
 if shop and shop.bill093 and shop.bill093(d) then return true end
 return changed
end

-- Apps ----------------------------------------------------------------------
local LOW="Insufficient cash"
local function progression(x,add)
 local c=x.c
 local s=STARTS[c.slot]
 local total,done,ready=0,0,0
 for _,g in ipairs(GOALS) do
  if fits(g,c.slot) then
   total=total+1
   if c.claimed[g.key] then done=done+1 elseif met(x,g.key) then ready=ready+1 end
  end
 end
 local day=floor(max(0,minutes(x.d)-c.since)/1440)+1
 add({name=fmt("%s   /   Day %d",s.title,day),spec=fmt("%d of %d milestones   /   %s",done,total,LEVELS[c.level].name),tip=s.say,action="Refresh",
  lines={fmt("%s   /   %s",s.kind,LEVELS[c.level].name),c.goals and fmt("%d milestone%s ready to claim",ready,ready==1 and "" or "s") or "Milestones off   /   free play",
   fmt("$%d paid out for milestones",c.earned)}})
 add({name="Milestones",spec=c.goals and "On   /   cash and reputation for real work" or "Off   /   free play",
  tip="Milestones check the car, the rack and your records. Turning them off hides payouts but keeps what you claimed.",
  action=c.goals and "Turn off" or "Turn on"},
  function() c.goals=not c.goals;return true,c.goals and "Milestones on" or "Milestones off" end)
 local scale=LEVELS[c.level].pay
 for _,g in ipairs(GOALS) do
  if fits(g,c.slot) then
   local ok,lines=g.check(x)
   local cash=round5(g.cash*scale)
   local claimed=c.claimed[g.key]==true
   local reward=(x.b.economy and "$"..cash or "Sandbox")..(g.rep>0 and fmt("   /   rep +%d",g.rep) or "")
   add({name=g.name,spec=claimed and "Claimed" or not c.goals and "Milestones off" or (ok and "Ready   /   " or "Open   /   ")..reward,
    tip=g.tip,lines=lines,action=claimed and "Claimed" or not c.goals and "Off" or ok and "Claim" or "Not yet"},
    function()
     if claimed then return false,"Already claimed" end
     if not c.goals then return false,"Milestones are off" end
     local now,why=g.check(x)
     if not now then
      for _,line in ipairs(why) do if line:find("^✗") then return false,(line:gsub("^✗%s+","")) end end
      return false,"Not yet"
     end
     local paid=x.b.economy and earn(x.b,cash) or 0
     c.claimed[g.key]=true
     c.earned=min(LIMIT,c.earned+paid)
     ledger(x,"Milestone   /   "..g.name,paid,g.tip)
     award(x,g.rep,"Milestone   /   "..g.name)
     return true,fmt("%s   /   %s",g.name,paid>0 and "+$"..paid or "claimed")
    end)
  end
 end
end
local function difficulty(x,add)
 local c=x.c
 add({name="Difficulty   /   "..LEVELS[c.level].name,spec="Change any time",
  tip="Rent, milestone pay and loan terms follow the current setting. An open loan keeps the terms it was signed under.",action="Refresh"})
 for i,l in ipairs(LEVELS) do
  local key=fmt("level/%d/%d",c.slot,i)
  add({name=l.name,spec=fmt("Rent $%d a week   /   milestones x%.1f",l.rent,l.pay),tip=l.tip,
   lines={l.rent>0 and fmt("Lease   /   $%d every Monday",l.rent) or "Lease   /   waived",fmt("Milestone pay   /   %d%%",floor(l.pay*100+.5)),
    fmt("Loan   /   $%d repaid as $%d at $%d a week",LOAN,round5(LOAN*(1+l.rate)),l.payment),l.late>0 and fmt("Late fee   /   $%d",l.late) or "Late fee   /   none"},
   action=c.level==i and "Current" or "Switch"},
   function(t)
    if c.level==i then return false,"Already "..l.name end
    if t~=key then armed=key;return true,"Press again to switch to "..l.name end
    freeze(c)
    c.level=i
    ledger(x,"Difficulty   /   "..l.name,0,l.tip)
    return true,"Difficulty   /   "..l.name
   end)
 end
end
local function letter(x,m)
 local c,b=x.c,x.b
 local s=c.mail[m.key]
 if not m.verb then
  if s and s>=1 then return true,"Letter filed" end
  c.mail[m.key]=1
  return true,"Letter filed"
 end
 if s and s>=2 then return false,"Already accepted" end
 if not b.economy then return false,"Sandbox workshops have no account" end
 local cash=earn(b,LOAN)
 if cash<LOAN then return false,"Account limit reached" end
 c.mail[m.key]=2
 c.terms=terms(c)
 c.debt=c.terms.total
 ledger(x,"Credit union loan",cash,fmt("Repay $%d at $%d a week.",c.debt,c.terms.payment))
 return true,m.done
end
local function mailbox(x,add)
 local c=x.c
 local shown,unread={},0
 for _,m in ipairs(MAIL) do
  if fits(m,c.slot) and arrived(x,m) then
   shown[#shown+1]=m
   if (c.mail[m.key] or 0)==0 then unread=unread+1 end
  end
 end
 add({name="Mailbox",spec=fmt("%d new   /   %d letters",unread,#shown),tip="Neighbours, suppliers and the credit union write as the shop finds its feet.",action="Refresh"})
 for i=#shown,1,-1 do
  local m=shown[i]
  local s=c.mail[m.key] or 0
  local status=s==0 and "New" or s==1 and "Read" or s==2 and "Accepted" or "Done"
  local lines=text(m,x)
  add({name=m.from,spec=m.subject.."   /   "..status,tip=lines[1],lines=lines,
   action=not m.verb and (s>=1 and "Filed" or "Mark read") or s>=2 and status or m.verb},
   function() return letter(x,m) end)
 end
end
local function finance(x,add)
 local b,c,d=x.b,x.c,x.d
 local l=LEVELS[c.level]
 local now=minutes(d)
 local due=((c.week+1)*WEEK-now)/1440
 add({name="Shop account",spec=fmt("%s   /   %s",b.economy and "$"..b.cash.." on account" or "Sandbox",l.name),
  tip="The lease and loan are taken every Monday by the shop clock. Purchases and sales also appear in the Account journal.",action="Refresh",
  lines={l.rent>0 and fmt("Lease   /   $%d every Monday",l.rent) or "Lease   /   waived",
   fmt("Next bill   /   %.1f days",max(0,due)),fmt("Back rent   /   $%d",c.owed),
   c.debt>0 and fmt("Loan   /   $%d left at $%d a week",c.debt,terms(c).payment) or "Loan   /   none",
   fmt("Lease paid   /   $%d     Milestones   /   $%d",c.rent,c.earned)}})
 add({name="Back rent",spec=c.owed>0 and fmt("$%d owed",c.owed) or "Paid up",tip="Clear what the landlord is carrying before the fees pile up.",
  action=c.owed>0 and "Pay $"..min(c.owed,b.cash) or "Paid up"},
  function()
   if c.owed==0 then return false,"Paid up" end
   if not b.economy or b.cash<=0 then return false,LOW end
   local paid=spend(b,c.owed)
   c.owed=c.owed-paid;c.rent=min(LIMIT,c.rent+paid)
   ledger(x,"Back rent",-paid,c.owed>0 and fmt("$%d still owed.",c.owed) or "Paid up with the landlord.")
   return true,fmt("Paid $%d",paid)
  end)
 local part=min(c.debt,500)
 add({name="Loan repayment",spec=c.debt>0 and fmt("$%d left   /   $%d a week",c.debt,terms(c).payment) or "No loan",
  tip="Pay ahead to clear the credit union early. Weekly payments continue until the balance is zero.",
  action=c.debt>0 and "Pay $"..min(part,b.cash) or "No loan"},
  function()
   if c.debt==0 then return false,"No loan" end
   if not b.economy or b.cash<=0 then return false,LOW end
   local paid=spend(b,part)
   c.debt=c.debt-paid
   if c.debt==0 then c.mail.loan=3 end
   ledger(x,"Loan repayment",-paid,c.debt>0 and fmt("$%d left.",c.debt) or "Loan repaid in full.")
   return true,fmt("Paid $%d",paid)
  end)
 for _,v in ipairs(c.ledger) do add({name=v.name,spec=v.spec,tip=v.tip,action="Filed"}) end
end

local function build(x,app)
 local rows,ops={},{}
 local function add(r,op)
  rows[#rows+1]=r
  ops[#ops+1]=op or function() return true,"Up to date" end
 end
 if app==1 then progression(x,add) elseif app==2 then difficulty(x,add) elseif app==3 then mailbox(x,add) else finance(x,add) end
 return rows,ops
end
local function app(n) return n==1 or n==2 or n==3 or n==4 end
local function none()
 return {{name="Career ledger",spec="Files 08 and 09",action="Unavailable",
  tip="Flagship careers keep milestones, difficulty, local mail and a shop ledger. Open Starting scenarios at the garage to begin one."}}
end
-- Reading never writes.
function M.rows(d,n)
 if type(d)~="table" or not app(n) or not M.valid(d) then return {} end
 local x=view(d)
 if not x then return none() end
 local ok,rows=pcall(function() return (build(x,n)) end)
 return ok and rows or {}
end
-- Every change commits whole or not at all.
function M.buy(d,index,n)
 local confirm=armed
 armed=nil
 if type(d)~="table" or not app(n) or not int(index,1,999) then return false,"Choose a row" end
 if not view(d) then return false,"Start a career in File 08 or 09" end
 if not sound(d) then return false,"Check garage records" end
 local backup=clone(d)
 local ok,done,msg=pcall(function()
  local _,ops=build(view(d),n)
  if not ops[index] then return false,"Choose a row" end
  return ops[index](confirm)
 end)
 if ok and done and sound(d) then return true,msg end
 restore(d,backup)
 armed=nil
 return false,ok and not done and msg or "Change rolled back"
end

-- Shop truck ----------------------------------------------------------------
local GLOBALS={bins=true,business=true,parcel=true,garage=true,eta=true,rack=true,nextSerial=true,tool=true,ship=true,scrap=true,vehicle600=true}
local function find(m,id)
 for k,car in ipairs(m.cars) do if car.id==id then return k,car end end
end
local function newest(m)
 local k,car
 for i,v in ipairs(m.cars) do if not car or v.id>car.id then k,car=i,v end end
 return k,car
end
-- Call right after a MotorMart purchase parks a car. The parked project
-- becomes the active car and the placeholder record is discarded, never
-- parked or sold. Returns ok, message, swapped.
function M.acquire(d,id)
 local x=view(d)
 if not x or not x.c.truck then return false,"No shop truck placeholder",false end
 if not sound(d) then return false,"Check garage records",false end
 local m=x.b.motor600
 if type(m)~="table" or #m.cars==0 then return false,"Buy a project on MotorMart first",false end
 local backup=clone(d)
 local ok,done,msg,swapped=pcall(function()
  local b=d.business
  local c=b.career700
  local m=b.motor600
  local swap=false
  if m.active.id==c.truck then
   if d.serial~=c.engine then return false,"Return the shop engine first" end
   local k,car
   if id~=nil then k,car=find(m,id) else k,car=newest(m) end
   if not car then return false,"Choose a parked car" end
   local keys={}
   for key in pairs(d) do if not GLOBALS[key] then keys[#keys+1]=key end end
   for _,key in ipairs(keys) do d[key]=nil end
   for key,v in pairs(car.engine) do d[key]=v end
   if b.car500 and b.car500.postLift then car.car500.postLift=true end
   b.car500,d.vehicle600=car.car500,car.vehicle600
   m.active={asFound=car.asFound,id=car.id,name=car.name,paid=car.paid,price=car.price}
   table.remove(m.cars,k)
   swap=true
  else
   -- The placeholder was already parked. Remove it from the lot.
   local k,car=find(m,c.truck)
   if not car or car.engine.serial~=c.engine then return false,"Return the shop engine first" end
   table.remove(m.cars,k)
  end
  c.truck,c.engine,c.acquired=nil,nil,m.active.id
  if swap and shadetree_performance and shadetree_performance.clearReadings then shadetree_performance.clearReadings(d) end
  ledger({d=d,b=b,c=c},"First project   /   "..m.active.name,0,"Brought home. The shop truck stays the shop truck.")
  return true,"Driving "..m.active.name.."   /   #"..d.serial,swap
 end)
 if ok and done and sound(d) then return true,msg,swapped==true end
 restore(d,backup)
 return false,ok and not done and msg or "Change rolled back",false
end

-- One-line header for the computer, like career500.status.
function M.status(d)
 local x=view(d)
 if not x or not M.valid(d) then return nil end
 local c=x.c
 local done,total,unread=0,0,0
 for _,g in ipairs(GOALS) do if fits(g,c.slot) then total=total+1;if c.claimed[g.key] then done=done+1 end end end
 for _,m in ipairs(MAIL) do if fits(m,c.slot) and c.mail[m.key]==0 then unread=unread+1 end end
 local s=fmt("%s   /   %s   /   %d of %d milestones",STARTS[c.slot].title,LEVELS[c.level].name,done,total)
 if c.truck then s=s.."   /   shop truck only" end
 if unread>0 then s=s..fmt("   /   %d new letter%s",unread,unread>1 and "s" or "") end
 return s
end
return M
