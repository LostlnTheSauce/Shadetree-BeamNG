"""Check workshop actions and the actual render/target transforms, separately from strip snapshots."""
from pathlib import Path
def run(name,where,extra):
 code=Path('tests/'+name+'.py').read_text()
 assert code.count(where)==1
 exec(code.replace(where,extra+'\n'+where),{})
run('power120','assert(b.upper==3)',"""
assert(P.buy(d,1))
local function plate(ok)
 local pass,note=P.use(d,"plate",0)
 assert(pass==ok,note)
 assert(P.valid(d))
end
plate(true)
assert(not P.use(d,"r6adapter",0))
assert(P.use(d,"blue",0))
plate(false)
assert(P.use(d,"blue",0))
plate(true)
use("adapter")
plate(false)
use("adapter")
assert(P.valid(d))
print("PASS single 177 adapter dependency and captive solenoid")
""")
run('nitrous170','local c=X.cabin170',"""
local r=P.newRoots()
r.size=3;r.staged=3;r.owned.s3=true;r.base=true;r.adapter=true
d.performance.roots=r
assert(P.valid(d))
D.position(S,spawn,move,q)
for _,k in ipairs({"plate","blue","red","jet","fuel"}) do
 assert(math.abs(S.diagnosisTargets[k].z-t[k].z-.185)<1e-6)
end
assert(placed.p5line177 and placed.p5feedT177)
assert(math.abs(placed.p5blue.p.z-S.mount.z-.185)<1e-7)
assert(S.diagnosisTargets.line.z==t.line.z and S.diagnosisTargets.feedT.z==t.feedT.z)
r.owned.s1=true;r.size=1
assert(not P.valid(d))
d.performance.roots=nil
D.position(S,spawn,move,q)
assert(placed.p5line177.p.z<-10)
print("PASS blue/red, jet, wet plate, feed, hose, hidden states and dual-flange rejection")
""")
