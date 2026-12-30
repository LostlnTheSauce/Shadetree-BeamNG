-- Box axes follow the displayed mesh through engine roll and loose part turns.
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local abs,min,max=math.abs,math.min,math.max
function M.box(p,q,w,l,h)
 return {origin=p,q*vec3(1,0,0),q*vec3(0,1,0),q*vec3(0,0,1),half={w*.5,l*.5,h*.5}}
end
function M.mesh(p,q,g,scale)
 local s=scale or 1
 return M.box(p+q*vec3(g.x*s,g.y*s,(g.z+g.h*.5)*s),q,g.w*s,g.l*s,g.h*s)
end
function M.ray(box,eye,f,pad,limit)
 local r,lo,hi=box.origin-eye,.025,limit or 2.25
 for i=1,3 do
  local p,a,h=r:dot(box[i]),f:dot(box[i]),box.half[i]+(pad or 0)
  if abs(a)<1e-6 then
   if abs(p)>h then return end
  else
   local l,u=(p-h)/a,(p+h)/a
   lo,hi=max(lo,min(l,u)),min(hi,max(l,u))
   if lo>hi then return end
  end
 end
 return lo,hi
end
function M.off(p,eye,f)
 local v=p-eye
 local t=v:dot(f)
 return (v-f*t):length(),t
end
-- The previous target only gets a small advantage inside its own pick area.
function M.weight(S,kind,id,miss)
 local last=S.aim130
 if not last or last.data~=S.data or last.kind~=kind or last.id~=id or miss<.004 then return 1 end
 return .78
end
function M.remember(S,kind,id)
 S.aim130=id and {data=S.data,kind=kind,id=id} or nil
end
-- A rolled stand exposes the same outside surfaces as the upright one.
function M.blocked141(S,eye,f,depth)
 if not S.mount or depth<=.03 then return false end
 local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
 if not q then return false end
 local block=M.box(S.mount+q*vec3(0,0,-.325),q,.34,.608,.309)
 return M.ray(block,eye,f,0,depth-.01)~=nil
end
-- 1.8.6: with the engine rolled over on the stand, whatever sits on the far side
-- of the block is out of reach. Upright and in the car the older checks hold,
-- so nothing about those changes here. Hardware set into this side only has a little iron in
-- front of it, so ask how far the line of sight runs through the block.
function M.hidden186(S,eye,p)
 local t=S.transfer
 if not p or not eye or not S.mount or not t or not t.rot or t.stage~="stand" or (t.index or 0)==0 then return false end
 local q=S.engineFrame180 or t.rot
 local v=p-eye
 local depth=v:length()
 if depth<.06 then return false end
 local a,b=M.ray(M.box(S.mount+q*vec3(0,0,-.325),q,.34,.608,.309),eye,v*(1/depth),0,depth)
 return a~=nil and b-a>.12
end
-- Scope all depth tests to the current engine axes. Its frame follows a
-- tilted car, a moving stand and all eight stand roll positions.
function M.engineBetween(S,eye,f,depth)
 if not S.mount or depth<.04 then return false end
 local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
 if not q then return false end
 if M.blocked141(S,eye,f,depth) or S.pan099 and M.ray(S.pan099,eye,f,0,depth-.01) then return true end
 for _,box in ipairs(S.solids099 or {}) do
  if M.ray(box,eye,f,0,depth-.01) then return true end
 end
 return false
end
-- Apply the same access check to empty seats, installed parts and captive
-- hardware. Test the centre line before giving a fastener any edge bias.
function M.access(S,kind,id,eye,p)
 if kind=="shortblock" and id~="frontSeal" and S.data and S.data.service and S.data.service.stage=="vehicle" and not under180.sees(S,eye,p) then return false end
 if kind~="shortblock" and M.hidden186(S,eye,p) then return false end
 local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
 if not S.mount or not q then return true end
 if kind=="service" and id:match("^fixthermostat") or kind=="maintenance" and id=="thermostat" then
  return (eye-p):dot(q*vec3(0,0,1))>-.012
 end
 if kind=="service" and id:match("^cover[12]$") and S.coverFaces141 then
  local depth=(p-eye):length()
  if depth>.025 and M.blocked141(S,eye,(p-eye)*(1/depth),depth) then return false end
 end
 if kind=="service" and id:match("^bolt%d$") and S.coverFaces141 then
  local bank=tonumber(id:sub(5))<=4 and "cover1" or "cover2"
  for _,box in ipairs(S.coverFaces141) do
   if box.id==bank and (eye-p):dot(box[3])<-.01 then return false end
  end
 end
 if kind=="service" and id:match("^bell%d$") then
  -- The hex faces aft. From below it can be approached past the lower lip.
  local v=eye-p
  if v:dot(q*vec3(0,1,0))>.005 and v:dot(q*vec3(0,0,1))>-.15 then return false end
  return not M.engineBetween(S,eye,(p-eye):normalized(),v:length())
 end
 -- Pan hardware sits outside the skirt. A visible side or underside
 -- approach is valid, a sight line through the block or far rail is not.
 if kind=="shortblock" and (id:match("^panBolt") or id=="pan" and S.data.bottom.pan) then
  local v=p-eye
  local depth=v:length()
  if depth<.025 then return false end
  local ray=v*(1/depth)
  if M.blocked141(S,eye,ray,depth) then return false end
  if id~="pan" and S.pan099 then
   local box=S.pan099
   if M.ray(box,eye,ray,-.015,depth-.008) then return false end
   -- The outermost cap heads sit just past the block edge but underneath
   -- the full-width flange. Only accept a view clearing the lip itself.
   local e=eye-box.origin
   local high=e:dot(box[3])-box.half[3]
   if high>0 and high+v:dot(box[3])<0 then
    local hit=e-ray*(high/ray:dot(box[3]))
    if abs(hit:dot(box[1]))<box.half[1] and abs(hit:dot(box[2]))<box.half[2] then return false end
   end
  end
 end
 if kind=="shortblock" and (id:match("^rodCap") or id:match("^rodBolt") or id:match("^main") or id=="crank"
    or id=="pickup" or id=="pump" or id:match("^pumpBolt") or id:match("^pickupBolt") or id=="panSeal" or id=="pan" and not S.data.bottom.pan) then
  -- A sightline into the crankcase must actually enter the open sump
  -- perimeter. Check the rail crossing, not the player's world height.
  local up=q*vec3(0,0,1)
  local e=eye-S.mount
  local low=e:dot(up)
  if low>=-.48 then return false end
  local rise=(p-eye):dot(up)
  if rise>0 and low+rise>-.485 then
   local cross=e+(p-eye)*((-.485-low)/rise)
   if abs(cross:dot(q*vec3(1,0,0)))>.19 or abs(cross:dot(q*vec3(0,1,0)))>.33 then return false end
  end
 end
 if kind=="surgery" and (id=="cover" or id=="seal" or id=="pump" or id=="balancer" or id=="chain" or id=="camgear"
   or id=="crankgear" or id=="cam" or id=="belt") or kind=="service" and id:match("^front") then
  return (eye-S.mount):dot(q*vec3(0,1,0))>.302
 end
 return true
end
function M.mountClear(S,kind,id,eye,f,p)
 local depth=(p-eye):dot(f)
 if depth<.02 or depth>2.25 or castRayStatic and depth>castRayStatic(eye,f,3)+.065 then return false end
 if not M.access(S,kind,id,eye,p) then return false end
 if kind=="spark" and id:match("^plug%d") and shadetree_service then return shadetree_service.clearPlug180(S,eye,p) end
 return true
end
-- A solid surface shields points behind it. Inset hardware keeps a small
-- working radius, including a final turn at zero.
function M.surface(box,eye,f,hit,limit)
 local enter,exit=M.ray(box,eye,f,0,limit)
 if not enter then return end
 if not hit then return enter end
 local miss,t=M.off(hit.pos,eye,f)
 if t<enter-.060 then return end
 if t<=exit+.016 and miss<=((hit.level==0 or hit.empty) and .010 or .023) then return end
 return enter
end
-- Only a placement preview needs corners. The HUD identifies ordinary hover.
function M.draw(box,blocked,seat)
 if not seat or not box or not debugDrawer or not debugDrawer.drawLine or not ColorF then return end
 local c=blocked and not box.near and ColorF(1,.30,.16,.96) or ColorF(.23,1,.69,.9)
 local a={}
 for i=1,3 do a[i]=box[i]*(box.half[i]+.004) end
 for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
  local p=box.origin+a[1]*x+a[2]*y+a[3]*z
  debugDrawer:drawLine(p,p-a[1]*(x*.40),c)
  debugDrawer:drawLine(p,p-a[2]*(y*.40),c)
  debugDrawer:drawLine(p,p-a[3]*(z*.40),c)
 end end end
end
return M
