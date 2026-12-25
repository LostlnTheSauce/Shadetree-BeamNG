"""Inspection off. Physical installation, saved garage, matched dyno + live packet."""
from pathlib import Path
import json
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
for i=1,9 do
 assert(Z.buy(d,i))
 assert(not Z.buy(d,i))
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
assert(base.sweep.peakHP==D.pull(d).sweep.peakHP)
local function seat(i)
 local r=Z.parts120(d)[i]
 S.serviceTargets={}
 S.grip10="unit_"..r.key
 S.service=true
 Z.position120(S,Q,function()end,function(...)return S.mount+vec3(...)end,vec3(0,0,-55))
 S.service=false
 look(S.serviceTargets[r.id])
 local ok,msg=B.act(S,"use",0)
 assert(ok,r.id.." "..tostring(msg))
 if r.bolts then
  assert(P.fault(d))
  assert(not P.turn(d,"fix"..r.id..1,0))
  assert(P.turn(d,"fix"..r.id..1,1))
  assert(not P.act(S,"service",r.id,0))
  assert(P.turn(d,"fix"..r.id..1,-1))
  unbolt(r.id,1)
 end
 assert(A.valid(d) and B.valid(d) and C.valid(d))
end
seat(1)
assert(Z.fault(d) and not D.pull(d))
local first=reload_save(d)
for j=2,4 do
 d=reload_save(first);S.data=d
 seat(j)
 assert(not Z.fit120(d,Z.parts120(d)[j==2 and 3 or 2],true))
 assert(Z.fault(d))
 seat(5);seat(6);seat(7)
 assert(not A.fit(d,"base"))
 assert(Z.fault(d))
 seat(8)
 assert(not Z.fault(d))
 local stock=assert(D.pull(d))
 assert(Z.target(d)==4)
 seat(9)
 for i=1,3 do assert(Z.buy(d,11)) end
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
Path("tests/fixtureTurbo130.json").write_text(json.dumps(fixture.plain(vm.globals().test130),allow_nan=False),encoding='ascii')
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
 if id:match("^turbo") or id:match("^fixturbo") then
  rays=rays+1
  look(p)
  local hit=direct.pick(S,eye,f)
  if not hit or hit.id~=id then print(id,"hidden by",hit and hit.id);bad=bad+1 end
 end
end
print("inspection-off synthetic rays",rays)
assert(rays==11)
local U=shadetree_tools1000
assert(U.select(d,"combo","9/16"))
local id="fixturbo621301"
assert(P.level(d,id)==3)
assert(not U.check(d,"service",id,-1,3))
assert(P.level(d,id)==3 and U.current(d).size=="9/16")
assert(U.select(d,"combo","1/2"))
assert(U.check(d,"service",id,-1,3))
assert(not P.act(S,"surgery","exhaust1",0))
assert(not Z.buy(d,12))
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
for _,k in ipairs({"turboDial130","turboValve130","turboCool130","turboDump130","turboDrain130","turbo62130","turboHot130"}) do
 if k=="turbo62130" or k=="turboHot130" then unbolt(k,-1) end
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
