"""1.9.5: the blower carb plate lifts off and goes back on with its carburetors bolted to it."""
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
local seq=0
for size=1,3 do
 start()
 if size==3 then assert(X.buy(d,1)) else assert(K.buy(d,27+size)) end
 B.reconcile(S)
 local o=d.delivery170.orders[1];o.at=0;Z.update(S)
 while o and #o.pieces>0 do assert(Z.take(S,o.box));drop();o=d.delivery170.orders[1] end
 swapIntake()
 seat("r6Case"..size,"size");tighten("size")
 seat("r6Adapter","adapter");tighten("adapter")
 d.loc.quad=-1;assert(A.fit(d,"quad"));d.bolts={3,2,3,3}
 d.tune.primary=71;d.owned.quad.condition=83;d.owned.quad.jet=3
 if size~=3 then seat("r6Front","second");tighten("second");d.bay1000.stops120={fixr6second2=1};seat("r6Rail","rail");tighten("rail") end
 local want=d.loc.quad
 -- In the right order, with a reason for each thing still attached.
 d.links.fuel,d.links.throttle=true,true
 if size~=3 then
  local ok,why=take("r6adapter");assert(not ok and why:find("fuel line"),why)
  loosen("rail");assert(take("r6rail"));drop()
 end
 local ok,why=take("r6adapter");assert(not ok and why=="Disconnect fuel, throttle",why)
 d.links.fuel,d.links.throttle=false,false
 ok,why=take("r6adapter");assert(not ok and why:find("still attached"),why)
 assert(d.loc.quad==0 and d.bolts[2]==2 and (size==3 or d.performance.roots.second),"a refused lift changed something")
 loosen("adapter")
 -- With its nuts off a carb stays behind.
 local b=d.bolts;d.bolts={0,0,0,0};ok,why=take("r6adapter");assert(not ok and why:find("loose on the plate"),why);d.bolts=b
 ok,why=take("r6adapter");assert(ok,why)
 local v=item(S.grip10)
 assert(S.grip10=="unit_r6Adapter" and v.plate195.carb and (size==3)==(v.plate195.second==nil))
 assert(d.loc.quad==-2 and not d.performance.roots.adapter and not d.performance.roots.second and B.hidden(d,"quad"))
 local seen={};P.loose(d,"x",v,vec3(0,0,0),Q,function(k,m,p) assert(not seen[k],k);seen[k]={m,p} end)
 assert(seen.rearCarbx and math.abs(seen.rearCarbx[2].y-(size==3 and 0 or -.116))<1e-6 and (size==3 or seen.frontCarbx[1]=="r6Front"),"carbs not drawn on the plate")
 drop();round("on the bench")
 v=item("unit_r6Adapter")
 assert(v and v.plate195 and v.h>.2 and not item("unit_r6Front"),"a second front carb turned up")
 local n=0;for _,x in pairs(d.bay1000.items) do if x.key=="quad" then n=n+1 end end;assert(n==0,"the rear carb turned up twice")
 -- Another setting in the live tune meanwhile, then the plate goes back on.
 d.tune.primary=60;d.owned.quad.condition=50
 seat("r6Adapter","adapter")
 local r=d.performance.roots
 assert(d.loc.quad==0 and r.adapter and (size==3 or r.second) and d.bolts[1]==3 and d.bolts[2]==2)
 assert(d.tune.primary==71 and d.owned.quad.condition==83 and d.owned.quad.jet==3,"the carb lost its own settings")
 if size~=3 then assert(P.level(d,"fixr6second2")==1 and P.level(d,"fixr6second1")==3) end
 tighten("adapter")
 if size~=3 then seat("r6Rail","rail");tighten("rail") end
 assert(K.rootPacket(d));round("back on")
 print("PASS plate "..size)
end
""")
print("PASS plate195: the carb plate off and on with its carbs, settings and nuts kept")
