"""License plates that lie loose, hang on the shelf or were just fitted, plus the
other paints a lifted body part needs (tests/body186.py, stgStill186.lua).
The game draws a car's own plate per vehicle, so a loose one had no texture.
Invented design and numbers.      python plate186.py      safe to run again"""
import json
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
A=Path('mod/art/shapes/shadetree_grant');P='/art/shapes/shadetree_grant/'
font=lambda n,s:ImageFont.truetype('C:/Windows/Fonts/'+n,s)
def fit(d,text,name,box,fill,stretch=1):
    """Text filled into a box, so it reads the same at any plate size."""
    x,y,w,h=box;f=font(name,400);a=d.textbbox((0,0),text,font=f)
    im=Image.new('L',(a[2]-a[0],a[3]-a[1]),0);ImageDraw.Draw(im).text((-a[0],-a[1]),text,font=f,fill=255)
    d._image.paste(fill,(x,y),im.resize((w,h),Image.LANCZOS))
def us():
    im=Image.new('RGB',(1024,512),(226,221,204));d=ImageDraw.Draw(im)
    d.rounded_rectangle((12,12,1011,499),34,outline=(28,58,92),width=9)
    d.rectangle((250,64,774,112),fill=(28,58,92))
    fit(d,'BACK ROAD COUNTY','bahnschrift.ttf',(278,74,468,28),(226,221,204))
    fit(d,'BLT 430','impact.ttf',(92,144,840,256),(28,58,92))
    fit(d,'BUILT AT HOME','bahnschrift.ttf',(340,430,344,34),(150,52,38))
    for x in(212,812):d.rounded_rectangle((x-30,76,x+30,100),12,fill=(70,68,62))
    im.save(A/'plate186us.color.png')
def eu():
    im=Image.new('RGB',(2048,512),(236,236,230));d=ImageDraw.Draw(im)
    d.rounded_rectangle((10,14,2037,497),40,outline=(22,22,22),width=12)
    fit(d,'BLT  430 V','bahnschrift.ttf',(300,104,1448,304),(22,22,22))
    for x in(236,1812):d.rounded_rectangle((x-26,120,x+26,160),16,fill=(70,68,62))
    im.save(A/'plate186eu.color.png')
us();eu()
def m(name,stage,**k):
    return {'name':name,'mapTo':name,'class':'Material','version':1.5,**k,'Stages':[stage,{},{},{}]}
G='/vehicles/barstow/barstow_'
rows=[
 m('stg_plate186',dict(baseColorMap=P+'plate186us.color.png',roughnessFactor=.42,metallicFactor=.1)),
 m('stg_plateEU186',dict(baseColorMap=P+'plate186eu.color.png',roughnessFactor=.42,metallicFactor=.1)),
 # Hardboard behind the door trim.
 m('stg_board186',dict(baseColorFactor=[.30,.19,.105,1],roughnessFactor=.93,metallicFactor=0)),
 # A mirror off the car has no camera behind it.
 m('stg_mirror186',dict(baseColorFactor=[.72,.75,.78,1],roughnessFactor=.06,metallicFactor=1),dynamicCubemap=True),
 # The game's own dash and badge paints, drawn from both sides.
 m('stg_dash186',dict(baseColorMap=G+'interior_b.color.png',ambientOcclusionMap=G+'interior_ao.data.png',metallicFactor=1,metallicMap=G+'interior_m.data.png',
   normalMap=G+'interior_nm.normal.png',roughnessMap=G+'interior_r.data.png'),doubleSided=True,dynamicCubemap=True),
 m('stg_badge186',dict(baseColorMap=G+'lettering_b.color.png',metallicFactor=1,metallicMap=G+'lettering_m.data.png',normalMap=G+'lettering_n.normal.png',
   opacityMap=G+'lettering_o.data.png',roughnessFactor=.062),doubleSided=True,alphaTest=True,alphaRef=88,dynamicCubemap=True),
 # Bare tube of the cage and brace, open at the feet.
 m('stg_tube186',dict(baseColorFactor=[.86,.87,.88,1],roughnessFactor=.3,metallicFactor=1),doubleSided=True,dynamicCubemap=True),
]
(A/'body186.main.materials.json').write_text(json.dumps({r['name']:r for r in rows},indent=1)+'\n',encoding='utf8')
print('PASS plates and',len(rows),'paints')
