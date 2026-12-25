"""Exercise the real project/vehicle boundary with a controllable crank.
RPM and temperature are inputs here. Only an in-game run tests native catch.
"""
from pathlib import Path
from array import array
from math import sqrt
from wave import open as wav
from lupa.lua51 import LuaRuntime

L=LuaRuntime()
L.execute('package.path="mod/lua/common/?.lua;"..package.path')
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','metering900',
          'pulse806','audio700','start155','phase260','firstfire270'):
 L.globals()['shadetree_'+k]=L.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
for k in ('stgStart155','stgCarb'):
 L.globals()[k]=L.execute(Path('mod/lua/vehicle/extensions',k+'.lua').read_text(encoding='utf-8-sig'))
levels=[]
for cue in ('labour','skip270'):
 with wav('mod/art/shapes/shadetree_grant/stg_s5rel700'+cue+'.wav') as w:
  assert (w.getframerate(),w.getnchannels(),w.getsampwidth())==(44100,1,2)
  x=array('h',w.readframes(w.getnframes()))
  levels.append(round(sqrt(sum(i*i for i in x)/len(x))/32768,4))
  assert .01<levels[-1]<.5 and max(map(abs,x))<32767
assert levels[0]!=levels[1]
print('Starter RMS',levels)
L.execute("""
local A,B,C,H,F,P=shadetree_assembly,shadetree_systems,stgCarb,shadetree_health,shadetree_firstfire270,shadetree_phase260
local e={starterTorque=225,idleAV=70,idleAVOverwrite=0,starterEngagedCoef=0,ignitionCutTime=0,outputAV1=0,
 thermals={oilTemperature=75,coolantTemperature=84},engineMiscSounds={starterSoundEngine=77,starterSoundExhaust=79}}
local d=A.new()
d.serial=1
d.systems=B.new()
local sound,last,note,cues={},{}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={ignitionLevel=2,throttle_input=0}}
obj={getID=function()return 9 end,cutSFX=function()end,
 queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end}
Engine={Audio={playOnce=function(_,file,params)
 local k=assert(file:match('stg_(%w+)%.wav'))
 sound[k]=(sound[k] or 0)+1
end}}
shadetree_workshop={vitals=function(...)
 last={...}
 if last[10] then H.receive(d,last[10]) end
 if last[11] then B.receive(d,last[11]) end
 cues=shadetree_start155.step(9,d,last[3],last[4],last[5],last[6],.125)
 note=shadetree_start155.note(cues)
 shadetree_audio700.motor(9,d,last[3],last[4],last[5],last[6])
end}
local function raw(x) return assert(loadstring("return "..x))() end
local function sync(f,oil)
 d.systems.revision=d.systems.revision+1
 C.set(f or 0,false,1,d.top.offset,d.serial,oil or 5,100,0,0,raw(H.pack(d)),raw(B.packet(d)),nil,nil,nil,nil,raw(F.packet(d,8.56)))
end
local function run(seconds,rpm,key,gas)
 e.outputAV1=rpm/9.549296586
 e.starterEngagedCoef=key and 1 or 0
 electrics.values.ignitionLevel=key and 3 or 2
 electrics.values.throttle_input=gas or 0
 local lo,hi=1e6,0
 for i=1,math.floor(seconds*100+.5) do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.01)
  C.updateGFX(.01)
  hi=math.max(hi,e.starterTorque)
  lo=math.min(lo,e.starterTorque)
 end
 return assert(F.reading(d),'No live packet'),lo,hi
end
-- Loaded stock project has already been run in. Merely reading is pure.
assert(F.compression(d,1)>130 and F.compression(d,9)==0)
local spark,correct=F.spark(d,1)
assert(spark and correct)
sync()
local old=run(.5,0)
assert(old.breakIn==100 and old.bowl==100 and not d.fire270)
C.set(0)
d.business={careerSlot=10}
d.serial=2
e.thermals.oilTemperature=20
sync()
local first,lo,hi=run(.5,245,true)
assert(first.cranking and not first.running and first.priming and first.breakIn==100)
assert(first.psi>0 and first.bowl>14 and first.bowl<35 and e.ignitionCutTime>0 and hi-lo>22)
assert(note:find('no fire yet') and F.valid(d.fire270))
-- Interrupt, save, create a fresh vehicle, then resume. Stopped time cannot refill.
local stopped=run(.4,0)
local saved=d.fire270
C.set(0)
d.fire270={rev=saved.rev,bowl=saved.bowl,progress=saved.progress,wear=saved.wear}
sync()
local reset=run(.4,0)
assert(reset.bowl==stopped.bowl and not reset.running)
local primed=run(1.55,245,true)
assert(not primed.priming and primed.psi>first.psi and primed.bowl>=95 and e.ignitionCutTime<=0)
print('Cold crank',first.bowl,first.psi,'primed',primed.bowl,primed.psi)
local catch=run(.15,920)
assert(catch.running and catch.psi>primed.psi and not catch.cranking)
e.thermals.oilTemperature=75
local idle=run(2,795)
assert(idle.breakIn==100 and not (note or ''):find('Bedding'))
-- A correction applied live does not reset a warm float bowl.
d.spark.timing=16
sync()
local advance=run(.6,790)
assert(e.idleAVOverwrite>70 and advance.bowl>95 and advance.breakIn>=idle.breakIn)
for _=1,8 do
 assert(shadetree_tune.needle(d,"mixL",-1))
 assert(shadetree_tune.needle(d,"mixR",1))
end
assert(shadetree_tune.valid(d.tune))
sync()
local split=run(.6,810)
assert(split.rough>.8)
d.tune=nil;d.spark.timing=10;sync()
assert(run(.6,810).rough<.01)
-- Looseness ticks, high preload can hold the wrong valve off its seat.
local p={index=0,preload={}}
d.phase260=p
for i=1,16 do p.preload[i]=0 end
p.preload[3]=-1
sync()
assert(run(.5,800).ticks==1 and note:find('light tick'))
p.preload[3]=0;p.preload[2]=2
sync()
assert(F.compression(d,1)<35 and F.compression(d,2)>130)
local test=H.diagnostic(d,1)
assert(test.source=="Tailpipe" and test.percent>80)
run(1,2800)
assert(d.health.damage[41]>.08 and d.health.damage[33]<.01 and d.health.damage[42]<.01)
p.preload[2]=0
-- Incorrect tower alignment prevents combustion. Corrected wire routing works.
p.index=1
local _,_,towerFault=A.fault(d)
assert(F.canCrank(d,towerFault))
spark,correct=F.spark(d,1)
assert(spark and not correct)
sync(-1)
assert(run(1.5,270,true).blocked and e.ignitionCutTime>0 and sound.spit)
for i=1,8 do d.spark.wires[i]=P.expected(d,i) end
for i=1,8 do spark,correct=F.spark(d,i);assert(spark and correct) end
sync()
assert(not run(1.2,265,true).blocked and e.ignitionCutTime<=0)
p.index=0
for i=1,8 do d.spark.wires[i]=i end
d.top.offset=-2
local _,_,camFault=A.fault(d)
assert(F.canCrank(d,camFault))
d.top.head[1]=0;assert(not F.canCrank(d,camFault));d.top.head[1]=1
sync(-1)
assert(run(.55,490,true).blocked and not F.reading(d).running)
d.top.offset=0;d.systems.charge=18
sync()
local tired,weakLo,weakHi=run(.75,155,true)
assert(tired.weak>.25 and weakHi<lo and note:find('slowly') and sound.s5rel700labour)
d.systems.charge=99
H.seedFault(d,'rings',1,94)
sync()
local skip=run(.9,245,true)
assert(skip.uneven>.3 and note:find('Uneven') and sound.s5rel700skip270 and H.symptoms(d).blue>.6)
print('Starter torque',lo,hi,'weak',weakLo,weakHi,'uneven',skip.uneven)
d.systems.links.feed=false;sync(-1)
assert(run(.7,245,true).noFuel and note:find('No smell of gas') and e.ignitionCutTime>0)
d.systems.links.feed=true;sync()
energyStorage={getStorage=function(k)assert(k=="mainTank");return {remainingVolume=0} end}
local emptyTank=run(1.4,245,true)
assert(emptyTank.dry and emptyTank.bowl==0 and emptyTank.noFuel and note:find("No smell of gas"))
assert(not run(.4,620).running)
energyStorage=nil
assert(run(1.8,245,true).bowl>90)
local prior=last[10]
F.drain(d)
assert(not H.receive(d,prior) and d.fire270.bowl==0 and not F.reading(d))
assert(not F.valid({rev=0}) and not F.valid({rev=1,bowl=0,progress=101,wear=0}))
d.meter900={carb={bowl1=true}}
sync(-1)
assert(run(2,245,true).bowl==0)
d.meter900=nil
H.new(d)
F.fresh(d);sync()
assert(run(2,245,true).bowl>=95)
-- No break-in: a full pass on a brand new engine is ordinary wear.
local hard=run(15,5500,false,.95)
assert(hard.breakIn==100 and hard.wear==0 and not hard.abuse and hard.running)
assert(d.health.damage[1]<.5 and d.health.damage[73]<.5,'new engine hurt by one pass '..d.health.damage[1])
print('New engine after 15 s flat out: rings',d.health.damage[1],'cam',d.health.damage[73])
-- A save left half way through the old break-in is simply done.
d.fire270={rev=d.fire270.rev,bowl=100,progress=4,wear=16};C.set(0);sync()
assert(run(.5,900).breakIn==100 and d.fire270.progress==100 and F.valid(d.fire270))
F.fresh(d);sync(0,0)
assert(run(2.1,245,true).bowl>95)
local dry=run(.7,1980)
assert(dry.psi==0 and dry.breakIn==100 and note:find('oil light'))
print('PASS 0.27 project, cranking, faults, recovery, persistence and no break-in')
""")
