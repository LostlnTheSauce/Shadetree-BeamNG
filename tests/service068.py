"""Behavioral regression for the shared suspension, diagnostics and drivetrain."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json
src=Path('tests/drives240.py').read_text().split('local legacy=')[0]
exec(src+'''
local T=shadetree_tools1000
local r=R.ensure(d)
local function restore()
 reload();assert(R.valid(d));r=R.ensure(d)
end
S.under={lift="post"}
S.rear1000=true
-- No inspection or location assistance. Compare different causes at one rim.
local function read(action,delta)
 act('run_'..action..'1',delta)
 return S.test370.value
end
local clean=read('rock')
r.wear["hub1:1"]=90
assert(read('rock')>1 and read('vertical')>1 and read('vertical',1)<.2)
r.wear["hub1:1"]=0;r.wear["lower1:1"]=90
assert(read('vertical',1)>1 and read('rock')==clean)
r.wear["lower1:1"]=0;r.wear["tie1:1"]=90
assert(read('rock',1)>1 and read('vertical')==clean)
assert(read('spin')>2)
r.wear["caliper1:1"]=95
assert(read('spin')<1);r.wear["caliper1:1"]=0
local before=R.packet(d)
assert(before.tie[1]==90 and before.tie[2]==0)
assert(R.receive(d,{running={revision=before.revision,edge={-55,22},upper={70,10}}}))
assert(not R.receive(d,{running={revision=before.revision+1,tie={99}}}))
restore()
assert(r.edge068.t11==-55 and r.wear['upper1:1']==70)
c.wheels[1],c.mask[1],c.lugs[1]=0,0,0
local a=r.align.toe
assert(not U.use(S,'run_sleeve1',1))
assert(T.select(d,"combo","11/16"));act("run_sleeve1",1)
assert(r.align.toe==a+2 and r.edge068.t11==-55)
act("run_sleeve1",-1)
assert(r.align.toe==a and r.edge068.t11==-55)
local function turn(j,n,dir)
 for i=1,n do act('run_tie1_'..j,dir) end
end
turn(1,1,-1);turn(2,1,-1)
assert(not r.turn068) -- a different nut cannot inherit the first tick
turn(1,1,-1);restore()
assert(r.turn068.tie1_1==2 and R.fault(d))
turn(1,4,-1);turn(2,4,-1)
assert(not U.use(S,"run_tie1"))
turn(2,2,-1)
assert(not r.turn068 and R.valid(d))
-- Order a pair, keep the worn core, retain the good side.
local index
for i,p in ipairs(R.catalog) do if p.sku=="tie1" then index=i end end
assert(R.buy(d,index));wait();r=R.ensure(d)
act("run_tie1")
local core=assert(S.grip10)
assert(r.parts.tie1==0 and d.bay1000.items[core].part090.wear==90 and r.parts.tie2==1)
look(vec3(-2,-2,0));local dropped,msg=bay();assert(dropped and not S.grip10,msg)
restore()
local part
for id,v in pairs(d.bay1000.items) do if v.run500=="tie1" and id~=core then part=id end end
assert(part)
S.grip10=part
S.underTargets.run_tie1=vec3(-.4,0,.5)
look(S.underTargets.run_tie1)
assert(bay())
for j=1,2 do
 assert(T.select(d,"combo","11/16"));turn(j,4,1)
 -- The same spanner takes it all the way. No figure to set.
 assert(r.loose.tie1);turn(j,2,1)
 assert(not U.use(S,'run_tie1_'..j,1))
end
restore()
assert(not r.turn068 and not r.loose.tie1)
assert(d.bay1000.items[core].part090.wear==90 and r.wear['tie1:1']==0 and not d.bay1000.items[part])
r.air[1]=true
assert(not U.use(S,"run_bleed1",-1))
assert(T.select(d,"combo","3/8"))
act("run_bleed1",-1);act("run_bleed1",1);assert(r.air[1])
act("run_bleed1",-1);restore();act("run_bleed1")
restore()
assert(r.air[1] and r.bubbles080.bleed1==1)
act("run_bleed1");act("run_bleed1")
restore()
assert(r.air[1] and r.bleed068.bleed1==2)
act("run_bleed1",1);assert(not r.air[1] and not r.bleed068)
-- New press kit travels through ordinary orders and acts on a loose shaft.
local kit
for i,p in ipairs(U.rows(d)) do if p.name=="Driveshaft U-joint pair" then kit=i end end
local cash=d.business.cash
assert(kit and U.buy(d,kit) and cash-d.business.cash==48);wait()
assert(D.take(S,d.delivery170.orders[1].box));S.grip10=nil
local item
for id,v in pairs(d.bay1000.items) do if v.at060=='joint' then item=id end end
assert(item)
c.shaftWear160=80
act("joint068");assert(S.under.message:find("Clunk"))
c.strap160=0
act("shaft")
assert(S.grip10);look(vec3(-2.75,-1.8,0));assert(bay())
restore()
assert(c.used.shaft1==80 and c.shaft==0)
local id,o=find("shaft1")
assert(id)
S.grip10=item
local p=vec3(o.x,o.y,o.z)
U.loose513(S,id,o,p,Q,function()end)
assert(S.joint068[id.."@1"] and S.joint068[id.."@2"])
look(S.joint068[id.."@1"])
assert(bay() and S.grip10==item and c.used.shaft1==80)
assert(not bay(),"cannot skip pressing old cups out")
local function press(delta)
 local ok,msg=B.act(S,"scroll",delta,function() end)
 assert(ok,tostring(msg))
end
press(1)
restore()
assert(c.used.shaft1==80)
assert(bay());press(1);press(-1)
assert(bay() and S.grip10==item and c.used.shaft1==80)
assert(not bay(),"same joint twice")
look(S.joint068[id.."@2"])
assert(bay());press(1);assert(bay());press(1);press(-1)
assert(bay());assert(not S.grip10 and not d.bay1000.items[item] and c.used.shaft1==0)
restore();assert(c.used.shaft1==0)
c.pressure068=87;c.release068=72
for i,p in ipairs(U.items) do
 if p.sku=="pressure1" or p.sku=="bearing1" then
  assert(U.rows(d)[i].action=="Replace")
  assert(U.buy(d,i));assert(c.spare[p.sku])
 end
end
restore()
assert(c.spare.bearing1 and c.spare.pressure1)
print("PASS directional play, bleed, toe, interrupted bolts, exchange, kit and wear persistence")
""")''')
src=Path("tests/rolling500.py").read_text().split('-- Highway cruise')[0]
exec(src+'''
local gear={revision=1,camber=-.5,toe=-1.2,hydraulic={99,0,0,0},upper={88,0,0,0},edge={-15,0}}
local c=config({running=gear,pressure068=88,release068=85})
electrics.values.rpm=2600;electrics.values.clutch_input=1
S.set(c);roll(18);run(5)
assert(report.release068>85 and cues.releaseWhine and clutch.lockTorque<600)
assert(report.running.edge[1]<-15 and report.running.edge[2]<0)
assert(report.running.lower[1]>0 and report.running.spring[1]>0 and report.running.tie[1]>0)
assert(report.running.brake[1]>report.running.brake[2])
S.onPhysicsStep()
assert(wheels.wheels[0].coreData.brakingTorque>50 and wheels.wheels[1].coreData.brakingTorque==0)
local e=report.running.edge[1]
gear.revision=2;gear.camber=0;gear.toe=0;gear.upper={};gear.hydraulic={};gear.edge={e}
electrics.values.clutch_input=0
S.set(config({running=gear,driveRev160=1}));run(2)
assert(report.running.edge[1]==e)
assert(report.release068==0 and report.pressure068==0 and clutch.lockTorque==600)
print("PASS wheel-by-wheel drag and grip, shoulder history, manual holding torque and pedal cue")
""")''')
art=Path("mod/art/shapes/shadetree_grant")
material=json.loads((art/'main.materials.json').read_text())
files=list(art.glob("stg_wear068*.dae"))+list(art.glob("stg_u5*068.dae"))
assert len(files)==21
for path in files:
 doc=ET.parse(path)
 assert doc.find(".//{*}triangles") is not None
 assert all(m.get('name') in material for m in doc.findall(".//{*}material"))
print("PASS 21 Blender meshes")
