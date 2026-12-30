"""E on the intake lifts it with the carb still bolted on. The carb alone is still its own part."""
from pathlib import Path
src=Path('tests/bay1000.py').read_text(encoding='utf8')
exec(src[:src.rindex('vm.execute("""')])
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
function quatFromEuler() return Q end
shadetree_installed={model=function(s,k,m) return m end}
shadetree_spark={sound=function()end}
shadetree_service={clearFender180=function() return true end,clearIntake180=function() return true end}
shadetree_tune=dofile("mod/lua/ge/extensions/shadetree/tune.lua")
local M=vec3(0,1,1)
local function rig(top)
 local d=A.new()
 if not top then
  d.wing=0;d.loc.nut=6;d.loc.lid=5;d.loc.filter=4;d.loc.base=3
 end
 assert(A.valid(d))
 B.prepare(d)
 local s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=M,rot=Q,
  pos={iron=M+vec3(0,0,-.108),carb=M,base=M+vec3(0,0,.12)}}
 return s,d
end
local part="carb"
local function aim() return "lift",part,M end
local function at(p,from) eye=from or p+vec3(-.8,-.5,.8);f=(p-eye):normalized() end
local flank=M+vec3(-.12,-.1,-.05)
local function use(s) return B.act(s,"use",0,aim) end
local s,d=rig()
at(flank)
local on,why=B.intake118(s,eye,f,aim)
assert(on and why=="8 intake bolts still tight",tostring(why))
local ok,msg=use(s);assert(ok==false and msg==why and d.loc.iron==0)
for i=1,7 do d.rail[i]=0 end
ok,msg=use(s);assert(ok==false and msg=="1 intake bolt still tight",msg)
d.rail[8]=0
ok,msg=use(s);assert(ok==false and msg=="Disconnect fuel, throttle, vacuum",msg)
d.links.fuel,d.links.throttle=false,false
ok,msg=use(s);assert(msg=="Disconnect vacuum",msg)
-- A carb with its nuts off keeps its wide pickup until the intake is free.
for i=1,4 do d.bolts[i]=0 end
assert(not B.intake118(s,eye,f,aim))
d.links.vacuum=false
assert(B.intake118(s,eye,f,aim))
for i=1,4 do d.bolts[i]=3 end
-- The carb itself is never mistaken for the intake.
at(M+vec3(0,0,.06));assert(not B.intake118(s,eye,f,aim))
-- Looking away, or with full hands, nothing happens.
at(M+vec3(-.7,0,-.05));assert(not B.intake118(s,eye,f,aim))
at(flank);s.hand="lid";assert(not B.intake118(s,eye,f,aim));s.hand=nil
-- A carb nut or a line beside the crosshair does not hide a freed intake. One under it does.
local r=flank-eye;local side=f:cross(vec3(0,0,1)):normalized()
local nut={kind="bolt",id=1,level=3,pos=flank+side*.03}
assert(B.intake118(s,eye,f,aim,nut));nut.pos=flank+side*.01;assert(not B.intake118(s,eye,f,aim,nut))
local line=function() return "link","fuel",flank+side*.03 end
assert(B.intake118(s,eye,f,line));assert(not B.intake118(s,eye,f,function() return "link","fuel",flank end))
d.rail[1]=1;nut.pos=flank+side*.03;assert(not B.intake118(s,eye,f,aim,nut) and not B.intake118(s,eye,f,line));d.rail[1]=0
d.owned.carb.condition=71
ok,msg=use(s);assert(ok==true,msg)
local o=d.bay1000.items[s.grip10]
assert(o and o.bundle and d.loc.iron==-2 and d.loc.carb==-2 and A.valid(d) and B.valid(d))
s.pos.iron,s.pos.carb=nil,nil
-- Down on the floor, saved, picked up and seated again.
look(vec3(-1,5,0));ok,msg=use(s);assert(ok and not s.grip10,msg)
d=reload_save(d);s.data=d;assert(A.valid(d) and B.valid(d))
local id=next(d.bay1000.items);local v=d.bay1000.items[id]
look(vec3(v.x,v.y,v.z+v.h*.5));ok,msg=use(s);assert(ok and s.grip10==id,msg)
look(M);ok,msg=use(s);assert(ok,msg)
assert(d.loc.iron==0 and d.loc.carb==0 and d.owned.carb.condition==71 and A.all(d,3) and not next(d.bay1000.items))
for i=1,8 do assert(d.rail[i]==0) end
-- Park the dual plane with the carb attached, then seat a different 4V.
do
 local s,d=rig()
 local C=dofile("mod/lua/ge/extensions/shadetree/catalog900.lua")
 d.business={cash=400,economy=true}
 shadetree_catalog900=C
 d.catalog900=C.new();d.catalog900.owned.i3=true
 d.loc.carb,d.loc.quad,d.loc.iron,d.loc.dual=9,0,8,0
 for i=1,8 do d.rail[i]=0 end
 d.links.fuel,d.links.throttle,d.links.vacuum=false,false,false
 d.owned.quad.condition=72
 d.tune=shadetree_tune.new()
 d.tune.primary,d.tune.mix,d.tune.mixL,d.tune.mixR=67,1.375,1.5,1.25
 s.pos.dual=M+vec3(0,0,-.108);s.pos.quad=M
 at(flank)
 assert(B.bundle(s))
 local id=s.grip10
 look(vec3(-1,5,0));assert(use(s))
 local b=d.bay1000
 b.items.new={key="dual",model="inlet9003",label="Canyon",info={paid090="i3",variant=3},
  x=-2,y=3,z=0,w=.334,l=.479,h=.112,yaw=0,sleep=true,material="metal"}
 s.grip10="new";look(M)
 local ok,msg=use(s);assert(ok,msg)
 assert(d.loc.dual==0 and d.catalog900.intake==3 and not b.items.new and not s.grip10)
 assert(b.items[id].bundle.catalog900.intake==1 and A.valid(d) and B.valid(d))
 s.grip10=id;assert(not use(s) and b.items[id].bundle);s.grip10=nil
 -- Remove that new manifold and put it down, then change our mind and
 -- seat the original assembly. Validation must see an independent spare.
 assert(A.lift(d,"dual"));s.hand="dual"
 shadetree_installed.model=function(s,k,m) return C.model(s.data,k) or m end
 look(vec3(-2,3,0));assert(use(s))
 assert(b.items.new.label=="Canyon Air-Gap Dual",b.items.new.label)
 b.items.new.label="Dual plane" -- stale name written by the old build
 B.prepare(d)
 assert(b.items.new.label=="Canyon Air-Gap Dual")
 assert(b.items.new.source=="dual" and b.items.new.model=="inlet9003" and A.valid(d))
 d=reload_save(d);s.data=d;b=d.bay1000
 s.grip10=id;look(M)
 d.tune.fuel=2
 local token=b.items[id].bundle
 token.catalog900=nil -- old stock assembly from before catalog purchases
 token.tune.mixL=99 -- reject a bad tune without detaching the replacement
 local ok,msg=use(s)
 assert(ok==false and s.grip10==id and b.items[id].bundle==token and b.items.new.source=="dual",msg)
 assert(d.catalog900.intake==3 and d.loc.dual==-2 and d.tune.mixL==1.5)
 token.tune.mixL=1.5
 local ok,msg=use(s);assert(ok,msg)
 B.reconcile(s)
 local new=b.items.new
 assert(new.info.variant==3 and new.info.paid090=="i3" and not new.source and new.model=="inlet9003")
 assert(d.catalog900.intake==1 and d.catalog900.stageIntake==1 and d.tune.mixR==1.25 and d.tune.fuel==2)
 assert(d.loc.dual==0 and not d.floor.dual and d.loc.quad==0 and not d.floor.quad and A.valid(d))
 -- Seat the paid intake again. Turn nuts on the old body after saving.
 at(flank);assert(B.bundle(s));id=s.grip10
 look(vec3(-1,5,0));assert(use(s))
 s.grip10="new";look(M);assert(use(s))
 assert(d.loc.dual==0 and d.catalog900.intake==3 and not b.items.new and A.valid(d))
 local function nut(i,dir,cmd)
  local o=b.items[id]
  local p=vec3(o.x,o.y,o.z+.003)+shadetree_bundle1000.stud142(o.bundle,i)
  at(p+vec3(.003,0,.012),p+vec3(0,-.18,.73))
  if not dir then return B.hint(s,aim) end
  return B.act(s,cmd or "scroll",dir,aim)
 end
 local T=shadetree_tools1000
 -- A second 4V is independent of the carb still attached to the stock manifold.
 do
  local original=reload_save(d)
  d.carb065={quad={pump1=41}}
  d.meter900={quad={size=68}}
  b.items.tc={key="quad",model="vac900",label="Tri-County 600 vacuum",
   info={variant=3,owned={condition=99,jet=2,serial="Q-0650"},tune={primary=70,mix=1.5}},
   x=-2,y=3,z=0,w=.22,l=.28,h=.21,yaw=0,sleep=true,material="metal"}
  s.grip10="tc";look(M)
  local ok,msg=use(s)
  assert(not ok and msg=="Missing induction part record" and not b.items[id].bundle.body152,msg)
  b.items.tc.info.paid090="c3"
  local title,advice=B.hint(s,aim)
  assert(title=="Tri-County 600 vacuum" and advice:find("Seat part"),advice)
  assert(not b.items[id].bundle.body152)
  local ok,msg=use(s);assert(ok,msg)
  assert(d.catalog900.carb==3 and d.catalog900.intake==3 and d.owned.quad.condition==99)
  assert(not d.carb065.quad and not d.meter900.quad and d.tune.primary==70)
  for i=1,4 do assert(b.items[id].bundle.bolts[i]==3 and d.bolts[i]==0) end
  assert(A.valid(d) and B.valid(d))
  local swap=reload_save(d)
  d=reload_save(swap);s.data=d;b=d.bay1000
  assert(T.select(d,"combo","1/2"))
  local parked=b.items[id]
  look(vec3(parked.x,parked.y,parked.z+.166))
  local title,hint=B.hint(s,aim)
  assert(title=="Shop 4V body" and hint:find("4 nuts attached"),hint)
  for i=1,4 do for j=1,6 do assert(nut(i,-1)) end end
  local o=b.items[id]
  look(vec3(o.x,o.y,o.z+.166));assert(use(s))
  local held=b.items[s.grip10]
  assert(held and held.key=="quad" and held.model=="quad" and not held.source)
  assert(held.info.owned.condition==72 and held.info.cb065.pump1==41 and held.info.meter.size==68)
  assert(held.info.tune.primary==67 and held.info.variant==1 and b.items[id].label=="Shop 4V dual plane")
  assert(b.equipped.quad=="tc" and d.loc.quad==0 and d.catalog900.carb==3 and d.tune.primary==70)
  assert(not d.carb065.quad and not d.meter900.quad and A.valid(d) and B.valid(d))
  -- Or park both new parts and refit the original assembly intact.
  d=swap;s.data=d;b=d.bay1000;s.grip10=nil
  d.carb065.quad={pump1=6}
  assert(A.lift(d,"quad"));s.hand="quad";look(vec3(-2,3,0))
  assert(B.hint(s,aim)=="Tri-County 600 vacuum");assert(use(s))
  assert(A.lift(d,"dual"));s.hand="dual";look(vec3(-1,3,0));assert(use(s))
  s.grip10=id;look(M)
  local token=b.items[id].bundle
  token.tune.mixL=99
  assert(not use(s) and b.items.tc.source=="quad" and b.items.new.source=="dual")
  assert(d.carb065.quad.pump1==6 and d.owned.quad.condition==99)
  token.tune.mixL=1.5
  local ok,msg=use(s);assert(ok,msg)
  B.reconcile(s)
  assert(not b.items.tc.source and b.items.tc.label=="Tri-County 600 vacuum" and b.items.tc.info.cb065.pump1==6)
  assert(not b.items.new.source and b.items.new.label=="Canyon Air-Gap Dual")
  assert(d.catalog900.carb==1 and d.owned.quad.condition==72 and d.carb065.quad.pump1==41 and d.meter900.quad.size==68)
  assert(A.all(d,3) and d.tune.primary==67 and A.valid(d) and B.valid(d))
  d=original;s.data=d;b=d.bay1000;s.grip10=nil;s.hand=nil
 end
 assert(T.select(d,"combo","9/16"))
 local title,advice=nut(1)
 assert(title and title:find("Carb nut 1") and advice:find("1/2") and s.contact111=="mismatch",tostring(title))
 assert(not nut(1,-1) and b.items[id].bundle.bolts[1]==3)
 assert(T.select(d,"combo","1/2"))
 local title,advice=nut(1)
 assert(title:find("Carb nut 1") and advice:find("Loosen") and b.items[id].bundle.bolts[1]==3)
 s.rear1000=true
 assert(nut(1,-1,"wheelFallback"))
 s.rear1000=nil
 for i=1,4 do
  if i==4 then
   assert(b.items[id].bundle.bolts[4]==3)
   d=reload_save(d);s.data=d;b=d.bay1000
   assert(A.valid(d) and B.valid(d) and b.items[id].bundle.bolts[1]==0)
  end
  for j=(i==1 and 2 or 1),6 do local ok,msg=nut(i,-1);assert(ok,msg or "no nut") end
 end
 local o=b.items[id]
 d.tune.primary,d.tune.float2,d.tune.spring900=74,3,1
 look(vec3(o.x,o.y,o.z+.166));assert(use(s))
 assert(d.tune.primary==67 and d.tune.mixR==1.25 and d.tune.mixL==1.5 and d.tune.fuel==2)
 assert(not d.tune.float2 and not d.tune.spring900)
 assert(s.hand=="quad" and d.loc.quad==-1 and b.items[id].key=="dual" and not b.items[id].source)
 assert(b.items[id].model=="dual" and d.owned.quad.condition==72 and A.valid(d) and B.valid(d))
 look(M);assert(use(s))
 assert(d.loc.quad==0 and d.catalog900.intake==3 and d.owned.quad.condition==72 and A.valid(d) and B.valid(d))
 shadetree_installed.model=function(s,k,m) return m end
 shadetree_catalog900=nil
end
-- A 2V assembly has no claim on a paid 4V. Its old serial and tune
-- move with the carb even when a second body is running the engine.
do
 local s,d=rig()
 local C=dofile("mod/lua/ge/extensions/shadetree/catalog900.lua")
 local F=dofile("mod/lua/common/stgFreight090.lua")
 shadetree_catalog900=C
 d.catalog900=C.new()
 local c=d.catalog900
 c.owned.c2,c.owned.i3=true,true
 local b=B.bag120(d)
 b.carb090=F.record(d,{},"carb",nil,24).part090
 local serial=b.carb090.serial
 d.owned.carb.condition=76
 d.bolts={0,0,0,0}
 d.links.fuel,d.links.throttle,d.links.vacuum=false,false,false
 for i=1,8 do d.rail[i]=0 end
 at(flank);assert(B.bundle(s))
 local id=s.grip10
 look(vec3(-1,5,0));assert(use(s))
 c=d.catalog900
 c.carb,c.stageCarb,c.intake,c.stageIntake=2,2,3,3
 -- Legacy 2V tokens recorded even the loose catalog hardware.
 s.grip10=id;look(M);assert(use(s))
 assert(d.catalog900.carb==2 and d.catalog900.intake==3 and A.valid(d))
 at(flank);assert(B.bundle(s));id=s.grip10
 look(vec3(-1,5,0));assert(use(s))
 d.loc.quad,d.loc.dual=0,0;d.bolts={3,3,3,3}
 d.tune=shadetree_tune.new()
 d.tune.primary,d.tune.mix,d.tune.mixL,d.tune.mixR=81,1.25,1,1.5
 assert(A.valid(d))
 local o=b.items[id]
 look(vec3(o.x,o.y,o.z+.166));assert(use(s))
 local held=b.items[s.grip10]
 assert(held and held.key=="carb" and held.info.owned.condition==76)
 assert(held.part090.serial==serial and not b.carb090 and held.info.tune.primary==68)
 assert(d.tune.primary==81 and d.tune.mixL==1 and d.loc.quad==0 and A.all(d,3))
 assert(b.items[id].source=="iron" and A.valid(d) and B.valid(d))
 local seen={}
 assert(F.validPart(held,seen) and F.validSeats(d,seen))
 shadetree_catalog900=nil
end
-- Air cleaner still on: it blocks the view from above and comes along from the side.
s,d=rig(true);part="nut"
for i=1,8 do d.rail[i]=0 end
d.links.fuel,d.links.throttle,d.links.vacuum=false,false,false
at(flank);assert(not B.intake118(s,eye,f,aim))
part="lid";d.wing=0
at(flank,M+vec3(-.2,-.1,1.2));assert(not B.intake118(s,eye,f,aim))
at(flank,M+vec3(-1,-.3,.25));ok,msg=use(s);assert(ok,msg)
assert(d.loc.lid==-2 and d.loc.iron==-2 and A.valid(d))
local id=s.grip10
look(vec3(-1,5,0));assert(use(s))
local o=d.bay1000.items[id]
look(vec3(o.x,o.y,o.z+.166))
local title,advice=B.hint(s,aim)
assert(advice and advice:find("Lift lid") and not shadetree_bundle1000.bench142(o.bundle),tostring(advice))
local b=d.bay1000
b.items.spare={key="iron",model="iron",label="2V",info={},
 x=-2,y=3,z=0,w=.3,l=.475,h=.112,yaw=0,sleep=true,material="metal"}
s.grip10="spare";look(M)
local ok,msg=use(s)
assert(not ok and msg:find("air cleaner") and s.grip10=="spare" and d.loc.iron==-2 and A.valid(d))
""")
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
local d=A.new();d.wing=0;d.loc.nut=6;d.loc.lid=5;d.loc.filter=4;d.loc.base=3
B.prepare(d)
local M=vec3(0,1,1)
local s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=M,rot=Q,pos={carb=M,iron=M+vec3(0,0,-.108)}}
look(M)
for _,k in ipairs({"throttle","vacuum"}) do
 local function aim() return "link",k,M+vec3(.3,0,0) end
 for _,n in ipairs({1,-1}) do
  local ok,msg=B.act(s,"scroll",n,aim)
  assert(ok==true and msg==nil and d.links[k]==true,k)
 end
 -- E and a click are still handed on to the clip.
 assert(B.act(s,"use",0,aim)==nil and B.act(s,"use",1,aim)=="pickup")
end
for i=1,4 do d.bolts[i]=0 end
assert(B.act(s,"scroll",-1,function() return "lift","carb",M end)==true and d.loc.carb==0 and not s.hand)
assert(B.act(s,"scroll",1,function() return "link","fuel",M+vec3(.3,0,0) end)==nil)
""")
print("PASS 1.1.8 wheel leaves the throttle clip and vacuum hose alone")
print("PASS 1.1.8 intake lifts with its carb: what is left, carb alone, floor, save, refit, air cleaner")
print("PASS 1.4.2 4V swap and rollback, bench nut hover and turns, two carbs, tune and serial isolation")
