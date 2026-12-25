"""Wrong-axle recovery with the real loose-item and wheel fitting paths."""
from pathlib import Path

exec(Path('tests/delivery170.py').read_text().split('local A,B,P,D,C=')[0].rsplit('vm.execute',1)[0])
for name in ['service','undercar','running600']:
    vm.globals()['shadetree_'+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B,D,C,U,R=shadetree_assembly,shadetree_bay1000,shadetree_delivery170,shadetree_clock600,shadetree_undercar,shadetree_running600
local d=A.new()
d.business={cash=1463,economy=true,journal={},time600={minute=1000,pace=1}}
d.service={stage='vehicle'}
local S={loft130=true,data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={},underTargets={}}
local c=U.ensure(d)
B.bag120(d)
R.ensure(d)
local rows=R.rows(d,2)
for i=1,12 do assert(rows[i].name:match(i<=6 and "^Front /" or "^Rear /")) end
assert(rows[5].name:find("225/50R15") and rows[11].name:find("27x10%-15"))
assert(R.buy(d,5,2))
assert(c.owned.front5 and d.business.cash==743)
assert(C.skip(d,40/60) and D.update(S))
local hand,mate
for id,v in pairs(d.bay1000.items) do
 if v.wheel2302=="front5" then
  v.label="F  /  Slicks"
  if v.z>.15 then hand=id;v.x,v.y,v.z=-1.85,-1.3,0 else mate=id end
 end
end
assert(hand and mate)
for i=3,4 do c.wheels[i],c.lugs[i],c.mask[i]=0,0,0 end
c.staged.front=5
local function reload()
 d=reload_save(d);S.data=d;c=d.business.car500
 assert(B.valid(d) and D.valid(d) and U.valid(d))
 D.update(S)
end
reload()
local items=d.bay1000.items
assert(items[hand].label==rows[5].name and items[mate].label==rows[5].name)
assert(U.toggle(S));S.under.lift='jack';S.under.stands=true;S.rear1000=true
shadetree_chassis={hubs=function()return {} end}
function quatFromEuler() return Q end
quatFromDir=quatFromEuler
S.objects={}
local function position()
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
end
local function take(id)
 position()
 local v=d.bay1000.items[id]
 look(vec3(v.x,v.y,v.z+v.h))
 assert(U.use(S,U.target(S,eye,f)))
 assert(S.grip10==id)
end
local function use() return B.act(S,'use',0,function()end) end
take(hand)
look(assert(S.underTargets.wheel3))
local function refuse()
 local ok,why=use()
 assert(ok==false and why and S.grip10==hand and c.owned.front5 and items[hand].wheel2302=="front5")
end
c.owned.rear5=true;refuse();c.owned.rear5=nil
local w=items[mate]
items[mate]=nil;refuse();items[mate]=w
w.from340=1;refuse();w.from340=nil
c.used.t15=30;refuse();c.used.t15=nil
d.vehicle600.running.fit.t15=2;refuse();d.vehicle600.running.fit.t15=nil
items.block={x=w.x,y=w.y,z=w.z,w=1,l=1,h=1};refuse();items.block=nil
local ok,hint=U.grip240(S,eye,f,items[hand])
assert(ok and hint:find("Exchange") and hint:find("Rear") and not c.owned.rear5)
assert(use() and S.grip10==hand)
assert(c.owned.rear5 and not c.owned.front5 and c.staged.rear==5)
assert(d.business.cash==743 and #d.delivery170.orders==0)
assert(D.inside(items[mate].x,items[mate].y))
for _,id in ipairs({hand,mate}) do
 local v=items[id]
 assert(v.label==rows[11].name and v.wheel2302=="rear5" and v.model=="u5wheel5" and v.w>.65)
end
-- Interrupt after exchange, pick up both replacements and fit them.
S.grip10=nil
reload()
for i,id in ipairs({hand,mate}) do
 take(id)
 look(assert(S.underTargets['wheel'..(i+2)]))
 assert(use() and not S.grip10 and c.wheels[i+2]==5)
 assert(not d.bay1000.items[id] and not U.use(S,'rack_rear'))
 reload()
end
assert(not U.use(S,'rack_front'))
assert(d.business.cash==743 and R.rows(d,2)[5].price==720 and R.rows(d,2)[11].price==0)
print("Axles: free matched exchange, wrong-hub guard, compounds, clearance, ownership, save/reload and both rear hubs")
""")
