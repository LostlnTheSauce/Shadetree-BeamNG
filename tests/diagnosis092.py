"""0.92. Use actual GE selectors, controls, state, customer adapters and VE wear reports.
Only the camera, native body, transport and persistence boundary are fixtures.
"""
from pathlib import Path
from lupa.lua51 import LuaRuntime

ge=Path('mod/lua/ge/extensions/shadetree')
veh=Path('mod/lua/vehicle/extensions')
def install(runtime, *names):
    for k in names:
        runtime.globals()['shadetree_'+k]=runtime.execute((ge/(k+'.lua')).read_text(encoding='utf-8-sig'))
    runtime.globals().X=runtime.execute(Path('mod/lua/common/stgDiagnosis092.lua').read_text())

# Use the same wheel, engine and telemetry fixture as the baseline dyno tests.
rolling=Path('tests/rolling500.py').read_text()
exec(rolling[:rolling.index('l.execute("""\n-- Highway cruise')])
for script in ("diagnosis092","field092","fieldBay092"):
    l.compile(Path("tests",script+".inc").read_text())
l.execute("function vec3(...)return {}end")
install(l,'undercar','running600','business','tools1000')
l.execute("""
local R,U=shadetree_running600,shadetree_undercar
local d={}
local c=U.ensure(d)
local a=R.ensure(d)
local shop={data=d,under={lift='post'},diagnosis={tool="dial092"}}
local function measure(i)
 assert(X.use(shop,'play092_'..i))
 assert(X.scroll(shop,1))
 local mm=shop.diagnosis.end092
 assert(X.scroll(shop,-1) and shop.diagnosis.end092==0)
 assert(X.use(shop,'play092_'..i) and not shop.diagnosis.axle092)
 return mm
end
local function knocks(braked)
 assert(R.before(shop,"run_rock1",braked and 1 or 0))
 local movement=assert(shop.test370)
 assert(movement.index==1 and movement.kind=="play")
 return movement.sound=="metal"
end
local function connect()
 assert(R.valid(d) and U.valid(d))
 S.set(config({running=R.packet(d)}))
end
local function drive(seconds,speed)
 cues={}
 roll(speed);run(seconds)
 assert(report.running and report.running.revision==a.revision)
 R.receive(d,report)
 assert(R.valid(d))
 return report.running.bearing[1],report.running.rotor[1]
end
connect()
local healthy=measure(1)
assert(healthy==.05 and not U.fault(d))
assert(not knocks() and not knocks(true))
local control=drive(120,24)
assert(control<.06 and not cues.wheelPulse)
c.lugs[1],c.mask[1]=4,30
assert(U.fault(d))
c.lug340={lug1_1=1};assert(U.fault(d))
c.lug340.lug1_1=2
assert(not U.fault(d))
assert(measure(1)>.2 and measure(2)==healthy)
assert(knocks() and knocks(true))
connect()
local stopped=drive(21,0)
assert(not cues.wheelPulse and math.abs(stopped-control)<.0002)
local warning=drive(3,24)
assert(cues.wheelPulse and warning<1)
local hurt,face=drive(180,24)
assert(hurt>3 and face>4)
-- Merely replacing brake pads cannot clear play at the wheel face.
a.wear["pad1:1"]=0
assert(measure(1)>.2)
c.lugs[1],c.mask[1],c.lug340=5,31,nil
connect()
local repaired,remain=drive(120,24)
assert(measure(1)==healthy and repaired>=hurt and remain>=face)
assert(not cues.wheelPulse and repaired-hurt<.06)
assert(not knocks() and not knocks(true))
print(string.format("PASS wheel 2.88 km control %.3f%%, seated loose %.2f%% and %.2f%% disc, retorqued %.2f%%",control,hurt,face,repaired))

a.loose.hub1=true
local backed=measure(1)
a.turn068={hub1_1=1}
local threaded=measure(1)
assert(U.fault(d))
a.turn068.hub1_1=2
assert(not U.fault(d))
assert(backed>threaded and threaded>measure(1) and measure(1)>.5)
assert(knocks() and not knocks(true))
connect();electrics.values.steering_input=.5
local h=drive(242,26)
assert(h>62 and h<99,h)
-- Correct fit stops the knock. Pitted races now growl under load.
a.loose.hub1=nil;a.turn068=nil
connect()
local retained=drive(9,18)
assert(cues.hubNoise and measure(1)>.2 and retained>=h)
local old=report
a.wear["hub1:1"]=0;a.revision=a.revision+1
assert(not R.receive(d,old))
connect();drive(35,18)
assert(measure(1)==healthy and not cues.hubNoise)
print(string.format("PASS spindle 6.29 km ignored play %.1f%%, residual growl, replacement %.2f mm",h,measure(1)))
-- Repeat a fixed drive with different frame intervals, braking work,
-- side loads and clamp states. A stationary or paused car accrues none.
local function trip(hz,torque,heat,steer)
 a.wear["hub1:1"]=0;a.wear["disc1:1"]=0;a.revision=a.revision+1
 local w=wheels.wheels[0]
 w.brakingTorque=torque;w.brakeSurfaceTemperature=heat
 electrics.values.steering_input=steer
 connect();roll(20)
 for n=1,30*hz do S.updateGFX(1/hz) end
 flush()
 assert(report.running and report.running.revision==a.revision)
 return report.running.bearing[1],report.running.rotor[1]
end
a.loose.hub1=true;a.turn068={hub1_1=2}
local idle=trip(30,0,30,0)
local high=trip(120,0,30,0)
local lateral=trip(60,0,30,.5)
local braked,cold=trip(60,900,120,0)
local heated,hot=trip(60,900,700,0)
assert(math.abs(idle-high)<.04 and lateral>idle*2 and heated>braked and hot>cold)
a.loose.hub1=nil;a.turn068=nil
local tight=trip(60,0,30,0)
assert(tight<.02 and tight<idle*.1)
print(string.format("PASS 600m bearing 30/120fps %.2f/%.2f, lateral %.2f, brake cold/hot %.2f/%.2f, correctly clamped %.3f",idle,high,lateral,braked,heated,tight))
a.loose.rearHub3=true
assert(measure(3)>1 and measure(4)==.09 and U.fault(d))
a.loose.rearHub3=nil
assert(measure(3)==.09 and not U.fault(d))
-- The same shaft stress has different consequences on a rated upgrade.
for _,n in ipairs({1,3}) do
 S.set(config({shaft=n,driveRev160=n}))
 shaft.outputTorque1=3550
 driveShaft=function(seconds) cues={};roll(22);run(seconds) end
 driveShaft(27)
 if n==1 then
  assert(report.shaftWear160>50 and cues.shaftWarn and not report.broken)
  driveShaft(23);assert(report.broken and cues.shaftBreak)
 else assert(report.shaftWear160<1 and not report.broken) end
end
print("PASS torque exposure, stock shaft warning and break, uprated repair")
""")

# Vehicle to GE emissions, state and wear, original engine and rebuilt assembly.
vm=LuaRuntime()
install(vm,*"top bottom fleet shop assembly dyno tune parts systems health engineering performance instruments700".split())
vm.globals().C=vm.execute((veh/"stgCarb.lua").read_text())
vm.execute("""
local A,H=shadetree_assembly,shadetree_health
local e={outputAV1=80,idleAV=68,idleAVOverwrite=0,ignitionCutTime=0,thermals={oilTemperature=90,coolantTemperature=87}}
local cal={}
stgPerformance={tuning=function()return cal end}
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=0}}
local fired=0
function e:cutIgnition(n) self.ignitionCutTime=n;fired=fired+1 end
obj={getID=function()return 19 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end}
local d,h,last,serial=nil,nil,nil,0
shadetree_workshop={vitals=function(...)
 last={...}
 H.receive(d,last[10])
end}
local function connect(oil,water,flag,keep)
 if not keep then d=A.new();h=H.new(d).damage end
 cal={};serial=serial+1;fired=0
 C.set(0,false,1,0,serial,oil or 5,water or 100,0,flag or 0,H.pack(d):sub(2,-2))
end
local function run(seconds,rpm,pedal)
 electrics.values.throttle_input=pedal or 0
 e.outputAV1=rpm/9.549296586
 for i=1,seconds*50 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
 end
end
connect();run(600,2150,.22)
assert(h[25]<1 and h[57]<1 and last[4]>30 and fired==0)
local cruise=h[25]
run(300,2150,.22)
assert(h[25]>cruise and h[25]<1.4 and last[7]==5 and last[8]==100 and fired==0)
print(string.format("PASS healthy 15 game minutes, bearing %.3f%%, plug %.3f%%, no fluid loss",h[25],h[57]))
local normal=last[4]
connect(5,100,2);run(180,2150,.22)
assert(last[7]<4.9)
local seep=last[7];connect(seep,nil,0,true);run(60,2150,.22)
assert(math.abs(last[7]-seep)<.001)
connect(0);run(2,800)
assert(last[4]==0 and h[25]<.01 and fired>0)
run(8,800);local idle=h[25]
connect(0);run(10,3500,.88)
local loaded=h[25];assert(loaded>idle*2)
connect(5,100,0,true);run(4,2150,.22)
assert(h[25]>=loaded and h[25]<loaded+.02 and last[4]>25)
print(string.format("PASS pressure %.1f psi, seal loss %.3f qt, 10s dry wear %.2f idle vs %.2f loaded, refill preserves wear",normal,5-seep,idle,loaded))
connect(5,0);run(28,4000,.8)
assert(last[6]>235 and fired>0)
run(8,4000,.8)
local hot=h[78]
assert(hot>1,hot)
connect(5,100,0,true);run(9,2150,.22)
assert(h[78]>=hot and h[78]<hot+.05)
print(string.format("PASS neglected coolant, thermal warning, gasket damage %.2f%% retained after cool and refill",hot))
connect();cal.idleLambda=.50;run(2,900)
assert(h[57]<.01)
run(120,900);local soot=h[57];local wash=h[1]
assert(soot>25 and wash>1 and wash<soot)
cal.idleLambda=.94;run(30,900)
assert(h[57]>=soot and h[57]<soot+.05)
connect();cal.lambda=1.17;run(1,3700,1)
assert(h[9]<.02 and h[41]<.02)
run(36,3700,1)
local burned=h[41];assert(burned>1 and h[9]>10)
cal.lambda=.9;run(10,3700,1);assert(h[41]>=burned and h[41]<burned+.1)
print(string.format("PASS rich idle builds %.2f%% plug deposits, %.2f%% ring wear; lean load leaves %.2f%% hot seat wear",soot,wash,burned))
""")


# Drive interlocks and actual engine support telemetry on a legacy project
# as well as an explicitly materialized accessory assembly.
exec(Path("tests/drives230.py").read_text().split('vm.execute("""\nlocal A')[0])
install(vm,"instruments700","probe270","phase260")
vm.globals().C=vm.execute((veh/"stgCarb.lua").read_text())
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
local A,P,B,Y,F=shadetree_assembly,shadetree_parts120,shadetree_bay1000,shadetree_accessories,shadetree_front1100
local sys=shadetree_systems
local e={outputAV1=80,idleAV=68,idleAVOverwrite=0,ignitionCutTime=0,thermals={oilTemperature=90,coolantTemperature=87}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=.34,lights_state=1,ignitionLevel=2}}
local serial,lo,hi,temp,chirp=0
local wire,bMin,bMax
sys.sound=function() end
obj={getID=function()return 19 end,queueGameEngineLua=function(_,s) assert(loadstring(s))() end}
shadetree_workshop={vitals=function(...)
 local t={...}
 temp=t[6]
 local _,_,v,_,cue=t[11]:match("^(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)")
 if wire then
  sys.receive(wire,t[11])
  local s={data=wire,diagnosis={tool="meter"}}
  local bio={rpm=t[3]}
  assert(X.use(s,"earth",bio));assert(X.use(s,"charge",bio))
  local dv=X.meter(s,bio)
  local _,single=shadetree_instruments700.read(wire,"meter","charge",bio)
  assert(single:find(dv,1,true),single.." expected "..dv)
  local b=assert(tonumber(dv:match("^(%d+%.%d+)")))
  bMin,bMax=math.min(bMin,b),math.max(bMax,b)
 end
 if cue=="5" then chirp=true end
 lo,hi=math.min(lo,tonumber(v)),math.max(hi,tonumber(v))
end}
local function spin(d)
 local f,stop,msg=A.fault(d)
 assert(f==0 and not stop,msg)
 serial=serial+1;lo,hi,chirp=9999,0,false
 local p=sys.packet(d)
 C.set(f,stop,1,0,serial,5,100,0,0,nil,p:sub(2,-2))
 for t=1,500 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
 end
end
-- Same B+ under the two actual probes and the single point reader.
-- The open lead has an unloaded zero instead of battery potential.
local function checkMeter(d)
 d.systems=sys.new()
 for _,attach in ipairs({true,false}) do
  d.systems.links.chargeCable=attach
  wire,bMin,bMax=d,100,0
  spin(d)
  assert(bMax==14.2 and bMin<13,"no dips "..bMin.."/"..bMax)
  if attach then assert(bMin>11 and hi==1420) else assert(bMin==0 and hi<1300) end
 end
 d.systems=nil;wire=nil
end
for _,explicit in ipairs({false,true}) do
 local d=A.new();B.prepare(d,true)
 if explicit then assert(Y.action(d,4)) end
 spin(d);assert(lo==1420 and hi==1420 and not chirp)
 local normal=temp
 for i=1,3 do
  assert(F.turn(d,"frontAlt1",-1))
  assert(A.testFault(d))
  -- Fully slack still starts and runs. It barely charges.
  spin(d);assert(lo<1300 and temp==normal and (i==3 or hi==1420 and chirp))
 end
 for i=1,3 do assert(F.turn(d,"frontAlt1",1)) end
 spin(d);assert(lo==1420 and temp==normal and not chirp)
 for i=1,3 do
  assert(P.turn(d,"fixauxfan1",-1))
  assert(A.testFault(d))
  -- Since 1.9.0 a loose bolt rattles, it does not stop the engine.
  assert(A.fault(d)==0 and P.slack(d).auxfan==i/12);if i==1 then spin(d);assert(lo==1420) end
 end
 for i=1,3 do assert(P.turn(d,"fixauxfan1",1)) end
 assert(not A.testFault(d))
 if explicit then
  assert(F.turn(d,"frontAlt1",-1));checkMeter(d);assert(F.turn(d,"frontAlt1",1))
  d.bay1000.mounted090={auxBelt={wear=91}}
  checkMeter(d);d.bay1000.mounted090=nil
  print("PASS intermittent B+ with cable on and off, worn outer and loose adjuster, dual vs single meter")

  d.aux.belt230=false
  spin(d);assert(hi<1300 and temp==normal)
  d.top.belt=false;d.aux.fitted.fan=0
  spin(d);assert(hi<1300 and temp>normal+20)
  d.top.belt=true;d.aux.fitted.fan=1
  spin(d);assert(hi<1300 and temp==normal)
  d.aux.belt230=true
  spin(d);assert(lo==1420 and temp==normal)
 end
end
print("PASS contact vs torque, loose bracket dips and chirps, loose fan threshold, missing belts, stand interlocks and recovery")

local d=A.new();B.prepare(d,true);d.systems=sys.new()
local s={data=d,diagnosis={tool="meter"}}
local m=s.diagnosis
local function contact(a,b,expected,v)
 X.release(m)
 assert(X.use(s,a,v))
 assert(X.use(s,b,v))
 local msg=X.meter(s,v)
 assert(msg==expected.." V DC",msg)
end
d.systems=nil
contact("earth","posts","12.70")
assert(not d.systems,"passive reading created state")
d.systems=sys.new()
contact("earth","posts","12.70")
assert(X.scroll(s,-1));assert(X.use(s,"posts"));assert(X.meter(s)=="0.00 V DC")
assert(X.scroll(s,1));assert(X.use(s,"earth"));assert(X.meter(s)=="-12.70 V DC")
d.systems.links.ground=false
contact("earth","posts","12.70")
assert(X.use(s,"block092"));assert(X.meter(s):find("Floating"))
d.systems.links.ground=true
d.systems.links.chargeCable=false
contact("earth","charge","14.20",{rpm=1600})
d.systems.links.chargeCable=true
shadetree_service600={engine090=require("stgBayEngine090")}
local customer={off={},turns={},coolant=100,worn090={}}
s.job={engine090=customer,ticket=81}
assert(X.use(s,"bayMinus"));assert(not m.red092)
contact("bayMinus","bayPlus","12.65")
customer.worn090.battery=true
contact("bayMinus","bayPlus","11.80")
customer.worn090.battery=nil
s.bayRPM091=130
contact("bayMinus","bayEarth","0.10")
customer.worn090.bayGround=true
contact("bayMinus","bayEarth","2.10")
local notes={}
shadetree_service600.note093=function(_,id) notes[id]=(notes[id] or 0)+1 end
X.tick(s,.01);X.tick(s,.01)
assert(notes.ground==1 and not notes.battery)
contact("bayPlus","bayMinus","-10.90")
X.tick(s,.01);assert(notes.battery==1)
s.bayRPM091=830
contact("bayMinus","bayEarth","-0.68")
contact("bayPlus","bayAlt","0.00")
s.bayRPM091=0
contact("bayMinus","bayEarth","0.00")
customer.worn090.bayGround=nil;s.bayRPM091=130
contact("bayMinus","bayEarth","0.10")
customer.worn090.battery=true
contact("bayMinus","bayPlus","8.40")
contact("bayMinus","bayEarth","0.10")
customer.worn090.battery=nil
contact("bayMinus","bayPlus","10.90")
s.bayRPM091=850
contact("bayMinus","bayPlus","14.20")
customer.off.belt=true
contact("bayMinus","bayPlus","12.65")
customer.off.belt=nil
customer.off.pumpBelt=true
contact("bayMinus","bayPlus","14.20")
print("PASS independent probes, polarity, floating strap, starter ground drop and separate Bay 2 belt readings")

X.release(m);m.tool="coolGauge"
assert(not X.use(s,"bayFill"))
s.bayRPM091=0
customer.coolant=94
assert(not X.use(s,"bayFill"));customer.coolant=95
customer.turns.bayDrain=0
assert(not X.use(s,"bayFill"));customer.turns.bayDrain=nil
local function pump()
 for i=1,3 do assert(X.use(s,"bayFill")) end
 assert(m.bayPsi092==12)
 for i=1,120 do X.tick(s,1/60) end
 return m.bayPsi092
end
assert(pump()==12 and notes.radiator==1)
customer.worn090.radiator=true
local leaking=pump()
assert(leaking<11 and notes.radiator==2)
customer.worn090.radiator=nil;assert(pump()==12)
customer.turns.bayLower=2;assert(pump()<leaking)
customer.turns.bayLower=nil;assert(pump()==12)
s.bayRPM091=720;X.tick(s,.1);assert(not m.bayPsi092)
s.bayRPM091=0
print("PASS cold pressure holds, core vs loose clamp, open drain, running rejection, sealed retest")

m.tool="remote092"
assert(X.use(s,"trigger092"));assert(not X.scroll(s,1))
assert(X.use(s,"supply092"))
local a=d.bottom.angle
d.systems.links.starterCable=false
assert(X.scroll(s,1));assert(d.bottom.angle==a)
d.systems.links.starterCable=true;s.test806=true
assert(X.scroll(s,1));assert(d.bottom.angle==a)
s.test806=nil
shadetree_systems.sound=nil
assert(X.scroll(s,1));assert(d.bottom.angle~=a and d.systems.charge<100)
local angle=d.bottom.angle
s.job.ticket=82
assert(X.scroll(s,1) and d.bottom.angle==angle and not m.black092)
print("PASS remote bumps with clips in either order and requires a complete stationary circuit")

X.release(m);m.tool="vacuum";m.contact="plenum"
local function swing()
 local low,high=50,0
 for i=1,120 do
  X.tick(s,1/60,{rpm=760})
  if i>60 then low=math.min(low,m.inHg092);high=math.max(high,m.inHg092) end
 end
 return high-low,high
end
local even,datum=swing()
assert(even<.2 and datum>17)
d.links.vacuum=false
local regular,low=swing()
assert(low<datum-5 and regular<.2)
d.links.vacuum=true
local h=shadetree_health.new(d).damage
h[33]=85;local flutter=swing()
assert(flutter>2)
h[33]=0;h[57]=95
local plug=swing();assert(plug>.4 and plug<flutter)
h[57]=0;assert(swing()<.2)
print(string.format("PASS dynamic gauge at 760 rpm %.2f inHg swing, hose %.1f inHg, weak valve %.2f, plug %.2f, repaired",even,low,flutter,plug))
""")
