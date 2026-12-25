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
