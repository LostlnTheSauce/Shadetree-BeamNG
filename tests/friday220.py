"""Run the project against model-neutral shop data and real race persistence."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
D=Path("mod/lua/ge/extensions/shadetree")
vm=LuaRuntime()
for name in ("friday220","business","tools1000","foley805","learning210","desk500"):
    vm.globals()["shadetree_"+name]=vm.execute((D/(name+".lua")).read_text())
vm.execute("""
local F,T=shadetree_friday220,shadetree_tools1000
local d={service={stage="vehicle"},serial=99}
local b=shadetree_business.ensure(d)
b.careerSlot=10;b.economy=true;b.cash=0
local function pass(t,w)
 local r={kind="drag",valid=true,elapsed=t,win=w~=nil,opponent=w}
 return r
end
assert(not F.advance(d) and not b.friday220)
assert(F.card(d).count==0)
for i=1,8 do shadetree_learning210.observe(d,{rpm=680},.125) end
assert(F.advance(d) and not F.advance(d) and b.cash==0 and F.valid(d))
d.meters806=99;assert(not F.advance(d))
d.meters806=100;assert(F.advance(d) and b.cash==50)
assert(not F.advance(d,{kind="drag",elapsed=14,valid=false}))
assert(not F.advance(d,{kind="lap",elapsed=12,valid=true}))
assert(F.advance(d,pass(15.82)) and b.cash==125)
assert(F.advance(d,pass(15.721)) and b.cash==125)
assert(F.advance(d,pass(15.72,"Wes")) and b.cash==250)
assert(not F.advance(d,pass(16,"Wes")))
assert(F.advance(d,pass(16,"Dale")) and b.cash==450)
assert(F.valid(d) and F.card(d).count==6 and not F.card(d).next)
assert(not F.advance(d,pass(16,"New driver")) and b.cash==450)
d.serial=200;d.meters806=0
assert(not F.advance(d) and b.cash==450)
local old=b.friday220
b.friday220={first="invalid"};assert(not F.valid(d))
b.friday220=nil
local x,y=pass(15.94),pass(15.82)
x.feet60=2.55;x.mph=91;y.feet60=2.32;y.mph=88
b.racing500={runs={{kind="lap"},{kind="drag",valid=false},x,y}}
assert(F.card(d).first==15.82 and b.friday220==nil)
local t=F.review(d)
assert(t.title=="Compare the launches" and t.why:find("0.230") and t.why:find("3.0"))
local z={distance=10,throttle=.95,gear=1,slip=9,rpm=4000}
x.samples={z}
assert(F.review(d).title==t.title)
x.samples={z,z}
assert(F.review(d).title=="Try a softer launch")
d.loc={carb=0}
assert(not shadetree_desk500.project210(d,{}).title) -- timeslip advice is not shopping
z.distance=365;z.rpm=5960;x.spec2000={["Rev limit"]=6000}
assert(F.review(d).app==9)
z.coolantTemp=238;assert(F.review(d).app==64)
b.economy=false;assert(not F.advance(d) and not F.card(d))
b.economy=true;b.careerSlot=5;assert(not F.advance(d) and not F.card(d))
assert(T.select(d,"combo","9/16") and T.select(d,"torque","1/2",45))
assert(T.select(d,"flat") and T.select(d,"combo") and T.current(d).size=="9/16")
assert(T.select(d,"torque") and T.current(d).size=="1/2" and T.current(d).torque==45)
assert(T.valid(d))
b.tools1000.sockets.combo="bad";assert(not T.valid(d))
local last
Engine={Audio={playOnce=function(bus,url,args) last=url end}}
local sound=shadetree_foley805
for _,id in ipairs({"positive","ground","starterCable","chargeCable","harness"}) do
 assert(sound.join220({},"maintenance",id) and last:find("terminal"))
end
for _,id in ipairs({"upperHose","lowerHose","coolant"}) do
 assert(sound.join220({},"maintenance",id) and last:find("hose"))
end
print("PASS first fire, road, slip, tenth, rematches, backing, old saves, samples, sockets, electrical and hose cues")
""")
# Reuse a real Alder simulated race with a failed save, then a retry.
source=Path("tests/alder130.py").read_text()
source=source.split("assert(t.award130==400")[0]
source=source.replace("exec(source+","source=source.replace(\"('business','racing','strip')\",\"('business','friday220','racing','strip')\").replace('b.economy=true','b.economy=true;b.careerSlot=10')\nexec(source+")
source=source.replace("disk=true\nlocal t=pass","assert(b.friday220==nil)\ndisk=true\nlocal t=pass")
exec(source+"""assert(t.award130==400 and b.cash==cash+475 and b.friday220.first==t.elapsed)
pass(1)
assert(b.cash==cash+475)
print("PASS atomic race save and one-time $75 on successful retry")
\"\"\")
''')""")
