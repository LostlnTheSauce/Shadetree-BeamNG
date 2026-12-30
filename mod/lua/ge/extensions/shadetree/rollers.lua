local M={}
local center,rot,blocked,build
local panel,run,history,leaving
local key,clock,beat=0,0,0
local path="settings/shadetree_rollers_v1.json"
local record160
local save290,id290
function M.location(c,q,b,label,d,save,id)
 save290,id290=save,id
 record160=d
 center=c and c+q*(shadetree_loft130 and shadetree_loft130.inside(c) and vec3(-8.96,-9.07,0) or vec3(9,-1.37,0))
 rot,blocked,build=q,b,label
end
local function inRange(n,limit)
 return type(n)=="number" and n>=0 and n<=limit
end
local function validEntry(e)
 if type(e)~="table" or type(e.points)~="table" or #e.points<5 or #e.points>200
  or not inRange(e.peakHP,4000) or not inRange(e.peakNm,4000)
  or type(e.label)~="string" or type(e.date)~="string" then return false end
 local rpm,count=0,0
 for k,p in pairs(e.points) do
  if type(k)~="number" or k<1 or k>#e.points or k%1~=0 then return false end
  count=count+1
 end
 if count~=#e.points then return false end
 for _,p in ipairs(e.points) do
  if type(p)~="table" or not inRange(p.rpm,20000) or p.rpm<=rpm
   or not inRange(p.hp,4000) or not inRange(p.nm,4000) then return false end
  rpm=p.rpm
 end
 return true
end
function M.history()
 if not history then
  local ok,data=pcall(jsonReadFile,path)
  history={}
  if ok and type(data)=="table" then
   for _,entry in ipairs(data) do
    if validEntry(entry) then
     history[#history+1]=entry
    end
    if #history>=8 then break end
   end
  end
 end
 return history
end
function M.locked() return run~=nil end
function M.status() return panel end
local function send()
 guihooks.trigger("ShadetreeRollers",panel or false)
end
local function hide()
 if panel then panel=nil;send() end
end
local function pose(v)
 if shadetree_garage290 and ((not panel or panel.state~="results") and not shadetree_garage290.access(record160) or id290 and v and v:getID()~=id290) then return end
 if not center or not v or blocked or v:getJBeamFilename()~="barstow" then return end
 local p=v:getPosition()
 if (p-center):length()>9 or v:getWheelCount()~=4 then return end
 local f=v:getDirectionVector():normalized()
 local axle={}
 for i=0,3 do
  local n=v:getWheelAxisNodes(i)
  local a=(v:getNodePosition(n[1])+v:getNodePosition(n[2]))*.5
  axle[#axle+1]={point=a,y=a:dot(f)}
 end
 table.sort(axle,function(a,b)return a.y<b.y end)
 local rel=p+(axle[1].point+axle[2].point)*.5-center
 if math.abs(rel.z-.35)>.46 then return end
 local x,y=rot*vec3(1,0,0),rot*vec3(0,1,0)
 local dx,dy,angle=rel:dot(x),rel:dot(y),math.deg(math.atan2(f:dot(x),f:dot(y)))
 if math.abs(dx)>3 or math.abs(dy)>7 then return end
 local ready=math.abs(dx)<.38 and math.abs(dy)<.43 and math.abs(angle)<10 and v:getVelocity():length()<.34
 return ready,dx,dy,angle
end
local function supply180()
 local b=record160 and record160.bottom
 if b and (b.oil or 5)<2 then return "Low oil. Lift off and check the dipstick." end
 if b and (b.coolant or 100)<50 then return "Low coolant. Lift off and check the radiator when cool." end
end
local function stop()
 if not run or run.stopping then return end
 run.stopping=true
 local v=scenetree.findObjectById(run.id)
 if v then v:queueLuaCommand("if stgRollers then stgRollers.finish("..key..") end") end
 panel.message="Lift off. Select neutral or hold the clutch until the drums stop."
end
function M.toggle()
 local v=be:getPlayerVehicle(0)
 if run then stop();return true end
 if panel and panel.state=="results" then leaving=v and v:getID();hide();return true end
 if shadetree_garage290 and not shadetree_garage290.access(record160) then
  require("stgSay193").say("Laptop / Lift, dyno and stand / Pay for a pull or buy the dyno",5,"stgRollers")
  return false
 end
 local ready,x,y,a=pose(v)
 if not ready then
  require("stgSay193").say(not center and "Pin the garage first. The dyno is 9 m to its right." or "Close the workshop and stop with rear tires on the dyno.",4,"stgRollers")
  return false
 end
 leaving=nil
 key=key+1
 local prev=M.history()[1]
 panel={state="armed",message="Connecting load cell",rpm=0,nm=0,hp=0,speed=0,dx=x,dy=y,angle=a,peakHP=0,peakNm=0,points={},previous=prev and prev.points or {}}
 local tag=shadetree_racing and shadetree_racing.fingerprint160 and shadetree_racing.fingerprint160(record160,build)
 run={career=record160,save=save290,setup160=tag,id=v:getID(),label=type(build)=="string" and build or "Barstow",timeout=0,bins={},idle=0}
 panel.message=supply180() or panel.message
 if record160 and record160.bottom and shadetree_dyno and shadetree_dyno.risk then
  run.vibration180=shadetree_dyno.risk(record160)%8>=4
 end
 v:queueLuaCommand("if not stgRollers then extensions.load('stgRollers') end;stgRollers.begin("..key..")")
 send()
 return true
end
function M.gears(id,k,...)
 if run and run.id==id and k==key then run.gears={...} end
end
local function complete(code)
 local session=run
 local tag=run.setup160
 local sweep=run.rise160 or 0
 local gears=run.gears
 local temp=core_environment and core_environment.getTemperatureK and core_environment.getTemperatureK()
 local label,spun=run.label,run.spun
 run=nil
 panel.speed,panel.rpm,panel.hp,panel.nm=0,0,0,0
 panel.state="results"
 panel.message=spun and "Short pull. Hold a forward gear through a longer sweep. Alt K to dismiss."
  or "No drum speed. Release both brakes, select a forward gear and ease into throttle. Alt K to dismiss."
 if code<0 then
  panel.points,panel.peakHP,panel.peakNm={},0,0
  local reason=({[-3]="Rear wheel turned backward. Select a forward gear and ease into throttle.",
   [-4]="Check the rear tires and wheels.",[-5]="Load cell lost contact. Reconnect at a stop.",
   [-6]="Car moved. Center the rear tires over the drums."})[code]
  panel.message=(reason or "Test interrupted. Use a stopped, running rear-drive 353.").." Alt K to dismiss."
 elseif #panel.points>=5 and sweep<800 then
  panel.message="No rising sweep. Try a lower gear and pull through at least 800 rpm. Run discarded."
  panel.points,panel.peakHP,panel.peakNm={},0,0
 elseif #panel.points>=5 then
  local h=M.history()
  local drive=session.career and shadetree_chassis and shadetree_chassis.driveline and shadetree_chassis.driveline(session.career)
  table.insert(h,1,{setup160=tag,points=panel.points,peakHP=panel.peakHP,peakNm=panel.peakNm,label=label,gears=gears,
   gear150=session.gear150,final150=drive and drive.final or nil,temp=temp and temp-273.15 or nil,date=os.date("%Y-%m-%d %H:%M:%S")})
  if #h>8 then table.remove(h) end
  local ok,result=pcall(jsonWriteFile,path,h,true)
  local receipt=""
  if ok and result~=false and session.career==record160 and shadetree_garage290 then
   receipt=shadetree_garage290.consume(record160,session.save,session.proven340 or panel.peakHP,session.load340 or 0)
  end
  panel.message=(ok and result~=false and "Pull saved"..receipt or "Cannot save pull").."   /   Alt K to dismiss"
 end
 send()
end
function M.reading(id,k,code,rpm,hp,nm,speed,throttle,gear,pedal)
 if not run or id~=run.id or k~=key then return end
 if code<=0 then complete(code);return end
 run.timeout=0
 panel.rpm,panel.hp,panel.nm,panel.speed=rpm,0,0,speed
 panel.gear=gear
 if speed>=5 then run.spun=true end
 if code==2 then run.stopping=true end
 if run.stopping then panel.message="Lift off. Select neutral or hold the clutch until the drums stop.";return end
 if (pedal or throttle)>.2 then run.started=true end
 -- Suppress clutch engagement, shifts and torsional oscillations. Integrate 
 -- signed wheel work over a moving 350 ms window before converting to torque.
 if run.gear~=gear or (run.rpm and rpm<run.rpm-160) or throttle<.35 or speed<5 or rpm<950 or gear<=0 then
  run.window={}
  run.full340=nil
  run.start160=nil
  run.gear=gear
 elseif run.window then
  local w=run.window
  w[#w+1]={hp=hp,rpm=rpm}
  if #w>7 then table.remove(w,1) end
  if #w==7 then
   local sum,power=0,0
   for _,s in ipairs(w) do sum=sum+s.rpm;power=power+s.hp end
   hp,rpm=power/7,sum/7
   nm=hp*7120.91/rpm
   panel.hp,panel.nm=math.max(hp,0),math.max(nm,0)
  end
 end
 run.rpm=panel.rpm
 if throttle<.90 then run.full340=nil end
 if run.window and #run.window==7 and run.window[7].rpm>run.window[1].rpm-100 and hp>2 and hp<4000 and nm<4000 then
  -- Label only gears contributing to the curve. The driver can select
  -- neutral before the drums stop. Zero denotes a multi-gear trace.
  if not run.gear150 then run.gear150=gear
  elseif run.gear150~=gear then run.gear150=0 end
  run.start160=math.min(run.start160 or rpm,rpm)
  run.rise160=math.max(run.rise160 or 0,rpm-run.start160)
  if throttle>=.90 then
   -- Keep proof within one loaded sweep. A spike in another gear can't
   -- supply the horsepower for an otherwise qualifying low-power run.
   if not run.full340 or rpm<run.full340 then run.full340,run.peak340=rpm,hp end
   run.peak340=math.max(run.peak340,hp)
   run.load340=math.max(run.load340 or 0,rpm-run.full340)
   if rpm-run.full340>=800 then run.proven340=math.max(run.proven340 or 0,run.peak340) end
  end
  panel.state="running"
  panel.message="Measuring at the wheels. Lift to finish."
  local bin=math.floor((rpm+50)/100)*100
  local point=run.bins[bin]
  if not point then
   point={rpm=bin,hp=0,nm=0}
   table.insert(panel.points,point)
   table.sort(panel.points,function(a,b)return a.rpm<b.rpm end)
   run.bins[bin]=point
  end
  if hp>point.hp then point.hp,point.nm=hp,nm end
  -- Over-revving to find a higher number can cook a fresh engine.
  -- Require a sustained fall under full load. Never end a pull for the player.
  if hp>=panel.peakHP then run.peakAt180=rpm end
  local past=run.peakAt180 and rpm>run.peakAt180+280 and hp<panel.peakHP*.935 and throttle>.82 and run.rise160>=800
  run.fall180=past and (run.fall180 or 0)+1 or 0
  if run.vibration180 and rpm>3550 then
   panel.message="Heavy vibration. Lift off and check rotating assembly balance."
  elseif run.fall180>=7 then
   panel.message="Power is falling. Lift off to save the pull."
  end
  panel.peakHP=math.max(panel.peakHP,hp)
  panel.peakNm=math.max(panel.peakNm,nm)
 elseif panel.state=="armed" then
  panel.message=gear<=0 and "Release both brakes. Select a forward gear." or speed<5 and "Ease off the clutch and apply throttle." or "Hold a steady gear and accelerate through the pull."
 end
 panel.message=supply180() or panel.message
 if run.started then
  run.idle=(pedal or throttle)<.1 and run.idle+1 or 0
  if run.idle>=14 then stop() end
 end
end
function M.onUpdate(dt,sim)
 clock=clock+dt
 if clock<.095 then return end
 local elapsed=clock
 clock=0
 if not center and not run then hide();return end
 local v=be:getPlayerVehicle(0)
 local ready,x,y,a=pose(v)
 if run then
  run.timeout=run.timeout+((sim or 0)>0 and elapsed or 0)
  if run.timeout>4 and (sim or 0)>0 then stop();complete(-2);return end
  if not v or v:getID()~=run.id or ready==nil or math.abs(x)>.68 or math.abs(y)>.77 or math.abs(a)>16 then stop()
  elseif not run.stopping then v:queueLuaCommand("if stgRollers then stgRollers.beat("..key..") end") end
  send()
 elseif ready==nil or not ready and shadetree_garage290 and not shadetree_garage290.access(record160) then leaving=nil;hide()
 elseif leaving==v:getID() then
  -- A driver who dismissed a pull is leaving the pad. Re-arm with K
  -- immediately, or get alignment prompts on the next approach.
  hide()
 elseif not panel or panel.state~="results" or not ready then
  panel={state="approach",rpm=0,hp=0,nm=0,speed=0,peakHP=0,peakNm=0,points={},previous={},dx=x,dy=y,angle=a,
   message=ready and "Centered. Alt K to lock rollers." or math.abs(a)>=10 and "Face the same direction as the garage bay." or
    math.abs(x)>=.38 and (x>0 and "Move left" or "Move right") or math.abs(y)>=.43 and (y>0 and "Reverse slowly" or "Roll forward slowly") or "Stop to lock rollers."}
  send()
 end
end
local function release()
 stop();run=nil;center=nil;leaving=nil;hide()
end
M.onClientEndMission=release
M.onExtensionUnloaded=release
function M.onVehicleDestroyed(id) if run and run.id==id then run=nil;hide() end end
return M

