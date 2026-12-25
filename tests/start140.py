"""Exercise start, crank, fill, timing, pressure and fault cues without a player or save."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from wave import open as wav
L=LuaRuntime()
for script,name in [('mod/lua/vehicle/extensions/stgCarb.lua','C'), ('mod/lua/ge/extensions/shadetree/systems.lua','B'), ('mod/lua/ge/extensions/shadetree/health.lua','H')]:
 L.globals()[name]=L.execute(Path(script).read_text(encoding='utf8'))
L.execute("""
local e={starterTorque=225,idleAV=70,idleAVOverwrite=0,starterEngagedCoef=1,ignitionCutTime=0,outputAV1=0,
 engineMiscSounds={starterSoundEngine=77,starterSoundExhaust=79}}
local d={serial=1,links={fuel=true},spark={timing=10,wires={1,2,3,4,5,6,7,8},plugs={true,true,true,true,true,true,true,true}},loc={carb=0},top={belt=true,pump=true},
 service={stage="vehicle",links={harness=true}},bottom={stroke=3.51},
 aux={fitted={starter=1,alt=1,fan=1,pump=1,left=1,right=1,pulley=1}},systems=B.new()}
local s=d.systems
local sound,cut,last={},{},nil
function e:cutIgnition(n)self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={ignitionLevel=3,throttle_input=0}}
obj={getID=function()return 9 end,
 cutSFX=function(_,id)cut[id]=(cut[id] or 0)+1 end,
 queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end}
Engine={Audio={playOnce=function(_,file,params)
 local k=assert(file:match('stg_(%w+)%.wav'))
 sound[k]=(sound[k] or 0)+1
end}}
shadetree_workshop={vitals=function(...)
 last={...}
 if last[10] then H.receive(d,last[10]) end
 H.listen(9,d,last[3],last[4],last[5],last[6])
 if last[11] then B.receive(d,last[11]) end
end}
local function clear()
 sound,cut={},{}
 e.ignitionCutTime=0
 e.outputAV1=0
 e.starterEngagedCoef=1
 electrics.values.ignitionLevel=3
end
local function sync(f)
 s.revision=s.revision+1
 local raw=assert(loadstring("return "..B.packet(d)))()
 C.set(f or (B.fault(d) and -1 or 0),d.service.stage~='vehicle',1,0,d.serial,d.oil or 5,100,0,0,assert(loadstring('return '..H.pack(d)))(),raw)
end
local function run(seconds,rpm)
 e.outputAV1=rpm/9.549296586
 local highest,lowest=0,1e6
 for i=1,math.floor(seconds*100+.5) do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.01)
  C.updateGFX(.01)
  highest=math.max(highest,e.starterTorque)
  lowest=math.min(lowest,e.starterTorque)
 end
 return lowest,highest
end
local function silent()
 clear();sync(-1);run(.75,0)
 assert(e.starterTorque==0 and e.ignitionCutTime>0 and not sound.relay and cut[77] and cut[79])
end
for _,key in ipairs({'positive','ground','starterCable'})do s.links[key]=false;silent();s.links[key]=true end
s.fitted.battery=0;silent();s.fitted.battery=1
d.service.links.harness=false;silent();d.service.links.harness=true
d.aux.fitted.starter=0;silent();d.aux.fitted.starter=1
d.service.stage='stand';silent();d.service.stage='vehicle'
clear();s.charge=0;sync();run(.6,0)
assert(not sound.relay and cut[77] and e.starterTorque==0)
clear();s.charge=4;sync();run(.6,0)
assert(sound.relay and cut[77] and cut[79] and e.starterTorque==0 and e.ignitionCutTime>0)
clear();s.charge=18;sync();run(.6,135)
assert(not sound.relay and not cut[77] and e.starterTorque>0 and e.starterTorque<225)
local weak=s.charge
run(.5,470)
assert(s.charge<weak and select(2,B.readings(d))<11)
clear();s.charge=95;sync();run(.9,280)
assert(e.starterTorque==225 and not sound.relay and not cut[77] and e.ignitionCutTime==0)
run(9.1,280)
assert(s.charge>88 and s.charge<90,"10 seconds of stock cranking should use about six percent")
clear();s.links.feed=false;sync();run(1.5,305)
assert(e.starterTorque>0 and e.ignitionCutTime>0 and select(3,B.readings(d))==0)
s.links.feed=true
clear();d.links.fuel=false;sync(-1);run(.4,0)
d.links.fuel=true;clear();sync()
run(.75,315);assert(e.ignitionCutTime>0)
clear();e.starterEngagedCoef=0;electrics.values.ignitionLevel=0
run(1.8,0)
clear();sync()
run(.35,300);assert(e.ignitionCutTime>0)
run(.36,300);assert(e.ignitionCutTime==0)
clear();sync();run(.3,300);assert(e.ignitionCutTime==0)
-- Booster pump can fill the bowl before cranking.
d.links.fuel=false;sync(-1);run(.3,0)
d.links.fuel=true;clear();s.fitted.electricPump=2;sync()
e.starterEngagedCoef=0;electrics.values.ignitionLevel=2
run(1.5,0);assert(e.ignitionCutTime==0)
s.fitted.electricPump=0
for _,advance in ipairs({29,-8})do
 clear();d.spark.timing=advance;sync()
 local lo,hi=run(1.1,210)
 assert(sound.spit==1 and e.ignitionCutTime>0)
 if advance>20 then assert(lo<hi) else assert(lo==hi) end
 run(.6,280)
 assert(e.ignitionCutTime==0 and sound.spit==1)
end
clear();d.spark.timing=10;sync()
e.starterEngagedCoef=0;electrics.values.ignitionLevel=2
run(1,770)
assert(last[4]>13 and last[9]==0 and select(2,B.readings(d))>14)
clear();d.oil=.2;sync()
e.starterEngagedCoef=0;electrics.values.ignitionLevel=2
run(1.1,740);assert(last[4]==0 and last[9]==0 and sound.rod)
run(3,740);assert(last[9]>0)
clear();d.oil=5;d.spark.wires[3]=0;sync(11);e.starterEngagedCoef=0
run(.3,725)
assert(e.idleAVOverwrite>0 and sound.skip)
d.spark.wires[3]=3
C.set(0)
assert(e.starterTorque==225 and e.idleAVOverwrite==0)
-- Legacy packet still works without the supplemental start configuration.
clear()
local raw=assert(loadstring("return "..B.packet(d)))():gsub(',[^,]+,[^,]+,[^,]+$','')
C.set(0,false,1,0,3,5,100,0,0,nil,raw)
run(.35,260)
assert(e.starterTorque==225 and e.ignitionCutTime==0)
""")
for key in ('spit','relay','skip','rod'):
 with wav('mod/art/shapes/shadetree_grant/stg_'+key+'.wav') as f:
  assert f.getnframes()>1000
print("PASS open circuit, weak battery, interrupted dry start, booster prefill, distributor extremes, oil grace, dead lead, unload and legacy packet")

