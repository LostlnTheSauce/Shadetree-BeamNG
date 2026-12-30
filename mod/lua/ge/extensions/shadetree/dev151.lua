-- Redline developer console. No persisted switches, free-form commands or network writes.
local M={}
local W=require("stgDevWear151")
local L=require("stgDevLab151")
local function defaults()
 return {wear=1,cool=1,drain=1,fuel=1,payout=1,price=1,fast=false,instant=false,aim=false,ray=false,volume=false,impact=false,cash=false,visit=true}
end
local limits={wear=100,cool=5,drain=10,fuel=10,payout=5,price=3}
local opt=defaults()
local garage,opened,watch,armed,tab,serial,hidden
local logbook,pins,cache,live,previous={},{},{},{},{}
local elapsed,age,link,history=0,0,0,0
local baseline,choices,report
local function number(v,lo,hi) return type(v)=="number" and v>=lo and v<=hi end
local function round(v) if number(v,-1e9,1e9) then return math.floor(v*1000+.5)/1000 end end
local function emit(v) guihooks.trigger("ShadetreeLab151",v) end
local function state()
 local mode=shadetree_mode800
 if not mode or not mode.active() or shadetree_crew100 and shadetree_crew100.on() then return end
 local a=shadetree_saves800.current()
 if not a or a.friend or a.id=="mp" then return end
 local s,d,id,panel=shadetree_workshop.state800()
 if d and d.business then return a,s,d,id,panel end
end
local function base(d,id)
 if not id or d.serial==id then return d end
 for _,e in ipairs(d.rack or {}) do if e.serial==id then return e end end
end
local function event(msg)
 if hidden then return end
 table.insert(logbook,1,{at=os.date("%H:%M:%S"),msg=msg})
 if #logbook>100 then table.remove(logbook) end
end
local function vehicle()
 return shadetree_mode800 and shadetree_mode800.project901()
end
local function send(v,on)
 if v then v:queueLuaCommand(string.format("if stgCarb and stgCarb.lab151 then stgCarb.lab151(%g,%g,%g);stgCarb.watch151=%s end",opt.wear,opt.cool,opt.drain,tostring(not not on))) end
end
local function monitor() return opened or next(pins)~=nil or watch~=nil end
function M.opened() return opened==true end
function M.fast() return opt.fast end
function M.wear() return opt.wear end
function M.fuel() return opt.fuel end
function M.setting(key) return opt[key] end
function M.sample(id,s,nm,lambda,alt,pump,wheel,ratio,throttle)
 if not monitor() or not garage then return end
 local v=vehicle()
 if not v or id~=v:getID() then return end
 live={id=s,nm=nm,lambda=lambda,alt=alt,pump=pump,wheel=wheel,ratio=ratio,throttle=throttle};age=0
end
local function telemetry(d,s)
 local v=vehicle()
 local r=shadetree_workshop.lastVitals()
 local t={oil=round(d.bottom.oil),coolant=round(d.bottom.coolant),fuel=round(d.business.fuel210 and d.business.fuel210.liters),
 charge=round(d.systems and d.systems.charge),spark=d.spark.timing,objects=0}
 if s then for _ in pairs(s.objects or {}) do t.objects=t.objects+1 end end
 if cache.scale and v and cache.scale.id==v:getID() then t.mass=cache.scale.kg end
 if v then t.mph=round(v:getVelocity():length()/.44704) end
 if r and r.id==d.serial and d.service.stage=="vehicle" and not (s and s.primary1000) then
  for _,k in ipairs({"rpm","psi","oilTemp","coolantTemp","volts","fuelPsi"}) do t[k]=round(r[k]) end
  if r.native170 then
   for _,k in ipairs({"oilPct","coolantPct","oilLoss","coolantLoss"}) do t[k]=round(r.native170[k]) end
  end
  if live.id==d.serial and age<1 then
   t.throttle=round(live.throttle*100)
   t.torque=round(live.nm)
   t.hp=round(live.nm*r.rpm/7120.91)
   if live.lambda>0 then t.lambda=round(live.lambda);t.afr=round(live.lambda*14.7) end
   if live.pump>=0 then t.pump=round((1-live.pump)*100) end
   if live.alt>=0 then t.alt=round((1-live.alt)*100) end
   t.gear=round(live.ratio);t.wheel=round(live.wheel/.44704)
   if t.mph and t.mph>3 then t.slip=round(100*(math.abs(t.wheel)/t.mph-1)) end
   local drive=shadetree_chassis.driveline(d)
   if drive and drive.final then t.wheelTorque=round(live.nm*live.ratio*drive.final) end
  end
 elseif s and s.live062 and type(s.live062)=="table" then t.rpm=round(s.live062.rpm) end
 return t
end
local function info(d,s)
 local result={targets={}}
 if not s or not core_camera then return result end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local hit=shadetree_direct1000.pick(s,eye,f)
 if hit then
  result.target=table.concat({tostring(hit.kind),tostring(hit.id),tostring(hit.label or hit.title or "")}," / ")
  result.step=hit.level;result.range=round(hit.distance)
 end
 local a=result.targets
 for _,p in ipairs({{"serviceTargets",.04},{"sparkTargets",.049},{"bottomTargets",.032},{"surgeryTargets",.029},{"maintenanceTargets",.052}}) do
  for k,v in pairs(s[p[1]] or {}) do
   if v.x then
    local rel=v-eye;local z=rel:dot(f)
    if z>0 and z<2.6 and (rel-f*z):length()<.12 then
     a[#a+1]={name=tostring(k),range=round(z),offset=round((rel-f*z):length()),radius=p[2],x=v.x,y=v.y,z=v.z}
    end
   end
  end
 end
 table.sort(a,function(x,y)return x.offset<y.offset end)
 return result
end
local function check(d,s)
 local _,_,why=shadetree_assembly.fault(d)
 local p=info(d,s)
 p.reason=why or s and s.reason
 p.hardware=L.hardware(d)
 p.loose={}
 for id,x in pairs(d.bay1000 and d.bay1000.items or {}) do
  if not (x.trunk170 or x.road170) then
   p.loose[#p.loose+1]={id=id,name=x.label or x.model,x=round(x.x),y=round(x.y),z=round(x.z)}
  end
 end
 table.sort(p.loose,function(a,b)return a.id<b.id end)
 return p
end
local function curve(d)
 local ok,r=pcall(shadetree_lab130.view,d)
 local e=ok and r.engine[1]
 return e and e.points or {},ok and r.reason or nil
end
local function readRuns()
 local r=FS:fileExists("settings/shadetree_runs_v1.json") and jsonReadFile("settings/shadetree_runs_v1.json")
 return r and r.runs or {}
end
local function track(d)
 local c=d.business.car500 or shadetree_undercar.new()
 local t={ratio=c.ratio,box=c.gearbox,wheels=c.wheels,drive=shadetree_chassis.driveline(d),armed=shadetree_timer.active()}
 local runs=readRuns()
 t.run=runs[#runs]
 t.points,t.why=curve(d)
 local spec=shadetree_dyno.spec(d)
 t.cr=round(spec.cr);t.ci=round(spec.ci)
 return t
end
local function watchWear(d,rows,dt)
 if previous.serial~=d.serial then previous={serial=d.serial} end
 local max,name=0
 for _,r in ipairs(rows) do
  local old=previous[r.id]
  if old and old<r.v then
   local diff=r.v-old
   if diff>max then max,name=diff,r.name end
   r.rate=round(diff/math.max(.01,dt))
   for _,boundary in ipairs({20,44,60,80,100}) do
    if old<boundary and r.v>=boundary then event(r.name.." passed "..boundary.."% wear") end
   end
  end
  previous[r.id]=r.v
 end
 return round(max/math.max(.01,dt)),name
end
-- Only compare readings for the actual project engine. An engine on the
-- stand can share the shop and its ledger without owning the car's damage.
local function damage170(d,s)
 local C=shadetree_crash410
 local data={zones={},links={},wear={}}
 if s and s.primary1000 then data.unavailable="Return to the project car to inspect its collision record.";return data end
 if not C or not C.report170 then data.unavailable="Collision data unavailable";return data end
 data.zones=C.report170(d)
 local seal={tostring(d.serial)}
 for _,z in ipairs(data.zones) do
  seal[#seal+1]=table.concat({z.key,z.severity,z.broken,z.bent},".")
 end
 data.signature=table.concat(seal,"/")
 data.shop=s and s.data==d and not (s.primary1000 or s.road170 or s.truck700 or s.transfer) or false
 local v=shadetree_workshop.lastVitals()
 if v and v.id==d.serial and d.service.stage=="vehicle" then data.native=v.native170 end
 local oil,cool=C.leaks170(d)
 data.oilLeak=round(oil*100)
 data.coolantLeak=round(cool*100)
 data.oil=round(d.bottom.oil*20)
 data.coolant=round(d.bottom.coolant)
 data.mounts=d.service.mounts
 local y=d.systems
 for _,q in ipairs({{"upperHose","Upper hose"},{"lowerHose","Lower hose"},{"positive","Positive cable"},{"ground","Ground strap"},{"starterCable","Starter cable"},{"chargeCable","Alternator lead"},{"feed","Fuel inlet"}}) do
  if y and y.links[q[1]]==false then data.links[#data.links+1]=q[2] end
 end
 if d.service.links and d.service.links.harness==false or d.links and d.links.harness==false then data.links[#data.links+1]="Harness" end
 for _,q in ipairs({{"fuel","Fuel line"},{"throttle","Throttle cable"},{"vacuum","Vacuum line"}}) do
  if d.links and d.links[q[1]]==false then data.links[#data.links+1]=q[2] end
 end
 local cool=shadetree_systems and shadetree_systems.cool550
 if cool and y then
  for _,k in ipairs({"radiator","upperHose","lowerHose","panSeal"}) do
   if k=="radiator" and y.fitted.radiator>0 or y.links[k] or k=="panSeal" and d.bottom.panSeal then data.wear[k]=round(cool.wear(d,k)) end
  end
 end
 return data
end
local function publish(full,msg,ok,dt)
 local a,s,d=state()
 if not a or garage~=a then return end
 local v={show=opened or false,armed=armed or false,name=a.name,slot=a.id,serial=d.serial,stage=d.service.stage,tab=tab,
  time=shadetree_clock600.label(d),cash=d.business.cash,rep=d.business.rep500 or 0,opts=opt,hidden=hidden~=nil,msg=msg,ok=ok,pins=pins,clock=d.business.time600 and d.business.time600.pace,
  sky=shadetree_clock600.preview151}
 local target=base(d,serial) or d
 serial=target.serial;v.target=serial
 if watch and not hidden then
  local tracked=base(d,watch.serial)
  if tracked and (history>=.5 or full or watch.v==nil) then
   history=0
   local _,k=W.list(tracked)
   local row=k[watch.key]
   watch.v=row and not row.off and row.v or false
  end
  v.watch={key=watch.key,serial=watch.serial,name=watch.name,v=tracked and watch.v or false}
 end
 v.engine=target.projectName or "Barstow 353"
 v.t=telemetry(d,s)
 if not hidden then
  if opened and (tab=="inspect" or tab=="events" or tab=="fault") then
   v.rows=W.list(target)
   v.t.rate,v.ratePart=watchWear(target,v.rows,dt or .33)
  end
  if opened and tab=="data" then
   v.cyl={}
   for i=1,8 do v.cyl[i]=shadetree_health.diagnostic(d,i) end
  end
  if opened and tab=="debug" then v.debug=check(d,s) end
  if opened and tab=="damage" then
   local x=damage170(d,s)
   if cache.seal~=x.signature or cache.car~=d then
    cache.seal=x.signature;cache.car=d;cache.revision=(cache.revision or 0)+1
   end
   x.revision=cache.revision;x.signature=nil
   v.damage=x
  end
  if opened and tab=="events" then v.history=logbook end
  if opt.aim and not opened then v.aim=info(d,s) end
 end
 if opened then
  v.engines={{id=d.serial,name=(s and s.primary1000 and "Stand" or "Current").."  #"..d.serial}}
  for _,e in ipairs(d.rack or {}) do v.engines[#v.engines+1]={id=e.serial,name="#"..e.serial.."  "..e.projectName} end
  if full then
   v.full=true;v.options=L.options()
   if tab=="save" then v.snaps=shadetree_saves800.snapshots151() end
   if tab=="parts" then
    v.catalog=L.catalog(d)
    local success,stock=pcall(shadetree_desk500.market,d)
    if success then
     for _,r in ipairs(stock) do
      if (r.original151 or r.price or 0)>0 and r.action~="Locked" then v.catalog[#v.catalog+1]={id="m"..r.source..":"..r.slot,name=r.name,type="Store"} end
     end
    end
   end
   if tab=="career" then
    v.jobs={}
    for _,j in ipairs(d.business.career500 and d.business.career500.jobs or {}) do v.jobs[#v.jobs+1]=j.serial end
   end
   if tab=="race" or tab=="build" then
    v.track=track(d);v.base=baseline;v.preview=choices
   end
   if tab=="fault" then v.revealed=report end
  end
 end
 emit(v)
end
function M.close()
 opened=false
 if setCEFTyping then setCEFTyping(false) end
 emit(false)
 if garage then send(vehicle(),monitor()) end
end
local function reset()
 if cache.fog and core_environment then core_environment.setFogDensity(cache.fog) end
 opt=defaults()
 if garage then M.close();send(vehicle(),false) end
 watch,garage,armed,serial,hidden,report,choices,baseline=nil,nil,nil,nil,nil,nil,nil,nil
 if shadetree_clock600 then shadetree_clock600.preview151=nil end
 live,cache,pins,logbook,previous={},{},{},{},{}
end
M.onClientEndMission=reset
M.onExtensionUnloaded=reset
local function safePublish(...)
 local ok,err=pcall(publish,...)
 if not ok then log("E","Shadetree151",tostring(err));M.close() end
end
function M.toggle()
 if opened then M.close();return end
 local a,s,d,id,panel=state()
 if not a then require("stgSay193").say("Open a single-player Shadetree garage first",4,"lab151");return end
 if panel or shadetree_mode800.busy() or s and (s.tools or s.computer or s.supplies) then require("stgSay193").say("Close the current panel first",3,"lab151");return end
 if a~=garage then reset();garage=a;tab="inspect";event("Watching "..a.name) end
 opened=true
 if hidden then tab="fault" end
 send(vehicle(),true)
 safePublish(true)
end
local tabs={inspect=true,damage=true,fault=true,data=true,build=true,race=true,parts=true,career=true,world=true,sim=true,debug=true,events=true,save=true}
local function snapshot(name)
 if not shadetree_workshop.autoSave800() then return false,"Set tools down and let the garage settle first" end
 return shadetree_saves800.snapshot151(name)
end
local function int(n,max) return number(n,0,max) and n%1==0 end
local function action(cmd,key,n,title)
 if cmd=="close" then M.close();return true end
 local a,s,d,id=state()
 if not opened or not a or a~=garage then return false,"Garage closed" end
 if type(key)~="string" or #key>96 or not number(n,-1e8,1e8) or type(title)~="string" or #title>48 then return false,"Invalid control value" end
 local e=base(d,serial)
 if cmd=="tab" and tabs[key] then
  if hidden and (key=="inspect" or key=="damage" or key=="debug" or key=="events" or key=="data") then return false,"Reveal or end the blind test first" end
  tab=key;return true
 end
 if cmd=="engine" and base(d,n) then serial=n;return true end
 if cmd=="pin" and not hidden and key:match("^%w+$") then
  pins[key]=not pins[key] or nil
  return true,pins[key] and "Pinned to driving overlay" or "Pin removed"
 end
 if cmd=="watch" and not hidden and e then
  local _,k=W.list(e)
  if not k[key] or k[key].off then return false,"Part no longer fitted" end
  if watch and watch.serial==e.serial and watch.key==key then watch=nil;return true,"Wear pin removed" end
  watch={serial=e.serial,key=key,name=k[key].name}
  return true,"Pinned wear to the driving overlay"
 end
 if cmd=="unpin" then watch=nil;pins={};return true,"Pins cleared" end
 if cmd=="day" and int(n,1440) then
  local m
  if n<1440 then m=n end
  shadetree_clock600.daylight151(d,m)
  return true,m and "Daylight locked. Career clock unchanged." or "Following the workshop clock"
 end
 if cmd=="lamp" and s and gameplay_walk.isWalking() then return shadetree_controls800.lamp151(),"Headlamp switched" end
 if cmd=="weather" then
  if not core_environment or not core_environment.setFogDensity then return false,"Map does not expose fog control" end
  if not number(n,0,1) then return false,"Choose a fog level" end
  cache.fog=cache.fog or (core_environment.getFogDensity and core_environment.getFogDensity())
  if not cache.fog then return false,"Could not read map fog" end
  core_environment.setFogDensity(n==0 and cache.fog or n*.01)
  return true,"Map visibility updated"
 end
 if cmd=="lock" then opt=defaults();armed=false;send(vehicle(),true);return true,"Changes locked. Session modifiers reset." end
 if cmd=="unlock" then
  if armed then return true end
  local ok,msg=snapshot(false)
  if not ok then return false,msg end
  armed=true;event("Automatic pre-edit snapshot verified")
  return true,"Backup verified. Edits now affect "..a.name
 end
 local SV=shadetree_saves800
 if cmd=="snap" then return snapshot(title~="" and title or os.date("Garage %H-%M-%S")) end
 if cmd=="fork" or cmd=="restore" then
  if cmd=="fork" and not shadetree_workshop.autoSave800() then return false,"Set parts down first" end
  return SV.fork151(cmd=="restore" and n or nil,title~="" and title or ("Lab "..a.id.." "..os.date("%H-%M-%S")))
 end
 if cmd=="export" and not hidden then
  local path="settings/shadetree_lab151_report_"..a.id..".json"
  local out={clock=shadetree_clock600.label(d),telemetry=telemetry(d,s),damage=damage170(d,s),wear=W.list(d),debug=check(d,s),events=logbook,track=track(d)}
  local ok=jsonWriteFile(path,out,true)
  return ok~=false and FS:fileExists(path),path
 end
 if cmd=="clear" then logbook={};return true,"Log cleared" end
 if cmd=="baseline" then baseline=track(d);return true,"Session baseline saved" end
 if cmd=="preview" or cmd=="build" then
  local x=L.build(key)
  if not x then return false,"Select a compatible carburetor, intake and driveline" end
  if cmd=="build" then return SV.fork151(nil,title~="" and title or ("Test 353 · "..os.date("%H-%M-%S")),x,6) end
  choices=track(x)
  return true,"Calculated from the selected components"
 end
 if cmd=="scale" and vehicle() then
  local v=vehicle()
  cache.scale={id=v:getID()}
  shadetree_scale160.request(v,cache.scale)
  return true,"Request sent to the vehicle"
 end
 if cmd=="unstick" and s then return shadetree_posture155.unstick(s) end
 if cmd=="timer" then
  local v=vehicle()
  if not v or v~=be:getPlayerVehicle(0) or v:getVelocity():length()>.4 then return false,"Stop in the driver seat first" end
  if shadetree_timer.active() then shadetree_timer.cancel();return true,"Timer cancelled" end
  return shadetree_timer.arm(v:getID(),"Lab #"..d.serial),"Roll past 1 mph to start"
 end
 if cmd=="reveal" and hidden then
  report=hidden;hidden=nil;previous={};event("Blind test revealed")
  return true,"Findings unsealed"
 end
 if cmd=="reset" then opt=defaults();send(vehicle(),true);return true,"Session modifiers reset" end
 if cmd=="option" and (key=="ray" or key=="aim" or key=="volume" or key=="impact") and not hidden then opt[key]=not opt[key];return true end
 if not armed then return false,"Unlock edits first. A verified snapshot is created automatically." end
 if cmd=="option" then
  if limits[key] and number(n,0,limits[key]) then opt[key]=n
  elseif key=="fast" or key=="cash" or key=="instant" or key=="visit" then opt[key]=not opt[key]
  else return false,"Out of range" end
  send(vehicle(),true);event(key.." → "..tostring(opt[key]))
  return true,"Session modifier applied"
 end
 if cmd=="visit" then
  if not opt.visit then return false,"Turn the preview on first" end
  return shadetree_workshop.visit184(key)
 end
 if cmd=="stage" and (n==1 or n==2) then
  local v=vehicle()
  if not v or v:getID()~=be:getPlayerVehicleID(0) or v:getVelocity():length()>.4 or s then return false,"Leave the garage and stop in the project car first" end
  local lane=shadetree_strip.stage151(n)
  if not lane then return false,"Alder timing beams unavailable" end
  shadetree_timer.cancel()
  spawn.safeTeleport(v,lane.origin-lane.f*16+vec3(0,0,.35),quatFromDir(lane.f,vec3(0,0,1)),true,nil,false,false,false)
  return true,"At Alder · lane "..n
 end
 if not e then return false,"Reopen the panel to refresh the engine" end
 if not shadetree_workshop.autoSave800() then return false,"Set parts down and let the garage settle first" end
 local randomResult,restoreFlags
 local ok,msg=shadetree_workshop.devEdit151(function(d,S)
  local b=d.business
  if cmd=="collision" then
   if hidden or tab~="damage" or not S or S.data~=d or S.primary1000 or cache.car~=d then return false,"Open collision tools at the project car in your workshop" end
   local report=damage170(d,S)
   if not report.shop or n~=cache.revision or not report.signature or cache.seal~=report.signature then return false,"Collision record changed. Review it again." end
   for _,z in ipairs(report.zones) do
    if (key=="all" or key==z.key) and (z.severity>0 or z.broken>0 or z.bent>0) then
     local before,coach,visual=S.refinish410,S.coachChanged,S.visualChange
     restoreFlags=function() S.refinish410,S.coachChanged,S.visualChange=before,coach,visual end
     return shadetree_crash410.repair170(d,key)
    end
   end
   return false,"Choose a damaged zone"
  elseif cmd=="bolt" and not hidden then return L.loosen(d,key)
  elseif cmd=="recover" and S and not S.primary1000 then
   local bay=d.bay1000
   local id=bay.items[key] and key or tonumber(key)
   local x=bay.items[id]
   if not x or x.trunk170 or x.road170 or x.haul390 or x.chest095 or x.order or x.box or x.parcel or not x.sleep then return false,"Choose a stationary loose part" end
   if not shadetree_bay1000.recover120(bay,x,id) then return false,"No shelf or floor space" end
   x.rx,x.ry,x.rz=x.x,x.y,x.z
   return true,"Moved to the back shelves or adjacent floor"
  elseif cmd=="milestones" and b.service600 then b.service600.goals={};return true,"Service milestone claims reset"
  elseif cmd=="wear" or cmd=="batch" or cmd=="blind" then
   if hidden or not number(n,0,100) then return false,"Reveal active test first" end
   local rows,lookup=W.list(e,true)
   if cmd=="wear" then
    local r=lookup[key]
    if not r or r.off then return false,"Select a fitted component or a loose unit" end
    r.set(n);W.bump(e)
    return true,r.name.." set to "..n.."%"
   elseif cmd=="batch" then
    if key=="random" and not number(tonumber(title),n,100) then return false,"Check wear range" end
    local changed=0
    for _,r in ipairs(rows) do
     if not r.off and (r.g==key or (key=="all" or key=="random") and r.g~="Loose parts" and r.g~="Bay 2" and r.g~="Tray") then
      r.set(key=="random" and math.floor(n+math.random()*(tonumber(title)-n)+.5) or n)
      changed=changed+1
     end
    end
    if changed==0 then return false,"No parts matched" end
    if key=="all" and n==0 and e.health then e.health.warp097=nil;e.bottom.fold096=nil end
    W.bump(e);return true,"Updated "..changed.." wear records"
   else
    local pool={}
    local modes={Engine={"h","l","s","p"},Electrical={"battery","ground","positive","auxBelt"},Cooling={"pump","radiator","thermostat","upperHose","lowerHose","belt"},Chassis={"run","tire","clutchWear"},Fuel={"carb","clog"}}
    for _,r in ipairs(rows) do
     local prefix=r.id:match("^%a+")
     for kind,set in pairs(modes) do if key==kind or key=="Any" then
      for _,q in ipairs(set) do
       if not r.off and (prefix==q or r.id==q or q=="run" and prefix:sub(1,3)=="run" or q=="carb" and prefix:sub(1,4)=="carb") and r.v<40 then
        pool[#pool+1]=r
       end
      end
     end end
    end
    local severity=({Easy=99,Normal=84,Hard=66,Nightmare=55})[title]
    if not severity or not int(n,5) or n<1 or n>#pool then return false,"Choose fewer faults or a wider system" end
    randomResult={}
    for i=1,n do
     local r=table.remove(pool,math.random(#pool))
     r.set(severity);randomResult[i]=r.name.." · "..severity.."%"
    end
    W.bump(e)
    return true,"Test started"
   end
  elseif cmd=="fluid" and number(n,0,key=="oil" and 5 or 100) and (key=="oil" or key=="coolant") then
   d.bottom[key]=n;W.bump(d);return true,"Fluid level set"
  elseif cmd=="balance" and int(n,99999999) and (key=="cash" or key=="rep500") then b[key]=n;return true,"Ledger updated"
  elseif cmd=="kits" then return shadetree_garage290.kits151(d)
  elseif cmd=="roll" then
   if key=="service" then return shadetree_service600.lab151(d,"roll") end
   if key=="yard" then return shadetree_salvage700.lab151(d) end
   if key=="market" then return shadetree_ownership600.lab151(d) end
   return shadetree_career500.lab151(d,key)
  elseif cmd=="job" and (key=="finish" or key=="cancel") then
   if n==0 then return shadetree_service600.lab151(d,key) end
   return shadetree_career500.lab151(d,key,n)
  elseif cmd=="skip" and number(n,0,168) then return shadetree_clock600.skip(d,n)
  elseif cmd=="pace" and int(n,2) then
   b.time600=b.time600 or {minute=shadetree_clock600.minutes(d)}
   b.time600.pace=n;return true,"Clock speed updated"
  elseif cmd=="ship" then return L.deliver(d,S)
  elseif cmd=="spawn" and number(n,0,100) then
   if key:sub(1,1)=="m" then
    if not S or S.primary1000 then return false,"Open the main garage first" end
    for _,r in ipairs(shadetree_desk500.market(d)) do
     if key=="m"..r.source..":"..r.slot and (r.original151 or r.price or 0)>0 then
      local cash=b.cash;b.cash=math.max(1000000,cash)
      local count=d.delivery170 and #d.delivery170.orders or 0
      local yes,result=shadetree_desk500.order(d,r)
      b.cash=cash
      if not yes then return false,result end
      if d.delivery170 and #d.delivery170.orders>count then return L.deliver(d,S,d.delivery170.orders[#d.delivery170.orders]) end
      return true,result
     end
    end
    return false,"Listing has changed"
   end
   return L.spawn(d,S,key,n)
  end
  return false,"Unknown developer action"
 end)
 if not ok and restoreFlags then restoreFlags() end
 if ok then
  if randomResult then hidden=randomResult;report=nil;opt.ray=false;opt.volume=false;opt.aim=false;opt.impact=false;watch=nil;pins={};M.close()
  else event(msg or cmd) end
 end
 return ok,msg
end
function M.cmd(cmd,key,n,title)
 local ok,done,msg=pcall(action,cmd,key or "",n or 0,title or "")
 if not ok then log("E","Shadetree151",tostring(done));msg="Action unavailable in this state";done=false end
 if opened then safePublish(true,msg,done) end
 return ok and done,msg
end
local function drawImpact(s,d)
 local c=shadetree_crash410
 local car=vehicle()
 if not car or not s.centre or s.road170 or s.truck700 or s.primary1000 or not c or not c.report170 or car:getID()~=s.id then return end
 local q=quatFromDir(car:getDirectionVector(),car:getDirectionVectorUp())
 local hubs=shadetree_chassis.hubs(s)
 local origin=#hubs==4 and (hubs[1]+hubs[2])*.5-q*vec3(0,1.38,.3) or s.centre
 if not cache.markers or cache.markerCar~=d or elapsed>=.32 then cache.markers=c.report170(d);cache.markerCar=d end
 for _,z in ipairs(cache.markers) do
  local a=z.pos
  if a and z.severity>0 then
   local at=origin+q*vec3(a[1],a[2],a[3])
   local color=ColorF(1,z.severity>65 and .25 or .7,.16,.9)
   debugDrawer:drawSphere(at,.035+z.severity*.0006,color)
   debugDrawer:drawTextAdvanced(at+vec3(0,0,.11),z.name.."  "..z.severity.."%",color,true,false,ColorI(10,20,24,217))
  end
 end
end
local function draw(s,d)
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 if opt.ray then debugDrawer:drawLine(eye+f*.2+vec3(0,0,-.06),eye+f*2,ColorF(1,.58,.17,1)) end
 if opt.volume then
  for _,x in ipairs(info(d,s).targets) do debugDrawer:drawSphere(vec3(x.x,x.y,x.z),x.radius,ColorF(.22,.87,.78,.3)) end
 end
end
function M.onUpdate(dt)
 if not garage then return end
 local a,s,d=state()
 if garage~=a then reset();return end
 elapsed=elapsed+dt;link=link+dt;age=age+dt;history=history+dt
 if link>=1 then
  link=0
  if monitor() or opt.wear~=1 or opt.cool~=1 or opt.drain~=1 then send(vehicle(),monitor()) end
  if not hidden then
   if not opened or (tab~="inspect" and tab~="fault" and tab~="events") then watchWear(base(d,serial) or d,W.list(base(d,serial) or d),1) end
   local r=shadetree_workshop.lastVitals()
   if r and r.id==d.serial then
    for k,text in pairs({oilTemp="Oil above 260 °F",coolantTemp="Coolant above 225 °F",psi="Low oil pressure",volts="Low voltage"}) do
     local bad=r[k] and r.rpm>650 and (k=="psi" and r[k]<10 or k=="volts" and r[k]<12 or k=="coolantTemp" and r[k]>225 or k=="oilTemp" and r[k]>260)
     if bad and not cache[k] then event(text.." at "..math.floor(r.rpm).." rpm") end
     cache[k]=bad
    end
   end
  end
 end
 if opt.impact and not opened and not hidden and s and not pcall(drawImpact,s,d) then opt.impact=false end
 if (opt.ray or opt.volume) and s and not opened then
  if not pcall(draw,s,d) then opt.ray=false;opt.volume=false end
 end
 if elapsed>=.32 and (monitor() or opt.aim) then
  local dt=elapsed;elapsed=0
  safePublish(false,nil,true,dt)
 end
end
return M
