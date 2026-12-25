-- Shadetree 0.16.0 build matrix at West Coast USA. Each build gets a GE dyno
-- pull, a vehicle curve parity check, a roller pull and a private Alder pass.
-- Automated vehicle input only. The local strip session never writes Alder history.
-- Progress and results go to bay_controls.json. See docs/Matrix160.md.
local M={}
local r={runs={},summary={},real=0}
local v,dt,lane=nil,0,nil
local plan
local function flush() jsonWriteFile("bay_controls.json",r,true) end
local function stage(k) r.stage=k;flush() end
local function wait(t) coroutine.yield(t) end
local function cmd(c) v:queueLuaCommand(c) end
local function shot(k) require("screenshot").createScreenshotTracked({filename="screenshots/"..k,writeJPG=true,superSampling=1}) end
-- JSON round trip, the same as a save and reload.
local function reload(t) if jsonEncode and jsonDecode then return jsonDecode(jsonEncode(t)) end return deepcopy(t) end
local fmt=string.format
local function num(x,f) return type(x)=="number" and fmt(f,x) or "-" end

-- Builds. Catalog indexes follow motor700: kit (page 3), cam (page 1), head (page 2).
local builds={
 S={label="Stock 353 / factory 2V"},
 B={label="Budget street",kit=1,cam=2,head=2,inlet="street"},
 N={label="NA street/strip",kit=2,cam=4,head=4,inlet="quad"},
 H={label="High compression race",kit=3,cam=5,head=6,inlet="quad",fallback={{3,4,5},{3,3,3}}},
 C={label="Supercharged 6-71",blower=true},
 T={label="Turbo Apex 62 @ 7 psi",turbo=true},
 L={label="Lightweight NA street/strip",kit=2,cam=4,head=4,inlet="quad",light=true}
}
-- Panels removed for the lightweight row, as in weigh111 trial H.
local light={seat_FR=true,seats_R=true,door_L=true,door_R=true,doorpanel_L=true,doorpanel_R=true,mirror_L=true,mirror_R=true,hood=true,trunk=true,spoiler=true}

-- Same stand procedure as tests/combinations806.py.
local function assemble(kit,cam,head,inlet)
 local A,B,Mo,E,T,Tp=shadetree_assembly,shadetree_bottom,shadetree_motor700,shadetree_engineering,shadetree_tune,shadetree_top
 local d=A.new()
 local t,s=d.top,d.service
 assert(Mo.buy(d,kit,3),"kit "..kit)
 assert(Mo.buy(d,cam,1),"cam "..cam)
 local camSku=t.selected
 assert(Mo.buy(d,head,2),"head "..head)
 local headSku=t.selected
 local parts=d.bottom
 d.bottom=B.new("bare")
 local b=d.bottom
 for _,k in ipairs({"stock","wantCrank","wantRod","wantPiston","selected"}) do b[k]=parts[k] end
 s.stage="stand"
 t.cam,t.head=0,{0,0}
 t.camgear,t.crankgear,t.cover,t.seal,t.pump,t.chain,t.belt,t.balancer=false,false,false,false,false,false,false,false
 t.exhaust={false,false};s.covers={false,false};s.bolts={0,0,0,0,0,0,0,0}
 d.loc.iron=8
 for i=1,16 do
  s.lifters[i],s.rods[i],s.rockers[i]=false,false,false
  t.bolt[i],t.valve[i],t.spring[i]=0,false,false
 end
 if B.cranks[b.wantCrank]>3.51 then assert(B.machine(d,3),"stroke clearance") end
 if B.crowns[b.wantPiston][1]>4 then assert(B.machine(d,2),"bore") end
 assert(B.act(d,"crank",0))
 for i=1,5 do assert(B.act(d,"main"..i,0)) end
 for i=1,10 do for _=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
 for i=1,8 do assert(B.act(d,"piston"..i,0));assert(B.act(d,"rodCap"..i,0)) end
 for i=1,16 do for _=1,3 do assert(B.act(d,"rodBolt"..i,1)) end end
 assert(B.machine(d,5))
 for _,k in ipairs({"pump","pickup","filter","frontSeal","rearSeal","flywheel","panSeal","pan"}) do assert(B.act(d,k,0)) end
 for i=1,8 do for _=1,3 do assert(B.act(d,"panBolt"..i,1)) end end
 b.oil=5;b.coolant=100
 assert(B.valid(b),"short block")
 t.selected=camSku
 assert(Tp.act(d,"cam",0))
 t.selected=headSku
 assert(Tp.act(d,"head1",0));assert(Tp.act(d,"head2",0))
 local fresh=A.new()
 fresh.top.cam,fresh.top.head,fresh.top.orders=t.cam,t.head,t.orders
 fresh.bottom=b
 d=reload(fresh)
 if inlet=="quad" then d.loc.carb=6;d.loc.quad=0;d.loc.iron=8;d.loc.dual=0
 elseif inlet=="street" then d.loc.carb=7;d.loc.sport=0 end
 d.top.offset=0
 assert(Mo.valid(d) and E.valid(d) and B.valid(d.bottom) and A.valid(d),"assembled save invalid")
 local p=E.report(d)
 if p.issue then return nil,p.issue end
 assert(T.baseline(d),"no starting calibration")
 return d
end
local function engine(c)
 local Mo=shadetree_motor700
 local blank=shadetree_assembly.new()
 local tries={{c.kit,c.cam,c.head}}
 for _,f in ipairs(c.fallback or {}) do tries[#tries+1]=f end
 local why
 for i,k in ipairs(tries) do
  local d
  d,why=assemble(k[1],k[2],k[3],c.inlet)
  if d then
   local name=Mo.rows(blank,3)[k[1]].name.." / "..Mo.rows(blank,1)[k[2]].name.." / "..Mo.rows(blank,2)[k[3]].name.." / "..c.inlet
   return d,name,i>1 and ("fallback "..i..": "..tostring(why)) or nil
  end
 end
 error("valve contact: "..tostring(why))
end
-- Same kit procedure as tests/blower600.py on a factory 353 with the 650 4V.
local function blower()
 local A,P,Y=shadetree_assembly,shadetree_performance,shadetree_systems
 local d=A.new()
 local a=shadetree_coach600.ensure(d)
 a.panels.hood=3;a.owned.hood3=true
 d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
 d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
 d.wing=0;d.bolts={0,0,0,0}
 d.tune=shadetree_tune.new();d.tune.fuel=3
 assert(A.valid(d),"blower base")
 assert(P.buy(d,28),"6-71 kit")
 local function use(k,n)
  local ok,msg=P.use(d,"r6"..k,n or 0)
  assert(ok,tostring(msg).." r6"..k)
  assert(A.valid(d),"invalid after "..k)
 end
 use("base")
 d.service.stage="stand";d.service.mounts={0,0}
 for k in pairs(d.service.links) do d.service.links[k]=false end
 use("size")
 for _,k in ipairs({"crank","upper","idler","belt","adapter"}) do use(k) end
 use("idler",1);use("idler",1)
 d.loc.quad=-1
 assert(A.fit(d,"quad"),"quad on blower")
 d.loc.ratchet=-1;d.socket=2
 for i=1,4 do for _=1,3 do assert(A.turn(d,i,1)) end end
 d.loc.ratchet=2
 assert(A.connect(d,"vacuum") and A.connect(d,"throttle"))
 use("second");use("rail");use("scoop")
 d.service.stage="vehicle";d.service.toCar130=nil
 for k in pairs(d.service.links) do d.service.links[k]=true end
 d.service.mounts={3,3}
 assert(A.connect(d,"fuel"))
 d.systems=Y.new()
 assert(Y.buy(d,7));assert(Y.act(d,"feed",0));assert(Y.act(d,"electricPump",0,2));assert(Y.act(d,"feed",0))
 assert(shadetree_parts120.reconcile(d),"reconcile fitted booster")
 assert(P.raised(d),"blower not raised")
 return reload(d),"353 factory / 6-71 / twin 4V / race fuel"
end
local function build(key)
 local c=builds[key]
 local d,detail,note
 if key=="S" then d,detail=shadetree_assembly.new(),"353 factory / Factory 248 / Factory iron / factory 2V"
 elseif c.blower then d,detail=blower()
 elseif c.turbo then d,detail=assert(jsonReadFile("settings/turbo130.json"),"settings/turbo130.json missing"),"353 EFI / Apex 62 / 7 psi (fixtureTurbo130)"
 else d,detail,note=engine(c) end
 assert(shadetree_assembly.valid(d),"invalid "..key)
 local a=shadetree_coach600.ensure(d)
 if c.light then for k in pairs(light) do a.panels[k]=0 end end
 assert(not shadetree_coach600.fault(d),"body fault")
 return d,detail,note
end

-- Vehicle setup in the same packet order as workshop.lua sync().
local x,reading
function M.fit(ok,msg,curve) x.fit=ok;x.issue=msg;x.curve=curve end
function M.curve(curve) x.curveAfter=curve end
function M.data(...) reading={...} end
function M.weight(t) x.scale=t end
local readCurve=[[
 local e=powertrain.getDevice("mainEngine")
 local curve={}
 for i=1000,7000,250 do table.insert(curve,e.torqueCurve[i] or -1) end
]]
local function fit(d)
 local A,D=shadetree_assembly,shadetree_dyno
 local _,profile,factor=A.effect(d)
 local value,blocked,why=A.fault(d);assert(value==0 and not blocked,why or "fault")
 local chassisIssue=shadetree_undercar and shadetree_undercar.fault(d) or shadetree_coach600 and shadetree_coach600.fault(d)
 assert(not chassisIssue,chassisIssue)
 local t,b,spec,risk=d.top,d.bottom,D.spec(d),D.risk(d)
 local tune=shadetree_tune and shadetree_tune.packet(d) or ""
 local health=shadetree_health and shadetree_health.pack(d) or "nil"
 local systems=shadetree_systems and shadetree_systems.packet(d) or "nil"
 local extra=shadetree_performance and shadetree_performance.packet(d) or "nil"
 local rolling=shadetree_chassis and shadetree_chassis.packet(d) or "nil"
 local flow=D.physics and D.physics(d) or ""
 local efi=shadetree_efi120 and shadetree_efi120.packet(d) or "nil"
 local power=d.performance and d.performance.n120 and require("power120").packet(d) or "nil"
 cmd("if not stgCarb then extensions.load('stgCarb') end; stgCarb.set(0,false,"..t.cam..","..t.offset..","..table.concat({d.serial,b.oil,b.coolant,b.wear,risk},",")..","..health..","..systems..","..extra..","..fmt("%q",flow)..","..efi..");if stgCarb.power120 then stgCarb.power120("..power..") end")
 if shadetree_race120 then shadetree_race120.push(d,v) end
 if shadetree_chassis then cmd("if not stgChassis then extensions.load('stgChassis') end;if stgChassis then stgChassis.set("..rolling..") end") end
 cmd(fmt([[if not stgPerformance then extensions.load("stgPerformance") end
 local ok,msg=stgPerformance.apply("%s",%.5f,%d,%d,%d,%d,%.6f,%.6f,%.6f,{%s})
 ]]..readCurve..[[
 obj:queueGameEngineLua('shadetree_track.fit('..tostring(ok)..','..serialize(msg)..',{'..table.concat(curve,',')..'})')
 ]],profile,factor,t.cam,t.head[1],t.head[2],t.offset,spec.ci,spec.cr,spec.stroke,tune))
 return tune
end
local sample=[[
 local e=electrics.values
 local m=powertrain.getDevice("mainEngine")
 local h=m.thermals or {}
 obj:queueGameEngineLua("shadetree_track.data("..table.concat({e.rpm or 0,e.gearIndex or -1,e.throttle or 0,e.wheelspeed or 0,h.coolantTemperature or -1,h.oilTemperature or -1,m.outputTorque1 or 0,m.instantEngineLoad or 0,m.forcedInductionCoef or 1,m.ignitionCutTime or 0,m.ignitionCoef or -1,m.overTorqueDamage or 0,m.maxOverTorqueDamage or 0,m.maxTorqueRating or 0,m.combustionTorque or 0,m.isDisabled and 1 or 0,m.isBroken and 1 or 0,e.ignitionLevel or 0,damageTracker.getDamage("engine","headGasketDamaged") and 1 or 0,damageTracker.getDamage("engine","catastrophicOverTorqueDamage") and 1 or 0},",")..")")
]]
local function capture(dst,limit)
 local t,n=0,0
 reading=nil
 repeat
  cmd(sample);wait(0);t=t+dt
  if reading and t>=n then
   n=t+.05
   local row={t,unpack(reading)}
   for i,j in ipairs(row) do row[i]=math.floor(j*10000+.5)/10000 end
   dst[#dst+1]=row
  end
 until t>limit
end
local function scale()
 cmd([[
 local e=electrics.values
 local stats=obj:calcBeamStats()
 local m=0
 for _,node in pairs(v.data.nodes) do m=m+(obj:getNodeMass(node.cid) or 0) end
 obj:queueGameEngineLua("shadetree_track.weight("..serialize({kg=stats.total_weight,sum=m,gas=e.fuelVolume})..")")
 ]])
 for _=1,20 do wait(.05);if x.scale then break end end
end
local park="controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('parkingbrake',1,1);input.event('throttle',0,1);input.event('brake',1,1);input.event('clutch',0,1);input.event('steering',0,1);"
local function idle()
 cmd(park.."electrics.setIgnitionLevel(3)")
 wait(1.4);cmd("electrics.setIgnitionLevel(2)");wait(1.8)
 x.idle={}
 capture(x.idle,.5)
 assert(#x.idle>2,"no telemetry")
 x.idleRPM=x.idle[#x.idle][2]
 assert(x.idleRPM>400,"failed start")
end

-- Physical rollers in place on the Alder approach. Only the pad origin is replaced.
local R,location
local function release()
 if R and location then
  if R.locked() then R.toggle() end
  R.location=location;location=nil
 end
end
local pedals={}
function M.pedals(...) pedals={...} end
local function rollers(label)
 R=assert(shadetree_rollers)
 location=location or R.location
 R.location=function() end
 local f=v:getDirectionVector():normalized()
 local q=quatFromDir(vec3(f.x,f.y,0):normalized(),vec3(0,0,1))
 local axle={}
 for k=0,3 do
  local n=v:getWheelAxisNodes(k)
  local a=(v:getNodePosition(n[1])+v:getNodePosition(n[2]))*.5
  axle[#axle+1]={point=a,y=a:dot(f)}
 end
 table.sort(axle,function(a,b)return a.y<b.y end)
 location(v:getPosition()+(axle[1].point+axle[2].point)*.5-vec3(0,0,.35)-q*vec3(9,-1.37,0),q,false,label)
 wait(.3)
 assert(R.toggle(),"rollers did not arm")
 wait(.4)
 assert(R.locked(),"roller lock lost")
 cmd("input.event('parkingbrake',0,1);input.event('brake',0,1);input.event('clutch',1,1);controller.mainController.shiftToGearIndex(2);input.event('throttle',.5,1)")
 wait(.68)
 cmd("input.event('clutch',0,1);input.event('throttle',1,1)")
 local top=(x.limit or 6500)-300
 x.roller={}
 for k=1,210 do
  cmd([[input.event('throttle',1,1)
   local e=electrics.values
   obj:queueGameEngineLua("shadetree_track.pedals("..table.concat({e.throttle_input or -1,e.throttle or -1,e.brake or -1,e.clutch or -1},",")..")")]])
  wait(.1)
  local a=assert(R.status())
  x.roller[k]={a.rpm,a.speed,a.hp,a.gear,unpack(pedals)}
  if a.state=="results" or (k>=140 and a.rpm<1800) or a.rpm>top and a.speed>60 or a.speed>185 then break end
 end
 cmd("input.event('throttle',0,1);controller.mainController.shiftToGearIndex(0)")
 if R.locked() then R.toggle() end
 for _=1,60 do wait(.1);if not R.locked() then break end end
 local a=assert(R.status())
 x.whp,x.wheelPoints,x.rollerMessage=a.peakHP,a.points,a.message
 if a.state=="results" then R.toggle() end
 cmd(park)
 wait(1.2)
end

-- Private Alder pass, staged with the same lane maths as shadetree_strip.
local function align(target,q,off)
 local S=shadetree_strip
 for _=1,4 do
  cmd(park)
  spawn.safeTeleport(v,target,q,true,nil,false,false,false)
  wait(.12);cmd(park..(off and "electrics.setIgnitionLevel(0)" or ""));wait(.72)
  local _,dx,dy,ang=S.axle(v,lane)
  x.pose={dx,dy,ang}
  if math.abs(ang)>90 then q=quat(0,0,1,0)*q
  elseif off then break
  elseif math.abs(dx)<.025 and math.abs(dy+.06)<.025 then break
  else target=target-lane.right*dx-lane.f*(dy+.06) end
 end
end
local function pass()
 local S=shadetree_strip
 local f,right=lane.f,lane.right
 align(lane.origin-f*3+vec3(0,0,.2),quatFromDir(f,vec3(0,0,1)),false)
 cmd(park);wait(1)
 local s={panel={state="approach"}}
 local function pos(t)
  local _,dx,dy,ang,sp,z=S.axle(v,lane)
  S.step(s,t,lane,dx,dy,ang,sp,z)
  return dx,dy,ang
 end
 local countdown=0
 for _=1,3000 do
  wait(0);countdown=countdown+dt;pos(dt)
  if countdown>6 or s.panel.light==4 or s.panel.state=="foul" then break end
 end
 x.staged=deepcopy(s.panel)
 x.launch={}
 capture(x.launch,0)
 cmd("controller.mainController.setGearboxMode('arcade');input.event('parkingbrake',0,1);input.event('brake',0,1);input.event('throttle',1,1)")
 local elapsed,n,peak=0,0,0
 reading=nil
 x.run={}
 while elapsed<26 do
  cmd(sample);wait(0)
  elapsed=elapsed+dt
  local dx,dy,ang=pos(dt)
  peak=math.max(math.abs(dx),peak)
  local speed=v:getVelocity():dot(f)
  local lateral=v:getVelocity():dot(right)
  local steer=math.max(-.075,math.min(.075,-.008*dx-.026*lateral-.004*ang))
  if speed>1 then cmd("input.event('steering',"..steer..",1)") end
  if reading and (elapsed>=n or dy>=402.30) then
   n=elapsed+.05
   local row={elapsed,dy,speed,dx,unpack(reading)}
   row[#row+1]=ang;row[#row+1]=steer
   for i,j in ipairs(row) do row[i]=math.floor(j*10000+.5)/10000 end
   x.run[#x.run+1]=row
  end
  if s.panel.state=="results" or dy>=403.5 or math.abs(dx)>4.2 then break end
 end
 cmd("input.event('throttle',0,1);controller.mainController.setGearboxMode('realistic');input.event('brake',1,1);input.event('steering',0,1)")
 x.peakDrift=peak;x.slip=s.panel
end

local function trial(k,key)
 local c=builds[key]
 x={key=key,label=c.label};r.runs[k]=x
 stage("build "..k.." "..c.label)
 local d,detail,note=build(key)
 x.detail,x.note=detail,note
 local y,why=shadetree_dyno.pull(d)
 assert(y,why)
 x.hp,x.hpRPM,x.nm,x.nmRPM=y.sweep.peakHP,y.sweep.hpRPM,y.sweep.peakNm,y.sweep.nmRPM
 x.limit,x.source,x.ci,x.cr=y.sweep.limit,y.sweep.source,y.ci,y.cr
 x.boost=y.sweep.points[#y.sweep.points].boost
 x.sweep={}
 for j,p in ipairs(y.sweep.points) do x.sweep[j]={p.rpm,math.floor(p.nm*100+.5)/100,math.floor(p.hp*100+.5)/100,p.boost} end
 stage("spawn "..k.." "..c.label)
 local pc=assert(jsonReadFile("vehicles/barstow/353m.pc"))
 pc.parts.barstow_mod="stg400_installed"
 local paint={baseColor={.14,.31,.46,1.15},metallic=.07,roughness=.39,clearcoat=.64,clearcoatRoughness=.24}
 pc.paints={paint,paint,paint}
 core_vehicles.replaceVehicle("barstow",{config=pc,paint=paint,paint2=paint,paint3=paint})
 wait(2)
 v=assert(be:getPlayerVehicle(0))
 local cfg=deepcopy(core_vehicle_manager.getVehicleData(v:getID()).config)
 if shadetree_coach600.configure(cfg,d) then
  v:respawn(serialize(cfg));wait(1.65)
  v=assert(be:getPlayerVehicle(0))
 end
 assert(v:getWheelCount()==4,"wheels")
 -- Roller pad on the approach, 25 m behind the stage beam.
 align(lane.origin-lane.f*25+vec3(0,0,.2),quatFromDir(lane.f,vec3(0,0,1)),true)
 x.risk=shadetree_dyno.risk(d)
 x.tune=fit(d)
 for _=1,40 do wait(.05);if x.fit~=nil then break end end
 assert(x.fit,x.issue or "vehicle did not respond")
 x.err=0
 for j,p in ipairs(y.sweep.points) do
  local want=p.rpm>=x.limit and 0 or p.nm
  if not p.boost and x.curve[j] then x.err=math.max(x.err,math.abs(x.curve[j]-want)) end
 end
 stage("start "..k.." "..c.label)
 idle()
 scale()
 if plan.rollers~=false then
  stage("rollers "..k.." "..c.label)
  local ok,err=pcall(rollers,c.label)
  if not ok then x.rollerError=tostring(err);release() end
 end
 stage("launch "..k.." "..c.label)
 pass()
 cmd(readCurve.."obj:queueGameEngineLua('shadetree_track.curve({'..table.concat(curve,',')..'})')")
 wait(.5)
 x.drift=0
 for j,n in ipairs(x.curveAfter or {}) do x.drift=math.max(x.drift,math.abs(n-(x.curve[j] or n))) end
 local p=x.slip or {}
 r.summary[#r.summary+1]=fmt("%s %-28s dyno %s hp @%s  %s Nm  parity %s  rollers %s whp  %s kg  60ft %s  1/8 %s @ %s  1/4 %s @ %s mph  %s",
  key,c.label,num(x.hp,"%.1f"),num(x.hpRPM,"%d"),num(x.nm,"%.0f"),num(x.err,"%.3f"),num(x.whp,"%.1f"),num(x.scale and x.scale.kg,"%.0f"),
  num(p.feet60,"%.3f"),num(p.eighth,"%.3f"),num(p.eighthSpeed,"%.1f"),num(p.quarter,"%.3f"),num(p.quarterSpeed,"%.2f"),p.state or "-")
 if p.state~="results" then shot("matrix160_"..k..key) end
 stage("finish "..k.." "..c.label)
 wait(.7)
end

local function main()
 settings.setValue("fpsLimitBackgroundEnabled",false)
 plan=jsonReadFile("settings/matrix160_plan.json") or {}
 plan.rows=plan.rows or "SBNHCTL"
 plan.budget=plan.budget or 1230
 r.plan=plan
 stage("load")
 local m=shadetree_mode800
 if m and m.status()=="menu" then m.action("back") end
 freeroam_freeroam.startFreeroam(path.getPathLevelMain("west_coast_usa"))
 repeat wait(.5) until be:getPlayerVehicle(0) and (getCurrentLevelIdentifier() or ""):lower()=="west_coast_usa"
 wait(2)
 r.loaded=r.real
 local map=assert(jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json"),"no Alder map")
 for _,l in ipairs(map.lanes) do
  if l.shortName=="Right" then
   local pts={}
   for _,w in ipairs(l.waypoints) do local a=w.transform.position;pts[w.type]=vec3(a.x,a.y,a.z) end
   local f=(pts.endLine-pts.stage):normalized()
   lane={name="Right",origin=pts.stage,f=f,right=vec3(f.y,-f.x,0)}
  end
 end
 assert(lane,"no Alder lane")
 ui_visibility.set(false)
 for key in plan.rows:gmatch("[SBNHCTL]") do
  local k=#r.runs+1
  -- Do not start a new row close to the lab cutoff.
  if r.real+160>plan.budget then
   r.runs[k]={key=key,label=builds[key].label,skipped="time budget"}
   r.summary[#r.summary+1]=key.." "..builds[key].label.."  skipped: time budget"
  else
   local ok,err=pcall(trial,k,key)
   if not ok then
    local t=r.runs[k] or {key=key};r.runs[k]=t
    t.error=tostring(err)
    r.summary[#r.summary+1]=key.." "..builds[key].label.."  FAILED: "..t.error
    release()
    if v then cmd("input.event('throttle',0,1);input.event('brake',1,1);input.event('steering',0,1)") end
    shot("matrix160_fail"..k..key)
    wait(1)
   end
  end
  flush()
 end
 release()
 ui_visibility.set(true)
 r.done=true;stage("done")
end
local co=coroutine.create(main)
local delay=6
function M.onUpdate(real,sim)
 if r.error or r.done then return end
 dt=sim or 0
 r.real=r.real+(real or 0)
 delay=delay-(r.loaded and dt or real or 0)
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);pcall(release);flush();shot("failure");return end
 delay=msg or .1
end
return M
