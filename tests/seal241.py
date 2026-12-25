"""Exported intake gasket, mirrored fit and scripted aim in BeamNG mathlib."""
from pathlib import Path
from xml.etree import ElementTree
import numpy as np

doc=ElementTree.parse('mod/art/shapes/shadetree_grant/stg_seal.dae')
positions,normals=[np.fromstring(a.text,sep=' ').reshape(-1,3,3)
                   for a in doc.findall('.//{*}float_array')]
positions*=1000
assert np.allclose(np.ptp(positions,axis=(0,1)),[59,596,1.53])
for height,side in ((0,-1),(1.3,1),(1.53,1)):
    face=np.isclose(positions[:,:,2],height).all(1)
    assert face.any() and np.allclose(normals[face,:,2],side)

# Check that no projected triangle caps an opening, including the sealing bead.
xy=positions[:,:,:2]
edge=np.roll(xy,-1,axis=1)-xy
def opening(y,z):
    start=xy-[z-46.5,y]
    signs=start[:,:,0]*edge[:,:,1]-start[:,:,1]*edge[:,:,0]
    assert not ((signs>1e-6).all(1)|(signs<-1e-6).all(1)).any(),(y,z)
opening(0,46)
for side in (-1,1):
    for y,z in ((68.5,63),(104,45),(164,45),(205.5,63),(255,43),(290.5,62.5)):
        opening(side*y,z)
print('PASS gasket dimensions, front and rear winding, 13 port and bolt openings')

exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
folder=Path("mod/lua/ge/extensions/shadetree")
for name in ("parts120","wrench105","handling"):
    vm.globals()["shadetree_"+name]=vm.execute((folder/(name+".lua")).read_text(encoding="utf8"))
source=(folder/"workshop.lua").read_text(encoding="utf-8-sig").rsplit("return M",1)[0]
vm.globals().shop=vm.execute(source+"return {setup=function(state) S=state end,aim=aim,pose=sealPose241,slot=slot,sealAim241=M.sealAim241}")
vm.globals().shadetree_workshop=vm.globals().shop
source=(folder/"bay1000.lua").read_text(encoding="utf-8-sig").rsplit("return M",1)[0]
vm.globals().near=vm.execute(source+"return near")
vm.execute("""
local A=shadetree_assembly
local Q=quatFromEuler(0,0,.96)
local d=A.new()
shadetree_bay1000.prepare(d)
local S={data=d,mount=vec3(2,-3,.75),centre=vec3(2,-4,0),rot=Q,standStage="stand",rear1000=true,
         pos={},objects={},bench=vec3(12,12,.9)}
shop.setup(S)
local z=vec3(0,0,1)
for k in pairs(d.loc) do S.pos[k]=S.bench end
for _,k in ipairs({"pump","fuel","throttle","vacuum"}) do S.pos[k]=S.bench end
for i=1,8 do S.pos["rail"..i]=S.bench end
for i=1,4 do S.pos["bolt"..i]=S.bench end
for _,k in ipairs({"nut","lid","filter","base","carb","iron"}) do d.loc[k]=9 end
assert(A.top(d)==0 and not A.manifold(d))
for roll=0,7 do
 local q=quatFromEuler(0,roll*math.pi/4,0)*Q
 S.engineFrame180=q
 for _,side in ipairs({-1,1}) do
  local p,r=shop.pose(S,q,side)
  local key=side<0 and "oldL" or "oldR"
  local head=quatFromEuler(0,-side*math.pi/4,0)*q
  if side<0 then head=quatFromEuler(0,0,math.pi)*head end
  for _,height in ipairs({17,45,63,76}) do
   for _,y in ipairs({-290.5,-205.5,-164,-104,-68.5,0,68.5,104,164,205.5,290.5}) do
    local mouth=S.mount+q*vec3(side*.1621,0,-.2169)+head*vec3(-.10606,y*.001,(4+height)*.001)
    local rim=p+r*vec3((height-46.5)*.001,.001*y,0)
    assert((mouth-rim):length()<.000001,"rim offset")
    local f=r*vec3(0,0,-1)
    local a,k=shop.aim(rim-f*.75,f)
    assert(a=="lift" and k==key,tostring(a).." "..tostring(k))
    if math.abs(y)>290 then
     local down=q*vec3(0,0,-1)
     local eye=rim-down*.75
     S.hand=key
     assert(near(S,eye,down) and not near(S,rim-down*3,down))
     S.hand="iron"
     assert(not near(S,eye,down),"unrelated part caught by extended reach")
     S.hand=nil
     S.grip10="gasket"
     d.bay1000.items.gasket={key=key}
     assert(near(S,eye,down),"loose gasket missed end")
     S.grip10=nil
     d.bay1000.items.gasket=nil
    end
   end
  end
 end
end
d.loc.newL=10; d.loc.newR=11; d.loc.oldL=13; d.loc.oldR=14
for key,side in pairs(A.seals) do
 d.yaw[key]=0
 S.pos[key]=shop.slot(d.loc[key],side)
end
for key in pairs(A.seals) do
 for _,y in ipairs({-.292,-.16,0,.16,.292}) do
  local p=S.pos[key]+Q*vec3(.017,y,.0013)
  local a,k=shop.aim(p+z*.9,z*-1)
  assert(a=="take" and k==key,table.concat({key,tostring(a),tostring(k),y}," "))
 end
end
print("PASS 704 gasket placement and reach cases on both banks, 20 loose pickups on the bench")
""")
