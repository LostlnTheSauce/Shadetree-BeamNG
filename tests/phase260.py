"""Mechanical phase / real BeamNG mathlib, no launch and no user profile access."""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
folder=Path("mod/lua/ge/extensions/shadetree")
for name in ("phase260","story800","parts120","wrench105","handling"):
    vm.globals()["shadetree_"+name]=vm.execute((folder/(name+".lua")).read_text(encoding="utf8"))
vm.execute("""
local B,D,A,T=shadetree_bay1000,shadetree_direct1000,shadetree_assembly,shadetree_tools1000
local P,K=shadetree_phase260,shadetree_shortblock
local d=A.new()
assert(P.valid(d) and not d.phase260)
assert(P.state(d).start and P.state(d).dead==0)
assert(A.valid(d))
B.prepare(d)
local Q=quatFromEuler(0,0,.79)
local S={data=d,mount=vec3(2,-3,1),centre=vec3(2,-4,0),rot=Q,standStage="stand",rear1000=true,
         pos={},objects={},bench=vec3(12,12,.9)}
local eye,f
core_camera={getPosition=function()return eye end,getForward=function()return f end}
gameplay_walk={isWalking=function()return true end}
scenetree={findObjectById=function() return {setScale=function() end} end}
local positions={}
local function move(k,p,q) positions[k]={p=p,q=q} end
local function spawn(k,model) S.objects[k]=model end
local function show()
 assert(D.prepare(S))
 shadetree_service.position(S,spawn,move,Q)
 shadetree_surgery.position(S,spawn,move,Q)
 shadetree_shortblock.position(S,spawn,move,Q)
 shadetree_spark.position(S,spawn,move,Q)
 D.finish(S)
end
local function aim(target,id,x,y,z)
 local p=assert(target[id],id)
 eye=p+Q*vec3(x,y,z)
 f=(p-eye):normalized()
 local h=assert(D.pick(S,eye,f),id)
 assert(h.id==id,id.." hit "..tostring(h.id))
 return h
end
local function action(kind,id,delta) return D.act(S,{kind=kind,id=id},eye,f,delta) end
local s=d.spark
-- 1.8.6: two spring clips hold the cap.
local function cap()
 local on=d.spark.cap
 if on then for i=1,2 do if not (d.spark.clips186 and d.spark.clips186[i]==0) then assert(A.sparkAction(d,"clip"..i,0)) end end end
 local ok,why=A.sparkAction(d,"cap",0)
 if ok and not on then for i=1,2 do assert(A.sparkAction(d,"clip"..i,0)) end end
 return ok,why
end
for i=1,8 do
 assert(A.sparkAction(d,"wire"..i,0))
end
assert(cap())
assert(action("spark","rotor",1))
assert(P.valid(d) and d.phase260.index==1)
assert(cap())
for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
assert(A.sparkStatus(d)==8 and not P.state(d).start)
for i=1,8 do s.wires[i]=P.expected(d,i) end
assert(P.state(d).start and A.sparkStatus(d)==0)
for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
assert(cap())
assert(action("spark","rotor",-1))
assert(cap())
for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
assert(A.sparkAction(d,"wire1",0) and A.sparkAction(d,"wire2",0))
assert(A.sparkAction(d,"wire1",1) and A.sparkAction(d,"wire2",-1))
assert(P.state(d).dead==2 and A.sparkStatus(d)==2 and P.state(d).start)
for n=1,2 do assert(A.sparkAction(d,"wire1",0) and A.sparkAction(d,"wire2",0)) end
assert(P.state(d).dead==0)
assert(A.valid(reload_save(d)))
print("PASS stock legacy, wrong rotor, compensated routing, crossed leads, restored firing and save validation")
local v=d.service
v.stage="stand";v.index=0
local b=d.bottom
b.angle=315
local t=d.top
for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
assert(cap())
show()
local rotorZ=(positions.rotor.p-S.mount):dot(Q*vec3(0,0,1))
assert(math.abs(rotorZ+.0125)<1e-6)
aim(S.sparkTargets,"rotor",.091,.068,.189)
assert(cap())
for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
print("PASS installed rotor height and direct pick above collar")
show()
local h=aim(S.bottomTargets,"turn",.15,.63,.08)
assert(not D.act(S,h,eye,f,1))
assert(T.select(d,"combo"))
for i=1,8 do if T.current(d).size~="3/4" then assert(T.next(d,1)) end end
assert(T.current(d).size=="3/4")
for j=0,47 do
 assert(b.angle==(315+15*j)%720)
 if j%6==0 then
  local i=P.profile.order[(j/6+4)%8+1]
  local _,_,dist=K.slider(b,i)
  assert(math.abs(dist-(.0127*b.stroke+.0254*b.rod))<.00001)
  assert(K.lift(d,2*i-1)==0 and K.lift(d,2*i)==0)
  local angle=math.rad(P.rotor(d))
  local dot=(quatFromEuler(0,0,angle)*vec3(1,0,0)):dot(vec3(math.cos(P.tower(i)),math.sin(P.tower(i)),0))
  assert(dot>.999999,i.." rotor off "..dot)
 end
 if j==0 or j==24 then
  show()
  local part=assert(positions.top_balancer)
  local a=math.rad(79)
  local stripe=part.p+part.q*vec3(.0775*math.sin(a),.052,.0775*math.cos(a))
  assert((stripe-P.pointer(S)):length()<1e-6)
 end
 if j==0 then assert(B.act(S,"wheelFallback",1,function()end))
 else assert(D.act(S,h,eye,f,1)) end
end
assert(b.angle==315)
b.angle=304
assert(D.act(S,h,eye,f,1) and b.angle==315)
b.angle=333
assert(D.act(S,h,eye,f,-1) and b.angle==330)
assert(D.act(S,h,eye,f,-1) and b.angle==315)
assert(D.act(S,h,eye,f,-1) and b.angle==300)
assert(D.act(S,h,eye,f,1) and b.angle==315)
print("PASS 48 steps over 720 crank degrees, rotor, eight compression TDCs, pointer registration and reverse")
v.stage="vehicle";S.standStage="vehicle"
show()
local cold=aim(S.serviceTargets,"turn260",.26,.58,.17)
aim(S.serviceTargets,"auxpulley",.26,.58,.17)
assert(D.act(S,cold,eye,f,1))
S.run806={rpm=900}
assert(not D.act(S,cold,eye,f,-1))
S.run806=nil
assert(D.act(S,cold,eye,f,-1))
v.stage="stand"
print("PASS separate crank fastener, pulley rim and running interlock in vehicle")
v.covers[1]=false;v.covers[2]=false
b.angle=675
show()
for i=1,16 do
 local side=i<=8 and -1 or 1
 aim(S.serviceTargets,"lash"..i,side*.34,.16,.56)
 aim(S.serviceTargets,"rocker"..i,side*.34,.16,.56)
end
assert(not action("service","lash1",1))
assert(T.select(d,"flat"))
assert(action("service","lash1",-1))
assert(P.state(d).ticks==1)
assert(action("service","lash1",1))
assert(action("service","lash1",1))
assert(action("service","lash1",1))
assert(not action("service","lash1",1))
local report=P.state(d)
assert(report.tight==1 and report.dead==1 and report.pressure[1]<.2 and report.pressure[2]==1)
assert(K.lift(d,1)>.0005)
local copy=reload_save(d)
assert(P.valid(copy) and P.state(copy).dead==1)
copy.phase260.preload[1]=.5;assert(not P.valid(copy))
copy.phase260.preload[1]=0;copy.phase260.index=9;assert(not P.valid(copy))
b.angle=(675+465)%720
assert(not action("service","lash1",-1))
b.angle=675
assert(action("service","lash1",-1) and action("service","lash1",-1))
assert(P.state(d).dead==0 and P.state(d).pressure[1]==1)
print("PASS 16 screw and pivot aims, tool gate, loose tick, pressure loss, lifted valve guard, malformed save and recovery")
d.front1100=nil;shadetree_front1100=nil
t.belt=false;t.pump=false;t.balancer=false;t.cover=false;t.seal=false
assert(action("surgery","chain",0))
show()
aim(S.surgeryTargets,"camgear",.2,.6,.09)
aim(S.surgeryTargets,"crankgear",.2,.6,.09)
local cam,crank=positions.top_camgear,positions.top_crankgear
assert((cam.q*vec3(0,0,-1)):dot(crank.q*vec3(0,0,1))<-.999999)
assert(action("surgery","camgear",1))
assert(action("surgery","chain",0))
assert(not action("surgery","camgear",1))
assert(P.state(d).start and P.state(d).pressure[1]<1)
assert(action("surgery","chain",0) and action("surgery","camgear",1))
assert(action("surgery","chain",0))
assert(not P.state(d).start and P.state(d).pressure[1]<.6)
assert(action("surgery","chain",0))
assert(action("surgery","camgear",-1) and action("surgery","camgear",-1))
b.angle=300;assert(not action("surgery","chain",0))
b.angle=315;assert(action("surgery","chain",0))
assert(P.state(d).start and P.state(d).pressure[1]==1)
local book=shadetree_story800
d.business.careerSlot=10
t.chain=false;t.offset=1
local hint=book.guide(d,S)
assert(hint.focus=="camgear",hint.title.." "..hint.objective)
t.offset=0
hint=book.guide(d,S)
assert(hint.focus=="chain",hint.title.." "..hint.objective)
b.angle=300
hint=book.guide(d,S)
assert(hint.focus=="turn",hint.title.." "..hint.objective)
print("PASS Apprentice chain and gold-dot alignment guidance")
print("PASS timing dots, one and two teeth out, chain guard, crank indexing and correction")
""")

# Check exported (not just intended) chain engagement at the workshop origins.
from xml.etree import ElementTree as ET
import numpy as np
where=Path("mod/art/shapes/shadetree_grant")
def points(name,mat=None):
    mesh=ET.parse(where/("stg_"+name+".dae"))
    v=np.fromstring(mesh.find(".//{*}float_array").text,sep=" ").reshape(-1,3)
    if mat:
        g=mesh.find(".//{*}triangles[@material='stg_"+mat+"']")
        v=v[np.fromstring(g.find("{*}p").text,sep=" ",dtype=int)[::2]]
    return v
collar=points("collar180")
ring=collar[np.hypot(collar[:,0],collar[:,1]+.315)<.0435]
tip=points("rotor","brass")[:,2]-.0125
# Include retaining clips at the rim. The register ends at -12 mm.
assert tip.min()>-.012+.008 and tip.min()>collar[:,2].max()+.004 and tip.max()<.024
assert np.count_nonzero(np.isclose(ring[:,2],-.012))>=32
print("PASS brass tip above cap register and below cap roof")
rollers=points("chain","phosphate")
for gear,radius,offset,sign in [("camgear",.0734,0,1),("crankgear",.0367,-.169,-1)]:
    gearpoints=points(gear)
    outer=np.hypot(gearpoints[:,0],gearpoints[:,2]).max()
    band=rollers[(rollers[:,2]-offset)*sign>.001]
    r=np.hypot(band[:,0],band[:,2]-offset)
    assert abs(r.min()-radius+.0033)<.0003
    assert abs(r.max()-radius-.0033)<.0003
    assert r.min()<outer<r.max()
    dot=points(gear,"ivory")
    assert abs(dot[:,0].mean())<1e-6 and np.all(dot[:,2]*sign<-.019)
    print("PASS",gear,"roller span %.2f..%.2f mm, tooth tip %.2f mm"%(r.min()*1000,r.max()*1000,outer*1000))
for n in range(1,7):
    cap=points("capP"+str(n),"brass")
    loom=points("loomP"+str(n),"phosphate")
    for theta in np.arange(8)*np.pi/4:
        lug=np.array([.04*np.cos(theta),.04*np.sin(theta)])
        assert np.linalg.norm(cap[:,:2]-lug,axis=1).min()<.0051
        assert np.linalg.norm(loom[:,:2]-lug+[0,.315],axis=1).min()<.0081
print("PASS six painted cap/loom exports and eight terminal seats per finish")

