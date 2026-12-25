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
 -- Record the link instead of opening a real browser.
 local real,asked=openWebBrowser,nil;rawset(_G,"openWebBrowser",function(u) asked=u end)
 click("discord112");wait(1);rawset(_G,"openWebBrowser",real);r.discord=asked
 assert(asked=="https://discord.gg/3tEN8eZKkC","Discord button")
 shot("title");click("new");wait(1.2);shot("newgame");click("begin");wait(2.5)
 if m.status()=="menu" then miss("begin click");m.action("create",{story=10,player="Driver",name="Alder Motor Works"}) end
 local t=os.clock()
 for i=1,260 do stage(m.status());if m.active() then break end;wait(1) end
 r.loadSeconds=os.clock()-t;assert(m.active(),"never got into the game")
 wait(1.5);shot("welcome");m.action("resume");wait(3);shot("garage")
 local W=shadetree_workshop
 local S=assert(W.input800(),"no workshop");r.story=S.data.business.careerSlot;r.engine=S.data.service.stage;r.cash=S.data.business.cash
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
 for _,id in ipairs{5,8,"sand"} do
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
 end
 r.done=true;stage("done")
end
local co=coroutine.create(main);local delay=1
function M.onUpdate(dt)
 if coroutine.status(co)=="dead" then return end
 delay=delay-dt;if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);r.failedStage=r.stage;stage("error");return end
 delay=msg or .01
end
return M
