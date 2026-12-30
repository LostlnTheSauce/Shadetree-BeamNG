-- Static fit-out changes only at workshop creation and on customization.
local M={}
local colors={{"1 .88 .74 1",1.25},{ "1 .60 .32 1",.92},{".82 .93 1 1",2.32}}
local sites={{-2.78,-.32,0,2.32},{.13,3.19,0,2.1},{4.25,3.07,0,-2.2}}
M.sites070=sites
function M.place(S,c,spawn,move,lamp)
 local d=S.data
 local g=d and d.garage or {level=0,light=1,tripod=0}
 local function at(x,y,z) return c+S.rot*vec3(x,y,z) end
 local function hide(k)
  local obj=S.objects[k] and scenetree.findObjectById(S.objects[k])
  if obj then obj:delete() end
  S.objects[k]=nil
 end
 local function put(k,m,x,y,z,enabled,a)
  if not enabled then hide(k);return end
  if not S.objects[k] then spawn(k,m) end
  move(k,at(x,y,z),a and S.rot*quatFromEuler(0,0,a) or S.rot)
 end
 local dyno=not shadetree_garage290 or shadetree_garage290.access(d)
 local dx,dy=S.loft130 and -8.96 or 9,S.loft130 and -7.7 or 0
 put("station900","station900",dx,dy,0,dyno)
 put("tied900","tied900",dx,dy,-30,dyno)
 if dyno and not S.objects.roller900 then lamp("roller900",at(dx+.32,dy-.7,2.96),4.6,1.36,".84 .94 1 1") end
 if not dyno then hide("roller900");hide("cellGlow") end
 if S.loft130 then
  if dyno and not S.objects.cellGlow then lamp("cellGlow",at(-8.96,-7.25,3.4),5.4,1.6,".82 .95 1 1") end
  put("dynoDeck","dynoDeck",-8.96,-7.7,.004,dyno)
  put("aisle141","aisle141",2.50,15.9,3.22,true)
  -- Test tools share the service worktop.
  put("toolWall","toolWall",-4.12,7.45,1.16,g.level>=1)
  put("fixtureDesk","desk",-4.12,7.12,0,g.level>=2)
  put("machinist","machinist",-4.12,7.12,.929,g.level>=2)
  -- Keep a clean landing surface for loose parts.
 else
 put("cellHouse","cellHouse",9,0,0,dyno)
 put("workshopKit","workshopKit",0,0,0,true)
 if dyno and not S.objects.cellGlow then lamp("cellGlow",at(9,.45,3.05),5.4,1.56,".82 .95 1 1") end
 put("dynoDeck","dynoDeck",9,0,.004,dyno)
 put("analyzer","analyzer",3.92,1.63,0,true,math.pi/2)
 put("toolWall","toolWall",3.35,4.43,1.16,g.level>=1)
 put("fixtureDesk","desk",3.35,3.80,0,g.level>=2)
 put("machinist","machinist",3.35,3.80,.929,g.level>=2)
 put("raceArt","raceArt",0,0,0,g.level>=3)
 put("slotMat","slotMat",-2.35,-1.72,.929,true)
 end
 local site=sites[g.tripod]
 hide("tripodLamp")
 if site then
  -- A hand placement (tripod070) wins over the laptop preset.
  local x,y,a=site[1],site[2],site[4]
  if shadetree_tripod070 then x,y,a=shadetree_tripod070.pose(S,g,site) end
  local split=shadetree_tripod070 and shadetree_tripod070.art095
  put("workTripod",split and "lampMast095" or "workTripod",x,y,0,true,a)
  if split then
   if not S.objects.heads095 then spawn("heads095","lampHeads095") end
   if not S.objects.lowTripod1500 then spawn("lowTripod1500","lampLow1500") end
   -- Use the workshop move callback so the inactive mast is culled too.
   S.moveMast1500=move
   S.lampMast150=nil
  end
  lamp("tripodLamp",at(x,y,1.53),3.1,1.68,"1 .92 .76 1")
  if shadetree_tripod070 and shadetree_tripod070.light then shadetree_tripod070.light(S) end
 else
  hide("workTripod")
  hide("heads095")
  hide("lowTripod1500")
  S.moveMast1500,S.lampMast150=nil,nil
  if shadetree_tripod070 then shadetree_tripod070.cancel(S) end
 end
 -- Loose parts treat the mast as an obstacle wherever it now stands.
 S.surfaces10=nil
 local light=colors[g.light]
 for _,k in ipairs({"tasklight","entrylight","worklight","benchlight"}) do
  local obj=S.objects[k] and scenetree.findObjectById(S.objects[k])
  if obj and obj.setField then
   obj:setField("color",0,light[1])
   obj:setField("brightness",0,tostring(light[2]))
  end
 end
 -- The right wall has three display positions. The full rack remains accessible on the laptop.
 for i=1,3 do
  for _,k in ipairs({"engineCradle","longblock"}) do
   -- The red stand is only out while an engine sits on it.
   local item=(S.primary1000 or d) and (S.primary1000 or d).rack[i]
   -- The chosen engine is on the stand, not here.
   if item and S.loft130 and shadetree_workshop and shadetree_workshop.onStand120 and shadetree_workshop.onStand120(item.serial) then item=nil end
   local model=k
   if k=="longblock" and item then model=item.yardPrice and "yardBlock" or k end
   local id="stored"..k..i
   if S[id]~=model then hide(id);S[id]=model end
   put(id,model,S.loft130 and -5.28 or 4.18,-4.54+i*.86,k=="longblock" and .58 or .016,item)
  end
 end
end
-- The Small Grid origin has a 12 m projected arrow decal. Tint the
-- in-memory material only when it intersects the bay and restore on exit.
local marker,checked
local function change(c,q)
 if marker then
  local prior=marker
  marker=nil
  local obj=scenetree.findObject("sg_gizmo")
  if obj and obj:getID()==prior.id and obj:getField("baseColorFactor",0)==prior.applied then
   obj:setField("baseColorFactor",0,prior.value)
   obj:flush();obj:reload()
  end
 end
 if not c or not q or not getCurrentLevelIdentifier or getCurrentLevelIdentifier()~="smallgrid" then return end
 local right,forward=q*vec3(1,0,0),q*vec3(0,1,0)
 if math.abs(c:dot(right)+.825)>10.1 or math.abs(c:dot(forward))>10.6 or math.abs(c.z)>1 then return end
 local obj=scenetree.findObject("sg_gizmo")
 if not obj then return end
 local saved=obj:getField("baseColorFactor",0)
 if not saved or saved=="" then return end
 marker={id=obj:getID(),value=saved}
 obj:setField("baseColorFactor",0,"0.08 0.08 0.08 0.14")
 marker.applied=obj:getField("baseColorFactor",0)
 obj:flush();obj:reload()
end
function M.marker(c,q)
 if rawequal(c,checked) then return end
 checked=c
 local ok,why=pcall(change,c,q)
 if not ok and log then log("W","Shadetree","Grid marker: "..tostring(why)) end
end
return M
