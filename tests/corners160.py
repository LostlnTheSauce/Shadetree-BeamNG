"""Verify corner service lockouts, partial hardware and different tires."""
from pathlib import Path
src=Path("tests/running600.py").read_text()
exec(src.split('refresh();for _,k in ipairs')[0]+'''
assert(not S.inspect105)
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


