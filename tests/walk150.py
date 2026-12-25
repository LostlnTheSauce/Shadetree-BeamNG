"""Walk the bench to stand route, back off and circle the hoisted engine, and retest the shelf corners.
The rear beam corners hang from the roof. No floor post, collision or visual, may return between bench and stand."""
from pathlib import Path
import math, re
import xml.etree.ElementTree as ET
art=Path("mod/art/shapes/shadetree_grant")
def positions(name,node=None):
    root=ET.parse(art/("stg_"+name+".dae"))
    if node:
        url=root.find(".//{*}node[@name='%s']/{*}instance_geometry"%node).get("url")[1:]
        mesh=root.find(".//{*}geometry[@id='%s']/{*}mesh"%url)
    else:
        mesh=root.find(".//{*}mesh")
    pts=list(map(float,mesh.find(".//{*}float_array").text.split()))
    return mesh,[pts[i:i+3] for i in range(0,len(pts),3)]
mesh,pts=positions("walls130","Colmesh-1")
ids=list(map(int,mesh.find("{*}triangles/{*}p").text.split()))[::2]
faces=[]
for i in range(0,len(ids),3):
    tri=[pts[j] for j in ids[i:i+3]]
    for axis in range(3):
        if len(set(p[axis] for p in tri))==1:
            faces.append((axis,tri[0][axis],[(p[(axis+1)%3],p[(axis+2)%3]) for p in tri]))
            break
assert len(faces)>100,len(faces)
def ray(p,v,limit):
    for axis,k,tri in faces:
        if abs(v[axis])<1e-7:continue
        t=(k-p[axis])/v[axis]
        if not 0<t<limit:continue
        u,w=[p[j]+v[j]*t for j in ((axis+1)%3,(axis+2)%3)]
        signs=[(x2-x1)*(w-y1)-(y2-y1)*(u-x1) for (x1,y1),(x2,y2) in zip(tri,tri[1:]+tri[:1])]
        if min(signs)>=-1e-7 or max(signs)<=1e-7:limit=t
    return limit
# A walking player is a .3 m column from the shins to above the eyes. Carrying adds reach at hand height.
WALK=[(.3,h) for h in (.1,.45,.9,1.35,1.85)]
CARRY=[(.4,h) for h in (.85,1.05,1.3)]
def clear(a,b,body=WALK,label=""):
    dx,dy=b[0]-a[0],b[1]-a[1];n=math.hypot(dx,dy);ux,uy=dx/n,dy/n
    for r,h in body:
        for s in (-1,0,1):
            p=(a[0]-uy*r*s,a[1]+ux*r*s,h)
            got=ray(p,(ux,uy,0),n)
            assert got==n,"%s blocked %.2f m along at height %.2f, side %d"%(label,got,h,s)
    return len(body)*3
n=0
# Bench front is y 4.375, stand handles sit near y 3.99.
bench,stand=(1.1,3.9),(3.74,3.9)
# Both directions, empty handed and carrying a part.
for body in (WALK,WALK+CARRY):
    n+=clear(bench,stand,body,"bench to stand")
    n+=clear(stand,bench,body,"stand to bench")
    n+=clear((1.9,4.12),(3.2,4.12),body,"bench end to stand corner")
# Back away from the stand, straight and toward the bench.
for end in [(3.74,3.0),(2.6,3.15),(3.0,3.2)]:
    n+=clear(stand,end,WALK,"back away")
    n+=clear(end,stand,WALK,"return")
# Circle the stand with the engine hanging over it.
ring=[(3.74+1.05*math.cos(i*math.pi/12),4.62+1.05*math.sin(i*math.pi/12)) for i in range(24)]
for a,b in zip(ring,ring[1:]+ring[:1]):
    n+=clear(a,b,WALK,"circle stand")
# The former post and its collision are gone at every height.
for s in (-1,1):
    for h in (.1,1,2,3.1):
        assert ray((s*2.51-.4,4.13,h),(1,0,0),.8)==.8,"post collision at %d %.1f"%(s,h)
        n+=1
# Shelf fronts stay walkable and every outer corner stays sealed against snagging.
n+=clear((-2.3,5.95),(4.9,5.95),WALK,"shelf aisle")
n+=clear((4.9,5.95),(-2.3,5.95),WALK,"shelf aisle back")
for cx,sx in [(-3.045,-1),(-.655,1),(2.535,-1),(4.925,1)]:
    # Low 1.44 m shelving introduced in 0.17.0.
    for h in (.2,.9,1.42):
        p=(cx+.2*sx,6.645-.3,h);q=(cx-.05*sx,6.695)
        d=math.hypot(q[0]-p[0],q[1]-p[1])
        got=ray(p,((q[0]-p[0])/d,(q[1]-p[1])/d,0),d)
        assert got<d,"open corner %.3f at height %.1f"%(cx,h)
        n+=1
# Clear the former drawer footprint and the full approach to the rail.
for body in (WALK,CARRY):
    n+=clear((-3.4,4.05),(-3.4,6.05),body,"old drawer bench")
    n+=clear((-4.78,4.72),(-4.78,7.74),body,"drawer and washer fronts")
for y in (4.56,5.73,6.90,7.48):
    for h in (.1,.45,.85):
        assert abs(ray((-4.7,y,h),(-1,0,0),2)-(.935 if y<7 else 1.205))<.001
        n+=1
print(n,"collision sweeps clear on the bench, stand, circle and shelf routes")
# Visual: nothing hangs or stands in the walking corridor except the hoist pendant.
pendants=[(2.73,3.89)]
for name in ("warehouse130","rails140"):
    for x,y,z in positions(name)[1]:
        if 1.75<x<3.3 and 3.6<y<4.3 and .03<z<2.1:
            assert any(math.hypot(x-a,y-b)<.12 for a,b in pendants),"%s vertex in corridor at %.2f %.2f %.2f"%(name,x,y,z)
# Visual support: the beam corners hang from the roof and the pendant arms reach the beam.
roof=positions("warehouse130")[1]
for s in (-1,1):
    near=[z for x,y,z in roof if abs(x-s*1.93)<.06 and abs(y-4.13)<.06]
    assert near and 3.3<min(near)<3.40 and max(near)>6.5,(s,near and (min(near),max(near)))
rails=positions("rails140")[1]
assert not any(abs(x+1.94)<.07 and abs(y-4.65)<.07 and 1.0<z<1.4 for x,y,z in rails)
for s in (1,):
    near=[z for x,y,z in rails if abs(x-s*1.93)<.04 and abs(y-4.13)<.04]
    assert near and max(near)>3.39 and min(near)<2.9,(s,near and (min(near),max(near)))
# Pendant controls stay where the targeting and the finder already look.
for a,b in pendants:
    box=[z for x,y,z in rails if abs(x-a)<.07 and abs(y-b)<.07 and 1.0<z<1.4]
    assert len(box)>20,(a,b,len(box))
lua=Path("mod/lua/ge/extensions/shadetree")
assert 'hit("hoist",-1.94,1.69,-.38,.185)' not in (lua/"stand.lua").read_text()
assert 'hit("hoist",2.73,.93,-.38,.185)' in (lua/"stand.lua").read_text()
assert "at(2.73,3.89,1.19)" in (lua/"finder130.lua").read_text()
print("corridor clear, beam corners hung, one pendant beside the stand")
