"""Upgrade seats, controller, save round trips, loose stock parts and physical removal."""
import sweep121
from pathlib import Path
vm=sweep121.fixture(None)
vm.execute("""
assert(not S.inspect105)
d.business.cash=5000
local before=E.packet(d)
local baseline=D.pull(d).peakHP
local function check()
 d=reload_save(d)
 S.data=d
 assert(A.valid(d) and B.valid(d) and C.valid(d) and P.valid(d) and Y.valid(d))
end
assert(E.buy(d,8))
assert(E.buy(d,9))
local rad
for i,r in ipairs(Y.rows(d)) do if r.mesh=="m4radiator4" then rad=i end end
assert(Y.buy(d,rad))
assert(d.business.cash==5000-389-499-545)
assert(not E.buy(d,9))
assert(Y.rows(d)[1].price==275)
assert(d.systems.fitted.radiator==1 and before==E.packet(d) and baseline==D.pull(d).peakHP)
check()
local function position()
 S.serviceTargets={}
 S.service=true
 local drawn={}
 local function part(id,m,p) drawn[id]=p end
 local hidden=vec3(0,0,-100)
 E.position120(S,Q,part,function(...) return S.mount+vec3(...) end,hidden)
 P.efiHardware(S,Q,part,hidden)
 S.service=false
 return drawn
end
local function fit(key,slot,expect)
 S.grip10="unit_"..key
 position()
 look(S.serviceTargets[slot])
 local ok,msg=B.act(S,"use",0)
 if expect==false then assert(not ok and S.grip10);S.grip10=nil;return end
 assert(ok,msg)
 assert(not S.grip10 and not d.bay1000.items["unit_"..key])
end
fit("efiRacePump","efiPump",false)
assert(Y.act(d,"feed",0))
for _,k in ipairs({"fuel","pump"}) do assert(A.connect(d,k)) end
for i=1,3 do assert(P.turn(d,"fixefiPump1",-1)) end
local ok,why=P.act(S,"service","efiPump",0)
assert(not ok and why:find("1 bolt still attached"),why)
for i=1,3 do assert(P.turn(d,"fixefiPump2",-1)) end
assert(P.act(S,"service","efiPump",0) and S.grip10=="unit_efiPump")
S.grip10=nil
fit("efiRacePump","efiPump")
assert(P.fault(d))
check()
local drawn=position()
assert(drawn.fixefiPump1.z>0 and drawn.fixefiPump2.z>0)
unbolt("efiPump",1)
assert(not P.fault(d))
assert(Y.act(d,"feed",0))
for _,k in ipairs({"pump","fuel"}) do assert(A.connect(d,k)) end
assert(E.feed(d) and not E.fault(d))
local function read()
 local ecu=assert(require("stgEfi120").decode(E.packet(d):sub(2,-2)))
 return ecu.a[20],ecu.a[21]
end
assert(read()==1 and select(2,read())==0)
assert(P.act(S,"service","efiHarness",0))
assert(E.fault(d) and E.packet(d)=="nil")
S.grip10=nil
fit("efiRacePack","efiHarness")
check()
assert(E.view(d).racePack and E.view(d).racePump and not E.fault(d))
assert(read()==1 and select(2,read())==1)
local mesh=shadetree_installed.selection(d)
assert(mesh.efiRacePack120 and mesh.efiRacePump120 and not mesh.efiHarness120 and not mesh.efiPump120)
assert(E.adjust(d,"setup"))
assert(D.pull(d).peakHP==baseline)
local bad=reload_save(d)
bad.catalog900.efi.on.efiPump=true
assert(not E.valid(bad.catalog900.efi))
local direct=shadetree_direct1000
S.standStage="vehicle";S.pos.quad=S.mount
assert(direct.prepare(S))
local function spawn(k,m) S.objects[k]=m end
local function move() end
shadetree_service.position(S,spawn,move,Q)
shadetree_maintenance.position(S,spawn,move,Q)
direct.finish(S)
for _,id in ipairs({"efiPump","fixefiPump1","fixefiPump2","efiHarness"}) do
 for _,off in ipairs({0,-.006,.006}) do
  look(S.serviceTargets[id]+vec3(off,0,0))
  local h=direct.pick(S,eye,f)
  assert(h and h.id==id,id.." covered by "..tostring(h and h.id))
 end
end
assert(not P.act(S,"maintenance","radiator",0))
for _,k in ipairs({"lowerHose","upperHose"}) do assert(Y.act(d,k,0)) end
assert(P.act(S,"maintenance","radiator",0))
assert(d.bottom.coolant==0)
S.grip10="unit_m4radiator4"
look(S.maintenanceTargets.radiator)
assert(B.act(S,"use",0))
for _,k in ipairs({"lowerHose","upperHose"}) do assert(Y.act(d,k,0)) end
assert(d.systems.fitted.radiator==4 and d.bottom.coolant==0)
check()
assert(shadetree_installed.selection(d).m4radiator4)
assert(d.bay1000.items.unit_m4radiator1 and d.bay1000.items.unit_efiHarness and d.bay1000.items.unit_efiPump)
print("PASS purchases, swaps, bolts, inspection-off rays, refill, reloads and NA parity")
""")
