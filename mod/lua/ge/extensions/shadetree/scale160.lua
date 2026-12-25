-- Four flush pads under the marked parking spot. No changes to gravity, springs or mass.
local M={}
local seq,req,expiry=0,{},0
local last,shown,drive,check
local function show(t)
 shown=t~=nil
 if guihooks then guihooks.trigger("ShadetreeScale160",t or false) end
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
 show(t)
 check=8
end
function M.request(v,row,slot,note,occupied)
 if not v or not v.queueLuaCommand then return end
 seq=seq+1
 req[seq-8]=nil
 req[seq]={id=v:getID(),row=row,slot=slot,note=note,occupied=occupied or false}
 if not row then
  expiry=seq;check=5
  show({busy=true})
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
 if pending then show({pending=true});check=6;expiry=0;return end
 M.request(v,nil,S.data.serial,not centered(S,S.id) and "Center all four tires on the pads" or nil)
end
local timer,settled=0,0
function M.tick(dt,h,S,car,id,d)
 if shown then
  check=check-math.min(dt,.125)
  if check<=0 or S and (not S.coach or S.coach.held) or not S and (not car or car:getID()~=id or car:getVelocity():length()>.3) then
   expiry=0;show()
  end
 end
 if S or not h or not car or not id or car:getID()~=id then drive=nil;settled=0;timer=0;return end
 timer=timer-dt
 if timer>0 then return end
 timer=.35
 if (car:getPosition()-h.centre):length()>3 or car:getVelocity():length()>.18 then drive=nil;settled=0;return end
 if drive~=id then
  if not centered(h,id) then settled=0;return end
  -- Wait for suspension load and the driver node masses to settle after entry.
  settled=settled+1
  if settled>=4 then drive=id;M.request(car,nil,d and d.serial,nil,true) end
 end
end
function M.onClientEndMission()
 req,drive,last,expiry,settled,timer={},nil,nil,0,0,0
 if shown then show() end
end
M.onExtensionUnloaded=M.onClientEndMission
return M
