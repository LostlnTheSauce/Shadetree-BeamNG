# Checks the haul and repair job's own judgement. The game is not started here.
from pathlib import Path
from lupa.lua51 import LuaRuntime
source=Path("tests/trip095.inc").read_text(encoding="utf-8")
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
vm.globals()["source"]=source
vm.execute(r"""
local M=assert(loadstring(source,"trip095"))()
local function is(got,want) if got~=want then error("expected "..tostring(want).." got "..tostring(got),2) end end
local function starts(got,want) if type(got)~="string" or got:sub(1,#want)~=want then error("expected "..want.." got "..tostring(got),2) end end
local function with(make,change) local t=make();change(t);return t end

local function crash() return {proof={kind="crash",impact={into=8},slip=17.1,reading={}},meta={},body={vehicle600={damage420={bumper_F="[1]"},panels={bumper_R=0}}}} end
local function hauled() return with(crash,function(t)t.proof={kind="haul",haul={metres=300},reading={}} end) end
is(M.source(crash(),"crash"),nil);is(M.source(hauled(),"haul"),nil)
is(M.source(nil,"crash"),"not a crash export")
is(M.source(crash(),"haul"),"not a haul export")
is(M.source(with(crash,function(t)t.proof=nil end),"crash"),"not a crash export")
is(M.source(with(crash,function(t)t.proof.reading=nil end),"crash"),"incomplete crash export")
is(M.source(with(crash,function(t)t.proof.impact=nil end),"crash"),"crash was not driven")
is(M.source(with(crash,function(t)t.proof.slip=nil end),"crash"),"crash was not driven")
is(M.source(with(hauled,function(t)t.proof.haul=nil end),"haul"),"haul was not driven")
is(M.source(with(crash,function(t)t.body.vehicle600.damage420=nil end),"crash"),"no bent bumper in the save")
is(M.source(with(crash,function(t)t.body.vehicle600.panels.bumper_R=1 end),"crash"),"missing bumper is not in the save")

local t={}
for i=1,100 do M.step(t,8*.02,8,.02) end
is(t.jump,nil);assert(math.abs(t.metres-16)<1e-6)
M.step(t,40,8,.02);assert(t.jump>35)
local function trip() return {metres=300,direct=176,left=40,jump=0,tied=true} end
is(M.trip(trip(),true),nil)
is(M.trip(with(trip,function(t)t.jump=5 end),true),"moved without being driven")
is(M.trip(with(trip,function(t)t.lost="trailer uncoupled" end),true),"trailer uncoupled")
is(M.trip(with(trip,function(t)t.lost="car came loose on the bed" end),true),"car came loose on the bed")
is(M.trip(with(trip,function(t)t.metres=20 end),true),"route too short")
is(M.trip(with(trip,function(t)t.left=170 end),true),"stopped short of the destination")
is(M.trip(with(trip,function(t)t.left=nil end),true),"stopped short of the destination")
is(M.trip(with(trip,function(t)t.tied=nil end),true),"restraints were never checked")
is(M.trip(with(trip,function(t)t.tied=nil end)),nil)

local a,b=M.hitch({[7]={tag="ball",cid=7},[8]={cid=8}},{[2]={cid=2},[3]={couplerTag="ball",cid=3}})
is(a,7);is(b,3)
is(M.hitch({{tag="ball"}},{{couplerTag="fifthwheel"}}),nil)
is(M.hitch({{}},{{}}),nil)

local function bent() return {zones={bumper_F=6,hood=2,frame=1,part_trim=1},hits={bumper_F=1},parts={F="barstow_bumper_F"},nodes={fb1l={0,1.88,.4}}} end
is(M.kept(bent(),bent(),.06),nil)
is(M.kept(bent(),with(bent,function(t)t.zones.hood=nil end),.06),"lost damage hood")
is(M.kept(bent(),with(bent,function(t)t.parts.F=nil end),.06),"front bumper changed")
is(M.kept(bent(),with(bent,function(t)t.parts.R="barstow_bumper_R" end),.06),"rear bumper came back")
local shell=with(bent,function(t)t.parts.R="barstow_bumper_R" end)
local S={data={vehicle600={panels={bumper_R=0}}},coachMask={blade=1,plate=1}}
local node={id="barstow_bumper_R",highlightMeshes={"blade"},children={{highlightMeshes={"plate"}}}}
local car={getMeshAlpha=function(_,key)return 0 end}
local mask=M.mask095(S,node,car)
is(M.kept(bent(),shell,.06,mask),nil)
is(M.kept(bent(),shell,.06,{}),"rear bumper came back")
is(M.kept(bent(),shell,.06),"rear bumper came back")
assert(not pcall(M.mask095,S,node,{getMeshAlpha=function(_,key)return key=="plate" and 1 or 0 end}))
assert(not pcall(M.mask095,S,{id=node.id},car))
S.coachMask.plate=nil
assert(not pcall(M.mask095,S,node,car))
S.coachMask.plate=1;S.data.vehicle600.panels.bumper_R=1
assert(not pcall(M.mask095,S,node,car))
is(M.kept(bent(),with(bent,function(t)t.nodes={} end),.06),"front bumper nodes missing")
starts(M.kept(bent(),with(bent,function(t)t.nodes.fb1l={0,2,.4} end),.06),"shape drifted")

is(M.repairable({vehicle600={}}),nil)
is(M.repairable({vehicle600={impact410={bumper_F=1,frame=12}}}),nil)
starts(M.repairable({vehicle600={impact410={cooling=1}}}),"impact also damaged cooling")
starts(M.repairable({vehicle600={impact410={hub1=1}}}),"impact also damaged hub1")

local bill={tag="Y7001-0-6-3",wear=53}
local function swap(d) return M.swap(d,bill) end
local function fitted() return {vehicle600={finds094={bumper_F2={tag=bill.tag,wear=bill.wear}},panels={bumper_F=2,bumper_R=0},fasteners120={bumper_F={3,3}},used500={bumper_F2=100-bill.wear},
 takeoffs500={bumper_F1={}},loose120={bumper_F1={}},damage420={hood="[1]"},impact410={hood=1}}} end
is(swap(fitted()),nil)
is(swap(with(fitted,function(t)t.vehicle600.finds094.bumper_F2.tag="wrong" end)),"used bumper lost its identity")
is(swap(with(fitted,function(t)t.vehicle600.finds094.bumper_F2.wear=0 end)),"used bumper lost its condition")
is(swap(with(fitted,function(t)t.vehicle600.panels.bumper_F=1 end)),"used bumper is not fitted")
is(swap(with(fitted,function(t)t.vehicle600.fasteners120.bumper_F[2]=2 end)),"bumper bolts are loose")
is(swap(with(fitted,function(t)t.vehicle600.used500.bumper_F2=bill.wear end)),"used bumper lost its condition")
is(swap(with(fitted,function(t)t.vehicle600.used500=nil end)),"used bumper lost its condition")
is(swap(with(fitted,function(t)t.vehicle600.takeoffs500=nil end)),"bent original was not kept")
is(swap(with(fitted,function(t)t.vehicle600.loose120=nil end)),"bent original is not on the floor")
is(swap(with(fitted,function(t)t.vehicle600.damage420.bumper_F="[1]" end)),"old damage is on the new bumper")
is(swap(with(fitted,function(t)t.vehicle600.impact410.bumper_F=1 end)),"old damage is on the new bumper")
is(swap(with(fitted,function(t)t.vehicle600.panels.bumper_R=1 end)),"missing bumper came back")

local function rebuilt() return {zones={hood=2},hits={},parts={F="barstow_bumper_F_alt"}} end
is(M.others(bent(),rebuilt()),nil)
is(M.others(bent(),with(rebuilt,function(t)t.zones={} end)),"repair erased damage hood")
is(M.others(bent(),with(rebuilt,function(t)t.parts.F="barstow_bumper_F" end)),"native car has barstow_bumper_F")
is(M.others(bent(),with(rebuilt,function(t)t.hits.bumper_F=1 end)),"new bumper is bent")
is(M.others(bent(),with(rebuilt,function(t)t.parts.R="barstow_bumper_R" end)),"rear bumper came back")

-- Missing, doubled or hand-made input must stop the job with an error.
settings={setValue=function()end}
shadetree_mode800,shadetree_workshop,shadetree_tow700,shadetree_crash410,shadetree_coach600,shadetree_saves800={},{},{},{},{},{}
local function run(files)
 local job,last=assert(loadstring(source,"trip095"))()
 jsonWriteFile=function(_,t) last=t end
 jsonReadFile=function(k) return files[k] end
 FS={fileExists=function(_,k) return k=="settings/wearView513Lab.json" or files[k]~=nil end}
 for i=1,40 do job.onUpdate(1,1) end
 assert(last.error and not last.done)
 return last.error
end
assert(run({}):find("copy Crash095.json",1,true))
assert(run({["settings/Crash095.json"]=crash(),["settings/Haul095.json"]=hauled()}):find("only one export",1,true))
is(run({["settings/Haul095.json"]=crash()}),"not a haul export")
is(run({["settings/Crash095.json"]=with(crash,function(t)t.proof.impact=nil end)}),"crash was not driven")
""")
print("PASS trip095 input, haul, repair and return checks with negatives")
