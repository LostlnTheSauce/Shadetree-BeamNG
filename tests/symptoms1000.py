"""Consequences wired through health.listen and health.symptoms, standalone."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def load(name):
    return vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.globals()['shadetree_health']=load('health')
vm.execute("""
local H=shadetree_health
local function filled(n,v) local t={} for i=1,n do t[i]=v end return t end
function engine()
 local d={loc={carb=0,iron=0,oldL=0,oldR=0},bolts={3,3,3,3},rail=filled(8,3),
  links={fuel=true,pump=true,throttle=true,vacuum=true},
  bottom={oil=5,coolant=100,frontSeal=true,rearSeal=true,wear=0},
  service={stage="vehicle",covers={true,true},rockers=filled(16,true),torque=filled(16,3)}}
 H.new(d,7,100)
 return d
end
-- Stand-in for workshop.vitals then signal806 at eight calls a second.
local reading
shadetree_workshop={lastVitals=function() return reading end}
function run(d,n,rpm,throttle)
 for i=1,n do
  reading={rpm=rpm}
  H.listen(1,d,rpm,40,200,190)
  reading.throttle806=throttle or 0
 end
end

-- Without the module, listen and symptoms are unchanged.
local d=engine()
d.service.torque[3]=2
run(d,40,3000,1)
local s=H.symptoms(d)
assert(s.tick==nil and s.reason==nil and d.health.damage[66]==0 and d.consequences1000==nil)
""")
vm.globals()['shadetree_consequences1000']=load('consequences1000')
vm.execute("""
local H,C=shadetree_health,shadetree_consequences1000

-- Healthy engine: no wear, no extras, record untouched.
local d=engine()
run(d,80,2500,.8)
local s=H.symptoms(d)
assert(s.tick==0 and s.rough==0 and s.knock==0 and s.reason==nil and d.consequences1000==nil and H.valid(d.health))

-- Loose rocker: lifter creeps once a second, revision stays for the vehicle packet.
d=engine()
d.service.torque[3]=2
local rev=d.health.rev
run(d,7,3000,1)
assert(d.health.damage[66]==0,"steps once a second")
run(d,1,3000,1)
local w=d.health.damage[66]
assert(w>0 and w<1,w)
run(d,800,3000,1)
assert(d.health.damage[66]>w and d.health.damage[66]<=70 and d.health.damage[65]==0)
assert(d.health.rev==rev and H.valid(d.health))
s=H.symptoms(d)
assert(s.tick>.25 and s.reason=="Light ticking from a valve cover",s.reason)

-- An older vehicle packet with the same revision never lowers GE creep.
local fields={rev}
for i=1,79 do fields[#fields+1]=0 end
fields[#fields+1]=0;fields[#fields+1]=0;fields[#fields+1]=100
local before=d.health.damage[66]
assert(not H.receive(d,table.concat(fields,",")) and d.health.damage[66]==before)
fields[67]=99000
assert(H.receive(d,table.concat(fields,",")) and d.health.damage[66]==99)

-- Stopping clears running cues immediately.
run(d,1,0,0)
s=H.symptoms(d)
assert(s.tick==0 and s.rough==0 and s.knock==0)

-- Intake leak: seats wear only under throttle, rough idle, lean knock.
d=engine()
d.bolts[2]=1;d.loc.oldL=nil
run(d,80,4000,0)
assert(d.health.damage[41]==0,"no lean burn without load")
run(d,80,4000,1)
assert(d.health.damage[41]>0 and d.health.damage[41]<5 and d.health.damage[45]<d.health.damage[41])
assert(C.valid(d) and d.consequences1000.exposure>0)
s=H.symptoms(d)
assert(s.knock>.25 and s.reason=="Pinging under load",s.knock)
run(d,8,700,0)
assert(H.symptoms(d).rough>.25)

-- Weeping gasket: vehicle VM owns its erosion and coolant, GE only shows smoke.
d=engine()
d.health.damage[78]=60
run(d,160,3000,1)
assert(d.health.damage[78]==60 and d.bottom.coolant==100)
s=H.symptoms(d)
assert(s.white>.25 and s.reason=="White exhaust smoke, sweet smell",s.reason)

-- Missing seal: vitals own oil level, drip stays full, no phantom seep.
d=engine()
d.bottom.rearSeal=false
run(d,160,2500,.5)
assert(d.bottom.oil==5 and d.consequences1000==nil and C.valid(d))
s=H.symptoms(d)
assert(s.drip==1 and s.reason=="Oil weeping under the engine")

-- Legacy record without health, odd throttle values, no workshop.
d=engine();d.health=nil
run(d,16,2500,0/0)
shadetree_workshop=nil
run(d,16,2500)
assert(C.valid(d) and H.symptoms(d).tick==0)
print("symptoms1000 ok")
""")
