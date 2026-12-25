"""Separate the 0.80 Blender friction geometry at its actual mating faces.
Run ../render143/runtime/python.exe bayFriction090.py from the repository root.
Dimensions in mm. The common hub axis is +X on the right.
"""
from pathlib import Path
template=Path("running080.py").read_text()
exec(template[:template.index("for i,R in [(1,142)")])
# Preserve the current rotor-to-caliper fit and the two friction grooves.
for suffix,m in zip(("", "2", "3", "4"), ("phosphate","blue","red","dichromate")):
    for worn in (False,True):
        for s in (-1,1):
            face=-26 if s<0 else -7
            back=face+s*(2 if worn else 10)
            slab(m,min(back,back+4*s),max(back,back+4*s),[(-13,-50),(0,-54),(10,-51),(16,-44),(16,44),(10,51),(0,54),(-13,50),(-18,38),(-18,-38)],1)
            for j in (-1,1):
                slab("agedIron" if worn else "512_ash",min(back,face),max(back,face),[(-14,j*2),(14,j*2),(14,j*34),(9,j*43),(-9,j*45),(-14,j*38)],.7)
                cyl("zinc",3,min(back+4*s,back+5*s),max(back+4*s,back+5*s),(0,0,j*38),X,9)
            if worn:
                path("patina",[(face,5,-31),(face,2,-20),(face,11,-6)],1,5)
            emit("br90pad"+("1" if s<0 else "2")+("W" if worn else "N")+suffix)
    
# Matching drum shoes use a short primary and long secondary lining.
# External return springs, compression cups, anchor and threaded adjuster
# belong to the backing plate, never to the purchased shoes.
for s in (-1,1):
    a=pi if s<0 else 0
    j="1" if s<0 else "2"
    for suffix,m in zip(("", "2", "3", "4"), ("phosphate","blue","red","dichromate")):
        for worn in (False,True):
            ring(m,81,114,-3,2,n=19,a=a-1.06,s=2.09)
            ring("steel807",111,114,-15,15,n=23,a=a-1.06,s=2.09)
            span=1.71 if s>0 else 1.97
            ring("scuff" if worn else "512_ash",114,115 if worn else 122,-14,14,n=24,a=a-span/2,s=span)
            for k in [-1,1]:
                cyl("phosphate",4.5,2,3,(0,s*84,35*k),X,9)
                cyl("agedIron",3.5,2,3,(0,s*76,50*k),X,9)
                path("steel807",[(0,57*s,k*93),(0,41*s,82*k),(0,33*s,k*82)],8,5)
            # Shoe eye for the hooked coil end.
            ring("zinc",2,4,2,3,(0,86*s,49),X,10)
            emit("br90shoe"+j+("W" if worn else "N")+suffix)
    # A slotted, cupped head and short compression spring on the retaining pin.
    cyl("steel807",2,-12,14,(0,s*98,0),X,8)
    path("zinc",[(3+.32*n,s*98+7*cos(n*tau/9),7*sin(n*tau/9)) for n in range(30)],1.1,5)
    strip("dichromate",[(4,14),(8,14),(10,11),(11,11),(9,15),(4,15),(4,14)],(0,s*98,0),X,16)
    box("steel807",(15,s*98,0),2,9,3,.4)
    emit("br90cup"+j)

def returnSpring(key,start,end,r,n,finish):
    a,b=V(start),V(end)
    u=(b-a).normalized()
    v=V(X)
    w=u.cross(v)
    points=[a-v*6,a-u*3,a+u*6]
    for j in range(n*9+1):
        t=j/(n*9)
        points.append(a.lerp(b,.12+.76*t)+r*(v*cos(j*tau/9)+w*sin(j*tau/9)))
    points.extend([b-u*5,b+u*3,b-v*6])
    path(finish,points,1.36,5)
    emit("br90spring"+key)

for s in (-1,1):
    returnSpring("1" if s<0 else "2",(9,6*s,94),(9,86*s,49),3.7,11,"oxide" if s<0 else "zinc")
returnSpring("3",(8,-72,-64),(8,72,-64),4.4,16,"zinc")
# Dish around the pressed rear flange. Leave the spindle opening clear.
# The flared lip sits inside the open end of the drum.
strip("phosphate",[(34,-18),(69,-18),(72,-20),(112,-20),(118,-19),(122,-17),
                   (122,-13),(120,-13),(120,-16),(117,-17),(113,-18),(73,-18),
                   (70,-16),(34,-16),(34,-18)],n=48)
for side in (-1,1):
    for z in (-52,0,52):
        y=side*(96 if not z else 81)
        box("agedIron",(-16,y,z),5,12,12,1)
    cyl("steel807",4,-17,-2,(0,side*99,0),X,8)
box("agedIron",(0,0,49),7,160,12,2)
cyl("steel807",6,-11,14,(0,0,94),X,14)
cyl("zinc",9,13,16,(0,0,94),X,12)
cyl("zinc",6,-44,44,(0,0,-82),Y,9)
for n in range(8):
    ring("phosphate",6,7,-20+3*n,-18+3*n,(0,0,-82),Y,8)
emit("br90plate")
ring("dichromate",6,11,4,9,(0,0,0),Y,18)
for n in range(12):
    ring("dichromate",10.5,13,4,9,(0,0,0),Y,2,a=n*tau/12,s=.24)
emit("br90star")

