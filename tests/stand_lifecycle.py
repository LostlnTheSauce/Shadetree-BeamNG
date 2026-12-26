"""Offline transfer checks. Run with lupa from the repository root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
modules=Path('mod/lua/ge/extensions/shadetree')
for script in ('bottom','fleet','top','ignition','assembly','stand'):
    path=modules/f'{script}.lua'
    if path.is_file():
        lua.globals()['shadetree_'+script]=lua.execute(path.read_text(encoding='utf8'))
lua.globals().serviceSource=(modules/'service.lua').read_text()
lua.execute("""
local V={}
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__index=V
V.__mul=function(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function V:normalized() return self*(1/self:length()) end
function V:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length() return math.sqrt(self:dot(self)) end
function quatFromEuler() return setmetatable({},{__mul=function(q,p) return p end}) end
local wall=3
function castRayStatic() return wall end
local v={speed=0,alpha={barstow_engine_v8_smallblock=.68,barstow_radhose_v8=.95}}
function v:getVelocity() return {length=function() return self.speed end} end
function v:getJBeamFilename() return 'barstow' end
function v:getMeshAlpha(k) return self.alpha[k] end
function v:setMeshAlpha(a,k) self.alpha[k]=a end
local data={vdata={flexbodies={}}}
core_vehicle_manager={getVehicleData=function(id) assert(id==3);return data end}
local M,A=shadetree_stand,shadetree_assembly
local S={data=A.new(),id=3,objects={},rot=setmetatable({},{__mul=function(q,p) return p end})}
assert(not M.toggle(nil,v))
assert(not M.toggle(S,v))
S.centre=vec3(1,2,3)
assert(not M.toggle(S,v))
for k in pairs(v.alpha) do table.insert(data.vdata.flexbodies,{mesh=k}) end
function quatFromDir(f,up)
 assert(math.abs(f:length()-1)<.0001 and math.abs(up:length()-1)<.0001 and math.abs(f:dot(up))<.0001)
 local right=f:cross(up)
 return setmetatable({},{__mul=function(q,p)
   if not p.x then return q end
   return right*p.x+f*p.y+up*p.z
 end})
end
assert(not M.rotate(S,1))
local function spawn(k) assert(not S.objects[k]);S.objects[k]=true end
local function move(k,p,q) assert(S.objects[k] and (q==S.rot or q==S.transfer.rot));S.objects[k]=p end
local function redraw() M.position(S,v,spawn,move) end
redraw()
assert(S.objects.longblock.z<0)
v.speed=1
assert(not M.toggle(S,v))
v.speed=0;S.hand="ratchet"
assert(not M.toggle(S,v))
S.hand=nil
local d=S.data
d.loc.carb,d.loc.quad,d.loc.iron,d.loc.dual=9,0,8,0
d.owned.quad.jet=3
assert(M.resume(S,v) and not S.transfer)
assert(not M.toggle(S,v))
local service=d.service
service.mounts={0,0}
service.links={coolant=false,harness=false,gearbox=false}
d.links.fuel=false
assert(A.valid(d) and A.canLift(d))
local alpha=v.alpha
local function checkRestored()
 assert(alpha.barstow_engine_v8_smallblock==.68 and alpha.barstow_radhose_v8==.95)
end
local function reload(stage,index)
 local before=S.transfer.mount
 M.finish(S,v)
 checkRestored()
 assert(not S.transfer and service.stage==stage and service.index==index)
 assert(M.resume(S,nil))
 redraw()
 checkRestored()
 local diff=S.objects.longblock-before
 assert(math.abs(diff.x)+math.abs(diff.y)+math.abs(diff.z)<1e-8)
 M.finish(S,nil)
 assert(M.resume(S,v))
 assert(M.resume(S,v))
 redraw()
 assert(alpha.barstow_engine_v8_smallblock==0 and alpha.barstow_radhose_v8==0)
 assert(S.transfer.stage==stage and S.transfer.index==index)
 assert(A.valid(d))
end
local saved=data.vdata.flexbodies
data.vdata.flexbodies={}
assert(not M.toggle(S,v) and service.stage=="vehicle" and not S.transfer)
data.vdata.flexbodies=saved
local svc=assert(loadstring(serviceSource))()
local count=0
local function targets(q,n)
 S.service=true;S.mount=S.transfer and S.transfer.mount or vec3(1,2,3)
 S.bench=vec3(0,0,1);S.pos={fuel=vec3(1.05,2.05,3.1)}
 svc.position(S,spawn,function(k,p) assert(S.objects[k]);S.objects[k]=p end,q)
 local f=q*vec3(.6,0,-.8)
 local seen=0
 for k,p in pairs(S.serviceTargets) do
   seen=seen+1
   local eye=p-f*.7
   assert(svc.target(S,eye,f)==k,k)
   assert(#svc.label(S,k)>5 and k~="coolant")
   wall=.01;assert(not svc.target(S,eye,f));wall=3
   assert(not svc.target(S,p-f*4,f))
 end
 assert(seen==n,seen..' vs '..n)
 count=count+seen
end
targets(S.rot,10)
for i=1,40 do
 assert(M.toggle(S,v));redraw()
 assert(service.stage=="hoist" and S.objects.longblock==S.objects.liftChains)
 assert(not M.rotate(S,1))
 reload("hoist",0)
 assert(M.toggle(S,v));redraw()
 assert(S.transfer.stage=='stand' and S.objects.liftChains.z<0)
 assert(S.objects.longblock.z==S.objects.engineStand.z)
 assert(not M.rotate(S,0))
 local origin=S.transfer.mount
 local jet=i%3+1
 S.data.owned.quad.jet=jet
 for index=1,8 do
   if i<=5 then
     local saved=S.data
     local t=A.new()
     S.data=t
     t.service.stage='stand'
     if i>1 then t.service.covers={false,false};t.service.bolts={0,0,0,0,0,0,0,0} end
     for j=1,16 do
       if i>2 then t.service.rockers[j]=false;t.service.torque[j]=0 end
       if i>3 then t.service.rods[j]=false end
       if i>4 then t.service.lifters[j]=false end
     end
     targets(S.transfer.rot,({10,18,34,34,18})[i])
     S.data=saved
   end
   assert(M.rotate(S,1));redraw()
   local delta=S.objects.longblock-origin
   assert(math.abs(delta.x^2+(delta.z+.34)^2-.34^2)<1e-8)
   if index==4 then assert(math.abs(delta.z+.68)<1e-8) end
   if index<8 then assert(not M.toggle(S,v)) end
   reload("stand",index%8)
 end
 assert(S.transfer.index==0 and S.transfer.rot==S.rot)
 assert(M.rotate(S,-1) and service.index==7)
 assert(M.rotate(S,1))
 assert(M.toggle(S,v));redraw()
 assert(service.stage=="vehicle" and service.index==0)
 assert(not S.transfer and A.valid(S.data) and S.data.owned.quad.jet==jet)
 checkRestored()
 assert(S.objects.longblock.z<0)
end
assert(count==922)
print('PASS: 922 service targets, labels, occlusion and reach')
print('PASS: 40 transfers, 360 parked and active reloads, upright interlock, live edits and alpha restoration')
""")
