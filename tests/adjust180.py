"""Exercise the live screw and clamp wheel path, mechanical state and save reload."""
from pathlib import Path
from xml.etree import ElementTree as ET
from lupa.lua51 import LuaRuntime
import json
import numpy as np
mods=Path('mod/lua/ge/extensions/shadetree')
vm=LuaRuntime()
for key in 'top bottom fleet assembly tune dyno tools1000 metering900 bench900 coach600'.split():
    vm.globals()['shadetree_'+key]=vm.execute((mods/(key+'.lua')).read_text(encoding='utf8'))
vm.globals().reload180=lambda t: vm.table_from(json.loads(json.dumps(dict(t.items()),allow_nan=False)))
for mesh in ('collar180','lock180','needleL180','needleR180','idle180','stop180'):
    root=ET.parse('mod/art/shapes/shadetree_grant/stg_'+mesh+'.dae')
    pos,norm=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in root.findall('.//{*}float_array')]
    assert np.isfinite(pos).all() and np.isfinite(norm).all()
    for geo in root.findall('.//{*}triangles'):
        idx=np.fromstring(geo.find('{*}p').text,dtype=int,sep=' ')[::2].reshape(-1,3)
        face=pos[idx]
        cross=np.cross(face[:,1]-face[:,0],face[:,2]-face[:,0])
        assert np.all(np.sum(cross*norm[idx[:,0]],axis=1)>0),mesh
# Check the player's sightline against the actual production triangles too.
# BeamNG's static scene ray does not see these movable engine props.
from functools import lru_cache
@lru_cache(None)
def triangles(mesh, xyz=(0,0,0), scale=1):
    root=ET.parse('mod/art/shapes/shadetree_grant/stg_'+mesh+'.dae')
    v=np.fromstring(root.find('.//{*}float_array').text,sep=' ').reshape(-1,3)
    v[:,2]*=scale
    return np.concatenate([v[np.fromstring(a.text,dtype=int,sep=' ')[::2].reshape(-1,3)]+xyz for a in root.findall('.//{*}triangles/{*}p')])
def clear(v,t,tri):
    d=t-v
    p,q,r=tri.transpose(1,0,2)
    a,b=q-p,r-p
    h=np.cross(d,b)
    det=(a*h).sum(1)
    g=v-p
    s=np.cross(g,a)
    den=np.where(abs(det)<1e-12,1,det)
    u,w,k=(g*h).sum(1)/den,(s*d).sum(1)/den,(s*b).sum(1)/den
    return not ((abs(det)>1e-12)&(u>=0)&(w>=0)&(u+w<=1)&(k>0)&(k<.9999)).any()
def sight(mesh,scale,id,eye,target):
    if mesh=="twin" or id=="timing":return
    def point(p):return np.array([p.x,p.y,p.z])
    for name,m in {
        "fuel":triangles("fuel",(.132,.134,.072)),
        "throttle":triangles("throttle",(.166,0,.047)),
        "casting":triangles(mesh,scale=scale),
        "clamp":triangles("collar180"),
        "pcv":triangles("pcv400"),
        "stop":triangles("stop180",(-.010,0,0),scale),
        "dist":triangles("dist",(0,-.315,-.118)),
        "cap":triangles("cap",(0,-.315,-.013)),
    }.items():
        assert clear(point(eye),point(target),m),f"{mesh} {id} hidden by {name}"
vm.globals().sight=sight
vm.execute("""
local A,T,B,C=shadetree_assembly,shadetree_tune,shadetree_bench900,shadetree_tools1000
local d=A.new()
d.bottom=shadetree_bottom.new()
d.business={}
local vector={}
local function v(x,y,z)return setmetatable({x=x,y=y,z=z},vector)end
vec3=v
vector.__index=vector
vector.__add=function(a,b)return v(a.x+b.x,a.y+b.y,a.z+b.z)end
vector.__sub=function(a,b)return v(a.x-b.x,a.y-b.y,a.z-b.z)end
vector.__mul=function(a,n)return v(a.x*n,a.y*n,a.z*n)end
function vector:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function vector:length()return math.sqrt(self:dot(self)) end
function vector:normalized()return self*(1/self:length()) end
local q=setmetatable({},{__mul=function(a,b)return b end})
quatFromEuler=function()return q end
shadetree_service=dofile("mod/lua/ge/extensions/shadetree/service.lua")
local S={data=d,rear1000=true,rot=q,centre=v(10,6,0),mount=v(10,7,.9),pos={},objects={}}
d.service=d.service or {}
d.service.covers={true,true}
d.service.stage="vehicle"
local function crosses(eye,t)
 return shadetree_service.throughHood180(S,S.mount+eye,(t-eye):normalized())
end
S.hood180="closed"
local side,target=v(.83,.14,.43),v(.132,.134,.072)
assert(crosses(side,target)) -- fuel union through closed hood
assert(crosses(v(-.91,.01,.69),v(0,0,.121))) -- air cleaner
assert(not crosses(v(0,.2,-.52),v(0,0,-.15))) -- raised car
assert(not crosses(v(.94,-.08,.38),v(.81,-.03,.12))) -- wheel and outer fender
assert(not crosses(v(-1.5,-.1,.63),v(-1.7,-.1,.10))) -- looking away
for _,field in ipairs({"under","coach","transfer","truck700","spray"}) do
 S[field]={}
 assert(not crosses(side,target),field)
 S[field]=nil
end
S.hood180=nil
assert(not crosses(side,target))
S.hood180="open"
assert(not crosses(side,target))
local eye,f
core_camera={getPosition=function()return eye end,getForward=function()return f end}
local function render()
 local p={}
 local function spawn(k,m) S.objects[k]=m end
 local function move(k,point) p[k]=point end
 B.mount180(S,q,spawn,move,S.mount-v(0,0,20))
 for id,x in pairs(S.adjust180) do
  if id~="timing" then assert(p["adjust180"..id]==x) end
 end
end
local function aim(id,bias,side)
 eye=S.mount+v(side or ((id=="mixR" or id=="idle") and .68 or -.68), id=="clamp" and -.12 or .04,.51)
 f=(S.adjust180[id]+v(0,bias or 0,0)-eye):normalized()
 return B.pick180(S,eye,f)
end
local function wheel(id,n,cmd)
 assert(aim(id)==id,id)
 local ok,why=B.wheel180(S,cmd or "scroll",n)
 render()
 return ok,why
end
local old=T.packet(d)
d.tune=T.new()
S.pos.carb=S.mount
render()
assert(C.select(d,"flat"))
assert(not B.turn180(S,"mixL",1))
assert(T.packet(d)==old)
for _,k in ipairs({"nut","lid","filter","base"}) do d.loc[k]=7 end
for _,k in ipairs({"carb","sport","quad","twin"}) do
 local part=k=="twin" and "quad" or k
 d.loc.carb=9;d.loc.sport=7;d.loc.quad=6;d.loc[part]=0
 d.loc.iron=part=="quad" and 8 or 0;d.loc.dual=part=="quad" and 0 or 8
 S.stack800=k=="twin" and 1 or .62
 S.twin900=k=="twin"
 S.pos[part]=S.mount+v(0,0,S.twin900 and .138 or 0)
 render()
 for _,id in ipairs({"mixL","mixR","idle"}) do
  for _,off in ipairs({-.01,0,.01}) do assert(aim(id,off)==id,id..off) end
 end
 assert(aim("mixL",0,.62)~="mixL")
 -- A low view outside the fender cannot select through the body.
 eye=S.mount+v(-.96,.06,.061)
 f=(S.adjust180.mixL-eye):normalized()
 assert(B.pick180(S,eye,f)==nil)
 for _,id in ipairs({"mixL","mixR","idle","clamp","timing"}) do
  eye=S.mount+((id=="clamp" or id=="timing") and v(-.55,-.12,.32) or id=="mixL" and v(-.57,.21,.31) or v(.57,.18,.29))
  f=(S.adjust180[id]-eye):normalized()
  assert(B.pick180(S,eye,f)==id,id.." from live test view")
  sight(k,S.stack800,id,eye-S.mount,S.adjust180[id]-S.mount)
  S.hood180="closed"
  assert(not B.pick180(S,eye,f))
  S.hood180="open"
  eye=S.mount+v(-.58,-.37,.44)
  f=(S.adjust180[id]-eye):normalized()
  assert(not B.pick180(S,eye,f))
 end
 -- Project a closer nut directly over an adjustment edge. Its centre wins.
 aim("mixL",.009)
 S.pos.bolt1=eye+f*.4-v(0,0,.01)
 assert(B.pick180(S,eye,f)==nil)
 S.pos.bolt1=nil
 local start=T.report(d)
 assert(wheel("mixL",-1,"wheelFallback"))
 assert(d.tune.mixL==1.625 and d.tune.mixR==1.5 and T.valid(d.tune))
 local a=T.report(d)
 assert(a.idleLambda<start.idleLambda and a.idleLambdaL<a.idleLambdaR and a.idleLambdaR==start.idleLambda)
 d.tune=reload180(d.tune)
 assert(T.valid(d.tune) and T.report(d).idleLambda==a.idleLambda)
 assert(wheel("mixR",1) and d.tune.mixR==1.375 and d.tune.mixL==1.625)
 assert(T.change(d,6,1) and d.tune.mixL==1.75 and d.tune.mixR==1.5)
 for i=1,8 do assert(wheel("mixL",-1)) end
 assert(T.report(d).idle<start.idle)
 assert(T.change(d,6,0) and d.tune.mix==1.5 and not d.tune.mixL)
 for i=1,6 do assert(wheel("mixL",1) and wheel("mixR",1)) end
 assert(T.report(d).idle<start.idle and T.report(d).idleLambda>1.15)
 for i=1,6 do assert(wheel("mixL",-1) and wheel("mixR",-1)) end
 assert(T.report(d).idle==start.idle)
 assert(wheel("idle",1) and T.report(d).idle==25)
 assert(wheel("idle",-1) and T.report(d).idle==0)
end
S.bare10=true
local wires=d.spark.wires
d.spark.wires={0,0,0,0,0,0,0,0}
assert(not aim("timing"))
d.spark.cap=false
render()
assert(not aim("timing"))
d.spark.cap=true
d.spark.wires=wires
render()
assert(not wheel("timing",1) and d.spark.timing==10)
S.bare10=nil
assert(C.select(d,"combo","1/2"))
assert(not wheel("clamp",-1) and not d.spark.loose180 and C.current(d).size=="1/2")
assert(C.select(d,"combo","9/16"))
local p=S.adjust180.clamp
assert(wheel("clamp",-1) and d.spark.loose180 and S.adjust180.clamp.z>p.z)
assert(not wheel("clamp",-1))
assert(not wheel("timing",1))
S.bare10=true
local oldPacket=T.packet(d)
assert(wheel("timing",1) and d.spark.timing==11)
assert(T.packet(d)~=oldPacket)
local name,guide=B.prompt180(S,"timing","hands")
assert(name:match("11 deg") and guide:match("advance"))
S.test806={}
S.timingLight=true
assert(B.wheel180(S,"use",-1) and d.spark.timing==10)
assert(T.packet(d)==oldPacket)
assert(wheel("timing",1) and d.spark.timing==11)
S.timingLight=nil
assert(wheel("timing",1) and d.spark.timing==12)
S.bare10=nil
assert(wheel("clamp",1) and not d.spark.loose180)
S.bare10=true
assert(not wheel("timing",1))
S.test806=nil
S.grip10="part"
assert(not aim("timing"))
S.grip10=nil
shadetree_efi120={installed=function()return true end,initial=function()return 18 end}
render()
assert(not S.adjust180.mixL and not S.adjust180.mixR and not S.adjust180.idle)
d.spark.loose180=true
assert(not wheel("timing",1) and d.spark.timing==12)
d.spark.dist=false
render()
assert(not S.adjust180.timing and not S.adjust180.clamp)
print("PASS independent mixture, idle, four castings, 36 aim samples, fallback, clamp, wrong tool, reload and EFI")
""")
workshop=(mods/"workshop.lua").read_text(encoding="utf-8-sig").rsplit("return M",1)[0]
vm.globals().shop=vm.execute(workshop+"M.setupTest=function(state) S=state end;M.testAim=aim;return M")
vm.execute("""
local v=vec3
local q=setmetatable({},{__mul=function(a,b)return b end})
local d=shadetree_assembly.new()
local S={id=1,data=d,mount=v(0,1.31,.90),centre=v(0,0,0),rot=q,hood180="closed",rear1000=true,pos={}}
shop.setupTest(S)
local p=S.mount+v(.132,.134,.072)
local eye=S.mount+v(.83,.14,.43)
local f=(p-eye):normalized()
local gap,released,shut=.01,false,false
local car={
 getID=function()return 1 end,getPosition=function()return S.centre end,
 getDirectionVector=function()return v(0,1,0) end,getDirectionVectorUp=function()return v(0,0,1) end,
 getVelocity=function()return v(0,0,0) end,getJBeamFilename=function()return "barstow" end,
 getNodePosition=function(self,id)return v(0,0,id==6 and gap or 0) end,
 queueLuaCommand=function(self,cmd)released=cmd:match("hoodLatchCoupler")~=nil;shut=cmd:match("stgCarb.closeHood230")~=nil end
}
local data={vdata={nodes={{name="h6",cid=6},{name="h8",cid=8}}}}
scenetree={findObjectById=function()return car end}
core_vehicle_manager={getVehicleData=function()return data end}
gameplay_walk={isWalking=function()return true end}
core_camera={getPosition=function()return eye end,getForward=function()return f end}
castRayStatic=function()return 3 end
ui_message=function()end
shadetree_bay1000={act=function()error("No picking through a closed hood") end}
assert(not shop.raisedHood180(car) and shop.blockedHood180())
assert(not shop.testAim(eye,f) and not shop.fastener901())
assert(shop.sandbox1000("scroll",1) and shop.sandbox1000("wheelFallback",-1))
assert(not shop.action(0) and not released and not shop.start(-1))
local n=car:getPosition()+car:getDirectionVector()*2.32+car:getDirectionVectorUp()*.82
eye=n+v(0,1.1,.15);f=(n-eye):normalized()
assert(shop.releaseHood901(car) and released)
gap=1.02
assert(shop.raisedHood180(car) and shop.releaseHood901(car) and shut and not released)
S.hood180="open"
eye=S.mount+v(.83,.14,.43);f=(p-eye):normalized()
for _,k in ipairs({"nut","lid","filter","base"}) do d.loc[k]=7 end
for _,k in ipairs({"pump","fuel","vacuum","throttle"}) do S.pos[k]=v(5,0,0) end
S.pos.fuel=p
assert(not shop.blockedHood180())
local a,k=shop.testAim(eye,f)
assert(a=="link" and k=="fuel")
print("PASS actual workshop latch release, closed ray, wheel, hold, use and open fuel union")
""")
