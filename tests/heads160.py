"""0.16.0 head builds: heads160 joined to heads1000, top.lua and tune.lua. Old saves,
quick assembly on the bench and the car, spring packs, rocker hardware, float and power
tradeoffs, assembled and bare casting choice, save round trip and corrupt records.
Then reruns the 0.10 head suites unchanged. Run from the project root."""
import json
import runpy
from pathlib import Path
from lupa.lua51 import LuaRuntime

root=Path("mod/lua/ge/extensions/shadetree")
def src(name): return (root/(name+".lua")).read_text(encoding="utf-8-sig")
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}

lua=LuaRuntime()
g=lua.globals()
g.reload_save=lambda t: lua.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
g.shadetree_heads1000=lua.execute(src("heads1000"))
g.heads160=lua.execute(src("heads160"))
g.T=lua.execute(src("top"))
g.Tu=lua.execute(src("tune"))
lua.execute("""
local H,X=shadetree_heads1000,heads160
local posted=0
shadetree_business={ensure=function(d) d.biz=d.biz or {economy=true,cash=2000} return d.biz end,
 post700=function(d,b,name,amount) b.cash=b.cash+amount;posted=posted+1 end}
shadetree_engineering={report=function(d) return {floatRPM=5600,custom=false,flow=240,clearanceIn=.1,clearanceEx=.1} end,
 trim=function(p,x) return 0 end}
shadetree_dyno={spec=function(d) return {ci=353,cr=8.5,rpm=0} end}
shadetree_assembly={installed=function(d) return "quad" end}
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local function stand()
 return {top=T.new(),loc={iron=1,dual=1},service={stage="stand",index=0,rods=fill(16,false),rockers=fill(16,false),
  lifters=fill(16,false),covers={false,false},links={}},owned={quad={jet=2}},bottom={stroke=3.51,rod=5.7,crank=true},spark={timing=10}}
end
local function loosen(d,b) for i=b*8-7,b*8 do d.top.bolt[i]=0 end d.top.exhaust[b]=false end
local function near(a,b) return math.abs(a-b)<1e-9 end
local ok,msg

-- Without heads160 loaded nothing changes: six rows, no trim.
local d=stand()
assert(#H.rows(d)==6 and H.float(d)==0 and H.trim(d,5000)==0 and d.heads1000==nil)

-- Loaded, an old save still reads the same and keeps single toggles on the car.
shadetree_heads160=X
assert(H.valid(d) and #H.rows(d)==17 and H.float(d)==0 and H.trim(d,5000)==0 and d.heads1000==nil)
assert(H.label(d,1)=="Head 1 fitted   /   Factory iron   /   stock springs",H.label(d,1))
assert(H.rows(d)[7].name=="Quick assembly" and H.rows(d)[7].value=="Off" and H.rows(d)[7].price==nil)
assert(H.rows(d)[8].name=="Economy spring pack  /  bench 1" and H.rows(d)[8].price==79)
assert(H.rows(d)[17].name=="Bench casting  /  bench 2" and H.rows(d)[17].action=="Swap")
ok,msg=T.act(d,"spring1",0)
assert(ok and msg=="Spring 1 removed" and d.top.spring[2],msg)
assert(T.act(d,"spring1",0) and d.heads1000==nil)

-- Quick assembly is a free toggle.
ok,msg=H.buy(d,7)
assert(ok and d.heads1000.quick==true and msg:find("Quick assembly on"),msg)
assert(H.rows(d)[7].value=="On" and d.biz==nil and posted==0)

-- On the car: one E per row, every rocker on the bank off.
d.service.rockers[3]=true
ok,msg=T.act(d,"spring1",0)
assert(not ok and msg=="Remove rocker 3 first",msg)
d.service.rockers[3]=false
ok,msg=T.act(d,"spring1",0)
assert(ok and msg=="Bank 1   8 springs removed",msg)
for i=1,8 do assert(d.top.valve[i] and not d.top.spring[i]) end
assert(d.top.spring[9] and T.valid(d.top))
ok,msg=T.act(d,"valve2",0)
assert(ok and msg=="Bank 1   8 valves removed",msg)
ok,msg=T.act(d,"valve5",0)
assert(ok and msg=="Bank 1   8 valves fitted",msg)
ok,msg=T.act(d,"spring5",0)
assert(ok and msg=="Bank 1   8 springs fitted",msg)
assert(T.valid(d.top))
for i=1,16 do assert(d.top.valve[i] and d.top.spring[i]) end

-- On the bench: the whole spring row comes off in one press.
loosen(d,1)
assert(T.act(d,"head1",0) and d.heads1000.bench1.sku==6)
ok,msg=H.turn(d,1,4,"valve")
assert(not ok and msg=="Remove the springs on bench 1 first",msg)
ok,msg=H.turn(d,1,4,"spring")
assert(ok and msg=="Bench 1   8 springs + retainers removed",msg)
assert(H.label(d,1):find("quick assembly") and H.label(d,1):find("springs 0/8 stock"))

-- Race springs need screw-in studs first. Each purchase charges once.
ok,msg=H.buy(d,10)
assert(not ok and msg=="Race springs need screw-in studs on bench 1",msg)
assert(H.buy(d,12) and d.biz.cash==2000-149 and d.heads1000.bench1.rocker==2)
ok,msg=H.buy(d,12)
assert(not ok and msg:find("already"),msg)
ok,msg=H.buy(d,10)
assert(ok and msg=="Race springs on bench 1   /   fit them by hand",msg)
assert(d.biz.cash==2000-149-259 and d.heads1000.bench1.pack==4 and not d.heads1000.bench1.perf)
ok,msg=H.buy(d,10)
assert(not ok and msg:find("already"),msg)
assert(H.label(d,1):find("race") and H.label(d,1):find("roller tip rockers"))

-- Paid upgrades keep the casting on the bench.
ok,msg=H.buy(d,16)
assert(not ok and msg:find("upgraded"),msg)
ok,msg=H.turn(d,1,nil,"load")
assert(not ok and msg:find("upgraded"),msg)

-- Fit the pack in one press, then fit the head with its hardware.
ok,msg=H.turn(d,1,1,"spring")
assert(ok and msg:find("8 springs") and msg:find("ready to fit"),msg)
ok,msg=T.act(d,"head1",0)
assert(ok and msg=="Assembled head fitted",msg)
assert(d.heads1000.pack1==4 and d.heads1000.rocker1==2 and d.heads1000.bench1==nil and d.top.stock[6]==0)
assert(H.label(d,1):find("race springs") and H.valid(d) and T.valid(d.top))
ok,msg=T.act(d,"spring1",0)
assert(not ok and msg=="Pull head 1 to service race springs",msg)

-- One bank alone gains nothing above the stock bank.
assert(H.float(d)==0)
assert(near(H.trim(d,2400),-.004) and near(H.trim(d,5300),-.001))

-- Bank 2: 1.60 roller arms and race springs.
loosen(d,2)
assert(T.act(d,"head2",0) and d.heads1000.bench2.sku==6)
assert(H.turn(d,2,8,"spring"))
assert(H.buy(d,15) and H.buy(d,11))
assert(H.turn(d,2,8,"spring") and H.ready(d,2))
assert(T.act(d,"head2",0) and d.heads1000.pack2==4 and d.heads1000.rocker2==3)
assert(d.biz.cash==2000-149-259-289-259 and posted==4)

-- Float follows the weaker bank, power averages the two.
assert(H.float(d)==550)
assert(near(H.trim(d,2400),-.009) and near(H.trim(d,5300),.007) and near(H.trim(d,1000),-.009))
assert(Tu.report(d).floatRPM==6150)
-- Catalog rocker rails replace the bench arms.
d.performance={fitted={rocker=2,spring=1}}
assert(H.float(d)==750)
d.performance=nil

-- 0.10 performance springs keep exactly their bonus with heads160 loaded.
local e=stand()
e.heads1000={perf1=true,perf2=true}
assert(H.float(e)==400 and H.trim(e,5000)==0 and Tu.report(e).floatRPM==6000)
e.heads1000={perf1=true}
assert(H.float(e)==0)
-- Economy springs trade float for friction.
e.heads1000={pack1=2,pack2=2}
assert(H.valid(e) and H.float(e)==-350 and near(H.trim(e,3000),.005))

-- A removed head carries its hardware back to the bench.
loosen(d,1)
assert(T.act(d,"head1",0))
local B=d.heads1000.bench1
assert(B.pack==4 and B.rocker==2 and B.spring[1] and d.heads1000.pack1==nil and d.heads1000.rocker1==nil)
assert(H.float(d)==0 and H.trim(d,5000)==0)

-- Save round trip.
local r=reload_save(d)
assert(H.valid(r) and T.valid(r.top) and r.heads1000.quick==true and r.heads1000.bench1.pack==4 and r.heads1000.rocker2==3)
assert(H.ready(r,1) and H.label(r,1):find("race"))

-- Quick off restores single toggles.
ok,msg=H.buy(d,7)
assert(ok and d.heads1000.quick==nil and msg:find("off"),msg)
ok,msg=H.turn(d,1,1,"spring")
assert(ok and msg=="Bench 1 spring + retainer 1 removed",msg)

-- Assembled or bare: cycle the bench casting through the rack.
local f=stand()
loosen(f,1);loosen(f,2)
f.top.head={0,0};f.top.valve,f.top.spring=fill(16,false),fill(16,false)
f.top.stock[7]=1;f.top.stock[10]=1;f.top.selected=7
assert(T.valid(f.top) and H.sku(f,1)==7)
ok,msg=H.buy(f,16)
assert(ok and f.heads1000.bench1.sku==10 and msg:find("Street alloy, bare casting") and msg:find("valves 0/8"),msg)
assert(H.sku(f,2)==7 and H.has(f,2,1,"spring"))
ok,msg=H.buy(f,16)
assert(ok and f.heads1000.bench1.sku==7 and not msg:find("bare"),msg)
assert(H.has(f,1,1,"spring") and H.sku(f,2)==10)
ok,msg=H.buy(f,17)
assert(not ok and msg=="No other head on the rack",msg)
assert(f.biz==nil)

-- A bare head builds in two presses instead of sixteen.
assert(H.buy(f,7))
ok,msg=H.turn(f,2,3,"spring")
assert(not ok and msg=="Fit valve 3 first",msg)
ok,msg=H.turn(f,2,3,"valve")
assert(ok and msg=="Bench 2   8 valves fitted",msg)
ok,msg=H.turn(f,2,3,"spring")
assert(ok and msg:find("ready to fit") and H.ready(f,2),msg)
assert(f.heads1000.bench2.sku==10)
ok,msg=T.act(f,"head2",0)
assert(ok and msg=="Assembled head fitted" and f.top.head[2]==2 and f.top.stock[10]==0,msg)

-- Corrupt 0.16 fields are rejected, valid ones accepted.
local full=fill(8,true)
for _,bad in ipairs({{quick="yes"},{quick=false},{pack1=3},{pack1=5},{pack1=1},{perf1=true,pack1=2},{pack2=4},
 {rocker1=1},{rocker2=4},{bench1={sku=6,valve=full,spring=full,pack=4}},
 {bench1={sku=6,valve=full,spring=full,perf=true,pack=2}},{bench1={sku=6,valve=full,spring=full,rocker=7}}}) do
 local x=stand();x.heads1000=bad
 assert(not H.valid(x))
 assert(not H.buy(x,7) and not H.turn(x,1,1,"valve") and H.float(x)==0 and H.trim(x,5000)==0)
end
local ok16=stand();ok16.heads1000={pack2=4,rocker2=2,rocker1=3,quick=true}
assert(H.valid(ok16))
assert(not H.valid({top=T.new(),rack={{top=T.new(),heads1000={pack1=9}}}}))
assert(posted==4)
""")
print("heads160 ok")

# 0.10 suites load heads1000 without heads160 and must still pass.
for name in ("heads1000","joinheads1000","benchshop1000","fixtures1000"):
    runpy.run_path(str(Path("tests")/(name+".py")),run_name="__main__")
print("heads160 legacy suites ok")
