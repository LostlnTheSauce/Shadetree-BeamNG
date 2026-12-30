"""Exercise the lifetime of overlapping garage shadows without changing map data."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

vm = LuaRuntime();vm.execute('package.path="mod/lua/common/?.lua;"..package.path;extensions={}')
vm.execute("""
local V = {}
V.__index = V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
function V.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function V:length() return math.sqrt(self.x^2+self.y^2+self.z^2) end
function quatFromDir() return {} end
""")
for name in ("loft130","world700"):
    vm.globals()["shadetree_"+name] = vm.execute(Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf8"))
vm.execute("""
local W=shadetree_world700
local home=vec3(-209.85,-28.45,120.9)
local pos=home
local s={centre=home,loft130=true}
local walking,level=true,"west_coast_usa"
gameplay_walk={isWalking=function() return walking end}
core_camera={getPosition=function() return pos end}
function getCurrentLevelIdentifier() return level end
local all,scans={},0
local function light(id,dist,hidden,shadow,height)
 local o={hidden=hidden,shadow=shadow}
 function o:getID() return id end
 function o:getClassName() return "SpotLight" end
 function o:getPosition() return vec3(home.x+dist,home.y,home.z+(height or 6)) end
 function o:getField(field) assert(field=="castShadows");return self.shadow end
 function o:setField(field,index,val) assert(field=="castShadows");self.shadow=val end
 function o:isHidden() return self.hidden end
 all[id]=o
 return o
end
local near=light(1,2,false,"1")
local nextLight=light(2,10,false,"1")
local hidden=light(3,10,true,"1")
local distant=light(4,150,false,"1")
local beyond=light(8,900,false,"1")
local deleted=light(5,70,false,"1")
local off=light(6,60,false,"0")
local low=light(7,10,false,"1",1)
local function find(id) return all[id] end
scenetree={findObject=find,findObjectById=find,findClassObjects=function(kind)
 scans=scans+1
 local out={}
 for id,o in pairs(all) do if o:getClassName()==kind then table.insert(out,id) end end
 return out
end}
local function unchanged()
 assert(beyond.shadow=="1")
 assert(near.shadow=="1")
 assert(off.shadow=="0")
end
local function open()
 W.shopLights502(s)
 unchanged();assert(nextLight.shadow=="0")
end
local function restored() assert(hidden.shadow=="1" and distant.shadow=="1" and low.shadow=="1");unchanged();assert(nextLight.shadow=="1") end
open();assert(low.shadow=="0" and distant.shadow=="0")
for i=1,200 do open() end
assert(scans==1 and deleted.shadow=="0")
all[5]=nil
pos=vec3(home.x+18,home.y,home.z);open()
pos=vec3(home.x+21,home.y,home.z);W.shopLights502(s);restored()
pos=home;open();walking=false;W.shopLights502(s);restored()
walking=true;open();editor={active=true};W.shopLights502(s);restored()
editor.active=false;open();W.shopLights502(nil);restored()
open();W.onExtensionUnloaded();restored()
open();W.onClientEndMission() -- the map unloads with its lamps
for _,o in pairs(all) do o.shadow=o==off and "0" or "1" end
W.shopLights502(nil);restored()
level="other";W.shopLights502(s);restored()
print("PASS closest shadow, overlap, hidden and distant lights, no repeated scans, camera, driving, editor, unloading and other maps")
""")
