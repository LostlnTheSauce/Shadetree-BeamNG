"""Loose roller rocker: anodized forged body, needle trunnion, steel roller tip, adjuster and poly lock.
Only the boxed and carried part. Rockers on the engine use hardware1100.py. Same origin and size as before.
../render143/runtime/python.exe rocker185.py"""
from pathlib import Path
exec(Path('kit160.py').read_text(encoding='utf8'))
YV=V((0,1,0))
def rocker():
    side=[(-52,1),(-50,-5),(-38,-6),(-16,-8.5),(-9,-10),(9,-10),(17,-7),(34,-3.5),(37,2),(37,10),(33,14),(17,15.5),(10,17),(-10,17),(-20,13),(-38,10),(-49,10),(-52,7)]
    def body():
        prism('blue',side,-10.5,10.5,'y');pin('blue',(0,-14,3.5),(0,14,3.5),12.5,40)
        for y in(-8.6,8.6):prism('blue',[(30,-3),(40,-2.5),(48,2),(49.5,7),(47,12.5),(40,14),(30,14)],y-2.4,y+2.4,'y')
        pin('blue',(-45,0,-5),(-45,0,11),8.6,32)
    def cut():
        prism('x',[(27,-20),(27,30),(60,30),(60,-20)],-6.2,6.2,'y')
        # Window for the stud, milled pockets in the flanks
        prism('x',[(-8,-7.2),(8,-7.2),(8,7.2),(-8,7.2)],-30,30,'z')
        for y in(-13,7.4):prism('x',[(-36,-1.5),(-17,-3.5),(-15,8),(-36,6)],y,y+5.6,'y')
        pin('x',(0,-20,3.5),(0,20,3.5),8.2,32);pin('x',(-45,0,-20),(-45,0,30),4.2,24)
    casting('blue',body,cut,voxel=.45,soft=4,tris=9000)
    # Trunnion with its clips
    pin('steel807',(0,-13.6,3.5),(0,13.6,3.5),8.1,36)
    for y in(-14.3,14.3):ring('phosphate',(0,y,3.5),YV,.8,9.6,6.2,32);pin('chrome',(0,y*.93,3.5),(0,y*1.0,3.5),4.6,24)
    # Roller and axle
    turn('chrome',(43,0,5.4),[(-5.6,7.4),(-5,8),(5,8),(5.6,7.4)],YV,40)
    pin('steel807',(43,-11.6,5.4),(43,11.6,5.4),2.7,20)
    for y in(-11.4,11.4):ring('zinc',(43,y,5.4),YV,.5,3.6,2.6,20)
    # Poly lock on the stud
    pin('phosphate',(0,0,-3),(0,0,11.6),6.4,32);turn('zinc',(0,0,12),[(0,8.4),(1.6,8.4)],Z,36)
    turn('phosphate',(0,0,13.4),[(0,8.6),(5,8.6),(6,7.9)],Z,6);turn('dark',(0,0,19.2),[(0,3.4),(.5,3.4)],Z,6)
    # Pushrod adjuster with a jam nut
    pin('steel807',(-45,0,-7),(-45,0,17.6),4,24);ball((-45,0,-7),4.2,'steel807',12)
    turn('phosphate',(-45,0,11.2),[(0,7.6),(4.6,7.6),(5.4,7)],Z,6);turn('dark',(-45,0,17.4),[(0,2),(.5,2)],Z,6)
rocker();export('rocker',False,True)
