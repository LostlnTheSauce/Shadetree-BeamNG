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
 local G=shadetree_garage290
 local run=shadetree_stand.run062
 d.business.cash=math.max(d.business.cash,500)
 assert(run.owned(d) or G.buy(d,14,function(x) return shadetree_assembly.valid(x) end))
 assert(S and not S.inspect105 and not S.primary1000,"expected car and inspection off")
 stage("Rae")
 local C,B,A,R=shadetree_career500,shadetree_bay1000,shadetree_assembly,shadetree_parts.repair510
 assert(C.rows(d,4)[1].action=="Accept job","expected first customer")
 local ok,msg,swap=C.buy(d,1,4)
 assert(ok and swap=="work290",tostring(msg))
 assert(W.secondary1000(),"stand switch")
 wait(2)
 S,d=W.state800()
 assert(S.primary1000 and d.serial==C.visit290(S.primary1000).serial,"wrong stand engine")
 assert(not S.inspect105 and not S.grip10 and S.loft130,"bad inspection preconditions")
 r.serial=d.serial
 local q=S.rot
 commands.setFreeCamera();wait(.45)
 local function target(k)
  local a=run.spots[k]
  local m=assert(S.base062,"stand missing")
  local x=k=="panel" and .045 or a[1]>0 and .47 or -.47
  aim(m+q*vec3(a[1],a[2],a[3]),q*vec3(x,k=="panel" and .49 or .71,k=="panel" and .31 or .81))
  wait(.3)
  local hit=run.target(S,core_camera.getPosition(),core_camera.getForward())
  assert(hit==k,k.." got "..tostring(hit))
 end
 local function view()
  aim(S.base062+q*vec3(.083,0,-.295),q*vec3(1.39,1.71,1.05))
 end
 view();shot("drive060-stand")
 stage("roll")
 local start=S.transfer.mount
 local caster=start+q*vec3(.34,.44,.122-1.18)
 local offset=q*vec3(.89,.69,1.06)
 aim(caster,offset);wait(.35)
 local roll=shadetree_stand.roll070
 r.handle=roll.handle(S,core_camera.getPosition(),core_camera.getForward())
 for _,k in ipairs({"loft130","rear1000","maintenance","diagnosis","under","coach","bench900","cellOrigin","bare10","test806","live062","fluids1000"}) do
  if S[k] then r["mode"..k]=true end
 end
 assert(W.action(0) and S.roll070,"start rolling")
 aim(caster-q*vec3(.65,0,0),offset);wait(1.2)
 assert(W.action(0) and not S.roll070,"parking")
 wait(.4)
 r.rolled=(S.transfer.mount-start):length()
 assert(r.rolled>.55 and math.abs(r.rolled-.65)<.05,"stand travel")
 assert((S.base062-S.transfer.mount):length()<.05,"base travel")
 view();shot("drive060-parked")
 for _,k in ipairs({"power","water","feed"}) do
  stage(k);target(k);assert(W.action(0))
  wait(.3)
  assert(S==W.state800(),"seat "..k)
  shot("drive060-"..k)
 end
 assert(not run.need(S),"connection missing")
 view();shot("drive060-full")
 target("panel")
 local why=A.testFault(d,true)
 r.firstProblem=why
 r.links=d.links
 stage("fire")
 assert(not why,tostring(why))
 assert(W.action(0),"start")
 assert(S.live062,"no fire "..tostring(S.notice))
 wait(2)
 assert((S.live062.packet.rpm or 0)>450,"no idle")
 r.idle=S.live062.packet.rpm
 local a=S.angle806
 shot("drive060-idle")
 assert(a~=S.angle806,"stopped crank")
 for i=1,5 do assert(W.sandbox1000("scroll",1));wait(.14) end
 wait(.65)
 r.rpm=S.live062.packet.rpm
 assert(r.rpm>1600,"throttle "..r.rpm)
 shot("drive060-rev")
 assert(W.action(0) and not S.live062)
 wait(.7)
 d.service.covers[1]=false
 for i=1,4 do d.service.bolts[i]=0 end
 assert(W.action(0) and S.live062,"run covers off")
 wait(1.3)
 assert(S.live062.open)
 assert(W.sandbox1000("scroll",1) and S.live062.gas==0)
 aim(S.base062+q*vec3(-.195,0,-.055),q*vec3(-.62,.27,.52))
 shot("drive060-watch")
 target("panel")
 assert(W.action(0) and not S.live062)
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
