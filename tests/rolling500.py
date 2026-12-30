"""Offline rolling chassis checks for stgChassis. Run from root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
l=LuaRuntime()
l.execute("""
lines={}
nodes={}
speed=0
obj={getID=function()return 7 end,getEnvTemperature=function()return 293.15 end,
 getVelocity=function()return {length=function()return speed end}end,
 setNodeFrictionSlidingCoefs=function(_,id,f,s)nodes[id]={f,s} end,
 queueGameEngineLua=function(_,line)lines[#lines+1]=line end}
v={data={nodes={}}}
wheels={wheels={}}
local names={"FL","FR","RL","RR"}
for i=1,4 do
 local tread={}
 for j=1,3 do local id=i*10+j;tread[j]=id;v.data.nodes[id]={frictionCoef=1.1,slidingFrictionCoef=.9} end
 wheels.wheels[i-1]={name=names[i],coreData={brakingTorque=0},isPropulsed=i>2,treadNodes=tread,angularVelocity=0,
  wheelDir=i%2==0 and -1 or 1,radius=.33,propulsionTorque=0,downForceRaw=3600}
end
hooked=0
function enablePhysicsStepHook() hooked=hooked+1 end
popped={}
beamstate={deflateTire=function(k)popped[#popped+1]=k end}
clutch={type="frictionClutch",lockTorque=600,inputAV=0,outputAV1=0,torqueDiff=0}
engine={inertia=.2,invEngInertia=5,halfInvEngInertia=2.5,outputAV1=0}
shaft={mode="connected",outputTorque1=0}
function shaft:setMode(m) self.mode=m end
devices={clutch=clutch,mainEngine=engine,driveshaft=shaft}
powertrain={getDevice=function(n)return devices[n]end}
electrics={values={gearIndex=1,throttle_input=0,brake_input=0}}
reports,cues={},{}
shadetree_workshop={rolling=function(id,r)
 assert(id==7)
 report=r;reports[#reports+1]=r
 if r.cue then cues[r.cue]=(cues[r.cue] or 0)+1 end
end}
function flush() for _,line in ipairs(lines) do assert(loadstring(line))() end lines={} end
function roll(mps) speed=mps for i=0,3 do local w=wheels.wheels[i];w.angularVelocity=mps/.33*w.wheelDir end end
function spin(av) for i=2,3 do local w=wheels.wheels[i];w.angularVelocity=av*w.wheelDir end end
function run(seconds) for i=1,math.floor(seconds*60+.5) do S.updateGFX(1/60) end flush() end
function config(t)
 local c={gearbox=1,shaft=1,clutch=1,pressure=1,flywheel=1,wheels={1,1,1,1},psi={32,32,32,32},wear={0,0,0,0},clutchWear=0,broken=false}
 for k,x in pairs(t or {}) do c[k]=x end
 return c
end
function near(a,b,e) return math.abs(a-b)<=(e or 1e-6) end
""")
l.globals().S=l.execute(Path('mod/lua/vehicle/extensions/stgChassis.lua').read_text())
l.execute("""
-- Highway cruise: mild warm-up, tiny wear, full grip, steady reports.
S.set(config())
assert(hooked==1 and clutch.lockTorque==600 and engine.inertia==.2)
roll(27)
run(120)
assert(#reports>=299 and #reports<=301,#reports)
for i=1,4 do
 assert(report.temp[i]>35 and report.temp[i]<65,report.temp[i])
 assert(report.wear[i]>0 and report.wear[i]<.05,report.wear[i])
end
assert(report.broken==false and report.clutchWear==0 and report.slip<.01 and not cues.burnout)
assert(nodes[11][1]>1.05 and nodes[11][1]<=1.1)
print("PASS cruise temperature, wear, grip and report rate")

-- Drag radials with runners: line lock burnout warms the rears into the window.
S.set(config({wheels={4,4,4,4},psi={38,38,16,16}}))
assert(report.temp[3]>35) -- previous report, new rubber resets on the next one
roll(0);spin(60)
electrics.values.throttle_input,electrics.values.brake_input=1,1
run(.1)
for i=0,3 do wheels.wheels[i].coreData.brakingTorque=1500 end
S.onPhysicsStep(.0005)
assert(wheels.wheels[2].coreData.brakingTorque<=40 and wheels.wheels[3].coreData.brakingTorque<=40)
assert(wheels.wheels[0].coreData.brakingTorque>=4000 and wheels.wheels[1].coreData.brakingTorque>=4000)
local cold=nodes[31][1]
assert(cold<1.1*.92,cold)
run(6)
for i=3,4 do
 assert(report.temp[i]>70 and report.temp[i]<150,report.temp[i])
 assert(report.wear[i]>.2 and report.wear[i]<3,report.wear[i])
end
assert(report.temp[1]<25 and report.wear[1]==0 and report.slip>.9)
assert(nodes[31][1]>cold+.05 and cues.burnout)
electrics.values.brake_input=0
run(.1)
for i=0,3 do wheels.wheels[i].coreData.brakingTorque=1500 end
S.onPhysicsStep(.0005)
assert(wheels.wheels[2].coreData.brakingTorque==1500 and wheels.wheels[0].coreData.brakingTorque==1500)
print("PASS line lock, drag radial warm-up, grip gain, runner fronts cold")

-- Economy tires: long burnout overheats, loses grip and wears but does not pop.
S.set(config())
electrics.values.brake_input=1
run(30)
assert(report.temp[3]>150 and report.temp[3]<=280,report.temp[3])
assert(nodes[31][1]<1.1*.9 and report.wear[3]>2 and report.wear[3]<15,report.wear[3])
assert(#popped==0)
print("PASS overheating, grip fade, bounded wear")

-- Bald and overheated: the carcass fails once.
S.set(config({wear={0,0,99.95,report.wear[4]}}))
run(4)
assert(report.wear[3]==100 and #popped==1 and popped[1]==2 and cues.tirePop)
run(4)
assert(#popped==1)
-- Stale echoes keep local wear. A lower value is a replacement.
local older=reports[#reports-2].wear[4]
local now=report.wear[4]
assert(older<now)
spin(0);electrics.values.throttle_input,electrics.values.brake_input=0,0
S.set(config({wear={0,0,100,older}}))
run(.5)
assert(report.wear[4]>=now and report.wear[3]==100)
S.set(config({wear={0,0,100,0}}))
run(.5)
assert(report.wear[4]==0)
S.onReset()
run(.5)
assert(near(report.temp[3],20,.1))
print("PASS tire failure once, stale wear echo, replacement, reset")

-- Clutch: real slip power heats, wears and fades the HD stack.
S.set(config({clutch=2,pressure=2}))
local full=600*1.28*1.22
assert(near(clutch.lockTorque,full))
roll(5)
clutch.inputAV,clutch.outputAV1,clutch.torqueDiff=400,100,300
run(5)
assert(report.clutchTemp>60 and report.clutchTemp<200,report.clutchTemp)
assert(report.clutchWear>.05 and report.clutchWear<1,report.clutchWear)
assert(cues.clutchSlip and near(clutch.lockTorque,full,full*.01))
run(40)
assert(report.clutchTemp>290 and report.clutchTemp<=650 and cues.clutchBurn)
assert(clutch.lockTorque<full*.8 and report.clutchWear<15,report.clutchWear)
clutch.inputAV,clutch.outputAV1,clutch.torqueDiff=0,0,0
-- Worn out ceramic slips by itself.
S.set(config({clutch=3,pressure=2,clutchWear=100}))
run(.5)
assert(report.clutchWear==100 and near(report.clutchTemp,20,.5))
assert(near(clutch.lockTorque,600*1.55*1.22*.65*.55,4),clutch.lockTorque)
print("PASS clutch slip energy, temperature, fade, wear feedback")

-- Light flywheel and automatic transmission.
S.set(config({flywheel=2}))
assert(clutch.lockTorque==600 and near(engine.inertia,.2) and near(engine.invEngInertia,5/.72) and near(engine.halfInvEngInertia,2.5/.72))
S.set(config({gearbox=5,flywheel=2,clutch=0,pressure=0}))
assert(clutch.lockTorque==600 and engine.inertia==.2 and engine.invEngInertia==5)
print("PASS flywheel inertia and converter cars")

-- Driveshaft: spikes absorbed, sustained overload snaps, repair reconnects.
S.set(config())
shaft.outputTorque1=4500
run(1/60)
shaft.outputTorque1=0
run(.5)
assert(shaft.mode=="connected" and report.broken==false)
shaft.outputTorque1=4500
run(6)
assert(shaft.mode=="connected" and not report.broken and cues.shaftWarn)
run(4)
assert(shaft.mode=="disconnected" and report.broken==true and cues.shaftBreak)
shaft.outputTorque1=0
S.set(config())
assert(shaft.mode=="disconnected")
run(1.2)
S.set(config())
assert(shaft.mode=="connected")
run(.5)
assert(report.broken==false)
shaft.outputTorque1=4500
run(.5)
S.set(config({broken=true}))
shaft.mode="connected"
S.onReset()
assert(shaft.mode=="disconnected")
S.set(config())
assert(shaft.mode=="connected")
shaft.outputTorque1=3500
S.set(config({shaft=2}))
run(5)
assert(shaft.mode=="connected" and report.broken==false)
shaft.outputTorque1=0
print("PASS shaft spike, overload, stale echo, acknowledged repair, reset, alloy margin")

-- Removal restores everything this extension owns, never another writer.
S.set(config({clutch=4,flywheel=2}))
roll(20);run(1)
assert(clutch.lockTorque>600 and nodes[11][1]<1.1)
clutch.lockTorque=777
S.set(nil)
assert(clutch.lockTorque==777 and engine.inertia==.2 and shaft.mode=="connected")
for id=11,43 do if nodes[id] then assert(nodes[id][1]==1.1 and nodes[id][2]==.9) end end
clutch.lockTorque=600
local n=#lines
S.updateGFX(1);assert(#lines==n)
print("PASS restore and external ownership")
""")
l.globals().stgRollers=l.execute(Path('mod/lua/vehicle/extensions/stgRollers.lua').read_text())
l.execute("""
-- The dyno owns rear tread friction during a pull.
roll(0)
S.set(config())
stgRollers.begin(5)
assert(nodes[31][1]==.0001)
spin(60);electrics.values.throttle_input=1
run(3)
assert(nodes[31][1]==.0001 and nodes[41][1]==.0001 and report.temp[3]<30)
stgRollers.reset()
assert(nodes[31][1]==1.1)
nodes[31]=nil
run(.1)
assert(nodes[31])
spin(0);electrics.values.throttle_input=0
print("PASS dyno coexistence")

-- Malformed data and missing sensors stay finite.
wheels.wheels[0].downForceRaw=0/0;wheels.wheels[0].radius=nil
S.set({wheels={1,"x",9},psi={0/0},wear={-5,500}})
roll(10);run(1)
for i=1,4 do assert(report.temp[i]==report.temp[i] and report.wear[i]>=0 and report.wear[i]<=100) end
S.set("bad")
S.onReset();S.onPhysicsStep(.001);S.onExtensionUnloaded()
print("PASS malformed config and sensors")
""")


l.execute("""
-- The game uses zero-indexed pressure groups and absolute pascals.
local pa={};local writes=0
function obj:getGroupPressure(i) return pa[i] end
function obj:setGroupPressure(i,p) pa[i]=p;writes=writes+1 end
v.data.pressureGroups={}
v.data.wheels={}
for k,w in pairs(wheels.wheels) do
 w.pressureGroup=w.name;v.data.pressureGroups[w.name]=k;pa[k]=310000
 w.wheelID=k;v.data.wheels[k]=w
 w.downForceRaw=3600;w.dynamicRadius=.307;w.radius=.331;w.lastSlip=0;w.slipEnergy=0
end
roll(27)
local c=config({psi={34,34,16,19}})
S.set(c);run(.5)
assert(writes==4 and near(pa[0],101325+34*6894.757) and near(pa[2],101325+16*6894.757))
assert(report.slip==0 and report.temp[1]<22)
S.set(c);assert(writes==4)
pa[1]=172000
wheels.wheels[1].isPunctured=true
c.psi[2]=30
S.set(c);assert(pa[1]==172000 and writes==4)
c.psi[3]=25;S.set(c)
assert(writes==5 and near(pa[2],101325+25*6894.757))
local rr=wheels.wheels[3]
rr.lastSlip=17;rr.slipEnergy=50000
run(2)
assert(report.wear[4]>report.wear[3]+.03 and report.temp[4]>report.temp[3]+9)
rr.isTireDeflated=true
nodes[41]={.009,.012};pa[3]=101990
run(.5);S.set(nil)
assert(nodes[41][1]==.009 and pa[3]==101990 and pa[0]==310000 and pa[1]==172000 and pa[2]==310000)
rr.isTireDeflated=false;rr.lastSlip=0;rr.slipEnergy=0
wheels.wheels[1].isPunctured=false
print("PASS native pressure units, punctures, competing grip, rolling radius and slip energy")

-- stgCarb reapplies rod and piston mass on GE sync. Changes must not compound.
for i=1,10 do
 engine.inertia=.184;engine.invEngInertia=1/.184
 S.set(config({flywheel=2}))
 assert(near(engine.inertia,.184) and near(engine.invEngInertia,1/(.184*.72)))
 assert(near(engine.halfInvEngInertia,.5*engine.invEngInertia))
end
engine.inertia=.2;engine.invEngInertia=5
S.set(config());S.set(nil)
assert(near(engine.inertia,.2) and near(engine.invEngInertia,5) and near(engine.halfInvEngInertia,2.5))
print("PASS consecutive flywheel and short-block sync")
local original=devices.driveshaft
devices.driveshaft={mode="connected",outputTorqueName="outputTorque2",outputTorque2=5500,setMode=function()end}
S.set(config());run(10)
assert(not report.broken and devices.driveshaft.mode=="connected")
devices.driveshaft.setMode=function(self,m) self.mode=m end
run(.55)
assert(report.broken and devices.driveshaft.mode=="disconnected")
S.set(nil)
assert(devices.driveshaft.mode=="connected")
devices.driveshaft=original
print("PASS nonstandard shaft ports and rejected disconnect")
""")

# Optional local integration check. The two OEM Lua modules are loaded
# directly from an installed game. No BeamNG source or asset is bundled.
import os
powertrain=Path(os.environ.get("BEAMNG_GAME","C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive"))/"lua/vehicle/powertrain"
if (powertrain/"shaft.lua").exists() and (powertrain/"frictionClutch.lua").exists():
    l.execute("""
function shallowcopy(t) local out={} for k,v in pairs(t or {}) do out[k]=v end return out end
function newExponentialSmoothing()
 return {get=function(_,x)return x end,reset=function()end}
end
function clamp(x,a,b) return math.max(a,math.min(b,x)) end
function sign(x) return x>0 and 1 or x<0 and -1 or 0 end
powertrain.stabilityCoef=100
""")
    for file in ("shaft","frictionClutch"):
        l.globals()["native_"+file]=l.execute((powertrain/(file+".lua")).read_text(encoding="utf-8-sig"))
    l.execute("""
local d=native_shaft.new({name="driveshaft",type="shaft",inputName="torsionReactorR",inputIndex=1})
d.parent={outputTorque1=4530};d.parentOutputTorqueName="outputTorque1"
d.isPhysicallyDisconnected=false;devices.driveshaft=d
assert(#d.availableModes==1)
d:setMode("disconnected")
assert(d.mode=="connected","stock shaft should reject direct mode changes")
S.set(config({shaft=0}))
d:torqueUpdate(.0005)
assert(d.mode=="disconnected" and d.outputTorque1==0 and not d.isBroken and #d.availableModes==1)
S.onReset()
S.set(config({shaft=0}))
d:torqueUpdate(.0005)
assert(d.outputTorque1==0)
S.set(config())
d:torqueUpdate(.0005)
assert(d.outputTorque1==4530)
run(10)
assert(report.broken and d.mode=="disconnected" and not d.isBroken and #d.availableModes==1)
d:torqueUpdate(.0005)
assert(d.outputTorque1==0)
S.set(config({broken=true}))
S.set(config())
d.parent.outputTorque1=400;d:torqueUpdate(.0005)
assert(d.mode=="connected" and d.outputTorque1==400)
S.set(nil)
d:onBreak()
S.set(config({broken=true}));S.set(nil)
d:torqueUpdate(.0005)
assert(d.isBroken and d.outputTorque1==0)
print("PASS installed BeamNG stock shaft torque transmission, break, repair and independent damage")
local c=native_frictionClutch.new({name="clutch",type="frictionClutch",lockTorque=600,lockSpring=12000,lockDampRatio=0})
c.parent=engine;c:reset({});c:calculateInertia()
c.isPhysicallyDisconnected=false
local base=c.maxClutchAngle;devices.clutch=c
electrics.values.clutchRatio=1
S.set(config({clutch=2,pressure=2}))
for i=1,40 do
 c.inputAV=400;c.outputAV1=100;c:torqueUpdate(.0005)
end
assert(c.maxClutchAngle>base and near(c.outputTorque1,600*1.28*1.22,.01),c.outputTorque1)
assert(c.frictionLossPerUpdate>5000)
c.inputAV=0;c.outputAV1=0
S.updateGFX(.02)
c.frictionLossPerUpdate=0
run(.5)
assert(report.clutchWear>.002 and report.clutchTemp>20)
S.set(nil)
assert(near(c.maxClutchAngle,base) and near(c.lockTorque,600))
print("PASS installed BeamNG clutch travel, integrated slip energy, transmitted torque and restoration")
""")
else:
    print("SKIP installed BeamNG checks, set BEAMNG_GAME to the game installation")

