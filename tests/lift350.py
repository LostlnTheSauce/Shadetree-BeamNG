"""Exercise the walk-up rolling jack, stand placement, hydraulic handoff and load guards."""
from pathlib import Path
exec(Path("tests/delivery170.py").read_text().split("local A,B,P,D,C=")[0].rsplit("vm.execute", 1)[0])
for name in ("service","chassis","undercar","running600","direct1000","loft130"):
    vm.globals()["shadetree_"+name]=vm.execute(Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf8"))
vm.compile(Path("tests/lift350.inc").read_text(encoding="utf8"))
vm.execute("""
local U,L,R,B=shadetree_undercar,shadetree_chassis,shadetree_running600,shadetree_bay1000
local J=L.jack350
local v3=vec3
function vec3(x,y,z)
 if type(x)=="table" then return v3(x.x,x.y,x.z) end
 return v3(x,y,z)
end
local qt={}
qt.__index=qt
function qt.__mul(a,b)
 if getmetatable(b)==qt then return quatFromEuler(0,0,a.z+b.z) end
 local s,c=-math.sin(a.z),math.cos(a.z)
 return vec3(c*b.x-s*b.y,s*b.x+c*b.y,b.z)
end
function qt:inversed() return quatFromEuler(0,0,-self.z) end
function quatFromEuler(x,y,z) return setmetatable({z=z or 0,x=x or 0,y=y or 0,w=1},qt) end
function quatFromDir()return Q end
core_environment={getGravity=function()return -9.81 end}
local hint
shadetree_workshop={hint=function(_,text)hint=text end}
debugDrawer={drawSphere=function()end}
function ColorF()return {}end
local checks=0
for _,yaw in ipairs({0,1.43,-2.55}) do
 Q=quatFromEuler(0,0,yaw)
 local d=shadetree_assembly.new()
 d.business={cash=2000,economy=true,journal={},time600={minute=1000,pace=1}}
 d.service={stage="vehicle"}
 local c=U.ensure(d)
 B.bag120(d)
 local gear=R.ensure(d)
 local centre=vec3(-209.85,-28.45,120.92)
 local S={loft130=true,rear1000=true,data=d,centre=centre,bench=centre+vec3(-1,3,.9),mount=centre+Q*vec3(0,1,.9),rot=Q,pos={},underTargets={},id=17,objects={}}
 local function at(x,y,z) return centre+Q*vec3(x,y,z or 0) end
 local v={pos=centre,moving=false}
 function v:getVelocity()return vec3(self.moving and 1 or 0,0,0) end
 function v:getPosition() return self.pos end
 function v:getDirectionVector() return Q*vec3(0,1,0) end
 function v:getDirectionVectorUp()return vec3(0,0,1) end
 function v:getWheelCount() return 0 end
 function v:setClusterPosRelRot(id,x,y,z) self.pos=vec3(x,y,z) end
 function v:queueLuaCommand(cmd)self.cmd=cmd end
 scenetree={findObjectById=function()return v end}
 local objects,poses={},{}
 local function spawn(k,m)assert(not S.objects[k]);S.objects[k]=m;objects[k]=true end
 local function move(k,p,rot,scale) assert(objects[k]);poses[k]={p,rot,scale} end
 local function draw()
  U.position(S,spawn,move,S.rot)
  if S.under then U.draw(S,.25) end
  assert(U.valid(d))
 end
 local function aim(p,offset) eye=p+Q*offset;f=(p-eye):normalized() end
 local function tick()
  for i=1,60 do L.tick(S,.04) end
  assert(not S.lifting);draw()
 end
 local function hit(k,delta,why)
  draw()
  local side=k:match("^stand[24]$") and 1 or -1
  if k~="place350" then aim(assert(S.underTargets[k],k),vec3(.34*side,-.27,.78)) end
  local target=U.target(S,eye,f)
  assert(target==k,"wanted "..k..", got "..tostring(target))
  local ok,msg=U.act(S,eye,f,delta or 0)
  assert((why and not ok and msg:find(why,1,true)) or (not why and ok==true),k.." "..tostring(msg))
  checks=checks+1;draw()
 end
 draw()
 assert((S.rigAim350[1][2]-at(-2.28,-1.708,1.033)):length()<.002,"jack handle points away from the wall")
 aim(S.rigAim350[1][2],vec3(-.74,.2,.63))
 assert(U.station290(S,eye,f)==27 and U.toggle(S))
 local u=S.under
 local j=assert(u.rig350)
 assert(u.hand=="jack" and not S.liftBase)
 -- Since 0.43 the jack and stands go anywhere on the floor and carry the car through the
 -- vehicle's own physics (docs/FloorEquipment430.md). This frame stands in for that side:
 -- the tallest pads under a rail hold the car, and only they report weight.
 local rail=.21
 local nodes={{cid=1,name="fx1l"},{cid=2,name="fx1r"},{cid=3,name="b1ll"},{cid=4,name="b2ll"},{cid=5,name="b1rr"},{cid=6,name="b2rr"}}
 local places={{-.5,1.67},{.5,1.67},{-.82,-.7},{-.82,.7},{.82,-.7},{.82,.7}}
 function v:getNodePosition(n) return Q*vec3(places[n][1],places[n][2],rail) end
 core_vehicle_manager={getVehicleData=function(id) assert(id==17);return {vdata={nodes=nodes}} end}
 local cfg,brakes
 function serialize(t) cfg=t;return "{}" end
 function v:queueLuaCommand(cmd)
  if cmd:find("parkingbrake',1,1",1,true) then brakes=true end
  if cmd:find("stgSupport430.clear",1,true) then cfg=nil end
 end
 local function physics()
  local top=0
  for n=1,5 do if cfg and cfg[n][4]>0 then top=math.max(top,cfg[n][4]-rail) end end
  local report={}
  for n=1,5 do
   local h=cfg and cfg[n][4] or 0
   report[n]={h,h>0 and top>0 and h-rail>top-.001 and 4000 or 0}
  end
  v.pos=centre+vec3(0,0,top)
  if cfg then J.receive(S,17,S.under.rig350.id,report) end
  draw()
  return top
 end
 local function stroke(k,n,why) hit(k,n,why);physics() end
 local function put(p,offset,why) aim(p,offset);hit("place350",0,why);physics() end
 local front=at(0,1.67)
 -- Refusals leave the jack in hand.
 put(at(-3.22,-1.34),vec3(1.1,0,1.2),"clear floor")
 local ray=castRayStatic
 castRayStatic=function() return .5 end;put(front,vec3(0,1.6,1.2),"clear floor");castRayStatic=ray
 hit("place350",1,"Let go to pump")
 assert(u.hand=="jack" and not d.business.jack350)
 put(front,vec3(0,1.6,1.2))
 assert(not u.hand and not u.lift and not cfg)
 -- The saddle climbs to the crossmember before the car moves, one notch a stroke.
 for n=1,2 do stroke("jack",1);assert(v.pos.z==centre.z and not u.lift,"car rose before contact") end
 stroke("jack",1)
 assert(math.abs(v.pos.z-centre.z-.025)<1e-6 and u.lift=="jack" and not u.stands,"contact")
 assert(brakes and j.ownSent==17 and j.active.jack==true)
 hit("jack",0,"Lower the jack first")
 hit("stand1")
 put(at(-.82,.5),vec3(-1.35,0,1.2),"Raise the car or shorten the stand")
 assert(u.hand=="stand1");put(at(-3.22,-1.34),vec3(-.45,0,1.05))
 S.posture155={roll=true};hit("jack",1,"Roll clear");S.posture155=nil
 S.settling=1;hit("jack",1,"settle");S.settling=nil
 for n=1,7 do stroke("jack",1) end
 assert(math.abs(j.heights.jack-.55)<1e-6)
 -- Ten .045 m steps can land a rounding error short of the stop.
 if j.heights.jack<.55 then stroke("jack",1) end
 hit("jack",1,"full height")
 assert(math.abs(j.heights.jack-.55)<1e-6 and math.abs(S.raise-.335)<1e-6)
 -- Never drop a car on a missing or loose wheel with nothing else under it.
 local was=c.wheels[1]
 local function wheel(n,mask,lugs) c.wheels[1],c.mask[1],c.lugs[1]=n,mask,lugs end
 wheel(0,0,0);hit("jack",-1,"wheel missing")
 wheel(was,3,2);hit("jack",-1,"held on")
 wheel(was,31,5)
 local spots={{-.82,.5},{.82,.5},{-.82,-.5},{.82,-.5}}
 for i,p in ipairs(spots) do
  local side=p[1]<0 and -1 or 1
  hit("stand"..i)
  assert(u.hand=="stand"..i)
  if i==2 then put(at(-.82,.5),vec3(-1.35,0,1.2),"clear floor") end
  -- One post adjusted in the hand, the rest on the floor.
  if i==3 then for n=1,5 do hit("place350",1) end end
  put(at(p[1],p[2]),vec3(1.35*side,0,1.2))
  assert(not u.hand and j.active["stand"..i]==true)
  if i~=3 then for n=1,5 do stroke("stand"..i,1) end end
  assert(math.abs(j.heights["stand"..i]-.38)<1e-6 and not u.stands)
 end
 for n=1,4 do stroke("jack",-1) end
 assert(u.stands and u.lift=="jack" and math.abs(v.pos.z-centre.z-.17)<1e-6 and math.abs(S.raise-.165)<1e-6)
 for i=1,4 do assert(j.load["stand"..i]==4000) end
 hit("stand2",0,"take the weight");hit("stand2",-1,"Raise the car to unload")
 hit("jack",0,"retract the jack")
 -- With stands holding, the wheel may stay off while the jack comes away.
 wheel(0,0,0)
 for n=1,6 do stroke("jack",-1) end
 wheel(was,31,5)
 assert(math.abs(j.heights.jack-.10)<1e-6)
 if j.heights.jack>.10 then stroke("jack",-1) end
 hit("jack",-1,"Fully lowered")
 hit("jack");put(at(-2.28,-2.75),vec3(0,1.83,1.29))
 assert(u.stands and not j.active.jack and math.abs(v.pos.z-centre.z-.17)<1e-6)
 assert(not U.toggle(S),"left chassis work with the car on stands")
 -- The stands, their heights and the parked jack survive a reload.
 local oldSave=reload_save(d)
 assert(U.valid(oldSave) and math.abs(oldSave.business.heights430.stand3-.38)<1e-6 and oldSave.business.support430.stand4==true)
 do
  local resumed={data=reload_save(oldSave),objects={},id=17,rot=Q,centre=centre}
  local mask=L.mask
  L.mask=function() end
  local held=cfg
  J.tick(resumed,.02)
  L.mask=mask
  assert(resumed.under.rig350.ownSent==17 and cfg~=held)
  for n=1,5 do for m=1,4 do assert(math.abs(cfg[n][m]-held[n][m])<1e-6,"support moved across a reload") end end
  J.receive(resumed,17,resumed.under.rig350.id,{{0,0},{.38,4000}})
  assert(resumed.under.stands and resumed.under.lift=="jack")
  -- A report for the old session cannot hold the new one up.
  resumed.under.stands=nil
  J.receive(resumed,17,j.id,{{0,0},{.38,4000}});assert(not resumed.under.stands)
 end
 for _,bad in ipairs({{"jack350","jack",{100,0,0}},{"heights430","stand1",.60},{"support430","stand1",1.5}}) do
  local t=reload_save(oldSave)
  t.business[bad[1]][bad[2]]=bad[3];assert(not U.valid(t),bad[1])
 end
 for i=1,200 do J.tick(S,.03) end
 assert(j.ownSent==17 and math.abs(physics()-.17)<1e-6)
 -- Take the weight back, collect the stands, come down and leave.
 hit("jack");put(front,vec3(0,1.6,1.2))
 for n=1,7 do stroke("jack",1) end
 assert(not u.stands and u.lift=="jack")
 for i,p in ipairs({{-3.22,-1.34},{-2.89,-1.34},{-3.22,-1.70},{-2.89,-1.70}}) do
  hit("stand"..i)
  put(at(p[1],p[2]),vec3(-.45,0,1.05))
  assert(not j.active["stand"..i])
 end
 for n=1,7 do stroke("jack",-1) end
 assert(v.pos.z==centre.z and not u.lift and not u.stands and S.raise==0)
 hit("jack");put(at(-2.28,-2.75),vec3(0,1.83,1.29))
 assert(u.descending=="jack" and not j.sent and U.toggle(S))
 d=reload_save(d);S.data=d;c=d.business.car500;c.postLift=true
 draw()
 aim(at(1.52,-.156,1.20),vec3(.5,.12,.2))
 assert(U.station290(S,eye,f)==27)
 assert(U.toggle(S));tick()
 assert(S.raise==1.60 and S.under.lift=="post")
 hit("jack",0,"Lower the two-post lift first")
 hit("post");for i=1,4 do L.tick(S,.05) end
 for i=1,70 do L.tick(S,.05) end
 assert(not S.liftBase and S.raise==0)
end
print("PASS "..checks.." walk-up actions, 3 garage headings, 4 free stands, handoff, refused placement, load guards, save recovery, two-post reuse")
""")

