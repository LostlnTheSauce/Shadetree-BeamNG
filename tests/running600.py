"""Barstow suspension and brake checks using the same aim, act, and tray positions as the workshop."""
from pathlib import Path
from xml.etree import ElementTree as ET
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length()return math.sqrt(self:dot(self)) end
function V:normalized()return self*(1/self:length())end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end})end
quatFromDir=quatFromEuler
function castRayStatic()return 3 end
local eye,f=vec3(1,0,1.55),vec3(1,0,0)
core_camera={getPosition=function()return eye end,getForward=function()return f end}
function look(p) f=vec3(.6,.68,-.53):normalized();eye=p-f*.92;return eye,f end
models={}
debugDrawer={drawSphere=function() end}
function ColorF()return {}end
shadetree_workshop={hint=function(a,b)assert(b)end}
shadetree_chassis={lift=function(S,h)S.raise=h;return true,"OK" end,hubs=function()return {} end}
""")
for k in ['business','service','undercar','running600','tools1000']:
    vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text())
vm.execute("""
local M,U,B=shadetree_running600,shadetree_undercar,shadetree_business
local d={service={stage='stand'},vehicle600={bare=true}}
local c=U.ensure(d)
for i=1,4 do c.wheels[i]=0;c.mask[i]=0;c.lugs[i]=0 end
c.shaft,c.diff,c.ratio=0,0,0
local S={data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={}}
local function spawn(k,m)assert(not S.objects[k]);S.objects[k]=true;models[m]=true end
local function move(k,p,r)assert(S.objects[k] and p.x and r) end
local function refresh()
 assert(M.valid(d),"Bad running state")
 assert(U.valid(d) and B.valid(d))
 U.position(S,spawn,move,S.rot)
end
local checks=0
local function hit(k,delta,expect)
 refresh()
 local p=assert(S.underTargets[k],"No target "..k)
 local e,f=look(p)
 local got=U.target(S,e,f)
 assert(got==k,k.." masked by "..tostring(got))
 U.draw(S,.3)
 local ok,msg=U.act(S,e,f,delta or 0)
 assert(ok==(expect~=false),k.." "..tostring(msg))
 checks=checks+1
 refresh()
end
local function buy(sku)
 for i,row in ipairs(M.catalog) do if row.sku==sku then assert(M.buy(d,i,1));return end end
 error("Unknown part "..sku)
end
local function install(p)
 hit("run_"..p.slot)
 if p.g.bolts then
  local tools=shadetree_tools1000
  local spec=assert(tools.spec("under",p.slot))
  if tools.critical105("under",p.slot) then
   assert(tools.select(d,"torque",spec.size,spec.torque))
  else
   assert(tools.select(d,"combo",spec.size))
  end
  for j=1,p.g.bolts do hit("run_"..p.slot.."_"..j,1) end
 end
end
local function nuts(i)
 for j=1,5 do hit("lug"..i.."_"..j) end
end
local function wheel(i)
 hit(i<=2 and "rack_front" or "rack_rear");hit("wheel"..i);nuts(i)
end
assert(U.toggle(S))
local r=M.ensure(d)
assert(M.fault(d) and U.fault(d))
hit("post")
hit("rack_front");hit("wheel1",0,false);hit("rack_front")
hit("rack_ratio");hit("ratio",0,false);hit("rack_ratio")
hit("post",0,false)
for _,p in ipairs(M.parts) do
 if p.slot=="hub1" then
  hit("run_hub1",0,false)
  for j=1,4 do hit("run_press") end
 end
 install(p)
end
for _,k in ipairs({"ratio","diff","shaft"}) do hit("rack_"..k);hit(k) end
assert(shadetree_tools1000.select(d,"combo","1/2"))
for j=1,4 do hit("strapBolt"..j,1) end
assert(M.fault(d))
hit("run_bleed1",0,false);hit("run_fill")
for i=1,4 do hit("run_bleed"..i) end
for i=1,4 do wheel(i) end
assert(not U.fault(d))
hit("post")
assert(U.toggle(S))
assert(not M.fault(d))
assert(M.valid(d))
assert(U.toggle(S));hit("post")
local data=M.rows(d,2)
assert(#data==12+16+#M.tires)
local ids={}
for i,item in ipairs(M.tires) do ids[item.sku]=23+i end
d.business.economy=true;d.business.cash=0
assert(not M.buy(d,ids.F12,2))
d.business.cash=10000
assert(M.buy(d,ids.F12,2));assert(r.stock.F12==2)
buy('spring3');buy('shock3');buy('disc2');buy('caliper2');buy('pad3')
for i=1,2 do
 nuts(i);hit("wheel"..i)
 for _,k in ipairs({"hose","pad","caliper","disc","shock","spring"}) do
  local id="run_"..k..i
  if k=="caliper" or k=="shock" then
   assert(shadetree_tools1000.select(d,"combo",k=="shock" and "9/16" or "11/16"))
   for j=1,2 do hit(id.."_"..j,-1) end
  end
  hit(id)
 end
 for _,k in ipairs({"spring","shock","disc","caliper","pad","hose"}) do
  local id="run_"..k..i
  hit(id)
  if k=="caliper" or k=="shock" then
   assert(shadetree_tools1000.select(d,"combo",k=="shock" and "9/16" or "11/16"))
   for j=1,2 do hit(id.."_"..j,1) end
  end
 end
 hit("run_bleed"..i)
 hit("rack_front");hit("run_changer");hit("run_balance",0,false);hit("run_changer");hit("run_changer")
 hit("run_balance");hit("run_balance")
 hit("wheel"..i);nuts(i)
 if i==1 then assert(M.fault(d)) end
end
assert(not M.fault(d))
assert(r.stock.F12==0)
assert(M.tire(d,"F",1)=="175_65_14_sport_2")
hit("run_align",-1);assert(r.align.camber==994)
hit("run_align");hit("run_align",1)
assert(M.buy(d,18,2));hit("run_align",-1)
assert(r.align.height==-5)
local cfg={partsTree={children={}}}
for _,k in ipairs({"barstow_suspension_F","barstow_suspension_R","barstow_steering"}) do cfg.partsTree.children[k]={id=k} end
assert(M.configure(cfg,d));assert(not M.configure(cfg,d))
assert(cfg.vars["$springheight_F"]==-.005)
assert(cfg.partsTree.children.barstow_suspension_F.children.barstow_brake_F.chosenPartName=="barstow_brake_F_race")
assert(cfg.partsTree.children.barstow_suspension_F.children.barstow_brake_F.children.brakepad_F.chosenPartName=="brakepad_F_semi_race")
local v=M.packet(d);assert(v.compound[1]==2)
assert(not M.receive(d,{running={revision=-1,line={100,0,0,0}}}))
assert(M.receive(d,{running={revision=v.revision,line={100,0,0,0}}}))
assert(r.air[1] and M.fault(d))
buy("hose1")
nuts(1);hit("wheel1");hit("run_hose1");hit("run_hose1");hit("run_bleed1")
wheel(1)
assert(not M.fault(d) and M.packet(d).line[1]==0)
hit("post")
assert(U.toggle(S))
assert(M.valid(d))
r.parts.lower1=0;assert(not M.valid(d));r.parts.lower1=1
r.align.toe=1;assert(not M.valid(d));r.align.toe=10001
r.fit.t11=5;assert(not M.valid(d));r.fit.t11=2
assert(M.valid(d))
buy("leaf3");buy("rearShock4")
r.parts.leaf3=3;r.parts.leaf4=3;r.parts.rearShock3=4;r.parts.rearShock4=4
assert(M.valid(d) and not M.fault(d));assert(M.configure(cfg,d));assert(not M.configure(cfg,d))
local rear=cfg.partsTree.children.barstow_suspension_R
assert(not rear.children.barstow_leaf_R and rear.children.barstow_coilover_R.chosenPartName=="barstow_coilover_R_race")
r.parts.leaf3=1;r.parts.leaf4=1;r.parts.rearShock3=1;r.parts.rearShock4=1
assert(M.configure(cfg,d) and not M.configure(cfg,d))
assert(not rear.children.barstow_coilover_R and rear.children.barstow_leaf_R.chosenPartName=="barstow_leaf_R")
for i,row in ipairs(M.rows(d,1)) do models[row.mesh]=true end
for i,row in ipairs(M.rows(d,2)) do models[row.mesh]=true end
-- The parked shell should hide duplicate flexbody names and restore the
-- exact previous alpha on exit. Any partial rebuild still sits on cribs.
shadetree_chassis.mask=function(s,show)
 if show then
  for k,n in pairs(s.hiddenWheels or {}) do s.vehicle:setMeshAlpha(n,k,false) end
  s.hiddenWheels=nil
 else s.hiddenWheels=s.hiddenWheels or {} end
end
local alpha={barstow_body=1,tire_03b_14x6_25DD=.63,barstow_axle_R=1,barstow_lowerarm_F=.8,brake_caliper_standard_plainD=.72}
local list={}
for k in pairs(alpha) do list[#list+1]={mesh=k} end
core_vehicle_manager={getVehicleData=function(id)return {vdata={flexbodies=list}} end}
S.id=4;S.vehicle={getMeshAlpha=function(_,k)return alpha[k] end,setMeshAlpha=function(_,n,k)alpha[k]=n end}
c.wheels[1],c.mask[1],c.lugs[1]=0,0,0
refresh();U.hideBare(S,S.vehicle);U.hideBare(S,S.vehicle)
assert(alpha.barstow_body==1 and alpha.tire_03b_14x6_25DD==0 and alpha.barstow_axle_R==0 and alpha.brake_caliper_standard_plainD==0)
assert(not next(S.underTargets))
c.wheels[1],c.mask[1],c.lugs[1]=1,31,5
refresh();U.hideBare(S,S.vehicle)
assert(alpha.tire_03b_14x6_25DD==.63 and alpha.barstow_axle_R==1 and alpha.barstow_lowerarm_F==.8)
for _,item in ipairs(M.tires) do
 local mesh,width=M.wheelModel(d,item.k:sub(1,1)=="F" and 1 or 3,item.n,item.id)
 models[mesh]=true
 assert(width>.06 and width<.16)
end
print("Passed",checks,"physical actions,",#M.parts,"physical sockets,",#M.catalog,"gear kits,",#M.tires,"tire choices")
""")
for m in vm.globals().models:
    if m.startswith("r50_"):
        # Real geometry and dimensions are checked in running500.py.
        assert vm.execute("return dofile('mod/lua/common/shadetreeRunning500.lua').assemblies")[m]
        continue
    tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+m+'.dae')
    assert tree.find('.//{*}triangles') is not None,m
print("Validated",len(list(vm.globals().models)),"referenced DAEs")
# Validate every tire combination against the installed game's actual slot types.
from zipfile import ZipFile
import re
game=Path(r"beamng/content/vehicles")
if (game/"common.zip").exists():
    with ZipFile(game/"common.zip") as z:
        slots={}
        for k in z.namelist():
            if k.endswith('.jbeam') and ('/tires_' in k or 'brake' in k):
                src=z.read(k).decode(errors="ignore")
                slots.update(re.findall(r'^"((?:tire|brakepad)_[FR][^"]*)"\s*:\s*\{.*?"slotType"\s*:\s*"([^"]+)"',src,re.S|re.M))
    result=vm.execute("""
local M=shadetree_running600
local out={}
for _,item in ipairs(M.tires) do
 local which=item.k:sub(1,1)
 local n=item.n
 local side=which=="F" and 1 or 3
 local d={vehicle600={running=M.new()}}
 d.vehicle600.running.fit["t"..side..n]=item.id
 local sizes=which=="F" and {"14x6","15x7","17x8","15x4","15x8_alt","17x8"} or {"14x6","15x7","17x8","15x10","15x10","17x8"}
 out["tire_"..which.."_"..M.tire(d,which,n)]="tire_"..which.."_"..sizes[n]
end
return out
""")
    mismatch={k:(s,slots.get(k)) for k,s in result.items() if slots.get(k)!=s}
    assert not mismatch,mismatch
    print("All native tire insertions match stock slot dimensions.")
# Use the same vehicle mocks as the 0.5 thermal, grip and clutch tests.
fixture=Path("tests/rolling500.py").read_text().split('l.execute("""\n-- Highway cruise')[0]
exec(fixture)
l.execute("""
local a={revision=1,compound={2,2,4,4},brake={75,100,3,1},bearing={0,0,0,0},damper={0,0,0,0},line={0,0,0,0},air={true,false,false,false},scrub=.8}
for i=0,3 do local w=wheels.wheels[i];w.brakeTorque=1400;w.brakingTorque=1240;w.brakeSurfaceTemperature=620;w.downForceRaw=9400 end
S.set(config({running=a}));roll(23);run(4)
assert(near(wheels.wheels[0].brakeTorque,21))
assert(near(wheels.wheels[1].brakeTorque,266))
assert(near(wheels.wheels[2].brakeTorque,1400))
local b=report.running
assert(b and b.revision==1 and b.brake[3]>3 and b.bearing[1]>0 and b.damper[1]>0 and b.line[1]>0)
a.revision=2;a.air[1]=false;a.brake[1]=0
S.set(config({running=a}));run(.9)
assert(near(wheels.wheels[0].brakeTorque,1400) and report.running.brake[1]<1)
S.set(nil)
assert(near(wheels.wheels[1].brakeTorque,1400))
print("Passed brake wear, hydraulic failure, replacement and native restoration.")
""")
