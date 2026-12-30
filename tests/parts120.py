"""Headless Lua 5.1. Drive bay turns, pickup, floor placement, swaps and save rounds."""
from pathlib import Path
exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig').split('vm.execute("""\nshadetree_scenarios=nil')[0])
for name in "accessories systems front1100 service maintenance surgery parts120 efi120 diagnosis battery130".split():
    vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
shadetree_scenarios=nil
shadetree_systems.sound=function() end
shadetree_spark={sound=function() end}
gameplay_walk={isWalking=function() return true end}
local A,B,D,T,P,X,Y=shadetree_assembly,shadetree_bay1000,shadetree_direct1000,shadetree_tools1000,shadetree_parts120,shadetree_accessories,shadetree_systems
local d=A.new()
local cash=shadetree_business.ensure(d);cash.cash=5600;cash.economy=true
B.prepare(d)
assert(not next(d.bay1000.items))
assert(X.action(d,5))
assert(d.aux.fitted.pump==1 and cash.cash==5495)
assert(X.action(d,5) and cash.cash==5495)
assert(P.location(d,"auxFuel")=="Back shelves")
local old=reload_save(d)
old.aux.fitted.pump=0;old.aux.fitted.fan=0
old.bay1000.items={}
B.prepare(old);B.prepare(old)
for _,k in ipairs({"auxPump","auxFuel","auxFan"}) do assert(old.bay1000.items["unit_"..k].model==k) end
assert(A.valid(old) and old.business.cash==5495)
assert(X.action(d,3))
local S={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,1),objects={},bench=vec3(-2.85,0,0),standStage="vehicle"}
local function round()
 B.reconcile(S)
 assert(A.valid(d),"save rejected")
 d=reload_save(d);S.data=d
 B.prepare(d)
 assert(A.valid(d),"load rejected")
end
local function position()
 assert(D.prepare(S))
 local function spawn(k,model) S.objects[k]=model end
 local function move(k,p,q) end
 shadetree_service.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 shadetree_battery130.position(S,spawn,move,Q)
 shadetree_diagnosis.position(S,spawn,move,Q)
 D.finish(S)
end
local function aim() end
local function point(id)
 position()
 local p=assert(S.serviceTargets[id] or S.maintenanceTargets[id],id)
 look(p)
 -- This fixture flattens both banks to identity rotations. Approach
 -- the fuel pump from the front, clear of the fitted cover above it.
 if id:find("auxpump",1,true) then
  if id=="auxpump" and not S.grip10 then assert(D.pick(S,eye,f).id=="cover2","covered pump") end
  eye=p+vec3(.26,.68,.12)
  f=(p-eye):normalized()
 end
 local h=D.pick(S,eye,f)
 assert(h and h.id==id,"expected "..id.." got "..tostring(h and h.id))
end
local function use(id)
 point(id)
 return B.act(S,"use",0,aim)
end
local function turn(id,delta)
 for i=1,6 do
  point(id)
  assert(B.act(S,"scroll",delta,aim))
 end
 assert(P.level(d,id)==(delta>0 and 3 or 0))
end
local function place(x)
 eye=vec3(x,3,1);f=vec3(0,0,-1)
 assert(B.act(S,"use",0,aim))
 round()
end
local function take(key)
 local o=assert(d.bay1000.items["unit_"..key])
 eye=vec3(o.x,o.y-.70,o.z+o.h*.5);f=vec3(0,1,0)
 assert(B.act(S,"use",0,aim))
 assert(S.grip10=="unit_"..key,tostring(S.grip10))
end
local function fit(key,id)
 take(key);point(id)
 assert(B.act(S,"use",0,aim))
 assert(not S.grip10)
 round()
end
assert(not use("auxpump"))
assert(T.select(d,"combo","7/16"))
point("fixauxpump1")
assert(not B.act(S,"scroll",-1,aim))
assert(P.level(d,"fixauxpump1")==3)
assert(T.select(d,"combo","1/2"))
turn("fixauxpump1",-1);round()
turn("fixauxpump2",-1)
assert(not use("auxpump"))
assert(A.connect(d,"fuel") and d.links.pump)
assert(use("auxpump") and not d.links.pump)
assert(S.grip10=="unit_auxPump" and d.aux.fitted.pump==0)
assert(not A.connect(d,"pump"))
place(2)
position()
look(S.serviceTargets.auxpump)
local empty=D.pick(S,eye,f)
assert(not empty or empty.id~="auxpump","vacant mount stole focus")
assert(d.aux.fitted.pump==0 and not S.grip10)
fit("auxFuel","auxpump")
assert(d.aux.fitted.pump==2 and P.fault(d))
turn("fixauxpump1",1);turn("fixauxpump2",1)
assert(not P.fault(d))
assert(d.links.pump and A.connect(d,"fuel"))
assert(T.select(d,"combo","7/16"))
for i=1,4 do turn("fixauxfan"..i,-1) end
assert(use("auxfan"));place(3)
fit("auxClutch","auxfan")
for i=1,4 do turn("fixauxfan"..i,1) end
round()
assert(d.aux.fitted.fan==2 and not P.fault(d))
assert(P.location(d,"auxPump")=="Shop floor" and P.location(d,"auxFan")=="Shop floor")
assert(P.recover(d,"auxFan"))
assert(P.location(d,"auxFan")=="Back shelves")
assert(Y.buy(d,4))
d.systems.charge=22
assert(not use("battery"))
assert(not use("positive") and not use("ground"))
assert(T.select(d,"combo","1/2"))
for _,id in ipairs({"ground","positive"}) do
 for j=1,6 do
  point(id)
  assert(B.act(S,"scroll",-1,aim))
  assert(shadetree_battery130.level142(d.systems,id)==3-math.floor(j/2))
 end
end
local function nuts(n) for i=1,2 do for _=1,3 do assert(P.turn(d,"fixbayhold"..i,n)) end end end
assert(not use("battery"));nuts(-1)
assert(use("battery"));place(4)
fit("m4battery2","battery");nuts(1);nuts(-1)
assert(d.systems.charge==100)
d.systems.charge=87
assert(use("battery"));place(5)
fit("m4battery1","battery")
assert(d.systems.charge==22)
print("PASS migration, purchases, wrong tool, 12 bolt cycles, fuel line, shelf pickup, floor placement, pump/fan swaps, individual battery charge, JSON reloads")
local X,K=require("power120"),shadetree_performance
shadetree_coach600={valid=function() return true end,hood=function() return 3 end}
local function start()
 d=A.new();S.data=d;S.grip10=nil
 d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
 d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
 d.wing=0;d.bolts={0,0,0,0}
 d.tune=shadetree_tune.new()
 B.prepare(d)
end
local function seat(key,id)
 S.grip10="unit_"..key
 assert(d.bay1000.items[S.grip10],key)
 position()
 look(assert(S.diagnosisTargets[id],id))
 assert(B.act(S,"use",0,aim))
 assert(not S.grip10 and not d.bay1000.items["unit_"..key])
 round()
end
local function remove(id)
 position()
 local p=assert(S.kitTargets120[id],id)
 look(p)
 if id=="n2prog" or id=="switch" then
  assert(D.pick(S,eye,f).id=="cover1","cannot reach controller through valve cover")
  eye=p+vec3(-.48,.23,.12)
  f=(p-eye):normalized()
 end
 -- The drive is worked on from the grille, ahead of the idler bracket.
 -- Aim at the rim: the middle belongs to its bolts.
 if id=="r6upper" then eye=p+vec3(-.15,.8,.45);f=(p+vec3(.040,0,0)-eye):normalized() end
 local h=D.pick(S,eye,f)
 -- A bolt head in the middle of a nitrous piece belongs to the wrench: look beside it.
 for _,o in ipairs({vec3(.03,0,0),vec3(-.03,0,0),vec3(0,.03,0),vec3(0,-.03,0),vec3(.05,0,.02),vec3(-.05,0,.02),vec3(0,.05,0),vec3(0,-.05,0),vec3(.08,0,0),vec3(-.08,0,0),vec3(0,.095,0),vec3(0,-.095,0),vec3(.09,.09,0)}) do
  if h and h.id==id or not shadetree_performance.wet186.owns(id) then break end
  f=(p+o-eye):normalized();h=D.pick(S,eye,f)
 end
 assert(h and h.id==id,"expected "..id.." got "..tostring(h and h.id))
 assert(B.act(S,"use",0,aim))
 assert(S.grip10)
 S.grip10=nil
 round()
end
for size=1,3 do
 start()
 if size==3 then assert(X.buy(d,1)) else assert(K.buy(d,27+size)) end
 assert(K.buy(d,31));round()
 -- 1.8.6: the blower manifold is an intake of its own. The full swap through
 -- the player's hands is in blower186.py.
 local own
 for id,o in pairs(d.bay1000.items) do if o.key=="dual" and o.info.variant==7 then own=id end end
 assert(own and not d.bay1000.items.unit_r6Base,"the kit brings its own intake")
 S.grip10="unit_r6Case"..size
 position()
 assert(not S.performance and select(2,P.target(S,d.bay1000.items[S.grip10],S.mount+vec3(0,-.7,.9),vec3(0,.7,-.9):normalized())):find("no deck"))
 S.grip10=nil
 d.rail={0,0,0,0,0,0,0,0}
 d.systems=d.systems or shadetree_systems.new();d.systems.links.upperHose=false
 assert(A.lift(d,"dual"));d.loc.dual=0
 d.bay1000.items[own]=nil
 d.catalog900.intake,d.catalog900.stageIntake=7,7
 assert(shadetree_performance.blower186.sync(d).base)
 seat("r6Case"..size,"r6size")
 seat("r6Crank1","r6crank")
 assert(d.performance.roots.crank==1,"staged drive incorrectly installed")
 seat("r6Idler","r6idler")
 seat(size==3 and "r6Snout3" or "r6Snout1","r6upper");seat("r6Belt","r6belt")
 seat("r6Adapter","r6adapter")
 d.loc.quad=-1;assert(A.fit(d,"quad"))
 if size~=3 then seat("r6Front","r6second");seat("r6Rail","r6rail") end
 seat("r6Scoop","r6scoop")
 remove("r6scoop")
 if size~=3 then remove("r6rail");remove("r6second") end
 remove("r6belt");remove("r6upper")
 print("PASS Roots assembly and removal",size)
end
start();assert(K.buy(d,1));round()
local wet186={low="p5gasketA186",studs="p5studs186",top="p5gasketB186",line="p5lineLoose120",harness="p5loom186"}
for _,k in ipairs({"studs","low","plate","top","blue","red","feedT","bottle","line","switch","harness"}) do seat(wet186[k] or "p5"..k,k) end
-- Hardware ordered for an existing kit is delivered loose, not activated.
for i=4,9 do assert(X.buy(d,i)) end
round()
for _,product in ipairs(X.parts) do
 local k=product[1]
 assert(d.performance.n120.loose[k] and not d.performance.n120[k])
 seat(product[5],"n2"..k)
 assert(d.performance.n120[k] and not d.performance.n120.loose[k])
end
for _,k in ipairs({"prog","purge","blanket","heater","gauge","safety"}) do
 remove("n2"..k)
 assert(d.performance.n120.loose[k] and not d.performance.n120[k])
end
assert(not K.use(d,"valve",0) and shadetree_performance.wet186.couple(d))
assert(K.use(d,"valve",0))
assert(not P.act(S,"performance","bottle",0))
assert(K.use(d,"valve",0))
-- Every plug out, the far end of the line off, then piece by piece.
for i=1,2 do for _,k in ipairs({"wireP","wireS","wireT"}) do assert(shadetree_performance.wet186.plug(d,k)) end end
assert(shadetree_performance.wet186.couple(d))
for _,k in ipairs({"harness","switch","line","bottle","feedT","red","blue","top","plate","low","studs"}) do remove(k) end
print("PASS wet plate kit, trunk bottle, line, switch, interlocks, hardware recovery")
"""
)
