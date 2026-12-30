"""Blender 5.3. From this directory run ../render143/runtime/python.exe bell142.py
then python nativeService230.py --mounts. Dimensions below are in mm.
"""
from pathlib import Path

# Reuse the shop's Blender bmesh tools and COLLADA material exporter.
tools = Path('battery120.py').read_text()
exec(tools[:tools.index('new={')] + tools[tools.index("source=Path('models.py')"):tools.index('def post(')])
Z = (0, 0, 0)
tools = Path('workshop140.py').read_text()
exec(tools[tools.index('def cyl('):tools.index('def screw(')]
     .replace('bevel(bm,w)','bevel(bm,w,1)').replace('bevel(bm,w,3)','bevel(bm,w,1)')
     .replace('else 32','else 16'))

# Broad arc with the three ears per side outboard of the clutch cone.
# The flange and its washers stay fixed as the bolt moves toward the viewer.
# The upper arc is behind the Barstow firewall. Wrap the gearbox's
# lower half and land the ears outside the tapered transmission case.
seats = [(202,-428), (175,-490), (110,-546)]
def flange():
    edge = [(0,-571),(64,-565),(117,-556),(158,-533),(193,-504),
            (215,-461),(220,-421),(207,-391),(184,-359),(168,-339),
            (148,-346),(154,-385),(145,-419),(129,-461),(92,-487),
            (42,-501),(0,-505)]
    plate('agedIron',edge+[(-x,z) for x,z in edge[-2:0:-1]],38,3,-337)
    for side in (-1,1):
        for x,z in seats:
            x *= side
            cyl('agedIron',25,(x,-338,z),(x,-380,z),s=18,w=1.8,n=12)
            cyl('steel807',17,(x,-379,z),(x,-386,z),w=.7,n=14)
            ring('phosphate',x,-388,z,5.8,14,4)
            cyl('agedIron',11,(x*.83,-347,z+16),(x,-369,z),s=8,w=0,n=8)
    emit('bell230')

def bolt():
    # Local +Z points aft after the workshop rotation. Keep a visible shank
    # in the washer even at the last captive stop (18 mm of travel).
    cyl('steel807',5,(0,0,-26),(0,0,1),n=12,w=0)
    cyl('nickel',11.7,(0,0,0),(0,0,3),w=.45,n=20)
    cyl('zinc',10.9,(0,0,2.7),(0,0,15),w=1.05,n=6)
    for i in range(3):
        a=2*pi*i/3
        cyl('nickel',.55,(3*cos(a),3*sin(a),15),(7*cos(a),7*sin(a),15),n=6,w=0)
    emit('bellBolt142')

if __name__=='__main__':
    flange()
    bolt()
