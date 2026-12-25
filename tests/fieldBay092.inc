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

 local B=shadetree_service600
 B.rows(d,1)
 local c=d.business.service600
 c.offers[1]={n=c.offers[1].n,t=os.time(),cust=1,tpl=11}
 assert(B.buy(d,2,1))
 S.bayScan=0;wait(4)
 if S.towIn093 then
  stage("unload carrier")
  local a=assert(scenetree.findObjectById(S.bayCar))
  aim(assert(S.coachTargets.bayStart),quatFromDir(a:getDirectionVector(),a:getDirectionVectorUp())*vec3(-.74,.18,.31))
  wait(.5)
  assert(W.action(0),"unload")
  wait(2)
  assert(not S.towIn093,"carrier remained")
 end
 local car=assert(scenetree.findObjectById(S.bayCar))
 local q=quatFromDir(car:getDirectionVector(),car:getDirectionVectorUp())
 assert(S.job and S.job.engine090 and S.job.engine090.worn090.bayGround)
 take("meter")
 Q=q
 test("bayMinus")
 test("bayEarth",vec3(.57,.12,.58))
 assert(S.testLog[1]:find("0.00 V"),S.testLog[1])
 shot("restGround092")
 test("bayStart",vec3(-.74,.18,.31))
 assert(S.diagnosis.black092=="bayMinus" and S.diagnosis.red092=="bayEarth")
 assert(S.bayRPM091 and S.bayRPM091>0 and S.bayRPM091<450,"no load")
 assert(require("stgDiagnosis092").meter(S)=="2.10 V DC","wrong ground drop")
 assert(c.job.state.ground and c.job.state.ground.read093,"missing ground result")
 shot("startGround092")
 wait(2)
 test("bayPlus")
 assert(S.testLog[1]:find("12.65 V"),S.testLog[1])
 shot("restPosts092")
 test("bayStart",vec3(-.74,.18,.31))
 assert(require("stgDiagnosis092").meter(S)=="10.90 V DC","wrong post sag")
 assert(c.job.state.battery and c.job.state.battery.read093,"missing battery result")
 shot("startPosts092")
 wait(2)
 take("coolGauge")
 for i=1,3 do test("bayFill",vec3(.24,.59,.63)) end
 wait(2)
 assert(S.diagnosis.bayPsi092==12,"false core leak")
 shot("coreHold092")
 assert(c.job.state.radiator and c.job.state.radiator.read093,"missing pressure result")
 assert(W.returnProbe() and B.valid(d) and G.valid(d))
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
