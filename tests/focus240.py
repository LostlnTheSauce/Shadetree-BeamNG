"""Walk-up targeting and input routing with inspection off. Use the real Lua providers."""
from pathlib import Path
exec(Path("tests/wheels2302.py").read_text().split("local A,B,D,C,U,R=")[0].rsplit("vm.execute",1)[0])
for name in "hands direct1000 diagnosis coach600 workshop".split():
    file=Path('mod/lua/ge/extensions/shadetree',name+'.lua')
    vm.globals()['shadetree_'+name]=vm.execute(file.read_text(encoding='utf8'),name=str(file))
vm.execute("""
local D,H,W,P,U,C=shadetree_direct1000,shadetree_hands,shadetree_workshop,shadetree_diagnosis,shadetree_undercar,shadetree_coach600
local d=shadetree_assembly.new()
d.business={cash=1000}
d.service={stage="vehicle",index=0}
d.top=d.top or {}
local p=vec3(0,0,1)
local S={id=999,loft130=true,rear1000=true,data=d,centre=vec3(0,0,0),rot=Q,underTargets={},inspect105=false}
local function up(fn,k,v)
 for i=1,70 do local n,x=debug.getupvalue(fn,i); if n==k then if v~=nil then debug.setupvalue(fn,i,v) end;return x end end
 error("missing "..k)
end
up(W.input800,"S",S)
assert(W.input800()==S)
gameplay_walk={isWalking=function()return true end}
local st=up(W.focus240,"station800")
up(st,"auto800",{})
shadetree_loft130={offset=function()return vec3(100,100,100)end,computer230=function(x,y,h)return x,y,h end}
shadetree_chassis={hubs=function()return {vec3(-.75,1.4,.31),vec3(.75,1.4,.31),vec3(-.75,-1.4,.31),vec3(.75,-1.4,.31)}end}
scenetree={findObjectById=function()end}
local function mode(expected,k)
 local a,b=W.focus240();assert(a==expected and (not k or b==k),tostring(a).." / "..tostring(b).." wanted "..expected)
end
local hidden={[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[25]=true,[28]=true}
for _,stage in ipairs({"stand","vehicle","hoist"}) do
 d.service.stage=stage
 local kit=H.options(S)
 assert(kit.walk240 and #kit.rows<11)
 for _,r in ipairs(kit.rows) do assert(not hidden[r.id],r.id) end
end
d.service.stage="vehicle"
eye=vec3(-1.62,-1.4,1.42);f=(vec3(-.75,-1.4,.31)-eye):normalized()
S.transfer={}
mode("station",27)
S.transfer=nil
local static=C.static
C.static=function() error("end init") end
d.vehicle600=nil
local ok,err=pcall(C.position,S)
assert(not ok and err:find("end init") and d.vehicle600.panels.fender_L==1)
C.static=static
d.vehicle600={panels={fender_L=1,door_L=1,mirror_L=1,doorpanel_L=1,doorglass_L=1},mode=1,fasteners120={fender_L={0,0,0},door_L={0,0},mirror_L={0,0},doorpanel_L={0,0,0,0}}}
eye=vec3(-1.59,1.39,1.63);f=(vec3(-.94,1.39,.68)-eye):normalized()
S.coachTargets={fender_L=vec3(-.94,1.39,.68)}
mode("panel","fender_L")
look(p)
for _,child in ipairs({"mirror_L","doorpanel_L","doorglass_L"}) do
 S.coachTargets={[child]=p};mode("panel",child)
end
S.coachTargets={}
local opened=false
shadetree_controls800={input=function(k,n) opened=k=="wheel" and n==1;return opened end}
S.under={lift="jack",stands=true}
assert(W.openTools112() and opened and S.under.stands)
S.under=nil
look(p)
S.diagnosisTargets={compression=p}
mode("station",2401)
assert(P.take240(S,eye,f))
assert(S.diagnosis.tool=="compression")
mode("probe")
assert(up(W.returnProbe,"position"))
up(W.returnProbe,"position",function()end)
scenetree={findObjectById=function()end}
assert(W.returnProbe() and not S.diagnosis)
S.diagnosisTargets={}
S.under={lift="jack",stands=true}
assert(D.eligible(S) and D.prepare(S) and S.service==false and S.surgery)
assert(D.restore240(S) and not S.surgery and not S.maintenance)
assert(S.under.stands)
mode("bay")
S.underTargets={lug31=p}
mode("chassis","lug31")
S.under.hand="rear"
S.underTargets={}
mode("chassis")
S.under.hand=nil
S.grip10="oil"
mode("bay")
S.posture155={roll=true}
S.grip10="shaft"
mode("bay")
S.grip10=nil
mode("chassis")
S.posture155=nil
S.under=nil
d.vehicle600={panels={hood=1},mode=1}
S.coachTargets={pin120_hood1=p}
mode("panel","pin120_hood1")
S.coachTargets={hood=p}
mode("bay")
d.vehicle600.fasteners120={hood={0,0,0,0}}
mode("panel","hood")
-- Engine mount bolts beside the inner fenders, both sides, over the fender.
d.vehicle600={panels={fender_L=1,fender_R=1,innerfender_FL=1,innerfender_FR=1},mode=1,fasteners120={innerfender_FL={0,0,0},innerfender_FR={0,0,0}}}
S.pos={};S.mount=vec3(0,1.22,.78)
d.service=shadetree_assembly.new().service;d.service.mounts={1,1}
for i,s in ipairs({-1,1}) do
 local k="innerfender_F"..(s<0 and "L" or "R")
 local fender=vec3(.55*s,1.43,.70);local bolt=vec3(.39*s,1.28,.57)
 S.coachTargets={[k]=fender}
 S.ready1000=true;S.serviceTargets={["mount"..i]=bolt}
 eye=vec3(.95*s,1.9,1.5)
 f=(bolt-eye):normalized();mode("bay")
 local h=D.pick(S,eye,f);assert(h and h.id=="mount"..i and h.fastener,"mount "..i)
 f=(bolt+vec3(.02*s,0,.015)-eye):normalized();mode("bay")
 f=(fender-eye):normalized();mode("panel",k)
 f=(fender+vec3(0,.12,.05)-eye):normalized();mode("panel",k)
 S.serviceTargets={};f=(bolt-eye):normalized();mode("panel",k)
end
-- A jack left by the car keeps chassis work on. Its bolts under the engine
-- must not answer for the fuel union above them (play test after 1.8.1).
do
 d.vehicle600=nil;S.coachTargets={};S.serviceTargets={};S.hood180=nil
 S.under={}
 local union=S.mount+vec3(.132,.134,.072)
 eye=union+vec3(.10,.75,.62);f=(union-eye):normalized()
 local bolt=eye+f*2.15
 assert(bolt.z<S.mount.z-.5)
 S.underTargets={crossBolt2=bolt}
 assert(not U.target(S,eye,f));mode("bay")
-- Standing up from the creeper ends the chassis work it started.
 S.data.service.stage="vehicle"
 S.under={board183=true,hand="board501"};S.lifting=nil;S.raise=0
 assert(not U.standUp183(S) and S.under) -- still carrying the board
 S.under.hand=nil;S.posture155={kind="creeper",roll={}}
 assert(not U.standUp183(S) and S.under) -- still lying on it
 S.posture155=nil
 assert(U.standUp183(S) and not S.under)
 S.under={board183=true,lift="jack"}
 assert(not U.standUp183(S) and S.under and not S.under.board183)
 S.under={board183=true,rig350={active={front=true}}}
 assert(not U.standUp183(S) and S.under)
 S.under={};S.underTargets={crossBolt2=bolt}
 -- Lying under the car it is right there again.
 eye=bolt+vec3(.05,.3,-.45);f=(bolt-eye):normalized()
 mode("chassis","crossBolt2")
 -- With the engine out the bay is open from above.
 d.service.stage="hoist";eye=union+vec3(.10,.75,.62);f=(bolt-eye):normalized()
 assert(U.target(S,eye,f)=="crossBolt2");d.service.stage="vehicle"
 S.under=nil;S.underTargets={}
end
print("PASS walk-up tools, wheels, probes, jack stands, hands, panel fasteners and pickup")
""")
