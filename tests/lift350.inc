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
 local U=shadetree_undercar
 assert(W.computer("open"));W.computer("app",51);W.computer("row",1);wait(.32)
 local ok=W.computer("use")
 r.buy=tostring(S.computer.message)
 W.computer("close");wait(.7)
 local R=shadetree_running600
 local c=d.business.car500
 assert(ok and R.ensure(d).air[1] and R.ensure(d).air[2],r.buy)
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
 aim(at(-2.44,-1.7,.24),q*vec3(2,-2.3,1.55));shot("floorJack350")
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
 aim(frame(-.8,-.5,.32),q*vec3(-2.53,-1.2,.48));shot("lifting350")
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
 aim(frame(-.2,-.15,.41),q*vec3(-3.1,-1.05,.42));shot("onStands350")
 r.drift=(v:getPosition()-pos):length()
 assert(r.drift<.025,"car drifted")
 -- Check the support state survives wheel removal and both front brake bleeds.
 local function logPick(point,offset,k,delta)
  aim(assert(point,k),S.rot*offset);wait(.45)
  local route,key=W.focus240()
  local row={route=route,key=key,want=k}
  table.insert(r.picks,row);stage(k)
  if k~="place" and k~="refit" and k~="pickup" then assert(key==k,"miss "..tostring(k).." got "..tostring(route).."/"..tostring(key)) end
  W.action(delta or 0);wait(.55)
  row.notice=tostring(S.notice)
  stage(k)
 end
 local edge
 local function use(k,offset,delta) logPick(S.underTargets[k],offset or edge,k,delta) end
 S.bare10=nil
 shadetree_tools1000.select(d,"combo","3/4")
 for i=1,2 do
  edge=vec3(i==1 and -.75 or .75,0,.26)
  -- The wide stand photo is outside the interactive wheel swap distance.
  -- Walk the camera back into reach before asking for live lug centers.
  aim(assert(shadetree_chassis.hubs(S)[i]),S.rot*edge)
  wait(.45)
  local tools=shadetree_tools1000
  assert(tools.select(d,"combo","3/4"))
  local function spin(j,n,dir)
   local k="lug"..i.."_"..j
   aim(assert(S.underTargets[k],"missing target "..k),S.rot*edge);wait(.22)
   for z=1,n do
    local route,key=W.focus240()
    assert(key==k,"wanted "..k.." got "..tostring(key))
    W.action(dir);wait(.13)
   end
  end
  for j=1,5 do spin(j,6,-1) end
  assert(c.lugs[i]==0,"lug "..c.lugs[i])
  use("wheel"..i)
  local id=assert(S.grip10,tostring(S.notice))
  shot("inHand"..i)
  local point=S.centre+S.rot*vec3(-1.84,i==1 and .62 or 1.62,0)
  logPick(point,vec3(-.34,0,1.10),"place")
  assert(not S.grip10,tostring(S.notice))
  local item=assert(d.bay1000.items[id])
  aim(S.underTargets["run_bleed"..i],S.rot*edge);shot("bleed"..i)
  use("run_bleed"..i)
  assert(not R.ensure(d).air[i])
  logPick(S.centre+S.rot*vec3(item.x,item.y,item.z+item.h),vec3(-.34,0,1.10),"pickup")
  assert(S.grip10==id)
  logPick(S.underTargets["wheel"..i],edge,"refit")
  assert(c.wheels[i]~=0 and not S.grip10)
  shadetree_tools1000.select(d,"combo","3/4")
  for j=1,5 do spin(j,4,1) end
  assert(not U.use(S,"wheel"..i,0),"seated wheel came off")
  assert(tools.select(d,"torque","3/4",110))
  shot("lugTorque"..i)
  for _,j in ipairs({1,3,5,2,4}) do spin(j,1,1) end
  assert(c.lugs[i]==5)
 end
 assert(not U.fault(d))
 assert(u.stands and (v:getPosition()-pos):length()<.025,"unstable after wheels")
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


