"""Exercise the real vehicle wear loop with a fixed, repeatable rpm trace and full fluids."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
src=Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text()
vm.execute(src.rsplit('return M',1)[0]+"""
obj={queueGameEngineLua=function()end,getID=function()return 1 end}
electrics={values={throttle=1}}
local function sweep(flags,rpm,oil)
 local e={outputAV1=rpm/9.549296586,ignitionCutTime=0,cutIgnition=function(self,n)self.ignitionCutTime=n end}
 meter={elapsed=0,serial=1,oil=oil or 5,coolant=100,wear=0,flags=flags,exposed=0,pulse=0,hotOil=0,heat=0}
 for i=1,1200 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-1/60)
  sample(e,1/60)
 end
 return meter.wear
end
assert(sweep(12,5200)==100,"old unbalanced input must reproduce engine cut")
assert(sweep(8,5200)==0,"stock 353 failed a 5200 rpm hold")
assert(sweep(8,6000)>0,"cast high rpm stress missing")
assert(sweep(8,3000,0)>0 and sweep(9,3000)>0,"oil starvation missing")
assert(sweep(8,3000)==0 and sweep(0,6000)==0)
print("PASS 20 second vehicle wear loop, same stock parts, altered set, high rpm, oil loss and missing pickup")
""")
