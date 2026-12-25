"""353 bank castings, in head-local mm. Run after native155/details155.
The -X rail faces the valley. Bank one mounts the same head rotated 180
degrees around Z. The two pairs of runners follow intake1100, and the
pushrods use the oblique guide axes of service.lua, including lobe stagger.
"""
from pathlib import Path
import json, sys
sys.path.insert(0,str(Path.cwd()))
import portBlender241
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def B('):src.index('def hexhead')].replace('i+sign','i-sign'))

springs=np.arange(-238,239,68)
cylinders=(-204,-68,68,204)
axis=np.array([84.501046,-14,198.742972])
axis/=np.linalg.norm(axis)
W=np.array([-axis[2],0,axis[0]])
W/=np.linalg.norm(W)
V=np.cross(W,axis)

def panel(k,p,rev=False):
    p=np.asarray(p)*.001
    if rev:p=p[::-1]
    for i in range(1,len(p)-1):tri(k,p[0],p[i],p[i+1])

def strip(k,a,b,rev=False):
    assert len(a)==len(b)
    a,b=np.asarray(a)*.001,np.asarray(b)*.001
    if rev:a,b=b,a
    for i in range(len(a)):
        tri(k,a[i-1],a[i],b[i])
        tri(k,a[i-1],b[i],b[i-1])

def face_x(x,y0,y1,z0,z1):
    return [[x,y1,z1],[x,y0,z1],[x,y0,z0],[x,y1,z0]]

def face_z(x0,x1,y0,y1,z):
    return [[x1,y1,z],[x0,y1,z],[x0,y0,z],[x1,y0,z]]

def corners(p,n,offset=0):
    return [p[(i+offset)%4] for i in range(4) for j in range(n)]

def aperture(x,y,z,w,h,r,n=4):
    return [[x,y+sy*(w/2-r)+r*cos(a),z+sz*(h/2-r)+r*sin(a)]
            for q,(sy,sz) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1)))
            for a in np.linspace(pi*q/2,pi*(q+1)/2,n)]


def through(y):
    # Intersect a single inclined circular cutter with both perpendicular
    # faces, then join matching samples down the axis. No solid wall behind.
    center=np.array([-62.398063,y+4.541343,95.5])
    theta=np.arange(24)*pi/12
    tube=center+8.06*(np.outer(np.cos(theta),V)+np.outer(np.sin(theta),W))
    def cut(i,d):return tube+np.outer((d-tube[:,i])/axis[i],axis)
    lower,upper=cut(0,-82),cut(2,92)
    assert lower[:,2].min()>24 and lower[:,2].max()<72
    assert upper[:,0].min()>-73 and upper[:,0].max()<-52
    strip('oil',lower,upper,True)
    bottom=face_x(-82,y-14,y+18,24,72)
    top=face_z(-82,-50,y-14,y+18,92)
    wall=corners(bottom,6)
    strip(iron,lower,wall[-1:]+wall[:-1])
    strip(machined,upper,corners(top,6,1),True)

def intake():
    # The manifold bolts straddle each pair of ports. At each pushrod gap
    # the flange is relieved, leaving gaps over the lifter valley. Its roof
    # sweeps above the rods to meet the top of the inclined through-bores.
    # All sections are symmetric about y=0 except the staggered rod bores.
    high=76
    def section(y0,y1,z0,z1):
        # Smooth, steep-sided U cut. A cubic Bezier keeps the tangent level
        # at either end, while giving the rounded corners some thickness.
        segments=10 if z0!=z1 else 1
        for s in (-1,1):
            last=None
            for t in np.linspace(0,1,segments+1):
                h=t*(3-6*t+4*t*t) if z0!=z1 else t
                y=s*(y0+(y1-y0)*h)
                z=z0+(z1-z0)*t*t*(3-2*t)
                rise=z-17
                rim=[(-106,y,high),(-106,y,z),(-105,y,z-1),
                     (-102,y,23+rise*.83),(-98,y,33+rise*.66),
                     (-92,y,48+rise*.43),(-82,y,72)]
                if last is not None:
                    p,q=(last,rim) if s>0 else (rim,last)
                    for i,k in enumerate((machined,'zinc',iron,iron,iron,iron)):
                        if i==0 and z0==z1:continue  # inset tile below
                        # Increasing y crossed with descending z faces -X.
                        panel(k,[p[i],q[i],q[i+1],p[i+1]])
                last=rim
    relief=[(0,19,27),(41,75.5,51),(80,134,17),
            (134,188,17),(198,215,51),(233,276,17),(283,298,49)]
    for i,(a,b,z) in enumerate(relief):
        if i:section(relief[i-1][1],a,relief[i-1][2],z)
        section(a,b,z,z)

    def port(y,w,h,z,r,frame):
        portBlender241.port(tri,machined,y,w,h,z,r,frame)
    for sign in (-1,1):
        y0,y1=sorted((sign*283,sign*298))
        portBlender241.end_socket(tri,machined,sign*290.5,face_x(-106,y0,y1,49,high))
    port(0,27,24,46,4,face_x(-106,-19,19,27,high))
    for s in (-1,1):
        for left,right,bottom in relief[1:-1]:
            a,b=sorted((s*left,s*right))
            frame=face_x(-106,a,b,bottom,high)
            if bottom>40:
                y=s*(68.5 if left==41 else 205.5)
                ring=aperture(-106,y,63,13,13,6.5)
                strip(machined,ring,corners(frame,4))
                bore=aperture(-104.8,y,63,10,10,5)
                strip('steel807',ring,bore,True)
                floor=aperture(-98,y,63,10,10,5)
                strip('oil',bore,floor,True)
                panel('epdm',floor,True)
            elif left==233:
                port(255*s,30,31,43,5,frame)
            else:
                port((104 if left==80 else 164)*s,34+2*style,40+2*style,45,5,frame)

    # Cast webs blend the paired ports into the bulk of the head. Each
    # sweeps up between the two shaft passages, widening under the lip.
    for centre in (-263,-128,8,144,272):
        last=None
        for x,dz,w in [(-105,1,18),(-103,-.3,18),(-99,-1,17),(-93,-3,16),(-87,-4,17),(-81,-5,19)]:
            h=(28 if centre==8 else 18)+dz
            if centre==8:w=10
            if abs(centre)>250:w=14
            top=min(71,25+(x+105)*2.2)
            ring=aperture(x,centre,(h+top)/2,w*2,top-h,2.9,5)
            if last:strip('ash' if style==1 else iron,last,ring)
            last=ring
    ridge=[(-106,high),(-105,77),(-90,89),(-82,92)]
    for (x,z),(u,h) in zip(ridge,ridge[1:]):
        panel('zinc' if x==-106 else iron,[(x,-298,z),(u,-298,h),(u,298,h),(x,298,z)])
    panel(iron,face_x(-82,-298,298,8,24),True)
    panel(iron,[(-82,-298,8),(-82,298,8),(-67,298,0),(-67,-298,0)])
    edge=-298
    for y in springs:
        panel(iron,face_x(-82,edge,y-14,24,72),True)
        # Leave room for a wider machined pad around each captive stud.
        for yc in cylinders:
            if edge<yc<y-14:
                panel(machined,face_z(-82,-50,edge,yc-14,92))
                edge=yc+14
        panel(machined,face_z(-82,-50,edge,y-14,92))
        through(y)
        edge=y+18
    panel(iron,face_x(-82,edge,298,24,72),True)
    panel(machined,face_z(-82,-50,edge,298,92))
    for y in (-136,0,136):
        T(iron,3.1,[(-79.2,y,15),(-79.2,y,69)],10)

def body():

    panel(iron,[(67,-298,0),(67,298,0),(73,298,4),(73,-298,4)])
    # Narrow raised valve-cover rails around a recessed, drained rocker bed.
    inner=[(-50,92),(-48,90),(-43,81),(-40,80),(-34,80)]
    outer=[(45,80),(48,82),(51,90),(53,92),(71.5,92)]
    def section(points,a,b):
        for (x,z),(u,h) in zip(points,points[1:]):
            panel(machined if h==z==92 else iron,[(x,a,z),(u,a,h),(u,b,h),(x,b,z)])
    section([(71.5,92),(73,87)],-298,298)
    section([(-34,80),(45,80)],-298,298)
    for rail in (inner,outer):
        start=-298
        for y in cylinders:
            section(rail,start,y-14)
            start=y+14
        section(rail,start,298)
    for y in cylinders:
        section([(-34,92),(-34,80)],y-14,y+14)
        section([(45,80),(45,92)],y-14,y+14)
        for sign in (-1,1):
            left=[(-34,92)]+inner
            right=[(45,92)]+outer[:4]
            for rim in (left,right):
                panel(iron,[(x,y+sign*14,z) for x,z in rim],sign==1)

    for end in (-1,1):
        # Closed cast ends, a rolled reinforced valve-cover seat and tapped
        # accessory bosses. Keep the original +/-305 mm carrying footprint.
        end_profile=[(-82,8),(-67,0),(67,0),(73,4),(73,87),(71.5,92),(-82,92)]
        lip=[(-106,49),(-105,48),(-102,49.56),(-98,54.12),
             (-92,61.76),(-82,72),(-82,92),(-90,89),(-105,77),(-106,76)]
        panel(iron,[(x,end*298,z) for x,z in lip],end>0)
        # Fill the matching recessed section right at the end.
        B(iron,0,end*292,79,102,12,12.9)
        panel(iron,[(x,end*298,z) for x,z in end_profile],end==1)
        for x in (-40,40):
            pin(iron,13,(x,end*297,42),(x,end*303,42),16)
            pin(machined,10,(x,end*303,42),(x,end*304,42),16)
            pin('phosphate',6,(x,end*304,42),(x,end*305,42),12)
            for z in (12,74):T(iron,3.5,[(x,299*end,42),(.87*x,end*298,z)],8)
        for j in range(style): cast(iron,(j-.5*(style-1))*9,end*298,23,5,6,28,1.5)
    # Exhaust side. Preserve the existing seats and spark plug clearance.
    for y,a,b in zip(cylinders,[-298,-136,0,136],[-136,0,136,298]):
        exhaust_face(y,a,b)
    # Existing 5/8" head bolts on the two banks. Retain full 12 mm rise.
    for y in cylinders:
        for x,lo,hi in ((-48,-82,-34),(59,45,71.5)):
            frame=face_z(lo,hi,y-14,y+14,92)
            rim=[[x+6*cos(a),y+6*sin(a),92] for a in around(16)]
            cells=corners(frame,4)
            strip(machined,rim,cells[-1:]+cells[:-1],True)
            L('steel807',x,y,[(6,92),(5.6,91)],16)
            L('phosphate',x,y,[(5.6,91),(5.6,73),(0,73)],16)
    for y in springs:
        # Integral rocker stud and valve guide bosses; post1100 and springs
        # are movable assembly parts and are not baked into the head.
        L(iron,-10,y,[(15,79),(12.4,85),(11,86),(0,86)],18)
        L(iron,28,y,[(19,79),(18,86),(15,91),(0,91)],18)
        L(machined,28,y,[(15,91),(14,92),(6,92),(6,91)],18)
        C('oil',6,91,91.2,28,y,12)
        T(iron,3.2,[(-15,y,80),(16,y,80)],10)
    for y in (-271,-136,0,136,271):
        for x in (-24,20):
            L(iron,x,y,[(11,79),(9,81),(8,81)],12)
            L('oil',x,y,[(8,81),(7,80.5),(0,80.5)],12)

exec(Path("chamber250.py").read_text())
for j in range(8):installed_valve(j)
ignition_parts()

for style,iron in enumerate(('iron111','aluminium111','satin111'),1):
    machined=('alloy','zinc','satin111')[style-1]
    intake()
    body()
    chambers()
    p=np.array(verts)*1000
    assert np.allclose(p.min(0),[-106,-305,0])
    assert np.allclose(p.max(0),[73,305,92])
    save('head'+str(style))

# Use the established bank transforms and named vehicle materials without
# rebuilding the rest of the engine, parts tree or material registry.
source=Path("native155.py").read_text()
bake={}
exec(source[:source.index("for name in (")],bake)
for bank,sign in enumerate((-1,1),1):
    for n in range(1,4):
        bake['add'](f'head{bank}_{n}',f'head{n}',0,0,.004,sign,sign)
bake['ns']['emit']()



