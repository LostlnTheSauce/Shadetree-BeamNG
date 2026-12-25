"""Oil and coolant checks. Millimeters in workshop space, Z up."""
from pathlib import Path
import json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
file = out/'main.materials.json'
materials=json.loads(file.read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')].replace('i+sign','i-sign'))
def B(k,*a):box(k,*[x*.001 for x in a])
gold='oilGold130'
key='stg_'+gold
materials[key]={'name':key,'mapTo':key,'class':'Material','version':1.5,'Stages':[{
 'baseColorFactor':[1.0,.58,.006,1],'metallicFactor':.06,'roughnessFactor':.34,
 'emissive':True,'emissiveFactor':[.125,.055,.002]}, {}, {}, {}]}
file.write_text(json.dumps(materials,indent=2))
# Existing oil filter adapter, routed tube outside valve cover, bright steel mouth.
src=Path('front1100.py').read_text()
exec(src[src.index("# A solid filter adapter"):src.index("# Fixed dipstick guide")])
T('steel807',5.8,[(-391,331,-61),(-391,331,-218),(-363,276,-292),(-275,200,-322),(-270,200,-348),
    (-228,203,-394),(-185,207,-427),(-145,207,-445)],14,2)
L('steel807',-391,331,[(0,-75),(8,-75),(8,-62),(10,-60),(10,-56),(0,-56)],20)
C('epdm',7,-56,-55,-391,331)
cast('agedIron',-152,207,-464,70,42,45,9)
pin('steel807',10,(-163,207,-435),(-182,207,-426),16)
T('phosphate',4,[(-274,200,-320),(-252,199,-323),(-191,199,-340),(-146,199,-345)],10,1)
C('zinc',7,-329,-314,-275,200,12)
save('m4tube130')
# Ring faces the near fender and tilts 22 deg upward. Blade stays guided during check.
B('steel807',0,0,-143,2.5,8,145)
L('epdm',0,0,[(0,-4),(10,-4),(10,4),(8,7),(0,7)],18)
L(gold,0,0,[(0,3),(12,3),(12,7),(10,9),(8,14),(0,14)],20)
tilt=22*pi/180
T(gold,6.5,[(24*sin(tilt)*(1+sin(a)),25*cos(a),9+24*cos(tilt)*(1+sin(a))) for a in np.linspace(0,2*pi,41)],14)
save('m4ring130')
# Grip sleeves with embossed oil-can and coolant emblems over the factory caps.
L('epdm',0,0,[(0,5),(25,5),(26,7),(26,21),(24,23),(0,23)],32)
ring(gold,.019,.0262,.016,.020,32)
for a in around(16):
    C('phosphate',2,7,16,25*cos(a),25*sin(a),8)
C(gold,20,22,24,0,0,32)
B('epdm',-3,-2,24,16,11,1)
for path in [[(-9,3,25),(-15,6,25),(-15,0,25),(-9,-4,25)],
             [(4,-3,25),(12,4,25),(16,3,25)],[(4,1,25),(12,4,25)],
             [(-3,1,25),(-3,8,25)],[(-9,9,25),(2,9,25)]]:
    T('epdm',1.2,path,8)
C('epdm',2,24,25,15,-2,10)
save('m4oilCap130')
L('steel807',0,0,[(0,-17),(27,-17),(28,-10),(28,2),(24,4),(0,4)],32)
for i in (-1,1):
    cast('zinc',i*26,0,-14,22,23,16,4)
C('blue',23,3,5,0,0,32)
for y in (-11,-5):
    T('ivory',1,[(-15+i*3,y+sin(i*pi/2)*1.7,5.3) for i in range(11)],8)
C('ivory',4,5,6,0,1)
T('ivory',1.4,[(0,3,5.4),(0,16,5.4)],8)
for y in (7,11,15):
    B('ivory',4,y,5,5,1.6,1.3)
save('m4waterCap130')
# Color-coded jugs. Sculpted shoulders, grip, stamped label and visible side graduation.
glyphs={'O':['111','101','101','101','111'],'I':['111','010','010','010','111'],
'L':['100','100','100','100','111'],'C':['111','100','100','100','111'],
'A':['010','101','111','101','101'],'N':['101','111','111','111','101'],
'T':['111','010','010','010','010']}
for name,ink,color,title in [('oilJug130',gold,'epdm','OIL'),('coolantJug130','ivory','blue','COOLANT')]:
    cast(color,0,0,0,160,110,184,13)
    for i in range(7):
        cast(color,-i*3,0,181+i*4,158-6*i,108-i*5,5,14)
    T(color,12,[(0,0,205),(0,0,249),(12,0,260),(64,0,260),(68,0,251),(68,0,177)],14,2)
    C('epdm',22,207,240,-52,0,24)
    L(ink,-52,0,[(0,237),(27,237),(27,261),(25,264),(0,264)],24)
    for a in around(20):C(ink,1.45,238,261,-52+27*cos(a),27*sin(a),6)
    for side in [-1,1]:
        B('ivory',0,55*side,32,127,2.8,118)
        B('phosphate',0,56*side,39,121,3,95)
        B(ink,0,57*side,42,122,3,10)
        B('ember' if name.startswith('oil') else 'teal807',0,57*side,114,122,3,18)
        w=104/(len(title)*4-1)
        for i,s in enumerate(title):
            for j,row in enumerate(glyphs[s]):
                for n,b in enumerate(row):
                    if b=='1':B(ink,side*(52-w*(4*i+n+.5)),58*side,64+(4-j)*7,w+.01,3,7.05)
        for j in range(7):B('alloy',80*side,0,36+j*18,2,19 if j%2 else 32,3)
    save('m4'+name)

