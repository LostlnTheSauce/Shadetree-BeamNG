-- One local at a time. The next driver up, the time that beats them, and the
-- part they put up. racing.lua owns the race, the money and the record.
local M={}
local order={19,20,21,22,23,24,25}
local cars={[19]="353 Sport",[20]="353 four-speed",[21]="423 Sport",[22]="blown 423",[23]="423 four-barrel",[24]="boosted street car",[25]="strip car"}
M.order,M.cars=order,cars
local function heads(sku) return {{k="head",sku=sku},{k="head",sku=sku}} end
local function kit(crank,rod,piston)
 local t={{k="crank",sku=crank}}
 for i=1,8 do t[i+1]={k="piston",sku=piston,rod=rod} end
 return t
end
-- Real parts, boxed like any order. Loose engine parts or a top end spare.
local prizes={
 [19]={"Street 268 camshaft",parts=function() return {{k="cam",sku=3}} end},
 -- Every garage starts with the shop 4V and its dual plane, so Jimmy puts up
 -- better ones. Catalog entries, first one not bought yet.
 [20]={"Tri-County 600 vacuum and Canyon Air-Gap Dual",inlet={{"quad","c",{3,4,2}},{"dual","i",{3,2,4}}}},
 [21]={"Street alloy heads",parts=function() return heads(7) end},
 [22]={"Street / Strip camshaft",parts=function() return {{k="cam",sku=4}} end},
 [23]={"Competition alloy heads",parts=function() return heads(8) end},
 [24]={"Competition camshaft",parts=function() return {{k="cam",sku=5}} end},
 [25]={"Forged 383 rotating kit",parts=function() return kit(4,5,9) end}
}
local function inlet(d,p)
 local C=shadetree_catalog900
 local own=d and d.catalog900 and d.catalog900.owned or {}
 local out,title={},{}
 for n,s in ipairs(p.inlet) do
  local id=s[3][1]
  for _,i in ipairs(s[3]) do if not own[s[2]..i] then id=i;break end end
  local part=(s[1]=="quad" and C.carbs or C.intakes)[id]
  out[n]={k=s[1],id=id,token=s[2]..id,name=part[1],model=s[1]=="dual" and "inlet900"..id or part[5]=="vacuum" and "vac900" or "quad"}
  title[n]=part[1]
 end
 return out,table.concat(title," and ")
end
function M.prize(i,d)
 local p=prizes[i]
 if not p then return end
 if p.inlet and d and shadetree_catalog900 then local _,name=inlet(d,p);return name end
 return p[1]
end
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end
 return u
end
-- Everything an order can touch, so a failed save leaves no free part behind.
function M.hold(d)
 local a,b,c,e=copy(d.delivery170),copy(d.carry1000),d.business.time600~=nil and copy(d.business.time600) or nil,copy(d.catalog900)
 return function() d.delivery170,d.carry1000,d.business.time600,d.catalog900=a,b,c,e end
end
function M.pay(d,i)
 local p=prizes[i]
 local carry,bay=shadetree_carry1000,shadetree_bay1000
 if not p or not carry or not bay or not shadetree_delivery170 or not d.bay1000 then return false end
 if p.inlet and not shadetree_catalog900 then return false end
 if d.delivery170 and #d.delivery170.orders>=98 then return false end
 if p.parts then
  local ok=carry.ship090(d,p[1],p.parts())
  return ok and p[1] or false
 end
 local undo=M.hold(d)
 local list,name=inlet(d,p)
 for _,s in ipairs(list) do
  if not bay.deliver120(d,s.k,s.model,s.name,s.id) then undo();return false end
  -- Same record a bought one gets.
  local c=d.catalog900 or shadetree_catalog900.new()
  c.issued090=c.issued090 or {}
  c.owned[s.token],c.issued090[s.token]=true,true
  d.catalog900=c
 end
 return name
end
-- book: Wes score, others: per driver record, rivals: racing.lua's roster.
-- The first driver not beaten yet whose class this car fits. If it fits none
-- of them, name the first one and say what the class asks for.
function M.next(d,wins,rivals,events,class)
 local left,closed=0,nil
 local cash=d.business.economy and d.business.cash or nil
 local pick
 for _,i in ipairs(order) do
  if not wins(i) then
   left=left+1
   local ok,rule=class(d,i)
   if ok and not pick then pick=i elseif not ok and not closed then closed={i,rule} end
  end
 end
 if left==0 then return {done=true} end
 local i=pick or closed[1]
 local fee=cash and events[i][2] or 0
 return {id=i,name=rivals[i][1],car=cars[i],target=rivals[i][3],line=rivals[i][6],fee=fee,purse=cash and (i==19 and 175 or events[i][3]) or 0,
  prize=cash and M.prize(i,d) or nil,left=left,rule=not pick and closed[2] or nil,short=cash and cash<fee or nil}
end
-- What the slip says about the time you are chasing. No hint about why.
function M.gap(t,r)
 if not r or r.done or not t.valid or not t.quarter then return end
 local gap=t.quarter-r.target
 if gap>0 then return string.format("%s runs %.1f. You are %.2f s away.",r.name,r.target,gap) end
 return string.format("%s runs %.1f. This pass was %.2f s under it.",r.name,r.target,-gap)
end
-- What Wes has to say about your last meeting. Only the slip both of you hold:
-- times, lights and who got there first. Never a word about the car's faults.
function M.talk(runs,score)
 local last,prev
 for _,t in ipairs(runs or {}) do
  if t.opponent=="Wes" and t.physical and not t.ticket then
   if not last then last=t elseif t.valid then prev=t;break end
  end
 end
 if not last then return end
 local f=string.format
 if not last.valid then
  if tostring(last.result):lower():find("red") then return {win=false,text="You left before the tree did. Green one's at the bottom."} end
  return
 end
 local you,him=last.quarter or last.elapsed,last.otherET
 if not you or not him or last.reason=="Dead heat" then return {win=false,text="Dead heat. Nobody's going to believe either of us."} end
 local gap,rt=you-him,last.rt or 0
 local text
 if last.win then
  if gap>0 then text=f("My car was %.2f quicker and you got me on the light. I was looking at my radio.",gap)
  elseif gap< -1.5 then text=f("%.1f seconds. What did you do to that thing?",-gap)
  elseif gap< -.3 then text=f("You had me by %.2f. I'm not making excuses. I'm making phone calls.",-gap)
  else text=f("%.2f. That's not beating me, that's a rounding error.",-gap) end
  local w=score and score.w or 1
  if w==1 then text=text.." I've got a 423 next time." elseif w==2 then text=text.." I found a Kingsnake. You'll hear it." end
 elseif gap<0 then text=f("You had the quicker car by %.2f and still lost. Try waking up before the green.",-gap)
 elseif rt>1.2 then text=f("Green means go. You sat there for %.1f seconds. I counted.",rt)
 elseif prev and (prev.quarter or 0)-you>.2 then text=f("%.1f quicker than last time. Now you only lose by %.1f.",prev.quarter-you,gap)
 elseif prev and you-(prev.quarter or you)>.2 then text=f("%.1f slower than last time. Are you fixing it or taking it apart?",you-prev.quarter)
 elseif gap>2.5 then text=f("%.1f seconds. I had time to get a hot dog.",gap)
 elseif gap>1 then text=f("%.1f back. I could see you in the mirror. Barely.",gap)
 elseif gap>.3 then text=f("%.2f back. Close enough to hear, not close enough to worry.",gap)
 else text=f("%.2f. Fine, that one made me sweat. Don't tell anybody.",gap) end
 return {win=last.win or false,text=text}
end
return M
