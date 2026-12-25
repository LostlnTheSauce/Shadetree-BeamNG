"""0.10.0 bench audit: head and piston benches against economy, machine700 work orders,
stale rack heads, kit switching, laptop rows and direct fixture access without a bank
or cylinder picker. Run from the project root."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
for k in ('bottom','heads1000','pistons1000','fixtures1000'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local V={}
V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,b)
 if type(a)=="number" then a,b=b,a end
 return vec3(a.x*b,a.y*b,a.z*b)
end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length() return math.sqrt(self:dot(self)) end
local Q=setmetatable({},{__mul=function(a,b) return b end})
function quatFromEuler() return Q end

local posted=0
shadetree_business={ensure=function(d) d.business=d.business or {economy=true,cash=300} return d.business end,
 post700=function(d,b,name,amount) if b.economy then b.cash=b.cash+amount end;posted=posted+1 end}
local pieces
shadetree_machine700={busy=function(d) if pieces then return true,"at the machine shop",pieces end return false end}

local B,H,P,F=shadetree_bottom,shadetree_heads1000,shadetree_pistons1000,shadetree_fixtures1000
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local d={serial=7,top={head={0,0},valve=fill(16,false),spring=fill(16,false),stock=fill(11,0),selected=6},
 bottom=B.new("bare"),service={stage="stand"}}
local t=d.top
t.stock[6]=1;t.stock[9]=1
local ok,msg

-- Benches take distinct rack heads: assembled street iron on 1, bare iron on 2.
assert(H.turn(d,1,1,"spring") and d.heads1000.bench1.sku==6)
assert(H.sku(d,1)==6 and H.sku(d,2)==9)

-- Economy: shop jobs charge through business.post700, sandbox is free.
ok,msg=H.buy(d,1);assert(not ok and msg:find("Remove the springs"),msg)
assert(H.buy(d,5) and d.business.cash==16 and d.heads1000.bench1.perf)
ok,msg=H.buy(d,6);assert(not ok and msg=="Insufficient cash",msg)
d.business.economy=false
assert(H.buy(d,6) and d.business.cash==16 and d.heads1000.bench2.perf and H.ready(d,2))
d.business.economy=true
assert(posted==2)

-- A paid performance bench cannot be swapped away by reloading the rack head.
ok,msg=H.turn(d,1,nil,"load");assert(not ok and msg:find("performance"),msg)

-- Selling the bench head drops its bench: springs never reappear on a new casting.
t.stock[6]=0
assert(H.valid(d) and d.heads1000.bench1==nil and H.sku(d,1)==nil)
t.stock[6]=1
assert(H.sku(d,1)==6 and not H.label(d,1):find("performance") and H.has(d,1,1,"spring"))
assert(not (d.heads1000.bench1 and d.heads1000.bench1.perf))

-- Heads out on a machine700 order are not on the bench.
pieces={heads=true}
ok,msg=H.turn(d,2,1,"spring");assert(not ok and msg:find("machine shop"),msg)
ok,msg=H.buy(d,4);assert(not ok and msg:find("machine shop"),msg)
ok,msg=H.ready(d,2);assert(not ok and msg:find("machine shop"),msg)
assert(H.pick(d,2)==nil and H.sku(d,2)==nil and not H.has(d,2,1,"valve") and H.label(d,2):find("machine shop"))
local S={centre=vec3(0,0,0),rot=Q,objects={},data=d}
local at,model={},{}
local function spawn(k,m) S.objects[k]=k;model[k]=m end
local function move(k,p) at[k]=p end
local function shown(k) return at[k]~=nil and at[k].z>0 end
F.position(S,spawn,move)
assert(not shown("fx_head1") and not shown("fx_head2") and not S.fixtures1000Targets.valve2_1)
pieces=nil

-- Late head assembly: bench 2 fits through the top.lua pick hook with its springs.
assert(H.ready(d,2) and H.pick(d,2)==9 and d.heads1000.perf2 and d.heads1000.bench2==nil)
t.head[2]=1;t.stock[9]=0
for i=9,16 do t.valve[i],t.spring[i]=true,true end
assert(H.float(d)==0 and H.sku(d,2)==nil and H.valid(d))

-- Pistons: rebuild kit bought through the existing bottom order, worked on the bench.
local b=d.bottom
assert(B.buy(d,1) and b.stock[5]==8 and b.stock[7]==8)
local rows=P.rows(d)
assert(rows[1].action=="Active" and rows[2].action=="Work on bench" and rows[3].action=="Kit" and rows[3].value=="Own labour")
assert(P.buy(d,2) and P.buy(d,3) and P.turn(d,1,"rod"))
rows=P.rows(d)
assert(rows[1].action=="Use kits" and rows[2].action=="Active" and rows[3].action=="Assemble" and rows[4].action=="Split")
-- Half built units cannot vanish into kit mode.
ok,msg=P.buy(d,1);assert(not ok and msg:find("cylinder 1"),msg)
assert(d.bottom.pistons1000.kit==false)

-- Rods and pistons out for balancing are not on the bench.
pieces={group=true}
ok,msg=P.turn(d,1,"bearing");assert(not ok and msg:find("machine shop"),msg)
ok,msg=P.buy(d,4);assert(not ok and msg:find("machine shop"),msg)
ok,msg=P.ready(d,2);assert(not ok and msg:find("machine shop"),msg)
assert(not P.has(d,2,"rod") and P.rows(d)[4].action=="Away")
pieces=nil

-- Fixtures: every part answers directly, no bank or cylinder picker.
d.fixtures1000={bank=2,cyl=8}
F.position(S,spawn,move)
local T=S.fixtures1000Targets
assert(T.valve1_1 and T.spring1_8 and not T.valve2_1 and T.rod1 and T.bearing1 and T.rod8 and T.piston8 and T.tagHeads and T.tagPistons)
assert(F.act(S,T.spring1_1,0) and not H.has(d,1,1,"spring") and d.fixtures1000.bank==1)
assert(F.act(S,T.spring1_1,0) and H.has(d,1,1,"spring"))
assert(F.act(S,T.bearing1,0) and d.fixtures1000.cyl==1)
assert(F.act(S,T.piston1,0) and P.ready(d,1))
assert(F.act(S,T.piston5,0) and not P.has(d,5,"piston") and d.fixtures1000.cyl==5)
assert(F.act(S,T.piston5,0) and P.ready(d,5))
ok,msg=F.act(S,T.rod3,1);assert(not ok and msg=="Use K",msg)
assert(F.act(S,T.tagPistons,1) and d.fixtures1000.cyl==6)

-- Every unit complete: kits allowed again.
assert(P.buy(d,1) and d.bottom.pistons1000.kit==true)

-- Late piston install: bank 2 head is fitted, bank 1 is open.
assert(B.act(d,"crank",0))
for i=1,5 do assert(B.act(d,"main"..i,0)) end
for i=1,10 do for k=1,3 do assert(B.act(d,"mainBolt"..i,1)) end end
ok,msg=B.act(d,"piston5",0);assert(not ok and msg:find("head"),msg)
assert(B.act(d,"piston1",0) and b.piston[1] and b.stock[5]==7)

-- Save round trip keeps every record valid.
local r=reload_save(d)
assert(H.valid(r) and P.valid(r) and F.valid(r) and r.heads1000.perf2==true and r.fixtures1000.cyl==6)
-- Old save: nothing recorded, laptop rows still clear.
local old={top={head={1,1},valve=fill(16,true),spring=fill(16,true),stock=fill(11,0),selected=1},bottom=B.new("353")}
assert(H.valid(old) and P.valid(old) and F.valid(old) and P.rows(old)[1].action=="Active" and #H.rows(old)==6)
assert(old.heads1000==nil and old.bottom.pistons1000==nil)
""")
print("benchshop1000 ok")
