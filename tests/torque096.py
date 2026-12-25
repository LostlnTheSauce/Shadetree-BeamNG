"""The torque wrench belongs on heads, mains and rods. Everything else is just run tight."""
from pathlib import Path
import re,sys
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
g=vm.globals()
g.shadetree_tools1000=vm.execute(Path("mod/lua/ge/extensions/shadetree/tools1000.lua").read_text(encoding="utf-8"))
vm.execute("""
local T=shadetree_tools1000
local function d(tool,size,torque) return {business={tools1000={v=1,owned={impact=true,cordless=true},tool=tool,size=size,torque=torque}}} end
-- Every catalogued family, with the only three that may ask for the wrench.
local want={surgery={"bolt1"},bottom={"mainBolt1","rodBolt1"},shortblock={"mainBolt10","rodBolt16"},top={"bolt16"}}
for kind,ids in pairs(want) do for _,id in ipairs(ids) do assert(T.critical105(kind,id),kind..id) end end
local plain={bottom={"panBolt1"},bolt={"bolt1"},rail={"rail1"},spark={"plug1"},wing={"nut"},
 service={"frontPump1","frontTiming1","frontAlt1","bell1","mount1","bolt1","rocker1","fuel","coolant","gearbox"},
 maintenance={"upperHose","lowerHose","chargeCable","starterCable"},
 under={"lug1_1","lower1","upper1","knuckle1","shock1","box","tie1","sway","leaf3","axle","rearShock3","hub1","rearHub3","caliper1","cylinder3","master",
  "crossBolt1","caseBolt1","housingBolt2","coverBolt1"}}
for kind,ids in pairs(plain) do for _,id in ipairs(ids) do
 local s=assert(T.spec(kind,id),kind..id)
 assert(not T.critical105(kind,id),kind..id)
 local tip=T.inspect(kind,id)
 assert(not tip:find("ft%-lb") and not tip:find("torque"),tip)
 if s.size~="hand" and s.size~="flat" and s.size~="5/8 spark" then
  -- A plain spanner goes from loose to tight, one stop at a time.
  local x,level,turns=d("combo",s.size,90),0,0
  while level<3 do
   local ok,msg,step=T.check(x,kind,id,1,level,true);assert(ok,msg)
   assert(not msg:find("ft%-lb") and not msg:find("Nm"),msg)
   level=level+step;turns=turns+1;assert(turns<=6)
  end
  assert(turns==6 and not T.check(x,kind,id,1,3))
  assert(T.feedback111({data=x},kind,id,2)=="fit")
 end
end end
-- Heads still refuse a plain wrench on the last stop, and the wrong setting.
local ok,msg=T.check(d("combo","5/8",90),"surgery","bolt1",1,2);assert(not ok)
ok,msg=T.check(d("torque","5/8",45),"surgery","bolt1",1,2);assert(not ok and msg:find("35 ft%-lb"),msg)
ok,msg=T.check(d("torque","5/8",90),"surgery","bolt1",1,2);assert(ok and msg:find("65 ft%-lb"),msg)
-- An older save can hold any of the retired settings.
for old,new in pairs({[12]=45,[60]=45,[110]=90,[120]=90}) do
 local x=d("torque","5/8",old)
 assert(T.valid(x) and T.current(x).torque==new and T.picker(x).torque==new)
 assert(T.adjustTorque(x,1) and T.current(x).torque~=new)
end
local p=T.picker(d("torque","5/8",90))
assert(#p.settings==2 and p.ftlb[1]==35 and p.ftlb[2]==65)
""")
print("PASS only heads, mains and rods need the torque wrench, a spanner finishes everything else, old settings load")
# No newton metres in anything a player can read.
bad=[]
for f in list(Path("mod/lua").rglob("*.lua"))+list(Path("mod/ui/modModules/shadetree12").glob("*.js")):
    for n,line in enumerate(f.read_text(encoding="utf-8-sig").splitlines(),1):
        code=line.split("--")[0] if f.suffix==".lua" else re.sub(r"^\s*//.*","",line)
        if re.search(r"\bNm\b|newton met",code) and not re.search(r'"Nm",100|s\[6\]=="Nm"',code):bad.append((str(f),n,line.strip()[:90]))
assert not bad,bad
print("PASS no newton metres on screen")
