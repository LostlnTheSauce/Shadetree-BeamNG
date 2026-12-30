"""1.8.6 blower kits by hand, all three sizes: box in any order, seats from three
sides, a missed aim, every fastener found and turned with its own wrench, what
blocks what, belt and idler, loose pieces while running, belts with their own
wear, the manifold as an intake, and saves from before all of this."""
from pathlib import Path
import json,re
exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig').split('vm.execute("""\nshadetree_scenarios=nil')[0])
for name in "accessories systems front1100 service maintenance surgery parts120 efi120 diagnosis battery130 clock600 delivery170 street120 turbo130 finish phase260".split():
    vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
shadetree_scenarios=nil
shadetree_systems.sound=function() end
shadetree_spark={sound=function() end}
gameplay_walk={isWalking=function() return true end}
shadetree_coach600={valid=function() return true end,hood=function() return hood or 3 end}
A,B,D,T,P,Y,K,X,C,Z,G=shadetree_assembly,shadetree_bay1000,shadetree_direct1000,shadetree_tools1000,shadetree_parts120,shadetree_systems,shadetree_performance,require("power120"),shadetree_catalog900,shadetree_delivery170,shadetree_performance.blower186
function round(why)
 B.reconcile(S)
 assert(A.valid(d),"save rejected "..tostring(why))
 d=reload_save(d);S.data=d
 assert(A.valid(d) and K.valid(d) and P.valid(d) and Z.valid(d),"load rejected "..tostring(why))
end
function start(stage)
 d=A.new()
 local cash=shadetree_business.ensure(d);cash.cash=20000;cash.economy=true
 d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron,d.loc.dual=1,3,4,5,6,8,0
 d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
 d.wing=0;d.bolts={0,0,0,0}
 d.tune=shadetree_tune.new()
 S={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,1),objects={},bench=vec3(-2.85,0,0),standStage="vehicle"}
 d.service.stage="vehicle"
 d.systems=Y.new();d.systems.links.upperHose=false
 if shadetree_workshop.fixture then shadetree_workshop.fixture(S) end
 B.prepare(d)
end
moved={}
function position()
 assert(D.prepare(S))
 moved={}
 local function spawn(k,model) S.objects[k]=model or k end
 local function move(k,p,q) moved[k]=p end
 shadetree_service.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 shadetree_diagnosis.position(S,spawn,move,Q)
 shadetree_installed.work(S,spawn,move,Q)
 D.finish(S)
end
function aim() end
function at(e,p) eye=e;f=(p-e):normalized() end
-- Standing at either fender and at the grille, eyes 1.65 m above the floor.
sides={vec3(-.95,.15,.72),vec3(.95,.15,.72),vec3(.12,1.38,.68)}
low={vec3(-.42,.66,.72),vec3(.42,.66,.72),vec3(-.62,1.15,.30),vec3(.62,1.15,.30),vec3(0,1.45,.05),vec3(-.80,-.62,.72),vec3(.80,-.62,.72)}
function use() return B.act(S,"use",0,aim) end
function item(id) return d.bay1000.items[id] end
function unit(key) return "unit_"..key end
function bolts(field) for _,r in ipairs(rowsOf()) do if r.r186==field and r.installed then return r.bolts or {} end end return {} end
function rowsOf()
 local out={}
 G.rows(d,function(id,label,model,on,slot,variant) local r={id=id,label=label,model=model,installed=on,variant=variant};out[#out+1]=r;return r end)
 return out
end
-- The seat answers from three sides, and a miss beside it keeps the part.
function seat(key,field)
 S.grip10=unit(key)
 local o=assert(item(S.grip10),key)
 position()
 local point=assert(S.diagnosisTargets["r6"..field],"no seat for "..key)
 for n,s in ipairs(sides) do
  at(S.mount+s,point)
  local p,why,r=P.target(S,o,eye,f)
  assert(p and r and not why,key.." from side "..n.."   "..tostring(why))
  local h=D.pick(S,eye,f);assert(h and h.id=="r6"..field)
 end
 at(S.mount+sides[1],point+vec3(-.2,-.55,.1))
 local p,why=P.target(S,o,eye,f)
 if p and why then
  assert(why=="Aim at the outline",why)
  local ok,msg=use();assert(not ok and msg==why and S.grip10==unit(key),"a missed aim dropped the part")
 end
 at(S.mount+sides[3],point)
 local ok,msg=use();assert(ok,msg)
 assert(not S.grip10 and not item(unit(key)),"still in hand")
 for i in ipairs(bolts(field)) do assert(P.level(d,G.id(field,i))==0,"not loose on its seat") end
 round(key)
end
function blocked(key,word)
 S.grip10=unit(key);position()
 local o=assert(item(S.grip10),key)
 local r;for _,x in ipairs(rowsOf()) do if x.key==key then r=x end end
 at(S.mount+sides[3],G.box(S,r).origin)
 local p,why=P.target(S,o,eye,f)
 assert(p and why and why:lower():find(word),key.." wants "..word.." got "..tostring(why))
 assert(not use() and S.grip10==unit(key))
 S.grip10=nil
end
found=0
function find(id)
 position()
 local p=assert(S.serviceTargets[id],"no target "..id)
 for _,list in ipairs({sides,low}) do for _,s in ipairs(list) do
  at(S.mount+s,p)
  local h=D.pick(S,eye,f)
  seen186=(seen186 or "").." "..tostring(h and h.id)
  if h and h.id==id then
   seen186=nil
   assert(D.focus240(S,eye,f,function() end)=="bay" and h.fastener)
   found=found+1
   return h
  end
 end end
 error("cannot reach "..id.."   got"..seen186)
end
function turn(id,want)
 local h=find(id)
 local spec=assert(T.spec("service",id),id)
 if spec.size~="hand" then
  T.select(d,"combo",spec.size=="1/2" and "9/16" or "1/2")
  local ok=B.act(S,"scroll",want>0 and 1 or -1,aim)
  assert(not ok and P.level(d,id)==(want>0 and 0 or 3),"wrong wrench turned "..id)
  assert(T.select(d,"combo",spec.size),spec.size)
 end
 for i=1,9 do
  if P.level(d,id)==want then break end
  find(id)
  local ok,msg=B.act(S,"scroll",want>0 and 1 or -1,aim);assert(ok,id.."   "..tostring(msg))
 end
 assert(P.level(d,id)==want,id.." stuck at "..P.level(d,id))
end
function tighten(field) for i in ipairs(bolts(field)) do turn(G.id(field,i),3) end round(field) end
function loosen(field) for i,o in ipairs(bolts(field)) do if not o.keep then turn(G.id(field,i),0) end end end
function onto(id)
 position()
 local p=assert(S.kitTargets120 and S.kitTargets120[id],id)
 for _,list in ipairs({sides,low}) do for _,s in ipairs(list) do
  at(S.mount+s,p)
  local h=D.pick(S,eye,f)
  if h and h.id==id then return h end
 end end
 error("cannot aim at "..id)
end
function scroll(id,n) onto(id);return B.act(S,"scroll",n,aim) end
function take(id)
 onto(id)
 local ok,msg=use()
 if ok then assert(S.grip10) end
 return ok,msg
end
function drop() S.grip10=nil end
function manifold() for id,o in pairs(d.bay1000.items) do if o.key=="dual" and o.info.variant==7 then return id,o end end end
function swapIntake()
 d.rail={0,0,0,0,0,0,0,0}
 assert(A.lift(d,"dual"));S.hand="dual"
 at(vec3(2,3,2),vec3(2,3.4,0));local ok,msg=use();assert(ok,msg)
 local id=assert(manifold(),"no blower manifold")
 S.grip10=id
 position();at(S.mount+vec3(-.6,.1,.8),S.mount+vec3(0,0,-.06))
 ok,msg=use();assert(ok,msg)
 assert(d.loc.dual==0 and d.catalog900.intake==7 and d.performance.roots.base)
 round("manifold")
end
""")
vm.execute("""
for size=1,3 do
 start()
 if size==3 then assert(X.buy(d,1)) else assert(K.buy(d,27+size)) end
 B.reconcile(S)
 local order=assert(d.delivery170.orders[1])
 assert(order.title=="Roots blower kit" and #order.pieces==(size==3 and 8 or 10),#order.pieces)
 order.at=0;Z.update(S)
 local box=assert(order.box,"not delivered")
 -- Any piece from the open box: look through all of them and take the third.
 at(vec3(-2.88,-13.8,1.6),vec3(-2.88,-14.5,.3))
 assert(Z.act(S,box,"scroll",-1));local seen={}
 for i=1,#order.pieces do local _,h=Z.hint(S,box);seen[h:match("Lift out ([^/]+)   ")]=true;assert(Z.act(S,box,"scroll",-1)) end
 local n=0;for _ in pairs(seen) do n=n+1 end;assert(n==#order.pieces,"some pieces cannot be reached")
 assert(Z.act(S,box,"scroll",-1) and Z.act(S,box,"scroll",-1))
 local third=order.pieces[3].sku
 assert(Z.take(S,box) and S.grip10==unit(third));drop();round("box")
 order=d.delivery170.orders[1]
 while order and #order.pieces>0 do assert(Z.take(S,box));drop();order=d.delivery170.orders[1] end
 round("unpacked")
 blocked("r6Case"..size,"no deck")
 swapIntake()
 assert(P.shape186)
 blocked("r6Idler","case first")
 local ok,why=K.rootPacket(d) assert(not ok)
 hood=1;blocked("r6Case"..size,"hood");hood=3
 seat("r6Case"..size,"size")
 assert(A.fault(d)==-1)
 tighten("size")
 blocked("r6Belt","both pulleys")
 seat("r6Crank1","crank")
 local snout=size==3 and "r6Snout3" or "r6Snout1"
 -- The bracket goes round the nose before the pulley.
 seat("r6Idler","idler")
 seat(snout,"upper")
 position();assert(not take("r6idler"),"bracket came through the pulley")
 tighten("crank");tighten("upper")
 -- Turning the drive by hand before the belt is on.
 local free,msg=scroll("r6upper",1);assert(free and msg:find("rotors") and S.turn186)
 turn("fixr6idler1",3);turn("fixr6idler2",3)
 assert(scroll("r6idler",1) and d.performance.roots.tension==2)
 blocked("r6Belt","idler in")
 assert(scroll("r6idler",-1) and d.performance.roots.tension==1)
 seat("r6Belt","belt")
 position();local x=moved.r6IdlerWheel.x
 assert(S.objects["r6Belt1"..(size==3 and 3 or 1).."S"],"slack belt not shown")
 for i=1,2 do assert(scroll("r6idler",1)) end
 position();assert(moved.r6IdlerWheel.x>x+.01 and d.performance.roots.tension==3)
 -- A tight belt is pushed, never pulled off.
 onto("r6belt");ok,msg=use();assert(ok and msg:find("about 1 in") and not S.grip10 and d.performance.roots.belt)
 turn("fixr6idler3",3)
 ok,why=scroll("r6idler",1);assert(not ok and why:find("nut is tight"),why)
 local turned=d.bottom.angle;ok,why=scroll("r6upper",1);assert(ok,why);assert( d.bottom.angle~=turned,why.." belt did not take the crank along")
 seat("r6Adapter"..(size==3 and "" or ""),"adapter")
 tighten("adapter")
 if size~=3 then blocked("r6Rail","both carb") end
 blocked("r6Scoop","carb")
 d.loc.quad=-1;assert(A.fit(d,"quad"));d.bolts={3,3,3,3}
 if size~=3 then
  assert(A.fault(d)==-1)
  seat("r6Front","second");tighten("second")
  seat("r6Rail","rail");tighten("rail")
 end
 seat("r6Scoop","scoop");tighten("scoop")
 assert(not A.lift(d,"quad") and not A.lift(d,"dual"))
 -- It is tight and whole. Now each loose piece in turn.
 local tight=K.rootPacket(d)
 assert(G.leak(d)==0 and tight[22]==3 and tight[23]==0)
 local base=K.rootEstimate(d,4500).psi;assert(base>2)
 local function slack(field,level) d.bay1000.stops120=nil;if field then d.bay1000.stops120={};for i in ipairs(bolts(field)) do d.bay1000.stops120[G.id(field,i)]=level end end end
 for _,field in ipairs(size==3 and {"size","adapter"} or {"size","adapter","second"}) do
  slack(field,0)
  assert(G.rough(d)>0 and K.rootEstimate(d,4500).psi<base,field.." loose has no effect")
  assert(not K.fault(d) and not P.fault(d,true),field.." loose blocks the start")
 end
 -- 1.9.4: a loose fuel line drips and starves the carbs. Boost stays.
 if size~=3 then
  local function feed() local n,i=nil,0;for x in shadetree_systems.packet(d):gmatch("[%-%d%.]+") do i=i+1;if i==14 then n=tonumber(x) end end return n end
  local function drops() local n,v=0,shadetree_workshop.lastVitals;shadetree_workshop.lastVitals=function() return {id=d.serial,rpm=900} end;G.drip(S,Q,function(k,_,_,_,m) assert(m=="p5drip186");n=n+1 end);shadetree_workshop.lastVitals=v;return n end
  slack();local full,lean=feed(),K.rootEstimate(d,4500);assert(G.starve(d)==0 and drops()==0)
  slack("rail",0);local bad=K.rootEstimate(d,4500)
  assert(G.leak(d)==0 and G.rough(d)==0 and math.abs(bad.psi-lean.psi)<.01,"a fuel nut lost boost")
  assert(feed()<full*.5 and bad.lambda>lean.lambda+.1 and bad.ratio<lean.ratio,"a loose fuel nut costs nothing")
  assert(drops()==2 and not K.fault(d) and not P.fault(d,true))
  slack("rail",2);assert(feed()<full and drops()>=0)
  -- Both off their threads: it cranks, nothing reaches the carbs, it smells.
  local function fuel() local i=0;for x in shadetree_systems.packet(d):gmatch("[%-%d%.]+") do i=i+1;if i==20 then return tonumber(x) end end end
  local start=dofile("mod/lua/ge/extensions/shadetree/start155.lua")
  local function said(none) return start.note({d=d,fire={cranking=true,weak=0,noFuel=none,uneven=0,psi=20}}) end
  local line=d.links.fuel;d.links.fuel=true
  slack("rail",0);assert(G.spill(d) and fuel()==0 and said(true)=="Turns over, no fire. Smells like fuel.")
  local function sniff(on) return start.smell194({d=d,fire={cranking=on,noFuel=true}}) end
  assert(sniff(true)=="Smells like fuel" and not sniff(true) and not sniff(false) and sniff(true));sniff(false)
  d.bay1000.stops120[G.id("rail",3)]=1;assert(not sniff(true) and not G.spill(d) and fuel()==1 and G.starve(d)>.3)
  assert(said(true)=="Turns over, no fire. No smell of gas.")
  slack();assert(not G.spill(d) and fuel()==1);d.links.fuel=line
 end
 for _,field in ipairs({"crank","upper"}) do
  slack(field,0)
  local a=K.rootEstimate(d,4500)
  assert(K.rootPacket(d)[22]<3 and a.slip>0 and a.psi<base and a.beltRate>K.rootEstimate(setmetatable({bay1000={stops120=nil}},{__index=d}),4500).beltRate,field)
  assert(not K.fault(d))
 end
 slack("idler",0);local r=d.performance.roots
 for i=1,60 do G.creep(d,3000) end;assert(r.tension<3,"a loose idler stays put");r.tension=3
 slack();for i=1,600 do assert(not G.creep(d,3000)) end
 r.belt=false;local a=K.rootEstimate(d,4500);assert(a.psi==0 and not K.fault(d));r.belt=true
 -- And back off again, top to bottom.
 position();ok,why=take("r6scoop");assert(not ok and why:find("still attached"))
 loosen("scoop");assert(take("r6scoop"));drop()
 if size~=3 then
  ok,why=take("r6second");assert(not ok and why:find("fuel line"),why)
  loosen("rail");assert(take("r6rail"));drop()
  loosen("second");assert(take("r6second"));drop()
 end
 ok,why=take("r6adapter");assert(not ok and why:find("still attached"),why)
 d.bolts={0,0,0,0};d.links.vacuum,d.links.throttle,d.links.fuel=false,false,false
 assert(A.lift(d,"quad"));d.loc.quad=9
 loosen("adapter");assert(take("r6adapter"));drop()
 ok,why=take("r6size");assert(not ok and why:find("belt"),why)
 turn("fixr6idler3",0)
 while d.performance.roots.tension>1 do assert(scroll("r6idler",-1)) end
 assert(take("r6belt"));drop()
 loosen("upper");assert(take("r6upper"));drop()
 loosen("idler");assert(take("r6idler"));drop()
 loosen("crank");assert(take("r6crank"));drop()
 loosen("size");assert(take("r6size"));drop()
 round("stripped")
 d.rail={0,0,0,0,0,0,0,0};assert(A.lift(d,"dual"));assert(not d.performance.roots.base);d.loc.dual=0;G.sync(d)
 round("bare")
 print("PASS kit "..size.." from box to running and back")
end
print("PASS",found,"fastener picks")

-- SPARE BELTS
start();assert(K.buy(d,28) and K.buy(d,34) and K.buy(d,34));B.reconcile(S)
local r=d.performance.roots
local n=0;for _,o in ipairs(d.delivery170.orders) do for _,p in ipairs(o.pieces) do if p.sku and p.sku:match("^r6Spare") then n=n+1 end end end
assert(n==2 and not r.spare,"paid belts do not ship: "..n)
for _,o in ipairs(d.delivery170.orders) do o.at=0 end;Z.update(S)
for _,o in ipairs({unpack(d.delivery170.orders)}) do while #o.pieces>0 do assert(Z.take(S,o.box));drop() end end
round("belts")
r=d.performance.roots
r.base=true;d.catalog900.intake,d.catalog900.stageIntake=7,7
for id,o in pairs(d.bay1000.items) do if o.info and o.info.variant==7 then d.bay1000.items[id]=nil end end
r.size,r.crank,r.upper,r.idler=1,1,1,true;round("bare drive")
r=d.performance.roots;r.wear=62
S.grip10="unit_r6Spare1";position();at(S.mount+sides[3],S.diagnosisTargets.r6belt)
local ok,msg=use();assert(ok,msg)
assert(r.belt and r.wear==0 and r.belts186.b1==62 and item("unit_r6Spare1") and not item("unit_r6Belt"),"old belt lost its wear")
assert(P.shape186(d,item("unit_r6Spare1"))~="r6Belt","a worn belt looks new");round("swap")
-- The old worn one goes back on exactly as it came off.
assert(take("r6belt"));drop();r=d.performance.roots
S.grip10="unit_r6Spare1";position();at(S.mount+sides[3],S.diagnosisTargets.r6belt);assert(use())
assert(r.wear==62 and r.belts186.b1==0 and r.belts186.b2==0);round("back")
print("PASS spare belts")
-- ENGINE ON ITS STAND: the finished kit, every fastener again.
start();assert(K.buy(d,28));r=d.performance.roots
r.base,r.size,r.crank,r.upper,r.idler,r.belt,r.tension,r.adapter,r.second,r.rail,r.scoop=true,1,1,1,true,true,3,true,true,true,true
d.loc.quad=0;d.bolts={3,3,3,3}
d.service.stage="stand";d.service.mounts={0,0};for k in pairs(d.service.links) do d.service.links[k]=false end
S.standStage="stand";round("stand");n=0
-- The scoop covers what is under it, so the lower ones are looked for as they are reached.
for _,field in ipairs({"scoop","rail","second","adapter","idler","upper","crank","size"}) do
 for i in ipairs(bolts(field)) do find(G.id(field,i));n=n+1 end
 r=d.performance.roots
 if field=="scoop" or field=="rail" or field=="second" or field=="adapter" then r[field]=false elseif field=="idler" then r.belt=false elseif field=="upper" then r.upper=0 end
 if field=="second" then d.loc.quad=9;d.bolts={0,0,0,0} end
end
assert(n==27,n);print("PASS 27 fasteners on the stand")
""")
vm.execute("""
-- SAVES FROM BEFORE 1.8.6
local function old(size,step,intake)
 start()
 d.performance=K.new()
 local r=K.newRoots();d.performance.roots=r
 r.owned["s"..size]=true;r.staged=size;if size==3 then r.top3=3 end
 if intake>1 then d.catalog900=C.new();d.catalog900.owned["i"..intake]=true;d.catalog900.intake,d.catalog900.stageIntake=intake,intake end
 local order={"base","size","crank","upper","idler","belt","adapter","second","rail","scoop"}
 for i=1,step do
  local k=order[i]
  if k=="size" then r.size=size elseif k=="crank" then r.crank=1 elseif k=="upper" then r.upper=size==3 and 3 or 1
  elseif size==3 and (k=="second" or k=="rail") then else r[k]=true end
  if k=="belt" then r.tension=3 end
  if k=="adapter" then d.loc.quad=0;d.bolts={3,3,3,3} end
 end
 -- Everything not fitted was a loose unit, the manifold included.
 for _,x in ipairs(rowsOf()) do if not x.installed and x.key then local v=B.item120(x.key=="r6Belt" and "r6Belt" or x.key,x.label);v.sku120=x.key;assert(B.recover120(d.bay1000,v));d.bay1000.items[unit(x.key)]=v end end
 if step==0 then local v=B.item120("r6Base","Blower manifold");v.sku120="r6Base";assert(B.recover120(d.bay1000,v));d.bay1000.items.unit_r6Base=v end
 r.spare=step==6
 assert(K.valid(d) and P.valid(d) and A.valid(d),"old save rejected on load "..size.." "..step)
 return r
end
local function duals() local t={};for _,o in pairs(d.bay1000.items) do if o.key=="dual" then t[#t+1]=o.info.variant or 1 end end;for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if p.item and p.item.key=="dual" then t[#t+1]=p.item.info.variant or 1 end end end;return t end
for size=1,3 do for step=0,10 do for _,intake in ipairs({1,3}) do
 local r=old(size,step,intake)
 local before={};for k,v in pairs(r) do if type(v)~="table" then before[k]=v end end
 local running=A.fault(d)
 for pass=1,3 do
  round("migrate")
  local t=duals()
  assert(#t==1 and t[1]==(step==0 and 7 or intake),"intakes on the shelf after pass "..pass..": "..#t.."/"..tostring(t[1]))
  assert(d.catalog900.owned.i7 and (step==0 or d.catalog900.intake==7))
  if step==0 then assert(d.catalog900.intake==intake and not d.performance.roots.base) end
 end
 for k,v in pairs(before) do if k~="spare" and k~="base" then assert(d.performance.roots[k]==v,"changed "..k) end end
 assert(d.performance.roots.base==(step>0) and not d.performance.roots.spare)
 assert(not d.bay1000.items.unit_r6Base and A.fault(d)==running,"runs differently")
 -- Fitted meant tight.
 for _,x in ipairs(rowsOf()) do if x.installed then for i in ipairs(x.bolts or {}) do assert(P.level(d,G.id(x.r186,i))==3) end end end
 if step==6 then
  local n=0;for _,o in ipairs(d.delivery170.orders) do for _,p in ipairs(o.pieces) do if p.sku=="r6Spare1" then n=n+1 end end end
  assert(n==1 and d.performance.roots.belts186.b1==0,"the paid spare never shipped")
 end
end end end
-- Kit still in its delivery box, manifold among the pieces.
start();d.performance=K.new();d.performance.roots=K.newRoots();d.performance.roots.owned.s1=true
d.delivery170={seq=1,orders={{id=1,at=0,title="Roots blower kit",pieces={{sku="r6Base",label="Blower manifold",model="r6Base"},{sku="r6Case1",label="Cascade 6-71",model="r6Case1"}}}}}
assert(Z.valid(d));round("boxed")
local t=duals();assert(#t==1 and t[1]==7 and d.delivery170.orders[1].pieces[1].item);round("boxed twice");assert(#duals()==1)
print("PASS 66 old saves, every stage, all sizes, once")
""")
# Every hex sits on its piece: the seat plane has metal within a washer's reach.
import numpy as np
from xml.etree import ElementTree as ET
shop=Path('mod/art/shapes/shadetree_grant')
def solid(key):
    """Every triangle of a shop model, metres."""
    out=[];tag=lambda e:e.tag.rsplit('}',1)[-1]
    for g in ET.parse(shop/f'stg_{key}.dae').getroot().iter():
        if tag(g)!='mesh':continue
        src={}
        for s in g:
            if tag(s)=='source':
                for x in s:
                    if tag(x)=='float_array':src[s.get('id')]=np.array(x.text.split(),float).reshape(-1,3) if 'pos' in s.get('id').lower() else None
        for s in g:
            if tag(s)=='triangles':
                n=0;v=None
                for x in s:
                    if tag(x)=='input':
                        n=max(n,int(x.get('offset'))+1)
                        if x.get('semantic')=='VERTEX':v=int(x.get('offset'))
                for x in s:
                    if tag(x)=='p' and x.text:
                        i=np.array(x.text.split(),int).reshape(-1,n)[:,v]
                        out.append(next(p for p in src.values() if p is not None)[i].reshape(-1,3,3))
    return np.concatenate(out)
def points(key):return solid(key).reshape(-1,3)
def metal(tri,p,k):
    """Distance along the bolt from its seat to the nearest metal under its washer."""
    o=[i for i in range(3) if i!=k];best=9
    for n in range(12):
        q=p[o]+.0085*np.array([np.cos(n*np.pi/6),np.sin(n*np.pi/6)])
        a,b,c=(tri[:,i][:,o] for i in range(3));z=tri[:,:,k]
        det=(b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b[:,1]-a[:,1])*(c[:,0]-a[:,0])
        ok=np.abs(det)>1e-12;s=np.where(ok,det,1)
        u=((q[0]-a[:,0])*(c[:,1]-a[:,1])-(q[1]-a[:,1])*(c[:,0]-a[:,0]))/s
        w=((b[:,0]-a[:,0])*(q[1]-a[:,1])-(b[:,1]-a[:,1])*(q[0]-a[:,0]))/s
        hit=ok&(u>=-1e-6)&(w>=-1e-6)&(u+w<=1+1e-6)
        if hit.any():best=min(best,np.abs(z[:,0]+u*(z[:,1]-z[:,0])+w*(z[:,2]-z[:,0])-p[k])[hit].min())
    return best
rows=json.loads(vm.eval("""(function() local out={}
 for _,r in ipairs(G.list) do local b=K.newRoots();b.owned.s1=r[4]~=3 and r[4]~=4 or nil;b.owned.s3=true;b.idler=r[1]=="idler";b.tension=3;b.size=0
  for i,o in ipairs(G.bolts(b,r[1],r[4]) or {}) do out[#out+1]=string.format('["%s","%s",%f,%f,%f,"%s"]',r[1],"r6"..r[2],o[1],o[2],o[3],o.side and "x" or o.forward and "y" or "z") end end
 return "["..table.concat(out,",").."]" end)()"""))
cache={};bad=[]
assert len(rows)>24
for field,key,x,y,z,axis in rows:
    m=cache.setdefault(key,solid(key)) if (shop/f'stg_{key}.dae').exists() else None
    if key=='r6Idler' and x>.11:m=solid('r6IdlerWheel')+np.array([.115,0,-.085])
    if field=='second':m=np.concatenate([solid('r6Adapter'),solid('r6Front')])
    p=np.array([x,y,z]);gap=metal(m,p,'xyz'.index(axis))
    if gap>.004:bad.append((field,key,round(x,4),round(y,4),round(z,4),axis,round(float(gap),4)))
assert not bad,bad
print('PASS',len(rows),'fasteners sit on metal')
# The fan turns behind the whole drive.
fan=points('auxFan')[:,1].max()+.461
assert points('r6Idler')[:,1].min()-fan>.003,(points('r6Idler')[:,1].min(),fan)
for k in ('r6Belt11','r6Belt24','r6IdlerWheel'):assert points(k)[:,1].min()-fan>.010
print('PASS fan clears the drive')
have={k for k in re.findall(r'\["(\w+)"\]=\{x=',(Path('mod/lua/ge/extensions/shadetree/bounds1000.lua')).read_text())}
need='inlet9007 r6Adapter3 r6Scoop3 r6IdlerWheel'.split();assert not [k for k in need if k not in have]
road=Path('mod/vehicles/barstow/stg400_installed.jbeam').read_text()
for k in ('r6Adapter3','r6Scoop3','r6Base'):assert f'"sg4_{k}"' in road and (Path('mod/vehicles/barstow')/f'sg4_{k}.dae').exists()
