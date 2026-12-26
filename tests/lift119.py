"""A leftover mode with nothing in hand never leaves the two-post lift buttons dead. A real held part still does."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
s=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf-8-sig')
part=s[s.index('local logged119'):s.index('-- All realtime input paths and the HUD')]
L=LuaRuntime()
L.execute('''
M={};log_={};at=true;walk=true
function logmsg(t) log_[#log_+1]=t end
gameplay_walk={isWalking=function() return walk end}
core_camera={getPosition=function() end,getForward=function() end}
shadetree_undercar={postAt119=function() return at end}
'''+part+'''
local function bay(t) t.rear1000,t.centre,t.data=true,true,{bay1000={items={p1={}}}};S=t;M.freeLift119();return S end
for k,v in pairs({hold={kind="bolt",key=1},maintenance={},coach={physical=true},diagnosis={physical=true},grip10="gone"}) do
 log_={};assert(bay({[k]=v})[k]==nil,k.." kept");assert(#log_==1 and log_[1]:find(k,1,true))
end
for k,v in pairs({maintenance={held="oil"},coach={held="door"},diagnosis={physical=true,tool="meter"},grip10="p1",hand="quad",carry={}}) do
 assert(bay({[k]=v})[k]==v,k.." dropped")
end
at=false;assert(bay({hold={}}).hold,"only at the buttons");at=true
walk=false;assert(bay({hold={}}).hold);walk=true
assert(bay({hold={},under={}}).hold,"chassis work keeps its own rules")
log_={};S={centre=true,tools={}};M.quietLift119();M.quietLift119();assert(#log_==1 and log_[1]:find("tools"))
''')
# The check has to run before anything decides what is under the crosshair.
f=s[s.index('function M.focus240()'):];assert f.index('M.freeLift119()')<f.index('S.test806')
print('PASS')
