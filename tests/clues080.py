"""Engine complaints, Apprentice tips and the tests that answer them.
Uses generated orders and in-memory saves. Enjoyment needs a player."""
from pathlib import Path
exec(Path('tests/ana510.py').read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
for n in ("metering900","career500"):
    vm.globals().extensions=vm.table()
    vm.globals()["shadetree_"+n]=vm.execute((src/(n+".lua")).read_text(encoding="utf8"),name=n)
vm.globals().extensions=None
vm.execute("""
local A,C,K,H,D=shadetree_assembly,shadetree_career500,shadetree_stand1000,shadetree_health,shadetree_diagnosis
local catalog,J=require("stgComplaints060").engine,require("stgStand530")
local function has(s,x) return s:find(x,1,true)~=nil end
local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function career()
 local d=A.new()
 C.rows(d,4)
 local b=d.business
 b.economy,b.rep500,b.cash=true,500,20000
 b.career500.seed=6245616
 return d,b,b.career500
end
-- Post one chosen complaint without rerolling the rest of the board.
local function post(c,key,voice)
 c.offers[1]={n=100,k=1,cap=3,t=os.time(),wear530=J.id(key,1,100) and true or nil,
  call060={n=100,key=key,cust=3,voice=voice or 1}}
end
-- Owners describe what they notice. Parts and shop readings are verdicts.
local verdict={"pushrod","lifter","bearing","valve","gasket","camshaft","timing","copper","leak-down","compression",
 "psi","vacuum","oil pump","water pump","piston","rocker","manifold","diaphragm","connecting rod","jet","jets","float","needle","choke",
 "accelerator","seal","seals","chain","ring","rings","bore","pump","pumps","cam","spring","springs"}
local lines,smells={},{}
for key,set in pairs(catalog) do
 assert(#set==8,key)
 local n=0
 for _,s in ipairs(set) do
  assert(not lines[s] and #s<=100,key.." / "..s)
  lines[s]=true
  local low=s:lower()
  for _,x in ipairs(verdict) do assert(not low:find("%f[%a]"..x.."%f[%A]"),key.." gives away "..x) end
  if has(low,"smell") or has(low,"stink") then n=n+1 end
 end
 assert(n<8,key.." always smells")
 if n>0 then smells[key]=true end
end
for _,k in ipairs({"plug","pvsplit","wetbowl","gasket","waterpump","rings","lidseal"}) do assert(smells[k],k) end
print("PASS",count(lines),"complaints name no failed part or reading,",count(smells),"faults include a smell")

local d,b,c=career()
local function hint(key) post(c,key);return C.job(d,100,1,3).hint end
for _,set in ipairs({{"invalve","exvalve","gasket"},{"bearing","pump","mains"},{"rings","bore"},
 {"jetclog","pumptear","pvsplit"},{"lidseal","frontseal","timingseal","panseal"}}) do
 for _,key in ipairs(set) do assert(hint(key)==hint(set[1]),key) end
end
for key in pairs(catalog) do assert(#hint(key)>40 and #hint(key)<=240,key) end
-- The second symptom keeps its seeded roll. Only the joining words vary.
c.offers={}
local first=C.job(d,9,1,1,false)
assert(first.fix[1]==35 and first.extra==67)
local seen={}
for n=4,240 do
 local j,again=C.job(d,n,1,2,false),C.job(d,n,1,2,false)
 assert(j.say==again.say and j.fix[1]==again.fix[1] and j.extra==again.extra and j.extraSev==again.extraSev)
 if j.extraKey then
  local tail=({"I also noticed %s.","There's %s too.","Lately there's been %s as well."})[n%3+1]
  tail=" "..tail:format(j.secondary)
  assert(j.say:sub(-#tail)==tail,j.say)
  seen[n%3]=true
 else assert(not j.secondary) end
end
assert(count(seen)==3)
print("PASS shared tips and three ways to mention a second symptom, seeded faults unchanged")

-- Real drop-offs, on the stand card and the laptop, at every help level.
for key in pairs(catalog) do
 local d,b,c=career()
 post(c,key,5)
 assert(C.buy(d,2,4),key)
 local x=assert(K.project(d),key)
 local jr=assert(C.bench290(x),key)
 local j=C.job(d,100,1,3)
 assert(j.keys[1]==key and J.read(x,jr.fix[1])>=72,key)
 for mode=1,3 do
  b.mode=mode
  local g=C.guide290(x)
  assert(g.objective==j.say and not g.focus,key)
  if key~="lifter" and key~="pushrod" then assert(has(g.tip,j.hint)==(mode==1),key.." "..mode) end
  if mode>1 then assert(g.tip=="Look under Parts on the laptop. Coming to you shows when it lands.",g.tip) end
  local row
  for _,r in ipairs(C.rows(d,4)) do if r.work511 and r.work511.serial==jr.serial then row=r end end
  assert(row and has(row.tip,j.say) and has(row.tip,j.hint)==(mode==1),key)
 end
 local y=reload_save(d)
 assert(C.valid(y) and C.job(y,100,1,3).say==j.say,key)
end
print("PASS",count(catalog),"accepted jobs keep the complaint and show technique only in Apprentice")

-- Do not let an open engine act as a parts detector on the work card.
do
 local d,b,c=career()
 post(c,"jetclog")
 local R=shadetree_metering900.rebuild065
 assert(C.buy(d,2,4))
 local x=K.project(d)
 local h=x.carb065[A.installed(x)]
 local order=C.bench290(x)
 local function openView()
  local a=C.guide290(x)
  assert(a.objective==C.job(d,100,1,3).say)
  assert(K.commit(d,x))
  for _,r in ipairs(C.rows(d,4)) do
   if r.work511 and r.work511.serial==order.serial then
    assert(not has(r.lines[6],"Complaint repaired") and has(r.lines[6],"Reassemble"))
    assert(not r.work511.ready)
    return r.tip
   end
  end
  error("missing view")
 end
 h.bowl1=false
 local t=openView()
 h.jets1,h.mate1=0,0
 assert(openView()==t)
 h.bowl1=0
 assert(not R.symptom(x))
 assert(C.guide290(x).objective~=C.job(d,100,1,3).say)
end
print("PASS open engine keeps the complaint on the work card through part swaps")

-- Verify the independent tests separate overlapping complaints.
do
 local R,T=shadetree_metering900.rebuild065,shadetree_tune
 local d=A.new()
 local base=T.report(d)
 for _,n in ipairs({117,118,119,120}) do
  R.seed(d,n,89)
  local z=T.report(d)
  assert((z.lambda>base.lambda)==(n==117 or n==120))
  assert((z.pump<base.pump)==(n==118))
  assert((z.idleLambda<base.idleLambda)==(n==119))
  assert(R.symptoms(d).seep==(n==120))
  R.seed(d,n,0)
 end
 R.seed(d,117,72);R.seed(d,119,82)
 local z=T.report(d)
 assert(z.lambda>base.lambda and z.idleLambda<base.idleLambda)
end
print("PASS carburetor load, quick opening, idle and wet seam are distinct observations")

-- Drive the real tools. Only aim, sound and engine speed are stand-ins.
local aimKey
shadetree_service.aim=function() return aimKey end
shadetree_systems.sound=function() end
shadetree_workshop={lastVitals=function() end}
local function bench(tool,setup)
 local x=A.new()
 local a=H.new(x,77,100).damage
 for i=1,#a do a[i]=0 end
 if setup then setup(a,x) end
 local S={data=x,id=71,diagnosis={tool=tool,physical=true},diagnosisTargets={}}
 return function(k)
  local before={}
  for i,v in ipairs(a) do before[i]=v end
  local i=tonumber(k:match("^plug(%d)$"))
  if i then x.spark.plugs[i]=false;x.spark.wires[i]=0 end
  aimKey=k
  local ok,msg=D.act(S,nil,nil,0)
  assert(ok and S.testLog[1]==msg,tostring(msg))
  for i,v in ipairs(a) do assert(v==before[i],"Test changed wear") end
  return msg,x
 end
end
local function plug(setup,i) return (bench("plug",setup)("plug"..(i or 1))) end
local fouled=function(a) a[57]=90 end
local rings=function(a) a[1]=90 end
local sealed=function(a) a[78]=90 end
for i=1,8 do
 local s=plug(nil,i)
 assert(has(s,"Plug "..i) and has(s,"Dry, pale tip") and not has(s,"Smells"),s)
end
assert(has(plug(fouled),"Black deposits") and not has(plug(fouled),"Fouled") and has(plug(fouled),"Smells of raw fuel") and not has(plug(fouled),"burnt oil"))
assert(has(plug(rings),"Wet, glossy tip") and has(plug(rings),"Smells of burnt oil") and not has(plug(rings),"raw fuel"))
assert(has(plug(function(a) fouled(a);rings(a) end),"Smells of raw fuel and burnt oil"))
assert(has(plug(sealed),"Smells of something sweet") and has(plug(sealed,4),"sweet"))
assert(not has(plug(sealed,5),"Smells") and not has(plug(fouled,2),"Smells"))
-- A little uneven torque reads on the leak-down tester before it can be smelled.
assert(not has(plug(function(_,x) x.top.skew230={100,0} end),"Smells"))
-- An intake or exhaust valve leaves the plug ordinary. That takes a leak-down.
for at,where in pairs({[33]="Carburetor",[41]="Tailpipe"}) do
 local function setup(a) a[at]=90 end
 assert(not has(plug(setup),"Smells"))
 local s,x=bench("leak",setup)("plug1")
 local z=H.diagnostic(x,1)
 assert(has(s,where) and has(s,z.percent.."% loss") and not has(s,z.issue),s)
 -- The laptop keeps the reading the player took, and only that one.
 local pages=H.rows(x)
 assert(#pages==1 and #pages[1].lines==1 and has(pages[1].lines[1],z.percent.."% loss"))
 assert(not has(pages[1].tip..pages[1].lines[1],z.issue))
end
local s,x=bench("compression",rings)("plug1")
assert(has(s,"Dry "..H.diagnostic(x,1).psi.." psi"),s)
for wear,text in pairs({[0]="Clean magnet",[40]="Fine gray fuzz on magnet",[70]="Steel shards on magnet"}) do
 assert(bench("magnet",function(a,x) a[73]=wear;x.bottom.drainOpen=true end)("drain")==text)
end
for wear,text in pairs({[0]="No visible flakes",[40]="Silver flecks in pleats",[70]="Copper flakes in pleats"}) do
 assert(bench("filter",function(a,x) a[25]=wear;x.bottom.wear=0;x.bottom.filter=false end)("pleats")==text)
end
print("PASS loupe smells, ordinary plugs, leak-down, compression, magnet and filter. No test changes wear")

local function press(d,action)
 for i,r in ipairs(C.rows(d,5)) do if r.action==action then return C.buy(d,i,5) end end
 error("No action "..action)
end
for pallet=1,4 do
 local d,b,c=career()
 c.pallet320=pallet
 local lot=C.core064(d)
 for mode=1,3 do
  b.mode=mode
  local rows=0
  for _,r in ipairs(C.rows(d,5)) do
   if has(r.name,"Pallet "..pallet.."   /   ") and r.action==lot.methods[1] then
    rows=rows+1
    assert(has(r.tip,lot.clue) and has(r.tip,lot.hint)==(mode==1),r.tip)
   end
  end
  assert(rows==1)
 end
 local ok,found=press(d,lot.methods[1])
 assert(ok and found==lot.methods[1].." / "..lot.tests[1])
 if pallet==1 then assert(has(found,"raw fuel")) end
 if pallet==3 then assert(has(found,"burnt")) end
 d=reload_save(d)
 b=d.business
 assert(C.valid(d) and C.core064(d).evidence==found)
 assert(press(d,"Buy pallet") and press(d,"Buy pallet"))
 assert(press(d,"Work on engine"))
 local x=assert(K.project(d))
 for mode=1,3 do
  b.mode=mode
  local g=C.coreGuide320(x)
  assert(g.objective==lot.clue and has(g.tip,found) and has(g.tip,lot.hint)==(mode==1),g.tip)
 end
 assert(#lot.hint<=240 and #found<=240 and C.valid(d))
end
-- A paid running test reports a sound at the cover and leaves the marks alone.
local d,b,c=career()
local n
for i=4,2000 do
 local a=C.listing(d,i,1,false)
 if a.faults[1] and a.faults[1].key=="chain" then n=i;break end
end
assert(n)
c.ads[1]={n=n,k=1,t=os.time(),step=3}
local heard
for _,r in ipairs(C.rows(d,5)) do
 for _,s in ipairs(r.lines or {}) do
  if has(s,"stethoscope picks up a rattle") then heard=true end
  assert(not has(s,"timing mark"),s)
 end
end
assert(heard)
print("PASS four yard motors, saved evidence, help levels and the chain listing")
""",name="clues080")
