"""Shape persistence and repair scope. Use the existing named project mocks."""
from pathlib import Path
exec(Path("tests/crash410.py").read_text().split('base=Path(\'tests/tow700.py')[0])
vm.execute("""
local C,A,F=shadetree_coach600,shadetree_assembly,shadetree_crash410
local d=A.new()
local b=shadetree_business.ensure(d);b.cash=2000;b.economy=true
local a=C.ensure(d)
local S={data=d,centre={},id=9}
local queued
local v={getID=function() return 9 end,getVelocity=function() return vec3(0,0,0) end,queueLuaCommand=function(_,x)queued=x end}
scenetree.findObjectById=function()return v end
shadetree_workshop.input800=function()return S end
shadetree_workshop.straighten410=function()return true end
local got=0
local cb=function(blocks) if blocks then got=got+1 end end
local k=F.request420(v,cb)
F.sample420(8,k,{frame="x"},{})
assert(got==0)
F.sample420(9,k,{frame="x"},{})
F.sample420(9,k,{frame="x"},{})
assert(got==1)
local t=F.request420(v,cb);F.cancel420(t);F.sample420(9,t,{frame="x"},{})
assert(got==1)
assert(not F.keep420(d,{frame=42}))
shadetree_workshop.save800=function()return true end
ui_message=function()end
local rails={"rails"}
local function cost() for _,r in ipairs(F.status(S,d).rows or {}) do if r.id=="rails" then return r.price end end end
for _,score in ipairs({4,5}) do
 F.scan(S,v)
 F.sample420(9,assert(S.scan420),{frame="x"},{frame=score})
 assert(F.status(S,d).action and F.damaged(d,"frame"))
 assert(F.hire(S,d,0,function()return true end) and F.damaged(d,"frame") and cost()>0)
 assert(F.hire(S,d,cost(),function()return true end,rails))
 assert(not a.damage420 and not F.status(S,d).action)
 assert(not F.status(S,d).price and F.status(S,d).text:find("straight"))
end
a.damage420={frame="legacy"}
assert(F.status(S,d).action and F.hire(S,d,0,function()return true end))
F.done(d,"frame")
print("PASS four- and five-point captured rails quoted and repaired, legacy quote")
assert(F.keep420(d,{frame="rails",bumper_F="dent",glass_F="cracks",other="body"}))
a.impact410={frame=8,bumper_F=1}
if F.status(S,d).action then assert(F.hire(S,d,0,function()return true end)) end
local q=assert(cost());assert(q>0)
assert(not F.hire(S,d,q,function()return false end,rails) and a.damage420.frame and a.impact410.frame)
assert(F.hire(S,d,q,function()return true end,rails))
assert(not a.damage420.frame and a.damage420.bumper_F and a.damage420.glass_F and a.damage420.other)
F.done(d,"bumper_F")
assert(not a.damage420.bumper_F and a.damage420.glass_F and a.damage420.other)
assert(C.valid(d))
print("PASS damage capture ownership, stale callback, repair rollback, frame and panel isolation")
""")
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
local mod=require("shadetreeDamage420")
local world={nodes={},beams={},activeParts={a="barstow_bumper_F",w="wheel_steel_F"}}
local car={}
local saved,placed,broken={}, {}, {}
function jsonEncode(t) saved[#saved+1]=t;return tostring(#saved) end
function jsonDecode(s) return saved[tonumber(s)] end
function car:getNodePosition(i) return world.nodes[i].pos end
function car:getDirectionVector()return vec3(0,-1,0) end
function car:getDirectionVectorUp()return vec3(0,0,1)end
function car:getBeamRestLength()return .1 end
function car:beamIsBroken(i)return broken[i] or false end
function car:getBeamDeformation()return 0 end
function car:setNodePosition(i,p) placed[i]=true end
function car:setBeamLength()end
function car:breakBeam(i)broken[i]=true end
function car:commitLoad()end
function quatFromDir()
 return setmetatable({inversed=function(q)return q end},{__mul=function(_,p)return p end})
end
function vec3(x,y,z)
 local function sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
 return setmetatable({x=x,y=y,z=z,squaredLength=function(a)return a.x*a.x+a.y*a.y+a.z*a.z end},{__sub=sub,__unm=function(a)return vec3(-a.x,-a.y,-a.z)end})
end
for i=0,3 do world.nodes[i]={cid=i,partPath=i<2 and "a" or "w",name="p"..i,pos=vec3(.3,-1,.12*i)} end
world.beams={[0]={cid=0,id1=0,id2=1,partPath="a"},[1]={cid=1,id1=2,id2=3,partPath="w"}}
function car:getBeamDeformation(i)return i==0 and .002 or 0 end
assert(not mod.capture(world,car).bumper_F)
function car:getBeamDeformation(i)return i==0 and .07 or 0 end
assert(mod.capture(world,car).bumper_F)
function car:getBeamDeformation()return 0 end
print("PASS small flex ignored and yielded bumper captured")
broken[0],broken[1]=true,true
local pack=mod.capture(world,car)
assert(pack.wheel1 and pack.bumper_F)
broken={}
world.activeParts.w="wheel_slick_F"
world.beams[0],world.beams[1]=world.beams[1],world.beams[0]
world.beams[0].cid=0;world.beams[1].cid=1
local n,ignored=mod.apply(world,car,pack,{})
assert(n==1 and ignored==1 and broken[1] and not broken[0] and placed[0] and not placed[2])
print("PASS renumbered beams retain bumper damage and replacement rim stays straight")
-- commitLoad drops the live latches silently, so each one is closed again
-- afterwards. A broken latch is damage and has to stay broken.
local order={}
function car:commitLoad()order[#order+1]="commit" end
local function latch(name,state)
 return {getGroupState=function()return state end,reset=function()order[#order+1]=name end}
end
controller={getControllersByType=function(kind)
 assert(kind=="advancedCouplerControl")
 return {latch("door","attached"),latch("hood","broken"),latch("trunk","autoCoupling"),{}}
end}
mod.apply(world,car,pack,{})
assert(table.concat(order," ")=="commit door trunk",table.concat(order," "))
controller=nil
mod.apply(world,car,pack,{})
print("PASS latches closed after a restore, broken latch left alone")
""")
