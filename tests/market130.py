"""Paid order, controller quote, new lab, save and load against workshop entry points."""
from pathlib import Path
import json
code=Path('tests/market120.py').read_text(encoding='utf-8-sig')
exec(code.split('for _,mesh in ipairs')[0].replace('race120 street120','race120 street120 turbo130 lab130 racing')+'''
assert(not s.inspect105)
for _,r in ipairs(shadetree_turbo130.items) do order(r[1]) end
assert(W.computer('app',62))
assert(c.lab130.engine[1] and #c.lab130.engine[1].points>10)
assert(W.cancel800() and c.app==0 and not c.lab130)
assert(W.computer('app',8) and #c.awards130==8)
assert(W.computer('pinSlip',1))
assert(not shadetree_racing.pinned130(d))
assert(W.cancel800())
market130=reload_save(c)
print("PASS turbo deliveries, saved projects, laboratory route and milestones")
""")''')
vm.globals().car=vm.table_from(json.loads(Path('tests/fixtureTurbo130.json').read_text()),recursive=True)
vm.execute("""
local W=shadetree_workshop
local s={data=car,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
W.fixture(s)
assert(W.computer("open") and W.computer("app",60))
local c=s.computer
local function change(name,sign)
 for i,r in ipairs(c.market) do
  if r.name==name then
   local id=c.marketVersion*1000+i
   local old=shadetree_turbo130.target(car)
   assert(W.computer("order",id))
   assert(shadetree_turbo130.target(car)==old+sign,c.message)
   assert(not W.computer("order",id))
   return
  end
 end
 error(name)
end
change("Raise boost",1)
change("Lower boost",-1)
assert(W.computer("app",62))
local t=c.lab130.engine[1].points[15]
assert(t.boost>1 and t.psi>45 and t.afr)
print("PASS installed controller, pressure changes and stale quotes")
""")
