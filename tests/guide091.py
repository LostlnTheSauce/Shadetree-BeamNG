"""0.91 Apprentice guidance for customer parts, run from the repository root.
The first section drives story800.onUpdate with a stand-in Bay 2 service. The
second uses the real service600 ticket and card. No renderer, room collision
or real reticle picking here, and nobody has judged whether the cards help.
"""
from pathlib import Path
from lupa.lua51 import LuaRuntime

STORY=Path('mod/lua/ge/extensions/shadetree/story800.lua').read_text(encoding='utf-8-sig')
SHARED="""
G=dofile("mod/lua/common/stgGuide091.lua")
function deep(x)
 if type(x)~="table" then return x end
 local o={} for k,v in pairs(x) do o[k]=deep(v) end return o
end
function same(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
function has(c,x)
 return type(c)=="table" and (c.title.."\\n"..c.objective.."\\n"..c.tip):find(x,1,true)~=nil
end
function text(c) return c and c.title.." / "..c.objective.." / "..c.tip or tostring(c) end
gameplay_walk={isWalking=function() return true end}
shadetree_mode800={active=function() return true end,busy=function() return false end}
guihooks={trigger=function(k,v) if k=="ShadetreeJob130" then card=v end end}
"""

vm=LuaRuntime()
vm.globals()['shadetree_story800']=vm.execute(STORY)
vm.execute(SHARED)
vm.execute("""
local M=shadetree_story800
local level,near,asked,aim=1,false,0,nil
shadetree_learning210={level=function() return level end,
 handoff=function() return {title="First drive",objective="Take the Barstow around the block.",tip="Regular 87"} end}
core_camera={getPosition=function() return {} end,getForward=function() return {} end}
shadetree_service600={guide=function(job)
 asked=asked+1
 if near then return {title="Bay 2   /   "..job.name,objective=job.fault,tip="E   Test. "..(job.advice or "")},"target" end
end}
shadetree_bay1000={looseAt240=function() return aim end}
local s
shadetree_workshop={input800=function() return s end}
local function fresh()
 local d={serial=1,links={fuel=true,vacuum=true,pump=true},bolts={3,3,3,3},rack={},
  spark={timing=10,coil=true,dist=true,cap=true,rotor=true,plugs={true,true,true,true,true,true,true,true},wires={1,2,3,4,5,6,7,8}},
  top={head={1,1}},bottom={oil=5,coolant=100},systems={charge=100,clog=0},
  service={stage="vehicle",mounts={3,3},links={coolant=true,harness=true,gearbox=true}},
  bay1000={items={}},
  business={cash=500,cart={},runs={},careerSlot=1,service600={job={n=7,live30=true}}}}
 s={id=1,data=d,bayCar=51,coachTargets={},job={ticket=7,live30=true,name="Ray Ochoa",fault="Grinds when stopping.",
  first="brakeFL",advice="Compare both sides.",faults={},report={}}}
 -- Drop the card already on screen, or an identical one would not be sent again.
 M.onClientEndMission()
 level,near,asked,aim,card=1,false,0,nil,nil
 shadetree_metering900,shadetree_parts,shadetree_career500=nil,nil,nil
 return d
end
local function hold(v) s.data.bay1000.items.p1=v;s.grip10="p1" end
local function part(kind,i,owner,wear) return {label=kind,part090={kind=kind,corner=i,wear=wear or 14,owner=owner,serial="s",tag="s"}} end
local function step() M.onUpdate(.2);return card end

-- Held across the shop from Bay 2. The save stays untouched.
local d=fresh()
hold(part("disc",1,7))
local before=deep(d)
step()
assert(has(card,"Ray Ochoa") and has(card,"Brake rotor") and has(card,"Goes front left"),text(card))
assert(same(before,d),"guide changed the save")
assert(has(M.guide(d,s),"Brake rotor"),"notebook lost the held part")
assert(same(before,d),"notebook changed the save")

-- Negative: near the car, the held part still leads instead of the complaint.
near=true;step()
assert(has(card,"Brake rotor") and not has(card,"Grinds"),text(card))

-- Every known kind teaches technique. Wear never changes a word.
for _,k in ipairs({"battery","ground","belt","radiator","cleaner","carb","plug","disc","pad","drum","shoe","shock","rearShock","hub","caliper","tie","hose"}) do
 fresh();hold(part(k,3,7,5));local good=deep(step())
 fresh();hold(part(k,3,7,95));local bad=deep(step())
 assert(good and good.title==bad.title and good.objective==bad.objective and good.tip==bad.tip,k.." reveals its condition")
 local words=text(bad):lower()
 for _,x in ipairs({"worn","failed","faulty","95","bad ","replace"}) do assert(not words:find(x,1,true),k.." "..x) end
end
fresh();hold(part("plug",6,7));assert(has(step(),"Cylinder 6"))

-- Loose part under the reticle, with empty hands only.
d=fresh();d.bay1000.items.p2=part("shock",2,7);aim="p2"
assert(has(step(),"Front shock") and has(card,"front right"))
hold(part("pad",1,7));assert(has(step(),"Brake pads"))
s.grip10=nil;s.carry={kind=3};assert(not step(),"aim used with full hands")
s.carry=nil;shadetree_bay1000.looseAt240=function() error("no scene") end
assert(not step(),"picker failure should only cost the hint")
shadetree_bay1000.looseAt240=function() return aim end

-- Wrong owner: neither the open job's name nor its complaint.
fresh();near=true;hold(part("disc",1,6));step()
assert(has(card,"another customer") and not has(card,"Ray Ochoa") and not has(card,"Grinds"),text(card))
fresh();near=true;s.job.task="brakeFL";hold(part("disc",1,6))
assert(has(step(),"another customer"),"prepaid step hid the wrong owner")

-- Closed, replaced and other-save tickets drop their cached objective.
d=fresh();near=true;d.business.service600.job=nil
assert(not step() and asked==0,"closed ticket still guided")
hold(part("disc",1,7));assert(has(step(),"another customer") and not has(card,"Ray Ochoa"))
d=fresh();near=true;d.business.service600.job.n=8
assert(not step() and asked==0,"old ticket still guided")
hold(part("disc",1,8));assert(has(step(),"Brake rotor") and not has(card,"Ray Ochoa"),text(card))
fresh();near=true;s.bayCar=nil;assert(not step() and asked==0)
fresh();near=true;s.bayCar=1;assert(not step() and asked==0)
fresh();near=true;s.bayData={};assert(not step() and asked==0)
fresh();near=true;assert(has(step(),"Grinds when stopping") and asked==1)

-- Service and project at once.
d=fresh();d.business.careerSlot=10;d.service.stage="hoist"
assert(has(step(),"Engine out") and not has(card,"Bay 2"),text(card))
near=true;assert(has(step(),"Ray Ochoa"))
hold({label="Intake",sku120="intake"})
assert(step() and not has(card,"Bay 2"),"project part took the customer card")
s.data.bay1000.items.p1={label="Hubcap",trim090={corner=1,kind="cap"}}
assert(step() and not has(card,"Bay 2"))
s.data.bay1000.items.p1={label="Hubcap",trim090={owner=7,corner=1,kind="cap"}}
assert(has(step(),"Hubcap") and has(card,"Ray Ochoa"))
-- An unowned spare could go on either car, so nobody's name goes on it.
hold(part("disc",1,nil));near=false
assert(step() and not has(card,"Brake rotor") and not has(card,"Bay 2"),text(card))
-- Outside those careers there is no project card to yield to.
fresh();near=true;hold({label="Intake",sku120="intake"});assert(has(step(),"Ray Ochoa"))

-- Customer carburetor: whole, in pieces, and open on the car.
fresh();local v=part("carb",nil,7);v.info={cb065={}};hold(v)
assert(has(step(),"Carburetor") and has(card,"5/8 in fuel line"))
for k,x in pairs({bowl="Fuel bowl",jets="Metering jets",seal="Bowl gasket",pump="Accelerator pump",valve="Power valve",float="Float"}) do
 fresh();hold({label=k,cb065={kind=k,owner090=7}});assert(has(step(),x) and has(card,"Ray Ochoa"),k)
 fresh();hold({label=k,cb065={kind=k,owner090=6}});assert(has(step(),"another customer"),k)
 fresh();hold({label=k,cb065={kind=k}});assert(not step(),k.." has no owner")
end
fresh();near=true;s.cbCustomer080={}
local hit={kind="jets",i=1,j=1,customer=s.cbCustomer080}
shadetree_metering900={rebuild065={target=function() return hit end}}
assert(has(step(),"Compare left with right"),text(card))
hit.customer=nil;assert(has(step(),"Grinds"),"project carb used customer text")
hit.customer=s.cbCustomer080;s.data.business.service600.job.n=8
assert(not step(),"stale carb target still guided")

-- Customer engine on the stand keeps its own order. A second engine doesn't.
d=fresh();d.serial=12;s.primary1000=true;s.sparkTargets={}
shadetree_career500={guide290=function() return {title="Rae's engine",objective="Check the plugs.",tip="",focus="none"} end}
hold({label="Bowl",cb065={kind="bowl",owner090=2147483648+12}});assert(has(step(),"Rae's engine"))
hold({label="Bowl",cb065={kind="bowl",owner090=2147483648+13}});assert(has(step(),"customer engine #13"),text(card))
shadetree_parts={repair510={owner090=function(_,o) return o.repair510 and 13 end}}
hold({label="Rod",repair510={tag="Rod-13-1"}});assert(has(step(),"customer engine #13"))

-- Finished job: only the removed part in the hand still needs a place.
fresh();s.job.ready=true;hold(part("disc",1,7))
assert(has(step(),"Set the removed part down") and has(card,"Hand back"))
s.job.onRig=true;assert(has(step(),"Lower the Bay 2 car"))
s.grip10=nil;aim="p1";assert(not step())

-- Prepaid jobs keep their next step at the car.
fresh();near=true;s.job.task="brakeFL"
s.data.bay1000.items.p1={label="Wheel",ticket080=7};s.grip10="p1"
assert(has(step(),"Grinds"));near=false;assert(has(step(),"Customer wheel"))

-- Apprentice off: no customer card in the HUD or notebook.
for _,n in ipairs({2,3}) do
 d=fresh();near=true;level=n;hold(part("disc",1,7))
 assert(not step() and asked==0,"level "..n)
 assert(not has(M.guide(d,s),"Brake rotor"))
end

-- Pointers: the fault's own corner is never marked before it is found.
local function point(job) local c,p=G.service({title="",objective="",tip="old"},"target",job);return p,c.tip end
assert(point({live30=true,first="brakeFL"})==nil)
assert(point({live30=true,first="bayStart"})=="target")
for _,k in ipairs({"task","ready","recheck","test","carb080","open090","last"}) do
 assert(point({live30=true,first="brakeFL",[k]=true})=="target",k)
end
local p,tip=point({hint="Measure the pads.",faults={{id="brakeFL"}}})
assert(p==nil and tip=="Measure the pads.")
assert(point({hint="",faults={{id="brakeFL",seen=true}}})=="target")
assert(G.service(nil,nil,{})==nil)
""")

# Real ticket and card, with the car and scene from the Bay 2 fixture.
fixture=Path('tests/bayservice290.py').read_text(encoding='utf-8')
exec(fixture.split('vm.execute("""')[0])
vm.globals()['shadetree_story800']=vm.execute(STORY)
vm.execute(SHARED)
for template in (1,5,6,11,4,13,28):
    vm.globals().template=template
    vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
B.rows(d,1)
local c=b.service600
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=1,tpl=template}
assert(B.buy(d,2,1))
tick()
assert(S.job and S.job.ticket==c.job.n and G.fresh(S))
local eye=S.coachTargets.carb or S.coachTargets.bayCleaner or S.coachTargets.bayStart
local raw,point=B.guide(S.job,S.coachTargets,eye)
local shownCard,shownPoint=G.service(raw,point,S.job)
assert(shownCard.objective==S.job.fault and shownPoint==nil,"template "..template.." marks the fault")
if S.job.trailer093 then
 S.job.onDeck093=true
 local far=eye-vec3(0,9,0)
 assert(not B.guide(S.job,S.coachTargets,far,S,vec3(0,-1,0)))
 local card,point=B.guide(S.job,S.coachTargets,far,S,vec3(0,1,0))
 assert(has(card,"unload") and point==S.coachTargets.bayStart)
 S.job.onDeck093=nil
end
S.mount=eye+vec3(0,4,0)
assert(not B.guide(S.job,S.coachTargets,S.mount,S))
S.mount=nil
S.bayTest30={ticket=c.job.n,diagnose=true}
assert(has(B.guide(S.job,S.coachTargets,eye,S),"lights cycle"))
S.bayTest30=nil
local camera=core_camera
core_camera={getPosition=function() return eye end,getForward=function() return vec3(0,1,0) end}
shadetree_learning210={level=function() return 1 end,handoff=function() end}
shadetree_workshop.input800=function() return S end
card=nil
shadetree_story800.onUpdate(.2)
assert(has(card,"Ray Ochoa") and has(card,S.job.fault),text(card))
-- Walk away with the customer's part, then close the ticket under a cached job.
eye=eye+vec3(0,-30,0)
d.bay1000=d.bay1000 or {items={}}
d.bay1000.items.guide091={label="Pads",part090={kind="pad",corner=1,wear=90,owner=c.job.n,serial="x",tag="x"}}
S.grip10="guide091"
shadetree_story800.onUpdate(.2)
assert(has(card,"Brake pads") and has(card,"front left"),text(card))
S.grip10=nil;eye=eye+vec3(0,30,0);c.job=nil
shadetree_story800.onUpdate(.2)
assert(not has(card,"Ray Ochoa"),"closed ticket kept its card")
shadetree_story800.onClientEndMission()
core_camera,shadetree_learning210=camera,nil
""")
print("PASS customer part guidance: held, aimed, wrong owner, stale ticket, project beside service, carb, Apprentice off, neutral pointers")
