"""Bare block, complete rebuilds, kit compatibility and service tests."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
lua.globals().B=lua.execute(Path("mod/lua/ge/extensions/shadetree/bottom.lua").read_text())
lua.execute("""
local function clone(v)
 if type(v)~="table" then return v end
 local t={}
 for k,x in pairs(v) do t[k]=clone(x) end
 return t
end
local function equal(t,c)
 if type(t)~="table" then return t==c end
 for k,v in pairs(t) do if not equal(v,c[k]) then return false end end
 for k,v in pairs(c) do if not equal(v,t[k]) then return false end end
 return true
end
local d={service={stage="stand"},top={head={0,0},cam=0,cover=false,crankgear=false}}
local n=0
local function act(key,delta,expected)
 local before=clone(d)
 local ok,msg=B.act(d,key,delta or 0)
 assert(ok==(expected~=false) and B.valid(d.bottom),key.." "..msg)
 if not ok then assert(equal(before,d),key) end
 n=n+1
end
local function bolts(k,count,dir)
 for i=1,count do
  for level=1,3 do act(k..i,dir) end
  act(k..i,dir,false)
 end
end
local function parts(k,count)
 for i=1,count do act(k..i) end
end
local function strip()
 local b=d.bottom
 act('pan',0,false)
 act('panSeal',0,false)
 act('pump',0,false)
 bolts('panBolt',8,-1)
 act('pan')
 assert(b.oil==0)
 act('oil',0,false)
 act('panSeal')
 act('pump',0,false);act('pickup');act('pump');act('filter')
 act('rearSeal',0,false)
 act('flywheel');act('rearSeal')
 d.top.cover=true;act('frontSeal',0,false);d.top.cover=false;act('frontSeal')
 act('crank',0,false)
 act('mainBolt1',-1,false)
 act('rodCap1',0,false)
 bolts('rodBolt',16,-1)
 act('piston1',0,false)
 parts('rodCap',8)
 d.top.head[1]=1;act('piston1',0,false);d.top.head[1]=0
 parts('piston',8)
 act('main1',0,false)
 bolts('mainBolt',10,-1)
 parts('main',5)
 d.top.crankgear=true;act('crank',0,false);d.top.crankgear=false
 act('crank');act('turn',1,false)
 assert(B.fault(b))
end
local function build()
 local b=d.bottom
 act('crank');act('piston1',0,false)
 parts('main',5);bolts('mainBolt',10,1)
 parts('piston',8);parts('rodCap',8)
 bolts('rodBolt',16,1)
 assert(B.machine(d,5) and b.balanced)
 act('rearSeal');act('flywheel');act('frontSeal');act('filter')
 act('pickup',0,false);act('pump');act('pickup')
 act('pan',0,false);act('panSeal');act('pan')
 bolts('panBolt',8,1)
 act('oil');act('coolant',-1);act('coolant',0,false);assert(b.oil==5 and b.coolant==0)
 assert(not B.fault(b))
 local a=b.angle
 for i=1,48 do act('turn',1) end
 assert(b.angle==a)
end
for _,style in ipairs({"stock","383"}) do
 d.bottom=B.new(style)
 local b=d.bottom
 assert(B.valid(b) and not B.fault(b))
 local spec=B.spec(b,style=="stock" and 76 or 64)
 assert(math.abs(spec.ci-(style=="stock" and 352.864 or 382.667))<.001)
 assert(math.abs(spec.cr-(style=="stock" and 8.564 or 10.374))<.001)
 assert(math.abs(spec.deckGap-.02)<1e-9)
 assert(math.abs(spec.clearance-.059)<1e-9)
 for i=2,4 do assert(not B.machine(d,i)) end
 strip()
 assert(b.stock[b.selected]==1)
 build()
 assert(b.stock[b.selected]==0)
 b.wear=100;assert(B.fault(b));assert(not B.machine(d,6));strip();assert(B.machine(d,6));assert(b.wear==0)
end
d.bottom=B.new("bare")
assert(B.valid(d.bottom))
act("crank",0,false)
assert(B.buy(d,2));act("crank",0,false)
for i=1,4 do assert(B.machine(d,i));if i>1 then assert(not B.machine(d,i)) end end
build()
strip()
assert(B.buy(d,6))
act("crank");parts('main',5);bolts('mainBolt',10,1)
act("piston1",0,false)
assert(B.buy(d,7));act("piston1",0,false)
assert(B.buy(d,10));act("piston1");assert(B.select(d,2))
act("piston2",0,false)
act("piston1")
for i=1,#B.products do assert(B.buy(d,i) and B.valid(d.bottom)) end
for _,key in ipairs({"piston0","rodCap9","rodBolt17","mainBolt11","main6","panBolt9","main01","junk"}) do act(key,0,false) end
for k,v in pairs(B.new()) do
 local x=B.new()
 x[k]=nil
 assert(not B.valid(x),k)
 if type(v)=="table" then
  x=B.new()
  x[k][1]=-1
  assert(not B.valid(x),k)
 end
end
print('PASS',n,'bottom-end actions, stock and stroker rebuilds, kits, services and invalid records')
""")
