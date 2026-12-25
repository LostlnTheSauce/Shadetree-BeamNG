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
 local B,T=shadetree_service600,shadetree_tools1000
 d.business.cash=3000
 B.rows(d,1)
 local c=d.business.service600
 assert(not c.job)
 c.offers[1].tpl=20 -- paired growl, worn FL wheel bearing
 local accepted,why=B.buy(d,2,1)
 assert(accepted,why)
 S.bayScan=0
 stage("settle customer")
 for i=1,75 do
  if S.job and S.job.axle370 and S.bayCar and S.coachTargets and S.coachTargets.playFL then wait(1);break end
  wait(.2)
 end
 assert(S.bayCar and S.job and S.job.axle370,"no Bay 2")
 assert(not S.support370 and not S.objects.bay370stand1,"Unexpected automatic lift")
 local car=scenetree.findObjectById(S.bayCar)
 local R=quatFromDir(car:getDirectionVector(),vec3(0,0,1))
 local function act(k,n)
  local side=k:sub(-1)=="R" and 1 or -1
  aim(assert(S.coachTargets[k],k),R*vec3(side*.93,-.19,.38))
  wait(.29)
  local route,key=W.focus240()
  table.insert(r.picks,{want=k,key=key,route=route,delta=n or 0})
  stage(k)
  assert(key==k,"Expected "..k.." got "..tostring(route).."/"..tostring(key))
  W.action(n or 0)
  wait(.30)
  r.picks[#r.picks].notice=tostring(S.notice)
 end
 aim(S.coachTargets.rollFL,R*vec3(-2.63,1.72,.93));shot("stands370")
 act("playFL")
 assert(c.job.state.playFL and S.test370,"no reading")
 r.play=S.job.report.playFL.text
 shot("play370")
 act("playFL",-1)
 assert(not c.job.task and not c.job.miss,"no comparison")
 act("playFR")
 act("rollFL")
 assert(c.job.state.playFR and c.job.state.rollFL)
 r.other=S.job.report.playFR.text
 act("playFL",-1)
 assert(c.job.task=="playFL" and c.job.phase==1,"job "..tostring(S.notice))
 assert(T.select(d,"combo","1/2"))
 act("rollFL",-1)
 assert(c.job.phase==1,"wrong spanner")
 for i=1,7 do
  local op=S.job.op
  if op[4] then assert(T.select(d,op[5] and "torque" or "combo",op[4],op[5])) end
  act(op[1],op[2])
  assert(c.job.phase==i+1 or i==7 and not c.job.task,"phase "..i.." "..tostring(S.notice))
  if i==1 then aim(S.coachTargets.playFL,R*vec3(-.94,-.15,.33));shot("hub370") end
 end
 assert(not S.job.ready and not B.buy(d,2,1),"early handback")
 act("playFL")
 assert(S.job.ready,"proof")
 r.repaired=S.job.report.playFL.text
 assert(r.repaired~=r.play)
 assert(B.buy(d,2,1))
 S.bayScan=0;wait(.9)
 assert(not S.bayCar and not S.support370 and not c.job and B.valid(d),"cleanup")

 -- Player rig, same control path without buying or opening a brake line.
 local function at(x,y,z) return S.centre+q*vec3(x,y,z or 0) end
 local function action(name,p,offset,delta)
  stage(name); aim(assert(p,name),q*offset); wait(.29)
  local route,key=W.focus240()
  table.insert(r.picks,{route=route,key=key,want=name})
  local result=W.action(delta or 0)
  wait(.31)
  assert(result,name.." rejected "..tostring(route).."/"..tostring(key).." "..tostring(S.notice).." "..tostring(S.under and S.under.message))
 end
 local function part(k,delta,side)
  action(k,S.underTargets[k],vec3((side or -1)*.34,-.27,.78),delta)
 end
 assert(S.rigAim350,"missing floor rig")
 action("handle",S.rigAim350[1][2],vec3(-.74,.2,.63))
 local u=assert(S.under,"chassis")
 local j=assert(u.rig350,"jack state")
 local function frame(x,y,z) return at(x+j.x,y+j.y,z) end
 local function align()
  action("align",frame(-.81,-.445,.15),vec3(-1.23,0,1.07))
  assert(j.side==-1,"jack alignment")
 end
 assert(u.hand=="jack","grab")
 align()
 for n=1,4 do part("jack",1) end
 assert(S.raise>.355 and not u.stands,"high")
 local function stand(i)
  local s=i%2==1 and -1 or 1
  part("stand"..i,0,s)
  assert(u.hand=="stand"..i,"picked wrong stand "..i)
  action("place"..i,frame(s*.83,i<=2 and .93 or -.98,.33),vec3(s*1.15,0,.93))
  assert(j.seats["stand"..i]==i,"seat "..i)
 end
 for i=1,4 do stand(i) end
 part("jack",-1);wait(.35)
 assert(u.stands and S.raise>.29 and S.raise<.31,"stands")
 part("jack",0)
 action("park",at(-2.28,-2.75),vec3(0,1.83,1.29))
 assert(not j.side and not u.hand,"parked")
 local pos=v:getPosition()
 r.drift=(v:getPosition()-pos):length()
 assert(r.drift<.025,"car drifted")
 local edge=vec3(-.88,-.025,.28)
 local function measure(label)
  local id="run_"..label.."1"
  action(id,assert(S.underTargets[id],id),edge,0)
  assert(S.test370 and not S.test370.customer and S.test370.index==1,id)
  r[label]=S.test370.text
 end
 aim(assert(S.underTargets.run_spin1),q*edge);wait(.35)
 local p0=assert(S.underTargets.valve1,"valve")
 measure("spin")
 local p1=assert(S.underTargets.valve1,"moving valve")
 wait(.17)
 local p2=S.underTargets.valve1
 r.valveTravel=(p2-p1):length()
 assert(r.valveTravel>.012,"valve frozen")
 shot("spin370")
 wait(2.4)
 local p3=S.underTargets.valve1
 wait(.18)
 assert((p3-S.underTargets.valve1):length()<.008 and (p3-p0):length()>.012,"spin did not settle")
 measure("rock")
 measure("bounce")
 assert((v:getPosition()-pos):length()<.025,"drift")
 part("jack")
 align()
 part("jack",1);wait(.30)
 assert(not u.stands and S.raise>.35,"jack taking weight")
 local a={{-3.22,-1.34},{-2.89,-1.34},{-3.22,-1.70},{-2.89,-1.70}}
 for i,p in ipairs(a) do
  part("stand"..i,0,i%2==1 and -1 or 1)
  action("set down"..i,at(p[1],p[2]),vec3(-.45,0,1.05))
 end
 for i=1,4 do part("jack",-1) end
 wait(2)
 assert(S.under and not S.liftBase and S.raise==0 and j.side,"jack moved itself")
 part("jack",0)
 action("put away",at(-2.28,-2.75),vec3(0,1.83,1.29))
 wait(.5)
 assert(not S.under and not S.liftBase and S.raise==0,"still lifted")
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


