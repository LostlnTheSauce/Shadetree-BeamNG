"""Machine shop: legacy saves, stripped parts, measuring, repairs to real wear, courier, refinements and dyno factors."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','machine700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,H,M,T,B=shadetree_assembly,shadetree_health,shadetree_machine700,shadetree_clock600,shadetree_business
local BOT,TOP=shadetree_bottom,shadetree_top
local d
local function check()
 assert(M.valid(d),"machine record")
 assert(BOT.valid(d.bottom) and TOP.valid(d.top) and H.valid(d.health),"engine state")
 assert(B.valid(d),"business state")
end
local function index(app,name)
 for i,r in ipairs(M.rows(d,app)) do if r.name==name then return i,r end end
 error("No row "..name)
end
local function book(app,name,expect)
 local ok,msg=M.buy(d,index(app,name),app)
 assert(ok==(expect~=false),name.." "..tostring(msg))
 check()
 return msg
end
local function work() book(3,"Work order") end

-- Older saves carry no record and must stay untouched and neutral.
local legacy=A.new()
assert(M.valid(legacy) and legacy.machine700==nil)
local f=M.factors(legacy)
assert(f.power==1 and f.compression==0 and f.rpm==0 and f.bore==0)
assert(not M.busy(legacy))
assert(#M.rows(legacy,4)==0)

d=A.new()
local b=B.ensure(d);b.economy=true;b.cash=20000
H.new(d,353,35)
d.health.damage[19]=95 -- cylinder 3 cracked into the jacket
d.health.damage[78]=85;d.health.damage[79]=30
for app=1,3 do assert(#M.rows(d,app)>0) end
local m=d.machine700
assert(m and m.seen[1]==1 and m.seen[2]==1,"fitted castings recorded")
check()
assert(book(1,"Hot tank and clean",false):find("stand"))
assert(book(2,"Strip and clean heads",false):find("heads"))

-- Strip on the stand. health.lua moves removed parts' damage onto its shelf.
local function move(key,fn)
 local tok=H.beforePart(d,key)
 fn()
 H.afterPart(d,tok)
end
local function kits(bt)
 bt.stock[1]=math.min(bt.stock[3],math.floor(bt.stock[5]/8),math.floor(bt.stock[7]/8))
 bt.stock[2]=math.min(bt.stock[4],math.floor(bt.stock[5]/8),math.floor(bt.stock[8]/8))
end
do
 local t,s,bt=d.top,d.service,d.bottom
 d.links.fuel,d.links.vacuum,d.links.throttle=false,false,false
 for k in pairs(s.links) do s.links[k]=false end
 s.mounts={0,0};s.stage="stand"
 d.loc.nut,d.loc.lid,d.loc.filter,d.loc.base,d.loc.carb,d.loc.iron=1,3,4,5,6,12
 d.loc.oldL,d.loc.oldR=13,14
 d.wing=0
 for i=1,4 do d.bolts[i]=0 end
 for i=1,8 do d.rail[i]=0 end
 for _,k in ipairs({"belt","pump","balancer","cover","seal","chain","camgear","crankgear"}) do t[k]=false end
 for i=1,16 do
  if i<=8 then s.bolts[i]=0 end
  s.rockers[i],s.rods[i],s.lifters[i],s.torque[i]=false,false,false,0
 end
 s.covers={false,false}
 t.cam=0;t.stock[1]=t.stock[1]+1
 for h=1,2 do
  move("head"..h,function()
   t.head[h],t.exhaust[h]=0,false
   for i=h*8-7,h*8 do t.valve[i],t.spring[i],t.bolt[i]=false,false,0 end
   t.stock[6]=t.stock[6]+1
  end)
 end
 bt.pan,bt.panSeal,bt.pump,bt.pickup,bt.oil,bt.coolant=false,false,false,false,0,0
 for i=1,8 do bt.panBolt[i]=0 end
 for i=1,8 do
  bt.rodCap[i]=false;bt.rodBolt[2*i-1],bt.rodBolt[2*i]=0,0
  move("piston"..i,function()
   bt.piston[i]=false
   bt.stock[bt.rodId]=bt.stock[bt.rodId]+1
   bt.stock[bt.pistonId]=bt.stock[bt.pistonId]+1
  end)
 end
 for i=1,5 do bt.main[i]=false;bt.mainBolt[2*i-1],bt.mainBolt[2*i]=0,0 end
 bt.frontSeal,bt.rearSeal,bt.flywheel,bt.balanced=false,false,false,false
 move("crank",function() bt.crank=false;bt.stock[bt.crankId]=bt.stock[bt.crankId]+1 end)
 kits(bt)
end
check()
local shelf=d.health.shelf
assert(shelf.crank3 and shelf.rod5 and #shelf.head6==2,"removed damage on the shelf")

-- No money, no order and no clock movement.
b.cash=10
local clock=T.minutes(d)
assert(book(1,"Hot tank and clean",false):find("Insufficient"))
assert(m.order==nil and T.minutes(d)==clock)
b.cash=20000

-- Refitting a part while the shop has it cancels and refunds the job.
local cash=b.cash
book(1,"Hot tank and clean")
assert(T.minutes(d)==clock+45 and b.cash==cash-95 and M.busy(d))
d.bottom.crank=true;d.bottom.stock[3]=d.bottom.stock[3]-1;kits(d.bottom)
check()
work()
assert(b.cash==cash and m.log[1]:find("cancelled") and not m.block.clean)
work()
assert(m.order==nil and not M.busy(d))
d.bottom.crank=false;d.bottom.stock[3]=d.bottom.stock[3]+1;kits(d.bottom)
check()

-- Measuring visit, then the quote follows the readings.
cash,clock=b.cash,T.minutes(d)
book(1,"Quote")
assert(#m.order.jobs==3 and m.order.pieces.block and b.cash==cash-270 and T.minutes(d)==clock+45)
assert(book(1,"Bore and hone",false):find("Wait"))
assert(book(1,"Inspect and measure",false):find("work order"))
work()
assert(m.block.clean and m.block.inspect and m.block.test and M.busy(d))
assert(book(1,"Plateau hone",false):find("Cracked"))
local _,q=index(1,"Quote")
assert(q.action=="Book quoted work" and #q.lines>=2,q.spec)
cash=b.cash
book(1,"Quote")
assert(#m.order.jobs==5 and m.order.pieces.crank and b.cash<cash-445)
book(1,"Deck block")
assert(#m.order.jobs==6)
work()
for i=17,24 do assert(d.health.damage[i]==0,"wall "..i) end
assert(d.bottom.bore==4.03 and d.bottom.deck==9.015 and m.block.hone and m.block.over==0)
assert(d.health.damage[78]==85 and d.health.damage[79]==30,"milling a block mended a gasket")
for _,r in ipairs(shelf.rod5) do assert(r.v[1]==0) end
assert(shelf.crank3[1].v[1]==0 and d.health.damage[75]==0 and d.bottom.wear==0 and m.cranks.c3>=10)
assert(index(3,"Work order") and select(2,index(3,"Work order")).action=="Pick up")
clock=T.minutes(d)
work()
assert(m.order==nil and not M.busy(d) and T.minutes(d)==clock+45)

-- Heads by courier: no drive, a fee each way and an hour in transit.
-- One came off an engine that got hot: .012 out of flat, the other .003.
shelf.head6[1].warp097,shelf.head6[2].warp097=12,3
check()
book(3,"Delivery")
assert(m.courier)
cash,clock=b.cash,T.minutes(d)
book(2,"Quote")
assert(b.cash==cash-280 and T.minutes(d)==clock and #m.order.jobs==3)
work()
assert(m.visit.inspect and m.visit.test)
book(2,"Quote")
assert(m.order.jobs[4].op=="valve" and m.order.jobs[5].op=="resurface")
do
 local seen=false
 for _,row in ipairs(M.rows(d,2)) do for _,l in ipairs(row.lines or {}) do if l:find("Deck warp 0.0120 in",1,true) then seen=true end end end
 assert(seen,"warp was not on the shop's reading")
end
book(2,"Port work")
work()
for _,r in ipairs(shelf.head6) do for _,v in ipairs(r.v) do assert(v==0,"seat or spring") end end
local r=m.heads.t1
assert(r.mill==10 and r.valve and r.port==1 and d.health.damage[78]==85)
assert(shelf.head6[1].warp097==2 and shelf.head6[2].warp097==nil,"one .010 cut")
cash=b.cash
work()
assert(b.cash==cash-40 and m.order.back and M.busy(d))
assert(book(2,"Port work",false):find("way back"))
work()
assert(m.order==nil and not M.busy(d) and m.log[1]:find("Courier"))

-- A second pass goes past 4.030 on the same visit's measurements.
book(1,"Bore and hone")
work();work();work()
assert(m.block.over==10 and m.order==nil)

-- Balance the group that will go in, then build it.
assert(BOT.buy(d,11))
book(1,"Balance rotating group")
work();work();work()
assert(m.balance.crank==3 and m.balance.rod==5 and m.balance.piston==11)
do
 local t,bt=d.top,d.bottom
 bt.crank=true;bt.stock[3]=bt.stock[3]-1
 for i=1,5 do bt.main[i]=true;bt.mainBolt[2*i-1],bt.mainBolt[2*i]=3,3 end
 bt.pistonId,bt.pin,bt.dish=11,1.55,7
 for i=1,8 do bt.piston[i]=true;bt.rodCap[i]=true;bt.rodBolt[2*i-1],bt.rodBolt[2*i]=3,3 end
 bt.stock[5]=bt.stock[5]-8;bt.stock[11]=bt.stock[11]-8
 kits(bt)
 bt.frontSeal,bt.rearSeal,bt.flywheel,bt.pump,bt.pickup,bt.panSeal,bt.pan=true,true,true,true,true,true,true
 for i=1,8 do bt.panBolt[i]=3 end
 bt.balanced=false
 t.cam=1;t.stock[1]=t.stock[1]-1
 for _,k in ipairs({"belt","pump","balancer","cover","seal","chain","camgear","crankgear"}) do t[k]=true end
 for h=1,2 do
  t.head[h],t.exhaust[h]=1,true
  for i=h*8-7,h*8 do t.valve[i],t.spring[i],t.bolt[i]=true,true,3 end
 end
 t.stock[6]=t.stock[6]-2
end
check()
assert(d.bottom.balanced,"balance restored on assembly")
assert(not m.block.clean and not m.visit.clean,"next teardown measures again")
f=M.factors(d)
assert(f.power>1.03 and f.power<1.04 and f.rpm==450 and f.compression>0 and f.bore==.01)

-- Refinements follow the castings, not the bank.
d.top.head={2,2}
local g=M.factors(d)
assert(g.rpm==300 and g.compression>0 and g.compression<f.compression and g.power<f.power)
d.top.head={1,1}
assert(M.factors(d).power==f.power)
local _,rec=index(3,"Refinements")
assert(#rec.lines>=5)
local _,hist=index(3,"Shop history")
assert(#hist.lines>0 and #hist.lines<=12)

-- Corrupt records are rejected, including ones on racked engines.
m.block.over=15;assert(not M.valid(d));m.block.over=10
m.heads.t4={mill=0,port=0,valve=false};assert(not M.valid(d));m.heads.t4=nil
m.order={pieces={block=true},jobs={}};assert(not M.valid(d));m.order=nil
d.rack[1]={machine700={v=2}};assert(not M.valid(d));d.rack[1]=nil
check()
assert(not M.busy(d))
print("PASS legacy save, strip, refund, measuring, bore, deck, grind, heads by courier, overbore, balance and dyno factors")
""")
