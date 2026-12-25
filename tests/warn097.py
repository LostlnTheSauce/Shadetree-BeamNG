"""A lean pull can be heard before it costs anything, and a plug from a burned cylinder shows it."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime();G=Path('mod/lua/ge/extensions/shadetree')
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health'):
    vm.globals()['shadetree_'+k]=vm.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
vm.globals().carb=vm.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text(encoding='utf-8-sig'))
vm.execute(r"""
local H,A=shadetree_health,shadetree_assembly
local e={idleAV=68,idleAVOverwrite=0,outputAV1=330,ignitionCutTime=0,thermals={oilTemperature=90,coolantTemperature=88}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=.9,oiltemp=90,watertemp=88,ignitionLevel=2}}
local seen
obj={getID=function()return 5 end,queueGameEngineLua=function(_,s) local p=s:match('"([%d,%.%-]+)"');if p then seen=p end end}
local tuned={idle=0,idleLambda=.963,pump=1,vacuum=10,lambda=.87,limit=6500}
stgPerformance={tuning=function()return tuned end}
local d=A.new();H.new(d);for i=1,79 do d.health.damage[i]=0 end
-- Returns whether the rattle was heard and the worst crown, in thousandths of a point.
local function drive(serial,lambda,gas,sec)
 tuned.lambda=lambda;electrics.values.throttle_input=gas
 carb.set(0,false,1,0,serial,5,100,0,0,H.pack(d):sub(2,-2))
 local ping,crown=false,0
 for i=1,sec*50 do
  e.ignitionCutTime=0;seen=nil;carb.updateGFX(.02)
  if seen then
   local t={};for n in seen:gmatch("[^,]+") do t[#t+1]=tonumber(n) end
   if t[81]==3 then ping=true end
   for n=9,16 do crown=math.max(crown,t[n+1] or 0) end
  end
 end
 return ping,crown
end
local ping,crown=drive(1,.87,.9,8);assert(not ping,"a healthy mixture rattled")
ping=drive(2,1.10,.15,8);assert(not ping,"lean cruise at part throttle must stay quiet")
local early,small=drive(3,1.16,.9,1.8)
assert(early and small<30,"no warning before damage "..tostring(early).." "..small)
local _,big=drive(4,1.16,.9,20);assert(big>1000,"a long lean pull did no harm "..big)
-- The plug tells you what you can see, not why.
local h=d.health;h.damage[11]=60;h.how097={s11=50}
local _,face=H.plug512(d,3);assert(face=="White plug")
local tip=H.tip512(face);assert(tip:find("white") and not tip:lower():find("lean"))
_,face=H.plug512(d,4);assert(face=="Clear plug")
h.how097=nil;_,face=H.plug512(d,3);assert(face=="Clear plug","old wear says nothing")
""")
print('PASS lean rattle comes first, clean mixture quiet, white plug only where the crown burned')
