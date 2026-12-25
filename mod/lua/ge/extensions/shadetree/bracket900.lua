-- Alder bracket program: live dial-in nights, grudge matches and three-round
-- elimination ladders against evolving named rivals. Pure state helpers only.
-- racing.lua owns the tree, the physical second lane, money and persistence.
-- Every function returns a fresh copy. The stored state lives in racing500.b900.
local M={}
local fmt,min,max,floor,abs=string.format,math.min,math.max,math.floor,math.abs
-- Rival builds are stock Barstow configurations. Their elapsed times are always
-- measured from the spawned car's front axle, never taken from this card.
local configs={"353a_sport","353m_sport","423a_sport","kingsnake","lancehead","custom","drag"}
local builds={"Factory 353","Four-speed 353","423 sport","Blown 423","Lancehead","Custom","Drag build"}
local targets={15.0,14.5,13.8,12.9,12.2,11.4,10.5}
local caps={1,1,1,.84,1,.74,.65}
local roster={
 {"Cole",1,.30,"Took the bench seat out. That counts as weight reduction."},
 {"Nina",2,.55,"I dial it honest and cut a light. That's the whole trick."},
 {"Buck",2,.25,"Four on the floor and a prayer."},
 {"Rosa",3,.45,"Same car every week. Different you every week."},
 {"Vince",4,.40,"The blower does the talking."},
 {"Dee",5,.65,"I'll take the tree. You take the stripe if you can."},
 {"Otis",6,.50,"Been racing Alder since before the lights worked."}
}
local stakes={50,100,250,500}
local ladderFee,nightFee,nightPurse=150,60,165
-- Per-round shares of the ladder entry. A clean sweep pays 4x before balance.
local shares={.6,1,2.4}
M.count=8
local function number(x,a,b) return type(x)=="number" and x>=a and x<=b end
local function int(x,a,b) return number(x,a,b) and x%1==0 end
local function round(x,n) local f=10^(n or 3);return floor(x*f+.5)/f end
local function copy(t)
 if type(t)~="table" then return t end
 local c={};for k,v in pairs(t) do c[k]=copy(v) end
 return c
end
local function find(name) for i,v in ipairs(roster) do if v[1]==name then return i end end end
function M.new() return {seq=0,grudge={rival=1,stake=1},rivals={}} end
local function view(s,name)
 local rv=s.rivals[name]
 if rv then return rv end
 local base=roster[find(name)]
 return {w=0,l=0,met=0,level=base[2],skill=base[3],ups=0}
end
function M.callout340(s,i)
 local name=roster[i][1]
 local rv=view(s or M.new(),name)
 return name,builds[rv.level],rv.w,rv.l
end
local function estimate(rv) return rv.et or targets[rv.level] end
function M.valid(s)
 if type(s)~="table" or not int(s.seq,0,1e9) or type(s.rivals)~="table" then return false end
 if s.pick~=nil and s.pick~="night" and s.pick~="grudge" and s.pick~="ladder" then return false end
 local g=s.grudge
 if type(g)~="table" or not int(g.rival,1,#roster) or not int(g.stake,1,#stakes) then return false end
 for name,rv in pairs(s.rivals) do
  if not find(name) or type(rv)~="table" or not int(rv.w,0,1e6) or not int(rv.l,0,1e6) or not int(rv.met,0,2e6)
    or not int(rv.level,1,#configs) or not int(rv.ups,0,10) or not number(rv.skill,0,1) or (rv.et~=nil and not number(rv.et,5,40)) then return false end
 end
 local p=s.pending
 if p~=nil and (type(p)~="table" or not int(p.ticket,1,1e9) or not find(p.rival)
   or (p.kind~="night" and p.kind~="grudge" and p.kind~="ladder")) then return false end
 local l=s.ladder
 if l~=nil then
  if type(l)~="table" or not int(l.id,1,1e9) or not int(l.round,1,3) or type(l.field)~="table" or #l.field~=3
    or (l.status~="open" and l.status~="out" and l.status~="champ") or type(l.paid)~="boolean" or not int(l.won,0,1e7) then return false end
  for _,n in ipairs(l.field) do if not find(n) then return false end end
 end
 return true
end
-- Latest clean quarter on any build. Used only to balance purses and draw fields.
local function best(runs)
 for _,v in ipairs(runs or {}) do
  if v.kind=="drag" and v.valid and number(v.elapsed,5,40) then return v.elapsed end
 end
end
-- Brackets equalize cars, so only driver skill moves the purse. Heads-up odds
-- follow the measured gap between your last clean pass and theirs.
local function factor(rv,mine,bracket)
 if bracket then return max(.8,min(1.3,1+(rv.skill-.5)*.6)) end
 return max(.6,min(1.6,1+((mine or 16)-estimate(rv))*.35))
end
local function draw(s,mine,id)
 local list={}
 for i,v in ipairs(roster) do list[i]={name=v[1],gap=abs(estimate(view(s,v[1]))-(mine or 15))} end
 table.sort(list,function(a,b) return a.gap<b.gap or a.gap==b.gap and a.name<b.name end)
 table.remove(list,id%4+1)
 local field={list[1].name,list[2].name,list[3].name}
 -- Slowest first. The final is the toughest car in the field.
 table.sort(field,function(a,b)
  local x,y=estimate(view(s,a)),estimate(view(s,b))
  return x>y or x==y and a<b
 end)
 return field
end
-- After every meeting the rival learns. Two losses to you buy them the next build.
local function meet(s,name,won,et)
 local rv=copy(view(s,name))
 rv.met=rv.met+1
 if number(et,5,40) then rv.et=rv.et and round((rv.et*2+et)/3) or round(et) end
 local upgraded
 if won then
  rv.w=rv.w+1;rv.skill=round(min(.95,rv.skill+.03))
  if rv.level<#configs then
   rv.ups=rv.ups+1
   if rv.ups>=2 then rv.level,rv.ups,rv.et,upgraded=rv.level+1,0,nil,true end
  end
 else
  rv.l=rv.l+1;rv.skill=round(min(.95,rv.skill+.01))
 end
 s.rivals[name]=rv
 return rv,upgraded
end
local function plan(s,kind,dial,runs,economy)
 local mine=best(runs)
 local name,turn,bracket,fee,purse,l
 if kind=="night" then
  name,bracket,fee=roster[s.seq%#roster+1][1],true,nightFee
 elseif kind=="grudge" then
  name,fee=roster[s.grudge.rival][1],stakes[s.grudge.stake]
 else
  l=s.ladder
  if not l or l.status~="open" then return nil,"Select Elimination ladder to draw a new field." end
  turn,name,bracket=l.round,l.field[l.round],true
  fee=l.paid and 0 or ladderFee
 end
 local rv=view(s,name)
 local f=factor(rv,mine,bracket)
 if kind=="night" then purse=floor(nightPurse*f)
 elseif kind=="grudge" then purse=fee+floor(fee*f)
 else purse=floor(ladderFee*shares[turn]*f) end
 if not economy then fee,purse=0,0 end
 local their=bracket and max(7,min(30,round(rv.et and rv.et+.14-.12*rv.skill or targets[rv.level]+.25,2))) or nil
 local delay=bracket and round(dial-their) or 0
 local title=kind=="night" and "Bracket night  /  "..name or kind=="grudge" and "Grudge  /  "..name or fmt("Eliminator R%d  /  %s",turn,name)
 return {kind=kind,rival=name,round=turn,ladder=l and l.id,title=title,fee=fee,purse=purse,bracket=bracket,
  dial=their,delay=delay,lead=max(0,round(-delay-1.3)),rep=kind=="ladder" and 4+turn or kind=="grudge" and 3+s.grudge.stake or 4,
  driver={name,configs[rv.level],targets[rv.level],round(.2-.17*rv.skill),caps[rv.level],roster[find(name)][4]}}
end
function M.plan(s,dial,runs,economy)
 if not s or not s.pick then return nil,"No bracket event selected." end
 return plan(s,s.pick,dial,runs,economy)
end
-- Staging writes a pending ticket. A reset or withdrawal leaves it behind and
-- the next arm or desk action records it as a loss. No ticket settles twice.
function M.stage(s,a)
 local n=copy(s)
 n.pending={ticket=a.ticket,kind=a.b900.kind,rival=a.b900.rival}
 if a.b900.kind=="ladder" and n.ladder and n.ladder.id==a.b900.ladder then n.ladder.paid=true end
 return n
end
-- Technical stoppage only. Puts the heat back as if it never staged.
function M.unstage(s,a)
 local n=copy(s)
 if n.pending and n.pending.ticket==a.ticket then n.pending=nil end
 if a.b900.kind=="ladder" and a.b900.fee>0 and n.ladder and n.ladder.id==a.b900.ladder then n.ladder.paid=false end
 return n
end
function M.forfeit(s)
 local n=copy(s)
 local p=n.pending
 if not p then return n end
 n.pending=nil
 n.seq=max(n.seq,p.ticket)
 meet(n,p.rival,false)
 if p.kind=="ladder" and n.ladder and n.ladder.status=="open" then n.ladder.status="out" end
 return n,fmt("Unfinished heat vs %s recorded as a loss.",p.rival)
end
-- Returns new state, gross payout and a short note for the slip.
function M.settle(s,a,t,economy)
 local n=copy(s or M.new())
 local p=a.b900
 if not p or not a.ticket or a.ticket<=n.seq then return n,0,"Already settled" end
 n.seq=a.ticket;n.pending=nil
 local heat=t.valid and t.reason=="Dead heat"
 local won=t.valid and t.win
 local pay,note=0
 if heat then note="Dead heat  /  no change"
 else
  local rv,upgraded=meet(n,p.rival,won,t.physical and t.otherET)
  note=fmt("You %d – %d %s",rv.w,rv.l,p.rival)
  if upgraded then note=note.."  /  "..p.rival.." is building a "..builds[rv.level] end
 end
 if p.kind=="grudge" then pay=won and p.purse or heat and p.fee or 0
 elseif p.kind=="night" then pay=won and p.purse or 0
 else
  local l=n.ladder
  if l and l.id==p.ladder and l.status=="open" and l.round==p.round then
   if won then
    pay=p.purse;l.won=l.won+pay
    if l.round==3 then l.status="champ";note=note.."  /  Ladder champion" else l.round=l.round+1;note=note.."  /  Round "..l.round.." next" end
   elseif not heat then l.status="out";note=note.."  /  Eliminated" end
  end
 end
 if not economy then pay=0 end
 return n,pay,note
end
local function record(s,name)
 local rv=view(s,name)
 return fmt("%s   /   You %d – %d   /   %s   /   %s",name,rv.w,rv.l,builds[rv.level],
  rv.et and fmt("their avg %.3f s",rv.et) or "no slips yet")
end
-- Three clean passes on this build. Dial over the average by half the spread.
local function consistency(runs,build)
 local list={}
 for _,v in ipairs(runs or {}) do
  if v.kind=="drag" and v.valid and v.buildId==build and number(v.elapsed,5,40) then list[#list+1]=v.elapsed end
  if #list==3 then break end
 end
 if #list<3 then return nil,#list end
 local lo,hi=min(list[1],list[2],list[3]),max(list[1],list[2],list[3])
 return max(7,min(30,round((list[1]+list[2]+list[3])/3+(hi-lo)*.5,2))),hi-lo
end
function M.rows(s,dial,runs,economy,build)
 s=s or M.new()
 local t={}
 local function row(name,spec,tip,action,lines) t[#t+1]={name=name,spec=spec,tip=tip,action=action,lines=lines} end
 local function title(k,text) return (s.pick==k and "• " or "")..text,s.pick==k and "Selected" or "Select event" end
 local function money(p,word) return economy and fmt("$%d %s  /  $%d %s",p.fee,word or "entry",p.purse,word and "to win" or "purse") or "Sandbox  /  records only" end
 local night=plan(s,"night",dial,runs,economy)
 local name,action=title("night","Bracket night  /  live dial-in")
 row(name,"vs "..night.rival.."   ·   "..money(night),
  "A live Barstow on the other lane runs its own dial. The slower dial leaves first. Closest to your dial without breaking out wins.",action,
  {fmt("Your dial   %.2f s   /   %s dial   %.2f s",dial,night.rival,night.dial),
   night.delay>=0 and fmt("%s leaves %.2f s after you.",night.rival,night.delay) or fmt("%s leaves %.2f s before you.",night.rival,-night.delay),
   record(s,night.rival),"Entry charged at staging. A red light, reset or withdrawal is a loss."})
 local grudge=plan(s,"grudge",dial,runs,economy)
 name,action=title("grudge","Grudge  /  "..grudge.rival)
 row(name,"Heads-up   ·   "..money(grudge,"stake"),grudge.driver[6],action,
  {record(s,grudge.rival),fmt("Brings a %s   /   card %.1f s",grudge.driver[2],grudge.driver[3]),
   "First to the stripe. Odds follow your last clean pass against their slips.",
   "Stake charged at staging. Dead heat returns it. A reset or withdrawal is a loss."})
 row("Grudge rival   −",grudge.rival,"Pick who you call out.","Adjust")
 row("Grudge rival   +",grudge.rival,"Pick who you call out.","Adjust")
 row("Grudge stake",economy and fmt("$%d",grudge.fee) or "Sandbox","Cycle $50, $100, $250 and $500.","Adjust")
 local l=s.ladder
 local lines={}
 if l then
  for i,n in ipairs(l.field) do
   local mark=i<l.round and "Won" or i==l.round and (l.status=="out" and "Out" or l.status=="champ" and "Won" or "Next") or "—"
   lines[i]=fmt("R%d   %s   /   %s",i,mark,record(s,n))
  end
  lines[#lines+1]=economy and fmt("Winnings this ladder   $%d",l.won) or "Sandbox  /  records only"
 end
 local open=l and l.status=="open"
 local upcoming=open and plan(s,"ladder",dial,runs,economy)
 lines[#lines+1]="Three bracket rounds on your dial. One entry. Each round won pays more. Any loss ends the run."
 name,action=title("ladder","Elimination ladder")
 row(name,(open and fmt("Round %d of 3  /  vs %s",l.round,upcoming.rival) or l and (l.status=="champ" and "Champion  /  select to redraw" or "Eliminated  /  select to redraw") or "Draws a field of three")
  .."   ·   "..(economy and fmt("$%d entry",ladderFee) or "Sandbox"),
  "Progress is saved. Come back any night for the next round.",action,lines)
 local dial3,spread=consistency(runs,build)
 row("Dial from last three passes",dial3 and fmt("%.2f s   /   spread %.3f s",dial3,spread) or fmt("%d / 3 clean passes on this build",spread or 0),
  "Make Test & tune passes, then set a dial a little over your average so a good run does not break out.","Set dial")
 local book={}
 for i,v in ipairs(roster) do book[i]=record(s,v[1]) end
 row("Rival book",fmt("%d drivers",#roster),"Every meeting is recorded. Rivals improve their driving and their builds after they meet you.","Records",book)
 return t
end
-- n counts from the first bracket row. Returns ok, message, new state, new dial.
function M.buy(s,n,info)
 local x,note=copy(s or M.new())
 if x.pending then x,note=M.forfeit(x) end
 local function arm(k)
  local p,why=plan(x,k,info.dial,info.runs,info.economy)
  if not p then return false,why end
  if info.economy and info.cash<p.fee then return false,"Not enough for entry." end
  x.pick=k
  return true,(note and note.."   " or "")..p.title.."   •   Close shop, Ctrl Shift J to arm",x
 end
 if n==1 then return arm("night")
 elseif n==2 then return arm("grudge")
 elseif n==3 or n==4 then
  x.grudge.rival=(x.grudge.rival-1+(n==3 and -1 or 1))%#roster+1
  return arm("grudge")
 elseif n==5 then
  -- Skip stakes you cannot cover. $50 is always offered.
  repeat x.grudge.stake=x.grudge.stake%#stakes+1
  until x.grudge.stake==1 or not info.economy or info.cash>=stakes[x.grudge.stake]
  return arm("grudge")
 elseif n==6 then
  local l=x.ladder
  if not l or l.status~="open" then
   local id=(l and l.id or 0)+1
   x.ladder={id=id,round=1,field=draw(x,best(info.runs),id),status="open",paid=false,won=0}
  end
  return arm("ladder")
 elseif n==7 then
  local dial,count=consistency(info.runs,info.build)
  if not dial then return false,fmt("Need three clean passes on this build (%d/3). Run Test & tune.",count) end
  return true,fmt("Dial   %.2f s",dial),x,dial
 elseif n==8 then
  return true,note or "Rival book   /   records saved with this workshop",x
 end
 return false,"Unknown event."
end
return M
