"""0.95 light circuits, tool chest, parts drawers and lamp heads.
Run from Shadetree with Lupa and BEAMNG_HOME. Real garage, bay, tripod and
loose-part modules; mocked camera, scene, lights and save. workshop.lua is
compiled and its hooks are checked as text, not run."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json, os

vm=LuaRuntime()
src=Path('tests/jobs111.py').read_text(encoding='utf8')
setup=src[src.index('game=Path('):src.index('vm.execute("""\nshadetree_spark.sound')]
setup=setup.replace('dipstick130"""','dipstick130 bay tripod070"""')
exec(setup)

# Integration: the chunk still fits Lua's limits and every hook is present.
workshop=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf8')
vm.compile(workshop)
assert workshop.count('shadetree_bay.place(')==workshop.count('M.fitout095.place(S,spawnProp,move,lamp)')==4,'a bay refresh skips the chest'
for hook in ['M.fitout095.sync(S)','M.fitout095.stored(S,p)','M.fitout095.dark(S,name,brightness)','M.fitout095.plate(S,hit)',
             'M.fitout095.station(S,eye,f)','M.fitout095.slide(S,dt,move,save)','M.fitout095.roll(S,move,','M.fitout095.park(S,save)',
             'M.fitout095.turn(S,delta)','M.fitout095.strips(S)','shadetree_tripod070.tilt095(S,delta)','shadetree_tripod070.switch095(S,save)']:
    assert hook in workshop,hook
assert workshop.count('M.fitout095.cancel(S,move)')==2,'Esc and leaving put the chest back'

def to_python(t):
    if not hasattr(t,'items'): return t
    if len(t)>0: return [to_python(t[i]) for i in range(1,len(t)+1)]
    return {k:to_python(v) for k,v in t.items()}
vm.globals().reload095=lambda t:vm.table_from(json.loads(json.dumps(to_python(t))),recursive=True)
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local F=dofile("mod/lua/common/stgGarage095.lua")
local T,B,BAY=shadetree_tripod070,shadetree_bay1000,shadetree_bay
local objs,nextId,writes={},1,0
local function newObj()
 local o={id=nextId,fields={},setScale=function()end,delete=function(self) objs[self.id]=nil end,
  setPosition=function(self,p) self.p=p end,registerObject=function()end,getID=function(self) return self.id end,
  setField=function(self,k,_,v) writes=writes+1;self.fields[k]=v end,
  setPosRot=function(self,x,y,z,a,b,c,w) writes=writes+1;self.p=vec3(x,y,z);self.q=quat(a,b,c,w) end}
 objs[o.id]=o;nextId=nextId+1
 return o
end
scenetree={findObjectById=function(id) return objs[id] end}
debugDrawer={drawLine=function()end}
ColorF=function() return 0 end
local d=assert(shadetree_scenarios.build(5))
d.garage={level=1,light=1,tripod=0}
d.business=d.business or {}
d.business.spots350,d.business.dark900=nil,nil
d.bay1000={items={},next=1,equipped={},turned={}}
local S,poses,turns,models
local loft=false
local names={"tasklight","worklight","entrylight","west155","north155","stand805","benchlight","cabinet130","buildLamp","strip130","shelf130"}
local function spawn(k,m) S.objects[k]=newObj().id;models[k]=m or k end
local function move(k,p,q) assert(S.objects[k],k);poses[k]=p;turns[k]=q end
-- As lamp() in workshop.lua.
local function lamp(k,p,_,power)
 local o=newObj();o.p=p;S.objects[k]=o.id
 for _,n in ipairs(names) do if n==k then
  S.switched900=S.switched900 or {};S.switched900[k]=power
  if F.dark(S,k,power) then S.switched900[k]=0;power=0 end
  if d.business.dark900 then power=0 end
 end end
 o.fields.brightness=tostring(power)
end
local function refresh() BAY.place(S,S.centre,spawn,move,lamp);F.place(S,spawn,move,lamp) end
local function session()
 S={data=d,id=123,rear1000=true,objects={},pos={},centre=vec3(0,0,0),rot=quatFromEuler(0,0,.6),loft130=loft or nil}
 S.mount=S.rot*vec3(0,1.32,.82);S.bench=S.rot*(loft and vec3(4.46,1.06,.9) or vec3(2.15,.27,.9))
 poses,turns,models={},{},{}
 for _,k in ipairs(names) do lamp(k,S.centre,1,1.1) end
 refresh()
end
local saves=0
local function save() F.sync(S);saves=saves+1;return true end
local function fail() F.sync(S);return false end
local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z or 0) end
local function near(a,b,tol) return (a-b):length()<(tol or .003) end
local function power(k) return tonumber(objs[S.objects[k]].fields.brightness) end
local eye,f
core_camera={getPosition=function()return eye end,getForward=function()return f end}
local function look(from,to) eye=from;f=(to-from):normalized() end

-- The chest starts on a legal spot, reuses existing art and is saved there.
session()
local c=d.garage.chest095
assert(F.valid(c) and not c.open and not c.loft and models.chest095=="case140" and models.chest095_6=="drawer140_6")
assert(near(poses.chest095,at(c.x,c.y)),"chest drawn at its record")
for _,bad in ipairs({{x=0/0,y=0,t=0},{x=99,y=0,t=0},{x=1,y=1,t=.5},{x=1,y=1,t=4},{x=1,y=1,t=0,open=7},{x=1,y=1,t=0,loft=false},"spot"}) do
 assert(not F.valid(bad),"bad record")
 d.garage.chest095=bad;session()
 assert(F.valid(d.garage.chest095),"bad record replaced")
end
-- A legal record in the middle of the car bay is not used.
d.garage.chest095={x=0,y=0,t=0};session()
assert(math.abs(d.garage.chest095.x)>1.2,"chest left in the car bay")
print("PASS chest start, art fallback, bad records")

-- Light circuits.
local function hit(x,y,h,r)
 local v=at(x,y,h)-eye
 local depth=v:dot(f)
 return depth>.05 and depth<2.2 and (v-f*depth):length()<r
end
look(at(3.10,-3.0,1.6),at(3.10,-4.263,1.643))
local id,title,text=F.plate(S,hit)
assert(id==F.overhead095 and text=="Switch off",tostring(title))
look(at(3.34,-3.0,1.6),at(3.34,-4.263,1.643))
assert(F.plate(S,hit)==F.bench095)
look(at(2.86,-3.0,1.6),at(2.86,-4.263,1.643))
assert(not F.plate(S,hit),"main switch belongs to 904")
local ok,why=F.switch(S,F.overhead095,fail)
assert(not ok and why:find("save") and d.garage.lights095==nil and power("tasklight")>0,"failed save")
assert(F.switch(S,F.overhead095,save) and d.garage.lights095.overhead)
for i,k in ipairs(names) do assert((power(k)==0)==(i<=6),k);assert((S.switched900[k]==0)==(i<=6),k) end
refresh()
assert(power("tasklight")==0 and power("benchlight")>0,"bay refresh relit a dark circuit")
assert(F.strips(S).data.business.dark900==true and not d.business.dark900,"strips follow without touching the save")
d.garage=reload095(d.garage);session()
assert(power("west155")==0 and power("strip130")>0,"reload")
d.business.dark900=true
ok,why=F.switch(S,F.overhead095,save)
assert(not ok and why:find("main") and d.garage.lights095.overhead,"main switch first")
refresh();assert(power("benchlight")==0,"bay refresh ignored the main switch")
d.business.dark900=nil
assert(F.switch(S,F.overhead095,save) and d.garage.lights095==nil and math.abs(power("west155")-1.1)<1e-6 and F.strips(S)==S,"back on")
assert(not F.switch(S,1,save))
print("PASS circuits, plates, failed save, bay refresh, reload, main switch")

-- Drawers.
d.garage.chest095={x=5.3,y=-3.2,t=2};session()
local function chest(x,y,z)
 local p=S.chest095 or S.spot095
 local v=quatFromEuler(0,0,p.t*math.pi*.5)*vec3(x,y,0)
 return at(p.x+v.x,p.y+v.y,z)
end
local function level(n) return .105+n*.115 end
local function slide(how)
 local said
 for _=1,40 do if not S.drawer095 then break end;said=F.slide(S,.05,move,how or save) or said end
 assert(not S.drawer095,"drawer never stopped")
 return said
end
local function use(id,how) return F.use(S,id,eye,how or save) end
look(chest(1.3,0,1.5),chest(.281,0,level(3)))
local id,title,text,parts=F.station(S,eye,f)
assert(id==2083 and title=="DRAWER 3" and text:find("Empty") and parts==true,tostring(title))
look(chest(-1.2,0,1.5),chest(-.24,0,.7))
assert(F.station(S,eye,f)==F.roll095,"back of the case rolls")
look(chest(1.3,1.6,1.5),chest(.281,1.6,.5))
assert(not F.station(S,eye,f),"beside the chest")
look(chest(4,0,1.5),chest(.281,0,level(3)))
assert(not F.station(S,eye,f),"out of reach")
look(chest(1.3,0,1.5),chest(.281,0,level(3)))

S.grip10="held";ok,why=use(2083);assert(not ok and why:find("Hands"));S.grip10=nil
ok,why=use(2083,fail)
assert(not ok and why:find("save") and not d.garage.chest095.open and not S.drawer095,"failed open")
saves=0
assert(use(2083) and saves==1 and d.garage.chest095.open==3)
assert(not F.station(S,eye,f) and not use(2083),"busy while moving")
slide()
assert(near(poses.chest095_3,chest(.44,0,level(3))) and near(poses.chest095_2,chest(0,0,level(2))),"one drawer out")

assert(power("trayLight095")>.5)
-- A real part rests on the tray, by the real solver.
local items=d.bay1000.items
local function part(x,y,z,h,w)
 local p=S.spot095
 local v=quatFromEuler(0,0,p.t*math.pi*.5)*vec3(x,y,0)
 return {model="lid",label="Test lid",serial=95,x=p.x+v.x,y=p.y+v.y,z=z,yaw=.3,w=w or .1,l=w or .1,h=h or .05,sleep=true,vx=0,vy=0,vz=0}
end
local floor=level(3)-.030
items.p1=part(.44,.1,floor+.03);items.p1.sleep=false
S.surfaces10=nil
for _=1,200 do shadetree_loose1000.step(items,B.supports340(S),.02) end
assert(math.abs(items.p1.z-floor)<.012,"part fell through the tray: "..items.p1.z)
F.sync(S)
assert(items.p1.chest095.n==3,"tagged")
local rest={x=items.p1.x,y=items.p1.y,z=items.p1.z,yaw=items.p1.yaw}
local function back(what)
 local o=items.p1
 assert(math.abs(o.x-rest.x)<.002 and math.abs(o.y-rest.y)<.002 and math.abs(o.z-rest.z)<.013 and math.abs(math.sin(o.yaw-rest.yaw))<.001,what)
 assert(o.serial==95 and o.model=="lid" and o.w==.1,what.." identity")
end
local function shut() local o=items.p1;return o.z<-4 and F.stored(S,at(o.x,o.y,o.z)) and o.sleep end

-- Incoming stand project last saw an open drawer. The other engine
-- closed it, and a spare came back in the same place.
local prior=d.bay1000.items
local one=prior.p1
local dup=part(.44,.1,floor)
dup.chest095={n=3,x=one.chest095.x,y=one.chest095.y,z=one.chest095.z,a=one.chest095.a}
d.bay1000.items={a=one,b=dup}
d.garage.chest095.open=nil
F.sync(S)
assert(one.chest095 and dup.chest095 and one.z<-4 and dup.z<-4,"tags survived engine change")
assert(one.chest095.x~=dup.chest095.x or one.chest095.y~=dup.chest095.y,"separate drawer positions")
d.garage.chest095.open=3;d.bay1000.items=prior;F.sync(S);back("swap back")
-- Things that would jam or hang out keep the drawer open.
for word,bad in pairs({tall=part(.44,-.2,floor,.2),edge=part(.64,-.2,floor),belong=part(.44,-.2,floor)}) do
 if word=="belong" then bad.box170=1 end
 items.bad=bad
 ok,why=use(2083)
 assert(not ok and why:find("Test lid") and why:find(word) and not S.drawer095,tostring(why))
end
items.bad=nil

-- Shut, reload, open: the same part in the same place.
assert(use(2083));F.slide(S,.2,move,save)
assert(S.drawer095 and items.p1.z>0 and math.abs(items.p1.x-rest.x)>.02,"part rides the tray")
assert(slide()==nil and not d.garage.chest095.open and shut(),"shut")
assert(not F.stored(S,at(rest.x,rest.y,rest.z)))
local _,_,text=F.station(S,eye,f)
assert(text:find("Test lid"),"contents named")
local function reload()
 d.garage=reload095(d.garage);d.bay1000.items=reload095(d.bay1000.items);items=d.bay1000.items
 session()
end
reload();assert(shut(),"shut after reload")
assert(use(2083));slide();back("reopened")
reload();back("reloaded open")
-- A save made mid slide has the part between two places.
items.p1.x=items.p1.x+.2;reload();back("repaired")
-- Changing to another drawer shuts the first.
assert(use(2084));slide()
assert(d.garage.chest095.open==4 and shut(),"one drawer at a time")
assert(use(F.roll095));slide();assert(not d.garage.chest095.open and not S.chest095,"case shuts the drawer before rolling")

assert(use(2083));slide()
assert(use(2083));why=slide(fail)
assert(why:find("save") and d.garage.chest095.open==3,"failed shut");back("failed shut")
-- Taking a part out ends its place in the drawer.
S.grip10="p1";F.sync(S);assert(items.p1.chest095==nil);S.grip10=nil
F.sync(S);assert(items.p1.chest095)
-- Grabbed while the drawer shuts.
assert(use(2083));S.grip10="p1";slide();S.grip10=nil
assert(not shut() and not d.garage.chest095.open,"grabbed part stays out")
F.sync(S);assert(items.p1.chest095==nil,"grabbed part keeps no tag")
items.p1=nil
-- No room in front.
items.p2=part(.6,0,0,.6,.2)
ok,why=use(2083);assert(not ok and why:find("Clear Test lid") and not d.garage.chest095.open,tostring(why))
items.p2=nil
-- A damaged tag returns the part to the shelves.
items.p3={model="lid",label="Lost",x=160,y=160,z=-4.9,yaw=0,w=.1,l=.1,h=.05,sleep=true,chest095={n=9}}
session();assert(items.p3.chest095==nil and items.p3.z>0,"damaged tag");items.p3=nil
print("PASS drawers: targets, solver, limits, identity, reload, mid slide, failed saves, taking out, blocked, damaged tag")

-- Rolling.
items.p1=part(.44,.1,floor);items.p1.chest095={n=3,x=0,y=.1,z=0,a=.3};session();assert(shut())
eye=at(4.3,-3.2,1.6)
S.under={hand="diff"};ok,why=use(F.roll095);assert(not ok);S.under=nil
shadetree_direct1000=shadetree_direct1000 or {tied192=function(s)return s.under.machine end}
S.under={lift="post",machine=true};ok,why=use(F.roll095);assert(not ok and why:find("under your car"));S.under=nil
local spot=S.spot095
assert(use(F.roll095) and S.chest095 and not T.lift(S))
local x,y,hint=4.3,-3.2
local function walk(tx,ty)
 for _=1,400 do
  local dx,dy=tx-x,ty-y
  local n=math.sqrt(dx*dx+dy*dy)
  if n<.001 then break end
  local s=math.min(1,.05/n);x,y=x+dx*s,y+dy*s
  eye=at(x,y,1.6);hint=F.roll(S,move,eye,.05,save)
 end
 for _=1,20 do if S.chest095 then hint=F.roll(S,move,eye,.05,save) end end
end
walk(2.5,-2.5)
assert(math.abs(S.chest095.x-3.5)<.02 and math.abs(S.chest095.y+2.5)<.02 and near(poses.chest095,at(S.chest095.x,S.chest095.y)),"follows")
walk(-.1,-2.5)
assert(S.chest095.x>=1.27-1e-6 and hint:find("car"),tostring(hint))
ok,why=F.park(S,save);assert(not ok and why:find("way in") and S.chest095,"entry lane")
walk(1.7,-2.5)
assert(F.turn(S,1) and S.chest095.t==3)
saves=0
ok,why=F.park(S,fail);assert(not ok and S.chest095 and d.garage.chest095.x==5.3,"failed park")
assert(F.park(S,save) and saves==1 and not S.chest095 and d.garage.chest095.t==3)
reload();assert(math.abs(S.spot095.x-2.7)<.02 and S.spot095.t==3 and shut(),"position persists")
-- Esc, and letting go by walking off.
local px,py=S.spot095.x,S.spot095.y
eye=at(x,y,1.6);assert(use(F.roll095));walk(2.3,-2.5)
assert(F.cancel(S,move) and near(poses.chest095,at(px,py)) and not F.cancel(S,move),"put back")
x,y=1.7,-2.5;eye=at(x,y,1.6);assert(use(F.roll095));walk(2.3,-2.6)
eye=at(5.6,2,1.6);hint=F.roll(S,move,eye,.05,save)
assert(not S.chest095 and hint:find("released") and math.abs(d.garage.chest095.x-3.3)<.02,"released where it stood")
-- The parts came along.
eye=at(2.3,-2.6,1.6);d.garage.chest095={x=5.3,y=-3.2,t=2};session()
assert(use(2083));slide();back("after rolling")
-- Loose parts meet the case.
local case
for _,b in ipairs(B.supports340(S)) do if b.h==.898 and math.abs(b.x-5.3)<1e-6 then case=true end end
assert(case,"case in loose-part surfaces")
assert(use(2083));slide()
print("PASS rolling: follow, car bay, entry lane, turn, park, failed save, cancel, release, contents")

-- The other building gets its own spot; shut in parts stay shut in.
d.business.cart070={x=-2.6,y=4.6}
loft=true;session()
assert(d.garage.chest095.loft==true and shut(),"loft layout")
assert(use(2083));slide();assert(items.p1.z>0 and use(2083));slide()
loft=false;items.p1=nil;d.garage.chest095=nil

-- Lamp heads, first with only the old point light.
d.garage.tripod=1;session()
local sx,sy=T.pose(S,d.garage,BAY.sites070[1])
local function point(h) look(at(sx,sy-1.4,1.55),at(sx,sy,h)) end
point(1.38);assert(T.station(S,eye,f)==2072,"lamp heads")
point(1.0);assert(T.station(S,eye,f)==T.id,"mast still lifts")
ok,why=T.switch095(S,fail);assert(not ok and d.garage.lamp095==nil and power("tripodLamp")==1.68,"failed save")
assert(T.switch095(S,save) and power("tripodLamp")==0)
refresh();assert(power("tripodLamp")==0,"bay refresh relit the lamp")
assert(T.switch095(S,save) and power("tripodLamp")==1.68 and d.garage.lamp095==nil)
-- With the beam.
createObject=function() return newObj() end
scenetree.MissionGroup={addObject=function()end}
session()
local function beam() return objs[S.objects.tripodBeam] end
local function fall() return (beam().q*vec3(0,1,0)).z end
local level0=fall()
assert(T.tilt095(S,-1) and T.tilt095(S,-1) and fall()<level0-.1,"wheel tilts the beam")
assert(d.garage.lamp095.pitch and T.valid(d.garage.spot070),"tilt has its own record")
local down=fall()
d.garage=reload095(d.garage);session();assert(math.abs(fall()-down)<1e-4,"tilt persists")
local count=writes
for _=1,10 do T.light(S) end
assert(writes==count,"idle writes")
assert(T.switch095(S,save) and beam().fields.brightness=="0" and power("tripodLamp")==0)
assert(T.switch095(S,save) and beam().fields.brightness==T.beam080.power and objs[S.objects.tripodLamp].fields.brightness==T.beam080.fill)
for _=1,40 do ok,why=T.tilt095(S,1) end
assert(not ok and why:find("high") and fall()<.5,"upper stop")
for _=1,40 do ok,why=T.tilt095(S,-1) end
assert(not ok and why:find("low") and fall()>-.8,"lower stop")
d.garage.lamp095={pitch="up",off=1};T.light(S);assert(math.abs(fall()-level0)<1e-4,"bad tilt ignored")
d.garage.lamp095=nil
assert(T.lift(S) and not T.tilt095(S,1) and not T.switch095(S,save),"no switch in hand");T.cancel(S,move)
d.garage.tripod=0;refresh();assert(not T.tilt095(S,1) and not T.switch095(S,save),"packed away")
print("PASS loft layout, lamp heads: targets, switch, tilt, stops, reload, idle, bad record, in hand, packed away")
""")
