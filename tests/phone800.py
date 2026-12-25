"""Phone back end: payload shape, MotorMart listings, mail, bank, events, polled notifications and a save that never changes."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','machine700','career700','phone800'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,B,P,C=shadetree_assembly,shadetree_business,shadetree_phone800,shadetree_career700
local function dump(v,seen)
 if type(v)~="table" then return type(v)..":"..tostring(v) end
 seen=seen or {}
 assert(not seen[v],"cycle");seen[v]=true
 local keys={}
 for k in pairs(v) do keys[#keys+1]=k end
 table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
 local out={}
 for _,k in ipairs(keys) do out[#out+1]=tostring(k).."="..dump(v[k],seen) end
 seen[v]=nil
 return "{"..table.concat(out,",").."}"
end
local function str(s) return type(s)=="string" end

-- Older saves without a business record still give a complete payload.
local legacy=A.new()
local before=dump(legacy)
local p=P.payload(legacy)
assert(str(p.time) and p.day=="Friday" and p.time=="09:00" and p.cash=="")
for _,k in ipairs({"messages","bank","listings","events","contacts"}) do assert(type(p[k])=="table",k) end
assert(#p.listings==5 and #p.events>=1 and #p.contacts==3)
assert(P.notify(legacy)==nil and P.notify(nil)==nil)
assert(dump(legacy)==before,"legacy save untouched")

-- A File 09 career with a clock, a panel order and a machine shop order.
local d=A.new()
local b=B.ensure(d);b.economy=true;b.cash=20000;b.careerSlot=9
b.time600={minute=4*1440+9*60,pace=1}
assert(C.start(d,9,2))
local t=b.time600.minute
d.vehicle600={orders={{i=1,at=t+60}}}
d.machine700={log={"Fri 08:00   /   Block hot-tanked and galleries brushed"},order={pieces={block=true},jobs={{op="clean",at=t+30,done=false,paid=95}}}}
before=dump(d)
p=P.payload(d)
assert(p.time=="09:00" and p.day=="Friday" and p.cash=="$20000")
assert(#p.bank>=1 and p.bank[1].amount=="+$20000" and str(p.bank[1].label))
assert(#p.listings==5)
for _,l in ipairs(p.listings) do
 assert(str(l.title) and type(l.price)=="number" and l.price>0 and str(l.detail),l.title)
 local rows=shadetree_ownership600.rows(d,1)
 assert(rows[l.id].name==l.title and rows[l.id].action:find("^Buy"),"id is the MotorMart row")
end
local from={}
for _,m in ipairs(p.messages) do assert(str(m.from) and str(m.text) and str(m.time));from[m.from]=m end
assert(from["Hector Ruiz, MotorMart regular"] and from["Hector Ruiz, MotorMart regular"].time=="New")
assert(from["Machine shop"].time=="Fri 08:00" and from["Machine shop"].text:find("hot%-tanked"))
local ev={}
for _,e in ipairs(p.events) do assert(str(e.title) and str(e.detail));ev[e.title]=e.detail end
assert(ev["Race night at Alder"]:find("in 9h 00m"),ev["Race night at Alder"])
assert(ev["Machine shop work order"]:find("in 30 min"))
assert(not ev["Lease and loan"] and not ev["Loan payment"])
local panel
for k,v in pairs(ev) do if k:find("^Delivery") then panel=v end end
assert(panel and panel:find("in 1h 00m"),tostring(panel))
local names={}
for _,c in ipairs(p.contacts) do names[c.name]=true end
assert(names["Hector Ruiz"] and names["Rita Vance"] and not names["Marv Delgado"])
assert(dump(d)==before,"payload never writes")

-- Notifications: first poll primes, then one message per state change.
local function step(m)
 if m then b.time600.minute=m end
 before=dump(d)
 local n=P.notify(d)
 assert(dump(d)==before,"notify never writes")
 return n
end
assert(step()==nil)
assert(step()==nil)
assert(step(t+30)=="Machine shop   /   work order ready")
local n=step(t+60)
assert(n:find("^Delivery") and n:find("bay 2"),n)
assert(step(t+9*60)=="Race night at Alder is on until 22:00")
b.career700.truck,b.career700.engine,b.career700.acquired=nil,nil,2
assert(C.valid(d))
assert(step()=="Mail   /   new letter from Hector Ruiz, MotorMart regular")
assert(step()==nil)
-- Two changes in one second are queued, never lost.
d.machine700.order.back=t+16*60
assert(step(t+15*60+5)=="Good morning   /   Saturday")
assert(step()==nil)
b.time600.minute=t+16*60
d.vehicle600.orders[2]={i=1,at=t+16*60}
assert(step()=="Delivery   /   "..shadetree_coach600.items[1].label.." ready in bay 2")
assert(step()=="Courier   /   machined parts delivered")
assert(step()==nil)
p=P.payload(d)
for _,e in ipairs(p.events) do if e.title=="Machine shop work order" then assert(e.detail=="Courier delivered") end end

-- A different save primes again rather than replaying the last one.
local other=A.new()
B.ensure(other).time600={minute=10*1440,pace=1}
assert(P.notify(other)==nil)
other.business.time600.minute=11*1440
assert(P.notify(other)=="Good morning   /   Friday")
print("PASS legacy payload, career payload, listings by row, mail, bank, events, queued notifications and read-only save")
""")
