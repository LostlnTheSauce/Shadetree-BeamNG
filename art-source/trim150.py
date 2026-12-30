"""353 trim collection. Run with Blender Python as for battery142.py.
All dimensions in mm. Shared registered fastener seats, two 14 inch lid profiles.
"""
from pathlib import Path
tools=Path("battery120.py").read_text()
exec(tools.split('new={')[0]+tools[tools.index("source=Path('models.py')"):tools.index('def post(')])
def import_part(key,paint,cut=False):
 t=ET.parse(out/('stg_'+key+'.dae'))
 v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in t.findall('.//{*}float_array')]
 for group in t.findall('.//{*}triangles'):
  i=np.fromstring(group.find('{*}p').text,dtype=int,sep=' ').reshape(-1,3,2)
  m=group.attrib['material'][4:]
  p=v[i[:,:,0]]*1000
  if cut and m=='chrome':
   # remove the pressed shell beads, keeping the spun breather and stud seats
   good=~((np.abs(np.abs(p[:,:,0])-37)<3.3).all(1)&(p[:,:,2]>92).all(1))
   p=p[good];i=i[good]
  add(paint.get(m,m),p,n[i[:,:,1]])
def write(name):
 # collapse smooth vertices, preserve crease normals
 cache={}
 for k,p,n in soup:
  if not len(p):continue
  stream=faces.setdefault('stg_'+k,[])
  for a,b in zip((p.reshape(-1,3)*.001).round(6),n.reshape(-1,3).round(5)):
   stream.append(cache.setdefault((tuple(a),tuple(b)),len(cache)))
 soup.clear()
 for a,b in cache:verts.append(a);normals.append(b)
 assert len(cache)<65535
 print(name,len(cache),sum(map(len,faces.values()))//3)
 save(name)
def fin(x,y0,y1,z,w,h,side,crown):
 r=w/2
 points=[(r*cos(a),c+r*sin(a)) for c,a0 in [(y1-r,0),(y0+r,pi)] for a in np.linspace(a0,a0+pi,6)]
 bm=extrude(points,-1.5,h);bevel(bm,.62,1)
 take(bm,side,(x,0,z),pick=lambda f:crown if f.normal.z>.4 else side)
def spin(key,profile,N=72):
 bm=bmesh.new()
 rings=[[bm.verts.new((r*cos(j*2*pi/N),r*sin(j*2*pi/N),z)) for j in range(N)] for r,z in profile]
 for lo,hi in zip(rings,rings[1:]+rings[:1]):
  for j in range(N):bm.faces.new([lo[j-1],lo[j],hi[j],hi[j-1]])
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));take(bm,key,(0,0,0))
for num,body,line in [(5,'paint4','chrome'),(6,'alloy','copper097')]:
 import_part('coverChrome',{'chrome':body},True)
 # split around cap holes and leave spanner clearance around bolt pads
 for j in range(-4,5):
  x=j*10
  if num==6 and abs(j) in (1,3):continue
  r=(34**2-x*x)**.5 if abs(x)<34 else 0
  long=267-abs(j)*2
  spans=[(-long,long)] if not r else [(-long,-216-r),(-216+r,216-r),(216+r,long)]
  for a,b in spans:
   fin(x,a,b,98.9,4 if num==5 else (8 if j else 12),4.4,body,line)
 write('clubCover'+str(num))
 # rolled hem, hollow underside and recessed washer seat clear of wing nut
 if num==5:
  spin(body,[(5,14),(149,14),(169,9),(171,1),(175,1),(175,11),(172,15),(160,17),(14,17),(12,19),(5,19)])
  for j in range(-14,15):
   x=j*11.4
   end=(163.6**2-x*x)**.5
   for a,b in ([(-end,end)] if abs(j)>1 else [(-end,-18),(18,end)]):
    fin(x,a,b,17,4,4.8,body,line)
 else:
  spin(body,[(5,16),(97,16),(130,12),(161,11),(169,7),(171,.4),(174,.4),(175,2),(175,8),(172,12),(166,15),(135,16),(116,18),(102,20),(86,20),(82,18),(34,18),(30,20),(5,20)])
  for r,z,w in [(142,16,9),(119,18,3),(89,20,10),(68,18,3),(37,18,4)]:
   spin(line,[(r,z-1),(r+w,z-1),(r+w,z+.45),(r+w-.5,z+1),(r+.5,z+1),(r,z+.45)])
 spin('nickel',[(5,18),(11,18),(11,20),(5,20)])
 write('clubLid'+str(num))
 import_part('filter',{'paper':'blue' if num==5 else 'ivory'})
 write('clubFilter'+str(num))
for code,m in [(7,'oilGold130'),(8,'ivory')]:
 for k in ('lead','boot','loom'):
  import_part(k+'P3',{'lead111_3':m,'paint3':m,'epdm':'phosphate' if code==7 else 'oxblood'})
  write(k+'P'+str(code))
# Use the standard chassis transforms. Preserve sharp edges on rib tips.
s=Path("native400.py").read_text()
s=s[:s.index("    j={'stg400_installed'")].replace("('carb','quad'", "('clubLid5','clubLid6','clubFilter5','clubFilter6','carb','quad'").replace("if name.lower().endswith","if True or name.lower().endswith")
sys.path.insert(0,str(Path.cwd()))
s=s[:s.index('(out/')]+s[s.index('meshes=[]'):]
ns={'__name__':'trim'}
exec(s,ns)
bake=ns['add']
for i in [5,6]:
 for j,sign in enumerate((-1,1),1):
  k=f'v{j}_{i}_1'
  bake(k,'clubCover'+str(i),0,0,.097,sign,sign)
  for x in (-.055,.055):
   for y in (-.145,.145):bake(k,'lidBolt1100',x,y,.199,sign,sign)
 for name,z in [('clubFilter',.129),('clubLid',.186)]:
  k=name+str(i)
  for prefix,delta in [('',0),('rise120',.019/.62)]:
   bake(prefix+k,k,0,0,z+delta+(.001 if i==5 else -.001))
 bake('loom'+str(i+2),'loomP'+str(i+2),0,0,.001 if i==5 else -.001)
ns['emit']()
f=Path('mod/vehicles/barstow/stg400_installed.jbeam')
a=json.loads(f.read_text())
rows=a['stg400_installed']['flexbodies']
for key in ns['parts']:
 if not any(r[0]=='sg4_'+key for r in rows if isinstance(r,list)):rows.append(['sg4_'+key,['barstow_engine']])
f.write_text(json.dumps(a,indent=1),newline='\r\n')
for key in ('copper097','oilGold130'):
 assert 'stg_'+key in materials
paints={k.replace('stg_','sg4_'):json.loads(json.dumps(materials[k]).replace('stg_','sg4_')) for k in ['stg_copper097','stg_oilGold130']}
(f.parent/'trim150.materials.json').write_text(json.dumps(paints,indent=1))
