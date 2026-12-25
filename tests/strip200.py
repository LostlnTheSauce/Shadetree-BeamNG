"""Independent simulation-time checks for Alder lane logic."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals().R=vm.execute(Path("mod/lua/ge/extensions/shadetree/strip.lua").read_text())
vm.execute("""
local lane={name="Right"}
local function staged()
 local s={panel={state="approach"}}
 local p=s.panel
 R.step(s,.1,lane,0,-.3,0,0,0)
 assert(p.pre and not p.staged)
 R.step(s,.1,lane,0,-.1,0,0,0)
 assert(p.pre and p.staged)
 for i=1,8 do R.step(s,.1,lane,0,-.1,0,0,0) end
 assert(p.state=="countdown" and p.light==1)
 return s
end
local s=staged()
R.step(s,.1,lane,0,.10,0,3,0)
assert(s.panel.light==5 and s.panel.state=="foul" and s.panel.rt<0)
s=staged()
R.step(s,.01,lane,0,45,0,1,0)
assert(s.panel.state=="foul")
s=staged()
R.step(s,.01,lane,-4.1,0,0,0,0)
assert(s.panel.state=="foul")
for _,hz in ipairs({15,20,30,60,75,144,240}) do
 s=staged()
 local p=s.panel
 local dt=1/hz
 local t=s.clock
 local start=.27
 local function step()
  t=t+dt
  local active=math.max(t-start,0)
  local speed=active*4
  return R.step(s,dt,lane,0,-.1+2*active*active,0,speed,0)
 end
 for i=1,hz*25 do if step() then break end end
 assert(p.state=="results" and p.light==4)
 local rollout=math.sqrt(.178/2)
 assert(math.abs(p.rt-start-rollout)<.003)
 for _,a in ipairs({{"feet60",18.288},{"ft330",100.584},{"eighth",201.168},{"ft1000",304.8},{"quarter",402.336}}) do
  local exact=math.sqrt((a[2]+.178)/2)
  assert(math.abs(p[a[1]]-(exact-rollout))<.003)
  assert(math.abs(p[a[1].."Speed"]-exact*4/.44704)<.01)
 end
end
jsonReadFile=function()return {pb={},runs={true,"invalid",{},-1,{quarter=-1}}} end
assert(#R.history()==0)
print("PASS stage, early start, discontinuity, boundary, 7 rates, 5 splits, malformed records")
""")
vm.execute("""
local V={}
V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
function V.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function V.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function V.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length() return math.sqrt(self:dot(self)) end
function V:normalized() return self*(1/self:length()) end
local function lane(name,x)
 local function point(y,k) return {type=k,transform={position=vec3(x,y,0)}} end
 return {shortName=name,waypoints={point(0,'stage'),point(400,'endLine')}}
end
local slip
function jsonReadFile(path)
 if string.find(path,'strip.json',1,true) then return {lanes={lane('Left',0),lane('Right',9)}} end
 return slip
end
function jsonWriteFile(path,data) slip=data end
local slow=false
local x,y=0,-5
local v={
 getID=function() return 44 end,getJBeamFilename=function()return 'barstow' end,
 getWheelCount=function()return 4 end,getWheelAxisNodes=function(self,i)return {i,i} end,
 getDirectionVector=function()return vec3(0,1,0) end,
 getNodePosition=function(self,i)return vec3(i%2==0 and -1 or 1,i<2 and 0 or -3,0) end,
 getPosition=function()return vec3(x,y,.3) end,getVelocity=function()return vec3(0,not slow and y>0 and 30 or 0,0) end
}
be={getPlayerVehicle=function()return v end}
local offer
guihooks={trigger=function(k,t)if k=="ShadetreeStage230" then offer=t end end}
getCurrentLevelIdentifier=function()return 'west_coast_usa' end
local racer={currentPhase=1,lane=2}
local lamps={amberLight2={isOn=true}}
gameplay_drag_core={getData=function() return {racers={[44]=racer},strip={treeLights={[2]={countDownLights=lamps}}}} end}
R.onUpdate(0,.3)
assert(offer=="Left" and not R.enabled())
x=9;R.onUpdate(0,.3)
assert(offer=="Right" and not R.enabled())
y=12;R.onUpdate(0,.3)
assert(not offer and not R.enabled())
x,y=0,-5
assert(R.toggle())
local p=R.status()
assert(p.lane=='Left' and p.state=='approach')
y=-.04
for i=1,50 do R.onUpdate(0,.1) end
assert(p.state=='stage')
racer.currentPhase=2
R.onUpdate(0,.1)
assert(p.state=='countdown' and p.light==2)
racer.currentPhase=3;racer.timersStarted=true
R.onUpdate(0,.1)
assert(p.light==4)
for i=1,140 do y=y+(i==1 and 1.5 or 3); R.onUpdate(0,.1) end
assert(p.state=='results' and slip.pb.lane=='Left' and #slip.runs==1)
assert(not p.expanded)
slow=true
R.onUpdate(0,.05)
assert(p.expanded and #slip.runs==1)
slow=false
R.onUpdate(0,.05)
assert(p.expanded and #slip.runs==1)
assert(R.toggle() and not R.enabled())
racer.currentPhase=1;racer.timersStarted=false
y=0
assert(R.toggle())
racer.currentPhase=2
R.onUpdate(0,.05)
racer.reactionTimeInvalid=true
R.onUpdate(0,.05)
assert(R.status().state=="foul" and #R.history()==1)
R.onVehicleResetted(44)
assert(not R.enabled())
print("PASS Freeroam tree, green, measured splits, history and PB")
""")
