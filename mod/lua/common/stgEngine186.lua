-- 1.8.6: the bolts that hold the oil pump, its pickup, the cam gear, the
-- balancer, the crank pulley, the distributor and its cap. This file only
-- reads how loose they are and turns that into something physical: oil
-- pressure, rattle, wobble, belt slip, a weak spark. A missing record is a
-- tight bolt, so every engine from before 1.8.6 is unchanged.
local M={}
local function clip(x) return math.max(0,math.min(1,x)) end
-- 0 tight to 1 hand loose, over n bolts held in a table under stem..i.
local function open(t,stem,n)
 if type(t)~="table" then return 0 end
 local sum=0
 for i=1,n do local v=t[stem and stem..i or i];if type(v)=="number" then sum=sum+3-v end end
 return clip(sum/(3*n))
end
function M.pump(d) local b=d.bottom;return b and b.pump and open(b.pumpBolt,nil,2) or 0 end
function M.pickup(d) local b=d.bottom;return b and b.pickup and open(b.pickupBolt,nil,1) or 0 end
function M.cam(d) local t=d.top;return t and t.camgear and open(t.front1100,"frontCam",3) or 0 end
function M.damper(d) local t=d.top;return t and t.balancer and open(t.front1100,"frontDamper",1) or 0 end
function M.cover(d) local t=d.top;return t and t.cover and open(t.front1100,"frontTiming",8) or 0 end
function M.pulley(d)
 local a,b=d.aux and d.aux.fitted,d.bay1000
 return b and (not a or (a.pulley or 0)>0) and open(b.stops120,"fixauxpulley",3) or 0
end
-- Cap clips hanging open under a fitted cap.
function M.clips(d)
 local s=d.spark
 local c=s and s.dist and s.cap and s.clips186
 return type(c)=="table" and (c[1]==0 and 1 or 0)+(c[2]==0 and 1 or 0) or 0
end
-- Oil that never reaches the galleries, in eighths. The pump lifts off its
-- joint on the cap, a pickup that swings free draws air.
function M.starve(d)
 return math.min(7,math.floor(8*(.75*M.pump(d)+.5*M.pickup(d))+.5))
end
function M.supply(k) return 1-.9*math.max(0,math.min(7,k or 0))/8 end
-- A heavy ring that can walk on the snout, or a pulley that runs out of true.
function M.wobble(d) return math.max(M.damper(d),.55*M.pulley(d)) end
-- Belt wear that slips the way these loose drives do.
function M.belts(d,outer,inner)
 local h,p=M.damper(d),M.pulley(d)
 if h>0 then inner=math.max(inner,60+36*h);outer=math.max(outer,60+36*h) end
 if p>0 then outer=math.max(outer,66+31*p) end
 return outer,inner
end
-- Share of the power left. Cam timing wanders with a gear loose on its
-- register, a tilted cap jumps a wide gap to the rotor.
function M.power(d)
 local n=M.clips(d)
 return (1-.12*M.cam(d))*(n==2 and .84 or n==1 and .96 or 1)
end
function M.misfire(d) local n=M.clips(d);return n==2 and .30 or n==1 and .10 or 0 end
function M.rattle(d) return math.max(M.cam(d),.6*M.damper(d)) end
-- Anything above still loose. Only a yes or no, never which one.
function M.any(d)
 return M.pump(d)+M.pickup(d)+M.cam(d)+M.damper(d)+M.pulley(d)+M.clips(d)>0 or d.spark and d.spark.loose180==true or false
end
return M
