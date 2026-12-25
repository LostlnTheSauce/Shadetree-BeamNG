"""Engine build records: identity through the rack, swaps, bounded logs and legacy saves."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','history806'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,F,H,R=shadetree_assembly,shadetree_fleet,shadetree_health,shadetree_history806
local d=A.new()
local b=shadetree_business.ensure(d)
b.economy,b.cash=true,99999
local function plain(t,depth)
 assert(depth<6,"record too deep")
 for k,v in pairs(t) do
  assert(type(k)=="string" or type(k)=="number")
  if type(v)=="table" then plain(v,depth+1) else assert(type(v)=="string" or type(v)=="number" or type(v)=="boolean") end
 end
end
local function has(list,pattern)
 for _,s in ipairs(list) do if s:find(pattern) then return true end end
 return false
end
local function capture()
 assert(R.capture(d)==nil)
 assert(R.valid(d),"history invalid")
 assert(A.valid(d),"save invalid")
end
-- Legacy save without records stays valid and opens a record on first save.
assert(R.valid(d) and d.history806==nil)
assert(#R.rows(d)==1 and R.rows(d)[1].tip:find("next save"))
capture()
local r=d.history806
assert(r.serial==d.serial and r.buy==0 and #r.log==1 and r.cond==100)
-- Paid crate on the rack records its purchase price and travels unchanged.
assert(F.buy(d,5))
local crate=d.rack[1];crate.paid=true
capture()
assert(crate.history806.serial==crate.serial and crate.history806.buy==5495)
-- Part changes are logged against the engine that changed.
local cam=d.top.cam
d.top.cam=cam%5+1;R.capture(d);d.top.cam=cam;capture()
assert(has(r.log,"Cam: ") and #crate.history806.log==1)
-- Failures from health damage, once, then repaired.
assert(H.seedFault(d,"bearing",3,100))
capture();capture()
assert(r.down.f4 and not has(r.log,"Failed") and not has(R.rows(d)[1].lines,"Failed"))
local count=#r.log
d.health.damage[27]=10;capture()
assert(not r.down.f4 and #r.log==count+1 and has(r.log,"Renewed"))
-- Dyno pulls only for this serial, never counted twice.
b.runs[1]={name="#"..d.serial.."   /   test",spec="301 hp   /   stock   /   12:01",tip="",serial=d.serial,
 plot={peakHP=300.6,peakNm=480.2,points={{rpm=4500,hp=300.6,nm=470}}}}
b.runs[2]={name="#"..crate.serial.."   /   other",spec="380 hp   /   quad   /   11:00",tip="",serial=crate.serial,
 plot={peakHP=380,peakNm=520,points={{rpm=5000,hp=380,nm=500}}}}
capture();capture()
assert(#r.dyno==1 and r.bestHP==301 and r.rpm==4500 and r.bestNm==480)
assert(#crate.history806.dyno==1 and crate.history806.bestHP==380)
-- Machine and parcel charges come from journal lines tagged with this serial.
table.insert(b.journal,1,{name="Machine shop   /   Hone",spec="Mon 08:00    /    -120 USD",tip="Project #"..d.serial.."   /   $1 on account"})
table.insert(b.journal,1,{name="3 part order",spec="Jan 01 08:00    /    -75 USD",tip="Project #"..d.serial.."   /   $1 on account"})
table.insert(b.journal,1,{name="Machine shop   /   Deck",spec="Mon 09:00    /    -90 USD",tip="Project #"..crate.serial.."   /   $1 on account"})
table.insert(b.journal,1,{name="Yard 353 / 50000 mi",spec="Jan 01 08:00    /    -900 USD",tip="Project #"..d.serial.."   /   $1 on account"})
capture();capture()
assert(r.mach==120 and r.orders==75 and crate.history806.mach==90)
-- Slips belong to the engine on the stand when they were run.
b.racing500={mode=1,dial=16.8,runs={},best={},entries=0}
capture()
table.insert(b.racing500.runs,1,{kind="drag",elapsed=14.2,quarter=14.21,mph=97.3,result="Time trial",date="2026-12-19 10:00:00",course="Alder",samples={},build="x"})
capture();capture()
assert(#r.slips==1 and r.slips[1]:find("Drag 14.210 s @ 97.3 mph") and #crate.history806.slips==0)
-- Swap: records follow engines, nothing is attributed retroactively.
local first=d.serial
-- Lift the engine onto the upright stand the same way fleet.buy stores projects.
d.links.fuel=false;d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
local ok,msg=F.swap(d,1)
assert(ok,msg)
assert(d.serial==crate.serial and d.history806.serial==d.serial and d.rack[1].history806.serial==first)
capture()
assert(#d.history806.slips==0)
table.insert(b.racing500.runs,1,{kind="lap",elapsed=95.5,mph=88,result="Clean lap",date="2026-12-19 11:00:00",course="016-Short",samples={},build="y"})
capture()
assert(#d.history806.slips==1 and #d.rack[1].history806.slips==1)
-- Bounded histories.
for i=1,30 do
 table.insert(b.racing500.runs,1,{kind="drag",elapsed=13+i/100,mph=100,result="Win",date="2026-12-19 12:"..i,course="Alder",samples={},build="z"})
 d.top.cam=(d.top.cam%5)+1
 R.capture(d)
 while #b.racing500.runs>24 do table.remove(b.racing500.runs) end
end
d.top.cam=3;capture()
assert(#d.history806.slips==10 and #d.history806.log<=16)
-- Rows for the app.
local rows=R.rows(d)
assert(#rows==1+#d.rack)
for _,row in ipairs(rows) do
 assert(type(row.name)=="string" and type(row.spec)=="string" and type(row.tip)=="string" and #row.lines<=52)
 for _,s in ipairs(row.lines) do assert(type(s)=="string" and #s<=160) end
end
assert(rows[1].spec:find("Selected") and rows[2].spec:find("Rack"))
assert(has(rows[2].lines,"Invested   /   %$195") and has(rows[2].lines,"Dyno best   /   301 hp"))
plain(d.history806,0);plain(d.rack[1].history806,0)
-- Corrupt records fail validation; capture reopens them and recounts the
-- tagged charges still in the journal.
d.rack[1].history806.mach=-1
assert(not R.valid(d))
R.capture(d)
assert(R.valid(d) and d.rack[1].history806.mach==120 and d.rack[1].history806.orders==75)
d.history806.log[40]="x";assert(not R.valid(d))
d.history806.log[40]=nil;assert(R.valid(d))
-- Non-engine input never errors.
assert(R.capture(nil)==nil and #R.rows({})==0 and not R.valid(nil))
print("Passed engine history records for",#rows,"engines")
""")

