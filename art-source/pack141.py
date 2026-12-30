"""Blender 5.3.1 / Python 3.13. Alder flat-fold parcel and two-sided aisle marker.
Run from the project root. Stock gasket is 590 x 136 mm. Units here are mm.
"""
from pathlib import Path
src141=Path('workshop140.py').read_text()
exec(src141[:src141.index('def finish(name')].replace("Shadetree-v1.4.0","Shadetree-v1.4.1"))
def finish141(name,at):
 asset(name,at)
 emit(name)
for opened in (False,True):
 block("kraft",0,0,2,660,240,4,1)
 block("paper",0,0,5,644,226,2,.5)
 for s in (-1,1):
  block("kraft",0,s*117,35,660,6,62,.8)
  block("oak",s*326,0,35,8,228,62,.8)
  block("kraft",s*309,0,67,41,227,3,.7)
  block("ivory",160,s*120.21,34,108,.4,44,.07)
  for j in range(22):block("dark",120+j*3.7,s*120.52,36,1+(j*7)%3,.14,24,0)
 if opened:
  # Tuck the long flap behind the rear lip, keeping it inside the carry footprint.
  block("oak",0,108,35,638,4,62,.7)
  for y in (-88,88):block("kraft",0,y,16,635,14,20,1)
 else:
  block("kraft",0,0,68,660,240,4,1)
  block("oak",0,-112,70.2,657,14,.4,.1)
  block("paper",-189,0,70.5,192,124,.7,.2)
  for j in range(10):block("slate",-200,43-j*9,71,145-j%4*15,2 if j else 9,.2,0)
  for j in range(26):block("dark",134+j*4,0,70.5,1+j%3,63,.5,0)
 finish141("mailerOpen141" if opened else "mailer141",(0,int(opened)*.36,0))
# Ceiling-mounted marker on the far side of the service island.
block("dark",0,0,0,1990,56,580,6)
for s in (-1,1):
 block("slate",s*815,0,1530,14,14,2480,1)
 block("dark",s*815,0,308,72,38,66,3)
 block("faded",0,0,s*271,1960,60,18,1)
 block("slate",0,s*29,0,1940,3,489,1)
 for x in (-925,925):
  for z in (-204,204):cyl("ivory",8,(x,s*30,z),(x,s*34,z),w=.5,n=8)
 # Continuous horizontal strokes. Mirror the reading order on the reverse.
 font={'B':('11110','10001','10001','11110','10001','10001','11110'),
       'A':('01110','10001','10001','11111','10001','10001','10001'),
       'Y':('10001','10001','01010','00100','00100','00100','00100'),
       '2':('11110','00001','00001','01110','10000','10000','11111')}
 for letter,x in zip("BAY2",(-675,-317,41,611)):
  for row,data in enumerate(font[letter]):
   for j,bit in enumerate(data):
    if bit=='1':block("ivory" if letter!='2' else "faded",-s*(x+(j-2)*55),s*34,(3-row)*55,55,6,55,0)
finish141("aisle141",(0,1,1))
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Alder141.blend'))
