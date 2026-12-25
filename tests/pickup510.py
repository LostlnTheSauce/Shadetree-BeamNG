"""Counter and bed integration, real game vector math and JSON save round trips.
Run in the Shadetree root with Lupa installed. No live profile needed.
"""
from pathlib import Path
base=Path("tests/town290.py").read_text()
bootstrap,scenario=base.split('vm.execute("""\nlocal W,',1)
exec(bootstrap)
vm.globals().shadetree_stand1000=vm.execute((folder/'stand1000.lua').read_text())
vm.globals().T=vm.execute(Path('mod/lua/common/shadetreeRecovery390.lua').read_text())
vm.execute("local W,"+scenario.split("local function aim(i)")[0]+"""
walking=true
local C,P,H=shadetree_clock600,shadetree_parts,shadetree_stand1000
local home=vec3(0,0,0)
local shelf=store+vec3(2.56,-.30,.30)
local function atCounter()
 point(shelf,vec3(.1,-1.4,1.28))
 return read()
end
function deepcopy(value)
 if type(value)~='table' then return value end
 local out={}
 for k,v in pairs(value) do out[k]=deepcopy(v) end
 return out
end
local truck={pos=store+vec3(3,-5,0),speed=0}
function truck:getID() return 77 end
function truck:getVelocity() return vec3(0,self.speed,0) end
function truck:getPosition() return self.pos end
function truck:getDirectionVectorUp() return vec3(0,0,1) end
function truck:getNodePosition(k) return vec3(0,k<3 and 1 or -1,1) end
core_vehicle_manager.getVehicleData=function()
 return {vdata={nodes={{name='bd1ll'},{name='bd1rr'},{name='bd5ll'},{name='bd5rr'}}}}
end
shadetree_tow700={space390=function(data,eye)return T.space(data,eye,truck)end}
local function tick(data)
 T.update({home=home},data,.016,truck)
 return T.targets()
end
local function unload(S,data,save)
 local targets=tick(data)
 point(targets.slots[1].p,vec3(0,-1.1,.82))
 local msg
 assert(T.input(S,data,0,save,function(text)msg=text end))
 return msg
end
local function reload()
 W.clear()
 d=reload_save(d)
 write()
end
-- Only paid, undelivered parcels are available. No duplicates on a missed
-- ray, cancelled transaction, repeated key, or clock advance after loading.
assert(shadetree_systems.buy(d,1))
local balance=d.business.cash
local title,msg=atCounter()
assert(title=='ALDER AUTO PARTS' and msg:find('Take to pickup'),msg)
assert(not W.useRoad(d,0,function()return false end))
assert(not D.order(d,1).hold510 and not W.carry400())
use()
assert(not W.useRoad(d,0,write),'cannot load from counter')
assert(W.input400(nil,nil,'store',1) and not W.carry400())
reload()
assert(D.order(d,1).hold510 and not D.next(d))
assert(D.status(d,'m4radiator2'):find('Held'))
assert(D.rows(d)[1].action=='Resume delivery')
assert(D.buy(d,1) and D.next(d)>0)
assert(#D.rows(d)==1 and D.rows(d)[1].canHold514 and D.rows(d)[1].action=='Skip to arrival')
assert(D.hold514(d,1) and not D.next(d))
assert(not D.hold514(d,1) and d.business.cash==balance and #D.rows(d)==1)
assert(C.skip(d,2))
D.update({data=d})
assert(not D.order(d,1).box)
atCounter()
use()
point(tick(d).bed.c,vec3(0,-1,.84))
truck.speed=1
assert(not W.useRoad(d,0,write))
truck.speed=0
assert(not W.useRoad(d,0,function()return false end))
assert(W.carry400() and not T.cargo(d) and not D.order(d,1).box)
use()
local id=D.order(d,1).box
assert(T.cargo(d) and not W.carry400() and D.status(d,'m4radiator2'):find('pickup bed'))
assert(not D.load510(d,1) and not D.counter510(d))
assert(unload(nil,d,write):find('garage'))
reload()
D.update({data=d})
assert(d.business.cash==balance and T.cargo(d) and D.order(d,1).box==id)
truck.pos=home
assert(unload(nil,d,function()return false end):find('unchanged'))
assert(T.cargo(d))
assert(unload(nil,d,write):find('pallet') and not T.cargo(d))
local s={data=d}
assert(D.act(s,id,'scroll',-1) and D.act(s,id,'use',0))
assert(s.grip10=='unit_m4radiator2' and not D.order(d,1))
assert(not D.unload510(s,d,id))
reload()
print('PASS: reserve/resume, G return, physical counter and truck loading, failed saves, one paid SKU, home pallet unloading')
-- A stand order must follow the customer engine back into the main save.
assert(shadetree_fleet.buy(d,1))
assert(H.buy(d,1))
local x=H.project(d)
B.bag120(x)
assert(P.repair510.order(x,7))
local single=D.rows(x)
assert(#single==1 and single[1].canHold514 and single[1].lines[1]=='2 × Hydraulic lifter')
assert(D.hold514(x,single[1].id))
assert(H.commit(d,x))
reload()
local o=D.counter510(d)
assert(o and o.hold510 and #o.pieces==2)
local tag=o.pieces[1].item.repair510.tag
truck.pos=store+vec3(4,-5,0)
atCounter()
use()
point(tick(d).bed.c,vec3(0,-1,.84))
use()
reload()
assert(T.cargo(d))
x=H.project(d)
assert(T.cargo(x))
local st={data=x,centre=home,primary1000=d}
truck.pos=home
assert(unload(st,x,function()return H.commit(d,x)end):find('[Ss]et down'))
assert(st.grip10 and not T.cargo(x) and not T.cargo(d))
local key=st.grip10
st.grip10=nil
assert(D.act(st,key,'scroll',-1) and D.act(st,key,'use',0))
assert(x.bay1000.items[st.grip10].repair510.tag==tag)
st.grip10=nil
assert(H.commit(d,x))
reload()
assert(#d.delivery170.orders==1 and #d.delivery170.orders[1].pieces==1)
assert(#(d.rack[1].delivery170 and d.rack[1].delivery170.orders or {})==0)
assert(not D.counter510(d))
local seen=0
for _,v in pairs(d.bay1000.items) do if v.repair510 and v.repair510.tag==tag then seen=seen+1 end end
assert(seen==1)
print('PASS: stand projection order, pickup, active grip, partial unpack, serial survives two commits and reloads')
""")
