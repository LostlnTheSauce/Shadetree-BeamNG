-- Corrosion on the project car's own battery clamps. It grows with running
-- time, costs starter current, and is found by looking or with the meter.
-- d.systems.crud120: 0-100 for each clamp. Missing means clean.
-- d.systems.eaten120: strands under the clamp are gone. Brushing cannot help.
local M={}
local sides={ground=true,positive=true}
local EATEN,LEFT=70,46
local function amount(s,k) return s and s.crud120 and s.crud120[k] or 0 end
M.amount=amount
function M.valid(s)
 for _,key in ipairs({"crud120","eaten120"}) do
  local t=s[key]
  if t~=nil then
   if type(t)~="table" then return false end
   for k,n in pairs(t) do
    if not sides[k] then return false end
    if key=="crud120" and not (type(n)=="number" and n>=0 and n<=100) or key=="eaten120" and n~=true then return false end
   end
  end
 end
 return true
end
function M.set(s,k,n)
 s.crud120=s.crud120 or {}
 s.crud120[k]=n>0 and math.min(100,n) or nil
 if n>=EATEN then s.eaten120=s.eaten120 or {};s.eaten120[k]=true end
 if not next(s.crud120) then s.crud120=nil end
end
-- Share of the starter's current one clamp still carries. A light crust costs
-- nothing you would notice. Past 90 the relay clicks and nothing turns.
function M.share(s,k)
 local n=amount(s,k)
 if n>=90 then return 0 end
 return 1-.62*math.max(0,math.min(1,(n-28)/62))^1.35
end
function M.quality(s)
 local q=M.share(s,"ground")*M.share(s,"positive")
 if q>=1 then return 1 end
 return q<.24 and .001 or math.floor(q*1000+.5)/1000
end
-- Volts lost in a clamp while the starter pulls through it.
function M.drop(s,k)
 local a=M.share(s,k)
 return a>=1 and .1 or .1+6.6*(1-a)
end
-- About nine hours of running from clean to a click. Both posts gas, the
-- positive one a little more.
function M.age(s,dt)
 if not s or (s.fitted.battery or 0)==0 then return false end
 local moved,step=false,false
 for k,rate in pairs({ground=.0027,positive=.0031}) do
  if s.links[k] then
   local was=amount(s,k)
   if was<100 then
    M.set(s,k,was+dt*rate)
    moved=true
    step=step or math.floor(was/4)~=math.floor(amount(s,k)/4)
   end
  end
 end
 return moved,step
end
local function done(k,floor)
 return (k=="ground" and "Black (-)" or "Red (+)").." battery clamp is clean"..(floor>0 and "   /   Copper strands are eaten away under it" or "")
end
-- One notch of the brush on a clamp that is off its post.
function M.scrub(s,k)
 local n=amount(s,k)
 if s.links[k] then return false,"Take the clamp off its post first" end
 local floor=s.eaten120 and s.eaten120[k] and LEFT or 0
 if n<=floor then return false,done(k,floor) end
 M.set(s,k,math.max(floor,n-9))
 if amount(s,k)<=4 and floor==0 then M.set(s,k,0) end
 return true,amount(s,k)<=floor and done(k,floor) or "Scrubbing"
end
-- A new cable goes on. Returns the old one's wear.
function M.renew(s,k,wear)
 local old=amount(s,k)
 if s.eaten120 then s.eaten120[k]=nil;if not next(s.eaten120) then s.eaten120=nil end end
 M.set(s,k,wear or 0)
 return old
end
function M.model(n,k)
 if n<8 then return end
 return "crud120_"..(n<34 and 1 or n<68 and 2 or 3)..(k=="ground" and "a" or "b")
end
return M
