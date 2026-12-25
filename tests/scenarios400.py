"""Career creation, save isolation and fail-closed behaviour."""
from lupa.lua51 import LuaRuntime
from pathlib import Path
vm=LuaRuntime()
vm.execute("function vec3(...) return {} end")
src=Path('mod/lua/ge/extensions/shadetree')
for k in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','undercar','running600','coach600','ownership600','scenarios'):
 vm.globals()['shadetree_'+k]=vm.execute((src/(k+'.lua')).read_text(encoding='utf8'))
vm.execute("""
local C,A,F=shadetree_scenarios,shadetree_assembly,shadetree_fleet
local storage={}
FS={fileExists=function(_,f)return storage[f]~=nil end}
jsonReadFile=function(f)return storage[f] end
jsonWriteFile=function(f,d)storage[f]=d;return true end
guihooks={trigger=function()end}
assert(C.active()==1)
local home=C.paths()
local d=A.new()
assert(C.matches(d,home))
storage[home]=d
assert(#C.payload().rows==10 and C.payload().rows[7].cash==0)
for n=2,7 do
 for j=1,4 do
  local t=assert(C.build(n,j),"scenario "..n)
  assert(A.valid(t))
  if n==2 then assert(A.fault(t)==-1,"runner "..j)
  elseif n==3 or n==4 or n==7 then
   assert(t.service.stage=="stand" and #t.rack==0)
   if n==4 or n==7 then assert(t.top.stock[n==4 and 9 or 6]==2 and t.bottom.stock[3]==1 and t.top.stock[1]==1) end
   if n==7 then
    local v,c=t.vehicle600,t.business.car500
    assert(v.bare and not t.business.economy and c.postLift and c.managed)
    for _,f in ipairs(shadetree_coach600.fields) do assert(v.panels[f.k]==0 and (f.stock==0 or v.owned[f.k.."1"])) end
    for k,n in pairs(v.running.parts) do assert(n==0,k) end
    for k,n in pairs(v.running.wear) do assert(n==0,k) end
    for i=1,4 do assert(c.wheels[i]==0 and c.lugs[i]==0 and v.running.air[i]) end
    assert(c.gearbox==0 and c.flywheel==0 and c.shaft==0 and c.diff==0 and c.owned.gearbox1 and c.owned.front1 and c.owned.rear1)
    assert(not t.bottom.crank and t.top.cam==0 and t.top.head[1]==0 and not t.spark.dist and not t.links.pump)
    assert(t.bottom.stock[5]==8 and t.bottom.stock[7]==8 and t.bottom.oil==0 and t.bottom.coolant==0)
    for k,n in pairs(t.systems.fitted) do assert(n==0,k) end
    for k,n in pairs(t.systems.links) do assert(not n,k) end
    assert(t.systems.staged.radiator==1 and t.systems.staged.battery==1)
   end
   assert(F.buy(t,3) and F.swap(t,1) and t.business.careerSlot==n)
  -- 05 is a rough car since 0.98. It may stumble but must always run.
  elseif n==5 then assert(A.fault(t)>=0)
  else assert(A.fault(t)==0) end
 end
 C.open()
 assert(C.prepare(n,jsonWriteFile))
 C.select(n)
 local f=C.paths()
 assert(not C.matches(d,f))
 assert(C.matches(storage[f],f))
 assert(C.remember())
 assert(C.prepare(n,function() error("overwriting") end))
 C.close()
 assert(not C.prepare(n,jsonWriteFile))
end
C.open()
local s=C.paths()
storage[s]="corrupt"
assert(not C.prepare(7,jsonWriteFile))
assert(storage[s]=="corrupt")
assert(storage[home]==d)
assert(not C.prepare(-1,jsonWriteFile))
assert(C.prepare(1,jsonWriteFile))
C.select(1)
assert(C.matches(d,home))
print('PASS 6 isolated starts, stripped shell stock, 4 nonrunner variants, fleet swaps, career persistence and corrupt-slot protection')
""")
