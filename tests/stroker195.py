"""1.9.5: one engine, one 353 block: cleaned, measured, bored and cleared at the machine shop, 408 parts balanced and fitted, save valid."""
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


for _,courier in ipairs({false,true}) do
 d=A.new();local cash=B.ensure(d);cash.economy=true;cash.cash=20000;H.new(d,353,35)
 -- A bare block on the stand, its old parts on the shelf.
 local new=BOT.new("bare");local old=d.bottom
 for k in pairs(old) do old[k]=nil end;for k,v in pairs(new) do old[k]=v end
 local b=d.bottom
 local t,s=d.top,d.service
 s.stage="stand";t.cam=0;t.head={0,0}
 for _,k in ipairs({"camgear","crankgear","cover","seal","pump","chain","belt","balancer"}) do t[k]=false end
 t.exhaust={false,false};s.covers={false,false};s.bolts={0,0,0,0,0,0,0,0};d.loc.iron=8
 for i=1,16 do s.lifters[i],s.rods[i],s.rockers[i]=false,false,false;t.bolt[i],t.valve[i],t.spring[i]=0,false,false end
 M.rows(d,3);d.machine700.courier=courier
 assert(not b.clearanced and b.bore==4)
 for _,x in ipairs({{13,1},{6,8},{15,8}}) do b.stock[x[1]]=(b.stock[x[1]] or 0)+x[2] end
 b.wantCrank,b.wantRod,b.wantPiston=13,6,15
 local ok,why=BOT.act(d,"crank",0);assert(not ok and why:find("stroker clearance"),why)
 book(1,"Stroker clearance",false)
 local before=cash.cash
 for _,n in ipairs({"Hot tank and clean","Inspect and measure","Pressure test"}) do book(1,n) end
 work();book(1,"Bore and hone");book(1,"Stroker clearance")
 assert(not b.clearanced,"cleared before the shop did it")
 for _=1,4 do if not d.machine700.order then break end;work() end
 assert(not d.machine700.order and b.clearanced and b.bore==4.03)
 print("block work costs",before-cash.cash)
 assert(before-cash.cash==795+(courier and 80 or 0))
 book(1,"Stroker clearance",false)
 book(1,"Balance rotating group");for _=1,4 do if not d.machine700.order then break end;work() end
 assert(d.machine700.balance.crank==13);check()
 assert(BOT.act(d,"crank",0));check();assert(b.stroke==4)
end
print("PASS a single 353 block becomes a 408")
""")
