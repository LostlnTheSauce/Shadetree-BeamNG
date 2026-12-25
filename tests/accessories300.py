"""Physical service and exhaust swaps on a simulated upright stand."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from xml.etree import ElementTree as ET
import json

lua=LuaRuntime()
# Share the mock vectors, static raycast and quaternion operators from surgery.
mock=Path('tests/surgery11.py').read_text().split('"""')[3]
lua.execute(mock)
folder=Path('mod/lua/ge/extensions/shadetree')
for mod in ('hands','parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','desktop','service','surgery','accessories'):
    lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text(encoding="utf8"))
lua.execute("""
local A,H,V,T=shadetree_assembly,shadetree_accessories,shadetree_service,shadetree_top
local d=A.new()
local F=shadetree_fleet
local s=d.service
local p={d=d,i=1,tab=12}
assert(A.valid(d) and not d.aux and H.trim(d,5000)==0)
assert(not A.serviceAction(d,"auxfan",0))
assert(shadetree_desktop.command(p,"use"))
local cash=d.business.cash
d.business.cash=1
assert(not H.action(d,2) and not d.aux and d.business.cash==1)
d.business.cash=cash
local function buy(i)
 local D=shadetree_desktop
 assert(D.command(p,'tab',19))
 assert(D.command(p,'row',i))
 assert(D.payload(p).rows[i].mesh==H.rows(d)[i].mesh)
 assert(D.command(p,'use'),p.message)
 assert(A.valid(d))
end
assert(#H.rows(d)==11)
buy(2);buy(2)
assert(d.business.cash==cash-435 and #d.business.journal==1)
assert(H.trim(d,5000)==0)
s.stage="stand";s.mounts={0,0};d.links.fuel=false
for k in pairs(s.links) do s.links[k]=false end
local S={objects={},data=d,service=true,surgery=true,rot=quatFromEuler(0,0,0),mount=vec3(0,0,1),bench=vec3(0,0,1),centre=vec3(1,1,1)}
local function spawn(k,m) assert(not S.objects[k]);S.objects[k]=true end
local function move(k,v,q) assert(S.objects[k]);S.objects[k]=v end
local function scene()
 local q=quatFromEuler(0,s.index*math.pi/4,0)
 V.position(S,spawn,move,q)
 shadetree_surgery.position(S,spawn,move,q)
end
local function show(k) return S.objects[k] and S.objects[k].z>-2 end
scene()
assert(show("top_auxIron1") and show("top_auxIron2"))
assert(math.abs(S.objects.top_belt.y+.04-S.objects.top_balancer.y-.04)<.001)
assert(math.abs(S.objects.svc_auxPulley.y-.014-S.objects.svc_auxAlternator.y-.001)<.001)
local base=shadetree_dyno.pull(d)
local function header(i)
 local id="exhaust"..i
 assert(T.act(d,id,0));H.exhaust(d,id);scene()
 assert(not d.top.exhaust[i] and not show("top_auxIron"..i))
 assert(T.act(d,id,0));assert(H.exhaust(d,id));scene()
 assert(show("top_auxLong"..i) and A.valid(d))
end
header(1)
local half=H.trim(d,5500)
assert(half>0 and H.trim(d,2000)<0 and show("top_auxIron2"))
header(2)
assert(H.trim(d,5500)==2*half)
assert(shadetree_dyno.pull(d).peakHP>base.peakHP)
local function test(k,stock,replacement)
 local id="aux"..k
 local pos=S.serviceTargets[id]
 local f=vec3(.39,-.54,-.75):normalized()
 assert(V.target(S,pos-f*.75,f)==id)
 assert(V.label(S,id):match("remove"))
 assert(show("svc_"..stock) and not A.serviceAction(d,id,1))
 assert(A.serviceAction(d,id,0))
 scene()
 assert(A.valid(d) and A.testFault(d) and not show("svc_"..stock))
 assert(V.label(S,id):match("refit"))
 assert(A.serviceAction(d,id,0))
 scene()
 assert(A.valid(d) and not A.testFault(d) and show("svc_"..replacement))
end
buy(3);buy(4);buy(5)
test("fan","auxFan","auxClutch")
test("pulley","auxPulley","auxRace")
test("pump","auxPump","auxFuel")
test("starter","auxStarter","auxStarter")
test("alt","auxAlternator","auxAlternator")
assert(show("svc_auxSportBelt") and not show("svc_auxBelt"))
assert(T.act(d,"belt",0));scene();assert(not show("svc_auxSportBelt"))
assert(T.act(d,"pump",0));scene()
assert(not show("svc_auxClutch") and not A.serviceAction(d,"auxfan",0))
assert(T.act(d,"pump",0));assert(T.act(d,"belt",0));scene()
assert(show("svc_auxClutch"))
for i=1,7 do
 s.index=i;scene()
 assert(S.serviceTargets.auxfan and show("svc_auxClutch"))
end
s.index=0
assert(F.buy(d,4));assert(F.swap(d,1))
assert(not d.aux and H.trim(d,5500)==0)
assert(F.swap(d,1));assert(d.aux.fitted.fan==2 and H.trim(d,5500)>2*half)
assert(F.buy(d,1));assert(F.swap(d,2))
assert(H.fault(d)=="Starter missing")
S.data=d;scene()
assert(not show("svc_auxStarter") and not show("svc_auxClutch") and not S.serviceTargets.auxfan)
for _,k in ipairs({"starter","alt","pump"}) do assert(A.serviceAction(d,"aux"..k,0)) end
scene();assert(show("svc_auxStarter") and A.valid(d))
assert(F.swap(d,2))
S.data=d;scene()
d.service.stage="vehicle";scene()
assert(not show("svc_auxStarter") and not show("svc_auxClutch") and not show("top_auxLong1"))
assert(not S.serviceTargets.auxalt and not A.serviceAction(d,"auxstarter",0))
d.service.stage="stand";scene()
assert(show("svc_auxStarter") and show("svc_auxClutch") and show("top_auxLong1"))
d.aux.paid.auxClutch=nil
assert(not A.valid(d))
""")
base=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((base/'main.materials.json').read_text())
rows=lua.eval("shadetree_accessories.rows(shadetree_assembly.new())")
for mesh in [row.mesh for row in rows.values()]+["auxBelt","auxSportBelt","auxLongLeft","auxShortLeft","auxIronLeft"]:
    tree=ET.parse(base/('stg_'+mesh+'.dae'))
    assert tree.findall('.//{*}triangles')
    for tri in tree.findall('.//{*}triangles'):
        assert tri.get('material') in materials
print("Accessories: conversions, purchases, staging, engine faults, project storage, rotation, targeting and 16 meshes passed")
