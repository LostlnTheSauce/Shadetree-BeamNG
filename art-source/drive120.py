"""New 177 drive, nitrous accessories and loose braided hose."""
exec(open('art120.py').read().split("cast('steel807',-57")[0])
from textwrap import dedent
source=Path('roots600.py').read_text()
exec(dedent(source[source.index('    def axis'):source.index('    # Blower')]))
def emit(k):save("r6"+k)
label,z,radii='Snout',.036,[.049,.045]
exec(dedent(source[source.index('        for n,r in enumerate(radii'):source.index('    x,z=.115')]).replace('radii,1','radii,3'))
x,z=.115,-.085
exec(dedent(source[source.index('    for lower,l'):source.index('            if lower==upper')]).replace('[.077,.0665],1','radii,3'))
# Three turns of loose feed hose with crimped fittings
points=[(90*cos(t),90*sin(t),t*2) for t in np.linspace(0,5*pi,96)]
T('blue',7,points,10)
for x,y,z in (points[0],points[-1]):
 pin('nickel',10,(x,-25,z),(x,0,z),8)
 pin('oxide',11,(x,-38,z),(x,-23,z),6)
save("p5lineLoose120")
for k,w,h in [('prog',110,72),('safety',80,54)]:
 cast('epdm',0,0,-15,w,h,26,5)
 cast('agedIron',0,0,10,w-4,h-4,5)
 cast('teal807',-8,6,15,w*.56,19,2)
 for i in range(4):B('ivory',-22+8*i,6,17,5,2,1)
 for i in (-1,1):C('oxide',5,15,18,11*i,-13)
 for a in (-1,1):
  for b in (-1,1):hexhead(a*(w/2-8),b*(h/2-8),15,3)
 C('nickel',8,15,19,w*.33,5);C('epdm',7,19,26,w*.33,5)
 B('ivory',w*.33,9,26,2,5,1)
 save('p12'+k)
cast('plated',0,0,-19,43,43,22)
pin('steel807',7,(-39,0,-7),(39,0,-7))
C('oxide',19,3,39);C('steel807',16,39,43);C('zinc',8,43,48,n=6)
T('steel807',4,[(0,20,-8),(0,45,-8),(0,54,5),(0,54,89)],10,2)
save('p12purge')
for k,r,w in [('heater',102,119),('blanket',108,207)]:
 # Partial cylindrical jackets, X along the bottle. Leave the lower half on its cradle.
 for j in range(22):
  a=(j-11)*.14
  pin('phosphate' if k=='heater' else 'teal807',9,(-w/2,r*sin(a),r*cos(a)-r),(w/2,r*sin(a),r*cos(a)-r),8)
 for s in (-1,1):
  T('nickel' if k=='heater' else 'epdm',5,[(s*(w*.5-9),(r+9)*sin(a),(r+9)*cos(a)-r) for a in np.linspace(-1.54,1.54,24)])
 B('oxide',0,0,8,74,28,4)
 save('p12'+k)
C('brass',8,-31,0,n=6);C('steel807',33,0,21,n=36);C('ivory',30,21,22,n=36)
for a in np.linspace(-.7,3.9,22):pin('phosphate',1,(22*cos(a),22*sin(a),22),(27*cos(a),27*sin(a),22))
pin('oxide',1.6,(0,0,23),(10,17,23));C('epdm',4,23,26)
save('p12gauge')

