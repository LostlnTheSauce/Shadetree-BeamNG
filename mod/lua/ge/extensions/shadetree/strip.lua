-- Opt-in solo passes at Alder. Reads lane geometry directly from the map.
-- No vehicle or level writes. The HUD tree uses simulation time.
local M={}
local path="settings/shadetree_alder_v1.json"
local lanes,session,history,pb,blocked,label,refresh
local function finite(x,n) return type(x)=="number" and x>=0 and x<=n end
local function valid(t)
 if type(t)~="table" or not finite(t.rt,20) or not finite(t.quarter,90) or t.quarter<=0 then return false end
 return finite(t.feet60,90) and finite(t.eighth,90) and t.feet60>0 and t.feet60<t.eighth and t.eighth<t.quarter and
  finite(t.eighthSpeed,600) and finite(t.quarterSpeed,600) and type(t.build)=="string" and type(t.date)=="string" and
  (t.lane=="Right" or t.lane=="Left")
end
function M.history()
 if history then return history,pb end
 history={}
 local ok,data=pcall(jsonReadFile,path)
 if ok and type(data)=="table" then
  if valid(data.pb) then pb=data.pb end
  if type(data.runs)=="table" then
   for _,r in ipairs(data.runs) do
    if valid(r) then
     history[#history+1]=r
     if not pb or r.quarter<pb.quarter then pb=r end
    end
    if #history>=30 then break end
   end
  end
 end
 return history,pb
end
local function save(p)
 local t={date=os.date("%Y-%m-%d %H:%M:%S")}
 for _,k in ipairs({"lane","build","rt","feet60","feet60Speed","ft330","ft330Speed","eighth","eighthSpeed","ft1000","ft1000Speed","quarter","quarterSpeed","lineMph","mph60"}) do t[k]=p[k] end
 if not valid(t) then return false end
 M.history()
 local runs={t}
 for i=1,math.min(29,#history) do runs[#runs+1]=history[i] end
 local best=pb and pb.quarter<=t.quarter and pb or t
 local ok,res=pcall(jsonWriteFile,path,{runs=runs,pb=best},true)
 if not ok or res==false then return false end
 history,pb=runs,best
 return true
end
function M.isAlder()
 return (getCurrentLevelIdentifier() or ""):lower()=="west_coast_usa"
end
local function track()
 if lanes then return lanes end
 local map=jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json")
 if not map or not map.lanes then return end
 local found={}
 for _,lane in ipairs(map.lanes) do
  local pts={}
  for _,w in ipairs(lane.waypoints) do
   local a=w.transform.position
   pts[w.type]=vec3(a.x,a.y,a.z)
  end
  local f=(pts.endLine-pts.stage):normalized()
  found[#found+1]={name=lane.shortName,origin=pts.stage,f=f,right=vec3(f.y,-f.x,0)}
 end
 if #found==2 then lanes=found end
 return lanes
end
function M.stage151(n)
 local a=track()
 return a and a[n]
end
local function pose(v,chosen)
 local f=v:getDirectionVector()
 local n1,n2,y1,y2=nil,nil,-math.huge,-math.huge
 for i=0,3 do
  local a=v:getWheelAxisNodes(i)
  local node=(v:getNodePosition(a[1])+v:getNodePosition(a[2]))*.5
  local y=node:dot(f)
  if y>y1 then n2,y2=n1,y1;n1,y1=node,y elseif y>y2 then n2,y2=node,y end
 end
 local pos=v:getPosition()+(n1+n2)*.5
 local lane=chosen
 if not lane then
  lane=(pos-lanes[1].origin):length()<(pos-lanes[2].origin):length() and lanes[1] or lanes[2]
 end
 local r=pos-lane.origin
 return lane,r:dot(lane.right),r:dot(lane.f),math.deg(math.atan2(f:dot(lane.right),f:dot(lane.f))),v:getVelocity():length(),r.z
end
function M.axle(v,lane) if v:getWheelCount()==4 then return pose(v,lane) end end
-- Trap opens 66 ft before the finish. Preserve line speed for gearing.
-- The 60 mph split shares the ET beam and rollout.
local trap=20.1168
local marks={{18.288,"feet60"},{100.584,"ft330"},{201.168,"eighth"},{304.8,"ft1000"},{402.336,"quarter"}}
local function foul(p,msg)
 p.quiet,p.creep=nil,nil
 p.state,p.light,p.message="foul",5,msg.."   /   Ctrl Shift J to clear"
end
function M.step(s,dt,lane,x,y,a,speed,z)
 local p=s.panel
 if p.state=="results" or p.state=="foul" then return end
 local before=s.y or y
 local lastSpeed=s.speed or speed
 s.y,s.speed=y,speed
 p.lane,p.dx,p.dy,p.angle,p.mph=lane.name,x,y,a,speed/.44704
 local aligned=math.abs(x)<2.4 and math.abs(a)<12 and math.abs(z)<1
 p.pre=aligned and y>=-.356 and y<0
 p.staged=aligned and math.abs(y)<=.178
 p.near=not s.lane and aligned and y> -8 or nil
 if not s.lane then
  p.state,p.light="approach",0
  if math.abs(y)>45 or math.abs(x)>8 or math.abs(z)>1 then
   p.message=string.format("Alder start   /   %.0f m away",math.sqrt(x*x+y*y+z*z));s.hold=0
  elseif not aligned then p.message="Align with either lane toward the finish";s.hold=0
  elseif not p.staged then
   s.hold=0
   p.message=string.format("%s %.2f m to stage",y>0 and "Back up" or "Creep forward",math.abs(y))
  else
   p.state,p.message="stage","Hold still to start the tree"
   s.hold=speed<.12 and (s.hold or 0)+dt or 0
   if s.hold>=.8 then
    -- A bracket rival on a slower dial may need to leave before your green.
    s.lane,s.clock,s.beam=lane,-1.5-(s.lead or 0),y+.178
    p.state,p.message,p.light="countdown","Hold for green",1
   end
  end
  return
 end
 if math.abs(x)>4 or math.abs(z)>1.7 then return foul(p,"Left lane boundary") end
 if dt>.5 or math.abs(y-before)>math.max(1,dt*(speed+lastSpeed)*.65+.6) then return foul(p,"Run interrupted") end
 if y<before-.15 or y<-.4 then return foul(p,"Reversed") end
 local t0=s.clock
 s.clock=t0+dt
 local function crossing(m) return (m-before)/(y-before) end
 if not p.rt then
  if y>=s.beam and before<s.beam then
   p.rt=t0+dt*crossing(s.beam)
   if p.rt<0 then return foul(p,"Red light") end
  elseif s.clock>15 then return foul(p,"Launch timeout") end
 end
 if s.clock<0 then p.light=math.max(1,math.min(3,1+math.floor((s.clock+1.5)*2)));return end
 p.light=4
 if not p.rt then p.message="Green   /   Launch";return end
 p.state,p.message="running","Stay in your lane"
 p.elapsed,p.distance=s.clock-p.rt,y-s.beam
 local entry=s.beam+402.336-trap
 if not s.trapTime and before<entry and y>=entry then s.trapTime=t0+dt*crossing(entry)-p.rt end
 if not p.mph60 and lastSpeed<26.8224 and speed>=26.8224 then
  local at=t0+dt*(26.8224-lastSpeed)/(speed-lastSpeed)-p.rt
  if at>=0 then p.mph60=at end
 end
 for _,m in ipairs(marks) do
  local at,k=s.beam+m[1],m[2]
  if before<at and y>=at and not p[k] then
   local f=crossing(at)
   p[k]=t0+dt*f-p.rt
   p[k.."Speed"]=(lastSpeed+f*(speed-lastSpeed))/.44704
  end
 end
 if p.quarter then
  if p.mph60 and p.mph60>p.quarter then p.mph60=nil end
  if s.trapTime and p.quarter>s.trapTime then
   p.lineMph=p.quarterSpeed
   p.quarterSpeed=trap/(p.quarter-s.trapTime)/.44704
  end
  p.state,p.message,p.elapsed,p.distance="results","Finish   /   Ctrl Shift J to clear",p.quarter,402.336
  p.delta=p.best and p.quarter-p.best or nil
  p.best=math.min(p.best or math.huge,p.quarter)
  return true
 end
 if p.elapsed>89 or (speed<.25 and p.elapsed>2) then return foul(p,"Did not finish") end
end
local function send() guihooks.trigger("ShadetreeStrip",session and session.panel or false) end
function M.enabled() return session~=nil end
function M.status() return session and session.panel end
function M.cancel()
 if shadetree_racing then shadetree_racing.cancel() end
 if session then session=nil;send() end
 if shadetree_versus100 then shadetree_versus100.reset() end
end
function M.location(_,__,busy,build) blocked,label=busy,build end
local function native(v)
 local data=gameplay_drag_core and gameplay_drag_core.getData()
 local racer=data and data.racers and data.racers[v:getID()]
 if not racer then return end
 local tree=data.strip and data.strip.treeLights and data.strip.treeLights[racer.lane]
 local lights=tree and tree.countDownLights
 local light=0
 if lights then
  for i=1,3 do
   local lamp=lights["amberLight"..i]
   if lamp and lamp.isOn then light=i end
  end
 end
 -- The strip's own countdown clock, with zero at its green.
 local timers,clock=tree and tree.timers
 if timers and racer.treeStarted then
  clock=math.min(-.001,(timers.laneTimer or 0)-2.5-math.max(0,timers.dialOffset or 0))
 end
 return racer,light,clock,timers
end
function M.collect290()
 if not session or not shadetree_racing or not shadetree_racing.collect() then return false end
 session=nil;send()
 return true
end
local function toggle(quick)
 if session then
  if M.collect290() then return true end
  M.cancel();return true
 end
 local v=be:getPlayerVehicle(0)
 if not M.isAlder() or blocked or not v or v:getJBeamFilename()~="barstow" or v:getWheelCount()~=4 then
  require("stgSay193").say("Close the workshop and enter your Barstow on West Coast USA.",4,"stgStrip");return false
 end
 if not track() then require("stgSay193").say("Alder lane data unavailable.",4,"stgStrip");return false end
 if shadetree_racing and shadetree_racing.toggle(v,quick) then return not quick end
 M.history()
 session={id=v:getID(),panel={state="approach",build=label or "Barstow",best=pb and pb.quarter,light=0,elapsed=0,distance=0}}
 refresh=1
 M.onUpdate(0,0)
 return true
end
function M.toggle() return toggle() end
local check230,last230=0
local function offer(lane)
 local key=lane
 if type(lane)=="table" then
  local c=lane.challenge
  key=table.concat({lane.where,c and tostring(c.id) or "",c and tostring(c.fee) or "",lane.note or "",lane.selected or "",lane.car or "",lane.record or "",tostring(lane.bonus),tostring(lane.night),lane.goal or ""},"/")
 end
 if key~=last230 then
  last230=key
  guihooks.trigger("ShadetreeStage230",lane or false)
 end
end
-- The strip keeps the last run on its books, red light and all, until a car comes
-- up to the beams again. A new pass must not inherit it.
local function spent(r)
 return r.isDisqualified or r.isDesqualified or r.reactionTimeInvalid or r.timersStarted or r.treeStarted or (r.currentPhase or 1)~=1
end
-- No race is armed by proximity. Props come into view first. Stop under
-- the service canopy or face the tree with room to creep into the beams.
local function approach()
 local visit=shadetree_racing and shadetree_racing.visit290
 local v=not blocked and getCurrentLevelIdentifier and M.isAlder() and be and be:getPlayerVehicle(0)
 if not v or v:getJBeamFilename()~="barstow" or v:getWheelCount()~=4 or not track()
    or (v:getPosition()-lanes[1].origin):length()>140 then
  if visit then visit() end
  return
 end
 local right=lanes[1].name=="Right" and lanes[1] or lanes[2]
 local rel=v:getPosition()-right.origin
 local where,fallback
 if rel:length()<55 then
  local lane,x,y,a,speed,z=pose(v)
  if math.abs(x)<3 and math.abs(a)<24 and math.abs(z)<1.6 and speed<10 and y> -36 and y<=.15 then
   fallback=lane.name
   if speed<=1 and math.abs(a)<15 and y< -.4 then where=lane.name.." lane" end
  elseif speed<=1 and math.abs(rel:dot(right.right)-14)<=2 and math.abs(rel:dot(right.f)+31)<=3.4 and math.abs(rel.z)<2 then
   where="Pit canopy"
  end
 end
 if visit and (where or not fallback or shadetree_racing.enabled()) then return visit(v,right,where) end
 return not session and fallback or nil
end
function M.enter290(mode,fee)
 if session and session.panel.state~="results" and session.panel.state~="foul" then return false end
 local card=approach()
 if type(card)~="table" or card.pending then return false end
 if mode~=1 and mode~=19 and (not card.challenge or mode~=card.challenge.id or fee~=card.challenge.fee) then return false end
 if session then M.cancel() end
 offer()
 return toggle(mode)
end
function M.onUpdate(_,dt)
 if not session then
  check230=check230-(dt or 0)
  if check230>0 then return end
  check230=.25
  return offer(approach())
 end
 local v=be:getPlayerVehicle(0)
 if blocked or not v or v:getID()~=session.id or v:getWheelCount()~=4 then M.cancel();return end
 local p=session.panel
 if p.state=="results" or p.state=="foul" then
  check230=check230-(dt or 0)
  if check230<=0 then check230=.25;offer(approach()) end
 else offer() end
 if p.state=="results" then
  -- Freeze the measured result. Only the display changes during shutdown.
  if not p.expanded and v:getVelocity():length()<=6.7056 then
   p.expanded=true
   send()
  end
  return
 end
 if p.state=="foul" then return end
 local state,light=p.state,p.light
 local lane,x,y,a,speed,z=pose(v,session.lane)
 -- Freeroam may automatically arm the native Alder tree. Observe its actual
 -- lights and green flag without changing the race, controller or vehicle.
 -- Every heat runs off the strip's tree, a live rival included. The HUD tree
 -- only steps in when the strip has not armed one, and then for the whole pass.
 local racer,lamp,count,timers
 if not session.own then racer,lamp,count,timers=native(v) end
 -- Judged once, on the first look. Without a fresh tree ours runs the pass.
 if session.old183==nil then session.old183=racer and y<-.4 and spent(racer) and true or false end
 if session.old183 then
  if racer and spent(racer) then racer=nil else session.old183=false end
 end
 if racer and not session.go and racer.currentPhase==1 and p.staged and speed<.12 then
  session.idle=(session.idle or 0)+dt
  if session.idle>8 then session.own,racer=true,nil end
 elseif racer then session.idle=0 end
 p.own=not racer and not session.go and (session.own or session.lane) and true or nil
 session.lead=shadetree_racing and shadetree_racing.lead and shadetree_racing.lead() or 0
 if racer and not session.go then
  if racer.isDisqualified or racer.isDesqualified or racer.reactionTimeInvalid then
   foul(p,"Red light");if shadetree_racing then shadetree_racing.drag(session,lanes,dt) end;send();return
  end
  session.native=true
  if not racer.timersStarted and racer.currentPhase==1 then
   session.lane=nil
   session.hold=-1
  elseif racer.timersStarted or racer.currentPhase==3 then
   if not session.lane and y>.178 then foul(p,"Already underway");if shadetree_racing then shadetree_racing.drag(session,lanes,dt) end;send();return end
   session.lane,session.clock,session.beam,session.go=lane,-dt,.178,true
  else
   -- A slower-dialed rival leaves first, so this lane's ambers wait for it.
   if session.lead>0 and timers and racer.treeStarted and not session.led then
    session.led=true
    timers.dialOffset=(timers.dialOffset or 0)+session.lead
    count=count and count-session.lead
   end
   -- A friend in the other lane: both trees wait and then drop together.
   if shadetree_versus100 and timers and racer.treeStarted and count then
    local more=shadetree_versus100.hold(session,lane.name,p.staged,count,dt)
    if more~=0 then timers.dialOffset=(timers.dialOffset or 0)+more;count=count-more end
   end
   session.lane,session.clock,session.beam=lane,(count or -1.5-session.lead)-dt,.178
  end
 elseif not racer and session.native and not session.go then
  session.lane,session.hold,session.native,session.led=nil,0,nil,nil
 end
 if M.step(session,dt,lane,x,y,a,speed,z) then
  if not save(p) then p.message="Finished   /   Time slip not saved" end
 end
 if racer and not session.go and p.state~="foul" then
  if session.lane then p.light,p.state,p.message=lamp,"countdown",shadetree_versus100 and shadetree_versus100.waiting() or "Watch the Alder tree"
  elseif p.staged then p.message="Hold for the Alder tree" end
 end
 -- From the beams to the stripe the driver has the strip's own tree and the
 -- road to look at. Panels stay away unless our stand-in tree is running.
 local s=p.state
 if shadetree_versus100 then
  if p.near or session.lane and not session.go then shadetree_versus100.lane(lane.name) end
  if s=="foul" or s=="results" then shadetree_versus100.finish(p) end
 end
 p.quiet=not p.own and (p.near and s=="approach" or s=="stage" or s=="countdown" or s=="running") or nil
 -- Except how far there is to creep, until both bulbs are lit.
 p.creep=p.quiet and s=="approach" and not p.staged and p.message or nil
 if shadetree_racing then shadetree_racing.drag(session,lanes,dt) end
 refresh=refresh+dt
 if refresh>=.08 or p.state~=state or p.light~=light then refresh=0;send() end
end
function M.onVehicleResetted(id) if session and session.id==id then M.cancel() end end
function M.onClientEndMission() offer();check230=0;M.cancel();lanes,blocked,label=nil,nil,nil end
M.onExtensionUnloaded=M.onClientEndMission
return M



