"""Shadetree 353 battery, quick clips and 20 A charge stand. Original geometry."""
from pathlib import Path
import json
exec(Path("project700.py").read_text().split("# wash station")[0])
# Unique safety paint and status LEDs for the charger.
extra={}
for name,c,lit in [('yellow130',[.91,.47,.023],False),('green130',[.12,.86,.26],True),('amber130',[1,.34,.012],True)]:
 k='stg_'+name
 stage=dict(baseColorFactor=c+[1],metallicFactor=.22,roughnessFactor=.34)
 if lit:stage.update(emissive=True,emissiveFactor=[1.6*x for x in c])
 materials[k]=extra[k]=dict(name=k,mapTo=k,version=1.5,Stages=[stage,{},{},{}],**{'class':'Material'})
(out/'cell130.main.materials.json').write_text(json.dumps(extra,indent=1))
# Roll cabinet and charger, screen on front. Sign readable across the room.
for x in (-.296,.296):
 for y in (-.151,.151):
  cyl('rubber',.04,.002,.044,x,y,12)
  cyl('chrome',.02,.044,.098,x,y,12)
b('dark',0,0,.473,.697,.396,.802)
b('yellow130',0,-.199,.467,.66,.022,.734)
for i in range(4):
 h=.206+i*.18
 b('dark',0,-.216,h,.61,.012,.164)
 b('ash',0,-.228,h+.057,.58,.025,.028)
 b('chrome',0,-.242,h+.057,.57,.013,.019)
 for j in (-1,1):
  b('rubber',j*.329,-.219,h,.018,.018,.168)
b('chrome',0,0,.878,.75,.44,.044)
b('rubber',0,0,.910,.742,.434,.020)
for x in (-.31,.31):
 b('ash',x,.179,1.158,.026,.027,.532)
b('yellow130',0,.174,1.384,.716,.036,.158)
b('rubber',0,.151,1.384,.684,.014,.129)
sign('CHARGE',0,.135,1.384,.095,'yellow130')
# 12V charger with rubber feet, vented case, toggle and handle.
b('dark',-.169,0,.940,.284,.234,.04)
b('yellow130',-.169,0,1.048,.31,.27,.204)
b('dark',-.169,-.138,1.050,.298,.011,.185)
b('rubber',-.169,-.147,1.083,.276,.012,.091)
b('slate',-.055,-.158,1.084,.024,.013,.060)
for k in (-1,1):
 b('rubber',-.055,-.165,1.084+.022*k,.023,.009,.019)
 b('chrome',-.169+k*.09,0,1.169,.018,.043,.047)
b('rubber',-.169,0,1.19,.207,.048,.023)
for j in range(10):b('rubber',-.011,-.098+j*.022,1.05,.012,.012,.117)
for j in range(3):b('ash',-.113,-.152,.975+j*.015,.129,.009,.007)
sign("12V",-.264,-.15,.991,.033)
sign("20A",-.164,.079,1.174,.028,'dark')
# Percentage symbol.
b('ivory',-.127,-.159,1.101,.008,.012,.008)
b('ivory',-.105,-.159,1.067,.008,.012,.008)
for i in range(6): b('ivory',-.129+i*.005,-.159,1.066+i*.007,.006,.012,.008)
# Landing pad, cradle and visible striped edge.
b('yellow130',.17,0,.932,.32,.28,.024)
b('rubber',.17,0,.948,.296,.245,.008)
for k in (-1,1):
 b('ash',.17+.126*k,0,.961,.018,.15,.031)
 b('ash',.17,.103*k,.961,.248,.014,.023)
for j in range(9):b('rubber',.035+j*.034,-.142,.934,.013,.006,.017)
for x,m in [(-.124,'red'),(-.072,'rubber')]:
 cyl(m,.016,1.148,1.171,x,.082,12)
save('charge130')
for j in range(10):
 sign(str(j),0,0,0,.051,'glow')
 save('cell130d'+str(j))
for name,m,k in [('full130','green130',1),('charging130','amber130',-1)]:
 b(m,-.055,-.17,1.084+k*.022,.02,.007,.016)
 save(name)
for i,m in [(-1,'rubber'),(1,'red')]:
 x=.17+i*.077
 a=-.124 if i>0 else -.072
 pipe(m,[(a,.082,1.164),(a,.08,1.21),(.026,.1,1.237+.023*i),(x,.08,1.219),(x,0,1.166)],.006)
 cyl('brass',.022,1.136,1.153,x,0,14)
 b(m,x,.009,1.159,.029,.068,.019)
save('leads130')
# Junction 180. Shared with connections150.py, all in mm. The stock passenger
# liner is read only and measured so the cables lie on top of it.
from zipfile import ZipFile
from xml.etree import ElementTree as ET
helpers=Path('underhood807.py').read_text()
exec(helpers[helpers.index('def curve('):helpers.index('def cast(')].replace('i+sign','i-sign'))
helpers=Path('tests/trunk160.py').read_text()
exec(helpers[helpers.index('def triangles('):helpers.index('if game.exists()')])
def liner():
 with ZipFile(game) as f:doc=ET.fromstring(f.read('vehicles/barstow/barstow.dae'))
 names=[n.get('name') for n in doc.findall('.//{*}node')]
 for name in ('barstow_innerfender_FR','barstow_innerfender_FL'):
  assert name in names,[n for n in names if n and 'fender' in n]
  t=triangles(doc,name)
  a=doc.find('.//{*}node[@name="'+name+'"]/{*}matrix')
  if a is not None:
   a=np.fromstring(a.text,sep=' ').reshape(4,4)
   t=t@a[:3,:3].T+a[:3,3]
  # Inverse of the native400.py placement.
  t=(t*[-1,-1,1]+[0,-1.20,-.750])*1000
  if t[:,:,0].mean()>0:return t
 raise ValueError('No passenger inner fender')
guard=liner()
def over(x,y,r):
 spots=[(x,y)]+[(x+r*cos(i*pi/4),y+r*sin(i*pi/4)) for i in range(8)]
 return max([-np.inf,*np.concatenate([surface(guard,*p) for p in spots])])
def laid(points,r=8,gap=4):
 # Lift a route clear of the liner. Both ends stay on their terminals.
 p=np.array(points,float)
 d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]
 n=int(d[-1]/15)+2
 p=np.stack([np.interp(np.linspace(0,d[-1],n),d,p[:,i]) for i in range(3)],axis=1)
 up=np.array([max(0,over(x,y,r+gap)+r+gap-z) for x,y,z in p])
 up=np.array([up[max(0,i-2):i+3].max() for i in range(n)])
 up=np.array([up[max(0,i-2):i+3].mean() for i in range(n)])
 p[:,2]+=up*np.array([min(1,i/2,(n-1-i)/2) for i in range(n)])
 return p
# The alternator lead starts inside this block at z -12.
JX,JY=587,395
SEAT=over(JX,JY,24)
assert -120<SEAT<40,('Liner height at the junction',SEAT)
TOP=max(6,SEAT+18)
FOOT=min(-34,SEAT-6)
# Engine bay. Preserve factory mounting envelope while replacing a combined
# body detail with independently visible equipment.
BX,BY,BZ=.510,.618,.009
b('dark',BX,BY,BZ-.16,.244,.173,.014)
for j in (-1,1):
 b('alloy',BX+j*.118,BY,BZ-.145,.008,.17,.025)
 b('slate',BX+j*.077,BY,BZ-.152,.02,.153,.004)
 b('dark',BX,BY+j*.08,BZ-.08,.014,.011,.148)
# Plastic overflow bottle and cap.
b('faded',-.553,.609,.004,.142,.143,.117)
b('ivory',-.553,.609,.06,.135,.136,.011)
b('ivory',-.553,.609,.07,.125,.115,.011)
cyl('slate',.027,.071,.080,-.553,.609,16)
cyl('rubber',.032,.078,.089,-.553,.609,18)
b('ash',-.553,.609,.091,.049,.009,.008)
pipe('rubber',[(-.489,.61,.043),(-.452,.61,.053),(-.406,.649,.035),(-.353,.65,.02)],.006)
# Junction post on the liner. It belongs to the tray so the starter and
# alternator leads still have a terminal with the battery in the trunk.
x,y,z=JX*.001,JY*.001,TOP*.001
b('dark',x,y,(TOP+FOOT)*.0005,.040,.046,(TOP-FOOT)*.001)
b('rubber',x,y,SEAT*.001+.002,.058,.064,.006)
b('red',x,y,z-.009,.043,.049,.010)
cyl('nickel',.005,z-.002,z+.019,x,y,12)
cyl('nickel',.0085,z+.006,z+.013,x,y,6)
save('batteryTray130')
# One captive bolt ties down a hooked steel strap.
b('dark',0,0,.026,.028,.161,.009)
b('nickel',0,0,.032,.023,.157,.004)
cyl('ash',.017,.032,.037,0,.066,12)
b('nickel',0,-.077,.009,.022,.008,.043)
save('tie130')
for i,m in [(1,'red'),(2,'blue')]:
 b('rubber',0,0,-.074,.212,.148,.157)
 for side in (-1,1):
  for j in range(10):b('dark',-.096+j*.021,side*.074,-.077,.006,.005,.142)
  b('ivory',0,side*.075,-.079,.153,.005,.105)
  b(m,0,side*.078,-.056,.148,.004,.045)
  sign('SPARK',0,side*.082,-.056,.031,'ivory',side==1)
  sign('55 AH' if i==1 else '80 AH',0,side*.082,-.101,.028,'dark',side==1)
 b('dark',0,0,.009,.22,.155,.017)
 b(m,0,0,.019,.114,.142,.005)
 for k in [-1,1]:
  for j in (-1,0,1): cyl('rubber',.012,.021,.024,.035*k,.042*j,12)
  cyl('rubber' if k<0 else 'red',.022,.018,.029,k*.077,0,12)
  cyl('nickel',.013,.025,.046,k*.077,0,12)
  b('ivory',k*.077,-.045,.020,.025,.006,.004)
  if k>0:b('ivory',k*.077,-.045,.020,.006,.025,.004)
 save('m4battery'+str(i))
for key,side,m in [('positive',1,'red'),('ground',-1,'rubber')]:
 for free in [False,True]:
  x=BX+side*.077
  y=BY-(.108 if free else 0)
  z=BZ+(.016 if free else .035)
  if side>0:
   # A little slack, then down onto the junction post.
   h,v,w=y*1000-36,z*1000,JY+15
   path=laid(curve([(JX,y*1000,v),(JX,h,v),(JX+10,h-.35*(h-w),max(v,TOP)+8),(JX+4,h-.75*(h-w),TOP+20),(JX,w,TOP+11)]))*.001
   pipe('rubber',path[-2:],.0095)
   pin('brass',6,(JX,JY+8,TOP+5),(JX,w+3,TOP+11))
   cyl('brass',.0115,(TOP+3)*.001,(TOP+6)*.001,JX*.001,JY*.001,16)
  else:path=[(x,y,z),(x,y-.036,z),(x,.435,.015),(x,.395,-.012),(.414,.33,-.060),(.407,.31,-.19),(.31,.29,-.23)]
  pipe(m,path,.008)
  cyl('brass',.019,z-.006,z+.008,x,y,16)
  b(m,x,y-.013,z+.011,.031,.061,.015)
  b('ivory',x,y,z+.020,.019,.004,.003)
  if side>0:b('ivory',x,y,z+.020,.004,.019,.003)
  b('nickel',x,y-.044,z+.002,.021,.009,.020)
  save(('free130' if free else 'm4')+key)
# Bake only named native mesh groups. Don't rebuild other engine parts.
native=Path('native400.py').read_text()
ns={'__name__':'cell'}
native=native[:native.index("    j={'stg400_installed'")]
native='\n'.join(s for s in native.splitlines() if not s.startswith("(out/'sg4.main.materials.json')"))
exec(native,ns)
for i in (1,2):
 k='m4battery'+str(i)
 ns['add'](k,k,BX,BY,BZ)
 ns['add'](k,'tie130',BX,BY,BZ)
 ns['add'](k,'hex105',BX,BY+.066,BZ+.036)
for k in ('batteryTray130','m4positive','m4ground'):ns['add'](k,k)
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
j=json.loads(p.read_text())
bodies=j['stg400_installed']['flexbodies']
names={x[0] for x in bodies if isinstance(x,list)}
bodies.extend(x for x in ns['meshes'] if x[0] not in names)
p.write_text(json.dumps(j,indent=1))
print('Battery 130 meshes generated')

