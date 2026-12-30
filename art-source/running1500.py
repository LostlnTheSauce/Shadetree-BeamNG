"""1.5 service geometry. Run ../render143/runtime/python.exe running1500.py.
Uses the Blender exporter from running080. Dimensions in mm. No game meshes.
"""
from pathlib import Path
template=Path("running080.py").read_text()
exec(template[:template.index("for i,R in [(1,142)")])

# The hat locates both friction faces. Loss of lining moves the steel
# towards the disc. The contact face and the centre slot stay registered.
for suffix,paint in zip(("", "2","3","4"), ("phosphate","blue","red","dichromate")):
 for level,depth,rear in (("N",10,5.5),("M",6,3.3),("W",1.1,.6)):
  worn=level=="W"
  for sign in (-1,1):
   ix="1" if sign<0 else "2"
   face=-26 if sign<0 else -7
   back=face+sign*depth
   def press(material,h,H,contour,b):
    lo,hi=sorted((back+sign*h,back+sign*H))
    slab(material,lo,hi,contour,b)
   outline=[(-18,-37),(-16,-47),(-10,-50),(-7,-50),(-7,-55),(5,-55),
            (5,-50),(12,-48),(16,-41),(17,-24),(17,24),(16,41),(12,48),
            (5,50),(5,55),(-7,55),(-7,50),(-10,50),(-16,47),(-18,37)]
   press(paint,0,3.6,outline,.85)
   press("alloy",3.6,4.6,[(-13,-40),(-7,-44),(7,-44),(12,-39),(14,0),
                        (12,39),(7,44),(-7,44),(-13,40),(-14,0)],.32)
   # Rolled anti-rattle tongues, exposed fasteners, piston witness ring.
   for j in (-1,1):
    press("agedIron" if worn else "512_ash",-depth,0,
          [(-15,j*1.6),(14,j*1.6),(14,j*32),(10,j*41),
           (6,j*45),(-5,j*45),(-14,j*38)],min(depth*.22,1.5))
    c=(back,0,j*37)
    cyl("satin111",3.6,4.55,5.3,c,(sign,0,0),10)
    cyl("phosphate",1.5,5.3,5.55,c,(sign,0,0),8)
    path("zinc",[(back+4*sign,-3,j*44),(back+4*sign,-3,j*53),
          (back+2*sign,-3,j*56),(back-1*sign,-3,j*55)],1.25,6)
    # Bright folded edge, visible when the back plate sits in shadow.
    path("zinc",[(back+sign*4.5,-13,j*8),(back+sign*4.5,-12,j*37),
         (back+sign*4.5,-8,j*42),(back+sign*4.5,-4,j*43)],1.1,6)
    # Scoring follows the sweep of the disc. Highlight the ragged
    # backing edge where there is very little friction material left.
    if level!="N":
     for y in ((-9,0,3,10) if worn else (-6,7)):
      path("512_groove" if worn else "scuff",[(face-sign*.08,y+t*t*3,j*(3+32*t)) for t in (0,.25,.5,.75,1)],.38,5)
     if worn:
      path("patina",[(back, -15,j*7),(back,-15,j*18),(back,-14,j*32)],.86,6)
   ring("satin111" if level=="N" else "agedIron",9.5,12.8,4.6,4.86,(back,0,0),(sign,0,0),20)
   emit("br90pad"+ix+level+suffix)

   # A pressed web, stepped rim and curved lining, with attachment
   # dimples and wear tracks following the actual radius of each shoe.
   a=pi if sign<0 else 0
   span=1.71 if sign>0 else 1.97
   ring(paint,81,114,-3,2,n=22,a=a-1.06,s=2.09)
   ring("steel807",111,114,-15,15,n=26,a=a-1.06,s=2.09)
   ring("iron111",108,111,1,3,n=22,a=a-1.02,s=2.04)
   ring("scuff" if worn else "512_ash",114,114+rear,-14,14,n=36,a=a-span/2,s=span)
   if level!="N":
    for x in ([-10,-6,1,2.6,11] if worn else [-8,6]):
     ring("512_groove" if worn else "iron111",113.95+rear,114.18+rear,x,x+.68,n=36,a=a-span/2,s=span)
   for k in (-1,1):
    for yy,zz,r in [(84,35,4.5),(76,50,3.5),(69,65,3)]:
     c=(0,sign*yy,k*zz)
     ring("iron111",r,r+2,2,2.7,c,X,10)
     cyl("phosphate",r,2,2.24,c,X,10)
    path("steel807",[(0,57*sign,k*93),(0,41*sign,82*k),(0,33*sign,k*82)],8,5)
    ring("zinc",2,4,2,3,(0,86*sign,49*k),X,10)
    if worn:
     ring("patina",108,111.6,3,3.55,n=6,a=a+k*.52,s=.25)
   emit("br90shoe"+ix+level+suffix)

# The two stock dampers point in different directions. Measured native
# gland positions in the showroom's recentered frame, before hub placement.
for side,sgn in (("L",1),("R",-1)):
 for axle in ("F","R"):
  front=axle=="F"
  c=V((-14*sgn,5,-70)) if front else V((-15*sgn,-12,-31))
  z=V((.135*sgn,-.044,1) if front else (.53*sgn,.50,1)).normalized()
  x=V(Y).cross(z).normalized()
  y=z.cross(x)
  axis=tuple(z)
  def at(a,h,r):
   return c+z*h+(x*cos(a)+y*sin(a))*r
  # Turned gland, rolled seam, wiper and a wraparound service band.
  for grade,paint in enumerate(("phosphate","blue","ember","ivory"),1):
   if not front and grade>2:break
   strip("steel807",[(18,-9),(22,-9),(24,-7),(24,0),(22.4,2),(12,2),(12,-2),(18,-9)],c,axis,n=24)
   ring("zinc",22.8,24.4,-5,-3,c,axis,24)
   ring("epdm",7,14,2,5,c,axis,18)
   ring(paint,20.7,22.3,-64,-10,c,axis,24)
   ring("zinc",20,23,-63,-60,c,axis,24)
   ring("iron111",21,23,-58,-57,c,axis,24)
   ring("ivory",22.25,22.66,-50,-23,c,axis,21,a=.36,s=tau-.72)
   for i in range(grade):
    ring("oxide" if grade==4 else paint,22.5,23,-46+6*i,-43+6*i,c,axis,21,a=.36,s=tau-.72)
   ring("dichromate",20.8,22.9,-14,-11,c,axis,24)
   emit("gear1500"+axle+side+str(grade))
  for wet in (False,True):
   # A dirty band alone does not identify a failed seal. Full leakage
   # breaks into unequal tracks, pooling around the rolled lower edge.
   for j in range(5):
    a=j*tau/5
    ring("agedIron" if not wet else "oil",22.3,24.8,-10-2*sin(3*a),-5,c,axis,n=6,a=a,s=.92)
   if wet:
    for a,f in ((.22,.78),(1.85,.61),(2.99,.96),(3.33,.42),(4.88,.87),(5.31,.63)):
     h=-(64 if front else 81)*f
     path("oil",[at(a,-6,23),at(a+.04,-13,23),at(a+.16,h*.71,22.7),at(a+.13,h,22.6)],2.5,7)
     path("512_wet",[at(a+.05,-9,24),at(a+.18,h*.71,24),at(a+.14,h,24)],1.1,5)
     cyl("oil",3.25,-3,1,at(a+.13,h,23),axis,n=8)
   emit("gear1500"+axle+side+("Oil" if wet else "Dust"))

# Bent service hanger. A short lower crook wraps the outer guide boss,
# the return at the top hooks over the lip of the wheel opening.
for hand,side in (("L",-1),("R",1)):
 def hook(points,r,m="zinc"):
  path(m,[(x,y if z<90 else side*y,z) for x,y,z in points],r,8)
 hook([(48,6,48),(48,3,37),(48,-3,33),(48,-13,33),(48,-21,40),
       (48,-22,54),(48,-10,75),(41,8,96),(17,35,142),
       (8,48,161),(2,62,190),(-9,69,206),(-26,72,216),(-46,71,217),
       (-58,65,210),(-68,52,193),(-71,49,172)],3.5)
 hook([(41,8,96),(17,35,142)],5.3,"oxide")
 hook([(-70,51,186),(-71,49,170)],4.5,"epdm")
 emit("gear1500Hook"+hand)

# Slotted guide head. The paint witness is part of the turning hex.
# Rotating over the exposed thread makes the state readable end-on too.
cyl("steel807",7.5,-40,0,n=16)
for h in range(-22,-4,3):
 strip("iron111",[(7.4,h),(8.5,h+.55),(8.5,h+1.3),(7.4,h+2)],n=12)
ring("zinc",7.2,16.2,-3,0,n=18)
strip("steel807",[(0,0),(13,0),(13,8),(11,10),(0,10)],n=6)
ring("phosphate",4.5,7,10,10.45,n=12)
cyl("iron111",4.5,10,10.35,n=6)
box("red",(10.62,0,6.4),.6,4.5,10,.22)
box("red",(5.4,0,11.35),10.3,4.4,1,.3)
box("red",(.35,0,13.4),.7,4.4,5,.2)
emit("gear1500Guide")
