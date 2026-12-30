"""Exercise pallet parts through the real carry, socket, rack, save and bolt paths."""
from pathlib import Path
import json
# Reuse the delivery test's GE math, clock, and JSON round trip.
exec(Path('tests/delivery170.py').read_text().split('local A,B,P,D,C=')[0].rsplit('vm.execute',1)[0])
for name in ['service','undercar','running600']:
    vm.globals()['shadetree_'+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B,D,C,U,R=shadetree_assembly,shadetree_bay1000,shadetree_delivery170,shadetree_clock600,shadetree_undercar,shadetree_running600
local d=A.new()
d.business={cash=2000,economy=true,journal={},time600={minute=1000,pace=1}}
d.service={stage='vehicle'}
local S={loft130=true,data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={},underTargets={}}
local c=U.ensure(d)
B.bag120(d)
R.ensure(d)

local function reload()
 assert(B.valid(d) and D.valid(d) and U.valid(d))
 d=reload_save(d);S.data=d;c=d.business.car500
 assert(B.valid(d) and D.valid(d) and U.valid(d))
end
local function find(sku)
 local id,obj
 for k,v in pairs(d.bay1000.items) do
  if v.drive240==sku then assert(not id,'duplicate '..sku);id,obj=k,v end
 end
 return id,obj
end
local function sight(sku)
 local id,v=find(sku)
 assert(v,sku)
 look(vec3(v.x,v.y,v.z+.5*v.h))
 return id
end
local function act(k,n)
 local ok,msg=U.use(S,k,n)
 assert(ok,tostring(k)..' '..tostring(msg))
end
local function bay() return B.act(S,"use",0,function() end) end
local function wait()
 assert(C.skip(d,40/60));assert(D.update(S));reload()
end
local legacy=reload_save(d)
local index,n={},0
for i,p in ipairs(U.items) do
 index[p.sku]=i
 if p.k~='pipes' and p.k~='postLift' and p.k~='front' and p.k~='rear' and not c.owned[p.sku] then
  d=reload_save(legacy);S.data=d;c=d.business.car500;d.business.cash=5000
  assert(U.buy(d,i));local cash=d.business.cash
  assert(cash==5000-p.price)
  assert(U.rows(d)[i].action=='Order' and U.rows(d)[i].price==p.price and #d.delivery170.orders==1)
  reload();S.under={};c.staged[p.k]=p.id
  assert(not U.use(S,'rack_'..p.k))
  D.update(S);assert(not find(p.sku));wait()
  local id,v=find(p.sku)
  assert(v and v.model==p.mesh and shadetree_bounds1000[v.model],p.sku)
  assert(D.inside(v.x,v.y) and v.w<=D.pallet.w and v.l<=D.pallet.l)
  assert(not U.use(S,'rack_'..p.k))
  sight(p.sku)
  assert(U.target(S,eye,f)=='pickup_'..id,p.sku);act('pickup_'..id)
  act('rack_'..p.k);assert(not find(p.sku));reload()
  act('rack_'..p.k);look(vec3(-2.9,-2,0));act(nil);reload()
  assert(find(p.sku) and not U.use(S,'rack_'..p.k))
  n=n+1
 end
end
-- Legacy uninstalled upgrades remain on the rack. A full pallet queues the
-- next order until there is a continuous footprint for a long shaft.
d=reload_save(legacy);S.data=d;c=d.business.car500;S.under={}
c.owned.gearbox2=true;c.staged.gearbox=2
D.update(S);reload();assert(not find('gearbox2'))
act('rack_gearbox');act('rack_gearbox')
assert(U.buy(d,index.shaft2))
local blocker=B.item120('deliveryBox170','Pallet test')
blocker.x,blocker.y,blocker.z=D.origin.x,D.origin.y,D.pallet.h
blocker.w,blocker.l,blocker.yaw=1.1,.4,math.pi/2
d.bay1000.items.blocker=blocker
assert(C.skip(d,40/60));D.update(S);assert(not find('shaft2'))
assert(D.rows(d)[1].spec:find('Clear space'))
reload();d.bay1000.items.blocker=nil;D.update(S);reload();assert(find('shaft2'))
-- A real shaft swap. The original remains a loose used part.
d=reload_save(legacy);S.data=d;c=d.business.car500
assert(U.buy(d,index.shaft3));wait()
S.under=nil
local id=sight('shaft3')
assert(bay() and S.grip10==id)
look(vec3(-2,-2,0));assert(bay() and not S.grip10)
reload()
S.under={stands=true,lift='jack'}
assert(shadetree_tools1000.select(d,"combo","1/2"))
c.shaftWear160=18
for i=1,3 do act("strapBolt"..i,-1) end
local ok,reason=U.use(S,'shaft')
assert(not ok and reason:find('1 bolt left'))
S.inspect105=true
ok,reason=U.use(S,'shaft');assert(not ok and reason:find('1 bolt left'))
S.inspect105=nil
S.rear1000=true
for tick=1,4 do act("strapBolt4",-1) end
reload();assert(c.turn068.strapBolt4==1 and not U.use(S,'shaft'))
act("strapBolt4",-1);act("strapBolt4",-1);act('shaft')
assert(S.grip10 and not S.under.hand and c.shaft==0 and c.used.shaft1==18)
look(vec3(-2.9,-4,0));assert(bay() and not S.grip10);reload()
assert(find('shaft1'))
sight('shaft3');assert(bay() and S.grip10==id)
S.underTargets.shaft=vec3(-.4,0,.5)
look(S.underTargets.shaft)
local _,hint=B.hint(S);assert(hint:find('Fit'),hint)
S.under.stands=nil;assert(not bay() and S.grip10==id and find('shaft3'))
S.under.stands=true;assert(bay() and not S.grip10 and not find('shaft3'))
S.rear1000=nil
assert(c.shaft==3 and c.strap160==0)
for i=1,4 do act("strapBolt"..i,1) end
reload();assert(c.strap160==nil and find('shaft1'))
-- Same-SKU replacement cannot duplicate a worn loose item.
local cash=d.business.cash
local original=find('shaft1')
assert(U.buy(d,index.shaft1) and d.business.cash<cash)
assert(d.bay1000.items[original].coreWear090==18)
assert(d.bay1000.items[original].coreSku090=='shaft1')
act('pickup_'..original);assert(S.grip10==original);S.grip10=nil
wait();reload()
assert(find('shaft1') and c.used.shaft1==nil)
-- A directly held loose part can fit in chassis mode too.
for i=1,4 do act("strapBolt"..i,-1) end
act('shaft');act('rack_shaft')
act('pickup_'..sight('shaft1'));act('shaft');reload()
assert(c.shaft==1 and not find('shaft1') and not S.under.hand)
-- Exchange an installed part. A premature fit leaves the new one intact.
d=reload_save(legacy);S.data=d;c=d.business.car500;S.under={stands=true,lift='jack'}
c.shaftWear160=45
assert(U.buy(d,index.shaft1));wait()
assert(c.spare.shaft1 and c.shaft==1)
act('pickup_'..sight('shaft1'))
assert(not U.use(S,'shaft') and S.under.looseWheel)
act('rack_shaft');reload();act('rack_shaft')
look(vec3(-2.9,-4,0));act(nil)
for i=1,4 do act("strapBolt"..i,-1) end
act('shaft')
assert(not c.spare.shaft1 and not S.under.hand and not c.used.shaft1)
assert(d.bay1000.items[assert(S.grip10)].coreWear090==45)
S.grip10=nil
assert(not U.use(S,'rack_shaft'))
act('pickup_'..sight('shaft1'));act('shaft');reload()
assert(not find('shaft1') and not c.shaftWear160)
-- Physical exchange and restoration before the replacement is installed.
d=reload_save(legacy);S.data=d;c=d.business.car500;S.under={stands=true,lift='jack'}
c.shaftWear160=54
assert(U.buy(d,index.shaft1));wait()
for i=1,4 do act("strapBolt"..i,-1) end
S.rear1000=true
act('shaft')
local core=assert(S.grip10)
assert(d.bay1000.items[core].coreWear090==54 and find("shaft1")~=core)
reload()
local orig=d.bay1000.items[core]
orig.broken090=true;assert(not U.valid(d));orig.broken090=nil
orig.coreSku090="clutch1";assert(not U.valid(d));orig.coreSku090="shaft1"
assert(U.valid(d))
S.underTargets.shaft=vec3(-.4,0,.5)
look(S.underTargets.shaft)
assert(bay() and c.shaft==1 and c.shaftWear160==54 and c.spare.shaft1 and not S.grip10)
reload()
act('shaft')
assert(d.bay1000.items[S.grip10].coreWear090==54 and not c.spare.shaft1)
look(vec3(-2.9,-4,0));assert(bay() and not S.grip10);reload()
sight("shaft1");assert(bay())
look(S.underTargets.shaft);assert(bay() and c.shaft==1 and (c.shaftWear160 or 0)==0)
reload()
-- Three driveshafts of the same number: one on the car, two bought on top.
d=reload_save(legacy);S.data=d;c=d.business.car500;S.under={stands=true,lift='jack'};d.business.cash=5000
c.shaftWear160=54;S.rear1000=nil
assert(U.buy(d,index.shaft1));wait()
assert(U.rows(d)[index.shaft1].price==125 and U.buy(d,index.shaft1));wait()
local new,extra=find("shaft1"),nil
for id,v in pairs(d.bay1000.items) do if v.coreSku090=="shaft1" then assert(not extra);extra=id;assert(v.coreWear090==0) end end
assert(new and extra)
for i=1,4 do act("strapBolt"..i,-1) end
S.rear1000=true;act("shaft");local old=S.grip10
assert(d.bay1000.items[old].coreWear090==54);look(vec3(-2.9,-4,0));assert(bay());reload()
S.grip10=extra;S.underTargets.shaft=vec3(-.4,0,.5);look(S.underTargets.shaft)
assert(bay() and c.shaft==1 and (c.shaftWear160 or 0)==0);reload()
-- Off again and the other new one on. Nothing is lost, nothing is doubled.
act("shaft");assert(S.grip10);look(vec3(-2.9,-3,0));assert(bay());reload()
local count=0
for _,v in pairs(d.bay1000.items) do if v.drive240=="shaft1" or v.coreSku090=="shaft1" then count=count+1 end end
assert(count==3,count)
-- A part without wear works the same.
d=reload_save(legacy);S.data=d;c=d.business.car500;S.under={stands=true,lift='jack'};d.business.cash=5000
assert(U.rows(d)[index.flywheel1].price==135 and U.buy(d,index.flywheel1));wait()
assert(c.spare.flywheel1 and d.business.cash==5000-135)
assert(U.buy(d,index.flywheel1));wait()
for _,k in ipairs({"shaft","gearbox","bell","bearing","pressure","clutch"}) do c[k]=0 end
c.shaftWear160,c.clutchWear,c.release068,c.pressure068=nil,0,nil,nil
for _,k in ipairs({"strap160","case130","housing130"}) do c[k]=nil end
c.mask=c.mask or {}
c.flywheel=0;c.spare.flywheel1=nil
local loose={}
for id,v in pairs(d.bay1000.items) do if v.drive240=="flywheel1" or v.coreSku090=="flywheel1" then loose[#loose+1]=id end end
assert(#loose==2 and U.valid(d))
print('PASS',n,'drivetrain deliveries, rack reservation, wear, replacements, reloads, two shaft swaps')
""")
