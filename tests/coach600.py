"""Exercise the production laptop, physical coachwork actions and project records."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','tools1000','ownership600','scenarios','service600','clock600'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,C,O,T=shadetree_assembly,shadetree_coach600,shadetree_ownership600,shadetree_clock600
local d=A.new()
shadetree_business.ensure(d).economy=false
local S={id=1,data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={},bayScan=500,bayData=d}
core_vehicle_manager={getVehicleData=function() return {config={partsTree={}}} end}
local function tick()
 S.bayScan=500
 C.position(S,{},function(k)S.objects[k]=true end,function()end)
 assert(A.valid(d),"save validation")
end
local function hit(k,delta)
 tick()
 local e,f=look(assert(S.coachTargets[k],"missing "..k))
 if k:match("^seat") or k:match("^pin120_seat") or k:match("^pin120_") and (k:find("interior") or k:find("steer") or k:find("cluster")) then
  local p=S.coachTargets[k]
  e=vec3(p.x<0 and -.72 or .72,-.21,1.18)
  f=(p-e):normalized()
 end
 local ok,msg=C.act(S,e,f,delta or 0)
 assert(ok,k.." "..tostring(msg))
 assert(A.valid(d),k)
end
for i=1,5 do assert(#C.rows(d,i)>0) end
for i,it in ipairs(C.items) do if it.price>0 then assert(C.buy(d,i,1)) end end
local a=d.vehicle600
assert(#a.orders>5)
assert(T.buy(d,5))
assert(C.toggle(S))
hit("parcel")
assert(#a.orders==0)
local function turn(k,delta)
 local i=1
 while C.spec120("pin120_"..k..i) do
  local id="pin120_"..k..i
  assert(shadetree_tools1000.select(d,C.spec120(id).size=="flat" and "flat" or "combo",C.spec120(id).size))
  for j=1,C.spec120(id).size=="flat" and 3 or 6 do hit(id,delta) end
  i=i+1
 end
end
for i,it in ipairs(C.items) do if it.sku=="cluster1" then a.choice[it.key],a.mode,a.locate,a.rack500=it.id,1,it.key,it.sku end end
hit("rack6_cluster");hit("cluster");turn("cluster",1)
turn("hood",-1);hit("hood");hit("store120");hit("rack6_hood",1);hit("rack6_hood");hit("hood");turn("hood",1)
assert(a.panels.hood==2)
assert(a.panels.cluster==1 and a.panels.hood>0)
for i=1,5 do assert(C.buy(d,i,2)) end
hit("fender_L")
assert(C.buy(d,6,2))
hit("bench");hit("bench");hit("bench")
assert(a.sprayed.tint==4)
local cfg={partsTree={children={{id="paint_design"},{id="barstow_hood"},{id="stg6cluster"}}},paints={{baseColor={1,0,0}},{baseColor={0,0,1}}}}
assert(C.configure(cfg,d))
assert(C.find(cfg.partsTree,"paint_design").chosenPartName=="stg6match4")
assert(C.find(cfg.partsTree,"stg6cluster").chosenPartName=="stg6cluster")
assert(not C.configure(cfg,d))
assert(O.buy(d,11,1));assert(O.buy(d,11,1));assert(O.buy(d,10,1))
assert(O.buy(d,2,2))
assert(d.vehicle600.bare and d.service.stage=="stand")
for _,f in ipairs(C.fields) do if f.stock==1 then
 if f.parts[1].model then hit("rack6_"..f.k) end
 hit(f.k);assert(d.vehicle600.panels[f.k]==1)
 turn(f.k,1)
end end
assert(O.buy(d,2,2))
assert(d.vehicle600.panels.cluster==1 and d.vehicle600.sprayed.tint==4)
assert(A.valid(d))
local original=A.new()
local base={{baseColor={.1,.15,.2,1},metallic=.4},{baseColor={.7,.77,.72,1}}}
core_vehicle_manager.getVehicleData=function()return {config={paints=base}} end
C.capture(original,1)
assert(A.valid(original))
assert(C.configure(cfg,original))
assert(cfg.paints[1].baseColor[1]==.1 and cfg.paints[2].baseColor[3]==.72 and C.find(cfg.partsTree,"paint_design").chosenPartName=="")
assert(not C.configure(cfg,original))
print("PASS body inventory, deliveries, paint, cockpit, native config, bare shell and two project swaps")
""")
