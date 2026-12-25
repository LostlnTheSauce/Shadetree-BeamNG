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

 local U,T,R=shadetree_undercar,shadetree_tools1000,shadetree_running600
 local c=U.ensure(d)
 if not c.postLift then
  assert(W.computer("open"))
  W.computer("equipment290",3)
  W.computer("close");wait(.65)
 end
 assert(c.postLift,"lift unavailable")
 local function look(point,off)
  aim(assert(point),Q*off);wait(.36)
 end
 look(S.centre+Q*vec3(1.52,-.156,1.20),vec3(.35,-.51,.20))
 stage("lift")
 assert(W.action(0),"lift")
 for i=1,70 do if S.under and S.under.lift=="post" and not S.lifting then break end;wait(.2) end
 assert(S.under and R.raised092(S,1) and not S.lifting,"lift not raised")
 local edge=vec3(-.52,.06,.12)
 local function check(label)
  take("dial092")
  test("play092_1",edge)
  assert(S.diagnosis.axle092==1)
  turn(1)
  local mm=S.diagnosis.end092
  record(label,mm)
  look(S.diagnosisTargets.play092_1+Q*vec3(-.03,0,.025),vec3(-.36,.065,.12))
  shot(label)
  turn(-1)
  assert(S.diagnosis.end092==0)
  assert(W.returnProbe());wait(.3)
  return mm
 end
 local function shake(label,held,knock)
  stage(label)
  look(S.underTargets.run_rock1,edge)
  local _,key=W.focus240()
  assert(key=="run_rock1","expected wheel shake, found "..tostring(key))
  assert(W.action(held and 1 or 0))
  wait(.12)
  local m=assert(S.test370)
  record(label,m.text)
  assert(m.index==1 and m.kind=="play" and (m.sound=="metal")==knock,m.text)
  if held then assert(m.text:find("Brake held")) end
  if label=="wrongTorque092" then shot(label) end
 end
 local packets={control=shadetree_chassis.packet(d)}
 local baseline=check("dialBaseline092")
 shake("control",false,false)
 local id="lug1_1"
 if S.underTargets.cap0901 then
  look(S.underTargets.cap0901,edge)
  assert(W.action(0),"hubcap take")
  wait(.3)
  assert(S.grip10,"hubcap missing")
  look(S.centre+Q*vec3(-1.84,1.32,0),vec3(-.31,0,.85))
  assert(W.action(0),"hubcap set down");wait(.35)
  assert(not S.grip10)
 end
 local function wrench(size,delta,count)
  S.bare10=nil
  assert(T.select(d,"combo",size))
  look(S.underTargets[id],edge)
  local route,key=W.focus240()
  assert(key==id,"wanted lug got "..tostring(key))
  for j=1,count do W.action(delta);wait(.2) end
 end
 stage("back off")
 wrench("3/4",-1,2)
 assert(c.lugs[1]==4 and R.seated092(c,1),"short of tight")
 assert(not U.fault(d),"incorrectly blocked")
 shake("loose",false,true)
 local loose=check("dialLoose092")
 assert(loose-baseline>.2)
 stage("wrong size")
 wrench("11/16",1,1)
 assert(c.lugs[1]==4 and R.play092(d,1)==loose)
 shake("wrongTorque092",true,true)
 packets.loose=shadetree_chassis.packet(d)
 wrench("3/4",1,2)
 assert(c.lugs[1]==5)
 shake("tight",true,false)
 local fixed=check("dialFixed092")
 assert(math.abs(fixed-baseline)<.001 and R.valid(d) and U.valid(d))
 packets.fixed=shadetree_chassis.packet(d)
 -- Compare the three actual chassis packets produced above. Replaying
 -- them in the same vehicle at the strip avoids a tow and a wheel swap
 -- between runs. The motion, sound cues and wear are live vehicle Lua.
 stage("lower")
 -- S.centre follows the raised car. The lift switch stays on the floor.
 look(assert(S.underTargets.post),vec3(.35,-.51,.20))
 local _,button=W.focus240()
 assert(button=="post","lower focus "..tostring(button))
 assert(W.action(0),"lower")
 for i=1,70 do if not S.lifting and not S.liftBase then break end;wait(.2) end
 wait(.7)
 commands.setGameCamera();wait(.4)
 local v=assert(mode.project901())
 if be:getPlayerVehicleID(0)~=v:getID() then be:enterVehicle(0,v);wait(1.8) end
 -- Player entry normally closes the session. Allow for a chassis respawn.
 if W.input800() then assert(W.close800()) end
 wait(2)
 v=assert(mode.project901())
 local s,car,active=W.state800()
 assert(not s and car and active==v:getID(),"workshop bound")
 local function cmd(c) v:queueLuaCommand(c) end
 local park="controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('parkingbrake',1,1);input.event('throttle',0,1);input.event('brake',1,1);input.event('clutch',0,1);input.event('steering',0,1);"
 local go="controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1);input.event('brake',0,1);"
 local pts={}
 for _,l in ipairs(assert(jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json")).lanes) do
  if l.shortName=="Right" then
   for _,w in ipairs(l.waypoints) do local a=w.transform.position;pts[w.type]=vec3(a.x,a.y,a.z) end
  end
 end
 stage("grid")
 local f=(pts.endLine-pts.stage):normalized()
 local up=vec3(0,0,1)
 local q=quatFromDir(f,up)
 local function place()
  cmd(park.."electrics.setIgnitionLevel(0)")
  spawn.safeTeleport(v,pts.stage+f*40+up*.2,q,true,nil,false,false,false)
  wait(1.5)
 end
 place()
 if f:dot(v:getDirectionVector())<0 then q=quat(0,0,1,0)*q;place() end
 assert(f:dot(v:getDirectionVector())>.98,"off course")
 cmd(park.."electrics.setIgnitionLevel(3)");wait(1.75);cmd("electrics.setIgnitionLevel(2)");wait(1)
 local function run(name,packet)
  stage("road "..name)
  cmd("assert(stgChassis).set("..packet..")")
  wait(.9)
  local origin=v:getPosition()
  local last=assert(W.liveChassis and W.liveChassis.running,"no chassis data")
  local start=last.bearing[1]
  local a={name=name,peak=0,metres=0,pulse=false}
  r.road[#r.road+1]=a
  cmd(go.."input.event('throttle',.33,1)")
  for i=1,260 do
   local speed=v:getVelocity():length()
   a.peak=math.max(a.peak,speed)
   a.metres=(v:getPosition()-origin):dot(f)
   if W.liveChassis.cue=="wheelPulse" then a.pulse=true end
   if a.metres>31 then break end
   wait(.039)
  end
  cmd(park)
  wait(2.1)
  if W.liveChassis.cue=="wheelPulse" then a.pulse=true end
  a.wear=W.liveChassis.running.bearing[1]-start
  a.total=W.liveChassis.running.bearing[1]
  stage("stopped "..name)
  assert(a.metres>=30 and a.peak>4 and v:getVelocity():length()<.5,"drive failed")
  return a
 end
 local function scan(name)
  local hit
  shadetree_crash410.request420(v,function(blocks) hit=blocks end)
  for n=1,45 do if hit then break end;wait(.1) end
  assert(hit,"damage data")
  record(name,next(hit) or "no damage captured")
  for _,k in ipairs({"bumper_F","bumper_R","fender_L","fender_R","glass_F","glass_R","grille"}) do
   assert(not hit[k],"unexpected panel damage after straight run on "..k)
  end
 end
 r.road={}
 scan("before road")
 local control=run("control",packets.control)
 local fault=run("part tight",packets.loose)
 local repair=run("tightened",packets.fixed)
 assert(not control.pulse and fault.pulse and not repair.pulse,"loaded knock")
 assert(fault.wear>5*math.max(control.wear,repair.wear) and repair.total>=fault.total,"residual wear")
 scan("after braking")
 commands.setFreeCamera();wait(.4)
 aim(v:getPosition()+up*.5,vec3(-f.y,f.x,0)*3.8+f*3+up*.77)
 shot("road092")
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
