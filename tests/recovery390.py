"""Node-following native trailer winch, dynamic restraints and hauler cargo."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path('tests/running600.py').read_text().split('"""')[3])
vm.globals().T=vm.execute(Path('mod/lua/common/shadetreeRecovery390.lua').read_text())
vm.execute("""
local V=vec3
local kind=getmetatable(V(1,0,0))
function kind:cross(b) return V(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function deepcopy(v)
 if type(v)~="table" then return v end
 local out={}
 for k,i in pairs(v) do out[k]=deepcopy(i) end
 return out
end
local carMeta={}
carMeta.__index=carMeta
function carMeta:getPosition() return self.p end
function carMeta:getWheelCount() return 0 end
function carMeta:getJBeamFilename() return self.kind end
function carMeta:getVelocity() return self.v end
function carMeta:getDirectionVector()return V(0,1,0)end
function carMeta:getDirectionVectorUp()return V(0,0,1)end
function carMeta:queueLuaCommand(s) self.msg=s end
function carMeta:getNodePosition(k)return self.nodes[k] end
function carMeta:getRefNodeId()return 0 end
function carMeta:getID()return self.id end
function carMeta:isPlayerControlled()return self.driving end
function carMeta:applyClusterVelocityScaleAdd(_,factor,x,y,z) self.v=self.v*factor+V(x,y,z) end
local function car(id,k,x,y,z)
 return setmetatable({kind=k,id=id,p=V(x,y,z),v=V(0,0,0)},carMeta)
end
local project=car(1,"barstow",0,-10,.34)
local truck=car(2,"pickup",0,4,0)
local deck=car(3,"tiltdeck",0,0,0)
local origin=V(0,0,0)
local c={projectId=1,home=origin}
local hit=true
local d={business={yard700={haul400={}}},bay1000={items={}}}
local S={data=d,centre=origin}
deck.nodes={origin,origin,V(0,-6.7,0),V(0,-6.7,0)}
truck.nodes={V(0,1,1),V(0,1,1),V(0,-1,1),V(0,-1,1)}
local function data(names)
 local ns={}
 for i,k in ipairs(names)do ns[i]={name=k,cid=i}end
 return {vdata={nodes=ns}}
end
local maps={[2]=data({"bd1ll","bd1rr","bd5ll","bd5rr"}),[3]=data({"b1l","b1r","b9l","b9r","f1l","f1r"})}
core_vehicle_manager={getVehicleData=function(id)return maps[id]end}
scenetree={findObjectById=function(id)if id==1 then return project end end}
gameplay_walk={isWalking=function()return true end}
local function step()
 T.update(c,d,.02,truck,deck,hit)
 return T.targets()
end
local save=true
local function act(p,delta)
 look(p)
 local name=T.hint(S,d)
 local msg
 assert(T.input(S,d,delta or 0,function()return save end,function(m)msg=m end),name)
 return msg
end
local a,j=step()
assert(not T.busy())
hit=false;step()
assert(act(a.deck.drum):find("Couple") and not j.line)
hit=true;project.p.x=1;step()
assert(act(a.deck.drum):find("Line up") and not j.line)
project.p.x=0;step()
assert(act(a.deck.drum):find("attached") and j.line)
assert(act(a.deck.drum,1):find("Tilt") and not j.pull)
assert(act(a.deck.valve,1) and deck.msg:find("ramp=1"))
for n=1,260 do step() end
assert(deck.msg:find("ramp=0"))
deck.nodes[3].z=-1.06;deck.nodes[4].z=-1.06
project.p.z=-.5
a=step()
assert(act(a.deck.drum,1):find("Winching"))
act(a.deck.drum,1)
assert(j.pull==1,"wheel burst must not stop a moving drum")
for i=1,110 do project.v=origin;step() end
assert(j.stall and not j.pull and j.line and project.msg:find("parkingbrake',1"))
project.v=origin
assert(act(a.deck.drum,1):find("Winching"))
for i=1,650 do
 a=step()
 project.p=project.p+project.v*.02
 project.p.z=.34+project.p.y*1.06/6.7
 if not j.pull then break end
end
assert(a.load.seated and j.line and project.msg:find("parkingbrake',1"))
project.v=origin
assert(act(a.anchors[1],1):find("Chocks"))
project.p.y=project.p.y-2
step()
assert(not j.ties[1],"unreachable partial chock")
project.p.y=project.p.y+2
a=step()
assert(act(a.anchors[1],1):find("Chocks"))
assert(act(a.anchors[1],-1):find("removed"))
deck.nodes[3].z=0;deck.nodes[4].z=0;project.p.z=.34
a=step()
for i=1,2 do
 act(a.anchors[i],1)
 assert(not j.anchor)
 act(a.anchors[i],1)
end
assert(j.anchor and not j.line)
deck.nodes[3].z=-1.06;deck.nodes[4].z=-1.06
project.p.z=.34+project.p.y*1.06/6.7
a=step()
assert(act(a.deck.valve,-1) and deck.msg:find("ramp=%-1"))
step()
assert(deck.msg:find("applyForceVectorTime") and j.anchor)
deck.nodes[3].z=0;deck.nodes[4].z=0;project.p.z=.34
a=step()
assert(not j.ramp and deck.msg:find("ramp=0") and j.anchor)
project.p.y=project.p.y-.1
step()
assert(project.v.y>0)
for i=1,2 do act(a.anchors[i],-1);act(a.anchors[i],-1) end
assert(not j.anchor)
assert(act(a.deck.drum):find("attached"))
project.driving=true;step();assert(not j.line)
project.driving=false
deck.nodes[3].z=-1.06;deck.nodes[4].z=-1.06
project.p.z=.34+project.p.y*1.06/6.7
a=step()
assert(act(a.deck.drum):find("attached"))
assert(act(a.deck.drum,-1):find("Paying out"))
for i=1,650 do
 a=step()
 project.p=project.p+project.v*.02
 project.p.z=.34+project.p.y*1.06/6.7
 if not j.pull then break end
end
assert(a.load.y>9.8 and not j.stall and j.line)
assert(act(a.deck.drum):find("stowed"))
assert(not T.busy())
local o={label="Wheel",model="u5wheel1",x=1,y=1,z=0,wheel2302="rear1"}
d.bay1000.items.tire=o
S.grip10="tire"
assert(T.space(d,a.bed.c,truck))
save=false
assert(act(a.bed.c):find("Could not save") and S.grip10 and not d.bay1000.items.tire.haul390)
save=true
assert(act(a.bed.c):find("loaded") and not S.grip10)
a=step()
assert(#a.slots==1)
local haul=d.business.yard700.haul400
for i=1,3 do haul[i]={label="carb",model="carb"} end
assert(not T.space(d,a.bed.c,truck))
truck.p.y=80;a=step()
assert(act(a.slots[1].p):find("garage"))
truck.p.y=4;a=step()
shadetree_salvage700={unload400=function(d,i)table.remove(d.business.yard700.haul400,i);return true,"lot unloaded" end}
shadetree_parts120={reconcile=function()return false end}
assert(act(a.slots[1].p):find("Make room") and #d.business.yard700.haul400==3)
shadetree_parts120.reconcile=function()return true end
a=step()
assert(act(a.slots[1].p):find("lot unloaded") and #d.business.yard700.haul400==2)
shadetree_bay1000={carry340=function(s,_,o)s.grip10="ret";s.data.bay1000.items.ret=o;return true,"wheel back" end}
a=step()
assert(act(a.slots[3].p)=="wheel back" and not d.bay1000.items.ret.haul390 and S.grip10=="ret")
T.clear()
assert(not T.busy())
""")
print("PASS native deck geometry, alignment and hitch guards, pull, tilted bed, chocks, tension, driver override, cargo limits and rollback")

