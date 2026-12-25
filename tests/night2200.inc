local M={}
local r={misses={},fallbacks=0,passes={}}
local function stage(k) r.stage=k;jsonWriteFile("bay_controls.json",r,true) end
local function wait(n)coroutine.yield(n)end
local function shot(k)
 stage(k)
 require("screenshot").createScreenshotTracked({filename="screenshots/"..k,writeJPG=true,superSampling=1})
 for i=1,40 do wait(.29);if FS:fileExists("screenshots/"..k..".jpg") then break end end
 wait(.35)
end
local function main()
 if shadetree_scale160 then
  local old=shadetree_scale160.receive
  shadetree_scale160.receive=function(id,t) old(id,t);if t.occupied then r.occupiedGauge=t else r.gauge=t end end
 end
 stage("start")
 settings.setValue("fpsLimitBackgroundEnabled",false)
 wait(15)
 local m=assert(shadetree_mode800)
 assert(m.menu(),"no menu")
 wait(.8);m.action("load",{id="02"})
 for i=1,200 do
  stage(m.status())
  if m.active() or i>5 and m.status()=="menu" then break end
  wait(1)
 end
 wait(1);shot("entry")
 assert(m.active(),"no game")
 m.action("resume")
 wait(2)
 wait(.3);shot("first")
 local W=shadetree_workshop
 local S=assert(W.input800(),"no workshop")
 local d=S.data
 assert(d.business.careerSlot==10 and d.service.stage=="vehicle" and d.loc.iron==0 and d.loc.carb==0,"wrong save")
 S.inspect105=nil;S.inspect806=nil
 S.guide155=nil
 local U=shadetree_undercar
 local v=scenetree.findObjectById(S.id)
 r.hubs={}
 for i,h in ipairs(shadetree_chassis.hubs(S)) do r.hubs[i]=tostring(S.rot:inversed()*(h-S.centre)) end
 v:queueLuaCommand([[local n=0;for _,node in pairs(v.data.nodes) do n=n+obj:getNodeMass(node.cid) end
 local a={kg=n};for _,w in pairs(wheels.wheels)do a[w.name]=w.downForce end
 obj:queueGameEngineLua("jsonWriteFile('scale-test.json',"..serialize(a)..",true)")]])
 wait(1);r.scale=jsonReadFile("scale-test.json")
 local c,q=S.centre,S.rot
 commands.setFreeCamera();wait(1.4)
 local function aim(p,b)
  local dir=(b-p):normalized()
  local t=quatFromDir(dir)
  core_camera.setPosRot(0,p.x,p.y,p.z,t.x,t.y,t.z,t.w)
  wait(.17)
 end
 local function at(x,y,h)return c+q*vec3(x,y,h)end
 local function view(k,x,y,h,a,b,z)
  aim(at(x,y,h),at(a,b,z))
  shot(k)
 end
 local C,T,A=shadetree_controls800,shadetree_tools1000,shadetree_assembly
 local function point(x,y,z)return S.mount+q*vec3(x,y,z) end
 local function press(k,v)
  C.input(k,v or 1);if k~="cycle" then C.input(k,0) end
  wait(.12)
 end
 local function use() press("use") end
 local function tool(size)
  if not size then press("hands");return end
  press("combo")
  for i=1,9 do if T.current(d).size==size then return end;press("bigger") end
  error("size "..size)
 end
 local function center(k)
  local pos=assert(S.pos[k],k)
  local sign=(pos-S.mount):dot(q*vec3(1,0,0))>0 and 1 or -1
  aim(point(.71*sign,.13,.59),pos+vec3(0,0,.009))
 end
 local function check(ok,k)
  stage(k)
  if not ok then shot("problem");error(k.." / "..tostring(S.notice).." / "..tostring(S.hand).." / "..tostring(S.grip10)) end
 end
 local saved={}
 local function lay(id,y)
  local p=at(-2.05,y,0)
  aim(p+q*vec3(.17,-.39,1.40),p);use()
  for key,o in pairs(d.bay1000.items) do if o.source==id then saved[id]=key end end
  check(saved[id] and not S.hand and not S.grip10,"lay "..id)
 end
 local function get(id)
  local o=d.bay1000.items[saved[id]]
  local p=at(o.x,o.y,o.z+o.h*.5)
  aim(p+q*vec3(.17,-.39,1.26),p);use()
  check(S.grip10==saved[id],"take "..id)
 end
 local function links(on)
  for _,k in ipairs({"fuel","throttle","vacuum"}) do
   tool(k=="fuel" and "5/8" or nil)
   aim(point(.6,k=="fuel" and .24 or -.20,.44),S.pos[k]+vec3(0,0,.010))
   if not on then shot(k) elseif k=="fuel" then shot("reconnect") end
   use();check(d.links[k]==on,"link "..k)
  end
 end
 local function turns(k,n,sign)
  local levels=k=="bolt" and d.bolts or d.rail
  tool(k=="bolt" and "1/2" or "9/16")
  for i=1,n do
   for j=1,8 do
    if levels[i]==(sign==1 and 3 or 0) then break end
    center(k..i);press("cycle",sign)
   end
   check(levels[i]==(sign==1 and 3 or 0),k..i.." level "..levels[i])
   if i==n-1 then shot(k.."last"..(sign<0 and "Off" or "On")) end
  end
 end
 local function wing(dir)
  for i=1,3 do center("nut");press("cycle",dir) end
  check(d.wing==(dir==1 and 3 or 0),"wing")
 end
 local function swap()
  if not W.raisedHood180(v) then
   local f=v:getDirectionVector():normalized()
   local nose=v:getPosition()+f*2.32+v:getDirectionVectorUp()*.82
   aim(nose+f*.88+vec3(0,0,.48),nose)
   assert(W.releaseHood901(v),"grille");wait(4)
  end
  r.raised=W.raisedHood180(v);assert(r.raised,"hood still down")
  tool();wing(-1);center("nut");use();check(S.hand=="lid","lid")
  lay("lid",1.70)
  for i,k in ipairs({"filter","base"}) do
   aim(point(-.7,.24,.65),S.pos[k]+vec3(0,0,.012));use()
   check(S.hand==k,"lift "..k);lay(k,1.70-i*.51)
  end
  aim(point(.65,.24,.42),point(0,0,.04));shot("stock2V")
  tool("9/16")
  for i,view in ipairs({{-.38,-.04,.34},{-.31,-.16,.39},{-.50,.12,.33},{-.40,-.20,.27}}) do
   aim(point(unpack(view)),S.adjust180.clamp)
   shot("holdDown"..i)
  end
  tool()
  local ran,problem=pcall(function()
   assert(W.run806(806),"start")
   wait(6)
   assert(S.test806 and not S.test806.start,"failed to start")
   for i=1,14 do if T.current(d).tool=="flat" and not S.bare10 then break end;press("nextTool") end
   for _,id in ipairs({"mixL","mixR","idle"}) do
    aim(point(id=="mixL" and -.32 or .32,.112,.18),S.adjust180[id])
    shot(id.."Near")
   end
   local original=(d.tune and d.tune.idle) or 0
   aim(point(.57,.12,.32),assert(S.adjust180.idle))
   shot("running")
   for i=1,4 do press("cycle",1) end
   wait(2);shot("runningUp")
   assert(d.tune.idle==original+100,"rpm did not change")
   for i=1,4 do press("cycle",-1) end
   assert(d.tune.idle==original,"idle did not reset")
   r.running=true
  end)
  if not ran then r.runError=tostring(problem) end
  W.stop806();wait(3);tool()
  links(false);turns("bolt",4,-1);tool()
  for _,x in ipairs({-.6,.65,-.4}) do
   aim(point(x,.24,.47),point(0,0,.066))
   if x==-.6 then shot("lift2V") end
   use();if S.hand or S.grip10 or d.loc.carb~=0 then break end
  end
  check(S.hand=="carb","carb");lay("carb",.12)
  turns("rail",8,-1);tool()
  aim(point(-.7,.24,.65),point(0,0,-.04));use();check(S.hand=="iron","iron");lay("iron",-.42)
  for _,id in ipairs({"dual","quad"}) do
   local p=S.pos[id]
   aim(p+q*vec3(-.74,.04,.61),p+vec3(0,0,.025));use()
   check(S.hand==id or S.grip10,"take "..id)
   aim(point(.74,.17,.49),S.mount);use()
   check(d.loc[id]==0,"seat "..id)
   turns(id=="dual" and "rail" or "bolt",id=="dual" and 8 or 4,1);tool()
  end
  links(true);tool()
  for i=1,14 do if T.current(d).tool=="flat" and not S.bare10 then break end;press("nextTool") end
  for _,id in ipairs({"mixL","mixR","idle"}) do
   aim(point(id=="mixL" and -.33 or .33,.119,.182),S.adjust180[id])
   shot(id.."Quad")
  end
  tool()
  aim(point(.65,.24,.42),point(0,0,.04));shot("shop4V")
  for _,id in ipairs({"base","filter","lid"}) do
   get(id);aim(point(-.7,.24,.65),point(0,0,.112));use();check(d.loc[id]==0,id)
  end
  wing(1);assert(W.save800())
  local t=jsonReadFile(shadetree_scenarios.paths())
  assert(A.valid(t) and A.installed(t)=="quad" and A.fault(t)==0)
  r.swap=true
 end

 r.loaded={meter=d.meters806,cash=d.business.cash,goals=d.business.friday220}
 assert(d.business.friday220.road and d.business.cash==1230 and d.meters806>=250,"missing road test")
 commands.setGameCamera();wait(.6)
 assert(W.computer("open"));wait(.8)
 be:queueJS([[document.getElementById("shadetree-workshop").shadowRoot.querySelector('#sd5 [data-view210="friday"]').click()]])
 wait(.75);shot("reload");W.computer("close");wait(.8)
 assert(W.close800());wait(.8)
 v=m.project901();be:enterVehicle(0,v);wait(2)
 local function send(cmd) v:queueLuaCommand(cmd) end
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
  local strip=shadetree_strip
  local function pass(name)
   local _,d=W.state800()
   if not strip.enabled() then assert(strip.toggle()) end
   local lane,dx,dy,ang=strip.axle(v)
   local f,right=lane.f,lane.right
   local index=#r.passes+1
   local current={name=name}
   r.passes[index]=current
   -- Hold Drive with the brake, then creep up to the beams using the front axle.
   send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(2);input.event('parkingbrake',0,1);input.event('brake',1,1)")
   wait(.65)
   local p
   for i=1,2100 do
    p=strip.status()
    if not p or p.state=="foul" or p.light==4 then break end
    local _,x,y,a,s=strip.axle(v,lane)
    if i%40==1 then r.pose={x,y,a,s};report("stage") end
    if y>.25 or math.abs(x)>3.6 then break end
    local goal=math.min(2.4,math.max(.17,-y*.88))
    local steer=math.max(-.32,math.min(.32,-.09*x-.024*a))
    if y>-.115 then drive(0,1,0)
    else drive(math.max(0,math.min(.42,.28*(goal-s))),math.max(0,math.min(.8,.54*(s-goal))),steer) end
    wait(.016)
   end
   current.stage=deepcopy(p)
   if not p or p.light~=4 then park();shot(name.."Stage");return end
   send("controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1)")
   for i=1,5000 do
    p=strip.status()
    local _,x,y,a,s=strip.axle(v,lane)
    if not p or p.state=="foul" or p.state=="results" or y>405 or math.abs(x)>3.8 then break end
    local steering=math.max(-.075,math.min(.075,-.008*x-.026*v:getVelocity():dot(right)-.004*a))
    drive(1,0,steering)
    if y>20 and not current.launch then current.launch=true;require("screenshot").createScreenshotTracked({filename="screenshots/"..name.."Launch",writeJPG=true,superSampling=1}) end
    if i%60==0 then report("pass") end
    wait(0)
   end
   current.result=deepcopy(strip.status())
   send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0)")
   for i=1,680 do
    local _,x,y,a,s=strip.axle(v,lane)
    drive(0,.62,math.max(-.11,math.min(.11,-.015*x-.024*v:getVelocity():dot(right)-.008*a)))
    if s<.5 then break end
    wait(.02)
   end
   park();wait(1.2);shot(name.."Slip")
   current.review=shadetree_friday220.review(d)
   current.goals=shadetree_friday220.card(d)
   current.cash=d.business.cash
   current.driver=R.status()
   strip.cancel()
  end
  local function attend(job)
   if job.cancel then strip.cancel() end
   if job.lane then
    local _,d=W.state800()
    assert(R.buy(d,job.lane))
    assert(W.save800())
   end
   if job.pass then pass(job.pass) end
   if job.shop then
    if strip.enabled() then strip.cancel() end
    commands.setGameCamera()
    send("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
    wait(1)
    if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode() end
    wait(3)
    S=W.input800()
    if S then
     d=S.data;c,q=S.centre,S.rot
     if job.swap then
      commands.setFreeCamera();wait(.85)
      local ok,err=pcall(swap)
      if not ok then r.swapError=tostring(err) end
      commands.setGameCamera()
     end
     if W.computer("open") then
      wait(1.2);shot(job.shop.."Hub")
      be:queueJS([[document.getElementById("shadetree-workshop").shadowRoot.querySelector('#sd5 [data-view210="friday"]').click()]])
      wait(1);shot(job.shop.."Log")
      W.computer("close")
     end
    else r.noShop=true end
   end
   if job.leave then
    commands.setGameCamera()
    assert(W.close800());wait(.55)
    v=m.project901();be:enterVehicle(0,v);wait(1.6)
   end
  end

  for seq=1,170 do
   r.seq=seq;report("await");local job
   for i=1,560 do
    if FS:fileExists("route"..seq..".json") then job=jsonReadFile("route"..seq..".json");if job then break end end
    wait(.45)
   end
   if not job or job.done then break end
   r.stuck=nil;attend(job)
   if job.start then
    be:enterVehicle(0,v);wait(.4)
    send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);electrics.setIgnitionLevel(3)");wait(1.8);send("electrics.setIgnitionLevel(2)");wait(.6)
   end
   if job.path then route(job.path);wait(.75) end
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
   if job.off then send("electrics.setIgnitionLevel(0)");wait(.8) end
   if job.save then r.committed=W.save800() end
   if job.photo then wait(.5);shot(job.photo) end
  end
  park();r.travel=(v:getPosition()-start):length()
  local saved=jsonReadFile(shadetree_scenarios.paths())
  r.savedGoals=saved.business.friday220
  r.done=true;stage("done");return
 end

end
local co=coroutine.create(main)
local delay=0
function M.onUpdate(real,sim)
 if r.done or r.error then return end
 r.sim=(r.sim or 0)+(sim or 0);delay=delay-real
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);stage("error");return end
 delay=msg or .01
end
return M
