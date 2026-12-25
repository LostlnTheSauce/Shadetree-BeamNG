"""Simulate the normal walking camera, input maps, view choices and spot light."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json
exec(Path("tests/controls800.py").read_text().split('vm.execute(fixture+')[0])
vm.execute(fixture+"""
local W=shadetree_workshop
local visible=true
local native={stg800_leanQuick="q",toggleShifterMode="q",stg800_tight="button0",stg800_loose="button1",triggerAction0="button0"}
core_input_bindings.getControlForAction=function(k)return native[k] end
package.loaded["client/canvas"]={
 hideCursor=function()assert(visible);visible=false;C.onMouseLocked(true) end,
 showCursor=function()assert(not visible);visible=true;C.onMouseLocked(false) end
}
core_camera={getActiveCamName=function()return "unicycle" end,getPosition=function()return 1 end,getForward=function()return 2 end}
vec3=function(x,y,z)return z end
local lamp
scenetree.findObjectById=function()return lamp end
scenetree.MissionGroup={addObject=function()end}
createObject=function(class)
 assert(class=="PointLight" and not lamp)
 lamp={registerObject=function(self,name)self.name=name end,getName=function(self)return self.name end,
 setField=function()end,setPosition=function(self,p)self.p=p end,getID=function()return 1 end,
 delete=function()lamp=nil end}
 return lamp
end
local w=W.wheel800
W.wheel800=function()local j=w();j.picker={items={{id=2,sizes={"1/2"}}}};return j end
W.returnProbe=function()end
local last
W.sandbox1000=function(k,v)last=k;return true end
shadetree_wrench105={
 press=function(s,k,v)if k=="lean" then s.lean105=v else s.inspect105=v end;return true end,
 release=function(s)if s then s.lean105=nil;s.inspect105=nil end end
}
local function wait()C.onUpdate(.4);C.onPreRender() end
local function fire(k) tap(k);tap(k,0);wait() end
live=true;onfoot=true;wait()
assert(blocked("toggleShifterMode") and not blocked("triggerAction0"))
native.toggleShifterMode="l";wait();assert(not blocked("toggleShifterMode"))
native.toggleShifterMode="q";wait()
fire("leanQuick");assert(garage.lean105)
fire("look");assert(not visible and blocked("triggerAction0"))
fire("tight");fire("loose")
assert(picks==1 and puts==1 and turns==0)
native.stg800_loose="button3";native.stg800_tight="button2";wait()
assert(not blocked("triggerAction0"))
fire("tight");assert(turns==1)
fire("loose");assert(turns==0 and puts==1)
native.stg800_loose="button1";native.stg800_tight="button0"
fire("wheel")
local v=garage.tools.picker.view140
assert(visible and not garage.lean105 and v.look and v.lean and not v.inspect)
assert(C.pick(7));wait()
assert(lamp and lamp.p>1 and not visible and garage.lean105)
fire("wheel");assert(C.pick(1,2,1,1));wait()
assert(last=="equip112" and garage.lean105 and not visible)
fire("wheel");assert(C.pick(5));wait();assert(garage.inspect105)
fire("wheel");assert(C.pick(5));wait();assert(not garage.inspect105)
fire("wheel");assert(C.pick(4));wait();assert(not garage.lean105)
fire("wheel");assert(C.pick(3));wait();assert(visible)
fire("look");assert(not visible)
garage.hoist140={};wait();assert(not visible and not garage.lean105 and blocked("toggleWalkingMode"))
fire("use");fire("leanQuick");fire("wheel");fire("tight");fire("store")
assert(not visible and picks==1 and not garage.lean105 and not garage.tools and puts==1)
garage.hoist140=nil;wait();wait();assert(not blocked("toggleWalkingMode"))
fire("pause");assert(visible and paused==0)
garage.rear1000=true;fire("store");assert(last=="hands")
garage.grip10="loose";fire("store");assert(last=="drop")
garage.grip10=nil;garage.diagnosis={};fire("store");assert(puts==2)
garage.diagnosis=nil
onfoot=false;wait()
assert(not lamp and not blocked("toggleShifterMode") and not blocked("triggerAction0"))
onfoot=true;wait()
fire("wheel");assert(C.pick(7));wait()
assert(lamp)
C.onClientEndMission()
assert(not lamp and not next(C.status().maps))
""")
src=Path("tests/wrench105.py").read_text()
exec(src.split("assert(mod.press(s,'lean',true))")[0]+'''
s.transfer={stage="stand"}
local frame={dtReal=.02}
assert(mod.press(s,"lean",true))
for i=1,15 do cam:update(frame) end
assert(s.lean105 and frame.res.fov==32 and frame.res.pos.y>pos.y)
assert(mod.press(s,"inspect",true) and s.inspect105)
mod.release(s);assert(cam.update==base and not s.inspect105)
s.transfer.stage="hoist"
assert(not mod.press(s,"lean",true))
""")''')
print("PASS Q, stand zoom, look, mouse remaps, view memory, inspection, lamp and cleanup")
