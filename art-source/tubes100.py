"""Three hanging twin-tube shop lights to match the pair over the car.
Blender 5.3: ../render143/runtime/python.exe tubes100.py"""
from pathlib import Path
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
spots=[(-4.30,-1.55),(5.05,-.55),(-4.30,2.60)]
for x,y in spots:
    block('ivory',x,y,3.335,.24,1.34,.05,.006)
    for s in (-1,1):
        block('ivory',x+s*.115,y,3.305,.012,1.34,.07,.003)
        block('zinc',x,y+s*.672,3.315,.235,.012,.085,.003)
        rod('zinc',(x,y+s*.50,3.36),(x,y+s*.50,4.35),.004,6)
        for h in (-.05,.05): block('dark',x+h,y+s*.645,3.295,.034,.03,.034,.003)
    rod('epdm',(x+.03,y+.42,3.36),(x+.03,y+.42,4.35),.005,6)
save('tubes100')
for x,y in spots:
    for h in (-.05,.05): rod('glow',(x+h,y-.63,3.292),(x+h,y+.63,3.292),.013,10)
save('strips100')
