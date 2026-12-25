"""Reproducible finish pass over the stock 800 components. Follow with native400.py."""
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile
import json
import casting035
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
base=ZipFile('../../outputs/Shadetree-800/shadetree_grant.zip')
def original(key):
 root=ET.fromstring(base.read('art/shapes/shadetree_grant/stg_'+key+'.dae'))
 pos,nrm=[np.fromstring(a.text,sep=" ").reshape(-1,3) for a in root.findall('.//{*}float_array')]
 verts.extend(pos);normals.extend(nrm)
 for g in root.findall('.//{*}triangles'):
  faces.setdefault(g.get('material'),[]).extend(np.fromstring(g.find('{*}p').text,dtype=int,sep=" ")[::2].tolist())
def bolt(x,y,z,r=.006):
 cyl('dark',r*1.52,z,z+.001,x,y,12)
 cyl('nickel',r*1.39,z+.001,z+.0025,x,y,12)
 cyl('alloy',r,z+.0025,z+.007,x,y,6)
 cyl('chrome',r*.86,z+.007,z+.0074,x,y,6)
 cyl('oil',r*.47,z+.0074,z+.0078,x,y,6)
for i in range(7):
 key='longblock'+('P'+str(i) if i else '')
 original(key)
 tint='paint'+str(i) if i else 'ember'
 for side in (-1,1):
  start=len(verts)
  for j in range(4):
   y=(j-1.5)*.137+side*.013
   # Open machined fire rings with a witness cut, plus annular bolt counterbores.
   for r in [.0527,.0541]:
    lathe('alloy',[(r,.0003),(r+.00038,.0003),(r+.00038,.00045),(r,.00045)],0,y,40)
   for s in [-1,1]:
    for k in [-1,1]:
     lathe('chrome',[(.0056,.00022),(.0082,.00022),(.0082,.00055),(.0056,.00055)],s*.055,y+k*.042,12)
   for k in [-1,1]:
    pipe(tint,[(side*.071,y+k*.036,-.107),(side*.077,y+k*.031,-.067),(side*.072,y+k*.036,-.02)],.003,7)
   # Core plug lips, copper center and inset drain socket
   p=[(side*.079,y+.018*cos(a*pi/12),-.067+.018*sin(a*pi/12)) for a in range(25)]
   pipe('brass',p,.0018,6)
   for r,x,m in [(.009,.079,'brass'),(.005,.080,'oil')]:
    def pt(a):return x*side,y+cos(a*pi/3)*r,-.067+sin(a*pi/3)*r
    for a in range(6):tri(m,(x*side,y,-.067),pt(a),pt(a+side))
  casting035.tilt(verts,normals,start,side)
  for j in range(8):
   lathe('alloy',[(.01,-.18),(.012,-.18),(.012,-.1793),(.01,-.1793)],side*.063,(j-3.5)*.068,14)
 save(key)
for key in ['cover','coverChrome']+['cover'+style+'P'+str(i) for style in ('S1','','S4') for i in range(1,7)]:
 original(key)
 stock='S1' in key
 h=.097 if stock else .124 if 'S4' in key else .104
 # Individual embossed build plaques with double keyline, polished rivets and raised digits.
 pos=-.076
 box('nickel',0,pos,h+.0003,.087,.152,.005)
 box('oil',0,pos,h+.0053,.080,.145,.001)
 for s in [-1,1]:
  for k in [-1,1]:
   cyl('brass',.0024,h+.006,h+.0073,s*.034,pos+k*.063,10)
  box('brass',s*.031,pos-.003,h+.0065,.0018,.103,.001)
 for j,digit in enumerate(['71717','74717','71717']):
  for row,code in enumerate(digit):
   for col in range(3):
    if int(code)&(4>>col):
     box('ivory',(row-2)*.008,pos+(j-1)*.034+(col-1)*.008,h+.0065,.008,.008,.0015)
 if stock:
  # The casting already has four seats. Service supplies the removable heads.
  for j in range(12):
   a=j*pi/6
   cyl('dark',.0029,h+.045,h+.047,.024*cos(a),.14+.024*sin(a),8)
  for j in [-2,-1,0,1,2]:
   box('nickel',.017*j,-.184,h+.003,.003,.049,.001)
 for s in [-1,1]:
  box('rubber',s*.07,0,-.002,.003,.55,.003)
  box('alloy',s*.068,0,.006,.002,.548,.002)
 save(key)
for key in ['lid','lidBlack','lidChrome']:
 original(key)
 for k in [-1,1]:
  for j in range(-6,7):
   a=.11*j
   x,y=.147*sin(a),k*.147*cos(a)
   cyl('dark',.0045,.014,.017,x,y,10)
   cyl('alloy',.0028,.017,.0177,x,y,8)
 save(key)
for j in range(1,7):
 key='loomP'+str(j)
 original(key)
 for side in [-1,1]:
  for k in range(4):
   p=np.array([side*(.356+k*.011),(k-1.5)*.137-.045,-.061+k*.008])
   t=np.array([.385*side,(k-1.5)*.137,-.172])
   for u,m in [(.14,'dark'),(.185,'ivory'),(.235,'dark'),(.84,'rubber')]:
    pipe(m,[p*(1-u)+t*u,p*(.95-u)+t*(u+.05)],.0063 if u<.8 else .011,10)
 save(key)

