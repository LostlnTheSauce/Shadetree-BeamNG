"""Exercise catalog data and checkout using actual shops in a simulated session."""
from pathlib import Path
exec(Path('tests/toolbox112.py').read_text(encoding='utf-8-sig').split('vm.execute("""\nshadetree_scenarios=nil')[0])
for name in 'accessories systems parts desktop undercar running600 trackheat900 desk500'.split():
    vm.globals()['shadetree_'+name]=vm.execute((d/(name+'.lua')).read_text(encoding='utf-8-sig'))
vm.execute("""
shadetree_scenarios=nil
shadetree_systems.sound=function() end
guihooks={trigger=function() end}
gameplay_walk={isWalking=function() return true end}
local W=shadetree_workshop
local d=shadetree_assembly.new()
local b=shadetree_business.ensure(d)
b.economy=true;b.cash=12000
local s={data=d,id=1,centre=vec3(0,0,0),rot=Q,rear1000=true,pos={},mount=vec3(0,0,0)}
W.fixture(s)
assert(W.computer("open"))
local c=s.computer
assert(c.app==0 and #c.market>100 and #c.market<1000)
snapshot=reload_save(c)
assert(W.computer("app",60))
local function find(name)
 for i,v in ipairs(c.market) do if v.name==name then return c.marketVersion*1000+i,v end end
 error("Missing "..name)
end
local function order(name)
 local id,item=find(name)
 local cash=b.cash
 assert(W.computer("order",id))
 assert(b.cash==cash-(item.price or 0),name.." / "..tostring(c.message))
 assert(not W.computer("order",id) and b.cash==cash-(item.price or 0))
end
local function checkAll()
 local original=reload_save(d)
 local source=shadetree_desk500
 local blocked,ordered=0,0
 for _,row in ipairs(source.market(original)) do
  local test=reload_save(original)
  local ok,msg=source.order(test,row)
  if ok then
   ordered=ordered+1
   assert(test.business.cash==original.business.cash-(row.price or 0),row.name)
   assert(shadetree_assembly.valid(test),row.name)
  else
   assert(msg=="Order wet plate kit first" or msg=="Order a complete Roots kit first",msg)
   assert(test.business.cash==original.business.cash)
   blocked=blocked+1
  end
 end
 print("PASS isolated purchases",ordered,"prerequisites",blocked)
end
checkAll()
local stale=find("Street fuel pump")
s.primary1000=true
assert(W.computer("order",stale) and b.cash==12000 and not d.aux)
s.primary1000=nil
assert(not W.computer("order",stale))
order("Street fuel pump")
assert(d.aux.nextFit.pump==2 and d.aux.fitted.pump==1)
shadetree_maintenance={}
assert(shadetree_assembly.serviceAction(d,"auxpump",0))
assert(shadetree_assembly.serviceAction(d,"auxfan",0))
assert(W.computer("app",0))
local _,r=find("Street fuel pump")
assert(r.mounted=="Empty" and r.nextPart==r.name)
emptyMounts=reload_save(c)
assert(shadetree_assembly.serviceAction(d,"auxpump",0))
assert(shadetree_assembly.serviceAction(d,"auxfan",0))
assert(d.aux.fitted.pump==2 and d.aux.fitted.fan==1)
assert(W.computer("app",60))
assert(select(2,find("Street fuel pump")).mounted=="Street fuel pump")
shadetree_maintenance=nil
order("Adjustable regulator")
order("Shorty headers")
order("Spark plug")
order("Cascade 6-71")
order("Wet plate kit")
order("3.73 final drive")
order("Tri-County 500 vacuum")
assert(W.cancel800() and c.app==0)
assert(not W.computer("order",find("Shorty headers")))
print("PASS",#c.market,"live listings, upgrades, cash, duplicate order rejection and back")
""")

