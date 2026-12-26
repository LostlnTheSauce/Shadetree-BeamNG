"""Offline drive, pressure line and save checks using production Lua and BeamNG math."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
for k in "parts120 installed finish delivery170".split():
    vm.globals()["shadetree_"+k]=vm.execute(Path("mod/lua/ge/extensions/shadetree",k+".lua").read_text(encoding="utf8"))
vm.execute("""
local A,P,B,X,I=shadetree_assembly,shadetree_parts120,shadetree_bay1000,shadetree_accessories,shadetree_installed
local function charge(d)
 local fields={}
 for n in shadetree_systems.packet(d):gmatch("[%d%.]+") do fields[#fields+1]=tonumber(n) end
 return fields[4]
end
local d=A.new()
B.prepare(d,true)
assert(X.belted230(d) and not d.bay1000.items.unit_auxBelt and charge(d)==1)
local old=reload_save(d)
old.top.belt=false
B.prepare(old)
assert(old.aux.belt230==false and old.bay1000.items.unit_auxBelt)
old.top.belt=true
B.prepare(old)
assert(old.bay1000.items.unit_auxBelt and not X.belted230(old))
assert(not next(old.delivery170.orders))
assert(A.valid(old))
assert(X.action(d,4))
local S={data=d,rear1000=true,loft130=true,centre=vec3(0,0,0),rot=quatFromEuler(0,0,.7),pos={},mount=vec3(0,0,1),objects={},bench=vec3(0,0,.9),standStage="vehicle",service=true}
local function draw()
 S.serviceTargets={}
 X.position(S,S.rot,function()end,function(x,y,z)return S.mount+S.rot*vec3(x,y,z)end,vec3(0,0,-50))
end
local function fit(id)
 draw()
 local o=d.bay1000.items[S.grip10]
 local p=S.serviceTargets[id]
 local eye=S.mount+S.rot*vec3(-.49,.75,.42)
 local x,why,row=P.target(S,o,eye,(p-eye):normalized())
 assert(x and not why and row.id==id)
 assert(P.fit(S,row))
 assert(not S.grip10)
end
for _,inspect in ipairs({false,true}) do
 S.inspect105=inspect
 for i=1,2 do
  d.aux.fitted.pulley=i
  B.prepare(d,true)
  assert(X.belted230(d))
  assert(not shadetree_top.act(d,"belt",0))
  assert(not P.act(S,"service","auxpulley",0))
  local front=shadetree_front1100
  assert(not P.act(S,"service","auxbelt230",0))
  for n=1,3 do assert(front.turn(d,"frontAlt1",-1));assert(front.turn(d,"frontAlt2",-1)) end
  assert(P.act(S,"service","auxbelt230",0))
  local m=I.selection(d)
  assert(m.belt and not m.auxBelt and not m.auxSportBelt and charge(d)==0)
  assert(S.grip10=="unit_auxBelt")
  assert(A.valid(d));d=reload_save(d);S.data=d
  fit("auxbelt230")
  for n=1,3 do assert(front.turn(d,"frontAlt2",1));assert(front.turn(d,"frontAlt1",1)) end
  m=I.selection(d)
  assert(m.belt and m[i==1 and "auxBelt" or "auxSportBelt"] and charge(d)==1)
  assert(not P.act(S,"service","auxline230",0))
  assert(d.links.pump and d.links.fuel)
  assert(A.connect(d,"fuel"))
  assert(not P.act(S,"service","auxline230",0) and not S.grip10 and d.links.pump)
  assert(A.valid(d));d=reload_save(d);S.data=d
  -- The line leaves and returns with the pump.
  d.aux.fitted.pump=0;shadetree_accessories.line117(d);assert(not d.links.pump and not A.connect(d,"fuel"))
  -- A 1.1.6 save can still hold the loose part, on the tray or in hand.
  d.bay1000.items.unit_auxLine230=shadetree_bay1000.item120("feed105","Curved fuel line")
  d.bay1000.items.unit_auxLine230.sku120="auxLine230"
  d.aux.fitted.pump=1;assert(P.valid(d) and A.valid(d),"old loose line")
  S.grip10="unit_auxLine230";assert(P.reconcile(d,S))
  assert(d.links.pump and not d.links.fuel and not d.bay1000.items.unit_auxLine230 and not S.grip10)
  assert(P.valid(d) and P.reconcile(d,S) and not d.bay1000.items.unit_auxLine230)
  assert(A.connect(d,"fuel"))
  assert(A.valid(d))
 end
end
print("PASS old complete and incomplete engines, stock and sport drive visibility, charging, loose line interlocks and save reloads")
""")
