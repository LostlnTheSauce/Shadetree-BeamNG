-- 1.8.0: the two rubber engine mounts. Each side comes off by hand once its
-- bolt is out and something else carries the engine. The mounts stay with the
-- car, so an engine swap never repairs them.
local K=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local sides={{"mountL","mountL180","Left engine mount",-1},{"mountR","mountR180","Right engine mount",1}}
M.sides=sides
-- mounts180.py puts the origin in the middle of the rubber.
local function seat(i) return sides[i][4]*.355,.06,-.285 end
function M.off(d,i)
 local a=d.vehicle600
 return a and a.mountOff180 and a.mountOff180[sides[i][1]] and true or false
end
function M.parts120(d)
 local out={}
 for i,s in ipairs(sides) do
  out[i]={kind="service",id="rubber"..i,key=s[2],model=s[2],label=s[3],title=s[3],owned=true,installed=not M.off(d,i)}
 end
 return out
end
-- The floor jack under the engine, pumped up to the pan. Off the car the
-- stand or the crane already has the weight.
local function reach(S)
 local J=shadetree_chassis and shadetree_chassis.jack350
 if not (J and J.pad180 and S.mount and S.rot) then return end
 local pad,h=J.pad180(S)
 if not pad then return end
 local v=pad-(S.mount+S.rot*vec3(0,.04,0))
 local x,y=v:dot(S.rot*vec3(1,0,0)),v:dot(S.rot*vec3(0,1,0))
 if x*x+y*y>.34*.34 then return end
 return h,S.mount.z-.475
end
-- With the car on the two-post lift the floor jack cannot reach. The
-- transmission jack takes the weight instead, for as long as the height stays.
local function onLift(S)
 local u=S.under
 return u and u.lift=="post" and not S.lifting
end
local function loose(d)
 local n=d.service and d.service.mounts
 return n and (n[1]<3 or n[2]<3) or M.off(d,1) or M.off(d,2)
end
function M.wants(S,u) return u.lift=="post" and not u.transJack and S.data.service.stage=="vehicle" and loose(S.data) end
-- true or false when the engine is what the jack is for, nil otherwise.
function M.jack(S,u)
 if u.transJack=="engine" then
  if M.off(S.data,1) or M.off(S.data,2) then return false,"The engine is resting on it   /   Fit the mount first" end
  u.transJack,u.engineAt180=nil,nil
  return true,"Transmission jack clear"
 end
 if not M.wants(S,u) then return end
 if not S.data.bottom.pan then return false,"The jack lifts under the oil pan   /   Fit the pan first" end
 u.transJack,u.engineAt180="engine",S.raise or 0
 return true,"Engine supported"
end
function M.under(S) return reach(S)~=nil end
function M.held(S)
 if onLift(S) and S.under.transJack=="engine" and math.abs((S.raise or 0)-(S.under.engineAt180 or 0))<.03 then return true end
 local h,pan=reach(S)
 return h~=nil and h>=pan-.035
end
-- Highest useful pad height while the jack sits below the engine.
function M.stop(S)
 local h,pan=reach(S)
 return h and pan
end
local function live() return shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800() end
function M.ready(d,S)
 if d.service.stage=="hoist" then return false,"Set the engine down first" end
 if d.service.stage~="vehicle" then return true end
 S=S or live()
 if S and not M.held(S) and S.under and S.under.lift=="post" then return false,"Set the yellow transmission jack under the engine" end
 if S and not M.held(S) then return false,"Roll the floor jack under the engine and pump it up to the pan" end
 return true
end
function M.fit120(d,r,on,S)
 local i=tonumber(r.id:match("%d"))
 local s=sides[i]
 if not on and d.service.mounts[i]>0 then return false,"Loosen the mount bolt first" end
 local ok,why=M.ready(d,S)
 if not ok then return false,why end
 local a=shadetree_coach600.ensure(d)
 if on then
  if a.mountOff180 then a.mountOff180[s[1]]=nil;if not next(a.mountOff180) then a.mountOff180=nil end end
 else
  a.mountOff180=a.mountOff180 or {}
  a.mountOff180[s[1]]=true
  if shadetree_crash410 then shadetree_crash410.done(d,"mounts") end
 end
 return true,on and s[3].." in place   /   5/8 in bolt" or s[3]
end
-- Drawn with the service parts. An open seat stays aimable for a new mount.
-- They stay in the engine bay when the engine is on the crane or the stand.
function M.position(S,q,place,at,hidden,targets,show)
 local bay=S.data.service.stage~="vehicle" and S.carBay181
 if bay then
  q=bay.q
  at=function(x,y,h) return bay.mount+q*vec3(x,y,h) end
 end
 for i,s in ipairs(sides) do
  local on=show and not M.off(S.data,i)
  local mesh=K.mesh(s[2],K.unit(S.data,s[1]))
  local p=at(seat(i))
  for _,m in ipairs({s[2],unpack(K.variants(s[2]))}) do
   local k="rubber"..i.."_"..m
   if on and m==mesh then place(k,m,p,q)
   elseif S.objects["svc_"..k] then place(k,m,hidden,q) end
  end
  if show and targets then targets["rubber"..i]=p end
 end
end
return M
