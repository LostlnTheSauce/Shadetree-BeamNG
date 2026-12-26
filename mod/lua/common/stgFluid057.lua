-- 0.57 fluid evidence. Engine health stays the only truth. Oil and coolant
-- pick up what the engine is doing while it runs and fresh fluid dilutes
-- it. A fluid change never touches d.health, so a real fault returns after
-- the next run. d.fluid057 is optional: missing or damaged records are
-- re-seeded from health, never rejected.
local M={}
local min,max,exp=math.min,math.max,math.exp
local function clip(x) return min(1,max(0,x)) end
local function loss(x) return clip((x-28)/72) end
local function num(x,lo,hi) return type(x)=="number" and x==x and x>=lo and x<=hi end
-- One exposure unit takes oil about two thirds of the way to what the
-- engine is putting into it: 90 s running in the shop or 1.5 km driven.
M.IDLE,M.DRIVE=90,1500
local OIL={"w","m","s","a"}

-- w coolant in the oil, m bearing metal, s blow-by soot. Metal uses the
-- filter cutter's slots in diagnosis (block wear, mains, rod shells) so
-- the pleats and the cutter readout agree. The oil pump adds no metal.
function M.target(d)
 local a=type(d)=="table" and type(d.health)=="table" and type(d.health.damage)=="table" and d.health.damage or {}
 local b=type(d)=="table" and type(d.bottom)=="table" and d.bottom or {}
 local function at(i) return num(a[i],0,100) and a[i] or 0 end
 local n=max(num(b.wear,0,100) and b.wear or 0,at(75))
 for i=25,32 do n=max(n,at(i)) end
 local r=0
 for i=1,8 do r=max(r,at(i),at(i+16)) end
 return {w=loss(max(at(78),at(79))),m=clip((n-30)/40),s=loss(r)}
end

local function meters(d)
 local m=d.meters806
 return num(m,0,1e12) and m or 0
end
local function seed(d)
 local b,x=d.bottom,M.target(d)
 local fitted=b.filter and true or false
 return {v=1,w=x.w,m=x.m,s=x.s,a=.55,t=fitted and x.m or 0,k=x.w,
  q=num(b.oil,0,5) and b.oil or 0,c=num(b.coolant,0,100) and b.coolant or 0,f=fitted,km=meters(d),idle=0}
end
local function unit(t,keys)
 for _,k in ipairs(keys) do if not num(t[k],0,1) then return false end end
 return true
end
function M.valid(st)
 if type(st)~="table" or st.v~=1 or not unit(st,OIL) or not num(st.t,0,1) or not num(st.k,0,1)
    or not num(st.q,0,5) or not num(st.c,0,100) or type(st.f)~="boolean" or not num(st.km,0,1e12) or not num(st.idle,0,1e6) then return false end
 if st.wet118~=nil and not num(st.wet118,0,6) then return false end
 local p=st.pool
 if p~=nil and (type(p)~="table" or not unit(p,OIL) or not num(p.k,0,1) or not num(p.q,0,50) or not num(p.c,0,1000)) then return false end
 local u=st.used
 if u~=nil and (type(u)~="table" or not unit(u,{"t","w","s","a"}) or type(u.cut)~="boolean") then return false end
 return true
end
function M.state(d)
 if type(d)~="table" or type(d.bottom)~="table" then return nil end
 if not M.valid(d.fluid057) then d.fluid057=seed(d) end
 return d.fluid057
end

-- Shop running time. Driving is read later from the saved odometer.
function M.run(d,dt,rpm)
 local st=M.state(d)
 if not st or not num(dt,0,10) or not num(rpm,450,20000) then return end
 st.idle=min(1e6,st.idle+dt)
end

-- Compare the engine's fluids with the last look. Called every frame the
-- workshop positions props, and before any reading.
function M.sync(d)
 local st=M.state(d)
 if not st then return end
 local b=d.bottom
 local oil=num(b.oil,0,5) and b.oil or 0
 local cool=num(b.coolant,0,100) and b.coolant or 0
 if oil>st.q+1e-6 then
  local r=st.q/oil
  for _,k in ipairs(OIL) do st[k]=st[k]*r end
 end
 st.q=oil
 if not b.pan then st.wet118=nil end
 -- Coolant lying in the sump mixes with whatever oil is there.
 if st.wet118 and oil>0 then st.w=max(st.w,clip(1.6*st.wet118/(st.wet118+oil)))
 elseif st.wet118 then st.w=1 end
 if cool>st.c+1e-6 then st.k=st.k*st.c/cool end
 st.c=cool
 local fitted=b.filter and true or false
 -- The spun-off filter drops into the catch basin with what it caught.
 if st.f and not fitted then st.used={t=st.t,w=st.w,s=st.s,a=st.a,cut=false} end
 if fitted~=st.f then st.t=0 end
 st.f=fitted
 local km=meters(d)
 local e=st.idle/M.IDLE+max(0,km-st.km)/M.DRIVE
 st.idle,st.km=0,km
 if e>0 then
  if fitted then b.dry090=nil end
  local x,g=M.target(d),1-exp(-e)
  -- Contamination stays in the fluid after a repair until it is changed.
  local function rise(v,to,k) return v<to and v+(to-v)*(k or g) or v end
  if oil>0 then
   st.w,st.m,st.s=rise(st.w,x.w),rise(st.m,x.m),rise(st.s,x.s)
   st.a=min(1,st.a+e*.15)
   if fitted then st.t=rise(st.t,x.m,1-exp(-e*1.5)) end
  end
  if cool>0 then st.k=rise(st.k,x.w) end
 end
 return st
end

-- Coolant that found its way past a missing gasket. A full system is about
-- 16 qt. True when the oil got visibly worse, so the engine can be told.
function M.soak118(d,percent)
 local st=M.state(d)
 local b=st and d.bottom
 if not st or not num(percent,0,1000) or percent<=0 or not b.pan or b.drainOpen then return false end
 local was=math.floor(st.w*10)
 st.wet118=min(6,(st.wet118 or 0)+percent*.16)
 local oil=num(b.oil,0,5) and b.oil or 0
 if oil>0 then st.w=max(st.w,clip(1.6*st.wet118/(st.wet118+oil))) end
 return math.floor(st.w*10)~=was
end
-- Whatever leaves through the plug or petcock lands in the basin and mixes
-- with what is already there. Returns the drained sample.
function M.drain(d,kind)
 local st=M.sync(d)
 if not st then return end
 local p=st.pool or {q=0,w=0,m=0,s=0,a=0,c=0,k=0}
 if kind=="oil" then
  local out=st.q+(st.wet118 or 0)
  if out<=0 then return end
  if st.q<=0 then st.w=1 end
  st.wet118=nil
  local n=p.q+out
  for _,k in ipairs(OIL) do p[k]=(p[k]*p.q+st[k]*out)/n end
  p.q=min(50,n)
  st.pool=p
  return {w=st.w,m=st.m,s=st.s,a=st.a}
 end
 if st.c<=0 then return end
 local n=p.c+st.c
 p.k=(p.k*p.c+st.k*st.c)/n
 p.c=min(1000,n)
 st.pool=p
 return {k=st.k}
end
function M.empty(d)
 local st=M.state(d)
 if st then st.pool=nil end
end

local amber,brown,black,milk={.86,.60,.16},{.30,.16,.05},{.07,.06,.05},{.80,.70,.54}
local function mix(a,b,t) return {a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t} end
-- Colour and texture for the dipstick close-up. No words, just the stain.
function M.look(x)
 local c=mix(amber,brown,clip(x.a))
 c=mix(c,black,clip(x.s*.9))
 c=mix(c,milk,clip(x.w*1.4))
 return {tint=string.format("#%02x%02x%02x",math.floor(c[1]*255+.5),math.floor(c[2]*255+.5),math.floor(c[3]*255+.5)),
  film=clip(x.w),glitter=clip(x.m),copper=x.m>=.6}
end
-- Model variants. Thresholds favour what a person would notice in a pan.
function M.shade(x)
 if x.w>=.2 then return "Milky" end
 if x.s>=.4 or x.a>=.85 then return "Black" end
 if x.a>=.35 then return "Brown" end
 return "Amber"
end
-- A filter traps flakes long before they show loose in the oil.
function M.glint(v,lo)
 if v>=.6 then return "Copper" end
 if v>=lo then return "Silver" end
end
M.SHEEN=.15
return M
