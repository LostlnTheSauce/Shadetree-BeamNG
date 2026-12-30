"""No guided aim. Exercise direct battery swap, persisted partial charge and charger skip."""
from pathlib import Path
exec(Path('tests/parts120.py').read_text().split('vm.execute("""\npackage.path=')[0])
for name in ('battery130','clock600','finish'):
 vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.globals().vehicle130=vm.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text(encoding="utf8"))
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
shadetree_scenarios=nil
shadetree_systems.sound=function() end
shadetree_spark={sound=function() end}
gameplay_walk={isWalking=function() return true end}
local A,B,D,T,P,X,Y,C,K=shadetree_assembly,shadetree_bay1000,shadetree_direct1000,shadetree_tools1000,shadetree_parts120,shadetree_accessories,shadetree_systems,shadetree_battery130,shadetree_clock600
local d=A.new()
local b=shadetree_business.ensure(d)
d.systems=Y.new();d.systems.charge=7
B.prepare(d)
local S={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,.75),objects={},bench=vec3(-2.85,0,0),standStage="vehicle"}
local function round()
 B.reconcile(S)
 assert(A.valid(d),"save rejected")
 d=reload_save(d);S.data=d
 B.prepare(d)
 assert(A.valid(d),"load rejected")
end
local e={idleAV=68,idleAVOverwrite=0,outputAV1=10,ignitionCutTime=0,starterTorque=250,starterEngagedCoef=1}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function() return e end}
electrics={values={throttle_input=0,ignitionLevel=2}}
obj={getID=function()return 50 end,queueGameEngineLua=function() end}
local function starter(on)
 local value,blocked=A.fault(d)
 vehicle130.set(value,blocked,1,0,d.serial,5,100,0,0,nil,assert(loadstring("return "..Y.packet(d)))())
 for i=1,20 do vehicle130.updateGFX(.02) end
 assert((e.starterTorque>0)==on,"starter torque "..e.starterTorque)
end
local function mask(work,battery,lead,second)
 local v={getID=function()return 1 end,getJBeamFilename=function()return "barstow" end,queueLuaCommand=function()end}
 local alpha={}
 function v:setMeshAlpha(n,k) alpha[k]=n end
 local bodies={}
 for _,k in ipairs({"barstow_engbay_radsupport","sg4_casting","sg4_m4battery1","sg4_m4ground","sg4_batteryTray130"}) do bodies[#bodies+1]={mesh=k} end
 core_vehicle_manager={getVehicleData=function() return {config={partsTree={}},vdata={flexbodies=bodies}} end}
 shadetree_installed.apply(v,d,work,second)
 assert(alpha.sg4_casting==((not work or second) and 1 or 0))
 assert(alpha.barstow_engbay_radsupport==0 and alpha.sg4_batteryTray130==(work and 0 or 1))
 assert(alpha.sg4_m4battery1==battery and alpha.sg4_m4ground==lead)
end
local seen={}
local function position()
 assert(D.prepare(S))
 local function spawn(k,model) S.objects[k]=model end
 local function move(k,p,q) seen[k]=p end
 shadetree_service.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 C.position(S,spawn,move,Q)
 D.finish(S)
end
local function aim() end
local function point(id,dx,dy)
 position()
 local p=assert(S.serviceTargets[id] or S.maintenanceTargets[id],id)
 eye=vec3(1.10,.79,1.50)
 f=(p+vec3(dx or 0,dy or 0,0)-eye):normalized()
 local h=D.pick(S,eye,f)
 assert(h and h.id==id,"expected "..id.." got "..tostring(h and h.id))
end
local function use(id)
 point(id)
 return B.act(S,"use",0,aim)
end
local function turn(id,delta)
 point(id)
 return B.act(S,"scroll",delta,aim)
end
local function clamp(id,delta)
 assert(T.select(d,"combo","1/2"))
 for i=1,3 do
  assert(turn(id,delta)) -- first stroke of the spanner
  local ok,msg=turn(id,delta)
  assert(ok,tostring(msg))
  assert(C.level142(d.systems,id)==(delta<0 and 3-i or i))
  if i<3 then
   assert(not d.systems.links[id] and not use("battery"))
   assert(not Y.renew120(d,id,0))
   round()
  end
 end
 return true
end
-- 1.8.6: the crossbar over the case, two 1/2 in nuts.
local function nuts(delta)
 assert(T.select(d,"combo","1/2"))
 for i=1,2 do
  local id="fixbayhold"..i
  assert(delta>0 or not use("battery"))
  for n=1,3 do turn(id,delta);assert(turn(id,delta)) end
  assert(P.level(d,id)==(delta<0 and 0 or 3))
 end
 round()
end
local function lookAt(x,y,z)
 position()
 eye=vec3(C.station.x,C.station.y-1.0,C.station.z+1.37)
 f=(vec3(C.station.x+x,C.station.y+y,C.station.z+z)-eye):normalized()
 return B.hint(S,aim)
end
for _,id in ipairs({"ground","positive","battery"}) do
 for _,x in ipairs({-.012,0,.012}) do point(id,x) end
end
-- 0.99: a weak battery is the player's to find.
assert(not C.guide(d))
starter(false)
mask(true,0,0);mask(false,1,1)
shadetree_workshop.lastVitals=function() return {rpm=820,id=d.serial} end
assert(T.select(d,"combo","1/2"))
assert(not turn("ground",-1))
shadetree_workshop.lastVitals=function() return nil end
assert(not use("ground"))
assert(T.select(d,"combo","9/16"))
assert(not turn("ground",-1))
assert(not use("battery"))
assert(clamp("ground",-1));assert(A.fault(d)==-1)
Y.cable120.set(d.systems,"ground",30)
assert(turn("clipGround130",1) and Y.cable120.amount(d.systems,"ground")<30)
Y.cable120.set(d.systems,"ground",0)
assert(not use("battery"))
assert(clamp("positive",-1));nuts(-1)
assert(not S.serviceTargets.fixbattery1)
assert(use("battery"))
assert(S.grip10=="unit_m4battery1" and d.systems.fitted.battery==0)
assert(Y.packet(d):match('^"%d+,%d+,0,'))
assert(not Y.act(d,"charger"))
starter(false)
mask(false,0,0)
local n,tip=lookAt(.17,0,.95)
assert(n=="Battery charger" and tip:find("Dock"),n)
assert(B.act(S,"use",0,aim));assert(not S.grip10)
round()
S.wake10=true
for i=1,35 do B.step(S,.02) end
assert(P.location(d,"m4battery1")=="On charger")
assert(not P.recover(d,"m4battery1"))
-- Time spent on a customer's stand must leave both car and charger visible.
mask(true,0,0,true)
local project={data=A.new(),primary1000=d,objects={},centre=S.centre,rot=Q,transfer={stage="stand"}}
local function charger()
 C.position(project,function(k,m) project.objects[k]=m end,function(k,p,q) seen[k]=p end,Q)
 assert(seen.battery130_parked_m4battery1.z>.9 and seen.battery130_leads130)
 assert(not (project.data.bay1000 and project.data.bay1000.items.unit_m4battery1))
end
charger()
assert(K.skip(d,1))
charger()
n,tip=lookAt(-.16,-.14,1.055)
assert(n=="Battery charger" and tip:find('37%%'),tip)
n,tip=lookAt(.17,0,1.075)
assert(n:find("37%%") and tip:find("early"),tostring(n)..' '..tostring(tip))
assert(B.act(S,"use",0,aim));assert(S.grip10=="unit_m4battery1")
local soc=d.systems.values120.m4battery1
assert(soc>37 and soc<38)
K.skip(d,1)
lookAt(-.169,-.14,1.06)
assert(B.act(S,"use",0,aim));assert(not S.grip10)
round()
local before=K.minutes(d)
lookAt(-.169,-.14,1.06)
assert(B.act(S,"use",0,aim))
assert(K.minutes(d)-before==125)
assert(C.guide(d).title=="Battery charged")
round()
n,tip=lookAt(.17,0,1.065)
assert(n:find("100%%"))
assert(B.act(S,"use",0,aim))
assert(S.grip10=="unit_m4battery1")
assert(use("battery"))
assert(not S.grip10 and d.systems.charge==100)

assert(P.level(d,"fixbayhold1")==0 and P.level(d,"fixbayhold2")==0 and not P.fault(d))
nuts(1)
assert(not use("clipPositive130"))
assert(clamp("positive",1));assert(A.fault(d)==-1)
starter(false)
mask(false,1,0)
assert(clamp("ground",1));assert(A.fault(d)==0)
assert(not C.guide(d))
starter(true)
mask(false,1,1)
round()
assert(Y.packet(d):match('^"%d+,10000,1,'))
assert(not shadetree_parts120.bay186.flash)
local full=d.systems.charge
assert(clamp("positive",-1));assert(shadetree_parts120.bay186.flash and d.systems.charge<full);assert(clamp("ground",-1));nuts(-1)
S.inspect105=true

assert(use("battery"))
position()
assert(seen["battery130_m4battery1"].z< -20)
assert(seen["battery130_free130positive"].z>.5 and seen["battery130_free130ground"].z>.5)
print("PASS battery centers and offsets, wrong tool, three stops with partial saves, charger skip, refit and starter")
""")

