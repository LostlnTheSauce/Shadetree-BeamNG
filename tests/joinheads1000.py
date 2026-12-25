"""Head bench joined to top.lua and tune.lua: legacy saves, opt-in gate, perf springs and float."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

root=Path("mod/lua/ge/extensions/shadetree")
lua=LuaRuntime()
g=lua.globals()
g.shadetree_heads1000=lua.execute((root/"heads1000.lua").read_text())
g.T=lua.execute((root/"top.lua").read_text())
g.Tu=lua.execute((root/"tune.lua").read_text())
lua.execute("""
local H=shadetree_heads1000
local posted,seen=0,nil
shadetree_business={ensure=function(d) d.biz=d.biz or {economy=true,cash=1000} return d.biz end,
 post700=function(d,b,name,amount) b.cash=b.cash+amount;posted=posted+1 end}
-- Fresh table on every report, like engineering.calculate.
shadetree_engineering={report=function(d) return {floatRPM=5600,custom=false,flow=240,clearanceIn=.1,clearanceEx=.1} end,
 trim=function(p,x) seen=p.floatRPM return 0 end}
shadetree_dyno={spec=function(d) return {ci=353,cr=8.5,rpm=0} end}
shadetree_assembly={installed=function(d) return "quad" end}
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local function stand()
 return {top=T.new(),loc={iron=1,dual=1},service={stage="stand",index=0,rods=fill(16,false),rockers=fill(16,false),
  lifters=fill(16,false),covers={false,false},links={}},owned={quad={jet=2}},bottom={stroke=3.51,rod=5.7,crank=true},spark={timing=10}}
end
local function loosen(d,b) for i=b*8-7,b*8 do d.top.bolt[i]=0 end d.top.exhaust[b]=false end
local ok,msg

-- Legacy: whole heads only, bare heads fit straight on, nothing opts in.
local d=stand()
loosen(d,1)
d.top.spring[3]=false
ok,msg=T.act(d,"head1",0)
assert(not ok and msg=="Store a fully assembled or fully bare head",msg)
d.top.spring[3]=true
assert(T.act(d,"head1",0))
assert(d.top.stock[6]==1 and d.top.head[1]==0 and not d.top.valve[1] and d.heads1000==nil)
d.top.stock[9]=1;d.top.selected=9
ok,msg=T.act(d,"head1",0)
assert(ok and msg=="Bare head fitted / fit valves and springs" and d.top.head[1]==1 and d.top.stock[9]==0)
assert(T.act(d,"valve1",0) and T.act(d,"spring1",0) and d.top.spring[1])
ok,msg=T.act(d,"head1",0)
assert(not ok and msg:find("fully bare"))
assert(T.act(d,"spring1",0) and T.act(d,"valve1",0) and T.act(d,"head1",0))
assert(d.top.stock[9]==1 and d.heads1000==nil and T.valid(d.top))
assert(Tu.report(d).floatRPM==5600)

-- Opt in on the bench; the install gate now follows H.ready.
assert(H.turn(d,1,1,"valve") and d.heads1000.bench1.sku==9)
ok,msg=T.act(d,"head1",0)
assert(not ok and msg=="Fit spring 1 on bench 1",msg)
assert(d.top.head[1]==0 and d.top.stock[9]==1)
assert(H.buy(d,5) and d.biz.cash==1000-284)
ok,msg=T.act(d,"head1",0)
assert(ok and msg=="Assembled head fitted",msg)
assert(d.top.head[1]==1 and d.top.stock[9]==0 and d.heads1000.bench1==nil and d.heads1000.perf1)
for i=1,8 do assert(d.top.valve[i] and d.top.spring[i]) end
assert(T.valid(d.top) and H.valid(d))
ok,msg=T.act(d,"spring1",0)
assert(not ok and msg:find("performance springs"))

-- Stock head on bank 2 still services one valve and spring at a time.
assert(T.act(d,"spring9",0) and T.act(d,"valve9",0) and T.act(d,"valve9",0))
assert(d.top.valve[9] and not d.top.spring[9])
loosen(d,2)
ok,msg=T.act(d,"head2",0)
assert(ok and d.top.stock[9]==1 and d.heads1000.bench2.sku==9,msg)
assert(d.heads1000.bench2.valve[1] and not d.heads1000.bench2.spring[1] and d.heads1000.bench2.spring[2])
d.top.selected=6
ok,msg=T.act(d,"head2",0)
assert(not ok and msg=="Fit spring 1 on bench 2",msg)
assert(Tu.report(d).floatRPM==5600)
assert(H.buy(d,6))
assert(T.act(d,"head2",0) and d.top.head[2]==1 and d.top.stock[9]==0 and d.top.stock[6]==1)
assert(T.valid(d.top) and H.valid(d))

-- Float bonus reaches tune and the map, without stacking.
assert(H.float(d)==H.FLOAT)
assert(Tu.report(d).floatRPM==5600+H.FLOAT and Tu.report(d).floatRPM==6000)
Tu.map(d)
assert(seen==6000)

-- A performance head comes off with its springs and goes back on with them.
loosen(d,1)
assert(T.act(d,"head1",0) and d.heads1000.bench1.perf and d.heads1000.perf1==nil)
assert(Tu.report(d).floatRPM==5600)
d.top.selected=1
assert(T.act(d,"head1",0) and d.heads1000.perf1 and Tu.report(d).floatRPM==6000)

-- A legacy save with stray perf flags but no record gets no bonus.
local old=stand()
assert(Tu.report(old).floatRPM==5600)

-- Two benches cannot take the last copy of one rack head.
local e=stand()
loosen(e,1);loosen(e,2)
e.top.head={0,0};e.top.valve,e.top.spring=fill(16,false),fill(16,false)
e.top.stock[9]=1;e.top.selected=9
assert(H.turn(e,1,1,"valve"))
ok,msg=T.act(e,"head2",0)
assert(not ok and msg=="That head is on bench 1",msg)
assert(e.top.stock[9]==1 and e.top.head[2]==0)

-- Corrupt record blocks the bench path rather than fitting blind.
local c=stand()
loosen(c,1)
c.heads1000={perf2=1}
assert(T.act(c,"head1",0))
c.top.selected=6
ok,msg=T.act(c,"head1",0)
assert(not ok and msg=="Invalid head records",msg)
assert(posted==2)
""")
print("joinheads1000 ok")
