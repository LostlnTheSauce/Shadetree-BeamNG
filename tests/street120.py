"""Offline bolt-on installation and reversion on a 4V 353, including native selection."""
from pathlib import Path

# Use the same in-memory wallet, JSON transport and synthetic camera as tests/efi120.py.
exec(Path("tests/efi120.py").read_text(encoding="utf-8").split('vm.execute("""')[0])
vm.globals().shadetree_street120=vm.execute(Path("mod/lua/ge/extensions/shadetree/street120.lua").read_text(encoding="utf8"))
vm.execute("""
A,M,P,B,D,C=shadetree_assembly,shadetree_street120,shadetree_parts120,shadetree_bay1000,shadetree_dyno,shadetree_catalog900
d=assert(A.new())
assert(not M.fit120(d,{id="streetSpacer"},true))
d.loc.iron,d.loc.dual,d.loc.carb,d.loc.quad=8,0,9,0
d.tune=shadetree_tune.new()
assert(A.valid(d))
local baseline=D.pull(d).peakHP
local wallet=shadetree_business.ensure(d)
wallet.economy=true
local cash=wallet.cash
for i,row in ipairs(M.rows(d)) do
 cash=cash-row.price
 assert(M.buy(d,i))
 assert(not M.buy(d,i))
 assert(wallet.cash==cash)
 assert(A.valid(d) and B.valid(d))
end
assert(M.variant(d)==1 and M.rise(d)==0 and not M.coil(d) and D.pull(d).peakHP==baseline)
S={data=d,objects={},rot=Q,centre=vec3(0,0,0),mount=vec3(0,0,1),bench=vec3(2,1,.85),pos={},rear1000=true}
local function save()
 d=reload_save(d);S.data=d
 assert(A.valid(d) and B.valid(d))
end
local function lift(k,slot)
 assert(A.lift(d,k))
 d.loc[k]=slot
end
local function fitPart(id)
 S.grip10="unit_"..id
 S.serviceTargets={}
 M.position120(S,Q,function() end,function(...)return S.mount+vec3(...) end,vec3(0,0,-30))
 look(assert(S.serviceTargets[id]))
 assert(B.act(S,"use",0))
 assert(not S.grip10)
 save()
end
local function element(n)
 lift("filter",4)
 for id,o in pairs(d.bay1000.items) do
  if o.key=="filter" and o.info.variant==n then S.grip10=id end
 end
 assert(S.grip10)
 look(S.mount)
 assert(B.act(S,"use",0))
 save()
 assert(M.variant(d)==n)
end
assert(not M.fit120(d,{id="streetCoil"},true))
assert(not M.fit120(d,{id="streetSpacer"},true))
assert(A.sparkAction(d,"coil",0) and A.sparkStatus(d)==8)
fitPart("streetCoil")
assert(A.sparkStatus(d)==0 and not A.sparkAction(d,"coil",0))
assert(shadetree_installed.selection(d).coil120)
print("coil baseline hp, high energy hp, DCR",baseline,D.pull(d).peakHP,shadetree_tune.report(d).dcr)
assert(D.pull(d).peakHP==baseline)
local stressed=shadetree_tune.report(d);stressed.dcr=8.5
assert(M.trim(d,stressed,2200)==0 and M.trim(d,stressed,5500)>0)
assert(P.act(S,"service","streetCoil",0))
S.grip10=nil
assert(A.sparkAction(d,"coil",0))
assert(not M.coil(d))
for _=1,3 do assert(A.turn(d,0,-1)) end
lift("nut",1);lift("lid",3)
S.pos.filter=S.bench
element(2)
assert(shadetree_installed.selection(d).element120)
local street=D.pull(d).peakHP
element(3)
local race=D.pull(d).peakHP
assert(race>street and street>baseline)
element(1)
assert(D.pull(d).peakHP==baseline)
element(3)
lift("filter",4);lift("base",5)
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k)) end
for i=1,4 do for _=1,3 do assert(A.turn(d,i,-1,"1/2")) end end
lift("quad",6)
for i=1,8 do for _=1,3 do assert(A.turnRail(d,i,-1,"9/16")) end end
fitPart("streetSpacer")
assert(M.rise(d)==.019 and not A.lift(d,"dual"))
d.loc.quad=-1
assert(A.fit(d,"quad"))
assert(not P.act(S,"service","streetSpacer",0))
for i=1,4 do for _=1,3 do assert(A.turn(d,i,1,"1/2")) end end
d.loc.base=-1;assert(A.fit(d,"base"))
d.loc.filter=-1;assert(A.fit(d,"filter"))
save()
local spec=C.spec(d)
assert(math.abs(spec.height-(4.2+.019/.0254))<1e-6)
local t=shadetree_tune.report(d)
assert(M.trim(d,t,2000)<0 and M.trim(d,t,5700)>0)
local visible=shadetree_installed.selection(d)
assert(visible.spacer120 and visible.rise120quad and visible.rise120elementRace120)
local blocked,reason=shadetree_bundle1000.remove(d)
assert(not blocked and reason:find("thermostat"))
assert(shadetree_systems.act(d,"upperHose",0))
local function neck(delta)
 for i=1,2 do
  for n=1,3 do assert(P.turn(d,"fixthermostat"..i,delta)) end
 end
end
neck(-1)
assert(P.act(S,"maintenance","thermostat",0))
local held=assert(S.grip10)
S.grip10=nil
local bundle=assert(shadetree_bundle1000.remove(d))
assert(M.rise(d)==0 and bundle.spacer and bundle.element==3)
local models=shadetree_bundle1000.models(bundle)
assert(models[#models].model=="spacer120")
assert(shadetree_bundle1000.install(d,bundle))
assert(M.rise(d)==.019 and M.variant(d)==3)
S.grip10=held
shadetree_maintenance.position(S,function(k,m) S.objects[k]=m end,function() end,Q)
local outlet=assert(S.maintenanceTargets.thermostat)
local _,why,row=P.target(S,d.bay1000.items[held],outlet+vec3(0,0,.5),vec3(0,0,-1))
assert(row and not why and P.fit(S,row))
neck(1)
assert(shadetree_systems.act(d,"upperHose",0))
assert(not S.grip10 and d.systems.links.upperHose)
save()
print(string.format("Element comparisons at peak engine HP, stock %.3f / cotton %.3f / race %.3f",baseline,street,race))
print("Coil swap, stack order, spacer height, RPM trade-off, bundle, saves and reversion passed")
""")
