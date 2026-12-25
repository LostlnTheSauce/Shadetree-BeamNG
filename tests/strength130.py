"""Cumulative torque damage is preserved when a short block is swapped."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
L=LuaRuntime()
L.globals().carb=L.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text())
L.execute("""
local e={maxTorqueRating=550,overTorqueDamage=45}
carb.rating130(e,1,8)
assert(e.maxTorqueRating==550)
carb.rating130(e,2,4)
assert(e.maxTorqueRating==550)
for i=1,10 do carb.rating130(e,2,0) end
assert(e.maxTorqueRating==770 and e.overTorqueDamage==45)
carb.rating130(e,1,8)
assert(e.maxTorqueRating==550 and e.overTorqueDamage==45)
carb.rating130(e,2,0)
local u={maxTorqueRating=940}
carb.rating130(u,3,0)
assert(e.maxTorqueRating==550 and u.maxTorqueRating==940)
u.maxTorqueRating=900
carb.restoreRating130()
assert(u.maxTorqueRating==900)
local ignored={maxTorqueRating=-1}
carb.rating130(ignored,4,0)
assert(ignored.maxTorqueRating==-1)
carb.rating130(e,2,0)
carb.rating130(e,nil,nil)
assert(e.maxTorqueRating==550)
""")
print("PASS original, balanced forged, back to cast, scoped release, native limits and persistent damage")

