"""0.15.5 save reliability: crane interruptions settle to the pre-lift state on load, checkpoint and import;
non-finite and invalid workshop state never overwrites a good generation or backup; partial builds, loose
parts and tool settings survive checkpoints, torn files, restarts and rewinds. 0.15.0 saves load unchanged."""
from pathlib import Path
exec(Path("tests/combined700.py").read_text().split('vm.execute("""')[0])
vm.globals().shadetree_saves800=vm.execute(Path("mod/lua/ge/extensions/shadetree/saves800.lua").read_text(encoding="utf-8-sig"))
vm.execute("""
-- In-memory disk. Writes take the JSON trip, so NaN fails to write. Reads
-- are lenient and hand back whatever the file holds, as a forgiving parser would.
local files,rule={},{}
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
function jsonReadFile(p)
 local v=files[p]
 if v=="unreadable" then error("Unexpected token in "..p) end
 return copy(v)
end
function jsonWriteFile(p,d)
 local r=rule[p]
 if r and r.once then rule[p]=nil end
 local m=r and r.mode
 if m=="false" then return false end
 if m=="throw" then error("Disk full") end
 if m=="partial" then files[p]="unreadable";return true end
 if m=="silent" then return true end
 files[p]=reload_save(d)
 return true
end
FS={fileExists=function(_,p) return files[p]~=nil end}
local function fail(p,mode,keep) rule[p]={mode=mode,once=not keep} end
local modes={"false","throw","partial","silent"}

local S,C,A=shadetree_saves800,shadetree_scenarios,shadetree_assembly
local P="settings/shadetree_800_"
local function gen(id,k) return P..id.."_cp"..k..".json" end
local function same(a,b)
 if type(a)~=type(b) then return false end
 if type(a)=="number" then return math.abs(a-b)<1e-7 end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local function snapshot(pre)
 local t={}
 for k,v in pairs(files) do if k:sub(1,#pre)==pre then t[k]=copy(v) end end
 return t
end
local function restart() for k,v in pairs(files) do files[k]=copy(v) end end
local function head(id)
 local best
 for k=1,3 do
  local g=files[gen(id,k)]
  if type(g)=="table" and (not best or g.meta.serial>best.meta.serial) then best=g end
 end
 return copy(best)
end
-- The workshop's persist: previous file to backup, then the new file.
local function persist(fn)
 local f,b=C.paths()
 local prev=files[f]
 local d=copy(prev)
 local ok=pcall(fn,d)
 if not ok or not C.validStory(d,S.current().story) or not C.matches(d,f) then return false end
 files[b]=prev;files[f]=reload_save(d)
 return true
end
local function lift(d)
 -- A canLift-ready engine: every connector and both mounts free.
 d.links.fuel=false
 for _,k in ipairs({"coolant","harness","gearbox"}) do d.service.links[k]=false end
 d.service.mounts={0,0}
end

-- A. Settle is exact and idempotent. Stand-bound lifts return to the stand,
-- bay lifts to the bay. Nothing else in the record moves.
do
 local d=C.build(3)
 assert(d.service.stage=="stand" and not C.settle(d) and not C.settle(nil) and not C.settle({service=5}))
 local want=copy(d)
 d.service.stage="hoist";d.service.toCar130=true
 assert(A.valid(d) and C.settle(d) and same(d,want) and not C.settle(d))
 local v=C.build(5)
 lift(v)
 local was=copy(v)
 v.service.stage="hoist"
 assert(A.valid(v) and C.settle(v) and same(v,was) and A.valid(v))
end

-- B. A garage saved with the engine on the crane loads with it on the stand.
local G=assert(S.create({story=3,name="Crane"}))
local f,b=S.paths(G)
local start=copy(files[f])
files[f].service.stage="hoist";files[f].service.toCar130=true
local hung=copy(files[f])
assert(S.activate(G))
assert(same(files[f],start) and files[f].service.toCar130==nil)
S.leave()
-- The settle write fails once: the hanging file is put back, never torn.
files[f]=copy(hung)
for _,mode in ipairs(modes) do
 files[f]=copy(hung)
 fail(f,mode)
 assert(S.activate(G),mode)
 assert(same(files[f],hung),mode)
 S.leave()
end
-- Both writes fail: activation refuses, and the next attempt recovers from the head.
files[f]=copy(hung)
fail(f,"partial",true)
local ok,why=S.activate(G)
assert(not ok and why=="Failed to recover garage" and files[f]=="unreadable")
rule[f]=nil
assert(S.activate(G) and same(files[f],start))
S.leave()

-- C. A checkpoint taken mid-lift records the settled engine and leaves the live file alone.
assert(S.activate(G))
assert(persist(function(d) d.service.stage="hoist";d.service.toCar130=true;d.business.cash=1300 end))
local live=copy(files[f])
assert(S.checkpoint())
local h=head(G)
assert(h.meta.serial==2 and h.body.service.stage=="stand" and h.body.service.toCar130==nil and h.body.business.cash==1300)
assert(same(files[f],live) and same(files[b],h.body))
S.leave()
-- A crane interruption alone is not a distinct state to rewind past.
assert(S.restore(G) and files[f].business.cash==start.business.cash)
assert(S.activate(G).cash==start.business.cash and files[f].service.stage=="stand")
S.leave()

-- D. A bay lift interrupted on the crane reinstalls with loose mounts.
local V=assert(S.create({story=5,name="Bay"}))
local fv=S.paths(V)
lift(files[fv])
local ready=copy(files[fv])
files[fv].service.stage="hoist"
assert(S.activate(V) and same(files[fv],ready) and files[fv].service.mounts[1]==0)
S.leave()

-- E. Invalid or non-finite workshop state never reaches a generation or the backup.
assert(S.activate(V))
assert(persist(function(d) d.business.cash=950 end))
assert(S.checkpoint())
local keep=snapshot(P..V.."_")
local good=copy(files[fv])
local cur=S.current()
local serial=cur.serial
for _,bad in ipairs({0/0,1/0,-1/0}) do
 files[fv]=copy(good);files[fv].bay1000={items={crate_x={x=bad,y=6.95,z=1.2,yaw=0}}}
 local saved,msg=S.checkpoint()
 assert(not saved and msg=="Garage file holds an unreadable number")
 assert(same(snapshot(P..V.."_"),keep) and cur.serial==serial)
end
files[fv]=copy(good);files[fv].service.stage="orbit"
local saved,msg=S.checkpoint()
assert(not saved and msg=="Garage file failed validation" and same(snapshot(P..V.."_"),keep))
files[fv]="unreadable"
assert(not S.checkpoint() and same(snapshot(P..V.."_"),keep))
S.leave()
-- The valid backup and head bring the garage back from the torn file.
assert(S.activate(V).cash==950 and same(files[fv],good))
S.leave()

-- F. Partial builds, loose parts and tool settings round-trip and rewind exactly.
-- Project Car: a long block on the stand with its intake unfinished.
local B=assert(S.create({story=3,name="Partial"}))
local fb,bb=S.paths(B)
assert(S.activate(B))
assert(persist(function(d)
 d.bay1000=d.bay1000 or {items={},next=1,equipped={},turned={}}
 d.bay1000.items.crate_shortblock_main1={x=2.73,y=6.95,z=1.2,yaw=0,minor={kind="shortblock",id="main1"}}
 d.bay1000.items.crate_spark_coil={x=-1.28,y=6.95,z=1.2,yaw=1.5707963,minor={kind="spark",id="coil"}}
 d.business.tools1000={v=1,owned={ratchet=true},tool="torque",size="9/16",torque=60}
end))
assert(S.checkpoint())
local first=copy(files[fb])
assert(persist(function(d)
 d.bay1000.items.crate_shortblock_main1.x=-0.41
 d.bay1000.items.crate_spark_coil=nil
 -- Picking up another tool keeps the last torque setting (tools1000 M.select).
 d.business.tools1000.tool,d.business.tools1000.size="ratchet","1/2"
 d.service.stage="hoist";d.service.toCar130=true
end))
assert(S.checkpoint())
local second=copy(files[fb]);second.service.stage="stand";second.service.toCar130=nil
S.leave()
restart()
files[fb]="unreadable"
assert(S.activate(B))
local d=files[fb]
assert(same(d,second) and d.bay1000.items.crate_spark_coil==nil and d.bay1000.items.crate_shortblock_main1.x==-0.41)
assert(d.business.tools1000.tool=="ratchet" and d.business.tools1000.size=="1/2" and d.service.stage=="stand")
S.leave()
assert(S.restore(B))
d=files[fb]
assert(same(d,first) and same(files[bb],first))
assert(d.bay1000.items.crate_spark_coil.yaw>1.57 and d.business.tools1000.torque==60 and d.business.tools1000.size=="9/16")
assert(S.activate(B).cash==first.business.cash)
S.leave()
-- A failed rewind at any step leaves every file exactly as it was.
for _,path in ipairs({bb,fb}) do
 for _,mode in ipairs(modes) do
  local before=snapshot(P..B)
  fail(path,mode)
  assert(not S.restore(B),path.." "..mode)
  assert(same(snapshot(P..B),before),path.." "..mode)
 end
end

-- G. Legacy import settles only the copy. The original keeps its hanging engine.
local old=C.build(3);old.service.stage="hoist";old.service.toCar130=true;old.business.cash=777
files["settings/shadetree_400_slot_3.json"]=copy(old)
local L=assert(S.create({story=3,import=true}))
assert(S.activate(L).cash==777 and files[S.paths(L)].service.stage=="stand")
S.leave()
assert(files["settings/shadetree_400_slot_3.json"].service.stage=="hoist")

-- H. A 0.15.0 garage: settled saves load byte-for-byte, with no rewrite.
local Z=assert(S.create({story=8,name="Old"}))
local fz,bz=S.paths(Z)
local prior=snapshot(P..Z)
local writes=0
local write0=jsonWriteFile
jsonWriteFile=function(p,x) if p==fz or p==bz or p:match("_cp") then writes=writes+1 end;return write0(p,x) end
assert(S.activate(Z))
jsonWriteFile=write0
assert(writes==0 and same(snapshot(P..Z),prior))
S.leave()
print("PASS 0.15.5 recovery: crane settle, guarded checkpoints, partial builds, loose parts, tool settings, rewinds, legacy")
""")
