"""Exercise the work card, fitting targets and reloads on a completed build.
Pass the path to a completed From Scratch save. File is read only.
Without one it reads the stock build that journey290.py leaves behind.
"""
from pathlib import Path
import sys,json
p=Path(sys.argv[1] if len(sys.argv)>1 else "../../outputs/Shadetree-2900/Stock2900.json")
exec(Path("tests/scratch130.py").read_text().split('script=Path')[0])
vm.globals().d=vm.table_from(json.loads(p.read_text(encoding="utf-8-sig")),recursive=True)
vm.execute("""
local A,V,F,X,Y,T=shadetree_assembly,shadetree_service,shadetree_maintenance,shadetree_accessories,shadetree_systems,shadetree_tools1000
Y.sound=function()end
local q=quatFromEuler(.18,.04,2.4)
local S={data=d,service=true,rot=q,centre=vec3(1,2,3),mount=vec3(2,1,4),bench=vec3(2,2,3),objects={},pos={}}
local w={}
local function put(k,m)S.objects[k]=m end
local function move(k,p)w[k]=p end
local function scene()
 S.data=d
 V.position(S,put,move,q)
 F.position(S,put,move,q)
end
local function nextCard(k)
 local g=shadetree_story800.guide(d,S)
 assert(g.focus==k,k.." got "..g.title.." "..tostring(g.focus))
end
assert(d.business.careerSlot==10 and d.service.stage=="vehicle")
scene()
assert(not S.serviceTargets.gearbox and not A.serviceAction(d,"gearbox",0))
for _,delta in ipairs({-1,1}) do
 for i=1,6 do
  local key="bell"..i
  if delta==1 then nextCard(key) end
  local a=S.serviceTargets[key]
  assert(a and T.spec("service",key).size=="9/16")
  for j=1,3 do
   assert(A.serviceAction(d,key,delta))
   d=reload_save(d)
   assert(A.valid(d))
   if i<6 or j<3 then assert(not A.canLift(d) and not d.service.links.gearbox) end
  end
  scene()
  assert((a-S.serviceTargets[key]):length()>.014)
 end
 assert(d.service.bell230==nil and d.service.links.gearbox==(delta>0))
end
print("PASS all six bellhousing bolts, saved after every turn")
for _,item in ipairs({{"coolant","bypass150","flat"},{"harness","loomPlug150","flat"}})do
 local k,m,tool=unpack(item)
 assert(T.spec("service",k).size==tool)
 d.service.links[k]=false
 nextCard(k)
 scene()
 local a=S.serviceTargets[k]
 assert((w["svc_"..m.."0"]-S.mount):length()<.001)
 d=reload_save(d)
 assert(A.valid(d) and not d.service.links[k])
 d.service.links[k]=true
 scene()
 assert((w["svc_"..m.."1"]-S.mount):length()<.001 and (a-S.serviceTargets[k]):length()>.02)
end
for _,k in ipairs({"upperHose","lowerHose","chargeCable","starterCable"})do
 local c="maintenance_"..k
 assert(T.spec("maintenance",k).size==(k:find("Hose") and "flat" or "1/2"))
 assert(d.systems.links[k] and Y.act(d,k,0))
 scene()
 nextCard(k)
 local a=S.maintenanceTargets[k]
 assert((w[c.."Free150"]-S.mount):length()<.001)
 d=reload_save(d)
 assert(A.valid(d) and not d.systems.links[k])
 assert(Y.act(d,k,0))
 scene()
 assert((w[c]-S.mount):length()<.001 and (a-S.maintenanceTargets[k]):length()>.05)
 assert(w[c.."Free150"].z<-10)
end
for _,pair in ipairs({{"starter","starterCable"},{"alt","chargeCable"}}) do
 local part,cable=unpack(pair)
 local fitted=d.aux.fitted[part]
 assert(not X.service(d,"aux"..part,0,fitted))
 d.aux.fitted[part]=0;d.systems.links[cable]=false
 assert(not Y.act(d,cable,0))
 d.aux.fitted[part]=fitted;d.systems.links[cable]=true
end
d.service.mounts[2]=0
nextCard("mount2")
d.service.mounts[2]=3
for i=1,2 do
 d.aux.fitted.pump=i
 scene()
 for j,x in ipairs({.172,.244})do
  local a=S.serviceTargets["fixauxpump"..j]
  assert(a and (a-(S.mount+q*vec3(x,.34,-.245))):length()<.001)
 end
end
local function guide()return shadetree_story800.guide(d,S)end
d.loc.base=-2
d.bay1000.items.airTest={source="base",x=-2.05,y=.68,z=0,h=.013}
assert(guide().looseKey=="airTest" and guide().tip:find("shop floor"))
S.grip10="airTest"
assert(not guide().looseKey and guide().tip:find("In hand"))
S.grip10=nil
d.links.fuel=false;d.links.vacuum=false
for i=1,#d.bolts do d.bolts[i]=0 end
assert(guide().objective:find("Unclip"))
d.links.throttle=false
assert(guide().objective:find("Lift the carb"))
d.loc.carb=2
assert(guide().objective:find("matching 2V"))
print("PASS loose cleaner location, in-hand hint, throttle clip, carb lift and carb seat")
print("PASS both pump variants, guide targets, clamp and cable states, accessory interlocks and partial reloads")
""")

