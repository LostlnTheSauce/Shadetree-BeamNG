"""Offline crank-slider, timing, scene and mechanical integration. Run from project root with lupa."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute("""
local v={}
v.__index=v
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},v) end
function v.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function v.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function v.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function v:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function v:length() return math.sqrt(self:dot(self)) end
function v:normalized() return self*(1/self:length()) end
local q={}
function quatFromEuler(x,y,z) return setmetatable({angle=y},q) end
function q.__mul(a,b)
 if b.angle then return quatFromEuler(0,a.angle+b.angle,0) end
 local s,c=math.sin(a.angle),math.cos(a.angle)
 return vec3(b.x*c+b.z*s,b.y,b.z*c-b.x*s)
end
function castRayStatic() return wall or 3 end
ColorF=function(...)return {...} end
ColorI=ColorF
debugDrawer={drawSphere=function() end,drawTextAdvanced=function(self,p,s)assert(#s>0) end}
""")
folder=Path('mod/lua/ge/extensions/shadetree')
for mod in ('service','surgery','top','bottom','shortblock','handling','shop'):
    lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text())
lua.execute("""
local M,B,T=shadetree_handling,shadetree_bottom,shadetree_top
local b,t=B.new(),T.new()
local d={stage="stand",index=0,covers={false,false},rods={},rockers={},lifters={}}
local S={data={service=d,top=t,bottom=b,loc={iron=2,dual=5}},surgery=true,objects={},rot=quatFromEuler(0,0,0),
 mount=vec3(-1.95,.78,1.18),bench=vec3(0,0,1),centre=vec3(0,0,0)}
local models,loc={},{}
local function spawn(k,m) assert(not S.objects[k] and m);S.objects[k]=k;models[k]=m end
local function move(k,p,r) assert(S.objects[k] and p and r);loc[k]=p end
local eye,f
function quatFromDir() return S.rot end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
gameplay_walk={isWalking=function() return true end}
shadetree_workshop={hint=function(k,s) assert(#s>0) end}
scenetree={findObjectById=function(k) return {setScale=function()end} end}
local function scene()
 shadetree_surgery.position(S,spawn,move,S.rot)
 shadetree_shortblock.position(S,spawn,move,S.rot)
 M.position(S,spawn,move)
 assert(T.valid(t) and B.valid(b))
end
local steps=0
local function use(k,delta,expected)
 scene()
 if type(k)=='number' then
   eye=vec3(-1.98,-2.62,1.65)
   f=(vec3(-3.15+.32*k,-1.72,k==4 and 1.10 or 1)-eye):normalized()
 else
   local p=assert((S.surgery and S.surgeryTargets or S.bottomTargets)[k],k)
   f=vec3(.29,.73,.23):normalized()
   eye=p-f*1.37
 end
 if type(k)=='number' or S.carry then assert(M.draw(S)) end
 local ok,msg=M.act(S,eye,f,delta or 0)
 assert(ok==(expected~=false),tostring(k).." "..tostring(msg))
 scene()
 steps=steps+1
end
for i=1,16 do t.bolt[i]=0 end
for _,k in ipairs({'exhaust1','exhaust2','belt','pump','balancer','cover','seal','chain','camgear','crankgear'}) do
 local ok,msg=T.act(S.data,k,0);assert(ok,msg)
end
assert(shadetree_shop.buy(S.data,3,true))
assert(shadetree_shop.buy(S.data,10,true))
use('cam')
assert(S.carry.id==1 and t.cam==0 and loc.top_cam.z<0)
use('cam',1);assert(S.carry.angle>0)
use('head1',0,false)
use(1)
assert(not S.carry and t.stock[1]==1)
use('cam',0,false)
for _,endY in ipairs({-2.02,-1.42}) do
  eye=vec3(-1.95,-2.62,1.65)
  f=(vec3(-2.83,endY,.962)-eye):normalized()
  assert(M.act(S,eye,f,0) and S.carry.kind==1)
  assert(M.act(S,eye,f,0) and not S.carry)
end
use(1,1);use(1);assert(S.carry.id==3 and (not loc.pick_camshaft3 or loc.pick_camshaft3.z<0))
use('cam');assert(t.cam==3 and not S.carry and t.stock[3]==0)
use('head1');assert(S.carry.id==6 and t.head[1]==0)
use(2);use(2,1);use(2);assert(S.carry.id==10)
use('head1');assert(t.head[1]==2 and not t.valve[1])
use('head1');assert(S.carry.id==10);use(2)
use('head2');use(2)
S.surgery=false;S.shortblock=true
for i=1,8 do b.panBolt[i]=0 end
for _,k in ipairs({'pan','panSeal','pickup','pump','flywheel','rearSeal','frontSeal'}) do assert(B.act(S.data,k,0)) end
for i=1,16 do b.rodBolt[i]=0 end
for i=1,8 do
 assert(B.act(S.data,'rodCap'..i,0))
 use('piston'..i);assert(S.carry.rod==5 and S.carry.id==7)
 use(4);assert(b.stock[7]==i and b.stock[5]==i)
end
for i=1,10 do b.mainBolt[i]=0 end
for i=1,5 do assert(B.act(S.data,'main'..i,0)) end
use('crank');assert(S.carry.id==3)
use(3)
assert(B.buy(S.data,4));use(3)
assert(S.carry.id==4)
use('crank',0,false);assert(S.carry.id==4 and b.stock[4]==1)
use(3);use(3,1);use(3);use('crank')
assert(b.crank and b.crankId==3 and b.stock[3]==0 and b.stock[4]==1)
for i=1,5 do assert(B.act(S.data,'main'..i,0)) end
for i=1,10 do b.mainBolt[i]=3 end
for i=1,8 do use(4);use('piston'..i);assert(b.stock[7]==8-i and b.stock[5]==8-i) end
use(4,0,false)
use(1)
S.carry=nil;scene()
assert(loc.pick_camshaft.z>0 and loc.carry_camshaft.z<0 and loc.carry_camshaft3.z<0 and t.stock[1]==1)
print('PASS',steps,'physical handling actions, fit, rotate, rejection, stock conservation and auto-stow')
""")
