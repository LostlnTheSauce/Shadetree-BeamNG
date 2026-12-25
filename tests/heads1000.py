"""Isolated head bench: old saves, bench work, install gate, shop jobs and float."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
lua.globals().H=lua.execute(Path("mod/lua/ge/extensions/shadetree/heads1000.lua").read_text())
lua.execute("""
local posted=0
shadetree_business={ensure=function(d) d.biz=d.biz or {economy=true,cash=1000} return d.biz end,
 post700=function(d,b,name,amount) b.cash=b.cash+amount;posted=posted+1 end}
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local function top(h1,h2)
 return {head={h1,h2},valve=fill(16,true),spring=fill(16,true),stock=fill(11,0),selected=1}
end
-- Old save: no record, legacy queries stay harmless.
local d={top=top(2,2)}
assert(H.valid(d) and H.float(d)==0 and H.ready(d,1))
assert(H.has(d,1,3,"valve") and H.has(d,2,8,"spring"))
assert(H.label(d,1):find("Street alloy"))
local ok,msg=H.turn(d,1,1,"valve")
assert(not ok and msg:find("Pull head 1"))
assert(d.heads1000==nil)

-- Removal hook: head 1 comes off with valve 2 spring missing (legacy partial).
d.top.spring[2]=false
d.top.head[1]=0;d.top.stock[10]=1
H.off(d,1,10)
for i=1,8 do d.top.valve[i],d.top.spring[i]=false,false end
assert(H.valid(d) and not H.has(d,1,2,"spring") and H.has(d,1,2,"valve"))
ok,msg=H.ready(d,1)
assert(not ok and msg=="Fit spring 2 on bench 1",msg)
assert(H.pick(d,1)==nil and d.heads1000.bench1)
assert(H.turn(d,1,2,"spring"))
assert(H.ready(d,1))
ok,msg=H.turn(d,1,2,"valve")
assert(not ok and msg=="Remove spring 2 first")

-- Spring pack needs empty springs; shop performance build does it all.
ok,msg=H.buy(d,1)
assert(not ok and msg:find("Remove the springs"))
assert(H.buy(d,5))
assert(d.biz.cash==1000-284 and d.heads1000.bench1.perf)
ok,msg=H.buy(d,5)
assert(not ok)
assert(H.pick(d,1)==10 and d.heads1000.bench1==nil and d.heads1000.perf1)
d.top.head[1]=2;d.top.stock[10]=0
assert(H.float(d)==0 and H.label(d,1):find("performance"))

-- Bank 2: bare head auto-loads from the selected rack head.
d.top.head[2]=0;d.top.stock[8]=0;d.top.stock[11]=1;d.top.selected=11
d.top.stock[8]=1
H.off(d,2,8)
for i=9,16 do d.top.valve[i],d.top.spring[i]=false,false end
assert(H.ready(d,2))
d.heads1000.bench2=nil
ok,msg=H.ready(d,2)
assert(not ok and msg=="Fit valve 1 on bench 2",msg)
assert(H.label(d,2):find("Competition alloy") and H.label(d,2):find("valves 0/8"))
for s=1,8 do assert(H.turn(d,2,s,"valve")) end
assert(H.buy(d,2))
assert(H.turn(d,2,1,"spring") and d.heads1000.bench2.perf)
ok,msg=H.turn(d,2,9,"spring")
assert(not ok)
for s=2,8 do ok,msg=H.turn(d,2,s,"spring") end
assert(msg:find("ready to fit"))
assert(H.pick(d,2)==11)
d.top.head[2]=3;d.top.stock[11]=0
assert(H.float(d)==H.FLOAT)

-- Two benches cannot claim the same single rack head.
local e={top=top(0,0)}
e.top.valve,e.top.spring=fill(16,false),fill(16,false)
e.top.stock[9]=1;e.top.selected=9
assert(H.turn(e,1,1,"valve"))
ok,msg=H.turn(e,2,1,"valve")
assert(not ok and msg=="No head on the rack")
e.top.stock[6]=1
assert(H.turn(e,2,1,"spring") and e.heads1000.bench2.sku==6)
ok=H.turn(e,2,1,"load")
assert(ok and e.heads1000.bench2.sku==6,tostring(ok).." load")
e.biz={economy=true,cash=50}
ok,msg=H.buy(e,3)
assert(not ok and msg=="Insufficient cash",msg)
assert(#H.rows(e)==6 and H.rows(e)[1].price==189)

-- Corruption is rejected.
for _,bad in ipairs({{bench1=5},{perf1=1},{bench1={sku=5,valve=fill(8,true),spring=fill(8,true)}},
 {bench1={sku=6,valve=fill(7,true),spring=fill(8,true)}},{bench1={sku=6,valve=fill(8,false),spring=fill(8,true)}}}) do
 local x={top=top(1,1),heads1000=bad}
 assert(not H.valid(x))
 assert(not H.buy(x,1) and not H.turn(x,1,1,"valve") and not H.ready(x,1))
end
assert(not H.valid({top=top(1,1),rack={{top=top(1,1),heads1000={perf2="x"}}}}))
assert(posted==2)
""")
print("heads1000 ok")
