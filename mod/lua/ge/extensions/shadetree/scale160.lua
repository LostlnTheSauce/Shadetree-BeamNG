-- Four flush pads under the marked parking spot. No changes to gravity, springs or mass.
local M={}
local seq,req,expiry=0,{},0
local last,shown,drive,check
local function show(t) shown=t end
-- Up on the right wall, toed toward the car. Chosen on purpose: over the bench it
-- looked out of place. Its figures are small meshes of
-- their own, so they change the same way in the workshop and from the car.
local SIGN={6.56,6.1,2.42}
local BUTTON={6.985,6.1,1.42}
local figures={}
local function loft(h) return h and h.centre and shadetree_loft130 and shadetree_loft130.inside(h.centre) end
local function pose(h) return h.centre+h.rot*vec3(SIGN[1],SIGN[2],SIGN[3]),quatFromDir(h.rot*vec3(.866,.5,0),vec3(0,0,1)) end
function M.button184(h) return h.centre+h.rot*vec3(BUTTON[1]-.05,BUTTON[2],BUTTON[3]) end
function M.shown184() return shown end
function M.note184() return shown and shown.note end
-- What the sign says: a list of {mesh, x, z}.
function M.text184(t)
 local out={}
 local function number(n,width,x,step,z,kind)
  local s=tostring(math.max(0,math.min(10^width-1,math.floor(n+.5))))
  for i=1,#s do out[#out+1]={kind..s:sub(i,i),x+(width-#s+i-1)*step,z} end
 end
 if not t then number(0,4,-.42,.2,.095,"scaleBig184_");return out end
 if not t.kg then
  for i=0,3 do out[#out+1]={"scaleBig184_dash",-.42+i*.2,.095} end
  return out
 end
 number(t.kg*2.20462262,4,-.42,.2,.095,"scaleBig184_")
 local a=t.loads
 if a then
  for _,c in ipairs({{"FL",-.485,-.146},{"FR",-.075,-.146},{"RL",-.485,-.284},{"RR",-.075,-.284}}) do
   number(a[c[1]]*2.20462262,4,c[2],.062,c[3],"scaleSmall184_")
  end
  number(t.front,2,.44,.062,-.146,"scaleSmall184_")
  number(t.cross,2,.44,.062,-.284,"scaleSmall184_")
 end
 return out
end
local function wipe()
 for k,id in pairs(figures) do
  local o=scenetree and scenetree.findObjectById(id)
  if o then o:delete() end
  figures[k]=nil
 end
end
local drawn,where
local function display(h,id)
 if not createObject or not scenetree or not scenetree.MissionGroup then return end
 if not loft(h) then if next(figures) then wipe() end;drawn=nil;return end
 -- Another car on the pads has not been weighed.
 local t=shown
 if t and t.id and id and t.id~=id then t=nil end
 -- Compare the position as text: the game cannot compare one with nil.
 local spot=tostring(h.centre)
 if drawn and drawn.t==t and where==spot then return end
 if where~=spot then wipe() end
 where=spot
 -- The sign can be the first shop model of the session.
 local paint=extensions and require("stgPaint180") or dofile("mod/lua/common/stgPaint180.lua")
 paint.load()
 local p,q=pose(h)
 local wanted={}
 local function put(k,mesh,at,q)
  wanted[k]=true
  if not figures[k] then
   local o=createObject("TSStatic")
   o:setField("shapeName",0,"/art/shapes/shadetree_grant/stg_"..mesh..".dae")
   o:setField("collisionType",0,"None")
   o:setField("decalType",0,"None")
   o:setField("castShadows",0,"0")
   o:registerObject("STG353_scale_"..k:gsub("[^%w_]","m"))
   scenetree.MissionGroup:addObject(o)
   o:setPosRot(at.x,at.y,at.z,q.x,q.y,q.z,q.w)
   figures[k]=o:getID()
  end
 end
 -- The workshop clears its own things away while you drive, so the sign and
 -- the button are kept here with the figures.
 put("sign","scaleSign184",p,q)
 put("button","scaleButton184",h.centre+h.rot*vec3(BUTTON[1],BUTTON[2],BUTTON[3]),quatFromDir(h.rot*vec3(1,0,0),vec3(0,0,1)))
 for _,f in ipairs(M.text184(t)) do
  put(string.format("%s_%d_%d",f[1],f[2]*1000,f[3]*1000),f[1],p+q*vec3(f[2],-.047,f[3]),q)
 end
 for k,n in pairs(figures) do
  if not wanted[k] then
   local o=scenetree.findObjectById(n)
   if o then o:delete() end
   figures[k]=nil
  end
 end
 drawn={t=t}
end
local function valid(n) return type(n)=="number" and n>0 and n<1e5 end
function M.receive(id,t)
 if type(t)~="table" or not valid(t.kg) then return end
 local p=req[t.token]
 if not p or p.id~=id then return end
 req[t.token]=nil
 if p.row then p.row.kg=math.floor(t.kg*10+.5)/10;return end
 if expiry~=t.token then return end
 local a=t.loads
 if a and valid(a.FL) and valid(a.FR) and valid(a.RL) and valid(a.RR) then
  local total=a.FL+a.FR+a.RL+a.RR
  t.front=100*(a.FL+a.FR)/total
  t.cross=100*(a.FR+a.RL)/total
  for k,x in pairs(a) do a[k]=x/total*t.kg end
 else t.loads=nil end
 if last and last.slot==p.slot and last.occupied==p.occupied then t.delta=t.kg-last.kg end
 last={kg=t.kg,slot=p.slot,occupied=p.occupied}
 t.occupied=p.occupied
 t.note=p.note
 t.id=id
 show(t)
 check=nil
end
function M.request(v,row,slot,note,occupied)
 if not v or not v.queueLuaCommand then return end
 seq=seq+1
 req[seq-8]=nil
 req[seq]={id=v:getID(),row=row,slot=slot,note=note,occupied=occupied or false}
 if not row then
  expiry=seq;check=7
  show({busy=true,id=v:getID()})
 end
 v:queueLuaCommand("if not stgScale160 then extensions.load('stgScale160') end;if stgScale160 then stgScale160.read("..seq..","..tostring(not row and not note)..") end")
end
local function pad(i)
 return vec3(i%2==1 and -1.025 or .405,i<=2 and 1.48 or -1.30,0)
end
function M.floor(S,spawn,move)
 if not S.objects.pad160_1 then
  for i=1,4 do
   local k="pad160_"..i
   spawn(k,"u5pad160")
   move(k,S.centre+S.rot*pad(i),S.rot)
  end
 end
end
local function centered(h,id)
 local hubs=shadetree_chassis.hubs({id=id,rot=h.rot})
 if #hubs~=4 then return false end
 local q=h.rot:inversed()
 for i,p in ipairs(hubs) do
  local dp=q*(p-h.centre)-pad(i)
  if math.abs(dp.x)>.24 or math.abs(dp.y)>.32 or dp.z>.46 or dp.z<.18 then return false end
 end
 return true
end
function M.read(S,v,pending)
 if pending then show({pending=true,id=S.id});check=nil;expiry=0;return end
 M.request(v,nil,S.data.serial,not centered(S,S.id) and "Center all four tires on the pads" or nil)
end
local timer,settled=0,0
function M.tick(dt,h,S,car,id,d)
 -- The reading stays up until the car leaves the pads. No answer means dashes.
 if check and shown then
  check=check-math.min(dt,.125)
  if check<=0 then expiry=0;check=nil;show({id=shown.id}) end
 end
 display(h,S and S.id or id)
 if S or not h or not car or not id or car:getID()~=id then drive=nil;settled=0;timer=0;return end
 timer=timer-dt
 if timer>0 then return end
 timer=.35
 if (car:getPosition()-h.centre):length()>3 or car:getVelocity():length()>.18 then drive=nil;settled=0;expiry=0;check=nil;show();return end
 if drive~=id then
  if not centered(h,id) then settled=0;return end
  -- Wait for suspension load and the driver node masses to settle after entry.
  settled=settled+1
  if settled>=4 then drive=id;M.request(car,nil,d and d.serial,nil,true) end
 end
end
function M.onClientEndMission()
 req,drive,last,expiry,settled,timer={},nil,nil,0,0,0
 show();check=nil;wipe();drawn=nil
end
M.onExtensionUnloaded=M.onClientEndMission
return M
