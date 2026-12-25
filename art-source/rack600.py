from pathlib import Path
exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])
# Body trestle beside the shop entrance. Slots along the long axis.
for x in (-.42,.42):
 for y in (-1.,1.):
  box('rubber',x,y,.015,.099,.099,.10)
  box('ash',x,y,.115,.055,.055,.66)
 box('denim',x,0,.136,.064,2.1,.118)
 box('paper',x,0,.186,.067,2.1,.021)
for i in range(7):
 x=(i-3)*.143
 box('dark',x,0,.258,.026,2.04,.044)
 for y in (-.62,.62):
  box('nickel',x,y,.27,.019,.023,.42)
  box('rubber',x,y,.52,.028,.036,.29)
  box('paper',x,y,.793,.029,.037,.027)
save('rack600')
def mesh(m,p):
 for a,c,e,f in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
  tri(m,p[a],p[c],p[e]);tri(m,p[a],p[e],p[f])
for i,name in enumerate(('hood','trunk','door','fender')):
 m=['ash','slate','denim','stone'][i]
 L=[1.61,1.5,1.29,1.72][i]
 H=[1.28,.89,.72,.534][i]
 for j in range(24):
  pts=[]
  for x0 in (-.024,.024):
   for n,top in [(j,0),(j+1,0),(j+1,1),(j,1)]:
    t=n/24
    x=x0+.028*sin(pi*t)
    y=L*(t-.5)
    h=.287+H*top
    if i==3 and top==0:h+=.344*max(0,1-((t-.42)/.287)**2)**.5
    if i<2 and top:h-=.071*abs(2*t-1)**5
    pts.append([x,y,h])
  mesh(m,pts)
 if i==2:
  box('chrome',.025,.37,.835,.041,.19,.031)
  box('nickel',.005,0,.995,.064,L,.024)
 if i<2:
  for y in [-.46,.46]:box('nickel',.048,y,.316,.019,.021,H*.94)
 if i==3: box('ember',.03,-.74,.46,.015,.079,.044)
 save('rack6'+name)
