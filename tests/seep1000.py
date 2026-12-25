"""Engine-side crank seal seep in stgCarb, parity with consequences1000 and no GE double count."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
for name in ('health','consequences1000'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.globals().stgCarb=vm.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local C,G,H=stgCarb,shadetree_consequences1000,shadetree_health
local e={outputAV1=0,ignitionCutTime=0,idleAV=70,cutIgnition=function(self,t) self.ignitionCutTime=t end}
powertrain={getDevice=function() return e end}
electrics={values={throttle_input=0,ignitionLevel=2}}
local last
shadetree_workshop={vitals=function(...) last={...} end}
obj={getID=function() return 9 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end}
local serial=0
-- Run the real vehicle sampler at a steady rpm and return oil lost.
local function run(flags,rpm,seconds,oil)
 serial=serial+1;last=nil
 e.outputAV1=rpm/9.549296586;e.ignitionCutTime=0
 C.set(0,false,1,0,serial,oil or 4,100,0,flags)
 for i=1,seconds*50 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
 end
 assert(last and last[2]==serial,"vitals reported")
 return (oil or 4)-last[7]
end
local function near(a,b,tol) return math.abs(a-b)<=(tol or .0006) end

-- Pure rate: zero when stopped, ramps to full by 1000 rpm, guards junk.
assert(C.seep(0)==0 and C.seep(-5)==0 and C.seep(nil)==0 and C.seep(0/0)==0)
assert(near(C.seep(500),.00045,1e-9) and near(C.seep(1000),.0009,1e-9) and C.seep(6000)==C.seep(1000))

-- Sealed bottom end and starvation-only flags never seep.
assert(near(run(0,2000,30),0,1e-4))
assert(near(run(8,2000,30),0,1e-4))

-- Missing crank seal is a slow seep, not the old 1.8 L/min leak.
local lost=run(2,2000,60)
assert(near(lost,.054,.002),"seep "..lost)
assert(lost<.1,"slow")
-- Load does not change the rate, only rpm.
electrics.values.throttle_input=1
assert(near(run(2,2000,60),lost,.002))
electrics.values.throttle_input=0
assert(near(run(2,500,60),lost/2,.002))
-- Stopped engine holds its oil. Empty sump stays at zero.
assert(near(run(2,0,30),0,1e-4))
assert(run(2,2000,30,.01)<=.01)

-- Parity: GE consequences1000 with both seals out drains the same per second.
local function bottom() return {bottom={oil=4,coolant=100,frontSeal=false,rearSeal=false,wear=0}} end
local d=bottom()
for i=1,60 do G.tick(d,1,2000,0) end
assert(near(4-d.bottom.oil,lost,.002),"GE "..(4-d.bottom.oil).." vs vehicle "..lost)

-- No double count: health.listen runs consequences1000 but restores oil and
-- seep, so while running only the vehicle sampler drains the sump.
d=bottom();H.new(d)
for i=1,40 do H.listen(9,d,2000,40,200,190) end
assert(d.bottom.oil==4,"GE must not drain while vehicle owns oil")
assert(d.consequences1000==nil or d.consequences1000.seep==nil)
-- Leak symptom still reported from the seal state.
assert(G.effects(d).leak>0)

-- Legacy calls without flags or serial still work.
C.set(0);C.updateGFX(.02)
print("PASS seep1000: slow crank seal seep, rpm scaled, GE parity, no double count")
""")
