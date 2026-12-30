"""Install plate between the carb removal and the EFI swap. Exercise all three turbo installs."""
from pathlib import Path
import sweep121
source=Path("tests/sweep121.py").read_text()
scope=dict(vars(sweep121))
extra="""
local kit=shadetree_performance
assert(kit.buy(d,1))
for _,k in ipairs({"plate","red","blue","bottle","line","feedT","switch"}) do
 local ok,msg=kit.use(d,k,0)
 assert(ok,k.." "..tostring(msg))
end
assert(kit.valid(d))
"""
body=source[source.index('def fixture('):source.index('solver =')]
assert body.count('vm.execute(source[start:stop]')==1
exec(body.replace('vm.execute(source[start:stop]', 'vm.execute(source[start:stop].replace(\'lift("quad",6)\',\'lift("quad",6)\'+'+repr(extra)+')'),scope)
vm=scope['fixture'](None)
vm.globals().shadetree_turbo130=vm.execute(Path('mod/lua/ge/extensions/shadetree/turbo130.lua').read_text())
build=Path('tests/turbo130.py').read_text().split('vm.execute("""')[1].split('"""')[0]
before='local sweep=assert(D.pull(d)).sweep'
assert build.count(before)==1
vm.execute(build.replace(before,"""
 assert(d.performance.plate and d.performance.line and E.installed(d))
 assert(not shadetree_performance.use(d,"plate",0))
 assert(A.valid(d) and not Z.fault(d) and A.fault(d)==0)
 """+before))
print("PASS wet plate, solenoids, bottle, line, feed tee, switch, EFI, turbo fit, removal guard and reload")
