-- Project milestones follow a shop save across rebuilds. No vehicle model,
-- cylinder count, fuel, or part IDs are needed to time a car.
local M={}
local fmt=string.format
local goals={
 {"fired","First fire","Run the engine for a second.",0},
 {"road","Road test","Drive 100 m under your own power.",50},
 {"slip","First clean slip","Finish a legal quarter mile.",75},
 {"quicker","Find a tenth","Beat your first slip by 0.100 s.",125},
 {"win","Other lane","Beat an opponent on a clean pass.",0},
 {"backed","Local backing","Win against two different drivers.",200}
}
local function positive(x) return type(x)=="number" and x>0 and x<1e6 end
local function clean(r) return r and r.kind=="drag" and r.valid==true and positive(r.elapsed) end
local function project(b) return b and b.careerSlot==10 end
local function history(b) return b.racing500 and b.racing500.runs or {} end
local function record(s,r)
 if not clean(r) then return end
 s.first=s.first or r.elapsed
 s.best=math.min(s.best or r.elapsed,r.elapsed)
 if r.win and type(r.opponent)=="string" and #r.opponent>0 then
  if not s.driver then s.driver=r.opponent elseif s.driver~=r.opponent then s.backed=true end
 end
end
-- Old saves get credit for the oldest clean slip still in their book.
-- Never infer cash from a menu visit. Mutations use a fresh table for rollback.
local function snapshot(d)
 local b=d.business
 local s={}
 if b.friday220 then
  for k,v in pairs(b.friday220) do s[k]=v end
 else
  local h=history(b)
  for i=#h,1,-1 do record(s,h[i]) end
 end
 if (d.meters806 or 0)>=100 then s.road=true end
 if (b.learning210 or {}).fired or s.road then s.fired=true end
 if s.first then
  s.slip=true
  if s.first-s.best>=.099999 then s.quicker=true end
 end
 if s.driver then s.win=true end
 return s
end
local keys={driver="string",first="number",best="number"}
for _,g in ipairs(goals) do keys[g[1]]="boolean" end
function M.valid(d)
 local s=type(d.business)=="table" and d.business.friday220 or nil
 if s==nil then return true end
 if type(s)~="table" then return false end
 for k,v in pairs(s) do
  if keys[k]~=type(v) or type(v)=="number" and not positive(v) or type(v)=="string" and (#v==0 or #v>120) or v==false then return false end
 end
 return (s.first==nil and not s.best and not s.slip or positive(s.first) and positive(s.best) and s.best<=s.first and s.slip==true)
  and (not s.backed or s.win==true) and (not s.win or s.driver~=nil)
end
function M.advance(d,row)
 local b=d.business
 if not project(b) or not b.economy then return false end
 local before=b.friday220 or {}
 if not row and before.fired and before.road then return false end
 local s=snapshot(d)
 if clean(row) then
  record(s,row)
  s.slip=true
  if s.first-s.best>=.099999 then s.quicker=true end
  if s.driver then s.win=true end
 end
 local changed=s.driver~=before.driver or s.best~=before.best
 for _,g in ipairs(goals) do
  if s[g[1]] and not before[g[1]] then
   changed=true
   local bonus=math.min(g[4],2147483647-b.cash)
   b.cash=b.cash+bonus
   local j={{name="First Friday Night   /   "..g[2],spec=bonus>0 and fmt("+%d USD   /   Project bonus",bonus) or "Milestone reached",tip=os.date("%b %d   %H:%M").."   ·   $"..b.cash.." on account"}}
   for i=1,math.min(39,#b.journal) do j[i+1]=b.journal[i] end
   b.journal=j
  end
 end
 if changed then b.friday220=s end
 return changed
end
function M.card(d)
 local b=d.business
 if not project(b) or not b.economy then return end
 local s=snapshot(d)
 local t={first=s.first,best=s.best,count=0,goals={},driver=s.driver}
 for _,g in ipairs(goals) do
  local ok=s[g[1]]==true
  local row={id=g[1],label=g[2],detail=g[3],cash=g[4],done=ok}
  if g[1]=="quicker" and s.first then row.detail=fmt("Run %.3f s or quicker.",s.first-.1) end
  if ok then t.count=t.count+1 elseif not t.next then t.next=row end
  t.goals[#t.goals+1]=row
 end
 return t
end
-- Compare clean slips, even across setup changes. Do not infer spin from ET.
function M.review(d)
 local a,b
 for _,r in ipairs(history(d.business or {})) do
  if clean(r) then if a then b=r;break else a=r end end
 end
 if not a then return end
 local t={elapsed=a.elapsed,sixty=a.feet60,mph=a.mph}
 if b then
  t.et=a.elapsed-b.elapsed
  if positive(a.feet60) and positive(b.feet60) then t.launch=a.feet60-b.feet60 end
  if positive(a.mph) and positive(b.mph) then t.speed=a.mph-b.mph end
 end
 local spin,gear,hot=0,0,0
 local limit=(a.spec2000 or {})["Rev limit"]
 for _,q in ipairs(a.samples or {}) do
  if q.distance and q.distance>=0 and q.distance<=18.288 and (q.throttle or 0)>.35 and (q.gear or 0)>0 and (q.slip or 0)>=8 then spin=spin+1 end
  if (q.throttle or 0)>.85 then
   if positive(limit) and (q.distance or 0)>350 and (q.rpm or 0)>=limit-125 then gear=gear+1 end
   if (q.coolantTemp or 0)>=230 then hot=hot+1 end
  end
 end
 local function test(title,why,free,nextTest,app)
  t.title,t.why,t.free,t.follow,t.app=title,why,free,nextTest,app
  return t
 end
 if hot>=2 then return test("Check cooling first","Coolant reached 230°F under load.","Let it cool. Check coolant and hose connections.","Verify stable temperature on a gentle drive.",64) end
 if spin>=2 then return test("Try a softer launch","Driven wheel speed exceeded road speed by at least 8 mph twice in the first 60 ft.","Roll into the throttle. Compare the next 60 ft.","If slip persists, try a small rear pressure change before shopping for tires.",22) end
 if gear>=2 then return test("Check finish rpm","Two readings near the stripe were within 125 rpm of the limiter or higher.","Compare your last shift with the gear chart.","Check a taller final drive in the calculator before ordering.",9) end
 if t.launch and t.launch>.045 and t.et>.01 then
  local why=fmt("You lost %.3f s in the first 60 ft.",t.launch)
  if t.speed and t.speed>.25 then why=why..fmt(" You still crossed %.1f mph faster.",t.speed) end
  return test("Compare the launches",why,"Repeat the previous launch rpm. Check for a bog or wheelspin.","Compare both traces before changing hardware.",8)
 end
 if t.speed and t.speed<-.8 and t.et>.03 then return test("Check the top end","Trap speed fell on the slower pass.","Check the shift points and engine temperature.","Compare a pull with the last setup before changing parts.",62) end
 if not b then return test("Set a repeatable baseline","Your first clean run is in the book.","Try the same setup again. Compare the 60 ft time.","Change one thing at a time.",3) end
 return test(t.et<-.01 and "Back up the quicker pass" or "Make one change","Compare the launches and the speed at the stripe.","Repeat with the same launch and shift points.","Use the dyno to see where the engine pulls hardest.",8)
end
return M
