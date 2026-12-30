"""Track heat: sustained g oil starvation, bearing damage, baffled pan buy and stand swap, laptop rows."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
seeded={}
shadetree_health={seedFault=function(d,fault,cyl,sev)
 assert(fault=="bearing" and cyl>=1 and cyl<=8)
 d.health.damage[24+cyl]=math.max(d.health.damage[24+cyl],sev)
 seeded[#seeded+1]=cyl
 return true
end}
""")
vm.globals()['shadetree_trackheat900']=vm.execute(Path('mod/lua/ge/extensions/shadetree/trackheat900.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local H=shadetree_trackheat900
local function deep(x)
 if type(x)~="table" then return x end
 local o={} for k,v in pairs(x) do o[k]=deep(v) end return o
end
local function same(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local function car()
 local dmg={} for i=1,79 do dmg[i]=0 end
 return {business={cash=500,economy=true},health={rev=1,damage=dmg,shelf={}},
  bottom={pan=true,panSeal=true,oil=5,panBolt={3,3,3,3,3,3,3,3,3,3,3,3,3,3}},service={stage="car"}}
end
local function corner(d,g,secs,rpm,brake,speed)
 local h
 for _=1,math.floor(secs/.05+.5) do h=H.tick(d,.05,g,rpm or 6000,brake or 0,speed or 35) end
 return h
end
local function bearings(d) local s=0 for i=25,32 do s=s+d.health.damage[i] end return s end

-- Legacy saves stay valid, rows never write, junk input never throws.
local d=car()
assert(H.valid(nil) and H.fault(d)==nil)
local before=deep(d)
local rows=H.rows(d)
assert(#rows==4 and rows[1].action=="Buy" and rows[1].price==189 and rows[2].action=="Overview")
assert(same(before,d),"rows mutated")
assert(H.tick(nil,.05,1,6000,0,30)==nil and H.tick(d,-1,1,6000,0,30)==nil)
H.tick(d,.05,0/0,"x",{},-5)
assert(#H.rows({})==0)

-- A single kerb spike does not uncover the pickup.
H.reset()
local h=corner(d,1.6,.3)
assert(h.starve==0 and d.business.trackheat900==nil and bearings(d)==0,h.g)

-- Long sweeper at 1.0 g on the stock pan starves the rods and logs one event.
H.reset()
h=corner(d,1.0,8)
assert(h.starve>.3 and h.pressure<.75,h.starve)
assert(H.pressure(60)<45)
local r=d.business.trackheat900
assert(H.valid(r) and r.events==1 and r.seconds>2 and r.peakG>=.95,r.events)
assert(bearings(d)>=3 and r.worst>0,bearings(d))
for _,c in ipairs(seeded) do assert(c<=4,"left turn should starve bank 1-4") end
assert(H.fault(d):find("Oil pressure dropping"))
corner(d,0,3)
assert(H.fault(d):find("baffled pan advised"))
-- Opposite corner starves the other bank and counts a second event.
seeded={}
corner(d,-1.05,6)
assert(r.events==2)
for _,c in ipairs(seeded) do assert(c>=5) end

-- Braking adds to the slosh. Engine off never starves.
H.reset()
local e=car()
h=corner(e,.55,6,5500,1)
assert(h.starve>0,"combined brake and corner")
H.reset()
h=corner(e,1.5,6,0)
assert(h.starve==0)

-- Hot oil lowers the margin over a long stint.
H.reset()
local hot=car()
corner(hot,.5,400,6500,0,20)
local live=H.live()
assert(live.oilT>240 and live.thr<.88,live.oilT)

-- The pan is a real part. Buying ships one, and nothing at the laptop fits it.
local poor=car()
poor.business.cash=50
assert(not H.buy(poor,1) and poor.business.trackheat900==nil and poor.business.cash==50)
local ok,msg=H.buy(d,1)
assert(not d.bottom.baffle180 and not H.fitted(d))
assert(not H.buy(d,9) and not H.buy(d,0))
d.service.stage="stand"
ok,msg=H.buy(d,2)
assert(not ok and msg:find("Carry the other pan"))
-- 1.7.0 saves: a fitted pan is on the engine, an owned one waits on a shelf.
local old=car();old.business.trackheat900=deep(d.business.trackheat900);old.business.trackheat900.phys180=nil
old.business.trackheat900.owned,old.business.trackheat900.fitted=true,true
assert(H.valid(old.business.trackheat900));H.rows(old)
assert(old.bottom.baffle180 and H.fitted(old))
old=car();old.business.trackheat900=deep(d.business.trackheat900);old.business.trackheat900.phys180=nil;old.business.trackheat900.owned=true
H.rows(old)
assert(not old.bottom.baffle180 and old.business.trackheat900.shelf180=="oilPan2")
d.bottom.baffle180=true
assert(H.fitted(d))
d.bottom.panBolt[3]=2;assert(not H.fitted(d));d.bottom.panBolt[3]=3
d.bottom.pan=false;assert(not H.fitted(d));d.bottom.pan=true

-- Baffled pan holds the same sweeper. Low oil still starves it.
H.reset()
local was=bearings(d)
local ev=d.business.trackheat900.events
h=corner(d,1.0,8)
assert(h.starve==0 and bearings(d)==was and d.business.trackheat900.events==ev)
d.bottom.oil=2
h=corner(d,1.0,8)
assert(h.starve>0 and d.business.trackheat900.events==ev+1)
d.bottom.oil=5

-- Overview never writes. Clear needs a second press and keeps bearing damage.
before=deep(d)
assert(H.buy(d,3))
assert(same(before,d))
was=bearings(d)
ok,msg=H.buy(d,4)
assert(ok and msg:find("Press again") and d.business.trackheat900.events>0)
assert(H.rows(d)[4].action=="Confirm clear")
ok=H.buy(d,4)
r=d.business.trackheat900
assert(ok and r.events==0 and r.worst==0 and bearings(d)==was)
assert(not H.buy(car(),4))

-- Damaged records lock the laptop but driving still damages the engine.
local bad=car()
bad.business.trackheat900={v=1,events=-1}
assert(H.rows(bad)[1].action=="Locked" and not H.buy(bad,1))
assert(H.fault(bad)=="Check track oil records")
H.reset()
corner(bad,1.0,8)
assert(bearings(bad)>0 and bad.business.trackheat900.events==-1)
assert(not H.valid({v=1,events=0,seconds=0,dose=0,peakT=0,peakG=0,worst=0,fitted=true}))

-- No business table: physics only, nothing persisted.
H.reset()
local bare=car()
bare.business=nil
corner(bare,1.0,8)
assert(bearings(bare)>0 and bare.business==nil)
H.onExtensionUnloaded()
assert(H.live().starve==0)
print("trackheat900 ok")
""")
