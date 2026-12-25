"""Blender export of the twin work lamp with a fixed mast and tilting heads.
The grip, cooling fins and wire guards are from our original lamp13 jigs."""
from pathlib import Path
exec(Path("instruments092.py").read_text().split("# Remote starter")[0])
exec(Path('lamp13.py').read_text())
for movable in (False,True):
    shift=1.33 if movable else 0.
    def box(m,x,y,z,w,l,h):
        if (z>1.21 and abs(x)<.3 and abs(x) not in (.013,.307) and not (abs(y)<.0001 and w<.014 and abs(z-1.33)<.08))!=movable:return
        if m=="glass":return
        if m=="glow":m="ivory"
        if m=="ivory" and w>.2:m="zinc"
        block(m,x,y,z-shift,w,l,h,.004 if w>.22 and h>.15 and l>.05 else 0)
    def cyl(m,r,z,Z,x,y,n):
        if (z>1.21)!=movable:return
        disc(m,x,y,z-shift,Z-z,r,n)
    def pipe(m,pts,r,n):
        if len(pts)==4 and pts[-1][2]==.905:
            # Sealed axes route both drops through fixed brackets.
            end=.307 if pts[0][0]>0 else -.307
            pts=[(end,0,1.33),(end,.035,1.28),(end*.58,.05,1.17),pts[2],pts[3]]
            if movable:return
        elif (pts[0][2]>1.21)!=movable:return
        for a,b in zip(pts,pts[1:]):
            rod(m,(*a[:2],a[2]-shift),(*b[:2],b[2]-shift),r,n)
    build(box,cyl,lambda x:None,pipe)
    if not movable:
        for s in (-1,1):
            rod("zinc",(s*.286,0,1.33),(s*.317,0,1.33),.009,12)
            rod("epdm",(s*.311,0,1.33),(s*.324,0,1.33),.018,16,.002)
    save("lampHeads095" if movable else "lampMast095")
