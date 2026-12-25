"""Curve and idle invariants. Run from repository root with lupa."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
for name in ('stgPerformance','stgCarb'):
    path=Path('mod/lua/vehicle/extensions')/(name+'.lua')
    lua.globals()[name]=lua.execute(path.read_text())
lua.execute("""
local P,C=stgPerformance,stgCarb
local base={}
for rpm=0,9000,100 do base[rpm]=400 end
local e={torqueCurve=base,idleAV=65,idleAVOverwrite=0,outputAV1=65,ignitionCutTime=0}
function e:cutIgnition(t) self.ignitionCutTime=t end
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
electrics={values={}}
local function run(...)
 assert(P.apply(...))
 return e.torqueCurve
end
local n=0
for _,carb in ipairs({"stock","street","quad"}) do
 local ref=run(carb)
 for cam=1,5 do
  for l=1,3 do
   for r=1,3 do
    local good=run(carb,1,cam,l,r,0)
    local swapped=run(carb,1,cam,r,l,0)
    for index=-2,2 do
     local t=run(carb,1,cam,l,r,index)
     n=n+1
     for x,y in pairs(t) do
      assert(y>0 and y<1000,table.concat({carb,cam,l,r,index,x,y},','))
      assert(good[x]==swapped[x])
      if x<=900 then assert(math.abs(y-ref[x])<1e-9) end
      if index==0 then
       assert(y==good[x])
       if cam==1 and l==1 and r==1 then assert(math.abs(y-ref[x])<1e-9) end
      elseif x>=1800 then assert(y<good[x]) end
     end
    end
   end
  end
 end
end
local std=run("quad")
local street=run("quad",1,3,2,2)
local race=run("quad",1,5,3,3)
assert(street[4200]>std[4200] and race[5500]>street[5500])
assert(race[1800]<street[1800] and street[1800]<std[1800])
assert(run("stock",1,5,1,1)[4200]<base[4200])
assert(run("stock",1,2,1,1)[1800]>base[1800])
assert(not P.apply("quad",1,6,1,1,0))
assert(not P.apply("quad",1,1,1,1,.5))
assert(e.torqueCurve~=base and run("stock")==base)
local last=0
for cam=1,5 do
 C.set(0,false,cam,0)
 local hi,lo=0,math.huge
 for i=1,360 do
  C.updateGFX(1/60)
  hi=math.max(hi,e.idleAVOverwrite)
  lo=math.min(lo,e.idleAVOverwrite)
 end
 print("cam",cam,"target swing RPM",math.floor((hi-lo)*9.5493))
 assert(cam==1 or hi-lo>last)
 last=hi-lo
 electrics.values.throttle_input=.5
 C.updateGFX(.1)
 assert(e.idleAVOverwrite==0)
 electrics.values.throttle_input=0
 C.onReset()
 assert(cam==1 or e.idleAVOverwrite>0)
 C.set(-1,false,cam)
 assert(e.ignitionCutTime>0 and e.idleAVOverwrite==0)
 C.set(0,false,cam,1)
 assert(e.ignitionCutTime==0 and e.idleAVOverwrite>0)
 C.onExtensionUnloaded()
 assert(e.idleAVOverwrite==0)
end
print("PASS",n,"curves and 5 dynamic idle profiles")
""")
