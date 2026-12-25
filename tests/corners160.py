"""Verify corner service lockouts, partial hardware, shop fee, DIY and different tires."""
from pathlib import Path
src=Path("tests/running600.py").read_text()
exec(src.split('assert(M.buy(d,ids.F12,2));assert(r.stock.F12==2)')[0]+'''
assert(not S.inspect105)
assert(M.buy(d,ids.F12,2))
local wallet=d.business.cash
nuts(1);hit("wheel1")
nuts(2);hit("wheel2")
hit("rack_front")
hit("run_changer",1)
assert(S.under.tireSide==2)
d.business.cash=24
hit("run_counter",0,false)
assert(d.business.cash==24 and r.stock.F12==2)
d.business.cash=wallet
hit("run_counter")
assert(d.business.cash==wallet-25 and r.stock.F12==1)
assert(not r.fit.t11 and r.fit.t21==2)
hit("run_counter",0,false)
hit("wheel1",0,false)
hit("wheel2",-1,false)
assert(d.business.cash==wallet-25 and r.stock.F12==1)
hit("wheel2");nuts(2)
hit("rack_front");hit("run_changer");hit("run_changer");hit("run_changer")
hit("run_balance");hit("run_balance")
hit("wheel1");nuts(1)
assert(not M.fault(d) and r.stock.F12==0 and d.business.cash==wallet-25)
nuts(1);hit("wheel1")
hit("run_hose1");hit("run_pad1")
local tools=shadetree_tools1000
assert(tools.select(d,"combo","1/2"))
hit("run_caliper1_1",-1,false)
assert(tools.current(d).size=="1/2" and not r.loose.caliper1)
assert(tools.select(d,"combo","11/16"))
local old=S.underTargets.run_caliper1_1
hit("run_caliper1_1",-1)
assert(math.abs((old-S.underTargets.run_caliper1_1):length()-.016)<1e-8)
assert(M.fault(d) and r.fast160.caliper1==2 and M.valid(d))
r.fast160.caliper1=3;assert(not M.valid(d));r.fast160.caliper1=2
hit("run_caliper1",0,false);assert(S.under.message:find("1 still tight"))
hit("run_caliper1",-1,false)
S.inspect105=true
assert(M.label(S,"run_caliper1_2"):find("1 of 2"))
hit("run_caliper1",0,false)
S.inspect105=false
hit("run_caliper1_2",-1);hit("run_caliper1")
assert(not r.fast160)
hit("run_caliper1")
hit("run_caliper1_1",1);hit("run_caliper1_2",1)
hit("run_pad1");hit("run_hose1");hit("run_bleed1")
wheel(1)
assert(not M.fault(d))
hit("post")
print("PASS paid FR, DIY FL, no duplicate charges, caliper service and missing bolt, pressure restoration")
""")''')


