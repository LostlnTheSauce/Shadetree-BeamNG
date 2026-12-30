"""Vehicle telemetry must not rewind the active pour. Check both fluids."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
base=Path('mod/lua/ge/extensions/shadetree')
src=(base/'workshop.lua').read_text(encoding='utf8')
l=LuaRuntime()
l.execute("""
vec3=function() return {} end;shadetree_assembly={holds118=function() return 100,0,0 end}
local fluids=dofile('mod/lua/ge/extensions/shadetree/maintenance.lua')
local M,activeId,S,record,reading,dirty,showVitals={},7
"""+src[src.index("local meter140="):src.index("local function clearMeter")]+src[src.index("function M.vitals("):src.index("local shell\n")]+"""
for _,key in ipairs({"oil","coolant"}) do
 local b={oil=0,coolant=0,wear=0}
 local m={held=key,pouring=0}
 record={serial=23,service={stage="vehicle"},bottom=b}
 S={data=record,fluids1000=m}
 for i=1,64 do
  M.vitals(7,23,0,0,50,50,0,0,i*.001)
  S.maintenance=m
  fluids.advance(S,.05)
  S.maintenance=nil
  assert(math.abs(b[key]-i/64*(key=="oil" and 5 or 100))<1e-6)
  assert(b.wear==i*.001)
 end
 assert(not m.pouring and m.held==key)
 M.vitals(7,23,0,0,50,50,4.7,94,.1)
 assert(b.oil==4.7 and b.coolant==94 and b.wear==.1)
end
-- Loose intake bolts hold 75. The parked car still says 84, over and over.
A={holds118=function() return hold,.4 end}
local b={oil=5,coolant=84,wear=0};record.bottom=b;S={data=record}
local poured=0
hold=75
for i=1,50 do
 local was=b.coolant
 b.coolant=math.min(b.coolant,hold);poured=poured+was-b.coolant
 M.vitals(7,23,0,0,50,50,5,84,0)
end
assert(b.coolant==75 and poured==9,"coolant ran out "..poured)
-- The car catches up, then loses more. Tight again, its word counts.
M.vitals(7,23,0,0,50,50,5,70,0);assert(b.coolant==70)
hold=100;M.vitals(7,23,0,0,50,50,5,84,0);assert(b.coolant==84)
""")
print("PASS 128 stale vehicle readings during coolant and oil fills, wear updates and normal reporting restored, one spill from a loose seam")
