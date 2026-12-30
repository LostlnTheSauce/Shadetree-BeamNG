"""Replay Bay 2 engine actions via world-space targets and physical items."""
from pathlib import Path
src=Path('tests/engineBay090.py').read_text(encoding='utf8')
exec(src.split('\nvm.execute(fixture.split')[0])
for name in ('maintenance','dipstick130'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf8'))
fixture=fixture.replace('"sg4_carb",','"sg4_carb","sg4_filter","sg4_filterOpen","sg4_m4fuelFilter1","sg4_m4fuelFilter2",')
lua=src.split('\nvm.execute(fixture.split')[1].split('+"""')[1].split('"""')[0]
entry=' local ok,msg=B.touch30(d,k,dir or 0,T.current(d),S)'
assert entry in lua
lua=lua.replace(entry,"""
 tick()
 local p=assert(S.coachTargets[k],"missing "..k)
 local eye,f=look(p)
 if S.posture155 and S.posture155.roll then
  local offset=vec3(.38,.14,.04)
  eye,f=p+offset,(offset*(-1)):normalized()
  local route,part=shadetree_direct1000.focus240(S,eye,f)
  assert(route=="panel" and part==k,"creeper targeting "..k.." routed to "..tostring(route))
 end
 local v=S.grip10 and bag.items[S.grip10]
 local ok,msg
 if v then
  assert(C.engine090.bay(S,eye,f,v),k.." has no fitting prompt")
  ok,msg=shadetree_bay1000.act(S,"use",0)
 elseif k=="bayFill" and not dir then
  local m=S.fluids1000
  assert(C.engine090.fill(S,m,eye,f))
  ok,msg=C.engine090.fill(S,m,eye,f,"use")
 else
  local got=C.walkup240(S,eye,f)
  assert(got==k,"aimed at "..k..", found "..tostring(got))
  S.coach={physical=true}
  ok,msg=C.act(S,eye,f,dir or 0)
  S.coach=nil
 end
""")
lua=lua.replace("job(12)\nlocal a","""
job(12)
tick()
assert(S.bayMount090 and (S.bayMount090-S.bayEngineTargets090.bayCleanerNut):length()<.16,"lean must follow the live customer engine")
do
 local saved,run=S.targetsRunning090,shadetree_service600.running090
 local original=run.target
 S.targetsRunning090={}
 run.target=function()return "brakeFL" end
 local f=vec3(0,0,-1)
 local eye=S.bayEngineTargets090.bayCleanerNut-f*.55
 S.lean105=true
 assert(C.walkup240(S,eye,f)=="bayCleanerNut","distant hub won through the intake")
 S.lean105=nil
 assert(C.walkup240(S,eye,f)=="brakeFL","normal wheel priority changed")
 run.target=original
 S.targetsRunning090=saved
end
local masks=cars[S.bayCar].alpha
local cleaner=dofile("mod/lua/common/stgFreight090.lua").cleaner142(S.job)
assert(masks.sg4_filter==0 and masks.sg4_m4fuelFilter1==1 and S.bayEngineDraw090["bay090_cleaner_"..cleaner])
for _,key in ipairs({"sg4_filterOpen","sg4_m4fuelFilter2"}) do
 assert(masks[key]==0)
 masks[key]=.5
 shadetree_installed.onPreRender()
 assert(masks[key]==0 and masks.sg4_filter==0 and masks.sg4_m4fuelFilter1==1,"filter variant leaked: "..key)
end
local oldBelt=assert(S.bayEngineTargets090.belt)
assert(not C.engine090.target(S,oldBelt+vec3(0,0,4),vec3(0,0,-1)),"remote belt interaction")
assert(not C.engine090.target(S,oldBelt+vec3(0,0,1),vec3(0,0,1)),"backward hit")
for n=1,8 do
 local key="bayBoot"..n
 local socket="bayPlug"..n
 assert(not S.coachTargets[socket],"plug through insulated boot")
 local saved=S.coachTargets[key]
 assert(use(key))
 tick()
 assert((saved-S.coachTargets[key]):length()>.07,"cable stayed on the plug")
 assert(prompt(socket))
 assert(use(key))
 tick()
end
local a""")
lua=lua.replace('turn("bayDrain",-1)',"""
tick()
local oldOil,oldCoolant=d.bottom.oil,d.bottom.coolant
local outlet=S.coachTargets.bayDrain
-- On a creeper direct1000 deliberately withdraws the project controls.
-- That must not withdraw the catch pan, customer stream or shop floor.
S.rot.inversed=function(q) return q end  -- the fixture uses identity rotation
S.basinBase070=vec3(outlet.x+.31,outlet.y,.006)
S.under={}
S.posture155={kind="creeper",roll={}}
local function route(x,f)
 return shadetree_direct1000.focus240(S,outlet+vec3(x,0,0),f or vec3(-1,0,0))
end
local near,hit=shadetree_direct1000.focus240(S,outlet+vec3(.45,.042,0),vec3(-1,0,0))
assert(near=="panel" and hit=="bayDrain")
assert(shadetree_direct1000.focus240(S,outlet+vec3(.45,.11,0),vec3(-1,0,0))=="chassis")
assert(route(3)=="chassis" and route(.45,vec3(1,0,0))=="chassis")
S.under.hand="jack"
assert(route(.45)=="chassis")
S.under.hand=nil
assert(T.select(d,"combo","1/2"))
act("bayDrain",-1,true)
assert(S.job.engine090.coolant>0)

assert(not shadetree_direct1000.prepare(S));shadetree_direct1000.finish(S)
assert(not S.ready1000 and not S.maintenance)
local function rendered()
 local points={}
 local function place(k,p,r,mesh) points[k]={p=p,mesh=mesh} end
 local function at(x,y,z) return S.mount+vec3(x,y,z) end
 S.mount=S.mount or vec3(0,0,.75)
 shadetree_dipstick130.position(S,S.maintenance,{pan=S.basinBase070+vec3(0,.168,.054)},S.rot,at,place)
 local stream=points.fluid057DripCoolant
 if stream then assert(stream.mesh=="runoff080Coolant" and (stream.p-outlet):length()<.001) end
 return stream,points.spill0701fluid057Coolant
end
local original=S.job.engine090.coolant
turn("bayDrain",-1)
assert(S.posture155.roll and j.engine090.coolant==0)
local flow=assert(S.fluids1000.drip057)
assert(flow.miss and flow.stain and not d.fluid057.pool,"customer spill bypassed floor")
assert(flow.stain==b.basin070.spills[1] and flow.stain.q095==original/100)
local stream,wet=rendered()
assert(stream and wet and wet.mesh=="slick080Coolant","missing customer flow or stain")
assert((wet.p-vec3(outlet.x,outlet.y,.006)):length()<.001,"spill is not under the actual drain")
shadetree_dipstick130.update057(S,4.6)
assert(not rendered() and not S.fluids1000.drip057,"flow remained active")
-- Repeat with the pan directly below. Its contents change, the floor does not.
turn("bayDrain",1)
j.engine090.coolant=original
S.basinBase070=vec3(outlet.x,outlet.y,.006)
turn("bayDrain",-1)
assert(rendered() and not S.fluids1000.drip057.miss,"pan missed the customer drain")
assert(d.fluid057.pool.c==original and d.fluid057.pool.q==0)
assert(#b.basin070.spills==1 and flow.stain.q095==original/100 and not S.ready1000)
local _,hintDrain=B.prompt30(S.job,"bayDrain",S)
assert(hintDrain:find("Scroll up to close"))
do
 local name,text=B.panel119(S.job,"bayDrain",S)
 assert(name=="Radiator drain   0/3" and S.contact111 and #text>0,tostring(name).." / "..tostring(text));S.contact111=nil
end
assert(oldOil==d.bottom.oil and oldCoolant==d.bottom.coolant)
assert(S.fluids1000 and S.fluids1000.drip057 and S.fluids1000.drip057.customer)
""")
lua=lua.replace('turn("bayDrain",1)', '''turn("bayDrain",1)
assert(S.posture155.roll and j.engine090.turns.bayDrain==3)
local _,hintClosed=B.prompt30(S.job,"bayDrain",S)
assert(hintClosed:find("Scroll down to drain"))''')
lower='for _,id in ipairs({"bayLower","bayHose","bayRadL","bayRadR"}) do turn(id,-1) end'
assert lower in lua
lua=lua.replace(lower, '''turn("bayLower",-1)
assert(S.posture155.roll and j.engine090.turns.bayLower==0)
S.under,S.posture155=nil,nil
for _,id in ipairs({"bayHose","bayRadL","bayRadR"}) do turn(id,-1) end''')
lua=lua.replace('j.engine090.coolant=100\nact("bayFill")',"""
S.maintenance=S.fluids1000
assert(not shadetree_maintenance.advance(S,1.6))
assert(j.engine090.coolant==50)
S.maintenance=nil
act("bayFill")
assert(j.engine090.coolant==50)
-- Round-trip the sampled liquid and floor record too. reload() by itself
-- serializes only customer state and bag contents.
local caught=d.fluid057.pool.c
local missed=b.basin070.spills[1].q095
d.fluid057=reload_save(d.fluid057)
b.basin070=reload_save(b.basin070)
reload()
assert(caught>0 and d.fluid057.pool.c==caught and d.fluid057.pool.q==0)
assert(#b.basin070.spills==1 and b.basin070.spills[1].q095==missed)
act("bayFill")
S.maintenance=S.fluids1000
assert(shadetree_maintenance.advance(S,1.6))
S.maintenance=nil
assert(j.engine090.coolant==100 and not S.fluids1000.pouring)
assert(oldOil==d.bottom.oil and oldCoolant==d.bottom.coolant)
""")
assert "oldBelt=" in lua and "oldCoolant=" in lua and "maintenance.advance" in lua
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+lua.replace('Bay 2 actions','Bay 2 walk-ups'))

