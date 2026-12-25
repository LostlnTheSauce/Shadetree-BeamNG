"""The back wall of the garage office. Original meshes in metres."""
from pathlib import Path
exec(Path('project700.py').read_text().split('# wash station')[0])
# Regenerate only the office shell, replacing the old poster and unit.
office=Path('project700.py').read_text()
exec(office[office.index('def room():'):office.index(' x1=x+1.59')]+office[office.index(' # woven mat'):office.index('# Front fascia')])
# Club board / trophy rail above the couch
for x,w,col in [(-11.97,1.36,'kraft'),(-10.59,1.26,'ivory')]:
 b('walnut',x,3.451,1.92,w+.055,.08,1.17)
 b(col,x,3.395,1.92,w,.04,1.114)
 b('dark',x,3.36,2.33,w-.07,.03,.19)
sign('ALDER CLUB',-11.97,3.334,2.34,.102)
sign('THIS WEEK',-10.59,3.334,2.34,.10,'paper')
for i,txt in enumerate(['SWAP','LAPS','TEST','MEET','DUEL','RACE','PARTS']):
 z=2.135-i*.109
 sign(['MON','TUE','WED','THU','FRI','SAT','SUN'][i],-10.97,3.36,z,.064,'blue')
 sign(txt,-10.45,3.36,z,.059,'dark')
 b('concrete',-10.59,3.364,z-.047,1.12,.012,.004)
for i in range(4):
 x=-12.436+.307*i
 b('ivory',x,3.357,2.026,.26,.022,.31)
 b('denim' if i%2 else 'ash',x,3.343,2.04,.224,.01,.226)
 b('dark',x,3.333,1.965,.224,.012,.052)
 b('ember' if i!=1 else 'blue',x,3.318,2.009,.187,.012,.047)
 b('dark',x,3.316,2.048,.1,.012,.036)
 for j in (-1,1):pipe('rubber',[(x+j*.061,3.302,1.99),(x+j*.061,3.318,1.99)],.023)
 pipe('red',[(x,3.326,2.166),(x,3.35,2.166)],.013)
b('walnut',-11.961,3.266,1.324,1.52,.423,.058)
b('brass',-11.961,3.053,1.324,1.51,.01,.014)
# Enamel mini fridge and portable receiver
x=-9.23
b('oxblood',x,2.92,.594,.86,.75,1.102)
for z,h in [(.411,.701),(.962,.36)]:
 b('rubber',x,2.522,z,.845,.032,h+.01)
 b('red',x,2.469,z,.833,.085,h)
 b('nickel',x-.31,2.396,z,.04,.071,.209)
for j in range(4):b(['paper','blue','ivory','dark'][j],x-.14+j*.086,2.422,.97+.056*sin(j*4),.073,.01,.068)
sign('ICE',x+.21,2.41,.63,.088)
b('rubber',x,2.81,1.291,.609,.247,.299)
for j in [-1,1]:
 for mat,rad,y in [('nickel',.115,2.685),('rubber',.103,2.68),('dark',.079,2.674),('ash',.032,2.67)]:
  pipe(mat,[(x+j*.177,y,1.278),(x+j*.177,y-.009,1.278)],rad,24)
b('glass',x,2.678,1.328,.118,.015,.083)
for j in [-1,1]:pipe('nickel',[(x+j*.029,2.68,1.23),(x+j*.029,2.65,1.23)],.019)
pipe('nickel',[(x-.2,2.85,1.426),(x-.2,2.85,1.526),(x+.2,2.85,1.526),(x+.2,2.85,1.426)],.013)
pipe('chrome',[(x+.24,2.91,1.431),(x+.374,2.91,1.865)],.005)
# Magnetic tear-off calendar on the door
b('ivory',x+.057,2.414,.352,.443,.018,.361)
b('blue',x+.057,2.398,.491,.443,.012,.083)
sign('ALDER',x+.057,2.388,.49,.055)
for j in range(7):
 for i in range(4):b('red' if j==4 else 'slate',x+.057+(j-3)*.055,2.398,.412-i*.06,.034,.009,.025)
# Face, bezel and numerals
for m,y,r in [('dark',3.44,.314),('nickel',3.4,.302),('ivory',3.375,.283)]:
 pipe(m,[(x,y,2.18),(x,y-.036,2.18)],r,56)
for a in around(12):b('rubber',x+.247*sin(a),3.332,2.18+.247*cos(a),.019,.009,.026)
save('clubRoom900')
for mat,r,tag in [('red',.23,'Minute'),('dark',.174,'Hour')]:
 b(mat,0,0,r*.5,.02,.009,r)
 pipe('brass',[(0,-.01,0),(0,.01,0)],.024)
 save('club'+tag+'900')
pipe('red',[(0,-.01,0),(0,.01,0)],.032)
save('clubPin900')
for i,mat in enumerate(['brass','nickel','ember']):
 b('walnut',0,0,.037,.236,.165,.074)
 b('brass',0,-.085,.037,.167,.008,.04)
 lathe(mat,[(0,.074),(.078,.074),(.065,.101),(.027,.116),(.023,.202),(.082,.238),(.114,.311),(.122,.382),(.11,.382),(.101,.321),(.046,.255),(0,.255)],count=24)
 for j in [-1,1]:pipe(mat,[(j*(.082+.073*sin(a*pi/16)),0,.255+.1*a/16) for a in range(17)],.011)
 save('clubCup900'+str(i+1))


