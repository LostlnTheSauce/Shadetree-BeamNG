"""Validate the second stand project: selection, projection, commit, swaps and save roundtrips."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json

lua=LuaRuntime()
for k in ('top','bottom','fleet','shop','assembly','stand1000'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text())
lua.execute("""
local A,F,S,P=shadetree_assembly,shadetree_fleet,shadetree_stand1000,shadetree_shop
d=A.new()
-- Legacy save: no record, nothing selected, nothing to project.
assert(S.valid(d) and S.selected(d)==nil and S.project(d)==nil and #S.rows(d)==0)
assert(not S.buy(d,1) and not S.stop(d) and not S.commit(d,{}))
for i=1,3 do assert(F.buy(d,i)) end
local stage=d.service.stage
assert(#S.rows(d)==3 and not S.rows(d)[1].selected)
assert(not S.buy(d,4) and not S.buy(d,0) and not S.buy(d,1.5))
assert(S.buy(d,2) and S.selected(d)==3 and d.stand1000.serial==3)
assert(S.rows(d)[2].selected and S.rows(d)[2].action=="Selected")

-- The projection is an editable copy; the installed engine is untouched.
local parentTop,before=d.top,d.rack[2]
local x=S.project(d)
assert(x.serial==3 and x.rack~=d.rack and #x.rack==0 and x.nextSerial==d.nextSerial and x.stand1000==nil)
assert(x.top~=before.top and x.service.stage=="stand" and A.valid(x))
assert(F.rename(x) and P.buy(x,8,true))
assert(d.rack[2].top.stock[8]==before.top.stock[8] and d.rack[2].projectName=="353 short block")
assert(S.commit(d,x))
assert(d.rack[2].projectName==x.projectName and d.rack[2].top.stock[8]==x.top.stock[8])
assert(d.rack[2].top~=x.top and d.top==parentTop and d.serial==1 and d.service.stage==stage and A.valid(d))

-- Unsafe edits are refused and leave the rack as it was.
x=S.project(d);x.service.index=4
assert(S.commit(d,x) and x.service.index==4 and d.rack[2].service.index==0)
local saved=d.rack[2]
x=S.project(d);x.loc.ratchet=-1
assert(not S.commit(d,x) and d.rack[2]==saved)
x=S.project(d);assert(P.buy(x,8))
assert(x.delivery==8 and not S.commit(d,x) and d.rack[2]==saved)
x=S.project(d);x.serial=2;assert(not S.commit(d,x))
x=S.project(d);x.nextSerial=x.nextSerial+1;assert(not S.commit(d,x))
x=S.project(d);assert(F.buy(x,1) and not S.commit(d,x) and #d.rack==3)
x=S.project(d);x.bottom.angle=-1;assert(not S.commit(d,x) and d.rack[2]==saved and A.valid(d))

-- Scalar globals edited on the projection flow back to the active save.
x=S.project(d);x.scrap=40;x.tool=2
assert(S.commit(d,x) and d.scrap==40 and d.tool==2 and A.valid(d))

-- Business saves keep the record in business.stand1000; cash is shared live.
d.business={cash=900}
assert(S.selected(d)==3)
assert(S.buy(d,2) and d.stand1000==nil and d.business.stand1000.serial==3)
x=S.project(d);assert(x.business==d.business)
x.business.cash=850;assert(d.business.cash==850)
assert(S.commit(d,x) and d.business.cash==850)

-- Fleet swaps keep the selection by serial; swapping it in clears it.
d.service.stage="stand";d.service.mounts={0,0}
for k in pairs(d.service.links) do d.service.links[k]=false end
d.links.fuel=false
assert(F.swap(d,1) and d.serial==2 and S.selected(d)==3 and S.project(d).serial==3)
assert(F.swap(d,1) and d.serial==1 and A.valid(d))
assert(F.swap(d,2) and d.serial==3 and S.selected(d)==nil and S.project(d)==nil)
assert(F.swap(d,2) and d.serial==1 and S.selected(d)==3)
assert(S.buy(d,3) and S.selected(d)==4 and A.valid(d))

-- Without a business the record sits on d and fleet swaps carry it with the
-- engine; projection and commit never copy it into the stand project.
local solo=A.new()
for i=1,2 do assert(F.buy(solo,i)) end
assert(S.buy(solo,2) and solo.stand1000.serial==3)
solo.rack[2].stand1000={serial=2}
x=S.project(solo);assert(x.stand1000==nil and S.commit(solo,x) and solo.rack[2].stand1000==nil)
assert(A.valid(solo) and S.selected(solo)==3)

-- Malformed records are rejected; salvage leaves a harmless stale serial.
d.business.stand1000={serial=0};assert(not S.valid(d))
d.business.stand1000={serial=4,extra=1};assert(not S.valid(d))
d.business.stand1000={serial=4};assert(S.valid(d))
assert(F.salvage(d,3) and S.valid(d) and S.selected(d)==nil and S.project(d)==nil)
assert(S.buy(d,1) and S.selected(d)==2)
legacy=A.new();assert(F.buy(legacy,4) and S.buy(legacy,1))
""")
def native(t):
    if not hasattr(t,'items'):return t
    if len(t)>0 and len(list(t.keys()))==len(t):
        return [native(t[i]) for i in range(1,len(t)+1)]
    return {k:native(v) for k,v in t.items()}
def roundtrip(d,serial):
    t=lua.table_from(json.loads(json.dumps(native(d))),recursive=True)
    g=lua.globals()
    assert g.shadetree_assembly.valid(t) and g.shadetree_stand1000.valid(t)
    assert g.shadetree_stand1000.selected(t)==serial
    x=g.shadetree_stand1000.project(t)
    assert x.serial==serial and g.shadetree_stand1000.commit(t,x)
    assert g.shadetree_assembly.valid(t)
roundtrip(lua.globals().d,2)
roundtrip(lua.globals().legacy,2)
print('PASS stand selection, projection, guarded commit, fleet swaps, salvage and save roundtrips')
