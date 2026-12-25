"""Vic's filter service with a fitted battery, then an empty battery tray."""
from pathlib import Path
src=Path('tests/dipstick130.py').read_text()
header=src.split('exec(setup)')[0]
exec(header)
setup=setup.replace('battery130 tools1000','battery130 tools1000 parts120')
exec(setup)
fixture=Path('tests/dipstick130.py').read_text().split('exec(setup)')[1].split('vm.execute("""')[1].split('local n=0')[0]
vm.execute(fixture+"""
local function focus(id)
 draw()
 local t=assert(S.maintenanceTargets[id] or S.serviceTargets[id],id)
 local v=S.mount+S.rot*vec3(1.01,.25,.55)
 for _,shift in ipairs({-.008,0,.008}) do
  eye=v;f=(t+S.rot*vec3(0,shift,0)-eye):normalized()
  if not S.grip10 then
   local h=D.pick(S,eye,f)
   assert(h and h.id==id,id.." got "..tostring(h and h.id))
  end
 end
 f=(t-eye):normalized()
end
local function use(id)
 focus(id)
 local ok,msg=B.act(S,"use",0,aim)
 assert(ok,msg)
 draw()
end
local function park(x,y)
 local id=assert(S.grip10)
 point(S.centre+S.rot*vec3(x,y,0),.17,-.39,1.40)
 local ok,msg=B.act(S,"use",0,aim)
 assert(ok and not S.grip10,msg)
 draw()
 return id
end
local function get(id)
 local a=d.bay1000.items[id]
 point(S.centre+S.rot*vec3(a.x,a.y,a.z+a.h*.5),.17,-.39,1.26)
 assert(B.act(S,"use",0,aim) and S.grip10==id)
end
for _,absent in ipairs({false,true}) do
 S.data=assert(shadetree_scenarios.build(8));d=S.data;S.bare10=true
 B.prepare(d)
 assert(d.systems.clog==92)
 if absent then
  use("ground");use("positive")
  assert(S.bare10) -- tray released by disconnecting both leads
  use("battery")
  park(-1.97,1.6)
  assert(d.systems.fitted.battery==0)
 end
 for i,row in ipairs(shadetree_systems.rows(d)) do
  if row.name=="Replacement element" then assert(shadetree_systems.buy(d,i)) end
 end
 assert(d.systems.element)
 focus("fuelFilter")
 assert(not B.act(S,"use",0,aim)) -- inlet still clipped
 use("feed")
 assert(not d.systems.links.feed)
 assert((p.maintenance_feedFree130-S.mount):length()<.001)
 use("fuelFilter")
 assert(d.systems.fitted.fuelFilter==0 and S.grip10)
 local k=park(-1.97,.56)
 assert((p.maintenance_filterMount130-S.maintenanceTargets.fuelFilter):length()<.001)
 if absent then
  local cup=assert(S.filterCup130)
  point(cup,.63,-.09,.49)
  assert(D.pick(S,eye,f).id=="fuelFilter" and B.act(S,"use",0,aim))
  draw()
 else use("fuelFilter") end
 assert(not d.systems.element and d.systems.clog==0)
 get(k)
 use("fuelFilter")
 if absent then
  local tip=assert(S.feedTip130)
  point(tip,.68,.07,.57)
  assert(D.pick(S,eye,f).id=="feed" and B.act(S,"use",0,aim))
  draw()
 else use("feed") end
 assert(d.systems.clog==0 and d.systems.fitted.fuelFilter==1 and d.systems.links.feed)
 assert(d.systems.fitted.battery==(absent and 0 or 1) and d.systems.links.ground==not absent)
 assert(A.valid(d) and not S.inspect105)
end
print("PASS Vic's fuel inlet, loose filter, new element fitted at empty mount and reassembly with and without battery")
""")
