"""Exercise mechanical cues, audio dispatch, timekeeping, and local generated assets."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from xml.etree import ElementTree
import wave

assets=Path("mod/art/shapes/shadetree_grant")
materials=__import__('json').loads((assets/'main.materials.json').read_text())
for name in ("shopClock","shopHour","shopMinute","shopSecond","workshopLife"):
    obj=ElementTree.parse(assets/("stg_"+name+".dae"))
    assert obj.find(".//{*}node").get("name")=="stg_"+name
    for tris in obj.findall(".//{*}triangles"):
        assert tris.get("material") in materials
        assert int(tris.get("count"))*6==len(tris.find("{*}p").text.split())
for name in ("spit","skip","burble","vent"):
    with wave.open(str(assets/("stg_"+name+".wav"))) as w:
        assert (w.getnchannels(),w.getsampwidth(),w.getframerate())==(1,2,44100)
        assert .2<w.getnframes()/44100<.8
lua=LuaRuntime()
for k in ("top","bottom","fleet","shop","assembly","dyno","tune","parts","health"):
    lua.globals()["shadetree_"+k]=lua.execute(Path("mod/lua/ge/extensions/shadetree",k+".lua").read_text(encoding="utf-8-sig"))
lua.execute("""
local H,A=shadetree_health,shadetree_assembly
local d=A.new()
local events={}
Engine={Audio={playOnce=function(ch,path,p)
 assert(p.volume>0 and p.volume<.5 and ch=="AudioGui")
 events[#events+1]=path
end}}
local function sample(rpm,cool) return H.listen(1,d,rpm,45,190,cool or 190) end
sample(740);sample(1530);sample(3600);sample(2490);sample(900)
assert(#events==0 and H.symptoms(d).black==0)
assert(sample(860,259)=="vent" and H.symptoms(d).steam>.9)
sample(0)
d.spark.wires[3]=0
assert(sample(930)=="skip")
sample(0)
d.spark.wires[3]=3
d.links.vacuum=false
sample(700)
assert(sample(1350)=="spit")
sample(0)
d.links.vacuum=true
shadetree_tune.report=function() return {idleLambda=.96,lambda=.75} end
sample(820)
assert(H.symptoms(d).black==0)
sample(3800)
assert(H.symptoms(d).black>.4)
assert(sample(3000)=="burble" and #events==4)
local positions={}
local mt={}
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
mt.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
mt.__mul=function(a,b) return b end
function quatFromDir(f,u) return u end
os.date=function() return {hour=3,min=0,sec=0} end
local objects={}
local function spawn(name) objects[name]=name end
H.decor(vec3(0,0,0),vec3(0,0,0),spawn,function(k,p,q) positions[k]=q end)
assert(positions.shopHour.x>.99 and positions.shopMinute.z>.99)
local updates=0
scenetree={findObjectById=function(id) return {setPosRot=function() updates=updates+1 end} end}
H.clock(objects,vec3(0,0,0),vec3(0,0,0),.3)
assert(updates==3)
""")
print("PASS clock, decor, sound cues, port temperatures, steam, mixture smoke and generated assets")
