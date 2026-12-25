-- First-start feel. Presentation and gentle cold idle only: the gauge builds
-- toward the real pressure, never above it, and damage still reads the real
-- pressure. Nothing here is saved.
local M={}
local min,max,exp=math.min,math.max,math.exp
local function clip(x) return min(1,max(0,x)) end
-- s is per-vehicle state, target is the true pressure for this sample.
-- Thin hot oil fills the galleries in about half a second, cold 10W-30 in two.
function M.prime(s,dt,rpm,target,oilC,running)
 if rpm<60 then s.psi=max(0,(s.psi or 0)-dt*14);s.run=0;return min(target,s.psi) end
 local tau=.45+1.6*clip((60-(oilC or 60))/50)
 local p=s.psi or 0
 p=p+(target-p)*(1-exp(-dt/tau))
 s.psi=min(p,target)
 s.run=running and (s.run or 0)+dt or 0
 return s.psi
end
-- True while the gauge is still climbing on a healthy supply.
function M.priming(s,target)
 return (s.psi or 0)<target*.85 and target>=13
end
-- A cold carbureted V8 idles a little lumpy until the oil passes 40 C.
-- Returns the ignition cut length to apply now, or 0. Never cuts above
-- 1400 rpm, under throttle, or after the first ninety seconds.
function M.cold(s,dt,rpm,oilC,running,throttle)
 if not running or rpm>1400 or (throttle or 0)>.2 or (s.run or 0)>90 then s.wait=nil;return 0 end
 local chill=clip((40-(oilC or 40))/35)
 if chill<=0 then return 0 end
 s.wait=(s.wait or 1.2)-dt
 if s.wait>0 then return 0 end
 s.wait=2.6-1.2*chill
 return .010+.012*chill
end
return M
