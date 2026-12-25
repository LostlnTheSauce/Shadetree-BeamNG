"""Workshop hardware and installed copies. Preserve seat, target and cable coordinates."""
from pathlib import Path
import math,json
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
# Zinc flange with dark recess, three grade marks and a threaded shank.
for nut in (False,True):
 r=7.8 if nut else 8.65
 L('steel807',0,0,[(0,-13),(4,-13),(4,0),(10.6,0),(10.6,1.2),(10,2),(0,2)],24)
 L('zinc',0,0,[(9.1,1.5),(10.6,1.2),(10,2),(9.1,2),(9.1,1.5)],24)
 C('phosphate',8.7,1.9,2.32,0,0,16)
 L('zinc',0,0,[(0,2.3),(r*.93,2.3),(r,3.1),(r,8),(r*.86,9),(0,9)],6)
 for j in range(6):C('phosphate',4.28,-11+1.65*j,-10.5+1.65*j,0,0,10)
 if nut:
  C('phosphate',4.9,9,9.45)
  C('steel807',3.65,9.4,12.6)
  for j in range(3):C('zinc',4,9.4+j,9.85+j)
 else:
  for j in range(3):
   x,y=math.cos(j*2*math.pi/3),math.sin(j*2*math.pi/3)
   pin('phosphate',.56,(x*3,y*3,9),(x*5.8,y*5.8,9),6)
 save('nut105' if nut else 'hex105')
# Insulated alternator output post with retaining hardware.
cast('alloy',-257,318,-148,42,43,37)
C('steel807',17,-132,-118,-257,318)
C('epdm',16,-119,-100,-257,318)
C('oxide',17,-108,-95,-257,318)
C('brass',7,-95,-76,-257,318)
for j in range(7):C('patina',7.3,-94+2.4*j,-93+2.4*j,-257,318)
save('altStud150')
# Same clamp center. Reinforced worm housing with a real slotted cap.
def band(x,y,z,r):
 pin('zinc',r+2,(x,y-7,z),(x,y+7,z),24)
 for i in range(6):
  a=i*.195+.64
  pin('steel807',1,(x+22*math.cos(a),y-4,z+22*math.sin(a)),(x+22*math.cos(a),y+4,z+22*math.sin(a)),6)
 cast('steel807',x,y,z+r+1,24,15,13,3)
 pin('zinc',6,(x-15,y,z+r+4),(x+15,y,z+r+4),10)
 C('zinc',7,z+r+3,z+r+9,x,y,6)
 B('phosphate',x,y,z+r+9,11,2,1)
s=Path('connections150.py').read_text()
exec(s[s.index('def neck('):s.index(' # Visible bypass')])
# Black cable, red crimp boots, copper eyelets and distinct zinc nuts.
exec(s[s.index('def lug('):].replace('for alt in [False,True]:','for alt in [True]:').replace("  C('brass',6,z+12,z+16,x,y)","  C('brass',6,z+12,z+16,x,y)").replace("   lug(x,y,z,not on)","   pin('oxide',10,(x-38,y,z+2),(x-24,y,z+2))\n   pin('zinc',9.5,(x-22,y,z+2),(x-18,y,z+2))\n   lug(x,y,z,not on)"))
native=Path('native400.py').read_text()
native=native[:native.index("    j={'stg400_installed'")]
ns={'__name__':'service2000'}
exec('\n'.join(x for x in native.splitlines() if not x.startswith("(out/'sg4.main.materials.json')")),ns)
add=ns['add']
for k in ['m4chargeCable','m4upperHose','m4lowerHose']:add(k,k)
add('m4chargeCable','altStud150')
add('m4upperHose','necks150')
add('m4upperHose','bypass1501')
ns['emit']()
