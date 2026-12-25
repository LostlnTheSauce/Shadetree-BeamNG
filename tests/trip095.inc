-- Fresh lab profile only. Story 4, second half, one leg per run.
--   settings/Crash095.json   haul the crashed car home on the player's own rig
--   settings/Haul095.json    fit a used bumper, verify, drive back and race
-- The winch, straps and bolts go through the player's input. No hitch, damage
-- or repair is faked. Placements that were not driven are in r.fixtures.
local M={}
local r={job="trip095",shots={},real=0,clock={},evidence={},fixtures={},inputs={}}
local dt,v=0,nil
local watch,answer
local latest={}
local ask=0
local up
local function stage(k) r.stage=k;r.clock[k]=r.real;jsonWriteFile("bay_controls.json",r,true) end
local function wait(t) coroutine.yield(t) end
local function say(o,c) o:queueLuaCommand(c) end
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
 obj:queueGameEngineLua("shadetree_track.sample("..obj:getID()..","..(e.rpm or 0)..")")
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
function M.sample(id,rpm) latest[id]=rpm end
-- Record what actually latched. This invokes the same normal closing impulse
-- as the Barstow handle, without toggling a latched door or repairing damage.
function M.latches(id,k,states)
 if v and id==v:getID() then
  r.doors=r.doors or {}
  r.doors[k]=states
 end
end
local function doors(k,close)
 say(v,string.format([[
  local states={}
  for _,side in ipairs({"L","R"}) do
   local latch=controller.getController("door_"..side.."_coupler")
   local state=latch and latch.getGroupState and latch.getGroupState() or "unknown"
   states[side]=state
   if %s and (state=="detached" or state=="autoCoupling") and latch.tryAttachGroupImpulse then
    latch.tryAttachGroupImpulse()
    states["tried"..side]=true
   end
  end
  obj:queueGameEngineLua("shadetree_track.latches("..obj:getID()..",'%s',"..serialize(states)..")")
 ]],tostring(close==true),k))
end
function M.probe(id,token,t)
 if v and id==v:getID() and token==ask then answer=t end
end
-- Checks return nothing when satisfied, otherwise the reason for failure.
function M.source(t,kind)
 if type(t)~="table" or type(t.proof)~="table" or t.proof.kind~=kind then return "not a "..kind.." export" end
 if type(t.proof.reading)~="table" or type(t.meta)~="table" or type(t.body)~="table" then return "incomplete "..kind.." export" end
 if kind=="crash" and not (t.proof.impact and t.proof.impact.into and t.proof.slip) then return "crash was not driven" end
 if kind=="haul" and not (t.proof.haul and t.proof.haul.metres) then return "haul was not driven" end
 local a=t.body.vehicle600
 if not a or not a.damage420 or not a.damage420.bumper_F then return "no bent bumper in the save" end
 if not a.panels or a.panels.bumper_R~=0 then return "missing bumper is not in the save" end
end
function M.step(t,dist,speed,time)
 local limit=math.max(speed,t.speed or speed)*(time+.12)+.35
 if dist>limit then t.jump=math.max(t.jump or 0,dist-limit) end
 t.metres=(t.metres or 0)+dist
 t.speed=speed
end
function M.crush(a,b)
 local most
 for k,p in pairs(a.nodes or {}) do
  local n=b.nodes and b.nodes[k]
  if n then most=math.max(most or 0,math.sqrt((p[1]-n[1])^2+(p[2]-n[2])^2+(p[3]-n[3])^2)) end
 end
 return most
end
-- The workshop opens on a stock shell. Removed panels are hidden there
-- until driving away applies the saved native slots. Prove both states.
function M.mask095(S,node,car)
 local a=S.data and S.data.vehicle600
 assert(a and a.panels.bumper_R==0,"rear bumper restored in bay record")
 assert(node and node.id=="barstow_bumper_R","native rear bumper slot missing")
 local hidden={}
 local function verify(t)
  for _,name in ipairs(t.highlightMeshes or {}) do
   assert(S.coachMask and S.coachMask[name]~=nil,"rear bumper unmasked "..name)
   local alpha=car:getMeshAlpha(name)
   assert(alpha==0,"rear bumper visible "..name.." "..tostring(alpha))
   hidden[name]=alpha
  end
  for _,child in pairs(t.children or {}) do verify(child) end
 end
 verify(node)
 assert(next(hidden),"rear bumper has no checkable meshes")
 return hidden
end
function M.kept(a,b,limit,bayMask)
 for k in pairs(a.zones) do if not b.zones[k] then return "lost damage "..k end end
 if a.parts.F~=b.parts.F then return "front bumper changed" end
 if b.parts.R and not (bayMask and next(bayMask)) then return "rear bumper came back" end
 local n=M.crush(a,b)
 if not n then return "front bumper nodes missing" end
 if n>limit then return string.format("shape drifted %.3f m",n) end
end
-- The ball and the coupler name each other in the native jbeam.
function M.hitch(a,b)
 for i,n in pairs(a or {}) do
  if type(n)=="table" and (n.tag or n.couplerTag) then
   for j,o in pairs(b or {}) do
    if type(o)=="table" and (n.tag and n.tag==o.couplerTag or n.couplerTag and n.couplerTag==o.tag) then return n.cid or i,o.cid or j end
   end
  end
 end
end
function M.trip(t,cargo)
 if (t.jump or 0)>0 then return "moved without being driven" end
 if t.lost then return t.lost end
 if (t.metres or 0)<math.max(100,(t.direct or 0)*.75) then return "route too short" end
 if (t.left or 1e9)>85 then return "stopped short of the destination" end
 if cargo and not t.tied then return "restraints were never checked" end
end
function M.repairable(d)
 for k in pairs(d.vehicle600.impact410 or {}) do
  if k=="cooling" or k:match("^hub%d") or k:match("^shock%d") or k:match("^disc%d") or k:match("^rearHub%d") or k:match("^rearShock%d") or k:match("^drum%d") then
   return "impact also damaged "..k..", outside this repair"
  end
 end
end
-- Same yard APIs as the hands-on yard story, without driving a second route.
function M.donor095(d)
 local C,Y=shadetree_coach600,shadetree_salvage700
 local a=C.ensure(d)
 local b=d.business
 local cash=b.cash
 local key,sku="bumper_F","bumper_F2"
 assert(a.panels[key]==1 and not a.owned[sku],"donor is already on the car")
 for weeks=0,8 do
  for i,row in ipairs(Y.list(d)) do
   local t=row.title094
   if t.parts[key]==sku and not t.sold and not t.reserved and t.wear[key] and t.wear[key]<=75 then
    assert(Y.inspect(d,i,key))
    local h
    for _,pt in ipairs(Y.points(d,i)) do if pt.key==key then h=pt.fasteners end end
    assert(h and h[2]==2,"donor bumper hardware missing")
    assert(shadetree_tools1000.select(d,"combo",h[1]))
    for j=1,h[2] do for turn=1,6 do assert(Y.turn400(d,i,key,j,-1)) end end
    assert(Y.pull(d,i,key))
    local ticket=assert(Y.ticket400(d,i,key),"no bumper quote")
    assert(ticket.wear==t.wear[key] and ticket.tag.."-1"==t.refs[key],"quote changed")
    assert(b.cash==cash and ticket.price>0,"inspection charged or no price")
    assert(Y.pay400(d,ticket,true))
    local bed=b.yard700.haul400
    local n=#bed
    assert(bed[n].tag094==ticket.tag and not a.owned[sku],"cargo mismatch")
    assert(not Y.pay400(d,ticket,true),"second checkout accepted")
    assert(Y.unload400(d,n))
    assert(not Y.unload400(d,n) and #bed==n-1,"second unload accepted")
    -- A failed operation may restore a deep snapshot. Resolve live data again.
    b=d.business
    a=C.ensure(d)
    assert(a.owned[sku] and a.used500[sku]==100-ticket.wear and a.finds094[sku].tag==ticket.tag)
    for j,it in ipairs(C.items) do if it.sku==sku then assert(C.buy(d,j,1));break end end
    assert(a.rack500==sku and cash-b.cash==ticket.price and C.valid(d) and Y.valid(d),"bumper purchase failed")
    r.salvage={tag=ticket.tag,wear=ticket.wear,vin=t.vin,price=ticket.price,cash=b.cash,weeks=weeks}
    proof("donor","yard API",ticket.tag.."   /   $"..ticket.price.."   /   "..ticket.wear.."% wear")
    return r.salvage
   end
  end
  if weeks<8 then assert(shadetree_clock600.skip(d,168)) end
 end
 error("no serviceable Sport front bumper in yard")
end
function M.swap(d,bill)
 local a=d.vehicle600
 if a.panels.bumper_F~=2 then return "used bumper is not fitted" end
 local row=a.fasteners120 and a.fasteners120.bumper_F
 if row and (row[1]~=3 or row[2]~=3) then return "bumper bolts are loose" end
 local item=a.finds094 and a.finds094.bumper_F2
 bill=bill or r.salvage
 if not item or not bill or item.tag~=bill.tag then return "used bumper lost its identity" end
 if not a.used500 or a.used500.bumper_F2~=100-bill.wear or item.wear~=bill.wear then return "used bumper lost its condition" end
 if not a.takeoffs500 or not a.takeoffs500.bumper_F1 then return "bent original was not kept" end
 if not a.loose120 or not a.loose120.bumper_F1 then return "bent original is not on the floor" end
 if a.damage420 and a.damage420.bumper_F or a.impact410 and a.impact410.bumper_F then return "old damage is on the new bumper" end
 if a.panels.bumper_R~=0 then return "missing bumper came back" end
end
-- Loose trim travels with a removed bumper. Every other zone must remain.
function M.others(a,b)
 for k in pairs(a.zones) do
  if k~="bumper_F" and k~="frame" and not k:match("^part_") and not b.zones[k] then return "repair erased damage "..k end
 end
 if b.parts.F~="barstow_bumper_F_alt" then return "native car has "..tostring(b.parts.F) end
 if b.hits.bumper_F then return "new bumper is bent" end
 if b.parts.R then return "rear bumper came back" end
end
local function newest()
 local best
 for i=1,3 do
  local cp=jsonReadFile("settings/shadetree_800_01_cp"..i..".json")
  if cp and cp.meta and (not best or cp.meta.serial>best.meta.serial) then best=cp end
 end
 return best
end
local function probe(k)
 ask=ask+1;answer=nil
 say(v,(look:gsub("ASK",tostring(ask))))
 for i=1,60 do wait(.1);if answer then break end end
 r[k]=assert(answer,"no reading "..k);stage(k)
 return r[k]
end
local function flat(a) return vec3(a.x,a.y,0):normalized() end
local function aim(point,offset)
 local p=point+offset
 local q=quatFromDir((-offset):normalized(),up)
 core_camera.setPosRot(0,p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
local function start(o)
 latest[o:getID()]=nil
 say(o,park.."electrics.setIgnitionLevel(3)");wait(1.6);say(o,"electrics.setIgnitionLevel(2)");wait(1)
 for i=1,25 do say(o,read);wait(.06);if (latest[o:getID()] or 0)>400 then break end end
 assert((latest[o:getID()] or 0)>400,"engine did not start")
end
local function enter(o)
 commands.setGameCamera();wait(.3)
 if be:getPlayerVehicleID(0)~=o:getID() then be:enterVehicle(0,o);wait(2) end
 assert(be:getPlayerVehicleID(0)==o:getID(),"driver not in the vehicle")
end
local function walk()
 commands.setGameCamera();wait(.3)
 if not gameplay_walk.isWalking() then gameplay_walk.toggleWalkingMode();wait(3) end
 assert(gameplay_walk.isWalking(),"driver did not step out")
end
local function bay()
 local S
 for i=1,100 do S=shadetree_workshop.input800();if S and not S.scan420 then break end;wait(.25) end
 assert(S and S.id==v:getID() and not S.scan420,"bay did not open and scan")
 return S
end
local function build() return (select(2,shadetree_workshop.state800())) end
local function save(k)
 local serial=newest().meta.serial
 shadetree_mode800.action("save")
 local cp
 for i=1,48 do wait(.25);cp=newest();if cp.meta.serial>serial then break end end
 assert(cp.meta.serial>serial,"no new checkpoint")
 proof(k,"input","Phone save, checkpoint "..cp.meta.serial)
 return cp
end
-- Reset-free placement of the project. Heading follows the requested one.
local function put(p,f)
 local q=quatFromDir(f,up)
 for i=1,3 do
  say(v,park);spawn.safeTeleport(v,p,q,true,nil,false,false,false);wait(1)
  if v:getDirectionVector():dot(f)>.9 then return end
  q=quat(0,0,1,0)*q
 end
 error("car would not line up")
end
-- West Coast's drag strip is separated from the nearest public AI nodes
-- by a continuous guard rail. Follow the actual staging loop on empty
-- pavement instead. Both legs drive the same course in opposite directions.
-- End on the pit road beside the home workshop, with room to pay out the car.
local function loop(reverse)
 local lanes=jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json").lanes
 local a={}
 for _,l in ipairs(lanes) do
  if l.shortName=="Right" then for _,w in ipairs(l.waypoints) do
   local p=w.transform.position;a[w.type]=vec3(p.x,p.y,p.z)
  end end
 end
 local axis=flat(a.endLine-a.stage)
 local across=vec3(-axis.y,axis.x,0)
 -- Through the service opening west of the light, then around the west
 -- end of the chain-link fence. The pit lane on the far side is a dead end.
 local legs={
  {-17.1,0},{-27.1,0.6},{-34.1,2.6},{-39.1,7.7},{-43,14.7},{-48,20.7},
  {-54.9,23.8},{-64.9,23.8},{-91,21},{-106,16.1},{-117,13},{-125,14},
  {-131,19},{-133,26},{-131,32},{-125,37},{-114,40},{-97.8,43.1},
  {-38.8,43.7},{8.2,44.3},{61,43.9}
 }
 local path={}
 for i=1,#legs do
  local n=legs[reverse and #legs-i+1 or i]
  path[i]=a.stage+axis*n[1]+across*n[2]
 end
 return path,axis
end
local function drive(o,path,speed,goal,cargo)
 local t={metres=0,jump=0,seconds=0,length=0,direct=(v:getPosition()-goal):length()}
 table.insert(path,1,o:getPosition())
 for i=2,#path do t.length=t.length+(path[i]-path[i-1]):length() end
 local i=2
 say(o,go)
 watch=t
 local still,snap=0,false
 while t.seconds<180 and still<8 do
  wait(0)
  t.seconds=t.seconds+dt
  if cargo then t.lost=cargo();if t.lost then break end;t.tied=true end
  local pace=o:getVelocity():length()
  t.top=math.max(t.top or 0,pace)
  still=pace<.4 and still+dt or 0
  if not snap and t.metres>74 then
   snap=true
   if cargo then doors("rolling") end
   shot("trip095-Road")
  end
  local p=o:getPosition()
  local remaining=(path[#path]-p):length()
  if i==#path and remaining<1.3+pace*pace/7 then break end
  local reach=7
  while i<#path and ((path[i]-p):length()<reach*.88 or (p-path[i]):dot(path[i]-path[i-1])>0) do i=i+1 end
  local segment=flat(path[i]-path[i-1])
  local target=path[i]-segment*math.max(0,(path[i]-p):dot(segment)-reach)
  local direction=flat(o:getDirectionVector())
  local side=vec3(direction.y,-direction.x,0)
  local off=target-p;off.z=0
  local steer=clamp((cargo and 10 or 8)*off:dot(side)/math.max(4,off:dot(off)),.85)
  local cruise=math.min(speed,4+remaining*.25,math.max(3.2,speed-8*math.abs(steer)))
  local accel=math.min(.64,math.max(0,(cruise-pace)*.22+.08))
  local brake=math.min(.35,math.max(0,(pace-cruise-.3)*.11))
  t.i=i;t.steer=steer
  say(o,string.format("input.event('parkingbrake',0,1);input.event('throttle',%.4f,1);input.event('brake',%.4f,1);input.event('steering',%.4f,1)",accel,brake,steer))
 end
 say(o,"input.event('throttle',0,1);input.event('brake',.45,1)")
 for i=1,60 do wait(.1);if o:getVelocity():length()<.2 then break end end
 say(o,park);wait(1)
 watch=nil
 t.left=(v:getPosition()-goal):length()
 return t
end
local function load(source,loc)
 local m,W=shadetree_mode800,shadetree_workshop
 local a=source.meta
 local meta={id="01",story=10,serial=1,seconds=math.floor(a.seconds or 0),updated=os.time(),location=loc,name="Alder Lab",player="Stock"}
 jsonWriteFile("settings/shadetree_800_01_cp1.json",{meta=meta,body=source.body},true)
 local row;for _,x in ipairs(shadetree_saves800.list()) do if x.id=="01" then row=x end end
 assert(row and row.ok,"checkpoint was rejected")
 if m.status()=="off" then assert(m.menu(),"no mode menu") end
 assert(m.status()=="menu",m.status())
 stage("load");m.action("load",{id="01"})
 for i=1,200 do if m.active() then break end;wait(1) end
 assert(m.active(),"no career");m.action("resume");wait(2.5)
 v=assert(m.project901(),"no project car")
 assert(v:getWheelCount()==4 and v:getJBeamFilename()=="barstow")
 local c,q=W.home800("settings/shadetree_800_01_home.json")
 return assert(c,"no home"),q
end

local function haul(source)
 local W,T=shadetree_workshop,shadetree_tow700
 local at=source.meta.location
 assert(at and at.x and not at.walking,"crash was not saved from the driver's seat")
 at.truck,at.trailer=true,true
 at.inTruck=nil
 local home,rot=load(source,at)
 assert((v:getPosition()-vec3(at.x,at.y,at.z)):length()<4,"car is not at the crash")
 assert(not W.input800(),"bay is still open")
 assert((v:getPosition()-home):length()>100,"crash is too close to home")
 local arrived=probe("arrived")
 fine(M.kept(source.proof.reading,arrived,.06))
 proof("restored","service","Crash checkpoint loaded at the strip")
 local b=build().business
 local cash,trips=b.cash,b.tow700.flatbeds
 local truck=assert(scenetree.findObject("STG700_Truck"),"truck is not out")
 local deck=assert(scenetree.findObject("STG700_Trailer"),"trailer is not out")
 walk();commands.setFreeCamera();wait(.4)

 -- Fixture. Bring the player's own rig from the yard to the car.
 stage("spot")
 doors("beforeWinch",true);wait(1.4)
 local function shift(o,p,from,to)
  local q=quatFromDir(flat(from),up):inversed()*quatFromDir(flat(to),up)
  o:setClusterPosRelRot(-1,p.x,p.y,p.z,q.x,q.y,q.z,q.w)
 end
 local function state() local a,j=T.targets390();return assert(a,"no recovery state"),j end
 local way,axis=loop(false)
 local f=-axis
 -- A marshalled course. Turn the wreck in place for the short return to
 -- staging, preserving damage and avoiding a very long run to the far exit.
 if flat(v:getDirectionVector()):dot(f)<.95 then
  say(v,park)
  shift(v,v:getPosition()+up*.03,v:getDirectionVector(),f);wait(1.3)
  assert(v:getDirectionVector():dot(f)>.95 and (v:getPosition()-vec3(at.x,at.y,at.z)):length()<4,"project not turned in place")
  fixture("turn","Wreck turned toward the start in the closed lane, in place without resetting")
 end
 say(truck,park);say(deck,"input.event('parkingbrake',1,1)")
 shift(truck,v:getPosition()+f*30+up*.5,truck:getDirectionVector(),f);wait(1.5)
 local a=state()
 assert(a.deck,"no tilt deck frame")
 shift(deck,v:getPosition()+f*13+up*.6,a.deck.f,f);wait(2)
 for i=1,6 do
  a=state()
  assert(a.deck and a.load,"deck lost the project car")
  if a.load.aligned and math.abs(a.load.x)<.09 and math.abs(a.load.y-9.5)<.3 then break end
  shift(deck,deck:getPosition()+a.deck.r*a.load.x+a.deck.f*(9.5-a.load.y)+up*.04,a.deck.f,f);wait(1.6)
 end
 assert(a.load.aligned and a.load.y>8.5 and a.load.y<11,"deck is not in front of the car")
 local function data(o) return core_vehicle_manager.getVehicleData(o:getID()).vdata.nodes end
 local ball,cup=M.hitch(data(truck),data(deck))
 assert(ball and cup,"truck and trailer have no matching hitch")
 local function gap() return deck:getPosition()+deck:getNodePosition(cup)-truck:getPosition()-truck:getNodePosition(ball) end
 local function under(back)
  for i=1,5 do
   local g=gap()+f*back
   if math.sqrt(g.x*g.x+g.y*g.y)<.03 then break end
   shift(truck,truck:getPosition()+vec3(g.x,g.y,.01),truck:getDirectionVector(),f);wait(.8)
  end
 end
 local function feet(n) say(deck,"controller.getControllerSafe('hydraulicTrailerFeet').moveFeet("..n..")") end
 under(1.5)
 -- The trailer's own powered jack sets the coupler height.
 for i=1,90 do
  local z=gap().z
  if z>-.01 and z<.05 then break end
  feet(z<0 and 1 or -1);wait(.2)
 end
 feet(0);wait(.6);under(0)
 local g=gap()
 r.hitch={g.x,g.y,g.z}
 fixture("rig",string.format("Truck and trailer placed at the car, coupler within %.3f m. Coupling, loading and the road are not placed",g:length()))
 stage("couple")
 -- The same command as the L key. Only the native hitch result counts.
 for i=1,4 do
  if state().hit then break end
  say(i%2==1 and truck or deck,"beamstate.toggleCouplers()")
  for n=1,15 do wait(.2);if state().hit then break end end
 end
 assert(state().hit,"native hitch did not latch")
 proof("coupled","input","Native coupler latched")
 wait(1);a=state()
 aim(a.deck.p,f*1.5+a.deck.r*-4.5+up*1.8);wait(.4);photo("trip095-Coupled")

 local function act(k,p,offset,delta)
  aim(p,offset);wait(.25)
  local d=build()
  local title=T.hint390(W.input800(),d)
  r.inputs[#r.inputs+1]={k=k,title=title,delta=delta}
  assert(title,k.." is out of reach")
  W.action(delta);wait(.22)
 end
 local function gear(k,delta)
  local D=state().deck
  act(k,k=="drum" and D.drum or D.valve,D.r*(-1.18)+D.u*.69-D.f*.29,delta)
 end
 local function rest(k,limit)
  for i=1,limit*4 do wait(.25);local _,j=state();if not j[k] then break end end
  local _,j=state()
  assert(not j[k],k.." did not finish");wait(.6)
  return state()
 end
 local function strap(delta)
  for i=1,2 do for n=1,2 do
   a=state();assert(a.anchors and a.anchors[i],"no tie-down")
   act("tie"..i,a.anchors[i],a.deck.r*(i==1 and -1 or 1)*1.05+a.deck.u*.81,delta)
  end end
 end
 stage("winch")
 gear("drum",0);assert(select(2,state()).line,"cable not attached")
 gear("valve",1);a=rest("ramp",31)
 assert(a.deck.slope>.085,"bed did not tilt")
 aim(a.deck.at(0,-3.7,.4),a.deck.r*(-2.53)+a.deck.u*2.8-a.deck.f*3.4);wait(.3);photo("trip095-Tilted")
 gear("drum",1);a=rest("pull",25)
 assert(a.load and a.load.seated,"car is not seated on the bed")
 strap(1);assert(select(2,state()).anchor,"car is not tied down")
 gear("valve",-1);a=rest("ramp",31)
 assert(a.deck.slope<.035 and select(2,state()).anchor,"bed is not level and secure")
 doors("loaded",true);wait(1.4)
 doors("beforeDrive")
 aim(a.deck.at(0,-2.5,1),a.deck.r*(-6.7)+a.deck.u*2.65+a.deck.f*4.5);wait(.3);photo("trip095-Rig")
 aim(a.anchors[1],a.deck.r*(-1.9)+a.deck.u*1.1-a.deck.f*.8);wait(.3);photo("trip095-Tied")
 proof("loaded","input","Winched, tied and levelled with the player's controls")
 feet(-1);wait(9);feet(0)
 say(deck,"input.event('parkingbrake',0,1)")

 stage("road")
 enter(truck);start(truck)
 local t=drive(truck,way,7,home,function()
  local s,j=T.targets390()
  if not s or not s.hit then return "trailer uncoupled" end
  if not j.anchor or not s.load or not s.load.seated then return "car came loose on the bed" end
 end)
 doors("parked");wait(.2)
 r.haul=t;stage("parked")
 fine(M.trip(t,true))
 assert(t.metres>385,"haul via service loop too short")
 proof("haul","driven",string.format("%.0f m on the bed, %.0f m from home",t.metres,t.left))
 say(truck,park.."electrics.setIgnitionLevel(0)");say(deck,"input.event('parkingbrake',1,1)")
 walk();photo("trip095-Arrived")

 stage("unload")
 commands.setFreeCamera();wait(.4)
 strap(-1);assert(not select(2,state()).anchor,"straps still tight")
 gear("drum",0);assert(select(2,state()).line,"cable not attached")
 gear("valve",1);a=rest("ramp",31)
 assert(a.deck.slope>.085,"bed did not tilt")
 gear("drum",-1);a=rest("pull",25)
 assert(a.load and a.load.y>=9.6,"car is still on the bed")
 gear("drum",0);assert(not select(2,state()).line,"cable not stowed")
 gear("valve",-1);a=rest("ramp",31)
 assert(not T.busy410(),"rig is still loaded")
 aim(v:getPosition(),f*-3.8+a.deck.r*-3.6+up*1.7);wait(.3);photo("trip095-Unloaded")
 proof("unloaded","input","Paid out and stowed with the player's controls")

 stage("apron")
 local ahead,side=rot*vec3(0,1,0),rot*vec3(1,0,0)
 local apron=home-ahead*12.5+up*.3
 for _,o in ipairs({truck,deck}) do assert((o:getPosition()-apron):length()>8,"rig is blocking the bay") end
 local where=v:getPosition()
 t.unloaded={where.x,where.y,where.z}
 -- A door can pop open during unloading. safeTeleport will shift an
 -- open car sideways for clearance, outside the entry driver's lane.
 -- Check the actual starting position before counting any driven metres.
 doors("unloaded",true);wait(1.4)
 r.approaches={}
 for i=0,3 do
  local launch=apron-ahead*(1.5*i)
  for _,o in ipairs({truck,deck}) do assert((o:getPosition()-launch):length()>8,"rig is blocking the approach") end
  assert((where-launch):length()<100,"unloaded too far from the garage")
  put(launch,ahead)
  doors("approach"..i,true);wait(1.4)
  local start=v:getPosition()-home
  local x,y=start:dot(side),start:dot(ahead)
  table.insert(r.approaches,{x=x,y=y})
  if math.abs(x)<.75 and y< -10.5 and y> -20 then break end
  assert(i<3,"safe placement did not find a clear lane on the apron")
 end
 local carried=(where-v:getPosition()):length()
 assert(carried<100,"unloaded too far from the garage")
 fixture("apron",string.format("Car moved %.0f m from the trailer to the apron without a reset. Entry to the bay is driven",carried))
 enter(v);start(v)
 say(v,go)
 local e={metres=0,jump=0};watch=e
 for i=1,2600 do
  wait(0)
  local off=v:getPosition()-home
  local x,y=off:dot(side),off:dot(ahead)
  local n=v:getDirectionVector()
  local h=math.deg(math.atan2(n:dot(side),n:dot(ahead)))
  local speed=v:getVelocity():length()
  if y>=-.15-speed*speed/8 or math.abs(x)>1.6 then break end
  say(v,"input.event('throttle',"..(speed<1.5 and .17 or 0)..",1);input.event('brake',"..(speed>2 and .2 or 0)..",1);input.event('steering',"..clamp(-.2*x-.02*h,.35)..",1)")
 end
 say(v,park);wait(1.2);watch=nil
 local off=v:getPosition()-home
 r.entry={x=off:dot(side),y=off:dot(ahead),metres=e.metres,jump=e.jump}
 assert(e.jump==0 and e.metres>9 and math.abs(r.entry.x)<1.05 and math.abs(r.entry.y)<1.4,"car was not driven into the bay")
 proof("bay","driven",string.format("%.1f m into the bay",e.metres))
 say(v,park.."electrics.setIgnitionLevel(0)");wait(1)
 walk()
 local S=bay()
 local shop=probe("shop")
 fine(M.kept(arrived,shop,.08))
 local d=S.data
 assert(d.vehicle600.damage420 and d.vehicle600.damage420.bumper_F and d.vehicle600.impact410.bumper_F,"bay lost the bent bumper")
 assert(d.vehicle600.panels.bumper_R==0,"bay restored the missing bumper")
 assert(d.business.tow700.flatbeds==trips and d.business.cash==cash,"own rig was charged as a flatbed")
 commands.setFreeCamera();wait(.3)
 aim(home+ahead*1.6+up*.4,side*2.3+ahead*2.6+up*1);wait(.3);photo("trip095-Home")
 commands.setGameCamera();wait(.4)
 local cp=save("haulSaved")
 jsonWriteFile("settings/Haul095.json",{proof={kind="haul",haul=t,crash=source.proof.impact,reading=shop},meta=cp.meta,body=cp.body},true)
 r.summary=string.format("Hauled %.0f m   drift %.3f m   no flatbed charge",t.metres,M.crush(arrived,shop))
end

local function rebuild(source)
 local W,C,U=shadetree_workshop,shadetree_coach600,shadetree_undercar
 local strip=assert(shadetree_strip)
 fine(M.repairable(source.body))
 local a
 M.donor095(source.body)
 fixture("donorTravel","Pickup travel between yard and shop omitted. Yard transaction and loading handled through APIs.")
 local loc=source.meta.location
 if loc then loc.truck,loc.trailer,loc.inTruck=nil,nil,nil end
 local home,rot=load(source,loc)
 walk()
 local S=bay()
 local bent=probe("bent")
 assert(S.data.vehicle600.panels.bumper_R==0,"rear bumper fitted at the shop")
 if bent.parts.R then
  local cfg=core_vehicle_manager.getVehicleData(v:getID()).config
  r.mask095=M.mask095(S,C.find(cfg.partsTree,"barstow_bumper_R"),v)
  proof("rear","mesh","Rear slot empty, every native mesh hidden in workshop. Native absence checked on the road.")
 end
 fine(M.kept(source.proof.reading,bent,.06,r.mask095))
 local d=S.data
 a=C.ensure(d)
 if a.impact410 and a.impact410.frame then
  stage("frame")
  local cost=math.min(900,200+math.ceil(a.impact410.frame/5)*35)
  local cash=d.business.cash
  local m=shadetree_mode800
  assert(shadetree_crash410.status(S,d).price==cost,shadetree_crash410.status(S,d).text)
  m.phone("tow");wait(.4);m.action("frame410");wait(6)
  S=bay();d=S.data;a=C.ensure(d)
  assert(cash-d.business.cash==cost and not a.impact410.frame,"frame repair was not billed once")
  proof("frame","service","$"..cost)
 end
 commands.setFreeCamera();wait(.5)
 local function spot(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 -- Aim as a player would. Try another angle when something is in the way.
 local function use(k,angles,delta)
  local seen
  for _,o in ipairs(angles) do
   aim(assert(S.coachTargets and S.coachTargets[k],k.." is not available"),S.rot*vec3(o[1],o[2],o[3]));wait(.18)
   local way,key=W.focus240()
   seen=tostring(way).."/"..tostring(key)
   if key==k or way=="body" and not key then
    r.inputs[#r.inputs+1]={k=k,delta=delta}
    W.action(delta);wait(.25)
    return
   end
  end
  error(k.." is blocked by "..seen)
 end
 local function bolts(want)
  for i=1,2 do
   local side=i==1 and -1 or 1
   S.bare10=nil
   assert(shadetree_tools1000.select(d,"combo","9/16"))
   for n=1,6 do
    local row=a.fasteners120 and a.fasteners120.bumper_F
    if (row and row[i] or 3)==want then break end
    use("pin120_bumper_F"..i,{{0,.8,-.2},{side*.3,.75,-.2},{0,.6,-.24},{side*.5,.5,-.2},{0,.9,.1}},want==0 and -1 or 1)
   end
   local row=a.fasteners120 and a.fasteners120.bumper_F
   assert((row and row[i] or 3)==want,"bolt "..i.." "..tostring(S.notice))
  end
 end
 local front={{0,1.45,.35},{.4,1.4,.4},{-.4,1.4,.4}}
 stage("remove")
 aim(spot(0,-2.65,.48),S.rot*vec3(1.8,-2.7,.95));wait(.4);photo("trip095-Rear")
 aim(spot(0,2.1,.45),S.rot*vec3(1.5,2.2,.8));wait(.3);photo("trip095-Bent")
 bolts(0);use("bumper_F",front,0)
 assert(S.coach and S.coach.held=="bumper_F1","bent bumper not lifted "..tostring(S.notice))
 aim(spot(2.78,-.97,.008),S.rot*vec3(.15,.12,1.48));wait(.24);W.action(0);wait(.6)
 assert(a.loose120 and a.loose120.bumper_F1 and a.panels.bumper_F==0,"bent bumper not set down "..tostring(S.notice))
 aim(spot(2.78,-.97,.1),S.rot*vec3(-1.6,.9,1.2));wait(.3);photo("trip095-Removed")
 stage("fit")
 local rack
 for k in pairs(S.coachTargets or {}) do if k:match("^rack%d+_bumper_F$") then rack=k end end
 use(assert(rack,"donor is not on the rack"),{{1.3,0,.3},{1.1,-.4,.4},{1.1,.4,.4},{.9,0,.6}},0)
 assert(S.coach and S.coach.held=="bumper_F2","used bumper not lifted "..tostring(S.notice))
 use("bumper_F",front,0)
 assert(a.panels.bumper_F==2,"used bumper not fitted "..tostring(S.notice))
 assert(C.fault(d),"loose bumper passed the road check")
 bolts(3)
 fine(M.swap(d))
 assert(C.valid(d) and U.valid(d),"build record is invalid")
 fine(C.fault(d));fine(U.fault(d))
 aim(spot(0,2.1,.45),S.rot*vec3(1.5,2.2,.8));wait(.3);photo("trip095-Fitted")
 proof("bumper","input","Unbolted, lifted, set down, fitted and tightened by aim and wheel")
 save("repairSaved")

 stage("leave")
 enter(v)
 for i=1,60 do wait(.25);if not W.input800() and not W.rebind then break end end
 assert(not W.input800() and not W.rebind,"bay did not close");wait(2.2)
 v=assert(shadetree_mode800.project901())
 enter(v)
 local rebuilt=probe("rebuilt")
 fine(M.others(bent,rebuilt));fine(M.swap(build()))
 start(v)
 local ahead,side=rot*vec3(0,1,0),rot*vec3(1,0,0)
 local e={metres=0,jump=0};watch=e
 say(v,go)
 for i=1,2600 do
  wait(0)
  local off=v:getPosition()-home
  local x,y=off:dot(side),off:dot(ahead)
  local n=v:getDirectionVector()
  local h=math.deg(math.atan2(n:dot(side),n:dot(ahead)))
  local speed=v:getVelocity():length()
  if y<-14 or math.abs(x)>1.8 then break end
  -- Arcade mode selects reverse from the brake pedal.
  say(v,"input.event('throttle',0,1);input.event('brake',"..(speed<2 and .28 or 0)..",1);input.event('steering',"..clamp(.02*(h-6*x),.25)..",1)")
 end
 say(v,park);wait(1.2);watch=nil
 r.exit={metres=e.metres,jump=e.jump}
 assert(e.jump==0 and e.metres>12,"car was not driven out of the bay")
 proof("exit","driven",string.format("%.1f m out of the bay",e.metres))
 photo("trip095-Out")

 stage("return")
 local alder=assert(jsonReadFile("levels/west_coast_usa/dragstrips/alderStrip_main.strip.json"))
 local pts={}
 for _,l in ipairs(alder.lanes) do
  if l.shortName=="Right" then for _,w in ipairs(l.waypoints) do
   local p=w.transform.position;pts[w.type]=vec3(p.x,p.y,p.z)
  end end
 end
 local f=(pts.endLine-pts.stage):normalized()
 local right=vec3(f.y,-f.x,0)
 local lane={name="Right",origin=pts.stage,f=f,right=right}
 local way=loop(true)
 local p=assert(source.proof.haul.unloaded,"no recorded unloading location")
 local first=vec3(p[1],p[2],p[3])
 local moved=(v:getPosition()-first):length()
 local direct=(v:getPosition()-pts.stage):length()
 assert(moved<100 and (first-table.remove(way,1)):length()<38,"not at the original unloading location")
 put(first+up*.1,flat(way[1]-first))
 assert((v:getPosition()-first):length()<4,"placement missed the unloading location")
 fixture("street",string.format("Car moved %.0f m from the apron to the same pit road. The loop is driven",moved))
 enter(v);start(v)
 local t=drive(v,way,8,pts.stage-f*25)
 r.back=t;stage("arrived")
 fine(M.trip(t))
 assert(t.metres>=direct and t.metres>285,"return via service loop too short")
 proof("return","driven",string.format("%.0f m, %.0f m from the start",t.metres,t.left))

 stage("align")
 local q=quatFromDir(f,up)
 local function align(p)
  say(v,park)
  spawn.safeTeleport(v,p,q,true,nil,false,false,false)
  wait(.12);say(v,park.."electrics.setIgnitionLevel(0)");wait(.85)
 end
 local grid=pts.stage-f*3+up*.2
 for attempt=1,3 do
  local target=grid
  for i=1,5 do
   align(target)
   local _,x,y,h=strip.axle(v,lane)
   r.pose={x,y,h}
   if math.abs(h)>90 then q=quat(0,0,1,0)*q
   elseif math.abs(x)<.04 and math.abs(y+5.06)<.04 and math.abs(h)<1 then break
   else target=target-right*x-f*(y+5.06) end
  end
  if math.abs(r.pose[1])<.05 and math.abs(r.pose[2]+5.06)<.05 and math.abs(r.pose[3])<1 then break end
  if attempt<3 then align(grid-f*28) end
 end
 assert(math.abs(r.pose[1])<.05 and math.abs(r.pose[2]+5.06)<.05 and math.abs(r.pose[3])<1,"front axle outside staging target")
 fixture("grid","Placed behind the beams. Staging and the pass are driven")
 wait(1);start(v);photo("trip095-Grid")
 stage("tree")
 assert(strip.enter290(1) and strip.enabled(),"Alder timing unavailable")
 say(v,go.."input.event('throttle',.16,1)")
 for i=1,1300 do
  local _,x,y,h,speed=strip.axle(v,lane)
  if y>=-.06-speed*speed/16-speed*.04 then break end
  say(v,"input.event('throttle',"..(speed<.78 and .18 or 0)..",1);input.event('brake',"..(speed>1 and .23 or 0)..",1)")
  wait(.015)
 end
 say(v,park);wait(.45)
 for i=1,1600 do
  local p=strip.status()
  if not p or p.state=="foul" or p.light==4 then break end
  wait(.012)
 end
 r.tree=deepcopy(strip.status() or {})
 assert(r.tree.light==4,r.tree.message or "no green")
 stage("running")
 say(v,go.."input.event('throttle',1,1)")
 local elapsed,launch=0,false
 for i=1,5500 do
  wait(0);elapsed=elapsed+dt
  local _,x,y,h=strip.axle(v,lane)
  local vel=v:getVelocity()
  if vel:dot(f)>1 then say(v,"input.event('steering',"..clamp(-.008*x-.026*vel:dot(right)-.004*h,.075)..",1)") end
  if not launch and y>4 then launch=true;shot("trip095-Launch") end
  local p=strip.status()
  if not p or p.state=="results" or p.state=="foul" or y>405 or math.abs(x)>4 or elapsed>30 then break end
 end
 r.slip=deepcopy(strip.status() or {})
 say(v,"input.event('throttle',0,1);controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('brake',.60,1)")
 stage("brake")
 for i=1,700 do
  local _,x,y,h,s=strip.axle(v,lane)
  if s<.5 then break end
  say(v,"input.event('steering',"..clamp(-.015*x-.024*v:getVelocity():dot(right)-.008*h,.11)..",1)");wait(.02)
 end
 say(v,park);wait(1.2);photo("trip095-Slip")
 assert(r.slip.state=="results" and r.slip.quarter,r.slip.message or "missing slip")
 proof("pass","driven",string.format("%.3f @ %.2f mph",r.slip.quarter,r.slip.quarterSpeed))
 fine(M.swap(build()))
 r.summary=string.format("Used bumper fitted   returned %.0f m   quarter %.3f",t.metres,r.slip.quarter)
end

local function main()
 stage("start");wait(23)
 up=vec3(0,0,1)
 settings.setValue("fpsLimitBackgroundEnabled",false)
 assert(shadetree_mode800 and shadetree_workshop and shadetree_tow700 and shadetree_crash410 and shadetree_coach600 and shadetree_saves800)
 assert(FS:fileExists("settings/wearView513Lab.json") and not FS:fileExists("settings/shadetree_800_01.json"),"not a fresh lab")
 local second=FS:fileExists("settings/Haul095.json")
 assert(second or FS:fileExists("settings/Crash095.json"),"copy Crash095.json or Haul095.json into the lab settings")
 assert(not (second and FS:fileExists("settings/Crash095.json")),"copy only one export, so the leg is not ambiguous")
 local kind=second and "haul" or "crash"
 local source=jsonReadFile(second and "settings/Haul095.json" or "settings/Crash095.json")
 fine(M.source(source,kind))
 assert(shadetree_scenarios.validStory(source.body,10),"invalid From Scratch save")
 r.leg=second and "repair" or "haul"
 if second then rebuild(source) else haul(source) end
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
  if v then pcall(say,v,park) end
  pcall(shot,"trip095-Failure")
  r.failedStage=r.stage
  r.error=tostring(msg);stage(r.stage or "error");return
 end
 delay=msg or .01
end
return M
