"""Sightline regressions with rendered part origins, BeamNG rotations, actual workshop aim and tool selection.
First-person approach samples are scripted, not a human discovery check. No static scenery in this fixture.
"""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
d=Path("mod/lua/ge/extensions/shadetree")
for name in "parts120 wrench105 handling".split():
    vm.globals()["shadetree_"+name]=vm.execute((d/(name+".lua")).read_text(encoding="utf8"),name=name)
def fixture(mod,body):
    return vm.execute((d/(mod+".lua")).read_text(encoding="utf-8-sig").rsplit("return M",1)[0]+body,name=mod)
vm.globals().bay=fixture("bay1000","M.testMarker=marker; M.testHeld=minorTarget; return M")
vm.globals().shop=fixture("workshop","return {setup=function(state) S=state end, aim=aim}")
vm.execute("""
local D,A,V,SP=shadetree_direct1000,shadetree_assembly,shadetree_service,shadetree_spark
local Q=quatFromEuler(0,0,.96)
local d=A.new()
bay.prepare(d)
local S={data=d,mount=vec3(2,-3,.75),centre=vec3(2,-4,0),rot=Q,standStage="vehicle",rear1000=true,
 pos={},objects={},bench=vec3(4,-3,.9)}
shop.setup(S)
local z=vec3(0,0,1)
local pose,axis={},{}
local function spawn(k,m) S.objects[k]=k end
local function move(k,p,q) pose[k],axis[k]=p,q end
scenetree={findObjectById=function()return {setScale=function()end} end}
gameplay_walk={isWalking=function()return true end}
local function at(x,y,h) return S.mount+Q*vec3(x,y,h) end
local function place()
 assert(D.prepare(S))
 SP.position(S,spawn,move,Q)
 V.position(S,spawn,move,Q)
 shadetree_surgery.position(S,spawn,move,Q)
 shadetree_maintenance.position(S,spawn,move,Q)
 D.finish(S)
end
for k in pairs(d.loc) do S.pos[k]=S.bench end
for _,k in ipairs({"pump","fuel","throttle","vacuum"}) do S.pos[k]=S.bench end
for i=1,8 do S.pos["rail"..i]=at(i<=4 and -.15 or .15,((i-1)%4-1.5)*.137,-.084) end
for i=1,4 do S.pos["bolt"..i]=S.bench end
S.pos.iron=at(0,0,-.108)
for _,k in ipairs({"nut","lid","filter","base","carb"}) do d.loc[k]=9 end
assert(A.top(d)==0)
place()
local function target(e,p)
 local f=(p-e):normalized()
 local h=bay.testMarker(S,e,f,shop.aim)
 if h then return h.id,h.kind end
 return nil,shop.aim(e,f)
end
local function expect(e,p,id)
 local raw,kind=target(e,p)
 assert(raw==id,tostring(id).." instead got "..tostring(kind).." "..tostring(raw))
end
local function wrong(e,p,id)
 local raw,kind=target(e,p)
 assert(raw~=id,"occluded "..tostring(id).." acquired")
end
local count=0
for i=1,8 do
 local side=i<=4 and -1 or 1
 local y=((i-1)%4-1.5)*.137
 local low,lean,walk=at(.78*side,y,.23),at(.61*side,y,.39),at(1.18*side,y,.88)
 local wire,plug="wire"..i,"plug"..i
 local p=S.sparkTargets[wire]
 local boss="plugBoss"..i
 local centre=at(.307*side,y+(y<0 and .034 or -.034),-.212)
 assert((pose[boss]-centre):length()<1e-6 and (pose[plug]-pose[boss]):length()<1e-6)
 assert(pose["hole"..i]==nil or pose["hole"..i].z< -10)
 local gap=(pose[wire]-pose[plug]):length()
 assert(math.abs(gap-.047)<1e-5 and math.abs((p-pose[wire]):length()-.032)<1e-5)
 wrong(low,p,wire)
 expect(lean,p,wire)
 expect(walk,p,wire)
 local rail=S.pos["rail"..i]
 expect(at(.74*side,.19,.61),rail+z*.009,i)
 assert(A.sparkAction(d,wire,0))
 place()
 p=S.sparkTargets[plug]
 assert((p-S.sparkTargets[wire]):length()>.10)
 wrong(low,p,plug)
 wrong(at(-.61*side,y,.39),p,plug)
 for _,e in ipairs({walk,lean}) do
  for _,mm in ipairs({0,-4,4}) do
   expect(e,p+Q*vec3(0,mm*.001,0),plug)
   count=count+1
  end
 end
 d.vehicle600={panels={[side<0 and "fender_L" or "fender_R"]=0}}
 expect(low,p,plug)
 d.vehicle600=nil
 for j=1,3 do assert(A.sparkAction(d,plug,-1)) end
 assert(A.sparkAction(d,plug,0))
 place()
 local o={minor={kind="spark",id=plug}}
 p=S.sparkTargets[plug]
 assert((p-pose["hole"..i]):length()<.0021)
 assert((pose["hole"..i]-pose[boss]):length()<1e-6)
 assert(not bay.testHeld(S,o,low,(p-low):normalized()))
 local point,hole=bay.testHeld(S,o,lean,(p-lean):normalized())
 assert(point==p and hole==plug)
 assert(A.sparkAction(d,plug,0))
 for j=1,3 do assert(A.sparkAction(d,plug,1)) end
 assert(A.sparkAction(d,wire,0))
 place()
end
print("PASS",count,"plug center/edge reaches, 8 boot fits, fender refusals, panel-off access, held plug refusal and lean refit")
for _,kind in ipairs({"rail","bolt"}) do
 if kind=="bolt" then d.loc.carb=0;S.pos.carb=S.mount end
 for i=1,kind=="rail" and 8 or 4 do
  if kind=="bolt" then S.pos["bolt"..i]=at(i<=2 and -.065 or .065,i%2==0 and .08 or -.08,.01) end
  local p=S.pos[kind..i]+z*.009
  local side=(p-S.mount):dot(Q*vec3(1,0,0))<0 and -1 or 1
  for _,view in ipairs({{1.1,.06,false},{.63,.43,true}}) do
   local e=at(side*view[1],.1,view[2])
   local a,k=shop.aim(e,(p-e):normalized())
   assert((a==kind and k==i)==view[3],kind..i.." "..tostring(a).." "..tostring(k))
  end
 end
end
-- A loose clip behind the air horn must not steal a centered hand lift.
local e=at(-.6,.24,.47)
local throat=at(0,0,.066)
local f=(throat-e):normalized()
local stored=S.pos.throttle
S.pos.throttle=throat+f*.105-z*.01
local a,k=shop.aim(e,f)
assert(a=="lift" and k=="carb",tostring(a).." "..tostring(k))
S.pos.throttle=throat-f*.105-z*.01
a,k=shop.aim(e,f)
assert(a=="link" and k=="throttle")
S.pos.throttle=stored
print("PASS near clip and carb throat with hidden clip on the same ray")
local oil=shadetree_dipstick130
local ray=vec3(1,0,0)
local direction=at(.60,.24,.44)
local pos=direction+ray*.48-z*.01
local filler={kind="maintenance",id="oilFill",distance=1.1}
shadetree_dipstick130={pick=function()return filler end}
local function union() return "link","fuel",pos end
S.ready1000=true
assert(not bay.testMarker(S,direction,ray,union),"oil filler behind union")
filler.distance=.31
assert(bay.testMarker(S,direction,ray,union)==filler,"nearer filler")
shadetree_dipstick130=oil
local eye=at(.65,.24,.42)
local aim=(at(0,0,.04)-eye):normalized()
assert(not V.clearIntake180(S,eye,aim,S.pos.rail2),"carburetor should shield intake bolt")
assert(V.clearIntake180(S,eye,(S.pos.rail7-eye):normalized(),S.pos.rail7),"visible rail must remain accessible")
d.loc.carb=9;S.pos.carb=S.bench
print("PASS 8 intake and 4 carb fasteners blocked by low fender, accessible when leaning")
local function intake(e,p)
 local f=(p-e):normalized()
 local a,k=shop.aim(e,f)
 assert(a~="rail" and not (a=="lift" and k=="iron"),"obscured "..tostring(a).." "..tostring(k))
 local h=bay.testMarker(S,e,f,shop.aim)
 assert(not h or h.kind~="rail")
end
d.service.stage="stand"
S.transfer={stage="stand",rot=Q,mount=S.mount}
place()
intake(at(.73,.20,.04),at(.26,.06,-.17))
intake(at(.70,-.85,.25),at(.105,-.2,-.08))
expect(at(.70,-.85,.25),S.sparkTargets.coil,"coil")
for i=1,8 do
 local p=S.sparkTargets["plug"..i]
 assert(V.clearPlug180(S,at(i<=4 and -.78 or .78,((i-1)%4-1.5)*.137,.23),p))
end
local e=at(.64,-.17,.8)
local a,k=shop.aim(e,(at(0,0,-.04)-e):normalized())
assert(a=="lift" and k=="iron",tostring(a).." "..tostring(k))
d.loc.carb=0
intake(at(.70,-.85,.25),at(.105,-.2,-.08))
print("PASS stand plug reach, valve cover and coil occlusion, visible coil and intake, carb-on secondary rail path")
d.loc.carb=9
local count,keys=0,{}
for _,k in ipairs({"fixauxstarter","frontAlt","fixauxpump","fixauxfan","fixexhaust1","fixexhaust2","bolt"}) do
 for i=1,(k=="bolt" and 8 or k:find("exhaust") and 4 or k=="fixauxfan" and 4 or 2) do
  keys[#keys+1]=k..i
 end
end
for _,k in ipairs(keys) do
 local p=assert(S.serviceTargets[k],k)
 local actual=assert(pose["svc_"..k],k)
 local normal=axis["svc_"..k]*z
 local reach=(p-actual):dot(normal)
 assert(reach>.005 and reach<.012 and ((p-actual)-normal*reach):length()<.001,k.." misaligned "..tostring(reach))
 local side=(p-S.mount):dot(Q*vec3(1,0,0))<0 and -1 or 1
 local points
 if k:match("starter") then points={at(.64,-.78,-.32),at(.60,-.68,-.53)}
 elseif k:match("exhaust") then points={at(.78*side,.08,-.21),at(.75*side,-.12,-.09)}
 elseif k:match("^bolt") then points={at(.72*side,.18,.62),at(.68*side,-.22,.47)}
 else points={at(.26*side,.93,.06),at(.11*side,.95,-.18)} end
 for _,e in ipairs(points) do
  for _,mm in ipairs({0,-4,4}) do
   local id,kind=target(e,p+Q*vec3(mm*.001,0,0))
   assert(id==k,k.." hit "..tostring(kind).." "..tostring(id).." offset "..mm)
   count=count+1
  end
 end
end
print("PASS",#keys,"bolt targets on visible hexes,",count,"stand center/edge checks")
d.top.head[1]=0
for i=1,4 do d.spark.plugs[i]=false;d.spark.wires[i]=0 end
place()
for i=1,4 do
 assert(pose["plugBoss"..i].z< -10 and pose["hole"..i].z< -10 and S.sparkTargets["plug"..i]==nil)
 assert(pose["plugBoss"..(i+4)].z> -10 and S.sparkTargets["plug"..(i+4)])
end
print("PASS removed bank has no bosses, holes or plug targets, opposite bank still present")
"""
)
