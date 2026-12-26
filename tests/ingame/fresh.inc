-- Isolated lab profile only. A stranger's first launch: nothing but the ZIP.
local M={}
local r={misses={},shots={}}
local function stage(k) r.stage=k;jsonWriteFile("bay_controls.json",r,true) end
local function wait(n) coroutine.yield(n) end
local function shot(k)
 stage(k);require("screenshot").createScreenshotTracked({filename="screenshots/"..k,writeJPG=true,superSampling=1})
 for i=1,40 do wait(.29);if FS:fileExists("screenshots/"..k..".jpg") then r.shots[#r.shots+1]=k;break end end
 wait(.35)
end
local function click(v) be:queueJS([[document.getElementById('shadetree-workshop')?.shadowRoot.querySelector('[data-s8="]]..v..[["]')?.click()]]) end
local function miss(t) r.misses[#r.misses+1]=t end
local function main()
 r.savesBefore=#FS:findFiles("settings","shadetree*",-1,true,false)
 stage("boot");wait(24)
 local m=assert(shadetree_mode800,"mod did not load")
 click("launch");wait(2.5)
 if m.status()=="off" then miss("main menu button");assert(m.menu());wait(1.5) end
 shot("title")
 -- The real clipboard, put back afterwards.
 local before=getClipboard()
 for i=1,20 do setClipboard("nothing yet");wait(.3);r.clip=getClipboard();if r.clip=="nothing yet" then break end;wait(.5) end
 for i=1,5 do click("discord112");wait(1);r.discord=getClipboard();r.discordTries=i;if r.discord~="" and r.discord~="nothing yet" then break end end;shot("copied");setClipboard(before or "")
 -- A locked or remote desktop gives the game no clipboard at all. Say so, do not call it a pass.
 if r.clip=="nothing yet" then assert(r.discord=="https://discord.gg/3tEN8eZKkC","Discord button") else r.clipboardSkipped=true end
;click("new");wait(1.2);shot("newgame");click("begin");wait(2.5)
 if m.status()=="menu" then miss("begin click");m.action("create",{story=10,player="Driver",name="Alder Motor Works"}) end
 local t=os.clock()
 for i=1,260 do stage(m.status());if m.active() then break end;wait(1) end
 r.loadSeconds=os.clock()-t;assert(m.active(),"never got into the game")
 wait(1.5);shot("welcome");m.action("resume");wait(3);shot("garage")
 local W=shadetree_workshop
 local S=assert(W.input800(),"no workshop");r.story=S.data.business.careerSlot;r.engine=S.data.service.stage;r.cash=S.data.business.cash
 assert(shadetree_tools1000.spec("surgery","bolt4").label=="Head bolt 1" and shadetree_tools1000.spec("surgery","bolt13").label=="Head bolt 2","head bolt numbers")
 assert(S.cartTargets and not S.cartTargets.ratchet and not S.objects.cartTool,"bench ratchet still there")
 do local o=S.objects.ratchet;o=type(o)=="number" and scenetree.findObjectById(o) or o
  if o then r.ratchetDrop=S.bench.z-vec3(o:getPosition()).z;assert(r.ratchetDrop>19.9,"second bench ratchet") end end
 r.caps={}
 for k,o in pairs(S.data.bay1000.items) do if tostring(k):find("^crate_shortblock_rodCap") then r.caps[#r.caps+1]=o.label end end
 assert(#r.caps==8,"rod caps");for _,v in ipairs(r.caps) do assert(v=="Rod cap and bearing",v) end
 assert(S.data.bay1000 and not S.data.bay1000.items.unit_auxLine230,"loose fuel line in a new garage")
 -- Hood opens and shuts from the grille with the engine still on the stand.
 do
  assert(S.data.service.stage=="stand" and S.transfer,"engine should be on the stand")
  local v=assert(scenetree.findObjectById(S.id),"car");local C=shadetree_controls800
  local front=v:getDirectionVector():normalized()
  commands.setFreeCamera();wait(.5)
  local function look() local n=v:getPosition()+front*2.32+v:getDirectionVectorUp()*.82
   local e=n+front*1.25+vec3(0,0,.51);local q=quatFromDir((n-e):normalized(),vec3(0,0,1));core_camera.setPosRot(0,e.x,e.y,e.z,q.x,q.y,q.z,q.w);wait(.6) end
  look();r.hood={walking=gameplay_walk.isWalking(),start=W.raisedHood180(v),focus={W.focus240()}};shot("hoodshut")
  assert(r.hood.focus[2]==801,"no hood prompt with the engine out")
  C.input("use",1);wait(.1);C.input("use",0);wait(4);r.hood.open=W.raisedHood180(v);shot("hoodopen");assert(r.hood.open,"hood stayed shut")
  look();r.hood.again={W.focus240()};assert(r.hood.again[2]==801,"no prompt to close")
  C.input("use",1);wait(.1);C.input("use",0);wait(5);r.hood.shut=not W.raisedHood180(v);assert(r.hood.shut,"hood did not close")
  commands.setGameCamera();wait(1)
 end
 r.saved={W.save800()};wait(1)
 m.action("quit");for i=1,60 do if m.status()=="menu" then break end;wait(.5) end
 r.afterQuit=m.status();wait(2);shot("back")
 local id=shadetree_saves800.last();r.last=id;assert(id,"no save to continue")
 m.action("load",{id=id});for i=1,260 do if m.active() then break end;stage("again "..m.status());wait(1) end
 assert(m.active(),"save did not reopen");wait(2);m.action("resume");wait(2)
 S=assert(W.input800(),"no workshop after loading");r.same=S.data.service.stage==r.engine and S.data.business.cash==r.cash
 assert(r.same,"save came back different")
 -- The other starts on the menu, each picked and begun by clicking.
 r.starts={}
 for _,id in ipairs{5,"sand"} do
  m.action("quit");for i=1,60 do if m.status()=="menu" then break end;wait(.5) end
  wait(1.5);click("new");wait(1);click("story-"..id);wait(1);shot("start"..id);click("begin");wait(2.5)
  assert(m.status()~="menu","start "..id.." did not begin")
  for i=1,260 do if m.active() then break end;stage("start"..id.." "..m.status());wait(1) end
  assert(m.active(),"start "..id.." never loaded");wait(1.5);m.action("resume");wait(3);shot("garage"..id)
  S=assert(W.input800(),"no workshop");local b=S.data.business
  r.starts[#r.starts+1]={slot=b.careerSlot,cash=b.cash,help=shadetree_learning210.level(S.data)}
  assert(b.careerSlot==(id=="sand" and 10 or id),"wrong start "..id)
  assert(b.cash==({[5]=900,[8]=1800,sand=500000})[id] and shadetree_learning210.level(S.data)==2,"start conditions "..id)
  if id=="sand" then assert(b.economy,"sandbox money") end
  -- Engine mounts can be aimed at with both inner fenders fitted.
  if id==5 and S.data.service.stage=="vehicle" then
   local v=assert(scenetree.findObjectById(S.id),"car");local up=v:getDirectionVectorUp();local front=v:getDirectionVector():normalized()
   commands.setFreeCamera();wait(.5)
   local n=v:getPosition()+front*2.32+up*.82
   local function eyeAt(e,p) local q=quatFromDir((p-e):normalized(),vec3(0,0,1));core_camera.setPosRot(0,e.x,e.y,e.z,q.x,q.y,q.z,q.w);wait(.8) end
   if not W.raisedHood180(v) then eyeAt(n+front*1.25+vec3(0,0,.51),n);W.releaseHood901(v);wait(4) end
   r.mounts={hood=W.raisedHood180(v)}
   assert(S.serviceTargets and not S.serviceTargets.coolant and S.objects.svc_bypass1501,"bypass hose")
   for i=1,2 do
    local p=assert(S.serviceTargets and S.serviceTargets["mount"..i],"no mount target "..i)
    local face=S.coachTargets and S.coachTargets["innerfender_F"..(i==1 and "L" or "R")]
    local out=(p-v:getPosition());out=out-front*out:dot(front);out=(out-up*out:dot(up)):normalized()
    local e=p+out*.12+front*.38+vec3(0,0,.72)
    eyeAt(e,p)
    local route,k=W.focus240();local h=shadetree_direct1000.pick(S,core_camera.getPosition(),core_camera.getForward())
    r.mounts[i]={route=route,key=k,pick=h and h.id,fender=face and (face-p):length()};shot("mount"..i)
    assert(route=="bay" and h and h.id=="mount"..i,"mount "..i.." not reachable")
    if face then eyeAt(face+out*.1+front*.3+vec3(0,0,.7),face);r.mounts[i].middle={W.focus240()} end
   end
   commands.setGameCamera();wait(1)
   -- Laptop dropdowns draw their own list. Opened by a DOM press, seen in CEF.
   assert(W.computer("open"));wait(1.2)
   local root="document.getElementById('shadetree-workshop').shadowRoot"
   local function ask(k,js) r[k]=nil;be:queueJS("bngApi.engineLua('shadetree_track.told("..'"'..k..'",'.."'+JSON.stringify(String("..js.."))+')')");wait(.6);return r[k] end
   -- The parts store is one page and finds a part by its everyday name.
   be:queueJS(root..".querySelector('.rail [data-view210=parts]').click()");wait(.8);shot("store")
   assert(tonumber(ask("tiles",root..".querySelectorAll('.store119 button').length") or 0)==20,"store page")
   be:queueJS("(()=>{const i="..root..".querySelector('#parts350');i.value='water pump';i.dispatchEvent(new Event('input',{bubbles:true}))})()");wait(.8);shot("search")
   assert(tonumber(ask("found",root..".querySelectorAll('.findParts [data-stock]').length") or 0)>0,"store search")
   W.computer("app",52);wait(1);shot("spares")
   assert(not ask("spares",root..".querySelector('.items')?.innerText||''"):find("Truck delivery"),"parts for sale on My spares")
   W.computer("app",22);wait(1.2)
   be:queueJS(root..".querySelector('select[data-wfilter=rim]').dispatchEvent(new MouseEvent('mousedown',{bubbles:true,composed:true,cancelable:true,button:0}))");wait(.7)
   assert(tonumber(ask("picks",root..".querySelectorAll('.pick119 div').length") or 0)>2,"dropdown list");shot("dropdown")
   ask("picked",root..".querySelectorAll('.pick119 div')[2].textContent")
   be:queueJS(root..".querySelectorAll('.pick119 div')[2].click()");wait(1.2);shot("filtered")
   r.filter=S.computer.filter500 and S.computer.filter500.rim;assert(r.filter and r.filter==r.picked,"filter not applied")
   W.computer("close");wait(1)
   -- A disconnected exhaust cannot fire. The key still stops the starter.
   local F,d=shadetree_front1100,S.data;d.top.front1100=d.top.front1100 or {}
   local front=d.top.front1100
   local pipes=deepcopy(d.top.exhaust);d.top.exhaust[1]=false
   r.dead={shadetree_assembly.fault(d)};assert(r.dead[1]==-1 and shadetree_assembly.valid(d),"test fault")
   local vid=S.id;assert(W.close800());local car=assert(scenetree.findObjectById(vid));be:enterVehicle(0,car);wait(5)
   car=scenetree.findObjectById(vid)
   local function send(x) car:queueLuaCommand(x) end
   local function read() r.live=nil;send([[obj:queueGameEngineLua(string.format("shadetree_track.live(%f,%f,%f,%f)",electrics.values.rpm or 0,powertrain.getDevice("mainEngine").starterEngagedCoef or 0,electrics.values.ignitionLevel or -1,electrics.values.watertemp or 0))]]);wait(.4);return assert(r.live,"no vehicle answer") end
   send("controller.mainController.setGearboxMode('arcade');electrics.setIgnitionLevel(2);input.event('throttle',.5,1)");wait(.5);send("input.event('throttle',0,1)");wait(1)
   r.crank=deepcopy(read());shot("crank")
   if r.crank[2]<=0 then send("electrics.setIgnitionLevel(3)");wait(.6);r.crank=deepcopy(read()) end
   assert(r.crank[2]>0,"starter never turned")
   send("electrics.setIgnitionLevel(0)");wait(1.2);r.keyoff=deepcopy(read());assert(r.keyoff[2]==0,"key did not stop the starter")
   -- A slack alternator starts, then drops on the road.
   -- Repair it with the garage open, as a player does. Opening reads the saved car.
   local at=car:getPosition()
   assert(W.open800(car));wait(3);d=W.input800().data;r.reopened={shadetree_assembly.fault(d)}
   d.top.exhaust=pipes;d.top.front1100=d.top.front1100 or {};front=d.top.front1100
   front.frontAlt1,front.frontAlt2=1,0;d.aux=d.aux or shadetree_accessories.new()
   r.altFault={shadetree_assembly.fault(d)};wait(1)
   do local q=W.input800();r.synced={tostring(q.fault),tostring(q.reason),tostring(q.blocked),tostring(q.primary1000)} end
   assert(W.close800());wait(4);car=scenetree.findObjectById(vid);be:enterVehicle(0,car);wait(1)
   send("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('parkingbrake',1,1);input.event('throttle',.15,1);electrics.setIgnitionLevel(3)")
   for i=1,20 do wait(.5);if read()[1]>500 and r.live[2]==0 then break end;if i%5==0 then send("electrics.setIgnitionLevel(3)") end end
   r.altRun=deepcopy(r.live);assert(r.live[1]>450,"slack alternator stopped the engine")
   F.shakeStep,F.dropStep=3,1;at=car:getPosition();r.belted=shadetree_accessories.belted230(d)
   send("controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1);input.event('throttle',0,1);input.event('brake',.4,1)") -- back out of the open bay door
   for i=1,150 do wait(.1);if d.aux.fitted.alt==0 then break end end
   shot("lost");send("input.event('brake',0,1);input.event('parkingbrake',1,1)");wait(1.5)
   r.alt=d.aux.fitted.alt;r.travel=(car:getPosition()-at):length();r.altAfter=deepcopy(read())
   assert(r.alt==0 and shadetree_assembly.valid(d),"alternator stayed on");assert(r.altAfter[1]>400,"engine stopped without the alternator")
   send("input.event('brake',0,1);input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)");wait(1)
  end
 end
 r.done=true;stage("done")
end
function M.told(k,v) r[k]=v end
function M.live(...) r.live={...} end
local co=coroutine.create(main);local delay=1
function M.onUpdate(dt)
 if coroutine.status(co)=="dead" then return end
 delay=delay-dt;if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);r.failedStage=r.stage;stage("error");return end
 delay=msg or .01
end
return M
