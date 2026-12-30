"""Exercise physical delivery, real bay pickup, stands, rack exclusion, and fitting."""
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
local idx
for i,p in ipairs(U.items) do if p.sku=='rear5' then idx=i end end
local function reload()
 assert(B.valid(d) and D.valid(d) and U.valid(d))
 d=reload_save(d);S.data=d;c=d.business.car500
 assert(B.valid(d) and D.valid(d) and U.valid(d))
end
local function count()
 local n=0
 for id,v in pairs(d.bay1000.items) do if v.wheel2302=='rear5' then n=n+1 end end
 return n
end
local function act(k,n) local ok,m=U.use(S,k,n);assert(ok,tostring(k)..' '..tostring(m)) end
local function turn(k,n)
 local t=shadetree_tools1000
 assert(t.select(d,"combo","3/4"))
 for tick=1,(n<0 and 6 or 4) do act(k,n) end
 if n>0 then
  assert(t.select(d,"torque","3/4",110))
  act(k,n)
 end
end
local function sight()
 local best
 for id,v in pairs(d.bay1000.items) do
  if v.wheel2302=='rear5' and (not best or v.z>best.z) then best=v end
 end
 assert(best and best.w>.65)
 look(vec3(best.x,best.y,best.z+best.h))
end
local legacy=reload_save(d)
assert(R.buy(d,11,2))
assert(d.business.cash==1280 and c.owned.rear5)
assert(U.rows(d)[idx].action=='Locate' and #d.delivery170.orders==1)
assert(U.buy(d,idx) and d.business.cash==1280 and #d.delivery170.orders==1)
reload()
S.under={}
c.staged.rear=5
assert(not U.use(S,'rack_rear'))
D.update(S);assert(count()==0)
assert(C.skip(d,40/60))
assert(D.update(S));assert(count()==2 and #d.delivery170.orders==0)
assert(not U.use(S,'rack_rear'))
reload()
S.under=nil
sight()
assert(B.act(S,"use",0,function() end) and S.grip10)
local moved=S.grip10
look(vec3(-2,-2,0))
assert(B.act(S,"use",0,function() end) and not S.grip10)
assert(d.bay1000.items[moved].y>-3)
reload()
assert(U.toggle(S));S.under.lift='jack'
S.rear1000=true
assert(shadetree_tools1000.select(d,"combo","3/4"))
local ok,msg=U.use(S,'lug3_1',-1)
assert(not ok and msg:match('stands'))
shadetree_chassis={hubs=function()return {} end}
function quatFromEuler() return Q end
quatFromDir=quatFromEuler
S.objects={}
U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
for _,k in ipairs({'stands','stand2','stand3','stand4'}) do
 look(assert(S.underTargets[k]))
 assert(U.target(S,eye,f)=='stands',k)
end
act('stands')
for i=3,4 do
 for j=1,5 do turn('lug'..i..'_'..j,-1) end
 act('wheel'..i)
 assert(c.staged.rear==1)
 local take=assert(S.grip10)
 assert(d.bay1000.items[take].wheel2302=="rear1" and not S.under.hand)
 look(vec3(-1.85,i==3 and -1.48 or -.45,0))
 assert(B.act(S,"use",0,function() end) and not S.grip10)
 reload()
 assert(not U.use(S,"rack_rear"))
 c.staged.rear=5
 assert(not U.use(S,"rack_rear"))
 sight()
 local k=U.target(S,eye,f)
 assert(k and k:match("^pickup_"),tostring(k))
 act(k)
 assert(S.grip10 and d.bay1000.items[S.grip10].wheel2302=="rear5")
 if i==3 then
  look(vec3(-2.9,-2,0));assert(B.act(S,"use",0,function() end))
  assert(not S.under.hand and count()==2)
  sight();act(U.target(S,eye,f))
 end
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
 look(assert(S.underTargets['wheel'..i]))
 assert(B.act(S,"use",0,function() end) and not S.grip10)
 assert(not S.under.looseWheel and count()==4-i and c.wheels[i]==5)
 assert(c.psi[i]==26,"new slick inherited previous pressure")
 for j=1,5 do turn('lug'..i..'_'..j,1) end
 reload()
 assert(not U.use(S,'rack_rear'))
end
assert(not U.fault(d))
-- Installing the solenoid should not strand the engine or hide a takeoff.
assert(R.trackBuy(d,1) and not U.fault(d))
for _,r in ipairs(shadetree_parts120.track186.parts120(d)) do assert(not r.installed and shadetree_parts120.track186.fit120(d,r,true)) end
assert(U.fault(d) and not U.fault(d,"ignition"))
for i=1,2 do
 c.wear[i],c.psi[i]=7+i,29+i
 for j=1,5 do turn('lug'..i..'_'..j,-1) end
 act('wheel'..i)
 local id=assert(S.grip10)
 assert(d.bay1000.items[id].wheel2302=="front1")
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
 look(assert(S.underTargets['wheel'..i]))
 local fit,reason=B.act(S,"use",0,function() end)
 -- Nothing stops a wheel going on over an unbled brake. The pedal tells.
 assert(fit and c.wheels[i]==1 and not S.grip10 and R.packet(d).air[i],reason)
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
 act('wheel'..i)
 id=assert(S.grip10);assert(c.wheels[i]==0)
 look(vec3(-1.84,i==1 and .62 or 1.62,0))
 assert(B.act(S,"use",0,function() end) and not S.grip10)
 reload()
 local wheel=d.bay1000.items[id]
 assert(wheel and not U.use(S,'rack_front'))
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
 local bleed='run_bleed'..i
 look(assert(S.underTargets[bleed]))
 assert(U.target(S,eye,f)==bleed)
 assert(shadetree_tools1000.select(d,"combo","3/8"))
 act(bleed,-1);for j=1,3 do act(bleed) end;act(bleed,1)
 U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
 look(vec3(wheel.x,wheel.y,wheel.z+wheel.h))
 act(U.target(S,eye,f));assert(S.grip10==id)
 look(assert(S.underTargets['wheel'..i]))
 assert(B.act(S,"use",0,function() end) and not S.grip10)
 assert(c.wheels[i]==1 and c.wear[i]==7+i and c.psi[i]==29+i and not d.bay1000.items[id])
 for j=1,5 do turn('lug'..i..'_'..j,1) end
 reload()
end
assert(not U.fault(d))
-- Part-tight nuts hold their own state. A plain wrench finishes them.
local tools=shadetree_tools1000
d.business.decor500={air=true,impact=true}
assert(tools.select(d,"combo","3/4"))
act("lug1_1",-1)
assert(tools.progress(d,"under","lug1_1")==1)
assert(not U.use(S,"wheel1",-1) and c.lugs[1]==5)
for j=1,5 do
 local k="lug1_"..j
 for tick=(j==1 and 2 or 1),6 do act(k,-1) end
end
assert(c.lugs[1]==0)
assert(not U.use(S,"wheel1",1))
for j=1,5 do for tick=1,4 do act("lug1_"..j,1) end end
assert(c.lugs[1]==0 and c.lug340.lug1_5==2)
assert(not U.use(S,"wheel1",0) and c.wheels[1]==1 and not S.grip10)
reload()
assert(tools.select(d,"combo","11/16"))
assert(not U.use(S,"lug1_1",1) and c.lug340.lug1_1==2)
assert(tools.select(d,"combo","3/4") and not tools.critical105("under","lug1_1"))
for _,j in ipairs({1,3,5,2,4}) do for tick=1,2 do act("lug1_"..j,1) end end
assert(not c.lug340 and c.lugs[1]==5 and not U.fault(d))
d.business.decor500=nil
-- An older career may already have a takeoff on the rack. Use the same hand.
c.wheels[1],c.mask[1],c.lugs[1]=0,0,0
c.used.t11=8
act('rack_front')
assert(S.grip10 and not S.under.hand)
U.position(S,function(k,m) S.objects[k]=m end,function()end,Q)
look(assert(S.underTargets.wheel1))
assert(B.act(S,"use",0,function() end) and not S.grip10 and c.wear[1]==8)
-- One front wheel off the car and the other mounted: neither a second copy nor
-- loose tires can be ordered, and nothing changes.
act("wheel1")
local looseId=assert(S.grip10)
look(vec3(-1.84,.62,0));assert(B.act(S,"use",0,function()end))
local front
for ix,p in ipairs(U.items) do if p.sku=="front1" then front=ix end end
local cash,orders=d.business.cash,#d.delivery170.orders
assert(not U.buy(d,front) and d.business.cash==cash and #d.delivery170.orders==orders)
local row=U.wheelBuy500(d,"Pair_2_front1_2",nil,true)
assert(row.price==0 and row.tip:find("take both off",1,true))
assert(d.bay1000.items[looseId].wear340==8 and not c.spare.t21)
local oldWear=c.wear[2]
for j=1,5 do turn("lug2_"..j,-1) end
act("wheel2")
assert(d.bay1000.items[S.grip10].wear340==oldWear and not c.spare.t21)
S.grip10=nil
for fitted=0,2 do
 d=reload_save(legacy);S.data=d;c=d.business.car500
 c.staged.rear=5;c.owned.rear5=true
 for i=1,fitted do c.wheels[i+2]=5 end
 D.update(S);reload();D.update(S)
 assert(count()==2-fitted and d.business.cash==2000)
end
print('Mounted slicks: order, ETA, reload, carry, set down, stands, both hubs, three-stage lug turns, no rack duplicates, 3 migrations')
""")
