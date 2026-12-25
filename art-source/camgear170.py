"""0.17.0 cam gear. Rebuilds only stg_camgear.dae with closed faces.

The 0.11 sprocket in drive11.py used open tubes for the web, hub and teeth,
so the faces vanished from the front and back. Every piece here is a capped
solid around the cam axis (Y), wound outward. Origin, axis and outer size
match the old mesh, so fitting, targets and the chain stay where they were.
"""
from pathlib import Path
from math import pi,cos,sin
import numpy as np
src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
a=src[:src.index("box('alloy',0,0,0,.205")]
a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
exec(a)

def face(m,p,ref):
    # Triangle fan wound so the normal points along ref.
    for i in range(1,len(p)-1):
        u,v,w=p[0],p[i],p[i+1]
        if np.dot(np.cross(np.subtract(v,u),np.subtract(w,u)),ref)<0:v,w=w,v
        tri(m,u,v,w)
def at(r,t,y,x=0,z=0):return (x+r*cos(t),y,z+r*sin(t))
def disc(m,y0,y1,ro,ri=0,x=0,z=0,n=64):
    # Solid cylinder or annulus on the Y axis with both faces closed.
    for i in range(n):
        t0,t1=2*pi*i/n,2*pi*(i+1)/n
        c=np.array((cos((t0+t1)/2),0,sin((t0+t1)/2)))
        face(m,[at(ro,t0,y0,x,z),at(ro,t1,y0,x,z),at(ro,t1,y1,x,z),at(ro,t0,y1,x,z)],c)
        if ri:
            face(m,[at(ri,t0,y0,x,z),at(ri,t1,y0,x,z),at(ri,t1,y1,x,z),at(ri,t0,y1,x,z)],-c)
            for y,s in ((y0,-1),(y1,1)):face(m,[at(ri,t0,y,x,z),at(ro,t0,y,x,z),at(ro,t1,y,x,z),at(ri,t1,y,x,z)],(0,s,0))
        else:
            for y,s in ((y0,-1),(y1,1)):face(m,[(x,y,z),at(ro,t0,y,x,z),at(ro,t1,y,x,z)],(0,s,0))
def tooth(m,t,r0,r1,w0,w1,y0,y1):
    # Tapered prism from root to tip, closed on all six sides.
    q=[at(r0,t-w0,y0),at(r0,t+w0,y0),at(r1,t+w1,y0),at(r1,t-w1,y0)]
    q+=[(p[0],y1,p[2]) for p in q]
    mid=np.mean(q,axis=0)
    for f in ((0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)):
        p=[q[i] for i in f]
        face(m,p,np.mean(p,axis=0)-mid)

def build():
    disc('alloy',-.012,.012,.030,.011,n=48)        # hub
    disc('dark',-.0115,.0115,.011,n=32)             # cam nose bore, slightly recessed
    disc('chrome',-.004,.004,.0585,.0295)          # web
    disc('chrome',-.0062,.0062,.068,.058)          # toothed rim
    for i in range(40):tooth('chrome',2*pi*i/40,.0675,.0755,.044,.026,-.0055,.0055)
    for i in range(4):                              # lightening holes read dark from both sides
        t=2*pi*i/4+pi/4;disc('dark',-.0045,.0045,.011,x=.045*cos(t),z=.045*sin(t),n=24)
    for i in range(3):                              # cam bolt holes in the hub
        t=2*pi*i/3+pi/2;disc('dark',-.0125,.0125,.0045,x=.020*cos(t),z=.020*sin(t),n=12)
    disc('ivory',.004,.0058,.003,z=-.055,n=16)      # timing dot on the front face
    box('ivory',0,.0067,-.0665,.002,.001,.008)     # timing mark on the rim
    save('camgear')

if __name__=="__main__":build()
