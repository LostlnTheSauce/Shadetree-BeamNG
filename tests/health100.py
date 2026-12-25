"""Check project wear and the actual vehicle/GE Lua boundary using an engine stand-in."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import wave

lua=LuaRuntime()
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health'):
    lua.globals()['shadetree_'+k]=lua.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
lua.globals().carb=lua.execute(Path('mod/lua/vehicle/extensions/stgCarb.lua').read_text())
for name in ('rod','tick','ping','slap','hiss','chain'):
    with wave.open('mod/art/shapes/shadetree_grant/stg_'+name+'.wav') as w:
        assert (w.getframerate(),w.getnchannels(),w.getsampwidth(),w.getnframes())==(44100,1,2,10584)
lua.execute("""
local H,A,F=shadetree_health,shadetree_assembly,shadetree_fleet
local d=A.new()
local function stand(project)
 project.service.stage="stand"
 project.service.mounts={0,0}
 project.links.fuel=false
 for k in pairs(project.service.links) do project.service.links[k]=false end
end
assert(A.valid(d) and H.valid(nil) and H.condition(d)==100)
assert(H.factor(d)==1 and #H.rows(d)==1 and H.rows(d)[1].name=="No readings yet")
H.new(d,1234,70)
local other=A.new()
H.new(other,1234,70)
assert(H.pack(other)==H.pack(d) and H.condition(d)<73)
H.new(d)
assert(H.seedFault(d,"rings",5,88))
assert(H.symptoms(d).blue>.6 and H.factor(d)<.99)
assert(H.diagnostic(d,5).source=="Oil filler")
-- The laptop never lists a cylinder nobody has tested.
assert(H.rows(d)[1].name=="No readings yet")
assert(H.tools==nil,"no instrument readings without the instrument")
assert(H.repair==nil and H.recondition==nil)
stand(d)
assert(A.valid(d))
for _,fault in ipairs({"pump","bearing","gasket","plug","spring","cam"}) do
 assert(H.seedFault(d,fault,1,76))
 assert(#H.rows(d)==1 and H.rows(d)[1].name=="No readings yet")
end
d=A.new();stand(d);H.new(d)
assert(F.buy(d,4))
local donor=d.rack[1]
local blanks=A.new()
for i=1,5 do
 assert(F.buy(blanks,i))
 assert(#H.rows(blanks.rack[i])==1)
end
H.new(donor)
H.seedFault(donor,"cam",2,74)
H.seedFault(donor,"spring",5,77)
H.seedFault(donor,"rings",6,85)
H.seedFault(donor,"bearing",2,67)
donor.health.damage[76]=88
assert(F.swap(d,1) and d.health.damage[73]==74)
assert(F.swap(d,1) and d.health.damage[73]==0)
assert(F.salvage(d,1))
assert(A.valid(d))
local h=d.health
assert(h.shelf.cam1[1].at==1 and h.shelf.head6[1].at==2)
assert(h.shelf.piston7[1].at==6 and h.shelf.rod5[1].at==2 and h.shelf.crank3[1].v[1]==88)
local function inventory(key,stock,ids,delta,refit)
 local token=H.beforePart(d,key)
 for _,n in ipairs(ids) do stock[n]=stock[n]+delta end
 H.afterPart(d,token,refit)
 assert(H.valid(d.health))
end
local t,b=d.top.stock,d.bottom.stock
h.damage[73]=52
inventory("cam",t,{1},1)
assert(h.damage[73]==0)
inventory("cam",t,{1},-1,true)
assert(h.damage[73]==52 and h.shelf.cam1[1].v[1]==74)
inventory("cam",t,{1},-1)
assert(h.damage[73]==74)
inventory("head1",t,{6},-1)
inventory("head1",t,{6},-1)
assert(h.damage[49]==77)
for i=1,8 do inventory("piston"..i,b,{5,7},-1) end
assert(h.damage[6]==85 and h.damage[26]==67 and not h.shelf.piston7)
inventory("crank",b,{3},-1)
assert(h.damage[76]==88)
h.damage[3]=-1
assert(not H.valid(h))
h.damage[3]=0
assert(not H.receive(d,"bad") and not H.receive(d,"1,4"))
print("PASS seeded diagnostics, repair and project / carried / shelf wear")
local C=carb
local e={idleAV=68,idleAVOverwrite=0,outputAV1=80,ignitionCutTime=0}
local cuts=0
function e:cutIgnition(n) self.ignitionCutTime=n;cuts=cuts+1 end
powertrain={getDevice=function() return e end}
local tune={}
stgPerformance={tuning=function()return tune end}
electrics={values={throttle_input=0}}
obj={getID=function()return 50 end,queueGameEngineLua=function(_,cmd) assert(loadstring(cmd))() end}
local observed={}
Engine={Audio={playOnce=function(bus,path,o)
 assert(bus=="AudioGui" and o.pitch>=.55 and o.volume>.01)
 observed[path:match("stg_(%a+)%.wav")]=true
end}}
local last,serial={},1
shadetree_workshop={vitals=function(...)
 last={...}
 assert(last[1]==50 and last[2]==serial and #last==10)
 H.receive(d,last[10])
end}
local function run(seconds)
 for i=1,seconds*50 do
  e.ignitionCutTime=math.max(0,e.ignitionCutTime-.02)
  C.updateGFX(.02)
 end
end
local function start(oil)
 serial=serial+1
 cuts=0
 C.set(0,false,1,0,serial,oil or 5,100,0,0,H.pack(d):sub(2,-2))
end
d=A.new()
H.new(d)
start()
run(3)
assert(cuts==0 and next(observed)==nil and last[4]>22 and last[9]==0 and d.health.damage[1]>0)
local stale=last[10]
H.seedFault(d,"pump",1,99)
assert(not H.receive(d,stale))
start()
run(2)
assert(last[4]<9 and last[9]==0)
run(5)
assert(last[9]>0 and d.health.damage[25]>1 and observed.rod)
H.new(d)
e.outputAV1=510
start(0)
run(2)
assert(last[9]==0)
run(17)
assert(last[9]==100 and cuts>1)
H.new(d)
tune={knock=.95,limit=4100}
electrics.values.throttle_input=1
start()
run(6)
assert(observed.ping and d.health.damage[9]>1 and cuts>5)
tune={vacuum=0}
electrics.values.throttle_input=.28
e.outputAV1=205
start()
run(3)
assert(cuts>0)
tune={idle=130,pump=.4}
electrics.values.throttle_input=0
e.outputAV1=70
start()
run(2)
assert(e.idleAVOverwrite>e.idleAV)
electrics.values.throttle_input=1
run(1)
assert(cuts>0 and e.idleAVOverwrite==0)
tune={}
electrics.values.throttle_input=0
for id,name in pairs({[74]="chain",[78]="hiss",[9]="slap",[65]="tick"}) do
 H.new(d)
 d.health.damage[id]=97
 start()
 run(2)
 assert(observed[name],name)
 if id==78 then assert(last[8]<100) end
end
C.onExtensionUnloaded()
assert(H.valid(d.health))
print("PASS packet, starvation, knock, limit, idle, pump, vacuum, sound routing and fluids")
""")
