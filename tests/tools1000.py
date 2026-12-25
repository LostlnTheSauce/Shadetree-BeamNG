"""Standalone check of the 0.11.0 toolbox: specs, manual selection, turning rules, purchases and saves."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
src=Path('mod/lua/ge/extensions/shadetree/tools1000.lua').read_bytes()
assert all(b<128 for b in src),"tools1000.lua must stay ASCII"
vm=LuaRuntime()
vm.globals()['shadetree_tools1000']=vm.execute(src.decode('ascii'))
vm.execute("""
local T=shadetree_tools1000
-- Legacy saves without a record stay valid and default to the combination set.
local d={business={cash=500,economy=true,journal={}}}
assert(T.valid(d) and T.valid({}) and T.valid({business={}}))
local c=T.current(d)
assert(c.tool=="combo" and c.size=="1/2" and c.torque==nil)
assert(d.business.tools1000==nil)

-- Every assigned kind resolves, unknown ids do not.
local known={{"wing",0},{"wing","nut"},{"bolt",4},{"rail","rail8"},{"service","coverBolt1"},{"service","bolt8"},
 {"service","mount2"},{"service","rocker16"},{"service","coolant"},{"service","harness"},{"surgery",16},{"surgery","bolt1"},
 {"shortblock","mainBolt10"},{"shortblock","rodBolt16"},{"shortblock","panBolt8"},{"shortblock",3},{"under","lug4_5"},
 {"under",20},{"under","lower1"},{"under","leaf4"},{"under","looseaxle"},{"under","box"},{"spark","plug8"},{"top",2},{"bottom","rodBolt1"}}
for _,k in ipairs(known) do
 local s=T.spec(k[1],k[2])
 assert(s and type(s.size)=="string" and type(s.label)=="string" and s.torque>0,k[1].." "..tostring(k[2]))
end
for _,k in ipairs({{"bolt",5},{"rail",9},{"service","bolt9"},{"surgery",17},{"under","lug5_1"},{"under","lower3"},
 {"under","box1"},{"under","spring1"},{"under",21},{"nope",1},{"service","cover1"},{"shortblock","mainBolt11"}}) do
 assert(T.spec(k[1],k[2])==nil,k[1].." "..tostring(k[2]))
end
local s=T.spec("surgery",3)
assert(s.size=="5/8" and s.torque==90 and s.label=="Head bolt 3")
assert(T.spec("service","coverBolt1").label=="Valve cover bolt 1")
assert(T.spec("under","lug2_3").label=="FR lug nut 3")
-- Inspection text names the size and torque figure.
local txt=T.inspect("surgery",3)
assert(txt:find("5/8 in") and txt:find("65 ft%-lb") and txt:find("torque wrench"),txt)
assert(T.inspect("wing",0):find("by hand") and T.inspect("nope",1)==nil)

-- Wrong size: does not fit, no step, no recommend prompt and no size hint until inspecting.
local ok,msg,step=T.check(d,"surgery",3,-1,3)
assert(not ok and step==0 and msg:find("does not fit"),msg)
assert(not msg:find("5/8") and not msg:lower():find("recommend") and not msg:find("needs"),msg)
ok,msg,step=T.check(d,"surgery",3,-1,3,true)
assert(not ok and step==0 and msg:find("needs 5/8 in"),msg)
-- Turning and inspecting never equip or create a record.
assert(T.current(d).tool=="combo" and T.current(d).size=="1/2" and d.business.tools1000==nil)
-- A tight fastener does not leak its figure without inspection.
ok,msg=T.check(d,"surgery",3,1,3)
assert(not ok and not msg:find("90"),msg)
ok,msg=T.check(d,"surgery",3,1,3,true)
assert(not ok and msg:find("65 ft%-lb"),msg)
-- Basic wrench removes a fully torqued head bolt: six wheel ticks total.
assert(T.select(d,"combo","5/8"))
local level=3
for i=1,6 do
 ok,msg,step=T.check(d,"surgery",3,-1,level)
 assert(ok,msg)
 assert(step==(i%2==0 and -1 or 0),i)
 assert(not msg:find("90"),msg)
 level=level+step
end
assert(level==0 and T.progress(d,"surgery",3)==0)
ok,msg,step=T.check(d,"surgery",3,-1,0)
assert(not ok and step==0)
-- Partial work belongs to one save table: a reloaded save starts fresh.
for i=1,1 do T.check(d,"surgery",3,1,0) end
assert(T.progress(d,"surgery",3)==1)
local copy={business={cash=d.business.cash,economy=true,journal={},tools1000={v=1,owned={},tool="combo",size="5/8",torque=12}}}
assert(T.progress(copy,"surgery",3)==0)
ok,msg,step=T.check(copy,"surgery",3,1,0)
assert(ok and step==0 and msg:find("tick 1 / 2"),msg)
-- Reversing direction restarts the stop.
ok,msg,step=T.check(d,"surgery",3,-1,1)
assert(ok and step==0 and T.progress(d,"surgery",3)==1)
T.reset()
assert(T.progress(d,"surgery",3)==0)
-- Changing size and back restarts the stop; so does changing tool and back.
T.check(d,"surgery",3,-1,3)
assert(T.progress(d,"surgery",3)==1)
assert(T.next(d,1) and T.current(d).size=="11/16")
assert(T.progress(d,"surgery",3)==0)
assert(not T.check(d,"surgery",3,-1,3))
assert(T.next(d,-1) and T.current(d).size=="5/8")
ok,msg,step=T.check(d,"surgery",3,-1,3)
assert(ok and step==0 and msg:find("tick 1 / 2"),msg)
assert(T.select(d,"torque") and T.progress(d,"surgery",3)==0)
assert(T.select(d,"combo","5/8"))
ok,msg,step=T.check(d,"surgery",3,-1,3)
assert(ok and step==0 and msg:find("tick 1 / 2"),msg)
-- Reselecting the same tool and size keeps the stop.
assert(T.select(d,"combo","5/8") and T.progress(d,"surgery",3)==1)
T.reset()
level=0
-- Tightening stops at the final stop until the torque wrench is set.
for i=1,4 do ok,msg,step=T.check(d,"surgery",3,1,level);level=level+step end
assert(level==2 and msg:find("final needs torque"),msg)
ok,msg,step=T.check(d,"surgery",3,1,2)
assert(not ok and step==0 and msg:find("needs torque") and msg:find("torque wrench") and not msg:find("90"),msg)
ok,msg,step=T.check(d,"surgery",3,1,2,true)
assert(not ok and step==0 and msg:find("65 ft%-lb"),msg)
assert(T.current(d).tool=="combo")
assert(T.select(d,"torque","5/8",45))
assert(T.current(d).torque==45)
ok,msg,step=T.check(d,"surgery",3,1,2)
assert(not ok and step==0 and msg:find("needs torque") and msg:find("35 ft%-lb") and not msg:find("65"),msg)
ok,msg,step=T.check(d,"surgery",3,1,2,true)
assert(not ok and msg:find("65 ft%-lb"),msg)
-- Checking never adjusts the wrench.
assert(T.current(d).torque==45 and T.current(d).size=="5/8")
assert(not T.check(d,"surgery",3,-1,2))
-- Numeric select still sets the figure and keeps the socket.
assert(T.select(d,"torque",90))
assert(T.current(d).torque==90 and T.current(d).size=="5/8")
ok,msg,step=T.check(d,"surgery",3,1,2)
assert(ok and step==1,msg)
-- On the torque wrench, next changes the socket and adjustTorque the setting.
assert(T.next(d,1))
c=T.current(d)
assert(c.tool=="torque" and c.size=="11/16" and c.torque==90)
assert(T.next(d,-1) and T.current(d).size=="5/8" and T.current(d).torque==90)
assert(T.next(d,3) and T.current(d).size=="5/8 spark" and T.current(d).torque==90)
assert(T.next(d,1) and T.current(d).size=="3/8")
assert(T.select(d,"torque","5/8"))
assert(T.adjustTorque(d,1))
c=T.current(d)
assert(c.torque==45 and c.size=="5/8")
assert(T.adjustTorque(d,-1) and T.current(d).torque==90 and T.current(d).size=="5/8")
assert(not T.adjustTorque(d,0) and not T.adjustTorque(d,"x"))
assert(not T.select(d,"combo",90))
assert(T.select(d,"combo","5/8"))
ok,msg=T.adjustTorque(d,1)
assert(not ok and msg:find("torque wrench") and T.current(d).tool=="combo",msg)
assert(not T.next(d,0))
-- Torque setting survives socket and tool changes.
assert(T.select(d,"torque") and T.current(d).torque==90 and T.current(d).size=="5/8")

-- Purchases: paid tools need cash and roll back cleanly.
assert(not T.select(d,"impact","3/4"))
local rows=T.rows(d)
assert(#rows==7 and rows[1].owned and not rows[7].owned and rows[7].action=="Buy")
d.business.cash=100
local before=d.business.tools1000.tool
assert(not T.buy(d,7))
assert(d.business.cash==100 and d.business.tools1000.tool==before and not d.business.tools1000.owned.impact)
d.business.cash=1000
assert(T.buy(d,7))
assert(d.business.cash==751 and T.current(d).tool=="impact" and #d.business.journal==1)
assert(T.valid(d))
-- Buying an owned tool just equips it, no charge.
assert(T.buy(d,1) and T.current(d).tool=="combo" and d.business.cash==751)
assert(T.buy(d,7) and d.business.cash==751)
-- Impact runs a lug tight in one scroll, and leaves a head bolt to the torque wrench.
assert(T.select(d,"impact","3/4"))
ok,msg,step=T.check(d,"under","lug1_1",1,0)
assert(ok and step==3,msg)
T.select(d,"impact","5/8")
ok,msg,step=T.check(d,"surgery",3,1,0);assert(ok and step==2,msg)
T.select(d,"impact","3/4")
ok,msg,step=T.check(d,"under","lug1_1",-1,3)
assert(ok and step==-3,msg)
-- Cordless moves one stop per tick and cannot break a heavy fastener loose.
assert(T.buy(d,6) and T.buy(d,5))
assert(T.select(d,"cordless","3/4"))
assert(not T.check(d,"under","lug1_1",-1,3))
ok,msg,step=T.check(d,"under","lug1_1",-1,2)
assert(ok and step==-1)
ok,msg,step=T.check(d,"under","lug1_1",1,0)
assert(ok and step==1)
assert(not T.check(d,"under","lug1_1",1,2) and T.check(d,"service","bell1",1,2)==false)
-- Ratchet runs a complete fastener in three ticks.
assert(T.select(d,"ratchet","3/4"))
for i=3,1,-1 do ok,msg,step=T.check(d,"under","lug1_1",-1,i);assert(ok and step==-1) end
assert(T.select(d,"combo","3/4"))
ok,msg,step=T.check(d,"under","lug1_1",-1,2)
assert(ok and step==0 and msg:find("tick 1 / 2"),msg)
assert(T.select(d,"ratchet","3/4"))
ok,msg,step=T.check(d,"under","lug1_1",-1,2)
assert(ok and step==-1 and T.progress(d,"under","lug1_1")==0)
-- Suspension runs all the way tight on the same wrench, with no figure shown.
level=0
for i=1,3 do ok,msg,step=T.check(d,"under","lower1",1,level,true);level=level+step;assert(ok and not msg:find("ft%-lb"),msg) end
assert(level==3)
-- Recommendation is advice only: it never equips, and hides size and spec until inspecting.
assert(T.select(d,"combo","1/2"))
local adv
ok,msg,adv=T.recommend(d,"surgery",1,1,2)
assert(ok and adv.tool=="torque" and adv.size==nil and adv.torque==nil,msg)
assert(not msg:find("5/8") and not msg:find("90"),msg)
c=T.current(d)
assert(c.tool=="combo" and c.size=="1/2")
ok,msg,adv=T.recommend(d,"surgery",1,1,2,true)
assert(ok and adv.tool=="torque" and adv.size=="5/8" and adv.torque==90 and msg:find("65 ft%-lb"),msg)
c=T.current(d)
assert(c.tool=="combo" and c.size=="1/2")
ok,msg,adv=T.recommend(d,"under","lug1_1",-1,3)
assert(ok and adv.tool=="impact" and not msg:find("3/4"),msg)
ok,msg,adv=T.recommend(d,"spark","plug1",-1,3)
assert(ok and adv.tool=="ratchet" and adv.size==nil)
ok,msg,adv=T.recommend(d,"service","coolant",-1,3)
assert(ok and adv.tool=="flat")
ok,msg,adv=T.recommend(d,"wing",0,-1,3)
assert(ok and adv.tool=="hand")
assert(not T.recommend(d,"nope",1,1,0))
c=T.current(d)
assert(c.tool=="combo" and c.size=="1/2")
-- Recommending on a fresh save never creates a record.
local fresh={business={cash=0,economy=true}}
ok,msg,adv=T.recommend(fresh,"surgery",1,-1,3)
assert(ok and adv.tool=="combo" and fresh.business.tools1000==nil)
-- Spark plugs and screws turn only once the player selects the tool.
assert(not T.check(d,"spark","plug1",-1,3))
assert(T.select(d,"ratchet","5/8 spark"))
assert(T.check(d,"spark","plug1",-1,3))
ok,msg=T.check(d,"service","coolant",1,2)
assert(not ok and msg:find("does not fit"),msg)
assert(T.select(d,"flat"))
ok,msg,step=T.check(d,"service","coolant",1,2)
assert(ok and step==1,msg)
-- Wing nut: one stop per tick by hand, three ticks end to end, whatever is in hand.
level=3
for i=1,3 do ok,msg,step=T.check(d,"wing",0,-1,level);assert(ok and step==-1);level=level+step end
assert(level==0 and not T.check(d,"wing",0,-1,0))
assert(T.current(d).tool=="flat")
assert(not T.check(d,"wing",0,0,3))
assert(not T.check(d,"nope",1,1,0))
assert(not T.check(d,"surgery",1,1,4))
-- Sandbox purchases are free.
local s2={business={cash=0,economy=false}}
assert(T.buy(s2,6) and s2.business.cash==0 and T.valid(s2))
-- Junk records fail validation.
for _,bad in ipairs({5,{v=2,owned={},tool="combo",size="1/2",torque=12},{v=1,owned={combo=true},tool="combo",size="1/2",torque=12},
 {v=1,owned={},tool="impact",size="3/4",torque=12},{v=1,owned={},tool="combo",size="5/8 spark",torque=12},
 {v=1,owned={},tool="torque",size="1/2",torque=0},{v=1,owned={impact=1},tool="combo",size="1/2",torque=12}}) do
 assert(not T.valid({business={tools1000=bad}}))
end
assert(T.valid({business={tools1000={v=1,owned={ratchet=true},tool="ratchet",size="5/8 spark",torque=24}}}))
-- Partial work never reaches the save record.
for k in pairs(d.business.tools1000) do assert(k=="v" or k=="owned" or k=="tool" or k=="size" or k=="torque" or k=="sockets",k) end
-- Tool progression table.
local by={}
for _,t in ipairs(T.items) do by[t.id]=t end
assert(by.combo.ticks==2 and by.ratchet.rate==1 and by.cordless.rate==1 and by.impact.rate==3 and by.torque.rate==1)
""")
print("tools1000 ok")
