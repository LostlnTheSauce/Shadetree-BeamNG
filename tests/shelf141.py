"""Probe the collision triangles used by the warehouse and actual Lua shelf pickup."""
from pathlib import Path
import xml.etree.ElementTree as ET
exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
src=Path("mod/lua/ge/extensions/shadetree")
for name in "parts120 handling stand loft130 battery130 dipstick130".split():
    vm.globals()['shadetree_'+name]=vm.execute((src/(name+'.lua')).read_text())
root=ET.parse("mod/art/shapes/shadetree_grant/stg_walls130.dae")
url=root.find(".//{*}node[@name='Colmesh-1']/{*}instance_geometry").get("url")[1:]
mesh=root.find(".//{*}geometry[@id='%s']/{*}mesh"%url)
pts=list(map(float,mesh.find(".//{*}float_array").text.split()))
ids=list(map(int,mesh.find("{*}triangles/{*}p").text.split()))[::2]
faces=[]
for i in range(0,len(ids),3):
    points=[pts[3*j:3*j+3] for j in ids[i:i+3]]
    for axis in range(3):
        if len(set(p[axis] for p in points))==1:
            faces.append((axis,points[0][axis],[(p[(axis+1)%3],p[(axis+2)%3]) for p in points]))
            break
def ray(x,y,z,a,b,c,limit):
    p=(x,y,z)
    v=(a,b,c)
    for axis,k,tri in faces:
        if abs(v[axis])<1e-7:continue
        t=(k-p[axis])/v[axis]
        if not 0<t<limit:continue
        u,w=[p[j]+v[j]*t for j in ((axis+1)%3,(axis+2)%3)]
        signs=[(x2-x1)*(w-y1)-(y2-y1)*(u-x1) for (x1,y1),(x2,y2) in zip(tri,tri[1:]+tri[:1])]
        if min(signs)>=-1e-7 or max(signs)<=1e-7:limit=t
    return limit
n=0
for x in (-1.85,3.73):
    for h in (.04,.36,.88,1.02,1.24,1.38,1.42):
        for dx in (-1.14,-.83,-.39,0,.39,.83,1.14):
            assert abs(ray(x+dx,5.85,h,0,1,0,2)-.795)<.001
            assert abs(ray(x+dx,7.74,h,0,-1,0,2)-.445)<.001
            n+=2
        for sign in [-1,1]:
            assert abs(ray(x+1.26*sign,6.79,h,-sign,0,0,2)-.065)<.001
            n+=1
    for h in (1.48,1.62,1.91,2.19):
        for dx in (-1.14,0,1.14):
            assert ray(x+dx,5.85,h,0,1,0,2)==2, "invisible collision above low shelf"
for h in (.22,.66,1.14,1.67):
    assert ray(-2.7,5.91,h,1,0,0,7.4)==7.4
print(n,"front, back and end probes, open center aisle")
vm.globals().surface=ray
vm.execute("""
local B=shadetree_bay1000
local S={centre=vec3(-209.85,-28.45,120.9),rot=quatFromEuler(0,0,.7),data=assert(shadetree_scenarios.build(10)),rear1000=true,loft130=true,objects={},pos={},bench=vec3(0,0,.9)}
B.prepare(S.data)
assert(shadetree_stand.resume(S,nil))
S.mount=S.transfer.mount
local function at(x,y,z)return S.centre+S.rot*vec3(x,y,z)end
local right,forward=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
function castRayStatic(p,f,dist)
 local v=p-S.centre
 return surface(v:dot(right),v:dot(forward),v.z,f:dot(right),f:dot(forward),f.z,dist)
end
local n=0
for k,o in pairs(S.data.bay1000.items) do
 if math.abs(o.y-6.97)<.33 or o.z==.934 then
  local p=at(o.x,o.y,o.z+o.h*.5)
  local eye=p+S.rot*vec3(.008,-.95,.43)
  core_camera.getPosition=function()return eye end
  core_camera.getForward=function()return (p-eye):normalized() end
  local ok,msg=B.act(S,"use",0,function()end)
  assert(ok and S.grip10==k,"missed "..k.." got "..tostring(S.grip10).." / "..tostring(msg))
  S.grip10=nil
  n=n+1
 end
end
assert(n>=49,n)
print(n,"stock pieces reached through shelf fronts")
""")
