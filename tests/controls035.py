"""Drive the workshop control path in memory with stubbed rendering and persistence."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json
vm = LuaRuntime()
source=Path("mod/lua/ge/extensions/shadetree")
vm.execute("function vec3(...) return {...} end")
for name in ("hands","parts","top","bottom","fleet","assembly","handling"):
    vm.globals()["shadetree_"+name]=vm.execute((source/(name+".lua")).read_text(encoding="utf8"))
bindings=json.loads((source.parent/"core/input/actions/shadetree_grant.json").read_text())
assert "releaseUse" in bindings["stg353_use"]["onUp"]
vm.execute((source/"workshop.lua").read_text(encoding="utf8").rsplit("return M",1)[0]+"""
local d=A.new()
S={centre={},data=d,transfer={stage="stand"}}
d.service.stage="stand"
activeId,record=9,d
d.bottom.coolant=100
M.vitals(9,d.serial,0,0,70,70,0,0,50)
assert(d.bottom.coolant==100 and d.bottom.oil==5 and d.bottom.wear==0)
d.service.stage="vehicle"
M.vitals(9,d.serial,0,0,70,70,5,99,0)
assert(d.bottom.coolant==99)
d.service.stage="stand"
shadetree_stand={rotate=function(s,n) d.service.index=(d.service.index+n)%8;return true end}
position=function() end
save=function() return true end
vehicle=function() return true end
note=function() end
assert(control(24) and d.service.index==4)
assert(M.flip() and d.service.index==0)
S.flipDelay=.52
M.releaseUse()
assert(not S.flipDelay)
assert(control(4))
local H=shadetree_handling
H.act=function() end
local a="rail"
aim=function() return a,1 end
for _,k in ipairs({"base","lid","nut","filter","carb"}) do d.loc[k]=10 end
local home=d.loc.ratchet
assert(act(nil,nil,0) and S.hand=="ratchet" and d.socket==3)
assert(act(nil,nil,-1) and d.rail[1]==2)
assert(act(nil,nil,1) and d.rail[1]==3)
assert(H.ratchet(S) and not S.hand and d.loc.ratchet==home)
d.loc.carb=0
a="bolt"
assert(act(nil,nil,0) and S.hand=="ratchet" and d.socket==2)
assert(act(nil,nil,-1) and d.bolts[1]==2)
assert(H.ratchet(S) and d.loc.ratchet==home)
print("PASS stand flip, key release, 9/16 rail and 1/2 carb socket pickup, turns and stow")
""")
