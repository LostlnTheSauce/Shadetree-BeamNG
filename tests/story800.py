"""Story cards for all ten files and the read-only notebook guide."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals()['shadetree_story800']=vm.execute(Path('mod/lua/ge/extensions/shadetree/story800.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local S=shadetree_story800
local spots={office=true,nose=true,stand=true,truck=true,door=true}
for i=1,10 do
 local c=S.get(i,"Sam","Old Blue")
 for _,k in ipairs({"title","subtitle","intro","objective","tip"}) do
  assert(type(c[k])=="string" and #c[k]>0,i..k)
  assert(not c[k]:find("%%"),i..k.." placeholder")
 end
 assert(spots[c.spot],i)
end
assert(S.get(8,"Sam%1","Car").intro:find("Sam%%1"))
assert(S.get(8,nil,nil).objective:find("Uncle Vic"))
assert(S.get(99).title=="The Garage")
local function deep(x)
 if type(x)~="table" then return x end
 local o={} for k,v in pairs(x) do o[k]=deep(v) end return o
end
local function same(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local function car()
 return {links={fuel=true,vacuum=true,pump=true},bolts={3,3,3,3},rack={},
  spark={timing=10,coil=true,dist=true,cap=true,rotor=true,plugs={true,true,true,true,true,true,true,true},wires={1,2,3,4,5,6,7,8}},
  top={head={1,1}},bottom={oil=5,coolant=100},systems={charge=100,clog=0},
  service={stage="vehicle",mounts={3,3},links={coolant=true,harness=true,gearbox=true}},
  business={cash=500,cart={},runs={}}}
end
local function expect(d,word)
 local before=deep(d)
 local g=S.guide(d)
 assert(same(before,d),"guide mutated save")
 assert(g.title and g.objective and g.tip)
 assert((g.title..g.objective):lower():find(word),word.." / "..g.title.." / "..g.objective)
end
expect(car(),"test start")
local d=car() d.business.runs={1} expect(d,"another pass")
d=car() d.spark.rotor=false expect(d,"rotor")
-- 0.99: a hidden fault never changes the card. Symptoms come from what the
-- player noticed, so the healthy and the faulty car read the same here.
local plain=S.guide(car())
local function silent(why,fn)
 local d=car() fn(d)
 assert(same(S.guide(d),plain),why.." changed the notebook: "..S.guide(d).title)
end
silent("crossed lead",function(d) d.spark.wires[3],d.spark.wires[4]=4,3 end)
silent("weak battery",function(d) d.systems.charge=4 end)
silent("low oil",function(d) d.bottom.oil=3.5 end)
silent("low coolant",function(d) d.bottom.coolant=55 end)
silent("worn plug",function(d) d.health={damage={[59]=84}} end)
silent("clogged filter",function(d) d.systems.clog=92 end)
silent("vacuum hose",function(d) d.links.vacuum=false end)
silent("loose carb",function(d) d.bolts[2]=1 end)
silent("timing",function(d) d.spark.timing=0 end)
d=car() d.parcel={sku=1} expect(d,"parcel")
d=car() d.rack={{id=1}} expect(d,"rack")
d=car() d.business.cart={1} expect(d,"order")
d=car() d.service.stage="hoist" expect(d,"crane")
d=car() d.service.links.harness=false expect(d,"harness")
d=car() d.top.head[2]=0 expect(d,"heads")
d=car() d.business.career700={owed=120} expect(d,"rent")
d=car() d.business.career700={owed=0,truck=1} expect(d,"motormart")
expect({},"test start")
expect({links="bad",spark=4,business={career700=7}},"test start")
assert(S.guide(nil).title)
print("story800 ok")
""")
