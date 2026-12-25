"""Vehicle API and GE prediction parity, 353 and 383, wear and recovery."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
mods=Path('mod/lua')
for key in ('top','bottom','fleet','assembly','dyno'):
    lua.globals()['shadetree_'+key]=lua.execute((mods/'ge/extensions/shadetree'/(key+'.lua')).read_text())
for key in ('stgCarb','stgPerformance'):
    lua.globals()[key]=lua.execute((mods/'vehicle/extensions'/(key+'.lua')).read_text())
lua.execute("""
local A,B,D=shadetree_assembly,shadetree_bottom,shadetree_dyno
local P,C=stgPerformance,stgCarb
local d=A.new();d.bottom=B.new()
local base={}
for i,x in ipairs({297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}) do base[750+i*250]=x end
local e={torqueCurve=base,idleAV=65,idleAVOverwrite=0,outputAV1=70,ignitionCutTime=0,thermals={coolantTemperature=90,oilTemperature=90}}
function e:cutIgnition(t) self.ignitionCutTime=t end
powertrain={getDevice=function() return e end}
v={config={parts={barstow_engine="barstow_engine_v8_353"}}}
electrics={values={}}
local stock=D.pull(d)
assert(math.abs(stock.ci-352.86)<.01 and stock.peakNm==426)
local function run(style)
  d.bottom=B.new(style)
  local b=d.bottom
  local r=D.pull(d)
  assert(r and r.peakHP>100 and #r.points==17)
  local t=d.top
  local _,id,factor=A.effect(d)
  assert(P.apply(id,factor,t.cam,t.head[1],t.head[2],t.offset,r.ci,r.cr,b.stroke))
  for _,p in ipairs(r.points) do assert(math.abs(e.torqueCurve[p.rpm]-p.nm)<.01) end
  return r
end
for _,k in ipairs({'carb','sport','quad'}) do
 d.loc.carb=6;d.loc.sport=7;d.loc.quad=9;d.loc[k]=0
 d.loc.iron=k=='quad' and 8 or 0;d.loc.dual=k=='quad' and 0 or 8
 for cam=1,5 do for l=1,3 do for r=1,3 do for tooth=-1,1 do
   d.top.cam=cam;d.top.head={l,r};d.top.offset=tooth
   local a=run('353')
   local b=run('383')
   assert(b.peakNm>a.peakNm)
   if cam==3 and l==2 and r==2 and k=='quad' and tooth==0 then
     print('Street 353 / 383 peak Nm',a.peakNm,b.peakNm,'HP',a.peakHP,b.peakHP)
   end
 end end end end
end
P.apply('stock');assert(e.torqueCurve==base)
local sample,n={},0
shadetree_workshop={vitals=function(...) sample={...};n=n+1 end}
obj={getID=function()return 42 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end}
local function sim(time)
 for _=1,time*50 do
   e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
   C.updateGFX(.02)
 end
end
local function set(serial,oil,coolant,wear,risk)
 C.set(0,false,1,0,serial,oil,coolant,wear,risk)
end
set(1,5,100,0,8)
sim(4)
assert(sample[1]==42 and sample[2]==1 and sample[4]>27 and sample[5]==194 and sample[6]==194 and sample[9]==0)
e.outputAV1=0;sim(1);assert(sample[4]==0 and sample[9]==0)
e.outputAV1=350
set(2,5,100,0,1);sim(2);assert(sample[4]==0 and sample[9]==0)
sim(3);assert(sample[9]>0 and sample[9]<50)
sim(22);print("seizure",sample[9],e.ignitionCutTime);assert(sample[9]==100 and e.ignitionCutTime>0)
set(2,5,100,0,0);sim(4);assert(sample[9]==0 and e.ignitionCutTime==0)
set(3,5,100,0,2);sim(5);assert(sample[7]<5)
set(4,5,0,0,0);sim(50);assert(sample[6]>235 and sample[9]>0)
set(5,5,100,0,4);sim(16);assert(sample[9]>0)
C.onReset();sim(1);assert(sample[2]==5)
e.outputAV1=630;set(6,5,100,0,8);sim(9);assert(sample[9]>0)
C.onExtensionUnloaded();local old=n;sim(5);assert(old==n)
print('PASS 810 curves and 13770 dyno samples; native temperatures, wear, seizure, leaks, recovery, overspeed flags and cleanup')
""")
