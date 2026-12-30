"""Real BeamNG transforms and travel with changed home position."""
from pathlib import Path
exec(Path('tests/stand062.py').read_text().split('\nvm.execute("""')[0])
for name in ('gantry140','loft130'):
 vm.globals()["shadetree_"+name]=vm.execute((folder/(name+".lua")).read_text(encoding="utf8"))
vm.execute("""
local A,T,G=shadetree_assembly,shadetree_stand,shadetree_gantry140
local R=T.roll070
local Q=quatFromEuler(0,0,.49)
local d=A.new()
shadetree_bay1000.prepare(d)
d.service.stage="stand";d.service.index=0
local b=shadetree_business.ensure(d)
local S={data=d,centre=vec3(-2,5,1),rot=Q,rear1000=true,loft130=true,objects={},transfer={stage="stand"}}
local function at(x,y,z) return S.centre+Q*vec3(x,y,z) end
T.pose070(S)
local m=S.transfer.mount
local function aim()
 local p=S.transfer.mount+Q*vec3(.34,.44,-1.058)
 local o=p+Q*vec3(.81,.62,1.22)
 return o,(p-o):normalized()
end
S.live062={}
assert(not R.begin(S,aim()))
S.live062=nil
local eye=aim()
assert(R.begin(S,aim()))
local function walk(off)
 for i=1,12 do R.tick(S,T.pose070,eye-Q*vec3(off,0,0),.1) end
end
walk(.9)
assert(math.abs((m-S.transfer.mount):length()-.9)<.001)
assert(not R.park(S,function()return false end) and S.roll070 and not b.cart070)
assert(R.cancel(S,T.pose070) and (m-S.transfer.mount):length()<.001)
assert(R.begin(S,aim()))
walk(.9)
assert(R.park(S,function()return true end) and not S.roll070)
S.data=reload_save(d)
assert(shadetree_business.valid(S.data))
T.pose070(S)
assert((S.transfer.mount-at(2.84,4.62,1.18)):length()<.001)
assert(shadetree_loft130.blocked(2.84,4.62,S))
assert(not shadetree_loft130.blocked(3.74,4.62,S))
T.check140=function()return true end
assert(G.begin(S,{}))
assert(math.abs(S.hoist140.path[2][2].x-2.84)<.001)
S.hoist140=nil
S.transfer.mount=at(0,2.96,1.57)
S.data.service.stage="hoist"
assert(G.begin(S,{}))
local p=S.hoist140.path
assert((p[#p][2]-vec3(2.84,4.62,1.18)):length()<.001)
S.data.business.cart070={x=3.8,y=0}
assert(R.coords(S)==3.74)
print("PASS roll, cancel, save failure, reload, footprint, pickup, return and bounds")
""")
# 0.80: the whole floor, with real obstacles in place of the crane window.
vm.globals()["shadetree_tripod070"]=vm.execute((folder/"tripod070.lua").read_text(encoding="utf8"))
vm.execute("""
local A,T=shadetree_assembly,shadetree_stand
local R=T.roll070
local Q=quatFromEuler(0,0,.49)
local S,b,eye
local function at(x,y,z) return S.centre+Q*vec3(x,y,z or 0) end
local function fresh(x,y)
 local d=A.new()
 shadetree_bay1000.prepare(d)
 d.bay1000.items={}
 d.service.stage="stand";d.service.index=0
 b=shadetree_business.ensure(d)
 b.cart070={x=x,y=y}
 S={data=d,centre=vec3(-2,5,1),rot=Q,rear1000=true,loft130=true,objects={},transfer={stage="stand"}}
 T.pose070(S)
end
local function hold()
 local x,y=R.coords(S)
 local p=at(x+.34,y+.44,.122)
 eye=p+Q*vec3(.81,.62,1.22)
 return R.begin(S,eye,(p-eye):normalized())
end
-- Walk with the stand in hand, then stand still while it catches up.
local function go(dx,dy)
 local n=math.ceil(math.sqrt(dx*dx+dy*dy)/.15)
 local msg
 for i=1,n+6 do
  if i<=n then eye=eye+Q*vec3(dx/n,dy/n,0) end
  msg=R.tick(S,T.pose070,eye,.05)
 end
 return msg
end
local function near(x,y,tol)
 local px,py=R.coords(S)
 return math.abs(px-x)<(tol or .002) and math.abs(py-y)<(tol or .002)
end
local function yes() return true end

-- Every pose the old crane window accepted is still used as saved.
fresh(3.74,4.62)
for x=-.48,4.12,.05 do for y=.54,4.97,.05 do
 if (x>1.75 or y>3.42) and (x<3.32 or y>3.82) and (x-2.73)^2+(y-3.89)^2>.56^2 then
  b.cart070={x=x,y=y}
  assert(near(x,y,1e-9) and R.reach(S),"old pose moved "..x.." "..y)
 end
end end
for _,p in ipairs({{0,0},{4.46,0},{.89,6.5},{-4.8,1.5},{9,0},{0,-9},{0/0,1}}) do
 b.cart070={x=p[1],y=p[2]}
 assert(R.coords(S)==3.74,"bad pose used")
end

-- Out of the crane window, down the far side of the car, and back from a save.
fresh(3.74,4.62)
assert(hold() and R.live(S))
go(-6.5,0)
local msg=go(0,-6.6)
assert(near(-2.76,-1.98) and msg:find("Out of crane reach"),msg)
assert((S.transfer.mount-at(-2.76,-1.98,1.18)):length()<.003,"engine follows")
local ok,why=R.reach(S)
assert(not ok and why:find("crane"))
local cx,cy=R.crane(S)
assert(cx==-.48 and cy==.54,"bridge stays on its rails")
assert(R.park(S,yes) and not R.live(S))
S.data=reload_save(S.data);b=S.data.business
assert(shadetree_business.valid(S.data) and near(-2.76,-1.98),"far pose reload")
fresh(3.74,4.62)
assert(R.reach(S))
cx,cy=R.crane(S)
assert(cx==3.74 and cy==4.62)

-- Slides along the car bay. Esc still goes back to the start.
fresh(-1,4)
assert(hold())
msg=go(.6,-1.4)
local x,y=R.coords(S)
assert(math.abs(x+.4)<.06 and y>=3.23-1e-6 and y<3.28 and msg:find("car bay"),msg)
assert(R.cancel(S,T.pose070) and near(-1,4))

-- Each obstacle stops the frame at its edge and says what it is.
local function bump(name,x,y,dx,dy,edge,setup)
 fresh(x,y)
 if setup then setup(S.data) end
 assert(hold(),name)
 local said=go(dx,dy)
 local px,py=R.coords(S)
 local left=dx~=0 and (px-edge)*(dx>0 and -1 or 1) or (py-edge)*(dy>0 and -1 or 1)
 assert(left>-1e-4 and left<.05,name.." stopped "..left)
 assert(said:find(name),said)
end
bump("loose parts",-2.6,4.6,0,-1.4,3.76,function(d)
 d.bay1000.items.t={model="lid",x=-2.6,y=3,z=0,yaw=0,w=.3,l=.3,h=.1}
end)
bump("equipment",-2.6,4.6,0,-1.4,3.6695,function() b.spots350={oilJug={-2.6,3,0,0}} end)
bump("creeper",-2.6,4.6,0,-1.4,4.055,function()
 b.car500=b.car500 or {};b.car500.board501={x=-2.6,y=3,a=0}
end)
bump("floor jack",-2.6,4.6,0,-1.4,3.71,function() S.rigAim350={{"jack",at(-2.6,3,.2),.1}} end)
bump("jack stands",-2.6,4.6,0,-1.4,3.71,function() S.rigAim350={{"stand1",at(-2.6,3,.3),.1}} end)
bump("work light",-2.6,4.8,0,-1.4,4.26,function(d)
 d.garage={level=1,light=1,tripod=1,spot070={x=-2.6,y=3,a=0,loft=true}}
end)
bump("Lift post",-2,2,0,-1.6,.84,function() b.economy=false end)
bump("Stored engine",-3.5,-2.6,-1.4,0,-4.455,function(d) d.rack={nil,{}} end)
bump("pendant",2.73,4.97,0,-.9,4.45)
bump("Left bench",-2.6,3,-1.6,0,-3.73)
bump("Wall",3.74,4.62,2.2,0,5.45)
bump("Hanging engine",0,4.8,0,-1.2,3.945,function() S.transfer={stage="hoist",mount=at(0,2.96,1.57)} end)

-- Real shell from the static ray, here a wall at local x -3.
local ray=castRayStatic
local inverse=Q:inversed()
castRayStatic=function(p,f,n)
 local o,v=inverse*(p-S.centre),inverse*f
 return v.x<-1e-6 and math.min(n,(-3-o.x)/v.x) or n
end
fresh(-2,4.6)
assert(hold())
msg=go(-1.2,0)
x=R.coords(S)
assert(x>-2.565 and x<-2.5 and msg:find("Wall"),msg.." "..x)
castRayStatic=ray

-- Clutter dropped into a parked stand neither moves it nor traps it.
local function buried()
 fresh(-2.6,3.5)
 S.data.bay1000.items.t={model="lid",x=-2.6,y=3,z=0,yaw=0,w=.3,l=.3,h=.1}
 assert(near(-2.6,3.5) and hold())
end
buried();go(0,-.5);assert(near(-2.6,3.5),"pushed deeper")
buried();go(0,1);assert(near(-2.6,4.5),"trapped")

-- Letting go by walking off leaves the stand there.
fresh(-2.6,4.6)
assert(hold())
go(.5,0)
msg=R.tick(S,T.pose070,eye+Q*vec3(3,0,0),.05)
assert(msg:find("released") and not S.roll070 and near(-2.1,4.6))
assert((S.transfer.mount-at(-2.1,4.6,1.18)):length()<.003)
assert(hold())
msg=R.tick(S,T.pose070,eye+Q*vec3(3,0,0),.05,function() return false end)
assert(msg:find("save") and near(-2.1,4.6))

-- The empty stand rolls while the engine hangs or sits in the car.
fresh(-2.6,4.6)
S.transfer=nil;S.data.service.stage="vehicle"
assert(hold() and R.live(S))
go(1,0)
assert(near(-1.6,4.6) and R.park(S,yes))
S.transfer={stage="hoist",mount=at(0,2.96,1.57)};S.data.service.stage="hoist"
assert(hold() and R.live(S))
go(-1,0)
assert(near(-2.6,4.6) and (S.transfer.mount-at(0,2.96,1.57)):length()<1e-6,"hanging engine moved")
S.hoist140={};assert(not R.live(S));S.hoist140=nil
R.cancel(S,T.pose070)
S.transfer={stage="stand"};S.data.service.stage="stand";S.data.service.index=2
assert(not hold(),"rolled while tilted")
print("PASS open floor, old poses, reach, rail limits, sliding, named obstacles, wall sweep, escape, release and empty stand")
""")

# 1.8.3: an empty stand is taken anywhere on its frame, and stays whole from the
# driver's seat.
vm.execute("""
local A,T=shadetree_assembly,shadetree_stand
local R=T.roll070
local Q=quatFromEuler(0,0,.49)
local d=A.new();shadetree_bay1000.prepare(d);d.bay1000.items={}
local b=shadetree_business.ensure(d)
local S={data=d,centre=vec3(-2,5,1),rot=Q,rear1000=true,loft130=true,objects={}}
local function at(x,y,z) return S.centre+Q*vec3(x,y,z) end
local function look(x,y,z)
 local e,p=at(3.74+.9,4.62-.75,1.45),at(3.74+x,4.62+y,z)
 return e,(p-e):normalized()
end
local spots={{.34,0,.18},{-.34,.2,.18},{0,-.42,.7},{0,-.42,.17},{0,-.33,.85},{.2,-.42,.35}}
assert(d.service.stage=="vehicle")
for i,p in ipairs(spots) do local e,f=look(unpack(p));assert(R.handle(S,e,f),"frame "..i) end
for _,p in ipairs({{0,.25,.02},{.8,0,.3},{0,.3,.9}}) do local e,f=look(unpack(p));assert(not R.handle(S,e,f)) end
-- A part or control under the crosshair wins.
local e,f=look(.34,0,.18)
assert(not R.handle(S,e,f,function()return "bay" end) and R.handle(S,e,f,function()end))
-- A raised car does not matter. Lying on the creeper or a jack in hand does.
S.under={};assert(R.handle(S,e,f))
S.posture155={roll=true};assert(not R.handle(S,e,f));S.posture155=nil
S.under={hand="jack"};assert(not R.handle(S,e,f));S.under=nil
-- Another engine left on the stand.
local W,K=shadetree_workshop,shadetree_stand1000
shadetree_workshop={onStand120=function(n)return n==7 end};shadetree_stand1000={selected=function()return 7 end}
assert(not R.handle(S,e,f))
shadetree_workshop,shadetree_stand1000=W,K
-- With an engine on it only the casters and the post answer.
d.service.stage,d.service.index="stand",0;S.transfer={stage="stand"};T.pose070(S)
assert(not R.handle(S,e,f))
d.service.stage="vehicle";S.transfer=nil
-- Roll it, park it, and it is drawn there.
local put={}
local function draw()
 T.position(S,nil,function(k)S.objects[k]=k end,function(k,p)put[k]=p end)
end
draw()
assert(R.begin(S,e,f) and R.live(S))
for i=1,20 do R.tick(S,T.pose070,e-Q*vec3(.7,.2,0),.05) end
draw()
assert((put.engineStand-at(3.04,4.42,1.18)):length()<.01,"stand follows")
assert(R.park(S,function()return true end) and not S.roll070)
assert((T.point183(S)-put.engineStand):length()<1e-6)
print("PASS empty stand: frame, priority, raised car, spare engine, roll and park")
""")
s=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf8')
home=s[s.index('local function displayHome()'):s.index('local pending,refresh')]
assert home.index('spawnProp("engineStand")')>home.index('parked=S.objects;M.parkedPose100=S.pose805;S=nil;return')
assert 'move("engineStand",shadetree_stand.point183(S),S.rot)' in home
vm.execute("""
M={};core_camera={getPosition=function()return 1 end,getForward=function()return 2 end}
"""+s[s.index("function M.aimed183()"):s.index("-- 0.70 work light in hand")].replace("(S,","(nil,")+"""
local route,hit,loose
M.focus240=function()return route end
local K,B=shadetree_direct1000,shadetree_bay1000
shadetree_direct1000={pick=function()return hit end};shadetree_bay1000={looseAt240=function()return loose end}
assert(not M.aimed183());route="bay";assert(not M.aimed183())
hit={};assert(M.aimed183());hit=nil;loose="a";assert(M.aimed183());route="chassis";assert(M.aimed183())
shadetree_direct1000,shadetree_bay1000=K,B
""")
print("PASS stand drawn from the driver's seat")
