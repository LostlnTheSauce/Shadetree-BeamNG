"""0.13.0 under-car service, native fit and suspension settings, inspection initially off."""
from pathlib import Path
import json
from xml.etree import ElementTree as xml

def fixture(name,end,extra):
    scope={}
    src=Path('tests',name+'.py').read_text(encoding='utf8')
    exec(src.split(end)[0]+extra+'\n""")',scope)
    return scope['vm']

vm=fixture('running600','local data=M.rows(d,2)',"""
assert(not S.inspect105)
assert(S.under.lift=="post")
assert(M.trackBuy(d,3))
assert(M.trackBuy(d,4+12,1))
assert(M.packet(d).track.preload==1)
for n=7,8 do
 buy("rearShock"..n)
 for i=3,4 do
  nuts(i);hit("wheel"..i)
  local key="run_rearShock"..i
  local tools=shadetree_tools1000
  assert(tools.select(d,"combo","1/2"))
  hit(key.."_1",-1,false)
  assert(tools.current(d).size=="1/2")
  assert(tools.select(d,"combo","9/16"))
  hit(key.."_1",-1)
  hit(key,0,false)
  assert(r.damper130["rearShock"..i]==2)
  S.inspect105=true;hit(key,0,false);S.inspect105=nil
  hit(key.."_2",-1)
  hit(key);hit(key)
  hit(key.."_1",1)
  assert(M.fault(d))
  hit(key.."_2",1)
  assert(not r.damper130 and r.parts["rearShock"..i]==n)
  wheel(i)
 end
 assert(not M.fault(d))
 assert(M.packet(d).track.preload==(n==7 and 1 or 0))
 local cfg={partsTree={children={barstow_suspension_R={id="barstow_suspension_R"}}}}
 assert(M.trackBuy(d,4+8,1))
 assert(M.trackBuy(d,4+9,-1))
 assert(M.configure(cfg,d) and not M.configure(cfg,d))
 local chosen=cfg.partsTree.children.barstow_suspension_R.children.barstow_shock_R.chosenPartName
 assert(chosen==(n==7 and "barstow_shock_R_stg130" or "barstow_shock_R_ladder130"))
 assert(cfg.vars["$damp_bump_R"]==(n-6)*500+3000 and cfg.vars["$damp_rebound_R"]==7000-(n-6)*500)
 assert(not cfg.vars["$spring_R"])
end
assert(M.diameter130(d,4)==26)
r.fit.t34=2;assert(M.diameter130(d,4)==27)
r.fit.t34=3;assert(math.abs(M.diameter130(d,4)-25.827)<.01)
r.fit.t34=nil
local cfg={partsTree={children={}}}
assert(not M.trackBuy(d,19,1))
assert(U.buy(d,3));c.gearbox=3
assert(U.valid(d))
assert(M.trackBuy(d,19,1));assert(M.trackRows(d)[19].spec=="2.67 : 1")
assert(M.configure(cfg,d) and not M.configure(cfg,d))
assert(cfg.vars["$gear_1"]==2.67 and cfg.vars["$gear_6"]==.55)
r.track.gear1=179
assert(not M.trackBuy(d,19,-1))
r.track.gear1=177;assert(not M.valid(d));r.track.gear1=nil
r.track.rearBar=60
assert(M.valid(d))
c.gearbox=1
assert(M.configure(cfg,d) and not cfg.vars["$gear_1"])
print('PASS both rear kits, loose bolts, wrong tools, native damping, race ratios and legacy settings')
""")
vm=fixture("undercar500","remove('shaft');rearOut()","""
local T=shadetree_tools1000
assert(not S.inspect105 and M.scroll130("crossBolt1"))
remove("shaft")
assert(T.select(d,"combo","1/2"));hit("crossBolt1",-1,false)
assert(T.current(d).size=="1/2" and not c.cross160)
assert(T.select(d,"combo","5/8"))
hit("crossBolt1",-1);hit("cross",0,false)
assert(c.cross160==2)
S.inspect105=true;hit("cross",0,false);S.inspect105=nil
hit("crossBolt2",-1);hit("transJack",0,false);hit("cross",0,false);turn("mount",-1);hit("cross")
assert(T.select(d,"combo","3/4"))
for j=1,3 do hit("caseBolt"..j,-1) end
hit("gearbox",0,false)
hit("caseBolt4",-1);hit("gearbox")
turn("housing",-1);hit("bell")
for _,k in ipairs({"bearing","pressure","clutch","flywheel"}) do remove(k) end
d.business.economy=false
buy("flywheel3");buy("gearbox3")
for _,k in ipairs({"flywheel","clutch","pressure","bearing","bell","gearbox"}) do fit(k) end
assert(c.flywheel==3 and c.gearbox==3)
drop()
for _,k in ipairs({"bearing","pressure","clutch","flywheel"}) do remove(k) end
buy("gearbox6");buy("converter4");buy("plate1")
fit("plate");fit("converter");fit("bell");hit("rack_gearbox");hit("gearbox",0,false);hit("rack_gearbox")
turn("housing",-1);hit("bell");remove("converter");buy("converter2")
for _,k in ipairs({"converter","bell","gearbox","shaft"}) do fit(k) end
hit("transJack")
assert(c.gearbox==6 and c.converter==2 and not M.fault(d))
print("PASS crossmember lockout, flange and housing, light flywheel, converter compatibility and shift kit")
""")
vm.execute('shadetree_chassis=... ',vm.execute(Path('mod/lua/ge/extensions/shadetree/chassis.lua').read_text()))
vm.execute('V=... ',vm.execute(Path('mod/lua/vehicle/extensions/stgChassis.lua').read_text()))
vm.execute("""
local cfg={partsTree={children={barstow_transmission={id="barstow_transmission"},barstow_differential_R={id="barstow_differential_R"}}}}
local c=shadetree_undercar.new()
c.gearbox=3;c.flywheel=3
assert(shadetree_chassis.configure(cfg,c))
assert(cfg.partsTree.children.barstow_transmission.children.barstow_flywheel.chosenPartName=="barstow_flywheel_race")
c.gearbox=6;c.converter=2
assert(shadetree_chassis.configure(cfg,c))
assert(cfg.partsTree.children.barstow_transmission.chosenPartName=="barstow_transmission_3A")
local g={type="automaticGearbox",minimumGearChangeTime=.5,shiftEfficiency=.5}
obj={getID=function() return 1 end,getVelocity=function() return vec3(0,0,0) end,queueGameEngineLua=function() end}
electrics={values={}};wheels={wheels={}}
powertrain={getDevice=function(k) if k=="gearbox" then return g end end}
V.set(c);V.set(c)
assert(g.minimumGearChangeTime==.23 and g.shiftEfficiency==.62)
V.set(nil)
assert(g.minimumGearChangeTime==.5 and g.shiftEfficiency==.5)
print("PASS native slot selection, shift times, no compounding and restore")
""")
for part in ["u5gearbox6","u5flywheel3","r6rearShock7","r6rearShock8","u5cross130"]:
    assert xml.parse(f'mod/art/shapes/shadetree_grant/stg_{part}.dae').find('.//{*}triangles') is not None
native=Path('mod/vehicles/barstow')
assert xml.parse(native/'stg_ladder130.dae').find('.//{*}triangles') is not None
for part in json.loads((native/'stg130_lake.jbeam').read_text()).values():
    assert part['slotType']=='barstow_shock_R'
    assert {x[0] for x in part['variables'][1:]}=={'$damp_bump_R','$damp_rebound_R'}
print('PASS 6 models and 2 native slot declarations')
