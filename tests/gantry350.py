"""Run gantry motion checks with the 353 on the stand, in transit and returning."""
from pathlib import Path
source=Path("tests/guide140.py").read_text()
exec(source[:source.index("story=(")])
for k in ("gantry140","furniture140"):
    vm.globals()["shadetree_"+k]=vm.execute((src/(k+".lua")).read_text(encoding="utf8"))
fixture=source.split('vm.execute("""\nshadetree_spark')[1].split('local St,ctl')[0]
vm.execute('shadetree_spark'+fixture+"""
local G=shadetree_gantry140
local s={rot=quatFromEuler(0,0,0),centre=vec3(0,0,0),loft130=true,rear1000=true,transfer={mount=vec3(3.74,4.62,1.18)},data=d}
local sv=d.service
local speed,x=0,0
local v={getVelocity=function()return vec3(speed,0,0) end,getPosition=function()return vec3(x,0,0) end,getNodePosition=function()return vec3(0,1.4,.78) end,getDirectionVectorUp=function()return vec3(0,0,1) end}
local function denied(text)
 local ok,why=G.begin(s,v)
 assert(not ok and why and why:find(text) and not s.hoist140,tostring(why))
end
sv.index=4;denied("upright")
sv.index=0;s.grip10="crank";denied("Set down");s.grip10=nil
speed=.21;denied("Stop");speed=0
local p=shadetree_performance
shadetree_performance=setmetatable({valid=function()return true end,raised=function()return true end,clearance=function()return "Cutout required"end},{__index=p})
denied("Cutout")
shadetree_performance=p
local commit,story,card,events=0,shadetree_story800,nil,0
shadetree_workshop={lift=function(real)assert(real);commit=commit+1 end,input800=function()return s end}
shadetree_mode800={active=function()return true end,busy=function()return false end}
gameplay_walk={isWalking=function()return true end}
core_camera={getPosition=function()return vec3(2.73,2.89,1.19) end,getForward=function()return vec3(0,1,0) end}
guihooks={trigger=function(k,x)if k=="ShadetreeJob130" then events=events+1;card=x end end}
story.onUpdate(.2)
assert(card and card.title=="Equipment","expected pendant prompt")
local origin=s.transfer.mount
assert(G.begin(s,v))
story.onUpdate(.001)
assert(card==false and events==2,"stale grip prompt on the first moving frame")
story.onUpdate(.3)
assert(events==2 and story.guide(d,s).tip:find("pause"),"only the lower HUD should own travel")
deniedWhileMoving=G.begin(s,v)
assert(deniedWhileMoving==false)
for i=1,15 do G.tick(s,.05,v) end
assert((s.transfer.mount-origin):length()>.1)
speed=.22;assert(G.tick(s,.03,v):find("Car moved"));speed=0
assert(not s.hoist140 and (s.transfer.mount-origin):length()==0 and commit==0)
story.onUpdate(.001)
assert(card and card.title=="Equipment","no grip prompt after interruption")
assert(G.begin(s,v))
for i=1,145 do G.tick(s,.05,v) end
assert(commit==1 and not s.hoist140 and (s.transfer.mount-origin):length()==0)
sv.stage="hoist";sv.toCar130=true
s.transfer.mount=vec3(0,2.96,1.57)
x=.79;denied("Center");x=0
assert(G.begin(s,v));x=.06
assert(G.tick(s,.01,v):find("Car moved"));assert(commit==1);x=0
assert(G.begin(s,v))
for i=1,90 do G.tick(s,.05,v) end
assert(commit==2)
s.return130=true;assert(G.begin(s,v))
for i=1,130 do G.tick(s,.05,v) end
assert(commit==3)
s.return130=nil
local pad=vec3(0,1.4,.65)
G.extract350(s,v,pad)
assert(s.hoist140.extract)
local count=commit
G.tick(s,.1,v)
assert(G.control350(s,"use"))
local stopped=s.hoist140.t
G.tick(s,.2,v);assert(s.hoist140.t==stopped)
story.onUpdate(.2)
local guide=story.guide(d,s)
assert(card==false and guide.title=="Chain hoist" and guide.tip:find("resume"),"stale suspended objective")
assert(G.control350(s,"cycle",-1))
G.tick(s,.1,v);assert(s.hoist140.t<stopped)
assert(G.control350(s,"cycle",1))
G.tick(s,.1,v);assert(math.abs(s.hoist140.t-stopped)<.001)
assert(G.control350(s,"use"))
for i=1,130 do G.tick(s,.05,v) end
assert(not s.hoist140 and count==commit)
local start=s.transfer.mount
assert(G.begin(s,v))
for i=1,12 do G.tick(s,.05,v) end
assert(shadetree_controls800.input("drop",1))
story.onUpdate(.2)
assert(card==false and story.guide(d,s).objective:find("Returning"),"return objective")
for i=1,15 do G.tick(s,.05,v) end
assert(not s.hoist140 and (s.transfer.mount-start):length()==0 and count==commit)
story.onUpdate(.001)
assert(card and card.title=="Equipment","prompt did not return")
""")
print("PASS hoist extraction, pause, jog, reverse, return, interrupted lift, commit, live HUD and notebook")
