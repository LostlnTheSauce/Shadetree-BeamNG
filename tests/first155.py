"""0.15.5 first start. Gauge builds but never exceeds true pressure, cold idle is gentle
and stops, a dead pump still warns, cues come from real causes, motion catch settles."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals().V=vm.execute(Path("mod/lua/vehicle/extensions/stgStart155.lua").read_text())
vm.globals().G=vm.execute(Path("mod/lua/ge/extensions/shadetree/start155.lua").read_text())
vm.execute("""
-- Pressure climbs, slower cold, and is never above the real reading.
local function climb(oilC)
 local s,t={},0
 for i=1,400 do
  local p=V.prime(s,.01,800,40,oilC,true)
  assert(p<=40+1e-9)
  if p>=34 and t==0 then t=i*.01 end
 end
 return t
end
local hot,cold=climb(90),climb(5)
assert(hot>0 and hot<1.2 and cold>hot*2 and cold<4,hot..' '..cold)
-- A real drop shows at once.
local s={};for i=1,300 do V.prime(s,.01,800,40,90,true) end
assert(V.prime(s,.01,800,4,90,true)==4)
-- A dead pump never primes and never reads as healthy.
s={};for i=1,300 do assert(V.prime(s,.01,800,0,20,true)==0) end
assert(not V.priming(s,0))
-- Cold idle: brief cuts at idle only, none warm, under throttle, high rpm or after 90 s.
s={run=0}
local cuts,total=0,0
for i=1,1000 do local c=V.cold(s,.01,700,0,true,0);if c>0 then cuts=cuts+1;assert(c<.03) end end
assert(cuts>=5 and cuts<=8,cuts)
for _,a in ipairs({{700,60,0},{700,0,.5},{2500,0,0}}) do
 s={run=0};for i=1,1000 do assert(V.cold(s,.01,a[1],a[2],true,a[3])==0) end
end
s={run=91};for i=1,500 do assert(V.cold(s,.01,700,0,true,0)==0) end
s={run=0};for i=1,500 do assert(V.cold(s,.01,700,0,false,0)==0) end
""")
vm.execute("""
local d={bottom={coolant=100,oil=5}}
shadetree_pulse806={profile=function() return {leak=0,misfire=0} end}
shadetree_health={symptoms=function() return {drip=0} end}
-- Cranking: no cues besides the lamp.
local c=G.step(1,d,200,0,60,60)
assert(c.light and c.catch==nil and G.note(c)==nil)
-- Healthy cold start: catch, clatter, lamp, cold vapor. No fault note after it builds.
c=G.step(1,d,700,3,50,50)
assert(c.catch and c.prime>.8 and c.light and c.vapor>0 and c.cold>0)
assert(G.note(c):find('Lifters'))
for i=1,40 do c=G.step(1,d,700,45,50,50) end
assert(c.catch==nil and c.prime==0 and not c.light and c.rough==0 and c.exhaust==0)
assert(G.note(c):find('Cold idle'))
-- Dead pump: after the priming window the lamp is a fault, even cold.
G.step(1,d,0,0,50,50)
for i=1,40 do c=G.step(1,d,700,0,50,50) end
assert(c.light and c.prime==0 and G.note(c):find('oil light stays on'))
-- Faults come through, and outrank normal feel.
shadetree_pulse806.profile=function() return {leak=.6,misfire=.7} end
shadetree_health.symptoms=function() return {drip=1} end
c=G.step(1,d,700,45,50,50)
assert(c.rough==.7 and c.exhaust==.6 and c.drip==1 and G.note(c):find('rough'))
-- Warm restart: no vapor, no cold lump.
shadetree_pulse806.profile=function() return {} end
shadetree_health.symptoms=function() return {} end
G.step(1,d,0,0,190,190)
c=G.step(1,d,700,45,190,190)
assert(c.vapor==0 and c.cold==0)
""")
mt="""
local mt={}
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},mt)end
mt.__add=function(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
mt.__sub=function(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
mt.__mul=function(a,b)return a end
local seen={}
function quatFromEuler(x,y,z)local q=setmetatable({y=y},{__mul=function(a,b)return b end});seen[#seen+1]=y;return q end
function rolls()local r=seen;seen={};return r end
"""
vm.execute(mt)
vm.globals().m=vm.execute(Path("mod/lua/ge/extensions/shadetree/motion806.lua").read_text())
vm.execute("""
local d={service={stage="vehicle"},serial=1,top={},bottom={angle=0},aux={fitted={}}}
local S={data=d,centre=true,mount=vec3(0,0,0)}
local q=quatFromEuler(0,0,0);rolls()
local live={id=1,rpm=700}
m.step(S,q,.02,live)
assert(S.run806.catch>.9)
for i=1,150 do m.step(S,q,.02,live) end
assert(S.run806.catch<.01)
""")
print("PASS gauge build, true drops, dead pump warns, gentle cold idle, real-cause cues, catch settles")
