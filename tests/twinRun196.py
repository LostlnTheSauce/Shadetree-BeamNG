"""1.9.6: two wet plates on a 6-71 and 8-71 in the running car. From trunk230: walk-up trunk controls, matched jets and exchange. No test cart or inspection required."""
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
d.bay1000.stops120=nil;p.wet186={}
local K=shadetree_performance
local function twin(jet,two,size)
 local r=K.newRoots();r.owned["s"..size]=true;r.owned.large=true;r.staged,r.size,r.base,r.adapter,r.second,r.rail=size,size,true,true,true,true
 r.crank,r.upper,r.idler,r.belt,r.tension=1,1,true,true,3
 p.roots=r;p.twin196=true;p.wet186=two and {} or {blueR=true,redR=true}
 p.jet,p.fuel,p.jet2,p.fuel2=jet,jet,jet,jet;p.retard=12;p.lb=9;p.rev=p.rev+1
 if not K.valid(d) then
  local keep=p.roots;p.roots=nil;local a=p.twin196;print("kit alone",K.valid(d));p.roots=keep
  print("wet",K.wet186.valid(p),"plate",p.plate,"n120",p.n120 and require("power120").valid(p),"free",p.free230,p.line,p.open)
  error("fixture not valid")
 end
 sync();C.power120(unpacked(N.packet(d)));C.spray(true)
 local v=run(.8,4100,1);return v,9-p.lb
end
e.supercharger={isExisting=false,updateFixedStep=function() end};C.power120(nil)
local function gear(pump,boost,filter) d.aux=d.aux or {fitted={pump=1,fan=1,alt=1,left=1,right=1,pulley=1}};d.aux.fitted.pump=pump;d.systems.fitted.electricPump=boost;d.systems.fitted.fuelFilter=filter;d.systems.revision=d.systems.revision+1 end
local function average(rpm)
 rpm=rpm or 4100;run(1,rpm,1);local hp,on,k=0,0,0
 for i=1,100 do local v=run(.02,rpm,1);hp=hp+v.hp;on=on+(v.reason=="Firing" and 1 or 0);k=math.max(k,v.knock) end
 return hp/100,on,k
end
local function hurt(forged,retard,jet,two,sec)
 local keep=d.health;H.new(d);d.bottom.forged=forged or nil;d.bottom.pistonId=forged and 14 or 5
 twin(jet,two,1);p.retard=retard;p.rev=p.rev+1;sync();C.power120(unpacked(N.packet(d)));C.spray(true)
 local function flat() local t={};local function go(x,k) for i,v in pairs(x) do if type(v)=="table" then go(v,k..i..".") elseif type(v)=="number" and i~="rev" then t[k..i]=v end end end;go(d.health,"");return t end
 local before=flat();local v=run(sec,5000,1);local list={}
 for k,x in pairs(flat()) do local c=x-(before[k] or 0);if c>1 then list[#list+1]={c,k} end end
 table.sort(list,function(a,b) return a[1]>b[1] end);local worst,at=list[1] and list[1][1] or 0,(list[1] and list[1][2] or "-").." of "..#list
 return string.format("%.0fhp knock %.2f worst %.1f at %s",v.hp,v.knock,worst,at)
end
-- Boost and spray together. The old pump surges, both pumps feed all of it.
local function pull(g,jet,two,size) gear(unpack(g));twin(jet,two,size);local h,on,k=average();run(2,900,0);return h,on,k end
for size=1,2 do
 local one,_,k=pull({2,1,1},1,false,size);assert(P.status(d).boost and k<.3)
 local two=pull({2,1,1},1,true,size);local big=pull({2,1,1},3,true,size);local max,on,kn=pull({2,1,1},4,true,size)
 assert(two>one*1.9 and big>two*1.8 and max>big*1.3 and on==100 and kn<.3,max)
 local poor,duty,ping=pull({1,0,1},4,true,size);assert(poor<max*.7 and duty<90 and ping>.8)
 print(size,string.format("one plate %.0f hp, both %.0f to %.0f at the engine, old pump %.0f and pinging",one,two,max,poor))
end
gear(2,1,2)
local function worst(...) return tonumber(hurt(...):match("worst ([%d.]+)")) end
assert(worst(true,12,4,true,10)<1,"forged, timing out: lives")
assert(worst(false,12,4,true,10)>8,"cast: wears fast")
assert(worst(true,0,4,true,10)>8 and worst(false,0,4,true,10)>20,"timing left in: hurts")
print("PASS both plates reach the engine")
""")
