"""0.11.1 daily service tests. Run from Shadetree with Lupa and BEAMNG_HOME."""
import os,sys,json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
if "--live" in sys.argv:
    src=Path("tests/stand1100.inc").read_text(encoding="utf8")
    session=Path("tests/jobsSession111.inc").read_text(encoding="utf-8-sig")
    script=Path("tests/jobs111.inc").read_text(encoding="utf-8-sig")
    src=src[:src.index(' assert(S and S.transfer')] + session.replace("-- INSERT JOBS",script)+src[src.index(" r.final=state()"):]
    src=src.replace("scenarios.select(4)","scenarios.select(5)").replace("scenarios.build(4)","scenarios.build(5)")
    vm.compile(src)
    Path("../jobs111.lua").write_text(src,encoding="utf8")
    print("Compiled ../jobs111.lua")
    raise SystemExit
if "--verify" in sys.argv:
    session=Path(sys.argv[sys.argv.index("--verify")+1])
    report=json.loads((session/"bay_controls.json").read_text(encoding="utf8"))
    assert report.get("done") and report.get("saved"),report.get("error", report["stage"])
    assert report["steps"]=="plugOut ignition rockers covers pumpOut refilled".split()
    assert not report["plugOut"]["plug"] and report["ignition"]["plug"]
    assert not any(report["rockers"]["covers"]) and all(report["covers"]["covers"])
    assert not report["pumpOut"]["pump"] and report["pumpOut"]["coolant"]==0
    assert report["refilled"]["pump"] and report["refilled"]["coolant"]==100
    assert report["strokes"]==216 and report["refused"]>=42
    assert report["idle"]["rpm"]>400 and report["travel"]>5
    print("PASS Daily Driver jobs",report["idle"],"travel",report["travel"],"edge misses",report.get("edgeMiss",[]))
    raise SystemExit
game=Path(os.environ.get("BEAMNG_HOME","C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive"))
vm.globals().mathlib=(game/"lua/common/mathlib.lua").as_posix()
vm.execute("""
package.preload.ffi=function() return false end
dofile(mathlib)
function castRayStatic() return 3 end
gameplay_walk={isWalking=function()return true end}
scenetree={findObjectById=function()return {setScale=function()end}end}
""")
for name in """parts top bottom fleet shop market engineering tune dyno health assembly business accessories contracts systems
scenarios tools1000 service spark shortblock surgery maintenance direct1000 bounds1000 loose1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 bay1000 front1100 wrench105 parts120 dipstick130""".split():
    src=Path("mod/lua/ge/extensions/shadetree",name+".lua")
    vm.globals()["shadetree_"+name]=vm.execute(src.read_text(encoding="utf8"),name=str(src))
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local A,D=shadetree_assembly,shadetree_direct1000
local S={data=assert(shadetree_scenarios.build(5)),rear1000=true,centre=vec3(0,0,0),
 rot=quatFromEuler(0,0,.6),standStage="vehicle",objects={},pos={}}
S.mount=S.rot*vec3(0,1.32,.82)
S.bench=S.rot*vec3(2.15,.27,.9)
-- The installed intake and fuel supply remain in place during all three jobs.
S.pos.pump=S.mount+S.rot*vec3(.20,.362,.030)
S.pos.nut=S.mount+vec3(0,0,.206*.62)
for i=1,8 do S.pos["rail"..i]=S.mount+S.rot*vec3(i<=4 and -.15 or .15,((i-1)%4-1.5)*.137,-.084) end
local eye,f=vec3(1,0,1),vec3(0,1,0)
core_camera={getPosition=function() return eye end,getForward=function() return f end}
local function aim(cp,p) eye,f=cp,(p-cp):normalized() end
local function spawn(k) S.objects[k]=k end
local function move(k,p,q) assert(S.objects[k] and p.x and q.w,k) end
local function draw()
 assert(D.prepare(S))
 for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance}) do
  mod.position(S,spawn,move,S.rot)
 end
 D.finish(S)
end
local function checkpoint(k) assert(A.valid(S.data),k) end
local function pour(dt) D.update(S,dt) end
local r={}
""" + Path("tests/jobs111.inc").read_text(encoding="utf-8-sig") + """
print("PASS Daily Driver 353, 8 plugs, 2 covers, 16 rocker checks, water pump service")
print(r.centers,r.edges,r.strokes,r.refused)
""")
