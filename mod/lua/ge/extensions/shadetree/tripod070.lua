-- 0.70 work light tripod. The player picks it up with K, carries it to any
-- clear spot on the bay floor, turns it with the wheel and sets it down. The
-- lamp keeps shining while carried so the player can judge the light before
-- committing. The pose lives in d.garage.spot070 as the model origin in
-- garage coordinates, the same frame as the laptop presets in bay.lua.
local M={}
-- Footprint and floor-equipment tests shared with the rolling stand.
local R=extensions and require("stgRoll070") or dofile("mod/lua/common/stgRoll070.lua")
local F=extensions and require("stgGarage095") or dofile("mod/lua/common/stgGarage095.lua")
local up=vec3(0,0,1)
local REACH,HEAD=3,1.53
local STEP=math.pi/8
-- Body of the car and the engine stand. Legs stay outside both.
local CAR_X,CAR_Y,STAND_W,STAND_L=.95,2.55,.9,1.22
-- The two lamp heads share one beam from just in front of the lens cages. The
-- old point light stays as a dim fill so the lamp itself still glows. Angles
-- are full cone degrees. Set shadows to "0" if the beam costs too much.
local BEAM={z=1.33,out=.10,pitch=-.22,range="6",inner="38",outer="68",power="1.9",fill="0.55",shadows="1"}
M.beam080=BEAM
M.art095=true
M.id=2071
-- 0.95 lamp heads: K switches them, the wheel tilts them where they stand.
-- Kept in d.garage.lamp095, apart from the strict spot070 record.
M.head095=2072
local TILT,LOW,HIGH=.07,-.9,.5

local function num(v) return type(v)=="number" and v==v and v>-math.huge and v<math.huge end
local function bounds()
 return shadetree_bounds1000 and shadetree_bounds1000.workTripod or {x=0,y=.2305,z=0,w=.626,l=.839,h=1.55}
end
function M.valid(s)
 if s==nil then return true end
 if type(s)~="table" or not num(s.x) or not num(s.y) or not num(s.a) then return false end
 if math.abs(s.x)>40 or math.abs(s.y)>40 or math.abs(s.a)>100 then return false end
 for k in pairs(s) do if k~="x" and k~="y" and k~="a" and k~="loft" then return false end end
 return s.loft==nil or s.loft==true
end
local function garage(S) return S and S.data and S.data.garage end
local function shown(S)
 local g=garage(S)
 return g and type(g.tripod)=="number" and g.tripod>0 and S.objects and S.objects.workTripod~=nil
end
-- Tilt in radians and whether the lamp is off. Bad records read as new.
local function head(S)
 local g=garage(S)
 local l=g and g.lamp095
 if type(l)~="table" then return BEAM.pitch,false end
 return num(l.pitch) and math.max(LOW,math.min(HIGH,l.pitch)) or BEAM.pitch,l.off==true
end
local function setHead(S,pitch,off)
 local plain=math.abs(pitch-BEAM.pitch)<.001
 S.data.garage.lamp095=(off or not plain) and {pitch=not plain and pitch or nil,off=off or nil} or nil
end
-- Footprint centre from the model origin and back.
local function centre(x,y,a)
 local g=bounds()
 local o=quatFromEuler(0,0,a)*vec3(g.x,g.y,0)
 return x+o.x,y+o.y
end
local function origin(cx,cy,a)
 local g=bounds()
 local o=quatFromEuler(0,0,a)*vec3(g.x,g.y,0)
 return cx-o.x,cy-o.y
end
M.centre,M.origin=centre,origin

function M.carrying(S) return S~=nil and S.tripod070~=nil end
-- A saved hand placement only applies to the layout it was made in.
function M.saved(S,g)
 local s=g and g.spot070
 if s and M.valid(s) and (s.loft==true)==(S.loft130 and true or false) then return s.x,s.y,s.a end
end
-- A preset faces the nearer of the engine bay and the stand's usual spot. The
-- presets predate the beam and their own yaw points the heads away from both.
local function facing(S,x,y)
 local sx,sy=-1.95,.78
 if S.rear1000 then sx,sy=3.74,4.62 end
 local dx,dy=-x,1.32-y
 if (sx-x)^2+(sy-y)^2<dx*dx+dy*dy then dx,dy=sx-x,sy-y end
 return math.atan2(-dx,-dy)
end
-- Origin pose to show: the carried preview, a hand placement, then the preset.
function M.pose(S,g,site)
 local c=S.tripod070
 if c and c.x then return c.x,c.y,c.a end
 local x,y,a=M.saved(S,g)
 if x then return x,y,a end
 if site then return site[1],site[2],facing(S,site[1],site[2]) end
end
local function site(S)
 local g=garage(S)
 local sites=shadetree_bay and shadetree_bay.sites070
 return sites and g and sites[g.tripod]
end

local function world(S,x,y,h) return S.centre+S.rot*vec3(x,y,h or 0) end
local function drop(S)
 local id=S.objects and S.objects.tripodBeam
 if not id then return end
 local o=scenetree.findObjectById(id)
 if o then o:delete() end
 local fill=S.beam070 and S.beam070.fill
 if fill and S.objects.tripodLamp==fill then
  local lamp=scenetree.findObjectById(fill)
  if lamp then lamp:setField("brightness",0,"1.68") end
 end
 S.objects.tripodBeam,S.beam070=nil,nil
end
local function create(S)
 if S.noBeam070 or not createObject or not scenetree.MissionGroup then return end
 local o=createObject("SpotLight")
 -- Keep the old point light at full strength if this is unavailable.
 if not o then S.noBeam070=true;return end
 o:setField("range",0,BEAM.range)
 o:setField("innerAngle",0,BEAM.inner)
 o:setField("outerAngle",0,BEAM.outer)
 o:setField("brightness",0,BEAM.power)
 o:setField("color",0,"1 .92 .76 1")
 o:setField("castShadows",0,BEAM.shadows)
 o:registerObject((S.prefix or "STG353_").."tripodBeam")
 scenetree.MissionGroup:addObject(o)
 S.objects.tripodBeam=o:getID()
 return o
end
-- Put the beam on the lamp heads. Cheap to call every frame: it only writes
-- when the lamp moved or bay.lua rebuilt its point light.
function M.light(S,x,y,a)
 if not S or not S.objects or not S.centre then return end
 if not shown(S) then drop(S);return end
 if not x then x,y,a=M.pose(S,garage(S),site(S)) end
 if not x then return end
 local id=S.objects.tripodBeam
 local o=id and scenetree.findObjectById(id)
 if not o then S.beam070=nil;o=create(S) end
 local pitch,off=head(S)
 local idHeads=S.objects.heads095
 local h=S.lampPose095
 if idHeads and (not h or idHeads~=h.id or x~=h.x or y~=h.y or a~=h.a or pitch~=h.pitch) then
  local model=scenetree.findObjectById(idHeads)
  if model then
   local pos=world(S,x,y,BEAM.z)
   local rot=S.rot*quatFromEuler(0,0,a)*quatFromEuler(-pitch,0,0)
   model:setPosRot(pos.x,pos.y,pos.z,rot.x,rot.y,rot.z,rot.w)
   S.lampPose095={x=x,y=y,a=a,pitch=pitch,id=idHeads}
  end
 end
 local lamp=S.objects.tripodLamp
 if not o then
  -- Only the old point light to switch. dim095 is the one switched off.
  if lamp and off~=(S.dim095==lamp) then
   local fill=scenetree.findObjectById(lamp)
   if fill then fill:setField("brightness",0,off and "0" or "1.68");S.dim095=off and lamp or nil end
  end
  return
 end
 local last=S.beam070
 if not last or last.x~=x or last.y~=y or last.a~=a or last.pitch~=pitch then
  local q=S.rot*quatFromEuler(0,0,a)
  local p=world(S,x,y,BEAM.z)+q*vec3(0,-BEAM.out,0)
  local r=quatFromDir(q*vec3(0,-math.cos(pitch),math.sin(pitch)),up)
  o:setPosRot(p.x,p.y,p.z,r.x,r.y,r.z,r.w)
  last={x=x,y=y,a=a,pitch=pitch,off=last and last.off or false,fill=last and last.fill};S.beam070=last
 end
 if last.off~=off then
  o:setField("brightness",0,off and "0" or BEAM.power)
  last.off,last.fill=off,nil
 end
 if lamp and last.fill~=lamp then
  local fill=scenetree.findObjectById(lamp)
  if fill then fill:setField("brightness",0,off and "0" or BEAM.fill);last.fill=lamp end
 end
 return true
end
local function show(S,move,x,y,a)
 if not x then return end
 if S.objects.workTripod then move("workTripod",world(S,x,y),S.rot*quatFromEuler(0,0,a)) end
 local id=S.objects.tripodLamp
 local light=id and scenetree.findObjectById(id)
 if light and light.setPosition then light:setPosition(world(S,x,y,HEAD)) end
 M.light(S,x,y,a)
end

-- The lamp heads first, then the mast and footprint centre to grab the stand.
function M.station(S,eye,f)
 if not S or S.tripod070 or not S.centre or not shown(S) or not eye or not f then return end
 local x,y,a=M.pose(S,garage(S),site(S))
 if not x then return end
 M.light(S,x,y,a)
 local lens=world(S,x,y,1.38)-eye
 local reach=lens:dot(f)
 if reach>.05 and reach<2.2 and (lens-f*reach):length()<.14 then
  local _,off=head(S)
  return M.head095,"WORK LIGHT",(off and "Switch on" or "Switch off").."   /   Wheel   Tilt"
 end
 local cx,cy=centre(x,y,a)
 for _,p in ipairs({{x,y},{cx,cy}}) do
  for _,h in ipairs({.6,1.0,1.4}) do
   local v=world(S,p[1],p[2],h)-eye
   local depth=v:dot(f)
   if depth>.05 and depth<2.2 and (v-f*depth):length()<.22 then return M.id,"WORK LIGHT","Pick up and move" end
  end
 end
end

-- Wheel on the lamp heads. The caller saves once the wheel has settled.
function M.tilt095(S,delta)
 if not S or not shown(S) or S.tripod070 or delta==0 then return false end
 local pitch,off=head(S)
 local new=math.max(LOW,math.min(HIGH,pitch+(delta>0 and TILT or -TILT)))
 if new==pitch then return false,delta>0 and "Light is as high as it tilts" or "Light is as low as it tilts" end
 setHead(S,new,off)
 M.light(S)
 return true
end
function M.switch095(S,save)
 if not S or not shown(S) or S.tripod070 then return false end
 local old=S.data.garage.lamp095
 local pitch,off=head(S)
 setHead(S,pitch,not off)
 if save and not save() then S.data.garage.lamp095=old;return false,"Garage save failed   /   Light unchanged" end
 M.light(S)
 return true
end

local function busy(S)
 local m=S.fluids1000
 return S.hand or S.carry or S.grip10 or S.lifting or S.spray or S.measure or S.orbit or S.chest095
  or S.under and S.under.hand or S.coach and S.coach.held or m and (m.held or m.pouring)
end
function M.lift(S)
 if not S or not S.centre or not shown(S) then return false,"No work light out" end
 if S.tripod070 then return false,"Already carrying the work light" end
 if busy(S) then return false,"Hands full   /   set the part down first" end
 local x,y,a=M.pose(S,garage(S),site(S))
 S.tripod070={a=a or 0,x=x,y=y,ok=true}
 -- The loose-part surfaces include the mast. Rebuild them without it.
 S.surfaces10=nil
 return true,"Work light in hand   /   K   Set down   /   Wheel   Turn"
end

-- Equipment placed with the jugs and instruments, as footprints.
local function equipment(S,items)
 local b=S.data.business
 for k,p in pairs(b and type(b.spots350)=="table" and b.spots350 or {}) do
  local m=(k=="oilJug" or k=="coolantJug") and "m4"..k.."130" or "p5"..(k:gsub("_b$",""))
  local g=shadetree_bounds1000 and shadetree_bounds1000[m]
  if g and type(p)=="table" then items["spot070_"..k]={x=p[1],y=p[2],z=p[3],yaw=p[4],w=g.w,l=g.l,h=g.h,sleep=true} end
 end
 return items
end
local function obstacles(S)
 local items={}
 for k,v in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do items[k]=v end
 return equipment(S,items)
end
-- The main floor of each layout, as bay1000 limits loose parts.
local function inside(S,x,y)
 if S.loft130 then return x>=-5.6 and x<=5.9 and y>=-6.65 and y<=7.45 end
 return x>=-3.25 and x<=5.9 and y>=-4.4 and y<=7.45
end
-- Everything the legs must miss that the loose-part solver does not know.
local function solids(S)
 local t={}
 R.box(t,"Keep the legs clear of the car",0,0,CAR_X*2,CAR_Y*2)
 local x,y
 if S.loft130 and S.rear1000 then
  x,y=R.coords(S)
  R.box(t,"Keep the legs clear of the engine stand",x,y,STAND_W,STAND_L)
 end
 -- The engine itself, wherever it stands or hangs. Skip it over that stand.
 local m=S.mount and S.rot:inversed()*(S.mount-S.centre)
 if m and not (x and math.abs(m.x-x)<.4 and math.abs(m.y-y)<.4) then
  R.box(t,"Keep the legs clear of the engine",m.x,m.y,STAND_W,STAND_L)
 end
 return R.equipment(S,t)
end
-- Tests the turned footprint, so a quarter turn can fit a narrow gap.
local function clash(list,cx,cy,a)
 local g,t=bounds(),{}
 R.box(t,nil,cx,cy,g.w,g.l,a)
 for _,o in ipairs(list) do
  if R.depth(t[1],o)>0 then return o.name end
 end
end
-- Nearby spots to try when the exact one touches the car or equipment.
local nearby={}
for _,r in ipairs({.09,.18,.27,.36}) do
 for k=0,11 do nearby[#nearby+1]={math.cos(k*math.pi/6)*r,math.sin(k*math.pi/6)*r} end
end
-- Floor point under the aim, solved like a loose part: square to the walls
-- when close, clear of benches, parts and equipment, and resting on the floor.
-- Returns ok, origin x, y, reason. A refused spot still returns where it is.
function M.aim(S,eye,f,a)
 if f.z>=-.02 then return false,nil,nil,"Aim at the floor" end
 local d=(eye.z-S.centre.z)/-f.z
 if d<.3 or d>REACH then return false,nil,nil,"Aim at clear floor within reach" end
 if castRayStatic and (castRayStatic(eye,f,d) or d)<d-.08 then return false,nil,nil,"Aim at clear floor within reach" end
 local l=S.rot:inversed()*(eye+f*d-S.centre)
 local L=shadetree_loose1000
 local g=bounds()
 if not L then return false,nil,nil,"Light unavailable" end
 local it={x=l.x,y=l.y,z=0,yaw=a,w=g.w,l=g.l,h=g.h,sleep=true}
 local surfaces=shadetree_bay1000 and shadetree_bay1000.supports340 and shadetree_bay1000.supports340(S) or {}
 local items,list=obstacles(S),solids(S)
 local ok,_,px,py,top=L.probe(items,surfaces,it,l.x,l.y,0,a,{stack=false,reach=.35})
 local rx,ry=origin(l.x,l.y,a)
 if not ok or top>.03 or not inside(S,px,py) then return false,rx,ry,clash(list,l.x,l.y,a) or "Find a clear spot on the floor" end
 local why=clash(list,px,py,a)
 if why then
  for _,n in ipairs(nearby) do
   local x,y=l.x+n[1],l.y+n[2]
   if not clash(list,x,y,a) then
    ok,_,px,py,top=L.probe(items,surfaces,it,x,y,0,a,{stack=false})
    if ok and top<=.03 and inside(S,px,py) and not clash(list,px,py,a) then why=nil;break end
   end
  end
 end
 if why then return false,rx,ry,why end
 local ox,oy=origin(px,py,a)
 return true,ox,oy
end

local function outline(S,x,y,a,ok)
 if not debugDrawer or not debugDrawer.drawLine then return end
 local g=bounds()
 local q=S.rot*quatFromEuler(0,0,a)
 local c=world(S,x,y,.004)+q*vec3(g.x,g.y,0)
 local w,l=g.w*.5,g.l*.5
 local p={c+q*vec3(-w,-l,0),c+q*vec3(w,-l,0),c+q*vec3(w,l,0),c+q*vec3(-w,l,0)}
 local line=ok and ColorF(.54,.85,1,.32) or ColorF(1,.2,.14,.75)
 for i=1,4 do debugDrawer:drawLine(p[i],p[i%4+1],line) end
end

-- Every frame while carried: the lamp and its light follow the aim. A
-- refused spot shows red where it would stand; no floor keeps the last spot.
function M.draw(S,move)
 local c=S and S.tripod070
 if not c then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local ok,x,y,why=M.aim(S,eye,f,c.a)
 c.ok,c.why=ok,why
 if x then c.x,c.y=x,y end
 show(S,move,c.x,c.y,c.a)
 if x then outline(S,x,y,c.a,ok) end
 return "WORK LIGHT",ok and "K   Set down   /   Wheel   Turn   /   Esc   Put back" or (why or "Aim at clear floor").."   /   Esc   Put back"
end

-- K sets down, the wheel turns. Re-solve at key down so the spot is the one
-- under the crosshair now, never last frame's.
function M.act(S,delta,save)
 local c=S and S.tripod070
 if not c then return nil end
 if delta~=0 then
  c.a=(c.a+(delta>0 and STEP or -STEP))%(2*math.pi)
  return true
 end
 local ok,x,y,why=M.aim(S,core_camera.getPosition(),core_camera.getForward(),c.a)
 if not ok then return false,why end
 local g=S.data.garage
 local old=g.spot070
 g.spot070={x=x,y=y,a=c.a,loft=S.loft130 and true or nil}
 if save and not save() then g.spot070=old;return false,"Garage save failed   /   Still holding the light" end
 S.tripod070=nil
 S.surfaces10=nil
 if shadetree_foley805 then shadetree_foley805.event(S,"floor") end
 return true,"Work light set down"
end

-- Esc, leaving the bay or getting in the car: back where it last stood.
-- bay.lua also calls this when the light is packed away, carried or not.
function M.cancel(S,move)
 if S and not shown(S) then drop(S) end
 if not S or not S.tripod070 then return false end
 S.tripod070=nil
 S.surfaces10=nil
 if move and S.centre and shown(S) then show(S,move,M.pose(S,garage(S),site(S))) end
 return true
end

-- The mast stands in the way of loose parts. Tall, so nothing rests on it.
-- The tool chest goes in here too, so bay1000 has one list of floor equipment.
function M.supports(S,box)
 F.supports(S,box)
 if not S or S.tripod070 or not shown(S) then return end
 local x,y=M.pose(S,garage(S),site(S))
 if x then box(x,y,0,.26,.26,3.8,"metal") end
end
return M
