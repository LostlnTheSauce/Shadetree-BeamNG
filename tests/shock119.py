"""The corner bounce point answers from outside the arch, never from over the engine."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
s=Path('mod/lua/ge/extensions/shadetree/coach600.lua').read_text(encoding='utf-8-sig')
p=s[s.index('local function reach119'):s.index('M.reach119=')]
L=LuaRuntime();L.execute('''
local V={};V.__index=V;local function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:normalized() local n=math.sqrt(self:dot(self));return vec3(self.x/n,self.y/n,self.z/n) end
'''+p+'''
for _,n in ipairs{"shock","damp"} do
 local t={[n.."FL"]=vec3(-.8,1.5,.7),[n.."FR"]=vec3(.8,1.5,.7),battery=vec3(.6,1.8,.8)}
 assert(not reach119(t,n.."FR",vec3(.2,2.6,1.6)) and not reach119(t,n.."FL",vec3(0,2.4,1.6)))
 assert(reach119(t,n.."FR",vec3(1.5,1.5,1.6)) and reach119(t,n.."FL",vec3(-1.4,2,1.6)) and reach119(t,n.."FR",vec3(.7,2.8,1.6)))
 assert(not reach119(t,n.."FR",vec3(-1.5,1.5,1.6)) and reach119(t,"battery",vec3(0,2,1)))
end
''');print('PASS')
