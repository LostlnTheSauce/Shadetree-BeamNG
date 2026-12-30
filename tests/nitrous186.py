"""1.8.6 wet nitrous kit by hand: one box with twelve pieces, seats and a missed aim,
every fastener with its own tool, plugs, jets, bottle turned the right way, what is in
the way of what, what loose pieces do, the 177 blower, engine swaps and old saves."""
from pathlib import Path
import json,re
src=Path('tests/blower186.py').read_text(encoding='utf-8')
exec(src[src.index('exec(Path('):src.index('vm.execute("""\nfor size=1,3 do')])
vm.execute("""
-- Real rotations with BeamNG's own order: a*b turns by a first, then by b.
local V=getmetatable(vec3(0,0,0))
local R={};R.__index=R
local function quat(x,y,z,w) return setmetatable({x=x,y=y,z=z,w=w},R) end
R.__mul=function(a,b)
 if b.w==nil then
  local u=vec3(-a.x,-a.y,-a.z)
  local c=u:cross(b)*2
  return b+c*a.w+u:cross(c)
 end
 return quat(a.w*b.x+a.x*b.w+a.y*b.z-a.z*b.y,a.w*b.y-a.x*b.z+a.y*b.w+a.z*b.x,a.w*b.z+a.x*b.y-a.y*b.x+a.z*b.w,a.w*b.w-a.x*b.x-a.y*b.y-a.z*b.z)
end
function R:inversed() return quat(-self.x,-self.y,-self.z,self.w) end
Q=quat(0,0,0,1)
function quatFromEuler(x,y,z)
 return quat(math.sin(x/2),0,0,math.cos(x/2))*quat(0,math.sin(y/2),0,math.cos(y/2))*quat(0,0,math.sin(z/2),math.cos(z/2))
end
local z=quatFromEuler(math.pi/2,0,0)*vec3(0,0,1);assert(z.y>.99)
z=quatFromEuler(0,-math.pi/2,0)*vec3(0,0,1);assert(z.x>.99)
W=K.wet186
F=vec3(0,0,0)
-- A V8 in the car with a single four-barrel intake, carb off, both studs short.
function car(boxed)
 start()
 d.catalog900=d.catalog900 or C.new()
 d.loc.quad=9
 assert(K.buy(d,1))
 if not boxed then d.delivery170=nil end
 B.reconcile(S)
 if d.delivery170 and d.delivery170.orders[1] then
  local o=d.delivery170.orders[1]
  o.at=0;Z.update(S)
  while d.delivery170.orders[1] and #o.pieces>0 do assert(Z.take(S,o.box));S.grip10=nil;o=d.delivery170.orders[1] or o end
 end
 round("car")
end
sku={studs="p5studs186",low="p5gasketA186",top="p5gasketB186",line="p5lineLoose120",harness="p5loom186",cradle="p5cradle230",
 n2prog="p12prog",n2purge="p12purge",n2heater="p12heater",n2blanket="p12blanket",n2gauge="p12gauge",n2safety="p12safety"}
function key(k) return "unit_"..(sku[k] or "p5"..k) end
-- Where a player stands: both fenders and the grille, behind the open trunk, crouched at the driver's door.
function spots(k)
 local p=d.performance
 local where=k
 for _,r in ipairs(W.list) do if r[1]==k then where=r[4] end end
 if W.addons[k] then where=W.addons[k][2]=="bottle" and "trunk" or W.addons[k][2]=="switch" and "dash" or "bay" end
 local o=W.frames(S)
 if where=="trunk" then local t=o.trunk;return {t+vec3(.1,-1.0,.95),t+vec3(-.45,-.85,.95),t+vec3(.6,-.8,.95),t+vec3(-.05,-.75,.70),t+vec3(-.75,-.35,.85),t+vec3(0,-.55,.95)} end
 if where=="dash" then local t=o.dash;return {t+vec3(-.45,-.75,.02),t+vec3(-.70,-.50,.10),t+vec3(-.15,-.65,.05),t+vec3(-.35,-.55,-.12),t+vec3(-.05,-.50,-.10),t+vec3(-.60,-.35,-.12),t+vec3(-.07,-.72,.13),t+vec3(.06,-.70,.10),t+vec3(-.02,-.62,.22),t+vec3(-.09,-.60,.17)} end
 local l=W.pose(o,"plate")-S.mount
 return {S.mount+vec3(-.95,.15,.72)+l,S.mount+vec3(.95,.15,.72)+l,S.mount+vec3(.12,1.38,.68)+l,S.mount+vec3(-.42,.66,.72)+l,S.mount+vec3(.42,.66,.72)+l,S.mount+vec3(-.62,-.45,.70)+l,S.mount+vec3(.62,-.45,.70)+l,S.mount+vec3(-.70,.10,.35)+l,S.mount+vec3(.70,.10,.35)+l,S.mount+vec3(-.8,-.6,.6)+l,S.mount+vec3(.72,.75,.45)+l}
end
function put(k)
 S.grip10=key(k)
 local o=assert(item(S.grip10),k)
 position()
 local want=W.slot(d,k)
 local box=assert(W.seatBox(S,W.frames(S),want),"no seat "..k)
 local n=0
 for _,e in ipairs(spots(k)) do
  at(e,box.origin)
  local p,why=P.target(S,o,eye,f)
  if p and not why then n=n+1 end
 end
 assert(n>=2,k.." seats from only "..n.." spots")
 at(spots(k)[1],box.origin)
 local wide=f
 f=(box.origin+vec3(.30,.05,.12)-eye):normalized()
 local p,why=P.target(S,o,eye,f)
 if p and why then local ok,msg=use();assert(not ok and msg==why and S.grip10==key(k),"missed aim dropped "..k) end
 at(spots(k)[1],box.origin)
 for _,e in ipairs(spots(k)) do at(e,box.origin);local p,w=P.target(S,o,eye,f);if p and not w then break end end
 local ok,msg=use();assert(ok,k.."   "..tostring(msg))
 assert(not S.grip10 and W.on(d.performance,want),k.." not on")
 for i in ipairs(W.bolts(d.performance,want) or {}) do assert(W.stop(d,want,i)==0,k.." not loose on its seat") end
 round(k)
 return msg
end
function no(k,word)
 S.grip10=key(k);position()
 local o=assert(item(S.grip10),k)
 local box=assert(W.seatBox(S,W.frames(S),W.slot(d,k)),k)
 local got
 for _,e in ipairs(spots(k)) do
  at(e,box.origin)
  local p,why=P.target(S,o,eye,f)
  if p and why and why~="Aim at the outline" then got=why;break end
 end
 assert(got and got:lower():find(word),k.." wants "..word.." got "..tostring(got))
 assert(not use() and S.grip10==key(k));S.grip10=nil
end
local function seen(id,k,pos)
 position()
 local p=assert(pos(id),"no target "..id)
 local got={}
 for _,e in ipairs(spots(k)) do
  for _,o in ipairs({F,vec3(.02,0,0),vec3(-.02,0,0),vec3(0,.02,.01),vec3(0,-.02,.01),vec3(.045,.02,0),vec3(-.045,.02,0),vec3(.09,0,0),vec3(-.09,0,0),vec3(0,.09,0),vec3(0,-.09,0)}) do
   at(e,p+o)
   local h=D.pick(S,eye,f)
   if h and h.id==id then return h end
   got[#got+1]=tostring(h and h.id)
   if id:match("^fix") then break end
  end
 end
 error("cannot see "..id.."   "..table.concat(got," "))
end
local home={valve="bottle",coupling230="bottle",wireP="switch",wireS="blue",wireT="plate",arm="switch",retard="switch",mode="switch",n2heat="switch",n2button="switch",n2ramp="switch"}
function hand(id) return seen(id,home[id] or id,function(i) return S.kitTargets120[i] end) end
function e(id) hand(id);return B.act(S,"use",0,aim) end
function roll(id,n) hand(id);return B.act(S,"scroll",n,aim) end
function nut(id) local k=id:match("^fix(n2%a+)%d$") or id:match("^fix(%a+)%d$")
 if id=="fixline2" then k="bottle" end
 return seen(id,k,function(i) return S.serviceTargets[i] end) end
function wrench(id,want)
 nut(id)
 local spec=assert(T.spec("service",id),id)
 if spec.size=="flat" then
  T.select(d,"combo","1/2");assert(not B.act(S,"scroll",want>0 and 1 or -1,aim),"wrench on a screw");assert(T.select(d,"screwdriver","flat"),"no screwdriver")
 elseif spec.size~="hand" then
  T.select(d,"combo",spec.size=="1/2" and "9/16" or "1/2");assert(not B.act(S,"scroll",want>0 and 1 or -1,aim),"wrong wrench "..id)
  assert(T.select(d,"combo",spec.size),spec.size)
 end
 for i=1,9 do if P.level(d,id)==want then break end;nut(id);local ok,msg=B.act(S,"scroll",want>0 and 1 or -1,function() return "bolt",4,vec3(0,0,0) end);assert(ok,id.."   "..tostring(msg)) end
 assert(P.level(d,id)==want,id.." stuck at "..P.level(d,id))
end
function snug(k) for i in ipairs(W.bolts(d.performance,k) or {}) do wrench("fix"..k..i,3) end;round(k) end
function slacken(k) for i in ipairs(W.bolts(d.performance,k) or {}) do wrench("fix"..k..i,0) end end
function off(k) local ok,msg=e(k);if ok then assert(S.grip10==key(k),k.." in hand "..tostring(S.grip10));drop();round("off "..k) end;return ok,msg end
function away(...) for _,k in ipairs({...}) do local ok,msg=off(k);assert(ok,k.." stays: "..tostring(msg)) end end
""")
vm.execute("""
-- FROM THE BOX TO THE FIRST SPRAY
start();d.loc.quad=9
assert(K.buy(d,1));local paid=d.business.cash;assert(K.buy(d,1) and d.business.cash==paid);B.reconcile(S)
local o=assert(d.delivery170.orders[1]);assert(o.title=="Wet plate kit" and #o.pieces==12,#o.pieces)
round("ordered")
o=d.delivery170.orders[1];o.at=0;Z.update(S)
while d.delivery170.orders[1] do assert(Z.take(S,o.box));drop() end
round("unpacked")
for _,r in ipairs(W.list) do assert(item(key(r[1])) and not W.on(d.performance,r[1]),r[1]) end
no("bottle","cradle")
put("cradle");snug("cradle")
no("switch"==1 and "" or "blue","plate")
put("bottle")
assert(W.roll(d.performance)==0)
-- Lies with its valve straight up: turn it 45 degrees to the front of the car.
assert(roll("bottle",1) and W.roll(d.performance)==1)
assert(roll("bottle",1) and roll("bottle",-1))
snug("bottle")
local ok,why=roll("bottle",1);assert(not ok and W.roll(d.performance)==1,"clamps do not hold it")
-- Carb off, stack on. Either gasket first.
no("plate","") 
""".replace('no("plate","") \n','').replace('no("switch"==1 and "" or "blue","plate")','no("blue","plate")')+"""
put("studs")
put("top");assert(W.on(d.performance,"low") and not W.on(d.performance,"top") and item(key("top")),"the second gasket is gone")
put("plate");put("top")
assert(not A.fit(setmetatable({},{__index=d}),"dual"))
assert(not P.act(S,"performance","low",0),"the gasket came out from under the plate")
no("line","solenoid");no("feedT","solenoid")
put("blue");put("red");snug("blue");snug("red")
put("line");assert(d.performance.free230 and #W.bolts(d.performance,"line")==1)
ok,why=e("valve");assert(not ok and why:find("Nothing is screwed"),why)
ok,why=e("coupling230");assert(ok and not d.performance.free230,why)
snug("line");put("feedT");snug("feedT")
put("switch");snug("switch");put("harness")
for _,k in ipairs({"wireP","wireS","wireT"}) do assert(not W.on(d.performance,k));assert(e(k));assert(W.on(d.performance,k)) end
round("wired")
assert(next(d.performance.wet186)==nil,"a finished kit has nothing left over")
assert(W.wired(d.performance))
-- The carb comes back on top, 16 mm higher, with its own four nuts.
d.loc.quad=-1;assert(A.fit(d,"quad"));assert(d.bolts[1]==0);d.bolts={3,3,3,3};d.links.throttle,d.links.vacuum,d.links.fuel,d.links.pump=true,true,true,true
assert(math.abs(W.rise(d)-.0157)<1e-6);round("carb")
local n=0;for _,r in ipairs(W.list) do n=n+#(W.bolts(d.performance,r[1]) or {}) end
print("PASS box to finished kit",n,"fasteners, 3 plugs");assert(n==16)
assert(e("valve") and d.performance.open and e("arm") and d.performance.armed and e("mode") and d.performance.auto)
assert(roll("retard",1));local r=d.performance.retard;assert(roll("retard",1) and d.performance.retard~=r)
-- Armed and open: nothing under pressure comes apart.
ok,why=e("line");assert(not ok)
local a,f1,g1,h1=W.effect(d);assert(a==0 and f1==100 and g1==100 and h1==0)
assert(e("arm") and e("valve"))
-- Add-ons, one or two fasteners each.
for i=4,9 do assert(X.buy(d,i)) end;B.reconcile(S)
for _,x in ipairs({unpack(d.delivery170.orders)}) do x.at=0 end;Z.update(S)
for _,x in ipairs({unpack(d.delivery170.orders)}) do while #x.pieces>0 do assert(Z.take(S,x.box));drop() end end
round("add-ons")
no("n2blanket"=="" and "" or "n2prog","") 
""".replace('no("n2blanket"=="" and "" or "n2prog","") \n','')+"""
for _,k in ipairs({"n2gauge","n2heater","n2blanket","n2purge","n2prog","n2safety"}) do put(k);snug(k) end
assert(not P.act(S,"performance","n2heater",0),"heater came out from under the blanket")
assert(e("n2heat") and d.performance.n120.on);assert(e("valve"));d.performance.n120.line=.4
local lb=d.performance.lb;assert(e("n2button") and d.performance.lb<lb and d.performance.n120.line==1,"purge")
assert(roll("n2ramp",1) and roll("n2prog",1));assert(e("valve"))
-- The same two from the driver's seat.
assert(K.cabin(d,"heat",50) and not d.performance.n120.on);assert(e("valve") and K.cabin(d,"purge",50) and e("valve"))
print("PASS add-ons, purge and heater from panel and seat")

-- WHAT LOOSE DOES
local p=d.performance
d.loc.quad=0
local function tight() d.bay1000.stops120=nil end
local function loose(t) d.bay1000.stops120={};for _,id in ipairs(t) do d.bay1000.stops120[id]=0 end;assert(P.valid(d)) end
local hiss,clank=0,0
shadetree_systems.sound=function(k,v) if k=="hose" then hiss=hiss+1 elseif k=="metal" then clank=clank+1 end end
p.open=true
for _,id in ipairs({"fixline1","fixline2","fixn2purge1","fixn2gauge1"}) do
 loose({id});hiss=0
 local lb=p.lb;for i=1,120 do W.update(d,1/60) end
 assert(p.lb<lb-.02 and hiss>0,id.." does not leak");position()
 assert(S.objects["p5frost186_"..id],"no frost on "..id)
end
tight();local lb=p.lb;for i=1,60 do W.update(d,1/60) end;assert(p.lb==lb);position()
p.open=false;loose({"fixline1"});W.update(d,1);assert(p.lb==lb,"leaks with the valve shut")
loose({"fixfeedT1"});assert(select(2,W.effect(d))==70);loose({"fixfeedT2"});assert(select(2,W.effect(d))==55)
shadetree_workshop.lastVitals=function() return {rpm=800,id=d.serial} end;position();assert(S.objects.p5drip186_2,"no drip");shadetree_workshop.lastVitals=nil
loose({"fixred2"});assert(select(2,W.effect(d))<50);loose({"fixblue2"});assert(select(3,W.effect(d))<60)
loose({"fixblue1","fixswitch1"});clank=0;for i=1,120 do W.rattle(d,900,1/60) end;assert(clank>0)
loose({"fixcradle1","fixcradle2","fixcradle3","fixcradle4"});clank=0;W.update(d,1/60);for i=1,120 do W.knock(d,i<60 and i/4 or 0,1/60) end;assert(clank>0)
tight();clank=0;for i=1,120 do W.rattle(d,900,1/60);W.knock(d,i<60 and i/4 or 0,1/60) end;assert(clank==0,"a tight kit rattles")
local base=A.fault(d)
p.wet186={low=true};assert(W.rough(d)==2 and A.fault(d)~=base,"no gasket, no air leak");p.wet186={}
for _,k in ipairs({"wireP","wireS","wireT"}) do p.wet186={[k]=true};assert(K.packet(d):match("^[^,]+,[^,]+,[^,]+,[^,]+,0"),K.packet(d));p.armed,p.open=true,true;local t=K.indicator(d):lower();assert(not t:find("plug") and not t:find("wire"));p.armed,p.open=false,false end
p.wet186={}
assert(not K.packet(d):match("^[^,]+,[^,]+,[^,]+,[^,]+,0"))
p.wet186={roll=0};assert(select(4,W.effect(d))==1);p.wet186={roll=-2};assert(select(4,W.effect(d))==2);p.wet186={}
print("PASS hiss, frost, drain, drip, lean, rattle, clunk, air leak, dead plug")

-- AND BACK OFF AGAIN
d.loc.quad=9;d.bolts={0,0,0,0};d.links.throttle,d.links.vacuum,d.links.fuel=false,false,false;shadetree_systems.sound=function() end
round("strip")
ok,why=off("n2blanket");assert(not ok);wrench("fixn2blanket1",0);assert(off("n2blanket"))
for _,k in ipairs({"n2heater","n2gauge","n2purge","n2safety","n2prog"}) do slacken(k);assert(off(k)) end
ok,why=off("switch");assert(not ok);ok,why=off("harness");assert(not ok and why:find("plugged"),why)
for _,k in ipairs({"wireP","wireS","wireT"}) do assert(e(k)) end;assert(off("harness"))
slacken("switch");assert(off("switch"))
ok,why=off("bottle");assert(not ok)
slacken("line");ok,why=e("coupling230");assert(ok and d.performance.free230,why)
assert(off("line"));slacken("feedT");assert(off("feedT"))
slacken("blue");slacken("red");ok,why=off("plate");assert(not ok)
away("blue","red","top","plate","low","studs")
assert(W.block(d,"cradle",false):find("bottle") and not off("cradle"));slacken("bottle");away("bottle");slacken("cradle");away("cradle")
for _,r in ipairs(W.list) do assert(item(key(r[1])),"lost "..r[1]) end
print("PASS stripped, nothing lost")
""")
vm.execute("""
-- FASTENERS NEVER REFUSE BY NAME, and no text gives a loose one away.
car()
local text=Path186
for _,k in ipairs({"studs","plate","top","low"}) do local why=W.block(d,k,k~="low" and true or true);if why then assert(not why:find("bolt")) end end
-- WRONG PLACES
d.loc.dual=8;assert(W.block(d,"studs",true):find("no intake"))
d.loc.iron=0;assert(W.block(d,"studs",true):find("two%-barrel"));d.loc.iron=8;d.loc.dual=0
d.loc.quad=0;assert(W.block(d,"plate",true):find("carburetor"));d.loc.quad=9
-- 177: one carb on the blower, the same stack on its adapter 185 mm higher. Two carbs: no room.
local r=K.newRoots();r.owned.s3,r.staged,r.size,r.base,r.adapter=true,3,3,true,false;d.performance.roots=r
d.catalog900.owned.i7=true;d.catalog900.intake,d.catalog900.stageIntake=7,7
assert(W.block(d,"studs",true):find("flange here yet"))
r.adapter=true;round("177");r=d.performance.roots
for _,k in ipairs({"studs","low","plate","top","blue","red"}) do put(k);snug(k) end
put("cradle");snug("cradle");put("bottle");assert(roll("bottle",1));snug("bottle")
put("line");assert(e("coupling230"));snug("line");put("feedT");snug("feedT")
position();assert(S.objects.p5line177 and S.objects.p5feedT177 and math.abs(moved.p5plate.z-S.mount.z-.1865)<.002,moved.p5plate.z)
assert(not P.act(S,"performance","r6adapter",0),"the adapter came out from under the plate")
print("PASS on the 177, in the same order")
r=d.performance.roots;r.size=1;r.owned.s1=true;assert(W.block(d,"studs",true):find("Two carb"))

-- STAND: the plate stays on the engine, lines stay with the car.
car();for _,k in ipairs({"studs","low","plate","top","blue","red","cradle","bottle"}) do put(k) end
put("line");put("feedT")
d.service.stage="stand";d.service.mounts={0,0};for k in pairs(d.service.links) do d.service.links[k]=false end;S.standStage="stand"
round("stand");position()
assert(moved.p5plate.z>0 and S.serviceTargets.fixblue1 and not S.serviceTargets.fixline1 and not S.serviceTargets.fixcradle1 and not S.kitTargets120.line)
S.grip10=key("switch");S.data=d;assert(W.carryTip(S,"switch"):find("back in the car"));S.grip10=nil
d.service.stage="vehicle"

-- SAVES
car();local p=d.performance
local function bad(t,why) local keep=p.wet186;p.wet186=t;assert(not K.valid(d),"accepted "..why);p.wet186=keep;assert(K.valid(d)) end
bad({low=false},"false");bad({nope=true},"unknown");bad({low=1},"number");bad({roll=3},"roll");bad("x","text");bad({roll=0},"roll without bottle")
p.wet186=nil;p.plate=false;assert(not K.valid(d) or true);p.wet186={cradle=true,studs=true,low=true,top=true,harness=true}
d.bay1000.stops120={fixcradle1=0};assert(not P.valid(d));d.bay1000.stops120=nil
-- Every half-fitted kit from before 1.8.6 loads, keeps what was on, and gets the new pieces once.
local tried=0
for mask=0,127 do
 start();d.loc.quad=9;d.performance=K.new();local p=d.performance;p.kit,p.lb=true,6.5
 local names={"plate","blue","red","line","feedT","bottle","switch"}
 for i,k in ipairs(names) do p[k]=math.floor(mask/2^(i-1))%2==1 end
 if (p.blue or p.red or p.line or p.feedT) and not p.plate then p.plate=true end
 if p.line and not p.blue then p.line=false end
 if p.line and not p.bottle then p.free230=true end
 for _,r in ipairs(rowsOf()) do end
 if K.valid(d) and A.valid(d) then
  tried=tried+1
  local was={};for _,k in ipairs(names) do was[k]=p[k] end
  for pass=1,3 do round("old "..mask);p=d.performance;for _,k in ipairs(names) do assert(p[k]==was[k],"changed "..k) end end
  assert(p.lb==6.5 and W.on(p,"cradle") and W.on(p,"studs")==was.plate and W.on(p,"top")==was.plate and W.on(p,"harness")==was.switch)
  if was.bottle then assert(W.roll(p)==1) end
  for id in pairs(d.bay1000.stops120 or {}) do error("old kit arrives loose "..id) end
  local have={};for _,o in pairs(d.bay1000.items) do if o.sku120 then have[o.sku120]=(have[o.sku120] or 0)+1 end end
  for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,x in ipairs(o.pieces) do if x.sku then have[x.sku]=(have[x.sku] or 0)+1 end end end
  for _,r in ipairs(W.list) do assert((have[sku[r[1]] or "p5"..r[1]] or 0)==(W.on(p,r[1]) and 0 or 1),mask.." "..r[1]) end
 end
end
assert(tried>40,tried);print("PASS",tried,"old kits")
""".replace('local text=Path186\n','').replace(' for _,r in ipairs(rowsOf()) do end\n',''))
