"""Wall clipboard. Blender 5.3, ../render143/runtime/python.exe scrap100.py
Clipboard: 9 x 12.5 in board, faces -X. The scrap pile is in scrap184.py."""
from pathlib import Path
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
# Clipboard, origin at its middle, front toward -X
wood='walnut'
block(wood,.004,0,0,.006,.25,.345,.002)
block('ivory',-.0002,.001,-.018,.0016,.215,.279)
block('ivory',-.0016,0,-.018,.0012,.216,.28)
block('faded',-.0026,0,.147,.0006,1e-3,1e-3)
for i,(z,w) in enumerate([(.082,.186),(.017,.186),(-.052,.186)]): block('ash',-.0025,0,z,.0004,w,.010)
import random
random.seed(3)
for z0,n in ((.069,4),(.004,4),(-.065,4)):
    for k in range(n):
        y=.088
        for _ in range(random.randint(2,4)):
            q=random.uniform(.016,.040);block('scuff',-.0025,y-q/2,z0-k*.0115,.0003,q,.0018);y-=q+.006
block('chrome',-.0045,0,.146,.005,.15,.030,.0015)
block('chrome',-.0055,0,.128,.006,.15,.010,.002)
rod('chrome',(-.0095,-.037,.147),(-.0095,.037,.147),.0055,18)
block('chrome',-.014,0,.163,.002,.055,.028,.001)
rod('zinc',(.0,0,.172),(.03,0,.186),.0022,8)
# pencil on a string
rod('paint2',(-.004,-.143,-.10),(-.004,-.143,.03),.0036,6)
rod('zinc',(-.004,-.143,.03),(-.004,-.143,.04),.0039,10)
rod('oxblood',(-.004,-.143,.04),(-.004,-.143,.049),.0036,10)
rod('oak',(-.004,-.143,-.112),(-.004,-.143,-.10),.002,6)
pts=[(-.009,-.07,.148),(-.007,-.105,.128),(-.006,-.130,.085),(-.005,-.143,.04)]
for a,b in zip(pts,pts[1:]): rod('ash',a,b,.0007,5)
save('clipboard100')
