"""0.8.8 extended dyno sweep. Legacy 17-point pulls, saved-run shape and GE/vehicle parity stay unchanged.
The sweep continues past 5,000 rpm to the limiter or a piston-speed limit. Vehicle parity above 5,000 uses
the integration contract: torqueCurve[k]*stgCarb.high(k) after stgCarb.physics(result.sweep.physics).
Run from the project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
mods=Path('mod/lua')
for key in ('top','bottom','fleet','assembly','dyno'):
    lua.globals()['shadetree_'+key]=lua.execute((mods/'ge/extensions/shadetree'/(key+'.lua')).read_text(encoding='utf-8-sig'))
for key in ('stgCarb','stgPerformance'):
    lua.globals()[key]=lua.execute((mods/'vehicle/extensions'/(key+'.lua')).read_text(encoding='utf-8-sig'))
lua.execute("""
local A,B,D,P,C=shadetree_assembly,shadetree_bottom,shadetree_dyno,stgPerformance,stgCarb
local fmt=string.format
local function close(x,y,tol,msg) assert(math.abs(x-y)<(tol or .01),(msg or "")..": "..x.." vs "..y) end
-- Vehicle curve with jbeam-style torque past 5,000 rpm.
local base={}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do base[750+i*250]=x end
for i,x in ipairs({280,251,222,195,170,147,126,107}) do base[5000+i*250]=x end
local e={torqueCurve=base,idleAV=65,idleAVOverwrite=0,outputAV1=70,ignitionCutTime=0,thermals={coolantTemperature=90,oilTemperature=90}}
function e:cutIgnition(t) self.ignitionCutTime=t end
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
electrics={values={}}

-- No hard dependency: neutral until a valid packet, invalid packets rejected.
assert(C.high(6000)==1 and C.high(nil)==1)
assert(not C.physics("1,2,3") and not C.physics("0.9,1,1,1,1,1,1,1,1") and not C.physics("1,1,1,1,1,1,1,1,9") and not C.physics(nil))
assert(C.high(6500)==1)

local d=A.new();d.bottom=B.new()
local stock=assert(D.pull(d))
assert(#stock.points==17 and stock.peakNm==426 and stock.sweep.source=="estimate")
assert(stock.sweep.physics=="1,1,1,1,1,1,1,1,1","factory combination must be neutral: "..stock.sweep.physics)
assert(stock.sweep.points[#stock.sweep.points].rpm==6250 and stock.sweep.limit==6500)
for i,q in ipairs(stock.points) do
  assert(stock.sweep.points[i]==q)
  -- Raw pull points now carry net crank estimates. The save projects them into rpm/nm/hp.
  close(q.crankNm,math.max(0,q.nm-22-.027*q.rpm*math.pi/30),.001,"crank torque")
  close(q.crankHP,q.crankNm*q.rpm/7120.91,.001,"crank hp")
  for k in pairs(q) do assert(k=="crankNm" or k=="crankHP" or k=="rpm" or k=="nm" or k=="hp" or k=="boost" or k=="iat","raw pull point gained "..k) end
end
close(stock.sweep.points[18].nm,270.243750,.001,"353m upper estimate")
assert(not D.vehicleBase("5000:250,5250:1") and not D.vehicleBase(nil))

-- stgCarb reports the untouched vehicle curve once. GE then uses it.
local queued=0
obj={getID=function() return 42 end,queueGameEngineLua=function(_,cmd) queued=queued+1;assert(loadstring(cmd))() end}
local saved=base[1000]
base[1000]=292.012345
C.set(0,false,1,0);C.set(0,false,1,0)
assert(queued==1,"base reported "..queued.." times")
stock=D.pull(d)
assert(stock.sweep.source=="vehicle")
close(stock.sweep.points[18].nm,280,.001,"vehicle base")
for _,q in ipairs(stock.sweep.points) do close(q.nm,base[q.rpm],.001,"stock rpm "..q.rpm) end

close(stock.points[1].nm,292.012345,1e-6,"live low rpm")
assert(D.vehicleBase("5000:306,5250:280,5500:251,5750:222,6000:195,6250:170,6500:147,6750:126,7000:107"))
base[1000]=saved
close(D.pull(d).points[1].nm,saved,.001,"older vehicle packet")
-- Thirteenth set argument carries the packet. Older twelve-argument calls keep it.
assert(C.set(0,false,1,0,nil,nil,nil,nil,nil,nil,nil,nil,"1,1.1,1.2,1.2,1.2,1.2,1.2,1.2,1.2")==nil)
close(C.high(5125),1.05,1e-9,"interpolation");close(C.high(7400),1.2,1e-9,"beyond 7000")
C.onReset();close(C.high(6000),1.2,1e-9,"after reset")

local function pull(style)
  d.bottom=B.new(style)
  local r=assert(D.pull(d))
  local t=d.top
  local _,id,factor=A.effect(d)
  assert(#r.points==17)
  assert(C.physics(r.sweep.physics),r.sweep.physics)
  assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,d.bottom.stroke))
  for i,q in ipairs(r.sweep.points) do
    if i<=17 then assert(q==r.points[i]);close(e.torqueCurve[q.rpm],q.nm,.01,"legacy") end
    close(e.torqueCurve[q.rpm],q.nm,.01,fmt("vehicle %s %d",style,q.rpm))
    assert(q.nm>=0 and q.rpm<=r.sweep.safeRPM and q.rpm<r.sweep.limit)
  end
  assert(r.sweep.peakHP>=r.peakHP and r.sweep.peakNm>=r.peakNm)
  return r
end
local function fit(k)
  d.loc.carb=6;d.loc.sport=7;d.loc.quad=9;d.loc[k]=0
  d.loc.iron=k=="quad" and 8 or 0;d.loc.dual=k=="quad" and 0 or 8
end
local pulls,samples=0,0
for _,k in ipairs({"carb","sport","quad"}) do
  fit(k)
  for cam=1,5 do for l=1,3 do for r=1,3 do for tooth=-1,1 do
    d.top.cam=cam;d.top.head={l,r};d.top.offset=tooth
    for _,style in ipairs({"353","383"}) do
      local x=pull(style);pulls=pulls+1;samples=samples+#x.sweep.points
    end
  end end end end
end
P.apply("stock");assert(e.torqueCurve==base)

-- Breathing plausibility on the same block.
local function combo(k,cam,head)
  fit(k);d.top.cam=cam;d.top.head={head,head};d.top.offset=0
  d.bottom=B.new("353")
  return assert(D.pull(d))
end
local function at(r,rpm) for _,q in ipairs(r.sweep.points) do if q.rpm==rpm then return q end end end
local factory=combo("carb",1,1)
local race=combo("quad",5,3)
local choked=combo("carb",5,1)
print(fmt("factory  %5.1f hp @%d   race 4V %5.1f hp @%d   race on factory iron/2V %5.1f hp @%d",
  factory.sweep.peakHP,factory.sweep.hpRPM,race.sweep.peakHP,race.sweep.hpRPM,choked.sweep.peakHP,choked.sweep.hpRPM))
assert(race.sweep.hpRPM>5000 and race.sweep.hpRPM>factory.sweep.hpRPM,"long cam and ported heads must peak past 5,000")
assert(at(race,6000).breathing>at(choked,6000).breathing,"restricted ports and carb must cap high-rpm breathing")
local inlet={}
for i,k in ipairs({"carb","sport","quad"}) do inlet[i]=at(combo(k,4,3),6000).breathing end
assert(inlet[1]<inlet[2] and inlet[2]<inlet[3],fmt("carb capacity %.3f / %.3f / %.3f",inlet[1],inlet[2],inlet[3]))
local cams={}
for i=1,5 do cams[i]=at(combo("quad",i,3),6250).breathing end
-- Adjacent mild cams can trade places as spring float arrives. Broad steps cannot.
for _,i in ipairs({3,5}) do assert(cams[i]>cams[i-2],fmt("cam %d breathing %.3f below cam %d %.3f",i,cams[i],i-2,cams[i-2])) end
-- Direct model checks: float, friction, lift on the port and timing.
local k={ci=352.86,stroke=3.51,flow=240,lift=.48,valve=1.94,duration=221,offset=0,overlap=62,capacity=650,dcr=8,float=6200}
local function with(key,value) local c={} for a,b in pairs(k) do c[a]=b end c[key]=value;return c end
local B6=D.breathing(6500,k)
assert(D.breathing(6500,with("float",5400))<B6*.9,"valve float")
assert(D.breathing(6500,with("stroke",4))/D.breathing(5000,with("stroke",4))<B6/D.breathing(5000,k),"friction")
assert(D.breathing(6500,with("lift",.40))<B6,"lift at the valve")
assert(D.breathing(6500,with("offset",1))<B6 and D.breathing(6500,with("offset",-1))>B6,"cam timing")
assert(D.breathing(3000,with("dcr",9))>D.breathing(3000,k),"cylinder pressure")
-- A cast crank on a long stroke stops the sweep at the piston-speed limit.
d.bottom=B.new("383");fit("quad");d.top.cam=4;d.top.head={3,3}
d.bottom.stroke=4.25;d.bottom.rod=5.4;d.bottom.forged=false
assert(not D.pull(d),"impossible rotating assembly")
assert(D.safeRPM(4.25,8)==6000 and D.safeRPM(3.51,8)==7000)
print(fmt("PASS %d extended pulls, %d sweep samples with vehicle parity, neutral factory curve and breathing checks",pulls,samples))
""")
