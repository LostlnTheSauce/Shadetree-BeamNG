"""Offline garage purchases, toggle, racing awards and installed equipment checks."""
from pathlib import Path
from xml.etree import ElementTree as ET
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end})end
quatFromDir=quatFromEuler
models={}
local lights={}
scenetree={findObjectById=function(k)return lights[k]end}
function makeLamp(S,k,p,r,b,c)
 local l={p=p,r=r,b=b,c=c,setPosition=function(self,p)self.p=p end,setField=function(self,k,i,b)assert(k=='brightness');self.b=tonumber(b)end}
 assert(not lights[k])
 lights[k]=l;S.objects[k]=k
end
""")
for k in ["business","undercar","decor500","furniture140","loose1000"]:
    vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text())
vm.execute("""
local D,U,B=shadetree_decor500,shadetree_undercar,shadetree_business
local d={service={stage="vehicle"}}
assert(D.valid(d));assert(#D.rows(d)==13 and not d.business)
local b=B.ensure(d)
b.economy=true;b.cash=10
assert(not D.buy(d,1) and b.cash==10 and not b.decor500)
b.cash=2000
local S={objects={},data=d,centre=vec3(0,0,0),rot=quatFromDir()}
local positions={}
local function spawn(k,m)assert(not S.objects[k]);S.objects[k]=true;models[m]=true end
local function move(k,p,r)assert(S.objects[k] and p.x and r);positions[k]=p end
local function lamp(...)makeLamp(S,...)end
local function refresh()assert(D.valid(d) and B.valid(d));D.position(S,spawn,move,lamp) end
local function buy(k)
 local price=D.rows(d)[k].price
 local old=b.cash
 assert(D.buy(d,k))
 assert(b.cash==old-price)
 refresh()
end
refresh()
buy(2);assert(positions.decor_lane0)
for j=1,5 do buy(1);assert(b.decor500.paint==j%5) end
assert(positions.decor_paint4.z<0 and positions.decor_lane0.z==0)
buy(2);assert(positions.decor_lane0.z<0)
buy(3);buy(3)
assert(scenetree.findObjectById("decorLeft").b==0)
buy(3);assert(scenetree.findObjectById("decorRight").b>0)
buy(4)
local lampHeight=positions.decor_lamp.z
S.raise=1.6;refresh()
assert(positions.decor_lamp.z==lampHeight+1.6)
buy(4);buy(4);buy(4)
assert(scenetree.findObjectById("decorTask").b==0)
S.raise=0
assert(not D.buy(d,6));buy(5);buy(6)
assert(not D.buy(d,5))
assert(U.toggle(S));S.under.stands=true
local c=U.ensure(d)
assert(U.use(S,'wheel1',-1) and c.mask[1]==0 and c.lugs[1]==0)
assert(U.use(S,'wheel1',1) and c.mask[1]==31 and c.lugs[1]==5)
assert(U.use(S,'valve1',1));assert(U.use(S,'valve1',0))
assert(c.psi[2]==33 and c.psi[3]==32)
assert(not D.buy(d,8));buy(7);assert(not D.buy(d,9))
b.racing500={runs={{kind="drag",valid=true,win=false},{kind="lap",valid=true},{kind="drag",valid=false,win=true}},mode=1,dial=16.8,entries=3,best={}}
buy(8);buy(9)
assert(not D.buy(d,10));b.racing500.runs[1].win=true;buy(10)
assert(positions.decor_win.z>0 and not D.buy(d,10))
b.racing500=nil;refresh()
assert(D.rows(d)[10].action=="Claimed")
b.decor500.lamp=4;assert(not D.valid(d))
b.decor500.lamp=nil;b.decor500.display=nil;assert(not D.valid(d))
b.decor500.display=true;b.decor500.air=nil;assert(not D.valid(d))
b.decor500.air=true;assert(D.valid(d))
-- Check the freight shed. No static paint bands, drawers should move.
S.loft130=true
S.drawers140={0,0,0,0,0,0}
S.switched900={north155=1.25}
makeLamp(S,"north155",vec3(0,0,0),3,1.25,"")
buy(1)
assert(positions.decor_shopSkin160_1.z==0 and positions.decor_paint1.z<0)
assert(not positions.decor_face160_1_3 and not shadetree_furniture140.toggle(S,3))
assert(positions.decor_reelStand160 and positions.decor_display.z==1.55)
buy(11)
assert(D.dimmer(d)==.38 and scenetree.findObjectById("north155").b==1.25*.38)
b.dark900=true;refresh()
assert(scenetree.findObjectById("decorLeft").b==0 and scenetree.findObjectById("north155").b==0)
buy(11);b.dark900=false;refresh()
assert(D.dimmer(d)==.74 and scenetree.findObjectById("north155").b==1.25*.74)
buy(11);buy(11)
assert(D.dimmer(d)==1)
buy(12);assert(D.volume(d)==.35)
buy(12);buy(12);buy(12);assert(D.volume(d)==1)
local price=b.cash
d.bay1000={items={part={x=-1.85,y=6.97,z=.18,w=.3,l=.3,h=.29,label="Tall part"}}}
assert(not D.buy(d,13) and b.cash==price)
local items=d.bay1000.items
items.part.h=.12
buy(13)
local surfaces={}
D.supports(d,function(x,y,z,w,l,h,m)surfaces[#surfaces+1]={x=x,y=y,z=z,w=w,l=l,h=h,material=m}end)
assert(#surfaces==1 and b.cash==price-95)
assert(shadetree_loose1000.place(items,surfaces,"part",-1.85,6.97,.435,0))
assert(math.abs(items.part.z-.435)<.00001 and not D.buy(d,13))
items.part=nil
buy(13);buy(13)
assert(positions.decor_insert160_1.z==0 and positions.decor_insert160_2.z==0)
buy(13);assert(positions.decor_insert160_1.z<0 and positions.decor_insert160_2.z<0 and b.cash==price-95)
b.decor500.spares160=5;assert(not D.valid(d))
print('Garage upgrades and equipment checks passed.')
""")
for m in vm.globals().models:
    tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+m+'.dae')
    assert tree.find('.//{*}triangles') is not None,m
print("Validated",len(list(vm.globals().models)),"garage assets.")

