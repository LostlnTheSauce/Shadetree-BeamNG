-- Light strips follow the power switch. Tools live on the Tab wheel.
local M={}
function M.tick(s,dt,move)
 if not s.loft130 or not s.strips170 then return end
 local off=s.data.business and s.data.business.dark900 or false
 if off==s.strips170.off then return end
 s.strips170.off=off
 for _,k in ipairs({"strips140","strips100"}) do if s.objects[k] then move(k,off and s.centre-vec3(0,0,20) or s.centre,s.rot) end end
end
-- The WCUSA steel cabinet supports the existing parts counter. Its visual
-- shape must never add another collision mesh or change the pickup surface.
local garage240="/art/shapes/garage_and_dealership/garage/"
local base240=garage240.."s_garage_workbench_big.dae"
local function workbench(s,spawn,move)
 local k="trestle240"
 local o
 local ok,placed=pcall(function()
  if not (FS and FS:fileExists(base240) and FS:fileExists(garage240.."main.materials.json")) then return false end
  o=createObject("TSStatic")
  o:setField("shapeName",0,base240)
  o:setField("collisionType",0,"None")
  o:setField("decalType",0,"None")
  if o:registerObject((s.prefix or "STG353_")..k)==false then return false end
  scenetree.MissionGroup:addObject(o)
  -- Native 5.866 x .614 x .816 m bench faces local -Y. Face the drawers
  -- toward the aisle and put its top inside the dark underside of the wood.
  o:setScale(vec3(1.12,1.38,1.043))
  local p=s.centre+s.rot*vec3(4.51,-.28,0)
  local q=quatFromDir(s.rot*vec3(1,0,0),vec3(0,0,1))
  o:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
  s.objects[k]=o:getID()
  return true
 end)
 if ok and placed then return end
 if o then pcall(function() o:delete() end) end
 spawn(k)
 move(k,s.centre,s.rot)
end
function M.spawn(s,spawn,move)
 if s.loft130 then workbench(s,spawn,move) end
 s.drawers140=nil
 s.strips170={}
 for _,k in ipairs({"print140","mill140","strips140","tubes100","strips100"}) do
  spawn(k)
  if not k:match("^strips") then move(k,s.centre,s.rot) end
 end
 M.tick(s,0,move)
end
function M.toggle() return false end
function M.pick() end
return M
