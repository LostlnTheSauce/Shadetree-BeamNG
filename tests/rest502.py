"""Test parked placement scheduling with a moving door and a sleeping engine."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

text = Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf8')
block = text[text.index("function M.place410("):text.index("local function tick(dt,dtSim)")]
vm = LuaRuntime()
vm.execute("""
local M,reading={},{}
local full,panels,time=0,0,0
local delta=0
local pos=setmetatable({},{__sub=function()return {length=function()return delta end} end})
local v={getPosition=function()return pos end}
local s={centre=true,rear1000=true,stats805={moved=0}}
local shadetree_coach600={position=function()panels=panels+1 end}
local function position(_,sim)
 full=full+1
 time=time+sim
 s.panelMoves502=4
 s.stats805.moved=s.stats805.moved+4+(s.other or 0)
 shadetree_coach600.position()
end
""" + block + """
local function frame() M.place410(s,v,.02,.02) end
for i=1,7 do frame() end
assert(full==2 and panels==7 and math.abs(time-.14)<.00001)
delta=.1;frame();assert(full==3)
delta=0;reading.rpm=600;frame();frame();assert(full==5 and not s.rest410)
reading.rpm=0;s.other=1;frame();frame();assert(full==7 and not s.rest410)
s.other=nil;frame();frame();assert(full==8 and s.rest410)
s.carry=true;frame();frame();assert(full==10 and not s.rest410)
print('PASS panel-only motion, elapsed time, chassis displacement, engine, other parts and carrying')
""")
# 1.8.0: a carburettor lifted off its seat and put back within one pass is not motion
move = text[text.index("local function move(k,p,q,scale)"):text.index("local function slot(i,seal)")]
vm.execute("""
local M,S={fitout095={stored=function() return false end}},nil
local writes=0
local function mesh() return {setHidden=function() end,setScale=function() end,setPosRot=function() writes=writes+1 end} end
local list={a=mesh(),door=mesh(),b=mesh()}
scenetree={findObjectById=function(id) return list[id] end}
""" + move + """
local reading={}
local full,x,door,b=0,0,0,0
local function at(n) return {x=n,y=0,z=0} end
local q={x=0,y=0,z=0,w=1}
local pos=setmetatable({},{__sub=function()return {length=function()return 0 end} end})
local v={getPosition=function()return pos end}
local shadetree_coach600={position=function() local before=S.stats805.moved;S.panels180=true;move("door",at(door),q);S.panels180=nil;S.panelMoves502=S.stats805.moved-before end}
local function position() full=full+1;move("a",at(5),q);move("a",at(6),q);move("b",at(b),q);shadetree_coach600.position() end
""" + block + """
S={centre={z=0},rear1000=true,objects={a="a",door="door",b="b"}}
local function frame() M.place410(S,v,.02,.02) end
frame();frame();assert(S.rest410 and not S.rest410.panels,"flicker kept the garage awake")
local n,w=full,writes;for i=1,5 do frame() end;assert(full<=n+1 and writes<=w+2)
S.rest410=nil;b=.0001;frame();assert(S.rest410,"creep")
S.rest410=nil;b=.5;frame();assert(not S.rest410,"a real move must stay at full rate");frame();assert(S.rest410)
S.rest410=nil;door=1;frame();assert(S.rest410 and S.rest410.panels,"swinging door")
print('PASS a piece moved twice in one pass, spring creep, real moves and doors')
""")
# 1.8.0: a loose part in the hands follows at full rate, the rest of the shop does not
vm.execute("""
local M,S,reading={},nil,{}
local full,loose,engine=0,0,0
local pos=setmetatable({},{__sub=function()return {length=function()return 0 end} end})
local v={getPosition=function()return pos end}
local spawnProp,move
shadetree_bay1000={position=function(s) loose=loose+1;s.stats805.moved=s.stats805.moved+1;s.pose805.part.x=loose
 if s.net180 then s.net180.part={1,nil,loose-1,0,0,0,0,0,1,false,s.panels180 or false} end end}
local function position() full=full+1;S.panels180="loose";shadetree_bay1000.position(S);S.panels180=nil
 if engine>0 then S.stats805.moved=S.stats805.moved+1;S.net180=S.net180 or {};S.net180.other={1,nil,0,0,0,0,0,0,1,false,false} end end
""" + block + """
S={centre={z=0},rear1000=true,stats805={moved=0},pose805={part={id=1,x=0,y=0,z=0,a=0,b=0,c=0,w=1,buried=false},other={id=1,x=9,y=0,z=0,a=0,b=0,c=0,w=1,buried=false}}}
local function frame() M.place410(S,v,.02,.02) end
S.grip10="a";for i=1,6 do frame() end;assert(full<=2 and loose==6,"the held part must move every frame")
S.grip10="b";local n=full;frame();assert(full==n+1,"another part wakes the shop once")
S.grip10=nil;frame();assert(full==n+2 and not S.rest410,"a part let go and still moving keeps the shop awake")
S.grip10="a";S.carry=true;n=full;frame();frame();assert(full==n+2);S.carry=nil
engine=1;frame();n=full;frame();frame();assert(full==n+2,"something else moved")
print('PASS a held part at full rate, other parts and an awake shop')
""")
