-- Performance jobs. Take a brief before driving. Only a new measured result
-- from the right car counts. Proof follows the slip or pull. Payment follows delivery.
local M={}
local fmt=string.format
local limit=2147483647
local function int(n,l,h) return type(n)=="number" and n%1==0 and n>=l and n<=h end
local function text(s) return type(s)=="string" and #s<=280 end
local function copy(t)
 if type(t)~="table" then return t end
 local x={};for k,v in pairs(t) do x[k]=copy(v) end;return x
end
local function state(b) return b.speed340 or {sales=0,earned=0} end
local function week(d)
 return math.floor((shadetree_clock600 and shadetree_clock600.minutes(d) or 0)/10080)
end
local function car(b) return b.motor600 and b.motor600.active or {id=1,name="Original Barstow"} end
local function signature(d)
 return shadetree_racing.fingerprint160(d,"Contract")
end
local function signed(d,j)
 return j and j.id==car(d.business).id and d.serial==j.serial
end
function M.valid(d)
 local b=d and d.business
 local s=type(b)=="table" and b.speed340 or nil
 if s==nil then return true end
 if type(s)~="table" or s.last~=nil and not text(s.last) then return false end
 for _,k in ipairs({"earned","sales"}) do if not int(s[k],0,limit) then return false end end
 local a=s.job
 if a==nil then return true end
 if type(a)~="table" or not int(a.n,1,5) or not int(a.id,1,limit) or not int(a.serial,1,limit)
  or not text(a.name) or not text(a.note) or not int(a.pay,1,20000) then return false end
 if (a.n~=1 and a.n~=4 and a.n~=5) or a.id==1 then return false end
 if a.tag~=nil and not text(a.tag) then return false end
 if a.proof~=nil and (not a.tag or not int(a.proof,1,200000)) then return false end
 return true
end
function M.liftBonus(d,j,need)
 local b=d.business
 if not (b.economy and b.car500 and b.car500.postLift) then return 0 end
 local seen,n={},0
 for _,k in ipairs(need) do
  local corner=k:match("^brake(..)$") or k:match("^shock(..)$") or k:match("^play(..)$") or k:match("^roll(..)$") or k:match("^damp(..)$")
  if corner and not seen[corner] then seen[corner]=true;n=n+1 end
 end
 return math.min(2,n)*35
end
local function rival(b,i)
 local r=b.racing500
 return shadetree_bracket900.callout340(r and r.b900,i)
end
local function briefs(b,s)
 local phase=s.sales%3
 local hp=220+phase*20
 local street=16.5-phase*.5
 local strip=13-phase*.3
 return {
  [1]={"Ada / street V8",5750+phase*300,fmt("At least %d wheel hp. Save a full-throttle dyno pull spanning 800 rpm in one gear.",hp),hp},
  [4]={"June / weekend driver",6300+phase*250,fmt("Run a clean quarter under %.1f s on street tires and pump gas at Alder.",street),street},
  [5]={"Nate / drag car",10200+phase*600,fmt("Run a clean quarter under %.1f s at Alder. Any tire, any power adder.",strip),strip}
 }
end
local function parked(b,id)
 local m=b.motor600
 for k,c in ipairs(m and m.cars or {}) do if c.id==id then return c,k end end
end
local function delivery(d,j)
 local b=d.business
 if not j.proof then return nil,"Prove the build first." end
 if car(b).id==j.id then return nil,"Switch to your own car in My cars to park this one for delivery." end
 local c,k=parked(b,j.id)
 if not c or not c.paid or (b.career700 and b.career700.truck==j.id) then return nil,"Reserved vehicle unavailable." end
 if c.engine.serial~=j.serial or c.engine.service.stage~="vehicle" then return nil,"Refit the tested engine." end
 local temp=setmetatable({business={car500=c.car500},vehicle600=c.vehicle600},{__index=c.engine})
 if signature(temp)~=j.tag then return nil,"Setup changed. Run the car again." end
 local why=shadetree_ownership600.issue340(c)
 if why then return nil,why end
 return k
end
local function blocked(d)
 local b=d.business
 if not b.economy then return "Cash career required." end
 local c=car(b)
 if c.id==1 or not c.paid or not c.price or b.career700 and b.career700.truck==c.id then
  return "Buy a project at MotorMart and switch to it in My cars. Your original car stays yours."
 end
 if not d.service or d.service.stage~="vehicle" then return "Install the engine first." end
end
local function rivalIndex(d) return week(d)%7+1 end
function M.view(d)
 local b=d.business
 local s=state(b)
 local list=briefs(b,s)
 local a=s.job
 local t={done=s.sales,earned=s.earned,last=s.last,offers={}}
 local name,build,w,l=rival(b,rivalIndex(d))
 t.rival={name=name,build=build,w=w,l=l}
 if a then
  local desc=list[a.n]
  local row={n=a.n,title=desc[1],pay=a.pay,detail=desc[3],note=a.note,car=a.name.." / #"..a.serial}
  if not signed(d,a) then row.note="Switch back to "..row.car..". "..a.note end
  if a.proof then
   local ok,why=delivery(d,a)
   local proof=a.n==1 and fmt("%.1f whp",a.proof/10) or fmt("%.3f s",a.proof/1000)
   if signed(d,a) and signature(d)~=a.tag then why="Setup changed. Test again or restore the proven setup." end
   row.note=proof.." verified. "..(why or "Ready to sell the complete car.")
   row.sell=ok~=nil
  end
  t.job=row
 else
  t.why=blocked(d)
  for _,n in ipairs({1,4,5}) do
   local v=list[n]
   local tip=v[3]
   if not t.why then
    tip=tip..fmt(" $%d after purchase, before parts.",v[2]-car(b).price)
    t.project=car(b).name
   end
   t.offers[#t.offers+1]={n=n,title=v[1],pay=v[2],detail=tip}
  end
 end
 return t
end
local function pay(d,s,a)
 local b=d.business
 local value=a.pay
 if b.cash+value>limit then return false end
 local title=briefs(b,s)[a.n][1]
 b.cash=b.cash+value
 local gain=12
 b.rep500=math.min(limit,(b.rep500 or 0)+gain)
 s.earned=math.min(limit,s.earned+value)
 s.sales=math.min(limit,s.sales+1)
 s.last=fmt("%s  /  +$%d  /  +%d rep",a.name,value,gain)
 local log={{name=title.."   /   "..a.name,spec=fmt("+$%d   /   +%d rep",value,gain),tip=a.note}}
 for i=1,math.min(39,#b.journal) do log[i+1]=b.journal[i] end
 b.journal=log;s.job=nil
 return true
end
-- Wrap actions in the same transaction as the saved record. A customer
-- purchase is confirmed in a second click and only consumes a parked car.
function M.act(d,n,save,confirm)
 local b=d.business
 if not b.economy or not int(n,1,9) or not save then return false,"Cash career required." end
 local s=copy(state(b))
 local list=briefs(b,s)
 local a=s.job
 local old,cash,rep,log,race=b.speed340,b.cash,b.rep500,b.journal,copy(b.racing500)
 local k,sold
 local msg
 if n==3 then
  local ok,why=shadetree_racing.callout340(d,rivalIndex(d))
  if not ok then return false,why end
  msg=why
 elseif n==8 and a then
  if confirm~="cancel"..a.serial then return false,"Cancel this sale? You keep the car. Press again.","cancel"..a.serial end
  s.job=nil;msg="Sale canceled. No car changed hands."
 elseif n==9 and a then
  local why
  k,why=delivery(d,a)
  if not k then return false,why end
  local key="sell"..a.id.."/"..a.serial.."/"..a.tag
  if confirm~=key then return false,"Press again to permanently sell "..a.name.." with all fitted parts for $"..a.pay..".",key end
  if not pay(d,s,a) then return false,"Account full." end
  sold=table.remove(b.motor600.cars,k)
  msg="Delivered. "..s.last
 elseif list[n] and not a then
  local why=blocked(d)
  if why then return false,why end
  local note=n==1 and "Take the car to the roller dyno. Press Alt K to start." or "Take the car to Alder for a timed pass."
  s.job={n=n,id=car(b).id,serial=d.serial,name=car(b).name,pay=list[n][2],note=note}
  msg="Booked "..list[n][1]..". "..note
 else return false,"Review the current buyer." end
 b.speed340=s
 local ok,saved=pcall(save,d)
 if ok and saved then return true,msg end
 if sold then table.insert(b.motor600.cars,k,sold) end
 b.speed340,b.cash,b.rep500,b.journal,b.racing500=old,cash,rep,log,race
 return false,"Save failed. No deal or charge."
end
-- Called only from the validated timing/pull paths. Never replay history.
function M.result(d,row,hp,loaded)
 local b=d.business
 local s=copy(b.speed340)
 local a=s and s.job
 if not signed(d,a) or not b.economy then return end
 if hp then
  if a.n~=1 or hp<1 or hp>20000 then return end
 elseif a.n==1 or not row or row.kind~="drag" then return end
 b.speed340=s
 local function feedback(msg) a.note=msg;return msg end
 if row and (not row.valid or not (row.elapsed>0 and row.elapsed<100)) then return feedback("No clean slip. Retry without a red light or a lane change.") end
 local target=briefs(b,s)[a.n][4]
 if hp then
  if (loaded or 0)<800 then return feedback("Hold full throttle for 800 rpm in one gear.") end
  if hp<target then return feedback(fmt("%.1f whp. Find %.1f more at the wheels.",hp,target-hp)) end
  a.proof=math.floor(hp*10+.5)
 else
  if a.n==4 then
   if not shadetree_racing.class(d,21) then return feedback("Fit street, rally or sport tires on all four wheels.") end
   if (d.tune and d.tune.fuel or 1)>2 then return feedback("Use 87 or 93 pump gas.") end
  end
  local ms=math.floor(row.elapsed*1000+.5)
  if ms>=target*1000 then return feedback(fmt("%.3f s. Find another %.3f s to beat the target.",ms/1000,ms/1000-target+.001)) end
  a.proof=ms
 end
 a.tag=signature(d)
 return feedback("Qualified. Switch cars in My cars, then confirm the sale in Work > Performance jobs.")
end
return M
