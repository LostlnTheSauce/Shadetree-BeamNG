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
function v:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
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
function quatFromDir(f,up) return quatFromEuler(0,math.atan2(up.x,up.z),0) end
function castRayStatic() return wall or 3 end
ColorF=function(...)return {...} end
ColorI=ColorF
debugDrawer={drawSphere=function() end,drawTextAdvanced=function(self,p,s)assert(#s>0) end}
""")
folder=Path('mod/lua/ge/extensions/shadetree')
lua.globals().shadetree_assembly=lua.execute((folder/'assembly.lua').read_text())
for mod in ('service','surgery','top','bottom','shortblock'):
    lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text())
lua.execute('''
local M,B=shadetree_shortblock,shadetree_bottom
local b=B.new()
local t=shadetree_top.new()
local d={stage="stand",index=0,links={coolant=false,harness=false,gearbox=false},covers={true,true},bolts={},rods={},rockers={},torque={},lifters={}}
for i=1,16 do
 d.bolts[i]=3;d.rods[i]=true;d.rockers[i]=true;d.torque[i]=3;d.lifters[i]=true
end
local S={data={service=d,top=t,bottom=b},shortblock=true,objects={},rot=quatFromEuler(0,0,0),
 mount=vec3(0,0,1),bench=vec3(0,0,1),centre=vec3(1,1,1)}
local models,locations,rotations,scales={},{},{},{}
function scenenode(key)
 return {setScale=function(self,v) scales[key]=v end}
end
scenetree={findObjectById=scenenode}
local function spawn(k,m) assert(not S.objects[k] and m);S.objects[k]=k;models[k]=m end
local function move(k,p,r) assert(S.objects[k] and p and r);locations[k]=p;rotations[k]=r end
local function draw()
 local q=quatFromEuler(0,d.index*math.pi/4,0)
 shadetree_service.position(S,spawn,move,q)
 shadetree_surgery.position(S,spawn,move,q)
 M.position(S,spawn,move,q)
end
local steps=0
local function act(k,delta)
 draw()
 local p=assert(S.bottomTargets[k],k)
 local f=vec3(.29,.73,.23):normalized()
 local hit=M.target(S,p-f*1.37,f)
 assert(hit==k,k.." found "..tostring(hit))
 assert(M.label(S,k))
 assert(not M.target(S,p-f*4,f))
 wall=.01;assert(not M.target(S,p-f*1.37,f));wall=nil
 local ok,why=B.act(S.data,k,delta or 0)
 assert(ok,why)
 assert(B.valid(b))
 steps=steps+1
end
local function bolts(k,n,delta)
 for i=1,n do for j=1,3 do act(k..i,delta) end end
end
for _,kind in ipairs({"stock","383"}) do
 local engine=B.new(kind)
 for i=1,8 do
   local low,high=1,0
   for a=0,719 do
     engine.angle=a
     local pin,wrist,h=M.slider(engine,i)
     low=math.min(low,h);high=math.max(high,h)
     assert(pin.y==wrist.y)
     local side=i<=4 and -1 or 1
     assert(math.abs(wrist.x-side*(wrist.z+.379))<1e-8,"wrist outside bank")
     assert(math.abs((wrist-pin):length()-engine.rod*.0254)<.00006,"changing rod length")
     assert(math.abs((wrist.z+.379)*math.sqrt(2)-h)<.00006,"off-axis travel")
   end
   assert(math.abs(high-low-engine.stroke*.0254)<1e-7)
 end
end
local lifts={}
for i=1,48 do
 d.index=i%8;act("turn",1);draw()
 assert(math.abs(rotations.top_cam.angle-(-b.angle/2+45*d.index)*math.pi/180)<1e-6)
 for j=1,16 do
   local h=M.lift(S.data,j)
   local v=scales["svc_spring"..j].z
   assert(math.abs(1-v-h/.06)<1e-7)
   if h>.009 then lifts[j]=true end
 end
end
assert(b.angle==0)
for i=1,16 do assert(lifts[i]) end
t.chain=false
for i=1,16 do assert(M.lift(S.data,i)==0) end
t.head={0,0};t.cover=false;t.crankgear=false
act("oil",-1);act("coolant",-1)
d.index=4
bolts("panBolt",8,-1)
act("pan");act("panSeal");act("pickup");act("pump");act("filter")
act("flywheel");act("frontSeal");act("rearSeal")
bolts("rodBolt",16,-1)
for i=1,8 do act("rodCap"..i);act("piston"..i) end
bolts("mainBolt",10,-1)
for i=1,5 do act("main"..i) end
act("crank")
draw()
-- With a head off, only the pistons and rods of that bank stay in view.
for k,v in pairs(locations) do if k:match("^bt_") then
 local i=tonumber(k:match("^bt_piston(%d)$") or k:match("^bt_rod(%d)$") or k:match("^bt_rodCap(%d)$"))
 assert(i and S.data.top.head[i>4 and 2 or 1]==0 or v.z<0,k)
end end
act("crank")
for i=1,5 do act("main"..i) end
bolts("mainBolt",10,1)
for i=1,8 do act("piston"..i);act("rodCap"..i) end
bolts("rodBolt",16,1)
act("rearSeal");act("frontSeal");act("flywheel");act("filter");act("pump");act("pickup");act("panSeal");act("pan")
bolts("panBolt",8,1);act("oil");assert(not B.act(S.data,"coolant",0) and b.coolant==0)
assert(not B.fault(b))
S.shortblock=false;draw();assert(not next(S.bottomTargets))
d.stage="vehicle";draw()
-- With a head off, only the pistons and rods of that bank stay in view.
for k,v in pairs(locations) do if k:match("^bt_") then
 local i=tonumber(k:match("^bt_piston(%d)$") or k:match("^bt_rod(%d)$") or k:match("^bt_rodCap(%d)$"))
 assert(i and S.data.top.head[i>4 and 2 or 1]==0 or v.z<0,k)
end end
print("PASS "..steps.." aimed actions, 16 valve cycles, 11520 slider samples and factory teardown/rebuild")
''')
