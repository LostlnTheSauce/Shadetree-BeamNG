"""Exercise both timing cover choices and oil loss after save/reload."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
for name in ("consequences1000","pulse806","story800"):
 vm.globals()["shadetree_"+name]=vm.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text())
vm.execute("""
local A,T,D,C=shadetree_assembly,shadetree_top,shadetree_dyno,shadetree_consequences1000
local d=A.new()
d.service.stage="stand";d.service.index=0
local function act(k)assert(T.act(d,k,0)) end
local function wet() return D.risk(d)%4>=2 end
assert(not wet())
for _,k in ipairs({"belt","pump","balancer","cover","seal"}) do act(k) end
local S={data=d,centre=vec3(0,0,0),mount=vec3(0,0,1),bench=vec3(0,0,1),rot=quatFromEuler(0,0,.71),surgery=true,objects={}}
local function spawn(k) S.objects[k]=k end
local function move() end
shadetree_surgery.position(S,spawn,move,S.rot)
assert(S.surgeryTargets.cover and S.surgeryTargets.seal)
d.bay1000={items={cover={label="Timing cover",minor={kind="surgery",id="cover"}}}}
S.grip10="cover"
S.surgery=false
debugDrawer={drawSphere=function()end}; ColorF=function()end
local eye=S.mount+S.rot*vec3(.55,1.12,.27)
core_camera.getPosition=function()return eye end
for _,offset in ipairs({{0,-.21},{.115,-.197},{-.102,-.255},{0,-.379},{0,-.441}}) do
 local p=S.mount+S.rot*vec3(offset[1],.338,offset[2])
 core_camera.getForward=function()return (p-eye):normalized()end
 local title,msg=shadetree_bay1000.hint(S,function()end)
 assert(msg:find("without gasket"),msg)
end
d.bay1000=nil;S.grip10=nil
act("cover")
assert(not T.act(d,"seal",0) and not T.act(d,"chain",0))
for _,k in ipairs({"balancer","pump","belt"}) do act(k) end
d.service.stage="vehicle"
d=reload_save(d)
assert(T.valid(d.top) and not T.fault(d.top) and wet())
assert(A.valid(d))
local oil=d.bottom.oil
C.tick(d,5,0,0)
assert(d.bottom.oil==oil)
C.tick(d,5,1200,.1)
assert(C.effects(d).leak>0 and d.bottom.oil<oil and d.bottom.oil>oil-.01)
d.service.stage="stand"
for _,k in ipairs({"belt","pump","balancer","cover","seal","cover","balancer","pump","belt"}) do act(k) end
assert(T.valid(d.top) and not T.fault(d.top) and not wet())
oil=d.bottom.oil
C.tick(d,5,1200,.1)
assert(C.effects(d).leak==0 and d.bottom.oil==oil)
print("PASS front face aim, dry cover, reload, oil loss while running, reseal and repair")
""")
