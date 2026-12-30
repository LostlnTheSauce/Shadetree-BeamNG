"""Probe and log real GE records, exercise VE stress and transient/particle routing."""
from pathlib import Path
import xml.etree.ElementTree as ET
import wave
from lupa.lua51 import LuaRuntime
art=Path("mod/art/shapes/shadetree_grant")
for key in ["vacuum","fuelGauge","meter","scope","infrared","rack"]:
    root=ET.parse(art/f"stg_p5{key}.dae")
    assert sum(int(t.get("count")) for t in root.iter() if t.tag.endswith("triangles"))>=100
for key in "ratchet beep rocker probe vacuum flange crank cold lope short long flutter compressor wash rain".split():
    with wave.open(str(art/f"stg_s5rel700{key}.wav")) as w:
        assert (w.getnchannels(),w.getsampwidth(),w.getframerate())==(1,2,44100)
        assert w.getnframes()>5000
L=LuaRuntime()
for k in "top bottom fleet shop assembly dyno tune parts systems health engineering performance instruments700 audio700 diagnosis".split():
    L.globals()["shadetree_"+k]=L.execute(Path("mod/lua/ge/extensions/shadetree",k+".lua").read_text(encoding="utf-8-sig"))
for k in ["stgSmoke","stgCarb"]:
    L.globals()[k]=L.execute(Path("mod/lua/vehicle/extensions",k+".lua").read_text(encoding="utf-8-sig"))
L.execute("""
local A,H,D,I,F=shadetree_assembly,shadetree_health,shadetree_diagnosis,shadetree_instruments700,shadetree_audio700
local d=A.new()
local sounds={}
Engine={Audio={playOnce=function(bus,file,opt)
 assert(bus=="AudioGui" and opt.volume>0 and opt.pitch>=.6)
 local key=file:match("rel700(%a+)%.wav")
 if key then sounds[key]=true end
end}}
local h=H.new(d)
d.systems=shadetree_systems.new()
local probe,v=nil,{id=d.serial,rpm=780,psi=34,volts=14.2,coolantTemp=185,fuelPsi=5.5}
shadetree_service={aim=function() return probe end}
shadetree_workshop={lastVitals=function()return v end}
local S={centre={},data=d}
assert(D.toggle(S))
local function test(target,delta,match)
 probe=target
 local ok,msg=D.act(S,nil,nil,delta or 0)
 assert(ok and (not match or msg:find(match,1,true)),tostring(target).." "..tostring(msg))
end
test(nil,-1,"IR thermometer")
test("tube2",0,"344 F")
d.spark.wires[2]=0
test("tube2",0,"185 F")
d.spark.wires[2]=2
test(nil,1,"Compression tester")
test(nil,0,"Returned")
test("meter");test("posts",0,"14.20 V")
test("fuelGauge");test("feedPort",0,"5.5 psi")
test("vacuum");test("plenum",0,"Steady")
h.damage[33]=91;test("plenum",0,"Dips")
h.damage[33]=0
test("scope");test("sump",0,"Low hum")
h.damage[25]=76;test("sump",0,"Deep knock")
h.damage[25]=0;h.damage[74]=68
test("front",0,"Metallic rattle")
h.damage[74]=0
assert(#S.testLog==8)
test("memory",0,"Metallic rattle");test("memory",0,"Deep knock")
assert(not I.read(d,"scope","sump",{id=-1,rpm=800}))
assert(sounds.beep and sounds.rocker and sounds.probe)
d.service.torque[7]=1
assert(A.fault(d)<0)
d.service.torque[7]=2
assert(A.fault(d)>=0)
assert(H.symptoms(d).loose==8)
test("lid4",0,"Sharp ticking")
test("lid3",0,"Even clicks")
h.damage[67]=63
test("lid3",0,"Steady ticking")
h.damage[67]=0
print("PASS 11-tool cart, rolling log, pressure, voltage, cold port, needle dip, stethoscope, torque step")
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0,thermals={oilTemperature=90,exhaustEndNodes={{finish=10,start=11}}},engineBlockNodes={12,13}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=0}}
local emitted={}
obj={getID=function()return 55 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end,
 addParticleByNodesRelative=function(_,a,b,speed,id) emitted[id]=(emitted[id] or 0)+1 end}
shadetree_workshop.vitals=function(id,serial,rpm,psi,oilF,coolF,oil,coolant,wear,packet)
 H.receive(d,packet)
 H.listen(id,d,rpm,psi,oilF,coolF)
end
stgSmoke.set(0,0,0,0,0,H.symptoms(d).loose)
stgCarb.set(0,false,1,0,55,5,100,0,0,H.pack(d):sub(2,-2))
local function run(seconds)
 for i=1,seconds*50 do stgCarb.updateGFX(.02) end
end
run(4)
assert(h.damage[68]<.01)
run(30)
assert(h.damage[68]>1 and h.damage[67]<.05)
local touched=h.damage[68]
d.service.torque[7]=3
stgSmoke.set(0,0,0,0,0,H.symptoms(d).loose)
run(12)
assert(h.damage[68]-touched<.02 and H.valid(h))
local m={damage=h.damage}
for i=1,300 do stgSmoke.stress(m,.1,5700,15,1,1,0,0,0) end
assert(h.damage[25]>2 and h.damage[17]>1)
stgSmoke.set(1,1,1,1,1)
for i=1,150 do stgSmoke.updateGFX(.02) end
assert(emitted[36] and emitted[34] and emitted[42] and emitted[42]<emitted[36])
stgSmoke.onReset()
local count=emitted[36]
for i=1,50 do stgSmoke.updateGFX(.02) end
assert(emitted[36]==count)
print("PASS delayed wear via real stgCarb, retorque, cold abuse and smoke responses")
assert(not F.play("bad"))
F.motor(55,d,0)
assert(F.motor(55,d,220)=="crank")
assert(F.motor(55,d,820,36,78)=="cold")
for i=1,16 do F.motor(55,d,800,36,180,180,{overlap=64}) end
assert(sounds.lope)
F.motor(55,d,0)
d.links.vacuum=false
assert(F.motor(55,d,800,36,180)=="vacuum")
d.links.vacuum=true
F.motor(55,d,0)
d.aux={fitted={left=3,right=3}}
assert(F.motor(55,d,3000,36,180)=="long")
F.motor(55,d,0)
assert(F.motor(55,d,6100,36,180,190,{floatRPM=5300})=="flutter")
shadetree_systems.sound("socket")
assert(sounds.ratchet)
local unit={};unit.__index=unit
local function xyz(x,y,z)return setmetatable({x=x,y=y,z=z},unit) end
function unit.__add(a,b) return xyz(a.x+b.x,a.y+b.y,a.z+b.z) end
function unit.__sub(a,b) return xyz(a.x-b.x,a.y-b.y,a.z-b.z) end
function unit.__mul(a,b) return b end
function unit:length() return math.sqrt(self.x*self.x+self.y*self.y+self.z*self.z) end
vec3=xyz
quatFromDir=function()return xyz(0,0,0) end
quatFromEuler=function()return xyz(0,0,0) end
core_camera={getPosition=function()return xyz(0,0,1.6) end,getForward=function()return xyz(0,1,0) end}
S.centre=xyz(0,0,0);S.rot=xyz(0,0,0);S.mount=xyz(0,1.3,1);S.objects={}
local poses={}
local function refresh(tool)
 S.diagnosis.tool=tool
 D.position(S,function(key)S.objects[key]=true end,function(key,p)poses[key]=p end,S.rot)
 return S.diagnosisTargets
end
assert(refresh(nil).meter and poses.p5rack and poses.p5meter.z>poses.p5compression.z+.10)
assert(refresh("scope").lid8 and poses.p5scope.y<1)
assert(refresh("infrared").tube1 and poses.p5scope.y>2)
assert(refresh("meter").charge)
assert(refresh("vacuum").plenum)
assert(refresh("fuelGauge").feedPort)
scenetree={findClassObjects=function()return {"rain"}end,findObject=function() return {numDrops=400} end}
F.garage(S.centre,S.rot,60)
assert(sounds.compressor and sounds.rain)
assert(F.play("wash"))
print("PASS physical cart poses, held geometry switch, telemetry targets and garage audio")
print("PASS original PCM layers, cold start, lope, vacuum, tube resonance, float and ratchet")
""")

