local start=v:getPosition()
 do
  assert(#r.misses==0 and r.fallbacks==0,"missed controls")
  local function point(p) return {p.x,p.y,p.z} end
  local pumps={}
  for _,gas in ipairs({"apex_commercial","apex","nodeline","tyranos_island","trilobite_city_garage","trilobite_garage"}) do
   for ix=1,24 do
    local obj=scenetree.findObject("fuel_"..gas.."_pump_area_"..ix)
    if not obj then break end
    pumps[gas..ix]=point(obj:getPosition())
   end
  end
  local graph={}
  for k,n in pairs(map.getMap().nodes) do
   local t={point(n.pos),n.radius,{}}
   for dest,e in pairs(n.links or {}) do t[3][tostring(dest)]=e.drivability or 1 end
   graph[tostring(k)]=t
  end
  jsonWriteFile("survey220.json",{pumps=pumps,graph=graph,strip=jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json"),start=point(start)},false)
  local R=shadetree_racing
  local function drive(gas,brake,steer)
   send(string.format("input.event('throttle',%.5f,1);input.event('brake',%.5f,1);input.event('steering',%.5f,1)",gas,brake,steer))
  end
  local function park()
   drive(0,0,0)
   send("input.event('parkingbrake',1,1)")
  end
  local function report(k)
   local _,car=W.state800()
   r.road={pos=point(v:getPosition()),dir=point(v:getDirectionVector()),speed=v:getVelocity():length(),meters=car and car.meters806,cash=car and car.business.cash,goals=car and car.business.friday220,trip=k,walk=gameplay_walk.isWalking(),race=R.status()}
   stage("travel "..k)
  end
  local function route(path)
   be:enterVehicle(0,v)
   send("controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1);electrics.setIgnitionLevel(2)")
   for i,p in ipairs(path) do
    local target=vec3(p[1],p[2],0)
    local maxSpeed=math.abs(p[3])
    local sign=p[3]<0 and -1 or 1
    local best=1e9
    local stale=0
    for step=1,1600 do
     local diff=target-v:getPosition();diff.z=0
     local dist=diff:length()
     local f=v:getDirectionVector()
     local speed=v:getVelocity():dot(f)*sign
     local final=i==#path or path[i+1][3]*sign<0
     if dist<(p[4] or (final and .42 or 2)) then break end
     if dist<best-.05 then best=dist;stale=0 else stale=stale+1 end
     if stale>90 or dist>best+1.4 or step==1600 then r.stuck=i;park();return end
     local steer=math.max(-1,math.min(1,(diff.x*f.y-diff.y*f.x)/dist*math.max(1.4,9/math.max(3,dist))))
     local goal=math.min(maxSpeed,final and math.max(.48,math.sqrt(dist)*1.24) or 80)
     local accel=math.min(.95,math.max(0,(goal-speed)*.23))
     local slow=math.min(.8,math.max(0,(speed-goal)*.3))
     drive(sign>0 and accel or slow,sign>0 and slow or accel,steer)
     if step%16==1 then report(i) end
     wait(.04)
    end
   end
   park()
  end
  for seq=1,80 do
   r.seq=seq;report("await");local job
   for i=1,560 do
    if FS:fileExists("route"..seq..".json") then job=jsonReadFile("route"..seq..".json");if job then break end end
    wait(.45)
   end
   if not job or job.done then break end
   r.stuck=nil
   if job.path then route(job.path);wait(.75) end
   if job.off then send("electrics.setIgnitionLevel(0)");wait(.8) end
   if job.start then
    be:enterVehicle(0,v);wait(.4)
    send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);electrics.setIgnitionLevel(3)");wait(1.8);send("electrics.setIgnitionLevel(2)");wait(.6)
   end
   if job.pump then
    gameplay_walk.toggleWalkingMode();wait(1)
    commands.setFreeCamera();wait(.8)
    local a=pumps[job.pump];local p=vec3(a[1],a[2],a[3])
    local dir=v:getPosition()-p;dir.z=0;dir=dir:normalized()
    aim(p+dir*1.32+vec3(0,0,.82),p+vec3(0,0,.43));wait(.5)
    C.input("use",1);C.input("use",0);wait(.7)
    shot("pump220");r.selected=shadetree_fuel210.selecting()
    if r.selected then C.input("use",1);C.input("use",0);wait(1);shot("receipt220") end
    commands.setGameCamera()
   end
   if job.cam then
    commands.setFreeCamera();wait(.35)
    local a=job.cam;aim(vec3(a[1],a[2],a[3]),vec3(a[4],a[5],a[6]))
   end
   if job.game then commands.setGameCamera() end
   if job.save then r.committed=W.save800() end
   if job.photo then wait(.5);shot(job.photo) end
  end
  park();r.travel=(v:getPosition()-start):length()
  local saved=jsonReadFile(shadetree_scenarios.paths())
  r.savedGoals=saved.business.friday220
  r.done=true;stage("done");return
 end
