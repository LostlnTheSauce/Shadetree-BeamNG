"""Offline dyno safety, sensor and load checks. Run from root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
l=LuaRuntime()
l.execute('package.path="mod/lua/common/?.lua;"..package.path')
l.execute("""
saved={}
nodes={}
obj={getID=function()return 7 end,getVelocity=function()return {length=function()return 0 end}end,
 setNodeFrictionSlidingCoefs=function(_,id,f,s)nodes[id]={f,s} end,
 queueGameEngineLua=function(_,line)saved[#saved+1]=line end}
v={data={nodes={}}}
wheels={wheels={}}
for i=1,4 do
 v.data.nodes[i]={frictionCoef=.93,slidingFrictionCoef=.82}
 wheels.wheels[i]={coreData={brakingTorque=0},isPropulsed=i>2,treadNodes={i},angularVelocity=0,wheelDir=i==3 and -1 or 1,radius=.33,propulsionTorque=0}
end
function enablePhysicsStepHook() end
powertrain={getDevice=function()return {outputAV1=200}end}
electrics={values={gearIndex=1,throttle=0}}
""")
l.globals().R=l.execute(Path('mod/lua/vehicle/extensions/stgRollers.lua').read_text())
l.execute("""
R.begin(13)
assert(nodes[3][1]==.0001 and nodes[4][2]==.0001 and not nodes[1] and not nodes[2])
electrics.values.throttle=1
for i=3,4 do
 local w=wheels.wheels[i]
 w.angularVelocity=w.wheelDir*20
 w.propulsionTorque=1200*w.wheelDir
end
for i=1,250 do
 for j=1,4 do wheels.wheels[j].coreData.brakingTorque=0 end
 R.onPhysicsStep(.0005)
end
assert(wheels.wheels[1].coreData.brakingTorque>=3000)
assert(wheels.wheels[3].coreData.brakingTorque>900 and wheels.wheels[3].coreData.brakingTorque<1200)
assert(saved[#saved]:find("64.36",1,true))
local high=wheels.wheels[3].coreData.brakingTorque
for i=1,620 do
 for j=1,4 do wheels.wheels[j].coreData.brakingTorque=0 end
 R.onPhysicsStep(.0005)
end
assert(wheels.wheels[3].coreData.brakingTorque<high-8 and saved[#saved]:find("64.36",1,true))
R.finish(1)
R.onPhysicsStep(.001)
assert(nodes[3][1]==.0001)
R.finish(13)
for i=1,500 do R.onPhysicsStep(.001) end
assert(nodes[3][1]==.0001)
electrics.values.throttle=0
for i=3,4 do wheels.wheels[i].angularVelocity=0 end
for i=1,300 do R.onPhysicsStep(.001) end
assert(nodes[3][1]==.93 and nodes[4][2]==.82)
R.begin(14)
for i=1,1400 do R.onPhysicsStep(.001) end
assert(nodes[3][1]==.93 and nodes[4][2]==.82)
assert(saved[#saved]:find("7,14,-5",1,true))
R.begin(150)
wheels.wheels[3].angularVelocity=12
R.onPhysicsStep(.001)
wheels.wheels[3].angularVelocity=0
for i=1,200 do R.onPhysicsStep(.001) end
assert(saved[#saved]:find("7,150,-3",1,true))
R.begin(15);R.reset()
assert(nodes[3][1]==.93 and nodes[4][2]==.82)
wheels.wheels[3].isBroken=true
R.begin(16)
assert(nodes[3][1]==.93 and nodes[4][2]==.82)
print("PASS roller torque both directions, axle load, driver release, timeout, reset and broken wheel")
""")

l.globals().G=l.execute(Path('mod/lua/ge/extensions/shadetree/rollers.lua').read_text())
l.execute("""
local V={}
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
V.__index=V
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:length()return self:dot(self)^.5 end
function V:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function V:normalized()return self*(1/self:length())end
local I=setmetatable({},{__mul=function(_,v)return v end})
local car={getID=function()return 17 end,getJBeamFilename=function()return "barstow" end,
 getWheelCount=function()return 4 end,getPosition=function()return vec3(9,0,0)end,
 getWheelAxisNodes=function(_,n)return {n,n}end,
 getNodePosition=function(_,n)return vec3(0,n>1 and 1.37 or -1.37,.35)end,
 getDirectionVector=function()return vec3(0,1,0)end,getVelocity=function()return vec3(0,0,0)end,
 queueLuaCommand=function(_,line)last=line end}
be={getPlayerVehicle=function()return car end}
scenetree={findObjectById=function()return car end}
local written=0
function jsonWriteFile(path,entries)written=written+1;assert(#entries<=8);return true end
function jsonReadFile()
 local p={rpm=1700,nm=250,hp=80}
 local function entry(points)return {date="today",label="bad",peakHP=99,peakNm=150,points=points}end
 return {4,false,{label="x"},entry({false,p,p,p,p}),entry({p,p,p,p,p}),entry({p,p,p,p,p,extra=1}),
         entry({{rpm=1600,hp=0/0,nm=200},p,p,p,p}),entry({{rpm=1500,hp=70,nm="bad"},p,p,p,p})}
end
function ui_message() end
guihooks={trigger=function()end}
G.location(vec3(0,0,0),I,true)
assert(not G.toggle())
G.location(vec3(0,0,0),I,false,"stock")
assert(#G.history()==0)
for k=1,10 do
 assert(G.toggle())
 G.reading(18,k,0)
 G.reading(17,k+1,0)
 assert(G.status().state=="armed")
 G.reading(17,k,1,3000,1200,1000,12,1,1,1)
 for i=1,22 do G.reading(17,k,1,1400+i*80,100+k,200,20+i,1,1,1) end
 for i=1,14 do G.reading(17,k,1,900,0,0,2,0,1,0) end
 assert(last:find("finish"))
 G.reading(17,k,0)
 local panel=G.status()
 assert(panel.state=="results" and panel.peakHP==100+k and #panel.points>6)
 assert(G.toggle() and not G.status())
 G.onUpdate(.2,.2);assert(not G.status())
end
assert(written==10 and #G.history()==8 and G.history()[8].peakHP==103)
assert(G.history()[1].gear150==1 and not G.history()[1].final150)
assert(G.toggle())
G.reading(17,11,0)
assert(G.status().message:find("No drum speed") and written==10)
assert(G.toggle() and G.toggle())
G.reading(17,12,-3)
assert(G.status().message:find("backward") and written==10)
assert(G.toggle() and G.toggle())
for i=1,60 do G.reading(17,13,1,1740-i*11,62,250,40-i*.22,1,2,1) end
G.reading(17,13,0)
assert(G.status().message:find("No rising") and written==10 and G.status().peakHP==0)
assert(G.toggle() and G.toggle())
for i=1,40 do G.reading(17,14,1,2500+i*46,85+i*3,250,40+i*.27,1,2,1) end
assert(not G.status().message:find("falling"))
for i=1,28 do G.reading(17,14,1,4340+i*29,205-i*2,250,51+i*.27,1,2,1) end
assert(G.status().message:find("falling") and G.status().state=="running")
G.reading(17,14,0)
assert(G.toggle())
shadetree_dyno={risk=function(d)return d.bottom.flags end}
G.location(vec3(0,0,0),I,false,"unbalanced",{bottom={flags=12}})
assert(G.toggle())
for i=1,40 do G.reading(17,15,1,2500+i*46,85+i*3,250,40+i*.27,1,2,1) end
assert(G.status().message:find("vibration") and G.status().state=="running")
G.reading(17,15,0)
assert(G.toggle())
local stock={bottom={flags=8,coolant=0,oil=5}}
G.location(vec3(0,0,0),I,false,"stock",stock)
assert(G.toggle() and G.status().message:find("Low coolant"))
stock.bottom.oil=1
G.reading(17,16,1,1900,42,140,30,1,2,1)
assert(G.status().message:find("Low oil"))
stock.bottom.oil=5;stock.bottom.coolant=100
G.reading(17,16,1,2010,50,165,33,1,2,1)
assert(not G.status().message:find("Low"))
shadetree_chassis={driveline=function(d)assert(d==stock);return {final=4.1} end}
G.gears(17,16,2.67,1.84,1.33,1)
for i=1,20 do G.reading(17,16,1,2000+i*100,130,240,50+i,1,2,1) end
G.reading(17,16,1,1000,0,0,8,0,0,0)
G.reading(17,16,0)
assert(G.history()[1].gear150==2 and G.history()[1].final150==4.1)
assert(G.toggle() and G.toggle())
for gear=1,2 do
 for i=1,20 do G.reading(17,17,1,2000+i*100,130,240,50+i,1,gear,1) end
end
G.reading(17,17,0)
assert(G.history()[1].gear150==0)
print("PASS pose gating, cross-vehicle filtering, clutch transient rejection, lift, history rotation")
""")
l.globals().lab=l.execute(Path('mod/lua/ge/extensions/shadetree/lab130.lua').read_text())
l.execute("""
shadetree_dyno.pull=function() end
shadetree_rollers=G
local a=lab.view({}).wheel
assert(a[2].gear150==2 and a[2].ratio150==1.84 and a[2].final150==4.1 and a[1].gear150==0)
print("PASS pull gear, native final drive, neutral release and multi-gear overlay")
""")

