"""0.8.6 symptom effects. Vehicle Lua mock, named native nodes and exhaust paths."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals().S=vm.execute(Path("mod/lua/vehicle/extensions/stgSmoke.lua").read_text())
vm.execute("""
local emitted,drips={},{}
local engine={outputAV1=90,thermals={coolantTemperature=97,exhaustEndNodes={{finish=1,start=2}}},engineBlockNodes={3,4}}
powertrain={getDevice=function() return engine end}
electrics={values={airspeed=3,throttle_input=.45,ignitionLevel=2}}
v={data={mainEngine={radiator={_engineGroup_nodes={5,6}},oilpanNodes_nodes={7,8}}}}
local mat={}
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},mat) end
function mat.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function mat.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function mat.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function color(...) return {...} end
obj={
 addParticleByNodesRelative=function(_,a,b,speed,id) emitted[#emitted+1]={a,b,id} end,
 debugDrawProxy={drawSphere=function(_,r,p,c) assert(c[1]==52);drips[#drips+1]=p end},
 getPosition=function() return vec3(0,0,0) end,
 getNodePosition=function(_,id) assert(id==7);return vec3(0,-1.16,.2) end,
 getVelocity=function() return vec3(.12,0,0) end
}
local function run(n)
 emitted,drips={},{}
 for i=1,n*50 do S.updateGFX(.02) end
end
S.set(0,0,0,0,0,0,0,100)
run(4);assert(#emitted==0 and #drips==0 and not S.active())
S.set(.9,1,1,0,0)
run(2)
local seen={}
for _,q in ipairs(emitted) do assert(q[1]==1 and q[2]==2);seen[q[3]]=true end
assert(seen[34] and seen[36] and seen[42] and S.active())
engine.thermals.exhaustEndNodes={{start=18,finish=19}}
electrics.values.airspeed=26
run(2)
seen={}
for _,q in ipairs(emitted) do assert(q[1]==19 and q[2]==18);seen[q[3]]=true end
assert(seen[38] and seen[39] and seen[43])
S.set(0,0,0,1,0,0,1,13)
run(2)
assert(#drips>8 and #emitted>10)
assert(drips[8].z<drips[1].z and drips[8].x>drips[1].x)
for _,q in ipairs(emitted) do assert(q[1]==5 and q[2]==6 and q[3]==37) end
electrics.values.ignitionLevel=0
run(2);assert(#emitted>0 and #drips>0)
run(6);run(2);assert(#emitted==0 and #drips==0)
electrics.values.ignitionLevel=2
S.set(0,0,0,1,0,0,0,0)
run(2);assert(#emitted==0)
engine.thermals.coolantTemperature=63
S.set(0,0,0,1,0,0,0,20)
run(2);assert(#emitted>0 and emitted[1][3]==49)
S.onReset();run(2);assert(#emitted==0 and #drips==0)
""")
print("PASS healthy, blue/white/rich, fast exhaust endpoints, hot/cold leak, oil drops, shutdown and reset")
