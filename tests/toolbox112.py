"""Exercise the live input, workshop and desk handlers with stand-in BeamNG services."""
from pathlib import Path
exec(Path('tests/restore1100.py').read_text().split('vm.execute("""\nlocal A,B,T,W,SC')[0])
d=Path("mod/lua/ge/extensions/shadetree")
for name in "desk500 dyno engineering health tune performance motor700 catalog900 installed hands controls800".split():
    vm.globals()["shadetree_"+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.globals().shadetree_bay1000=vm.execute((d/'bay1000.lua').read_text().rsplit('return M',1)[0]+'M.testFit=fit; return M')
vm.globals().shadetree_workshop=vm.execute(workshop.rsplit("return M",1)[0]+"""
position=function() end
vehicle=function() end
save=function() return true end
note=function() end
function M.fixture(s) S=s;auto800={};panel=nil end
return M""")
vm.execute("""
shadetree_scenarios=nil
shadetree_desk500.market=function()return {} end
shadetree_systems={sound=function()end,valid=function()return true end}
gameplay_walk={isWalking=function() return true end}
shadetree_mode800={active=function() return true end,busy=function() return false end}
guihooks={trigger=function(k,v) if k=="ShadetreeWheel800" and v then testkit=v end end}
local A,W,T,C,ctrl,B,M=shadetree_assembly,shadetree_workshop,shadetree_tools1000,shadetree_catalog900,shadetree_controls800,shadetree_bay1000,shadetree_motor700
local d=A.new()
local s={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
W.fixture(s)
eye=vec3(1.41,2.58,1.08);f=vec3(0,1,0)
local function probes() s.diagnosis={};s.diagnosisTargets={};s.bare10=true end
probes()
assert(ctrl.input("pause",1) and not s.diagnosis and not s.diagnosisTargets)
probes()
assert(W.sandbox1000("combo",1) and not s.diagnosis and not s.bare10)
probes()
assert(ctrl.input("use",1) and not s.diagnosis and s.computer and s.computer.app==0)
ctrl.input("use",0)
assert(W.computer("app",57) and #s.computer.rows==10)
assert(W.computer("app",58) and #s.computer.rows==6)
assert(W.computer("app",37) and #s.computer.rows==8)
assert(not W.computer("app",59))
assert(W.cancel800())
probes()
assert(ctrl.input("wheel",1) and s.tools.picker.diagnosis)
assert(not ctrl.pick(1,1,999,1) and s.tools and s.diagnosis)
assert(ctrl.pick(1,1,3,1) and not s.tools and not s.diagnosis and not s.bare10)
assert(T.current(d).size=="1/2",T.current(d).size)
assert(not ctrl.pick(1,1,1,1))
assert(ctrl.input("wheel",1) and ctrl.pick(2) and s.bare10)
probes()
assert(ctrl.input("wheel",1) and ctrl.choose(29) and not s.diagnosis and s.computer)
assert(W.cancel800())
probes()
assert(ctrl.input("wheel",1) and ctrl.pick(6) and not s.diagnosis)
probes()
eye=vec3(-2.61,-4.19,.94)
assert(W.action(0) and s.tools.picker and not s.diagnosis)
assert(not ctrl.pick(1,5,1,1) and not ctrl.pick(1,4,1,999))
assert(ctrl.pick(1,4,4,8))
local tool=T.current(d)
assert(tool.tool=="torque" and tool.size=="9/16" and tool.torque==30)
probes()
eye=vec3(4.48,-1.65,.94)
assert(W.action(0) and s.tools.picker and not s.diagnosis)
assert(ctrl.input("pause",1) and not s.tools)
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=5000
assert(not M.buy(d,11,4) and not M.buy(d,0,5) and not M.buy(d,9,6) and b.cash==5000)
for j,cfm in ipairs({500,600,750}) do
 local i=j+7
 local cash=b.cash
 assert(W.computer("open") and W.computer("app",57) and W.computer("row",i) and W.computer("use"))
 assert(b.cash==cash-C.carbs[i][3] and d.catalog900.carb==i)
 testdesk=s.computer
 W.cancel800()
 assert(M.buy(d,i,4) and b.cash==cash-C.carbs[i][3])
 d.loc.carb=6;d.loc.quad=0;d.loc.iron=12;d.loc.dual=0
 assert(C.spec(d).cfm==cfm and C.spec(d).secondary==(i==9 and "mechanical" or "vacuum"))
 assert(A.valid(d) and C.valid(d))
 d.loc.carb=0;d.loc.quad=6;d.loc.iron=0;d.loc.dual=12
end
assert(M.buy(d,2,5) and d.catalog900.intake==2 and C.valid(d))
local v={key="quad",source="quad",info={variant=4,meter={}},model="quad"}
local spare={key="quad",info={variant=4},model="quad"}
d.bay1000.items={live=v,spare=spare}
d.loc.quad=-2
B.reconcile(s)
assert(v.info.variant==10 and v.info.meter==nil and v.model=="vac900" and spare.info.variant==4)
s.grip10="live"
for _,k in ipairs({"base","lid","nut","filter","carb","iron"}) do d.loc[k]=4 end
d.loc.dual=0
assert(B.testFit(s,v))
assert(not s.grip10 and C.spec(d).cfm==750 and C.spec(d).secondary=="vacuum" and d.catalog900.stageCarb==10)

""")
print('PASS diagnostic exit, E, Tab, wrench size, hands, laptop transitions, stage, fit specs, cash and spare isolation')

