"""Loose and worn chassis parts drive, show a symptom, show on a hand check and clear when fixed. Run from root."""
from pathlib import Path
src=Path("tests/traction900.py").read_text(encoding="utf-8")
head=src.split('vm.execute("""\nlocal M,U,B=')[0]
exec(head)
vm.execute("""
local M,U=shadetree_running600,shadetree_undercar
local d={service={stage='stand'}}
local c,r=U.ensure(d),M.ensure(d)
local sizes={hub1=1,rearHub3=4,lower1=2,upper2=2,knuckle1=2,shock1=2,rearShock3=2,box=3,tie1=2,sway=4,leaf3=2,axle=4,caliper1=2,cylinder3=2,master=2}
local field={hub1="slack092",rearHub3="slack092",lower1="arm096",upper2="arm096",knuckle1="arm096",shock1="shock096",rearShock3="shock096",box="tie096",tie1="tie096",
 sway="arm096",leaf3="arm096",axle="arm096",caliper1="brake096",cylinder3="brake096",master="brake096"}
local function put(slot,n,level)
 local t=r[slot:match("^rearShock") and "damper130" or "fast160"] or {}
 r[slot:match("^rearShock") and "damper130" or "fast160"]=t
 r.turn068=r.turn068 or {}
 for j=1,n do r.turn068[slot.."_"..j]=(level==1 or level==2) and level or nil end
 t[slot]=nil
 r.loose[slot]=level<3 or nil
end
assert(not U.blocked(d) and not U.fault(d))
for slot,n in pairs(sizes) do
 local i=tonumber(slot:match("%d$")) or 1
 if slot=="axle" then i=3 end
 local last=0
 for _,level in ipairs({2,1}) do
  put(slot,n,level)
  local x=M.packet(d)[field[slot]][i]
  assert(not U.blocked(d),slot.." drives")
  assert(x>last,slot.." gets worse as it backs off");last=x
 end
 put(slot,n,0);local why=U.blocked(d)
 assert(why and why:find("bolted up"),slot.." off the car: "..tostring(why))
 put(slot,n,3)
 assert(M.packet(d)[field[slot]][i]==0 and not U.blocked(d) and not U.fault(d),slot.." clears")
end
-- Lugs: one stop off, finger tight, and off the stud, in that order.
local last=0
for _,level in ipairs({2,1,0}) do
 c.mask[1],c.lugs[1]=30,4
 c.lug340=level>0 and {lug1_1=level} or nil
 local x=M.packet(d).clamp092[1]
 assert(x>last and not U.blocked(d));last=x
end
c.lug340=nil;c.mask[1],c.lugs[1]=3,2
assert(U.blocked(d)=="FL wheel isn't held on")
c.mask[1],c.lugs[1]=31,5
assert(M.packet(d).clamp092[1]==0 and not U.blocked(d))
-- Air, empty master and worn out parts are found on the road.
r.air[1]=true;assert(not U.blocked(d) and M.packet(d).air[1]);r.air[1]=nil
r.wear["shock1:1"]=100;assert(not U.blocked(d));r.wear["shock1:1"]=nil
c.broken=true;assert(not U.blocked(d));c.broken=nil
-- Underneath.
for id,n in pairs({strap=4,pipe=6}) do
 c[id.."160"]=0;c.turn068={}
 for j=1,n do c.turn068[id.."Bolt"..j]=2 end
 local a=U.slack096(d)[id]
 for j=1,n do c.turn068[id.."Bolt"..j]=1 end
 local b=U.slack096(d)[id]
 assert(b>a and a>0 and not U.blocked(d),id)
 c.turn068=nil;assert(U.blocked(d),id.." hanging")
 c[id.."160"]=nil;assert(U.slack096(d)[id]==0 and not U.blocked(d))
end
c.coverMask,c.coverTurns501=1020,{b1=2,b2=1}
assert(U.slack096(d).cover>0 and not U.blocked(d));c.coverMask,c.coverTurns501=nil,nil
-- Transmission pan: leaks, runs low, tops up, seals.
local A=U.automatic060
c.gearbox=4
local h={pan="33333332",drain="3",valve="3333",pump="333333",filter=0,clutch=true,fluid=20}
c.auto060={gearbox4=h}
local low,leak=A.leak096(c);assert(low==0 and leak>0 and not A.missing096(c,4))
assert(A.lose096(c,50) and h.lost096==50 and not A.lose096(c,40))
h.pan="33333333";low,leak=A.leak096(c);assert(low==50 and leak==0)
h.pan="10000000";assert(A.missing096(c,4));h.pan="33333333"
c.gearbox,c.auto060=1,nil
-- The laptop never reports the wear of a part that is on the car.
r.wear["disc1:1"]=88
for _,app in ipairs({1}) do for _,row in ipairs(M.rows(d,app)) do assert(not row.spec:find("88"),row.spec) end end
r.wear["disc1:1"]=nil
print("PASS every loose joint drives, gets worse as it backs off and clears when tight")
""")
fixture=Path("tests/rolling500.py").read_text(encoding="utf-8").split('l.execute("""\n-- Highway cruise')[0]
exec(fixture)
l.execute("""
for i=0,3 do local w=wheels.wheels[i];w.brakeTorque=1400;w.brakingTorque=0;w.brakeSurfaceTemperature=20;w.downForceRaw=3500 end
local z={0,0,0,0}
local rev=0
local function pack(t,low)
 rev=rev+1
 local a={revision=rev,compound={4,4,4,4},brake=z,bearing=z,damper=z,line=z,rotor=z,tie=z,upper=z,lower=z,spring=z,hydraulic=z,edge=z,
  air={false,false,false,false},scrub=0,toe=0,camber=0,track={lock=false,launch=0,preload=0,valve=0}}
 for k,x in pairs(t or {}) do a[k]=x end
 S.set(nil)
 return config({wheels={4,4,4,4},running=a,loose096=low})
end
local ev=electrics.values
-- One lap: straight, bumps, left, right, brake, power on and off.
local function drive()
 local seen={}
 local function go(t) for i=1,t/.1 do run(.1);if report and report.cue then seen[report.cue]=true end end end
 ev.throttle_input,ev.brake_input,ev.clutch_input,ev.steering_input,ev.rpm=0,0,0,0,2200
 roll(15);go(2)
 for i=0,3 do wheels.wheels[i].downForceRaw=16000 end;go(1)
 for i=0,3 do wheels.wheels[i].downForceRaw=3500 end;go(1)
 for _,x in ipairs({.3,-.3,.3,0}) do ev.steering_input=x;go(1.5) end
 for _,x in ipairs({.8,0,.8,0}) do ev.throttle_input=x;go(1.5) end
 ev.brake_input=.4;go(2);ev.brake_input=0;go(1)
 return seen
end
local function names(t) local a={};for k in pairs(t) do a[#a+1]=k end;return table.concat(a,",") end
S.set(pack());local quiet=drive()
for _,k in ipairs({"wheelPulse","hubNoise","bumpClunk","bumpFloat","bumpBottom","steerClunk","brakeClunk","brakePulse","padSqueal","pedalSoft","driveClunk","exhaustTick","axleWhine","seatClunk","shaftWarn"}) do
 assert(not quiet[k],"healthy car: "..names(quiet))
end
local one=function(x) return {x,0,0,0} end
for _,case in ipairs({
 {"wheelPulse",{clamp092=one(1)}},{"wheelPulse",{clamp092=one(2)}},{"wheelPulse",{slack092=one(2)}},{"hubNoise",{bearing=one(80)}},
 {"bumpClunk",{arm096=one(.25)}},{"bumpClunk",{shock096=one(.25)}},{"bumpClunk",{lower=one(85)}},{"steerClunk",{tie096=one(.25)}},{"steerClunk",{tie=one(85)}},
 {"brakeClunk",{brake096=one(.25)}},{"padSqueal",{brake=one(85)}},{"brakePulse",{rotor=one(85)}},{"pedalSoft",{air=one(true)}},{"pedalSoft",{line=one(100)}},
 {"bumpFloat",{damper={80,80,0,0}}},{"bumpBottom",{spring={80,80,0,0}}},
 {"driveClunk",nil,{strap=.25}},{"driveClunk",nil,{cross=.25}},{"exhaustTick",nil,{pipe=.25}},{"axleWhine",nil,{cover=.25}},{"seatClunk",nil,{seat=.25}}}) do
 S.set(pack(case[2],case[3]))
 local seen=drive()
 assert(seen[case[1]],case[1].." silent, heard "..names(seen))
end
S.set(pack());local again=drive();assert(not again.wheelPulse and not again.bumpClunk,"fixed car is quiet")
print("PASS each fault has its own sign on the road and none on a healthy car")
""")
