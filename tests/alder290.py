"""Alder walk-up card, real Lua timing path and rival progress, offline fixtures only."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm = LuaRuntime()
for name in ('business', 'bracket900', 'racing', 'strip', 'clock600', 'friday220', 'timing900'):
    src = (Path('mod/lua/ge/extensions/shadetree') / (name + '.lua')).read_text(encoding='utf8')
    vm.globals()['shadetree_' + name] = vm.execute(src)

def fixture(name, start, end):
    text = Path('tests/' + name + '.py').read_text(encoding='utf8')
    return text[text.index(start):text.index(end,text.index(start))]

lane = fixture('strip200','local V={}','R.onUpdate(0,.3)')
binding = fixture('racing500','local C,R=shadetree_racing','assert(#C.rows(d)>=15)')
rival = fixture('racing600','local aiY,launched','cash=b.cash\nlocal boxed098')
rival = rival.replace('assert(opt.autoEnterVehicle', 'spawn=opt.config; assert(opt.autoEnterVehicle')
rival = rival.replace('livePass()', 'livePass(mode,fee)')
rival = rival.replace('C.buy(d,19) and R.toggle()', 'R.enter290(mode,fee)')
rival = rival.replace('assert(R.toggle() and deleted)', 'assert(R.status().state=="results")')
vm.execute(lane + binding + rival + """
local message
function ui_message(t) message=t end
local items,count={},100
local cylinders=0
function ColorF() return {} end
ColorI=ColorF
debugDrawer={drawTextAdvanced=function()end,drawSphere=function()end,drawCylinder=function(_,from,to,radius,color)
 assert(radius>0 and radius<.1)
 cylinders=cylinders+1
end}
function createObject()
 count=count+1
 local id=count
 local o={
  setField=function()end, registerObject=function(self,n) self.name=n end,
  getID=function()return id end, setPosRot=function()end,
  delete=function() items[id]=nil end
 }
 items[id]=o
 return o
end
local find=scenetree.findObjectById
scenetree.findObjectById=function(id) return items[id] or find(id) end
scenetree.MissionGroup={addObject=function() end}
local function placed(name)
 for _,t in pairs(items) do if t.name=="STG500_"..name then return true end end
end
b.time600={minute=4*1440+19*60,pace=1}
b.cash,b.careerSlot,d.meters806=1200,10,100
local F=shadetree_friday220
assert(F.advance(d) and b.cash==1250)
local cash=b.cash
x,y=0,-100
R.onUpdate(0,.4)
assert(placed("pit130") and placed("paddock700") and not offer and not R.enabled())
y=-200;R.onUpdate(0,.4)
assert(not next(items) and not R.enter290(1))
x,y=23,-31;R.onUpdate(0,.4)
assert(offer.where=="Pit canopy" and offer.night and not offer.challenge and offer.bonus==175)
C.onUpdate(0,.1)
assert(cylinders==30) -- five 0s and a decimal point
y=-35;C.onUpdate(0,.1)
assert(cylinders==60)
y=-31
assert(not C.enabled() and not R.enabled() and not R.enter290(20,45))
assert(R.enter290(1) and not R.enter290(19) and R.enabled() and not C.liveTree())
R.cancel()
x,y=9,-5;R.onUpdate(0,.4)
assert(offer.where=="Right lane")
x=0;R.onUpdate(0,.4)
assert(offer.where=="Left lane")
assert(C.buy(d,31));R.onUpdate(0,.4)
assert(offer.selected and R.enter290(1) and not C.liveTree())
R.cancel()
assert(b.racing500.b900.pick=="grudge" and b.cash==cash)
print("PASS noncolliding approach props, cleanup, canopy, both lanes, no auto entry, preserve paid selection")
local row=livePass(19)
assert(row.win and row.payout==175 and row.nextCar=="423 Sport" and spawn:find("353a_sport"))
assert(b.racing500.alder130.wes.w==1 and b.cash==1500)
cash=cash+75 -- First clean slip
assert(b.friday220.driver=="Wes" and b.friday220.win and not b.friday220.backed)
local function returnLane()
 x,y=0,-5
 racer.currentPhase=1;racer.timersStarted=false
 R.onUpdate(0,.4)
 assert(offer and offer.record and offer.challenge and not offer.bonus)
end
returnLane()
assert(offer.challenge.name=="Jimmy" and offer.challenge.fee==45)
assert(not R.enter290(21,75) and not R.enter290(20,0) and not R.enter290(20))
assert(R.enabled() and C.status().result)
row=livePass(19)
assert(row.win and row.payout==0 and row.nextCar=="Kingsnake" and spawn:find("423a_sport"))
assert(b.racing500.alder130.wes.w==2 and b.cash==cash+175 and not b.friday220.backed)
returnLane()
disk=false
livePass(19)
assert(spawn:find("kingsnake") and C.status().result=="Save failed" and not C.status().nextCar)
assert(b.racing500.alder130.wes.w==2 and b.cash==cash+175 and not b.friday220.backed)
disk=true
returnLane()
row=livePass(20,45)
assert(row.win and row.entry==45 and row.payout==145 and row.opponent=="Jimmy")
assert(b.friday220.backed and b.friday220.driver=="Wes" and F.valid(d))
cash=cash+200 -- First win against another driver
assert(b.cash==1800 and b.cash==cash+175+145-45 and b.racing500.b900.pick=="grudge")
assert(not F.advance(d,row) and b.cash==1800)
print("PASS $1200 project economy, $50 road, $75 slip, $175 first Wes win, no rematch bonus, $100 net Jimmy and $200 backing once")
assert(not C.awards130(d)[7].earned and not C.awards130(d)[8].earned)
returnLane();assert(offer.challenge.name=="Dale")
assert(not R.collect290())
local original=v.getPosition
v.getPosition=function() return vec3(-195,-190,118.93) end
C.onUpdate(0,.25)
assert(C.status().collect and R.collect290() and not R.enabled() and C.status().kind=="slip")
assert(C.status().opponent=="Jimmy" and not R.collect290())
v.getPosition=original
R.cancel()
assert(R.toggle() and not C.enabled() and message:find("again") and b.cash==cash+275)
assert(R.toggle() and C.enabled() and C.liveTree())
R.cancel()
assert(C.buy(d,20) and R.toggle() and C.enabled())
R.cancel()
assert(R.toggle() and not C.enabled() and message:find("45"))
print("PASS measured passes, Wes progression and first-win cap, settled rematches, correct paid card, rollback, fresh approval")
R.onClientEndMission()
assert(not next(items) and not offer)
""")

