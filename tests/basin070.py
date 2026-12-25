"""Use real E, wheel and drop actions on a rotated garage floor."""
from pathlib import Path
# Reuse the same legacy cart fixture setup, then switch to the main loft.
src=Path("tests/fluid057.py").read_text(encoding="utf8")
prelude,body=src.split('vm.execute("""\nshadetree_spark.sound',1)
exec(prelude)
vm.execute('shadetree_spark.sound'+body.split('-- 1. Old save')[0]+"""
S.loft130=true
assert(shadetree_health.seedFault(d,"gasket",2,72))
assert(shadetree_health.seedFault(d,"bearing",3,74))
d.fluid057=nil
off()
draw()
local function wipe()
 use("spill0701",false)
 local wet=target("spill0701")
 use("pads080")
 assert(S.fluids1000.held=="pad080")
 for i=1,2 do
  point(wet,-.52,-.29,.73)
  assert(X.action(S,"use",0,eye,f))
  draw()
  assert(not S.fluids1000.held)
  for n=1,(i==1 and 2 or 22) do X.update057(S,.25) end
  use("spill0701")
  if i==1 then assert(S.fluids1000.held=="pad080") end
 end
 assert(not S.fluids1000.held)
end
local function pickup()
 use("pan")
 assert(S.fluids1000.held=="basin")
end
local function place(at,below)
 local pos=vec3(at.x,at.y,S.centre.z+.006)
 point(pos,-.55,.27,.96)
 assert(X.action(S,"scroll",1,eye,f))
 draw()
 local title,hint=X.hint(S,eye,f)
 assert(title=="Catch basin" and hint:find(below),hint)
 assert((p.maintenance_pan-pos):length()<.001)
 assert(B.act(S,"use",0,aim))
 assert(not S.fluids1000.held)
 draw()
 assert((p.maintenance_pan-pos):length()<.001)
end
pickup()
place(target("drain"),"Below sump")
assert(X.label(S,S.fluids1000,"drain"):find("Basin below"))
plug()
assert(d.bottom.oil==0 and d.fluid057.pool.w>.4)
assert(shown("fluid057DripMilky") and shown("fluid057GlintCopper"))
assert(X.label(S,S.fluids1000,"petcock"):find("spill"))
use("petcock")
assert(d.bottom.coolant==0 and d.fluid057.pool.c==0)
assert(shown("spill0701fluid057Coolant") and shown("spill0701fluid057Sheen"))
assert(d.business.basin070.spills[1])
local old=p.maintenance_pan
-- New scene and a freshly copied shop record retain the position and sample.
local function clone(v)
 if type(v)~="table" then return v end
 local t={}
 for k,q in pairs(v) do t[k]=clone(q) end
 return t
end
d.business.basin070=clone(d.business.basin070)
S.basinBase070,S.basinRot070,S.fluids1000=nil,nil,nil
draw()
assert((old-p.maintenance_pan):length()<.001 and shown("spill0701fluid057Coolant"))
pickup()
assert(B.act(S,"drop",0,aim))
draw()
assert((old-p.maintenance_pan):length()<.001)
wipe()
assert(not shown("spill0701fluid057Coolant"))
use("basinOil")
assert(not d.fluid057.pool)
assert(d.bottom.petcockOpen)
use("petcock");assert(not d.bottom.petcockOpen)
plug()
S.mount=S.rot*vec3(3.74,4.62,1.18)
d.links.fuel=false
d.service.mounts={0,0}
d.service.links={coolant=false,harness=false,gearbox=false}
d.service.stage="stand";S.standStage="stand"
d.bottom.oil,d.bottom.coolant=4,77
draw()
pickup()
place(target("petcock"),"Below coolant")
use("petcock")
assert(d.fluid057.pool.c==77)
draw();assert(S.maintenanceTargets.petcock and d.bottom.petcockOpen)
use("petcock")
draw();assert(not S.maintenanceTargets.petcock,"empty block has no radiator drain")
plug()
assert(shown("spill0701fluid057PoolAmber") and d.fluid057.pool.q==0)
wipe()
assert(not shown("spill0701fluid057PoolAmber"))
assert(A.valid(d))
print("PASS hand placement, rotated car, stand, oil and coolant hit/miss, metal and sheen, cleanup, G return")
""")
