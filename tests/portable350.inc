-- Test extension only, loaded from a disposable lab profile.
local M={}
local r={shots={},picks={},mismatch=0,frames=0,speed=0}
local function stage(k) r.stage=k;jsonWriteFile('bay_controls.json',r,true) end
local function wait(t) coroutine.yield(t) end
local function aim(point,offset)
 local p=point+offset
 local q=quatFromDir((-offset):normalized(),vec3(0,0,1))
 core_camera.setPosRot(0,p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
local function shot(k)
 stage(k); wait(.5)
 require('screenshot').createScreenshotTracked({filename='screenshots/'..k,writeJPG=true,superSampling=1})
 for i=1,100 do wait(.2);if FS:fileExists('screenshots/'..k..'.jpg') then break end end
 table.insert(r.shots,k)
 wait(.42)
end
local moving
local function main()
 assert(FS:fileExists("settings/visual340Lab.json") and FS:fileExists("scripts/stg_track/modScript.lua"))
 stage("boot");wait(22)
 settings.setValue("fpsLimitBackground",30)
 local m,W=assert(shadetree_mode800),assert(shadetree_workshop)
 if m.status()=="off" then assert(m.menu()) end
 stage("load");m.action("load",{id="10"})
 for i=1,240 do if m.active() then break end;stage(m.status());wait(1) end
 assert(m.active(),"no career");m.action("resume");wait(3)
 local v=assert(m.project901())
 if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode();wait(3) end
 local S=assert(W.input800(),"no workshop")
 local d,q=S.data,S.rot
 assert(not S.inspect105)
 commands.setFreeCamera();wait(.5)
 local G=assert(shadetree_garage290)
 local B=assert(shadetree_bay1000)
 -- Only the disposable career copy simulates starting with basic instruments.
 local b=d.business
 r.legacy=G.owns350(d,"leak")
 b.tools350={basic=true};b.spots350=nil;b.cash=math.max(b.cash,200)
 assert(W.computer("open"));W.computer("equipment290",99);W.computer("close");wait(.6)
 local function at(x,y,z) return S.centre+q*vec3(x,y,z) end
 local function look(p,x,y,z) aim(p,q*vec3(x,y,z));wait(.42) end
 local function use(k)
  local route,key=W.focus240()
  table.insert(r.picks,{want=k,route=route,key=key})
  stage(k)
  W.action(0);wait(.55)
 end
 assert(S.diagnosisTargets.meter and not S.diagnosisTargets.leak)
 look(at(-4.78,3.75,.91),.80,.07,.55)
 shot("starterTray350")
 local before=b.cash
 assert(W.computer("open"));W.computer("equipment290",8)
 r.receipt=S.computer.message
 W.computer("close");wait(.6)
 assert(b.cash==before-85 and S.diagnosisTargets.oilGauge,r.receipt)
 look(S.diagnosisTargets.meter,.60,.05,.64)
 use("meter")
 assert(S.diagnosis and S.diagnosis.tool=="meter","meter aim")
 W.sandbox1000("scroll",1)
 look(at(-4.43,3.15,.84),.52,.03,.71)
 use("place meter")
 assert(not S.diagnosis and b.spots350.meter,"meter placement")
 look(S.diagnosisTargets.meter,.61,.09,.72)
 use("meter again")
 assert(S.diagnosis and S.diagnosis.tool=="meter","pickup moved meter")
 local post=S.diagnosisTargets.posts
 if post then
  look(post,.45,.05,.60);use("battery reading")
  r.reading=S.testLog and S.testLog[1]
 end
 look(at(-4.43,3.15,.84),.52,.03,.71)
 use("replace meter")
 assert(not S.diagnosis)
 for i,k in ipairs({"oil","coolant"}) do
  local id=k.."Jug"
  look(S.maintenanceTargets[id],.93,.04,.68);use("take "..k)
  assert(S.fluids1000.held==k,"take "..k)
  W.sandbox1000("scroll",1)
  local p=i==1 and at(-4.48,2.91,.84) or at(-3.43,3.09,0)
  look(p,.59,.03,.88);use("set down "..k)
  assert(not S.fluids1000.held and b.spots350[id],"place "..k)
  look(S.maintenanceTargets[id],.62,.06,.56);use("pick up "..k)
  assert(S.fluids1000.held==k,"pickup "..k)
  look(at(-4.34,i==1 and 2.91 or 3.39,.84),.59,.03,.88);use("bench "..k)
  assert(not S.fluids1000.held,"bench "..k)
 end
 r.spots=b.spots350
 look(at(-4.52,3.22,.96),.87,-.46,.54)
 shot("portable350")
 assert(G.valid(d),"invalid equipment data")
 r.done=true;stage("done")
end
local co=coroutine.create(main)
local delay=0
function M.onUpdate(dt)
 if r.done or r.error then return end
 delay=delay-dt
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);stage("error");return end
 delay=msg or .01
end
return M


