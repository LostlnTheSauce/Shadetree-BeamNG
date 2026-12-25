-- Two friends, two lanes, one start. Each game still times its own lane off
-- the strip's tree. This only makes both trees drop together and compares slips.
local M={}
local them,mine,round,score=nil,nil,nil,{}
local clock=0
local function crew() local c=shadetree_crew100;return c and c.on() and c.rules().type~="crew" and c or nil end
local function tell(t) guihooks.trigger("ShadetreeNote800",t) end
local function near() return them and clock-them.at<1.2 and them or nil end
function M.reset() mine,round=nil,nil end
function M.receive(from,m)
 local c=crew();if not c then return end
 if m.k=="lane" then
  if type(m.lane)~="string" or #m.lane>12 then return end
  them={id=from,at=clock,lane=m.lane,staged=m.staged==true}
 elseif m.k=="drop" and round and not round.at then
  round.at=clock+(type(m.wait)=="number" and math.max(.2,math.min(2,m.wait)) or 1)
 elseif m.k=="slip" and round and round.id==from then
  local function n(x) return type(x)=="number" and x>=-20 and x<200 and x or nil end
  round.other={foul=m.foul==true,rt=n(m.rt),et=n(m.et),mph=n(m.mph)}
  M.settle()
 end
end
-- Extra seconds this frame that the tree must wait for the other lane.
-- count is the tree's own clock: zero at green, first amber at -1.5.
function M.hold(s,lane,staged,count,dt)
 local c=crew();if not c or not count then return 0 end
 local t=near()
 if not round then
  if not t or t.lane==lane then return 0 end
  round={id=t.id,lane=lane}
 end
 if round.go then return 0 end
 M.armed=clock
 if not t and not round.at then
  -- They backed out. Run it alone.
  round=nil;return 0
 end
 if round.at then
  if clock>=round.at then
   round.go=true
   return math.max(0,count+2.5)
  end
 elseif staged and t.staged and c.me()<t.id then
  -- The lower number drops the tree, after the message has had time to land.
  round.at=clock+1.02
  c.send({t="race",k="drop",wait=1})
 end
 -- Stand still just ahead of the first amber.
 return math.max(0,count+2.5)+dt
end
function M.waiting() return round and not round.go and (round.at and "Get ready" or "Waiting for "..crew().name(round.id).." to stage") or nil end
function M.finish(p)
 local c=crew()
 if not c or not round or not round.go or round.mine then return end
 round.mine={foul=p.state=="foul",rt=p.rt,et=p.quarter,mph=p.quarterSpeed}
 c.send({t="race",k="slip",foul=round.mine.foul,rt=round.mine.rt,et=round.mine.et,mph=round.mine.mph})
 M.settle()
end
local function time(r) return r.foul and (r.rt and r.rt<0 and "red light" or "did not finish") or string.format("%.3f light, %.3f at %.1f mph",r.rt or 0,r.et or 0,r.mph or 0) end
-- First to the stripe: reaction counts, exactly as at a real heads-up race.
function M.judge(a,b)
 if a.foul or b.foul then return a.foul and b.foul and 0 or a.foul and -1 or 1 end
 local d=(b.rt+b.et)-(a.rt+a.et)
 return math.abs(d)<.0005 and 0 or d>0 and 1 or -1,math.abs(d)
end
function M.settle()
 if not round or not round.mine or not round.other then return end
 local c=crew();local a,b=round.mine,round.other
 if not a.foul and not (a.rt and a.et) or not b.foul and not (b.rt and b.et) then round=nil;return end
 local who,by=M.judge(a,b)
 local n=c and c.name(round.id) or "Friend"
 local s=score[n] or {0,0};score[n]=s
 if who>0 then s[1]=s[1]+1 elseif who<0 then s[2]=s[2]+1 end
 M.last={who=who,by=by,mine=a,other=b}
 tell((who>0 and "You beat "..n or who<0 and n.." wins" or "Dead heat with "..n)..(by and string.format(" by %.3f s",by) or "").."   /   You: "..time(a).."   /   "..n..": "..time(b)..string.format("   /   %d – %d",s[1],s[2]))
 round=nil
end
function M.lane(name)
 local c=crew();if not c then return end
 -- Both trees have to be up before either may drop.
 local staged=M.armed~=nil and clock-M.armed<.3
 M.sent=M.sent or 0
 if clock-M.sent>.25 or M.was~=staged then M.sent=clock;M.was=staged;c.send({t="race",k="lane",lane=name,staged=staged}) end
end
function M.onUpdate(_,dt) clock=clock+(dt or 0) end
function M.debug() return {them=them,round=round,clock=clock} end
return M
