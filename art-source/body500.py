"""Generate only fitment metadata. Read BeamNG's original files in place."""
import zipfile, re, json, sys
from pathlib import Path
from collections import defaultdict
import numpy as np

root=Path(sys.argv[1] if len(sys.argv)>1 else 'C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive')/'content/vehicles'
z,c=[zipfile.ZipFile(root/name) for name in ('barstow.zip','common.zip')]
sources={}
for archive,names in [(z,'barstow barstow_extraparts'),(c,'racinginterior/seats steeringwheels police_parts/police_parts shiftlight/shiftlight gps licenseplate licenseplates/driver_training/licenseplate-52-11 roofbar_loads/modular_roofbar towhitch/tow_hitch')]:
 for name in names.split():
  path=next(p for p in archive.namelist() if p.lower()=='vehicles/'+('common/' if archive==c else 'barstow/')+name+'.dae')
  sources[path]=archive.read(path).decode('utf-8-sig')
meshes={}
for path,a in sources.items():
 scene=a[a.index('<library_visual_scenes'):]
 for name in re.findall('<node [^>]*name="([^"]+)"',scene):
  meshes[name]=path

def vector(x,y,z): return dict(x=x,y=y,z=z)
def descriptor(name,**opts):
 return dict(mesh=name,path='/'+meshes[name],**opts)
def field(s,key):
 m=re.search('"'+key+r'"\s*:\s*(\{[^}]*\})',s)
 return json.loads(m.group(1)) if m else None
assemblies={}
def scan(a,restrict=None):
 parts=re.split(r'(?m)^\s*"([\w_]+)"\s*:\s*\{\s*"information"',a)
 for key,body in zip(parts[1::2],parts[2::2]):
  if restrict and key not in restrict: continue
  rows=[]
  block=re.search(r'"flexbodies"\s*:\s*\[(.*?)\n\s*\]',body,re.S)
  if block:
   for line in block.group(1).splitlines():
    m=re.match(r'\s*\["([^"]+)"\s*,?\s*\[',line)
    if not m:continue
    name=m[1]
    if name.endswith('_dmg'): continue
    if name not in meshes: print('unresolved',key,name);continue
    fields={k:field(line,k) for k in ('pos','rot','scale') if field(line,k)}
    if key=='gps': fields['pos']=vector(.04,-.34,.96)
    if key.startswith('tow_hitch_'):
     v=fields['pos'];v['y']+=2.44;v['z']+=.26
    if key=='barstow_towhitch':fields['pos']['z']-=.14
    if key=='barstow_lightbar' and name=='old_beacon_glass' and 'materialOverride' in line:
     fields['material']={'old_beacon_glass':'old_beacon_glass_b'}
    rows.append(descriptor(name,**fields))
  steer=re.search(r'\["steering",\s*"([^"]+)"',body)
  if steer and steer[1].startswith('barstow_'): rows=[descriptor(steer[1])]
  elif steer: rows=[descriptor(steer[1],pos=vector(.43,-.076,.78),rot=vector(-67,0,0))]
  if key=='barstow_sunvisors':
   for side,s in [('L',1),('R',-1)]:
    rows.append(descriptor('barstow_sunvisor_'+side,))
  if rows:assemblies[key]=rows
for n in 'bumper_F bumper_R doors fenders glass grille grille_alt hood innerfenders interior lettering licenseplate licenseplate_EU louvers mirrors police rollcage roofbars shiftlight spoiler steeringwheels taillights towhitch trunk tubularbumper_F wheeliebar'.split():
 scan(z.read('vehicles/barstow/barstow_'+n+'.jbeam').decode('utf-8-sig').replace('\r',''))
scan(c.read('vehicles/common/towhitch/towhitch_attachments.jbeam').decode('utf-8-sig').replace('\r',''))
scan(c.read('vehicles/common/gps.jbeam').decode('utf-8-sig').replace('\r',''),{'gps'})
for side,x in [('FL',.43),('FR',-.43)]:
 name='barstow_race_seat_'+side
 base=assemblies[name][0]
 for color in ['','_red','_green','_blue']:
  assemblies[name+color]=[base,descriptor('racing_seat',pos=vector(x,.34,.25),scale=vector(.95,.95,.95),material={'racingseat':'racing_seat'+color})]

def points(e):
 src=sources[e['path'][1:]]
 node=src[src.index('name="'+e['mesh']+'"',src.index('<library_visual_scenes')):]
 node=node[:node.index('</node>')]
 geom=re.search('<instance_geometry [^>]*url="#([^"]+)"',node)[1]
 mat=re.search('<matrix[^>]*>([^<]+)',node)
 m=np.fromstring(mat[1],sep=' ').reshape((4,4)) if mat else np.eye(4)
 unit=float(re.search('<unit [^>]*meter="([0-9.]+)"',src)[1])
 pol=src[src.index('<geometry id="'+geom+'"'):]
 raw=re.search('<float_array[^>]*>([^<]+)',pol)[1]
 pts=np.fromstring(raw,sep=' ').reshape((-1,3))
 pts=(pts@m[:3,:3].T+m[:3,3])*unit
 if 'scale' in e: pts*=list(e['scale'].values())
 if 'rot' in e:
  for i,xyz in enumerate('xyz'):
   a=np.deg2rad(e['rot'][xyz])
   co,si=np.cos(a),np.sin(a)
   j,k=(i+1)%3,(i+2)%3
   pts[:,[j,k]]=pts[:,[j,k]]@np.array([[co,si],[-si,co]])
 if 'pos' in e:pts+=list(e['pos'].values())
 return pts*[-1,-1,1]

def lua(v):
 if isinstance(v,dict): return '{'+','.join(k+'='+lua(x) for k,x in v.items())+'}'
 if isinstance(v,list):return '{'+','.join(lua(x) for x in v)+'}'
 if isinstance(v,float):return str(round(float(v),5))
 return json.dumps(v)
# Badges on fenders, grille and deck span the whole car when mounted.
# Lay them out as a set while carried so the player can see the crests.
for label in ('v8','tracksport','roadsport'):
 key='barstow_lettering_'+label
 rows=assemblies[key]; assemblies[key+'_mounted']=rows
 pieces=[]
 for i,e in enumerate(rows):
  a=points(e); x,y,z=(a.min(0)+a.max(0))/2
  pieces.append(dict(e,pos=vector(x+(i%2-.5)*.38,y,-z+(i//2)*.10)))
 assemblies[key]=pieces
bounds={}
for key,rows in sorted(assemblies.items()):
 pts=np.concatenate([points(e) for e in rows])
 lo,hi=pts.min(0),pts.max(0)
 bounds[key]=list((lo+hi)/2)+list(hi-lo)
 print(key,len(rows),np.round(bounds[key],3))
from io import StringIO
dest=Path('mod/lua/common/shadetreeBody500.lua')
with StringIO() as out:
 print('-- Generated by body500.py. References only. Centers and dimensions in workshop car space.',file=out)
 for name,table in [('assemblies',assemblies),('bounds',bounds)]:
  print('local '+name+'={',file=out)
  for key in sorted(table): print(' '+key+'='+lua(table[key])+',',file=out)
  print('}',file=out)
 print('return {assemblies=assemblies,bounds=bounds}',file=out)
 result=out.getvalue()
if '--check' in sys.argv:
 assert dest.read_text(encoding='utf-8')==result, 'Body index differs from installed archives'
else:
 dest.write_text(result,encoding='utf-8',newline='\n')

