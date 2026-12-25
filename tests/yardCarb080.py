"""Actual salvage unload and hot swaps with old saves, rack validation and a loose snapshot."""
from pathlib import Path
base=Path("tests/yard400.py").read_text(encoding="utf8")
# Reuse the paid truck haul, a save reload and the next week's inventory.
code=base.replace('print("PASS physical salvage', '''
local P=shadetree_performance
local R=P.carb080
local w=lot.w[1]
assert(d.performance.carbRack080[id].bodyWear080==w)
assert(not d.carb065 and d.performance.fitted.carb==1)
d=reload_save(d)
assert(A.valid(d))
local function stage(cfm)
 for k,r in ipairs(P.rows(d)) do
  if r.family=="carb" and r.name:match("^"..cfm) then
   assert(P.buy(d,k))
   return
  end
 end
 error("Missing speed shop row "..cfm)
end
local yard=id=="carb2" and 550 or 750
stage(yard)
assert(not P.use(d,"carb",0),"still fitted")
-- The carrier is off the engine and belongs to the loose part in the bay.
d.loc.carb=12
d.loc.quad=-2
d.bay1000={items={current={source="quad",info={}},other={key="quad",info={cb065={jets1=88}}}}}
assert(P.use(d,"carb",0))
assert(R.valid(d) and P.valid(d))
local function active()
 local a=d.carb065.quad
 local loose=d.bay1000.items.current.info.cb065
 assert(a~=loose and a.bodyWear080==loose.bodyWear080)
 assert(d.bay1000.items.other.info.cb065.jets1==88)
 return a
end
assert(active().bodyWear080==w)
local origin
for k,row in ipairs(P.rows(d)) do
 if row.family=="carb" and row.name:match("^"..yard) then origin=row.spec end
end
assert(origin and origin:match("Yard body"))
local function observe()
 d.loc.quad=0
 local r=R.symptoms(d)
 d.loc.quad=-2
 return r
end
assert(observe().starved==(w>40))
assert(observe().pump==(w>60))
-- Lose a bolt stop. The next stock body must not inherit the interrupted job.
active().turn1="0313"
stage(650)
assert(P.use(d,"carb",0))
assert(not d.carb065.quad and not d.bay1000.items.current.info.cb065)
assert(d.performance.carbRack080[id].turn1=="0313")
stage(850)
assert(P.use(d,"carb",0))
assert(not d.carb065.quad and not observe().starved)
d=reload_save(d)
assert(P.valid(d))
stage(yard)
assert(P.use(d,"carb",0))
local h=active()
assert(h.turn1=="0313" and h.bodyWear080==w)
h.turn1="3333"
h.jets1,h.mate1,h.bowl1,h.pump1=0,0,0,0
stage(650);assert(P.use(d,"carb",0))
d=reload_save(d)
local shelf=d.performance.carbRack080
shelf[id].turn1="1234";assert(not P.valid(d));shelf[id].turn1="3333"
shelf[id].bodyWear080=-5;assert(not P.valid(d));shelf[id].bodyWear080=w
shelf.carb1=shelf[id];assert(not P.valid(d));shelf.carb1=nil
stage(yard);assert(P.use(d,"carb",0))
assert(active().bowl1==0 and not observe().starved and not observe().pump)
assert(P.valid(d))
-- Older saves had one active quad and no shelf condition. Do not guess
-- missing history or clear a current defect on first swap.
d.performance.carbRack080=nil
d.carb065.quad.valve1=87
stage(650);assert(P.use(d,"carb",0))
assert(not d.carb065.quad)
stage(yard);assert(P.use(d,"carb",0))
assert(active().valve1==87)
for _,w0 in ipairs({2,20,21,40,41,60,61,75}) do
 local p=P.new()
 R.shelveBody(p,"carb2",w0)
 local z={loc={quad=0},carb065={quad=p.carbRack080.carb2}}
 local r=R.symptoms(z)
 assert(r.starved==(w0>40) and r.pump==(w0>60) and not r.seep and not r.valve)
 local h0=z.carb065.quad
 assert((h0.bowl1>28)==(w0>40) and (h0.bowl1>8)==(w0>20) and R.valid(z))
end
print("PASS body swaps, loose snapshot, save continuity, fresh purchase, fault bands and shelf validation")
print("PASS physical salvage''')
exec(code)
