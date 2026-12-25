"""Alder bay. Suspended runway, moving bridge, chain block and pendant controls."""
from pathlib import Path
exec(Path("project700.py").read_text().split("# wash station")[0])
def rod(m,a,b,r,n=10):pipe(m,[a,b],r,n)
def girder(x,y,z,w,d,h):
 b("red",x,y,z,w if w>d else .038,.038 if w>d else d,h)
 for s in [-1,1]:b('oxblood',x,y,z+s*h*.5,w,d,.025)
for x in [-.81,4.42]:
 girder(x,3.215,3.13,.15,5.07,.18)
 for y in [.88,3.02,5.55]:
  b("dark",x,y,3.246,.27,.28,.032)
  b("slate",x,y,4.91,.067,.067,3.33)
  for s in [-1,1]:
   cyl("alloy",.017,3.187,3.271,x+.10*s,y,6)
   rod("ash",(x,y,4.2),(x+s*.52,y,5.36),.014)
 for y in [.7,5.73]:
  b('dark',x,y,2.975,.19,.08,.17)
  b('paper',x,y-.045,2.985,.18,.012,.071)
# Fixed control pads, hung from the overhead beam corners. No floor post.
for x,y in [(2.73,3.89)]:
 c=1.93  # inside the suspended light beam at x=1.21+.72
 rod("rubber",(x,y,1.34),(x,y,2.91),.014)
 rod("slate",(x,y,2.91),(c,4.13,2.91),.021)
 rod("slate",(c,4.13,2.91),(c,4.13,3.40),.021)
 b("dark",c,4.13,3.385,.07,.07,.03)
 for k in range(5):cyl("rubber",.017,1.37+.024*k,1.386+.024*k,x,y,10)
 b("oxblood",x,y,1.19,.134,.097,.39)
 b("red",x,y-.024,1.19,.121,.08,.38)
 for k in [-1,1]:
  b("dark",x,y,1.19+k*.19,.138,.103,.034)
  z=1.19+.081*k
  rod("dark",(x,y-.055,z),(x,y-.08,z),.045,16)
  rod("ivory" if k>0 else "paper",(x,y-.08,z),(x,y-.085,z),.035,16)
  for s in [-1,1]:
   rod("dark",(x+s*.019,y-.086,z-.008*k),(x,y-.086,z+.01*k),.005)
 for i in range(2):b('ivory',x,y-.064,1.18+i*.014,.09,.004,.006)
save('rails140')
# Shop stand upgrades, shaft bearings, roller hardware and yellow release.
for s in (-1,1):
 x=3.74+.34*s
 for y in (4.165,5.065):
  b('blue',x,y,.183,.095,.132,.019)
  cyl('nickel',.02,.192,.208,x,y,6)
  for j in [-1,1]:
   rod("brass",(x+.032*j,y,.043),(x+.042*j,y,.043),.013,6)
 for y in (4.31,4.53,4.75,4.97):b("dark",x,y,.177,.017,.048,.005)
b('blue',3.74,4.185,.939,.105,.106,.13)
cyl('dark',.029,1,1.042,3.74,4.185,12)
cyl('paper',.039,1.042,1.073,3.74,4.185,12)
save('trimStand140')
# Bridge follows Y
girder(1.805,0,3.002,5.42,.13,.155)
for x in (-.81,4.42):
 b("slate",x,0,2.94,.216,.49,.08)
 for s in [-1,1]:
  rod('rubber',(x-.117,s*.178,3.074),(x+.117,s*.178,3.074),.059)
  rod('brass',(x-.12,s*.178,3.074),(x+.12,s*.178,3.074),.02,6)
for i in range(17):b('paper',.19+i*.24,-.024,2.995,.124,.021,.073)
b('dark',1.8,-.047,3.00,1.56,.043,.147)
sign("ALDER  1000 LB",1.8,-.073,3,.095)
save('bridge140')
# Trolley follows X and Y
b('red',0,0,2.819,.44,.23,.186)
for s in [-1,1]:
 b('oxblood',0,s*.109,2.895,.336,.036,.21)
 for i in [-1,1]:
  rod('dark',(i*.115,.139*s,2.96),(i*.115,.07*s,2.96),.05)
  rod('chrome',(i*.115,.14*s,2.96),(i*.115,.12*s,2.96),.019,6)
 rod('dark',(.206*s,0,2.811),(.262*s,0,2.811),.081,16)
 for i in range(3): rod('alloy',((.218+i*.014)*s,0,2.811),((.222+i*.014)*s,0,2.811),.084,16)
b("rubber",0,0,2.709,.18,.17,.076)
save("trolley140")
for x in [-.043,.043]:
 cyl("nickel",.017,0,1,x,0,10)
 cyl("dark",.026,.65,1,x,0,10)
 cyl("brass",.028,.635,.685,x,0,10)
save("fall140")
# Galvanised hanging yoke and four slings with real interlocking links
def chain(a,b):
 a=np.array(a);v=np.subtract(b,a);length=np.linalg.norm(v);w=v/length
 t=np.cross(w,[0.,1.,0.]);t/=np.linalg.norm(t)
 for i in range(round(length/.032)):
  n=round(length/.032);q=a+v*((i+.5)/n);side=t if i%2 else np.cross(w,t)
  pts=[tuple(q+.021*w*cos(j*pi/5)+side*.010*sin(j*pi/5)) for j in range(11)]
  pipe('nickel' if i%2 else 'alloy',pts,.0034,5)
b('oxblood',0,.715,.583,.133,.071,.098)
b('red',0,.348,.522,.083,.876,.056)
b('chrome',0,.34,.552,.038,.868,.012)
for y in [.04,.685]:
 b("oxblood",0,y,.522,.103,.092,.081)
for y in [-.035,.048,.131,.214,.297,.38,.463,.546,.629,.712]:

 rod('dark',(-.037,y,.525),(.037,y,.525),.009,8)
rod('brass',(0,-.049,.499),(0,.049,.499),.027,8)
for s in [-1,1]:
 b('red',s*.235,0,.235,.047,.583,.039)
 for t in [-1,1]:
  a=(s*.235,t*.277,.235)
  chain((s*.033,0,.501),a)
  chain(a,(s*.213,t*.255,-.154))
  b('brass',s*.215,t*.253,-.16,.05,.032,.055)
  cyl("chrome",.015,-.146,-.118,s*.215,t*.253,6)
save("sling140")

