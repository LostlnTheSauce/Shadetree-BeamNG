"""0.15.5 workshop test button. Run the real public functions with a simulated vehicle clock."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
s=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text()
vm=LuaRuntime()
vm.execute("""
local M={}
local velocity=0
local messages={}
local motor={getVelocity=function()return {length=function()return velocity end} end,queueLuaCommand=function(self,c)messages[#messages+1]=c end}
local S={data={serial=117,service={covers={true,true},stage='vehicle'}},centre=true}
local reading={id=117,rpm=750}
local function vehicle()return motor end
local function sync()end
local function note(x) S.message=x end
gameplay_walk={isWalking=function()return true end}
"""+s[s.index('function M.stop806()'):s.index('local function finish()',s.index('function M.stop806()'))]+"""
local function ign(i) return messages[#messages]:find("setIgnitionLevel("..i..")",1,true) end
assert(M.run806(806) and ign(3))
for j=1,30 do M.tick806(0) end
assert(ign(3) and S.test806.start==4)
M.tick806(.1);assert(ign(3),"reject stale rpm")
reading={id=117,rpm=350}
for j=1,19 do M.tick806(.1) end
assert(S.test806.start and ign(3),"still cranking after 2 simulated seconds")
reading={id=117,rpm=655};M.tick806(.1);assert(ign(2))
M.tick806(.71);assert(S.test806 and S.message:find("running") and M.run806(807))
M.tick806(.5);assert(not S.test806.gas)
assert(M.run806(806) and not S.test806 and ign(0))
reading={id=117,rpm=0};assert(M.run806(806))
for j=1,41 do M.tick806(.1) end
assert(ign(2));M.tick806(.75);assert(ign(0) and not S.test806 and S.message:find("Did not catch"))
assert(M.run806(806));velocity=.3;M.tick806(.1);assert(not S.test806 and ign(0))
velocity=0;S.fault=-1;assert(not M.run806(806) and not S.test806)
""")
print('PASS test start, simulated time, stale rpm, release on catch, short blip, failed start, movement and fault interlock')

