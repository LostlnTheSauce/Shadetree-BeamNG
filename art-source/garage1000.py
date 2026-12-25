"""Build the extended Alder bay using our existing finishes, with the door datum unchanged."""
from pathlib import Path
exec(Path('collision901.py').read_text().split('for x in [-3.35')[0])
import garage
# Retain the existing front facade and overhead door. Extend away from the neighboring cells.
def b(k,x,y,z,w,d,h): box(k,x,y,z-h*.5,w,d,h)
garage.exterior(box,cyl)
L,R,F,B=-3.25,5.9,-4.4,7.45
W,D=R-L,B-F
X,Y=(L+R)/2,(B+F)/2
box('rubber',X,Y,.001,W,D,.008)
for i in range(10):
 for j in range(13):
  x=L+(i+.5)*W/10;y=F+(j+.5)*D/13
  box(('stone','ash','stone','slate','stone')[(i*7+j*3+i*j)%5],x,y,.006,W/10-.004,D/13-.004,.01)
for s in [-1,1]:
 box('faded',1.27*s,-.53,.012,.034,6.6,.002)
 for y in [-3.65,2.68]:box('faded',s*1.06,y,.012,.45,.04,.002)
 box('dark',2.58*s,F+.05,0,.12,.14,2.8)
 box('chrome',2.52*s,F+.08,.02,.045,.12,2.76)
 box('chrome',2.54*s,F+1.45,2.79,.04,3.05,.05)
for x,y,w,l in [(L-.11,Y,.22,D+.4),(R+.11,Y,.22,D+.4),(X,B+.11,W,.22),(-2.875,F-.11,.75,.22),(4.2,F-.11,3.4,.22)]:
 box('concrete',x,y,0,w,l,3.85)
 for mat,z,h in [('ivory',0,3.8),('slate',0,.87),('blue',.87,.16),('ember',1.05,.035),('dark',0,.09)]:
  box(mat,x,y,z,w+.028+(.025 if mat!='ivory' else 0),l+.028+(.025 if mat!='ivory' else 0),h)
box('ivory',0,F-.1,2.78,5,.2,1.07)
box('ash',X,Y,3.85,W+.54,D+.6,.16)
for y in (-3.92,-1.23,1.42,4.18,7.21):
 for x in (L+.08,R-.08):
  box('slate',x,y,0,.12,.17,3.8)
  box('dark',x,y,0,.17,.24,.28)
 for z in (3.42,3.75):box('dark',X,y,z,W,.105,.08)
 for i in range(14):box('slate',L+.14+i*.68,y,3.49,.056,.072,.29)
 for x in (-1.7,1.18,4.08):
  box('chrome',x,y,3.35,1.83,.27,.09)
  for dy in [-.075,.075]:box('glow',x,y+dy,3.334,1.73,.046,.024)
for i in range(16):box('ash',L+.25+i*.585,Y,3.795,.08,D,.075)
# Empty wall shelving with rolled edges, adjustable feet, plywood decks
for x in (-1.85,3.73):
 for i in (-1,1):
  for j in (-1,1):
   box('blue',x+i*1.17,6.97+j*.29,.01,.045,.04,2.22)
   for n in range(15):box('dark',x+i*1.17,6.97+j*.29-.021,.14+n*.134,.017,.005,.024)
 for z in (.18,.69,1.20,1.71,2.22):
  box('oak',x,6.97,z-.032,2.36,.61,.032)
  box('ash',x,6.656,z-.05,2.39,.032,.05)
  for dx in (-.9,.0,.9):box('faded',x+dx,6.637,z-.04,.125,.003,.026)
for x in (-1.65,1.22,4.05):
 box('dark',x,7.379,2.43,2.54,.067,.86)
 for i in range(4):
  for j in range(2):
   box('glass',x+(i-1.5)*.618,7.34,2.466+j*.396,.599,.029,.371)
# Assembly bench and durable work mat
for x in (-.39,2.17):
 for y in (6.39,7.04):box('slate',x,y,0,.08,.08,.87)
box('oak',.89,6.71,.84,2.81,.88,.084)
box('rubber',.89,6.71,.924,2.61,.79,.009)
box('wood',.89,7.25,1.09,2.66,.08,1.18)
for i in range(33):
 for j in range(13):box('dark',-.35+i*.078,7.205,1.19+.077*j,.009,.009,.01)
# Tool chest faces the clear aisle. Wrench sizes graduated left to right.
for y in (-1.28,-.05):
 for x in (4.28,4.69):box('rubber',x,y,.01,.12,.1,.15)
box('oxblood',4.48,-.65,.13,.68,1.64,.95)
box('oak',4.48,-.65,1.08,.73,1.71,.06)
for n in range(7):
 box('red',4.128,-.65,.17+n*.127,.037,1.57,.115)
 box('chrome',4.097,-.65,.24+n*.127,.042,1.47,.017)
 box('ivory',4.105,-1.21,.195+n*.127,.01,.19,.025)
box('slate',4.8,-.65,1.14,.055,1.65,.89)
for i in range(9):
 y=-1.28+i*.156
 h=.23+.034*i
 box('chrome',4.74,y,1.88-h,.033,.027,h)
 for sign in [-1,1]:
  box('chrome',4.74,y+sign*.028,1.862,.036,.021,.065)
 box('chrome',4.74,y,1.84,.035,.069,.022)
 box('chrome',4.74,y,1.86-h,.035,.068,.046)
 box('dark',4.721,y,1.87-h,.01,.035,.026)
box('glow',4.68,-.65,2.04,.23,1.65,.03)
# Enamel bench signs and stamped station plates
f=Path('decor500.py').read_text()
exec(f[f.index('letters='):f.index('for i,color')])
letters.update({'H':[17,17,17,31,17,17,17],'D':[30,17,17,17,17,17,30],'O':[14,17,17,17,17,17,14],'T':[31,4,4,4,4,4,4],'B':[30,17,17,30,17,17,30],'Y':[17,17,10,4,4,4,4],'V':[17,17,17,17,17,10,4],'8':[14,17,17,14,17,17,14],' ':[0]*7})
for x,name in [(.27,'HEADS'),(1.535,'PISTONS')]:
 box('blue',x,7.175,1.91,1.13,.035,.22)
 box('ember',x,7.151,1.92,1.1,.012,.016)
 text(name,'ivory',x,7.15,2.024,.018)
 text(name,'dark',x,6.325,.976,.004)
for x in [-1.85,3.73]:
 box('blue',x,6.68,2.25,1.14,.042,.152)
 text('PARTS','ivory',x,6.653,2.32,.015)
# Individual box spanners on the board
for i in range(7):
 x=-.12+i*.119
 box('chrome',x,7.174,1.70-i*.036,.024,.013,.134+.036*i)
 for s in [-1,1]:box('alloy',x+s*.02,7.174,1.818,.018,.015,.049)
 box('chrome',x,7.174,1.806,.056,.013,.017)
 box('chrome',x,7.174,1.69-i*.036,.049,.012,.03)
 box('dark',x,7.165,1.696-i*.036,.023,.008,.016)
for i in range(6):
 x=1.12+i*.142
 box('alloy',x,7.174,1.52,.014,.015,.25+i*.017)
 box(('red','blue','ember')[i%3],x,7.174,1.44,.044,.033,.116)
box('slate',1.48,7.15,1.54,.93,.09,.046)
save('garage1000')
for x in [L-.09,R+.09]:block(x,Y,.22,D+.2,3.76)
block(X,B+.09,W,.22,3.76)
block(-2.91,F-.09,.82,.22,3.76);block(4.23,F-.09,3.46,.22,3.76)
for x in (-1.85,3.73):
 block(x,7.27,2.36,.04,2.19)
 for z in (.18,.69,1.20,1.71,2.22):box('oak',x,6.97,z-.031,2.34,.60,.029)
 for s in [-1,1]:block(x+s*1.17,6.68,.04,.04,2.19)
for args in [(.89,6.71,2.77,.84,.9),(4.48,-.65,.65,1.6,1.12),(1.1,3.6,1.29,.61,.91),(-.75,3.65,1.47,.44,2.36),(-6,-6,2.36,.89,.89),(-7.8,-6,.77,.55,.89),(-2.61,-3.19,.59,.54,1.1),(3.63,-1.84,.55,.55,1.28)]:
 block(*args)
block(-2.35,-1.72,1.25,.52,.85)
block(-1.95,-.69,.84,.72,.85)
save('walls1000')

