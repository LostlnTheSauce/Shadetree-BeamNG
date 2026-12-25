"""Use the Lua workshop with BeamNG vectors. Test actual ray picks, retention, wear and save boundaries."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
folder=Path('mod/lua/ge/extensions/shadetree')
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for name in 'phase260 firstfire270 surface280 probe270 performance diagnosis instruments700 parts120 handling'.split():
    vm.globals()['shadetree_'+name]=vm.execute((folder/(name+'.lua')).read_text(encoding='utf8'),name=name)
vm.execute("""
local A,F,B,D,H,K=shadetree_assembly,shadetree_surface280,shadetree_bay1000,shadetree_diagnosis,shadetree_health,shadetree_carry1000
local d=A.new();d.systems=shadetree_systems.new()
B.prepare(d)
assert(A.valid(d) and not d.surface280)
local z=vec3(0,0,1)
local S={data=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,0),loft130=true,mount=vec3(0,0,1),objects={},rear1000=true}
local eye,f=vec3(0,0,0),-z
core_camera.getPosition=function()return eye end
core_camera.getForward=function()return f end
local vitals={rpm=806,psi=31.4,id=d.serial}
shadetree_workshop={lastVitals=function()return vitals end}
shadetree_systems.sound=function()end
local function place(k,model) S.objects[k]=k end
local poses={}
local function display(k,p,q) poses[k]=p end
local function draw()D.position(S,place,display,S.rot) end
local function aim(k)
 local p=assert(S.diagnosisTargets[k],k)
 eye=p+z*.48
 assert(D.target(S,eye,f)==k,k)
end
draw()
for _,id in ipairs({"compression","leak","plug","timing","magnet","filter","vacuum","fuelGauge","meter","scope","infrared","oilGauge","sparkLamp"}) do
 aim(id)
 assert(D.tray240(S,eye,f)==id,id)
end
aim("oilGauge")
assert(D.take240(S,eye,f))
draw();aim('oilTap')
local ok,msg=D.act(S,eye,f,0)
assert(ok and msg:find("31.4") and S.diagnosis.contact=="oilTap",msg)
draw();assert(poses.p5coupler270 and poses.p5probeLead270)
eye=eye+z*3;draw();assert(not S.diagnosis.contact)
vitals.id=-99;aim("oilTap");assert(not D.act(S,eye,f,0))
vitals.id=d.serial
S.diagnosis=nil;draw()
S.sparkTargets={}
for i=1,8 do S.sparkTargets["wire"..i]=vec3(i/9,0,0) end
aim("sparkLamp");assert(D.take240(S,eye,f));draw()
local function read(text)
 aim("boot1")
 local success,reason=D.act(S,eye,f,0)
 assert(success and reason:find(text),reason)
end
read("Strong spark")
d.spark.wires[1],d.spark.wires[2]=2,1
read("out of sequence")
d.spark.wires[1],d.spark.wires[2]=1,2
d.spark.coil=false;read("No spark");d.spark.coil=true
d.systems.charge=0;read("No power");d.systems.charge=98
S.diagnosis=nil
print('PASS 13 tray rays, live gauge, disconnect, stale reading rejected, four spark states')
local h=H.new(d)
local b=d.bottom
local sku,rod=b.pistonId,b.rodId
h.damage[1],h.damage[9],h.damage[25]=64,76,55
local t=H.beforePart(d,"piston1")
b.stock[sku]=b.stock[sku]+1;b.stock[rod]=b.stock[rod]+1
H.afterPart(d,t)
local hand={kind=4,id=sku,refit=true,rod=rod}
S.carry=hand
assert(F.wear(d,hand)==76)
eye=vec3(-6.22,7.48,1.62)
local name,hint=B.hint(S)
assert(name=="Parts washer" and hint:find("Wash piston"),tostring(name))
local ok,msg=B.act(S,"use",0)
assert(ok and msg:find("Scoring remains") and S.carry.clean,msg)
assert(not B.act(S,"use",0))
assert(F.wear(d,hand)==76)
local unit,err=K.stow(S);assert(unit,err)
local saved=reload_save(d)
assert(F.valid(saved) and H.valid(saved.health))
local v=saved.carry1000.items[unit.uid]
assert(v.clean and F.wear(saved,v)==76)
S.data=saved
assert(K.take(S,v))
d=S.data;b=d.bottom
assert(S.carry.clean and F.wear(d,S.carry)==76)
t=H.beforePart(d,"piston5")
b.stock[sku]=b.stock[sku]-1;b.stock[rod]=b.stock[rod]-1
H.afterPart(d,t,true)
F.fit(d,"piston5",S.carry)
assert(d.health.damage[13]==76 and d.health.damage[5]==64 and d.health.damage[29]==55)
assert(F.carbon(d,5,76)==0)
assert(F.valid(d) and F.valid(reload_save(d)))
F.run(d,125,1500)
assert(F.carbon(d,5,76)==76)
local pose={x=1,y=2,z=3,a=0,b=0,c=0,w=1}
local sizes={}
scenetree={findObjectById=function(id)return {setScale=function(_,v)sizes[id]=v end} end}
local model='bt_piston5'
local scores='film280_bt_piston5_patinapistonscore'
local q={data=d,rot=S.rot,centre=S.centre,objects={[model]=model},pose805={[model]=pose},bottomScale={}}
local function spawn(id) q.objects[id]=id end
local function move() end
for _,x in ipairs({1.03,1}) do
 q.bottomScale[model]=vec3(x,x,1/x)
 F.position(q,spawn,move)
 assert(sizes[scores] and sizes[scores].x==x and sizes[scores].z==1/x)
end
print('PASS scoring follows different skirt dimensions and resets at stock size')
d.surface280.time=9999
assert(not F.valid(d) and not A.valid(d))
print('PASS wash via E, physical storage, JSON reload, bore 1 to 5, wear retained, new deposits, malformed age refused')
""")
