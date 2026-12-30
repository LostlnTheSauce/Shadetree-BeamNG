"""Build original two-tone paint masks using panel UV boundaries of the local Barstow. No source meshes or textures are exported."""
from pathlib import Path
import zipfile,xml.etree.ElementTree as E,numpy as np,json
from PIL import Image,ImageDraw,ImageFilter
z=zipfile.ZipFile('C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/content/vehicles/barstow.zip')
a=E.fromstring(z.read('vehicles/barstow/barstow.dae'))
out=Path('mod/vehicles/barstow')
pieces=[]
W,H=512,256
for part in ['hood','trunk','fender_L','fender_R','door_L','door_R']:
 t=a.find('.//{*}node[@name="barstow_'+part+'"]')
 x=a.find('.//{*}geometry[@id="'+t.find('{*}instance_geometry').get('url')[1:]+'"]')
 im=Image.new('L',(W,H))
 draw=ImageDraw.Draw(im)
 for tris in x.findall('.//{*}triangles'):
  ins=tris.findall('{*}input')
  uv=[i for i in ins if i.get('semantic')=='TEXCOORD' and i.get('set')=='1']
  if not uv:continue
  uv=uv[0]
  points=np.fromstring(x.find('.//{*}source[@id="'+uv.get('source')[1:]+'"]/{*}float_array').text,sep=' ').reshape(-1,2)
  idx=np.fromstring(tris.find('{*}p').text,sep=' ',dtype=int).reshape(-1,max(int(i.get("offset")) for i in ins)+1)[:,int(uv.get('offset'))]
  for face in points[idx].reshape(-1,3,2):
   if np.min(face)<=.0001 or np.max(face)>=1 or np.ptp(face,axis=0).max()>.31:continue
   draw.polygon([(round(xx*W),round((1-yy)*H)) for xx,yy in face],fill=255)
 print(part,im.getbbox());assert im.getbbox()
 pieces.append(np.array(im.filter(ImageFilter.MaxFilter(3)))>0)
parts={};mats={}
for mask in range(1,64):
 name=f'stg6match{mask}'
 filename=name+'.color.png'
 colors=np.zeros((H,W,3),dtype=np.uint8)
 colors[:,:,0]=255
 for i,piece in enumerate(pieces):
  if mask&(1<<i):colors[piece]=[0,255,0]
 Image.fromarray(colors).save(out/filename)
 parts[name]=dict(slotType="paint_design",information=dict(name="Shadetree • two-tone %02d"%mask,authors="Shadetree",value=0),globalSkin=name,hidden=True)
 mat="barstow.skin."+name
 base="/vehicles/barstow/"
 shared=dict(normalMap=base+"barstow_main_n.normal.png",ambientOcclusionMap=base+"barstow_main_ao.data.png",metallicFactor=1)
 mats[mat]={"class":"Material","name":mat,"mapTo":mat,"version":1.5,"materialTag0":"vehicle","dynamicCubemap":True,"activeLayers":2,"Stages":[dict(shared,baseColorMap=base+'barstow_main_b.color.png',metallicMap=base+'barstow_main_m.data.png',roughnessMap=base+'barstow_main_r.data.png'),dict(shared,colorPaletteMap=base+filename,colorPaletteMapUseUV=1,clearCoatFactor=1,clearCoatMap=base+"barstow_chrome_cc.data.png",opacityMap=base+"barstow_chrome_c.data.png",instanceDiffuse=True),{},{}]}
(out/"stg6match.jbeam").write_text(json.dumps(parts))
(out/"stg6match.materials.json").write_text(json.dumps(mats))

