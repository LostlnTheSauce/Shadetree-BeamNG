"""Exercise instrument controls, wear, repair comparisons and the outgoing
vehicle packet. Camera aim, messages and vehicle transport are stand-ins."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

vm = LuaRuntime()
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
root = Path("mod/lua/ge/extensions/shadetree")
vm.execute("""
function vec3(x,y,z)
 return setmetatable({x=x,y=y,z=z},{__sub=function()return {length=function()return 1 end} end})
end
gameplay_walk={isWalking=function()return true end}
core_camera={getPosition=function()return vec3(0,0,0)end}
ui_message=function(text)last=text end
guihooks={trigger=function(k,x)if k=="ShadetreeMeasure" then page=x end end}
shadetree_service={aim=function()return aimKey end}
syncs=0
local car={queueLuaCommand=function(_,cmd)
 if cmd:find("stgCarb.set",1,true) then packet=cmd;syncs=syncs+1 end
end}
scenetree={findObjectById=function()return car end}
function log(level,k,msg) error(msg) end
""")
for k in ("top bottom fleet shop assembly systems health consequences1000 instruments700 "
          "phase260 probe270 diagnosis parts measure dyno").split():
    vm.globals()["shadetree_"+k] = vm.execute((root/(k+".lua")).read_text(encoding="utf8"))
source = (root/"workshop.lua").read_text(encoding="utf8")
vm.globals().shadetree_workshop = vm.execute(source.rsplit("return M", 1)[0]+"""
function M.seed310(d)
 S=nil;record=d;activeId=71;reading={id=d.serial,rpm=0}
end
return M""")
vm.execute("""
local A,H,W=shadetree_assembly,shadetree_health,shadetree_workshop
local C,I,D=shadetree_consequences1000,shadetree_instruments700,shadetree_diagnosis
local d=assert(A.new())
local a=H.new(d,77,100).damage
W.seed310(d)
local S={data=d,id=71,diagnosis={tool="compression",physical=true},diagnosisTargets={},inspect105=false}
d.spark.plugs[1]=false;d.spark.wires[1]=0
aimKey="plug1"
a[1]=78
local z=H.diagnostic(d,1)
assert(z.wet>z.psi+20 and z.source=="Oil filler")
assert(D.act(S,nil,nil,0) and S.testLog[1]:find("again for wet"))
assert(D.act(S,nil,nil,0) and S.testLog[1]:find("Wet "..z.wet))
a[1],a[33]=0,72
z=H.diagnostic(d,1)
assert(z.wet==z.psi and z.source=="Carburetor")
assert(D.act(S,nil,nil,0) and D.act(S,nil,nil,0) and S.testLog[1]:find("+0",1,true))
a[33]=0
local base=I.vacuum(d)
d.rail[2]=0
assert(I.vacuum(d)<base)
local function scope(target)
 local ok,text=I.read(d,"scope",target,{id=d.serial,rpm=800})
 assert(ok,text)
 return text
end
assert(scope("rail2"):find("Sharp hiss") and scope("rail1"):find("Faint hiss"))
assert(scope("rail5"):find("Even"))
C.tick(d,5,3500,1)
assert(a[41]>0 and a[45]==0)
d.rail[2]=3
local wear=a[41]
C.tick(d,5,3500,1)
assert(a[41]==wear and I.vacuum(d)==base)
d.bolts[3]=1
assert(scope("stud3"):find("Sharp hiss"))
C.tick(d,5,3500,1)
assert(a[45]>0 and a[41]>wear)
d.bolts[3]=3
local M=shadetree_measure
S.transfer={stage="stand"};S.mount=vec3(0,0,0)
a[30],a[75]=75,80
d.bottom.pan=true
assert(M.toggle(S) and M.action(S,-1) and M.action(S,-1) and page.value=="--" and page.tip:find("pan"))
M.stop(S);d.bottom.pan=false
assert(M.toggle(S))
assert(M.action(S,-1) and page.name:find("weights"))
assert(M.action(S,-1) and not page.ok and page.name:find("Main"))
assert(M.action(S,-1) and not page.ok and page.name:find("Rod 6"))
assert(M.action(S,0) and page.ok and page.value=="0.0018")
d.parts={selected={s2=1},used={{w=62,sku=2}}}
assert(M.action(S,0) and M.action(S,0) and not page.ok and page.name:find("Staged"))
d.parts.selected={}
a[76]=85
assert(M.action(S,1) and not page.ok and page.tip:find("journals"))
assert(a[30]==75 and a[75]==80 and #d.parts.used==1)
M.stop(S)
d=A.new()
a=H.new(d,17,100).damage
W.seed310(d)
d.top.skew230={900,900}
assert(H.diagnostic(d,1).source=="Radiator bubbles")
assert(H.diagnostic(d,5).source=="Radiator bubbles")
assert(not shadetree_top.heat230(d,5000,120) and d.top.skew230[1]==900)
d.top.skew230={959,959}
local function tick(rpm,load)
 W.vitals(71,d.serial,rpm,40,195,190,5,100,0)
 W.signal806(71,load)
 W.refresh310()
end
tick(4100,1)
assert(a[78]>=65 and a[79]>=65 and d.top.skew230[1]==0 and d.top.skew230[2]==0)
assert(syncs==1 and packet:find(H.pack(d),1,true))
d.spark.loose180=true
local start=d.spark.timing
for i=1,40 do tick(950,1) end
assert(d.spark.timing==start)
for i=1,40 do tick(4100,1) end
assert(d.spark.timing==start-1 and syncs==2 and packet:find(shadetree_systems.packet(d),1,true))
d.spark.loose180=nil
for i=1,40 do tick(4100,1) end
assert(d.spark.timing==start-1 and syncs==2)
""")
vm.globals().carb = vm.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text(encoding="utf8"))
vm.execute("""
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0,thermals={}}
function e:cutIgnition(t) self.ignitionCutTime=t end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=0}}
local pressure,serial
obj={getID=function()return 50 end,queueGameEngineLua=function(_,cmd)assert(loadstring(cmd))()end}
shadetree_workshop={vitals=function(_,id,_,psi)assert(id==serial);pressure=psi end}
local function sample(id,celsius,journal)
 local d=shadetree_assembly.new()
 shadetree_health.new(d,99,100).damage[76]=journal
 serial=id;pressure=nil
 e.thermals.oilTemperature=celsius
 carb.set(0,false,1,0,id,5,100,0,0,shadetree_health.pack(d):sub(2,-2))
 for i=1,100 do carb.updateGFX(.02) end
 return assert(pressure)
end
local cold=sample(1,30,83)/sample(2,30,0)
local hot=sample(3,95,83)/sample(4,95,0)
assert(cold<1 and hot<cold-.1 and hot>.35)
""")
print("0.31 wet and dry checks, intake leak isolation, clearance comparisons, head failure, road calibration and hot oil pressure passed")
