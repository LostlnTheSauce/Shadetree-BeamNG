"""353 valvetrain seats. Regenerate from work/Shadetree with Python and NumPy.
Writes only the seat, guide and fitted pushrod meshes with existing materials.
Dimensions below in millimetres, origin on the bore axis at the seat face.

The lifter bore and pushrod guide stay put while the parts come and go, so an
empty seat reads as a dark hole inside a bright machined ring and the route
lifter -> guide -> rocker cup is one straight line along the bank.
"""
from pathlib import Path
import json
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
# Read only. New meshes must not change the shared material file.
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def B('):src.index('def hexhead')])

# Lathe profiles run outside-in so the bore walls face the axis and the
# floors face up. The lifter body is 11.0 mm radius, the pushrod 4.0 mm.
def seat():
    # Raised cast collar around the lifter bore, bright chamfer, oily bore.
    L('agedIron',0,0,[(16.5,-3.5),(16.5,0),(13.4,0)],24)
    L('nickel',0,0,[(13.4,0),(11.7,-1.7)],24)
    L('oil',0,0,[(11.7,-1.7),(11.7,-27),(0,-27)],24)

def guide():
    # Hardened guide plate on the head, chamfered slot, dark port below.
    L('zinc',0,0,[(9.5,-1.5),(9.5,1.4),(5.6,1.4)],20)
    L('nickel',0,0,[(5.6,1.4),(4.7,.4)],20)
    L('oil',0,0,[(4.7,.4),(4.7,-15),(0,-15)],16)

for label,fn in (('liftSeat150',seat),('rodGuide150',guide)):
    fn()
    save(label)

# Ball ends locate in the tappet cup and rocker arm.
L('nickel',0,0,[(0,-4),(3,-3),(4,0),(4,237.710691),(3,240.710691),(0,241.710691)],16)
save('push150')
