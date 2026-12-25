"""Vehicle telemetry must not rewind the active pour. Check both fluids."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
base=Path('mod/lua/ge/extensions/shadetree')
src=(base/'workshop.lua').read_text(encoding='utf8')
l=LuaRuntime()
l.execute("""
vec3=function() return {} end
local fluids=dofile('mod/lua/ge/extensions/shadetree/maintenance.lua')
local M,activeId,S,record,reading,dirty,showVitals={},7
"""+src[src.index("function M.vitals("):src.index("local shell\n")]+"""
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
""")
print("PASS 128 stale vehicle readings during coolant and oil fills, wear updates and normal reporting restored")
