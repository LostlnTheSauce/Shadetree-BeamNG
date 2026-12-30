"""0.57 fluid evidence. Inspection off. Replays an oil change on Vic's car with a
leaking head gasket and a worn rod shell through the real E dispatcher, then
checks that fresh fluid hides the fault only until the engine runs again.
Run from the project directory with Lupa, BEAMNG_HOME and (optionally) node.
Run python fluid057.py first so the new meshes exist."""
from pathlib import Path
from xml.etree import ElementTree as ET
import os,json,shutil,subprocess
from lupa.lua51 import LuaRuntime
src=Path('tests/jobs111.py').read_text()
setup=src[src.index('game=Path('):src.index('vm.execute("""\nshadetree_spark.sound')]
setup=setup.replace('scenarios tools1000','undercar performance running600 coach600 ownership600 career500 scenarios service600 clock600 career700 delivery170 loft130 dipstick130 battery130 tools1000')
vm=LuaRuntime()
exec(setup)
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local A,D,B,M,X=shadetree_assembly,shadetree_direct1000,shadetree_bay1000,shadetree_maintenance,shadetree_dipstick130
local F=dofile("mod/lua/common/stgFluid057.lua")
local S={data=assert(shadetree_scenarios.build(8)),rear1000=true,centre=vec3(0,0,0),
 rot=quatFromEuler(0,0,.6),standStage="vehicle",objects={},pos={},bare10=true}
local d=S.data
-- Open bay with the red fluid cart, as in jobs111.
S.mount=S.centre+S.rot*vec3(0,1.32,.82)
S.bench=S.centre+S.rot*vec3(2.15,.27,.9)
S.pos.pump=S.mount+S.rot*vec3(.20,.362,.030)
S.pos.nut=S.mount+vec3(0,0,.206*.62)
for i=1,8 do S.pos["rail"..i]=S.mount+S.rot*vec3(i<=4 and -.15 or .15,((i-1)%4-1.5)*.137,-.084) end
local eye,f=vec3(1,0,1),vec3(0,1,0)
core_camera={getPosition=function() return eye end,getForward=function() return f end}
local function aim() return nil end
local p,model,report={},{},nil
guihooks={trigger=function(name,data) assert(name=="ShadetreeFluid130") report=data end}
local function spawn(k,m) S.objects[k]=k;model[k]=m end
local function move(k,pt,rot) assert(S.objects[k] and pt.x and rot.w,k);p[k]=pt end
local function draw()
 for k in pairs(p) do p[k]=nil end
 assert(D.prepare(S))
 for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance,shadetree_battery130}) do
  mod.position(S,spawn,move,S.rot)
 end
 D.finish(S)
 assert(A.valid(d),"save rejected")
end
-- Hidden props are parked 30 m below the shop. Shown means near the basin.
local function shown(name) local q=p["maintenance_"..name];return q and q.z>S.centre.z-5 end
local function point(t,x,y,z)
 eye=t+S.rot*vec3(x or -1.03,y or .37,z or .73)
 f=(t-eye):normalized()
end
-- Normal standing and crouching positions around the bay and the cart.
-- The first one that puts the crosshair on the intended target is used.
-- Includes the maintenance400 underside view and the jobs111 radiator view.
local views={{-1.03,.37,.73},{-.34,.95,.48},{.34,.95,.48},{-.73,.19,.58},{.73,.19,.58},{0,1.05,.35},{.4,-.9,.8},{-.7,-.6,.9},
 {-.55,-.63,.49},{-.05,.33,.88},{-.57,.33,.88}}
local function target(id) return S.maintenanceTargets[id] or S.evidence057 and S.evidence057[id] end
local function find(id,at)
 local seen={}
 for _,v in ipairs(views) do
  point(at,unpack(v))
  local h=D.pick(S,eye,f)
  if h and h.id==id then return v end
  seen[#seen+1]=h and h.id or "nil"
 end
 error(id.." not reachable, got "..table.concat(seen," "))
end
local n=0
local function use(id,ok,at,turn)
 draw()
 at=at or assert(target(id),id)
 find(id,at)
 local good,msg=B.act(S,turn and "scroll" or "use",turn or 0,aim)
 assert(good==(ok~=false),id.." "..tostring(msg))
 draw()
 n=n+1
 return msg
end
-- The sump plug takes a wrench. E alone does nothing to a tight one, the last
-- turn lets the oil go, and it starts by hand on the way back in.
local function plug()
 local b=d.bottom
 if not b.drainOpen then
  use("drain",false)
  assert(shadetree_tools1000.select(d,"combo","1/2"));use("drain",false,nil,-1)
  assert(shadetree_tools1000.select(d,"combo","5/8"))
  local had=b.oil
  for i=1,20 do if b.drainOpen then break end;assert(b.oil==had,"oil left past a threaded plug");use("drain",true,nil,-1) end
  assert(b.drainOpen and b.drainTurns096==nil)
 else
  use("drain");assert(not b.drainOpen and b.drainTurns096==1 and shadetree_bottom.valid(b))
  for i=1,20 do if not b.drainTurns096 then break end;use("drain",true,nil,1) end
  assert(b.drainTurns096==nil)
 end
end

local function off() S.fluidReading130={id=d.serial,rpm=0,coolantTemp=150} end
local function run(seconds)
 S.fluidReading130={id=d.serial,rpm=900,coolantTemp=190}
 for _=1,seconds*4 do X.update057(S,.25) end
 off()
end
local function stick()
 use("dipstick");local r=report;use("dipstick",true,S.dipSeat130 or nil)
 return r
end
local function copy(a) local c={} for i,v in ipairs(a) do c[i]=v end return c end
local function same(a,b) for i=1,#a do if a[i]~=b[i] then return false end end return #a==#b end

-- 1. Old save: no record yet. The fault is already in the oil when first checked.
assert(shadetree_health.seedFault(d,"gasket",2,72))
assert(shadetree_health.seedFault(d,"bearing",3,74))
d.fluid057=nil
off()
draw()
assert(A.valid(d) and F.valid(d.fluid057),"seeded record valid")
local health=copy(d.health.damage)
local r=stick()
assert(r.kind=="oil" and r.look and r.look.film>.4 and r.look.glitter>.6 and r.look.copper,"milky, coppery stain")
assert(r.look.tint~=F.look({w=0,m=0,s=0,a=0}).tint)
use("coolantFill");assert(report.look and report.look.sheen>=F.SHEEN,"oil film on coolant")

-- 2. Drain into the basin. The stream at the plug shows the colour.
use("pan")
plug();assert(d.bottom.oil==0)
draw()
assert(S.fluids1000.drip057 and shown("fluid057DripMilky"),"milky stream at the plug")
assert((p.maintenance_fluid057DripMilky-S.maintenanceTargets.drain):length()<.001)
local st=d.fluid057
assert(st.pool and math.abs(st.pool.q-3.5)<1e-6 and st.pool.w>.4)
X.update057(S,5);draw()
assert(not S.fluids1000.drip057 and not shown("fluid057DripMilky"),"stream stops")
assert(not S.evidence057,"basin is under the engine, nothing to aim at yet")

-- 3. Physical filters retain their own media. Preserve the old can-on-cart
-- assertions below with an explicitly migrated pre-0.90 evidence record.
local spare=dofile("mod/lua/common/stgFreight090.lua")
local function changeFilter()
 use("filter",false)
 for i=1,3 do use("filter",true,nil,-1) end
 use("filter")
 local id=assert(S.grip10)
 local old=assert(d.bay1000.items[id])
 assert(not st.used and old.part090.sample and not d.bottom.filter)
 st.used=old.part090.sample
 d.bay1000.items[id]=nil
 S.grip10=nil
 -- The vacant mount is only actionable with a replacement in hand.
 draw()
 for _,v in ipairs(views) do
  point(target("filter"),unpack(v))
  local h=D.pick(S,eye,f)
  assert(not h or h.id~="filter","empty filter mount captured aim")
 end
 assert(not d.bottom.filter)
 local fresh=spare.record(d,B.item120("oilFilter","Oil filter"),"oilCan",nil,0)
 assert(B.carry340(S,nil,fresh))
 point(target("filter"))
 assert(B.act(S,"use",0,aim))
 assert(not S.grip10 and d.bottom.filter and d.bottom.filterTurns090==0)
 for i=1,3 do use("filter",true,nil,1) end
 assert(d.bottom.filterTurns090==3)
end
changeFilter()
assert(st.used and st.used.t>.6 and not st.used.cut)
plug()
assert(st.t==0,"new filter starts clean")
use("oilJug");use("oilFill",true,S.fillNeck130)
D.update(S,4)
assert(d.bottom.oil==5 and S.fluids1000.held=="oil" and not S.fluids1000.pouring)
assert(B.act(S,"drop",0,aim))
draw()
assert(st.w==0 and st.m==0 and st.s==0,"fresh oil is clean")
r=stick();assert(r.look.film==0 and r.look.glitter==0 and not r.look.copper,"clean stain after the change")
assert(same(health,d.health.damage),"fluid change touched health")

-- 4. Slide the basin out and read the evidence by eye.
local msg=use("pan");assert(tostring(msg):find("on the cart"),msg)
assert(shown("fluid057PoolMilky") and shown("fluid057GlintCopper") and shown("fluid057FilterUsed"))
assert(not shown("fluid057PoolAmber") and not shown("fluid057FilterCut"))
local e=assert(S.evidence057)
assert(e.basinOil and e.oldFilter)
-- The handle still slides the basin, the pool and filter stay distinct.
local handle=S.maintenanceTargets.pan
assert((e.basinOil-handle):length()>.2 and (e.oldFilter-handle):length()>.2 and (e.oldFilter-e.basinOil):length()>.12)
for _,k in ipairs({"pan","basinOil","oldFilter"}) do find(k,target(k)) end
find("pan",handle);assert(D.pick(S,eye,f).label=="E   Slide basin under sump")
find("oldFilter",e.oldFilter);assert(D.pick(S,eye,f).label=="E   Cut the can open")
use("oldFilter")
assert(st.used.cut and shown("fluid057FilterCut") and shown("fluid057PleatsCopper") and shown("fluid057PleatsMilky"))
assert(not shown("fluid057FilterUsed"))
use("oldFilter")
assert(not st.used and not shown("fluid057FilterCut"))
use("basinOil")
assert(not st.pool and not shown("fluid057PoolMilky") and not S.evidence057)

-- 5. The fault comes back as soon as the engine runs.
run(150)
draw()
r=stick()
assert(r.look.film>.35 and r.look.glitter>.5,"milky and glittering again after a run")
assert(st.t>.5,"new filter is already catching metal")
assert(same(health,d.health.damage))

-- 6. Driving counts through the saved odometer, even with nothing ticking.
d.meters806=(d.meters806 or 0)+4000
draw()
assert(st.w>F.target(d).w*.9)

-- 7. Repair the engine. Old oil stays milky until it is changed, then stays clean.
d.health.damage[78],d.health.damage[79]=0,0
for i=25,32 do d.health.damage[i]=0 end
d.health.damage[75],d.bottom.wear=0,0
run(60);draw()
assert(st.w>.35,"repair alone does not clean the oil")
use("pan");plug();changeFilter();plug()
use("oilJug");use("oilFill",true,S.fillNeck130);D.update(S,4)
assert(B.act(S,"drop",0,aim))
run(300);draw()
r=stick()
assert(r.look.film==0 and r.look.glitter==0,"verified repair stays clean")
assert(not F.glint(st.t,.05),"clean pleats on the next filter")
use("pan");use("oldFilter");use("oldFilter");use("basinOil")
assert(not st.pool and not st.used)

-- 8. Coolant drain, oily sheen in the basin, dilution on refill.
d.health.damage[78]=80
run(200);draw()
assert(st.k>=F.SHEEN)
use("pan");use("petcock");draw()
assert(shown("fluid057DripCoolant") and shown("fluid057DripSheen"))
assert(d.bottom.petcockOpen)
use("petcock");assert(not d.bottom.petcockOpen)
use("pan");draw()
assert(shown("fluid057Coolant") and shown("fluid057Sheen") and not shown("fluid057PoolBlack"))
use("coolantJug");use("coolantFill",true,S.fillNeck130);D.update(S,5)
assert(S.fluids1000.held=="coolant" and B.act(S,"drop",0,aim))
draw();assert(st.k==0 and d.bottom.coolant==100)

-- 9. Damaged or foreign records are replaced, never fatal to the save.
for _,bad in ipairs({{v=1,w="x"},{v=2},"text",{v=1,w=.1,m=.1,s=.1,a=.1,t=.1,k=.1,q=9,c=0,f=true,km=0,idle=0}}) do
 d.fluid057=bad;draw()
 assert(F.valid(d.fluid057) and A.valid(d))
end
for k,v in pairs(d.fluid057) do assert(type(k)=="string" and (type(v)=="number" or type(v)=="boolean" or type(v)=="table"),k) end

-- 10. A healthy engine with old oil: brown, never milky, no flakes.
for i=1,#d.health.damage do d.health.damage[i]=0 end
d.bottom.wear=0;d.fluid057=nil;draw()
assert(F.shade(d.fluid057)=="Brown" and not F.glint(d.fluid057.m,.35) and d.fluid057.w==0)

-- 11. A top-up dilutes in proportion; dilution never adds contamination.
local t={bottom={oil=2.5,coolant=100,filter=true,wear=0},health={damage=copy(health)}}
local s=F.sync(t);s.w=.8;t.bottom.oil=5;F.sync(t);assert(math.abs(s.w-.4)<1e-9)
t.bottom.oil=4;F.sync(t);assert(math.abs(s.w-.4)<1e-9)

local names={}
for _,m in pairs(model) do if m:match("^fluid057") then names[#names+1]=m end end
table.sort(names)
spawned057=table.concat(names," ")
print("PASS fluid evidence, "..n.." uses: seeded old save, milky/copper stain, stream, basin, cut filter, return after run, odometer, repair, coolant sheen, bad records")
""")
names=vm.globals().spawned057.split()
root=Path('mod/art/shapes/shadetree_grant')
materials=json.loads((root/'main.materials.json').read_text())
missing=[k for k in names if not (root/f'stg_{k}.dae').exists()]
assert not missing,f"run python fluid057.py first, missing {missing}"
for k in names:
    for tri in ET.parse(root/f'stg_{k}.dae').findall('.//{*}triangles'):
        assert tri.get('material') in materials,(k,tri.get('material'))
print(f'PASS {len(names)} evidence meshes and material bindings')
node=shutil.which('node')
if node:
    js=r"""
const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm')
const src=fs.readFileSync('mod/ui/modModules/shadetree12/shadetree12.js','utf8').replaceAll('\r','')
let el
const root={querySelector:()=>el,appendChild:e=>el=e}
const ctx={root,document:{createElement:()=>({style:{},setAttribute(){},remove(){el=null}})},setTimeout(){},clearTimeout(){}}
vm.runInNewContext(src.slice(src.indexOf('let fluidExpiry130')).split('\n}\n')[0]+'\n}',ctx)
const html=p=>{ctx.fluid130(p);assert.ok(!/undefined|NaN/.test(el.innerHTML));return el.innerHTML}
const plain=html({kind:'oil',value:4.5,mode:'dipstick'})
assert.ok(!plain.includes('stgGaugeOil057')&&plain.includes('url(#stgGaugeOil)'))
const milky=html({kind:'oil',value:4.5,mode:'dipstick',look:{tint:'#b39a74',film:.7,glitter:.8,copper:true}})
assert.ok(milky.includes('url(#stgGaugeOil057)')&&milky.includes('#b39a74')&&milky.includes('#f4e9d4')&&milky.includes('#ffb07a'))
assert.ok(!/milky|glitter|bearing|gasket/i.test(milky.replace(/<[^>]*>/g,'')),'no diagnosis words')
const bad=html({kind:'oil',value:4.5,mode:'dipstick',look:{tint:'red"/><script>',film:NaN,glitter:'x'}})
assert.ok(!bad.includes('<script>')&&!bad.includes('stgGaugeOil057'))
assert.ok(html({kind:'coolant',value:80,mode:'coolantFill',look:{sheen:.6}}).includes('#5a3b14'))
assert.ok(!html({kind:'coolant',value:80,mode:'coolantFill'}).includes('#5a3b14'))
console.log('PASS close-up stain, beads, flakes, sheen, escaping, unchanged without look')
"""
    subprocess.run([node,'-e',js],check=True)
else:
    print('SKIP UI check, node not found')
