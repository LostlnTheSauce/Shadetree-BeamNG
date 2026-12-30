"""Offline stand scene and mechanical integration. Run from project root with lupa."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
lua=LuaRuntime()
lua.execute("""
shadetree_workshop={hint=function(name,s) assert(#name>0 and #s>0) end}
local v={}
v.__index=v
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},v) end
function v.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function v.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function v.__mul(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function v:cross(b)return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x)end
function v:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function v:length() return math.sqrt(self:dot(self)) end
function v:normalized() return self*(1/self:length()) end
local q={}
function quatFromEuler(x,y,z) return setmetatable({angle=y},q) end
function quatFromDir(f,u)return quatFromEuler(0,math.atan2(u.x,u.z),0) end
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
lua.globals().shadetree_assembly=lua.execute((folder/'assembly.lua').read_text())
for mod in ('service','surgery','top'):
    lua.globals()[mod]=lua.execute((folder/f'{mod}.lua').read_text())
lua.execute("""
shadetree_service=service
shadetree_top=shadetree_top or {number117=function(i) return i end}
local t=top.new()
local d={stage="stand",index=0,links={coolant=false,harness=false,gearbox=false},covers={false,false},bolts={},rods={},rockers={},torque={},lifters={}}
for j=1,16 do
 d.bolts[j]=0;d.rods[j]=false;d.rockers[j]=false;d.torque[j]=0;d.lifters[j]=false
end
local S={data={top=t,bottom={crank=true,angle=0},service=d,loc={iron=1,dual=2}},objects={},surgery=true,rot=quatFromEuler(0,0,0),
 mount=vec3(0,0,1),bench=vec3(0,0,1),centre=vec3(1,1,1)}
local rotations={}
local models={}
local function spawn(k,model) assert(not S.objects[k]);models[k]=model; S.objects[k]=true end
local function move(k,p,q) assert(S.objects[k]);S.objects[k]=p;rotations[k]=q end
local function scene()
 local q=quatFromEuler(0,d.index*math.pi/4,0)
 service.position(S,spawn,move,q)
 surgery.position(S,spawn,move,q)
end
local function visible(k) return S.objects[k] and S.objects[k].z>-2 end
local count=0
local function aim(k)
 local p=assert(S.surgeryTargets[k],k)
 local f=vec3(.39,-.54,-.75):normalized()
 local eye=p-f*.75
 core_camera={getPosition=function()return eye end,getForward=function()return f end}
 assert(surgery.target(S,eye,f)==k,k)
 assert(#surgery.label(S,k)>0)
 wall=.03;assert(not surgery.target(S,eye,f));wall=nil
 assert(not surgery.target(S,p-f*4,f))
 surgery.draw(S)
end
local function act(k,delta)
 aim(k)
 assert(top.act(S.data,k,delta or 0))
 assert(top.valid(t))
 scene();count=count+1
end
scene()
for k in pairs(S.surgeryTargets) do aim(k) end
assert(not surgery.target(S,vec3(0,0,5),vec3(0,0,-1)))
for _,key in ipairs({"belt","pump","balancer","cover","seal","chain"}) do act(key);assert(not visible("top_"..key)) end
act("camgear",1);assert(rotations.top_camgear.angle~=0)
act("camgear",-1);assert(rotations.top_camgear.angle==0)
act("camgear");act("crankgear");act("cam")
assert(S.objects.top_cam.y<1 and S.objects.top_cam.z>1.8)
for id=2,5 do
 t.selected=id;t.stock[id]=1;scene()
 act("cam");assert(S.objects.top_cam.y==.31)
 if id<5 then act("cam") end
end
for _,key in ipairs({"crankgear","camgear","chain","seal","cover","balancer","pump","belt"}) do act(key) end
for b=1,2 do
 local start=(b-1)*8
 act("exhaust"..b)
 for i=start+1,start+8 do for j=1,3 do act("bolt"..i,-1) end end
 -- No bolt is picked out as the next one.
 for i=start+1,start+8 do assert(S.surgeryColors["bolt"..i]~=4,"highlighted bolt "..i) assert(not surgery.label(S,"bolt"..i):find("Next"),surgery.label(S,"bolt"..i)) end
 act("head"..b)
 assert(not visible("svc_spring"..(start+1)))
 act("gasket"..b);act("gasket"..b)
 for _,id in ipairs({7,8,9,10,11}) do
   t.selected=id;t.stock[id]=1;scene()
   act("head"..b)
   assert(visible("top_head"..b.."_"..t.head[b]))
   if id>8 then
     for i=start+1,start+8 do
       act("valve"..i);act("spring"..i)
       assert(visible("svc_spring"..i))
       act("spring"..i);act("valve"..i)
     end
   end
   act("head"..b)
 end
 t.selected=6;scene();act("head"..b)
 for j=1,8 do
   local k="bolt"..top.nextBolt(t,b)
   assert(S.surgeryColors[k]~=4)
   for n=1,3 do act(k,1) end
 end
 act("exhaust"..b)
end
assert(not top.fault(t))
for j=1,7 do d.index=j;scene();assert(not next(S.surgeryTargets) and visible("top_cam")) end
d.index=0;S.surgery=false;scene();assert(not next(S.surgeryTargets) and visible("top_cam"))
d.stage="hoist";scene();assert(not next(S.surgeryTargets) and visible("top_cam"))
d.stage="vehicle";scene()
for k in pairs(S.objects) do if k:sub(1,4)=="top_" then assert(not visible(k),k) end end
print("PASS",count,"aimed top-end actions plus parked, rotated and hidden meshes")
""")
