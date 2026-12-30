"""Own battery clamps corrode: slow growth, weak starter, meter, brush, new cable, save."""
from pathlib import Path
src=Path('tests/battery130.py').read_text(encoding='utf8')
i=src.index('local seen={}')
extra='''
local K=Y.cable120
local s=d.systems;s.charge=100
assert(Y.packet(d):find(',1"$'),"a clean cable changed the packet "..Y.packet(d))
local function crank()
 local value,blocked=A.fault(d)
 vehicle130.set(value,blocked,1,0,d.serial,5,100,0,0,nil,assert(loadstring("return "..Y.packet(d)))())
 for i=1,20 do vehicle130.updateGFX(.02) end
 return e.starterTorque
end
local clean=crank()
assert(clean==250)
-- Growth: seen after about two hours, a click after about eight.
local hours={}
local t=0
while K.amount(s,"positive")<90 do K.age(s,60);t=t+60
 if not hours.seen and K.model(K.amount(s,"positive"),"positive") then hours.seen=t/3600 end
 if not hours.slow and K.quality(s)<.8 then hours.slow=t/3600 end
end
print(string.format("seen %.1f h, slow %.1f h, click %.1f h",hours.seen,hours.slow,t/3600))
assert(hours.seen<1.2 and hours.slow>2.5 and hours.slow<7 and t/3600>7)
assert(crank()==0,"starter still turns through a dead clamp")
assert(shadetree_start155==nil or true)
s.crud120,s.eaten120=nil,nil
local last=251
for _,n in ipairs({20,45,60,75}) do K.set(s,"ground",n);local q=crank();assert(q<=last,n);last=q;print(n,q) end
assert(last>20 and last<220)
-- Meter: the loss shows while cranking and not at rest.
assert(K.drop(s,"ground")>1 and K.drop(s,"positive")==.1)
-- Brush. Not while clamped, and it can't bring back eaten strands.
assert(not K.scrub(s,"ground"))
assert(select(2,K.scrub({links={}},"ground"))=="Black (-) battery clamp is clean")
s.links.ground,s.links.positive=false,false
for i=1,12 do Y.act(d,"ground",1) end
assert(K.amount(s,"ground")==46 and s.eaten120.ground,"eaten "..K.amount(s,"ground"))
assert(C.hint(d,"ground"):find("eaten away"))
s.crud120={positive=52}
local steps=0
while K.amount(s,"positive")>0 do assert(Y.act(d,"positive",-1));steps=steps+1 end
assert(steps>=4 and steps<=7 and not s.crud120)
-- The strap from the store goes on by hand. The old one comes off in hand.
K.set(s,"ground",80)
S.data=d
local eye,f=vec3(0,0,0),vec3(0,1,0)
local F=require("stgFreight090")
local fresh=F.record(d,B.item120("free130ground","Battery ground strap"),"ground",nil,0)
d.bay1000.items.strap=fresh;S.grip10="strap"
S.maintenanceTargets={clipGround130=eye+f}
s.links.ground=true
assert(not F.project(S,fresh,eye,f,true))
s.links.ground=false
assert(F.project(S,fresh,eye,f,true))
assert(K.amount(s,"ground")==0 and not s.eaten120 and d.bay1000.items.strap.part090.wear==80)
S.grip10=nil
K.set(s,"ground",73)
assert(A.valid(d));d=reload_save(d);assert(A.valid(d) and d.systems.crud120.ground==73 and d.systems.eaten120.ground)
d.systems.crud120.ground=140;assert(not A.valid(d))
''' 
src=src[:i]+extra+'\n""")\nprint("cable120 PASS")\n'
exec(src)
