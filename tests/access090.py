"""Real loose inventory and mounting checks with the game action handlers."""
from pathlib import Path
s=Path("tests/drives240.py").read_text()
exec(s.split("vm.execute(\"\"\"")[0])
vm.execute(s.split('vm.execute("""')[1].split('local index,n')[0]+"""
local T=shadetree_tools1000
local function pick(sku)
 local id=sight(sku)
 act("pickup_"..id)
 assert(S.grip10==id and not S.under.hand)
end
local function set(x,y)
 look(vec3(x,y,0))
 local ok,msg=bay()
 assert(ok and not S.grip10,tostring(msg))
 reload()
end
local function fit(k)
 S.underTargets={[k]=vec3(-.3,0,.4)}
 look(S.underTargets[k])
 local ok,msg=bay()
 assert(ok and not S.grip10,tostring(msg))
 reload()
end
S.rear1000=true
S.under={stands=true,lift="jack"}
local index
for i,p in ipairs(U.items) do if p.sku=="pipes2" then index=i end end
assert(U.buy(d,index) and not find("pipes2"))
assert(#d.delivery170.orders==1)
wait()
assert(find("pipes2") and c.pipes==1)
assert(T.select(d,"combo","9/16"))
for j=1,6 do for tick=1,6 do act("pipeBolt"..j,-1) end end
act("pipeRight")
assert(S.grip10 and c.pipes==0)
set(-3,1)
assert(find("pipes1") and not U.use(S,"pipes",0))
pick("pipes2")
fit("pipeRight")
assert(c.pipes==2 and find("pipes1") and not find("pipes2") and c.pipe160==0)
assert(U.fault(d) and not U.fault(d,"ignition"))
for j=1,6 do for tick=1,6 do act("pipeBolt"..j,1) end end
assert(not U.fault(d))
-- No electronic ignition lockout on brake/suspension work.
c.lugs[1],c.mask[1],c.wheels[1]=0,0,0
assert(U.fault(d) and not U.fault(d,"ignition"))
c.lugs[1],c.mask[1],c.wheels[1]=5,31,1
local flywheel=c.flywheel;c.flywheel=0
assert(U.fault(d,"ignition"));c.flywheel=flywheel
assert(T.select(d,"combo","1/2"))
for j=1,4 do for tick=1,6 do act("strapBolt"..j,-1) end end
act("shaft")
set(-2.1,-3)
act("transJack")
assert(not U.use(S,"crossBolt1",-1))
local n160={cross={2,"5/8"},mount={2,"9/16"},case={4,"3/4"},shift={2,"9/16"},housing={6,"9/16"}}
local function undo(id,part)
 local n,size=n160[id][1],n160[id][2]
 for j=1,n do
  local k=id.."Bolt"..j
  assert(T.select(d,"combo",size))
  for tick=1,4 do act(k,-1) end
  reload()
  assert(U.level186(d,id,j)==1)
  if part then assert(not U.use(S,part)) end
  act(k,-1);act(k,-1)
 end
 if part then act(part) end
 reload()
end
undo("mount");undo("cross","cross")
assert(S.grip10==find("cross090"))
set(-2.1,-1.2)
assert(not U.use(S,"cross"))
act("speedo186");undo("shift");undo("case","gearbox")
assert(c.jack186 and not S.grip10)
act("transJack");act("load186")
set(3,-3)
undo("housing","bell")
set(3,-2)
local function bolt(id)
 for j=1,n160[id][1] do
  local k=id.."Bolt"..j
  assert(T.select(d,"combo",n160[id][2]))
  -- An ordinary spanner takes these all the way. No torque wrench.
  assert(not T.critical105("under",k))
  for tick=1,6 do act(k,1) end
  assert(not U.use(S,k,1),"already tight")
 end
 reload()
end
pick("bell1");fit("bell");bolt("housing")
pick("gearbox1");fit("transJack");act("transJack");act("gearbox");bolt("case");bolt("shift");act("speedo186")
pick("cross090");fit("cross");bolt("mount");bolt("cross")
assert(not find("cross090") and not c.crossLoose090 and not c.turn068)
print("PASS loose exhaust, transmission crossmember, flange, bellhousing, progressive turns, wrong wrench, torque, reload and independent starter")
""")
