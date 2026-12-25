"""Round-trip a daily driver through the actual bay interaction entry point."""
from pathlib import Path
import json
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,"items"):return t
    items=dict(t.items())
    if items and set(items)==set(range(1,len(items)+1)):return [plain(items[i+1]) for i in range(len(items))]
    return {k:plain(v) for k,v in items.items()}
vm.globals().reload_save=lambda t:vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:length() return math.sqrt(self:dot(self)) end
function V:normalized() return self*(1/self:length()) end
Q=setmetatable({},{__mul=function(a,b) return b end})
function castRayStatic() return 4 end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
function look(p) eye=p+vec3(0,-.44,.86);f=(p-eye):normalized() end
""")
for name in "top bottom fleet shop assembly tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000".split():
    vm.globals()["shadetree_"+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
local d=A.new()
d.loc.ratchet=-1
d.loc.nut=2;d.loc.lid=5;d.wing=0
B.prepare(d)
assert(d.captive1000 and d.loc.nut==-2 and d.loc.ratchet>0 and A.valid(d))
d.loc.lid=-1
d.business={cash=400,economy=true}
local s={data=d,hand="lid",centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={}}
shadetree_installed={model=function(s,k,m) return m end}
shadetree_spark={sound=function()end}
shadetree_business={valid=function()return true end,ensure=function(d) return d.business end,post700=function(d,c,n,p) c.cash=c.cash+p end}
shadetree_tune={valid=function()return true end,new=function() return {primary=68} end}
local function call(c,n)
 local ok,msg=B.act(s,c,n,function()return "lift","nut",s.mount end)
 assert(ok==true,msg or c);assert(A.valid(d),c)
end
look(s.mount);call("use",0)
assert(d.loc.nut==0 and d.loc.lid==0)
for i=1,3 do call("scroll",1) end
assert(d.wing==3)
for i=1,3 do call("scroll",-1) end
call("use",0);assert(s.hand=="lid")
look(vec3(-1,5,0));call("use",0);assert(not s.hand)
call("use",0);assert(s.grip10=="p1")
call("drop",0);for i=1,100 do B.step(s,.016) end
local lid=d.bay1000.items.p1
assert(lid.sleep and lid.z<.01)
look(vec3(lid.x,lid.y,lid.z+.01));call("use",0)
look(s.mount);call("use",0)
for i=1,4 do
 call("use",0);look(vec3(-1,5,0));call("use",0);call("use",0)
 look(s.mount);call("use",0)
 assert(d.bay1000.equipped.lid=="p1" and not next(d.bay1000.items))
end
assert(B.buy(d,1) and B.buy(d,1) and not B.buy(d,1) and d.business.cash==130)
local a=d.bay1000.items
assert(a.p2 and a.p3 and a.p2.x~=a.p3.x)
a.p2.info.owned.condition=51;a.p2.info.tune.primary=72
d=reload_save(d);s.data=d
assert(A.valid(d))
d.loc.nut=-2;d.floor.nut={0,0,0};d.captive1000=true
d.loc.lid=5;d.loc.base=6;d.loc.filter=12
d.links.fuel=false;d.links.vacuum=false;d.links.throttle=false
d.bolts={0,0,0,0}
d.tune={primary=81}
d.owned.carb.condition=75
assert(A.lift(d,"carb"));s.hand="carb"
look(vec3(-1,5,0));call("use",0)
local function swap(id,cond,jet)
 local a=d.bay1000.items[id]
 look(vec3(a.x,a.y,a.z+a.h*.5));call("use",0)
 assert(s.grip10==id)
 look(s.mount);call("use",0)
 assert(d.owned.carb.condition==cond and d.tune.primary==jet)
end
swap("p2",51,72)
assert(A.lift(d,"carb"));s.hand="carb"
look(vec3(1,5,0));call("use",0)
-- Part serials share this counter since 0.80, so find the original carb by its wear.
local worn
for id,v in pairs(d.bay1000.items) do
 if v.key=="carb" and v.info.owned.condition==75 then assert(not worn);worn=id end
end
swap(assert(worn),75,81)
assert(A.valid(reload_save(d)))
""")
print("PASS 1000 captive migration, repeated lid placement, gravity, duplicates, cash, settings and wear round-trip")
