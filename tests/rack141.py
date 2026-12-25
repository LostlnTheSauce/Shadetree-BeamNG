"""Pass an optional copy of an old From Scratch save. Never write the input."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
src=Path("mod/lua/ge/extensions/shadetree")
for name in 'parts120 handling stand battery130 dipstick130 story800 finder130 loft130'.split():
    vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text())
if len(sys.argv)>1:
    vm.globals().copied=vm.table_from(json.loads(Path(sys.argv[1]).read_text(encoding='utf-8-sig')),recursive=True)
vm.execute("""
shadetree_spark.sound=function()end
local A,B,F=shadetree_assembly,shadetree_bay1000,shadetree_fixtures1000
local d=copied or assert(shadetree_scenarios.build(10))
local b=d.bottom
if not copied then
 b.pistons1000={kit=false,cyl={}}
 for i=1,8 do b.pistons1000.cyl[i]={rod=i==2 and b.wantRod or 0,bearing=i==2,piston=0} end
end
local rods,pistons=b.stock[b.wantRod],b.stock[b.wantPiston]
local S={centre=vec3(-209.85,-28.45,120.9),rot=quatFromEuler(0,0,.7),data=d,rear1000=true,loft130=true,objects={},pos={},bench=vec3(0,0,.9)}
B.prepare(d)
assert(shadetree_stand.resume(S,nil))
S.mount=S.transfer.mount
gameplay_walk={isWalking=function()return true end}
scenetree={findObjectById=function() return {setScale=function()end} end}
local function at(x,y,z)return S.centre+S.rot*vec3(x,y,z)end
local function look(p,t)
 core_camera.getPosition=function()return p end
 core_camera.getForward=function()return (t-p):normalized() end
end
local function use()return B.act(S,"use",0,function()end)end
local function spawn(k) S.objects[k]=k end
local function move()end
local function update()
 F.position(S,spawn,move)
 assert(not S.objects.fx_vise1 and not S.fixtures1000Targets.tagPistons)
end
local function targets(i)
 local eye=at(1.535,5.78,1.56)
 for _,key in ipairs({"piston","rod","bearing"}) do
  local p=assert(S.fixtures1000Targets[key..i]).pos
  local hit=F.target(S,eye,(p-eye):normalized())
  assert(hit and hit.id=="unit"..i,key..i)
 end
end
update()
assert(b.pistons1000.kit and not b.pistons1000.cyl)
assert(b.stock[b.wantRod]==rods and b.stock[b.wantPiston]==pistons)
for i=1,8 do targets(i) end
assert(not shadetree_pistons1000.buy(d,2))
assert(not shadetree_pistons1000.turn(d,2,"piston"))
local L=shadetree_loft130
for _,x in ipairs({-1.85,3.73}) do
 assert(L.blocked(x,6.97) and L.blocked(x+1.245,6.6) and not L.blocked(x,5.91))
end
assert(not L.blocked(.89,5.91))
print("24 rack hits, inventory, migration and spawn guards passed")
if not copied then
 local function fit(id,delta)assert(shadetree_bottom.act(d,id,delta or 0))end
 d.service.index=4
 fit("crank")
 for i=1,5 do fit("main"..i);d.bay1000.items["crate_shortblock_main"..i]=nil end
 for i=1,10 do for j=1,3 do fit("mainBolt"..i,1) end end
 d.service.index=0
end
assert(d.service.index==0)
for i=1,10 do assert(b.mainBolt[i]==3) end
debugDrawer={drawSphere=function()end}
ColorF=function()end
local function seat(i,reason)
 shadetree_surgery.position(S,spawn,move,S.rot)
 shadetree_shortblock.position(S,spawn,move,S.rot)
 local p=S.bottomTargets["piston"..i]
 look(p+S.rot*vec3(.49,.15,.48),p)
 local n=S.carry.bench130
 local title,msg=B.hint(S,function()end)
 assert(title=="Piston and rod "..n,tostring(title))
 assert(msg:find(reason or ("Fit in bore "..i),1,true),msg)
 return use()
end
local function take(i)
 local p=assert(S.fixtures1000Targets["piston"..i]).pos
 look(at(1.53,5.83,1.55),p)
 assert(use())
 update()
 assert(S.carry.bench130==i and not S.fixtures1000Targets["piston"..i])
end
local P=shadetree_pistons1000
local function reload()
 d=reload_save(d);S.data=d;b=d.bottom
 assert(A.valid(d),"assembly");assert(B.valid(d),"bay");assert(P.valid(d),"pistons")
 update()
end
local baseline=reload_save(d)
for slot=1,8 do
 for bore=1,8 do
  d=baseline;reload()
  take(slot)
  assert(seat(bore))
  reload()
  assert(P.slotFor(d,bore)==slot and b.piston[bore])
  assert(b.stock[b.wantPiston]==pistons-1 and b.stock[b.wantRod]==rods-1)
  for j=1,8 do
   assert(b.piston[j]==(j==bore))
   assert((S.fixtures1000Targets["piston"..j]==nil)==(j==slot))
  end
 end
end
print("64 rack and bore pairings passed after JSON reload")
d=baseline;reload()
take(8)
local g=shadetree_story800.guide(d)
shadetree_finder130.point(S,g)
assert(g.objective:find("any empty bore"),g.objective)
local orig=S.carry.id
local function reject(id,msg)
 S.carry.id=id
 local n=b.stock[id]
 b.stock[id]=8
 assert(not seat(1,msg))
 assert(S.carry and not b.piston[1] and b.stock[id]==8 and not b.pistons1000.slots)
 b.stock[id]=n
 S.carry.id=orig
end
reject(8,"Bore does not match piston")
reject(14,"Piston too low")
b.mainBolt[10]=2
assert(not seat(6,"Torque all main caps first") and S.carry)
b.mainBolt[10]=3
assert(seat(1))
reload()
assert(P.slotFor(d,1)==8 and not S.fixtures1000Targets.piston8 and S.fixtures1000Targets.piston1)
assert(b.piston[1] and not b.piston[8])
take(1)
look(at(1.5,5.77,1.48),at(1.55,6.42,.934))
assert(use())
assert(not S.carry)
d=reload_save(d); S.data=d; b=d.bottom
assert(A.valid(d) and B.valid(d))
update()
assert(not S.fixtures1000Targets.piston1 and not S.fixtures1000Targets.piston8)
local g=shadetree_story800.guide(d)
shadetree_finder130.point(S,g)
assert(g.objective:find("any assembly"),g.objective)
for k,o in pairs(d.bay1000.items) do
 if o.cargo and o.cargo.k=="piston" then
  assert(o.h>.20)
  local p=at(o.x,o.y,o.z+o.h*.5)
  look(p+S.rot*vec3(0,-.87,.48),p)
  assert(use())
  break
 end
end
assert(S.carry and S.carry.bench130==1)
assert(not seat(1,"Bore occupied") and S.carry and b.piston[1])
assert(b.stock[orig]==pistons-1)
S.carry.id=17;b.stock[17]=8
assert(not seat(7,"Match the other rods") and S.carry and not b.piston[7])
S.carry.id=orig;b.stock[17]=0
assert(seat(6))
local order={8,6,5,7,2,1,3,4}
for slot=2,7 do
 reload();take(slot)
 local bore=assert(P.boreFor(d,slot))
 for i,n in ipairs(order) do if n==slot then assert(seat(i)) end end
end
reload()
for i,n in ipairs(order) do assert(P.slotFor(d,i)==n) end
-- Pull one nonmatching unit and move it to a different bore after a second removal.
local function remove(i)
 S.shortblock=true
 shadetree_surgery.position(S,spawn,move,S.rot)
 shadetree_shortblock.position(S,spawn,move,S.rot)
 local p=assert(S.bottomTargets["piston"..i])
 S.shortblock=false;S.ready1000=true
 look(p+S.rot*vec3(.49,.15,.48),p)
 assert(use())
 assert(S.carry and S.carry.bench130==order[i] and not b.piston[i])
 update()
 for j=1,8 do assert(not S.fixtures1000Targets["rod"..j]) end
end
remove(1)
look(at(1.5,5.77,1.48),at(1.55,6.42,.934))
assert(use() and not S.carry)
reload()
local g=shadetree_story800.guide(d)
shadetree_finder130.point(S,g)
assert(g.objective:find("where you left"),g.objective)
remove(6)
assert(seat(1))
for k,o in pairs(d.bay1000.items) do
 if o.cargo and o.cargo.k=="piston" then
  local p=at(o.x,o.y,o.z+o.h*.5)
  look(p+S.rot*vec3(0,-.87,.48),p)
  assert(use())
  break
 end
end
assert(S.carry.bench130==8 and seat(6))
reload()
assert(P.slotFor(d,1)==1 and P.slotFor(d,6)==8)
assert(b.stock[b.wantRod]==rods-8 and b.stock[b.wantPiston]==pistons-8)
for i=1,8 do assert(b.piston[i] and not S.fixtures1000Targets["rod"..i]) end
print("Cross-bore test passed: 8 to 1, incompatible and occupied rejected, pull and swap, set down, JSON reload, pick back up, all 8 seated")
""")
