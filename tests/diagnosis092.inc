-- Disposable test profile only. This file is never packaged with the mod.
local M={}
local r={shots={},checks={},frames=0}
local function stage(k) r.stage=k;jsonWriteFile("bay_controls.json",r,true) end
local function wait(t) coroutine.yield(t) end
local function aim(point,offset)
 local p=point+offset
 local q=quatFromDir((-offset):normalized(),vec3(0,0,1))
 core_camera.setPosRot(0,p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
local function shot(k)
 stage(k);wait(.45)
 local target="screenshots/"..k
 require("screenshot").createScreenshotTracked({filename=target,writeJPG=true,superSampling=1})
 for i=1,60 do
  wait(.15)
  if FS:fileExists(target..".jpg") then
   table.insert(r.shots,k)
   wait(.18)
   return
  end
 end
 error("No screenshot "..k)
end
local function main()
 assert(FS:fileExists("settings/wearView513Lab.json") and FS:fileExists("scripts/stg_track/modScript.lua"))
 stage("boot");wait(14)
 settings.setValue("fpsLimitBackground",25)
 local mode,W=assert(shadetree_mode800),assert(shadetree_workshop)
 if mode.status()=="off" then assert(mode.menu()) end
 local incident=FS:fileExists("settings/incident060.json")
 stage("load");mode.action("load",{id=incident and "13" or "10"})
 for i=1,240 do if mode.active() then break end;stage(mode.status());wait(1) end
 assert(mode.active(),"no test career")
 mode.action("resume");wait(3)
 if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode();wait(3) end
 local S,d=W.state800()
 assert(not incident)
 assert(S and not S.inspect105 and not S.primary1000,"expected car and inspection off")


 local D,G,Q=shadetree_diagnosis,shadetree_garage290,S.rot
 local function record(name,value)
  r.checks[#r.checks+1]={name=name,result=tostring(value)}
 end
 commands.setFreeCamera();wait(.45)
 local b=d.business
 b.cash=2500;b.tools350={basic=true};b.spots350=nil
 assert(W.computer("open"))
 for _,id in ipairs({8,9,11,13,16,17}) do W.computer("equipment290",id) end
 W.computer("close");wait(.6)
 assert(G.owns350(d,"dial092") and G.owns350(d,"remote092") and G.valid(d),"purchase")
 local function target(k,offset)
  stage("aim "..k)
  local p=assert(S.diagnosisTargets[k],"missing "..k)
  aim(p,Q*(offset or vec3(.60,.05,.64)))
  wait(.35)
  local hit=D.target(S,core_camera.getPosition(),core_camera.getForward())
  record(k,hit)
  assert(hit==k,k.." intercepted by "..tostring(hit))
 end
 local function test(k,offset)
  target(k,offset)
  local route,id=W.focus240()
  stage("use "..k)
  local ok=W.action(0)
  assert(ok,k.." rejected "..tostring(route).."/"..tostring(id).." "..tostring(S.diagnosis and S.diagnosis.message))
  wait(.28)
  record("reading",S.diagnosis and S.diagnosis.message)
 end
 local function take(k)
  if S.diagnosis then assert(W.returnProbe());wait(.24) end
  test(k)
  assert(S.diagnosis and S.diagnosis.tool==k,"tool pickup "..k)
 end
 local function turn(delta)
  assert(W.sandbox1000("scroll",delta))
  wait(.18)
 end
 aim(S.diagnosisTargets.compression,Q*vec3(.58,.06,.66));shot("tray092")
 take("meter")
 test("earth");test("posts")
 assert(S.diagnosis.black092=="earth" and S.diagnosis.red092=="posts")
 assert(S.testLog[1]:find("V DC") and not S.testLog[1]:find("0.00 V"),S.testLog[1])
 shot("meter092")
 turn(-1);test("posts");assert(S.testLog[1]:find("0.00 V"),S.testLog[1])
 turn(1);test("earth");assert(S.testLog[1]:find(" /   %-"),S.testLog[1])
 take("remote092")
 test("supply092")
 test("trigger092",vec3(.51,.02,.33))
 local a=d.bottom.angle
 aim(S.mount,Q*vec3(.85,.03,.64));wait(.35)
 turn(1);turn(1)
 assert(d.bottom.angle~=a,S.diagnosis.message or "starter stalled")
 shot("remote092")
 take("dial092")
 target("play092_1",vec3(-.55,.05,.16))
 assert(not W.action(0) and not S.diagnosis.axle092,"dial read loaded tire")
 take("coolGauge")
 local v=W.lastVitals()
 record("initial temperature",v and v.coolantTemp)
 if v and v.coolantTemp and v.coolantTemp>115 then
  target("pressureCap")
  assert(not W.action(0) and not S.diagnosis.psi550,"hot system accepted")
  record("hot rejection",S.diagnosis.message)
  -- Cold soak in this isolated profile only. Use the real vehicle packet
  -- for the next check, never a forged workshop gauge value.
  local car=assert(scenetree.findObjectById(S.id))
  car:queueLuaCommand("local e=powertrain.getDevice('mainEngine');e.thermals.coolantTemperature=23;e.thermals.oilTemperature=23;e.thermals.engineBlockTemperature=23;e.thermals.cylinderWallTemperature=23")
  wait(.45)
 end
 record("cold temperature",W.lastVitals() and W.lastVitals().coolantTemp)
 for i=1,3 do test("pressureCap") end
 assert(S.diagnosis.psi550 and S.diagnosis.psi550>10,"cold test")
 shot("pressure092")
 take("vacuum")
 assert(W.run806(806),"no start")
 wait(5)
 assert(S.test806,"stalled")
 test("plenum",vec3(.48,.08,.69))
 assert((S.diagnosis.inHg092 or 0)>5,"no vacuum")
 shot("vacuum092")
 take("oilGauge");test("oilTap",vec3(.39,-.02,.57))
 assert(S.diagnosis.contact=="oilTap","oil pressure")
 shot("oil092")
 take("scope");test("lid2",vec3(-.44,.05,.57))
 assert(S.testLog[1] and not S.testLog[1]:find("Start the engine"),"scope")
 shot("scope092")
 W.stop806()
 assert(W.returnProbe() and G.valid(d))
 r.done=true;stage("done")
end
local co=coroutine.create(main)
local delay=0
function M.onUpdate(dt)
 r.frames=r.frames+1
 if r.done or r.error then return end
 delay=delay-dt
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);r.failedStage=r.stage;stage("error");return end
 delay=msg or .01
end
return M
