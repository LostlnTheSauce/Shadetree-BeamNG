"""Work-mode 353 idle adjustments and distributor hold-down. Millimetres, Z up."""
from pathlib import Path
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
exec(helpers[helpers.index("def pin("):helpers.index("def cast(")].replace("i+sign","i-sign"))
# Retain the shaft, shaft seal, retaining clips and register. Replace the
# old cast-in bolt with a fork, stand-off, washer and moving bolt.
s=Path("connections150.py").read_text()
exec(s[s.index("# Distributor shaft"):s.index("cast('zinc',-28,-315")])
exec(s[s.index("C('phosphate',33,-47"):s.index("save('collar150')")])
cast("agedIron",-57,-299,-144,80,49,40,9)
C("steel807",15,-110,-99,-78,-299,18)
cast("phosphate",-61,-299,-99,61,26,7,6)
cast("zinc",-35,-308,-112,13,33,18,4)
for y in [-326,-304]:
 cast("zinc",-22,y,-112,41,10,7,4)
cast("zinc",-58,-299,-93,66,21,5,4)
C("steel807",11,-88,-86,-78,-299,20)
save("collar180")
C("phosphate",5,-23,-1,n=10)
L("zinc",0,0,[(0,-8),(9,-8),(9,-2),(7.7,0),(0,0)],6)
C("steel807",4.2,0,.1,n=12)
B("plated",5.5,0,.1,4,1.6,.3)
save("lock180")
# Spring-loaded brass mixture screws, indexed by their outward faces.
for s in (-1,1):
 pin("phosphate",7,(s*-23,0,0),(s*-13,0,0),16)
 pin("plated",3.5,(s*-14,0,0),(s*-1,0,0),12)
 T("zinc",1.05,[(s*(-13+i*.20),5*cos(i*.68),5*sin(i*.68)) for i in range(42)],6)
 pin("brass",7,(s*-5,0,0),(s*-1,0,0),18)
 pin("plated",6.4,(s*-1,0,0),(0,0,0),18)
 B("oil",s*.175,0,-1.15,.5,12.4,2.3)
 save("needleL180" if s<0 else "needleR180")
# Idle stop bridge attached to the throttle shaft boss.
cast("steel807",93,-27,8,32,21,20,5)
cast("zinc",106,-27,27,16,18,7,3)
C("steel807",7,32,36,106,-27,6)
save("stop180")
C("zinc",3,-40,-4,n=10)
T("steel807",1.2,[(5*cos(i*.68),5*sin(i*.68),-23+i*.35) for i in range(52)],6)
L("plated",0,0,[(0,-6),(8,-6),(8,-1.2),(6.8,0),(0,0)],20)
B("oil",0,0,.05,13,2.5,.3)
save("idle180")
