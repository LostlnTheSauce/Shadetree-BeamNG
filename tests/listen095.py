"""Radio placement, controls and ducking, sound captions and the belt chirp cue."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

vm = LuaRuntime()
g = vm.globals()


def exists(path):
    assert Path("mod" + path).is_file(), path


g.check = exists
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
local V={}
V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,n) return vec3(a.x*n,a.y*n,a.z*n) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length() return math.sqrt(self:dot(self)) end
-- Identity rotation. Only the rotation*vector form is used.
rot=setmetatable({},{__mul=function(_,v) return v end})
eye,look=vec3(0,0,0),vec3(0,1,0)
core_camera={getPosition=function() return eye end,getForward=function() return look end}
walking=true
gameplay_walk={isWalking=function() return walking end}
played,said,files={},{},{}
Engine={Audio={playOnce=function(bus,path,x)
 check(path);assert(bus=="AudioGui" and x.volume>=0 and x.volume<=.5)
 played[#played+1]={path=path,volume=x.volume,pitch=x.pitch}
end}}
function ui_message(text,ttl,kind) said[#said+1]={text=text,kind=kind} end
function jsonReadFile(k) return files[k] end
function jsonWriteFile(k,v) files[k]=v end
carAt=vec3(0,0,0)
scenetree={findObjectById=function() return {getPosition=function() return carAt end} end}
""")
for name in ("decor500", "systems", "audio700", "audio806", "foley805", "radio900"):
    source = Path(f"mod/lua/ge/extensions/shadetree/{name}.lua").read_text(encoding="utf-8-sig")
    if name == "systems":
        # Only the shared one-shot player is needed here.
        start = source.index("local sounds={impact")
        source = "local M={}\n" + source[start:source.index("function M.label(")] + "return M"
    g[f"shadetree_{name}"] = vm.execute(source)
vm.execute("""
shadetree_business={ensure=function(d) d.business=d.business or {};return d.business end}
R,A,B=shadetree_radio900,shadetree_audio700,shadetree_audio806
function fresh() return {centre=vec3(0,0,0),rot=rot,data={business={}},id=7} end
function clear() played,said={},{} end
-- Skip past any current clip and engine, then return the next phrase's volume.
function phrase(S)
 R.onClientEndMission();clear();R.update(S,.01)
 return played[1] and played[1].volume,played[1] and played[1].path
end
function pass(S,t) for i=1,math.ceil(t/.25) do R.update(S,.25) end end
""")

# Falloff is centred on the set, never on the bay, and ends at its range.
vm.execute("""
local S=fresh()
assert(R.mode()==0 and not phrase(S))
R.cycle(1);assert(R.mode()==1)
local set=vec3(-1.315,4.01,2.02)
eye=set;local near,path=phrase(S);assert(path:find("r900b1"))
eye=vec3(0,0,0);local bay=phrase(S)
eye=set+vec3(0,10,0);local far=phrase(S)
assert(near>bay and bay>far and far>0)
eye=set+vec3(0,14.1,0);assert(not phrase(S))
-- 1.1.8: the garage set stands beside the laptop and still reaches the bay.
S.loft130=true
eye=vec3(6.50,4.62,1.02);near=phrase(S)
eye=vec3(0,0,0);bay=phrase(S)
assert(near>bay and bay>.02)
S.loft130=nil
assert(not phrase(nil) and not phrase({}))
""")

# Aim, stations and wheel volume at the set, with negative cases.
vm.execute("""
local S=fresh()
eye=vec3(-1.315,2.6,2.02)
R.cycle(-1);assert(R.mode()==0)
assert(R.aimed(S) and select(2,R.hint(S)):find("Turn on"))
S.fluids1000={held="oil"}; assert(not R.aimed(S)); S.fluids1000=nil
local ok,msg,saved=R.use(S,1)
assert(not ok and not saved and not S.data.business.decor500)
ok,msg,saved=R.use(S,0);assert(ok and not saved and S.radio and R.mode()==0 and R.station(S)=="AM 353")
local nextShop=fresh(); R.update(nextShop,.1);assert(nextShop.radio)
R.use(S,0);assert(not S.radio and R.mode()==1)
R.use(S,0);assert(R.mode()==2)
R.use(S,0);assert(R.mode()==0 and R.station(S)=="Off")
R.use(S,0)
ok,msg,saved=R.use(S,1);assert(ok and saved and shadetree_decor500.volume(S.data)==1.4)
assert(shadetree_decor500.valid(S.data))
ok,msg,saved=R.use(S,1);assert(ok and not saved)
for _,v in ipairs({1,.65,.35,.35}) do R.use(S,-1);assert(shadetree_decor500.volume(S.data)==v) end
-- The tool menu retunes the same set, so AM cannot keep playing underneath.
assert(S.radio);R.update(S,.01);R.cycle(1);assert(not S.radio and R.mode()==1)
for _,k in ipairs({"hand","carry","grip10","under","diagnosis","tools","truck700","test806"}) do
 S[k]={};assert(not R.aimed(S) and not R.hint(S) and not R.use(S,0));S[k]=nil
end
look=vec3(1,0,0);assert(not R.aimed(S))
look=vec3(0,-1,0);assert(not R.aimed(S))
look=vec3(0,1,0);eye=vec3(-1.315,1,2.02);assert(not R.aimed(S))
eye=vec3(-1.315,2.6,2.02);walking=false;assert(not R.aimed(S));walking=true
assert(R.mode()==1)
""")

# AM 353 shares placement and volume. One bar per two seconds, none when off.
vm.execute("""
local S=fresh();S.radio=true
clear();for i=1,40 do R.update(S,.1);R.am(S,.1) end
assert(#played==2 and played[1].path:find("stg_am1") and played[2].path:find("stg_am2"))
S.radioWait=0;clear();R.am(S,.1);assert(#played==0);pass(S,2);R.am(S,.1);local normal=played[1].volume
S.data.business.decor500={stereo160=2};S.radioWait=0;clear();pass(S,2);R.am(S,.1)
assert(played[1].volume<normal*.4)
S.radio=false;S.radioWait=0;clear();R.am(S,.1);R.am(nil,.1);assert(#played==0)
""")

# A healthy engine ducks the radio too, so ducking cannot reveal a fault.
vm.execute("""
local S=fresh()
eye=vec3(0,0,0)
pass(S,5);local quiet=phrase(S)
local d={links={vacuum=true},health={damage={}},bottom={wear=0}}
carAt=vec3(0,1,0)
B.motor(7,d,720,40,190,190,{lope=0,idle=650})
assert(#played==1)
local ducked=phrase(S);assert(ducked<quiet*.5)
pass(S,2);assert(math.abs(phrase(S)-quiet)<1e-9)
A.motor(7,d,720,40,190,190,{},true);assert(phrase(S)<quiet*.5)
pass(S,2);carAt=vec3(0,20,0)
B.motor(7,d,720,40,190,190,{lope=0,idle=650});A.motor(7,d,720,40,190,190,{},true)
assert(math.abs(phrase(S)-quiet)<1e-9)
carAt=vec3(0,1,0)
""")

# Captions start on and can be switched off, follow audible cues, fade with distance and stay neutral.
vm.execute("""
local S=fresh()
local d={links={vacuum=true},health={damage={[26]=80}},bottom={wear=0}}
local p={lope=0,idle=650}
local function run() B.stop();return B.motor(7,d,720,40,190,190,p) end
R.stop();clear();assert(R.captions() and R.setCaptions(false)==false);clear()
assert(files["settings/shadetree_listening095_v1.json"].captions==false and not R.captions() and run()=="rod" and #said==0)
assert(R.setCaptions(true) and R.setCaptions(true) and R.captions() and files["settings/shadetree_listening095_v1.json"].captions)
clear();run();assert(#said==1 and said[1].text:find("knock") and not said[1].text:find("Faint"))
run();assert(#said==1)
pass(S,3);clear();carAt=vec3(0,12,0);run();assert(#said==1 and said[1].text:find("Faint"))
pass(S,3);clear();carAt=vec3(0,30,0);run();assert(#said==0 and #played==0)
carAt=vec3(0,1,0);d.health.damage[26]=0;clear();assert(not run() and #said==0)
-- Two sounds stay on one steady line and unknown keys are ignored.
R.heard("rod",1);R.heard("tick",1)
assert(said[#said].text:find("knock") and said[#said].text:find("tick"))
local n=#said;R.heard("rod",1);R.heard("lash",1);assert(#said==n)
assert(not R.heard("invalid",1) and not R.heard("rod",0) and #said==n)
for _,k in ipairs({"rod","lash","skip","squeal","chirp","hiss","flange","flutter","vent","spit","labour","skip270","cool"}) do
 pass(S,3);clear();assert(R.heard(k,1))
 local text=said[1].text:lower()
 for _,part in ipairs({"bearing","lifter","valve","belt","vacuum","gasket","pump","engine","battery"}) do assert(not text:find(part),text) end
end
pass(S,3)
""")

# The belt cue needs slip and rotation, spaces its chirps and keeps cars apart.
vm.execute("""
local S=fresh()
carAt=vec3(0,1,0);clear()
assert(not A.belt(7,800,0) and not A.belt(7,800,nil) and not A.belt(7,0,1) and not A.belt(nil,800,1))
assert(#played==0 and #said==0)
assert(A.belt(7,800,.2)=="chirp" and said[1].text:find("chirps"))
assert(played[1].path:find("stg_beltSlip091"))
local soft=played[1].volume
local function count(id,slip) clear();local n=0;for i=1,80 do if A.belt(id,800,slip) then n=n+1 end end;return n end
local light,heavy=count(7,.2),count(7,1)
assert(light>=8 and light<=10 and heavy>light and heavy<=27)
A.belt(7,800,0);clear();assert(A.belt(7,800,1)=="squeal" and played[1].volume>soft)
-- A second car does not reset the first one's spacing.
A.belt(7,800,0);A.belt(8,800,0);clear()
for i=1,8 do A.belt(7,800,.2);A.belt(8,800,.2) end
assert(#played==2)
A.belt(7,800,0);clear();carAt=vec3(0,40,0);assert(not A.belt(7,800,1) and #played==0)
assert(A.belt(7,800,1,vec3(0,1,0))=="squeal")
R.toggleCaptions();A.belt(7,800,0);clear()
carAt=vec3(0,1,0);assert(A.belt(7,800,1) and #played==1 and #said==0)
""")
print("PASS radio falloff, controls, volume, ducking, captions and belt chirp cue")
