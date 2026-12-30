"""0.17.0 B2 deliveries: wet kit and a spare carb ship on overlapping ETAs,
land on the pallet, survive reloads while partly unpacked, carry as one box
and unpack piece by piece through the real bay interaction entry point."""
from pathlib import Path
import json
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,"items"):return t
    items=dict(t.items())
    if items and set(items)==set(range(1,len(items)+1)):return [plain(items[i+1]) for i in range(len(items))]
    return {k:plain(v) for k,v in items.items()}
vm.globals().reload_save=lambda t:vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
local V={};V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:length() return math.sqrt(self:dot(self)) end
function V:normalized() return self*(1/self:length()) end
Q=setmetatable({},{__mul=function(a,b) return b end})
function castRayStatic() return 4 end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
function look(p) eye=p+vec3(0,-.44,.86);f=(p-eye):normalized() end
shadetree_installed={model=function(s,k,m) return m end}
shadetree_spark={sound=function()end}
shadetree_business={valid=function()return true end,ensure=function(d) d.business=d.business or {};return d.business end,post700=function(d,c,n,p) c.cash=c.cash+p end}
shadetree_tune={valid=function()return true end,new=function() return {primary=68} end}
shadetree_performance={items={"bottle","plate","blue","red","line","feedT","switch"},use=function() return true end,valid=function() return true end}
""")
names="top bottom fleet shop assembly tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000 clock600 catalog900 parts120 delivery170".split()
for name in names:
    vm.globals()["shadetree_"+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf8'))
vm.execute("""
local A,B,P,D,C=shadetree_assembly,shadetree_bay1000,shadetree_parts120,shadetree_delivery170,shadetree_clock600
local d=A.new()
d.business={cash=2000,economy=true,time600={minute=1000,pace=1}}
local s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={}}
local function ok(c,n)
 local good,msg=B.act(s,c,n,function() end)
 assert(good==true,tostring(msg)..' '..c);assert(B.valid(d),'invalid after '..c..' P='..tostring(P.valid(d))..' D='..tostring(D.valid(d))..' C='..tostring(shadetree_carry1000.check(d)))
 return msg
end
local function reload() d=reload_save(d);s.data=d;assert(B.valid(d) and D.valid(d),'reload') end
local function boxes()
 local t={}
 for id,v in pairs(d.bay1000.items) do if v.box170 then t[v.box170]=id end end
 return t
end
local function units() local n=0;for id in pairs(d.bay1000.items) do if id:match('^unit_') then n=n+1 end end;return n end

-- Buying the wet kit ships it: nothing appears on the shelves.
d.performance={kit=true,lb=10,wet186={cradle=true,studs=true,low=true,top=true,harness=true}}
assert(P.reconcile(d,s))
assert(units()==0 and #d.delivery170.orders==1)
local kit=d.delivery170.orders[1]
assert(#kit.pieces==12 and kit.title=='Wet plate kit' and kit.at==1040)
assert(P.location(d,'p5plate'):match('^Arrives in 0h 40m'),P.location(d,'p5plate'))
-- Reconcile is idempotent; the kit is not reordered.
assert(P.reconcile(d,s) and #d.delivery170.orders==1)

-- Twenty minutes later a spare carb is ordered: overlapping deliveries.
assert(C.skip(d,20/60))
assert(B.buy(d,1) and d.business.cash==2000-135)
assert(#d.delivery170.orders==2 and d.delivery170.orders[2].at==1060)
for i=1,3 do B.step(s,.016) end
assert(not next(boxes()))
reload()

-- Laptop rows show the ETA, and the skip uses the shop clock.
local rows=D.rows(d)
assert(#rows==2 and rows[1].spec:match('^ETA 0h 20m') and rows[1].action=='Skip to arrival',rows[1].spec)
assert(D.buy(d,1) and C.minutes(d)==1040)
B.step(s,.016)
local b=boxes()
assert(b[1] and not b[2],'only the kit has arrived')
local box=d.bay1000.items[b[1]]
assert(math.abs(box.z-.14)<.02 and math.abs(box.x-shadetree_delivery170.origin.x)<.8 and math.abs(box.y-shadetree_delivery170.origin.y)<.6,'box on pallet')
assert(D.rows(d)[1].spec:match('pallet'))
assert(P.location(d,'p5bottle')=='In delivery box ST-1')
assert(D.buy(d,2) and C.minutes(d)==1060)
B.step(s,.016)
b=boxes()
assert(b[1] and b[2])
local spare=d.bay1000.items[b[2]]
assert(spare.x~=box.x or spare.y~=box.y or spare.z~=box.z,'separate slots')
for i=1,60 do B.step(s,.016) end
assert(math.abs(box.z-.14)<.02,'box rests on pallet support')

-- Open the kit on the pallet and lift out two pieces, setting each down in the bay.
look(vec3(box.x,box.y,box.z+box.h))
local title,hint=D.hint(s,b[1])
assert(hint:match('Carry box') and hint:match('Open'),hint)
ok('scroll',-1)
assert(kit and d.delivery170.orders[1].open)
ok('use',0)
assert(s.grip10=='unit_p5cradle230',tostring(s.grip10))
look(vec3(-1,5,0));ok('use',0)
assert(not s.grip10 and d.bay1000.items.unit_p5cradle230)
look(vec3(box.x,box.y,box.z+box.h));ok('use',0)
assert(s.grip10=='unit_p5bottle')
look(vec3(1,5,0));ok('use',0)
assert(units()==2 and #d.delivery170.orders[1].pieces==10)
assert(P.location(d,'p5bottle')~='In delivery box ST-1')

-- Save with a partly unpacked box.
reload()
assert(#d.delivery170.orders[1].pieces==10 and d.delivery170.orders[1].open)
assert(P.reconcile(d,s) and units()==2 and #d.delivery170.orders==2)

-- Close it and carry the rest of the kit in one trip to the bay floor.
box=d.bay1000.items[b[1]]
look(vec3(box.x,box.y,box.z+box.h))
ok('scroll',1)
ok('use',0)
assert(s.grip10==b[1],'carrying the box')
look(vec3(2,3,0));ok('use',0)
assert(not s.grip10 and math.abs(box.y-3)<.5)
assert(D.rows(d)[1].spec:match('In the bay'))
reload()
box=d.bay1000.items[b[1]]
look(vec3(box.x,box.y,box.z+box.h))
ok('scroll',-1)
for i=1,10 do
 ok('use',0)
 assert(s.grip10 and s.grip10:match('^unit_p5'))
 look(vec3(-1.5+i*.3,4.6,0));ok('use',0)
 box=d.bay1000.items[b[1]]
 if box then look(vec3(box.x,box.y,box.z+box.h)) end
end
assert(units()==12 and not d.bay1000.items[b[1]] and #d.delivery170.orders==1,'empty box recycled')
assert(P.valid(d) and B.valid(d))

-- The spare carb comes out with its own record.
spare=d.bay1000.items[b[2]]
look(vec3(spare.x,spare.y,spare.z+spare.h))
ok('scroll',-1);ok('use',0)
local held=d.bay1000.items[s.grip10]
assert(held.key=='carb' and held.info.owned.condition==100)
look(vec3(0,5.5,0));ok('use',0)
assert(#d.delivery170.orders==0)
reload()

-- A refunded order leaves the manifest; legacy saves without a manifest stay valid.
-- Refund before arrival: a fresh roots kit order is dropped from the manifest.
local kit186={size=0,crank=0,upper=0,wear=0,tension=1,enrich=0,staged=1,lower=1,top=1,base=false,adapter=false,idler=false,belt=false,second=false,rail=false,scoop=false,spare=false,owned={}};kit186.owned.s1=true
d.performance.roots=kit186
assert(P.reconcile(d,s) and #d.delivery170.orders==1)
local pieces186=d.delivery170.orders[1].pieces
assert(#pieces186==10 and pieces186[1].item.key=='dual' and pieces186[1].item.info.variant==7,'the kit brings its own intake')
d.performance.roots=nil
assert(P.reconcile(d,s) and #d.delivery170.orders==1 and #pieces186==1 and B.valid(d),'only the manifold, by now an intake of its own, is left')
d.delivery170.orders={}
-- A canceled, already delivered order must not leave a clickable empty box.
d.performance.roots=kit186
assert(P.reconcile(d,s) and D.buy(d,1))
B.step(s,.016)
local heldBox=assert(d.delivery170.orders[1].box)
s.grip10=heldBox
d.performance.roots=nil
assert(P.reconcile(d,s) and #d.delivery170.orders==0 and not s.grip10 and not d.bay1000.items[heldBox])
d.delivery170=nil
assert(B.valid(d))
-- Corrupt manifests are rejected.
d.delivery170={seq=1,orders={{id=1,at=5,pieces={{sku='x',label='x',model='bad model'}}}}}
assert(not D.valid(d))
d.delivery170={seq=1,orders={{id=1,at=5,box='p999',pieces={{sku='x',label='x',model='m'}}}}}
assert(not D.valid(d))
print('delivery170 ok')
""")
