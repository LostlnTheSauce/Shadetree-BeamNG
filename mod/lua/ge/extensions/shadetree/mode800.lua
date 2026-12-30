local M={}
local phase="off"
local ui,save,carId,pathHome
local function emit(t)
 ui=t
 -- F1 and the Esc menu show the same list, with the keys as they are bound.
 if t and shadetree_controls800 and shadetree_controls800.keySheet099 then t.keys099=shadetree_controls800.keySheet099("any").groups end
 guihooks.trigger("Shadetree800",t or false)
end
local function index(view,msg)
 local saves=shadetree_saves800
 emit({view=view or "title",saves=saves and saves.list() or {},last=saves and saves.last(),stories=shadetree_scenarios.payload().rows,msg=msg})
end
function M.menu()
 if phase~="off" or (getMissionFilename() or "")~="" then return false end
 phase="menu";index()
 return true
end
function M.active()return phase=="play" end
function M.busy()return ui and true or false end
function M.sandbox()return save and save.sandbox or false end
local S,W
local retry,hudState
local function hud(v)
 if hudState~=v then hudState=v;guihooks.trigger("ShadetreeHUD800",v) end
end
local task,delay,elapsed,bookmark,prevPause,capture,timer,thumb
local function setup()S=shadetree_saves800;W=shadetree_workshop end
require("stgSay193").ready=true
local function tell(t)guihooks.trigger("ShadetreeNote800",t)end
local function step(view,caption,n)
 log("I","Shadetree800",view.." / "..tostring(caption))
 phase=view
 if n then emit({view="loading",save=save,text=caption,progress=n}) end
end
local function wait(t)coroutine.yield(t)end
local function schedule(f)task=coroutine.create(f);delay=0;elapsed=0 end
local function pauseSim(on)
 -- Friends keep playing while a menu is open here.
 if on and shadetree_crew100 and shadetree_crew100.on() then on=false end
 if on then
  if prevPause==nil then prevPause=simTimeAuthority.getPause() or false end
  simTimeAuthority.pause(true)
 elseif prevPause~=nil then simTimeAuthority.pause(prevPause);prevPause=nil end
end
-- A customer's whole car stands in for ours while it is the one bound.
local function bound()
 local visit=shadetree_visit184
 return carId and visit and visit.id and visit.current(carId) or carId
end
function M.project901()
 local id=bound()
 return id and scenetree.findObjectById(id)
end
local function pos()
 local v=carId and scenetree.findObjectById(carId)
 if not v then return end
 local a=v:getPosition();local f=v:getDirectionVector()
 local p={x=a.x,y=a.y,z=a.z,dx=f.x,dy=f.y,walking=gameplay_walk.isWalking()}
 shadetree_tow700.snapshot800(p)
 local me=be:getPlayerVehicle(0)
 -- Our own car keeps its own place. Sitting in a customer's car counts as being on foot.
 if me and shadetree_visit184 and shadetree_visit184.is(me:getID()) then p.walking=true end
 if p.walking and me then a=me:getPosition();p.px,p.py,p.pz=a.x,a.y,a.z end
 return p
end
local function store(auto)
 local ok
 if auto and W.autoSave800 then ok=W.autoSave800();if ok==nil then return nil end else ok=W.save800() end
 if not ok then return false,"Workshop save could not be verified" end
 return S.checkpoint(pos(),thumb)
end
-- Capture on the vehicle thread before committing the matching checkpoint.
-- A bay already captured the car on arrival. Resampling there would resurrect
-- repairs and wheels which have not yet been rebound for driving.
local saving
local function saveProject(auto,finish)
 if saving then
  if not auto then saving.finish=finish;saving.auto=false end
  return
 end
 local s,d,id=W.state800()
 local v=M.project901()
 local function commit(a,done)
  local ok,msg=store(a)
  if a then retry=ok==nil and 3 or nil end
  if done then done(ok,msg)
  elseif ok~=nil then tell(ok and (a and "Autosaved" or "Garage saved") or msg) end
 end
 if not shadetree_crash410 or (s and not s.scan420) then commit(auto,finish);return end
 if not v or not d or (not s and id~=bound()) or W.rebind then
  if auto then retry=3 else tell("Wait for the project to finish loading before saving.") end
  return
 end
 local p={d=d,s=s,ttl=5,auto=auto,finish=finish,commit=commit}
 saving=p
 if not s then
  p.token=shadetree_crash410.request420(v,function(blocks)
   if saving==p then p.blocks=blocks;p.ready=true end
  end)
 end
end
local function pollSave(dt)
 local p=saving
 if not p then return end
 p.ttl=p.ttl-dt
 if p.s and not p.s.scan420 then p.ready=true end
 if not p.ready and p.ttl>0 then return end
 saving=nil
 local s,d,id=W.state800()
 if s~=p.s or d~=p.d or not p.ready or (not s and (not p.blocks or id~=bound() or W.rebind)) then
  if p.token then shadetree_crash410.cancel420(p.token) end
  if p.auto then retry=3 else tell("Damage capture interrupted. Please save again.") end
  return
 end
 if p.blocks then shadetree_crash410.keep420(d,p.blocks) end
 p.commit(p.auto,p.finish)
end
local function snapshot()
 local file="screenshots/stg800_"..save.id.."_"..tostring(save.serial%3)..".jpg"
 local ok=pcall(function()require("screenshot").createScreenshotTracked({filename=file,writeJPG=true,superSampling=1})end)
 if ok then thumb="/"..file end
end
local function intro()
 return shadetree_story800.get(save.story,save.player,save.project)
end
local function begin()
 step("loading","Heading to West Coast USA",8)
 wait(.4)
 freeroam_freeroam.startFreeroam(path.getPathLevelMain("west_coast_usa"))
 repeat wait(.45) until be:getPlayerVehicle(0) and getCurrentLevelIdentifier():lower()=="west_coast_usa"
 ui_menuManager.closeMenu()
 step("spawn","Opening "..save.name,44);wait(2)
 local pc=jsonReadFile("vehicles/barstow/353m.pc")
 pc.parts.barstow_mod="stg400_installed"
 -- The stock .pc omits paints. Do not inherit metallic settings from the previous vehicle.
 local function enamel()
  return {baseColor={.14,.31,.46,1.15},metallic=.07,roughness=.39,clearcoat=.64,clearcoatRoughness=.24}
 end
 pc.paints={enamel(),enamel(),enamel()}
 core_vehicles.replaceVehicle("barstow",{config=pc,paint=pc.paints[1],paint2=pc.paints[2],paint3=pc.paints[3]})
 wait(1.7)
 local v
 repeat wait(.3);v=be:getPlayerVehicle(0) until v and v:getJBeamFilename()=="barstow" and shadetree_installed.ready(v)
 carId=v:getID()
 pathHome="settings/shadetree_800_"..save.id.."_home.json"
 local c,q=W.home800(pathHome)
 local pinned=c~=nil
 if not c then c,q=shadetree_world700.home() end
 -- In a friend's garage the car gets the next free bay.
 local crew=shadetree_crew100 and shadetree_crew100.on() and shadetree_crew100.role()=="guest" and shadetree_crew100 or nil
 local bay=crew and crew.offset(carId)
 local shop=c
 if bay then c=c+q*bay end
 local z=vec3(0,0,1)
 step("park","Restoring the Barstow",63)
 spawn.safeTeleport(v,c+z*.18,q,true,nil,false,false,false)
 wait(.4)
 -- Home is the saved vehicle reference point. The first teleport also
 -- rotates the car from the map spawn, which can displace that point.
 -- Retry once with the car already aligned. Keep Beam's clearance checks.
 if pinned or shadetree_loft130 and shadetree_loft130.inside(c) then
  local delta=v:getPosition()-c
  local offset=delta.x*delta.x+delta.y*delta.y
  if offset>.10^2 and offset<.95^2 then
   spawn.safeTeleport(v,c+z*.18,q,true,nil,false,false,false)
   wait(.35)
  end
 end
 v:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 wait(2)
 local card=intro()
 local spots={office={-10.75,-2.3},stand={3.31,2.73},door={0,-5},truck={2.1,-6.4},nose={1.42,2.48}}
 -- Keep clear of the stand and the native stool.
 local shed230=shadetree_loft130 and shadetree_loft130.inside(c)
 if shed230 then spots.stand={2.35,2.90};spots.office={5.24,5.13} end
 local spot=spots[card.spot] or spots.nose
 local start=c+q*vec3(spot[1],spot[2],.24)

 local loc=save.location
 if crew then loc=nil;c=shop;start=c+q*((bay or vec3(0,0,0))+vec3(2.02,2.90,.24));card.spot="nose" end
 -- Do not restore the player and car to an empty patch where the old bay stood.
 if loc and shadetree_loft130 and shadetree_loft130.inside(c) and loc.x and shadetree_loft130.old(vec3(loc.x,loc.y,loc.z)) then loc=nil end
 if loc and loc.inTruck then start=c+q*vec3(2.1,-8.6,.24) end
 if loc and loc.px and loc.walking then
  local p=vec3(loc.px,loc.py,loc.pz)
  if (p-c):length()<35 then
   start=p
   -- Older walking saves can be on top of the hood or inside the enlarged benches.
   local delta=p-c
   if delta:length()<10 then
    local px,py=delta:dot(q*vec3(1,0,0)),delta:dot(q*vec3(0,1,0))
    local blocked=math.abs(px)<1.18 and math.abs(py)<2.63
    if shadetree_loft130 and shadetree_loft130.inside(c) then
     blocked=blocked or shadetree_loft130.blocked(px,py)
    else
     blocked=blocked or py>3 and py<4.35 and px> -1.76 and px<1.99
      or py>6.05 or px>1.58 and px<3.25 and py>0 and py<2.8
    end
    if blocked then
     start=c+q*vec3(1.38,2.64,.24)
    end
   end
  end
 end
 -- Validate fresh spawns and restored positions against the same footprint.
 if shadetree_loft130 and shadetree_loft130.inside(c) then
  local delta=start-c
  local x,y=delta:dot(q*vec3(1,0,0)),delta:dot(q*vec3(0,1,0))
  if (math.abs(x)<1.44 and math.abs(y)<2.86) or shadetree_loft130.blocked(x,y) then
   start=c+q*vec3(2.35,2.90,.24)
  end
 end
 -- A walking save beside the D15 would occupy its own restore spot.
 -- Start just outside the bay, clear of both the truck and the pallet.
 if shed230 and save.story==10 and loc and loc.truck and
    (loc.inTruck or (start-shadetree_loft130.pickup400(c,q)):length()<4.6) then
  start=c+q*vec3(.35,-15.65,.24)
 end
 step("walk","Unpacking tools and parts",81)
 local look=card.spot=="office" and q or quatFromDir((c-start):normalized(),z)
 if shed230 and card.spot=="office" and not (loc and loc.walking and loc.px) then look=quatFromDir(q*vec3(1,.09,0):normalized(),z) end
 if card.spot=="stand" and not (loc and loc.walking and loc.px) then look=quatFromDir((c+q*vec3(3.972,3.99,.84)-start):normalized(),z) end
 assert(gameplay_walk.setWalkingMode(true,start,look,true),"Could not start walking")
 wait(1)
 local ok,msg,d=W.open800(v,pathHome)
 assert(ok,msg)
 local parked,why=shadetree_tow700.restore800(d,loc,save)
 if parked then
  card.intro=card.intro.." Your D15 is parked outside between the bay doors."
 elseif parked==false then
  card.intro=card.intro.." Your D15 is free. "..tostring(why)..". Use Truck & trailer to bring it out."
 end
 wait(1)
 step("restore","Checking the garage",95)
 wait(.6)
 if loc and not shadetree_career700.truckOnly(d) then
  local p=vec3(loc.x,loc.y,loc.z)
  if (p-c):length()>6 and (p-c):length()<6000 and p.z>-5 and p.z<900 then
   if W.close800() then
    wait(1.6)
    v=scenetree.findObjectById(carId)
    if v then
     spawn.safeTeleport(v,p+z*.2,quatFromDir(vec3(loc.dx,loc.dy,0):normalized(),z),true,nil,false,false,false)
     wait(.5);v:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
     if not loc.walking and not loc.inTruck then be:enterVehicle(0,v) end
    end
   end
  end
  if loc.walking and loc.px then
   local p=vec3(loc.px,loc.py,loc.pz)
   if (p-c):length()>35 and (p-c):length()<6000 and p.z>-5 and p.z<900 then spawn.safeTeleport(be:getPlayerVehicle(0),p+z*.15) end
  end
 end
 ui_menuManager.closeMenu()
 simTimeAuthority.pause(false)
 wait(.6)
 local project=M.project901()
 local ws,loaded=W.state800()
 if project and shadetree_crash410 then
  local current=ws and ws.primary1000 or loaded or d
  shadetree_crash410.restore420(project,current)
  if current and current.vehicle600 and current.vehicle600.damage420 then
   wait(.3)
   if ws and not current.vehicle600.impact410 then shadetree_crash410.scan(ws,project) end
  end
 end
 step("play","Ready")
 if shadetree_crew100 then
  if shadetree_crew100.on() then shadetree_crew100.ready(d)
  -- A session that ended with the power cord still owes this player their cash.
  else shadetree_crew100.wallet(false) end
 end
 if shadetree_learning210 and d then guihooks.trigger("ShadetreeLevel210",shadetree_learning210.level(d)) end
 timer=0;retry=nil
 if not loc then
  -- Beam's walking camera starts level even when the spawn faces down.
  -- Orient it once using the actual grip and settled eye, then leave input alone.
  if card.spot=="stand" and d and d.business and d.business.careerSlot==10 and gameplay_walk.isWalking() and core_camera.getCameraDataById then
   local s=W.input800()
   local player=be:getPlayerVehicle(0)
   local views=player and core_camera.getCameraDataById(player:getID(),core_camera.getContextIdForPlayer(0))
   local cam=views and views.unicycle
   if s and s.transfer and s.transfer.stage=="stand" and cam and cam.pos and cam.rotVec and cam.setCustomData and cam.getPosRot then
    local target=s.centre+s.rot*vec3(3.972,3.99,.84)-cam.pos
    if target:length()<3 then
     local f=target:normalized()
     cam:setCustomData({front=vec3(f.x,f.y,0):normalized(),up=z})
     local pitch=math.deg(math.asin(f.z))
     cam.rotVec.y=180+pitch
     local _,view=cam:getPosRot()
     if (view*vec3(0,1,0)):dot(f)<.999 then cam.rotVec.y=180-pitch end
    end
   end
  end
  local ctl=shadetree_controls800
  local keys=ctl and ctl.labels and ctl.labels()
  if ctl and ctl.help130 then
   card.objective=ctl.help130(card.objective,keys)
   card.tip=ctl.help130(card.tip,keys)
  end
  emit({view="intro",save=save,card=card,keys=keys})
 else emit(nil);tell("Welcome back, "..save.player) end
end
local function start(id)
 setup()
 local home=S.friend(id)
 local c=shadetree_crew100
 if home and not (c and c.on() and c.role()=="guest" and c.garage==home.garage) then
  phase="menu";index("load","That car is in "..home.name.."'s garage. Join them to work on it.");return
 end
 local a,why=S.activate(id)
 if not a then index("load",why);return end
 save=a;phase="starting";schedule(begin)
end
local function guide130(d)
 local w=W.input800 and W.input800()
 local guide=shadetree_story800.guide(d,w and w.data==d and w or nil)
 local ctl=shadetree_controls800
 if guide and ctl and ctl.help130 then
  local keys=ctl.labels()
  guide.tip=ctl.help130(guide.tip,keys)
  guide.objective=ctl.help130(guide.objective,keys)
 end
 return guide
end
function M.pause()
 if phase~="play" then return end
 if ui then M.action("resume");return true end
 pauseSim(true)
 local _,d=W.state800()
 local w=W.input800 and W.input800()
 emit({view="pause",book=w and w.centre and w.rear1000 and true or nil,save=save,guide=guide130(d),saves=S.list(),stories=shadetree_scenarios.payload().rows})
 return true
end
local bin100=extensions and require("stgBin100") or dofile("mod/lua/common/stgBin100.lua")
function M.phone(section)
 if phase~="play" or ui then return end
 local _,d=W.state800()
 local data=shadetree_phone800.payload(d)
 data.road=W.roadInfo()
 local me=gameplay_walk.isWalking() and be:getPlayerVehicle(0)
 local c=W.home800(pathHome)
 local v=M.project901()
 if c and me and (me:getPosition()-c):length()>35 then data.road.ride=true end
 if c and v and (v:getPosition()-c):length()>35 then
  data.road.gps=true
  data.road.back=me and not data.road.ride or false
  local yard=d and d.business and d.business.tow700
  data.road.deck=yard and yard.owned.tiltdeck or false
 end
 local loft=shadetree_loft130 and c and shadetree_loft130.inside(c)
 if d and loft then data.scrap=bin100.quote(d) end
 if shadetree_crash410 then data.damage=shadetree_crash410.status(W.input800(),d) end
 emit({view="phone",section=section,phone=data,guide=guide130(d),save=save})
 return true
end
-- The clipboard: what is off, what you measured, what you wrote.
function M.board()
 if phase~="play" or ui then return end
 local ws,d=W.state800()
 if not d then return end
 pauseSim(true)
 emit({view="board",board=bin100.payload(ws and ws.data or d,ws),save=save})
 return true
end
local exiting
local function goBack(id,why)
 hud("off");phase="exit";task=nil;M.ending=nil
 if shadetree_crew100 then shadetree_crew100.leave() end
 pauseSim(false)
 emit({view="loading",progress=30,text="Closing the garage"})
 W.release800()
 capture=nil;M.camera=nil
 local function finish()
  if not exiting or exiting.finish~=finish then return end
  exiting=nil;S.leave();save=nil;carId=nil;thumb=nil;phase="menu"
  if id then start(id) else index("title",why) end
 end
 exiting={finish=finish,wait=0}
 returnToMainMenu(finish)
end
-- The host closed up. A crew guest has no car of their own here, so they go
-- to the menu. Anyone with their own car keeps it and rolls it to bay 1.
function M.dropped100(kind,why)
 if phase~="play" then return end
 if kind=="crew" then goBack(nil,why)
 elseif kind=="garage" then
  emit({view="loading",progress=20,text="Saving your car"})
  M.ending={why=why,t=0,try=0}
 else W.home800(nil);W.home800(pathHome) end
end
local routes={{379,1656,75},{-573,159,101},{-201,-204,119},{389,1710,75},{-82,-15,120},{-392,169,101},{-697,799,75},{-812,914,75}}
function M.action(a,t)
 setup()
 t=type(t)=="table" and t or {}
 if a=="crew-say" then shadetree_crew100.say(t.s);return
 elseif a=="crew-rules" then shadetree_crew100.setRules(t);return
 elseif a=="crew-browse" then shadetree_crew100.browse(t.on==true);return
 elseif a=="crew-state" then shadetree_crew100.push();return
 elseif a=="crew-stop" then
  local guest=shadetree_crew100.role()=="guest"
  if guest and phase=="play" then M.action("quit");return end
  shadetree_crew100.leave("Garage closed to friends");return
 elseif a=="crew-trade" then shadetree_crew100.trade(t.k);return
 elseif a=="crew-host" then
  if phase=="play" then
   local ok,msg=shadetree_crew100.host(t);if not ok then shadetree_crew100.fail(msg) end
  elseif phase=="menu" then M.host100=t;start(t.id) end
  return
 elseif a=="crew-join" and phase=="menu" then
  t.done=function(ok,why)
   if not ok then
    if phase=="menu" then index("crew",why) end
    return
   end
   if phase~="menu" then return end
   local c=shadetree_crew100
   if c.rules().type=="crew" then
    local d,story=c.guestRecord()
    local id=d and S.guest100(d,story,c.name(1).."'s garage",t.name)
    if id then start(id) else c.leave();index("crew","That garage could not be copied") end
   elseif c.rules().type=="strip" then
    if t.id and t.id~="new" and not S.friend(t.id) then start(t.id) else c.leave();index("crew","Pick a garage of your own to bring") end
   else
    local friend={garage=c.garage,name=c.hostName or "Friend",car=string.format("%x-%x",os.time(),math.random(1,2^30))}
    local id,msg=c.garage and S.lodged(c.garage)
    if not id and c.garage then
     if t.id=="new" then id,msg=S.create({story=5,name=friend.name.."'s garage",player=t.name,friend=friend})
     else id,msg=S.moveIn(t.id,friend,t.name) end
    end
    local home=id and S.friend(id)
    if home and home.car then
     c.fetch(home.car,function(row)
      if phase~="menu" then return end
      if row then S.adopt(id,row) end
      start(id)
     end)
    elseif id then start(id) else c.leave();index("crew",msg or "That garage did not say who it is") end
   end
  end
  local ok,msg=shadetree_crew100.join(t);if not ok then index("crew",msg) end
  return
 end
 if phase=="menu" then
  if a=="back" then phase="off";emit(nil)
  elseif a=="create" then
   local id,msg=S.create(t)
   if id then start(id) else index("title",msg) end
  elseif a=="restore" then
   local ok,msg=S.restore(t.id);index("load",ok and "Previous checkpoint restored" or msg)
  elseif a=="load" then start(t.id) end
 elseif phase=="play" then
  if a=="note100" then
   local ws,d=W.state800()
   local changed
   -- A stand project keeps its last finished state apart. Write the note there too.
   for _,at in pairs({ws and ws.data or d or false,ws and ws.base1000 or false,ws and ws.primary1000 or false}) do
    if at and bin100.note(at,t.t) then changed=true end
   end
   if changed and not W.save800() then tell("Note not saved yet") end
  elseif a=="resume" then local first=ui and ui.view=="intro";pauseSim(false);emit(nil);if first then capture=1.4 end
  elseif a=="book196" then pauseSim(false);emit(nil);W.manual(true)
  elseif a=="guidance" and shadetree_learning210 then
   local s,d=W.state800()
   if not d or not d.business then return end
   local ok,msg=shadetree_learning210.saveChoice(d,s,"help210",t.i,W.save800)
   if not ok then tell(msg) end
   guihooks.trigger("ShadetreeLevel210",shadetree_learning210.level(d))
  elseif a=="route" then
   local c=W.home800(pathHome)
   local v=routes[t.i];local p=t.i==0 and c or v and vec3(v[1],v[2],v[3])
   if shadetree_world700 and shadetree_world700.setRoute then p=shadetree_world700.setRoute(t.i,p) end
   if p then core_groundMarkers.setPath(p);emit(nil);pauseSim(false);tell("GPS destination set") end
  elseif a=="seller" and type(t.i)=="number" and t.i%1==0 and t.i>=1 and t.i<=5 then
   local s,d=W.state800()
   if not s then
    local ok,msg=shadetree_world700.gps(3+t.i)
    tell(msg or "Seller unavailable")
   else
    shadetree_world700.bind(s)
    local walk=gameplay_walk.isWalking()
    local ok,msg=shadetree_world700.buy(d,t.i+(walk and 0 or 5),2)
    tell(msg or "Seller unavailable")
   end
   emit(nil)
  elseif a=="scrap184" and ui and ui.phone and ui.phone.scrap then
   local _,msg=W.haul184()
   emit(nil);pauseSim(false);tell(msg)
  elseif a=="letter184" and ui and ui.phone then
   local ws,d=W.state800()
   d=ws and ws.data or d
   local ok,msg=false,"Letter not found"
   if d and shadetree_career500 then ok,msg=shadetree_career500.buy(d,t.i,6) end
   if ok and not W.save800() then ok,msg=false,"Could not save the letter" end
   emit(nil);pauseSim(false)
   M.phone("messages")
   if msg then tell(msg) end
  elseif a=="photo" then
   emit(nil)
   capture=.35;M.camera=true
  elseif ui and ui.phone and (a=="tow" or a=="ride410" or a=="wreck410" or a=="return410" or a=="frame410") then
   local ticket=ui.phone.road
   local damage=ui.phone.damage
   emit(nil);pauseSim(false)
   if a=="tow" and ticket and ticket.price and not ticket.why then W.roadside(ticket)
   elseif a=="ride410" and ticket.ride then
    local c,q=W.home800(pathHome)
    local me=gameplay_walk.isWalking() and be:getPlayerVehicle(0)
    if not me or not c or (me:getPosition()-c):length()<=35 or shadetree_tow700.busy410() or
     (shadetree_world700.carry400 and shadetree_world700.carry400()) then tell("Step out and set down anything you are holding first.");return end
    local _,d=W.state800()
    local msg=ticket.deck and shadetree_tow700.collect410(d)
    if shadetree_tow700.ride410(me:getID(),c,q) then
     tell(msg or "Back at the shop. Roadside can take you back to the project.")

    else tell("Shop entrance blocked. Try again when clear.") end
   elseif a=="return410" and ticket.back then
    local v=M.project901()
    local me=gameplay_walk.isWalking() and be:getPlayerVehicle(0)
    local c=W.home800(pathHome)
    if not me or not c or not v or v:getVelocity():length()>.25 or (me:getPosition()-c):length()>35
     or shadetree_tow700.busy410() or (shadetree_world700.carry400 and shadetree_world700.carry400()) then tell("Step outside empty-handed and stop the project first.");return end
    local f=v:getDirectionVector()
    local right=vec3(f.y,-f.x,0)
    if right:length()<.3 then right=vec3(1,0,0) end
    spawn.safeTeleport(me,v:getPosition()+right:normalized()*2.6+vec3(0,0,.4))
   elseif a=="wreck410" and ticket.gps then
    local car=M.project901()
    if car then core_groundMarkers.setPath(car:getPosition());tell("Route to the project set") end
   elseif a=="frame410" and damage and (damage.survey or damage.rows) then
    local ws,d=W.state800()
    local quote,picks,want=0,{},{}
    for _,id in ipairs(type(t.list)=="table" and t.list or {}) do want[id]=true end
    for _,row in ipairs(damage.rows or {}) do
     if want[row.id] and row.price then picks[#picks+1]=row.id;quote=quote+row.price end
    end
    local ok,msg,measured=shadetree_crash410.hire(ws,d,quote,W.save800,picks)
    -- The measurement ends on the price list, not on a closed phone.
    if ok and measured then M.phone("tow") else tell(msg) end
   end
  elseif a=="save" then
   emit(nil);pauseSim(false);capture=.25
  elseif a=="quit" or a=="load" then
   -- Leave first, so the save holds this player's own money again.
   if shadetree_crew100 and shadetree_crew100.role()=="guest" then
    shadetree_crew100.leave()
    if phase~="play" then return end
    if M.ending then M.ending.id=a=="load" and t.id or nil;M.ending.why=nil;return end
   end
   saveProject(false,function(ok,msg)
    if not ok then tell(msg);return end
    goBack(a=="load" and t.id or nil)
   end)
  elseif a=="recover" then
   local v=scenetree.findObjectById(carId)
   if not v or W.input800() or v:getVelocity():length()>.5 then tell("Stop outside the workshop to recover");return end
   local c,q=W.home800(pathHome)
   if not c then return end
   pauseSim(false);emit(nil);c=W.spot100(carId);spawn.safeTeleport(v,c+vec3(0,0,.2),q,nil,nil,false,true,false)
   v:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
   tell("Project recovered at the garage")
  end
 end
end
function M.status()return phase end
function M.onUpdate(dt,sim)
 if exiting then
  exiting.wait=exiting.wait+dt
  if exiting.wait>8 and (getMissionFilename() or "")=="" then exiting.finish() end
  return
 end
 if task then
  elapsed=elapsed+dt;delay=delay-dt
  if delay>0 and elapsed<220 then return end
  local ok,d=coroutine.resume(task)
  if not ok or elapsed>=220 then
   local msg="Load interrupted. "..tostring(d)
   log("E","Shadetree800",msg)
   task=nil
   if shadetree_crew100 then shadetree_crew100.leave() end
   if (getMissionFilename() or "")~="" then goBack(nil,msg)
   else S.leave();phase="menu";index("title",msg) end
  elseif coroutine.status(task)=="dead" then task=nil else delay=d or .1 end
 elseif phase=="play" then
  pollSave(dt)
  local x=M.ending
  if x then
   x.t=x.t+dt;x.try=x.try-dt
   local function out() if M.ending==x then M.ending=nil;goBack(x.id,x.why) end end
   if x.t>12 then x.why="The host's garage closed. Your last save there is safe.";out();return end
   if x.try<=0 and not saving then x.try=1.5;saveProject(false,function(ok) if ok then out() end end) end
   return
  end
  if phase~="play" then return end
  hud(gameplay_walk.isWalking() and "foot" or "drive")
  if capture then
   capture=capture-dt
   if capture<=0 then
    capture=nil
    if M.camera then
      M.camera=nil
      require("screenshot").createScreenshotTracked({filename="screenshots/shadetree_"..os.time()..".jpg",writeJPG=true,superSampling=1})
      tell("Photo saved to Screenshots")
      return
    end
    snapshot()
    saveProject(false)
   end
  end
  if not ui then
   if sim and sim>0 and shadetree_coach600 and shadetree_coach600.road350 and carId and be:getPlayerVehicleID(0)==bound() then
    local _,d,id=W.state800()
    local v=id==bound() and M.project901()
    local speed=v and v:getVelocity():length() or 0
    if speed>3 then
     local msg,turned=shadetree_coach600.road350(d,math.min(sim,.25)*speed)
     if turned then W.autoSave800() end
     if msg then
      tell(msg)
      if shadetree_systems then shadetree_systems.sound("metal",.16,.82) end
     end
    end
   end
   if retry then retry=retry-dt end
   if S.tick(dt) or retry and retry<=0 then
    saveProject(true)
   end
   timer=timer-dt
   if timer<=0 then
    timer=1.2
    local _,d=W.state800()
    if d then local msg=shadetree_phone800.notify(d);if msg then tell(msg) end end
   end
  end
 end
end
function M.onClientEndMission()
 saving=nil
 hud("off")
 if phase~="exit" and save then
  if phase=="play" then
   local called,ok=pcall(store,true)
   if not called or not ok then pcall(S.checkpoint,nil,thumb) end
  end
  if shadetree_crew100 then shadetree_crew100.leave() end
  task=nil;pcall(W.release800);pauseSim(false);emit(nil);phase="off";S.leave();thumb=nil;save=nil;carId=nil;capture=nil;M.camera=nil
 end
end
return M
