"""Workshop label artwork, signs and original club posters, one UV atlas."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import json,math
from random import Random
rng=Random(353)
out=Path('mod/art/shapes/shadetree_grant')
A=Image.new("RGB",(4096,4096),'#182229')
navy='#122533'; cream='#f9ecd0'; red='#c54a25'; blue='#336277'; gold='#f3b044'; sea='#80c4bc'
faces=[]
def label(t,box,col=cream,font="arialbd"):
 x,y,w,h=box
 f=ImageFont.truetype("C:/Windows/Fonts/"+font+".ttf",int(h))
 b=D.textbbox((0,0),t,font=f)
 fac=min(w/max(1,b[2]-b[0]),h/max(1,b[3]-b[1]))
 f=ImageFont.truetype("C:/Windows/Fonts/"+font+".ttf",max(6,int(h*fac)))
 b=D.textbbox((0,0),t,font=f)
 D.text((x+(w-b[2]-b[0])/2,y+(h-b[3]-b[1])/2),t,font=f,fill=col)
def paste(im,col,row,x,y,z,w,h,axis=0):
 u,v=int(col*1024),int(row*256)
 A.paste(im,(u,v))
 u0,u1=(u+3)/4096,(u+im.width-3)/4096
 v0,v1=1-(v+im.height-3)/4096,1-(v+3)/4096
 X,Y=[(1,0),(0,1),(0,-1),(-1,0)][axis]
 faces.append([((x+X*a*w,y+Y*a*w,z+b*h),(Y,-X,0),(u,v)) for a,b,u,v in [(-.5,-.5,u0,v0),(.5,-.5,u1,v0),(.5,.5,u1,v1),(-.5,.5,u0,v1)]])
def board(i,n,title,xyz,w,h,tone=red,axis=0):
 global D
 im=Image.new("RGB",(1024,256),navy);D=ImageDraw.Draw(im)
 D.rectangle((6,8,1017,247),outline='#a79a80',width=5)
 D.rectangle((19,21,194,235),tone)
 label(n,(39,41,137,166),cream,"impact")
 label(title,(215,39,755,169),cream,"impact")
 for x in (17,1007):
  for y in (17,239):D.ellipse((x-6,y-6,x+6,y+6),'#d0ccbb')
 paste(im,i%4,i//4,*xyz,w,h,axis)
 if i in [7,8]:
  x,y,z=xyz
  paste(im,i%4,i//4,x,y+.031,z,w,h,3)
board(8,'01','CHAIN HOIST',(2.73,3.875,1.61),.388,.101)
for k in range(4):
 im=Image.new('RGB',(1024,1536),cream);D=ImageDraw.Draw(im)
 D.rectangle((34,34,989,1501),fill=navy if k!=1 else red)
 D.rectangle((60,60,963,1475),outline=cream,width=4)
 label(['ALDER','353','SHADETREE','V I C ’ S'][k],(78,104,868,204),cream,'impact')
 label(['DRAGWAY   •   CALIFORNIA','V8    /    COMPETITION','MACHINE    &    SPEED','M O T O R    W O R K S'][k],(93,349,838,59),cream)
 for j,c in enumerate([red,gold,cream,blue]):
  y=775+j*102
  D.polygon([(62,y),(962,y-300),(962,y-201),(62,y+99)],fill=c)
 if k%2==0:
  D.ellipse((314,485,705,876),gold)
  for i in range(5):
   D.rectangle((320+i*4,720+i*27,700-i*4,729+i*27),navy)
  # Long hood, sloped roofline and polished deep-dish wheels.
  D.polygon([(91,948),(129,865),(284,825),(435,710),(628,716),(778,818),(934,877),(950,986),(908,1052),(103,1052)],fill=cream,outline=navy,width=13)
  D.polygon([(337,823),(455,736),(529,736),(529,823)],fill=navy)
  D.polygon([(548,736),(620,736),(746,823),(548,823)],fill=navy)
  D.rectangle((107,907,919,928),red)
  for x in (266,767):
   for r,c in [(112,navy),(68,cream),(56,blue),(32,navy),(16,cream)]:D.ellipse((x-r,1024-r,x+r,1024+r),c)
 else:
  for x,z in [(492,1055),(512,1042)]:
   c=navy if x==492 else cream
   D.polygon([(x-39,z),(x+39,z),(x+88,738),(x-88,738)],fill=c)
   D.ellipse((x-122,z-122,x+122,z+122),fill=c)
   D.rectangle((x-214,510,x+214,785),fill=c)
  D.ellipse((437,967,587,1117),navy)
  for y in (536,568,600,744):D.rectangle((291,y,734,y+13),navy)
  D.ellipse((454,626,570,732),navy);D.ellipse((471,642,553,712),gold)
 label(['FRIDAY NIGHTS','BUILT TO REV','RUN WHAT YOU BRUNG','REBUILD • REPAIR'][k],(97,1224,830,122),cream,"impact")
 label('W E S T   C O A S T    /    U S A',(105,1387,815,43),cream)
 for _ in range(10000):
  x,y=rng.randrange(1024),rng.randrange(1536)
  if rng.random()<.38:D.point((x,y),cream)
 x=-4.93 if k<2 else -1.83
# Service data sheets on the wall, away from moving parts.
for k,(title,lines) in enumerate([('TORQUE   /   353',[('MAIN CAPS','65 ft-lb'),('ROD CAPS','35 ft-lb'),('HEADS','65 ft-lb')]),('HEAD ORDER',[('LEFT','4  5  3  6  2  7  1  8'),('RIGHT','12  13  11  14  10  15  9  16'),('','CENTER OUT')])]):
 im=Image.new("RGB",(1024,768),cream);D=ImageDraw.Draw(im)
 D.rectangle((0,0,1024,156),red);label(title,(31,22,962,110),cream,"impact")
 for i,(a,b) in enumerate(lines):
  y=183+185*i
  D.line((29,y+168,995,y+168),fill=navy,width=3)
  label(a,(25,y+16,260 if k else 523,91),navy)
  label(b,(300 if k else 579,y+18,684 if k else 398,93),navy,"arialbd")
 paste(im,k,10,.265+1.235*k,7.122,1.317,.39,.292)
# Match each stock cap to the number shown on the work card.
for j in range(13):
 main=j<5
 n=j+1 if main else j-4
 x=2.52+.21*n if main else 3.61+.148*n
 im=Image.new("RGB",(256,128),blue if main else red);D=ImageDraw.Draw(im)
 D.rectangle((4,4,251,123),outline=cream,width=3)
 label(('M' if main else 'R')+str(n),(22,13,212,96),cream,'impact')
 paste(im,j/4,13,x,6.586,1.014,.11,.052)
for j in range(8):
 im=Image.new("RGB",(128,96),navy);D=ImageDraw.Draw(im)
 label(str(j+1),(19,6,90,83),cream,'impact')
 paste(im,j/8,14,1.01+j*.15,6.711,.974,.063,.047)
A.save(out/'shop140.color.png',optimize=True)
material='stg_shopprint140'
data={material:dict(name=material,mapTo=material,version=1.5,doubleSided=True,Stages=[dict(baseColorMap='/art/shapes/shadetree_grant/shop140.color.png',baseColorFactor=[1,1,1,1],roughnessFactor=.68,metallicFactor=.08),{},{},{}],**{'class':'Material'})}
(out/'paper140.main.materials.json').write_text(json.dumps(data,indent=1))
a=(out/'stg_sling140.dae').read_text()
prefix=a[:a.index('<library_effects>')]
src=''
for j,(name,keys) in enumerate([('pos','XYZ'),('norm','XYZ'),('tex','ST')]):
 array=[v for face in faces for pt in face for v in pt[j]]
 src+=f'<source id="{name}"><float_array id="{name}_arr" count="{len(array)}">'+' '.join(f'{v:.8g}' for v in array)+'</float_array><technique_common>'+f'<accessor source="#{name}_arr" count="{len(faces)*4}" stride="{len(keys)}">'+''.join(f'<param name="{k}" type="float"/>' for k in keys)+'</accessor></technique_common></source>'
idx=' '.join(str(i*4+j) for i in range(len(faces)) for j in (0,1,2,0,2,3))
s=prefix+f'<library_effects><effect id="print_fx"><profile_COMMON><technique sid="common"><lambert><diffuse><color>1 1 1 1</color></diffuse></lambert></technique></profile_COMMON></effect></library_effects><library_materials><material id="{material}_mat" name="{material}"><instance_effect url="#print_fx"/></material></library_materials><library_geometries><geometry id="art_mesh" name="stg_print140"><mesh>{src}<vertices id="v"><input semantic="POSITION" source="#pos"/></vertices><triangles material="{material}" count="{len(faces)*2}"><input semantic="VERTEX" source="#v" offset="0"/><input semantic="NORMAL" source="#norm" offset="0"/><input semantic="TEXCOORD" source="#tex" offset="0" set="0"/><p>{idx}</p></triangles></mesh></geometry></library_geometries><library_visual_scenes><visual_scene id="Scene"><node id="stg_print140" name="stg_print140" type="NODE"><instance_geometry url="#art_mesh"><bind_material><technique_common><instance_material symbol="{material}" target="#{material}_mat"/></technique_common></bind_material></instance_geometry></node></visual_scene></library_visual_scenes><scene><instance_visual_scene url="#Scene"/></scene></COLLADA>'
(out/'stg_print140.dae').write_text(s)

