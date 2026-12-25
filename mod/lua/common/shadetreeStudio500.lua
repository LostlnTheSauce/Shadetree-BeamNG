-- A short-lived second camera photographs real local TSStatics. No edits to
-- the player's car or camera. Dragging coalesces requests, only the latest
-- angle gets a frame. Two alternating temp files bound disk use.
local M={}
local show=require('shadetreeShowroom440')
local profile=require('shadetreeBarstow240')
local view,delay,ticket,ready,ordinal=nil,0,0,0,0
local objects={}
local currentKey,idle
local bay=0
local function dropCamera()
 if view then RenderViewManagerInstance:destroyView(view);view=nil end
end
local function clear()
 dropCamera()
 currentKey=nil
 for _,id in ipairs(objects) do
  local o=scenetree.findObjectById(id)
  if o then
   o:setPosition(vec3(0,0,-900))
   o:delete()
  end
 end
 objects={}
end
M.close=clear
local function spawn(class,path,center,rotation,radius,power)
 if currentKey then return end
 local o=assert(createObject(class))
 if path then
  o:setField("shapeName",0,path)
  o:setField("instanceColor",0,"0.13 0.34 0.58 1")
  o:setField("collisionType",0,"None")
  o:setField("decalType",0,"None")
 end
 o:setField("castShadows",0,"0")
 o.canSave=false
 o:registerObject("stg500_preview"..(#objects+1))
 objects[#objects+1]=o:getID()
 scenetree.MissionGroup:addObject(o)
 if path then
  local q=rotation or quat(0,0,0,1)
  o:setPosRot(center.x,center.y,center.z,q.x,q.y,q.z,q.w)
 else
  o:setField("radius",0,tostring(radius))
  o:setField("brightness",0,tostring(power))
  o:setField("color",0,"1 0.965 0.92 1")
  o:setPosition(center)
 end
 return o
end
local function clamp(x,lo,hi,default)
 if type(x)~="number" or x~=x then return default end
 return math.max(lo,math.min(hi,x))
end
local function start(S,id,az,el,zoom,try)
 local signature=id.."_"..tostring(try)
 -- TSStatic deletion is deferred. Keep successive products outside
 -- each other's frustum even if the renderer retains a previous frame.
 if currentKey~=signature then
  clear()
  bay=(bay+1)%4
 end
 local path,size,wheel=show.studio(id)
 if not path then return false end
 local center=S.centre+vec3(44*(bay%2),44*math.floor(bay/2),98)
 local x,y,z=size[1],size[2],size[3]
 local a,b=wheel and -.54 or 1.08,wheel and .24 or .42
 if (try==2 or try==4) and wheel then
  local shell,bounds=show.studio('fit500')
  if not shell then return false end
  spawn("TSStatic",shell,center)
  local car=S.data.business.car500
  local entry=profile.service500[id]
  for _,i in ipairs({1,3}) do
   local _,t=profile.resolve(S.data,i,car.wheels[i])
   local selected=try==4 or entry.rim.corner==i
   local tire=selected and entry.tire or t or entry.tire
   for _,side in ipairs({-1,1}) do
    local p,s=show.studio(side==-1 and tire.rightService or tire.service)
    if p then
     -- The shell is rotated 180 degrees around Z after centering.
     local pos=center+vec3(side*(.785+s[4])+bounds[4],(i==1 and 1.385 or -1.415)+bounds[5],.304-bounds[6])
     spawn("TSStatic",p,pos,side==-1 and quat(0,0,1,0) or nil)
    end
   end
  end
  a,b=.48,.32
  x,y,z=2,5.5,1.45
 else
  spawn("TSStatic",path,center)
  if not wheel then
   if x>y*2 then a=1.26 end
   if z<math.min(x,y)*.32 then b=.52;a=1.32 end
   if id:find("bumper_R") or id:find("trunk") then a=-1.25 end
   if id:find("fender_L") or id:find("door_L") then a=2.82 end
   if id:find("fender_R") or id:find("door_R") then a=.35 end
  end
 end
 a=a+clamp(az,-100,100,0)
 b=clamp(b+clamp(el,-3,3,0),-1.54,1.54,.32)
 local dir=vec3(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b))
 local wide=x*math.abs(math.sin(a))+y*math.abs(math.cos(a))
 local tall=(x*math.abs(math.cos(a))+y*math.abs(math.sin(a)))*math.abs(math.sin(b))+z*math.cos(b)
 local span=math.max(.04,wide*.55,tall)
 if wheel then span=(try==2 or try==4) and 2.72 or y*1.02 end
 local distance=(span*2.23+math.max(x,y,z)*.20)/clamp(zoom,.55,3,1)
 local lightSize=math.max(.36,math.max(x,y,z))
 spawn("PointLight",nil,center+dir*lightSize+vec3(0,0,lightSize*.62),nil,lightSize*3,2)
 spawn("PointLight",nil,center+vec3(-dir.y,dir.x,.4)*lightSize,nil,lightSize*3,1.4)
 local q=quatFromDir(-dir,vec3(0,0,1))
 local mat=QuatF(q.x,q.y,q.z,q.w):getMatrix()
 mat:setPosition(center+dir*distance)
 currentKey=signature
 idle=0
 local name='ShadetreeStudio500'
 view=RenderViewManagerInstance:getOrCreateView(name)
 view.luaOwned=true
 view.renderCubemap=false
 view.renderEditorIcons=false
 view.namedTexTargetColor=name
 view.resolution=Point2I(800,420)
 view.viewPort=RectI(0,0,800,420)
 view.frustum=Frustum.construct(false, math.rad(30),800/420,.006,math.max(distance+lightSize*2,5))
 view.cameraMatrix=mat
 view.clearColor=ColorI(32,47,54,255)
 view.useManualEV=true
 view.manualEV=12.5
 local main=RenderViewManagerInstance:getView("main")
 if main and main.currentExposure and main.currentExposure>0 then view.currentExposure=main.currentExposure end
 delay=6
 ticket=ticket+1
 return ticket
end
function M.request(S,id,...)
 if not S or not S.computer or type(id)~="string" or #id>100 or not show.supports(id) then return false end
 local ok,n=pcall(start,S,id,...)
 if ok then return n end
 clear();log("W","Shadetree","Studio "..tostring(n));return false
end
function M.poll(n)
 if n~=ticket then return false end
 if n==ready then return "/temp/stg500/laptop"..ordinal..".png" end
 return view and "pending" or false
end
function M.tick(S,dt)
 if not view then
  if currentKey then
   idle=idle+(dt or 0)
   if not S or not S.computer or idle>3 then clear() end
  end
  return
 end
 if not S or not S.computer then clear();return end
 delay=delay-1
 if delay>0 then return end
 ordinal=1-ordinal
 local ok,saved=pcall(function() return view:saveToDisk("/temp/stg500/laptop"..ordinal..".png") end)
 if ok and saved then ready=ticket end
 dropCamera()
end
return M
