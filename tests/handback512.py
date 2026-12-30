"""Customer engine handback through the laptop and actual Return to car command."""
from pathlib import Path

exec(Path("tests/checkout510.py").read_text().split('vm.execute("""\nshadetree_systems.sound')[0])
# Mock only simulator services and the scene teardown/load. Keep workshop.save,
# link1000, secondary1000, selected stand, work preview and order actions intact.
vm.globals().unchanged=lambda a,b: plain(a)==plain(b)
vm.globals().shadetree_workshop=vm.execute(workshop.rsplit("return M",1)[0]+"""
local saved
persist=function(d)
 assert(not shadetree_stand1000.isProjection(d) and shadetree_assembly.valid(d))
 if M.failReceipt and d.business.career500.done>0 then return false end
 saved=reload_save(d)
 return true
end
vehicle=function() return {getVelocity=function() return vec3(0,0,0) end} end
position=function() end
sync=function() end
note=function() end
finish=function() S=nil end
function M.fixture(d,onStand)
 local k=shadetree_stand1000
 local x=onStand and assert(k.project(d)) or d
 shadetree_bay1000.prepare(x)
 S={data=x,primary1000=onStand and d or nil,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
 record=d;auto800={};panel=nil
 return S
end
begin=function()
 local d=reload_save(assert(saved))
 local onStand=link1000.want and link1000.want==shadetree_stand1000.selected(d)
 M.fixture(d,onStand)
 return true
end
function M.scene() return S end
function M.reload(onStand) return M.fixture(reload_save(assert(saved)),onStand) end
function M.stash() return save() end
return M""",name="workshop")
vm.execute("""
shadetree_systems.sound=function()end
guihooks={trigger=function()end}
gameplay_walk={isWalking=function()return true end}
shadetree_stand={finish=function()end}
function getCurrentLevelIdentifier() return "west_coast_usa" end
local W,C,A,K=shadetree_workshop,shadetree_career500,shadetree_assembly,shadetree_stand1000

local function fixture(who)
 local d=A.new()
 local b=shadetree_business.ensure(d)
 b.economy,b.cash=true,500
 if who=="Rae" then
  b.careerSlot,d.meters806=10,100
  assert(C.visit290(d))
 else
  C.rows(d,4)
  b.career500.seed=1
  -- Restore one legacy open ticket. The old seed created three plug
  -- complaints, which today's board deliberately de-duplicates.
  b.career500.offers={{n=who=="Tommy" and 2 or 3,k=1,cap=0,t=os.time()}}
 end
 local selected
 for i,row in ipairs(C.rows(d,4)) do
  if row.name:find(who) and row.action=="Accept job" then selected=i;break end
 end
 assert(selected,who)
 assert(C.buy(d,selected,4))
 local s=W.fixture(d,true)
 local jr=b.career500.jobs[1]
 assert(jr and jr.serial~=d.serial and #d.rack==1)
 return s,jr
end
local function tab()
 if W.scene().computer then W.computer("close") end
 W.scene().tools={rows={{id=1003,name="Return to car"}}}
 assert(W.choose(1003))
 local s=W.scene()
 assert(not s.primary1000)
 return s
end
local function open()
 assert(W.computer("open") and W.computer("page184","work"))
 return W.scene().computer.work511.engine
end
local original
local function owner(d)
 assert(A.valid(d) and C.valid(d) and d.serial==1)
 local check=reload_save(d)
 for _,field in ipairs({"spark","bottom","top","service","health"}) do
  assert(unchanged(check[field],original[field]),"Changed owner's "..field)
 end
end
local function sameJob(d,serial)
 local b=d.business
 local c=b.career500
 assert(#c.jobs==1 and c.jobs[1].serial==serial and b.cash==500 and c.done==0 and c.earned==0)
 owner(d)
end
local function paid(d,amount)
 local c=d.business.career500
 assert(#c.jobs==0 and #d.rack==0 and not K.selected(d))
 assert(c.done==1 and c.earned==amount and d.business.cash==500+amount)
 owner(d)
end
local function settle(who,route,includeExtra)
 local s,jr=fixture(who)
 original=reload_save(s.primary1000)
 local serial=jr.serial
 local due=jr.quote+(includeExtra and jr.bonus or 0)
 local p=open()
 assert(not p.ready and p.serial==serial)
 W.computer("deliver512",serial)
 assert(W.scene()==s and s.primary1000)
 sameJob(s.primary1000,serial)

 -- Reproduce the last step after the plug replacement. Physical removal,
 -- checkout, refit and tightening are separately covered by plug512.lua.
 for _,slot in ipairs(jr.fix) do s.data.health.damage[slot]=0 end
 if includeExtra then s.data.health.damage[jr.extra]=0 end
 -- A formerly wet customer engine loses coolant during manifold removal.
 -- The stand has no radiator. Oil level, spark and assembly are independent.
 jr.cfg.wet=true
 s.data.bottom.coolant=0
 s.data.bottom.oil=4
 assert(not open().ready,"An oil shortage must still block pickup")
 s.data.bottom.oil=4.5
 assert(open().ready and s.data.bottom.coolant==0,"Dry jacket must not block pickup")
 local cylinder=jr.fix[1]-56
 local wires=s.data.spark.wires
 local before=wires[cylinder]
 wires[cylinder]=0
 assert(not open().ready,"A missing lead must block delivery")
 wires[cylinder]=before
 p=open()
 assert(p.ready and p.serial==serial and p.due==due)
 if jr.extra>0 and not includeExtra then assert(p.optional) end
 if route=="stand" then
  -- Reject a previously valid but now stale offer, even if the UI
  -- thinks it was ready at the time the laptop opened.
  wires[cylinder]=0
  W.computer("deliver512",serial)
  assert(W.scene()==s and s.primary1000)
  sameJob(s.primary1000,serial)
  wires[cylinder]=before
  assert(open().ready)
 elseif route=="reload" then
  assert(W.stash())
  s=W.reload(true)
  assert(open().ready)
 else
  s=tab()
  assert(open().ready)
  assert(W.computer("app",4))
  local a=s.computer
  local found
  for _,r in ipairs(a.rows) do
   found=found or r.action=="Deliver"
   assert(r.action~="Return unrepaired" and r.action~="Bays full",r.action)
  end
  assert(found)
 end
 W.computer("deliver512",serial+1)
 assert(W.scene()==s)
 sameJob(s.primary1000 or s.data,serial)
 assert(open().ready)
 assert(W.computer("deliver512",serial))
 s=W.scene()
 assert(not s.primary1000 and s.computer.page184=="work" and s.computer.message and s.computer.message:find("Delivered"))
 assert(not s.computer.work511.engine)
 paid(s.data,due)
 W.computer("deliver512",serial)
 paid(s.data,due)
 s=W.reload(false)
 paid(s.data,due)
 assert(not open())
 W.computer("deliver512",serial)
 paid(s.data,due)
 -- Confirm a fresh acceptance can occupy the freed bay, and a duplicate
 -- action from the last order cannot deliver the next customer's motor.
 local slot
 for i,o in ipairs(s.computer.work511.offers) do
  if o.app==4 then slot=i; break end
 end
 local o=s.computer.work511.offers[slot]
 assert(o and s.computer.sections184[4][o.row].action=="Accept job")
 assert(W.computer("row184",{s.computer.version184,4,o.row}))
 s=W.scene()
 assert(s.primary1000 and s.data.serial~=serial)
 local current=s.data.serial
 assert(open().serial==current)
 W.computer("deliver512",serial)
 assert(s.primary1000 and #s.primary1000.business.career500.jobs==1)
 assert(s.data.serial==current and s.data.business.cash==500+due)
 owner(s.primary1000)
 print("PASS",who,route,due,"paid once, reloaded and next order accepted")
end
settle("Ana","stand")
settle("Rae","tab")
settle("Ana","tab")
settle("Tommy","reload")
settle("Tommy","stand",true)
local s,jr=fixture("Ana")
original=reload_save(s.primary1000)
assert(not open().ready)
local serial=s.computer.work511.standSerial
assert(serial==jr.serial)
W.computer("return512",serial+1)
assert(W.scene()==s and s.primary1000)
assert(W.computer("return512",serial))
s=W.scene()
assert(not s.primary1000 and s.computer.page184=="work")
assert(s.computer.work511.engine.serial==serial and not s.computer.work511.engine.ready)
sameJob(s.data,serial)
assert(W.computer("app",4))
local rows=s.computer.rows
local at;for i,r in ipairs(rows) do if r.action=="Work on engine" then at=i end end
assert(at and W.computer("row184",{s.computer.version184,4,at}))
s=W.scene()
assert(s.primary1000 and s.data.serial==serial)
sameJob(s.primary1000,serial)
print("PASS incomplete return, resume, no payment or owner changes")

-- A failed receipt write must leave the rack, money and rating intact.
-- Check the direct Work route and the old Engine jobs detail button.
for _,legacy in ipairs({false,true}) do
 local s,jr=fixture("Ana")
 original=reload_save(s.primary1000)
 s.data.health.damage[jr.fix[1]]=0
 s=tab()
 local serial=jr.serial
 assert(open().ready)
 if legacy then assert(W.computer("app",4)) end
 local function deliver()
  if legacy then
   local at;for i,r in ipairs(s.computer.sections184[4]) do if r.action=="Deliver" then at=i end end
   assert(at);W.computer("row184",{s.computer.version184,4,at})
  else
   W.computer("deliver512",serial)
  end
 end
 W.failReceipt=true
 local rating=s.data.business.rep500
 deliver()
 sameJob(s.data,serial)
 assert(s.data.business.rep500==rating)
 s=W.reload(false)
 sameJob(s.data,serial)
 W.failReceipt=nil
 assert(open().ready)
 if legacy then assert(W.computer("app",4)) end
 deliver()
 paid(s.data,jr.quote)
 if legacy then
  for _,r in ipairs(s.computer.sections184[4]) do assert(r.action~="Deliver") end
  assert(W.scene()==s)
  paid(s.data,jr.quote)
 end
 print("PASS save veto and retry",legacy and "engine job detail" or "Work")
end

-- A different buyer may have a ready engine on the rack. It should neither
-- hijack the current stand nor be removed when returning an unfinished job.
s,jr=fixture("Ana")
original=reload_save(s.primary1000)
s.primary1000.business.rep500=80
s.data.health.damage[jr.fix[1]]=0
s=tab()
local d=s.data
for i,row in ipairs(C.rows(d,4)) do
 if row.action=="Accept job" then assert(C.buy(d,i,4));break end
end
s=W.fixture(d,true)
local other=s.data.serial
local v=open()
assert(v.count==2 and v.serial==other and not v.ready and other~=jr.serial)
assert(not W.computer("deliver512",jr.serial))
assert(W.scene()==s and #d.business.career500.jobs==2)
assert(W.computer("return512",other))
s=W.scene()
v=s.computer.work511.engine
assert(v.ready and v.serial==jr.serial)
assert(W.computer("deliver512",v.serial))
d=W.scene().data
assert(d.business.cash==500+jr.quote and #d.rack==1 and d.rack[1].serial==other)
assert(#d.business.career500.jobs==1 and d.business.career500.jobs[1].serial==other)
assert(W.scene().computer.work511.engine.serial==other)
owner(d)
print("PASS multiple customers, selected stand precedence, correct engine released")
""",name="handback512")

