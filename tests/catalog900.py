"""Induction catalog. Buy through the combination sheet, swap on the bench and read the fitted spec."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json
vm=LuaRuntime()
def unpack_table(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [unpack_table(t[i]) for i in range(1,len(pairs)+1)]
    return {k:unpack_table(x) for k,x in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(unpack_table(t),allow_nan=False)),recursive=True)
vm.execute(Path("tests/handling13.py").read_text().split('"""')[3])
for k in ('top','bottom','shop','assembly','fleet','dyno','engineering','business','health','tune','performance','motor700','shortblock','handling','handling700'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,M=shadetree_assembly,shadetree_motor700
local d=A.new()
-- Without the catalog loaded the sheet keeps its eight rotating kits.
assert(#M.rows(d,3)==8)
local cam=M.rows(d,1)[3].lines
assert(cam[6]=="IVO 3° BTDC   IVC 35° ABDC" and cam[7]=="EVO 46° BBDC   EVC 2° BTDC" and cam[8]=="Overlap at .050   1°",cam[7])
assert(M.rows(d,2)[4].lines[4]:find(".600 245",1,true))
""")
vm.globals().shadetree_catalog900=vm.execute(Path('mod/lua/ge/extensions/shadetree/catalog900.lua').read_text(encoding='utf8'))
vm.execute("""
local A,M,C=shadetree_assembly,shadetree_motor700,shadetree_catalog900
local function sheet(d) return M.rows(d,3) end
local d=A.new()
assert(#sheet(d)==8+#C.carbs+#C.intakes)
assert(d.catalog900==nil and C.valid(d) and M.valid(d))
-- Fresh engine: factory 2V on the iron manifold, 4V body and dual plane on the bench.
local x=C.spec(d)
assert(x.cfm==350 and x.secondary=="none" and x.intake=="dual" and x.intakeName=="Factory iron 2V")
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=500
assert(not M.buy(d,9+6,3) and b.cash==500 and d.catalog900==nil)
local ok,msg=M.buy(d,9+1,3)
assert(ok and b.cash==111 and #b.journal==1,msg)
assert(d.catalog900.carb==2 and msg:find("on the bench"),msg)
assert(not M.buy(d,9+5,3) and d.catalog900.stageCarb==2)
-- Swap to the 4V stack the normal way round.
d.loc.carb=6;d.loc.quad=0;d.loc.iron=12;d.loc.dual=0
assert(A.valid(d))
x=C.spec(d)
assert(x.cfm==570 and x.secondary=="vacuum" and x.intake=="dual" and x.intakeName=="Shop 4V dual plane")
b.cash=5000
ok,msg=M.buy(d,9+6,3)
assert(ok and msg:find("lift the 4V carb"),msg)
assert(C.spec(d).cfm==570 and sheet(d)[15].spec:find("Staged"))
d.loc.quad=9;assert(C.sync(d));d.loc.quad=0
x=C.spec(d)
assert(x.cfm==950 and x.secondary=="mechanical" and x.carb=="Basin Flow 950 HP")
assert(C.trim(x,1500)<0)
-- Restaging an owned body is free.
local cash=b.cash
assert(M.buy(d,9,3) and b.cash==cash and d.catalog900.stageCarb==1)
d.loc.quad=9;C.sync(d);d.loc.quad=0
assert(C.spec(d).cfm==shadetree_performance.spec(d).cfm)
-- High rise air gap intakes.
local dual=9+#C.carbs
assert(M.buy(d,dual+2,3) and M.buy(d,dual+4,3))
assert(C.spec(d).intakeId==1 and d.catalog900.stageIntake==5)
d.loc.dual=8;C.sync(d);d.loc.dual=0
x=C.spec(d)
assert(x.intake=="single high rise air gap" and x.airgap and x.height>=5.5 and x.runnerCC==190)
assert(C.trim(x,6200)>0.05 and C.trim(x,1500)<-0.04)
assert(sheet(d)[dual+2].spec:find("dual high rise air gap",1,true) and sheet(d)[dual+4].spec:find("Fitted"))
assert(M.valid(d) and A.valid(d))
-- Saved records survive a reload and travel with the engine on the rack.
local saved=reload_save(d)
assert(C.valid(saved) and C.spec(saved).intakeId==5)
local bad=reload_save(d);bad.catalog900.owned.i5=nil
assert(not C.valid(bad) and not M.valid(bad))
bad=reload_save(d);bad.catalog900.owned.c1=true
assert(not C.valid(bad))
bad=reload_save(d);bad.catalog900.carb=#C.carbs+1
assert(not C.valid(bad))
bad=reload_save(d);bad.rack={{catalog900={owned={},carb=3,intake=1,stageCarb=1,stageIntake=1}}}
assert(not C.valid(bad))
-- No manifold: nothing to report.
d.loc.dual=8
assert(C.spec(d)==nil)
print("PASS catalog sheet, fresh engine, cash, bench staging, swaps, trims and per-engine records")
""")
