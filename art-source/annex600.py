"""Open-sided service annex, receiving bench and sealed project carton."""
from pathlib import Path
exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])
dx=0
def b(m,x,y,z,w,d,h):box(m,x+dx,y,z-h*.5,w,d,h)
b('kraft',0,0,0,.54,.37,.35)
for z in [-.175,.175]:b('paper',0,0,z,.55,.065,.003)
for x in (-.21,.21):b('rubber',x,0,0,.022,.374,.354)
b('ivory',0,-.187,.025,.19,.003,.115)
for i in range(27):b('rubber',-.069+i*.005,-.189,.04,.001+i%3*.0007,.002,.051)
b('ember',0,-.189,-.01,.153,.002,.018)
save('carton')
# Low stool-height packing and paint counter inside front door
for x in [2.44,3.65]:
 for y in [-3.60,-3.02]:b('dark',x,y,.414,.045,.045,.828)
b('oak',3.045,-3.31,.846,1.33,.69,.058)
b('ember',3.045,-3.31,.736,1.265,.622,.161)
b('ash',3.045,-3.31,.17,1.26,.62,.035)
for i,m in enumerate(['red','blue','ivory','ember','rubber','brass']):
 x=3.18+i%3*.181;y=-3.41+i//3*.198
 for material,r,h,H in [('nickel',.081,0,.2),(m,.082,.02,.173),('chrome',.086,.194,.206),('dark',.074,.206,.208)]:
  k=len(verts);cyl(material,r,h,H);verts[k:]=list(np.array(verts[k:])+[x,y,.875])
dx=7.1
# Two open-front service bays
for x in [5.64,9.89,14.11]:
 for y in [-3.89,3.88]:
  b('dark',x,y,1.99,.119,.16,3.98)
  b('concrete',x,y,.175,.29,.33,.35)
  for j in range(7): b('paper' if j%2 else 'rubber',x,y,.40+j*.112,.124,.164,.11)
 b('ash',x,0,3.92,.125,8.05,.22)
 for j in range(22):b('faded',x,-3.68+j*.34,.011,.063,.185,.006)
for j in range(27):
 x=5.2+j*.353
 b('slate' if j%2 else 'ash',x,0,4.108,.35,8.37,.055)
 b('nickel',x-.167,0,4.146,.024,8.37,.045)
for y in [-4.02,0,4.02]:
 b('dark',9.88,y,3.926,9.56,.13,.24)
 b('ember',9.88,y-.067,3.865,9.56,.014,.061)
for x in [7.81,11.98]:
 for y in [-2,2]:
  b('dark',x,y,3.81,2.23,.34,.105)
  for t in [-.085,.085]:b('glow',x,y+t,3.744,2.12,.041,.038)
 b('dark',x,-4.114,3.72,.68,.05,.54)
 for i,row in enumerate(['111','001','111','100','111'] if x<9 else ['111','001','111','001','111']):
  for j,digit in enumerate(row):
   if digit=='1':b('glow',x+(j-1)*.081,-4.15,3.87-i*.075,.082,.02,.076)
for i in range(44):
 x=5.63+.195*i
 b('slate' if i%2 else 'stone',x,4.01,1.96,.196,.052,3.92)
 b('denim',x,3.97,1.05,.196,.045,.19)
 b('ivory',x,3.97,1.22,.196,.045,.057)
for x in [6.32,9.21,10.73,13.25]:
 b('oxblood',x,3.49,.54,1.01,.62,1.03)
 b('oak',x,3.49,1.09,1.06,.68,.063)
 for j in range(6):
  b('red',x,3.164,.21+.142*j,.961,.021,.137)
  b('nickel',x,3.14,.235+.142*j,.75,.024,.025)
 for j in range(4):
  b('dark',x+(j-1.5)*.201,3.42,1.23,.146,.135,.213)
  b('paper',x+(j-1.5)*.201,3.348,1.226,.122,.01,.091)
save('serviceBays600')
