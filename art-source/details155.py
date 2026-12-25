"""Original workshop and 353 detailing in mm, origin at the carb pad."""
from pathlib import Path
import math, json
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
# Wall brackets fixed to the side of the tall racks. Tuck cartons behind the fascia.
for x in [-1850,3730]:
 for dx in [-996,996]:
  B('slate',x+dx,6870,2160,32,46,899)
  B('steel807',x+dx,6730,3024,32,305,32)
 B('dark',x,6650,2510,2050,44,565)
 B('slate',x,6560,3110,2110,213,56)
 B('glow',x,6520,3098,2040,98,13)
 for dx in [-854,-532,538,859]:
  B('slate',x+dx,6640,3061,22,25,50)
# Packaging on the lower Redline shelf. Keep all usable surfaces clear.
for n,(x,w,h) in enumerate(((665,291,139),(966,260,141),(1340,414,121))):
 y=4680;z=207
 B('kraft',x,y,z,w,307,h)
 B('walnut',x,y,z+h-12,w+5,312,7)
 B('paper',x,y,z+h,w*.18,308,2)
 B('paper',x,y-154,z+h-57,w*.18,3,57)
 B(('red','blue','oxide')[n],x,y-157,z+21,w*.81,4,h-45)
 for dx in [-1,1]: B('ivory',x+dx*w*.331,y-160,z+21,7,2,h-45)
 for j in range(5): B('paper',x-42,y-161,z+32+j*8,61+j*6,2,4)
# Folded, stitched shop rags on the cartons
for k in range(3):
 cast('denim' if k!=1 else 'oxide',1320+k*8,4670,330+k*14,244,216,15,6)
 B('ash',1320+k*8,4562,336+k*14,219,2,2)
# Old marks concentrated at the casters away from the active leak check.
rng=np.random.default_rng(155)
for x,y in [(2150,4200),(3220,4930),(-2310,-2550)]:
 for j in range(12):
  a=x+rng.normal(0,140);b=y+rng.normal(0,110)
  C('scuff' if j%3 else 'oil',rng.uniform(5,36),9,13+j*.08,a,b,9)
save('shop155')
# Folding work light with pivot cheeks and a rubber handle
cast('epdm',0,0,-14,202,98,34,12)
cast('ember',0,0,-16,191,87,32,8)
cast('steel807',0,0,-17,173,72,8,4)
for i in range(8):
 for j in range(3):B('glow',-70+i*20,-20+j*20,-19,16,15,4)
T('phosphate',6,[(-94,0,0),(-92,0,70),(92,0,70),(94,0,0)],10,1)
pin('epdm',11,(-59,0,70),(59,0,70))
save('portable155')
# Mechanical brace from the rear shell to the cylinder head. Zinc spacer and lock washers.
for x in [-300,-152]:
 pin('steel807',13,(x,312,-146),(x,358,-146),16)
 for y in (318,344,353):pin('phosphate',14,(x,y,-146),(x,y+2,-146),16)
for z in [-194,-181]:
 T('phosphate',6,[(-296,340,-147),(-252,319,z),(-206,305,z-5),(-152,302,-148)],10,1)
cast('steel807',-226,320,-200,49,43,22,5)
pin('zinc',13,(-226,319,-184),(-226,350,-184))
# Two face bands around the ventilated housing, with tie bolts
for a in np.linspace(0,2*pi,5)[:-1]+.78:
 x,z=-226+60*cos(a),-146+60*sin(a)
 pin('steel807',3.4,(x,327,z),(x,424,z),8)
 pin('zinc',6.1,(x,419,z),(x,426,z),6)
save('alt155')
# Pump crimp ring, stacked gaskets and stamped lower bowl.
for k,r,z,h in [('phosphate',34,-14,-10),('steel807',36,-10,-7),('dichromate',35,-7,-5),('agedIron',32,-5,-3)]:
 C(k,r,z,h,0,0,32)
save('crimp155')
# Cast reinforcing webs under the plenum. Keep stud seats clear.
for name in ['iron','dual']:
 k='iron111' if name=='iron' else 'aluminium111'
 for s in [-1,1]:
  for y in [-204,-68,68,204]:
   T(k,6,[(s*134,y,-96),(s*117,y,-72),(s*77,y*.51,-48),(s*61,y*.44,-32)],9,2)
  for y in (-198,198):
   T(k,6,[(s*44,y,-100),(s*63,y,-78),(s*94,y,-95)],8,1)
  cast(k,s*138,0,-112,11,471,12,3)
  for y in (-125,125):
   C(k,10,-109,-97,s*136,y)
   C('phosphate',6,-97,-96,s*136,y,6)
 save('web155'+name)
# Formed oil pan stiffeners on both sides of the gasket line.
for s in (-1,1):
 cast('phosphate',s*172,0,-507,16,518,9,3)
 for j in range(9):
  cast('agedIron',s*165,60*(j-4),-531,20,11,28,3)
save('sump155')
# Grade marks and exposed threaded shanks on loose hardware
code=Path('hardware105.py').read_text()
exec(code[code.index('for nut in [False,True]'):code.index(" save('nut105'")].replace(" if nut:"," for j in range(6):C('phosphate',4.28,-11+1.65*j,-10.5+1.65*j,0,0,10)\n if nut:")+" save('nut105' if nut else 'hex105')\n")

# A real cable up to the steelwork rather than a floating inspection light.
C("epdm",3,0,1000,0,0,8)
save("cord155")
from zipfile import ZipFile
from xml.etree import ElementTree as ET
base=ZipFile('../../outputs/Shadetree-150/shadetree_grant.zip')
folder="art/shapes/shadetree_grant/"
exec(helpers[helpers.index('def orig('):helpers.index('def B(')])
for i,finish in enumerate(('iron111','aluminium111','satin111'),1):
 orig('head'+str(i))
 for end in (-1,1):
  for x in (-43,43):
   pin(finish,11,(x,end*296,35),(x,end*302,35),16)
   pin('agedIron' if i==1 else 'steel807',6,(x,end*302,35),(x,end*304,35),12)
   pin('patina' if i==1 else 'zinc',4.5,(x,end*304,35),(x,end*305,35),6)
   for z in (16,54):
    T(finish,3,[(x,298*end,35),(x*.81,300*end,z),(x*.48,299*end,z)],8)
  if end<0:
   for j in range(i+1): B(finish,8*j-4*i,-301,22,4,4,24)
 for x in [-66,66]:
  for y in [-269,-138,0,138,269]:
   cast(finish,x,y,11,7,12,55,2)
 save('head'+str(i))
for i in [3,4]:
 orig("loomClip111_"+str(i))
 width=12*i+2
 B("steel807",0,0,-11,width,10,2)
 for s in (-1,1):
  B('epdm',s*width*.5,0,-10,3,11,12)
  C('zinc',2,-1,1,s*width*.5,0,6)
 save('loomClip111_'+str(i))
# A tensioned V-belt has straight runs, a flat outside land and tapered sides.
x,z=-.226,.233
phi=math.atan2(z,x)
for label,diam in [('auxBelt',.061),('auxSportBelt',.052)]:
 theta=math.acos((diam-.032)/math.hypot(x,z))
 P=[]
 for xc,zc,r,a0,a1 in [(0,0,diam,phi+theta,phi+2*pi-theta),(x,z,.032,phi-theta,phi+theta)]:
  for a in np.linspace(a0,a1,26):
   P.append([np.array((xc+(r+dr*.001)*cos(a),.43+dy*.001,-.379+zc+(r+dr*.001)*sin(a))) for dr,dy in [(5,-6),(5,6),(4,6),(-5,3),(-5,-3),(4,-6)]])
 for A,D in zip(P,P[1:]+P[:1]):
  for j in range(6):
   k='phosphate' if j==2 else 'epdm'
   tri(k,A[j-1],A[j],D[j]);tri(k,A[j-1],D[j],D[j-1])
 save(label)

