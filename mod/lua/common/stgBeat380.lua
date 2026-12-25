-- 0.38 mechanical feedback for the installed 353. Reads the saved build and
-- live engine state, never writes either. motion806 is the only mover.
local M={}
local min,max,floor,sin,pi=math.min,math.max,math.floor,math.sin,math.pi
local function clip(x) return type(x)=="number" and x==x and min(1,max(0,x)) or 0 end
local function loss(x) return clip(((tonumber(x) or 0)-28)/72) end
local function call(f,...)
 if type(f)~="function" then return end
 local ok,a,b=pcall(f,...)
 if ok then return a,b end
end
-- Firing order and #1 TDC on the 720 degree cycle, as phase260.rotor reads S.angle806.
M.order={1,5,4,2,6,3,7,8}
M.tdc=675
local rank={}
for i,c in ipairs(M.order) do rank[c]=i-1 end
function M.fire(i) return (M.tdc+90*rank[i])%720 end
-- Useful expansion after the spark, degrees. Mean of the half-sine window over a cycle.
local lag,window=8,150
local mean=window*2/pi/720

-- Same weights as health.factor and pulse806.profile, kept per cylinder.
function M.miss(a,i)
 local g=loss(a[i<=4 and 78 or 79])*.40
 return min(1,(loss(a[i])*.44+loss(a[8+i])*.27+loss(a[16+i])*.21+loss(a[32+i])*.55+loss(a[40+i])*.54+g)*.82
  +loss(a[56+i])*.86+loss(a[64+i])*.18)
end

-- Strength is the steady share of a healthy power stroke. Spread is the
-- cycle-to-cycle scatter from cam overlap, a lean bank or a cold start.
function M.cylinders(d,lope,cold)
 local out={strength={},spread={},dead=0}
 for i=1,8 do out.strength[i]=1;out.spread[i]=0 end
 if type(d)~="table" then return out end
 local a=type(d.health)=="table" and type(d.health.damage)=="table" and d.health.damage or {}
 local s=type(d.spark)=="table" and d.spark or nil
 local p=s and s.wires and s.plugs and shadetree_phase260 and call(shadetree_phase260.state,d)
 local top=0
 if p and type(p.pressure)=="table" then for i=1,8 do top=max(top,tonumber(p.pressure[i]) or 0) end end
 local l,r=0,0
 if shadetree_consequences1000 then l,r=call(shadetree_consequences1000.vacuum,d) end
 local fire=shadetree_firstfire270 and call(shadetree_firstfire270.reading,d)
 local rough=clip(fire and fire.rough or 0)
 for i=1,8 do
  local bend=type(d.bottom)=="table" and type(d.bottom.bend056)=="table" and d.bottom.bend056[i] or 0
  local m=min(1,M.miss(a,i)+(bend>43 and .31 or 0))
  if p then
   if p.miss and p.miss[i] then m=1 end
  elseif s and (type(s.wires)~="table" or s.wires[i]~=i or type(s.plugs)~="table" or not s.plugs[i]) then m=1 end
  -- A cam tooth out costs every cylinder equally. Only the uneven part rocks the block.
  local share=top>0 and clip((tonumber(p.pressure[i]) or top)/top) or 1
  out.strength[i]=clip((1-m)*share)
  -- Overlap alone never drops a whole stroke, so a lumpy cam stays below a miss.
  out.spread[i]=clip(.3*clip(lope)+.8*clip(i<=4 and l or r)+.5*rough+.35*clip(cold))
  if out.strength[i]<.5 then out.dead=out.dead+1 end
 end
 return out
end

-- Repeatable scatter for cylinder i on cycle n.
function M.jitter(n,i)
 local x=sin(n*12.9898+i*78.233)*43758.5453
 return x-floor(x)
end
function M.strength(c,i,n) return c.strength[i]*(1-c.spread[i]*M.jitter(n,i)) end

-- Missing torque at absolute crank angle T, less its cycle average so a
-- misfire shakes the block without leaning it. Zero for a healthy engine.
function M.deficit(c,T)
 local sum,avg=0,0
 for i=1,8 do
  local x=T-M.fire(i)-lag
  local n=floor(x/720)
  local at=x-720*n
  if at<window then sum=sum+(1-M.strength(c,i,n))*sin(pi*at/window) end
  avg=avg+(1-c.strength[i]*(1-c.spread[i]*.5))*mean
 end
 return sum-avg
end

-- Each power stroke that starts in (T0,T1], with the share it lost.
function M.events(c,T0,T1,f)
 for i=1,8 do
  local base=M.fire(i)+lag
  local n=floor((T1-base)/720)
  local at=base+720*n
  if at>T0 and at<=T1 then f(i,1-M.strength(c,i,n)) end
 end
end

-- Hardware the engine may run with that can move under vibration.
-- A backed-off wing nut leaves the lid free to hop by the gap under the nut.
function M.loose(d)
 local out={lid=0,gap=0}
 if type(d)~="table" then return out end
 local loc=type(d.loc)=="table" and d.loc or {}
 local wing=tonumber(d.wing) or 3
 if loc.lid==0 and loc.nut==0 and wing<3 then
  out.lid=clip((3-wing)/3)
  -- workshop.lua raises the nut .002 per turn backed off.
  out.gap=(3-wing)*.002
 end
 return out
end
return M
