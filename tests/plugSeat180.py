"""Check the 353 plug seat against the actual head, cover and exhaust triangles.
In millimeters in the positive-X bank frame. Negative bank rotates 180 degrees around Z.
These are geometry samples, not a claim of in-game accessibility.
"""
from pathlib import Path
from xml.etree import ElementTree as E
import numpy as np
def mesh(name):
    root=E.parse(Path("mod/art/shapes/shadetree_grant/stg_"+name+".dae"))
    v=np.fromstring(root.find(".//{*}float_array").text,sep=" ").reshape(-1,3)*1000.
    return v.reshape(-1,3,3)
def engine(name):
    v=mesh(name)
    if name.startswith(("cover","head")):
        h=4 if name.startswith("head") else 97
        x,y,z=v.transpose(2,0,1)
        return np.stack([162.1+.7071*(x+z+h),y,-216.9+.7071*(z-x+h)],axis=2)
    return v+[238,0,-237]
def hit(v,o,d):
    p,a,b=v.transpose(1,0,2)
    a=a-p
    b=b-p
    h=np.cross(d,b)
    det=(a*h).sum(axis=1)
    f=np.divide(1,det,where=abs(det)>1e-8,out=np.zeros_like(det))
    s=o-p
    u=f*(s*h).sum(axis=1)
    q=np.cross(s,a)
    w=f*(q*d).sum(axis=1)
    t=f*(q*b).sum(axis=1)
    return t[(u>=0)&(w>=0)&(u+w<=1)&(t>.0001)]

# The three heads use the same installation frame. The rocker covers and the
# exhaust runners occupy the gap above and below the plug, respectively.
heads=[engine("head"+str(i)) for i in range(1,4)]
covers=[engine("cover"),engine("coverS1P1")]
pipes=[engine("aux"+name) for name in ("Iron","Short","Long")]
boss=mesh("plugBoss180").reshape(-1,3)
assert abs(boss[:,2].max())<1e-5
assert np.isclose(boss[:,2].min(),-40)
plug=mesh("plug").reshape(-1,3)
boot=mesh("boot").reshape(-1,3)
assert np.isclose(plug[:,2].max()-47,18)
# Skirt now slips over the porcelain almost down to the hex. Measure
# from the plug face, using the installed wire anchor at +47 mm.
anchor=47.
assert np.isclose(boot[:,2].min()+anchor,23.) and boot[:,2].max()>32
assert np.isclose(plug[:,2].max()-(anchor+boot[:,2].min()),42.)
s,c=np.sin(np.radians(9)),np.cos(np.radians(9))
axis=np.array([c,0,s])
for y in [-171.5,-34.5,34.5,171.5]:
    face=np.array([307,y,-212])
    approach=np.array([663,y+80,185])-face
    # Head meets the upper half of the cast boss. Old seat was inside the head.
    root=face+np.array([-s,0,c])*11
    for h in heads:
        assert min(hit(h,root,-axis))<40
        assert not len(hit(h,face,axis))
    for surface in covers+pipes:
        assert not len(hit(surface,face,approach))
        assert not len(hit(surface,face,axis))
        for t in np.linspace(0,2*np.pi,24,endpoint=False):
            rim=face+np.array([-s*np.sin(t),np.cos(t),c*np.sin(t)])*13
            assert not any(hit(surface,rim,-axis)<40)
print("PASS plug bosses join three head castings, visible approaches clear both cover profiles and three exhaust meshes, 42 mm boot overlap.")


