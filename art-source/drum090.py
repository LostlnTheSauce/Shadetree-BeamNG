"""Blender. Run from repo root with ../render143/runtime/python.exe.
Match Barstow studs, hub, wheel seat and swept diameter. Dimensions in mm.
See docs/Audit090.md for reference photographs and service literature.
"""
from pathlib import Path
template=Path("running080.py").read_text()
exec(template[:template.index("for i,R in [(1,142)")])
def web():
 # Loft each bolt bore to its sector. Adjacent sectors meet along radial seams.
 for j in range(5):
  a=pi/2+tau*j/5
  b=a-pi/5
  boundary=([(76,b+k*tau/80) for k in range(16)] +
            [(76-k*11,b+tau/5) for k in range(4)] +
            [(32,b+(16-k)*tau/80) for k in range(16)] +
            [(32+k*11,b) for k in range(4)])
  y,z=57*cos(a),57*sin(a)
  rings=[]
  for r,u in boundary:
   h,w=r*cos(u),r*sin(u)
   dy,dz=h-y,w-z
   l=(dy*dy+dz*dz)**.5
   rings.append([(4,h,w),(4,y+8*dy/l,z+8*dz/l),(4.65,y+7.35*dy/l,z+7.35*dz/l),
    (9.05,y+7.35*dy/l,z+7.35*dz/l),(10,y+8.3*dy/l,z+8.3*dz/l),(10,h,w)])
  for i,m in enumerate(['iron111','satin111','phosphate','satin111','steel807']):
   for k,row in enumerate(rings):
    prev=rings[k-1]
    piece(m,[prev[i],prev[i+1],row[i+1],row[i]],[(0,1,2,3)])
 strip('satin111',[(32,10),(31,9),(31,5),(32,4)],n=80,a=pi/2)
for i,m in enumerate(['agedIron','phosphate','iron111'],1):
 web()
 strip(m,[(76,4),(88,7),(110,7),(119,2),(124,-3)],n=80,a=pi/2)
 strip('satin111',[(124,-3),(124,-52.5),(125,-54)],n=80,a=pi/2)
 strip(m,[(125,-54),(131,-54),(133,-52),(133,-48),(130,-46),
           (129,0),(127,5),(121,10),(113,13),(109,13),(106,10),
           (94,10),(91,12),(88,12),(78,9),(76,10)],n=80,a=pi/2)
 # Narrow bright witness on the turned lip. Cooling ribs fade into the barrel.
 strip('iron111',[(130.8,-54.05),(131.3,-53.8),(132.25,-52.95)],n=80,a=pi/2)
 for j in range(36+6*i):
  a=j*tau/(36+6*i)
  strip(m,[(128,-48),(132,-48),(134,-46),(134,-5),(132,1),(128,3),(128,-48)],a=a,s=.038,n=1)
 for r in [96,102]:
  strip('phosphate' if i==1 else 'satin111',[(r,9.9),(r+1,10.3),(r+1.6,9.9)],n=80,a=pi/2)
 emit('r6drum'+str(i))
