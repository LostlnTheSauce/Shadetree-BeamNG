"""Engine faults on the player's own car: cause, symptom, second check, repair, retest."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
G=Path('mod/lua/ge/extensions/shadetree')
def runtime():
    vm=LuaRuntime()
    vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
    for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','consequences1000','measure','pulse806','trackheat900','performance'):
        vm.globals()['shadetree_'+k]=vm.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
    vm.execute('''
    heard={}
    Engine={Audio={playOnce=function(_,path,o) heard[#heard+1]=path:match("stg_(.-)%.wav");o=o end}}
    H,B,A,T=shadetree_health,shadetree_bottom,shadetree_assembly,shadetree_top
    function did(name) for _,x in ipairs(heard) do if x==name then return true end end end
    function stand(d)
     d.service.stage="stand";d.service.mounts={0,0};d.links.fuel=false
     for k in pairs(d.service.links) do d.service.links[k]=false end
    end
    -- Take the lower end down by hand, one real step at a time.
    function act(d,k,delta) local token=H.beforePart(d,k);local ok,msg=B.act(d,k,delta or 0);assert(ok,k.." "..tostring(msg));if token then H.afterPart(d,token) end;return msg end
    ''')
    return vm

vm=runtime()
vm.execute('''
local function open(d)
 local b=d.bottom
 b.pan,b.panSeal,b.pickup,b.pump,b.oil=false,false,false,false,0
 for i=1,#b.panBolt do b.panBolt[i]=0 end
 b.flywheel,b.frontSeal,b.rearSeal=false,false,false
 d.top.crankgear=false;d.top.head={0,0};d.top.exhaust={false,false}
end
local function rods(d)
 local b=d.bottom
 for i=1,8 do b.rodBolt[i*2-1],b.rodBolt[i*2]=0,0;act(d,"rodCap"..i);act(d,"piston"..i) end
end
local function crankOut(d)
 for i=1,10 do d.bottom.mainBolt[i]=0 end
 for i=1,5 do act(d,"main"..i) end
 act(d,"crank")
end
local function refit(d)
 act(d,"crank");for i=1,5 do act(d,"main"..i) end
 for i=1,10 do d.bottom.mainBolt[i]=3 end
 d.bottom.wantRod,d.bottom.wantPiston=d.bottom.rodId,d.bottom.pistonId
 for i=1,8 do act(d,"piston"..i);act(d,"rodCap"..i);d.bottom.rodBolt[i*2-1],d.bottom.rodBolt[i*2]=3,3 end
end
local function wide(d,i) local _,ok=H.clearance310(d,i);return not ok end
-- Cause: running hot or starved opens the whole lower end up.
local function worn(w) local d=A.new();H.new(d);d.bottom.wear=w;stand(d);return d end
local d=worn(70)
assert(shadetree_pulse806.profile(d).knock>.4)
assert(wide(d) and wide(d,1) and wide(d,8),"clearance must show running wear")
assert(H.condition(d)==30)
open(d);rods(d)
-- Only the rods are out: the mains still hold their share.
assert(d.bottom.wear==70 and wide(d) and d.health.shelf.rod5[1].v[1]==70)
crankOut(d)
assert(d.bottom.wear==0 and d.health.damage[75]==70)
assert(H.condition(d)<=30,"taking an engine apart is not a repair")
-- The same shells back in are the same knock.
refit(d)
assert(wide(d) and wide(d,3) and shadetree_pulse806.profile(d).knock>.4 and H.condition(d)<=30)
-- New shells on a sound crank cure it.
d.health.damage[75]=0;for i=25,32 do d.health.damage[i]=0 end
assert(d.health.damage[76]<=43 and not wide(d) and not wide(d,3) and H.condition(d)>80)
assert(shadetree_pulse806.profile(d).knock<.1 and B.valid(d.bottom))
-- One new shell cures its own rod and nothing else.
d=worn(60);open(d)
d.bottom.rodBolt[1],d.bottom.rodBolt[2]=0,0
act(d,"rodCap1");d.health.damage[25]=0;act(d,"rodCap1")
assert(not wide(d,1) and wide(d,2) and wide(d) and d.bottom.wear==60)
-- A seized lower end scores the crank. New shells alone leave the gap wide.
d=worn(100);assert(B.fault(d.bottom)=="Bottom end seized")
open(d);rods(d);crankOut(d);refit(d)
d.health.damage[75]=0;for i=25,32 do d.health.damage[i]=0 end
local _,ok,journal=H.clearance310(d,2)
assert(d.health.damage[76]>43 and journal and not ok,"scored journals must stay wide")
d.health.damage[76]=0
assert(not wide(d,2) and not wide(d))
-- New wear after a repair belongs to the new shells too.
d=worn(50);open(d);d.bottom.rodBolt[1],d.bottom.rodBolt[2]=0,0;act(d,"rodCap1");d.health.damage[25]=0;act(d,"rodCap1")
d.bottom.wear=100;assert(H.shell096(d,1)==50 and H.shell096(d,2)==100)
-- Machine shop work clears the wear. Old shares must not hide what comes next.
d.bottom.wear=0;H.receive(d,H.pack(d):sub(2,-2)..",0,0,0")
d.bottom.wear=55;assert(H.shell096(d,1)==55)
assert(not B.valid((function() local x=A.new().bottom;x.fold096={zz=3};return x end)()))
''')
print('PASS running wear shows in clearance, moves with the shells, needs a sound crank')

vm=runtime()
vm.execute('''
gameplay_walk={isWalking=function()return true end}
local v={} v.__sub=function()return {length=function()return 1 end}end
core_camera={getPosition=function()return setmetatable({},v)end}
local page
guihooks={trigger=function(_,p)page=p end}
local d=A.new();H.new(d)
assert(H.shake096(d,5000)==0 and H.spread096(d)<=2)
-- Cause: a mixed set of forged parts that nobody weighed.
d.bottom.crankId=4;d.bottom.forged=true;d.bottom.stroke=3.75;d.bottom.balanced=false
assert(H.shake096(d,900)==0 and H.shake096(d,3000)>0 and H.shake096(d,5500)>H.shake096(d,3000)*2)
heard={};for i=1,12 do H.listen(1,d,5200,50,190,190) end
assert(did("s5bay805tin"),"the dash must buzz")
-- Second check: weigh them on the stand.
stand(d);d.projectName="x"
local S={data=d,transfer={stage="stand"},mount=setmetatable({},v)}
assert(shadetree_measure.toggle(S));for i=1,9 do shadetree_measure.action(S,1) end
assert(page.name:find("weights") and tonumber(page.value)>2 and not page.ok)
d.bottom.balanced=true;shadetree_measure.action(S,-1);shadetree_measure.action(S,1)
assert(page.ok and tonumber(page.value)<=2 and H.shake096(d,5500)==0)
''')
vm.globals().M=vm.execute((G/'motion806.lua').read_text(encoding='utf-8-sig'))
print('PASS unbalanced parts shake with rpm, buzz the dash, weigh out uneven, balance cures it')

vm.execute('''
local C=shadetree_systems.cool550
local d=A.new();H.new(d);d.systems=shadetree_systems.new()
local x=H.leaks096(d);assert(x.oil==0 and x.water==0 and H.symptoms(d).drip==0)
for part,where in pairs({frontSeal="front",rearSeal="rear",panSeal="pan",seal="front",cover1="coverL",cover2="coverR"}) do
 C.seed(d,part,46);x=H.leaks096(d)
 assert(x.oil>.2 and x.oilAt==where and H.symptoms(d).drip>=x.oil,part)
 C.seed(d,part,0);assert(H.leaks096(d).oil==0)
end
for part,where in pairs({upperHose="upper",lowerHose="lower",radiator="radiator",pump="pump"}) do
 C.seed(d,part,46);x=H.leaks096(d);assert(x.water>.2 and x.waterAt==where,part);C.seed(d,part,0)
end
d.systems.clamp550={upperHose=2};assert(H.leaks096(d).waterAt=="upper" and H.leaks096(d).water>0)
d.systems.clamp550=nil
-- Bolts pulled down out of order. Nothing is said, the seam sweats, then it fails.
d.business={assemblyLevel230=3};stand(d);d.service.covers={false,false}
for i=1,8 do d.top.bolt[i]=0 end
local function clean() return not d.top.skew230 or d.top.skew230[1]==0 end
-- Middle outward is clean. Snugging by hand in any order is clean too.
for i=1,8 do assert(T.act(d,"bolt"..i,1)) end
assert(clean())
for _,level in ipairs({2,3}) do for _,i in ipairs({4,5,3,6,2,7,1,8}) do assert(T.act(d,"bolt"..i,1));assert(d.top.bolt[i]==level) end end
assert(clean() and H.leaks096(d).water==0)
for i=1,8 do d.top.bolt[i]=1 end
-- An end bolt pulled down first pinches the gasket. The wrench says nothing.
local ok,msg=T.act(d,"bolt1",1)
assert(ok and not msg:lower():find("uneven") and not msg:lower():find("order") and d.top.skew230[1]==1,msg)
local before=H.diagnostic(d,1).percent
for i=1,120 do assert(not T.heat230(d,2000,190)) end
x=H.leaks096(d);assert(x.water>.15 and x.waterAt=="deckL" and H.diagnostic(d,1).percent>before-1 and H.diagnostic(d,1).percent>H.diagnostic(d,5).percent)
assert(d.health.damage[78]==0,"the warning comes before the damage")
for i=1,8 do while d.top.bolt[i]>0 do assert(T.act(d,"bolt"..i,-1)) end end
x=H.leaks096(d);assert(d.top.skew230[1]==0 and x.waterAt=="deckL","a head with no bolts leaks at the deck")
''')
print('PASS aged seals and hoses bead at their own seam, a badly pulled head sweats before it fails')

vm.execute('''
local d=A.new();H.new(d);heard={}
local beat=dofile("mod/lua/common/stgBeat380.lua")
local clean=beat.cylinders(d,0,0)
for i=1,8 do assert(H.overload056(d,6));if did("s5bang") then break end end
local bent
for i=1,8 do if H.bend056(d,i)>43 then bent=i end end
assert(bent and did("s5bang"),"one thud as the beam gives way")
heard={};H.overload056(d,6);assert(not did("s5bang"))
local c=beat.cylinders(d,0,0);assert(c.strength[bent]<clean.strength[bent]-.2)
assert(shadetree_pulse806.profile(d).misfire>=.3)
heard={};for i=1,12 do H.listen(1,d,900,45,190,190) end;assert(did("skip"))
assert(H.diagnostic(d,bent).psi<H.diagnostic(d,bent%8+1).psi-20)
H.setBend056(d,bent,0);assert(beat.cylinders(d,0,0).strength[bent]>.99)
-- Chain slack: rock the crank with the cap off.
d.spark.cap=false;d.spark.rotor=true;d.spark.dist=true;stand(d)
d.health.damage[74]=80;B.act(d,"turn",1)
local _,msg=B.act(d,"turn",-1);assert(msg:find("Rotor waits"),msg)
d.health.damage[74]=0;_,msg=B.act(d,"turn",1);assert(msg:find("follows at once"),msg)
''')
for k in ('phase260','instruments700','diagnosis'):
    vm.globals()['shadetree_'+k]=vm.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute('''
-- The timing light hunts both ways on a stretched chain and holds still on a new one.
local d=A.new();H.new(d);d.service.stage="vehicle"
shadetree_service={aim=function() return "pointer" end}
shadetree_systems.sound=function() end
shadetree_workshop={lastVitals=function() return {id=d.serial,rpm=800} end}
local S={data=d,id=71,testSerial=d.serial,diagnosis={tool="timing",physical=true},diagnosisTargets={}}
local function light()
 local ok,s=shadetree_diagnosis.act(S,nil,nil,0)
 assert(ok,s);s=S.testLog[1];return tonumber(s:match("/%s+([%d%.]+)")),s
end
d.health.damage[74]=80
local a,s=light();local b=light();assert(math.abs(a-b)>4 and s:find("jumps both ways"),s)
d.health.damage[74]=0
a,s=light();b=light();assert(a==b and not s:find("Mark"),s)
-- The laptop now holds that reading and no other.
assert(#H.rows(d)==1 and #H.rows(d)[1].lines==1)
''')
print('PASS a bent rod thuds once and misses, chain slack shows at the rotor')

vm.execute('''
-- Any road: a long corner uncovers the pickup, and the engine itself starves.
local H9=shadetree_trackheat900
local mt={}
mt.__index={length=function(a)return math.sqrt(a.x*a.x+a.y*a.y)end}
mt.__sub=function(a,b)return setmetatable({x=a.x-b.x,y=a.y-b.y},mt)end
local a,sent=0,{}
local car={getVelocity=function()return setmetatable({x=30*math.sin(a),y=30*math.cos(a)},mt)end,
 getDirectionVector=function()return {x=math.sin(a),y=math.cos(a)}end,queueLuaCommand=function(_,s)sent[#sent+1]=s end}
scenetree={findObjectById=function()return car end}
local d=A.new();H.new(d);d.business={}
local function drive(g,secs) for i=1,secs*50 do if i%6==1 then H9.bind096(7,d,{rpm=4200}) end;a=a+g*9.81/30*.02;H9.onUpdate(0,.02) end end
drive(.4,4);assert(#sent==0)
drive(1.1,6);assert(H9.live().starve>.3 and tonumber(sent[#sent]:match("pickup096%((.-)%)"))>.3)
assert(d.business.trackheat900.events==1 and d.health.damage[25]==0 and H9.pressure(50)==50)
H9.tick(d,.05,1.1,4200,0,30) -- a race may report the same corner
drive(0,4);assert(sent[#sent]:find("%(0.00%)"))
for _,r in ipairs(H9.rows(d)) do for _,l in ipairs(r.lines or {}) do assert(not l:lower():find("bearing"),l) end end
''')
vm.globals().carb=vm.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text())
vm.execute('''
local e={idleAV=68,idleAVOverwrite=0,outputAV1=300,ignitionCutTime=0,thermals={oilTemperature=90,coolantTemperature=88}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end};stgPerformance=nil
electrics={values={throttle_input=.3,oiltemp=90,watertemp=88,ignitionLevel=2}}
obj={getID=function()return 5 end,queueGameEngineLua=function()end}
local x=electrics.values
local function run(s) for i=1,s*50 do e.ignitionCutTime=0;x.oiltemp,x.watertemp=90,88;carb.updateGFX(.02) end end
local d=A.new();H.new(d)
-- Without native thermals the needles must not feed back into the engine.
local real=e.thermals;e.thermals=nil;x.oiltemp,x.watertemp=nil,nil
carb.set(0,false,1,0,8,5,100,0,0,H.pack(d):sub(2,-2))
for i=1,500 do e.ignitionCutTime=0;carb.updateGFX(.02) end
assert(math.abs(x.watertemp-86)<4 and x.oiltemp>75,"needle fed back")
e.thermals=real
carb.set(0,false,1,0,9,5,100,0,0,H.pack(d):sub(2,-2));run(4)
local good=x.oiltemp;assert(good>75 and x.oil==0 and math.abs(x.watertemp-88)<4,good)
carb.pickup096(1);run(1);assert(x.oiltemp<good-20,"needle must dip in the corner")
carb.pickup096(0);run(3);assert(math.abs(x.oiltemp-good)<4)
carb.set(0,false,1,0,9,0,100,0,0,H.pack(d):sub(2,-2));run(3);assert(x.oiltemp<33 and x.oil==1,"no oil reads L")
carb.set(0,false,1,0,9,5,0,0,0,H.pack(d):sub(2,-2));run(20);assert(x.watertemp>100,"a dry jacket climbs to H")
''')
print('PASS pickup starves on any road, the stock Oil and Temp needles show it')

vm.execute('''
local d=A.new();H.new(d);H.seedFault(d,"bearing",3,100);H.seedFault(d,"rings",5,90)
local rows=H.rows(d);assert(#rows==1 and rows[1].name=="No readings yet")
assert(H.record096(d,"compression","plug5","Compression tester","Cylinder 5   /   Dry 92 psi   /   E again for wet test"))
H.record096(d,"compression","plug1","Compression tester","Cylinder 1   /   Dry 157 psi")
H.record096(d,"compression","plug5","Compression tester","Cylinder 5   /   Dry 95 psi")
rows=H.rows(d);assert(#rows==1 and #rows[1].lines==2 and rows[1].lines[1]:find("95 psi"))
assert(H.valid(d.health) and A.valid(d))
for i=1,60 do H.record096(d,"scope","p"..i,"Stethoscope","Even") end;assert(#d.health.log096==40)
local R=dofile("mod/lua/ge/extensions/shadetree/history806.lua");R.capture(d)
for _,l in ipairs(R.rows(d)[1].lines) do assert(not l:find("Failed") and not l:find("Rod bearings") and not l:find("%% now"),l) end
''')
print('PASS the laptop lists only what was measured, the history never names a fault')

vm.globals().smoke=vm.execute(Path('mod/lua/vehicle/extensions/stgSmoke.lua').read_text())
vm.execute('''
-- The beads fall from the seam that leaks, in the colour of what leaks.
local mt,drops={},{}
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
mt.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
mt.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
mt.__mul=function(a,n) return vec3(a.x*n,a.y*n,a.z*n) end
function color(...) return {...} end
local at={[0]={"oilpan",0,-1.2,.2},[1]={"e1r",-.2,-.9,.3},[2]={"e1l",.2,-.9,.3},[3]={"e2r",-.2,-1.5,.3},[4]={"e2l",.2,-1.5,.3},
 [5]={"e3l",.3,-.9,.7},[6]={"e4l",.3,-1.5,.7},[7]={"radiator",0,-2,.4}}
local nodes={};for i,n in pairs(at) do nodes[i]={name=n[1],cid=i} end
v={data={nodes=nodes,mainEngine={oilpanNodes_nodes={0}}}}
powertrain={getDevice=function() return {outputAV1=90,thermals={coolantTemperature=90}} end}
electrics={values={airspeed=0,throttle_input=0,ignitionLevel=2}}
obj={getPosition=function() return vec3(0,0,0) end,getVelocity=function() return vec3(0,0,0) end,
 getNodePosition=function(_,i) return vec3(at[i][2],at[i][3],at[i][4]) end,addParticleByNodesRelative=function() end,
 debugDrawProxy={drawSphere=function(_,r,p,c) drops[#drops+1]={p,c} end}}
local function run() drops={};for i=1,300 do smoke.updateGFX(.02) end end
smoke.set(0,0,0,0,0,0,.3,100);smoke.weep("rear",0,"radiator");run()
assert(#drops>5 and drops[1][2][1]==52 and math.abs(drops[1][1].y+.9)<.01)
smoke.set(0,0,0,0,0,0,0,100);smoke.weep("pan",.3,"deckL");run()
assert(#drops>5 and drops[1][2][2]==176 and drops[1][1].x>.2 and drops[1][1].z>.4)
smoke.weep("pan",0,"radiator");run();run();assert(#drops==0)
''')
print('PASS oil and coolant beads fall from the leaking seam')
