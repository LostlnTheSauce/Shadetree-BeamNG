"""0.70 work light tripod. Real bay.lua, loose-part solver and bench surfaces; mocked camera, scene and save."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json, os

vm=LuaRuntime()
src=Path('tests/jobs111.py').read_text()
setup=src[src.index('game=Path('):src.index('vm.execute("""\nshadetree_spark.sound')]
setup=setup.replace('dipstick130"""','dipstick130 bay tripod070"""')
exec(setup)
def to_python(t):
    if not hasattr(t,'items'): return t
    if len(t)>0: return [to_python(t[i]) for i in range(1,len(t)+1)]
    return {k:to_python(v) for k,v in t.items()}
vm.globals().reload070=lambda t:vm.table_from(json.loads(json.dumps(to_python(t))),recursive=True)
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local T,B,BAY=shadetree_tripod070,shadetree_bay1000,shadetree_bay
assert(T and BAY.sites070,"modules")
local objs,nextId={},1
scenetree={findObjectById=function(id) return objs[id] end}
local function newObj()
 local o={id=nextId,setPosRot=function(self,x,y,z,i,j,k,w) self.p=vec3(x,y,z);self.q=quat(i,j,k,w) end,setScale=function()end,setField=function()end,
  delete=function(self) objs[self.id]=nil end,setPosition=function(self,p) self.p=p end}
 objs[o.id]=o;nextId=nextId+1
 return o
end
local lines=0
debugDrawer={drawLine=function() lines=lines+1 end}
ColorF=function() return 0 end
local d=assert(shadetree_scenarios.build(5))
d.garage={level=1,light=1,tripod=1}
local S
local poses,turns={},{}
local function spawn(k) S.objects[k]=newObj().id end
local function move(k,p,q) assert(S.objects[k],k);poses[k]=p;turns[k]=q end
local function lamp(k,p) local o=newObj();o.p=p;S.objects[k]=o.id end
local function session()
 S={data=d,id=123,rear1000=true,objects={},pos={},centre=vec3(0,0,0),rot=quatFromEuler(0,0,.6)}
 S.mount=S.rot*vec3(0,1.32,.82);S.bench=S.rot*vec3(2.15,.27,.9)
 poses={}
 BAY.place(S,S.centre,spawn,move,lamp)
end
local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z or 0) end
local function light() return objs[S.objects.tripodLamp].p end
local function near(a,b,tol) return (a-b):length()<(tol or .005) end
local eye,f
core_camera={getPosition=function()return eye end,getForward=function()return f end}
-- Stand 1.4 m behind the spot with the eye at walking height.
local function point(t) eye=t+S.rot*vec3(0,-1.4,1.55-t.z+S.centre.z);f=(t-eye):normalized() end
local saves=0
local function save() saves=saves+1;return true end
local function fail() return false end

-- Preset from the laptop.
session()
local s1=BAY.sites070[1]
assert(near(poses.workTripod,at(s1[1],s1[2])),"preset stand")
assert(near(light(),at(s1[1],s1[2],1.53)),"preset light")
assert(not T.carrying(S))

-- Grab the mast. Full hands refuse; aiming beside it finds nothing.
point(at(s1[1],s1[2],1.0))
assert(T.station(S,eye,f)==T.id,"mast target")
point(at(s1[1]+.6,s1[2]+.6,1.0))
assert(not T.station(S,eye,f),"beside the mast")
point(at(s1[1],s1[2],1.0))
S.grip10="held"
assert(not T.lift(S) and not T.carrying(S),"hands full")
S.grip10=nil
assert(T.lift(S) and T.carrying(S))
assert(not T.station(S,eye,f),"no second pickup while carrying")

-- Turn it, then carry it to clear floor. The lamp and its light follow.
local a0=S.tripod070.a
assert(T.act(S,1) and math.abs((S.tripod070.a-a0)%(2*math.pi)-math.pi/8)<1e-6,"wheel turns")
assert(T.act(S,-1) and math.abs(S.tripod070.a-a0%(2*math.pi))<1e-6,"wheel back")
local spot={2.4,-2.2}
point(at(spot[1],spot[2]))
local title,text=T.draw(S,move)
assert(title=="WORK LIGHT" and text:find("Set down"),tostring(text))
assert(lines>=4,"footprint outline")
local c=S.tripod070
local cx,cy=T.centre(c.x,c.y,c.a)
assert(math.abs(cx-spot[1])<.36 and math.abs(cy-spot[2])<.36,"preview under aim")
assert(near(poses.workTripod,at(c.x,c.y)),"tripod follows")
assert(near(light(),at(c.x,c.y,1.53)),"light follows")

-- Refusals keep the light in hand and the last saved spot.
point(at(0,0))
local ok,why=T.act(S,0,save)
assert(not ok and why:find("car"),tostring(why))
point(at(2.15,.27))
ok,why=T.act(S,0,save)
assert(not ok and why,"bench footprint")
eye,f=at(1,1,1.55),vec3(0,0,1)
ok,why=T.act(S,0,save)
assert(not ok and why:find("floor"),tostring(why))
point(at(spot[1],spot[2]))
ok,why=T.act(S,0,fail)
assert(not ok and why:find("save") and T.carrying(S) and d.garage.spot070==nil,"failed save")
assert(saves==0)

-- Set down and save.
ok=T.act(S,0,save)
assert(ok and not T.carrying(S) and saves==1,"placed")
local g=d.garage.spot070
assert(T.valid(g) and g.loft==nil)
assert(near(at(g.x,g.y),at(c.x,c.y),.001),"saved where previewed")

-- Loose parts treat the mast as an obstacle.
local found
for _,b in ipairs(B.supports340(S)) do
 if b.h==3.8 and math.abs(b.x-g.x)<1e-6 and math.abs(b.y-g.y)<1e-6 then found=true end
end
assert(found,"mast in loose-part surfaces")

-- Reload: a fresh session puts the lamp and light back on the saved spot.
d.garage=reload070(d.garage)
session()
assert(near(poses.workTripod,at(g.x,g.y)) and near(light(),at(g.x,g.y,1.53)),"reload pose")
local q=S.rot*quatFromEuler(0,0,g.a)
assert(near(turns.workTripod*vec3(0,1,0),q*vec3(0,1,0),1e-4),"reload yaw")

-- Esc puts it back where it stood, with the light.
point(at(g.x,g.y,1.0))
assert(T.station(S,eye,f)==T.id and T.lift(S))
point(at(-1.8,4.6))
T.draw(S,move)
assert(not near(poses.workTripod,at(g.x,g.y)),"moved while carried")
assert(T.cancel(S,move) and not T.carrying(S))
assert(near(poses.workTripod,at(g.x,g.y)) and near(light(),at(g.x,g.y,1.53)),"cancel restores")

-- A loose part on the floor is never overlapped.
d.bay1000=d.bay1000 or {items={},next=1,equipped={},turned={}}
d.bay1000.items.test070={model="lid",label="Lid",x=-1.8,y=4.6,z=0,yaw=0,w=.3,l=.3,h=.1,sleep=true}
S.surfaces10=nil
assert(T.lift(S))
point(at(-1.8,4.6))
ok,cx2,cy2=T.aim(S,eye,f,S.tripod070.a)
if ok then
 local px,py=T.centre(cx2,cy2,S.tripod070.a)
 local bw=shadetree_bounds1000.workTripod
 assert(math.abs(px+1.8)>=.15+math.min(bw.w,bw.l)*.5-.01 or math.abs(py-4.6)>=.15+math.min(bw.w,bw.l)*.5-.01,"overlaps loose part")
end
T.cancel(S,move)
d.bay1000.items.test070=nil

-- A saved spot belongs to its layout; bad records fall back to the preset.
S.loft130=true
assert(not T.saved(S,d.garage))
local px=T.pose(S,d.garage,BAY.sites070[1])
assert(px==s1[1],"other layout uses preset")
S.loft130=nil
for _,bad in ipairs({{x=0/0,y=0,a=0},{x=1,y=2,a=0,extra=1},{x=99,y=0,a=0},{x=1,y=2,a=0,loft=false},"spot"}) do
 assert(not T.valid(bad))
 assert(T.pose(S,{tripod=1,spot070=bad},s1)==s1[1],"bad record ignored")
end

-- Packing the light away while carrying drops the carry.
assert(T.lift(S))
d.garage.tripod=0
BAY.place(S,S.centre,spawn,move,lamp)
assert(not T.carrying(S) and not S.objects.workTripod and not S.objects.tripodLamp)
assert(not T.station(S,eye,f) and not T.lift(S))
print("PASS preset, pickup, refusals (hands, car, bench, sky, save), turn, preview with moving light, placement, mast surface, reload, cancel, loose-part clearance, layout and bad records, pack away")

-- 0.80 beam. Mock lights record what the real SpotLight would be told.
assert(not S.objects.tripodBeam,"no beam without light support")
local writes,made=0,0
local function newLight(kind)
 local o=newObj()
 o.kind=kind;o.fields={}
 o.setField=function(self,k,_,v) writes=writes+1;self.fields[k]=v end
 o.setPosRot=function(self,x,y,z,a,b,c,w) writes=writes+1;self.p=vec3(x,y,z);self.q=quat(a,b,c,w) end
 o.registerObject=function(self,name) self.name=name end
 o.getID=function(self) return self.id end
 return o
end
createObject=function(kind) made=made+1;return newLight(kind) end
scenetree.MissionGroup={addObject=function()end}
lamp=function(k,p,_,power) local o=newLight("PointLight");o.p=p;o.fields.brightness=tostring(power);S.objects[k]=o.id end
local function beam() return objs[S.objects.tripodBeam] end
local function lens(x,y,a) return at(x,y,1.33)+S.rot*quatFromEuler(0,0,a)*vec3(0,-T.beam080.out,0) end
-- The beam leaves the lens side of the model and falls slightly.
local function onLamp(what)
 local x,y,a=T.pose(S,d.garage,BAY.sites070[d.garage.tripod])
 local b,face=beam(),S.rot*quatFromEuler(0,0,a)*vec3(0,-1,0)
 local dir=b.q*vec3(0,1,0)
 assert(near(b.p,lens(x,y,a)),what.." beam position")
 assert(dir:dot(face)>.95 and dir.z<-.15 and dir.z>-.3,what.." beam direction")
end

-- Presets light the work, not the wall behind them.
d.garage.spot070=nil
for i,target in ipairs({{0,1.32},{0,1.32},{3.74,4.62}}) do
 d.garage.tripod=i
 session()
 assert(T.light(S) and beam().kind=="SpotLight" and beam().name=="STG353_tripodBeam")
 onLamp("preset "..i)
 local s=BAY.sites070[i]
 local to=(at(target[1],target[2])-at(s[1],s[2])):normalized()
 assert((beam().q*vec3(0,1,0)):dot(to)>.95,"preset "..i.." faces away")
end
d.garage.tripod=1
session()
assert(T.light(S))
local f1=beam().fields
assert(tonumber(f1.range)>0 and tonumber(f1.outerAngle)>tonumber(f1.innerAngle))
assert(objs[S.objects.tripodLamp].fields.brightness==T.beam080.fill,"point light is only fill")
local count,built=writes,made
for i=1,20 do T.light(S) end
assert(writes==count and made==built,"idle light writes")

-- Carry, turn, set down, cancel.
local id=S.objects.tripodBeam
assert(T.lift(S))
point(at(2.4,-2.2));T.draw(S,move);onLamp("carried")
local before=beam().q*vec3(0,1,0)
assert(T.act(S,1));T.draw(S,move);onLamp("turned")
assert((beam().q*vec3(0,1,0)):dot(before)<.95,"wheel turns the beam")
assert(T.act(S,0,save) and T.light(S));onLamp("set down")
assert(T.lift(S))
point(at(-1.8,4.6));T.draw(S,move);onLamp("carried again")
assert(T.cancel(S,move));onLamp("cancelled")
assert(S.objects.tripodBeam==id,"one beam throughout")

-- bay.lua rebuilds the point light on every laptop change.
BAY.place(S,S.centre,spawn,move,lamp)
assert(objs[S.objects.tripodLamp].fields.brightness==T.beam080.fill,"bay refresh bypassed tripod")
assert(T.light(S))
assert(objs[S.objects.tripodLamp].fields.brightness==T.beam080.fill,"fill restored")
d.garage=reload070(d.garage)
session()
assert(T.light(S));onLamp("reloaded")

-- Packing it away takes the beam too, carried or not.
id=S.objects.tripodBeam
d.garage.tripod=0
BAY.place(S,S.centre,spawn,move,lamp)
assert(not S.objects.tripodBeam and not objs[id],"beam left behind")

-- A light that cannot be created leaves the old one at full strength.
d.garage.tripod=1
createObject=function() made=made+1 end
built=made
session()
for i=1,5 do assert(not T.light(S)) end
assert(made==built+1 and objs[S.objects.tripodLamp].fields.brightness=="1.68","fallback light")
createObject=nil

-- Freight shed floor: legs go right up to the stand, at any turn.
d.garage.spot070=nil
S.loft130=true;S.surfaces10=nil
S.bench=S.rot*vec3(4.46,-.28,.9)
d.business=d.business or {}
d.business.cart070={x=-2.6,y=4.6}
assert(T.lift(S))
S.tripod070.a=0
local w=shadetree_bounds1000.workTripod
local edge=.45+w.w*.5
point(at(-2.6+edge+.02,4.6))
local ok,x,y=T.aim(S,eye,f,0)
assert(ok,"beside the stand")
local cx,cy=T.centre(x,y,0)
assert(math.abs(cx-(-2.6+edge+.02))<.01 and math.abs(cy-4.6)<.01,"moved a clear spot")
-- A near miss slides to clear floor.
point(at(-2.6+edge-.10,4.6))
ok,x,y=T.aim(S,eye,f,0)
cx,cy=T.centre(x,y,0)
assert(ok and cx>=-2.6+edge-.001 and cx<-2.6+edge+.27,"near miss")
-- The middle of an obstacle is refused by name.
local function refused(name,px,py)
 point(at(px,py))
 local good,_,_,said=T.aim(S,eye,f,0)
 assert(not good and said:find(name),tostring(said))
end
refused("engine stand",-2.6,4.6)
S.mount=S.rot*vec3(0,3.6,1.57)
refused("engine",0,3.7)
S.mount=S.rot*vec3(0,1.32,.82)
d.business.car500=d.business.car500 or {}
d.business.car500.board501={x=2.4,y=-2.2,a=0}
refused("creeper",2.4,-2.2)
d.business.car500.board501=nil
S.rigAim350={}
for i=-2,2 do for j=-2,2 do S.rigAim350[#S.rigAim350+1]={"jack",at(2.4+i*.2,-2.2+j*.2,.1),.1} end end
refused("floor jack",2.4,-2.2)
S.rigAim350=nil
print("PASS beam on the lamp heads, presets, carry, turn, cancel, reload, pack away, fallback, close placement and named obstacles")
""")
