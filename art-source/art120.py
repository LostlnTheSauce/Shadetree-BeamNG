"""Shadetree 353. Original castings, dimensions in mm. Export only the 120 additions."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/"main.materials.json").read_text())
helpers=Path('underhood807.py').read_text()
exec(helpers[helpers.index('def B('):helpers.index('hexhead(0,0,0,7.6)')])
cast('steel807',-57,0,26,22,72,10,5)
for s in [-1,1]:C('zinc',10,35,36,-57,s*25)
save('pumpBracket120')

# Portside injection. Same stud centres, throttle shaft and cleaner register as the 4V.
cast('steel807',0,0,0,185,131,12,5)
for s in (-1,1):
 for t in (-1,1):
  cast('steel807',83*s,74*t,0,26,54,12,6)
  C('nickel',11,11,12,83*s,89*t)
  C('phosphate',5,12,12.4,83*s,89*t)
cast('epdm',0,0,12,144,137,2)
cast('phosphate',0,0,14,141,132,42,12)
for s in (-1,1):
 # Sealed injector rails and connectors with cooling ribs
 y=80*s
 cast('epdm',0,y,17,128,38,69,6)
 cast('oxide',0,y,21,131,39,64,7)
 for i in range(-3,4):cast('oxide',i*13,y+20*s,30,5,6,47,2)
 for t in (-1,1):
  for z in [31,75]:pin('nickel',4,(54*t,94*s,z),(54*t,102*s,z),6)
  pin('steel807',12,(58*t,y,55),(72*t,y,55),6)
  pin('plated',8,(72*t,y,55),(80*t,y,55),8)
  hexhead(51*t,y,85,4)
  x=t*30
  C('epdm',26,55,57,x,s*30)
  L('phosphate',x,s*30,[(21,57),(26,57),(26,88),(28,101),(26,104),(23,100),(21,79),(21,57)],32)
  C('plated',21,58,59,x,s*30,28)
  pin('nickel',2,(x-21,s*30,60),(x+21,s*30,60))
  pin('steel807',5,(t*30,s*53,90),(t*30,s*36,83))
 for i in range(6):B('agedIron',s*71,0,21+5*i,8,94,2)
 cast('phosphate',s*73,0,22,17,110,40)
for a in around(4,pi/4):
 pin('phosphate',5,(47*cos(a),47*sin(a),66),(66*cos(a),66*sin(a),111))
ring('phosphate',.063,.069,.103,.117)
ring('nickel',.063,.071,.117,.120)
B('steel807',0,0,102,10,129,5)
C('steel807',3,102,207);C('zinc',7,102,110,n=6)
pin('nickel',5,(-98,9,23),(99,9,23))
pin('plated',17,(83,9,23),(89,9,23),20)
cast('plated',86,4,19,5,18,48)
pin('steel807',5,(78,5,59),(97,5,59))
T('epdm',4,[(-57,78,79),(-84,58,75),(-87,0,63),(-87,-56,64),(-66,-80,76)],10,2)
save('efiBody120')
for pump in (True,False):
 h=61 if pump else 40
 r=26 if pump else 20
 pin('steel807',r,(0,-h,0),(0,h,0),32)
 for s in (-1,1):
  pin('epdm',r+1,(0,s*(h-12),0),(0,s*h,0),24)
  pin('oxide',r+2,(0,s*(h-10),0),(0,s*(h-6),0),24)
  pin('plated',11,(0,s*h,0),(0,s*(h+12),0),6)
  pin('nickel',6,(0,s*(h+12),0),(0,s*(h+24),0))
 if pump:
  cast('steel807',0,0,-4,104,22,6,2)
  pin('phosphate',28,(0,-10,0),(0,10,0),28)
  for s in (-1,1):pin('oxide' if s==1 else 'epdm',4,(14*s,-61,9),(14*s,-74,9))
 save('efiPump120' if pump else 'efiFilter120')
cast('zinc',0,0,-3,90,22,6)
cast('phosphate',0,0,-19,45,47,35)
for s in [-1,1]:
 pin('plated',10,(0,23*s,-6),(0,32*s,-6),6)
 pin('steel807',6,(0,32*s,-6),(0,43*s,-6))
C('nickel',27,11,15);C('oxide',27,15,19);C('oxide',19,19,29);C('nickel',9,29,35,n=6);C('phosphate',5,35,43,n=6)
for a in around(6):hexhead(23*cos(a),23*sin(a),19,3)
pin('steel807',18,(15,0,11),(29,0,11),28)
pin('ivory',15,(29,0,11),(30,0,11),28)
for a in around(14):pin('dark',1,(30,13*cos(a),11+13*sin(a)),(30,11*cos(a),11+11*sin(a)))
pin('oxide',1.4,(31,0,11),(31,6,19))
save('efiReg120')
C('steel807',9,-18,0);C('nickel',13,0,10,n=6);C('steel807',9,10,46)
for i in range(4):C('zinc',10,15+5*i,17+5*i)
T('epdm',4,[(0,0,46),(0,0,84),(20,10,105),(46,17,106)],10,2)
cast('phosphate',53,18,98,25,19,17);save('efiO2120')
cast('phosphate',0,0,-12,48,36,24)
cast('oxide',0,0,10,18,16,5)
for i in range(5):
 T(['oxide','epdm','teal807','ivory','zinc'][i],2,[(-21,i*5-10,0),(-39,i*4-8,0),(-66,0,-16)],8,2)
T('epdm',8,[(-57,0,-9),(-80,0,-18),(-90,-12,-48),(-79,-30,-59)],12,2)
save('efiHarness120')
cast('epdm',0,0,-13,121,81,23,8)
cast('phosphate',0,0,10,110,71,3)
B('teal807',0,0,13,96,61,1)
for i in range(9):
 B('ivory' if i<7 else 'oxide',-39+10*i,20,14,7,5,1)
for i in range(3):
 B('nickel',-28,5-10*i,14,30,3,1)
 B('plated',22,5-10*i,14,18+i*7,4,1)
save('efiScreen120')
for i,ratio in enumerate([273,323,355,390,430,488,513]):
 ring('ash',.066,.112,-.014,.014)
 lathe('nickel',[(.111,-.014),(.116,-.014),(.116,.011),(.111,.014)],count=2*(30+i),pleat=.008)
 bolts(10,.083,.014,.006)
 ring('dark',.063,.071,-.032,.031)
 emit('ratio'+str(ratio))
# Street case shares the drive snout geometry and intake faces, shortened rotor pack.
roots=Path('roots600.py').read_text()
exec(roots[roots.index('    def axis'):roots.index('    # Blower')].replace('    def axis','def axis').replace('    def caps','def caps').replace('    def plate','def plate'))
for n,d in [(3,.245)]:
 exec('if True:\n'+roots[roots.index('        plate("chrome"'):roots.index('        emit("Case"')].replace('(n*2+4,7,1)','(1,7,7)').replace('plate("chrome",.296','plate("chrome",.296').replace('axis("nickel",x,.079','axis("phosphate",x,.079'))
save('r6Case3')


T('steel807',5,[(0,0,0),(0,10,-12),(35,1,-21),(80,-30,-50),(160,-50,-89),(218,-75,-160),(261,-110,-199),(262,-190,-210)],10,2)
for start,end,x,z in [(-182,-198,262,-210),(-318,-391,262,-196),(-469,-499,255,-158)]:
 if start!=-190:pin('epdm',6,(262,start,z-10),(x,end,z+10))
 for y in [start,end]:pin('plated',8,(x,y-6,z),(x,y+6,z),6)
C('plated',11,-8,10,n=6)
save('efiSupply120')
