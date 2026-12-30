"""Bay 2 service with physical takeoffs, balance checks and JSON round trips."""
from pathlib import Path
base=Path("tests/service300.py").read_text(encoding="utf8")
exec(base.split("vm.execute(fixture.split")[0])
for name in ("metering900","bounds1000","loose1000","bay1000","delivery170","direct1000"):
    vm.globals()["shadetree_"+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding="utf8"))
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local F=dofile("mod/lua/common/stgFreight090.lua")
local T=shadetree_tools1000
local bag=shadetree_bay1000.bag120(d)
S.bench=vec3(0,1,.86)
local c,j
local actions=0
local function refresh()
 c=b.service600
 j=c.job
 assert(B.valid(d),"invalid ticket after "..actions)
 S.job=B.current(d)
end
local function reload()
 b.service600=reload_save(b.service600)
 d.bay1000=reload_save(d.bay1000)
 bag=d.bay1000
 refresh()
end
local function job(n)
 assert(not B.current(d))
 B.rows(d,1)
 c=b.service600
 c.offers[1].tpl=n
 assert(B.buy(d,2,1))
 refresh()
 assert(S.job.physical090)
 assert(not B.buy(d,2,1))
end
local function act(k,dir,fail)
 local money=b.cash
 local ok,msg=B.touch30(d,k,dir or 0,T.current(d),S)
 assert(ok==not fail,k.." "..tostring(dir).." "..tostring(msg))
 assert(b.cash==money,"unexpected at-car purchase")
 actions=actions+1
 refresh()
 return msg
end
local function turn(k,dir)
 local f=assert(T.spec("bay090",k),k)
 for n=1,3 do
  if n==3 and dir==1 and f.final then assert(T.select(d,"torque",f.size,f.torque))
  elseif f.size=="5/8 spark" then assert(T.select(d,"spark",f.size))
  elseif f.size=="flat" then assert(T.select(d,"flat","flat"))
  elseif f.size~="hand" then assert(T.select(d,"combo",f.size)) end
  act(k,dir)
  if T.current(d).tool=="combo" and f.size~="hand" then act(k,dir) end
 end
 assert(j.engine090.turns[k]==(dir==1 and 3 or 0),k)
end
local function place()
 local id=assert(S.grip10)
 assert(bag.items[id])
 S.grip10=nil
 return id
end
local function collect(id) assert(not S.grip10);assert(bag.items[id]);S.grip10=id end
local function stock(kind,model,wear)
 local v=F.record(d,shadetree_bay1000.item120(model,"Spare"),kind,kind=="plug" and 1 or nil,wear,nil)
 assert(shadetree_bay1000.carry340(S,nil,v))
end
local function verify()
 for _=1,6 do
  if not S.job.recheck then break end
  act(S.job.recheck)
 end
 assert(S.job.test and not S.job.ready)
 local ok,msg,run=B.touch30(d,"bayStart",0,T.current(d),S)
 assert(ok and run=="start","window action failed to crank   /   "..tostring(msg))
 assert(not B.verify30(d,j.n,140))
 assert(B.verify30(d,j.n,720))
 reload()
 assert(S.job.ready)
 assert(B.buy(d,2,1))
 assert(not B.current(d))
end
b.cash=0
job(12)
local a
for i,r in ipairs(B.rows(d,1)) do if r.name=="Shop advance" then a=i end end
assert(a and B.buy(d,a,1));assert(b.cash==250 and c.advance090==250)
local i=assert(S.job.engine090.fouled)
local boot,k="bayBoot"..i,"bayPlug"..i
act(boot)
act(k,-1,true)
turn(k,-1)
act(k)
local bad=place()
assert(F.wear(bag.items[bad])>70)
reload()
assert(not B.verify30(d,j.n,720))
stock("belt","auxBelt",0)
act(k,0,true)
local wrong=place()
collect(bad)
act(k)
turn(k,1)
act(boot)
assert(not S.job.test,"old plug magically fixed")
act(boot)
turn(k,-1)
act(k)
local core=place()
assert(bag.items[core].part090.owner==j.n)
stock("plug","plug",25)
act(k)
turn(k,1)
act(boot)
verify()
assert(bag.items[wrong] and bag.items[core].part090.takeoff142 and b.cash==250 and c.advance090<250)
local bin=dofile("mod/lua/common/stgBin100.lua")
assert(bin.value(d,bag.items[core]) and not bag.items[core].part090.owner)
job(11)
act("bayMinus")
turn("bayMinus",-1)
turn("bayEarth",-1)
act("bayGround")
place()
stock("ground","free130ground",10)
act("bayGround")
turn("bayEarth",1)
turn("bayMinus",1)
verify()
job(6)
turn("bayMinus",-1)
turn("bayPlus",-1)
act("battery")
place()
reload()
stock("battery","m4battery1",0)
bag.items[S.grip10].part090.charge=5
act("battery")
turn("bayPlus",1)
turn("bayMinus",1)
assert(not S.job.test and not B.verify30(d,j.n,720),"dead battery accepted")
turn("bayMinus",-1)
turn("bayPlus",-1)
act("battery")
assert(bag.items[S.grip10].part090.charge==5)
bag.items[S.grip10].part090.charge=100
act("battery")
turn("bayPlus",1)
turn("bayMinus",1)
verify()
job(13)
turn("bayAltLock",-1)
turn("bayAlt",-1)
act("belt")
place()
collect(wrong)
act("belt")
turn("bayAlt",1)
turn("bayAltLock",1)
assert(not S.job.test and not B.verify30(d,j.n,750),"outer belt cured a pump fault")
turn("bayAltLock",-1)
turn("bayAlt",-1)
act("belt")
local outer=place()
for n=1,4 do turn("bayFan"..n,-1) end
act("pumpFan")
local fan=place()
act("pumpBelt")
local inner=place()
assert(F.wear(bag.items[inner])>=70)
reload()
collect(outer)
act("pumpBelt",0,true)
place()
stock("pumpBelt","belt",4)
act("pumpBelt")
collect(fan)
act("pumpFan")
for n=1,4 do turn("bayFan"..n,1) end
collect(outer)
act("belt")
turn("bayAlt",1)
turn("bayAltLock",1)
verify()
job(4)
turn("bayDrain",-1)
turn("bayDrain",1)
for _,id in ipairs({"bayLower","bayHose","bayRadL","bayRadR"}) do turn(id,-1) end
act("radiator")
place()
stock("radiator","m4radiator1",15)
act("radiator")
for _,id in ipairs({"bayRadR","bayRadL","bayLower","bayHose"}) do turn(id,1) end
assert(not S.job.test,"dry radiator accepted")
turn("bayFill",-1)
S.fluids1000={held="coolant"}
act("bayFill")
assert(S.fluids1000.bayPour090==j.n)
j.engine090.coolant=100
act("bayFill")
assert(S.fluids1000.held=="coolant")
turn("bayFill",1)
verify()
job(10)
turn("bayCleanerNut",-1)
act("bayCleaner")
local lid=place()
turn("bayUnion",-1)
assert(j.carb080)
collect(lid)
act("bayCleaner",0,true)
assert(place()==lid)
reload()
for n=1,4 do turn("bayCarbNut"..n,-1) end
act("carb")
local old=place()
assert(bag.items[old].info.cb065.bowl1>28)
stock("carb","carb",11)
act("carb")
for n=4,1,-1 do turn("bayCarbNut"..n,1) end
turn("bayUnion",1)
collect(lid)
act("bayCleaner")
turn("bayCleanerNut",1)
verify()
reload()
assert(bag.items[old].info.cb065.bowl1>28 and bin.value(d,bag.items[old])==6)
local saved=0
for _,v in pairs(bag.items) do
 assert(v.part090.takeoff142 and not v.part090.refund and not v.part090.invoice090)
 assert(v.part090.wear>=65 and bin.value(d,v))
 if v.part090.kind=="battery" then assert(v.part090.charge<25) end
 saved=saved+1
end
assert(saved==6,saved)
local balance=b.cash
S.grip10=core
assert(bin.toss(S))
assert(bin.haul(S) and b.cash==balance+1 and not bag.items[core])
assert(not bin.haul(S))
assert(c.done==6)
job(12)
local n=S.job.engine090.fouled
act("bayBoot"..n)
turn("bayPlug"..n,-1)
act("bayPlug"..n)
local cust=place()
stock("plug","plug",10)
local keep=place()
reload()
assert(not B.buy(d,2,1))
assert(B.buy(d,3,1) and c.job)
assert(B.buy(d,3,1) and not c.job)
assert(not bag.items[cust] and bag.items[keep])
print("PASS",actions,"Bay 2 actions, 6 jobs, wrong part, worn original, used replacements, coolant, legacy credit and reloads")
""")
