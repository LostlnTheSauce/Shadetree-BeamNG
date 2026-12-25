"""Exercise new physical classes with the existing Alder vector and vehicle fixtures."""
from pathlib import Path
suite=Path('tests/racing600.py').read_text(encoding='utf8')
suite=suite.replace("local function livePass()","local function livePass(event)").replace("C.buy(d,19) and R.toggle() and not launched","C.buy(d,event or 19) and R.toggle() and not launched")
suite=suite.replace('assert(opt.autoEnterVehicle==false','lastConfig=opt.config;assert(opt.autoEnterVehicle==false')
extra="""
assert(#C.rows(d)==29 and C.valid(b.racing500))
assert(not C.buy(d,30))
assert(C.class(d,20) and C.class(d,21) and C.class(d,22) and C.class(d,23))
assert(not C.class(d,24) and not C.class(d,25))
d.performance={fitted={rocker=2,spring=2,piston=2}}
assert(not C.class(d,20))
d.performance.plate=true
assert(not C.class(d,23) and not C.class(d,24))
d.performance.bottle=true;d.performance.lb=3
assert(C.class(d,24))
d.performance={roots={size=1}}
assert(not C.class(d,23) and C.class(d,24))
d.performance=nil
d.bottom={bore=4.03,stroke=3.75}
assert(not C.class(d,22) and not C.class(d,20))
d.bottom=nil
b.car500={wheels={1,1,1,4}}
assert(not C.class(d,21))
b.car500=nil
assert(C.buy(d,24) and R.toggle() and not R.enabled() and message:find("blower"))
assert(C.buy(d,26) and b.racing500.launch==4600)
assert(C.buy(d,27) and b.racing500.launch==0)
assert(C.buy(d,27) and C.buy(d,29))
assert(b.racing500.launch==1800 and b.racing500.shift==4000)
b.racing500.shift=1378;assert(not C.valid(b.racing500));b.racing500.shift=4000
local engine={
 setTempRevLimiter=function(self,n) self.isTempRevLimiterActive=true;self.tempRevLimiterAV=n end,
 resetTempRevLimiter=function(self) self.isTempRevLimiterActive=false;self.tempRevLimiterAV=10000 end}
powertrain={getDevice=function() return engine end}
local old=v.queueLuaCommand
v.queueLuaCommand=function(self,cmd)
 if cmd:find('stgTwoStep') then assert(loadstring(cmd))() else old(self,cmd) end
end
occupied=false
local modes={'Jimmy','Dale','Ray','Tanya','Hank','Eddie'}
local seen={}
for i,name in ipairs(modes) do
 local row=i+19
 if row==24 then d.performance={roots={size=1}} else d.performance=nil end
 if row==25 then
  b.time600.minute=4*1440;assert(not C.class(d,25))
  b.time600.minute=5*1440;assert(C.class(d,25))
 end
 cash=b.cash
 local run=livePass(row)
 assert(run.opponent==name and run.win and run.physical)
 assert(not seen[lastConfig]);seen[lastConfig]=true
 assert(run.entry>0 and run.payout>run.entry and b.cash==cash-run.entry+run.payout)
 assert(run.shift==4000 and run.launch==1800 and not engine.isTempRevLimiterActive)
 assert(C.valid(b.racing500))
end
cash=b.cash
local prevEntries=b.racing500.entries
stage(21)
for i=1,5 do R.onUpdate(0,.1) end
assert(b.cash==cash-75)
deleted=true;R.onUpdate(0,.1)
assert(b.cash==cash and b.racing500.entries==prevEntries and R.status().message:find('refunded'))
R.cancel()
assert(C.rows(d)[21].lines[2]:find('Dale'))
stage(1);assert(engine.isTempRevLimiterActive);R.cancel();assert(not engine.isTempRevLimiterActive)
engine:setTempRevLimiter(66)
stage(1);assert(engine.tempRevLimiterAV==66);R.cancel();assert(engine.tempRevLimiterAV==66)
engine:resetTempRevLimiter()
C.bind(d,44,false,persist,'353',{rolling={temp={20,21,48,52}}})
stage(1);assert(C.status().rear==50 and C.status().heat=='Ready');R.cancel()
bind()
print('PASS class rules, six staged rivals, paid races, weekend gate, launch control ownership, tire heat, shift presets')
"""
suite=suite.replace('print("PASS Beam AI',extra+'print("PASS Beam AI')
exec(compile(suite,'tests/racing600.py','exec'))
