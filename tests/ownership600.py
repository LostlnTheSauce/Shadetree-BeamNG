"""0.6.0 car ownership: serials, per-car isolation, legacy saves and rollback."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
vm=LuaRuntime()
src=Path('mod/lua/ge/extensions/shadetree')
vm.execute("function vec3(...) return {} end")
for k in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','undercar','running600','coach600','ownership600'):
 vm.globals()['shadetree_'+k]=vm.execute((src/(k+'.lua')).read_text(encoding='utf8'))
vm.execute("""
local A,F,O,B,U=shadetree_assembly,shadetree_fleet,shadetree_ownership600,shadetree_business,shadetree_undercar
local function deep(t,key)
 if type(t)~="table" then return false end
 for k,v in pairs(t) do if k==key or deep(v,key) then return true end end
 return false
end
local function sound(d) return O.valid(d) and A.valid(d) end

-- Legacy save: no business, no motor600, no vehicle600. Reading never writes.
local d=A.new()
assert(O.valid(d) and #O.list(d)==0)
local rows=O.rows(d,1)
assert(#rows==11 and rows[1].action=="Next page" and d.business==nil)
for _,r in ipairs(rows) do for _,k in ipairs({"name","spec","tip","action"}) do assert(type(r[k])=="string",k) end end
assert(rows[2].lines and rows[2].price and rows[3].price==45)
assert(#O.rows(d,2)==1 and O.rows(d,2)[1].action=="Active")
assert(#O.rows(d,3)==0 and not O.buy(d,1,3) and not O.buy(d,99,1))

-- Shop-wide state that must survive every swap.
B.ensure(d).economy=true
d.business.cash,d.business.rep500=60000,42
d.garage={level=2,light=2,tripod=1}
d.scrap=7
assert(F.buy(d,4))
local rackSerial=d.rack[1].serial
d.projectName="Original 353"
U.ensure(d).clutchWear=12
assert(sound(d))

-- Inspect, negotiate, then buy listing 1 with transport included.
local cash=d.business.cash
assert(O.buy(d,3,1) and d.business.cash==cash-45)
assert(O.rows(d,1)[2].lines[3]~="Not inspected")
local before=O.rows(d,1)[2].price
assert(O.buy(d,3,1) and O.rows(d,1)[2].price<=before)
assert(not O.buy(d,3,1))
local total=O.rows(d,1)[2].price
local ok,msg,sw=O.buy(d,2,1)
assert(ok and sw==false,msg)
assert(d.business.cash==cash-45-total and not O.buy(d,2,1))
-- The bare shell: loose bare 353 on the stand.
assert(O.buy(d,10,1))
local list=O.list(d)
assert(#list==2 and not list[1].bare and list[2].bare)
local m=d.business.motor600
local shell=m.cars[2]
assert(shell.vehicle600.bare==true and shell.engine.service.stage=="stand" and shell.engine.top.stock[9]==2)
assert(shell.vehicle600.panels.hood==0 and shell.vehicle600.running.parts.upper1==0 and shell.car500.wheels[1]==0)
assert(shell.engine.systems.fitted.battery==0 and not shell.engine.links.pump and shell.engine.bottom.stock[3]==1 and not shell.engine.bottom.crank)
assert(shadetree_coach600.valid(shell) and shadetree_running600.valid(shell))
assert(next(m.cars[1].vehicle600)==nil and m.cars[1].engine.service.stage=="vehicle")
assert(m.cars[1].car500.clutchWear~=nil and m.cars[1].engine.health)

-- Serials: unique across active, rack and parked cars, allocated from nextSerial.
assert(d.serial==1 and rackSerial==2 and list[1].serial==3 and list[2].serial==4 and d.nextSerial==5)
assert(sound(d) and #d.business.journal>=3)

-- A failed change restores the save from a copy, so always re-read tables.
local function mm() return d.business.motor600 end
local function globals()
 assert(d.business.rep500==42 and d.garage.level==2 and d.scrap==7 and #d.rack==1 and d.rack[1].serial==rackSerial and d.nextSerial==5)
end
-- Hands full: refused, nothing moves.
d.loc.nut,d.wing=-1,0
assert(A.valid(d))
ok,msg,sw=O.buy(d,2,2)
assert(not ok and not sw and d.serial==1 and d.loc.nut==-1,msg)
d.loc.nut,d.wing=0,3
assert(sound(d))

-- Switch keeps each car's engine, chassis and body, and every global.
local carCash,parkedChassis=d.business.cash,mm().cars[1].car500
ok,msg,sw=O.buy(d,2,2)
assert(ok and sw==true,msg)
assert(d.serial==3 and d.vehicle600 and not d.vehicle600.bare and d.business.cash==carCash and d.business.car500==parkedChassis)
globals()
local parked=mm().cars[1]
assert(parked.id==1 and parked.engine.serial==1 and parked.engine.projectName=="Original 353" and parked.car500.clutchWear==12 and parked.vehicle600==nil)
assert(not deep(mm().cars,"motor600") and not deep(mm().cars,"rack") and not deep(mm().cars,"business"))
assert(sound(d))
ok,msg,sw=O.buy(d,5,2)
assert(ok and sw,msg)
assert(d.serial==4 and d.vehicle600.bare and d.service.stage=="stand" and sound(d))
globals()
ok,msg,sw=O.buy(d,2,2)
assert(ok and sw and d.serial==1 and d.projectName=="Original 353" and d.business.car500.clutchWear==12 and d.vehicle600==nil,msg)
globals()
assert(#O.list(d)==2 and O.list(d)[1].serial==4 and O.list(d)[2].serial==3)

-- Rollback: a failure mid-purchase leaves the save untouched.
local saved,snap=U.new,d.business.cash
U.new=function() error("boom") end
ok,msg=O.buy(d,4,1)
U.new=saved
assert(not ok and d.business.cash==snap and d.nextSerial==5 and #mm().cars==2 and not mm().deals[2].sold)
-- Insufficient cash refuses cleanly.
d.business.cash=10
assert(not O.buy(d,4,1) and d.business.cash==10 and d.nextSerial==5)
d.business.cash=snap

-- Sell needs a second press. Any other press disarms it.
m=d.business.motor600
local cId=m.cars[2].id
assert(O.buy(d,6,2) and #m.cars==2)
assert(O.buy(d,1,2))
assert(O.buy(d,6,2) and #m.cars==2)
local offer=tonumber(O.rows(d,2)[6].spec:match("%$(%d+)"))
assert(O.buy(d,6,2) and #m.cars==1 and d.business.cash==snap+offer and m.cars[1].id~=cId)
-- Donor salvage: engine to the rack with its serial, shell to scrap.
local shellSerial=m.cars[1].engine.serial
assert(O.buy(d,4,2) and #m.cars==1)
assert(O.buy(d,4,2) and #m.cars==0)
assert(#d.rack==2 and d.rack[2].serial==shellSerial and d.rack[2].service.stage=="stand" and d.scrap==157 and sound(d))
assert(F.valid(d) and #O.list(d)==0)

-- Sandbox cars cannot be sold for cash.
d.business.economy=false
assert(O.buy(d,4,1) and d.business.cash==snap+offer and d.nextSerial==6)
assert(O.rows(d,2)[3].action=="Unavailable" and not O.buy(d,3,2))
d.business.economy=true

-- Corruption is caught and blocks every change.
m=d.business.motor600
local car=m.cars[1]
local function bad(f,undo) f();assert(not O.valid(d));assert(not O.buy(d,1,1));undo();assert(O.valid(d)) end
local s=car.engine.serial
bad(function() car.engine.serial=d.serial end,function() car.engine.serial=s end)
bad(function() car.engine.serial=d.rack[1].serial end,function() car.engine.serial=s end)
bad(function() car.engine.serial=d.nextSerial end,function() car.engine.serial=s end)
bad(function() car.engine.rack={} end,function() car.engine.rack=nil end)
bad(function() car.engine.business={} end,function() car.engine.business=nil end)
bad(function() car.vehicle600={motor600={}} end,function() car.vehicle600={} end)
bad(function() car.vehicle600={bare=1} end,function() car.vehicle600={} end)
bad(function() car.id=m.active.id end,function() car.id=m.next-1 end)
bad(function() car.extra=true end,function() car.extra=nil end)
bad(function() d.vehicle600="shell" end,function() d.vehicle600=nil end)
bad(function() m.deals[6]={step=0,sold=false} end,function() m.deals[6]=nil end)
bad(function() car.engine.service.stage="hoist" end,function() car.engine.service.stage="vehicle" end)
print('PASS legacy reads, MotorMart inspect/negotiate/transport, bare shell, unique serials, isolated swaps, confirmed sale, donor salvage, rollback and corrupt-save rejection')
""")
