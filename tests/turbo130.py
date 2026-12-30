"""Inspection off. Physical installation, saved garage, matched dyno + live packet."""
from pathlib import Path
import json,sys
import sweep121 as fixture
vm=fixture.fixture(None)
vm.globals().shadetree_turbo130=vm.execute(Path('mod/lua/ge/extensions/shadetree/turbo130.lua').read_text(encoding='utf8'))
vm.execute("""
local Z=shadetree_turbo130
assert(Z.size(d)==0 and Z.target(d)==0)
d.tune.fuel=3
local wallet=shadetree_business.ensure(d)
wallet.economy=false
local base=assert(D.pull(d))
for i=1,#Z.items do
 assert(Z.buy(d,i))
 -- A second one is a spare with its own box. There is never a third.
 if i==1 then assert(not Z.buy(d,18) and Z.buy(d,17) and d.catalog900.turbo.spare.turboHot130==0 and not Z.buy(d,17)) end
 assert(not Z.buy(d,i))
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
assert(base.sweep.peakHP==D.pull(d).sweep.peakHP)
local function row(k) for _,r in ipairs(Z.parts120(d)) do if r.key==k then return r end end end
local function seat(k)
 local r=assert(row(k),k)
 S.serviceTargets={}
 S.grip10="unit_"..r.key
 S.service=true
 Z.position120(S,Q,function()end,function(...)return S.mount+vec3(...)end,vec3(0,0,-55))
 S.service=false
 -- Look at the piece from the driver's fender.
 local x=Z.kit186.shape(d,r.id)[1];x=x.box or x[math.ceil(#x/2)]
 eye=S.mount+vec3(-.95,.35,.70);f=(S.mount+vec3(x[1]*.001,x[2]*.001,x[3]*.001)-eye):normalized()
 local ok,msg=B.act(S,"use",0)
 assert(ok,r.id.." "..tostring(msg))
 if r.bolts then
  assert(P.fault(d) and not P.fault(d,true))
  assert(not P.turn(d,"fix"..r.id..1,0))
  assert(P.turn(d,"fix"..r.id..1,1))
  assert(not P.act(S,"service",r.id,0))
  assert(P.turn(d,"fix"..r.id..1,-1))
  for n=1,#r.bolts do for k=1,3 do P.turn(d,"fix"..r.id..n,1) end end
 end
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
seat("turboHot130");seat("turboGasket186")
-- An open crossover is loud. It never keeps the engine from starting.
assert(not Z.fault(d) and A.fault(d)==0 and Z.effects(d,true,1).tick>.5)
local first=reload_save(d)
for j=2,4 do
 d=reload_save(first);S.data=d
 seat(Z.items[j][1])
 assert(not Z.fit120(d,row(Z.items[j==2 and 3 or 2][1]),true))
 assert(A.fault(d)==0 and Z.config(d)[8]==100,"no pipe and no hat, so no boost")
 assert(Z.prime(S,0));seat("turboFeed186");seat("turboDrain130");seat("turboDump130");seat("turboCool130")
 assert(not A.fit(d,"base"))
 assert(Z.config(d)[8]==100)
 seat("turboPipe186");assert(Z.config(d)[8]>0)
 seat("turboValve130");seat("turboHose186")
 assert(#Z.config(d)==7)
 local stock=assert(D.pull(d))
 assert(Z.target(d)==4)
 seat("turboDial130")
 for i=1,3 do assert(P.act(S,"service","turboDial130",1)) end
 assert(Z.target(d)==7)
 assert(A.fault(d)==0,select(3,A.fault(d)))
 assert(A.valid(d) and B.valid(d) and C.valid(d))
 assert(shadetree_installed.selection(d)[Z.items[j][1]])
 d=reload_save(d);S.data=d
 local sweep=assert(D.pull(d)).sweep
 print("Apex",Z.size(d),"NA",base.sweep.peakHP,"4 psi",stock.sweep.peakHP,"7 psi",sweep.peakHP,"boost",sweep.points[15].boost)
 assert(sweep.peakHP>stock.sweep.peakHP and stock.sweep.peakHP>base.sweep.peakHP)
 if j==2 then test130=reload_save(d) end
end
""")
# tests/fixtureTurbo130.json stays a garage from before 1.8.6, so the tests that
# load it keep checking an old turbo car.
vm.globals().stgCarb=vm.execute(Path("mod/lua/vehicle/extensions/stgCarb.lua").read_text(encoding='utf8'))
vm.execute("""
local Z=shadetree_turbo130
local perf=shadetree_performance
d=reload_save(test130)
S.data=d
local direct=shadetree_direct1000
assert(direct.prepare(S))
local function spawn(k,m) S.objects[k]=m end
local function move() end
shadetree_service.position(S,spawn,move,Q)
shadetree_maintenance.position(S,spawn,move,Q)
direct.finish(S)
local bad,rays=0,0
for id,p in pairs(S.serviceTargets) do
 -- The gasket is squeezed between crossover and turbo here, turbo186 aims at it.
 if id~="turboGasket186" and (id:match("^turbo") or id:match("^fixturbo")) then
  rays=rays+1
  -- Straight down first, then from the fender, the grille and under the car.
  look(p)
  local hit=direct.pick(S,eye,f)
  local spots={p}
  local x=not id:match("^fix") and Z.kit186.shape(d,id) or {}
  for _,v in ipairs(x) do for _,q in ipairs(v.box and {v.box} or v) do spots[#spots+1]=S.mount+vec3(q[1]*.001,q[2]*.001,q[3]*.001) end end
  S.raise=1.2
  for _,e in ipairs({vec3(-.95,.15,.72),vec3(-.9,.62,.6),vec3(-.12,1.38,.68),vec3(-.55,.35,-1.05),vec3(.2,-.6,-1.05),vec3(0,1.05,-1)}) do for _,q in ipairs(spots) do
   if hit and hit.id==id then break end
   eye=S.mount+e;f=(q-eye):normalized();hit=direct.pick(S,eye,f)
  end end
  S.raise=nil
  if not hit or hit.id~=id then print(id,"hidden by",hit and hit.id);bad=bad+1 end
 end
end
print("inspection-off synthetic rays",rays)
assert(rays==32,rays)
local U=shadetree_tools1000
assert(U.select(d,"combo","1/2"))
local id="fixturbo621301"
assert(P.level(d,id)==3)
assert(not U.check(d,"service",id,-1,3))
assert(P.level(d,id)==3 and U.current(d).size=="1/2")
assert(U.select(d,"combo","9/16"))
assert(U.check(d,"service",id,-1,3))
assert(not P.act(S,"surgery","exhaust1",0))
assert(not Z.buy(d,30))
local corrupt=reload_save(d)
corrupt.catalog900.turbo.on.turbo76130=true
assert(not C.valid(corrupt))
corrupt=reload_save(d)
corrupt.catalog900.turbo.psi=99
assert(not C.valid(corrupt))
local engine={starterTorque=120,outputAV1=4000/9.549296586,ignitionCutTime=0,
 thermals={oilTemperature=87,coolantTemperature=85},cutIgnition=function(self,t)self.ignitionCutTime=t end}
local function neutral() engine.forcedInductionCoef=1 end
engine.supercharger={updateFixedStep=neutral}
powertrain={getDevice=function()return engine end}
electrics={values={throttle_input=1,ignitionLevel=2}}
shadetree_workshop={vitals=function(id,serial,rpm,psi,ot,wt,oil,coolant,wear,health,sys,p,efi)
 assert(efi and id==123 and serial==d.serial)
 Y.receive(d,sys)
 perf.receive(d,p)
 E.receive(d,efi)
end}
obj={getID=function()return 123 end,queueGameEngineLua=function(self,s)assert(loadstring(s))()end}
local function sync()
 local function unpackConfig(s)return assert(loadstring("return "..s))() end
 stgCarb.set(0,false,1,0,d.serial,4.8,100,0,0,nil,unpackConfig(Y.packet(d)),unpackConfig(perf.packet(d)),nil,unpackConfig(E.packet(d)))
end
local function drive(n)
 for i=1,n do
  stgCarb.updateGFX(1/60)
  engine.supercharger.updateFixedStep(1/60)
 end
 return engine.forcedInductionCoef
end
sync()
assert(engine.supercharger.updateFixedStep~=neutral)
local spooling=drive(10)
local full=drive(110)
local live=assert(Z.reading(d))
print("spooling",spooling,"full",full,"psi",live.psi,"iat F",live.iat,"rpm",live.rpm,"knock",live.knock)
assert(spooling>1 and full>spooling and live.psi>6.9 and live.iat>68 and live.rpm>30000)
local estimate=Z.estimate(Z.config(d),T.report(d),4000)
assert(math.abs(full-estimate.ratio)<.02)
electrics.values.throttle_input=0
drive(30)
assert(Z.reading(d).psi<.1)
stgCarb.set(0)
assert(engine.supercharger.updateFixedStep==neutral)
assert(not A.lift(d,"quad"))
for _,k in ipairs({"turboDial130","turboHose186","turboValve130","turboPipe186","turboCool130","turboDump130","turboDrain130","turboFeed186","turbo62130","turboGasket186","turboHot130"}) do
 if #(Z.kit186.bolts(d,k) or {})>0 then assert(not P.act(S,"service",k,0)) end
 for n=1,#(Z.kit186.bolts(d,k) or {}) do for i=1,3 do assert(P.turn(d,"fix"..k..n,-1)) end end
 assert(P.act(S,"service",k,0))
 assert(S.grip10=="unit_"..k)
 S.grip10=nil
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
assert(Z.size(d)==0 and not Z.fault(d))
assert(A.fault(d)==0)
print("turbo removed",D.pull(d).sweep.peakHP,"hp")
assert(bad==0,"hidden targets "..bad)
""")
