# Checks the strip crash job's own judgement. The game is not started here.
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ("business","tow700"):
    vm.globals()["shadetree_"+name]=vm.execute(Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf-8-sig"))
vm.globals()["job"]=vm.execute(Path("tests/track095.inc").read_text(encoding="utf-8"))
vm.execute(r"""
local M=job
local function is(got,want) if got~=want then error("expected "..tostring(want).." got "..tostring(got),2) end end
local function starts(got,want) if type(got)~="string" or got:sub(1,#want)~=want then error("expected "..want.." got "..tostring(got),2) end end
local function with(make,change) local t=make();change(t);return t end

-- Distance tracker. A normal frame passes and a teleport is caught.
local t={}
for i=1,100 do M.step(t,8*.02,8,.02) end
is(t.jump,nil);assert(math.abs(t.metres-16)<1e-6)
M.step(t,20,8,.02);assert(t.jump>15)

local function hit() return {metres=35,jump=0,into=8,after=2,pushed=.4} end
is(M.impact(hit()),nil)
is(M.impact(with(hit,function(t)t.jump=3 end)),"car moved without being driven")
is(M.impact(with(hit,function(t)t.metres=4 end)),"approach was not driven")
is(M.impact(with(hit,function(t)t.into=nil end)),"no contact with the obstacle")
is(M.impact(with(hit,function(t)t.after=nil end)),"no contact with the obstacle")
is(M.impact(with(hit,function(t)t.into=2 end)),"impact too slow")
is(M.impact(with(hit,function(t)t.into=20 end)),"impact not controlled")
is(M.impact(with(hit,function(t)t.after=7.8 end)),"no loss of speed at contact")
is(M.impact(with(hit,function(t)t.pushed=0 end)),"obstacle was not struck")

local function straight() return {zones={},hits={},parts={F="barstow_bumper_F"},nodes={fb1l={0,2,.4},fb1r={.5,2,.4}}} end
local function bent() return {zones={bumper_F=6,frame=2},hits={bumper_F=1},parts={F="barstow_bumper_F"},nodes={fb1l={0,1.88,.4},fb1r={.5,2,.4}}} end
assert(math.abs(M.crush(straight(),bent())-.12)<1e-6)
is(M.crush({nodes={}},bent()),nil)
is(M.harm(straight(),bent()),nil)
is(M.harm(bent(),bent()),"front bumper was already damaged")
is(M.harm(straight(),straight()),"no new front bumper damage")
is(M.harm(straight(),with(bent,function(t)t.parts.F=nil end)),"front bumper missing")
is(M.harm(straight(),with(bent,function(t)t.parts.R="barstow_bumper_R" end)),"rear bumper came back")
is(M.harm(straight(),with(bent,function(t)t.nodes={} end)),"front bumper nodes missing")
is(M.harm(straight(),with(bent,function(t)t.nodes.fb1l={0,1.99,.4} end)),"front bumper barely moved")
is(M.harm(straight(),with(bent,function(t)t.nodes.fb1l={0,-1,.4} end)),"front bumper came off")

is(M.kept(bent(),bent(),.05),nil)
is(M.kept(bent(),with(bent,function(t)t.zones.frame=nil end),.05),"lost damage frame")
is(M.kept(bent(),with(bent,function(t)t.parts.F="barstow_bumper_F_alt" end),.05),"front bumper changed")
is(M.kept(bent(),with(bent,function(t)t.parts.R="barstow_bumper_R" end),.05),"rear bumper came back")
is(M.kept(bent(),with(bent,function(t)t.nodes={} end),.05),"front bumper nodes missing")
-- Straightened by the tow while its damage flag stayed behind.
starts(M.kept(bent(),with(bent,function(t)t.nodes=straight().nodes end),.05),"shape drifted")

local function cp() return {meta={serial=5},body={vehicle600={damage420={bumper_F="[1]"},panels={bumper_R=0}}}} end
is(M.saved(cp(),4),nil)
is(M.saved(cp(),5),"no new checkpoint")
is(M.saved(nil,1),"no new checkpoint")
is(M.saved(with(cp,function(t)t.body.vehicle600.damage420=nil end),4),"bent bumper not saved")
is(M.saved(with(cp,function(t)t.body.vehicle600.panels.bumper_R=1 end),4),"missing bumper not saved")

-- The job's independent price must agree with production.
for _,n in ipairs({0,40,176,177.3,500,2500,9000,50000}) do is(M.price(n),shadetree_tow700.price410(n)) end
local quote=M.price(176)
local function bill() return {quote=quote,dist=176,before=1200,cash=1200-quote,trips=1,receipts=1,away=1} end
is(M.bill(bill()),nil)
is(M.bill(with(bill,function(t)t.quote=quote+5 end)),"wrong flatbed quote")
is(M.bill(with(bill,function(t)t.cash=1200 end)),"wrong flatbed charge")
is(M.bill(with(bill,function(t)t.cash=1200-2*quote end)),"wrong flatbed charge")
is(M.bill(with(bill,function(t)t.trips=2 end)),"flatbed trips 2")
is(M.bill(with(bill,function(t)t.receipts=0 end)),"flatbed receipts 0")
is(M.bill(with(bill,function(t)t.away=170 end)),"car not delivered")

-- A lab without its save fixture must report an error, never done.
local last
jsonWriteFile=function(_,t) last=t end
jsonReadFile=function() end
settings={setValue=function()end}
FS={fileExists=function() return false end}
shadetree_mode800,shadetree_workshop,shadetree_coach600,shadetree_strip,shadetree_saves800={},{},{},{},{}
for i=1,40 do M.onUpdate(1,1) end
assert(last.error and last.error:find("Stock2900",1,true) and not last.done,tostring(last.error))
""")
print("PASS track095 impact, damage, save and flatbed checks with negatives")
