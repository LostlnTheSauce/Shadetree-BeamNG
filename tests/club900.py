"""Club week: legacy saves, skip-to-day, sign-in snapshots, objectives from records, prizes, week roll, trophies, pins, rollback and read-only views."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','racing','club900'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,B,K,C=shadetree_assembly,shadetree_business,shadetree_club900,shadetree_clock600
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
local function has(list,field,pattern)
 for _,v in ipairs(list) do if str(v[field]) and v[field]:find(pattern) then return v end end
end
local function shape(d)
 for _,m in ipairs(K.messages(d)) do assert(str(m.from) and str(m.text) and str(m.time)) end
 for _,s in ipairs(K.summary(d)) do assert(str(s.title) and str(s.detail)) end
 local rows=K.rows(d)
 assert(#rows==20)
 for _,r in ipairs(rows) do assert(str(r.name) and str(r.spec) and str(r.tip) and (r.action==nil or str(r.action))) end
 return rows
end
local function drag(t) t.kind="drag";t.course="Alder";t.samples={};t.build="b";t.result=t.result or "Time trial";t.date="2026-12-19 "..t.elapsed;return t end

-- Legacy save: valid, complete rows, empty views, nothing written.
local legacy=A.new()
local before=dump(legacy)
assert(K.valid(legacy))
local rows=shape(legacy)
assert(rows[1].spec=="Club events off" and rows[1].action==nil and rows[8].action=="Join the club" and rows[9].spec=="Locked")
assert(#K.summary(legacy)==0 and #K.messages(legacy)==0 and #K.update(legacy)==0)
assert(dump(legacy)==before,"legacy untouched")

-- Economy shop, Friday 09:00 week 0.
local d=A.new()
local b=B.ensure(d);b.economy=true;b.cash=1000;b.journal=b.journal or {}
b.time600={minute=4*1440+9*60,pace=1}
before=dump(d)
assert(not K.buy(d,1) and dump(d)==before,"must join first")
assert(K.buy(d,8) and b.club900.on and b.club900.week==0 and K.valid(d))
rows=shape(d)
assert(rows[5].action=="Skip to Friday" and rows[5].spec:find("in 9h 00m"),rows[5].spec)
before=dump(d);shape(d);K.summary(d);K.messages(d)
assert(dump(d)==before,"views never write")

-- Monday listings: skip, sign in, objective from the journal, claim.
assert(K.buy(d,1))
assert(C.day(d)==1 and C.hour(d)==8 and b.club900.week==1)
assert(K.rows(d)[1].action=="Sign in")
assert(K.buy(d,1) and b.club900.entered.mon)
before=dump(d)
local ok,msg=K.buy(d,1)
assert(not ok and msg:find("Objective") and dump(d)==before)
table.insert(b.journal,1,{name="Earl's counter",spec="Mon 09:00    /    -40 USD",tip="Plugs"})
assert(K.rows(d)[1].action=="Claim prize" and has(K.messages(d),"text","objective met"))
local cash,rep=b.cash,b.rep500 or 0
assert(K.buy(d,1))
assert(b.cash==cash+50 and b.rep500==rep+1 and b.journal[1].name=="Club   /   Monday listings" and b.journal[1].spec:find("%+50 USD"))
assert(K.rows(d)[1].spec=="Claimed" and not K.buy(d,1))

-- Wednesday test & tune preselects racing, a new clean pass claims, trophies latch.
assert(K.buy(d,3) and C.day(d)==3 and C.hour(d)==12)
table.insert(b.journal,1,{name="old",spec="x",tip="y"})
assert(K.buy(d,3) and b.racing500.mode==1)
assert(K.rows(d)[3].action==nil)
table.insert(b.racing500.runs,1,drag({valid=true,elapsed=13.8,quarter=13.8,mph=101}))
assert(K.rows(d)[3].action=="Claim prize")
assert(K.buy(d,3))
local tr=b.club900.trophies
assert(tr.slip and tr.thirteen and not tr.eleven and b.club900.last)
assert(has(K.messages(d),"text","^Trophy case"))

-- Pins: earned only, toggle, whiteboard.
assert(K.rows(d)[9].action=="Pin" and K.rows(d)[11].action==nil)
assert(K.buy(d,9) and K.rows(d)[9].spec:find("Pinned") and K.rows(d)[9].action=="Unpin")
assert(not K.buy(d,11))
assert(has(K.summary(d),"title","^Pinned   /   First time slip"))
assert(K.buy(d,9) and #b.club900.pinned==0 and K.buy(d,9))

-- Friday grudge: personalized rival message, live win claims.
assert(K.buy(d,5) and C.day(d)==5 and C.hour(d)==18)
table.insert(b.racing500.runs,1,drag({valid=true,elapsed=13.5,quarter=13.5,physical=true,win=false,opponent="Ray"}))
local m=K.messages(d)[1]
assert(m.from=="Ray" and m.text:find("Ray"),m.text)
assert(K.buy(d,5) and b.racing500.mode==19)
assert(K.rows(d)[5].action==nil)
table.insert(b.racing500.runs,1,drag({valid=true,elapsed=13.4,quarter=13.4,physical=true,win=true,opponent="Dale"}))
assert(K.buy(d,5) and b.club900.trophies.live)
assert(K.rows(d)[4].action=="Skip to Thursday" and K.rows(d)[4].spec:find("days"))

-- Rollback: a failure mid-action leaves the save as it was.
local skip=C.skip
C.skip=function() error("boom") end
before=dump(d)
ok,msg=K.buy(d,2)
assert(not ok and dump(d)==before,msg)
C.skip=skip

-- Perfect week on Sunday from a sale.
for _,k in ipairs({"tue","thu","sat"}) do b.club900.entered[k]={at=0,s="",j=""};b.club900.claimed[k]=true end
assert(K.valid(d))
assert(K.buy(d,7) and C.day(d)==7 and K.buy(d,7))
table.insert(b.journal,1,{name="Swap meet sale",spec="Sun 09:00    /    +300 USD",tip="Spare heads"})
assert(K.rows(d)[7].action=="Claim prize")
ok,msg=K.buy(d,7)
assert(ok and b.club900.perfect==1 and b.club900.trophies.perfect and msg:find("Trophy"),msg)
assert(has(K.summary(d),"detail","7 of 7"))

-- Pin limit.
assert(K.buy(d,10) and K.buy(d,12))
ok,msg=K.buy(d,18)
assert(not ok and msg:find("Unpin"))

-- New week clears sign-ins, keeps totals and trophies.
local total=b.club900.total
assert(K.buy(d,1) and b.club900.week==2 and next(b.club900.claimed)==nil and next(b.club900.entered)==nil)
assert(b.club900.total==total and b.club900.trophies.slip and K.rows(d)[1].action=="Sign in")

-- Sandbox pays reputation only.
b.economy=false
assert(K.buy(d,1))
table.insert(b.journal,1,{name="Parts",spec="Sandbox",tip="x"})
cash=b.cash
assert(K.buy(d,1) and b.cash==cash and b.journal[1].spec:find("Sandbox"))

-- Validation.
assert(K.valid(d))
b.club900.pinned[4]="pole";assert(not K.valid(d));b.club900.pinned[4]=nil
b.club900.claimed.tue=true;assert(not K.valid(d));b.club900.claimed.tue=nil
b.club900.trophies.bogus="x";assert(not K.valid(d));b.club900.trophies.bogus=nil
assert(K.valid(d) and not K.valid(nil))

-- Off hides events and keeps the trophy case.
assert(K.buy(d,8) and not b.club900.on)
rows=shape(d)
assert(rows[1].spec=="Club events off" and rows[8].action=="Join the club" and rows[9].action=="Unpin")
assert(not K.buy(d,2) and #K.messages(d)==0 and has(K.summary(d),"title","^Trophy case"))
assert(K.buy(d,9))
print("PASS club week: legacy, skip, sign-in, objectives, prizes, week roll, trophies, pins, rollback, sandbox, validation")
""")
