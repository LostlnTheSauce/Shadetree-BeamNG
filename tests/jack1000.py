"""Floor jack stows against the side wall outside chassis work and returns under the car for undercar mode."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length()return math.sqrt(self:dot(self)) end
function V:normalized()return self*(1/self:length())end
-- Yaw-only quaternion stand-in, enough to check where the jack handle points.
local Q={}
function Q.__mul(a,b)
 if getmetatable(b)==Q then return setmetatable({yaw=a.yaw+b.yaw},Q) end
 local c,s=math.cos(a.yaw),math.sin(a.yaw)
 return vec3(b.x*c-b.y*s,b.x*s+b.y*c,b.z)
end
function quatFromEuler(x,y,z)return setmetatable({yaw=z or 0},Q)end
function quatFromDir()return quatFromEuler(0,0,0)end
core_camera={getPosition=function()return vec3(0,0,1.6) end,getForward=function()return vec3(0,1,0) end}
shadetree_chassis={lift=function(S,h)S.raise=h;return true,"OK" end,hubs=function()return {} end}
""")
vm.globals().shadetree_business=vm.execute(Path('mod/lua/ge/extensions/shadetree/business.lua').read_text())
vm.globals().shadetree_undercar=vm.execute(Path('mod/lua/ge/extensions/shadetree/undercar.lua').read_text())
vm.execute("""
local M=shadetree_undercar
local d={service={stage='vehicle'}}
local c=M.ensure(d)
d.business.economy=true
local S={data=d,rot=quatFromEuler(0,0,0),centre=vec3(0,0,0),objects={}}
local spawns,poses,rots={},{},{}
local function spawn(k,m)assert(not S.objects[k],k);S.objects[k]=true;spawns[k]=(spawns[k] or 0)+1 end
local function move(k,p,r)assert(S.objects[k] and p.x and r);poses[k]=p;rots[k]=r end
local function refresh() M.position(S,spawn,move,S.rot) end
local JACK,RAM="und_jack_u5jack","und_ram_u5ram"
local function near(a,b) return math.abs(a-b)<1e-6 end
local function stowed()
 local p,r=poses[JACK],rots[JACK]
 if not p or not near(p.x,-2.1) or not near(p.y,-3.15) or not near(p.z,0) then return false end
 -- u5jack bounds: x -1.051..0.086, y +-0.142. Every corner must hug the wall, far from car and foot path.
 for _,x in ipairs({-1.051,.086}) do for _,y in ipairs({-.142,.142}) do
  local q=p+r*vec3(x,y,0)
  assert(q.x<-1.9 and q.x>-2.3,"jack sticks out from wall "..q.x)
 end end
 return true
end
local function hidden(k) return not poses[k] or poses[k].z<0 end
local function noRig()
 for k,p in pairs(poses) do if k:match("^und_") and k~=JACK and not k:match("^und_post") and not k:match("^und_fold") then assert(p.z<0,"left behind "..k) end end
 assert(hidden(RAM) and not (S.underTargets or {}).jack)
end
-- Old save / fresh bay: jack parked at the wall even without a lift or other equipment.
refresh()
assert(stowed(),"jack not parked at wall");noRig()
refresh();assert(spawns[JACK]==1)
-- Undercar mode brings the same jack back under the car.
assert(M.toggle(S));refresh()
local p=poses[JACK]
assert(p.x>-1 and p.x<0 and math.abs(p.y)<1 and near(rots[JACK].yaw,0),"jack not back under car")
assert(S.underTargets.jack and spawns[JACK]==1)
-- Raise on the jack: ram shows, no leaving while lifted.
S.under.lift='jack';S.raise=.33;refresh()
assert(near(poses[RAM].z,.33))
assert(not M.toggle(S))
-- Lifted outside undercar mode never parks the jack at the wall.
local u=S.under;S.under=nil;refresh()
assert(not stowed() and hidden(JACK))
S.under=u;S.lifting=true;S.raise=0;u.lift=nil;u.descending='jack';refresh()
assert(not hidden(RAM))
S.lifting=nil;u.descending=nil;refresh()
assert(hidden(RAM))
-- Lower and stow: jack returns to the wall, no ram, stands or trans jack left around the car.
assert(M.toggle(S));refresh()
assert(stowed());noRig()
-- Lift owned: posts park, jack still at wall.
c.postLift=true;refresh()
assert(stowed() and poses["und_post1_u5post"] and poses["und_post1_u5post"].z>=0)
assert(M.toggle(S));refresh();assert(poses[JACK].x>-1)
assert(M.toggle(S));refresh();assert(stowed());noRig()
assert(spawns[JACK]==1)
print("Floor jack parks at the wall and returns for chassis work.")
""")
