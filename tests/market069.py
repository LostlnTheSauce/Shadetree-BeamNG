"""Compare real MotorMart offers and walkaround evidence. Exercise yard core pickup and storage."""
from pathlib import Path
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
for name in ("ownership600","coach600"):
 vm.globals()["shadetree_"+name]=vm.execute((src/(name+".lua")).read_text(encoding="utf8"))
vm.execute("""
local A,O,B,H,C=shadetree_assembly,shadetree_ownership600,shadetree_business,shadetree_health,shadetree_career500
local d=A.new()
local b=B.ensure(d)
b.cash,b.economy=50000,true
local fresh=O.listing069(d,1)
assert(b.motor600==nil and O.visit069(d,1,fresh.seed,"reserve",fresh.ask))
assert(b.motor600 and b.cash==50000 and #b.motor600.cars==0)
local seen={}
local path
for page=1,30 do
 local a=O.listing069(d,1)
 for k=1,4 do
  assert(O.visit069(d,1,a.seed,k))
  if O.listing069(d,1).step==1 then
   seen[k]=true
   break
  end
 end
 if a.cond<=55 and a.fault~="healthy" and seen[1] and seen[2] and seen[3] and seen[4] then path=a;break end
 assert(O.buy(d,1,1))
end
assert(path and b.cash==50000)
assert(O.visit069(d,1,path.seed,"bid"))
local a=O.listing069(d,1)
local paid=a.ask+a.transport
assert(O.visit069(d,1,path.seed,"buy",paid))
assert(b.cash==50000-paid and not O.listing069(d,1))
local function quote()return tonumber(O.rows(d,2)[3].spec:match("%$(%d+)")) end
local car=b.motor600.cars[1]
local e=car.engine
local base=quote()
assert(base<paid)
shadetree_coach600.ensure({vehicle600=car.vehicle600,business={car500=car.car500}})
shadetree_running600.ensure({vehicle600=car.vehicle600,business={car500=car.car500}})
for i=57,64 do e.health.damage[i]=0 end
local plugs=quote()
assert(plugs<paid)
H.new(e,353,86)
local full=quote()
print("purchase, resale, plug change, rebuild",paid,base,plugs,full,O.issue340(car))
assert(full>paid,O.issue340(car))
H.seedFault(e,"bearing",2,68)
assert(quote()<paid)
assert(O.valid(reload_save(d)))
print("PASS all four walkaround checks mattered, no instant resale exploit")
d=A.new()
C.rows(d,4)
b=d.business
b.cash,b.economy=5000,true
for i=1,6 do assert(C.counter064(d,i,"pass")) end
a=C.core064(d)
assert(a.id==7 and a.seized and a.price==195)
assert(C.counter064(d,7,2))
assert(not C.counter064(d,7,1))
assert(C.counter064(d,7,"buy"))
assert(b.cash==4805 and not C.counter064(d,7,"buy"))
local e=d.rack[#d.rack]
assert(e.bottom.wear==100 and e.health.damage[75]==100)
assert(A.valid(reload_save(d)))
print("PASS seized pallet, inspection limit, receipt and save")
""")
