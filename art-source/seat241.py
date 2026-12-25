"""Fitted 353 intake skirts, dimensions from the carb pad in mm.
Keep the runner castings above the pushrods. Avoid a solid block in the valley.
"""
from pathlib import Path
import json, math
exec(Path('art120.py').read_text().split("cast('steel807',-57")[0])
# The installed head mating plane is |X|-Z=229.093. The compressed gasket
# moves its top about 2.1 mm along this diagonal. The first step covers the
# oil splash rail, while runner lands reach down to the paired ports only.
def bridge(mat,profile,y0,y1):
    # Extrude a convex cross section, counterclockwise in the XZ plane.
    def p(i,y):
        x,z=profile[i]
        return np.array((x,y,z))*.001
    for i in range(len(profile)):
        j=(i+1)%len(profile)
        tri(mat,p(i,y0),p(i,y1),p(j,y0))
        tri(mat,p(j,y0),p(i,y1),p(j,y1))
    for i in range(1,len(profile)-1):
        tri(mat,p(0,y0),p(i,y0),p(i+1,y0))
        tri(mat,p(0,y1),p(i+1,y1),p(i,y1))

for key,metal in [('iron','iron111'),('dual','aluminium111')]:
    bridge(metal,[(-97,-118),(97,-118),(119,-107),(-119,-107)],-237,237)
    for sign in [-1,1]:
        for side in [-1,1]:
            for lo,hi,low in [(0,18,108),(18,80,123),(80,189,101),(189,232,124),(232,278,101),(278,296,124)]:
                top=-85 if hi>232 else -88
                xz=[(low-15,low-227),(low,low-227),(top+227,top),(top+211,top)]
                # Smooth the seal across adjacent casting features.
                a,b=sorted((sign*lo,sign*hi))
                bridge(metal,[(side*x,z) for x,z in xz[::side]],a,b)
        a,b=sorted((sign*232,sign*296))
        bridge(metal,[(-100,-124),(100,-124),(133,-94),(127,-84),(-127,-84),(-133,-94)],a,b)
        cast(metal,0,sign*289,-149,185,17,39,4)
        cast('epdm',0,sign*289,-151,188,16,2.2,1)
        cast(metal,0,sign*264,-141,59,56,35,8)
    cast(metal,0,-295,-149,102,63,47,9)
    C(metal,36,-154,-119,0,-315,32)
    C('steel807',27,-120,-117,0,-315,24)
    C('phosphate',17,-117,-116,0,-315)
    save('seat150'+key)
# Apply the workshop intake meshes to the corresponding drive copies only.
source=Path('native155.py').read_text()
bake={}
exec(source[:source.index("add('dist'")],bake)
for name in ('iron','dual','ironBright','dualBright'):
    bake['add'](name,'web155'+name[:4])
bake['ns']['emit']()


