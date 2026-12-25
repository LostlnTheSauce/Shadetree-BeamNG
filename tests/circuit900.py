"""Circuit time attack: PB ghost, rolling delta, gates, sectors, track days, laptop rows."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals()['shadetree_circuit900']=vm.execute(Path('mod/lua/ge/extensions/shadetree/circuit900.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local C=shadetree_circuit900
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
local saves=0
local function persist(d) saves=saves+1 return true end
local function fail(d) return false end
local function boom(d) error("disk") end

-- A 628 m ring with n evenly spaced gates. Gate 1 is the line.
local R,N=100,6
local L=2*math.pi*R
local minDelta,maxDelta
local function drive(d,speed,valid,splits,save)
 C.launch()
 local t,dt,seg=0,.05,1
 minDelta,maxDelta=nil,nil
 while true do
  t=t+dt
  local s=speed*t
  if s>=L then break end
  local th=s/R
  local g=math.floor(th/(2*math.pi/N))+1
  if g~=seg then C.gate(g,t) seg=g end
  C.tick({x=R*math.cos(th),y=R*math.sin(th),z=10},t)
  local h=C.hud()
  if h.delta then minDelta=math.min(minDelta or 1e9,h.delta) maxDelta=math.max(maxDelta or -1e9,h.delta) end
 end
 return C.lap(d,{elapsed=L/speed,valid=valid,splits=splits},save or persist)
end

-- Legacy saves stay valid and rows never write.
local d={business={cash=100,economy=true}}
assert(C.valid(nil))
local before=deep(d)
local rows=C.rows(d)
assert(#rows==5 and rows[1].name:find("On") and rows[3].action=="Clear record")
assert(same(before,d),"rows mutated")
assert(C.hud()==nil and C.lap(d,{elapsed=90,valid=true})==nil)
assert(not C.begin(d,"016-Short",1) and not C.begin(d,nil,6))

-- First track day.
assert(C.begin(d,"016-Short",N,"353 / test build"))
local a=drive(d,7,true,{30,30,29.76})
assert(a.saved and a.pb and a.ghost and a.valid and a.medal=="Gold",a.medal)
assert(a.score>900 and a.score<1000)
assert(a.sectors[1]=="purple")
local r=d.business.circuit900
assert(C.valid(r))
local tr=r.tracks["016-Short"]
assert(#tr.ghost.trace<=361 and #tr.ghost.trace>=100,"trace bound "..#tr.ghost.trace)
assert(#tr.ghost.gates==N and #tr.segs==N)
assert(math.abs(C.summary(d).tracks[1].ideal-tr.best)<.2)

-- Slower lap: rolling delta grows positive, gate delta follows.
local b=drive(d,6.5,true,{31,32,33.7})
assert(b.saved and not b.pb and not b.ghost and b.delta>0)
assert(minDelta>-0.3 and maxDelta>5,minDelta.." / "..maxDelta)
assert(b.sectors[1]=="yellow" and b.streak==2)
assert(d.business.circuit900.tracks["016-Short"].ghost.t==tr.best)

-- Faster lap: negative delta, new ghost, purple sectors.
local c=drive(d,7.2,true,{29,29.5,28.7})
assert(c.pb and c.ghost and c.delta<0 and maxDelta<0.3,maxDelta)
assert(c.sectors[1]=="purple" and c.sectors[3]=="purple")

-- Invalid lap counts but never touches the ghost or the streak.
local ghostBefore=deep(d.business.circuit900.tracks["016-Short"].ghost)
local x=drive(d,8,false,{20,20,20})
assert(x.saved and not x.score and not x.pb)
assert(same(ghostBefore,d.business.circuit900.tracks["016-Short"].ghost))
local h=C.hud({28,40})
assert(h.laps==4 and h.clean==3 and h.streak==0 and h.sectors[1]=="purple" and h.sectors[2]=="yellow")
assert(h.next==nil and h.medal=="Platinum" and h.ghost) -- 87.3 s beats every club benchmark

-- Teleport breaks the lap even if the caller says valid.
C.launch() C.tick({x=0,y=0,z=0},1) C.tick({x=500,y=0,z=0},1.1)
local tele=C.lap(d,{elapsed=50,valid=true},persist)
assert(not tele.valid and not tele.pb)

-- Failed or crashing saves roll back the record.
for _,bad in ipairs({fail,boom}) do
 local snap=deep(d.business.circuit900);local prior=C.hud()
 local f=drive(d,7.5,true,{28,28,28},bad)
 assert(f.saved==false and same(snap,d.business.circuit900))
 local now=C.hud();assert(now.clean==prior.clean and now.laps==prior.laps and now.streak==prior.streak)
end

-- Ghost draw stub.
local spheres,texts=0,0
debugDrawer={drawSphere=function() spheres=spheres+1 end,drawTextAdvanced=function() texts=texts+1 end}
vec3=function(x,y,z) return {x=x,y=y,z=z} end
ColorF=function() return {} end ColorI=ColorF
C.launch() C.tick({x=R,y=0,z=10},.5) C.tick({x=R,y=1,z=10},.6)
C.draw({x=R,y=0,z=10})
assert(spheres==1 and texts==1)
C.draw({x=R+1000,y=0,z=10})
assert(spheres==1,"far ghost drawn")
assert(C.buy(d,1))
C.draw({x=R,y=0,z=10})
assert(spheres==1,"ghost off still drawn")
assert(d.business.circuit900.ghost==false and C.rows(d)[1].name:find("Off"))
assert(C.buy(d,1) and d.business.circuit900.ghost==nil)
assert(C.buy(d,2) and C.hud().delta==nil)
assert(C.buy(d,2))

-- Clearing the live course is blocked.
local ok,msg=C.buy(d,3)
assert(not ok and msg:find("End"))

-- Track day log with improvement on the second day.
C.lap(d,{elapsed=1,valid=false})
local card=C.stop(d,persist)
assert(card and card.laps>=4 and card.gain==nil and not C.active())
assert(C.begin(d,"016-Short",N))
local best=d.business.circuit900.tracks["016-Short"].best
local e=drive(d,7.6,true,{28,28,27})
assert(e.pb)
card=C.stop(d,persist)
assert(card.gain and math.abs(card.gain-(best-e.t))<1e-6)
assert(#d.business.circuit900.tracks["016-Short"].days==2)
assert(C.stop(d,persist)==nil)

-- Armed clear.
assert(C.valid(d.business.circuit900))
ok,msg=C.buy(d,3)
assert(ok and msg:find("again") and d.business.circuit900.tracks["016-Short"])
assert(C.rows(d)[3].action=="Confirm clear")
ok=C.buy(d,3)
assert(ok and d.business.circuit900.tracks["016-Short"]==nil)
ok,msg=C.buy(d,3) assert(not ok)
assert(C.buy(d,4)==false)
ok=C.buy(d,3) -- arm on empty does nothing
assert(not ok)
local o=C.buy(d,99) assert(not o)

-- Paddock overview reads racing500 only.
d.business.racing500={entries=7,cups={["016-Short"]=93.5},runs={
 {kind="lap",valid=true,course="016-Short",elapsed=95.2,event="Coast Cup  /  Short",result="Clean lap",date="2026-12-19 10:00:00",samples={}},
 {kind="lap",valid=false,course="016-Short",elapsed=80},
 {kind="drag",valid=true,win=true,elapsed=13.1},{kind="drag",valid=true,win=false},"junk"}}
local snap=deep(d.business.racing500)
local p=C.paddock(d)
assert(p.laps==2 and p.clean==1 and p.passes==2 and p.wins==1 and p.entries==7)
assert(p.courses[1].recent==95.2 and p.courses[1].rank==2 and p.last.event:find("Coast"))
assert(same(snap,d.business.racing500))
assert(C.buy(d,5))
local s=C.summary(d)
assert(s.ok and #s.tracks==2 and s.paddock.wins==1)

-- Damaged records are left alone.
d.business.circuit900={v=2}
assert(not C.valid(d.business.circuit900))
assert(#C.rows(d)==1 and C.rows(d)[1].action=="Locked")
assert(not C.buy(d,1) and d.business.circuit900.v==2)
assert(not C.begin(d,"016-Short",N))
for _,bad in ipairs({{v=1,tracks={x={best="1"}}},{v=1,tracks={x={ghost={t=9,trace={{1,2,3}}}}}},{v=1,tracks={},ghost=1}}) do
 assert(not C.valid(bad))
end
assert(#C.rows({})==0 and not C.buy(nil,1) and C.paddock(nil).laps==0 and C.summary(nil).ok)
print("circuit900 ok")
""")
