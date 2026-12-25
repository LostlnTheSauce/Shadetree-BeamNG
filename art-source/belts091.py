"""Blender 5.3. Worn rubber along the exposed lands of the inner V."""
from pathlib import Path
exec(Path("bayEngine090.py").read_text().split("# The original loom")[0])
# Measured across the 10-sided, 5.5 mm radius rubber band, local y = .040.
# Vary the exposed fabric and fracture length on both straight runs.
def chip(sign, y, z, dz, length, shade, skew):
    corners=[]
    for dy,d in ((-.5,0),(-.2,.24),(.1,-.15),(.5,.12)):
        v=dy*length
        x=sign*(.072+(.0055**2-v*v)**.5+.00049)
        h=z+v*skew+dz*d
        corners.extend([(x,y+v,h),(x,y+v,h+dz)])
    quads=[(i,i+2,i+3,i+1) for i in (0,2,4)]
    bake(corners,[q if sign>0 else q[::-1] for q in quads],shade)
for s in (-1,1):
    for j in range(8):
        z=-.014-j*.018+.005*cos(j*2.8)
        width=.007+.002*sin(2*j)
        slope=.37*cos(3*j)
        chip(s,.040,z,.0016,width,'ash',slope)
        chip(s,.040,z+.0017,.0012,width,'oil',slope)
save('wear513PumpBelt')
