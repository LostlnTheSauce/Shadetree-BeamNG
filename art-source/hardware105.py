"""Service hardware only, dimensions in mm. No changes to vehicle flexbodies."""
from pathlib import Path
import math
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
import json
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')])
for nut in [False,True]:
 r=7.5 if nut else 8.35
 L('steel807',0,0,[(0,-13),(4,-13),(4,0),(10,0),(10,1.4),(9,2),(0,2)],20)
 L('zinc',0,0,[(0,2),(r*.9,2),(r,2.8),(r,8),(r*.86,9),(0,9)],6)
 if nut:
  C('phosphate',4.35,9,9.4)
  C('steel807',3.65,9.4,12)
  for j in range(3):C('zinc',3.9,9.4+j*.8,9.8+j*.8)
 else:
  for j in range(3):
   x,y=math.cos(j*2*math.pi/3),math.sin(j*2*math.pi/3)
   pin('steel807',.44,(x*3,y*3,9),(x*5,y*5,9),6)
 save('nut105' if nut else 'hex105')
exec(src[src.index('def union('):src.index("for name,dy in [('pump'")].replace('union((0,0,0),(1,0,0))','union((0,0,0),(1,0,0),10)').replace("save('fuel')","pin('zinc',6,(9,1,0),(15,2,0));save('feed105')"))
pin('epdm',7,(-4,0,0),(18,-6,0))
pin('steel807',8,(5,-1,0),(9,-2,0))
pin('zinc',1.4,(6,-1,6),(6,-1,11))
exec(src[src.index("T('epdm',5,[(0,0,0),(35"):src.index("save('vacuum')")])
save('vac105')
pin('steel807',5,(0,0,-9),(0,0,10))
C('zinc',8,6,8)
T('plated',1.5,[(-1,-11,9),(6,-6,9),(6,6,9),(0,10,9),(-5,6,9),(-2,-9,9)])
src=Path('models.py').read_text()
exec(src[src.index("pipe('chrome',[(0,0,0),(.039"):src.index("save('throttle')")])
save('clip105')
