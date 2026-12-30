-- West Coast USA has 3,644 spotlights that cast shadows. After dark each one that
-- reaches the garage redraws the cars and the bay into its own shadow map.
-- While the player works inside, the overhead lamp nearest the bay keeps its
-- shadow and the rest shine as before, without one. Outside nothing is changed.
-- Runtime only. The map, its day and night switch and the player's settings are
-- never written, and every lamp gets its own value back on the way out.
local M={}
local REACH=400
local lamps,names,at
local held={}
function M.restore()
 for id in pairs(held) do
  local o=scenetree.findObjectById(id)
  if o and o:getClassName()=="SpotLight" and o:getField("castShadows",0)=="0" then o:setField("castShadows",0,"1") end
 end
 held={};lamps,names=nil,nil
end
-- The map is going away and takes its lamps along
function M.forget() held={};lamps,names=nil,nil end
function M.step(centre)
 if not centre then if lamps then M.restore() end;return end
 if not lamps then lamps,at={},1;names=scenetree.findClassObjects("SpotLight") or {} end
 if not names then return end
 -- A slice of the map a frame
 local stop=math.min(#names,at+150)
 for i=at,stop do
  local o=scenetree.findObject(names[i])
  if o and o:getField("castShadows",0)=="1" then
   local offset=o:getPosition()-centre
   local far=offset:length()
   if far<REACH then lamps[#lamps+1]={o:getID(),far,offset.z>2} end
  end
 end
 at=stop+1
 if at<=#names then return end
 names=nil
 local keep
 for _,l in ipairs(lamps) do if l[3] and (not keep or l[2]<keep[2]) then keep=l end end
 for _,l in ipairs(lamps) do
  local o=l~=keep and scenetree.findObjectById(l[1])
  if o then held[l[1]]=true;o:setField("castShadows",0,"0") end
 end
end
return M
