"""Exercise the same Basket Case assembly operations offline and on the live stand.
--live writes a test-only driver to ../rebuild11.lua for the isolated profile.
The input is a sequence of known IDs. This checks mechanics, not target discovery.
"""
import json,os,sys
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
script=Path("tests/rebuild1100.inc").read_text(encoding="utf8")
if "--live" in sys.argv:
    body=Path("tests/stand1100.inc").read_text(encoding="utf8")
    live=body.replace("-- INSERT BUILD",script)
    vm.compile(live)
    Path("../rebuild11.lua").write_text(live,encoding="utf8")
    print("Compiled ../rebuild11.lua")
    raise SystemExit

if "--verify" in sys.argv:
    session=Path(sys.argv[sys.argv.index("--verify")+1])
    trace=json.loads((session/"bay_controls.json").read_text(encoding="utf8"))
    assert not trace.get("error") and trace.get("done") and trace.get("saved"),trace.get("error",trace.get("stage"))
    assert trace["steps"]=="bare mains pistons rods pan cover timing heads rockers long built installed".split()
    bare,built,final=(trace[k] for k in ("bare","built","final"))
    assert bare["service"]["stage"]==built["service"]["stage"]=="stand"
    assert not bare["bottom"]["crank"] and not bare["bottom"]["pan"] and not any(bare["bottom"]["piston"])
    assert bare["top"]["cam"]==0 and not any(bare["top"]["head"])
    assert built["bottom"]["crank"] and built["bottom"]["pan"] and all(built["bottom"]["piston"])
    assert built["top"]["cam"] and all(built["top"]["head"])
    assert built["serial"]==final["serial"]==bare["serial"]
    assert final["service"]["stage"]=="vehicle"
    assert all(final["links"].values()) and all(final["service"]["links"].values())
    assert trace["clicks"]==42 and trace["rejected"]>=6 and trace["strokes"]==601
    for owner,key,n in (("bottom","mainBolt",10),("bottom","rodBolt",16),("bottom","panBolt",8),
                        ("top","bolt",16),("service","bolts",8),("service","torque",16),("service","mounts",2)):
        assert final[owner][key]==[3]*n,(owner,key)
    assert final["bolts"]==[3]*4 and final["rail"]==[3]*8 and final["wing"]==3
    for group,n in (("Timing",8),("Pump",4),("Alt",2)):
        assert all(final["top"]["front1100"]["front"+group+str(i+1)]==3 for i in range(n))
    assert trace["fault"]==0 and trace["idle"]["rpm"]>400 and trace["travel"]>5
    print(f'PASS stand 353: {trace["parts"]} scripted fit actions, {trace["strokes"]} strokes, '
          f'{trace["hp"]:.1f} hp estimate, {trace["idle"]["rpm"]:.0f} rpm idle, {trace["travel"]:.1f} m drive')
    raise SystemExit

def plain(t):
    if not hasattr(t,"items"):
        return t
    data=dict(t.items())
    if data and set(data)==set(range(1,len(data)+1)):
        return [plain(t[i+1]) for i in range(len(data))]
    return {k:plain(v) for k,v in data.items()}
vm.globals().reload_save=lambda t:vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
game=Path(os.environ.get("BEAMNG_HOME","C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive"))
vm.globals().mathlib=(game/"lua/common/mathlib.lua").as_posix()
vm.execute("""
package.preload.ffi=function() return false end
dofile(mathlib)
function castRayStatic() return 3 end
core_camera={getPosition=function()return {}end,getForward=function()return {}end}
""")
for name in """parts top bottom fleet shop market engineering tune dyno health assembly business accessories contracts systems
scenarios tools1000 service spark shortblock surgery maintenance direct1000 bounds1000 loose1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 bay1000 front1100""".split():
    src=Path("mod/lua/ge/extensions/shadetree",name+".lua")
    vm.globals()["shadetree_"+name]=vm.execute(src.read_text(encoding="utf8"),name=str(src))
vm.execute("""
shadetree_spark.sound=function() end
local A=shadetree_assembly
local S={data=assert(shadetree_scenarios.build(4)),rear1000=true,centre=vec3(0,0,0)}
local stages={}
local function flip() S.data.service.index=(S.data.service.index+4)%8 end
local function install() S.data.service.stage="vehicle" end
local function checkpoint(name)
  stages[#stages+1]=name
  local old=shadetree_tools1000.current(S.data)
  S.data=reload_save(S.data)
  assert(A.valid(S.data),name)
  assert(shadetree_tools1000.current(S.data).label==old.label,"lost tool "..name)
end
local r={}
"""+Path("tests/reach1100.inc").read_text(encoding="utf8")+script+"""
report()
print("Basket Case 353, "..#stages.." JSON checkpoints, "..r.strokes.." wrench strokes, "..r.clicks.." final clicks, "..r.rejected.." refused inputs, "..r.hp.." hp, no faults.")
""")

