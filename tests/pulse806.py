"""Check pulse806 sound/effect profiles: ranges, real fault response, read-only."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
SRC='mod/lua/ge/extensions/shadetree/{}.lua'
def load(vm,name):
    vm.globals()['shadetree_'+name]=vm.execute(Path(SRC.format(name)).read_text(encoding='utf-8-sig'))
DUMP="""
function dump(v,seen)
 if type(v)~='table' then return tostring(v) end
 local keys={}
 for k in pairs(v) do keys[#keys+1]=tostring(k) end
 table.sort(keys)
 local out={}
 for _,k in ipairs(keys) do
  local x=v[k]; if x==nil then x=v[tonumber(k)] end
  out[#out+1]=k..'='..dump(x)
 end
 return '{'..table.concat(out,',')..'}'
end
function check(p)
 for _,k in ipairs({'lope','knock','misfire','tick','leak','oil','coolant'}) do
  assert(type(p[k])=='number' and p[k]>=0 and p[k]<=1,k..' out of range '..tostring(p[k]))
 end
 assert(type(p.idle)=='number' and p.idle>=400 and p.idle<=1200,'idle '..tostring(p.idle))
 assert(type(p.cam)=='string' and #p.cam>0 and type(p.exhaust)=='string' and #p.exhaust>0)
 assert(type(p.compression)=='number')
 return p
end
"""

# 1. Isolated: stub tune/engineering, synthetic save.
vm=LuaRuntime()
vm.execute(DUMP)
load(vm,'pulse806')
vm.execute("""
local P=shadetree_pulse806
for _,bad in ipairs({nil,false,1,'x',{},{top=1,bottom={}}}) do check(P.profile(bad)) end
local function save(cam)
 local dmg={} for i=1,79 do dmg[i]=0 end
 local wires,plugs={},{} for i=1,8 do wires[i]=i;plugs[i]=true end
 return {top={cam=cam,offset=0,exhaust={true,true}},bottom={oil=5,coolant=100,wear=0,frontSeal=true,rearSeal=true},
  health={rev=1,damage=dmg,shelf={}},spark={wires=wires,plugs=plugs},links={vacuum=true},
  aux={fitted={left=1,right=1}}}
end
shadetree_tune={report=function(d) return {ready=true,cr=8.56,knock=0,idle=0} end}
local d=save(1)
local before=dump(d)
local p=check(P.profile(d))
assert(dump(d)==before,'profile mutated save')
assert(p.lope==0 and p.idle==P.baseIdle and p.cam=='Factory cam' and p.exhaust=='Iron')
for _,k in ipairs({'knock','misfire','tick','leak','oil','coolant'}) do assert(p[k]==0,k..' fake fault on healthy engine') end
assert(p.compression==8.56)
-- Bigger cams lope harder and idle higher, matching stgCarb rise/depth.
local last=check(P.profile(d))
for cam=2,5 do
 local q=check(P.profile(save(cam)))
 assert(q.lope>last.lope and q.idle>last.idle,'cam '..cam)
 last=q
end
assert(last.lope==1 and last.idle==P.baseIdle+234 and last.cam=='Competition cam')
-- Chain tooth error adds hunting.
local e=save(1);e.top.offset=-1
assert(check(P.profile(e)).idle==P.baseIdle+84)
-- Each real fault raises its own indicator.
local function only(mut,key)
 local x=save(1);mut(x)
 local q=check(P.profile(x))
 assert(q[key]>.3,key..' not raised '..q[key])
 return q
end
only(function(x) x.health.damage[59]=100 end,'misfire')
only(function(x) x.spark.wires[2],x.spark.wires[3]=3,2 end,'misfire')
only(function(x) x.health.damage[27]=90 end,'knock')
only(function(x) x.health.damage[67]=90 end,'tick')
only(function(x) x.health.damage[74]=100 end,'tick')
only(function(x) x.links.vacuum=false end,'leak')
local q=only(function(x) x.top.exhaust[2]=false end,'leak');assert(q.exhaust=='Open')
only(function(x) x.health.damage[3]=100 end,'oil')
only(function(x) x.bottom.rearSeal=false end,'oil')
only(function(x) x.bottom.coolant=0 end,'coolant')
local g=only(function(x) x.health.damage[78]=100 end,'coolant');assert(g.leak>0 and g.misfire>0)
local m=save(1);m.aux.fitted.right=3
assert(check(P.profile(m)).exhaust=='Mixed')
-- Detonation only counts once the engine is complete.
shadetree_tune={report=function() return {ready=true,cr=10.2,knock=.7,idle=50,lope=.5} end}
local k=check(P.profile(save(3)));assert(math.abs(k.knock-.7)<1e-9 and k.idle==P.baseIdle+102+50)
shadetree_tune={report=function() return {ready=false,cr=10.2,knock=.7} end}
assert(check(P.profile(save(3))).knock==0)
-- Throwing dependencies fall back, never propagate.
shadetree_tune={report=function() error('boom') end}
shadetree_engineering={report=function() error('boom') end}
shadetree_instruments700={loose=function() error('boom') end}
check(P.profile(save(2)))
local z=save(0);assert(check(P.profile(z)).cam=='No cam' and P.profile(z).lope==0)
""")

# 2. Production modules on a real new project, same harness as coach600.
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
vm.execute(DUMP)
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','pulse806'):
    load(vm,name)
vm.execute("""
local A,H,P=shadetree_assembly,shadetree_health,shadetree_pulse806
local d=A.new()
local before=dump(d)
local p=check(P.profile(d))
assert(dump(d)==before,'profile mutated project')
assert(A.valid(d),'save validation')
local miss=p.misfire
H.seedFault(d,'plug',4,100)
assert(check(P.profile(d)).misfire>=miss)
H.seedFault(d,'bearing',2,95)
assert(check(P.profile(d)).knock>.8)
H.seedFault(d,'gasket',6,95)
assert(check(P.profile(d)).coolant>.8)
local t=os.clock()
for i=1,200 do P.profile(d) end
print(string.format('pulse806 ok  %.3f ms/profile  cam=%s exhaust=%s idle=%d',(os.clock()-t)*5,p.cam,p.exhaust,p.idle))
""")
