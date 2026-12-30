"""The engine-drawn map goes off behind the laptop, a race result and the clean HUD, stays off, and comes back once."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
s=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf-8-sig')
p=s[s.index('local mapOff119'):s.index('M.onUpdate=function(...)')]
L=LuaRuntime();L.execute('''
M={};local back,card,hid=0,false,0
guihooks={trigger=function(n) assert(n=="ShadetreeMap119");back=back+1 end}
ui_apps_minimap_minimap={};local map=ui_apps_minimap_minimap
local function show() map.onUpdate=function() end end
map.hide=function() hid=hid+1;map.onUpdate=nil end
shadetree_racing={card119=function() return card end}
'''+p+'''
show();M.map119();assert(map.onUpdate and back==0)
S={computer={}};M.map119();assert(not map.onUpdate)
show();M.map119();assert(not map.onUpdate,"the app put it back");M.map119();assert(hid==2 and back==0)
card=true;S=nil;M.map119();assert(back==0)
card=false;M.map119();M.map119();assert(back==1)
show();M.cleanMap119(true);M.map119();assert(not map.onUpdate);M.cleanMap119(false);M.map119();assert(back==2)
local tools=true
shadetree_dev151={opened=function()return tools end}
show();M.map119();assert(not map.onUpdate and back==2)
show();M.map119();assert(not map.onUpdate)
tools=false;M.map119();M.map119();assert(back==3)
tools=true;show();M.map119();S={computer={}};tools=false;M.map119();assert(back==3)
S=nil;M.map119();assert(back==4)
ui_apps_minimap_minimap=nil;S={computer={}};M.map119()
''');print('PASS')
