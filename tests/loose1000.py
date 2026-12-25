"""Run with lupa from project root. Loose garage item physics checks."""
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute("""
local L=dofile("mod/lua/ge/extensions/shadetree/loose1000.lua")
local function near(a,b,e) return math.abs(a-b)<(e or 1e-6) end
local function run(items,surfaces,t,dt)
 local all={}
 dt=dt or .05
 for _=1,math.floor(t/dt+.5) do
  for _,e in ipairs(L.step(items,surfaces,dt)) do all[#all+1]=e end
 end
 return all
end
local function find(list,id,kind)
 for _,e in ipairs(list) do if e.id==id and e.kind==kind then return e end end
end

-- Gravity, floor landing, impact and sleep
local items={a={x=0,y=0,z=1,w=.2,l=.2,h=.2,material="metal"}}
local surfaces={{x=0,y=0,z=1,w=1,l=.4,h=.05,material="wood"}}
local hits=run(items,{},2)
assert(near(items.a.z,0) and items.a.sleep,"floor rest")
local land=find(hits,"a","land")
assert(land and land.speed>4 and land.speed<4.8 and land.otherMaterial=="floor","landing impact")
assert(#L.step(items,{},.1)==0,"sleeping items are silent")

-- Shelf placement and stacking
local ok,why
items.b={x=3,y=3,z=0,w=.2,l=.2,h=.2}
items.c={x=4,y=4,z=0,w=.2,l=.2,h=.2,material="cardboard"}
ok,why=L.place(items,surfaces,"b",0,0,1.5)
assert(ok and why=="surface" and near(items.b.z,1.05),"shelf place "..tostring(why))
ok,why=L.place(items,surfaces,"c",0,0,2)
assert(ok and why=="stack" and near(items.c.z,1.25),"stack place "..tostring(why))
run(items,surfaces,1)
assert(near(items.b.z,1.05) and near(items.c.z,1.25) and items.c.sleep,"stable stack")
ok,why=L.place(items,surfaces,"missing",0,0,0)
assert(not ok and why=="missing")

-- Removing the lower item wakes the stack, which drops onto the shelf
items.b=nil
hits=run(items,surfaces,2)
assert(near(items.c.z,1.05) and items.c.sleep,"stack fell to shelf")

-- Walls stop sliding items and report side impacts
surfaces[2]={x=2,y=0,z=0,w=.2,l=4,h=2}
items.d={x=1,y=0,z=0,w=.2,l=.2,h=.2,vx=6}
hits=run(items,surfaces,3)
assert(items.d.x<=1.8+1e-6 and find(hits,"d","side"),"wall")
assert(items.d.sleep and near(items.d.z,0),"slid to rest")

-- Overhanging items slide off shelf edges
items.e={x=.55,y=0,z=1.05,w=.3,l=.2,h=.1}
run(items,surfaces,3)
assert(near(items.e.z,0) and items.e.x>.65,"tipped off shelf")

-- Out of bounds and broken numbers recover to last rest
items.a.x=1e6
hits=run(items,surfaces,.05)
assert(find(hits,"a","recover") and near(items.a.x,0) and near(items.a.z,0),"bounds recover")
items.a.z=0/0
hits=run(items,surfaces,.05)
assert(find(hits,"a","recover") and near(items.a.z,0),"nan recover")
run(items,surfaces,1)
assert(items.a.sleep and near(items.a.z,0))

-- Validity
assert(L.valid(items.a))
assert(not L.valid(nil) and not L.valid({x=0,y=0,z=0,w=0,l=1,h=1}))
assert(select(2,L.valid({x=0,y=0/0,z=0,w=1,l=1,h=1}))=="position")
assert(select(2,L.valid({x=0,y=0,z=0,w=1,l=1,h=1,vx="fast"}))=="velocity")

-- Blocked, unstable nudging, and high supports
surfaces[3]={x=5,y=5,z=0,w=1,l=1,h=3}
items.f={x=8,y=8,z=0,w=.3,l=.3,h=.2}
ok,why=L.place(items,surfaces,"f",5,5,1)
assert(not ok and why=="blocked","blocked "..tostring(why))
ok,why=L.place(items,surfaces,"f",5,5,3.5)
assert(ok and why=="surface" and near(items.f.z,3))
items.g={x=9,y=9,z=0,w=.3,l=.3,h=.2}
ok,why=L.place(items,surfaces,"g",5.6,5,3.5)
assert(ok and why=="surface" and near(items.g.z,3),"nudged onto pillar "..tostring(why))
assert(near(items.g.x,5.48) and near(items.g.y,5),"minimal nudge "..items.g.x..","..items.g.y)
assert(items.g.x-.15>=items.f.x+.15,"nudge clears neighbour")
run(items,surfaces,1)
assert(items.g.sleep and near(items.g.z,3) and near(items.g.x,5.48),"nudged item stays on pillar")
ok,why=L.place(items,surfaces,"g",9,9,-1)
assert(ok and why=="floor" and near(items.g.z,0),"below floor clamps")

-- Yawed footprints
items.h={x=7,y=9,z=0,w=1,l=.1,h=.1}
ok,why=L.place(items,surfaces,"h",5,5.9,0,math.pi/2)
assert(ok and items.h.y>=5.99,"yawed clearance")

-- Drop wakes and throws
L.drop(items.c,1,0,2)
assert(not items.c.sleep and items.c.vz==2)
run(items,surfaces,3)
assert(items.c.sleep and L.valid(items.c),"thrown item rests")

-- No inventory limit
local many={}
for i=1,200 do
 local id="p"..i
 many[id]={x=0,y=0,z=0,w=.2,l=.2,h=.1,material="plastic"}
 ok,why=L.place(many,{},id,(i%20)*.3,math.floor(i/20)*.3,.5)
 assert(ok,"place "..id.." "..tostring(why))
end
local stack={}
for i=1,25 do
 local id="s"..i
 stack[id]={x=0,y=0,z=0,w=.3,l=.3,h=.1}
 assert(L.place(stack,surfaces,id,0,0,10))
end
assert(near(stack.s25.z,1.05+24*.1,1e-6),"tall shelf stack")
run(many,{},.25)
for id,it in pairs(many) do assert(L.valid(it) and it.sleep,id) end
print("PASS loose items: gravity, shelves, stacking, walls, tipping, recovery, placement, yaw and unlimited counts")
""")
