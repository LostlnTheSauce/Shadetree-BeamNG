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
local T=shadetree_top
for i=1,6 do
 local key="bell"..i
 local p=S.serviceTargets[key]
 assert((pose["svc_"..key]+axis["svc_"..key]*vec3(0,0,.015)-p):length()<.0001)
 local side=i<=3 and -1 or 1
 for _,eye in ipairs({at(side*.37,-.785,-.48),at(side*.54,-.785,-.78)}) do
  expect(eye,p,key)
 end
end
d.service.stage="stand";d.service.covers={false,false}
for i=1,16 do d.top.bolt[i]=0 end
place()
for i=1,16 do
 local p=S.surgeryTargets["bolt"..i]
 assert(p)
 local side=i<=8 and -1 or 1
 expect(p+Q*vec3(side*.43,0,.43),p,"bolt"..i)
end
-- Same rule at every level: free to turn, and the engine keeps score.
for level=1,3 do
 d.business={assemblyLevel230=level}
 assert(T.act(d,"bolt1",1))
 assert(not d.top.skew230 or d.top.skew230[1]==0,"a hand start is harmless")
 assert(T.act(d,"bolt1",1))
 assert(d.top.skew230[1]==1)
 assert(T.act(d,"bolt1",-1) and d.top.skew230[1]==1)
 assert(T.act(d,"bolt1",-1))
 assert(d.top.skew230[1]==0)
end
assert(T.act(d,"bolt12",1) and T.act(d,"bolt12",1))
assert(d.top.skew230[2]==0);for _=1,2 do assert(T.act(d,"bolt12",-1)) end
for _,i in ipairs({12,13}) do for _=1,2 do assert(T.act(d,"bolt"..i,1)) end end
assert(d.top.skew230[2]==0);for _,i in ipairs({12,13}) do for _=1,2 do assert(T.act(d,"bolt"..i,-1)) end end
for i=9,16 do assert(T.act(d,"bolt"..i,1)) end
assert(d.top.skew230[2]==0)
assert(T.act(d,"bolt12",1) and T.act(d,"bolt13",1) and d.top.skew230[2]==0)
assert(T.act(d,"bolt16",1))
d=reload_save(d)
assert(d.top.skew230[2]==1)
for i=1,960 do T.heat230(d,5000,150) end
assert(d.top.skew230[2]==1)
for i=1,959*3 do assert(not T.heat230(d,2000,187)) end
assert(T.heat230(d,2000,187))
assert(d.health.damage[79]>=65 and d.health.damage[78]==0)
print("PASS 12 bellhousing rays, 16 head bolts, corrective sequence, hot gasket fault after reload")
""")
