-- Fresh lab profile only. Story 4, first half. A timed pass, a driven impact
-- on the strip, a verified save and the paid flatbed. Damage is never written
-- by this file. Every placement that was not driven is listed in r.fixtures.
local M={}
local r={job="track095",shots={},real=0,clock={},evidence={},fixtures={},impacts={}}
local dt,v=0,nil
local watch,answer,latest
local ask=0
local function stage(k) r.stage=k;r.clock[k]=r.real;jsonWriteFile("bay_controls.json",r,true) end
local function wait(t) coroutine.yield(t) end
local function cmd(c) v:queueLuaCommand(c) end
local function clamp(x,n) return math.max(-n,math.min(n,x)) end
local function fine(msg) if msg then error(msg,0) end end
local function proof(k,kind,note) r.evidence[#r.evidence+1]={k=k,kind=kind,note=note,t=r.real} end
local function fixture(k,note) r.fixtures[#r.fixtures+1]={k=k,note=note};proof(k,"fixture",note) end
local function shot(k)
 r.shots[#r.shots+1]=k
 require("screenshot").createScreenshotTracked({filename="screenshots/"..k,writeJPG=true,superSampling=1})
end
local function photo(k)
 shot(k)
 for i=1,40 do wait(.25);if FS:fileExists("screenshots/"..k..".jpg") then break end end
end
local park="controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('parkingbrake',1,1);input.event('throttle',0,1);input.event('brake',1,1);input.event('clutch',0,1);input.event('steering',0,1);"
local go="controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1);input.event('brake',0,1);"
local read=[[
 local e=electrics.values
 obj:queueGameEngineLua("shadetree_track.sample("..table.concat({obj:getID(),e.rpm or 0,e.gearIndex or -1,e.throttle or 0},",")..")")
]]
-- Reads the car, writes nothing. Front bumper nodes are in the car's frame.
local look=[[
 local t={zones={},nodes={},parts={},hits=require('shadetreeImpact410').read(v.data,obj)}
 for k,s in pairs(require('shadetreeDamage420').capture(v.data,obj)) do t.zones[k]=tableSize(jsonDecode(s))-1 end
 local q=quatFromDir(-obj:getDirectionVector(),obj:getDirectionVectorUp()):inversed()
 for id,n in pairs(v.data.nodes) do
  if type(n)=="table" and type(n.name)=="string" and n.name:match("^fb%d") then
   local p=q*obj:getNodePosition(n.cid or id)
   t.nodes[n.name]={p.x,p.y,p.z}
  end
 end
 for _,p in pairs(v.data.activeParts or {}) do
  if type(p)=="string" then
   if p:match("^barstow_.*bumper_F") or p=="stg120_race_F" then t.parts.F=p end
   if p:match("^barstow_.*bumper_R") or p=="stg120_race_R" then t.parts.R=p end
  end
 end
 obj:queueGameEngineLua("shadetree_track.probe("..obj:getID()..",ASK,"..serialize(t)..")")
]]
function M.sample(id,rpm,gear,throttle)
 if v and id==v:getID() then latest={rpm=rpm,gear=gear,throttle=throttle} end
end
function M.probe(id,token,t)
 if v and id==v:getID() and token==ask then answer=t end
end
-- Checks return nothing when satisfied, otherwise the reason for failure.
function M.step(t,dist,speed,time)
 local limit=math.max(speed,t.speed or speed)*(time+.12)+.35
 if dist>limit then t.jump=math.max(t.jump or 0,dist-limit) end
 t.metres=(t.metres or 0)+dist
 t.speed=speed
end
function M.impact(t)
 if (t.jump or 0)>0 then return "car moved without being driven" end
 if (t.metres or 0)<15 then return "approach was not driven" end
 if not t.into or not t.after then return "no contact with the obstacle" end
 if t.into<4 then return "impact too slow" end
 if t.into>12 then return "impact not controlled" end
 if t.into-t.after<t.into*.3 then return "no loss of speed at contact" end
 if (t.pushed or 0)<.02 then return "obstacle was not struck" end
end
function M.crush(a,b)
 local most
 for k,p in pairs(a.nodes or {}) do
  local n=b.nodes and b.nodes[k]
  if n then most=math.max(most or 0,math.sqrt((p[1]-n[1])^2+(p[2]-n[2])^2+(p[3]-n[3])^2)) end
 end
 return most
end
function M.harm(before,after)
 if before.hits.bumper_F then return "front bumper was already damaged" end
 if not after.parts.F then return "front bumper missing" end
 if after.parts.R then return "rear bumper came back" end
 if (after.zones.bumper_F or 0)<=(before.zones.bumper_F or 0) then return "no new front bumper damage" end
 local n=M.crush(before,after)
 if not n then return "front bumper nodes missing" end
 if n<.03 then return "front bumper barely moved" end
 if n>1 then return "front bumper came off" end
end
function M.kept(a,b,limit)
 for k in pairs(a.zones) do if not b.zones[k] then return "lost damage "..k end end
 if a.parts.F~=b.parts.F then return "front bumper changed" end
 if b.parts.R then return "rear bumper came back" end
 local n=M.crush(a,b)
 if not n then return "front bumper nodes missing" end
 if n>limit then return string.format("shape drifted %.3f m",n) end
end
function M.saved(cp,serial)
 if type(cp)~="table" or type(cp.meta)~="table" or cp.meta.serial<=serial then return "no new checkpoint" end
 local a=cp.body and cp.body.vehicle600
 if not a or not a.damage420 or type(a.damage420.bumper_F)~="string" then return "bent bumper not saved" end
 if not a.panels or a.panels.bumper_R~=0 then return "missing bumper not saved" end
end
function M.price(dist) return math.min(650,math.floor((95+dist*.06)/5+.5)*5) end
function M.bill(t)
 if t.quote~=M.price(t.dist) then return "wrong flatbed quote" end
 if t.before-t.cash~=t.quote then return "wrong flatbed charge" end
 if t.trips~=1 then return "flatbed trips "..tostring(t.trips) end
 if t.receipts~=1 then return "flatbed receipts "..tostring(t.receipts) end
 if t.away>6 then return "car not delivered" end
end
local function newest()
 local best
 for i=1,3 do
  local cp=jsonReadFile("settings/shadetree_800_01_cp"..i..".json")
  if cp and cp.meta and (not best or cp.meta.serial>best.meta.serial) then best=cp end
 end
 return best
end
local function receipts(d)
 local n=0
 for _,row in ipairs(d.business.journal or {}) do if row.name:match("^Flatbed") then n=n+1 end end
 return n
end
local function probe(k)
 ask=ask+1;answer=nil
 cmd((look:gsub("ASK",tostring(ask))))
 for i=1,60 do wait(.1);if answer then break end end
 r[k]=assert(answer,"no reading "..k);stage(k)
 return r[k]
end
local function main()
 stage("start");wait(23)
 settings.setValue("fpsLimitBackgroundEnabled",false)
 local m=assert(shadetree_mode800)
 local W=assert(shadetree_workshop)
 local C=assert(shadetree_coach600)
 local strip=assert(shadetree_strip)
 local saves=assert(shadetree_saves800)
 local source=assert(jsonReadFile("settings/Stock2900.json"),"Stock2900.json was not copied to the lab")
 assert(FS:fileExists("settings/wearView513Lab.json") and not FS:fileExists("settings/shadetree_800_01.json"),"not a fresh lab")
 assert(shadetree_scenarios.validStory(source,10),"invalid From Scratch save")
 assert(source.business.economy and source.business.cash==1200,"unexpected starting cash")
 local body=C.ensure(source)
 assert(body.panels.bumper_F==1 and not body.damage420 and not body.impact410,"start with a straight stock car")
 -- The missing part is a fixture. It must survive the tow and the haul.
 body.panels.bumper_R=0;body.owned.bumper_R1=true
 if body.fasteners120 then body.fasteners120.bumper_R=nil end
 shadetree_undercar.ensure(source).managed=true
 source.business.tow700={v=1,owned={d15=true,tiltdeck=true},truck="d15",flatbeds=0}
 assert(C.valid(source) and shadetree_tow700.valid(source),"bad fixture")
 fixture("missing","Rear bumper off the car and on the rack before loading")
 fixture("rig","D15 and tilt deck owned in the save")
 local map=assert(jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json"))
 local pts={}
 for _,l in ipairs(map.lanes) do
  if l.shortName=="Right" then for _,w in ipairs(l.waypoints) do
   local a=w.transform.position;pts[w.type]=vec3(a.x,a.y,a.z)
  end end
 end
 local up=vec3(0,0,1)
 local f=(pts.endLine-pts.stage):normalized()
 local right=vec3(f.y,-f.x,0)
 local lane={name="Right",origin=pts.stage,f=f,right=right}
 local home=pts.stage-f*25
 local loc={x=home.x,y=home.y,z=home.z,dx=f.x,dy=f.y,walking=false}
 local meta={id="01",story=10,serial=1,seconds=0,updated=os.time(),location=loc,name="Alder Lab",player="Stock"}
 jsonWriteFile("settings/shadetree_800_01_cp1.json",{meta=meta,body=source},true)
 local row;for _,x in ipairs(saves.list()) do if x.id=="01" then row=x end end
 assert(row and row.ok,"checkpoint was rejected")
 if m.status()=="off" then assert(m.menu(),"no mode menu") end
 assert(m.status()=="menu",m.status())
 stage("load");m.action("load",{id="01"})
 for i=1,200 do if m.active() then break end;wait(1) end
 assert(m.active(),"no career");m.action("resume");wait(2.3)
 v=assert(m.project901(),"no project car")
 if W.input800() then assert(W.close800());wait(2.3);v=assert(m.project901()) end
 if be:getPlayerVehicleID(0)~=v:getID() then be:enterVehicle(0,v);wait(1.8) end
 assert(v:getWheelCount()==4 and v:getJBeamFilename()=="barstow")
 local function car()
  local s,d,active=W.state800()
  assert(not s and d and active==v:getID(),"workshop not bound to driver")
  return d
 end
 local function view(a,b,z,i,j,h)
  local p=v:getPosition()+right*a+f*b+up*z
  local t=quatFromDir((v:getPosition()+right*i+f*j+up*h-p):normalized(),up)
  core_camera.setPosRot(0,p.x,p.y,p.z,t.x,t.y,t.z,t.w)
 end
 local function still(k,...)
  commands.setFreeCamera();wait(.4);view(...);wait(.32);photo("track095-"..k)
  commands.setGameCamera();wait(.45)
 end
 local function start()
  latest=nil
  cmd(park.."electrics.setIgnitionLevel(3)");wait(1.6);cmd("electrics.setIgnitionLevel(2)");wait(1)
  for i=1,25 do cmd(read);wait(.06);if latest and latest.rpm>400 then break end end
  assert(latest and latest.rpm>400,"engine did not start")
 end
 stage("align")
 local q=quatFromDir(f,up)
 local function align(p)
  cmd(park)
  spawn.safeTeleport(v,p,q,true,nil,false,false,false)
  wait(.12);cmd(park.."electrics.setIgnitionLevel(0)");wait(.85)
 end
 local grid=pts.stage-f*3+up*.2
 for attempt=1,3 do
  local target=grid
  for i=1,5 do
   align(target)
   local _,x,y,a=strip.axle(v,lane)
   r.pose={x,y,a}
   if math.abs(a)>90 then q=quat(0,0,1,0)*q
   elseif math.abs(x)<.04 and math.abs(y+5.06)<.04 and math.abs(a)<1 then break
   else target=target-right*x-f*(y+5.06) end
  end
  if math.abs(r.pose[1])<.05 and math.abs(r.pose[2]+5.06)<.05 and math.abs(r.pose[3])<1 then break end
  if attempt<3 then align(grid-f*28) end
 end
 assert(math.abs(r.pose[1])<.05 and math.abs(r.pose[2]+5.06)<.05 and math.abs(r.pose[3])<1,"front axle outside staging target")
 fixture("grid","Placed behind the beams. Staging and the pass are driven")
 wait(1);car();start()
 still("Grid",-3.5,-4.4,1.02,0,-.45,.49)
 stage("tree")
 assert(strip.enter290(1) and strip.enabled(),"Alder timing unavailable")
 cmd(go.."input.event('throttle',.16,1)")
 for i=1,1300 do
  local _,x,y,a,speed=strip.axle(v,lane)
  if y>=-.06-speed*speed/16-speed*.04 then break end
  cmd("input.event('throttle',"..(speed<.78 and .18 or 0)..",1);input.event('brake',"..(speed>1 and .23 or 0)..",1)")
  wait(.015)
 end
 cmd(park);wait(.45)
 for i=1,1600 do
  local p=strip.status()
  if not p or p.state=="foul" or p.light==4 then break end
  wait(.012)
 end
 r.tree=deepcopy(strip.status() or {})
 assert(r.tree.light==4,r.tree.message or "no green")
 stage("running")
 cmd(go.."input.event('throttle',1,1)")
 local elapsed,launch=0,false
 for i=1,5500 do
  wait(0);elapsed=elapsed+dt
  local _,x,y,a=strip.axle(v,lane)
  local vel=v:getVelocity()
  if vel:dot(f)>1 then cmd("input.event('steering',"..clamp(-.008*x-.026*vel:dot(right)-.004*a,.075)..",1)") end
  if not launch and y>4 then launch=true;shot("track095-Launch") end
  local p=strip.status()
  if not p or p.state=="results" or p.state=="foul" or y>405 or math.abs(x)>4 or elapsed>30 then break end
 end
 r.slip=deepcopy(strip.status() or {})
 cmd("input.event('throttle',0,1);controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('brake',.60,1)")
 stage("brake")
 for i=1,700 do
  local _,x,y,a,s=strip.axle(v,lane)
  if s<.5 then break end
  cmd("input.event('steering',"..clamp(-.015*x-.024*v:getVelocity():dot(right)-.008*a,.11)..",1)");wait(.02)
 end
 cmd(park);wait(1.2);photo("track095-Slip")
 assert(r.slip.state=="results" and r.slip.quarter,r.slip.message or "missing slip")
 proof("pass","driven",string.format("%.3f @ %.2f mph",r.slip.quarter,r.slip.quarterSpeed))
 strip.cancel()

 stage("obstacle")
 local function back()
  align(pts.stage+f*60+up*.25)
  local _,x,y,a=strip.axle(v,lane)
  assert(math.abs(x)<1 and math.abs(y-60)<5 and math.abs(a)<3,"approach position")
  start()
 end
 back()
 fixture("approach","Returned to 60 m without a reset. The run at the obstacle is driven")
 local want=pts.stage+f*100+up*.3
 local block=assert(core_vehicles.spawnNewVehicle("pickup",{config="vehicles/pickup/d15_4wd_M.pc",pos=want,rot=quatFromDir(right,up),
  vehicleName="STG095_Obstacle",autoEnterVehicle=false,cling=true}),"no obstacle")
 block:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 wait(3)
 local off=block:getPosition()-want
 assert(math.abs(off:dot(right))<2 and math.abs(off:dot(f))<2 and math.abs(block:getDirectionVector():dot(right))>.9,"obstacle not across the lane")
 assert(be:getPlayerVehicleID(0)==v:getID(),"obstacle took the driver")
 fixture("obstacle","Parked D15 across the lane at 100 m")
 local before=probe("straight")
 assert(not before.parts.R,"rear bumper is still on the car")
 still("Before",-4.2,3.6,1.3,0,.8,.4)

 -- Work up in speed. Stop at the first hit that bends the bumper, so the
 -- radiator and suspension have the best chance of surviving.
 local after
 for n,target in ipairs({6,8,10}) do
  if n>1 then
   back()
   fixture("approach"..n,"Returned to 60 m again without a reset. Earlier damage kept")
  end
  stage("impact"..n)
  local t={target=target,metres=0,jump=0}
  r.impacts[n]=t
  local at=block:getPosition()
  cmd(go);watch=t;wait(0)
  local last,run=0,0
  while run<20 do
   wait(0);run=run+dt
   local _,x,y,a,speed=strip.axle(v,lane)
   if block:getVelocity():length()>.3 or last-speed>.8 then t.into=math.max(last,speed);t.y=y;break end
   if y>106 or math.abs(x)>3 then break end
   last=speed
   cmd("input.event('throttle',"..math.max(0,math.min(.65,(target-speed)*.3+.05))..",1);input.event('steering',"
    ..clamp(-.03*x-.026*v:getVelocity():dot(right)-.01*a,.12)..",1)")
  end
  cmd("input.event('throttle',0,1)")
  if t.into then
   -- No brake here. Only the obstacle may take this speed off.
   local coast=0
   while coast<.35 do wait(0);coast=coast+dt end
   t.after=v:getVelocity():length()
  end
  shot("track095-Impact"..n)
  cmd(park);watch=nil;wait(2)
  t.pushed=(block:getPosition()-at):length()
  fine(M.impact(t))
  after=probe("bent"..n)
  t.crush=M.crush(before,after)
  t.short=M.harm(before,after)
  if not t.short then break end
  assert(t.short=="no new front bumper damage" or t.short=="front bumper barely moved",t.short)
 end
 fine(M.harm(before,after))
 local hit=r.impacts[#r.impacts]
 proof("impact","driven",string.format("%.1f m driven, %.1f to %.1f m/s, bumper moved %.3f m",hit.metres,hit.into,hit.after,hit.crush))
 cmd(park.."electrics.setIgnitionLevel(0)");wait(1)
 still("Damage",-2.2,4.4,1.1,0,1.7,.4)

 stage("save")
 local function save(k)
  local serial=newest().meta.serial
  m.action("save")
  local cp
  for i=1,48 do wait(.25);cp=newest();if cp.meta.serial>serial then break end end
  fine(M.saved(cp,serial))
  proof(k,"input","Phone save, checkpoint "..cp.meta.serial)
  return cp
 end
 local cp=save("crashSaved")
 r.zones={};for k in pairs(cp.body.vehicle600.damage420) do r.zones[#r.zones+1]=k end
 table.sort(r.zones)
 -- Read by trip095. The checkpoint itself is copied unchanged.
 jsonWriteFile("settings/Crash095.json",{proof={kind="crash",impact=hit,slip=r.slip.quarter,reading=after},meta=cp.meta,body=cp.body},true)
 block:delete();wait(1)

 stage("quote")
 local d=car()
 local from=v:getPosition()
 local t={quote=W.roadInfo().price,before=d.business.cash}
 r.tow=t
 assert(t.quote,tostring(W.roadInfo().why))
 local trips,rows=d.business.tow700.flatbeds,receipts(d)
 assert(m.phone("tow"),"phone unavailable");wait(.4);photo("track095-Quote")
 assert(car().business.cash==t.before,"charged before booking")
 m.action("tow")
 for i=1,40 do wait(.2);d=select(2,W.state800());if d and d.business.tow700.flatbeds>trips then break end end
 local centre=assert(W.home800("settings/shadetree_800_01_home.json"),"no home")
 v=assert(m.project901())
 t.dist=(from-centre):length()
 t.away=(v:getPosition()-centre):length()
 t.cash,t.trips,t.receipts=d.business.cash,d.business.tow700.flatbeds-trips,receipts(d)-rows
 stage("towed");fine(M.bill(t))
 proof("flatbed","service",string.format("$%d for %.0f m",t.quote,t.dist))
 if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode();wait(3) end
 local S
 for i=1,80 do S=W.input800();if S and not S.scan420 then break end;wait(.25) end
 assert(S and S.id==v:getID() and not S.scan420,"bay did not open and scan")
 local shop=probe("bay")
 fine(M.kept(after,shop,.05))
 d=S.data
 assert(d.vehicle600.damage420 and d.vehicle600.damage420.bumper_F and d.vehicle600.impact410 and d.vehicle600.impact410.bumper_F,"bay lost the bent bumper")
 assert(d.vehicle600.panels.bumper_R==0,"bay restored the missing bumper")
 commands.setFreeCamera();wait(.4)
 local p=S.centre+S.rot*vec3(2.3,4.1,1.35)
 local look=quatFromDir((S.centre+S.rot*vec3(0,1.6,.4)-p):normalized(),up)
 core_camera.setPosRot(0,p.x,p.y,p.z,look.x,look.y,look.z,look.w);wait(.4);photo("track095-Bay")
 commands.setGameCamera();wait(.5)
 -- A second booking at home must be refused and free.
 assert(W.roadInfo().home410 and not W.roadInfo().price,"offered a tow at home")
 local cash,count=d.business.cash,d.business.tow700.flatbeds
 m.phone("tow");wait(.4);m.action("tow");wait(3)
 d=select(2,W.state800())
 assert(d.business.cash==cash and d.business.tow700.flatbeds==count,"charged twice")
 proof("oneCharge","service","Second booking at home refused")
 save("towSaved")
 r.cash=d.business.cash
 r.summary=string.format("Pass %.3f   impact %.1f m/s   crush %.3f m   flatbed $%d",r.slip.quarter,hit.into,hit.crush,t.quote)
 r.done=true;stage("done")
end
local co=coroutine.create(main)
local delay=0
function M.onUpdate(real,sim)
 if r.error or r.done then return end
 dt=sim or 0
 r.real=r.real+(real or 0)
 if watch and v then
  local p=v:getPosition()
  if watch.at then
   local at=watch.at
   M.step(watch,(p-vec3(at[1],at[2],at[3])):length(),v:getVelocity():length(),dt)
  end
  watch.at={p.x,p.y,p.z}
 end
 delay=delay-(real or 0)
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then
  if v then pcall(cmd,park) end
  pcall(shot,"track095-Failure")
  r.failedStage=r.stage
  r.error=tostring(msg);stage(r.stage or "error");return
 end
 delay=msg or .01
end
return M
