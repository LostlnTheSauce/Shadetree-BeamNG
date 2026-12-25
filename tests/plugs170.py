"""0.17.0 spark plugs: loose pickups, hand-start, scroll seating, empty holes and old saves."""
from pathlib import Path
exec(Path('tests/finish400.py').read_text().split('local A,F,P')[0].rsplit('lua.execute',1)[0])
for mod in ['spark','installed','bounds1000','loose1000','minors1000','direct1000','bay1000']:
 lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text(encoding='utf-8-sig'))
lua.execute("""
local A,D,B,SP,MI=shadetree_assembly,shadetree_direct1000,shadetree_bay1000,shadetree_spark,shadetree_minors1000
local function ok(...) local a,b=... assert(a,b) return b end
local function no(...) local a,b=... assert(not a,"expected refusal") return b end
-- Old saves carry no seat table: every fitted plug counts as torqued.
local d=A.new()
assert(d.spark.seat==nil and A.valid(d) and A.plugSeat(d,1)==3 and A.sparkStatus(d)==0)
-- A seated plug cannot be lifted, and the boot must come off before turning.
assert(no(A.sparkAction(d,"plug1",-1)):find("wire 1"))
ok(A.sparkAction(d,"wire1",0))
assert(no(A.sparkAction(d,"plug1",0)):find("Scroll"))
assert(no(A.sparkAction(d,"plug1",1)):find("already tight"))
for n=2,0,-1 do ok(A.sparkAction(d,"plug1",-1));assert(A.plugSeat(d,1)==n and A.valid(d)) end
-- First turn writes a seat table that keeps the other seven tight.
for i=2,8 do assert(d.spark.seat[i]==3) end
no(A.sparkAction(d,"plug1",-1))
ok(A.sparkAction(d,"plug1",0));assert(not d.spark.plugs[1] and A.plugSeat(d,1)==nil and A.valid(d))
assert(no(A.sparkAction(d,"plug1",1)):find("Hand%-start"))
assert(no(A.sparkAction(d,"wire1",0)):find("Fit plug"))
-- Hand-start the whole bank, then seat it: loose plugs misfire.
for i=2,4 do ok(A.sparkAction(d,"wire"..i,0));for _=1,3 do ok(A.sparkAction(d,"plug"..i,-1)) end;ok(A.sparkAction(d,"plug"..i,0)) end
for i=1,4 do assert(ok(A.sparkAction(d,"plug"..i,0)):find("hand%-started"));assert(A.plugSeat(d,i)==0) end
assert(A.valid(d))
for i=1,4 do ok(A.sparkAction(d,"wire"..i,0)) end
local dead,why=A.sparkStatus(d)
assert(dead==4 and why:find("4 loose plugs"),why)
for i=1,4 do assert(no(A.sparkAction(d,"plug"..i,1)):find("Release")) ;ok(A.sparkAction(d,"wire"..i,0)) end
for i=1,4 do for n=1,3 do ok(A.sparkAction(d,"plug"..i,1));assert(A.plugSeat(d,i)==n) end end
for i=1,4 do ok(A.sparkAction(d,"wire"..i,0)) end
assert(A.sparkStatus(d)==0 and A.fault(d)==0 and A.valid(d))
-- Corrupt seats fail closed; a bare build clears the seats.
d.spark.seat[3]=4;assert(not A.valid(d));d.spark.seat[3]=1.5;assert(not A.valid(d))
d.spark.seat="x";assert(not A.valid(d));d.spark.seat={3,3,3,3,3,3,3,3,[9]=3};assert(not A.valid(d))
d.spark.seat={3,3,3,3,3,3,3,3}
A.looseSpark(d);assert(A.valid(d))
for i=1,8 do assert(d.spark.seat[i]==0 and A.plugSeat(d,i)==nil) end
-- Direct work: a fitted plug is a fastener, an empty hole is not.
local e=A.new()
local S={data=e}
assert(D.level1100(S,"spark","plug2")==3)
e.spark.wires[2]=0;e.spark.seat={3,1,3,3,3,3,3,3}
assert(D.level1100(S,"spark","plug2")==1)
e.spark.seat[2]=0;ok(A.sparkAction(e,"plug2",0))
assert(D.level1100(S,"spark","plug2")==nil)
-- Visuals: a loose plug stands proud on its axis; an empty hole shows; a
-- plug carried or lying loose in the bay is not drawn at the organizer.
shadetree_maintenance=nil
gameplay_walk={isWalking=function() return false end}
scenetree={findObjectById=function()return {setScale=function() end} end}
local z=vec3(0,0,0)
local s={data=e,mount=z,centre=z,bench=vec3(1,0,0),pos={},objects={},rot=quatFromEuler(0,0,0)}
local poses,models={},{}
local function spawn(k,m) s.objects[k]=k;models[k]=m end
local function move(k,p,q) assert(s.objects[k],k);poses[k]=p end
ok(A.sparkAction(e,"plug2",0));ok(A.sparkAction(e,"plug2",1))
SP.position(s,spawn,move,s.rot)
local low=poses.plug2
local t1=s.sparkTargets.plug2
for _=1,2 do ok(A.sparkAction(e,"plug2",1)) end
SP.position(s,spawn,move,s.rot)
assert(math.abs((low-poses.plug2):length()-.008)<1e-6,"seat rise")
assert(math.abs((t1-s.sparkTargets.plug2):length()-.008)<1e-6,"target follows the plug")
assert(poses.hole2==nil or poses.hole2.z<-10)
ok(A.sparkAction(e,"wire3",0));for _=1,3 do ok(A.sparkAction(e,"plug3",-1)) end;ok(A.sparkAction(e,"plug3",0))
SP.position(s,spawn,move,s.rot)
assert(models.hole3=="plugHole" and poses.hole3.z>-10 and (poses.plug3-SP.pocket(s,"plug3")):length()<1e-9)
-- Loose pickups: every plug off the engine becomes one bay item at its pocket.
B.stockPlugs170(s)
local items={}
for id,o in pairs(e.bay1000.items) do
 if o.minor then items[#items+1]=o;assert(o.minor.id=="plug3" and o.model=="plug" and shadetree_loose1000.valid(o)) end
end
assert(#items==1 and MI.valid(e))
local o=items[1]
local p=SP.pocket(s,"plug3")
assert(math.abs(o.x-p.x)+math.abs(o.y-p.y)+math.abs(o.z-p.z)<1e-9)
B.stockPlugs170(s);local n=0;for _ in pairs(e.bay1000.items) do n=n+1 end;assert(n==1)
SP.position(s,spawn,move,s.rot)
assert(poses.plug3.z<-10 and poses.hole3.z>-10)
-- Ignition mode K: no fitting from the organizer, fit the held plug, lift into the hand.
s.rear1000=true
core_camera={getPosition=function() return vec3(0,0,1.6) end,getForward=function() return vec3(1,0,0) end}
local function K(id) return B.plugAct170(s,id,0,function() return A.sparkAction(e,id,0) end) end
assert(no(K("plug3")):find("Pick up"))
assert(e.spark.plugs[3]==false)
for id,v in pairs(e.bay1000.items) do if v.minor then s.grip10=id end end
ok(K("plug3"))
assert(e.spark.plugs[3] and A.plugSeat(e,3)==0 and s.grip10==nil and next(e.bay1000.items)==nil and MI.valid(e))
assert(ok(K("plug3")):find("In hand"))
assert(s.grip10 and e.bay1000.items[s.grip10].minor.id=="plug3" and MI.valid(e))
s.grip10=nil
-- Bare build: eight pickups on the organizer, all distinct.
local f=A.new();A.looseSpark(f)
local t={data=f,mount=z,centre=z,bench=vec3(1,0,0),pos={},objects={},rot=quatFromEuler(0,0,0)}
B.stockPlugs170(t)
local seen,count={},0
for _,v in pairs(f.bay1000.items) do
 assert(v.minor and not seen[v.minor.id]);seen[v.minor.id]=true;count=count+1
end
assert(count==8 and MI.valid(f))
print("PASS plugs170: legacy seats, hand-start bank, scroll seating, loose misfire, empty hole, eight pickups, bare build")
""")
