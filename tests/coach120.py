"""Inspection-off physical body test, with mocked native physics bridge."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json, math
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','tools1000','ownership600','scenarios','service600','clock600','delivery170'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local C,T,A=shadetree_coach600,shadetree_tools1000,shadetree_assembly
local d=A.new()
shadetree_business.ensure(d).economy=false
local a=C.ensure(d)
assert(not a.fasteners120 and not a.loose120 and C.valid(d))
local S={data=d,id=20,centre=vec3(0,0,0),rot=quatFromDir(),objects={},bayScan=50,bayData=d}
local tree={children={}}
for _,f in ipairs(C.fields) do
 tree.children[f.id]={id=f.id,chosenPartName=f.stock==1 and f.parts[1].part or "",highlightMeshes={f.k}}
end
local data={config={partsTree=tree},vdata={nodes={[0]={cid=0,name="h1ll",pos=vec3(.65,-.78,.915)}}}}
core_vehicle_manager={getVehicleData=function()return data end}
local mask={}
local cmd
local car={getPosition=function()return vec3(0,0,0)end,getNodePosition=function()return vec3(-.65,.78,.915)end,
  getMeshAlpha=function(_,name)return mask[name] or 1 end,setMeshAlpha=function(_,n,name)mask[name]=n end,
  queueLuaCommand=function(_,src)cmd=assert(loadstring(src))end}
scenetree={findObjectById=function()return car end}
local hint
shadetree_workshop.hint=function(title,msg)hint=msg end
local models={}
local function tick()
 S.bayScan=50
 C.position(S,car,function(k,m)assert(not S.objects[k]);S.objects[k]=1;models[m or k]=true end,function(k,p,q)assert(S.objects[k] and p and q)end)
 assert(C.valid(d) and A.valid(d))
end
local function doIt(k,delta,refuse)
 tick()
 local e,f=look(assert(S.coachTargets[k],k))
 if k:match("^seat") or k:match("^pin120_seat") then
  -- Lean into the cabin for the floor and rear cushion targets.
  local p=S.coachTargets[k]
  e=vec3(p.x<0 and -.72 or .72,-.21,1.18)
  f=(p-e):normalized()
 end
 C.draw(S,0)
 local ok,msg=C.act(S,e,f,delta or 0)
 if refuse then assert(not ok and msg:find(refuse,1,true),msg) else assert(ok,k.." "..tostring(msg)) end
 assert(C.valid(d) and A.valid(d))
end
local function fastener(k,i,delta)
 local key="pin120_"..k..i
 assert(T.select(d,C.spec120(key).size=="flat" and "flat" or "combo",C.spec120(key).size))
 for n=1,C.spec120(key).size=="flat" and 3 or 6 do doIt(key,delta) end
end
assert(C.toggle(S))
tick()
local function weigh()
 v={data={nodes={{cid=0},{cid=1}}}}
 obj={getID=function()return 20 end,getNodeMass=function(_,cid)return cid==0 and 774.2 or 831.7 end,
  queueGameEngineLua=function(_,s)assert(loadstring(s))()end}
 cmd()
 local r=C.rows(d,5);return r[#r].spec
end
assert(weigh():find("1605.9 kg",1,true))
doIt("hood",0,"4 of 4")
T.select(d,"combo","1/2")
doIt("pin120_hood1",-1,"does not fit")
assert(T.current(d).size=="1/2" and not a.fasteners120)
S.bare10=true
doIt("pin120_hood1",-1,"Choose a wrench")
S.bare10=nil
local old=S.coachTargets.pin120_hood1
for i=1,3 do fastener("hood",i,-1) end
doIt("hood",0,"1 of 4")
assert((S.coachTargets.pin120_hood1-old):length()>.02)
S.inspect105=true
doIt("hood",0,"1 of 4")
S.inspect105=nil
fastener("hood",4,-1)
doIt("hood")
assert(S.coach.held=="hood1" and a.panels.hood==0 and not C.toggle(S))
tick()
assert(mask.hood==0 and weigh():find("sync body",1,true))
assert(C.configure(data.config,d) and tree.children.barstow_hood.chosenPartName=="")
assert(not C.configure(data.config,d))
local down=vec3(0,0,-1)
function castRayStatic(e,f,l)return f.z== -1 and 1.4 or 3 end
assert(C.act(S,vec3(3,1,1.4),down,1))
assert(C.act(S,vec3(3,1,1.4),down,0))
assert(not S.coach.held and a.loose120.hood1[4]==1)
local copy=a.loose120.hood1
a.loose120.hood1={0/0,1,0,1};assert(not C.valid(d))
a.loose120.hood1=copy
doIt("loose120_hood1")
doIt("store120")
assert(not a.loose120.hood1 and not S.coach.held)
doIt("rack6_hood")
doIt("hood")
assert(C.fault(d) and a.panels.hood==1)
for i=1,4 do fastener("hood",i,1) end
assert(not C.fault(d) and C.configure(data.config,d) and tree.children.barstow_hood.chosenPartName=="barstow_hood")
for _,k in ipairs({"seat_FR","seat_FL","seats_R","trunk","door_L","door_R","fender_L","fender_R","bumper_F","bumper_R"}) do
 if k:find("^door") then
  doIt(k,0,"Remove")
  for _,base in ipairs({"mirror_","doorpanel_"}) do
   local child=base..k:sub(-1)
   doIt(child,0,"screws still holding")
   for i=1,base=="mirror_" and 2 or 4 do fastener(child,i,-1) end
   doIt(child);assert(S.coach.held==child.."1");doIt("store120")
  end
 end
 local brace=k:match("^fender_") and "brace_F"..k:sub(-1)
 local n=0
 while C.spec120("pin120_"..k..(n+1)) do n=n+1;fastener(k,n,-1) end
 if brace then doIt(k,0,"brace still bolts it");fastener(brace,2,-1) end
 doIt(k);assert(S.coach.held==k.."1")
 doIt("store120");doIt("rack6_"..k);doIt(k)
 assert(a.panels[k]==1)
 for i=1,n do fastener(k,i,1) end
 if brace then assert(C.fault(d));fastener(brace,2,1) end
 assert(not C.fault(d))
end
local rearBlade
for i,it in ipairs(C.items) do if it.sku=="bumper_R3" then rearBlade=i end end
assert(C.buy(d,assert(rearBlade),1))
assert(shadetree_clock600.buy(d,5))
local prior=S.coach
S.loft130,S.rear1000,S.coach=true,true,nil
tick()
local carton=assert(S.coachTargets.parcel)
local origin=shadetree_delivery170.origin
assert(carton.x<origin.x-.75 and carton.y==origin.y and math.abs(carton.z-.177)<.001)
local e,f=look(carton)
assert(C.walkup240(S,e,f)=="parcel")
S.coach={physical=true}
doIt("parcel")
S.loft130,S.rear1000,S.coach=nil,nil,prior
for i=1,2 do fastener("bumper_R",i,-1) end
doIt("bumper_R");doIt("store120");doIt("rack6_bumper_R",1);doIt("rack6_bumper_R");doIt("bumper_R")
for i=1,2 do fastener("bumper_R",i,1) end
assert(a.panels.bumper_R==3)
assert(C.configure(data.config,d))
assert(tree.children.barstow_bumper_R.chosenPartName=="stg120_race_R" and not C.configure(data.config,d))
assert(C.valid(d) and A.valid(d))
assert(models.coach120hood1 and models.coach120fastener and models.coach120blade3)
print("PASS 11 panel and seat round trips, saved loose pose, held tool mismatch, missed bolt, inspection, rack, native sync and simulated scale callback")
""")
car=Path("mod/vehicles/barstow")
materials=json.loads((car/"stg120_blades.materials.json").read_text())
for side in ('F','R'):
    part = json.loads((car/"stg120_blades.jbeam").read_text())['stg120_race_'+side]
    assert part['slotType']=='barstow_bumper_'+side
    nodes={n[0] for n in part['nodes'][2:]}
    assert len(nodes)==8 and math.isclose(len(nodes)*part['nodes'][1]['nodeWeight'],9.6)
    for a,b in part['beams'][2:]:
        assert a in nodes and (b in nodes or b.startswith(('tb4','b9','b8','s5')))
    name=part['flexbodies'][1][0]
    mesh=ET.parse(car/(name+'.dae'))
    assert mesh.find('.//{*}geometry').get('name')==name
    for mat in mesh.findall('.//{*}material'):assert mat.get('name') in materials
print("PASS front and rear native JBeam slots, 9.6 kg masses, beam and mesh references")
