-- 1.8.0: work on the engine with the car in the air. The oil pan, its gasket,
-- the pump and pickup, the rod and main caps and the crank seals used to
-- answer only on the engine stand. With the car raised they come off from
-- below like they would in a real shop. Pistons and the crankshaft still need
-- the engine out. Pure lookups, shared by the pickers, prompts and actions.
local M={}
local sight=extensions and require("stgSight180") or dofile("mod/lua/common/stgSight180.lua")
-- Heights above the engine mount point. The body shell hides the lower end
-- from anyone looking over a fender.
local side,nose,sill,lip=.80,1.12,-.47,-.14
M.levels={min=.15,max=1.60,step=.15}
local plain={pan=true,panSeal=true,pickup=true,pump=true,frontSeal=true}
local fast={panBolt=8,rodCap=8,rodBolt=16,main=5,mainBolt=10,pumpBolt=2,pickupBolt=1}
local function rolling(S) return S.under and S.posture155 and S.posture155.roll and true or false end
local function inCar(S)
 local d=S and S.data
 return d and d.bottom and d.top and d.service and d.service.stage=="vehicle" and S.rear1000 and S.centre and S.mount
  and not S.transfer and not S.truck700 and true or false
end
-- High enough to get under, or already lying there on the creeper.
function M.raised(S)
 if not S or not S.centre then return false end
 return (S.raise or 0)>.10 or rolling(S)
end
function M.open(S) return inCar(S) and M.raised(S) and not S.lifting end
local function noFlywheel(d)
 local c=d.business and d.business.car500
 return c and c.gearbox==0 and c.flywheel==0 and (c.plate or 0)==0 and c.converter==0 and true or false
end
-- Whether the workshop has to draw and offer the lower end in the car. A
-- closed engine on the floor keeps its single sump prop.
function M.live(S)
 if not inCar(S) then return false end
 local d=S.data
 local b=d.bottom
 if not b.pan or not b.panSeal or not d.top.cover and b.crank then return true end
 for i=1,8 do if b.panBolt[i]<3 then return true end end
 return M.raised(S) and true or false
end
-- Which of the lower end parts may come off in the car.
function M.allows(d,key)
 if not d or not d.service or d.service.stage~="vehicle" or not d.top then return false end
 if plain[key] then return true end
 if key=="rearSeal" then return noFlywheel(d) end
 local k,n=key:match("^(%a+)([1-9]%d?)$")
 return k~=nil and fast[k]~=nil and tonumber(n)<=fast[k]
end
M.rear=noFlywheel
local function localize(S,p)
 local q=S.engineFrame180 or S.rot
 local v=p-S.mount
 return v:dot(q*vec3(1,0,0)),v:dot(q*vec3(0,1,0)),v:dot(q*vec3(0,0,1))
end
local function wheelOff(S,x)
 local c=S.data.business and S.data.business.car500
 return c and type(c.wheels)=="table" and c.wheels[x<0 and 1 or 2]==0
end
-- Straight line from the eye to a part of the lower end, past the sills, the
-- bumper and the fenders. An open wheel well lets a hand and a wrench in.
function M.sees(S,eye,p)
 if not S.mount then return true end
 local x,y,z=localize(S,eye)
 local a,b,c=localize(S,p)
 if math.abs(x)<=side and y<=nose then return z<sill+.10 or z<c end
 local function at(t) return x+(a-x)*t,y+(b-y)*t,z+(c-z)*t end
 -- Enter through the nearer of the two planes that the line really crosses last.
 local t,front=0,false
 if math.abs(x)>side then t=(math.abs(x)-side)/(math.abs(x)-a*(x<0 and -1 or 1)) end
 if y>nose then
  local n=(y-nose)/(y-b)
  if n>t then t,front=n,true end
 end
 if t~=t or t<0 or t>1 then return true end
 local _,cy,cz=at(t)
 if cz<sill then return true end
 return not front and cy>-.12 and cy<.62 and cz<lip and wheelOff(S,x)
end
-- Standing or lying under the engine. Whatever sits on top of the block is
-- behind iron from here, however well it lines up with the crosshair.
function M.beneath(S,eye)
 if not inCar(S) or not M.raised(S) or not eye then return false end
 if rolling(S) then return true end
 local x,y,z=localize(S,eye)
 return z<sill and math.abs(x)<1.5 and y<2.0 and y>-2.6
end
local top={
 service={"^bolt%d","^cover%d","^rocker","^rod%d","^lifter","^lash","^street","^fixthermostat","^fixradiator","^fixbayhold","^fixbaytray","^fixbaycoil","^fixbayterm","^fixbaypump","^fixbayreg","^fixbayfilter","^fixbayfeed","^trackLock","^trackValve","^trackStep","^fixtrackLock","^fixtrackValve","^fixtrackStep"},
 surgery={"^head%d","^bolt%d","^valve","^spring","^cam","^gasket"},
 spark={"^dist$","^cap$","^rotor$","^coil$","^wire","^timing","^clip"},
 performance={"^valve$","^bottle$","^jet$","^fuel$","^coupling","^r6","^n2"},
 maintenance={"^oilFill$","^coolantFill$","^dipstick$","^thermostat$","^upperHose$","^regulator$","^clip","^ground$","^positive$","^battery$","^charger$"}
}
-- A fitted front wheel fills the way in from outside, on whichever side the
-- eye is. With the wheel off the well is open.
local function wheelBetween(S,eye,p)
 local x,y,z=localize(S,eye)
 local a,b,c=localize(S,p)
 local s=x<0 and -1 or 1
 if x*s<=.75 or a*s>=.75 or wheelOff(S,x) then return false end
 local t=(x*s-.75)/(x*s-a*s)
 local u,v=y+(b-y)*t-.18,z+(c-z)*t+((S.raise or 0)>.10 and .50 or .45)
 return u*u+v*v<.31*.31
end
local behind={"^rubber%d$","^mount%d$","^fixexhaust[12][1-4]$","^fuel$"}
-- Nobody turns a bolt through a wheel, standing, crouching or lying down.
function M.wheel(kind,id,S,eye)
 local p=kind=="service" and S.serviceTargets and S.serviceTargets[id]
 if not p or not eye or not inCar(S) then return false end
 for _,k in ipairs(behind) do if id:match(k) then return wheelBetween(S,eye,p) end end
 return false
end
-- An engine mount or its bolt also has to show past the frame and the floor.
function M.reaches(kind,id,S,eye)
 local n=kind=="service" and S and eye and S.mount and (id:match("^rubber(%d)$") or id:match("^mount(%d)$"))
 if n and sight.hidden(id,localize(S,eye)) then return false end
 for _,p in ipairs(top[kind] or {}) do if id:match(p) then return false end end
 return true
end
-- An engine part under the crosshair against the chassis part the lift
-- offers. The one closer to the aim wins, a solid pan only when it is in front.
function M.wins(S,eye,f,h,other)
 if not h or not h.pos then return false end
 if not other then return true end
 local v,w=h.pos-eye,other-eye
 local t,u=v:dot(f),w:dot(f)
 local miss,far=(v-f*t):length(),(w-f*u):length()
 if h.box then return far>.024 or t<u-.03 and far>.012 end
 return miss<.030 and miss+.001<far
end
-- 1.8.3: from over a fender the fitted engine and the floor hide whatever
-- hangs below them. Two boxes in the engine's frame: the engine, the cabin.
local solid={{-.26,.26,-.36,.40,-.50,.04},{-.60,.60,-3.2,-.50,-.20,.30}}
function M.through(S,eye,p)
 if not p or not eye or not inCar(S) or rolling(S) then return false end
 local x,y,z=localize(S,eye)
 local a,b,c=localize(S,p)
 if z<-.05 or c>-.12 then return false end
 local from,to={x,y,z},{a,b,c}
 for _,box in ipairs(solid) do
  local t,u=0,.96
  for i=1,3 do
   local d=to[i]-from[i]
   local lo,hi=box[i*2-1]-from[i],box[i*2]-from[i]
   if math.abs(d)<1e-6 then if lo>0 or hi<0 then u=-1 end
   else
    lo,hi=lo/d,hi/d
    if lo>hi then lo,hi=hi,lo end
    t,u=math.max(t,lo),math.min(u,hi)
   end
  end
  if u-t>.02 then return true end
 end
 return false
end
-- Light enough to hold lying down.
function M.handy(o)
 return o and (o.minor and (o.minor.kind=="shortblock" or o.minor.kind=="surgery") or o.repair510 or o.sku120)
  and math.max(o.w or 9,o.l or 9)<=.70 and (o.h or 9)<=.24 or false
end
-- Pulling a full pan empties it where the engine hangs.
function M.spill(S,m)
 local b=inCar(S) and S.data.bottom
 if not b or not b.pan or (b.oil or 0)<=0 then return end
 for i=1,8 do if b.panBolt[i]~=0 then return end end
 local miss=shadetree_dipstick130 and S.maintenanceTargets and shadetree_dipstick130.drain057(S,m,"oil")
 b.oil=0
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("pour") end
 return miss and "Oil on the floor   /   Pads beside the jugs" or "Oil caught in the basin"
end
-- The jack only fits, and only holds, at the height it was rolled in at.
function M.jackFits(S) return S.under.lift~="post" or (S.raise or 0)>=.25 end
-- Which jack and post fill the space below a load. The tall column would
-- stand through the pan of a car that hangs lower than it is.
function M.column(S,cradle)
 local z=cradle.z-S.centre.z
 -- The short ram has to reach down into its column. The long one goes on
 -- below the slab where nobody sees it.
 return z<1.13,z<=.54
end
-- A jack that carries the engine sits on the pan.
function M.carried(S)
 local m=extensions and require("stgMount180") or dofile("mod/lua/common/stgMount180.lua")
 return S.under and S.under.transJack=="engine" or m.held(S)
end
-- E at the lift buttons never lets go of a part.
function M.handsFull(S,eye,f)
 local U=shadetree_undercar
 if (S.grip10 or S.hand or S.carry) and U and U.postAt119 and U.postAt119(S,eye,f) then return "Set the part down before moving the lift" end
end
-- The columns stop wherever the button is let go.
function M.halt(S,u)
 if not S.lifting or not S.liftBase then return false,"Lift stopped" end
 local h=S.raise or 0
 if h<.08 then S.liftTo=0;return true,"Car coming down" end
 S.liftTo=h
 u.lift,u.descending="post",nil
 return true,string.format("Stopped   /   %.1f ft up",h*3.281)
end
-- Scroll at either column for the working height. nil hands over to E.
function M.level(S,u,delta)
 if not S.liftBase then return end
 local L=M.levels
 local h=math.floor(((S.lifting and S.liftTo or S.raise)+delta*L.step)/L.step+.5)*L.step
 h=math.max(L.min,math.min(L.max,h))
 if math.abs(h-(S.raise or 0))<.01 and not S.lifting then return true,delta>0 and "Top of the columns" or "E   Lower to the floor" end
 S.liftTo,S.lifting,S.ground350=h,true,nil
 u.lift,u.descending="post",nil
 return true,string.format("Working height   %.1f ft",h*3.281)
end
-- Nobody and nothing tall may stay under a car on its way down.
function M.clearBelow(S)
 if not S.centre or not S.rot then return end
 local right,front=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 -- The car is not always parked in the middle of the bay.
 local m=S.mount and S.mount-S.centre
 local cx,cy=m and m:dot(right) or 0,m and m:dot(front)-1.2 or 0
 local eye=core_camera and core_camera.getPosition and core_camera.getPosition()
 if eye and (S.raise or 0)>.10 then
  local v=eye-S.centre-right*cx-front*cy
  if math.abs(v:dot(right))<.86 and math.abs(v:dot(front))<2.35 then return "Step out from under the car" end
 end
 for id,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
  if type(o)=="table" and id~=S.grip10 and not o.haul390 and type(o.x)=="number" and type(o.y)=="number" and type(o.z)=="number"
    and math.abs(o.x-cx)<.62 and math.abs(o.y-cy)<1.9 and o.z<.6 and o.z+(o.h or 0)>.34 then
   return (o.label or "Part").." is under the car   /   Move it first"
  end
 end
end
return M
