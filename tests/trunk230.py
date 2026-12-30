"""Walk-up trunk controls, matched jets and exchange. No test cart or inspection required."""
from pathlib import Path
exec(Path('tests/toolbox112.py').read_text(encoding='utf8').split('vm.execute("""\nshadetree_scenarios=nil')[0])
for name in 'accessories systems front1100 service maintenance surgery parts120 efi120 diagnosis'.split():
    vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf8'))
for name in ('stgPerformance','stgCarb'):
    vm.globals()[name]=vm.execute(Path('mod/lua/vehicle/extensions',name+'.lua').read_text(encoding='utf8'))
# Exercise both modes using the same vehicle fixture as the activation suite.
motor=Path('tests/nitrous170.py').read_text(encoding='utf8').split('-- Vehicle: both modes keep the same limits.')[1].split('-- First purchase while')[0]
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
shadetree_scenarios=nil
shadetree_systems.sound=function() end
shadetree_spark={sound=function() end}
gameplay_walk={isWalking=function()return true end}
ColorF=function()end
quatFromDir=function()return Q end
debugDrawer={drawSphere=function()end}
local A,B,D,T,U,P,H,C=shadetree_assembly,shadetree_systems,shadetree_direct1000,shadetree_tools1000,shadetree_bay1000,shadetree_performance,shadetree_health,stgCarb
local d=A.new()
local shop=shadetree_business.ensure(d)
shop.cash=2000
shop.economy=true
d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
d.wing=0;d.bolts={0,0,0,0}
d.tune=shadetree_tune.new()
U.prepare(d)
local S={data=d,id=50,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,1.33,1),objects={},bench=vec3(-2.85,0,0),standStage="vehicle"}
local placed={}
local function aim()end
local function position()
 assert(not S.diagnosis and D.prepare(S))
 local function spawn(k,model) S.objects[k]=model end
 local function move(k,p,q) placed[k]=p end
 shadetree_service.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 shadetree_diagnosis.position(S,spawn,move,Q)
 D.finish(S)
end
local function round()
 U.reconcile(S)
 assert(A.valid(d),"save rejected")
 d=reload_save(d);S.data=d
 U.prepare(d)
 assert(A.valid(d),"load rejected")
end
local function seat(id)
 S.grip10="unit_"..(({line="p5lineLoose120",low="p5gasketA186",top="p5gasketB186",studs="p5studs186",harness="p5loom186"})[id] or "p5"..id)
 assert(d.bay1000.items[S.grip10],id)
 position()
 look(S.diagnosisTargets[id])
 local ok,msg=U.act(S,"use",0,aim)
 assert(ok and not S.grip10,msg or id)
 round()
 return msg
end
local function point(id,dx)
 position()
 local p=assert(S.kitTargets120[id],id)
 eye=p.y<0 and vec3(-.31,-3.04,1.57) or vec3(p.x<0 and -1.0 or 1.0,1.38,1.55)
 f=(p+vec3(dx or 0,0,0)-eye):normalized()
 local h=D.pick(S,eye,f)
 assert(h and h.id==id,"expected "..id.." got "..tostring(h and h.id))
 local title,label=U.hint(S,aim)
 assert(label==h.label,tostring(label).." differs from "..h.label)
 return label
end
local function action(id,delta)
 point(id)
 return U.act(S,delta and "scroll" or "use",delta or 0,aim)
end
""" + motor + """
sync()
run(.4,0,0)
assert(P.buy(d,1) and shop.cash==1305)
run(.4,0,0)
assert(d.performance.lb==10)
round()
for _,k in ipairs({"studs","low","plate","top","blue","red","feedT","bottle","line","switch","harness"}) do seat(k) end
assert(T.select(d,"combo","1/2"))
local p=d.performance
do
 local was=shadetree_battery130
 local access=assert(loadfile("mod/lua/ge/extensions/shadetree/battery130.lua"))()
 shadetree_battery130=access
 local lid=0
 local previous=core_vehicle_manager
 local data={vdata={nodes={{name="t6",cid=31},{name="tb4",cid=32}}}}
 core_vehicle_manager={getVehicleData=function()return data end}
 local prevPos=car.getPosition
 function car:getPosition()return vec3(0,-2.39,.64)end
 function car:getNodePosition(id)return vec3(0,0,id==31 and lid or 0)end
 controller={getControllerSafe=function(name)assert(name=="trunkCoupler");return {detachGroup=function()lid=.64 end}end}
 position()
 assert(S.lock230 and not S.kitTargets120.valve and not S.diagnosisTargets.bottle and not S.kitTargets120.coupling230)
 eye=vec3(0,-3.2,1.6);f=(vec3(0,-2.44,.76)-eye):normalized()
 assert(U.hint(S,aim)=="Trunk" and lid==0)
 assert(U.act(S,"use",0,aim) and lid>.28)
 position()
 assert(U.hint(S,aim)~="Trunk" and S.kitTargets120.valve)
 car.getPosition=prevPos
 core_vehicle_manager=previous
 shadetree_battery130=was
 S.nodes120=nil
end
-- Screwed down hard: everything looks right and nothing comes off by hand.
d.bay1000.stops120=nil
for _,id in ipairs({"valve","bottle"}) do
 for i=-1,1 do point(id,i*(id=="bottle" and .1 or .009)) end
end
position()
assert(not S.objects.p5frost186_fixline2)
assert(not action("bottle") and not S.grip10)
-- A jet sits under each tube nut. Undo the nut, swap the jet with E.
local function jet(k)
 local id="fix"..k.."2"
 d.bay1000.stops120={[id]=0}
 position()
 local p=assert(S.serviceTargets[id],id)
 eye=vec3(p.x<0 and -.62 or .62,1.33-.35,1.62);f=(p-eye):normalized()
 local h=D.pick(S,eye,f)
 assert(h and h.id==id,"expected "..id.." got "..tostring(h and h.id))
 local _,label=U.hint(S,aim)
 assert(label:match("Swap the %d+ hp jet"),label)
 return U.act(S,"use",0,aim)
end
assert(jet("blue") and p.jet==2 and jet("red") and p.fuel==2)
for k=3,4 do
 for _,j in ipairs({{"blue","jet"},{"red","fuel"}}) do
  assert(jet(j[1]));position()
  local name="insert_"..j[2]..k
  assert(S.objects[name]=="p5insert230_"..k and placed[name].z>0)
 end
end
assert(jet("blue") and jet("red") and p.jet==1 and p.fuel==1)
-- Nothing is screwed to the valve yet: the line's far end hangs beside it.
assert(not action("valve") and p.free230)
assert(action("coupling230") and not p.free230)
assert(d.bay1000.stops120.fixline2==0)
d.bay1000.stops120=nil
assert(action("valve") and p.open)
position()
assert(placed.p5bottleOpen230.z>0 and placed.p5bottle.z<0 and placed.p5tail230.z>0)
assert(not jet("blue"))
assert(not shadetree_performance.wet186.couple(d))
assert(not action("bottle"))
d.bay1000.stops120=nil
d.loc.quad=0; d.links.fuel=true; d.links.vacuum=true; d.links.throttle=true; d.bolts={3,3,3,3}
sync()
assert(P.cabin(d,"arm",50))
-- Three plugs hang loose: the switch is on and nothing happens.
C.spray(true)
assert(run(.4,4100,1).hp==0)
for _,k in ipairs({"wireP","wireS","wireT"}) do assert(shadetree_performance.wet186.plug(d,k)) end
sync()
C.spray(true)
local v=run(.6,4100,1)
assert(v.hp>40 and p.lb<10,v.reason)
-- What is loose reaches the running engine: less fuel, less nitrous, a bottle that empties itself.
local N=require("power120")
local function spray(stops,wet,lb)
 d.bay1000.stops120=stops;p.wet186=wet or {};p.lb=lb or 9
 p.rev=p.rev+1
 sync();C.power120(unpacked(N.packet(d)));C.spray(true)
 local v=run(.8,4100,1)
 return v.hp,v.lambda or v.afr or 0,p.lb,v
end
local hp,_,lb=spray(nil)
assert(N.packet(d)=="nil","a tight plain kit keeps its old calibration")
local weak=spray({fixblue2=0});assert(weak<hp*.75,weak.." "..hp)
local _,_,left=spray({fixline1=0});assert(left<lb-.04,left.." "..lb)
local starve=spray(nil,{roll=-1},3);assert(starve<hp*.7,starve)
local full=spray(nil,{roll=0},9);assert(full>hp*.95)
local dry=spray({fixfeedT1=0,fixfeedT2=0});assert(dry>0)
d.bay1000.stops120=nil;p.wet186={};p.rev=p.rev+1;sync();C.power120(nil);C.spray(true);run(.2,4100,1)
print("PASS loose pieces reach the engine",string.format("%.0f hp tight, %.0f loose tube, %.0f wrong side up",hp,weak,starve))
C.spray(false)
assert(P.cabin(d,"arm",50))
assert(action("valve") and not p.open)
assert(P.buy(d,2) and d.business.cash==1256)
assert(P.buy(d,2) and d.business.cash==1256)
-- Its nut holds it. Then it screws off by hand.
position();assert(not S.kitTargets120.coupling230)
d.bay1000.stops120={fixline2=0}
assert(action("coupling230") and p.free230 and not (d.bay1000.stops120 or {}).fixline2)
d.bay1000.stops120={fixbottle1=0,fixbottle2=0}
assert(not action("valve"))
local used=p.lb
round()
assert(d.performance.free230 and d.performance.lb==used)
assert(action("bottle") and S.grip10=="unit_p5bottle")
round()
assert(not d.performance.bottle and d.performance.line and d.performance.free230)
S.grip10=nil
point("coupling230")
assert(placed.p5cradle230.z>0 and placed.p5bottle.z<0)
assert(not action("coupling230") and d.performance.free230)
S.grip10="unit_p5bottle"
assert(seat("bottle"):match("exchanged"))
assert(d.performance.lb==10 and not d.performance.refill)
assert(action("coupling230") and not d.performance.free230 and d.bay1000.stops120.fixline2==0)
position()
assert(placed.p5cradle230.z<0 and placed.p5cradleShut186.z>0 and placed.p5bottle.z>0)
S.inspect105=true
assert(action("valve") and action("valve"))
assert(T.current(d).size=="1/2")
assert(P.receive(d,d.performance.rev..",0,0,0,875,0,0,2,0"))
assert(P.indicator(d):find("Empty"))
print("PASS direct trunk and jets, spanner stays selected, activation, closed/empty HUD, exchange, reload")
""")
