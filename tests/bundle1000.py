"""Intake subassembly. Lift manifold, carb and filter stack as one piece and seat it again."""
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
for k in ('top','bottom','shop','assembly','fleet','dyno','engineering','business','health','tune','performance','shortblock','handling','handling700','catalog900','bundle1000'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B,C=shadetree_assembly,shadetree_bundle1000,shadetree_catalog900
local function ready(d)
 for i=1,8 do d.rail[i]=0 end
 d.links.fuel,d.links.throttle,d.links.vacuum=false,false,false
 assert(A.valid(d))
 return d
end
assert(B.valid(nil) and not B.contains(nil,"carb") and #B.models(nil)==0)
-- Guards: tight rail, live links, blower, missing carb.
local d=A.new()
assert(A.valid(d))
local t,msg=B.remove(d)
assert(t==nil and msg:find("8 intake bolts still tight"),msg)
for i=1,8 do d.rail[i]=0 end
t,msg=B.remove(d)
assert(t==nil and msg:find("Disconnect"),msg)
ready(d)
d.performance={roots={base=true}}
t,msg=B.remove(d)
assert(t==nil and msg:find("blower") and d.loc.iron==0,msg)
d.performance=nil
local bare=ready(A.new())
bare.loc.carb,bare.loc.base,bare.loc.filter,bare.loc.lid,bare.loc.nut=1,3,4,5,6
bare.bolts={0,0,0,0};bare.wing=0
assert(A.valid(bare))
t,msg=B.remove(bare)
assert(t==nil and msg:find("Fit a carb") and bare.loc.iron==0,msg)
-- Full stack lifts together onto the floor, no bench slots.
d.owned.carb.condition=77
assert(shadetree_tune.needle(d,"mixL",1))
local tok
tok,msg=B.remove(d,{1,2,0})
assert(tok,msg)
assert(A.valid(d) and B.valid(tok) and B.valid(tok,d))
assert(A.manifold(d)==nil and A.installed(d)==nil and d.wing==0 and A.all(d,0))
for _,k in ipairs({"iron","carb","base","filter","lid","nut"}) do
 assert(d.loc[k]==-2 and B.contains(tok,k),k)
end
assert(not B.contains(tok,"dual") and not B.contains(tok,"ratchet") and not B.contains(tok,"oldL"))
assert(d.loc.oldL==0 and d.loc.oldR==0)
assert(d.floor.iron[1]==1 and d.floor.iron[2]==2 and math.abs(d.floor.lid[3]-.294)<1e-9)
local m=B.models(tok)
assert(#m==6 and m[1].model=="iron" and m[1].z==0 and m[6].key=="nut")
for _,p in ipairs(m) do assert(p.x==0 and p.y==0 and p.z>=0) end
assert(m[2].z<m[3].z and m[5].model=="lid")
assert(B.remove(d)==nil)
-- Engine reports the missing intake, not a crash.
local _,_,why=A.fault(d)
assert(why)
-- Save round trip.
local saved=reload_save(tok)
assert(B.valid(saved) and B.valid(saved,d) and B.contains(saved,"lid"))
local bad=reload_save(tok);bad.parts[3]="lid"
assert(not B.valid(bad))
bad=reload_save(tok);bad.links.fuel=true
assert(not B.valid(bad))
bad=reload_save(tok);bad.bolts[2]=1
assert(not B.valid(bad))
bad=reload_save(tok);bad.loc.lid={0,0,99}
assert(not B.valid(bad))
bad=reload_save(tok);bad.carb="blower"
assert(not B.valid(bad) and not B.valid(5))
-- Separated parts refuse to install as one piece.
d.loc.lid=5
assert(not B.valid(tok,d) and not B.install(d,tok))
d.loc.lid=-2
-- A different manifold in place blocks it.
d.loc.dual=0
assert(A.valid(d))
local ok
ok,msg=B.install(d,tok)
assert(not ok and msg:find("manifold"),msg)
d.loc.dual=8
-- Heads and blower guard the deck.
local head=d.top.head[1];d.top.head[1]=0
ok,msg=B.install(d,tok)
assert(not ok and msg:find("heads"),msg)
d.top.head[1]=head
-- Validation rollback leaves the save untouched.
local other=ready(A.new())
shadetree_finish={valid=function() return false end}
ok,msg=B.install(d,tok)
assert(not ok and d.loc.iron==-2 and d.loc.nut==-2 and d.wing==0 and A.all(d,0),msg)
assert(B.remove(other)==nil and other.loc.iron==0 and A.all(other,3) and other.wing==3)
shadetree_finish=nil
-- Seat it again: fasteners, condition and links come back, rail stays loose.
d.owned.carb.condition=10
d.tune=shadetree_tune.new()
ok,msg=B.install(d,saved)
assert(ok,msg)
assert(d.tune.mixL==1.625 and d.tune.mixR==1.5 and d.tune.mix==1.5625)
assert(A.valid(d) and A.manifold(d)=="iron" and A.installed(d)=="carb")
assert(A.all(d,3) and d.wing==3 and d.owned.carb.condition==77)
assert(not d.links.fuel and not d.links.throttle)
for i=1,8 do assert(d.rail[i]==0) end
for _,k in ipairs({"iron","carb","base","filter","lid","nut"}) do assert(d.loc[k]==0) end
assert(not B.install(d,saved))
-- Partial stack: lid and nut on the bench stay behind.
d=ready(A.new())
d.wing=0;d.loc.nut=12;d.loc.lid=13
assert(A.valid(d))
tok=B.remove(d)
assert(tok and #tok.parts==4 and B.contains(tok,"filter") and not B.contains(tok,"lid"))
assert(d.loc.lid==13 and d.loc.base==-2 and A.valid(d))
assert(B.install(d,tok) and d.loc.base==0 and d.loc.lid==13 and A.valid(d))
-- 4V on a catalog manifold: identity and carb tune travel with the piece.
d=A.new()
d.loc.carb=6;d.loc.quad=0;d.loc.iron=12;d.loc.dual=0
ready(d)
d.catalog900={owned={i5=true,c2=true},carb=2,intake=5,stageCarb=2,stageIntake=5}
d.tune=shadetree_tune.new();d.tune.primary=72
assert(A.valid(d))
tok,msg=B.remove(d)
assert(tok and tok.catalog900.intake==5 and tok.tune.primary==72,msg)
m=B.models(tok)
assert(m[1].model=="inlet9005" and m[2].model=="vac900",m[1].model)
d.catalog900.stageIntake=1;d.catalog900.stageCarb=1;C.sync(d)
assert(d.catalog900.intake==1 and d.catalog900.carb==1)
d.tune.primary=90;d.tune.fuel=2
assert(A.valid(d))
assert(B.install(d,reload_save(tok)))
assert(d.catalog900.intake==5 and d.catalog900.carb==2 and d.catalog900.stageIntake==1)
assert(d.tune.primary==72 and d.tune.fuel==2 and shadetree_tune.valid(d.tune) and A.valid(d))
assert(C.spec(d).intakeId==5)
-- Blower engines are excluded.
d=ready(A.new())
d.performance={roots={base=true}}
assert(B.remove(d)==nil)
print("PASS intake bundle guards, floor reserve, models, save tokens, rollback, reinstall, catalog and tune")
""")
