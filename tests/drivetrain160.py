"""Guides off. Verify real undercarriage sight lines and failure boundaries using the GE and VE implementations."""
from pathlib import Path

def fixture(name, stop, case):
    source=Path('tests',name+'.py').read_text()
    assert stop in source
    exec(source.split(stop)[0]+case+'\n""")',{})

fixture('undercar500',"remove('shaft');rearOut()", """
assert(not S.inspect105)
local T=shadetree_tools1000
local function face(id,part,n,size,unlock,install)
 local first=id.."Bolt1"
 local function aim(key)
  refresh()
  local p=assert(S.underTargets[key],key)
  -- In front of the U joint, where the strap bolt heads are, or under the tunnel looking toward the crank flange.
  local eye=id=="strap" and vec3(.16,-.72,1.36) or vec3(.05,.29,1.64)
  for _,x in ipairs({0,.006,-.006}) do
   local k=M.target(S,eye,(p-eye+vec3(x,0,0)):normalized())
   assert(k==key,key.." masked by "..tostring(k).." at "..x)
  end
  return eye,p
 end
 local wrong=size=="1/2" and "9/16" or "1/2"
 assert(T.select(d,"combo",wrong))
 hit(first,-1,false)
 assert(T.current(d).size==wrong and c[id.."160"]==nil)
 assert(T.select(d,"combo",size))
 local eye,p=aim(first)
 local ok,why=M.act(S,eye,(p-eye):normalized(),-1)
 assert(ok,why)
 local _,loose=aim(first)
 assert(math.abs((loose-p):length()-.016)<.0001)
 for i=2,n-1 do
  local key=id.."Bolt"..i
  eye,p=aim(key)
  assert(M.act(S,eye,(p-eye):normalized(),-1))
 end
 local ok,msg=M.use(S,part)
 assert(not ok and (msg:find("1 bolt") or msg:find("1 nut")),msg)
 S.inspect105=true
 hit(part,0,false)
 assert(T.inspect("under",first):find(size))
 S.inspect105=nil
 eye,p=aim(id.."Bolt"..n)
 assert(M.act(S,eye,(p-eye):normalized(),-1))
 hit(part)
 if install then
  hit("rack_"..part);hit(part)
  if unlock then hit("rack_"..unlock);hit(unlock,0,false);hit("rack_"..unlock) end
  drive(part,1)
 end
end
assert(T.select(d,"combo","1/2"))
hit("pipeBolt1",-1,false)
assert(T.select(d,"combo","9/16"))
local function turnPipes(n)
 for i=1,6 do
  local key="pipeBolt"..i
  refresh()
  local p=assert(S.underTargets[key])
  local eye=vec3(p.x+.105,p.y-.11,p.z-.55)
  for _,x in ipairs({-.006,.006,0}) do
   local f=(p-eye+vec3(x,0,0)):normalized()
   assert(M.target(S,eye,f)==key,key..' masked by '..tostring(M.target(S,eye,f)))
  end
  if i==6 and n<0 then
   assert(M.fault(d):find("exhaust"))
   hit("pipes",0,false)
   S.inspect105=true
   hit("pipeRight",0,false)
   S.inspect105=nil
  end
  assert(M.act(S,eye,(p-eye):normalized(),n))
 end
end
turnPipes(-1);hit("pipeRight")
assert(c.pipes==0 and not M.fault(d))
buy("pipes2")
hit("pipes",1);assert(c.staged.pipes==1)
hit("pipes",-1);assert(c.staged.pipes==2)
hit("pipes")
assert(M.fault(d))
turnPipes(1)
assert(not M.fault(d) and c.pipes==2)
turnPipes(-1);hit("pipes");hit("pipes",1);hit("pipes")
turnPipes(1)
assert(not M.fault(d) and c.pipes==1)
print("PASS stock and race exhaust swaps, six clamp bolts with direct and edge aim, missing bolt and wrong tool checks")
face("strap","shaft",4,"1/2",nil,true)
remove("shaft");drop()
hit("bearing");face("clamp","pressure",6,"9/16","bearing",true)
remove("pressure");hit("clutch")
face("crank","flywheel",6,"9/16","clutch",true)
remove("flywheel")
d.business.economy=false
buy("gearbox4");buy("converter1");buy("plate1")
fit("plate");fit("converter")
face("flex","converter",4,"9/16","bell",true)
fit("bell");fit("gearbox")
buy("shaft3");fit("shaft")
assert(c.shaft==3 and not M.fault(d))
c.shaftWear160=72
remove("shaft");assert(c.used.shaft3==72 and not c.shaftWear160)
fit("shaft");assert(c.shaftWear160==72)
buy("shaft3")
assert(c.shaftWear160==72 and c.spare.shaft3)
remove("shaft");fit("shaft");assert(not c.spare.shaft3 and not c.shaftWear160)
c.autoWear160=100
assert(M.fault(d):find("will not take a gear"))
buy("gearbox4")
remove("shaft");drop()
fit("bell");fit("gearbox");fit("shaft")
assert(not c.autoWear160 and not M.fault(d))
print("PASS 19 fasteners from below, 6 mm edge aim, 16 mm captive travel, wrong size, missed bolts, HD shaft and physical replacements")
""")

fixture('rolling500','-- Highway cruise:',"""
local d={type="torqueConverter",torqueDiff=530,inputAV=320,outputTorque1=920,outputAV1=0,converterTorque=760}
devices.torqueConverter=d
d.kFactorCoef,d.converterStiffness=2,12
local function stall(g,c)
 S.set(config({gearbox=g,converter=c,clutch=0,pressure=0}))
end
stall(4,2)
assert(d.kFactorCoef==2 and d.converterStiffness==12)
for i=1,3 do
 stall(5,2)
 assert(math.abs(d.kFactorCoef-2*(.265/.305)^5)<.00001 and d.converterStiffness==18)
end
stall(5,4)
assert(d.kFactorCoef==2 and d.converterStiffness==12)
stall(5,2)
S.set(nil)
assert(d.kFactorCoef==2 and d.converterStiffness==12)

local function auto(g,rev,w)
 S.set(config({gearbox=g,clutch=0,pressure=0,driveRev160=rev,autoWear160=w or 0}))
end
auto(4,1)
run(4)
assert(report.atf160<55 and report.autoWear160<.2)
run(22)
assert(report.atf160>112 and cues.atfHot and not cues.autoBurn and shaft.mode=="connected")
local street=report.atf160
d.inputAV=0
roll(40);run(100)
assert(report.atf160<100 and d.converterTorque==760)
roll(0);d.inputAV=320
auto(5,2);run(26)
assert(report.atf160<street and report.autoWear160<1)
run(130)
assert(cues.autoBurn and report.autoWear160==100 and shaft.mode=="disconnected" and not report.broken)
auto(5,2);assert(shaft.mode=="disconnected")
auto(5,3);assert(shaft.mode=="connected")
S.set(nil);assert(d.converterTorque==760)
shaft.outputTorque1=4800
S.set(config({shaft=3,driveRev160=4}));run(25)
assert(report.shaftWear160<.1 and not report.broken)
S.set(config({shaft=1,driveRev160=5}));run(5)
assert(report.shaftWear160>55 and cues.shaftWarn and not report.broken)
S.set(config({shaft=1,driveRev160=5}));run(5)
assert(report.broken and shaft.mode=="disconnected")
S.set(config({shaft=1,driveRev160=5}));assert(shaft.mode=="disconnected")
S.set(config({shaft=1,driveRev160=6}));assert(shaft.mode=="connected")
S.set(config({shaft=0,driveRev160=7}));run(2)
assert(shaft.mode=="disconnected" and not report.broken and report.shaftWear160==0)
S.onReset();run(2)
assert(shaft.mode=="disconnected" and not report.broken)
S.set(config({shaft=1,driveRev160=8}));assert(shaft.mode=="connected")
shaft.mode="disconnected"
S.set(config({shaft=0}));S.set(config());S.set(nil)
assert(shaft.mode=="disconnected","do not reconnect someone else's cut")
print("PASS converter slip power, ATF cooling, street vs drag, early warnings, worn-out automatic, HD shaft, stale report protection")
""")
# Local game math validates actual quaternion handedness and world-space camera transforms.
from lupa.lua51 import LuaRuntime
native=Path("C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/lua/common/mathlib.lua")
if native.is_file():
    l=LuaRuntime()
    l.execute("package.preload.ffi=function()return false end")
    l.execute(native.read_text(encoding="utf-8-sig"))
    for name in ("undercar","service","business","tools1000"):
        l.globals()["shadetree_"+name]=l.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text())
    l.execute("""
function castRayStatic()return 3 end
shadetree_chassis={hubs=function()return {} end}
local U=shadetree_undercar
local S={data={service={stage="vehicle"}},rot=quatFromEuler(0,0,-1.214),centre=vec3(20,37,11),objects={}}
local c=U.ensure(S.data)
local up=vec3(0,0,1)
local poses={}
local function spawn(k,m)S.objects[k]=m end
local function move(k,p,q)poses[k]={p,q} end
local function refresh() U.position(S,spawn,move,S.rot) end
for _,pose in ipairs({"lift","stands","lift with creeper"}) do
 local post=pose~="stands"
 S.under={lift=post and "post" or "jack",stands=not post}
 S.raise=post and 1.6 or .33
 local count=0
 local function sight(k,x,y)
  local eye=S.centre+S.rot*vec3(x,y,pose=="lift" and 1.55 or .225)
  local p=assert(S.underTargets[k],k)
  local hit=U.target(S,eye,(p-eye):normalized())
  assert(hit==k,k.." behind "..tostring(hit))
  local v=poses["und_"..k.."_u5driveBolt160"]
  if v then
   assert((v[1]+v[2]*up*.014-p):length()<.0001)
   assert((eye-p):dot(v[2]*up)>.05)
  end
  count=count+1
 end
 c.shaft,c.gearbox,c.bell,c.bearing,c.pressure,c.clutch,c.flywheel,c.converter=1,1,1,1,1,1,1,0
 refresh()
 local shaft=poses.und_shaft_u5tube1601
 local straps=poses.und_straps_u5straps160
 assert((shaft[1]+shaft[2]*up*1.2167-straps[1]):length()<.001)
 for j=1,4 do sight("strapBolt"..j,.07,-.80) end
 for j=1,6 do sight("pipeBolt"..j,.02,j<5 and .54 or -.79) end
 c.shaft=0;refresh()
 for j=1,2 do sight("crossBolt"..j,0,0);sight("mountBolt"..j,j==1 and -.06 or .06,0) end
 c.crossOff=true;refresh()
 for j=1,4 do sight("caseBolt"..j,j%2==1 and -.275 or .275,.4) end
 c.gearbox=0;refresh()
 for j=1,6 do sight("housingBolt"..j,0,.43) end
 c.bell,c.bearing=0,0;refresh()
 for j=1,6 do sight("clampBolt"..j,0,.35) end
 c.pressure,c.clutch=0,0;refresh()
 for j=1,6 do sight("crankBolt"..j,0,.35) end
 c.flywheel,c.converter,c.plate=0,1,1;refresh()
 for j=1,4 do sight("flexBolt"..j,0,1.30) end
 c.crossOff=nil
 print("PASS native BeamNG math, rotated car, shaft alignment and correct facing",pose,count)
end
""")
