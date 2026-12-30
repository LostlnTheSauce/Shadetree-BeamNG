"""Real roller controller with physical input samples and simulated save failures."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime();vm.execute("function vec3()return {} end")
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
src=Path('mod/lua/ge/extensions/shadetree')
for name in ('business','service','undercar','garage290','rollers'):
    vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text(encoding='utf8'))
rig=Path('tests/rollers100.py').read_text().split('l.globals().G=')[1].split('"""')[1].split('G.location')[0]
vm.execute(rig+"""
local M,G=shadetree_garage290,shadetree_rollers
local d={business={cash=1200,economy=true,journal={}}}
local b=d.business
assert(M.valid(d) and M.access(d))
M.fresh(d)
assert(not M.access(d))
local function fail() return false end
local function pass(x) return x==d and M.valid(x) end
assert(not M.buy(d,1,fail) and b.cash==1200 and not M.access(d))
assert(not M.buy(d,2,pass) and not M.buy(d,3,pass))
local function bind(save,id) G.location(vec3(0,0,0),I,false,"353",d,save,id) end
bind(pass,17);assert(not G.toggle())
assert(M.buy(d,1,pass) and M.access(d) and not M.buy(d,1,pass) and b.cash==1160)
bind(pass,18);assert(not G.toggle())
bind(pass,17)
local function sweep(n,len,rc)
 assert(G.toggle())
 for i=1,len do G.reading(17,n,1,1900+i*48,70+i*3,250,38+i*.3,1,2,1) end
 G.reading(17,n,rc);G.onUpdate(.2,.2)
 assert(G.status().state=="results")
 if rc<0 then assert(G.status().peakHP==0 and #G.status().points==0) end
 assert(G.toggle())
end
sweep(1,4,0);sweep(2,36,-5)
assert(b.dyno290.credit)
bind(fail,17);sweep(3,36,0)
assert(b.dyno290.credit)
bind(pass,17);sweep(4,36,0)
assert(not b.dyno290.credit and b.dyno290.pulls==1 and not G.toggle())
b.cash=3300
assert(M.buy(d,1,pass) and M.view(d).price==1720 and M.view(d).rentCredit==40)
assert(M.buy(d,2,pass) and b.cash==1540 and not M.buy(d,2,pass))
assert(not M.buy(d,3,fail) and b.cash==1540 and not M.view(d).lift)
assert(M.buy(d,3,pass) and b.cash==65 and M.view(d).lift and not M.buy(d,3,pass))
sweep(5,36,0);assert(M.access(d))
local proof
shadetree_speedshop340={result=function(_,_,hp,rise) proof={hp=hp,rise=rise} end}
assert(G.toggle())
for i=1,15 do G.reading(17,6,1,1900+i*48,310,350,38+i*.3,1,2,1) end
for i=1,36 do G.reading(17,6,1,1900+i*48,186,250,46+i*.3,1,3,1) end
G.reading(17,6,0);G.onUpdate(.2,.2)
assert(proof and proof.hp==186 and proof.rise>=800 and G.status().peakHP==310)
assert(G.toggle())
b.dyno290.credit=true;assert(not M.valid(d))
print("PASS new and existing careers, one-pull credit, repeat safety, rollback, upgrade credit, lift")
""")


