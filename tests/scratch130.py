"""From Scratch. Exercise production fixture rays, real part ids, loose pieces,
player-selected tools, shelf placement and stand/crane transfer with JSON reloads.
No native renderer, room collisions or human discovery in this test.
"""
from pathlib import Path
import json
# Share the game math loader and setup with the older Basket Case playtest.
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
src=Path('mod/lua/ge/extensions/shadetree')
for k in "parts120 handling story800 stand battery130 dipstick130 saves800 clock600 delivery170 undercar".split():
 vm.globals()["shadetree_"+k]=vm.execute((src/(k+".lua")).read_text())
script=Path("tests/rebuild1100.inc").read_text()
def sub(x,y):
 global script
 assert x in script,x
 script=script.replace(x,y,1)
sub('local ok,msg=D.act(S,{kind=kind,id=id},nil,nil,0)',r'''
 local ok,msg
 local found
 if kind=="service" and (id:match("^lifter") or id:match("^rod") or id:match("^rocker")) then
  -- the owner built the left bank with the right tray row, then reloaded.
  -- The remaining rocker positions follow their new vacant seat ids.
  probe(S,"service")
  local k,n=id:match("^(%a+)(%d+)$")
  local source=k..((tonumber(n)+7)%16+1)
  if k=="rocker" and tonumber(n)>8 then source=id end
  local p=assert(S.tray140[source],source)
  aimAt(p+S.rot*vec3(.01,.02,.63),p)
  assert(B.act(S,"use",0,aim))
  local o=assert(d.bay1000.items[S.grip10],id)
  assert(o.minor and o.minor.id==source or o.repair510 and source==(o.repair510.sku==7 and "lifter" or "rod")..o.repair510.index,id)
  p=assert(S.serviceTargets[id],id)
  aimAt(p+S.rot*vec3(.06,.05,.74),p)
  assert(B.act(S,"use",0,aim))
  assert(not S.grip10,id)
  if id=="rocker8" then check("first bank") end
  r.parts=r.parts+1
  return
 end
 for key,o in pairs(d.bay1000.items) do
  local oil=kind=="shortblock" and id=="filter" and o.part090 and o.part090.kind=="oilCan"
  local starter=kind=="spark" and o.repair510 and o.repair510.sku==6 and id=="plug"..(o.repair510.index==1 and 8 or o.repair510.index==8 and 1 or o.repair510.index)
  if oil or starter or o.minor and o.minor.kind==kind and o.minor.id==id then
   if kind=="spark" and id=="plug1" then
    for k,v in pairs(d.bay1000.items) do
     if v.minor and v.minor.id=="plug8" then key,o=k,v;break end
    end
    assert(starter and o.repair510.index==8 or o.minor.id=="plug8")
   end
   pick(key,o)
   found=true
   -- Generate the current mount, then aim exactly at that seat.
   probe(S,kind,id)
   local p=S[groups[kind]][id]
   if kind=="spark" and id:match("^plug%d") then
    -- Approach the exposed bank. The old fixed world offset placed plugs
    -- in the far head through the block regardless of stand orientation.
    local q=S.transfer and S.transfer.rot or S.rot
    local side=(p-S.mount):dot(q*vec3(1,0,0))<0 and -1 or 1
    aimAt(p+q*vec3(.46*side,.09,.33),p)
   elseif kind=="shortblock" and (id:match("^main") or id:match("^rodCap") or id=="pan" or id=="panSeal" or id=="pickup" or id=="pump") then
    aimAt(p+S.engineFrame180*vec3(.06,.08,-.65),p)
   elseif kind=="surgery" and not id:match("^gasket") then
    aimAt(p+S.engineFrame180*vec3(.21,.77,.34),p)
   else aimAt(p+vec3(.61,.22,.47),p) end
   ok,msg=B.act(S,"use",0,aim)
   assert(not S.grip10,id.." still held "..tostring(msg))
   assert(not d.bay1000.items[key],id.." dropped")
   if oil then
    assert(d.bottom.oil090.serial==o.part090.serial and d.bottom.filterTurns090==0)
    for turn=1,3 do
     assert(D.act(S,{kind=kind,id=id},nil,nil,1))
     assert(d.bottom.filterTurns090==turn)
    end
   end
   break
  end
 end
 if not found then
  ok,msg=D.act(S,{kind=kind,id=id},nil,nil,0)
 end
''')
sub('for i=1,8 do fit("spark","plug"','B.stockPlugs170(S)\nfor i=1,8 do fit("spark","plug"')
sub('local function fit(kind,id)',r'''
local function aim()end
local function aimAt(eye,p)
 core_camera.getPosition=function()return eye end
 core_camera.getForward=function()return (p-eye):normalized() end
end
local function pick(id,o)
 local p=S.centre+S.rot*vec3(o.x,o.y,o.z+o.h*.5)
 aimAt(p+S.rot*vec3(0,-.95,.43),p)
 local ok,msg=B.act(S,"use",0,aim)
 assert(ok and S.grip10==id,id.." grabbed "..tostring(S.grip10).." "..tostring(msg))
end
local function unit(kind,id)
 local row
 local parts=kind=="maintenance" and shadetree_systems or shadetree_accessories
 for _,v in ipairs(parts.parts120(d)) do if v.kind==kind and v.id==id and (v.variant==1 or v.stock230) then row=v end end
 assert(row,id)
 local k="unit_"..row.key
 pick(k,assert(d.bay1000.items[k],k))
 local p=S.mount+vec3(.15,0,0)
 -- The two manifolds have separate castings and bank-specific seats.
 if row.stock230 or row.bank then
  probe(S,kind,id)
  p=assert(S[groups[kind]][id],id)
 else S[groups[kind]]={[id]=p} end
 aimAt(p+(row.bank and S.rot*vec3(row.bank==1 and -.55 or .55,.22,.49) or vec3(.55,.22,.49)),p)
 local ok,msg=B.act(S,"use",0,aim)
 assert(ok and not S.grip10 and not d.bay1000.items[k],id.." "..tostring(msg))
 if id=="radiator" then for i=1,2 do for _=1,3 do assert(shadetree_parts120.turn(d,"fixradiator"..i,1)) end end end
 if id=="fuelFilter" then for _=1,3 do assert(shadetree_systems.act(d,id,1)) end end
 r.parts=r.parts+1
end
local function fit(kind,id)''')
sub(' if id:match("^front")', ' if id:match("^fix") then return shadetree_parts120.level(d,id) end\n if id:match("^front")')
sub('check("bare")',r'''
S.rot=quatFromEuler(0,0,.7)
S.objects,S.pos={},{}
S.mount=S.centre+S.rot*vec3(3.74,4.62,1.18)
S.bench=vec3(0,0,.9)
local fixture,stand=shadetree_fixtures1000,shadetree_stand
local function spawn(k)S.objects[k]=k end
local function move()end
local function fixtureE(key,expected)
 fixture.position(S,spawn,move)
 local p=assert(S.fixtures1000Targets[key],key).pos
 local eye=p+S.rot*vec3(.012,-.70,.55)
 aimAt(eye,p)
 local target=fixture.target(S,eye,(p-eye):normalized())
 assert(target and target.id==expected,key.." saw "..(target and target.id or "nil").." wanted "..expected)
 assert(B.act(S,"use",0,aim))
end
local function fitCarry(kind,id)
 local q=quatFromEuler(0,d.service.index*math.pi/4,0)*S.rot
 shadetree_surgery.position(S,spawn,move,q)
 shadetree_shortblock.position(S,spawn,move,q)
 local p=S[groups[kind]][id]
 aimAt(p+S.rot*vec3(.49,.15,.48),p)
 local ok,msg=B.act(S,"use",0,aim)
 assert(ok and not S.carry,"carry "..id.." "..tostring(msg))
 r.parts=r.parts+1
end
local count=0
for u,o in pairs(d.bay1000.items) do
 count=count+1
 local onBench=o.z==.934 and (o.y==6.675 and o.model=="headSeal" or o.y==6.49 and o.model=="crankSeal")
 assert(o.z>=.18 and (onBench or o.y==6.95 or o.y==6.82 and o.z==1.39),u)
 for j,p in pairs(d.bay1000.items) do
  if u~=j and o.z==p.z then
   assert(math.abs(o.x-p.x)>=((o.yaw==0 and o.w or o.l)+(p.yaw==0 and p.w or p.l))*.5,"overlap "..u.." / "..j)
  end
 end
end
assert(count>=49)
assert(stand.resume(S,nil))
local function grip(pos,what)
 local p=S.centre+S.rot*pos
 local eye=p+S.rot*vec3(.08,-.83,.48)
 assert(stand.handle130(S,eye,(p-eye):normalized())==what,"handle not reachable")
end
grip(vec3(3.972,3.99,.84),24)
grip(vec3(2.73,3.89,1.24),9)
check("bare")''')
sub('flip();many("shortblock","piston",8)',r'''
flip()
for i=1,8 do
 assert(not shadetree_pistons1000.turn(d,i,"rod"))
 assert(not shadetree_pistons1000.buy(d,2))
 assert(shadetree_pistons1000.ready(d,i))
 fixtureE("piston"..i,"unit"..i)
 assert(S.carry and S.carry.bench130==i)
 fitCarry("shortblock","piston"..i)
end''')
sub('fit("shortblock","oil")','')
sub('assert(not shadetree_bottom.fault(d.bottom))','')
sub('fit("surgery","gasket"..bank);fit("surgery","head"..bank)',r'''
 assert(shadetree_heads1000.ready(d,bank))
 fit("surgery","gasket"..bank)
 fixtureE("spring"..bank.."_3","casting"..bank.."_3")
 assert(S.carry and S.carry.bench130==bank)
 fitCarry("surgery","head"..bank)
''')
sub('for i=8*bank-7,8*bank do fit("surgery","valve"..i);fit("surgery","spring"..i) end','')
sub('many("service","cover",2)',r'''
for i=1,2 do
 local k="crate_coverSeal"..i
 if d.bay1000.buildBench142 then
 pick(k,assert(d.bay1000.items[k],k))
 local o=assert(d.bay1000.items["crate_service_cover"..i])
 local p=S.centre+S.rot*vec3(o.x,o.y,o.z+o.h*.5)
 aimAt(p+S.rot*vec3(.01,-.86,.36),p)
 assert(B.act(S,"use",0,aim))
 assert(not S.grip10 and not d.bay1000.items[k] and shadetree_systems.cool550.seated141(d,"cover"..i))
 else
  assert(not d.bay1000.items[k] and shadetree_systems.cool550.seated141(d,"cover"..i))
 end
end
many("service","cover",2)''')
sub('fit("surgery","exhaust"..bank)','unit("surgery","exhaust"..bank)\nrow("service","fixexhaust"..bank,4,"9/16")')
sub('do fit("service",k) end','do unit("service",k) end\nrow("service","fixauxstarter",2,"9/16")\nrow("service","fixauxpump",2,"1/2")')
sub('fit("service","auxpulley");fit("service","auxfan")','unit("service","auxpulley")\nrow("service","fixauxpulley",3,"9/16")\nunit("service","auxfan")\nrow("service","fixauxfan",4,"7/16")')
# Since 0.95 the outer belt goes on over a slack alternator, then the bracket is
# tightened to tension it (docs/Drive091.md).
sub('row("service","frontAlt",2,"1/2")','')
sub('check("long")',r"""
unit("service","auxbelt230")
row("service","frontAlt",2,"1/2")
do
 local ok,why=shadetree_accessories.fit120(d,{id="auxbelt230"},false)
 assert(not ok and why:find("Slacken the pivot"),"tensioned belt came off")
end
assert(d.aux.belt230 and not shadetree_top.act(d,"belt",0))
check("long")
""")
sub('seat("base");seat("filter");seat("lid")',r"""
assert(d.links.pump and not d.links.fuel and not A.connect(d,"fuel") and not d.bay1000.items.unit_auxLine230)
assert(not shadetree_parts120.act(S,"service","auxline230",0))
check("line seated")
seat("base");seat("filter");seat("lid")
""")
sub('if not d.links.pump then assert(A.connect(d,"pump")) end','assert(d.links.pump and not d.links.fuel)')
sub('fit("shortblock","coolant")\nassert(d.bottom.oil==5 and d.bottom.coolant==100)','assert(d.bottom.oil==0 and d.bottom.coolant==0)')
sub('local run,why=shadetree_dyno.pull(d)\nassert(run,why);r.hp=run.peakHP','')
sub('install()',r'''
 unit("maintenance","thermostat")
 row("service","fixthermostat",2,"1/2")
 check("water neck on stand")
 assert(stand.resume(S,nil))
 local v={getVelocity=function() return vec3(0,0,0) end}
 assert(stand.toggle(S,v))
 assert(d.service.toCar130 and d.service.stage=="hoist")
 check("hoist")
 assert(d.service.stage=="stand" and not d.service.toCar130,"interrupted lift must settle before interaction")
 assert(stand.resume(S,nil))
 assert(stand.toggle(S,v))
 assert(d.service.stage=="hoist")
 S.return130=true
 assert(stand.toggle(S,v))
 assert(d.service.stage=="stand" and not d.service.toCar130)
 S.return130=nil
 assert(stand.toggle(S,v))
 assert(stand.toggle(S,v))
 assert(d.service.stage=="vehicle" and not d.service.toCar130)
''')
sub('check("installed")',r'''
assert(d.systems.fitted.thermostat==1 and shadetree_parts120.level(d,"fixthermostat1")==3 and shadetree_parts120.level(d,"fixthermostat2")==3)
for _,k in ipairs({"radiator","regulator","fuelFilter","battery"}) do unit("maintenance",k) end
assert(not shadetree_parts120.level(d,"fixbattery1"))
for _,k in ipairs({"upperHose","lowerHose","starterCable","chargeCable","feed"}) do
 assert(shadetree_systems.act(d,k,0))
end
for _,k in ipairs({"positive","ground"}) do
 assert(not shadetree_systems.act(d,k,0))
 for j=1,3 do assert(shadetree_systems.turnTerminal142(d,k,1)) end
 assert(d.systems.links[k])
end
S.maintenance={}
for _,k in ipairs({"oil","coolant"}) do
 assert(shadetree_maintenance.use(S,k.."Jug",0))
 assert(shadetree_maintenance.use(S,k.."Fill",0))
 assert(shadetree_maintenance.advance(S,4) and S.maintenance.held==k)
 assert(shadetree_maintenance.use(S,k.."Jug",0))
end
assert(d.bottom.oil==5 and d.bottom.coolant==100)
check("installed")
local run,why=shadetree_dyno.pull(d)
assert(run,why);r.hp=run.peakHP
''')
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local A=shadetree_assembly
local files={}
function jsonReadFile(p)
 if files[p] then return reload_save(files[p]) end
end
function jsonWriteFile(p,d)
 files[p]=reload_save(d)
 return true
end
FS={fileExists=function(_,p) return files[p]~=nil end}
local Saves=shadetree_saves800
local id=assert(Saves.create({story=10,name="From scratch",cash=0}))
local path=Saves.paths(id)
assert(Saves.activate(id).story==10)
local S={data=assert(jsonReadFile(path)),rear1000=true,loft130=true,centre=vec3(0,0,0)}
assert(S.data.business.cash==0)
local stages={}
local function flip() assert(shadetree_stand.rotate(S,4)) end
local function checkpoint(name)
 stages[#stages+1]=name
 assert(jsonWriteFile(path,S.data))
 assert(Saves.checkpoint(false))
 Saves.leave()
 assert(Saves.activate(id).story==10)
 S.data=assert(jsonReadFile(path))
 assert(A.valid(S.data),name)
 local g=shadetree_story800.guide(S.data)
 assert(g.title and g.objective)
 print(name,g.title,g.objective)
 assert((g.title=="Ready to run")== (name=="installed"),"bad guide "..name)
end
local r={}
"""+Path("tests/reach1100.inc").read_text().replace('local groups={shortblock=','local groups={maintenance="maintenanceTargets",shortblock=').replace('shadetree_shortblock,shadetree_maintenance','shadetree_shortblock,shadetree_maintenance,shadetree_battery130').replace('id:find("^front")','(id:find("^front") or id:find("^fixauxfan"))')+script+"""
report()
print("PASS 353 From Scratch",#stages,"JSON checkpoints",r.strokes,"strokes",r.hp,"projected hp")
""")
