-- Graduated consequences of loose fasteners and tired gaskets. Only reads
-- states the assembly gates let an engine run with: rocker at the second
-- stop, carb nuts and intake bolts short of torque, a missing intake gasket
-- or crank seal, an open valve cover during inspection and worn head
-- gaskets. Wear creeps into existing health slots, oil and coolant seep
-- from the bottom end. Nothing breaks at once and nothing pops up.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local M={}
local min,max,floor=math.min,math.max,math.floor
local function clip(x) return min(1,max(0,x)) end
local function loss(x) return clip((x-28)/72) end
local function number(x,lo,hi) return type(x)=="number" and x==x and x>=lo and x<=hi end
-- Ceilings keep creeping wear below the levels that seize or crack parts.
local cap={lifter=70,seat=60,gasket=75,ring=55}
local rate={lifter=.012,seat=.006,gasket=.004,warp=.02,ring=.003,oil=.0009,spray=.0035,coolant=.012}
local last=setmetatable({},{__mode="k"})

function M.valid(d)
 if type(d)~="table" then return true end
 local c=d.consequences1000
 if c==nil then return true end
 if type(c)~="table" then return false end
 for k,v in pairs(c) do
  if k~="exposure" and k~="seep" then return false end
  if not number(v,0,1e9) then return false end
 end
 return true
end

local function rockers(d)
 local s=d.service
 local out={}
 if type(s)~="table" or type(s.torque)~="table" or type(s.rockers)~="table" then return out end
 for i=1,16 do
  if s.rockers[i] and s.torque[i]==2 then out[#out+1]=i end
 end
 return out
end
-- Intake air bypass. Loose carb nuts affect the plenum, but a gap at an
-- individual runner should only cook the seats on that bank.
local function gap(row,i)
 return type(row)=="table" and (3-(row[i] or 3)) or 0
end
local function missing(loc,b)
 if b==1 then return loc.oldL~=0 and loc.newL~=0 end
 return loc.oldR~=0 and loc.newR~=0
end
local function vacuum(d)
 local base=d.links and d.links.vacuum==false and .25 or 0
 for i=1,4 do base=base+gap(d.bolts,i)*.035 end
 local l,r=base,base
 for i=1,4 do l=l+gap(d.rail,i)*.06;r=r+gap(d.rail,i+4)*.06 end
 local cool=shadetree_systems and shadetree_systems.cool550
 if cool and cool.intake(d,1) then l=l+.31 end
 if cool and cool.intake(d,2) then r=r+.31 end
 return clip(l+(missing(d.loc or {},1) and .45 or 0)),clip(r+(missing(d.loc or {},2) and .45 or 0))
end
M.vacuum=vacuum
-- Air heard rushing in past any loose joint, tired gasket or open hose.
function M.leak(d) return max(vacuum(d)) end
function M.hiss(d,k)
 local i=tonumber(k:match("^rail(%d)$"))
 if i then
  local b=i<=4 and 1 or 2
  if missing(d.loc or {},b) or shadetree_systems and shadetree_systems.cool550 and shadetree_systems.cool550.intake(d,b) then return "Steady hiss along the gasket face" end
  if gap(d.rail,i)>0 then return "Sharp hiss at this runner" end
  if (i-1)%4~=0 and gap(d.rail,i-1)>0 or i%4~=0 and gap(d.rail,i+1)>0 then return "Faint hiss nearby" end
  return "Even intake pulses"
 end
 i=tonumber(k:match("^stud(%d)$"))
 if i then return gap(d.bolts,i)>0 and "Sharp hiss at the base" or "Even intake pulses" end
end

-- The distributor walks back only when revved under load with the
-- clamp loose. Idle tuning and brief throttle blips are safe. Keep
-- sub-degree vibration out of the save, persist actual base timing.
local slips=setmetatable({},{__mode="k"})
function M.slip(d,rpm,load)
 local s=d.spark
 if not s or not s.loose180 or not s.dist or s.timing<=-10 or
    shadetree_efi120 and shadetree_efi120.initial and shadetree_efi120.initial(d) then
  slips[d]=nil
  return
 end
 if rpm<1800 or not number(load,.22,1) then return end
 local x=slips[d]
 if not x or x.base~=s.timing then x={base=s.timing,total=0};slips[d]=x end
 x.total=x.total+.125*clip(rpm/4000)*(.5+.5*load)*(s.free186 and 2 or 1)
 if x.total<4 then return end
 x.total=x.total-4
 s.timing=s.timing-1
 x.base=s.timing
 local first=not x.warned
 x.warned=true
 return true,first
end
local function seals(d)
 local b=d.bottom
 if type(b)~="table" or (b.oil or 0)<=0 then return 0,0 end
 local seal=(b.frontSeal==false and .6 or 0)+(b.rearSeal==false and .6 or 0)
 if d.top and d.top.cover and d.top.seal==false then seal=seal+.6 end
 seal=seal+.6*engine186.cover(d)
 if b.pan and b.drainTurns096 then seal=seal+(3-b.drainTurns096)*.3 end
 local s=d.service
 local open=type(s)=="table" and type(s.covers)=="table" and ((s.covers[1]==false and 1 or 0)+(s.covers[2]==false and 1 or 0)) or 0
 return clip(seal),open
end
local function gaskets(d)
 local a=d.health and d.health.damage
 if not a then return 0,0 end
 return loss(a[78] or 0),loss(a[79] or 0)
end

local function creep(a,i,amount,ceiling)
 local v=a[i]
 if type(v)~="number" or v>=ceiling or amount<=0 then return false end
 a[i]=min(ceiling,v+amount)
 return floor(a[i])~=floor(v)
end

function M.tick(d,dt,rpm,load)
 if type(d)~="table" or not number(dt,0,10) or dt==0 then return false end
 rpm=number(rpm,0,20000) and rpm or 0
 load=clip(number(load,0,1) and load or 0)
 last[d]={rpm=rpm,load=load}
 if rpm<450 then return false end
 local c=d.consequences1000 or {}
 local changed=false
 local speed=clip(rpm/3000)*(.5+.5*load)
 local h=d.health
 local a=h and h.damage
 if a then
  -- A rocker at the second stop lets lash grow and pounds its lifter.
  for _,i in ipairs(rockers(d)) do
   if creep(a,64+floor((i+1)/2),rate.lifter*speed*dt,cap.lifter) then changed=true end
  end
  -- Lean bank under load burns exhaust seats, the slowest consequence.
  local l,r=vacuum(d)
  local lean=load*load*clip(rpm/2500)
  for i=1,8 do
   local bank=i<=4 and l or r
   if bank>.05 and creep(a,40+i,rate.seat*bank*lean*dt*3,cap.seat) then changed=true end
  end
  if max(l,r)*lean>0 then c.exposure=(c.exposure or 0)+max(l,r)*lean*dt end
  -- A weeping head gasket keeps eroding under heat and cylinder pressure.
  for b=1,2 do
   -- A head out of flat never clamps the new one evenly. Past .004 in it leaks early.
   local bow=h.warp097 and h.warp097[b] or 0
   if bow>4 and creep(a,77+b,rate.warp*clip((bow-4)/8)*(.3+load)*clip(rpm/2000)*dt,cap.gasket) then changed=true end
   local g=loss(a[77+b] or 0)
   if g>0 and creep(a,77+b,rate.gasket*g*(.3+load)*clip(rpm/2000)*dt,cap.gasket) then changed=true end
  end
  if changed and type(h.rev)=="number" then h.rev=h.rev%2147483646+1 end
 end
 local b=d.bottom
 if type(b)=="table" then
  local seal,open=seals(d)
  local oil=(seal*rate.oil+open*rate.spray*clip(rpm/2000))*clip(rpm/1000)*dt
  if oil>0 and number(b.oil,0,5) and b.oil>0 then
   local was=b.oil
   b.oil=max(0,b.oil-oil)
   c.seep=(c.seep or 0)+(was-b.oil)
   changed=true
  end
  local gl,gr=gaskets(d)
  local cool=(gl+gr)*rate.coolant*(.4+load)*dt
  if cool>0 and number(b.coolant,0,100) and b.coolant>0 then
   b.coolant=max(0,b.coolant-cool)
   changed=true
  end
 end
 if next(c) then d.consequences1000=c end
 return changed
end

local reasons={
 smoke="White exhaust smoke, sweet smell",
 leak="Oil weeping under the engine",
 tick="Light ticking from a valve cover",
 rough="Uneven idle with intake hiss",
 knock="Pinging under load"
}
function M.effects(d)
 local out={smoke=0,leak=0,tick=0,rough=0,knock=0}
 if type(d)~="table" then return out end
 local live=last[d] or {rpm=0,load=0}
 local running=live.rpm>=450
 local seal,open=seals(d)
 local gl,gr=gaskets(d)
 local g=max(gl,gr)
 out.leak=clip(seal*.8+open*.25+g*.3)
 if running then
  local l,r=vacuum(d)
  local idle=clip((1600-live.rpm)/900)
  local n=#rockers(d)
  local hot=d.bottom and clip(((100-(d.bottom.coolant or 100))/60)) or 0
  out.smoke=clip(g*(.55+.45*live.load)+open*.12+hot*g*.3)
  -- Coolant drawn into the ports past a missing intake gasket.
  local loc=d.loc or {}
  if (missing(loc,1) or missing(loc,2)) and d.bottom and (d.bottom.coolant or 0)>3 then out.smoke=max(out.smoke,.6) end
  out.tick=n>0 and clip(.3+n*.12)*(.6+.4*idle) or 0
  out.rough=clip((l+r)*.6*(.4+.6*idle))
  out.knock=clip((max(l,r)-.1)*1.6*live.load*live.load*clip(live.rpm/2500))
 end
 local key,top=nil,.25
 for _,k in ipairs({"knock","smoke","leak","tick","rough"}) do
  if out[k]>=top then key,top=k,out[k] end
 end
 out.reason=key and reasons[key] or nil
 local rattle=running and engine186.rattle(d) or 0
 if rattle>0 then out.tick=max(out.tick,clip(.2+.7*rattle)) end
 if shadetree_turbo130 then
  local t=shadetree_turbo130.effects(d,running,live.load)
  out.tick,out.leak,out.oil186=max(out.tick,t.tick),max(out.leak,t.drip),t.blue
 end
 return out
end

return M
