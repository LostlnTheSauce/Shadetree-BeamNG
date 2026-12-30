-- One car per regular, keyed by customer rather than ticket. A seat
-- lives either in the bay or in the owner's garage, never in both.
local M={}
local paints={
 {.34,.10,.07,1},{.36,.52,.58,1},{.16,.21,.25,1},{.8,.72,.59,1},{.24,.32,.21,1},
 {.62,.27,.13,1},{.38,.31,.23,1},{.22,.33,.45,1},{.64,.61,.51,1},{.48,.09,.08,1}
}
local limits={190,35,315,65,80,110,55,85,290,225}
local function key(i) return "c"..i end
local function record(c,i)
 return c.cars093 and c.cars093[key(i)]
end
local function identity(c,i)
 return {cust=i,id=string.format("BA%02d-%04d",i,(c.seed*43+i*887)%10000),
   miles=28000+(c.seed*71+i*20183)%134000,history={}}
end
local function each(j,fn)
 for _,v in pairs(j.engine090 and j.engine090.installed or {}) do fn(v) end
 for _,corner in pairs(j.running090 or {}) do
  for _,v in pairs(corner.parts) do if v then fn(v) end end
 end
end
local function transfer(j)
 local body=j.engine090 and j.engine090.body
 if j.engine090 then j.engine090.replaced.carb=nil end
 for k in pairs(body or {}) do
  if type(k)=="string" and (k:match("^shop090_") or k:match("^paid093_")) then body[k]=nil end
 end
 each(j,function(v)
  -- The owner paid on the last visit. Carry the actual component, its
  -- serial, settings and wear, never an old sale or refund permission.
  local p=v.part090
  p.owner,p.invoice090,p.parcel,p.refund=j.n,nil,nil,nil
  v.run500,v.drive240,v.sku120,v.source,v.minor,v.repair510,v.key=nil,nil,nil,nil,nil,nil,nil
 end)
end
local function wear(v,w)
 if v then v.part090.wear=w end
end
local function age(j,miles)
 local function add(w)
  if w>=64 then return w end
  return math.min(64,w+math.ceil(miles/900))
 end
 each(j,function(v) wear(v,add(v.part090.wear)) end)
 for _,corner in pairs(j.running090 or {}) do
  for k,w in pairs(corner.wear) do
   local v=corner.parts[k]
   corner.wear[k]=v and v.part090.wear or add(w)
  end
 end
end
local function fail(j,id)
 local e=j.engine090
 if id=="plugs" then id="bayPlug"..(1+(j.n*5+3)%8)
 elseif id=="ground" then id="bayGround" end
 if e then
  if id=="carb" and e.body then e.body.bowl1,e.body.jets1=80,80 end
  local v=e.installed[id]
  if v then
   if id=="battery" then v.part090.charge=9 end
   wear(v,math.max(90,v.part090.wear))
  end
 end
 local side=id:sub(-2)
 local a=j.running090 and j.running090[side]
 if not a then return end
 local front=side:sub(1,1)=="F"
 local function worn(k)
  a.wear[k]=math.max(90,a.wear[k])
  wear(a.parts[k],a.wear[k])
  if k=="hub" and a.parts[k] then a.parts[k].part090.pressed=nil end
 end
 local type=id:sub(1,-3)
 if type=="brake" then worn(front and "pad" or "shoe");worn(front and "disc" or "drum")
 elseif type=="shock" or type=="damp" then worn(front and "shock" or "rearShock")
 elseif type=="play" then worn("hub")
 elseif type=="roll" then worn("caliper") end
end
function M.start(c,j,T)
 local r=record(c,j.cust) or identity(c,j.cust)
 c.cars093=c.cars093 or {}
 c.cars093[key(j.cust)]=r
 j.budget093=limits[j.cust]+math.min(80,(c.customers[j.cust] or 0)*15)
 if not r.n then return end
 local delta=r.deferred and 14+(j.n*7)%120 or 720+(j.n*391+c.seed)%2900
 r.miles=math.min(9999999,r.miles+delta)
 j.engine090,j.running090=r.engine090,r.running090
 r.engine090,r.running090,r.n=nil,nil,nil
 transfer(j)
 age(j,delta)
 for _,id in ipairs(T.need) do fail(j,id) end
 if T.hidden then fail(j,T.hidden) end
end
function M.last(c,i)
 local r=record(c,i)
 return r and r.last,r and r.deferred
end
function M.finish(c,j,T,total,deferred,comp)
 local r=record(c,j.cust)
 if not r and (j.engine090 or j.running090) then
  r=identity(c,j.cust)
  c.cars093=c.cars093 or {}
  c.cars093[key(j.cust)]=r
 end
 if not r then return end
 local action
 if total then
  local jobs={}
  for _,id in ipairs(T.need) do jobs[#jobs+1]=comp[id].part end
  if T.hidden and j.approved093 then jobs[#jobs+1]=comp[T.hidden].part end
  action=table.concat(jobs,", ").."   /   $"..total
  if deferred then action=action..(j.approved093==false and "   /   Declined " or "   /   Follow-up ")..comp[T.hidden].part end
 else
  action="Collected unfinished. Remaining work handled elsewhere."
  -- Preserve all installed sound seats even after collection in pieces.
  -- Anything missing or failed is the owner's responsibility off-site.
  local e=j.engine090
  if e then
   e.off,e.turns,e.coolant={},{},100
   for k,v in pairs(e.installed) do
    if v.part090.wear>=70 or (v.part090.charge or 100)<25 then e.installed[k],e.replaced[k]=nil,nil end
   end
   if e.body and (not shadetree_metering900 or not shadetree_metering900.rebuild065.checkCustomer({carb=e.body})) then e.body=nil end
  end
  for side,a in pairs(j.running090 or {}) do
   for k,w in pairs(a.wear) do
    local v=a.parts[k]
    if v==false or v and v.part090.wear>=65 then a.parts[k]=nil end
    a.wear[k]=a.parts[k] and a.parts[k].part090.wear or w>=65 and 10 or w
   end
   j.running090[side]={parts=a.parts,wear=a.wear,turn={},adjust=2,retained=true}
  end
 end
 transfer(j)
 r.n,r.last,r.deferred=j.n,j.tpl,deferred
 r.engine090,r.running090=j.engine090,j.running090
 table.insert(r.history,1,string.format("%d mi   /   %s",r.miles,action):sub(1,230))
 if #r.history>5 then table.remove(r.history) end
end
function M.decorate(c,j,r)
 local a=record(c,j.cust) or identity(c,j.cust)
 r.odometer093,r.id093,r.paint093,r.paint141=a.miles,a.id,paints[j.cust],j.cust
 r.budget093,r.approved093=j.budget093,j.approved093
end
function M.describe(c,i,lines)
 local a=record(c,i) or identity(c,i)
 lines[#lines+1]=string.format("%s   /   %d mi",a.id,a.miles)
 for n=1,math.min(2,#a.history) do lines[#lines+1]="Previous   /   "..a.history[n] end
 return lines
end
function M.valid(c,count,int,engine,running,freight,seen)
 if type(c)~="table" or not int(c.seed,1,9999999)
  or c.job~=nil and (type(c.job)~="table" or not int(c.job.cust,1,count)) then return false end
 if c.cars093==nil then return not (c.job and c.job.budget093) end
 if type(c.cars093)~="table" then return false end
 if c.job and c.job.budget093 and not record(c,c.job.cust) then return false end
 local ok=true
 for k,r in pairs(c.cars093) do
  if type(r)~="table" or not int(r.cust,1,count) or k~=key(r.cust) or not int(r.miles,0,9999999)
    or r.id~=identity(c,r.cust).id or type(r.history)~="table" or #r.history>5 then return false end
  for i,v in pairs(r.history) do if not int(i,1,#r.history) or type(v)~="string" or #v>230 then return false end end
  if r.last and not int(r.last,1,28) or r.deferred and not (int(r.deferred,14,18) or r.deferred==27) then return false end
  if c.job and c.job.cust==r.cust then
   if r.n or r.engine090 or r.running090 then return false end
  else
   if not int(r.n,1,2147483647) or not engine.valid(r,{}) or not running.valid(r)
    or not engine.closed(r) or not running.closed(r) then return false end
   each(r,function(v)
    if v.part090.owner~=r.n or not freight.validPart(v,seen) then ok=false end
   end)
  end
 end
 return ok
end
return M
