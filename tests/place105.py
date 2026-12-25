"""Run with lupa from project root. 0.10.5 placement preview, no accidental stacking, drop clearance."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local L=dofile("mod/lua/ge/extensions/shadetree/loose1000.lua")
local function near(a,b,e) return math.abs(a-b)<(e or 1e-6) end
local items={a={x=0,y=0,z=0,w=.2,l=.2,h=.2,sleep=true},c={x=3,y=0,z=0,w=.2,l=.2,h=.2,sleep=true}}
local b={x=9,y=9,z=0,w=.2,l=.2,h=.1}

-- Probe never mutates and reports the rest spot
local ok,kind,px,py,top=L.probe(items,{},b,0,0,.5)
assert(ok and kind=="stack" and near(top,.2) and b.x==9 and b.z==0 and items.a.x==0,"probe pure stack")
-- Refusing loose supports slides it beside the item instead of onto it
ok,kind,px,py,top=L.probe(items,{},b,0,0,.5,0,{stack=false,drop=true})
assert(ok and kind=="floor" and near(top,0) and math.abs(px)+math.abs(py)>=.2,"no stack "..tostring(kind))
-- Only the aimed item may carry it
ok,kind,px,py,top=L.probe(items,{},b,0,0,.5,0,{stack=items.a})
assert(ok and kind=="stack" and near(top,.2),"aimed stack")
ok,kind,px,py,top=L.probe(items,{},b,0,0,.5,0,{stack=items.c})
assert(ok and kind=="floor" and math.abs(px)+math.abs(py)>=.2,"unrelated stack refused")
-- Surfaces still support with stacking refused
local shelf={{x=5,y=5,z=0,w=1,l=1,h=.9}}
ok,kind,px,py,top=L.probe(items,shelf,b,5,5,1.2,0,{stack=false})
assert(ok and kind=="surface" and near(top,.9) and near(px,5),"bench top")
-- A release point inside an item or under a shelf is blocked; a set down is not
local low={{x=0,y=-3,z=.3,w=1,l=1,h=.03}}
assert(L.probe({},low,b,0,-3,0,0),"set down under shelf")
ok,kind=L.probe({},low,{x=0,y=0,z=0,w=.2,l=.2,h=.2},0,-3,.2,0,{drop=true})
assert(not ok and kind=="blocked","release column "..tostring(kind))
-- Place keeps its legacy result and honours opts
items.b=b
ok,kind=L.place(items,{},"b",0,0,.5,0,{stack=false})
assert(ok and kind=="floor" and near(b.z,0) and b.sleep,"place opts")
ok,kind=L.place(items,{},"b",0,0,.5)
assert(ok and kind=="stack" and near(b.z,.2),"place legacy stack")
ok,kind=L.place({w=.1,l=.1,h=.1},{},"missing",0,0,0)
assert(not ok and kind=="missing")
print("PASS loose probe: pure, no unrelated stacking, aimed stacking, surfaces, release column")
""")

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
function quatFromEuler() return Q end
function castRayStatic() return 4 end
function ColorF(r,g,b,a) return {r=r,g=g,b=b,a=a} end
function color(r,g,b,a) return r+256*(g+256*(b+256*a)) end
drawn={lines=0,tris=0}
debugDrawer={
 drawLine=function(_,a,b,c) drawn.lines=drawn.lines+1;drawn.color=c;drawn.z=a.z end,
 drawTriSolid=function(_,a,b,c,col) assert(type(col)=="number");drawn.tris=drawn.tris+1 end,
 drawSphere=function() end}
function reset() drawn.lines,drawn.tris,drawn.color,drawn.z=0,0,nil,nil end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
function look(p) eye=p+vec3(0,-.44,.86);f=(p-eye):normalized() end
""")
for name in "top bottom fleet shop assembly tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000".split():
    vm.globals()["shadetree_"+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
local function near(a,b,e) return math.abs(a-b)<(e or 1e-6) end
local d=A.new()
d.loc.ratchet=-1
d.loc.nut=2;d.loc.lid=5;d.wing=0
B.prepare(d)
d.loc.lid=-1
local s={data=d,hand="lid",centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={}}
shadetree_installed={model=function(s,k,m) return m end}
shadetree_spark={sound=function()end}
d.business={cash=400,economy=true}
shadetree_business={valid=function()return true end,ensure=function(d) return d.business end,post700=function(d,c,n,p) c.cash=c.cash+p end}
shadetree_tune={valid=function()return true end,new=function() return {primary=68} end}
local function call(c,n)
 local ok,msg=B.act(s,c,n,function()return "lift","nut",s.mount end)
 assert(ok==true,msg or c);assert(A.valid(d),c)
 return ok,msg
end
local function settle() for i=1,200 do B.step(s,.016) end end
local function apart(a,b) return math.abs(a.x-b.x)>=(a.w+b.w)*.5-1e-3 or math.abs(a.y-b.y)>=(a.l+b.l)*.5-1e-3 end

-- Nothing in hand: no preview, nothing drawn
look(s.mount);call("use",0);assert(d.loc.nut==0 and d.loc.lid==0)
call("use",0);assert(s.hand=="lid")
local hand=s.hand;s.hand=nil
reset();assert(B.preview105(s)==nil and drawn.lines==0,"empty hands")
s.hand=hand
-- Aiming at the seat fits instead of placing: no ghost
look(s.mount);reset();assert(B.preview105(s)==nil and drawn.lines==0,"seat aim")

-- Stock part held over the floor: subtle ghost exactly where E leaves it, nothing created
look(vec3(-1,5,0));reset()
local ok,kind,px,py,pz=B.preview105(s)
assert(ok and kind=="floor" and near(pz,0),"floor preview "..tostring(kind))
assert(drawn.lines==4 and drawn.tris==2 and drawn.color.r<drawn.color.b and drawn.color.a<=.5,"subtle ghost")
assert(near(drawn.z,.004,1e-9),"ghost sits on the floor")
assert(next(d.bay1000.items)==nil and s.hand=="lid","preview is pure")
call("use",0);assert(not s.hand)
local lid=d.bay1000.items.p1
assert(near(lid.x,px) and near(lid.y,py) and near(lid.z,0),"placed where previewed")

-- Gripped item over a gap too narrow for it: red ghost, and E refuses
call("use",0);assert(s.grip10=="p1")
lid.w,lid.l,lid.yaw=.3,.3,0
local a=d.bay1000.items
a.p8={model="iron",label="Block",x=.6,y=5,z=0,w=.8,l=2,h=.3,yaw=0,sleep=true,material="metal"}
a.p9={model="iron",label="Block",x=1.5,y=5,z=0,w=.8,l=2,h=.3,yaw=0,sleep=true,material="metal"}
look(vec3(1.05,5,0));reset()
ok,kind=B.preview105(s)
assert(ok==false and kind=="blocked" and drawn.lines==4 and drawn.color.r>.9 and drawn.color.g<.5,"red blocked "..tostring(kind))
local good,msg=B.act(s,"use",0,function() end)
assert(not good and s.grip10=="p1","E refuses blocked spot")

-- Aiming at an item's top stacks on purpose, matching the preview
look(vec3(.6,5,.3));reset()
ok,kind,px,py,pz=B.preview105(s)
assert(ok and kind=="stack" and near(pz,.3),"aimed stack preview "..tostring(kind))
call("use",0)
assert(not s.grip10 and near(lid.z,.3) and near(lid.x,px) and near(lid.y,py),"aimed stack placed")

-- Bench and shelves support the ghost
call("use",0);assert(s.grip10=="p1")
look(vec3(2,1,.9));reset()
ok,kind,px,py,pz=B.preview105(s)
assert(ok and kind=="surface" and near(pz,.9),"bench preview "..tostring(kind))
look(vec3(-1.85,6.97,.18+4*.51));reset()
ok,kind,px,py,pz=B.preview105(s)
assert(ok and kind=="surface" and near(pz,.18+4*.51),"shelf preview "..tostring(kind).." "..tostring(pz))

-- Dropping above an unrelated small item no longer lands on it
look(vec3(-1,5,.5))
local up=vec3(0,0,1)
local hp=eye+f*.69+f:cross(up)*.22-up*.23
a.p7={model="iron",label="Block",x=hp.x,y=hp.y,z=0,w=.1,l=.1,h=.2,yaw=0,sleep=true,material="metal"}
call("drop",0);settle()
assert(lid.sleep and lid.z<.01 and apart(lid,a.p7),"drop does not stack "..lid.z)
a.p7=nil

-- Releasing with the hand inside another item slides it clear rather than intersecting
look(vec3(lid.x,lid.y,lid.z+.01));call("use",0);assert(s.grip10=="p1")
look(vec3(-1,5,0))
hp=eye+f*.69+f:cross(up)*.22-up*.23
a.p6={model="iron",label="Block",x=hp.x,y=hp.y,z=0,w=.1,l=.1,h=.3,yaw=0,sleep=true,material="metal"}
call("drop",0);settle()
assert(lid.sleep and lid.z<.01 and apart(lid,a.p6) and near(a.p6.x,hp.x) and near(a.p6.z,0),"drop clears intersecting item")

-- Saves stay valid and controls unchanged
a.p6,a.p8,a.p9=nil,nil,nil
assert(shadetree_loose1000.valid(lid) and A.valid(d) and d.loc.lid==-2)
print("PASS 0.10.5 placement preview: pure ghost, floor/bench/shelf, red blocked, aimed stacking, drop clearance")
""")
