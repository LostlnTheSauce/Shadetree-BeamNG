"""Clean 353 valve covers. No displacement plates. Z up. Units mm."""
from pathlib import Path
import math,json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')])
src=Path('intake1100.py').read_text()
exec(src[src.index('def loop('):src.index('def runner(')])
def build(style,c,key):
    h=[0,97,99,99,124][style]
    m='chrome' if style==3 else c
    # Rolled lower lip, radiused corners, pressed longitudinal ribs.
    casting('epdm',0,0,141,592,-5,1,18,1)
    casting(m,0,0,143,597,0,8,19,2)
    last=None
    for a,b,z,r in [(67,293,6,22),(66,290,13,24),(64,288,h-23,24),
       (63,287,h-15,23),(60,284,h-8,21),(55,279,h-3,19),(48,272,h,16)]:
        p=loop(0,0,z,2*a,2*b,r,8)
        if last:band(m,last,p)
        last=p
    cap(m,last)
    for s in [-1,1]:
        T(m,3,[(s*37,-250,h-2),(s*37,-225,h),(s*37,220,h),(s*37,250,h-2)],10,1)
        for j in [-1,1]:
            x=s*(52 if style in (1,4) else 55)
            y=j*145
            L(m,x,y,[(0,h-17),(13,h-17),(13,h-8),(12,h),(10,h+2),(0,h+2)],18)
            L('steel807',x,y,[(0,h+2),(9,h+2),(8,h+3),(0,h+3)],16)
    if style in (2,4):
        for i in range(-3,4):
            casting('alloy',i*9,0,5,365,h-.5,h+6,2,1)
    # Rubber grommets and rolled, unlabelled caps.
    for sign in (-1,1):
        y=sign*216
        L('epdm',0,y,[(0,h),(26,h),(26,h+3),(23,h+6),(0,h+6)],32)
        if sign==1:
            L('steel807',0,y,[(0,h+4),(20,h+4),(22,h+12),(30,h+14),(30,h+28),(28,h+31),(21,h+33),(0,h+33)],36)
            L('nickel',0,y,[(30,h+14),(31,h+15),(31,h+17),(30,h+18)],36)
            for j in range(18):
                a=j*pi/9;C('phosphate',1.35,h+32,h+33,22*cos(a),y+22*sin(a),8)
        else:
            L('phosphate',0,y,[(0,h+6),(22,h+6),(23,h+11),(21,h+15),(0,h+15)],24)
            casting('steel807',0,y,10,38,h+14,h+21,4,2)
    save(key)
build(2,'oxblood','cover')
for style,prefix in enumerate(('S1','','Chrome','S4'),1):
    for i in range(1,2 if style==3 else 7):
        k='cover'+prefix+('' if style==3 else 'P'+str(i))
        build(style,'paint'+str(i),k)
        # Legacy users of the opposite-bank asset also get an unmarked shell.
        build(style,'paint'+str(i),k+'Opp')

