"""Offline hand-feel tests for Shadetree session controls: debounce, settle, release and tool recall."""
from lupa.lua51 import LuaRuntime

vm=LuaRuntime()
vm.execute("""
local maps={}
local live,busy,onfoot=true,false,true
local garage,panel={},nil
local turns,picks,stops,releases,scrolls,chosen,cancels=0,0,0,0,0,nil,0
local events={}
function getMissionFilename() return "west_coast_usa" end
guihooks={trigger=function(n,t)events[n]=t end}
core_input_actionFilter={setGroup=function()end,addAction=function()end}
scenetree={findObject=function(n)
 if maps[n] then return maps[n] end
 local m={enabled=false,push=function(m) m.enabled=true end,pop=function(m) m.enabled=false end}
 maps[n]=m;return m
end}
gameplay_walk={isWalking=function()return onfoot end}
shadetree_mode800={active=function()return live end,busy=function()return busy end,
 sandbox=function()return false end,menu=function()end,pause=function()end,phone=function()end}
local rows={{id=13,name='Timing light'},{id=14,name='Feeler gauge'},{id=21,name='Torque wrench'}}
local mode
shadetree_workshop={
 input800=function()return garage,panel end,
 action=function(n) picks=picks+1 end,
 start=function(n) turns=turns+n end,
 stop=function() stops=stops+1 end,
 releaseUse=function() releases=releases+1 end,
 putAway800=function()end,
 wheel=function(v) scrolls=scrolls+1 end,
 cancel800=function() if garage and garage.tools then garage.tools=nil;cancels=cancels+1;return true end end,
 wheel800=function() garage.tools={selection=1,mode=mode,rows=rows};return garage.tools end,
 choose=function(id) chosen=id;garage.tools=nil;return true end
}
local C=dofile('mod/lua/ge/extensions/shadetree/controls800.lua')
local function step(dt) C.onUpdate(dt or 0);return C.status() end
local function wait(t) for _=1,math.ceil(t/.05) do step(.05) end end
local function tap(k,v) return C.input(k,v or 1) end
wait(.5)
assert(step().maps.Hands)

-- Chatter: repeated down without up, then a bounce right after release.
tap("use");tap("use")
assert(picks==1 and C.status().held.use)
tap("use",0);tap("use")
assert(picks==1 and not C.status().held.use)
wait(.15);tap("use");tap("use",0)
assert(picks==2)

-- Hold tighten then a menu opens: the held turn stops even if the key up is lost.
wait(.2)
tap("tight")
assert(turns==1 and C.status().held.tight)
panel={}
local s=step()
assert(not s.held.tight and not s.maps.Hands and stops>=1)
local before=turns
panel=nil
step()
assert(C.status().settling)
tap("tight")
assert(turns==before,"click that closed the menu must not turn a bolt")
tap("tight",0)
wait(.3)
assert(not C.status().settling)
tap("tight");tap("tight",0)
assert(turns==before+1)

-- Scroll bursts step once per window and never while a fastener is being held.
wait(.2)
tap("cycle",1);tap("cycle",1);tap("cycle",-1)
assert(scrolls==1)
step(.05);tap("cycle",1)
assert(scrolls==2)
garage.hold={key="bolt1",delta=1}
step(.1);tap("cycle",1)
assert(scrolls==2)
garage.hold=nil

-- Radial: a double-fired TAB keeps it open; it reopens on the last tool for that work.
wait(.3)
assert(tap("wheel") and step().wheel)
assert(tap("wheel") and step().wheel,"bounce must not close the radial")
assert(events.ShadetreeWheel800.selection==1)
assert(C.choose(21) and chosen==21)
step()
tap("use")
assert(picks==2,"click that picked a tool must not also act on the bench")
tap("use",0)
wait(.3)
tap("wheel")
assert(step().wheel and events.ShadetreeWheel800.selection==3)
wait(.2)
assert(tap("wheel"))
assert(not step().wheel and cancels==1)
mode="Shop truck"
wait(.3);tap("wheel")
assert(events.ShadetreeWheel800.selection==1,"other work starts at the top")
-- Held tighten cannot leak into the radial.
tap("pause");wait(.3)
tap("loose")
assert(C.status().held.loose)
tap("wheel");local held=step().held
assert(step().wheel and not held.loose)
tap("pause");tap("loose",0)
mode=nil

-- Busy work ending gets the same settle so a held click does not resume on new work.
wait(.3)
busy=true;step()
tap("tight")
local t=turns
busy=false;step()
tap("tight");tap("tight",0)
assert(turns==t)
wait(.3);tap("tight");tap("tight",0)
assert(turns==t+1)

-- Session end or leaving foot releases everything held.
wait(.2)
tap("use");tap("tight",0);wait(.2);tap("tight")
local r,st=releases,stops
onfoot=false;step()
assert(releases>r and stops>st and not next(C.status().held))
onfoot=true;wait(.3)
tap("tight")
live=false;st=stops;step()
assert(stops>st and not next(C.status().held))
assert(tap("tight",0)==false and tap("use")==false)
live=true;wait(.3)
C.onClientEndMission()
assert(not next(C.status().held) and not next(C.status().maps))
print("PASS hand feel debounce, settle after menus and busy work, held release, scroll throttle and tool recall")
""")
