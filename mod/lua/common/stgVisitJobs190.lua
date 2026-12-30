-- Basic jobs on a customer's whole car (visit184). One ordinary problem each.
-- The customer says what they noticed. The game never says which part it is:
-- several causes share a complaint, and the price belongs to the complaint.
--  M.rows(d,c,x,add)  rows for the laptop's Work page
-- x comes from service600: rate, economy, award(n), pay(n), log(name,spec,tip)
--
-- Adding to it:
--  A new complaint is one more entry in kinds.
--  A new sort of job is one more entry in M.types: offer, valid, card, start.
--  A new thing a customer can ask for is one more entry in M.goals: valid, met.
-- A job keeps its own goals, words and price in the save, and everything is
-- named, never numbered. Lists here can change without touching a job that is
-- already open. Hand back, pay and the laptop only ever look at the goals.
local M={}
local fmt,min,max=string.format,math.min,math.max
local LIMIT=2147483647
local GOOD=45 -- a part at or under this wear no longer causes the complaint
local people={"Marlene Ortiz","Curtis Webb","Joanne Pruitt","Terry Vance","Lena Hodge","Ray Kowalski","Dottie Marsh","Neil Abbott",
 "Gus Halloran","Wanda Fitch","Earl Dobbins","Rosa Medina","Clyde Barker","Peggy Lund","Hank Sorrell","Ida Novak"}
-- say, hours, parts, causes. A cause is a list of {wear row, low, high}.
local kinds={
 {id="shake",say="It shakes at a stop light and smells of gas.",hours=.9,parts=24,
  causes={{{"h57",74,90}},{{"h58",74,90}},{{"h59",74,90}},{{"h60",74,90}},{{"h61",74,90}},{{"h62",74,90}},{{"h63",74,90}},{{"h64",74,90}}}},
 {id="puddle",say="There's a green puddle under the front every morning.",hours=1.4,parts=95,
  causes={{{"pump",72,88}},{{"upperHose",72,88}},{{"lowerHose",72,88}},{{"radiator",72,88}}}},
 {id="brakes",say="It squeals when I brake, and now it has started to grind.",hours=1.4,parts=60,
  causes={{{"runpad1:1",84,95},{"runpad2:1",84,95}},{{"runshoe3:1",84,95},{"runshoe4:1",84,95}}}},
 {id="slip",say="The engine revs up but the car doesn't pull away like it should.",hours=3.5,parts=150,causes={{{"clutchWear",86,95}}}},
 {id="highway",say="It runs fine in town and falls flat on the highway.",hours=.8,parts=20,causes={{{"clog",76,90}}}},
 {id="light",say="The battery light flickers when I turn the headlights on.",hours=.8,parts=28,causes={{{"auxBelt",86,95}}}},
 {id="start",say="Some mornings I have to turn the key two or three times.",hours=.7,parts=15,causes={{{"positive",66,78}},{{"ground",66,78}}}},
 {id="bounce",say="It keeps bouncing after every dip in the road.",hours=1.8,parts=100,
  causes={{{"runshock1:1",84,95},{"runshock2:1",84,95}},{{"runrearShock3:1",84,95},{"runrearShock4:1",84,95}}}},
 {id="clunk",say="Something clunks up front when I go over a bump.",hours=2.2,parts=140,
  causes={{{"runlower1:1",82,94}},{{"runlower2:1",82,94}},{{"runupper1:1",82,94}},{{"runupper2:1",82,94}}}},
 {id="hum",say="There's a hum that gets louder the faster I go.",hours=1.4,parts=99,causes={{{"runhub1:1",82,93}},{{"runhub2:1",82,93}}}}
}
M.kinds=kinds
local byId={}
for _,k in ipairs(kinds) do assert(not byId[k.id]);byId[k.id]=k end
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function common(n) return extensions and require(n) or dofile("mod/lua/common/"..n..".lua") end
local function rng(seed)
 local s=seed%LIMIT*48271%LIMIT
 if s==0 then s=1 end
 local function r(a,b) s=s*16807%LIMIT;return a+math.floor(s/LIMIT*(b-a+1)) end
 for _=1,4 do r(1,9) end
 return r
end
local function V() return shadetree_visit184 end
-- The player's own record, also while the customer's car is the one open.
local function home(d) return V().isProjection(d) and V().main() or d end
local function car(d)
 -- The laptop's preview copy carries the open mark without its projection.
 local v=d.business and d.business.visit184
 if v and v.open and V().main() then d=V().main() end
 return V().record(d)
end
M.car=car
local function text(s,n) return type(s)=="string" and #s>0 and #s<=n and not s:find("%c") end
-- What a customer can ask for. ctx: x the car as the shop's tools see it, v its record.
M.goals={
 -- A part is there and no more worn than this, whichever make of part it is.
 wear={valid=function(g) return text(g.part,40) and type(g.max)=="number" and g.max>=0 and g.max<=100 end,
  met=function(g,ctx)
   local base=g.part:match("^(run.-):") or g.part
   local v
   ctx.rows=ctx.rows or common("stgDevWear151").list(ctx.x)
   for _,r in ipairs(ctx.rows) do if not r.off and (r.id==base or r.id:match("^(run.-):")==base) then v=r.v end end
   return v~=nil and v<=g.max
  end}
}
M.types={}
function M.validJob(j)
 if j==nil then return true end
 if type(j)~="table" or not M.types[j.type] or not text(j.id,40) or not int(j.quote,0,99999) or type(j.paid)~="boolean"
  or not int(j.hurt,0,999) or j.back~=nil and j.back~=true or type(j.goals)~="table" or #j.goals<1 or #j.goals>12 then return false end
 for k in pairs(j.goals) do if not int(k,1,#j.goals) then return false end end
 for _,g in ipairs(j.goals) do local G=type(g)=="table" and M.goals[g.kind];if not G or not G.valid(g) then return false end end
 return true
end
function M.valid(c)
 local v=c.visit190
 if v==nil then return true end
 if type(v)~="table" or not int(v.next,1,LIMIT) or type(v.offers)~="table" or #v.offers>3 then return false end
 for k in pairs(v.offers) do if not int(k,1,#v.offers) then return false end end
 for _,o in ipairs(v.offers) do
  local T=type(o)=="table" and M.types[o.type]
  if not T or not text(o.who,48) or not int(o.seed,1,LIMIT-1) or not T.valid(o) then return false end
 end
 return true
end
-- Three callers with different complaints. They wait until they are passed on.
local function roll(c,busy)
 local v=c.visit190
 if not v then v={next=1,offers={}};c.visit190=v end
 local used,who={},{}
 if busy then who[busy.owner]=true;if busy.job then used[busy.job.id]=true end end
 for _,o in ipairs(v.offers) do used[o.id],who[o.who]=true,true end
 while #v.offers<3 do
  local r=rng(c.seed*7+v.next*7919)
  v.next=v.next%(LIMIT-1)+1
  local i=r(1,#people)
  while who[people[i]] do i=i%#people+1 end
  who[people[i]]=true
  -- One sort of job so far. Others get their turn here.
  local o=M.types.repair.offer(r,used)
  o.type,o.who,o.seed=o.type or "repair",people[i],r(1,LIMIT-1)
  used[o.id]=true
  v.offers[#v.offers+1]=o
 end
 return v.offers
end
function M.price(k,rate) return math.floor(((k.hours+.5)*rate+k.parts*1.3)/5+.5)*5 end
local function count(v)
 local n,seen=0,{}
 for _,k in ipairs({"damage420","impact410"}) do
  for slot,x in pairs(type(v[k])=="table" and v[k] or {}) do if x and not seen[slot] then seen[slot]=true;n=n+1 end end
 end
 return min(n,999)
end
-- An ordinary fault. One cause of the complaint, the rest is up to the player.
M.types.repair={
 offer=function(r,used) local i=r(1,#kinds);while used[kinds[i].id] do i=i%#kinds+1 end;return {id=kinds[i].id} end,
 valid=function(o) return byId[o.id]~=nil end,
 card=function(o,rate) return {say=byId[o.id].say,pay=M.price(byId[o.id],rate),lines={byId[o.id].say,"Agreed price. You buy the parts."}} end,
 -- spec builds the car, see visit184.make. job travels with it.
 start=function(o,rate)
  local k,r=byId[o.id],rng(o.seed)
  local wear,goals={},{}
  for _,w in ipairs(k.causes[r(1,#k.causes)]) do wear[w[1]]=r(w[2],w[3]);goals[#goals+1]={kind="wear",part=w[1],max=GOOD} end
  return {seed=o.seed,owner=o.who,complaint=k.say,wear=wear},{id=k.id,quote=M.price(k,rate),goals=goals}
 end
}
function M.spec(o,rate,paid)
 local spec,job=M.types[o.type].start(o,rate)
 job.type,job.paid,job.hurt=o.type,paid,0
 return spec,job
end
function M.fixed(x,v,job)
 local ctx={x=x,v=v}
 for _,g in ipairs((job or v.job).goals) do if not M.goals[g.kind].met(g,ctx) then return false end end
 return true
end
-- What keeps the car from being driven home, in the words the shop uses.
function M.stuck(x)
 local why=shadetree_undercar.blocked(x)
 if why then return why end
 local p=x.vehicle600.panels
 if p.steer==0 then return "Steering wheel missing" end
 if p.seat_FL==0 then return "Fit driver seat" end
 local _,blocked,reason=shadetree_assembly.fault(x)
 return blocked and (reason or "It isn't together yet") or nil
end
-- Good parts traded for worse ones, things gone, and dents that are new.
function M.bill(v)
 local n=max(0,count(v.vehicle600)-v.job.hurt)
 for _,a in ipairs(V().changes(v)) do
  if a.kind=="worse" or a.kind=="other" and a.now>a.was+15 then n=n+1
  elseif a.kind=="fit" and (a.now==0 or a.now==nil or a.now==false) and a.was~=0 and a.was~=false and a.was~=nil then n=n+1 end
 end
 return min(v.job.quote,n*60)
end
function M.accept(d,c,x,o)
 if V().isProjection(d) or car(d) then return false,"Finish the car you have first" end
 local spec,job=M.spec(o,x.rate,x.economy)
 local ok,why=V().arrive(d,spec)
 if not ok then return false,why end
 local v=V().record(d)
 job.hurt=count(v.vehicle600)
 v.job=job
 for i,p in ipairs(c.visit190.offers) do if p==o then table.remove(c.visit190.offers,i);break end end
 return true,spec.owner.." is dropping it off outside"
end
local function gone(d)
 local id=V().id
 local ok,v=V().depart(d)
 if not ok then return false,v end
 V().forget()
 local obj=id and scenetree and scenetree.findObjectById(id)
 if obj then obj:delete() end
 return true
end
local function parked(d,v)
 if V().isProjection(d) or v.place=="bay" then return "Drive it outside first, then put your own car back in" end
end
function M.handback(d,c,x)
 local v=car(d)
 if not v or not v.job then return false,"No customer car here" end
 local why=parked(d,v)
 if why then return false,why end
 local copy=V().project(d)
 if not copy then return false,"Check the customer's car record" end
 why=M.stuck(copy)
 if why then return false,why end
 local j=v.job
 if not M.fixed(copy,v) then
  local first=not j.back
  j.back=true
  if first then x.award(-1) end
  return true,v.owner.." took it around the block and came back. \""..v.complaint.."\""
 end
 local off=M.bill(v)
 local ok,no=gone(d)
 if not ok then return false,no end
 local paid=j.paid and x.pay(j.quote-off) or 0
 x.award(off>0 and 0 or j.back and 2 or 4)
 c.done=min(LIMIT,c.done+1);c.earned=min(LIMIT,c.earned+paid)
 local story=v.owner.." drove it home"..(j.paid and fmt(" and paid $%d.",paid) or ".")
 if off>0 then story=story..fmt(" The car wasn't how they left it. They took $%d off.",off) end
 x.log(v.owner.."   /   "..v.name,j.paid and "$"..paid or "No charge",story)
 return true,story
end
function M.sendHome(d,c,x)
 local v=car(d)
 if not v then return false,"No customer car here" end
 local why=parked(d,v)
 if why then return false,why end
 local copy=V().project(d)
 if not copy then return false,"Check the customer's car record" end
 why=M.stuck(copy)
 if why then return false,why end
 local ok,no=gone(d)
 if not ok then return false,no end
 x.award(-3)
 local story=v.owner.." took it somewhere else."
 x.log(v.owner.."   /   "..v.name,"No charge",story)
 return true,story
end
function M.rows(d,c,x,add)
 local v=car(d)
 local offers=roll(c,v)
 if v then
  local j=v.job
  local pay=j and j.paid and j.quote or nil
  add({work511={name=v.owner,say=v.complaint,ready=false,due=nil},name=v.owner.."   /   "..v.name,
   spec=(v.place=="bay" and "In the bay" or "Parked outside")..(pay and fmt("   /   Pays $%d",pay) or ""),tip=v.complaint,
   action=j and "Hand back" or "Filed",lines={"Hand it back whenever you think it's done. You buy the parts."}},
   function() return M.handback(d,c,x) end)
  add({name="Send "..v.owner.." home",spec="No pay",tip="They'll take it to another shop.",action="Send home"},
   function(sure)
    if sure~="visit/"..v.owner then x.arm("visit/"..v.owner);return true,"Press again to send "..v.owner.." home without a repair" end
    return M.sendHome(d,c,x)
   end)
 end
 for _,o in ipairs(offers) do
  local card=M.types[o.type].card(o,x.rate)
  local terms=x.economy and "$"..card.pay or "Sandbox"
  add({work511=not v and {name=o.who,pay=card.pay,range=terms} or nil,name=o.who.."   /   Barstow",spec=terms,tip=card.say,
   action=v and "Bay busy" or "Accept job",lines=card.lines},
   function() return M.accept(d,c,x,o) end)
 end
 add({name="Pass on these customers",spec=#offers.." waiting",tip="Someone else will call.",action="Pass on these"},function()
  c.visit190.offers={}
  roll(c,v)
  return true,"New callers"
 end)
end
return M
