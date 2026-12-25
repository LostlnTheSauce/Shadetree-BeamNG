"""Street & Strip. Original shop equipment, units in metres."""
from pathlib import Path
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
lathe('oxblood',[(0,0),(.115,0),(.141,.02),(.148,.06),(.133,.084),(.06,.107),(.032,.107),(.031,.135),(0,.135)])
ring('nickel',.146,.151,.054,.061)
ring('paper',.124,.13,.084,.086)
cyl('dark',.019,.135,.138)
bolts(8,.115,.082,.008,'chrome')
emit('converter3')
def hose(m,a,b,r,n=10):pipe(m,[a,b],r,n)
# Rotating strips of reflective tape at the lane edge, cable troughs
for s in [-1,1]:
 x=s*1.24
 box('rubber',x,0,.008,.116,6.35,.018)
 for j in range(24):
  box('paper' if j%3 else 'ivory',x,-3.03+j*.264,.026,.095,.185,.003)
 for j in [-1,1]:
  box('alloy',x,-1.37+j*.39,.032,.167,.151,.039)
  for t in [-1,1]:cyl('nickel',.015,.071,.087,x+t*.058,-1.37+j*.39,6)
 # Exhaust extraction stands with hose collars and vent grilles
 xx=s*1.86
 box('dark',xx,-2.73,.08,.42,.48,.47)
 for i in [-1,1]:
  for j in [-1,1]:hose('rubber',(xx+i*.18,-2.73+j*.17,.061),(xx+i*.14,-2.73+j*.17,.061),.06,14)
 box('blue',xx,-2.73,.55,.43,.49,.055)
 for i in range(7):box('rubber',xx,-2.98,.158+i*.047,.29,.022,.023)
 hose('alloy',(xx,-2.73,.6),(xx,-2.73,.72),.106,20)
 hose('rubber',(xx,-2.73,.72),(xx,-2.73,.83),.09,20)
 box('paper',xx,-2.978,.554,.16,.009,.04)
# Test console, keyboard tray and roller brake
x=1.87
box('blue',x,1.22,.105,.69,.55,1.01)
for s in (-1,1):
 for t in (-1,1):hose('rubber',(x+.29*s,1.22+.21*t,.064),(x+.24*s,1.22+.21*t,.064),.063)
box('dark',x,.94,.16,.62,.03,.88)
for i in range(10):box('slate',x,.917,.233+.028*i,.48,.022,.013)
for i in range(3):
 box('rubber',x,.91,.6+i*.112,.53,.032,.097)
 box('nickel',x,.89,.65+i*.112,.23,.02,.016)
box('rubber',x,1.12,1.115,.73,.81,.045)
for i in range(5):
 for j in range(14):box('ash' if i else 'concrete',x-.255+j*.032,.78+i*.032,1.16,.028,.027,.013)
cyl('paper',.065,1.16,1.182,2.127,.861)
cyl('red',.044,1.182,1.231,2.127,.861)
save('station900')
# Temporary restraints only rendered while the dynamometer is locked
for s in (-1,1):
 for y,a in [(-2.2,-1.37),(1.6,1.16)]:
  p=np.array([s*1.41,y,.065]);q=np.array([s*.86,a,.301])
  for j in (-1,1):hose('paper',p+[0,j*.009,0],q+[0,j*.009,0],.014,6)
  m=.74*p+.26*q
  box('nickel',*m,.083,.09,.035)
  hose('dark',m,m+[s*.059,0,.091],.016)
  for f in [-1,1]:
   box('rubber',s*.761,a+f*.266,.026,.32,.152,.103)
   box('paper',s*.761,a+f*.266,.129,.32,.055,.009)
 pts=[(s*(1.86-1.31*t),-2.73-.52*sin(t*pi),.836-.588*t-.268*sin(t*pi)) for t in np.linspace(0,1,41)]
 pipe('rubber',pts,.061,14)
 for i in range(0,39,2):hose('scuff',pts[i],pts[i+1],.065,14)
 hose('alloy',pts[-1],(s*.55,-2.49,.253),.078,18)
save('tied900')
