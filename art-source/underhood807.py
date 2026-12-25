"""Under the Hood. Original meshes in millimetres, built on the 806 cover baseline."""
from pathlib import Path
import json, math
from xml.etree import ElementTree as ET
from zipfile import ZipFile
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
base=ZipFile('../../outputs/Shadetree-806-cover/shadetree_grant.zip')
folder='art/shapes/shadetree_grant/'
materials=json.loads(base.read(folder+'main.materials.json'))
for name,c,m,r in [
 ('dichromate',(.51,.468,.327),.62,.35),('zinc',(.44,.456,.435),.64,.37),
 ('phosphate',(.083,.09,.084),.46,.54),('agedIron',(.125,.11,.104),.27,.78),
 ('patina',(.234,.147,.084),.44,.65),('plated',(.79,.55,.226),.79,.26),
 ('epdm',(.021,.024,.025),.03,.75),('oxide',(.39,.038,.017),.15,.47),
 ('steel807',(.32,.365,.39),.72,.3),('teal807',(.038,.15,.167),.18,.63)]:
 k='stg_'+name
 materials[k]=dict(name=k,mapTo=k,version=1.5,Stages=[dict(baseColorFactor=[*c,1],metallicFactor=m,roughnessFactor=r)])
 materials[k]['class']='Material'
(out/'main.materials.json').write_text(json.dumps(materials,indent=2))
def orig(key,flip=False):
 root=ET.fromstring(base.read(folder+'stg_'+key+'.dae'))
 v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in root.findall('.//{*}float_array')]
 off=len(verts)
 for g in root.findall('.//{*}triangles'):
  mat=g.get('material')
  ids=np.fromstring(g.find('{*}p').text,dtype=int,sep=' ')[::2]
  if flip and mat=='stg_ivory':
   # Only the raised 353 digits are turned; leave stamped ribs in place.
   a=ids[(v[ids,1]<-.021)&(v[ids,1]>-.131)&(np.abs(v[ids,0])<.024)&(v[ids,2]>.103)]
   a=np.unique(a);v[a,0]*=-1;v[a,1]=-.152-v[a,1];n[a,:2]*=-1
  faces.setdefault(mat,[]).extend((ids+off).tolist())
 verts.extend(v);normals.extend(n)
def B(k,*a):box(k,*[x*.001 for x in a])
def C(k,r,z,h,x=0,y=0,n=14):cyl(k,r*.001,z*.001,h*.001,x*.001,y*.001,n)
def L(k,x,y,profile,n=24):lathe(k,[(r*.001,z*.001) for r,z in profile],x*.001,y*.001,n)
def curve(points,N=2):
 a=np.array(points,float)
 for _ in range(N):
  a=np.vstack([a[0],np.stack([.75*a[:-1]+.25*a[1:],.25*a[:-1]+.75*a[1:]],axis=1).reshape(-1,3),a[-1]])
 return a
def T(k,r,p,n=10,s=0):
 pipe(k,curve(p,s)*.001,r*.001,n)
def pin(k,r,a,b,n=10):
 T(k,r,[a,b],n)
 d=np.array(b)-a;u=np.eye(3)[np.argmin(abs(d))]
 v=np.cross(d,u);v=v/np.linalg.norm(v);w=np.cross(v,d)/np.linalg.norm(d)
 for center,sign in [(a,-1),(b,1)]:
  def point(i):return (np.array(center)+r*(v*cos(i*2*pi/n)+w*sin(i*2*pi/n)))*.001
  for i in range(n):tri(k,np.array(center)*.001,point(i),point(i+sign))
def cast(k,x,y,z,w,d,h,r=4):
 r=min(r,w/3,d/3,h*.46)
 rings=[]
 for shift,hh in [(r*.64,0),(0,r*.7),(0,h-r*.7),(r*.64,h)]:
  ring=[]
  for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
   for j in range(4):
    a=pi/2*(i+j/3)
    ring.append(np.array((x+sx*(w/2-r)+(r-shift)*cos(a),y+sy*(d/2-r)+(r-shift)*sin(a),z+hh))*.001)
  if rings:
   p=rings[-1]
   for j in range(16):tri(k,p[j-1],p[j],ring[j]);tri(k,p[j-1],ring[j],ring[j-1])
  rings.append(ring)
 for p in (rings[0][::-1],rings[-1]):
  for j in range(2,16):tri(k,p[0],p[j-1],p[j])
def hexhead(x,y,z,r=6):
 C('steel807',r*1.3,z,z+1.6,x,y)
 L('zinc',x,y,[(0,z+1.6),(r,z+1.6),(r,z+6),(r*.81,z+7),(0,z+7)],6)
hexhead(0,0,0,7.6);save('rail807')
for style in ['S1','','S4','Chrome']:
 for i in range(1,2 if style=='Chrome' else 7):
  name='cover'+style+('' if style=='Chrome' else 'P'+str(i))
  orig(name,True);save(name+'Opp')
for model in ['carb','sport','quad']:
 four=model=='quad';k='dichromate' if model=='carb' else 'zinc'
 plate='phosphate' if four else 'steel807'
 cast(plate,0,0,0,185,131,15,6)
 for x in [-83,83]:
  for y in [-89,89]:
   cast(plate,x,y*.84,0,26,54,12)
   C('zinc',12,0,12,x,y)
   C('phosphate',6,12,12.4,x,y)
 cast('epdm',0,0,15,132,108,2)
 cast(k,0,0,17,122,103 if four else 83,67,10)
 for side in [-1,1]:
  for z in (27,35,43,51,59,67):
   B(k,side*61,0,z,6,87 if four else 69,2.7)
  for y in [-27,0,27]:
   C(k,6,21,78,side*59,y)
   hexhead(side*58,y,75,4)
 # Throttle shaft, stamped bellcrank, rod and return spring.
 pin('steel807',5,(-102,9,12),(111,9,12))
 pin('plated',17,(96,9,12),(100,9,12),18)
 T('plated',6,[(99,9,12),(99,-13,40),(99,-11,59)],6)
 for y,z in [(9,12),(-13,40),(-11,59)]:
  pin('zinc',5,(100,y,z),(105,y,z),6)
 T('brass',2.1,[(99,-11,59),(99,46,63),(86,94,42),(71,95,12)],8,1)
 T('oxide',2,[(77+6*cos(i*.7),85+6*sin(i*.7),6+i*.49) for i in range(58)],6)
 pin('steel807',3,(77,85,3),(77,85,40))
 # Bowls and metering plates. Front/rear faces point along the crank.
 for s in ([1,-1] if four else [1]):
  start=51 if four else 41
  for o,w,mat in [(1,2,'teal807'),(10,16,k),(19,2,'teal807')]:
   cast(mat,0,s*(start+o),19,136,w,63,2)
  y=start+43
  cast(k,0,s*y,19,140,46,63,9)
  cast(k,0,s*(y+19),23,92,22,52,10)
  for x in [-54,54]:
   for z in (29,70):
    pin(k,9,(x,s*(y+14),z),(x,s*(y+25),z))
    pin('chrome',6,(x,s*(y+25),z),(x,s*(y+31),z),6)
   for z in (39,51):B(k,x,s*(y+21),z,21,5,3)
  for x in (-1,1):
   pin('phosphate',10,(x*67,s*y,57),(x*71,s*y,57),18)
   pin('chrome',8,(x*71,s*y,57),(x*72,s*y,57),16)
   pin('oil',6,(x*72,s*y,57),(x*73,s*y,57),16)
   pin('plated',5,(x*67,s*(start+10),37),(x*74,s*(start+10),37),6)
  C(k,15,74,87,0,s*(y+13))
  C('steel807',11,87,93,0,s*(y+13),6)
  C('plated',8,93,96,0,s*(y+13))
  B('dark',0,s*(y+13),96,12,1.6,.55)
  pin(k,14,(15,s*(y+19),55),(62,s*(y+29),53))
  pin('plated',11,(60,s*(y+29),53),(82,s*(y+29),53),6)
  if four:
   T('steel807',5,[(80,s*(y+29),53),(109,s*(y+29),53),(111,s*95,53),(111,0,53)],12,2)
   pin('brass',8,(80,s*(y+29),53),(94,s*(y+29),53),6)
 # Raised air horn with recessed bores, throttle blades, booster rings and vent tubes.
 L(k,0,0,[(0,79),(65,79),(71,83),(71,88),(66,89),(62,88),(59,85),(0,85)],48)
 L('zinc',0,0,[(67,85),(70,87),(69,89),(67,90),(67,85)],48)
 # Air cleaner gasket sits on a rolled rim. Splayed gussets tie the rim to the casting.
 L(k,0,0,[(58,85),(63,86),(66,112),(70,115),(70,119),(63,120),(60,118),(56,90),(58,85)],48)
 for j in range(12):
  a=j*pi/6
  pin(k,3.8,(63*cos(a),63*sin(a),88),(67*cos(a),67*sin(a),114),6)
 for x in [-1,1]:
  for y in (-30,30):
   pin('zinc',8,(x*60,y,51),(x*69,y,51),16)
   pin('plated',5,(x*69,y,51),(x*74,y,51),6)
  for y in (-36,36):
   T(k,3,[(x*59,y,20),(x*71,y,48),(x*59,y,76)],6)
  pin('brass',6,(x*70,0,22),(x*89,0,22),6)
  pin('steel807',3,(x*89,0,22),(x*95,0,22))
 for s in ([1,-1] if four else [1]):
  y=s*(94 if four else 84)
  for x in (-1,1):
   for h in (33,44,55,66):
    B(k,41*x,y+s*26,h,22,4,2.5)
   pin(k,11,(x*27,y+s*26,34),(x*27,y+s*33,34),18)
   pin('phosphate',6,(x*27,y+s*33,34),(x*27,y+s*34,34),14)
   pin('plated',4,(x*27,y+s*34,34),(x*27,y+s*36,34),6)
   pin('zinc',6,(x*56,y+s*27,72),(x*56,y+s*32,72),6)
  for dx in [-16,16]:B(k,dx,y,81,3,30,3)
  cast('steel807',0,y-8*s,82,27,10,1.8,1)
  B('dark',0,y-8*s,83.8,18,1,.3)
 # Stamped plate, throttle return bracket, pump cam and secondary rod
 pin('plated',16,(-76,0,54),(-81,0,54),18)
 pin('phosphate',7,(-81,0,54),(-84,0,54))
 pin('chrome',4,(-84,0,54),(-87,0,54),6)
 for dY,dZ in [(-26,22),(20,-15)]:
  T('plated',5,[(-78,0,54),(-78,dY,dZ+54)],6)
  pin('chrome',4,(-82,dY,dZ+54),(-85,dY,dZ+54),6)
 T('brass',2,[(-77,-26,76),(-77,-44,60),(-75,-44,29),(-68,-26,21)],8,1)
 if four:
  pin('plated',13,(91,-42,22),(95,-42,22),18)
  T('plated',3,[(98,20,14),(102,-8,38),(103,-52,38),(97,-50,21)],8,1)
  pin('steel807',5,(66,-42,22),(96,-42,22))

 for x in (-25,25):
  for y in ([-24,24] if four else [0]):
   L(k,x,y,[(23,85),(24,94),(19,90),(17,86),(23,85)])
   C('oil',18,85,86,x,y,24)
   C('plated',16,86,87,x,y,24)
   B('zinc',x,y,87,35,3,2)
   T('zinc',2.4,[(x,y,103),(x*1.9,y,103),(x*2,y,87)],8)
   L('zinc',x,y,[(7,96),(9,105),(6,105),(5,96),(7,96)],14)
 C('zinc',6,85,116)
 C('steel807',3,116,207)
 for z in range(162,205,4):C('zinc',3.5,z,z+1,n=8)
 for y in ([53,-53] if four else [47]):
  L('plated',0,y,[(5,85),(5,135),(3.5,135),(3.5,85),(5,85)],12)
 if model!='sport':
  for x in (-51,51):cast(k,x,14,86,9,42,46)
  B('plated',0,16,105,98,3,28)
  for x in [-51,51]:pin('zinc',5,(x,16,116),(x*1.13,16,116),6)
  pin('plated',2.8,(-64,16,117),(65,16,117))
 save(model)
# Rigid steel tube, flared unions, spring clips. All ends remain at the service anchors.
def union(pos,axis,r=8):
 a=np.array(pos);d=np.array(axis,float);d/=np.linalg.norm(d)
 for p,q,m,w,n in [(-10,-6,'steel807',1,12),(-6,5,'plated',1.13,6),(5,8,'zinc',.88,12)]:
  pin(m,r*w,a+p*d,a+q*d,n)
union((0,0,0),(1,0,0))
T('steel807',4.7,[(0,0,0),(23,4,0),(46,17,-5),(52,80,-13),(66,167,-26),(68,220,-42),(68,228,-42)],12,3)
for a,b,k,r in [(42,49,'plated',9),(49,93,'zinc',12),(55,89,'dichromate',12.5),(93,101,'plated',9)]:
 pin(k,r,(48+a*.077,a,-5-a*.12),(48+b*.077,b,-5-b*.12),12)
save('fuel')
for name,dy in [('pump',0),('pumpSport807',9)]:
 union((0,0,0),(0,1,0))
 T('steel807',5,[(0,0,0),(0,10,-12),(35,1,-21),(60,-30,-47),(62,-36,-110),(62,-34,-161),(52,-25,-212),(27,12,-254),(18,9,-295),(14,0,-329),(7,-25+dy,-336)],12,3)
 union((10,-17+dy,-334),(-1,-3,-1))
 B('zinc',62,-34,-157,19,11,9);pin('zinc',4,(54,-24,-152),(54,-53,-152),6)
 save(name)
T('plated',5,[(65,117,33),(90,117,33),(113,130,72),(132,134,72)],12,2)
union((115,126,65),(1,.55,1.1))
T('steel807',3.5,[(94,10,9),(110,10,9),(136,0,47),(166,0,47)],10,2)
T('epdm',4,[(56,-26,18),(77,-45,20),(87,-123,52),(125,-143,52)],10,3)
save('ports')
# Side vacuum pod line
union((0,0,0),(1,0,0),6)
T('epdm',5,[(0,0,0),(35,-15,0),(52,-70,-1),(30,-134,-24),(-22,-157,-49),(-90,-169,-61)],10,3)
save('vacuum')
# Radiator plumbing with paired screw clamps and visible rolled edges
for key,points in {
 'upperHose':[(60,290,-112),(60,335,-56),(90,348,-38),(163,368,-34),(222,385,-37),(258,455,-55),(251,557,-110),(250,622,-120),(250,650,-120)],
 'lowerHose':[(-58,350,-240),(-91,383,-260),(-188,397,-305),(-228,446,-418),(-220,510,-452),(-220,620,-450),(-220,650,-450)]}.items():
 smooth=curve(points,3)
 T('epdm',19,smooth,16)
 for line in [smooth,smooth[::-1]]:
  p=line[0];v=line[1]-p;v/=np.linalg.norm(v)
  for a,b,r,mat in [(0,6,22,'steel807'),(9,22,20.5,'zinc'),(11,20,21,'steel807')]:
   T(mat,r,[p+a*v,p+b*v],20)
  screw=p+16*v+np.array([0,-v[2],v[1]])*21
  pin('zinc',4,screw+[-10,0,0],screw+[10,0,0])
  pin('plated',4.6,screw+[10,0,0],screw+[14,0,0],6)
 save('m4'+key)
# Rear B+ post. Cable follows the radiator support then dips behind the alternator.
paths={
 'chargeCable':[(607,310,-11),(603,412,-46),(509,568,-54),(335,580,-49),(0,582,-51),(-305,575,-58),(-338,500,-105),(-337,305,-138),(-287,222,-140),(-196,226,-123),(-196,271,-123)],
 'positive':[(607,310,-11),(651,269,-27),(650,125,-180),(590,80,-240)],
 'ground':[(453,310,-11),(416,310,-23),(414,310,-169),(365,309,-228),(310,290,-230)],
 'starterCable':[(590,80,-240),(530,31,-306),(470,-143,-365),(347,-236,-385),(207,-194,-325),(197,-173,-325)],
 'feed':[(153,337,-306),(151,370,-306),(271,351,-302),(410,254,-260),(462,108,-180),(462,-68,-135),(450,-180,-115),(390,-330,-290)]}
for key,p in paths.items():
 color='oxide' if key in ('positive','starterCable') else 'epdm'
 T(color,5.6 if key=='chargeCable' else 7,p,12,3)
 for idx,step in [(0,1),(-1,-1)]:
  a=np.array(p[idx]);d=np.array(p[idx+step])-a;d=d/np.linalg.norm(d)
  if key=='feed':
   union(a+7*d,d,8);continue
  pin('plated',8,a,a+7*d,6)
  pin('steel807',8.8,a+7*d,a+13*d)
  pin('oxide' if key=='chargeCable' else color,9.6,a+13*d,a+27*d)
  C('zinc',10,a[2]-4,a[2]+4,*a[:2])
  C('plated',6,a[2]+4,a[2]+10,*a[:2],6)
 if key=='chargeCable':
  for x in [-130,130]:
   B('phosphate',x,583,-65,13,18,23)
   hexhead(x,583,-43,4)
 save('m4'+key)
# Cast runner ribs, port bosses, brass locknuts, heat-tinted collector flange
for side in ('','Left'):
 for coating in ('','Ceramic'):
  key='auxIron'+side+coating
  orig(key)
  mat='agedIron' if not coating else 'zinc'
  faces['stg_'+mat]=faces.pop('stg_ash',[]) or faces.get('stg_'+mat,[])
  if not faces['stg_'+mat]:del faces['stg_'+mat]
  for y in (-204,-68,68,204):
   pin(mat,28,(7,y,-6),(29,y,-6),18)
   for j in [-1,1]:
    pin(mat,9,(10,y+34*j,0),(23,y+34*j,0))
    pin('patina',6.8,(23,y+34*j,0),(31,y+34*j,0),6)
    T(mat,3.5,[(24,y+15*j,10),(48,y+15*j,7),(69,y+15*j,-10),(73,y+15*j,-36)],8,2)
   pin(mat,25,(58,y,-49),(58,y,-30),18)
  pin(mat,16,(84,0,-64),(98,0,-64),20)
  for y in (-150,-77,77,150):
   T(mat,3,[(58+37*cos(i*pi/12),y,-64+37*sin(i*pi/12)) for i in range(25)],8)
  B(mat,94,0,-75,6,70,23)
  for j in range(5):B('patina' if not coating else 'alloy',100,-20+j*10,-68,1,5,10)
  save(key)
for i in range(1,7):
 for s in [-1,1]:
  for j in range(4):
   y=(j-1.5)*137
   pts=[(s*32,-337+j*14,48),(s*48,-337+j*14,84),(s*163,-351+j*11,87),(s*(287+j*10),-343+j*8,69-j*8),(s*(338+j*10),-291,38-j*9),(s*(367+j*10),y-48,-43+j*6),(s*389,y,-163),(s*361,y,-184),(s*317,y,-190)]
   T('paint'+str(i),4.35,pts,8,2)
   pin('epdm',9,pts[-1],(s*254,y,-200))
   T('epdm',7,pts[-2:],8)
   pin('phosphate',8,pts[0],(s*39,-337+j*14,64))
 save('loomP'+str(i))

