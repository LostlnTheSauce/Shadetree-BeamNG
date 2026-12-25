"""Bay 2 brake ticket with the physical jack. Fake vehicle nodes, real saved
support, support feedback, walk-up routing, tool selection and work order."""
from pathlib import Path

fixture = Path("tests/bayservice290.py").read_text(encoding="utf-8")
exec(fixture.split('vm.execute("""')[0])
for name in ("chassis", "direct1000", "speedshop340"):
    vm.globals()["shadetree_" + name] = vm.execute(
        Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf-8")
    )
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local J,T=shadetree_chassis.jack350,shadetree_tools1000
local spawn=core_vehicles.spawnNewVehicle
core_vehicles.spawnNewVehicle=function(...)
 local v=spawn(...)
 v.getWheelCount=function() return 0 end
 return v
end
local D=shadetree_direct1000
B.rows(d,1)
local c=b.service600
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=1,tpl=1}
assert(B.buy(d,2,1))
tick()
local car=cars[S.bayCar]
local nodes={vec3(.78,1.5,-.16),vec3(-.78,-1.5,-.16),vec3(.78,-1.5,-.16),vec3(-.78,1.5,-.16)}
nodes[5],nodes[6]=vec3(-.71,.98,-.06),vec3(.71,.98,-.06)
local cfg=core_vehicle_manager.getVehicleData()
cfg.vdata.nodes={{name="fx1l",cid=5},{name="fx1r",cid=6}}
core_vehicle_manager.getVehicleData=function() return cfg end
function car:getWheelCount() return 4 end
function car:getWheelAxisNodes(i) return {i+1,i+1} end
function car:getNodePosition(i) return nodes[i] end
function car:getDirectionVectorUp() return vec3(0,0,1) end
local sends=0
function car:queueLuaCommand(cmd)
 if cmd:find("stgSupport430.configure",1,true) then sends=sends+1 end
end
serialize=function() return "{}" end
shadetree_chassis.mask=function() end
shadetree_chassis.lift=function() error("No scripted lift") end
tick()
local old=S.coachTargets.brakeFL
assert(math.abs(old.z-.32)<.001)
-- Resume from an attached jack on a brake ticket. No stand.
b.support430={jack=c.job.n}
b.heights430={jack=.42}
b.jack350={jack={1.82,20.18,0}}
assert(J.valid(d))
J.tick(S,.02)
assert(sends==1 and S.under and S.under.rig350)
local rig=S.under.rig350
J.receive(S,S.bayCar,rig.id,{{.42,4200}})
assert(not S.under.lift and not S.under.stands and (S.raise or 0)==0)
assert(J.customerBusy(S) and not J.customerSupported(S,1))
nodes[4].z=.045
tick()
assert(J.customerSupported(S,1) and not J.customerSupported(S,2))
assert(math.abs(S.coachTargets.brakeFL.z-old.z-.205)<.001)
local ok,msg=B.buy(d,3,1)
assert(not ok and msg:find("Lower") and c.job)
local function hit(k,delta)
 local _,eye,f=prompt(k)
 local route,key=D.focus240(S,eye,f,function() end)
 assert(route=="panel" and key==k,tostring(route).."/"..tostring(key))
 assert(use(k,delta))
 tick()
end
local function stroke(delta)
 return J.use(S,"jack",delta,function() error("project interlock") end,function() end)
end
local function lower()
 while b.heights430.jack>.105 do assert(stroke(-1)) end
 assert(B.current(d).onRig)
 J.receive(S,S.bayCar,rig.id,{{.10,0}})
 assert(not B.current(d).onRig)
end
local amount=b.cash
-- A physical 0.90 ticket retains its support when a wheel is unfastened.
S.job.running090={FL={turn={lug="32003"}}}
assert(not stroke(-1))
S.job.running090={FL={turn={},wheelOff=true}}
assert(not stroke(-1))
S.job.running090=nil
local tow={business={service600={job={n=8}},support430={jack=8,stand1=true,stand2=8},heights430={jack=.35,stand1=.4,stand2=.38}}}
J.collect090(tow)
assert(not J.customerBusy({data=tow}) and not tow.business.heights430.stand2 and tow.business.heights430.stand1==.4 and tow.business.support430.stand1)
for _,side in ipairs({"FL","FR"}) do
 local k="brake"..side
 prompt(k)
 assert(title:find("Raised"),title)
 hit(k)
 assert(not use(k,-1))
 -- The outgoing ticket can also have an already paid 0.30 installation.
 c.job.task,c.job.phase=k,1
 c.job.spent=c.job.spent+72
 b.cash=b.cash-72
 tick()
 assert(c.job.phase==1 and c.job.task==k)
 assert(T.select(d,"combo","3/4"))
 hit(k,-1)
 assert(c.job.phase==2)
 local lowered,why=stroke(-1)
 assert(not lowered and why:find("wheel"),tostring(why))
 hit(k)
 assert(T.select(d,"torque","3/4",110))
 hit(k,1)
 assert(not c.job.task and c.job.state[k].step==3)
 if side=="FL" then
  assert(not S.job.ready)
  lower()
  nodes[4].z=-.16
  b.jack350.jack[1]=3.18
  for i=1,7 do assert(stroke(1)) end
  J.receive(S,S.bayCar,rig.id,{{.415,4050}})
  nodes[1].z=.04
 end
end
assert(b.cash==amount-144)
hit("brakeFL")
assert(not S.job.ready and S.job.recheck=="brakeFR")
hit("brakeFR")
assert(S.job.ready and S.job.onRig and not S.support370)
assert(B.guide(S.job,S.coachTargets,S.coachTargets.brakeFL).tip:find("Lower"))
assert(prompt("brakeFR"):find("Lower"))
assert(B.rows(d,1)[2].tip:find("Lower") and B.rows(d,1)[3].action~="Send home")
local before=b.cash
ok,msg=B.buy(d,2,1)
assert(not ok and msg:find("Lower") and c.job and b.cash==before)
-- A stand under the player's project is independent of the return.
lower()
b.support430.stand1=true
tick()
assert(not S.job.onRig)
assert(B.buy(d,2,1) and not c.job and b.cash>before)
tick()
assert(not S.bayCar and not S.coachTargets.brakeFL and b.support430.stand1==true)
for k,n in pairs(panels) do assert(a.panels[k]==n) end
print("PASS resumed Bay 2 floor jack, isolated raised hubs, brake job, torque, verification, unloading and handback")
""")
