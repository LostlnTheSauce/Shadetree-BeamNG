"""Run with lupa from project root. 0.15.5 placement polish: snap, yaw, guard and retrieval."""
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute("""
local L=dofile("mod/lua/ge/extensions/shadetree/loose1000.lua")
local function near(a,b,e) return math.abs(a-b)<(e or 1e-6) end
local function run(items,surfaces,t)
 for _=1,math.floor(t/.05+.5) do L.step(items,surfaces,.05) end
end
local bench={x=0,y=0,z=0,w=1.2,l=.6,h=.9,material="wood"}
local surfaces={bench}

-- Default probe is unchanged: a crowded aim without reach is refused
local items={}
for i=-2,2 do items["k"..i]={x=i*.2,y=0,z=.9,w=.18,l=.55,h=.1,sleep=true} end
items.n={x=3,y=3,z=0,w=.15,l=.15,h=.1}
local ok,why=L.probe(items,surfaces,items.n,0,0,.9)
assert(not ok and why=="blocked","default probe unchanged "..tostring(why))

-- Forgiving snap finds the nearest clear spot on the same bench top
items.k2=nil
ok,why=L.place(items,surfaces,"n",0,0,.9,0,{stack=false,reach=.45})
assert(ok and why=="surface" and near(items.n.z,.9),"snap onto bench "..tostring(why))
assert(items.n.x>.3 and items.n.x<=.525+1e-6,"snapped to the free end "..items.n.x)
-- Snap never drops a shelf placement to the floor
local full={}
for i=-2,2 do full["k"..i]={x=i*.24,y=0,z=.9,w=.24,l=.6,h=.1,sleep=true} end
full.m={x=3,y=3,z=0,w=.15,l=.15,h=.1}
ok,why=L.place(full,surfaces,"m",0,0,.9,0,{stack=false,reach=.45})
assert(not ok and near(full.m.x,3),"no snap to a different level "..tostring(why))
-- Invalid input stays invalid with reach
assert(select(2,L.probe(items,surfaces,{w=0,l=1,h=1},0,0,0,0,{reach=.5}))=="size")
assert(select(2,L.probe(items,surfaces,items.n,0/0,0,0,0,{reach=.5}))=="position")

-- Yaw alignment: near-square settles, deliberate angles stay
assert(near(L.align(math.pi/2+.05),math.pi/2),"align quarter")
assert(near(L.align(-.03),0),"align wraps")
assert(near(L.align(math.pi/8),math.pi/8),"keeps an eighth")
assert(L.align(0/0)==0 and L.align(nil)==0)

-- Dropped items are guarded: not shoved, no bounce, guard clears on sleep
local drop={a={x=0,y=0,z=1.5,w=.2,l=.2,h=.2,material="rubber"},
 b={x=-1.5,y=1,z=0,w=.2,l=.2,h=.2,vx=6,material="metal"}}
L.drop(drop.a,0,0,0)
assert(drop.a.guard and drop.a.guard>0,"guarded")
local bumped=false
for _=1,10 do
 L.step(drop,surfaces,.05)
 if drop.a.vz and drop.a.vz>0 then bumped=true end
end
assert(not bumped and near(drop.a.z,.9),"no bounce off bench while guarded")
run(drop,surfaces,2)
assert(drop.a.sleep and drop.a.guard==nil,"guard cleared at rest")
local before=drop.a.x
L.drop(drop.a,0,0,0)
drop.c={x=-.3,y=0,z=.9,w=.2,l=.2,h=.2,vx=4}
L.step(drop,surfaces,.05)
assert(near(drop.a.x,before),"guarded item not shoved")
run(drop,surfaces,3)
assert(L.valid(drop.a) and L.valid(drop.c),"all rest valid")

-- Retrieval: a piece under a bench is hidden and slides out to clear floor
local shelf={x=0,y=0,z=.5,w=1,l=.6,h=.04}
local under={p={x=0,y=0,z=0,w=.15,l=.15,h=.1,sleep=true},q={x=3,y=0,z=0,w=.15,l=.15,h=.1,sleep=true}}
assert(L.hidden(under,{shelf},"p"),"under shelf is hidden")
assert(not L.hidden(under,{shelf},"q"),"open floor is not hidden")
assert(not L.hidden(under,{},"p") and not L.hidden(under,{shelf},"none"))
ok,why=L.retrieve(under,{shelf},"p",0,.2)
assert(ok and why=="floor" and near(under.p.z,0),"retrieved "..tostring(why))
assert(not L.hidden(under,{shelf},"p") and under.p.sleep and near(under.p.ry,under.p.y),"retrieved spot is reachable and saved")
local boxed={p={x=0,y=0,z=0,w=.15,l=.15,h=.1}}
ok,why=L.retrieve(boxed,{{x=0,y=0,z=.2,w=9,l=9,h=.1}},"p",0,0)
assert(not ok and why=="blocked" and near(boxed.p.x,0),"no spot leaves item in place")
assert(select(2,L.retrieve(boxed,{},"zz"))=="missing")

-- 0.15.0 saves: items with no guard or rest fields still step and place
local old={o={x=1,y=1,z=0,w=.2,l=.2,h=.2,yaw=0,sleep=true,material="metal"}}
run(old,surfaces,.5)
assert(old.o.sleep and L.valid(old.o) and old.o.guard==nil,"old save item untouched")
print("PASS placement 0.15.5: snap reach, same-level snap, yaw align, drop guard, retrieval, old saves")
""")
