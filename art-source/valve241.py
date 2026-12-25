"""353 valvetrain, millimetres. Run after train10.py and valve150.py.

The block carries +/-45 degree tappet bores. The separate sleeves in the
heads are offset across the arc swept by the pushrods. See service.lua.
"""
import json
from pathlib import Path

exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())


def spin(material, profile, n=24):
    lathe(material,[(r*.001,z*.001) for r,z in profile],count=n)


# Inside the block boss. The dark wall ends at the cam tunnel, with no cap
# to intersect the tappet. A narrow silver chamfer distinguishes empty bores.
spin('agedIron',[(16.5,-3.5),(16.5,-.7),(15.8,0),(13.1,0)])
spin('nickel',[(13.1,0),(11.7,-1.4)])
spin('oil',[(11.7,-1.4),(11.7,-27),(12.1,-27)])
save('liftSeat150')

# The 8 mm radius bores lie obliquely through the machined intake face.
# A 7.3 mm inner radius clears a 4 mm shaft throughout the rocker sweep.
spin('steel807',[(7.3,-10),(7.9,-10),(7.9,0),(9.5,0),(9.5,.9)])
spin('nickel',[(9.5,.9),(9,1.4),(7.95,1.4),(7.3,.75)])
spin('oil',[(7.3,.75),(7.3,-10)])
save('rodGuide150')

# Hydraulic tappet with a recessed plunger, oil band and snap ring.
# The 17 mm cam base radius plus this body puts the socket at 70 mm.
spin('steel807',[(0,0),(10.35,0),(11,.65),(11,24),(10.25,24.75)])
spin('phosphate',[(10.25,24.75),(10.25,32.25)])
spin('steel807',[(10.25,32.25),(11,33),(11,51.5),(10.5,52)])
spin('nickel',[(10.5,52),(9.1,52),(8.8,51.7)])
spin('oil',[(8.8,51.7),(8.8,50.6),(7,50.6),(7,52.2)])
spin('zinc',[(7,52.2),(6.2,53),(4.35,53),(3.7,52.35)])
spin('phosphate',[(3.7,52.35),(3.1,50.5),(1.75,49.2),(0,49)])
save('lifter')

# A drawn steel tube with polished ends. The two ball centres are the
# tappet cup and rocker socket at rest, never the pushrod guide itself.
length=216.414408
spin('nickel',[(0,-4),(2.83,-2.83),(4,0),(4,1.3),(3.4,2),(3.4,5),(4,6)],16)
spin('steel807',[(4,6),(4,length-6)],16)
spin('nickel',[(4,length-6),(3.4,length-5),(3.4,length-2),(4,length-1.3),
               (4,length),(2.83,length+2.83),(0,length+4)],16)
save('push150')
