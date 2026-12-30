"""Bay 2 customer car beside a bare From Scratch project: laptop ticket, signpost,
walk-up E on every work point, prices before charges, proof and hand-back."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','tools1000','ownership600','scenarios','service600','clock600'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
for name in ('finish','installed','catalog900','efi120','turbo130','street120','battery130'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local C,B=shadetree_coach600,shadetree_service600
local d=shadetree_assembly.new()
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=1000
d.vehicle600={bare=true}
local a=C.ensure(d)
local panels={}
for k,n in pairs(a.panels) do panels[k]=n end
shadetree_ownership600.list=function() return {} end
local meshes={}
for _,k in ipairs({"barstow_engine_v8_smallblock","barstow_engbay_radsupport","sg4_casting","sg4_casting2","sg4_v1_1_1","sg4_v1_1_2","sg4_carb","sg4_quad","sg4_loom3","sg4_m4battery1","sg4_m4battery2","sg4_m4positive","sg4_m4ground"}) do
 meshes[#meshes+1]={mesh=k}
end
core_vehicle_manager={getVehicleData=function() return {config={partsTree={}},vdata={flexbodies=meshes}} end}
jsonReadFile=function() return {} end
be={getPlayerVehicleID=function() return 1 end}
local cars,serial={},50
scenetree={findObjectById=function(id) return cars[id] end}
core_vehicles={spawnNewVehicle=function(_,o)
 assert(o.config.parts.barstow_mod=="stg400_installed" and o.config.parts.barstow_hood=="")
 serial=serial+1
 local id=serial
 local v={getID=function() return id end,getPosition=function() return o.pos end,getDirectionVector=function() return vec3(0,1,0) end,
  getJBeamFilename=function() return "barstow" end,queueLuaCommand=function() end,delete=function() cars[id]=nil end}
 v.alpha={}
 function v:setMeshAlpha(value,k) self.alpha[k]=value end
 function v:getMeshAlpha(k) return self.alpha[k] end
 cars[id]=v
 return v
end}
ColorI=function() return {} end
local sign,title,hint
debugDrawer.drawTextAdvanced=function(_,_,text) sign=text end
shadetree_workshop.hint=function(t,m) title,hint=t,m end
local S={id=1,data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={},rear1000=true,loft130=true}
local function tick()
 S.bayScan=0;sign=nil
 C.position(S,{},function(k) S.objects[k]=true end,function() end)
 assert(C.valid(d) and B.valid(d))
end
local function prompt(k)
 tick()
 local e,f=look(assert(S.coachTargets[k],"missing "..k))
 -- A front corner is bounced from outside, at the arch.
 local pair=k:match("^shockF") and S.coachTargets["shockF"..(k:sub(-1)=="L" and "R" or "L")] or k:match("^dampF") and S.coachTargets["dampF"..(k:sub(-1)=="L" and "R" or "L")]
 if pair then local at=S.coachTargets[k];local out=(at-pair):normalized();e=at+out*.55+vec3(0,0,.8);f=(at-e):normalized() end
 assert(C.walkup240(S,e,f)==k,k.." not reachable without body tools")
 -- Draw with the walk-up ray, including the alternate arch view for shocks.
 local camera=core_camera
 core_camera={getPosition=function()return e end,getForward=function()return f end}
 C.draw(S,0)
 core_camera=camera
 return hint,e,f
end
-- Same one-shot session the workshop opens for a walk-up target.
local function use(k,delta)
 local _,e,f=prompt(k)
 S.coach={physical=true}
 local ok,msg=C.act(S,e,f,delta or 0)
 S.coach=nil
 return ok,msg
end

-- Empty bay: no car, no targets, no sign.
tick()
assert(not S.bayCar and not S.coachTargets.brakeFL and not sign)

-- Accept from the Service bay page. The message carries the complaint and the place.
B.rows(d,1)
local c=b.service600
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=1,tpl=1}
local ok,msg=B.buy(d,2,1)
-- Simulate a 0.29 ticket already open when the player upgrades.
c.job.live30=nil
assert(ok and msg:find("bay 2",1,true) and msg:find("Grinds when stopping",1,true),msg)
local quote=c.job.quote
look(vec3(0,1,1))
tick()
assert(S.bayCar and sign:find("BAY 2",1,true) and sign:find("Ray Ochoa",1,true),sign)
local center=cars[S.bayCar]:getPosition()
assert(math.abs(center.x-2.5)<.01 and center.y==19.2)
local other=C.parkingPoint(true,"parkCar")
assert(other.x> -4 and other.x< -2.5 and center.x-other.x>5)
assert(C.parkingPoint(false,"bayCar").x==14.95 and C.parkingPoint(false,"parkCar").x==19.02)

-- Every point is reachable by walking up, and the sign clears at the car.
for _,k in ipairs(B.COMPONENTS) do
 assert(prompt(k):find("K   Inspect",1,true),hint)
 assert(#title>0 and not title:find("Ray Ochoa",1,true),"the part comes first, not its owner")
end
tick()
assert(not sign)

-- Scrolling changes nothing. Inspection is free and hand-back waits for the work.
assert(not use("brakeFL",1) and not next(c.job.state))
assert(not B.buy(d,2,1) and c.job)
assert(use("brakeFL"))
assert(b.cash==1000 and c.job.state.brakeFL.seen and c.job.state.brakeFL.step==0)
assert(use("belt"))
assert(prompt("belt"):find("No fault found",1,true))

-- Simulate loading already-paid steps issued before 0.30. No further charges.
local function resumePaid(k)
 c.job.state[k]={step=1,seen=true}
 c.job.spent=c.job.spent+72
 b.cash=b.cash-72
 tick()
end
assert(not prompt("brakeFL"):find("$72",1,true),hint)
resumePaid("brakeFL")
assert(prompt("brakeFL"):find("Step 2 of 3",1,true),hint)
assert(use("brakeFL"))
ok,msg=use("brakeFL")
assert(ok and msg:find("isn't solved yet",1,true),msg)
assert(b.cash==928 and prompt("brakeFL"):find("Repaired",1,true))
assert(use("brakeFL") and c.job.state.brakeFL.step==3 and b.cash==928)
assert(not B.buy(d,2,1) and c.job)

-- A customer car removed by the game comes back with its progress.
cars[S.bayCar]=nil
tick()
assert(cars[S.bayCar] and c.job.state.brakeFL.step==3)

resumePaid("brakeFR")
for i=1,2 do ok,msg=use("brakeFR");assert(ok,msg) end
assert(msg:find("Complaint fixed",1,true),msg)
assert(b.cash==856)
look(vec3(0,1,1))
tick()
assert(sign:find("Ready to hand back",1,true))

-- The ticket shows proof and the cost of skipped checks before payment.
local proof,warned=0,false
local row=B.rows(d,1)[2]
assert(row.action=="Hand back" and row.spec=="Collect $"..quote)
for _,l in ipairs(row.lines) do
 if l:find("Proof",1,true) then proof=proof+1 end
 if l:find("10 of 13 points not checked",1,true) then warned=true end
end
assert(proof==2 and warned)
local id=S.bayCar
assert(B.buy(d,2,1))
assert(b.cash==856+quote and not c.job)
tick()
assert(not S.bayCar and not cars[id] and not S.coachTargets.brakeFL)

-- The project car at home is untouched.
-- Earl's cold-start complaint. Wrong posts do not advance a ticket.
B.rows(d,1)
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=3,tpl=6}
assert(B.buy(d,2,1))
c.job.live30=nil
tick()
local car=cars[S.bayCar]
local m=car.alpha
assert(m.sg4_casting==1 and m.sg4_carb==1 and m.sg4_quad==0 and m.barstow_engine_v8_smallblock==0)
assert(m.sg4_m4battery1==1 and m.sg4_m4battery2==0)
for k in pairs(m) do m[k]=1 end
shadetree_installed.onPreRender()
assert(m.sg4_v1_1_2==0 and m.sg4_casting2==0 and m.sg4_m4battery2==0 and m.sg4_m4battery1==1)
local card,mark=B.guide(S.job,S.coachTargets,S.coachTargets.battery)
assert(card.title:find("Earl") and mark==S.coachTargets.battery and not B.guide(S.job,S.coachTargets,S.centre))
local cash=b.cash
assert(use("battery"))
assert(not use("battery") and not use("bayPlus") and b.cash==cash)
c.job.state.battery.step=1
c.job.state.battery.clip=true
c.job.spent=118
b.cash=cash-118
tick()
assert(not use("bayMinus") and not use("battery"))
assert(m.sg4_m4ground==0 and m.sg4_m4positive==1)
assert(use("bayPlus"))
tick()
assert(m.sg4_m4positive==0 and B.valid(d))
assert(use("battery"))
assert(not use("bayMinus"))
assert(use("bayPlus"))
cars[S.bayCar]=nil
tick()
assert(B.valid(d) and cars[S.bayCar].alpha.sg4_m4positive==1)
assert(use("bayMinus") and B.current(d).ready)
assert(prompt("battery"):find("Hand back"))
assert(use("battery") and S.notice:find("Hand back") and b.cash==cash-118)
for _,r in ipairs(B.rows(d,1)) do assert(r.action~="Send home") end
local billed=c.job.quote+c.job.tip
assert(B.buy(d,2,1) and not c.job and b.cash==cash-118+billed,b.cash-cash+118-billed)
tick()
assert(not S.bayCar)
for k,n in pairs(panels) do assert(a.panels[k]==n,k) end
print("PASS legacy prepaid ticket, signpost, 13 walk-up points, proof, payment and untouched project")
""")
