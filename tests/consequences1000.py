"""Graduated fastener and gasket consequences, standalone with health.lua."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
for name in ('health','consequences1000'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local H,C=shadetree_health,shadetree_consequences1000
local function filled(n,v) local t={} for i=1,n do t[i]=v end return t end
local function engine()
 local d={loc={carb=0,iron=0,oldL=0,oldR=0},bolts={3,3,3,3},rail=filled(8,3),
  links={fuel=true,pump=true,throttle=true,vacuum=true},
  bottom={oil=5,coolant=100,frontSeal=true,rearSeal=true,wear=0},
  service={stage="vehicle",covers={true,true},rockers=filled(16,true),torque=filled(16,3)}}
 H.new(d,7,100)
 return d
end
local function quiet(e) return e.smoke==0 and e.leak==0 and e.tick==0 and e.rough==0 and e.knock==0 and e.reason==nil end

-- Legacy saves and bad records.
local d=engine()
assert(C.valid(d) and C.valid({}) and C.valid(nil))
assert(not C.valid({consequences1000=5}))
assert(not C.valid({consequences1000={exposure=-1}}))
assert(not C.valid({consequences1000={odd=1}}))

-- A healthy engine stays quiet and unchanged.
for i=1,600 do assert(not C.tick(d,.1,2500,.8)) end
assert(quiet(C.effects(d)) and d.consequences1000==nil and H.valid(d.health))

-- Stopped engine never wears.
d.service.torque[3]=2
assert(not C.tick(d,1,0,0))
assert(C.effects(d).tick==0)

-- Rocker on its second stop: tick symptom, lifter wear creeps, capped.
C.tick(d,.1,800,0)
local e=C.effects(d)
assert(e.tick>.25 and e.reason=="Light ticking from a valve cover",e.reason)
local before=d.health.damage[66]
for i=1,100 do C.tick(d,.1,3000,1) end
local after=d.health.damage[66]
assert(after>before and after<before+5,"gradual lifter wear "..after)
for i=1,200000 do C.tick(d,1,6000,1) end
assert(d.health.damage[66]<=70 and H.valid(d.health))
assert(d.health.damage[65]==0,"only the cylinder with the loose rocker")

-- Loose carb nuts and a missing intake gasket: rough idle, lean knock under load.
d=engine()
d.bolts[2]=1;d.loc.oldL=nil
C.tick(d,.1,750,0)
e=C.effects(d)
assert(e.rough>.25 and e.knock==0,e.rough)
C.tick(d,.1,4000,1)
e=C.effects(d)
assert(e.knock>.25 and e.reason=="Pinging under load",e.knock)
local s=d.health.damage[41]
for i=1,600 do C.tick(d,.1,4000,1) end
assert(d.health.damage[41]>s and d.health.damage[41]<5,"left seats creep")
assert(d.health.damage[45]==0 or d.health.damage[45]<d.health.damage[41],"right bank sealed")
assert(C.valid(d) and d.consequences1000.exposure>0)

-- Missing rear seal: drip shows stopped, oil seeps slowly while running.
d=engine()
d.bottom.rearSeal=false
assert(C.effects(d).leak>.25 and C.effects(d).reason=="Oil weeping under the engine")
for i=1,600 do C.tick(d,.1,2500,.5) end
assert(d.bottom.oil<5 and d.bottom.oil>4.5,d.bottom.oil)
assert(d.consequences1000.seep>0 and C.valid(d))
d.bottom.oil=0
assert(C.effects(d).leak==0 and not C.tick(d,.1,2500,.5))

-- Weeping head gasket: white smoke, coolant loss and slow erosion.
d=engine()
d.health.damage[78]=60
for i=1,100 do C.tick(d,.1,3000,1) end
e=C.effects(d)
assert(e.smoke>.25 and e.reason=="White exhaust smoke, sweet smell",e.reason)
assert(d.bottom.coolant<100 and d.bottom.coolant>90,d.bottom.coolant)
assert(d.health.damage[78]>60 and d.health.damage[78]<61)
for i=1,200000 do C.tick(d,1,6000,1) end
assert(d.health.damage[78]<=75 and d.bottom.coolant==0 and H.valid(d.health))

-- Engine without health record still handles oil and never errors.
d=engine();d.health=nil;d.bottom.frontSeal=false
assert(C.tick(d,.1,2000,.3) and C.valid(d))
assert(not C.tick(d,0,2000,.3) and not C.tick(d,-1,2000,.3) and not C.tick(nil,.1,2000,.3))
print("consequences1000 ok")
""")
