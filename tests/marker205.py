"""The stock grid marker should be unchanged outside the workshop."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm = LuaRuntime()
vm.globals().B = vm.execute(Path('mod/lua/ge/extensions/shadetree/bay.lua').read_text(encoding='utf8'))
vm.execute("""
local material={color='White',updates=0}
function material:getID()return 1 end
function material:getField(field,i)assert(field=='baseColorFactor' and i==0);return self.color end
function material:setField(field,i,c)self.color=c end
function material:flush()end
function material:reload()self.updates=self.updates+1 end
scenetree={findObject=function(k)assert(k=="sg_gizmo");return material end}
local level='west_coast_usa'
function getCurrentLevelIdentifier()return level end
local vec={}
vec.__index=vec
vec.__eq=function()error("unexpected vector comparison")end
function vec:dot(a)return self.x*a.x+self.y*a.y+self.z*a.z end
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},vec)end
local q=setmetatable({},{__mul=function(_,v)return v end})
B.marker(vec3(0,0,0),q)
assert(material.updates==0)
level='smallgrid'
B.marker(vec3(30,0,0),q)
assert(material.updates==0)
local origin=vec3(0,0,0)
B.marker(origin,q);B.marker(origin,q)
assert(material.updates==1 and material.color~='White')
B.marker(nil);B.marker(nil)
assert(material.updates==2 and material.color=='White')
B.marker(origin,q)
material.color='changed elsewhere'
B.marker(nil)
assert(material.color=='changed elsewhere')
print('PASS grid marker scope, repeated updates, exit and external changes')
""")
