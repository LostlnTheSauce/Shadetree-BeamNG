"""353 cast iron and aluminium intake families. XYZ in mm, +Y toward radiator.
Reference photos and design choices in docs/Mechanic1100.md. Original geometry.
"""
from pathlib import Path
import json,math
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def C('):src.index('def hexhead')])
def loop(x,y,z,w,h,r,n=5):
    return [np.array((x+sx*(w*.5-r)+r*cos(t),y+sy*(h*.5-r)+r*sin(t),z))*.001
        for j,(sx,sy) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1)))
        for t in np.linspace(j*pi/2,(j+1)*pi/2,n)]
def band(k,a,b):
    assert len(a)==len(b)
    for i in range(len(a)):
        tri(k,a[i-1],a[i],b[i])
        tri(k,a[i-1],b[i],b[i-1])
def cap(k,v):
    for i in range(2,len(v)):tri(k,v[0],v[i-1],v[i])
def casting(k,x,y,w,h,z,top,r,bevel=2):
    a=loop(x,y,z,w,h,r)
    b=loop(x,y,top-bevel,w,h,r)
    c=loop(x,y,top,w-2*bevel,h-2*bevel,r-bevel)
    cap(k,a[::-1]);band(k,a,b);band(k,b,c);cap(k,c)
def runner(k,s,y,high):
    # The increasing section normal follows the centre of the runner to the bank.
    pts=curve([(s*35,y*.29,61),(s*74,y*.52,73 if high else 57),
         (s*99,y*.8,62 if high else 50),(s*126,y,38),(s*143,y,14)],2)
    last=None
    for i,v in enumerate(pts):
        slope=pts[min(len(pts)-1,i+1)]-pts[max(0,i-1)]
        f=slope/np.linalg.norm(slope)
        w=np.cross([0,0,1],f);w/=np.linalg.norm(w)
        up=np.cross(f,w)
        ring=[v*.001+w*p[0]+up*p[1] for p in loop(0,0,0,46-i*.5,39,14,4)]
        if last is None:cap(k,ring[::-1])
        else:band(k,last,ring)
        last=ring
    cap(k,last)
def socket(k,x,y,r,z,t):
    L(k,x,y,[(r+3,z),(r+3,t-1),(r+2,t),(r,t),(r-1,t-1),(r-1,z)])
    C('epdm',r-1,z,z+1,x,y)
def build(name,dual,bright):
    k='alloy' if bright or dual else 'agedIron'
    face='chrome' if bright else 'zinc' if dual else 'steel807'
    # Lifter valley floor, end seals and coolant passages
    casting(k,0,0,274,453,0,10,28)
    casting(k,0,1,163,176,8,83,36,7)
    for end in (-1,1):
        casting(k,0,end*219,277,34,-3,23,10,4)
        for s in (-1,1):
            T(k,5,[(s*21,191*end,12),(s*82,201*end,12),(s*117,216*end,19)],10,1)
    for s in (-1,1):
        casting(k,s*149,0,52,470,0,18,12,3)
        for i,y in enumerate((-205.5,-68.5,68.5,205.5)):
            x=s*150
            L(k,x,y,[(20,15),(18,20),(16,23),(14,24),(6,24),(6,14)])
            L(face,x,y,[(14,23),(14,24),(6,24),(6,23)])
            for sign in [-1,1]:
                T(k,2.8,[(x,sign*24+y,16),(x,sign*12+y,20)],8)
        for i,y in enumerate((-164,-104,104,164)):
            runner(k,s,y,dual and (i+(s>0))%2)
            casting(k,s*143,y,48,50,8,30,11,5)
            casting('phosphate',s*149,y,35,41,-1,0,8,.4)
        T(k,10,[(s*135,0,10),(s*84,0,35),(s*50,0,55)],12,1)
        for y in (-89,89):
            L(k,s*83,y,[(0,63),(12,68),(14,84),(16,94),(0,95)])
            T(k,5,[(s*48,y*.64,58),(s*83,y,73),(s*83,y,91)],10)
    # Four rounded ears, machined carb pad and recessed round or divided plenum.
    for s in (-1,1):
        casting(k,s*72,0,47,202,82,105,13,3)
        for y in (-89,89):
            socket(face,s*83,y,5.3,102,108)
        x=s*47
        a=loop(x,0,79,94,157,18,8)
        b=loop(x,0,105,94,157,18,8)
        c=loop(x,0,108,94,154,16,8)
        cap(k,a[::-1]);band(k,a,b);band(k,b,c)
        cx=s*(32 if dual else 25)
        w,h,r=(53,110,21) if dual else (43,43,21.5)
        lip=loop(cx,0,108,w+4,h+4,r+2,8)
        inner=loop(cx,0,106,w,h,r,8)
        bottom=loop(cx,0,82,w-3,h-3,r-2,8)
        band(face,c,lip);band(k,lip,inner);band('phosphate',inner,bottom);cap('epdm',bottom)
    # Front thermostat neck, rear distributor seat, vacuum and sender bosses
    for y,r,t in [(182,20,51),(-192,19,38)]:
        socket(k,0,y,r+5,8,t-3)
        socket(face,0,y,r,t-4,t)
        for s in (-1,1):
            socket(k,s*(r+13),y,5,9,t-1)
    for x,y in [(62,192),(-80,197),(57,-166),(-69,-174)]:
        C(k,11,8,25,x,y)
        C('patina',8,25,29,x,y,6)
        C('steel807',4,29,32,x,y,4)
    # Foundry ribs and cast date wheel
    for y in (-159,165):
        T(k,3,[(-95,y,11),(-50,y,11),(-21,y+np.sign(y)*19,23)],9)
    C(k,13,9,13,-43,-135)
    for t in np.arange(0,2*pi,.53):
        C(face,1,13,14,-43+10*cos(t),-135+10*sin(t),6)
    pin(face,1.2,(-43,-135,13),(-38,-130,13))
    save(name)
for key in ('iron','dual'):
    for bright in (False,True):build(key+('Bright' if bright else ''),key=='dual',bright)

