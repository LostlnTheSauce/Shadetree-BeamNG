"""Yard gate, damaged hardware records, hand carry, freight and save retention."""
from pathlib import Path
pre=Path("tests/salvage700.py").read_text().split("local function pick(d)")[0]
pre=pre.replace('vm.execute("""',"""import json
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(v) for k,v in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
""" + 'vm.execute("""')
exec(pre + '''
local d=A.new()
local b=B.ensure(d);b.economy=true;b.cash=40000
shadetree_coach600.ensure(d);shadetree_running600.ensure(d);shadetree_undercar.ensure(d)
local i
for j=1,4 do if find(d,j,"carb").part=="550 vacuum 4V" or find(d,j,"carb").part=="750 mechanical 4V" then i=j;break end end
assert(i)
assert(not Y.turn400(d,i,"carb",1,-1) and b.cash==40000)
take(d,i,"hood")
assert(Y.inspect(d,i,"carb"))
assert(not Y.pull(d,i,"carb"))
assert(not Y.turn400(d,i,"carb",5,-1))
assert(shadetree_tools1000.select(d,"combo","1/2"))
for j=1,2 do assert(Y.turn400(d,i,"carb",1,-1)) end
d=reload_save(d);b=d.business
assert(Y.valid(d) and A.valid(d) and find(d,i,"carb").turns[1]==2)
assert(not Y.pull(d,i,"carb"))
assert(shadetree_tools1000.select(d,"combo","1/2"))
for j=1,2 do assert(Y.turn400(d,i,"carb",1,1)) end
take(d,i,"carb")
local t=assert(Y.ticket400(d,i,"carb"))
local id=t.label=="550 vacuum 4V" and "carb2" or "carb3"
local balance=b.cash
assert(not Y.pay400(d,{week=t.week,row=i,key="wheels"},true))
assert(Y.pay400(d,t,true))
assert(b.cash==balance-t.price and not Y.pay400(d,t,true))
assert(Y.valid(d) and A.valid(d))
d=reload_save(d);b=d.business
local lot=b.yard700.haul400[1]
assert(lot.model=="quad")
local old=reload_save(d)
local cargo=old.business.yard700.haul400[1]
cargo.model,cargo.tag094,cargo.week094="carb",nil,nil
assert(Y.valid(old),"legacy two-barrel mesh ticket")
lot.model="../../bad"
assert(not Y.valid(d))
lot.model="quad"
assert(Y.valid(d))
T.skip(d,168)
assert(not Y.pay400(d,t,true))
assert(Y.inspect(d,i,"hood"))
assert(Y.valid(d) and A.valid(d))
assert(b.yard700.haul400[1].label==t.label)
local cash=b.cash
assert(Y.unload400(d,1))
assert(not Y.unload400(d,1) and cash==b.cash)
assert(d.performance.owned[id] and Y.valid(d) and A.valid(d))
print("PASS physical salvage, paid haul, roster refresh, reject duplicate and altered records")
''' + '\n""")')
