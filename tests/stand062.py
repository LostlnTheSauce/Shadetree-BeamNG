"""In-world run stand. Real BeamNG vector and quaternion arithmetic, no game launch."""
from pathlib import Path
exec(Path('tests/visual510.py').read_text().split('\nvm.execute("""')[0])
folder=Path("mod/lua/ge/extensions/shadetree")
for name in ("stand","garage290","pulse806","phase260","motion806","instruments700","probe270","audio806","audio700"):
    vm.globals()["shadetree_"+name]=vm.execute((folder/(name+".lua")).read_text(encoding="utf8"))
vm.compile((folder/"workshop.lua").read_text(encoding="utf8"))
vm.compile(Path("tests/stand062.inc").read_text())
vm.execute("""
local G,A,R=shadetree_garage290,shadetree_assembly,shadetree_stand.run062
local Q=quatFromEuler(0,0,.49)
local d=A.new()
shadetree_bay1000.prepare(d)
d.service.stage="stand";d.service.index=0
d.business={cash=430,economy=true,journal={}}
local S={data=d,centre=vec3(-2,5,1),rot=Q,rear1000=true,objects={},transfer={stage="stand"}}
local m=S.centre+Q*vec3(3.74,4.62,1.18)
local pos,eye,dir={}
core_camera={getPosition=function()return eye end,getForward=function()return dir end}
gameplay_walk={isWalking=function()return true end}
local function draw()
 S.mount=m
 R.position(S,m,Q,function(id,mesh) S.objects[id]=mesh end,function(id,p,q) pos[id]=p end)
end
local function save() return G.valid(d) end
draw()
assert(not S.base062 and not R.owned(d))
assert(not G.buy(d,14,function()return false end) and d.business.cash==430 and not R.owned(d))
assert(G.buy(d,14,save))
assert(d.business.cash==5 and not G.buy(d,14,save))
assert(G.view(d).stand062 and G.view(d).price062==425)
draw()
assert(S.base062 and S.objects.rig062)
local function aim(k,side)
 local spot=R.spots[k]
 local pt=m+Q*vec3(spot[1],spot[2],spot[3])
 eye=pt+Q*vec3(spot[1]>0 and .47 or -.47,.71,k=="panel" and .34 or .81)
 dir=(pt-eye+Q*vec3(side or 0,0,0)):normalized()
 assert(R.target(S,eye,dir)==k,"target "..k)
end
local function act(k,n)
 aim(k,.055)
 aim(k,-.055)
 aim(k)
 if k=="panel" and (not n or n==0) then
  local pt=m+Q*(vec3(.459,.50,-.035)+quatFromEuler(-.56,0,0)*vec3(S.live062 and .016 or .105,.073,-.056))
  dir=(pt-eye):normalized()
  assert(R.target(S,eye,dir)=="panel")
 end
 return R.use(S,k,n or 0,save)
end
assert(not act("panel"))
assert(not R.use(S,"power",0,function() return false end) and not R.connected(S))
for _,k in ipairs({"feed","water","power"}) do assert(act(k)) end
assert(R.connected(S))
assert(not shadetree_stand.rotate(S,4))
assert(not shadetree_stand.check140(S,{}))
assert(not R.need(S))
draw()
assert(pos.feed062==m and pos.water062==m and pos.power062==m)
d.business=reload_save(d.business)
assert(not S.live062 and R.connected(S) and not R.need(S))
local w=d.bottom.wear
d.bottom.wear=100;assert(not act("panel"));d.bottom.wear=w
local gas=d.links.fuel
d.links.fuel=false
draw();assert(pos.union062==m and act("panel") and act("panel") and not d.links.fuel)
d.links.fuel=gas
draw();assert(pos.union062.z<m.z-10)
print("PASS legacy, purchase, failure rollback, reload, targets, disconnected, temporary fuel line, seized")
local function run(n)
 for i=1,n do
  R.tick(S,.03333)
  draw()
  shadetree_motion806.step(S,Q,.03333,nil)
 end
 assert(S.live062,"stopped "..(S.notice or ""))
 return S.live062.packet
end
local function press(x)
 local panelFrame=quatFromEuler(-.56,0,0)
 local pt=m+Q*(vec3(.459,.50,-.035)+panelFrame*vec3(x,.073,-.056))
 eye=pt+Q*vec3(.47,.71,.34)
 dir=(pt-eye):normalized()
 assert(R.target(S,eye,dir)=="panel")
 return R.use(S,"panel",0,save)
end
assert(not press(.016) and not S.live062)
d.top.gasket[2]=false
assert(press(.105) and S.live062)
assert(run(30).rpm<270)
for i=1,24 do R.tick(S,.03333) end
assert(not S.live062 and S.notice:find("No fire"))
d.top.gasket[2]=true
assert(press(.105) and S.live062)
assert(not press(.105) and S.live062)
d.top.wiped140={Cover1=true}
aim("panel")
assert(not R.use(S,"panel",0,save) and S.live062)
run(50)
assert(d.top.wiped140 and d.top.wiped140.Cover1)
assert(press(-.108) and S.live062.gas>.5)
assert(run(6).rpm>1100)
run(28)
assert(not d.top.wiped140)
assert(S.live062.gas==0)
S.live062.elapsed=181
assert(run(3).rpm>450)
assert(press(.016) and not S.live062)
assert(act("panel"))
local p=run(60)
print("idle",p.rpm,p.psi,S.angle806)
local before=S.angle806
run(2)
assert(p.rpm>450 and p.psi>0 and before and S.angle806 and S.angle806~=before)
local original=p.rpm
d.tune=d.tune or shadetree_tune.new()
d.tune.idle=175
assert(run(31).rpm>original+90)
d.tune.idle=0
assert(not act("feed"))
local i=shadetree_instruments700
assert(i.read(d,"scope","sump",p))
assert(i.read(d,"infrared","tube1",p))
assert(i.read(d,"vacuum","plenum",p))
assert(shadetree_probe270.read(S,"oilGauge","oilTap",p))
for i=1,6 do assert(act("panel",1)) end
local hot=run(55)
assert(hot.rpm>1800 and hot.psi>p.psi)
assert(act("panel") and not S.live062)
local h=shadetree_health.new(d)
h.damage[65]=94;h.damage[25]=86;h.damage[78]=91
d.service.covers[1]=false
for i=1,4 do d.service.bolts[i]=0 end
assert(A.testFault(d) and not A.testFault(d,true))
assert(act("panel"))
local sick=run(65)
assert(sick.psi<p.psi and S.live062.profile.tick>.2 and S.live062.white[1]>.6)
assert(S.live062.open and not act("panel",1) and S.live062.gas==0)
assert(act("panel"))
d.service.covers[1]=true
for i=1,4 do d.service.bolts[i]=3 end
assert(act("panel"))
local dst=S.data
S.data=reload_save(d);S.data.serial=17
R.tick(S,.04)
assert(not S.live062 and R.need(S) and not R.connected(S))
S.data=dst
for _,k in ipairs({"feed","water","power"}) do assert(act(k)) end
draw()
assert(pos.water062.z<m.z-10)
assert(shadetree_stand.rotate(S,4))
assert(not act("panel"))
print("PASS start, visual crank, three physical probes, revs, fault cues, open-cover idle, swaps, independent hoses")
""")
