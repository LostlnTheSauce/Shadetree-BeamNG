"""Alder service bay. Rear time card, numbered storage, task lighting and a tire service wall."""
from pathlib import Path
exec(Path("project700.py").read_text().split("# wash station")[0])
from random import Random
rng=Random(130)
# A pressed steel receipt clip on the back pegboard.
b("dark",0,0,0,.456,.026,.58)
b("chrome",0,-.015,0,.444,.008,.57)
b("walnut",0,-.022,0,.434,.01,.56)
b("ivory",0,-.03,0,.397,.006,.531)
for k in range(31):
 b('walnut',-.191+.0127*k,-.034,-.265,.004,.003,.005)
b("blue",0,-.035,.193,.395,.004,.07)
sign("ALDER",0,-.04,.195,.043)
for i,(t,z) in enumerate([("RT",.117),("60 FT",.066),("330",.015),("660",-.036),("ET",-.119),("MPH",-.194)]):
 sign(t,-.121,-.037,z,.022 if i<4 else .031,"dark")
 b('faded',0,-.036,z-.027,.354,.004,.002)
b('chrome',0,-.045,.267,.151,.027,.042)
b('red',0,-.061,.271,.089,.014,.021)
save('ticket130')
for char in "0123456789-.":
 if char=='.':b("dark",0,0,-.012,.006,.012,.006)
 else:sign(char,0,0,0,.030,'dark')
 save('time130'+{'.':'dot','-':'dash'}.get(char,char))
# Stand and machine area. Rolled shelves, bin labels and a task strip.
for i,x in enumerate((-1.85,3.73)):
 for j,z in enumerate((.18,.69,1.20,1.71,2.22)):
  for k in range(3):
   a=x+(k-1)*.90
   b("dark",a,6.627,z-.04,.145,.009,.038)
   sign(("L" if i==0 else "R")+str(j*3+k+1),a,6.62,z-.04,.024,"paper")
  b("chrome",x,6.653,z-.011,2.27,.017,.015)
  if j:
   b("glow",x,6.81,z-.067,2.12,.025,.009)
 for k in range(9):
  box(('red','slate','blue')[k%3],x-.999+.243*k,7.043,2.22,.21,.34,.155)
  b('dark',x-.999+.243*k,6.864,2.30,.119,.02,.038)
  b('ivory',x-.999+.243*k,6.85,2.30,.08,.008,.024)
for x in (-.38,2.17):b('slate',x,7.17,2.245,.035,.11,.158)
b("dark",.89,7.025,2.275,2.63,.31,.045)
b("glow",.89,6.99,2.245,2.45,.12,.012)
# Visibly divided bays with inset service mats, antislip edges and small oil marks.
for x in (-1.29,3.58):
 for y in (-2.61,-.46,1.69):
  for n in range(5):
   b('faded',x,y+n*.105,.018,.08,.06,.002)
b('rubber',.89,5.86,.019,2.75,.72,.008)
for i in range(31): b('dark',-.406+i*.086,5.86,.024,.012,.62,.004)
for x,y in [(-1.04,.91),(.64,-1.86),(2.13,5.11),(3.47,-.32)]:
 for n in range(7):
  r=rng.uniform(.009,.066)
  cyl("oil" if n==0 else "scuff",r,.016,.017+n*.0001,x+rng.uniform(-.23,.23),y+rng.uniform(-.15,.15),9)
# Wall placards clear of door path, lift, car and walking areas.
for x,y,z,word in [(-3.105,2.87,2.45,'SERVICE  01'),(-3.105,-2.35,2.45,'ALDER  V8'),(5.75,3.32,2.35,'PIT  ROW')]:
 start=len(verts)
 b('dark',0,0,0,2.05,.052,.49)
 b('oxblood',0,-.03,0,2.0,.015,.455)
 for s in [-1,1]: b('paper',0,-.043,s*.188,1.93,.009,.009)
 sign(word,0,-.051,0,.183,'ivory')
 f=1 if x<0 else -1
 for i in range(start,len(verts)):
  a,c,h=verts[i];verts[i]=(x-f*c,y+f*a,z+h)
  a,c,h=normals[i];normals[i]=(-f*c,f*a,h)
save('shop130')
