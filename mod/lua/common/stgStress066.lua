-- Drivetrain over-speed, usually a missed downshift. The limiter can cut
-- the spark but not stop the wheels spinning the crank. stgCarb already
-- treats float up to +640 rpm and rod stretch up to +650 rpm as sustained
-- abuse, and stress530 bends a pushrod after seconds of float. This only
-- covers the brief excursion past both the limiter and those ranges.
-- Ratings and rates are game balance.
local M={}
local min,max,floor=math.min,math.max,math.floor
local function clip(x) return max(0,min(1,x)) end
-- Limiter overshoot under the engine's own power never counts.
M.margin=250
-- A single-frame physics spike is not a shift.
M.settle=.05
local function limit()
 local t=stgPerformance and stgPerformance.tuning and stgPerformance.tuning()
 return type(t)=="table" and tonumber(t.limit) or 6500
end
-- Valve and rod thresholds in rpm. Without a performance packet, assume a
-- stock 353: 6000 rpm float and 5650 rpm rods.
function M.gates(m,cut)
 local a=m.speed and m.speed.a
 local float=a and tonumber(a[9]) or 6000
 local rod=a and tonumber(a[10]) or 5650
 local base=(cut or limit())+M.margin
 return max(base,float+640),max(base,rod+650)
end
-- The weakest spring lofts its valve first. Break ties by engine serial,
-- as overload056 does, so one cylinder is not always the answer.
local function pick(a,serial)
 local at,w
 for n=0,7 do
  local i=((serial or 1)+n)%8+1
  if not w or a[48+i]>w then at,w=i,a[48+i] end
 end
 return at
end
function M.step(m,dt,rpm,heat,starve,cut)
 local a=m.damage
 if not a or type(dt)~="number" or dt<=0 or type(rpm)~="number" or rpm~=rpm then m.s066=nil;return end
 rpm=min(rpm,12000)
 local valve,rod=M.gates(m,cut)
 local v=clip((rpm-valve)/1500)
 local r=clip((rpm-rod)/1500)
 if v<=0 and r<=0 then m.s066=nil;return end
 local s=m.s066
 if not s then s={t=0,dose=0,cyl=pick(a,m.serial)};m.s066=s end
 s.t=s.t+dt
 if s.t<M.settle then return end
 local function add(i,w) a[i]=min(100,a[i]+w) end
 local c=s.cyl
 -- The lofted intake valve meets the piston. One cylinder, so the player
 -- can find it with a leak-down test and by comparing rocker travel.
 local contact=dt*v*v
 add(32+c,contact*90)
 add(40+c,contact*30)
 add(8+c,contact*14)
 -- Surge fatigues every spring, most on the one that floated.
 for i=1,8 do add(48+i,dt*v*(i==c and 9 or 5)) end
 -- Inertia stretches the rod caps. Thin or missing oil film makes it worse.
 local shell=dt*r*r*(1+clip(starve or 0)+.5*clip(heat or 0))
 for i=1,8 do add(24+i,shell*12) end
 add(75,shell*5)
 -- One clatter per event once a valve has actually touched.
 local before=s.dose
 s.dose=s.dose+contact*90
 if before<6 and s.dose>=6 then
  m.clip=2;m.volume=min(49,floor(22+s.dose))
  m.pitch=floor(max(60,min(185,rpm/10)))
 end
end
return M
