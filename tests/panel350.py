"""Inspection-off detached panel test. Real workshop code, Beam math, fake actor."""
from pathlib import Path
src=Path("tests/coach120.py").read_text(encoding="utf8")
exec(src[:src.index('vm.execute("""\nlocal C,T,A')])
vm.execute("package.preload.ffi=function() return false end; package.path='mod/lua/common/?.lua;'..package.path")
vm.execute(Path('C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/lua/common/mathlib.lua').read_text(encoding='utf8'))
vm.execute("quatFromDirNative=quatFromDir;function quatFromDir(d,u)return d and quatFromDirNative(d,u) or quatFromEuler(0,0,0) end")
base=src.split('vm.execute("""\n')[1].split('local function weigh()')[0]
for module in ("loose1000", "bounds1000"):
    vm.globals()["shadetree_"+module]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{module}.lua').read_text())
vm.execute(base+"""
local P=require("shadetreePanel350")
local function copy(t)
 if type(t)~='table' then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
deepcopy=copy
function serialize(t)
 if type(t)=='number' then return tostring(t) end
 local r={}
 for i,v in ipairs(t) do r[i]=serialize(v) end
 return "{"..table.concat(r,",").."}"
end
local warnings={}
log=function(_,_,s) table.insert(warnings,s) end
local actors={}
local id=4900
local q=quatFromEuler(0,0,.77)
local door=quatFromEuler(0,0,-.86)
S.rot=q
S.centre=vec3(12,-3,1.35)
local pivot=vec3(.94,.52,.58)
local nodes,displacements={},{}
local function node(i,tag,x,y,z,d)
 local n=vec3(x,y,z)
 nodes[i]={name=tag,cid=i,pos=vec3(-x,-y,z)}
 displacements[i]=q*(pivot+door*(n-pivot+vec3(d or 0,0,0)))
end
node(0,"d4r",.94,.52,.58)
node(1,"d5r",.955,-.08,.60)
node(2,"d6r",.95,-.74,.62,-.075)
node(3,"d7r",.90,.51,.90)
node(4,"d1r",.90,.51,.28)
node(5,"d9r",.89,-.72,.90)
node(6,"glass",.805,-.60,1.29)
local vd=data.vdata
vd.nodes=nodes
S.nodeData120=nil
local slot=tree.children.barstow_door_R
slot.children={}
vd.flexbodies={}
for _,s in ipairs({"door_R","doorpanel_R","mirror_R","doorglass_R"}) do
 local n="barstow_"..s
 if s~="door_R" then
  slot.children[n]=tree.children[n] or {id=n,chosenPartName=n}
  tree.children[n]=nil
 end
 table.insert(vd.flexbodies,{mesh=n,partOrigin=n,_group_nodes={0,1,2,3,4,5,6}})
end
function car:getNodePosition(i) return displacements[i] end
function car:getPosition() return S.centre end
function car:getID() return S.id end
function car:delete() error("host deletion") end
function car:respawn() error("host rebuild") end
scenetree.findObjectById=function(id) return id==S.id and car or actors[id] end
be={getPlayerVehicleID=function() return -1 end}
local original=core_vehicle_manager.getVehicleData
core_vehicle_manager.getVehicleData=function(i) return i==S.id and data or actors[i] and actors[i].bundle end
local spawns=0
local painted={}
function ColorI(...)return {...}end
local function spawn(name,def)
 assert(name=="barstow" and not def.autoEnterVehicle and not def.safeSpawn)
 id=id+1
 spawns=spawns+1
 local v={uid=id,pos=def.pos,rot=def.rot}
 actors[id]=v
 local cfg=def.config
 local J={nodes={},maxIDs={nodes=4},refNodes={[0]={ref=0,back=1,left=2,up=3}}}
 v.bundle={config=cfg,vdata=J}
 C.onJbeamLoadingPhase2(nil,id,J,nil,cfg)
 assert(J.stgPanel350 and J.maxIDs.nodes==11 and #J.flexbodies==#vd.flexbodies-1)
 for i=4,10 do assert(J.nodes[i].fixed and not J.nodes[i].collision) end
 function v:getID()return self.uid end
 function v:getDirectionVector() return self.rot*vec3(0,1,0) end
 function v:getDirectionVectorUp() return self.rot*vec3(0,0,1) end
 function v:getPosition()return self.pos end
 function v:setClusterPosRelRot(cid,x,y,z,qx,qy,qz,qw)
  assert(cid==-1);self.pos=vec3(x,y,z);self.rot=self.rot*quat(qx,qy,qz,qw)
 end
 function v:delete() actors[self.uid]=nil end
 function v:setMeshColor(m,c)painted[m]=c[1]end
 function v:queueLuaCommand(cmd)
  local points={[0]=vec3(0,0,0),[1]=vec3(0,-.25,0),[2]=vec3(-.25,0,0),[3]=vec3(0,0,.25)}
  self.deformed=points
  local env={v={data=J},obj={
   getNodePosition=function(_,i)return self.rot*points[i] end,
   setNodePosition=function(_,i,p)points[i]=self.rot:inversed()*p end,
   commitLoad=function()self.updated=true end,
   queueGameEngineLua=function(_,cb)assert(loadstring(cb))() end}}
  setfenv(assert(loadstring(cmd)),setmetatable(env,{__index=_G}))()
 end
 return v
end
core_vehicles={spawnNewVehicle=spawn}
d.vehicle600.coats160={door_R1=5}
tick()
assert(not S.inspect105 and S.coachTargets.pin120_door_R1)
local old=S.coachTargets.door_R
fastener("door_R",1,-1)
tick();tick()
assert(#warnings==0,warnings[1])
assert(S.sag350.door_R and mask.door_R==0)
local droop=S.coachTargets.door_R.z-old.z
print("hinge drop",droop)
assert(droop<-.01,"unsupported door must sag down")
local actor=actors[id]
assert(actor.updated and painted.barstow_door_R==240)
local dent=actor.deformed[6]
assert(math.abs(dent.x-.875)<.0001,dent.x)
fastener("door_R",2,-1)
doIt("door_R")
tick()
assert(S.coach.held=="door_R1" and a.pack350.door_R1.mirror_R==1)
assert(not C.fault(d) and a.panels.mirror_R==0 and a.panels.doorpanel_R==0 and a.panels.door_R==0)
assert(spawns==1,"release reused native carrier")
local down=vec3(0,0,-1)
function castRayStatic(e,f,l) return f.z== -1 and 1.5 or 3 end
assert(C.act(S,S.centre+vec3(4,4,1.5),down,1))
assert(C.act(S,S.centre+vec3(4,4,1.5),down,0))
tick()
assert(a.loose120.door_R1 and a.loose120.door_R1[4]==1)
local saved=copy(a)
local bad=a.shapes350.door_R1
bad.nodes[1][1]=0/0
assert(not C.valid(d))
a=copy(saved);d.vehicle600=a
a.shapes350.door_R1.flex[1].ids[1]=2000
assert(not C.valid(d))
a=copy(saved);d.vehicle600=a
a.pack350.door_R1.hood=1
assert(not C.valid(d))
a=copy(saved);d.vehicle600=a
assert(C.valid(d))
C.stop(S,car);assert(not next(actors))
S.coach={};S.cages350=nil
tick();tick()
assert(spawns==2 and actors[id].updated and mask.door_R==0)
assert(math.abs(actors[id].deformed[6].x-.875)<.0001)
local edge=S.coachTargets.loose120_door_R1+actors[id].rot*vec3(0,.51,0)
local direction=actors[id].rot*vec3(1,0,0)
assert(C.act(S,edge-direction,direction,0) and S.coach.held=="door_R1","door edge pickup")
doIt("door_R")
assert(a.panels.door_R==1 and a.panels.mirror_R==1 and a.panels.doorpanel_R==1 and not next(a.pack350))
fastener("door_R",1,1);fastener("door_R",2,1)
tick()
assert(mask.door_R==1 and not C.fault(d) and not next(actors))
assert(C.valid(d))
print("PASS opened and deformed native door, hinge release, grouped trim, ground, reload, refit, cleanup")
-- An absent slot on disk has no usable hinge nodes until native sync.
-- Propping the panel open must expose the same wrench targets.
local function emptyRefit(k,saved,count)
 local slot=tree.children["barstow_"..k]
 local original=slot.chosenPartName
 C.stop(S,car);assert(not next(actors))
 slot.chosenPartName=""
 a=copy(saved);d.vehicle600=a
 S.coach={};S.cages350=nil;S.nodeData120=nil
 tick();tick()
 doIt("loose120_"..k.."1")
 doIt(k)
 tick();tick()
 assert(C.fault(d) and actors[id] and actors[id].updated)
 local at=q:inversed()*(S.coachTargets[k]-S.centre)
 assert(k=="door_R" and at.x>1.20 or at.z>1.12,"mount occluded "..k.." "..tostring(at))
 for n=1,count do fastener(k,n,1) end
 tick()
 assert(not C.fault(d) and actors[id] and actors[id].updated)
 slot.chosenPartName=original
 S.nodeData120=nil;S.coachChanged=true
 tick();tick()
 assert(not next(actors) and mask[k]==1 and C.valid(d))
 print("PASS "..k.." saved absent slot, supported refit and native sync")
end
emptyRefit("door_R",saved,2)
core_vehicles.spawnNewVehicle=function()return nil end
fastener("door_R",1,-1)
fastener("door_R",2,-1)
doIt("door_R");tick()
assert(#warnings>0 and S.objects.loose120_door_R1 and not next(actors))
S.coach.drop350=true
assert(C.act(S,S.centre+vec3(4,4,1.5),vec3(0,1,0),0))
assert(not S.coach.held and a.loose120.door_R1)
tick()
assert(not S.coachTargets.loose120_door_R1)
for i=1,80 do C.onUpdate(.02,.02) end
tick()
assert(S.coachTargets.loose120_door_R1)
print("PASS failed carrier falls back to interactive carry model")
core_vehicles.spawnNewVehicle=spawn
doIt("loose120_door_R1");doIt("door_R")
fastener("door_R",1,1);fastener("door_R",2,1)
tick()
local function lid(k,p,op,pts,count)
 nodes={};displacements={};pivot=p;door=quatFromEuler(op,0,0)
 for i,pt in ipairs(pts) do node(i-1,unpack(pt)) end
 local name="barstow_"..k
 vd.nodes=nodes
 vd.flexbodies={{mesh=name,partOrigin=name,_group_nodes={0,1,2,3,4,5,6}}}
 S.nodeData120=nil
 tick()
 local before=S.coachTargets[k].z
 for i=1,count/2 do fastener(k,i,-1) end
 tick();tick()
 assert(S.sag350[k] and S.coachTargets[k].z<before-.005,"wrong lean "..k)
 for i=count/2+1,count do fastener(k,i,-1) end
 doIt(k);tick();tick()
 assert(S.coach.held==k.."1" and actors[id].updated)
 assert(C.act(S,S.centre+vec3(4,4,1.5),down,0))
 tick()
 local saved=copy(a)
 local shape=a.shapes350[k.."1"]
 assert(math.abs(shape.nodes[7][4]+pts[7][2]-.075)<.0001,k)
 C.stop(S,car);assert(not next(actors))
 S.coach={};S.cages350=nil
 a=copy(saved);d.vehicle600=a
 tick();tick()
 assert(math.abs(actors[id].deformed[10].x-pts[7][2]+.075)<.0001,k)
 doIt("loose120_"..k.."1");doIt(k)
 for i=1,count do fastener(k,i,1) end
 tick()
 assert(not next(actors) and mask[k]==1 and not C.fault(d))
 print("PASS "..k.." hinge release, bent edge, reload and native refit")
 emptyRefit(k,saved,count)
end
lid("hood",vec3(0,.78,.915),-.96,{
 {"h4",0,1.45,.94},{"h1ll",-.65,.78,.915},{"h1rr",.65,.78,.915},{"h3ll",-.65,1.09,.915},
 {"h3rr",.65,1.09,.915},{"h6ll",-.625,2.09,.81},{"h6rr",.625,2.09,.81,-.075}},4)
lid("trunk",vec3(0,-2.13,.99),1.05,{
 {"t3",0,-2.415,.875},{"t1ll",-.66,-2.13,.99},{"t1rr",.66,-2.13,.99},{"t2ll",-.655,-2.28,.93},
 {"t2rr",.655,-2.28,.93},{"t4ll",-.63,-2.53,.60},{"t4rr",.63,-2.53,.60,-.075}},2)
-- Never use a stale carrier handle to move, paint or delete another car.
local shape=assert(a.shapes350.trunk1)
local it={sku="trunk1"}
local function show(at) return P.show(S,it,shape,at or S.centre,q) end
local function create()
 assert(not next(actors));show();assert(show())
 local x=assert(actors[id])
 assert(x.playerUsable==false and x.updated)
 return x
end
local away=S.centre+vec3(5,3,2)
local releases={}
gameplay_walk={
 addVehicleToBlacklist=function() error("leaked blacklist entry") end,
 removeVehicleFromBlacklist=function(n) releases[n]=true end}
local x=create()
x.bundle={config={mainPartName="barstow"},vdata={}}
assert(not show(away));P.clear(S)
assert(actors[id]==x and not releases[id] and (x.pos-S.centre):length()<.0001)
actors[id]=nil
x=create()
x.bundle.vdata.stgPanel350=x.bundle.vdata.stgPanel350+1
assert(not show(away));P.clear(S)
assert(actors[id]==x and not releases[id])
actors[id]=nil
x=create()
local reused={bundle=x.bundle}
actors[id]=reused
assert(not show(away));P.clear(S)
assert(actors[id]==reused and not releases[id])
actors[id]=nil
x=create()
local old=x.bundle
x.bundle=nil
assert(not show(away));P.clear(S)
assert(actors[id]==x and not releases[id] and (x.pos-S.centre):length()<.0001)
x.bundle=old
P.sweep(S)
assert(not actors[id] and releases[id])
x=create()
x.bundle.vdata=nil
P.clear(S)
assert(not actors[id] and releases[id],"private config fallback")
local task
core_jobsystem={create=function(fn)
 local j={running=true,sleep=coroutine.yield}
 task=coroutine.create(function()fn(j)end)
 return j
end}
for i=1,2 do
 x=create()
 local occupant=i==1 and id or -1
 be.getPlayerVehicleID=function() return occupant end
 x.isPlayerControlled=function() return i==2 end
 assert(not show(away));P.clear(S)
 assert(actors[id]==x and not releases[id] and (x.pos-S.centre):length()<.0001)
 assert(coroutine.resume(task))
 assert(coroutine.resume(task) and actors[id]==x)
 occupant=-1;x.isPlayerControlled=nil
 assert(coroutine.resume(task) and coroutine.status(task)=="dead")
 assert(not actors[id] and releases[id],"retire only after control changes")
end
x=create()
local orphan=id
local other={getID=function()return orphan+1 end,delete=function()error("foreign deletion")end,
 bundle={config={mainPartName="barstow"},vdata={}}}
actors[orphan+1]=other
getAllVehicles=function()return {x,other,car} end
local fresh=dofile("mod/lua/common/shadetreePanel350.lua")
fresh.sweep({id=S.id})
assert(not actors[orphan] and actors[orphan+1]==other and releases[orphan])
P.clear(S)
print("PASS player-control deferral, missing data, private config, reconfiguration, ID reuse and soft reload isolation")
""")
