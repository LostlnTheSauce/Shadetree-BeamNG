"""Paid order, controller quote, new lab, save and load against workshop entry points."""
from pathlib import Path
import json
code=Path('tests/market120.py').read_text(encoding='utf-8-sig')
exec(code.split('for _,mesh in ipairs')[0].replace('race120 street120','race120 street120 turbo130 lab130 racing')+'''
assert(not s.inspect105)
for _,r in ipairs(shadetree_turbo130.items) do order(r[1]) end
assert(W.computer('app',8) and c.page184=="racing")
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
local buy=dofile("tests/buy184.lua")
local c=s.computer
local cash=shadetree_business.ensure(car);cash.economy=true;cash.cash=9000
local fresh=car.catalog900.turbo;fresh.owned.turbo88130=nil;car.bay1000.items.unit_turbo88130=nil
for _,o in ipairs(car.delivery170 and car.delivery170.orders or {}) do for i=#o.pieces,1,-1 do if o.pieces[i].sku=="turbo88130" then table.remove(o.pieces,i) end end end
assert(W.computer("page184","parts"))
-- Boost is no longer bought or set at the laptop, only at the box.
for i,r in ipairs(c.market) do
 assert(not r.name:lower():find("boost$"),r.name)
 if r.kit186 and r.price then
  local id=c.marketVersion*1000+i
  assert(buy(W,id),c.message);assert(cash.cash==9000-r.price);assert(not buy(W,id));break
 end
end
local old=shadetree_turbo130.target(car)
assert(shadetree_parts120.act(s,"service","turboDial130",1) and shadetree_turbo130.target(car)==old+1)
assert(shadetree_parts120.act(s,"service","turboDial130",-1) and shadetree_turbo130.target(car)==old)
local t=shadetree_lab130.view(car).engine[1].points[15]
assert(t.boost>1 and t.psi>45 and t.afr)
print("PASS installed controller, knob and stale quotes")
""")
