"""Bay 2 physical bowl and jet service with reload, player isolation and retest."""
from pathlib import Path
base=Path("tests/service300.py").read_text(encoding="utf8")
exec(base.split("vm.execute(fixture.split")[0])
for name in ("metering900","bay1000","bounds1000","loose1000","direct1000","delivery170"):
    vm.globals()["shadetree_"+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding="utf8"))
fixture=fixture.replace('"sg4_carb",', '"sg4_carb","sg4_nut","sg4_lid","sg4_base","sg4_filter",')
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local R=shadetree_metering900.rebuild065
local T=shadetree_tools1000
local bag=shadetree_bay1000.bag120(d)
S.bench=vec3(0,1,.86)
local tools=T.select(d,"combo","5/8")
B.rows(d,1)
local c=b.service600
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=1,tpl=10}
assert(B.buy(d,2,1))
tick()
assert(use("bayCleaner"))
local cleaner="bay090_cleaner_"..dofile("mod/lua/common/stgFreight090.lua").cleaner142(S.job)
assert(S.bayEngineDraw090[cleaner])
assert(not S.job.report.carb.text:match("jet"))
local function turn(k,dir)
 for i=1,(k=="bayUnion" and 6 or 3) do assert(use(k,dir)) end
end
turn("bayCleanerNut",-1)
assert(use("bayCleaner"))
local filter=assert(S.grip10);S.grip10=nil
assert(cleaner=="bay090_cleaner_"..bag.items[filter].model)
turn("bayUnion",-1)
tick()
local function reload()
 b.service600=reload_save(b.service600)
 c=b.service600
 tick()
 assert(S.cbCustomer080)
 return c.job.carb080.carb
end
local cash=b.cash
assert(c.job.carb080)
local h=reload()
assert(cars[S.bayCar].alpha.sg4_lid==0 and not S.bayEngineDraw090[cleaner])
assert(cars[S.bayCar].alpha.sg4_carb==0,"stock mesh fighting overlay")
assert(not B.buy(d,2,1),"customer accepted incomplete job")
assert(B.buy(d,3,1) and B.current(d),"unfinished return must require confirmation")
local turns=h.turn1
h.turn1="3190"
assert(not B.valid(d),"corrupt turns allowed")
h.turn1=turns
local test=R.customer(5)
assert(not R.checkCustomer(test))
test.carb.bowl1,test.carb.jets1=0,0
assert(R.checkCustomer(test))
for _,key in ipairs({"pump1","valve1","seal1","mate1","bowl1"}) do
 test.carb[key]=80
 assert(not R.checkCustomer(test),key.." passed check")
 test.carb[key]=0
end
assert(use("carb"))
local function tool(k,size)assert(T.select(d,k,size))end
local function aim(x,y,z,delta)
 local p=S.cbCustomer080.pos.carb+vec3(x,y,z)
 local eye,f=p+vec3(0,.35,.35),vec3(0,-1,-1):normalized()
 assert(not C.walkup240(S,eye,f))
 assert(R.bay(S,eye,f,delta==0 and "use" or "scroll",delta))
end
local function bolts(up)
 tool("combo","3/8")
 for j=1,4 do
  for i=1,6 do
   local n=math.ceil(i/2)
   aim(j%2==1 and -.054 or .054,.115+(j>2 and -.0124 or .0124),.031-.003-(up and 3-n or n-1)*.003,up and 1 or -1)
  end
 end
end
bolts(false)
aim(0,.115,.031,0)
local bowl=assert(bag.items[S.grip10]);S.grip10=nil
assert(bowl.cb065.owner090==c.job.n)
local bowlTag=bowl.cb065.tag
assert(not R.use(S,{kind="bowl",i=1},0,bowl),"customer bowl loaned to player")
assert(not h.bowl1 and not R.checkCustomer(c.job.carb080))
h=reload()
local jet=h.jets1>28 and -.022 or .022
tool("flat")
for _,delta in ipairs({-1,-1,0}) do aim(jet,.072,.023,delta) end
local function wash(o)
 local f=vec3(0,0,-1)
 assert(R.wash(S,o,true,vec3(-6.22,7.58,1.42),f))
 assert(R.wash(S,o,true,vec3(-6.184,7.281,1.42),f))
end
local looseJet=bag.items[S.grip10]
local jetTag=looseJet.cb065.tag
assert(looseJet.cb065.owner090==c.job.n)
assert(not R.use(S,{kind="jets",i=1,j=1},0,looseJet))
wash(looseJet)
for _,delta in ipairs({0,1,1}) do aim(jet,.072,.023,delta) end
local parts={}
for _,k in ipairs({"float","pump"}) do
 assert(R.use(S,{loose=bowl,kind=k},0))
 parts[k]=S.grip10
 assert(bag.items[S.grip10].cb065.owner090==c.job.n)
 assert(not R.use(S,{kind=k,loose={cb065={}}},0,bag.items[S.grip10]))
 S.grip10=nil
end
wash(bowl)
-- A player-supplied diaphragm stays the player's spare if removed again.
local shop=reload_save(bag.items[parts.pump])
shop.cb065.owner090=nil
shop.cb065.tag="CBshop-123"
local stockKey=shadetree_bay1000.key170(bag)
bag.items[stockKey],S.grip10=shop,stockKey
assert(R.use(S,{loose=bowl,kind="pump"},0,shop))
assert(R.use(S,{loose=bowl,kind="pump"},0))
local returned=bag.items[S.grip10].cb065
assert(returned.tag=="CBshop-123" and not returned.owner090)
bag.items[S.grip10]=nil
S.grip10=nil
for k,id in pairs(parts) do
 S.grip10=id
 assert(R.use(S,{loose=bowl,kind=k},0,bag.items[id]))
end
for id,o in pairs(bag.items) do if o==bowl then S.grip10=id end end
aim(0,.064,.031,0)
assert(use("carb"))
assert(h.tag090_bowl1==bowlTag and (h.tag090_jets1==jetTag or h.tag090_mate1==jetTag))
assert(h.tag090_float1 and h.tag090_pump1)
bolts(true)
reload()
tool("combo","5/8")
turn("bayUnion",1)
tick()
assert(not S.cbCustomer080 and not c.job.carb080)
assert(cars[S.bayCar].alpha.sg4_carb==1,"installed mesh did not return")
S.grip10=filter
local e,f=look(S.coachTargets.bayCleaner)
assert(C.engine090.bay(S,e,f,bag.items[filter],"use",0))
turn("bayCleanerNut",1)
tick()
-- The assembled lid, base and filter now live on one service prop.
assert(cars[S.bayCar].alpha.sg4_lid==0 and cars[S.bayCar].alpha.sg4_filter==0)
assert(S.bayEngineDraw090[cleaner] and S.bayEngineDraw090.bay090_bayCleanerNut_nut)
assert(b.cash==cash and not d.carb065)
assert(not next(bag.items))
assert(S.job.test and not S.job.ready and S.job.report.carb.done)
assert(not B.buy(d,2,1))
assert(not B.verify30(d,c.job.n,270))
assert(B.verify30(d,c.job.n,780))
tick()
assert(S.job.ready and S.job.report.carb.text:match("Steady"))
assert(B.buy(d,2,1))
assert(not B.current(d) and b.cash>cash)
tick()
assert(not S.bayCar)
print("PASS Bay 2 physical carburetor, loose parts, washer, seat, three reloads and flow checks")
""")
