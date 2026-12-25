"""Original triple pod and analog instruments for the 353 dashboard."""
from pathlib import Path
import json
car=Path('mod/vehicles/barstow')
def attach():
 p=car/'stg400_installed.jbeam'
 data=json.loads(p.read_text())
 part=data['stg400_installed']
 slots=part.setdefault('slots2',[['name','allowTypes','denyTypes','default','description']])
 for tag in ['stg6cluster','stg6trim']:
  if not any(s[0]==tag for s in slots):slots.append([tag,[tag],[],"","Shadetree instruments" if tag.endswith("cluster") else "Shadetree street equipment"])
 p.write_text(json.dumps(data,indent=1))
if __name__!='__main__': pass
else:
 exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])
 def turn(start,angle,x=0,y=0,z=0):
  c,s=cos(angle),sin(angle)
  a=np.array([[c,s,0],[-s,c,0],[0,0,1]])
  verts[start:]=list(np.array(verts[start:])@a+[x,y,z])
  normals[start:]=list(np.array(normals[start:])@a)
 def vertical(x,y,z):
  a=np.array([[-1,0,0],[0,0,1],[0,1,0]])
  verts[:]=list(np.array(verts)@a+[x,y,z])
  normals[:]=list(np.array(normals)@a)
 def native(name,origin=None):
  save(name)
  f=out/('stg_'+name+'.dae')
  text=f.read_text().replace('stg_'+name,'stg6_'+name).replace('stg_','sg4_')
  if origin:
   text=text.replace('type="NODE">','type="NODE"><translate>%s</translate>'%' '.join(map(str,origin)))
  (car/('stg6_'+name+'.dae')).write_text(text)
  f.unlink()
 glyphs={'0':'111101101101111','1':'010110010010111','2':'111001111100111','3':'111001111001111','4':'101101111001001','5':'111100111001111','6':'111100111101111','7':'111001010010010','8':'111101111101111','9':'111101111001111','O':'111101101101111','I':'111010010010111','L':'100100100100111','W':'101101101111101','T':'111010010010010','A':'010101111101101','R':'110101110101101','B':'110101110101110','S':'111100111001111','P':'111101111100100','V':'101101101101010','F':'111100111100100','U':'101101101101111','E':'111100110100111','M':'101111101101101'}
 def word(s,x,y,size=.001,z=.013):
  for i,c in enumerate(s):
   for j,b in enumerate(glyphs[c]):
    if b=='1':box('glow',x+((i-(len(s)-1)*.5)*4+j%3-1)*size,y+(2-j//3)*size,z,size*.91,size*.91,.0003)
 gauges=[('oil','OIL',100),('water','WTR',300),('temp','OILT',300),('boost','BST',20),('afr','AFR',20),('volt','VLT',20),('fuel','FUEL',15),('trans','TR',300)]
 x0,y0,z0=.006,-.243,.968
 pts=[]
 for i,(key,tag,high) in enumerate(gauges):
  x=x0+(.5-(i%4)/3)*.238;y=y0 if i<4 else -.116;z=z0 if i<4 else .694
  pts.append((x,y,z))
  cyl('rubber',.037,-.059,.009)
  ring('chrome',.031,.0368,.009,.015)
  cyl('dark',.031,.010,.012)
  for j in range(25):
   a=(120-j*10)*pi/180
   k=len(verts)
   box('red' if j>=21 else 'glow',0,.027,.01275,.0013 if j%3==0 else .00065,.005 if j%3==0 else .002,.00035)
   turn(k,a)
  word(tag,0,-.012,.00132)
  for v,a in [(0,120),(int(high/2),0),(high,-120)]:
   word(str(v),-.019*sin(a*pi/180),.019*cos(a*pi/180),.001)
  vertical(x,y,z)
  if i%4==0: box("rubber",x0,y-.017,z-.035,.32,.041,.082)
  native("face"+key)
  box('red',0,0,.010,.002,.0016,.033)
  box('brass',0,0,0,.006,.002,.006)
  native("tick"+key,(x,y+.017,z))
 header=['func','mesh','idRef:','idX:','idY:','baseRotation','rotation','translation','min','max','offset','multiplier']
 cluster={'slotType':'stg6cluster','information':dict(name='Road & Track eight-gauge panel',authors='Shadetree',value=435),'flexbodies':[['mesh','[group]:']],'props':[header]}
 for key,tag,high in gauges:
  cluster['flexbodies'].append(['stg6_face'+key,['barstow_interior','barstow_body']])
  cluster['props'].append(['stg6'+key,'stg6_tick'+key,'b2l','b2r','b11l',dict(x=-9,y=0,z=180),dict(x=0,y=-240,z=0),dict(x=0,y=0,z=0),0,1,-.5,1])
 (car/'stg6cluster.jbeam').write_text(json.dumps({'stg6cluster':cluster},indent=1))
 attach()
