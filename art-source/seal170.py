"""0.17.0 intake gasket. Rebuilds only stg_seal.dae.

The 0.11 gasket put its ports at y +-.103 / +-.171. The 0.11.0 intake castings
(intake1100.py) have their runner faces at +-.104 / +-.164, 35 x 41 mm, so the
rear runners landed on paper and the port faces cut into it. Ports now follow
the casting with a little clearance. Bolt holes stay on the workshop rail
bolts at +-.0685 / +-.2055. Outline, thickness and bead height are unchanged,
so the intake still seats 0.5 mm above the gasket at z -.112.
"""
from pathlib import Path
src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
a=src[:src.index("box('alloy',0,0,0,.205")]
a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
exec(a)
PORTS=(-.164,-.104,.104,.164)
BOLTS=(-.2055,-.0685,.0685,.2055)
PORT,BOLT,HALF=.0215,.007,.23

def build():
    # Side strips beside the port faces with a raised sealing bead.
    # The port faces sit 1 mm inboard at x +-.149, so the strips clear +-.0185.
    for x in (-.022,.022):
        box('paper',x,0,0,.006,2*HALF,.003)
        box('blue',x,0,.003,.003,2*HALF,.0005)
    # Centre web between openings, with lugs around each bolt hole.
    cuts=sorted([(y,PORT) for y in PORTS]+[(y,BOLT) for y in BOLTS])
    edge=-HALF
    for y,r in cuts+[(HALF,0)]:
        box('paper',0,(edge+y-r)/2,0,.038,y-r-edge,.003)
        if r==BOLT:
            for x in (-.0125,.0125):box('paper',x,y,0,.011,.014,.003)
        edge=y+r
    save('seal')

if __name__=="__main__":build()
