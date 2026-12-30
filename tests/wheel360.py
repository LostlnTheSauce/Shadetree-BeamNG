"""Roll a takeoff, catch and re-use it, and round-trip a deformed native wheel."""
from pathlib import Path
source=Path("tests/wheels2302.py").read_text(encoding="utf8")
exec(source[:source.index('vm.execute("""\nlocal A,B,D,C,U,R=')])
vm.execute('package.preload.ffi=function() return false end; package.path="mod/lua/common/?.lua;"..package.path')
vm.execute(Path('C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/lua/common/mathlib.lua').read_text(encoding='utf8'))
root=Path("mod/lua/ge/extensions/shadetree")
for module in ['bay1000','coach600']:
 vm.globals()['shadetree_'+module]=vm.execute((root/(module+'.lua')).read_text(encoding='utf8'))
vm.execute("""
local B,U,D=shadetree_bay1000,shadetree_undercar,shadetree_delivery170
local d=shadetree_assembly.new()
d.business={cash=3000,economy=true,journal={},time600={minute=1000,pace=1}}
d.service={stage='vehicle'}
local c=U.ensure(d)
local items=B.bag120(d).items
local rot=quatFromEuler(0,0,.582)
local S={id=707,loft130=true,rear1000=true,data=d,rot=rot,centre=vec3(5,1,3)}
local function at(x,y,z) return S.centre+rot*vec3(x,y,z) end
S.bench,S.mount=at(4.46,1.06,.9),at(2.8,3.54,.8)
local function point(x,y,z,dx,dy,dz)
 eye=at(x,y,z);f=(rot*vec3(dx,dy,dz)):normalized()
end
local p
for _,v in ipairs(U.items) do if v.sku=="front1" then p=v end end
local wheel=D.wheelItem340(d,p,1)
assert(B.carry340(S,nil,wheel,1))
local key=S.grip10
local function release(x,y)
 point(x,y,1.10,0,1,-.31)
 return B.act(S,"drop",0,function() end)
end
assert(not release(0,-.91) and S.grip10==key,"don't roll under car")
assert(release(-2.1,-2.15) and S.roll360 and not S.grip10)
local start=wheel.y
for j=1,8 do B.roll360(S,.05) end
assert(S.roll360 and wheel.y>start+.35)
local m=reload_save(d)
assert(B.valid(m) and m.bay1000.items[key].sleep and m.bay1000.items[key].z==0)
point(wheel.x,wheel.y,1.25,0,0,-1)
assert(B.wheelAt(S,eye,f)==key)
assert(B.act(S,"use",0,function() end))
assert(S.grip10==key and not S.roll360)
assert(release(-2.10,-2.15))
items.stop=B.item120("u5wheel1","Obstacle")
items.stop.x,items.stop.y,items.stop.z=-1.88,.3,0
local rested=false
for i=1,180 do if B.roll360(S,1/30) then rested=true end end
assert(rested and not S.roll360 and wheel.sleep and wheel.z==0)
assert(wheel.y>start+.3 and wheel.y< -.34 and wheel.rx==wheel.x and wheel.ry==wheel.y)
assert(B.valid(reload_save(d)))
wheel.haul390=true
point(wheel.x,wheel.y,1.10,0,0,-1)
assert(B.wheelAt(S,eye,f)~=key)
for _,v in ipairs(B.rows(d)) do assert(v.id~=key) end
wheel.haul390=nil
-- Four wheels with repeated mesh names. Select the intended bound corner.
local geo={nodes={},flexbodies={}}
local profile=require("shadetreeBarstow240")
local displacements={}
local cap=profile.capMesh
for i=1,4 do
 local cx,cy=i%2==1 and .7 or -.7,i<=2 and -1 or 1
 local ids={}
 for j=0,7 do
  local cid=(i-1)*8+j
  local q=vec3(cx+(j%2==0 and -.1 or .1),cy+(math.floor(j/2)%2==1 and -.31 or .31),.3+(j>3 and -.32 or .32))
  geo.nodes[cid]={pos=q}
  displacements[cid]=rot*vec3(-q.x+(j==6 and .02 or 0),-q.y,q.z)
  table.insert(ids,cid)
 end
 for _,k in ipairs({"steelwheel_15b_14x6","tire_03b_14x6_25",cap}) do
  table.insert(geo.flexbodies,{mesh=k..string.rep('D',i-1),originalMesh=k,partOrigin=k,_group_nodes=ids})
 end
end
local car={getNodePosition=function(_,i)return displacements[i]end,getJBeamFilename=function()return "barstow"end}
core_vehicles={}
scenetree={findObjectById=function(id)return id==S.id and car end}
core_vehicle_manager={getVehicleData=function()return {vdata=geo}end}
local carrier=shadetree_coach600.carrier360()
local W=require("shadetreeWheel360")
local function verify(i)
 wheel.wheel2302=i<=2 and "front1" or "rear1"
 B.capture360(S,wheel,i,1)
 local s=assert(wheel.cage360)
 assert(s.corner==i and #s.nodes==8 and #s.flex==2 and W.valid(wheel))
 for _,f in ipairs(s.flex) do assert(f.mesh~=cap,"loose rim duplicated removed hubcap") end
 assert(math.abs((s.nodes[7][4]-s.nodes[1][4])-(s.nodes[7][1]-s.nodes[1][1])+.02)<.00001)
 assert(B.valid(reload_save(d)))
 local name=s.flex[1].mesh
 s.flex[1].mesh="wheel_1_forged"
 assert(not B.valid(d))
 s.flex[1].mesh=name
 local called=false
 local function near(a,b) assert((a-b):length()<.001,tostring(a)..tostring(b)) end
 carrier.show=function(_,it,shape,origin,pose)
  called=true
  near(origin+pose*vec3(unpack(shape.center)),at(wheel.x,wheel.y,wheel.h*.5))
  near(pose*vec3(i%2==1 and -1 or 1,0,0),vec3(0,0,1))
  return true
 end
 W.show(S,key,wheel,at(wheel.x,wheel.y,0),rot,error)
 assert(called)
 wheel.cage360=nil
 B.capture360(S,wheel,i,3)
 assert(not wheel.cage360,"wrong model must fall back")
end
for i=1,4 do verify(i) end
""")
print("PASS wheel pickup, rolling, catch, obstruction, cargo, save, all four native corners and deformation")
