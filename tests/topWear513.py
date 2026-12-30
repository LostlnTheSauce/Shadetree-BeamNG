"""Head, valve train and timing wear. Uses the ordinary BeamNG mathlib test fixture."""
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np

base=Path('mod/art/shapes/shadetree_grant')
def vertices(model):
    root=ET.parse(base/f"stg_{model}.dae")
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in root.findall('.//{*}float_array')]
    assert np.isfinite(v).all() and np.isfinite(n).all()
    assert np.allclose(np.linalg.norm(n,axis=1),1,atol=.0003)
    return np.vstack([v[np.fromstring(t.text,sep=" ",dtype=int)[::2]] for t in root.findall('.//{*}triangles/{*}p')])*1000

for model in ['chain','spring','camshaft','camshaft2','camshaft3','camshaft4','camshaft5']:
    original=vertices(model)
    worn=vertices(model+'Worn513')
    assert np.allclose(original.min(axis=0),worn.min(axis=0))
    assert np.allclose(original.max(axis=0),worn.max(axis=0))
    if model=='chain':
        fixed=(original[:,0]>0)|(original[:,2]>0)|(original[:,2]<-190)
        assert np.allclose(worn[fixed],original[fixed])
        assert (worn[:,0]-original[:,0]).max()>13
    elif model=='spring':
        for z in (0,60):
            assert np.allclose(worn[worn[:,2]==z],original[original[:,2]==z])
        assert not np.allclose(np.sort(original[:,2]),np.sort(worn[:,2]))
    else:
        for center in (-426,-154,-398,-126):
            def lift(points):
                band=points[abs(points[:,1]-center)<7.01]
                return np.linalg.norm(band[:,[0,2]],axis=1).max()-17
            assert .44<lift(worn)/lift(original)<.49
print("PASS 7 wear meshes, original contact points, chain slack, spring pitch, four worn lobes per shaft")

exec(Path("tests/visual510.py").read_text().split('vm.execute("""\nlocal V=require')[0])
vm.globals().shadetree_phase260=vm.execute(Path("mod/lua/ge/extensions/shadetree/phase260.lua").read_text(encoding="utf8"), name="phase260")
setup=Path("tests/visual510.py").read_text().split('vm.execute("""\nlocal V=require')[1].split('local full,cam=')[0]
vm.execute('local V=require'+setup+"""
worn180=function(m,b)
 local base=require("stgCond180").known(m)
 return base and (base==b or base==b.."513" or base==b.."1100") or m==b.."Worn510" or m==b.."Worn513"
end
local P,T,U=shadetree_phase260,shadetree_tools1000,shadetree_service
local Top=require("stgTop513")
local m=S.objects
d.top.cam=1
show()
assert(m.top_cam=="camshaft" and m.top_chain=="chain" and m.svc_spring3=="spring")
a[50],a[73],a[74]=80,80,80
show()
assert(worn180(m.top_cam,"camshaft") and worn180(m.top_chain,"chain"))
assert(worn180(m.svc_spring3,"spring") and worn180(m.svc_spring4,"spring"))
local count=replacements
show()
assert(count==replacements and m.svc_spring2=="spring")
for i=1,16 do
 local travel=V.transmit(d,i,.006)
 assert((travel<.006)==(i%4==3))
end
for i=1,5 do
 d.top.cam=i
 show()
 local suffix=i==1 and "" or i
 assert(worn180(m["top_cam"..suffix],"camshaft"..suffix))
end
d.top.cam=1
a[50],a[73],a[74]=0,0,0
show()
assert(m.top_cam=="camshaft" and m.top_chain=="chain" and m.svc_spring3=="spring")
assert(worn180(Top.head({0,0,55},1),"spring") and Top.head({0,0,55},3)=="spring")
S.inspect105=true
S.grip10="r1"
local cam={model="camshaft2",cargo={k="cam",sku=2,wear={{key="cam2",v={88}}}}}
for _,o in ipairs({cam,{model="chain",repair510={sku=8,w=78}},{model="spring",repair510={sku=5,w=78}}}) do
 local function inspect()
  assert(V.loose(S,"r1",o,eye,Q,{},function(k,model,p,q)
   assert(worn180(model,o.model) and V.visual(model))
   spawn(k,model);move(k,p,q)
  end))
  return positions.partr1.q*vec3(0,0,1)
 end
 local first=inspect()
 o.yaw=math.pi
 if o==cam then assert(first:dot(inspect())<-.99) else inspect() end
end
S.grip10=nil
S.carry={kind=1,id=2,refit=true}
d.top.stock[2]=2
h.shelf.cam2={{at=2,v={81}}}
shadetree_handling.position(S,spawn,move)
assert(worn180(m.carry_camshaft2,"camshaft2"))
local carried=positions.carry_camshaft2
assert((carried.p+carried.q*vec3(0,-.3079,0)-eye-f*.57):length()<.011)
S.carry.refit=nil
shadetree_handling.position(S,spawn,move)
assert(m.carry_camshaft2=="camshaft2")
S.carry=nil
print("PASS installed, loose, held and refit models, refit stock, unchanged healthy neighbours and rotated inspection")

local turn={kind="service",id="turn260"}
local function rocker(i) return U.travel513(S,{kind="service",id="rocker"..i}) end
d.service.covers={false,true}
a[67]=91
assert(rocker(5):find("0 / 720") and not rocker(12))
S.bare10=true
assert(not P.action(S,turn,1) and not S.travel513)
S.bare10=nil
for i=1,8 do if T.current(d).size~="3/4" then assert(T.next(d,1)) end end
for i=1,48 do assert(P.action(S,turn,i%2==0 and 1 or -1)) end
assert(rocker(5):find("15 / 720"))
for i=1,48 do assert(P.action(S,turn,1)) end
local function mm(i) return tonumber(rocker(i):match("([%d.]+) mm")) end
assert(mm(3)>10 and mm(5)<8 and mm(6)<8 and mm(7)>10 and not rocker(12))
show()
debugDrawer={drawSphere=function()end}
ColorF=function()end
for i=1,8 do
 eye=S.mount+Q*vec3(-.71,.33,.47)
 f=(S.serviceTargets["rocker"..i]-eye):normalized()
 local title,msg=B.hint(S,function() end)
 assert(msg and msg:find("Spring travel") and msg:find("Cyl "..math.ceil(i/2)),i.." "..tostring(title).." "..tostring(msg))
end
S.inspect105=nil
assert(not rocker(5))
S.inspect105=true
d.service.rods[5]=false;show();d.service.rods[5]=true;show()
assert(rocker(5):find("0 / 720") and mm(6)<8)
a[67]=0
assert(rocker(6):find("0 / 720"))
d.service.covers[2]=false
for i=1,48 do assert(P.action(S,turn,-1)) end
assert(mm(5)>10 and mm(6)>10 and mm(12)>10)
d.service.covers[1]=true
show()
assert(not rocker(5) and mm(12)>10)
print("PASS 720 deg travel by hand, reversal, both banks, missing parts, cover access and condition invalidation")
""", name="topWear513")

