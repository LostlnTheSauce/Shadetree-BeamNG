"""Wear projection and camera-space checks with BeamNG mathlib, no game launch."""
from pathlib import Path

exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
vm.execute('extensions={};package.path="mod/lua/common/?.lua;"..package.path')
for name in ("shortblock", "surgery", "service", "handling", "fixtures1000", "bay1000"):
    src = Path("mod/lua/ge/extensions/shadetree", name + ".lua")
    vm.globals()["shadetree_" + name] = vm.execute(src.read_text(encoding="utf8"), name=str(src))
vm.execute("""
worn180=function(m,b)
 local base=require("stgCond180").known(m)
 return base and (base==b or base==b.."513" or base==b.."1100") or m==b.."Worn510" or m==b.."Worn513"
end
local V=require("stgWear510")
local B,K=shadetree_bay1000,shadetree_shortblock
local d=shadetree_assembly.new()
B.prepare(d)
local eye,f=vec3(1,2,3),vec3(.43,.22,-.9):normalized()
core_camera={getPosition=function()return eye end,getForward=function()return f end}
gameplay_walk={isWalking=function()return true end}
local Q=quatFromEuler(0,0,.79)
local S={data=d,mount=vec3(2,-3,1),centre=vec3(2,-4,0),rot=Q,standStage="stand",rear1000=true,
         pos={},objects={},bench=vec3(12,12,.9)}
local replacements,positions=0,{}
scenetree={findObjectById=function(id)
 return {setScale=function() end,delete=function() replacements=replacements+1 end}
end}
local function move(k,p,q) positions[k]={p=p,q=q} end
local function spawn(k,model) S.objects[k]=model end
local function show()
 assert(shadetree_direct1000.prepare(S))
 shadetree_service.position(S,spawn,move,Q)
 shadetree_surgery.position(S,spawn,move,Q)
 shadetree_shortblock.position(S,spawn,move,Q)
 shadetree_direct1000.finish(S)
end
d.service.stage="stand"
local h=shadetree_health.new(d)
local a=h.damage
local full,cam=K.lift(d,5,150)
assert(full>.010)
for _,n in ipairs({35,67,78,11,19,27}) do a[n]=88 end
local lift,travel,cup=K.lift(d,5,150)
assert(cam==travel and lift<full and cup<travel and lift>0)
local overlap=K.lift(d,5,510)
assert(overlap==0)
show()
local m=S.objects
assert(worn180(m.top_valve5,"valveInstalled250_4") and m.top_valve6=="valveInstalled250_3")
assert(worn180(m.svc_lifter5,"lifter") and worn180(m.top_gasket1,"headSeal"))
assert(m.bt_boreScore3=="boreScore510" and worn180(m.bt_piston3,"piston") and worn180(m.bt_rodCap3,"rodCapWork1100"))
show()
assert(replacements==0)
for _,n in ipairs({35,67,78,11,19,27}) do a[n]=0 end
show()
assert(m.top_valve5=="valveInstalled250_4" and m.svc_lifter5=="lifter" and m.top_gasket1=="headSeal")
assert(m.bt_piston3=="piston" and m.bt_rodCap3=="rodCapWork1100" and positions.bt_boreScore3.p.z<0)
assert(replacements>0)
local total=replacements
show()
assert(replacements==total)
d.service.lifters[5]=false
d.parts=d.parts or {}
d.parts.empty510={["service:lifter5"]=true}
show()
assert(positions.svc_lifter5.p.z<0)
print("PASS installed seats, lifter lost motion, no duplicate, re-fit and steady-state mesh reuse")

local function pick(s,p,id)
 local side=tonumber(id:match("%d+"))>8 and 1 or -1
 local e=S.mount+Q*vec3(s*side,.33,.47)
 local hit=shadetree_direct1000.pick(S,e,(p-e):normalized())
 assert(hit and hit.id==id,id.." targeted "..(hit and hit.id or "nothing"))
end
local function sixteens(kind,prefix,on)
 local targets=kind=="service" and S.serviceTargets or S.surgeryTargets
 for i=1,16 do
  local id=prefix..i
  local p=assert(targets[id],id)
  if on then
   pick(prefix=="lifter" and .18 or .71,p,id)
  else
   local e=S.mount+Q*vec3(.1,.3,.72)
   local sku=prefix=="valve" and (i%2==1 and 3 or 4) or prefix=="lifter" and 7 or 5
   local h=shadetree_parts.repair510.target(S,{repair510={sku=sku}},e,(p-e):normalized())
   assert(h and h.id==id,id.." replacement targeted "..(h and h.id or "nothing"))
  end
 end
end
for i=1,16 do
 d.service.rockers[i]=false;d.service.rods[i]=false;d.service.lifters[i]=true
end
d.service.covers={false,false}
show()
sixteens("service","lifter",true)
sixteens("surgery","spring",true)
for i=1,16 do
 d.top.spring[i]=false;d.service.lifters[i]=false
 d.parts.empty510["service:lifter"..i]=true
end
show()
sixteens("surgery","valve",true)
sixteens("service","lifter",false)
sixteens("surgery","spring",false)
for i=1,16 do
 local stem=positions["top_valve"..i]
 assert((stem.p+stem.q*vec3(0,0,.0576)-S.surgeryTargets["valve"..i]):length()<.0001)
 assert(positions["svc_spring"..i].p.z<0 and positions["svc_lifter"..i].p.z<0)
 d.top.valve[i]=false
end
show()
sixteens("surgery","valve",false)
for i=1,16 do assert(positions["top_valve"..i].p.z<0) end
print("PASS 48 installed and 48 replacement targets on both banks, stem tip registration, no tray duplicates")

local o={model="lifter",yaw=.81,repair510={sku=7,w=88}}
S.grip10="r1"
local function loose()
 assert(V.loose(S,"r1",o,eye,Q,{},function(k,model,p,q)
  assert(shadetree_bounds1000[model] or V.visual(model))
  spawn(k,model);move(k,p,q)
 end))
 return m.partr1
end
assert(worn180(loose(),"lifter"))
S.inspect105=true
assert(worn180(loose(),"lifter"))
S.turn510.t=S.turn510.t-1
assert(worn180(loose(),"lifterWornPressed510") and V.hint(S,o):find("sinks"))
assert((positions.partr1.q*vec3(0,0,1)):dot(f)<-.7)
S.inspect105=nil
assert(worn180(loose(),"lifter") and o.repair510.w==88)
o.repair510.w=0
S.inspect105=true
assert(loose()=="lifter")
S.turn510.t=S.turn510.t-1
assert(loose()=="lifterPressed510" and V.hint(S,o):find("firm"))
o={model="valve",repair510={sku=3,w=88}}
assert(worn180(loose(),"valve"))
assert((positions.partr1.q*vec3(0,0,1)):dot(f)>.8)
o={model="rodCap",repair510={sku=2,w=88}}
assert(worn180(loose(),"rodCapLoose1100"))
o={model="headSeal",repair510={sku=11,w=88}}
assert(worn180(loose(),"headSeal"))
o={model="piston",cargo={k="piston",sku=7,rod=5,wear={{key="piston7",v={0,88}},{key="rod5",v={89}}}}}
assert(worn180(loose(),"piston") and worn180(m.bearingr1,"bearingPair"))
local arr={0,0,0,0,0,0,88,0,0,0,0,0}
o={model="head1",cargo={k="head",sku=6,n=1,wear={{key="head6",v=arr}}}}
assert(loose()=="head1" and worn180(m.partr1Face5,"valveInstalled250_4"))
S.carry={kind=2,id=6,n=1,refit=true}
S.grip10=nil
d.top.stock[6]=1
h.shelf.head6={{at=1,v=arr}}
shadetree_handling.position(S,spawn,move)
assert(worn180(m.carry_head1Face5,"valveInstalled250_4") and m.carry_head1Face6=="valveInstalled250_3")
assert((positions.carry_head1.q*vec3(0,0,1)):dot(f)>.98)
S.carry.angle=math.pi
shadetree_handling.position(S,spawn,move)
assert((positions.carry_head1.q*vec3(0,0,1)):dot(f)<-.98)
print("PASS carried valve faces, head flip, cargo, worn and healthy lifter press and release")

-- Real bottom actions and the shelf -> loose -> shelf transition. Fitting
-- a ring set cannot heal skirt damage or the rod bearing on that assembly.
local R=shadetree_parts.repair510
local C,H=shadetree_carry1000,shadetree_health
local d=shadetree_assembly.new()
B.prepare(d)
local S={data=d,centre=vec3(1,-6,0),mount=vec3(1,-6,1),rot=Q,bench=vec3(2,-5,.9),objects={},rear1000=true}
local a=H.new(d).damage
local b=d.bottom
d.service.stage="stand"
d.parts={next=5,stock={},used={},selected={},tags={p3="oldrings",p11="oldskirt",p27="oldbearing"}}
b.pan,b.panSeal,b.pickup,b.pump,b.oil=false,false,false,false,0
for i=1,8 do b.panBolt[i]=0 end
d.top.head[1]=0
b.rodCap[3]=false
b.rodBolt[5],b.rodBolt[6]=0,0
a[3],a[11],a[27]=84,12,23
local function transfer()
 local t=H.beforePart(d,"piston3")
 assert(shadetree_bottom.act(d,"piston3",0))
 H.afterPart(d,t,true)
end
transfer()
S.carry={kind=4,id=b.pistonId,rod=b.rodId,refit=true,n=3}
local unit=B.item120("piston","Piston")
unit.cargo=assert(C.stow(S))
unit.x,unit.y,unit.z=1,1,.9
local rings=B.item120("ringPack","Rings")
rings.repair510={sku=1,w=0,tag="newrings"}
B.bag120(d).items={p1=unit,p2=rings}
S.grip10="p2"
local point=S.centre+Q*vec3(1,1,1.07)
local up=vec3(0,0,1)
assert(not R.target(S,rings,point+up,up))
local target=assert(R.target(S,rings,point+up,-up))
assert(R.fit(S,rings,target))
assert(not S.grip10 and not d.bay1000.items.p2)
assert(not R.fit(S,rings,target))
assert(C.valid(unit.cargo) and C.check(d))
assert(C.take(S,unit.cargo))
d.bay1000.items.p1=nil
transfer()
assert(a[3]==0 and a[11]==12 and a[27]==23)
assert(d.parts.tags.p3=="newrings" and d.parts.tags.p11=="oldskirt" and d.parts.tags.p27=="oldbearing")
assert(H.valid(d.health))
local mains=B.item120("mainsSet","Main bearings")
mains.repair510={sku=9,w=0,tag="newmains"}
d.bay1000.items.p3=mains
S.grip10="p3";S.carry=nil
a[75],a[76]=78,26
assert(not R.fit(S,mains,{kind="kit",id="mains"}))
assert(S.grip10=="p3" and a[75]==78)
for i=1,8 do b.piston[i],b.rodCap[i]=false,false end
for i=1,5 do b.main[i]=false end
b.crank=false
shadetree_shortblock.position(S,function(k,m) S.objects[k]=m end,move,Q)
for i=1,5 do
 local p=S.mount+Q*vec3(0,(i-3)*.137,-.379)
 local h=assert(R.target(S,mains,p-up,up))
 assert((h.pos-p):length()<.001)
 if i==5 then assert(R.fit(S,mains,h)) end
end
assert(a[75]==0 and a[76]==26 and d.parts.tags.p75=="newmains" and not S.grip10)
assert(H.valid(d.health) and shadetree_parts.valid(d.parts))
print("PASS ring kit on loose piston through refit and main bearing set with crank removed")
local kit=require("stgKit510")
for bank=1,2 do
 local d=shadetree_assembly.new()
 local S={data=d,centre=vec3(0,0,0),mount=vec3(0,0,1),rot=Q,objects={},pose805={},rear1000=true}
 d.service.stage="stand";d.service.index=0
 d.heads1000={quick=true}
 d.heads1000["rocker"..bank]=2
 d.loc.iron=1;d.loc.dual=2;d.loc.oldL=13;d.loc.oldR=14
 d.service.covers[bank]=false;d.top.exhaust[bank]=false
 for i=bank*8-7,bank*8 do
  d.service.rods[i]=false;d.service.rockers[i]=false;d.top.bolt[i]=0
 end
 -- A real head cannot leave with its plug leads still connected.
 assert(shadetree_top.held099(d,bank):find("Disconnect lead"))
 for lead,hole in ipairs(d.spark.wires) do
  if hole>bank*4-4 and hole<=bank*4 then d.spark.wires[lead]=0 end
 end
 local wear=H.new(d).damage
 local slot=32+(bank-1)*4+3
 wear[slot]=86;wear[slot+8]=12
 local function transfer()
  local id="head"..bank
  local event=H.beforePart(d,id)
  assert(shadetree_top.act(d,id,0))
  H.afterPart(d,event,true)
 end
 local bag=B.bag120(d)
 transfer()
 S.carry={kind=2,id=6,n=bank,refit=true}
 local body=B.item120("head1","Head")
 body.cargo=assert(C.stow(S))
 body.x,body.y,body.z,body.h=1,2,.9,.179
 local id=B.key170(bag)
 bag.items[id]=body
 assert(shadetree_heads1000.valid(d) and d.heads1000["bench"..bank].rocker==2)
 assert(not shadetree_heads1000.turn(d,bank,5,"spring"))
 assert(not shadetree_heads1000.ready(d,bank))
 local g=shadetree_bounds1000.head1
 local base=S.centre+Q*vec3(body.x,body.y,body.z)
 local function project()
  local shown={}
  V.loose(S,id,body,base-Q*vec3(g.x,g.y,g.z),Q,g,function(k,m,p,q)
   S.pose805[k]={x=p.x,y=p.y,z=p.z,a=q.x,b=q.y,c=q.z,w=q.w}
   shown[k]=m
  end)
  return shown
 end
 local key="part"..id
 assert(worn180(project()[key.."Face5"],"valveInstalled250_"..(bank==1 and 4 or 5)))
 local pose=S.pose805[key]
 local q=quat(pose.a,pose.b,pose.c,pose.w)
 local p=vec3(pose.x,pose.y,pose.z)
 local function aim(i,spring)
  local j=bank==1 and 9-i or i
  local seat=spring and vec3(.028,(j-4.5)*.068,.153) or vec3(.002,(math.ceil(j/2)-2.5)*.137+.013+(j%2==1 and -.0215 or .0215),.008)
  local pos=p+q*seat
  local ray=q*vec3(.55,0,spring and .8 or -.8)
  return pos+ray,-ray:normalized()
 end
 for i=1,8 do
  local h=assert(kit.pullTarget(S,aim(i,true)))
  assert(h.slot==i and not h.blocked)
  local v=assert(kit.pullTarget(S,aim(i,false)))
  assert(v.slot==i and v.blocked)
 end
 assert(not kit.pull(S,kit.pullTarget(S,aim(5,false))))
 eye,f=aim(5,true)
 local _,cue=B.hint(S,function()end)
 assert(cue and cue:find("Pull spring"),cue)
 S.inspect105=true
 assert(B.act(S,"use",0,function()end))
 S.inspect105=nil
 local spring=S.grip10
 local sp=bag.items[spring]
 sp.x=0
 S.grip10=nil
 assert(not C.take(S,body.cargo))
 assert(not project()[key.."Spring5"])
 eye,f=aim(5,false)
 S.inspect105=true
 assert(B.act(S,"use",0,function()end))
 S.inspect105=nil
 local old=bag.items[S.grip10]
 old.x=0
 assert(old.repair510.w==86 and not project()[key.."Face5"])
 assert(B.valid(d) and B.valid(reload_save(d)))
 d=reload_save(d)
 S.data=d;bag=d.bay1000;body=bag.items[id];sp=bag.items[spring]
 wear=d.health.damage
 assert(not C.take(S,body.cargo) and not project()[key.."Face5"])
 S.grip10=spring
 assert(not kit.headTarget(S,sp,aim(5,true)))
 local fresh=B.item120("valve","Valve")
 fresh.repair510={sku=3,w=0,tag="cleanValve"}
 S.grip10=B.key170(bag)
 bag.items[S.grip10]=fresh
 assert(R.target(S,fresh,aim(5,false)))
 assert(B.act(S,"use",0,function()end))
 S.grip10=spring
 eye,f=aim(5,true)
 assert(B.act(S,"use",0,function()end))
 assert(project()[key.."Face5"]=="valveInstalled250_"..(bank==1 and 4 or 5))
 assert(B.valid(d) and B.valid(reload_save(d)))
 assert(C.take(S,body.cargo))
 bag.items[id]=nil
 transfer()
 assert(wear[slot]==0 and wear[slot+8]==12 and d.parts.tags["p"..slot]=="cleanValve")
 assert(d.heads1000["rocker"..bank]==2)
end
print("PASS both detached heads, both sides, 32 targets, blocked pulls, manual spring and valve replacement, save and refit")
""")
