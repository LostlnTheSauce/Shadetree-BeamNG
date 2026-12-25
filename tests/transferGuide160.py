"""Exercise the workshop and work card offline with in-memory BeamNG services."""
from pathlib import Path
exec(Path('tests/restore1100.py').read_text().split('vm.execute("""\nlocal A,B,T,W,SC')[0])
root=Path('mod/lua/ge/extensions/shadetree')
def load(names):
    for name in names.split():
        vm.globals()["shadetree_"+name]=vm.execute((root/(name+'.lua')).read_text())
load("hands story800 stand controls800")
vm.globals().shadetree_workshop=vm.execute(workshop.rsplit("return M",1)[0]+"""
position=function() end
vehicle=function() return testCar end
save=function() return true end
note=function(m) message=m end
function M.fixture(s) S=s;auto800={};panel=nil end
return M""")
vm.execute("""
local A,T,B=shadetree_assembly,shadetree_tools1000,shadetree_bay1000
local W,G,H,C=shadetree_workshop,shadetree_story800,shadetree_hands,shadetree_controls800
gameplay_walk={isWalking=function()return true end}
shadetree_mode800={active=function()return true end,busy=function()return false end}
guihooks={trigger=function(k,v) if k=="ShadetreeJob130" then card=v end end}
testCar={getVelocity=function()return vec3(0,0,0)end,getJBeamFilename=function()return "barstow" end,
 getMeshAlpha=function()return 1 end,setMeshAlpha=function()end}
core_vehicle_manager={getVehicleData=function()return {vdata={flexbodies={{mesh="barstow_engine_v8_smallblock"}}}} end}
local d=A.new()
local b=shadetree_business.ensure(d)
b.careerSlot=10
local s={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,loft130=true,pos={},mount=vec3(0,1,1),objects={}}
W.fixture(s)
b.tools1000={v=1,owned={},tool="phillips",size="#2",torque=30}
assert(T.valid(d) and T.current(d).label=="Screwdriver")
local count=0
for _,t in ipairs(T.picker(d).items) do
 if t.name:lower():find("screwdriver") then count=count+1;assert(#t.sizes==1) end
end
assert(count==1 and b.tools1000.tool=="phillips")
for _,pair in ipairs({{"service","harness"},{"service","coolant"},{"maintenance","upperHose"},{"maintenance","lowerHose"}})do
 assert(B.fitting1100(s,unpack(pair)))
 assert(T.feedback111(s,unpack(pair))=="fit")
 assert(T.inspect(unpack(pair)):find("screwdriver"))
end
assert(not B.fitting1100(s,"service","gearbox"))
assert(T.select(d,"combo","9/16") and not B.fitting1100(s,"service","harness"))
assert(T.pick(d,{tool=2,size=1}) and T.valid(d) and T.current(d).label=="Screwdriver")
local function check(k,n)
 G.onUpdate(.2)
 assert(card and card.focus==k and card.title:find(n.." left"),k)
 assert(G.guide(d,s).focus==k)
end
local function act(k,dir)
 for i=1,dir and 3 or 1 do assert(A.serviceAction(d,k,dir or 0)) end
end
look(vec3(0,1,1))
assert(not W.lift() and message:find("air cleaner") and s.liftGuide=="remove",message)
look(vec3(2.73,3.89,1.19))
G.onUpdate(.2)
assert(card and card.transfer170 and card.objective:find("fuel union") and card.tip:find("air cleaner"))
act("harness")
for i=1,6 do act("bell"..i,-1) end
act("mount2",-1);act("fuel")
check("coolant",2)
act("mount1",-1)
check("coolant",1)
assert(not W.lift() and message:find("bypass hose clamp") and message:find("Screwdriver"))
assert(H.options(s,eye,f).tip:find("bypass hose clamp"))
assert(W.toolbox(true) and W.choose(1004) and not s.liftGuide)
-- The second pendant was removed. Its former spot must stay inert.
look(vec3(-1.94,4.65,1.19))
assert(not shadetree_stand.handle130(s,eye,f))
do
 look(vec3(2.73,3.89,1.19))
 local i,label=shadetree_stand.handle130(s,eye,f)
 assert(i==9 and label=="Lift engine")
end
assert(not C.input("use",1) and s.liftGuide=="remove")
C.input("use",0)
act("coolant")
look(vec3(0,1,1))
G.onUpdate(.2)
assert(card.title=="Ready to lift")
assert(W.lift() and d.service.stage=="hoist" and not s.liftGuide)
assert(W.lift() and d.service.stage=="stand")
assert(W.lift() and W.lift() and d.service.stage=="vehicle" and s.liftGuide=="install")
check("mount1",6);act("mount1",1)
check("mount2",5);act("mount2",1)
for i=1,6 do check("bell"..i,4);act("bell"..i,1) end
check("harness",3);act("harness")
check("coolant",2);act("coolant")
assert(G.transferGuide(s).objective:find("Expose"))
act("fuel")
G.onUpdate(.2)
assert(not s.liftGuide and not G.transferGuide(s))
""")
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
load("performance parts120 diagnosis")
vm.execute("""
local d=shadetree_assembly.new()
d.performance=shadetree_performance.new()
d.performance.kit=true
local o={sku120="p5switch",label="Switch panel"}
d.bay1000={items={unit_p5switch=o}}
local s={data=d,centre=vec3(0,0,0),rot=Q,mount=vec3(0,1,1),objects={},grip10="unit_p5switch"}
local function hint(stage)
 d.service.stage=stage
 shadetree_diagnosis.position(s,function()end,function()end,Q)
 return select(2,shadetree_bay1000.hint(s))
end
look(vec3(3,1,1))
assert(hint("stand"):find("back in the car") and not s.diagnosisTargets.switch)
assert(hint("vehicle"):find("below the dash") and s.diagnosisTargets.switch)
look(s.diagnosisTargets.switch)
local p,why,r=shadetree_parts120.target(s,o,eye,f)
assert(p and not why and r.id=="switch")
assert(shadetree_parts120.fit(s,r) and d.performance.switch and not s.grip10 and not d.bay1000.items.unit_p5switch)
""")
print("PASS single screwdriver, legacy save, hoist controls, removal and refit guide, switch panel stand and car")
