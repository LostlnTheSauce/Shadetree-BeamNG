"""Shadetree 353 machining in head-local mm, included by heads241.py.
Reference by observation, not traced. Paired tulips, pocket around plug,
shallow quench area and exposed deck from classic small-block photographs:
https://inthegaragemedia.com/angling-for-power/ (fig. 3).
"""
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt

def cut_plate(metal,z,contour,holes,side='bottom'):
    """Blender constrained triangulation across drilled and milled profiles.
    Clockwise underside or outward-facing (+X) exhaust. All loops convex.
    """
    vertices,edges=[],[]
    for loop in [contour]+holes:
        k=len(vertices)
        vertices.extend(Vector(p) for p in loop)
        edges.extend((i-1 if i>k else len(vertices)-1,i) for i in range(k,len(vertices)))
    pos,_,faces,*_=delaunay_2d_cdt(vertices,edges,[],0,1.e-5)
    pts=np.array(pos)
    centroids=pts[np.array(faces)].mean(1)
    take=np.ones(len(faces),bool)
    for loop in holes:
        p=np.array(loop)
        e=np.roll(p,-1,axis=0)-p
        d=centroids[:,None]-p
        take&=(e[:,0]*d[:,:,1]-e[:,1]*d[:,:,0]<-.0001).any(1)
    def point(i):
        a,b=pts[i]
        return (a,b,z) if side=='bottom' else (z,a,b)
    for a,b,c in np.asarray(faces)[take]:
        panel(metal,[point(a),point(b),point(c)],side=='bottom')

def disc(x,y,r,n):
    return [(x+r*cos(t),y+r*sin(t)) for t in around(n)]

def exhaust_face(y,a,b):
    # A flatter floor and rounded roof. Header bolts enter at a 45 degree
    # angle to the flange, so each bolt eye is elliptical in the YZ plane.
    def core(d,grow,dz):
        top,base=15+grow,6+grow
        w,h=18.5+style+grow,16.5+style*.5+grow
        return [(73-d,y+sy*(w-r)+r*cos(t),36+dz+sz*(h-r)+r*sin(t))
                for q,(sy,sz,r) in enumerate([(1,1,top),(-1,1,top),(-1,-1,base),(1,-1,base)])
                for t in np.linspace(pi*q/2,pi*(q+1)/2,7)]
    lip=core(0,2,0)
    # Flattened exhaust gasket face with a faint concentric soot lip.
    prev=lip
    for mat,d,g,dz in [('steel807',.45,1.4,0),('agedIron',1.6,.3,.2),('phosphate',4,0,.6),('oil',13,-.8,1.8),('epdm',23,-2,4)]:
        loop=core(d,g,dz)
        strip(mat,prev,loop)
        prev=loop
    panel('epdm',prev)
    bolt=y+(34 if y>0 else -34)
    def bore(d,r):
        return [(73-d,bolt+r*cos(t),40.6-d+r*2**.5*sin(t)) for t in around(18)]
    eye=bore(0,7.5)
    cut_plate(machined,73,[(b,87),(a,87),(a,4),(b,4)],
              [[(u,h) for _,u,h in ring] for ring in [lip,eye]],'exhaust')
    inner=bore(1.1,5.65)
    strip('zinc',eye,inner)
    back=bore(16,5.65)
    strip('phosphate',inner,back)
    panel('epdm',back)
    for depth in [1.3,3.3,5.3,7.3]:
        strip('agedIron',bore(depth,5.7),bore(depth+.5,5.18))
        strip('oil',bore(depth+.5,5.18),bore(depth+.95,5.7))

def pocket(y,t):
    # A softened kidney pocket with a broader quench pad on the
    # intake side. Blend toward a circular foot at each valve.
    def power(v):return abs(v)**.73*(1 if v>=0 else -1)
    return [(6+(35-t)*power(cos(a)),y+(47-t)*power(sin(a))) for a in around(60)]
def chambers():
    for j in range(4):
        y=(j-1.5)*137+13
        y0=-298 if j==0 else y-68.5
        y1=298 if j==3 else y+68.5
        outer=[(67,y1),(-67,y1),(-67,y0),(67,y0)]
        # Cored water jackets between bores, and drillings opposite the
        # existing head bolts. The bosses and bolt seats on top are retained.
        holes=[pocket(y,0)]
        for x in (-48,59):
            u=(j-1.5)*136
            holes.append(disc(x,u,6.4,20))
            L('steel807',x,u,[(0,17),(5.65,17),(5.65,.8),(6.4,0)],20)
        for x,dy,r in [(-47,46,4.6),(47,46,4.6),(-47,-41,4.2),(47,-41,4.2),(0,59,5.9)]:
            u=y+dy
            holes.append(disc(x,u,r,16))
            L('agedIron',x,u,[(0,15),(r-.85,15),(r-.85,.8),(r,0)],16)
        cut_plate(machined,0,outer,holes)
        def shell(t,z):return [(x,u,z) for x,u in pocket(y,t)]
        prev=shell(0,0)
        for t,z,mat in [(.4,.5,'steel807'),(.8,2,iron),(1.6,7,iron),(2,9,iron),(2.5,10,iron)]:
            loop=shell(t,z)
            strip(mat,prev,loop,True)
            prev=loop
        holes=[disc(30,y,6.7,24)]
        L('phosphate',30,y,[(0,26),(6,26),(6,11),(6.7,10)],24)
        for k in (12,14,16,18):
            L('steel807',30,y,[(6.1,k+1),(5.65,k+.4),(6.1,k)],24)
        for s,r in [(-1,20.3),(1,17.7)]:
            cy=y+s*21.5
            holes.append(disc(2,cy,r+.7,32))
            L('steel807',2,cy,[(r-2.8,13.1),(r-.1,10.4),(r+.7,10)],32)
            L('phosphate',2,cy,[(r-4,17),(r-2.8,13.1)],32)
            L('oil',2,cy,[(0,32),(r-6,32),(r-4,17)],32)
            L('brass',2,cy,[(4.3,32),(4.3,24),(6.3,24),(7,32)],18)
        cut_plate(iron,10,pocket(y,2.5),holes)

def installed_valve(j):
    # Preserve existing rocker and valve guide interaction points while
    # centering the underside poppets over the staggered cylinder bores.
    x=-26
    y=(j//2-1.5)*137+13+(-21.5 if j%2==0 else 21.5)-(j-3.5)*68
    r=20.3 if j%2==0 else 17.7
    L('steel807',x,y,[(0,-87),(r-6,-87),(r-4.8,-88),(r-.8,-88),(r,-87.2),
                      (r,-84.7),(r-2.9,-81.8),(r-6,-80.2),(7,-78),(5,-76),(4,-73)],32)
    L('phosphate',x,y,[(0,-87.1),(r-7,-87.1),(r-6,-87)],24)
    # Inner transition lies inside the casting. Only the parallel upper
    # stem and lower neck are exposed during assembly and at full lift.
    T('steel807',4,[(x,y,-74),(x,y,-53),(0,0,-29),(0,0,51)],16)
    L('steel807',0,0,[(4,50),(4,52),(3.5,52.6),(3.5,54),(4,54),(4,57),(3.4,57.6),(0,57.6)],18)
    save('valveInstalled250_'+str(j+1))

def ignition_parts():
    L('nickel',0,0,[(4,6.7),(5.45,6.7),(5.55,7.1),(5.55,12.5),(0,12.5)],20)
    L('ivory',0,0,[(0,3.1),(2.1,3.1),(2.7,3.9),(4.05,7.2),(0,7.2)],20)
    C('steel807',1.1,1.9,3.1,0,0,12)
    T('nickel',.85,[(4.7,0,7),(4.7,0,2.2),(4,0,.9),(3,0,.75),(0,0,.75)],8,1)
    save('plugTip250')
    # Compress the weatherseal around the white ceramic and leave the
    # metallic socket flats and plug witness ring visible at the base.
    L('rubber',0,0,[(8,-24),(11.5,-24),(13,-23),(13,-16),(12.3,-14),(12.3,14),
                    (13,17),(13,27),(12.4,31),(10.7,34),(8,36),(6,38),(0,38)],28)
    L('epdm',0,0,[(8,-24),(8,-17),(0,-17)][::-1],24)
    for h in (-22,-18,19,23):
        L('rubber',0,0,[(12.8,h),(13.65,h+.55),(13.65,h+1.95),(12.8,h+2.5)],24)
    L('brass',0,0,[(12.8,27),(13.5,27.3),(13.5,30.5),(12,31)],24)
    save('boot')
    t=(out/'stg_boot.dae').read_text()
    for k in range(1,7):
        (out/f'stg_bootP{k}.dae').write_text(t.replace('stg_boot',f'stg_bootP{k}'))
