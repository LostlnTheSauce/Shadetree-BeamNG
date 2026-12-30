-- Car500 tracks a single wear history for each unmounted SKU. The part
-- delivered while that SKU is fitted is the new spare, not the fitted one.
local M={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local keys={bearing=true,pressure=true,clutch=true,shaft=true,gearbox=true}
local special={u5release068=true,u5diaphragm068=true,u5joint513=true,u5jointWorn513=true,u5autoPack513=true,u5autoPackWorn513=true}
for i=1,4 do special["u5clutch"..i.."Worn513"]=true end
for i=1,3 do
 special["u5tube160"..i.."Worn513"]=true
 special["u5tube160"..i.."Broken513"]=true
 if i<3 then special["u5shaft"..i.."Worn513"]=true end
end
special.r80vise0=true;special.r80vise1=true;special.r80vise2=true;special.r80circlip=true;special.r80die=true
function M.visual(name) return special[name] end
function M.support(k,n) return keys[k] and (k~="gearbox" or n>3) end
local function condition(c,k,n,installed)
 if installed then
  if k=="clutch" then return c.clutchWear or 0 end
  if k=="pressure" then return c.pressure068 or 0 end
  if k=="bearing" then return c.release068 or 0 end
  if k=="shaft" then return c.shaftWear160 or 0 end
  return c.autoWear160 or 0
 end
 if c[k]==n or c.spare and c.spare[k..n] then return 0 end
 return c.used and c.used[k..n] or 0
end
function M.model(c,k,n,m,installed,inspect)
 if not M.support(k,n) then return m end
 if k=="shaft" and installed and c.broken then return cond180.pick(m,100,m.."Broken513") end
 local w=condition(c,k,n,installed)
 local worn=w>43
 if k=="bearing" then return cond180.pick(m,w,worn and "u5release068" or m) end
 if k=="pressure" then return cond180.pick(m,w,worn and "u5diaphragm068" or m) end
 if inspect and k~="clutch" then
  local open=k=="shaft" and "u5joint" or "u5autoPack"
  return cond180.pick(open.."513",w,open..(worn and "Worn513" or "513"))
 end
 -- This wear is the clutch pack inside. A rebuild cures it, so the case may
 -- not look holed.
 if k=="gearbox" then return m end
 local worse=not inspect and cond180.pick(m,w,m)
 if worse and worse~=m then return worse end
 if worn and special[m.."Worn513"] then return m.."Worn513" end
 return m
end
-- Inspection focuses on the friction pack or joint. Loose native vehicle
-- meshes stay intact on the floor, with their normal placement and bounds.
local up=vec3(0,0,1)
local distance={pressure=.38,bearing=.17,clutch=.37,shaft=.19,gearbox=.26}
function M.inspect(S,k,token,angle)
 if not S.inspect105 then S.driveTurn513=nil;return end
 local start=S.driveTurn513
 if not start or start.token~=token then
  start={token=token,yaw=angle or 0}
  S.driveTurn513=start
 end
 local f=core_camera.getForward()
 local right=f:cross(up)
 if right:length()<.0001 then right=vec3(1,0,0) else right=right:normalized() end
 local axis=right:cross(f):normalized()*.43589-f*.90
 local q=quatFromEuler(0,0,(angle or 0)-start.yaw)*quatFromDir(axis:cross(right),axis)
 local fov=core_camera.getFovDeg and core_camera.getFovDeg() or 50
 local d=distance[k]*math.max(1,math.tan(math.rad(21))/math.tan(math.rad(math.max(18,fov)*.5)))
 return core_camera.getPosition()+f*d,q
end
return M
