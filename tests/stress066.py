"""Drivetrain over-speed (money shift) consequences, offline. No game launch."""
from pathlib import Path
exec(Path("tests/visual510.py").read_text().split('\nvm.execute("""')[0])
vm.execute("""
local L=require('stgLoad052')
local X=require('stgStress066')
local Beat=require('stgBeat380')
local H,A,B,E=shadetree_health,shadetree_assembly,shadetree_bay1000,shadetree_engineering
assert(stgPerformance==nil)
-- Vehicle meter as stgCarb holds it. Speed packet field 9 is float rpm,
-- field 10 the rod rating in rpm.
local function meter(serial)
 local a={}
 for i=1,79 do a[i]=0 end
 return {damage=a,rating=550,serial=serial or 3,speed={a={1,0,0,0,0,0,0,0,6000,5650,0,1,0}}}
end
-- Same call stgCarb.sample makes. A money shift has the spark cut, so
-- combustion torque defaults to zero and stgLoad052 adds nothing itself.
local function run(m,rpm,seconds,nm,starve)
 for n=1,math.floor(seconds/.01+.5) do L.step(m,{combustionTorque=nm or 0},.01,rpm,0,starve or 0) end
end
local function sum(a,from,to) local t=0;for i=from,to do t=t+a[i] end;return t end

local m=meter()
local valve,rod=X.gates(m)
assert(valve==6750 and rod==6750,valve..":"..rod)
local cam=meter();cam.speed.a[9]=7200
assert(X.gates(cam)==7840)
local bare=meter();bare.speed=nil
assert(X.gates(bare)==6750)

-- Cruise, hard pulls and bouncing off the limiter under power leave the
-- valvetrain alone. stgLoad052 still owns combustion overload.
run(m,2500,60,180)
run(m,4800,20,420)
for n=1,3000 do L.step(m,{combustionTorque=n%2==0 and 380 or 0},.01,6400+(n%7)*50,0,0) end
assert(sum(m.damage,33,56)==0 and m.s066==nil)
assert(m.damage[25]>0)
print("PASS cruise, pulls and limiter bounce: no valvetrain damage, combustion load still tracked")

-- A one-frame physics spike is not a shift.
local spike=meter()
run(spike,9500,.01);run(spike,3000,.01);run(spike,9500,.04);run(spike,3000,.01)
assert(sum(spike.damage,1,79)==0 and spike.s066==nil and spike.clip==nil)
print("PASS single-frame rpm spikes ignored")

-- A small overshoot leaves hidden wear only. Below 28 nothing reads.
local mild=meter()
run(mild,7000,.5)
local c=mild.s066.cyl
run(mild,3000,.01)
local a=mild.damage
assert(a[32+c]>0 and a[32+c]<5 and a[48+c]>0 and a[48+c]<1 and mild.clip==nil,a[32+c])
print("mild overshoot 7000 rpm .5 s  intake seat",a[32+c],"spring",a[48+c],"rod shell",a[25])

-- A missed downshift to 8500 rpm. One intake valve touches its piston.
local shift=meter(3)
run(shift,8500,.8)
c=shift.s066.cyl
run(shift,3000,.01)
a=shift.damage
assert(shift.s066==nil and shift.clip==2 and shift.pitch==185 and shift.volume>=28)
assert(a[32+c]>=60 and a[32+c]<80,a[32+c])
for i=1,8 do
 if i~=c then assert(a[32+i]==0 and a[40+i]==0 and a[8+i]==0 and a[48+i]>0 and a[48+i]<a[48+c]) end
 assert(a[24+i]>5)
end
assert(a[75]>0 and a[76]==0 and a[73]==0)
local first=Beat.miss(a,c)
assert(first>.2 and first<.5 and Beat.miss(a,c%8+1)==0,first)
print("money shift 8500 rpm .8 s  cylinder",c,"intake",a[32+c],"exhaust",a[40+c],"crown",a[8+c],"spring",a[48+c],"rod shell",a[24+c],"miss",first)
run(shift,8500,.8);run(shift,3000,.01)
local second=Beat.miss(a,c)
assert(a[32+c]==100 and second>.5 and second>first,second)
print("PASS second money shift: cylinder",c,"miss",second)

-- Starved or hot oil doubles the shell damage from the same event.
local wet,dry=meter(),meter()
run(wet,8000,.5,0,0);run(dry,8000,.5,0,1)
assert(math.abs(dry.damage[25]/wet.damage[25]-2)<1e-6)
print("PASS oil starvation doubles over-speed bearing damage")

-- The weakest spring floats first. Otherwise the serial chooses.
local weak=meter(3);weak.damage[53]=30
run(weak,8500,.1)
assert(weak.s066.cyl==5)
local p1,p2=meter(1),meter(2)
run(p1,8500,.1);run(p2,8500,.1)
assert(p1.s066.cyl==2 and p2.s066.cyl==3)
print("PASS weakest spring takes the contact, serial breaks ties")

-- A raised limiter moves the gate. Running there under power stays with
-- the existing sustained float and rod paths in stgCarb.
local base,raised=meter(),meter()
run(base,8500,.5)
stgPerformance={tuning=function() return {limit=8000} end}
run(raised,8500,.5)
stgPerformance=nil
assert(sum(raised.damage,33,40)>0 and sum(raised.damage,33,40)<sum(base.damage,33,40)*.05)
print("PASS limiter setting respected")

-- Round trip through the GE packet. The workshop's own tests find it.
local d=A.new()
local h=H.new(d)
B.prepare(d)
local fresh={}
for i=1,8 do fresh[i]=H.diagnostic(d,i) end
local power,float=H.factor(d),E.report(d).floatRPM
local car=meter(d.serial)
for i=1,79 do car.damage[i]=h.damage[i] end
run(car,8500,.8)
c=car.s066.cyl
run(car,3000,.01)
local t={h.rev}
for i,n in ipairs(car.damage) do t[i+1]=math.floor(n*1000+.5) end
t[81]=car.clip or 0;t[82]=car.volume or 0;t[83]=car.pitch or 100
assert(H.receive(d,table.concat(t,",")))
local bad=H.diagnostic(d,c)
assert(bad.issue=="Intake valve" and bad.source=="Carburetor" and bad.percent>=fresh[c].percent+20 and bad.psi<fresh[c].psi,bad.issue)
for i=1,8 do if i~=c then assert(H.diagnostic(d,i).percent==fresh[i].percent) end end
assert(H.factor(d)<power and E.report(d).floatRPM<float)
local saved=reload_save(d)
assert(A.valid(saved) and H.valid(saved.health) and saved.health.damage[32+c]==h.damage[32+c])
print("leak-down cylinder",c,fresh[c].percent.."% -> "..bad.percent.."%",bad.source,bad.issue,"psi",fresh[c].psi,"->",bad.psi,"float",float,"->",E.report(d).floatRPM,"factor",power,"->",H.factor(d))
print("PASS packet round trip, one cylinder diagnosable by leak-down, float rpm and power drop, save reload")
""")
