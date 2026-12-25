"""Generate a lifter ticket. The guidance follows physical access, never the failed cylinder."""
from pathlib import Path
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
setup=Path('tests/ana510.lua').read_text().split('local d=A.new()')[0]
vm.execute(setup+"""
local x
for n=1,100 do
 local d=A.new()
 C.rows(d,4)
 local b=d.business
 b.economy,b.rep500,b.cash,b.mode=true,25,500,1
 local c=b.career500
 c.seed=6245616
 c.offers[1].n,c.offers[1].cap=n,1
 for i,r in ipairs(C.rows(d,4)) do
  if r.action=="Accept job" then
   assert(C.buy(d,i,4))
   local engine=assert(K.project(d))
   local jr=C.bench290(engine)
   if jr and jr.fix[1]>=65 and jr.fix[1]<=72 then x=engine end
   break
  end
 end
 if x then break end
end
assert(x,"lifter fixture")
local S={data=x}
local function expect(part)
 local card=assert(C.guide290(x,S))
 assert(card.tip:find(part,1,true),card.tip)
 assert(not card.focus)
end
expect("720")
x.service.covers={false,false}
S.travel513={{engine=x,left=0,right=720}}
expect("5/8")
x.service.rockers[3]=false
expect("pushrod")
x.service.rods[3]=false
expect("air cleaner")
for _,k in ipairs({"nut","lid","filter","base"}) do x.loc[k]=-2 end
expect("1/2")
x.loc[A.installed(x)]=-2
expect("9/16")
x.loc[A.manifold(x)]=-2
expect("silver cup")
x.service.lifters[3]=false
expect("Alt I")
x.business.mode=2
expect("Search Parts store")
print("PASS Apprentice guide changes with measurement, rocker, pushrod, intake and loose lifter; expert mode stays unassisted")
""")
