"""Shadetree 353 pushrods. Replicate valve241 ball centres and a bowed lower span.
All geometry in metres. The same curve is visible in the guides and on the bench.
"""
from pathlib import Path
from math import sin, cos, pi
import json
import numpy as np
out=Path(__file__).parent/'mod/art/shapes/shadetree_grant'
materials=json.loads((out/'main.materials.json').read_text())
source=Path(__file__).with_name("models.py").read_text()
exec(source[source.index("verts=[]"):source.index("def lathe(")])
exec(source[source.index("def save(label):"):source.index("def ring(")])

L=.216414408
def build(label,bow,loose):
    # Hardened rounded ends, small recess at the oil drill and a witness
    # band on the guide. Return to centre before entering the guide plate.
    profile=[(0,-1.9),(.8,-1.9),(.8,-4),(2,-3.5),(3.4,-2),(4,0),(4,5),(3.92,6)]
    # The first machined head passage is 64 mm from the cup at
    # rest. Allow for 10.7 mm tappet climb and extra casting clearance.
    profile += [(3.92,6+i*46/16) for i in range(1,17)]
    profile += [(3.92,134),(3.92,136),(3.92,148),(3.92,150),(3.92,L*1000-6)]
    profile += [(r,L*1000-z) for r,z in profile[6::-1]]
    def pt(i,p):
        r,z=p
        a=i*pi/8
        x=.001*r*cos(a)+bow*sin(pi*min(1,max(0,z/52)))**2
        y=.001*r*sin(a)
        z*=.001
        return (x,z-L*.5,-y) if loose else (x,y,z)
    for i in range(16):
        for p,q in zip(profile,profile[1:]):
            a,b,c,d=pt(i,p),pt(i+1,p),pt(i+1,q),pt(i,q)
            m='oil' if max(p[0],q[0])<1 else 'zinc' if p[1]==136 else 'nickel'
            tri(m,a,b,c)
            tri(m,a,c,d)
    save(label)
build("pushBent530",.0075,False)
build("pushLoose530",0,True)
build("pushBentLoose530",.0075,True)
