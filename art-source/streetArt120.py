"""Street ignition, one open spacer and two pleated elements."""
exec(open('art120.py').read().split("cast('steel807',-57")[0])
for name,mat,count in [('element120','teal807',128),('elementRace120','oxide',172)]:
 lathe(mat,[(.148,.005),(.158,.005),(.158,.051),(.148,.051),(.148,.005)],count=count,pleat=.008)
 for z in (0,.051):ring("phosphate",.143,.17,z,z+.006)
 for a in around(52):C('nickel',1.4,5,51,166*cos(a),166*sin(a),6)
 save(name)
for s in [-1,1]:
 cast('phosphate',84*s,0,0,24,192,19)
 cast('phosphate',0,84*s,0,159,24,19)
 for t in [-1,1]:
  C('phosphate',14,0,19,83*s,89*t)
  C('nickel',8,18,19,83*s,89*t)
  C('epdm',5,19,19.1,83*s,89*t)
save("spacer120")
C('oxide',33,0,76,n=32)
C('phosphate',35,74,88,n=32)
C('epdm',13,86,114);C('plated',8,114,120)
ring('steel807',.032,.035,.017,.042)
for s in (-1,1):
 C('brass',5,88,102,s*22,0,n=6)
 C('nickel',8,92,98,s*22,0,n=6)
 cast('steel807',s*35,0,0,16,42,5)
 hexhead(s*37,0,5)
save("coil120")

