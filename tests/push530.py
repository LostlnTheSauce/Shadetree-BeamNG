"""Real stand, delivery, target and handback functions. Does not access a save."""
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np
for label in ['pushLoose530','pushBentLoose530','pushBent530']:
    tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+label+'.dae')
    xyz=np.fromstring(tree.find('.//{*}float_array').text,sep=' ').reshape(-1,3)
    assert abs(np.ptp(xyz[:,1 if 'Loose' in label else 2])-.224414408)<.00001
    assert (xyz[:,0].max()>.011)==('Bent' in label)
    if 'Loose' not in label:
        assert xyz[xyz[:,2]>.052,0].max()<.0042
print('PASS pushrod crown, end centers and guide clearance')
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
for name in 'bay1000 shortblock service'.split():
    vm.globals().extensions=vm.table()
    vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text(encoding='utf8'),name=name)
vm.globals().extensions=None
fixture=Path("tests/ana510.lua").read_text(encoding="utf8")
helpers=fixture[fixture.index("local S={data=x"):fixture.index("-- The stand uses")].replace("setScale=function()","delete=function()end,setScale=function()")
pre=fixture.split("local d=A.new()")[0]
vm.execute(pre+"""
local U,R,J=shadetree_service,shadetree_parts.repair510,require("stgStand530")
local function make(key,cap)
 local d=A.new()
 B.prepare(d)
 C.rows(d,4)
 local b=d.business
 b.economy,b.rep500,b.cash,b.mode=true,cap*50,500,1
 local c=b.career500
 c.seed=6245616
 local id
 for n=4,500,3 do
  local j=C.job(d,n,1,cap,true)
  if j.keys[1]==key and j.extra==0 then id=n;break end
 end
 assert(id,key)
 c.offers[1].n,c.offers[1].cap,c.offers[1].wear530=id,cap,true
 for i,r in ipairs(C.rows(d,4)) do
  if r.action=="Accept job" then assert(C.buy(d,i,4));break end
 end
 local x=assert(K.project(d))
 local jr=assert(C.bench290(x))
 assert(jr.wear530 and #jr.base==116 and J.key(jr.fix[1])==key and jr.extra==0)
 assert(jr.base[jr.fix[1]]>=72 and C.valid(d))
 return d,x,jr
end
local function deliver(d)
 for i,r in ipairs(C.rows(d,4)) do
  if r.action=="Deliver" then return C.buy(d,i,4) end
 end
 return false
end
for k,tier in pairs{pushrod=0,lidseal=0,waterpump=1,frontseal=1,timingseal=1,panseal=1,conrod=2} do
 local d,x,jr=make(k,tier)
 local slot=jr.fix[1]
 d=reload_save(d)
 assert(C.valid(d) and A.valid(d) and not deliver(d),k)
 x=assert(K.project(d))
 assert(J.read(x,slot)==jr.base[slot])
 J.seed(x,slot,0)
 assert(K.commit(d,x))
 if k=="pushrod" then
  local y=assert(K.project(d))
  J.seed(y,slot==95 and 80 or slot+1,90)
  assert(K.commit(d,y) and not deliver(d),"moving the fault paid")
  J.seed(y,slot==95 and 80 or slot+1,0)
  assert(K.commit(d,y))
 end
 local ok,msg=deliver(d)
 assert(ok,k.." "..tostring(msg))
 assert(#d.rack==0 and not deliver(d))
end
print("PASS seven new ticket types, save, refusal, misplaced rod, single payout after repair")
local d,x,jr=make("pushrod",0)
local i=jr.fix[1]-79
local bank=i<=8 and 1 or 2
local z=math.ceil(i/2)
local oldpsi=H.diagnostic(x,z)
local initial=H.factor(x)
local mate=i%2==0 and i-1 or i+1
local function peak(j)
 local high=0
 for deg=0,705,15 do high=math.max(high,(shadetree_shortblock.lift(x,j,deg))) end
 return high
end
local before=peak(i)
assert(before<peak(mate)*.8 and R.pushWear(x,mate)==0)
"""+helpers+"""
local function receive(sku)
 local paid=x.business.cash
 for _,r in ipairs(L.market(x)) do
  if r.repair510 and r.slot==sku then assert(L.order(x,r));break end
 end
 assert(x.business.cash==paid-(sku==12 and 15 or 14))
 checkpoint("Order placed")
 assert(shadetree_clock600.skip(x,V.minutes/60))
 assert(V.update(S))
 local o=x.delivery170.orders[1]
 assert(o and V.act(S,o.box,"scroll",-1) and V.act(S,o.box,"use",0))
 assert(x.bay1000.items[S.grip10].repair510.sku==sku)
end
local function cover(open)
 if not open then refit("service","cover"..bank) end
 for b=bank*4-3,bank*4 do turn("bolt"..b,open and -1 or 1) end
 if open then return remove("service","cover"..bank) end
end
cover(true)
turn("rocker"..i,-1)
remove("service","rocker"..i)
local rod=remove("service","rod"..i)
assert(rod.model=="pushLoose530" and rod.repair510.w==jr.base[jr.fix[1]])
local tag=rod.repair510.tag
checkpoint("Rod on surface")
rod=x.bay1000.items[loose["rod"..i]]
assert(rod.sleep and rod.repair510.tag==tag)
eye=S.rot*vec3(rod.x,rod.y,rod.z+.8)
f=vec3(0,0,-1)
local label,help=B.hint(S,function()end)
assert(label and help:find("Roll"),tostring(help))
local low,high=100,-100
for n=1,21 do
 assert(use(1))
 local V=require("stgWear510")
 local id=loose["rod"..i]
 assert(V.loose(S,id,rod,vec3(0,0,.004),quatFromEuler(0,0,0),{},function(_,model,p,q)
   assert(model=="pushBentLoose530" and p.z>=.00399 and math.abs(p.x)<.013)
   low=math.min(low,p.z);high=math.max(high,p.z)
 end))
end
assert(high-low>.0065)
refit("service","rod"..i)
assert(R.pushWear(x,i)>70 and peak(i)==0) -- rocker still off
rod=remove("service","rod"..i)
assert(rod.repair510.tag==tag)
receive(12)
hit("service","rod"..i)
assert(not S.grip10 and R.pushWear(x,i)==0)
refit("service","rocker"..i)
turn("rocker"..i,1)
cover(false)
checkpoint("New rod, old rocker")
local after=peak(i)
assert(after>before and H.factor(x)>initial)
local newpsi=H.diagnostic(x,z)
assert(newpsi.psi>oldpsi.psi and newpsi.percent==oldpsi.percent)
local retained=assert(x.bay1000.items[loose["rod"..i]])
assert(retained.repair510.tag==tag and retained.repair510.w>70)
assert(deliver(d))
local old
for _,obj in pairs(d.bay1000.items) do
 if obj.repair510 and obj.repair510.tag==tag then old=obj.repair510.w end
end
assert(old==retained.repair510.w,"worn pushrod missing or repaired on hand-back")
print("PASS rocker loss, physical takeoff and roll, refit, paid delivery, compression",oldpsi.psi,newpsi.psi)
d,x,jr=make("lidseal",0)
bank=jr.fix[1]-112
S.data,S.primary1000,S.grip10=x,d,nil
B.prepare(x)
loose={}
cover(true)
local function lookCover()
 local lid=x.bay1000.items[loose["cover"..bank]]
 eye=S.rot*vec3(lid.x,lid.y,lid.z+1.2)
 f=vec3(0,0,-1)
end
local function checkSeal(model)
 local found=false
 local function add(id,k)
  if k==model then found=true end
  spawn(id)
 end
 local function pos(id,p,q)
  move(id,p,q)
  if id:find("^cool550_cool550Cover") then
   assert((q*vec3(0,0,1)).z<-.97,"lip against the floor")
  end
 end
 B.position(S,add,pos)
 assert(found,"no visible gasket "..model)
end
lookCover()
checkSeal("cool550CoverTorn")
local _,cue=B.hint(S,function()end)
assert(cue and cue:find("Peel"),tostring(cue))
assert(not use(1) and not S.grip10)
assert(use(-1))
local peeled=assert(S.grip10)
checkSeal("cool550CoverTorn")
local old=x.bay1000.items[peeled].repair510
assert(old.sku==20 and old.w==jr.base[jr.fix[1]] and R.owner090(x,{repair510=old})==x.serial)
assert(not shadetree_systems.cool550.peel141(S,x.bay1000.items[loose["cover"..bank]],true))
-- Anything in the hand can be set down and picked back up.
eye=S.rot*vec3(.5,1.7,1.25)
assert(use() and not S.grip10)
checkpoint("Peeled lid, old gasket")
cover(false)
checkpoint("Bare lid on engine")
assert(not shadetree_systems.cool550.seated141(x,"cover"..bank))
assert(not deliver(d),"approved a bare cover")
assert(x.bay1000.items[peeled].repair510.tag==old.tag)
cover(true)
checkpoint("Bare lid removed")
local takeoff=x.bay1000.items[peeled]
assert(takeoff and takeoff.repair510.tag==old.tag)
eye=S.rot*vec3(takeoff.x,takeoff.y,takeoff.z+1)
assert(use() and S.grip10==peeled)
lookCover()
assert(use() and not S.grip10 and J.read(x,jr.fix[1])==old.w)
assert(use(-1))
assert(x.bay1000.items[S.grip10].repair510.tag==old.tag)
eye=S.rot*vec3(.5,1.7,1.25)
assert(use() and not S.grip10)
receive(20)
local lid=x.bay1000.items[loose["cover"..bank]]
eye=S.rot*vec3(lid.x,lid.y,lid.z+1.2)
f=vec3(0,0,-1)
assert(use())
assert(not S.grip10 and J.read(x,jr.fix[1])==0)
cover(false)
checkpoint("New lid seal")
assert(deliver(d))
assert(not deliver(d))
local kept=0
for _,obj in pairs(d.bay1000.items) do
 if obj.repair510 and obj.repair510.tag==old.tag then
  assert(obj.repair510.w==old.w and not R.owner090(d,obj))
  kept=kept+1
 end
end
assert(kept==1,"worn gasket lost or copied")
print("PASS customer cover gasket on removed cover and single payout")
for _,k in ipairs{"pushrod","lidseal","waterpump","frontseal","timingseal","panseal","conrod"} do
 local d=A.new()
 C.rows(d,5)
 local b=d.business
 b.economy,b.rep500,b.cash=true,15,20000
 local c=b.career500
 c.seed=6245616
 for n=4,1000,3 do
  local a=C.listing(d,n,1,true)
  if a.faults[1] and a.faults[1].key==k then
   c.ads[1].n=n
   c.ads[1].wear530=true
   local p=C.rows(d,5)[2].price
   assert(C.buy(d,2,5))
   d=reload_save(d)
   assert(A.valid(d) and C.valid(d))
   local e=d.rack[1]
   local f=a.faults[1]
   local s=J.id(k,f.cyl,n)
   assert(e and J.read(e,s)==f.sev and e.yardPrice==p)
   break
  end
 end
 assert(#d.rack==1,"no ad: "..k)
end
print("PASS used engine listings retain all seven failure modes through purchase and save")
local y=A.new()
H.new(y)
y.health.damage[51]=58
y.performance=shadetree_performance.new()
local status=shadetree_performance.status
local float=1
shadetree_performance.status=function() return {float=float} end
for n=1,25 do assert(not U.stress530(y,7200,.125)) end
assert(not U.stress530(y,2500,.125))
float=.55
for n=1,100 do assert(not U.stress530(y,6200,.125)) end
float=1
for n=1,27 do assert(not U.stress530(y,7200,.125)) end
assert(U.stress530(y,7200,.125))
assert(R.pushWear(y,5)>43 and R.pushWear(y,6)==0)
shadetree_performance.status=status
assert(A.valid(reload_save(y)))
print("PASS sustained valve float causes wear at weakest spring, overrun recovery, persistence")
""",name="push530")
