"""Project Car. Buy matched hardware, fit the parts and exercise both Lua VMs."""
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
for k in ('top','bottom','shop','assembly','fleet','dyno','engineering','business','health','tune','performance','motor700','shortblock','handling','handling700'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf8'))
vm.globals().stgPerformance=vm.execute(Path('mod/lua/vehicle/extensions/stgPerformance.lua').read_text())
vm.execute("""
local A,B,M,E,T,D,P=shadetree_assembly,shadetree_bottom,shadetree_motor700,shadetree_engineering,shadetree_tune,shadetree_dyno,stgPerformance
local H=shadetree_health
local function close(x,y) assert(math.abs(x-y)<.00001,x.." vs "..y) end
local e={torqueCurve={}}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do e.torqueCurve[750+i*250]=x end
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
local function run(d)
 local r=assert(D.pull(d))
 local _,id,factor=A.effect(d)
 local t=d.top
 local packet=assert(loadstring("return {"..T.packet(d).."}"))()
 assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,r.stroke,packet))
 for _,p in ipairs(r.points) do close(p.rpm>=r.calibration.limit and 0 or e.torqueCurve[p.rpm],p.nm) end
 close(P.tuning().limit,r.calibration.limit)
 close(P.tuning().idle,r.calibration.idle)
 if r.calibration.lope then close(P.tuning().lope,r.calibration.lope) end
 return r
end
local d=A.new()
local b=d.bottom
for j=12,17 do b.stock[j]=nil end
assert(B.valid(b) and #b.stock==17)
assert(#M.rows(d,1)==6 and #M.rows(d,2)==7 and #M.rows(d,3)==8)
local trays=shadetree_handling700
for _,id in ipairs({5,6,7}) do
 local f=A.new()
 assert(M.buy(f,id,3))
 local b=f.bottom
 f.cargo700={items={{k="crank",sku=b.wantCrank,slot=3},{k="piston",sku=b.wantPiston,rod=b.wantRod,slot=4}}}
 assert(trays.valid(f) and trays.reconcile(f)==0)
 local wrong=reload_save(f)
 wrong.cargo700.items[1].sku=b.wantPiston
 assert(not trays.valid(wrong))
 b.stock[b.wantCrank]=0
 assert(trays.reconcile(f)==1 and f.cargo700.items[1].k=="piston")
end
local account=shadetree_business.ensure(d)
account.economy=true;account.cash=0
assert(not M.buy(d,1,2) and not d.top.orders)
account.cash=7000
assert(M.buy(d,3,1) and account.cash==6721)
assert(M.buy(d,4,2) and account.cash==5671 and #account.journal==2)
assert(M.buy(d,3,2) and d.top.stock[7]==4)
assert(E.nextLabel(d.top,7)=="Pocket port iron")
for j=3,4 do assert(d.top.orders[j+1].slot==j-2) end
assert(A.valid(d) and M.valid(d))
local S={data=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,0)}
local eye=vec3(-1.98,-2.62,1.65)
local ray=(vec3(-2.51,-1.72,1)-eye):normalized()
H.new(d)
d.health.shelf.head7={{at=1,v={24,0,0,0,0,0,0,0,0,0,0,0}}}
assert(shadetree_handling.act(S,eye,ray,1))
assert(E.nextLabel(d.top,7)=="Street alloy")
assert(d.health.shelf.head7[1].at==3)
assert(shadetree_handling.act(S,eye,ray,-1))
assert(E.nextLabel(d.top,7)=="Pocket port iron")
assert(d.health.shelf.head7[1].at==1 and A.valid(d))
local broken=reload_save(d)
broken.top.orders[1].blueprint.il=500
assert(not M.valid(broken))
d.top.stock[7]=998
assert(not M.buy(d,3,2) and account.cash==4973)
d=A.new()
local stock=run(d)
shadetree_machine700={factors=function() return {power=.95,rpm=-350,compression=.2,bore=.01} end}
local cut=run(d)
close(cut.ci,stock.ci*(4.01/4)^2)
assert(cut.peakNm<stock.peakNm and cut.cr>stock.cr+.2)
assert(cut.calibration.limit==stock.calibration.limit-350)
shadetree_machine700=nil
local function assemble(j,cam,head)
 local d=A.new()
 local t=d.top
 local s=d.service
 -- Place real orders while the full donor record is still consistent.
 assert(M.buy(d,j,3))
 assert(M.buy(d,cam,1))
 local camSku=t.selected
 assert(M.buy(d,head,2))
 local headSku=t.selected
 local parts=d.bottom
 d.bottom=B.new("bare")
 local b=d.bottom
 for _,k in ipairs({"stock","wantCrank","wantRod","wantPiston","selected"}) do b[k]=parts[k] end
 s.stage="stand"
 t.cam,t.head=0,{0,0}
 t.camgear,t.crankgear,t.cover,t.seal,t.pump,t.chain,t.belt,t.balancer=false,false,false,false,false,false,false,false
 t.exhaust={false,false};s.covers={false,false};s.bolts={0,0,0,0,0,0,0,0}
 d.loc.iron=8
 for i=1,16 do
  s.lifters[i],s.rods[i],s.rockers[i]=false,false,false
  t.bolt[i],t.valve[i],t.spring[i]=0,false,false
 end

 if B.cranks[b.wantCrank]>3.51 then
  assert(not B.act(d,"crank",0))
  assert(B.machine(d,3))
 end
 if B.crowns[b.wantPiston][1]>4 then assert(B.machine(d,2)) end
 assert(B.act(d,"crank",0))
 for i=1,5 do assert(B.act(d,"main"..i,0)) end
 for i=1,10 do for k=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
 for i=1,8 do assert(B.act(d,"piston"..i,0));assert(B.act(d,"rodCap"..i,0)) end
 for i=1,16 do for k=1,3 do assert(B.act(d,"rodBolt"..i,1)) end end
 assert(B.machine(d,5))
 for _,k in ipairs({"pump","pickup","filter","frontSeal","rearSeal","flywheel","panSeal","pan"}) do assert(B.act(d,k,0)) end
 for i=1,8 do for k=1,3 do assert(B.act(d,"panBolt"..i,1)) end end
 b.oil=5;b.coolant=100
 assert(B.valid(b))
 t.selected=camSku
 assert(shadetree_top.act(d,"cam",0))
 t.selected=headSku
 assert(shadetree_top.act(d,"head1",0))
 assert(shadetree_top.act(d,"head2",0))
 local fresh=A.new()
 fresh.top.cam,fresh.top.head,fresh.top.orders=t.cam,t.head,t.orders
 fresh.bottom=b
 d=reload_save(fresh)
 if j~=1 then d.loc.carb=6;d.loc.quad=0;d.loc.iron=8;d.loc.dual=0 end
 assert(M.valid(d) and E.valid(d) and B.valid(d.bottom) and A.valid(d))
 local p=E.report(d)
 assert(p.clearanceIn>0 and p.clearanceEx>0 and p.runner and p.catalogCam)
 assert(T.baseline(d))
 local r=run(d)
 print(M.rows(d,3)[j].name,math.floor(r.ci+.5),string.format("%.2f:1 / %.1f Nm / %.1f hp / %.0f rpm float",r.cr,r.peakNm,r.peakHP,p.floatRPM))
 return d,r
end
local result={}
for j,x in ipairs({{1,1,353},{3,4,353},{4,4,353},{3,5,383},{4,5,408},{4,4,327},{6,7,408},{5,6,383}}) do
 local d,r=assemble(j,x[1],x[2])
 assert(math.floor(r.ci+.5)==x[3])
 result[j]=r
end
assert(result[5].peakNm>result[6].peakNm)
assert(result[7].cr<result[5].cr)
assert(result[8].calibration.lope>result[7].calibration.lope)
assert(result[8].points[5].nm<result[4].points[5].nm and result[8].peakHP>result[4].peakHP)
local d,r=assemble(2,3,4)
local alternate=A.new()
assert(M.buy(alternate,2,2))
local head=alternate.top.orders[1]
head.at="head2";head.slot=nil
d.top.orders[3]=head;d.top.head[2]=head.sku-5
assert(A.valid(d) and H.diagnostic(d,1).psi>H.diagnostic(d,7).psi)
d.performance=shadetree_performance.new()
d.performance.fitted.rocker=3
d.bottom.angle=421
local valve,push=shadetree_shortblock.lift(d,1)
assert(push>0);close(valve,push*1.7)
d.service.rods[1]=false
local stopped,still=shadetree_shortblock.lift(d,1)
assert(stopped==0 and still==push)
print("PASS orders, 8 rotating builds, geometry, idle, pushrod travel, machine factors and vehicle curve parity")
""")
