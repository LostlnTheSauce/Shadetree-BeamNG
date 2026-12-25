"""How parts lie once they are set down: panels against walls and in the open, small parts on their side."""
from pathlib import Path
import re
exec(Path('tests/panel350.py').read_text(encoding='utf-8').split('vm.globals()["shadetree_"')[0].split('for module in')[0])
src=Path('mod/lua/ge/extensions/shadetree/coach600.lua').read_text(encoding='utf-8')
vm.globals().shadetree_loose1000=vm.execute(Path('mod/lua/ge/extensions/shadetree/loose1000.lua').read_text())
vm.globals().shadetree_bounds1000=vm.execute(Path('mod/lua/common/bounds1000.lua').read_text()) if Path('mod/lua/common/bounds1000.lua').exists() else None
vm.globals().LAY=vm.execute(Path('mod/lua/common/stgLay100.lua').read_text())
a=src.index('local function box100(');b=src.index('local function trestle(')
vm.globals().chunk=src[a:b]
vm.execute(r'''
quatFromEuler=quatFromEuler
local function e(axis,a) return axis end
byKey={}
skus={hood1={sku="hood1",key="hood",model="x",bounds={0,0,.87,1.3522,1.38183,.17924}},door_R1={sku="door_R1",key="door_R",model="y",bounds={.84,-.11,.77,.24,1.26,.98}},fender_L1={sku="fender_L1",key="fender_L",model="z",bounds={0,0,.5,.25,1.5,.7}}}
local env=setmetatable({lay100=LAY},{__index=_G})
F=assert(loadstring("local lay100=LAY\n"..chunk.."\nreturn {spot=spot100,settle=settle100,box=box100}"))()
S={centre=vec3(0,0,0),rot=quatFromEuler(0,0,0),data={bay1000={items={}}}}
-- One long wall at x=7.
function castRayStatic(o,d,far) if d.x>.01 then local t=(7-o.x)/d.x;if t>=0 and t<far then return t end end return far end
''')
vm.execute(r'''
local function near(a,b) return math.abs(a-b)<1e-6 end
local function save(a,sku,x,y,turn,rest) a.loose120[sku]={x,y,0,turn};a.lay100[sku]=rest end
-- Against a wall every big panel leans on it, clear of it, painted side out.
for _,k in ipairs{"hood1","door_R1","fender_L1"} do for yaw=0,7 do
 local a={loose120={},lay100={}}
 local x,y,turn,rest,body=F.spot(S,a,skus[k],6.55,-2.5,0,yaw)
 assert(rest and rest~=0 and x+body.w*.5<7 and x+body.w*.5>6.95,k.." not on the wall")
 local face=LAY.faces[k:gsub("1$","")]
 local out=(LAY.spin(face.axis,rest)*quatFromEuler(0,0,turn*math.pi/4))*vec3(face.out[1],face.out[2],face.out[3])
 assert(out.x<-.9,k.." shows its back")
end end
-- A shallow rail part way up is something to lean on, a deep shelf is not.
local plain=castRayStatic
local function rail(depth) return function(o,d,far) local t=plain(o,d,far);if d.x>.01 and o.z>1.1 then return math.min(t,math.max(0,t-depth)) end;return t end end
local a={loose120={},lay100={}}
castRayStatic=rail(.1);local x,_,_,rest,body=F.spot(S,a,skus.hood1,6.55,-2.5,0,0);assert(rest and rest~=0 and x+body.w*.5<6.9)
-- The garage's own shelf rail starts 1.25 m up. The hood leans in under it.
castRayStatic=function(o,d,far) local t=plain(o,d,far);if d.x>.01 and o.z>1.24 and o.z<1.5 then return math.max(0,t-.4) end;return t end
x,_,_,rest,body=F.spot(S,a,skus.hood1,6.55,-2.5,0,0);assert(rest and body.h<1.24 and x+body.w*.5<7 and x+body.w*.5>6.9,tostring(rest))
castRayStatic=rail(.4);x,_,_,rest=F.spot(S,a,skus.hood1,6.4,-2.5,0,0);assert(not rest or math.abs(rest)>.6)
castRayStatic=plain
-- In the open a door and a fender lie flat, painted side up. A hood stays flat.
for _,k in ipairs{"door_R1","fender_L1"} do for yaw=0,7 do
 a={loose120={},lay100={}}
 local x,y,turn,rest,body=F.spot(S,a,skus[k],1.8,-6,0,yaw)
 assert(near(x,1.8) and near(y,-6) and turn==yaw and near(math.abs(rest),math.pi/2) and body.h<.3)
 local face=LAY.faces[k:gsub("1$","")]
 local out=(LAY.spin(face.axis,rest)*quatFromEuler(0,0,turn*math.pi/4))*vec3(face.out[1],face.out[2],face.out[3])
 assert(out.z>.99,"painted side down")
end end
-- A fender still wearing its inner panel stands by itself.
byKey={innerfender_FL={parts={{bounds={.45,0,.5,.8,1.3,.6}}}}}
a={loose120={},lay100={},pack350={fender_L1={innerfender_FL=1}}}
local _,_,_,rest=F.spot(S,a,skus.fender_L1,1.8,-6,0,0);assert(not rest)
-- Never inside another part, the car or a wall.
a={loose120={},lay100={}};save(a,"door_R1",1.8,-6,0,1.5707963)
x,y,_,rest=F.spot(S,a,skus.hood1,1.8,-6,0,0);assert(not x or math.abs(x-1.8)>.8 or math.abs(y+6)>.8)
a={loose120={},lay100={}};x,_,_,rest,body=F.spot(S,a,skus.hood1,6.7,-2.5,0,0);assert(x+body.w*.5<7)
-- Tipping always ends exactly at rest, once, and stays there.
for _,rest in ipairs{math.pi/2,-math.pi/2,.22,-.22,1.33} do for _,dt in ipairs{1/144,1/60,1/20,.4} do
 local key={};LAY.tip(key,rest);local hits,n=0,0
 while LAY.tipping(key) do n=n+1;assert(n<2000);hits=hits+#LAY.step(dt);assert(math.abs(LAY.now(key,rest))<=math.abs(rest)+1e-9) end
 assert(hits==1 and LAY.now(key,rest)==rest and n*dt<4,"tip "..rest)
 assert(#LAY.step(dt)==0)
end end
-- Small parts: laid down and picked back up without drifting.
local g={w=.043,l=.043,h=.142}
local o={model="valve",w=.043,l=.043,h=.142}
for i=1,50 do assert(LAY.recline(o,g) and o.h==.043 and o.w==.142 and not LAY.recline(o,g));assert(LAY.upright(o) and o.w==.043 and o.h==.142 and o.lay100==nil and not LAY.upright(o)) end
for _,m in ipairs{"spray1","oilJug","ATF4"} do assert(not LAY.recline({model=m,w=.05,l=.05,h=.2},{w=.05,l=.05,h=.2}),m) end
assert(not LAY.recline({model="spring",w=.034,l=.034,h=.06},{w=.034,l=.034,h=.06}))
-- Panels an older version left on edge lie down once.
a={loose120={door_R1={1.8,-6,0,0},hood1={-3,-7,0,0}}};F.settle(S,a)
assert(near(math.abs(a.lay100.door_R1),math.pi/2) and not a.lay100.hood1)
a.lay100.door_R1=nil;F.settle(S,a);assert(not a.lay100.door_R1)
print("PASS panels lean, lie and tip; clear of walls and parts; small parts lie and stand; old saves settle once")
''')
