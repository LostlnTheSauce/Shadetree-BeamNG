"""Low setting for the 095 tripod. ../render143/runtime/python.exe light1500.py
Uses the original tripod feet, plug and yoke jigs at their actual size.
"""
from pathlib import Path
from math import radians
exec(Path("instruments092.py").read_text().split("# Remote starter")[0])
exec(Path("lamp13.py").read_text())
pivot=.45
def box(m,x,y,z,w,l,h):
    # The pivot arms and tee move down as a unit.
    if z>1.16 and (abs(x) in (.013,.307) or z==1.19):
        block(m,x,y,z-.88,w,l,h)
    elif z<.05:
        block(m,x,y,z,w,l,h)
def cyl(m,r,z,Z,x,y,n):
    if z<.06:disc(m,x,y,z,Z-z,r,n)
    if z==1.165:disc(m,x,y,z-.88,Z-z,r,n)
def pipe(m,pts,r,n):
    if pts[0][2]==1.19:
        a,b=pts
        rod(m,(*a[:2],a[2]-.88),(*b[:2],b[2]-.88),r,n)
    if pts[0][2]==.815:
        p=[(0,.054,.175),(.022,.068,.112),(.03,.087,.047),*pts[3:]]
        for a,b in zip(p,p[1:]):rod(m,a,b,r,n)
build(box,cyl,lambda x:None,pipe)
# Each full-size rubber foot carries a telescoping leg with a sleeve,
# positive stop, pivot tabs, and a folding spreader bar.
for angle in (90,210,330):
    a=radians(angle); u=V((cos(a),sin(a),0));v=V((-sin(a),cos(a),0))
    A=u*.032+V((0,0,.168));B=u*.33+V((0,0,.038))
    rod("steel807",A,A.lerp(B,.62),.016)
    rod("zinc",A.lerp(B,.62),B,.012)
    rod("epdm",A.lerp(B,.56),A.lerp(B,.64),.019,16,.002)
    rod("brass",A.lerp(B,.57),A.lerp(B,.58),.0195)
    rod("steel807",u*.021+V((0,0,.079)),A.lerp(B,.51),.006)
    block("phosphate",A.x,A.y,A.z,.038,.034,.037,.004,a)
    rod("zinc",A-v*.023,A+v*.023,.008,10)
for z,h,r,m in [(.055,.16,.022,"chrome"),(.065,.023,.03,"dark"),(.144,.049,.035,"dark"),
                (.196,.022,.027,"satin111"),(.217,.034,.032,"phosphate"),(.251,.052,.016,"chrome")]:
    disc(m,0,0,z,h,r,18,.001)
rod("steel807",(0,-.026,.234),(0,-.067,.234),.008)
block("red",0,-.068,.234,.071,.022,.032,.005)
rod("dichromate",(0,-.077,.234),(0,-.083,.234),.008,6)
block("dark",0,.054,.207,.08,.04,.078,.004)
block("paper",0,.075,.194,.051,.002,.019)
block("red",0,.077,.223,.018,.012,.024,.002)
for s in (-1,1):
    rod("zinc",(s*.286,0,pivot),(s*.317,0,pivot),.009,12)
    rod("epdm",(s*.311,0,pivot),(s*.324,0,pivot),.018,16,.002)
    disc("brass",s*.027,.054,.245,.011,.006,10)
    p=[(s*.307,0,pivot),(s*.307,.068,.417),(s*.227,.102,.324),
       (s*.115,.109,.269),(s*.052,.084,.281),(s*.027,.054,.253)]
    for a,b in zip(p,p[1:]):rod("rubber",a,b,.006,8)
save("lampLow1500")
