"""0.95 spills, stains, scrubbing and free container placement. Inspection off.
Real E, wheel and drop dispatch on a rotated main garage floor. The renderer,
camera and saves are mocked. Run from the project directory: python tests/cleanup095.py"""
from pathlib import Path
# Reuse the fluid evidence fixture, then switch to the main loft.
src=Path("tests/fluid057.py").read_text(encoding="utf8")
prelude,body=src.split('vm.execute("""\nshadetree_spark.sound',1)
exec(prelude)
vm.execute('shadetree_spark.sound'+body.split('-- 1. Old save')[0]+"""
S.loft130=true
d.fluid057=nil
off()
draw()
local K=dofile("mod/lua/common/stgBasin070.lua")
local shop=d.business
local m=assert(S.fluids1000)
local clean={w=0,m=0,s=0,a=0}
local function near(a,b) return math.abs(a-b)<1e-6 end
local function clone(v)
 if type(v)~="table" then return v end
 local t={}
 for k,q in pairs(v) do t[k]=clone(q) end
 return t
end
local function floor(x,y) return S.centre+S.rot*vec3(x,y,.006) end
local function look(x,y)
 eye=floor(x,y)+S.rot*vec3(.3,-.25,1.2)
 f=(floor(x,y)-eye):normalized()
end
local function act(cmd,turn) return X.action(S,cmd,turn or 0,eye,f) end
local function hand(id) return D.act(S,{kind="maintenance",id=id},eye,f,0) end
local function wait(t) for _=1,math.ceil(t/.25) do X.update057(S,.25) end end
local function reset(spills,stains)
 shop.basin070={spills=spills,stains=stains}
 m.held,m.pouring,m.drip057,m.scrub095,m.turn350,m.loose095=nil,nil,nil,nil,nil,nil
 S.hand095,S.notice170=nil,nil
 draw()
end
-- Pour a known amount straight from a drain with the basin at its home spot.
local function miss(kind,v)
 d.bottom[kind]=v
 local _,out,i=K.drain(S,kind,F)
 d.bottom[kind]=0
 return out,i
end

-- 1. Quantity sets the size. Repeated misses grow one puddle, up to a cap.
reset()
assert(miss("oil",5))
local b=shop.basin070
assert(#b.spills==1 and near(b.spills[1].q095,1))
miss("coolant",50)
assert(#b.spills==2 and near(b.spills[2].q095,.5),"separate drain, separate puddle")
miss("oil",5)
assert(#b.spills==2 and near(b.spills[1].q095,2) and b.spills[1].wide095>1.4)
b.spills[1].pad=1
miss("oil",5);miss("oil",5)
assert(near(b.spills[1].q095,3) and b.spills[1].pad==0,"capped, and the pad has fresh oil to soak up")
draw()

-- 2. Coolant into an oil puddle turns it milky, whichever landed first.
for _,first in ipairs({"oil","coolant"}) do
 reset()
 S.maintenanceTargets.petcock=S.maintenanceTargets.drain
 local other=first=="oil" and "coolant" or "oil"
 miss(first,first=="oil" and 5 or 100);miss(other,other=="oil" and 5 or 100)
 local v=shop.basin070.spills
 assert(#v==1 and v[1].sample.w>=.5 and not v[1].sample.k,first)
 draw();assert(shown("spill0701fluid057PoolMilky"))
end

-- 3. The ninth spill leaves a stain from the oldest uncovered puddle.
local many={}
for i=1,8 do many[i]={x=2+i*.4,y=-2,q095=1,wide095=1,sample=clone(clean)} end
many[1].pad=0
reset(many)
miss("oil",5)
b=shop.basin070
assert(#b.spills==8 and b.spills[1].pad==0,"covered puddle kept")
assert(#b.stains==1 and near(b.stains[1].x,2.8) and b.stains[1].s>=.4)
assert(S.notice170,"the dried spill is told")

-- 4. Even a double spill takes one pad. Prompt work leaves bare concrete.
reset({{x=-3,y=2.2,q095=2,wide095=1.4,sample=clone(clean)}})
b=shop.basin070
assert(not K.clean(S,"spill0701",m),"no pad, no cleanup")
assert(K.clean(S,"pads080",m) and m.held=="pad080")
look(-2,2.2)
assert(not act("use") and m.held=="pad080" and not b.spills[1].pad,"aimed away")
look(-3,2.2)
assert(act("use") and not m.held and b.spills[1].pad==0)
wait(2)
assert(b.spills[1].pad==1 and K.clean(S,"spill0701",m))
assert(#b.spills==0 and #(b.stains or {})==0)

-- 4b. Stacked puddles from an old save become one. A puddle further off stays.
reset({{x=-3,y=2.2,q095=.5,sample={k=.1}},{x=-3.15,y=2.3,q095=.6,sample={k=.1}},{x=-3.05,y=2.25,q095=.4,sample={k=.1}},{x=-1,y=2.2,q095=.5,sample={k=.1}}})
b=shop.basin070
wait(.25)
assert(#b.spills==2,#b.spills)
draw()
-- Oil and coolant side by side stay apart, but one pad covers both.
reset({{x=-3,y=2.2,q095=1,sample=clone(clean)},{x=-3.1,y=2.3,q095=1,sample={k=.1}}})
b=shop.basin070
wait(.25);assert(#b.spills==2)
assert(K.clean(S,"pads080",m));look(-3,2.2);assert(act("use"))
assert(#b.spills==1 and b.spills[1].pad==0 and near(b.spills[1].q095,2))
wait(2);assert(K.clean(S,"spill0701",m) and #b.spills==0)

-- 5. An early lift keeps the pad in hand and leaves a smaller puddle.
reset({{x=-3,y=2.2,q095=1,wide095=1,sample=clone(clean),pad=.4}})
assert(K.clean(S,"spill0701",m) and m.held=="pad080")
local v=shop.basin070.spills[1]
assert(v.q095<1 and v.q095>0 and not v.pad)

-- 6. Oil left to soak stains. The wheel scrubs it, notch by notch.
reset({{x=-3,y=2.2,q095=1,wide095=1,sample=clone(clean)}})
b=shop.basin070
K.wick(S,300)
b.spills[1].pad=1
assert(K.clean(S,"spill0701",m) and #b.spills==0 and #b.stains==1 and near(b.stains[1].s,1))
draw();assert(shown("stain0951oil"))
look(-3,2.2)
act("scroll",1)
assert(near(b.stains[1].s,1),"empty hands cannot scrub")
assert(K.clean(S,"pads080",m))
look(-2,2.2)
assert(act("scroll",1) and near(b.stains[1].s,1),"wheel off the stain does nothing")
look(-3,2.2)
assert(not act("use") and near(b.stains[1].s,1),"E alone does not scrub")
b.spills[1]={x=-3,y=2.2,q095=.2,wide095=.45,sample=clone(clean)}
act("scroll",1)
assert(near(b.stains[1].s,1),"wet fluid comes up first")
b.spills[1]=nil
act("scroll",1)
assert(near(b.stains[1].s,.88) and m.scrub095)
local passes=1
while b.stains[1] and passes<20 do act("scroll",-1);passes=passes+1 end
assert(passes>=8 and passes<=9 and #b.stains==0,passes)
draw();assert(not shown("stain0951oil") and m.held=="pad080")
local _,msg=act("drop")
assert(msg:find("discarded") and not m.held)

-- 7. Old, copied and damaged floor records.
reset({{x=-3,y=2.2,left080=.5,sample=clone(clean)}},{"x",{x=1},{x=0,y=0,s="a",r=1},{x=-2,y=2.2,kind="coolant",s=.5,r=1}})
assert(shown("spill0701fluid057PoolAmber") and shown("stain0954coolant") and not shown("stain0953oil"))
shop.basin070=clone(shop.basin070)
draw();assert(shown("spill0701fluid057PoolAmber") and shown("stain0954coolant"))
shop.basin070.spills[1].pad=1
assert(K.clean(S,"spill0701",m) and #shop.basin070.spills==0)
reset("bad","bad")
assert(miss("oil",5) and #shop.basin070.spills==1)

-- 8. Another mode owning the hands neither moves the basin nor hides the floor.
reset({{x=-3,y=2.2,q095=1,wide095=1,sample=clone(clean)}})
shop.basin070.pose={x=-2.6,y=2.9,a=.4}
draw()
local pan=p.maintenance_pan
local function other()
 for k in pairs(p) do p[k]=nil end
 S.diagnosis={}
 assert(not D.prepare(S))
 M.position(S,spawn,move,S.rot)
 S.diagnosis=nil
end
other()
assert((p.maintenance_pan-pan):length()<.001 and shown("spill0701fluid057PoolAmber"))
S.loft130=nil
other()
assert((p.maintenance_pan-pan):length()>.5 and not shown("spill0701fluid057PoolAmber"),"cart layout unchanged")
S.loft130=true

-- 9. A jug that was never poured still goes back to its own spot.
local function at(k,x,y) local s=shop.spots350 and shop.spots350[k];return s and (s[1]-x)^2+(s[2]-y)^2<.35^2 end
reset()
shop.spots350=nil
assert(hand("coolantJug") and m.held=="coolant")
draw();look(-3.12,2.22)
assert(act("drop") and not m.held and not (shop.spots350 and shop.spots350.coolantJug))
draw();assert(not S.notice170,"a normal return is not a lost jug")

-- 10. After a pour it stays with the player.
d.bottom.oil=4
draw()
assert(hand("oilJug"));draw()
assert(hand("oilFill") and m.pouring)
assert(D.update(S,4) and d.bottom.oil==5 and m.held=="oil" and not m.pouring and m.loose095)
draw()
f=vec3(0,0,1)
assert(not act("use") and m.held=="oil" and not (shop.spots350 and shop.spots350.oilJug),"refused spot changes nothing")
look(-3.12,2.22)
assert(act("drop") and not m.held and at("oilJug",-3.12,2.22),"set down where aimed")
draw();assert(not S.notice170)
-- Looking at the ceiling, it lands within a step instead.
assert(hand("oilJug"));m.loose095=true
eye,f=floor(-2.6,1.2)+vec3(0,0,1.1),vec3(0,0,1)
assert(act("drop") and not m.held)
local s=shop.spots350.oilJug
assert((s[1]+2.6)^2+(s[2]-1.2)^2<.9^2,"beside the player")

-- 11. A mode change that empties the hands leaves the jug beside the player.
assert(hand("oilJug"))
eye,f=floor(-3.1,2.6)+vec3(0,0,1.1),S.rot*vec3(0,1,0)
draw()
other()
s=shop.spots350.oilJug
assert(not m.held and (s[1]+3.1)^2+(s[2]-2.6)^2<.9^2 and S.notice170)

-- 12. Trading jugs trades their places too.
shop.spots350={oilJug={-3.5,2.2,0,0}}
reset()
assert(hand("oilJug"));draw()
S.loft130=nil
M.swap095(S,m,"coolant")
assert(shop.spots350.oilJug[1]==-3.5 and not shop.spots350.coolantJug,"cart jugs keep their shelf")
S.loft130=true
assert(X.other(S,m,"coolantJug") and m.held=="coolant" and m.loose095)
assert(near(shop.spots350.oilJug[1],-4.23) and near(shop.spots350.oilJug[2],.9) and shop.spots350.coolantJug[1]==-3.5)
draw()

-- 13. A full radiator lifted out through the walk-up parts path.
d.systems=d.systems or shadetree_systems.new()
B.prepare(d,true)
local function radiator(pose)
 reset()
 shop.basin070.pose=pose
 d.fluid057=nil
 d.bottom.petcockOpen=nil
 d.bottom.coolant=80
 d.systems.links.upperHose,d.systems.links.lowerHose=true,true
 draw()
 d.bay1000=d.bay1000 or {};d.bay1000.stops120=d.bay1000.stops120 or {}
 d.bay1000.stops120.fixradiator1,d.bay1000.stops120.fixradiator2=0,0
 assert(not hand("radiator") and d.bottom.coolant==80,"hoses still on")
 d.systems.links.upperHose,d.systems.links.lowerHose=false,false
 draw()
 local ok,why=hand("radiator")
 assert(ok and S.grip10 and d.bottom.coolant==0,why)
 draw()
end
local function refit()
 local o=d.bay1000.items[S.grip10]
 local t=S.maintenanceTargets.radiator
 point(t)
 local _,_,r=shadetree_parts120.target(S,o,eye,f)
 assert(r and shadetree_parts120.fit(S,r) and not S.grip10)
end
radiator()
b=shop.basin070
assert(#b.spills==1 and near(b.spills[1].q095,.8) and b.spills[1].sample.k)
assert(d.bottom.coolant==0 and S.notice170 and m.drip057.miss and shown("fluid057DripCoolant"))
draw();assert(#b.spills==1 and near(b.spills[1].q095,.8),"spills once")
refit()
radiator({x=.306,y=1.97,a=0})
assert(not shop.basin070.spills and near(d.fluid057.pool.c,80) and d.bottom.coolant==0,"basin caught it")
refit()

-- 14. Water pump off spills. A drained system or a different engine does not.
local function opened(change)
 reset()
 d.fluid057=nil
 d.bottom.petcockOpen=nil
 d.bottom.coolant=60
 draw()
 local pump=d.top.pump
 d.bottom.coolant=0
 change()
 assert(D.prepare(S))
 M.position(S,spawn,move,S.rot)
 D.finish(S)
 d.top.pump,d.bottom.petcockOpen=pump,nil
 return shop.basin070.spills
end
local wet=opened(function() d.top.pump=false end)
assert(wet and #wet==1 and near(wet[1].q095,.6))
assert(not opened(function() d.top.pump=false;d.bottom.petcockOpen=true end),"already drained")
assert(not opened(function() d.top.pump=false;S.cool095.id="other" end),"another engine selected")
assert(not opened(function() end),"sealed system lost its level elsewhere")

draw()
print("PASS quantity, merge, milky blend, wet limit, two pads, soak, scrub, old and damaged records, busy modes, jug return, set down, lost hold, swap, radiator and pump spills")
""")
