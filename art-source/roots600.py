"""Cascade Roots kit. Original Z-up geometry and native 353 flexbody mapping."""
from pathlib import Path
from math import pi,cos,sin
import numpy as np

def native(add):
    for k in ("Base Case1 Case2 Crank1 Crank2 Snout1 Snout2 Idler Belt11 Belt12 Belt21 Belt22 Adapter Rail Scoop").split():
        add("r6"+k,"r6"+k)
    for k,y in [("Front",.116),("Rear",-.116)]:
        add("r6"+k,"r6"+k)

def generate():
    # Shared material and mesh writer without exporting the original parts.
    src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
    a=src[:src.index("box('alloy',0,0,0,.205")]
    a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
    exec(a+src[src.index("def pipe("):src.index("def coupling(")],globals())
    def emit(k):save("r6"+k)
    def axis(m,x,z,y1,y2,r,n=32):
        start=len(verts)
        cyl(m,r,y1,y2,x,-z,n)
        for arr in [verts,normals]:
            arr[start:]=[(a,c,-b) for a,b,c in arr[start:]]
    def caps(x,z,r,y,n=6):
        for i in range(n):
            a=2*pi*i/n
            axis('dark',x+cos(a)*r,z+sin(a)*r,y,y+.002,.007,10)
            axis('nickel',x+cos(a)*r,z+sin(a)*r,y+.002,y+.008,.005,6)
    def plate(mat,w,d,z,h):
        box(mat,0,0,z,w-.022,d,h)
        for s in (-1,1):
            box(mat,s*(w/2-.0055),0,z,.011,d-.022,h)
            for j in (-1,1):
                cyl(mat,.011,z,z+h,s*(w/2-.011),j*(d/2-.011),12)
    # Blower manifold with reinforcing ribs and burst panel.
    plate("alloy",.288,.461,-.094,.051)
    for s in (-1,1):
        box("nickel",s*.144,0,-.103,.052,.464,.018)
        for i in range(-3,4):
            y=i*.064
            box("chrome",s*.143,y,-.082,.015,.009,.07)
        for i in range(4):
            cyl("dark",.01,-.084,-.078,s*.15,(i-1.5)*.137,6)
    plate("nickel",.308,.437,-.041,.041)
    box("dark",0,-.222,-.073,.114,.013,.059)
    box("brass",0,-.23,-.07,.104,.005,.054)
    for i in range(8):cyl("nickel",.007,0,.009,(-1 if i<4 else 1)*.142,(i%4-1.5)*.125,6)
    emit("Base")
    for n,d in ((1,.334),(2,.391)):
        plate("chrome",.296,d+.026,.001,.014)
        for s in (-1,1):
            x=s*.061
            axis("nickel",x,.079,-d/2,d/2,.082,40)
            for k in range(-3,4):
                angle=k*.249
                axis("chrome",x+s*.082*cos(angle),.079+.082*sin(angle),-d/2,d/2,.0043,8)
            for y in [-d*.49,d*.49]:
                axis("dark",x,.079,y-.008,y+.008,.085)
                axis("chrome",x,.079,y-.006,y+.012,.086)
            for i in [-1,0,1]:
                y=i*d*.286
                box("chrome",s*.141,y,.021,.011,.014,.122)
                for z in [.017,.133]:box("nickel",s*.137,y,z,.022,.024,.009)
            for y in [d/2,-d/2-.026]:
                axis("alloy",x,.079,y,y+.026,.077)
                axis("nickel",x,.079,y,y+.029,.059)
                if y>0:caps(x,.079,.067,y+.026,8)
            # Gold serial plate and two contrasting rivets.
            box("dark",s*.151,0,.051,.007,.128,.055)
            box("brass",s*.155,0,.055,.003,.117,.046)
            # Side wall +X reads left to right along +Y. Opposite wall
            # must reverse Y and keep the same upright Z orientation.
            digits={6:[7,4,7,5,7],8:[7,5,7,5,7],7:[7,1,1,2,2],1:[2,6,2,2,7]}
            box("dark",s*.157,-s*.013,.075,.002,.008,.005)
            for i,digit in enumerate((n*2+4,7,1)):
                for row,bits in enumerate(digits[digit]):
                    for col in range(3):
                        if bits & (4>>col):
                            box("dark",s*.157,s*((-.032,.005,.032)[i]+(col-1)*.0065),.062+(4-row)*.0065,.002,.00652,.00652)
            for j in [-1,1]:box('chrome',s*.158,j*.051,.075,.003,.0045,.0045)
        plate("alloy",.251,d+.022,.136,.022)
        # Offset drive cover clears the leading lip of the factory cut hood.
        axis("alloy",0,.055,d/2+.014,d/2+.04,.069,32)
        axis("chrome",0,.036,d/2+.019,.488,.044)
        for y in [d/2+.027,.268,.453,.482]:
            axis("alloy",0,.036,y,y+.013,.051)
        axis("dark",0,.036,.495,.518,.038)
        emit("Case"+str(n))
    for label,z,radii in [('Snout',.036,[.077,.0665]),('Crank',-.379,[.056,.070])]:
        for n,r in enumerate(radii,1):
            axis("alloy",0,z,.414 if z<0 else .493,.517,.034)
            axis("dark",0,z,.515,.559,r-.002,48)
            for i in range(round(r/.00175)):
                a=i*2*pi/round(r/.00175)
                axis("nickel",r*cos(a),z+r*sin(a),.515,.559,.0029,6)
            for y in [.513,.557]:
                axis("nickel",0,z,y,y+.005,r+.006,40)
            axis("dark",0,z,.562,.563,r-.006,40)
            caps(0,z,r*.69,.563)
            axis("brass",0,z,.563,.569,r*.4)
            axis("chrome",0,z,.569,.581,.015,6)
            emit(label+str(n))
    x,z=.115,-.085
    pipe("alloy",[(0,.475,.036),(.112,.475,.036),(x,.475,z)],.017)
    axis("alloy",x,z,.465,.522,.021)
    axis("dark",x,z,.511,.56,.037)
    axis("chrome",x,z,.56,.568,.041)
    axis("alloy",x,z,.568,.58,.013,6)
    caps(x,z,.027,.569,4)
    emit("Idler")
    # A continuous belt with flat contact faces, polished edges and timing bars.
    for lower,l in enumerate([.056,.070],1):
        for upper,u in enumerate([.077,.0665],1):
            points=[]
            for cx,cz,r,a,b in [(0,.036,u+.004,.26,3.14159),(0,-.379,l+.004,pi,2*pi-.16),(x,z,.041,-.16,.26)]:
                for a in np.linspace(a,b,18):points.append((cx+r*cos(a),cz+r*sin(a)))
            def addband(a,b):
                x,z=a;dx,dz=np.subtract(b,a);length=np.hypot(dx,dz)
                rx,rz=-dz/length*.003,dx/length*.003
                pts=[(x+dx*k+rx*s,y,z+dz*k+rz*s) for s in [-1,1] for k,y in [(0,.515),(1,.515),(1,.557),(0,.557)]]
                for i,j,m,n in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(2,3,7,6)]:
                    tri('rubber',pts[i],pts[j],pts[m]);tri('rubber',pts[i],pts[m],pts[n])
            for a,b in zip(points,points[1:]+points[:1]):addband(a,b)
            for j in range(4):
                box("ivory",-u-.004-(l-u)*(.31+.023*j),.536,-.063-.010*j,.008,.031,.003)
            emit("Belt"+str(lower)+str(upper))
            if lower==upper==1:
                # Catalog entry for all drive ratios.
                data=(out/'stg_r6Belt11.dae').read_text()
                (out/'stg_r6Belt.dae').write_text(data.replace('r6Belt11','r6Belt'))
    plate("chrome",.246,.464,.158,.023)
    plate("dark",.228,.456,.181,.004)
    for s in (-1,1):
        for j in range(6):cyl("nickel",.006,.18,.193,s*.114,(j-2.5)*.085,6)
    emit("Adapter")
    # Bake two actual garage 4V castings for the in-car view and forward carb.
    from xml.etree import ElementTree as ET
    tree=ET.parse(out/'stg_quad.dae')
    pos,nrm=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in tree.findall('.//{*}float_array')]
    for k,y in [('Front',.116),('Rear',-.116)]:
        verts.extend(pos+[0,y,.185]);normals.extend(nrm)
        for t in tree.findall('.//{*}triangles'):
            faces[t.get('material')]=list(map(int,t.find('{*}p').text.split()[::2]))
        emit(k)
    # Feed block, paired braided lines and complementary linkage.
    box("blue",.179,0,.183,.052,.117,.051)
    for s in [-1,1]:
        pipe("nickel",[(.179,s*.044,.204),(.173,s*.116,.257),(.127,s*.143,.264),(.074,s*.139,.238)],.007)
        cyl("red",.012,.227,.239,.179,s*.046,6)
        cyl("brass",.013,.239,.245,.179,s*.046,6)
        box("brass",-.111,s*.116,.221,.009,.017,.052)
    pipe("nickel",[(-.111,-.123,.265),(-.111,.123,.265)],.004)
    pipe("rubber",[(.179,0,.187),(.204,.093,.125),(.234,.29,-.039),(.24,.356,-.166)],.008)
    emit("Rail")
    # Three-port competition scoop. Continuous intake bores and recessed butterflies.
    plate("nickel",.203,.437,.306,.026)
    # Rounded cast plenum, widening toward the forward-facing butterflies.
    profiles=[(-.224,.078,.343,.022),(-.217,.103,.350,.037),(-.192,.113,.359,.046),(-.162,.114,.362,.049),
              (.112,.127,.365,.052),(.165,.129,.365,.053),(.19,.131,.365,.052)]
    count=48
    def shell(x):return np.sign(x)*abs(x)**.51
    def sweep(q,i):
        y,w,z,r=q;a=2*pi*i/count
        return w*shell(cos(a)),y,z+r*shell(sin(a))
    for i in range(count):
        for a,b in zip(profiles,profiles[1:]):
            p,q,r,t=sweep(a,i),sweep(b,i),sweep(b,i+1),sweep(a,i+1)
            tri('chrome',p,q,r);tri('chrome',p,r,t)
        a,b=profiles[0],profiles[-1]
        tri("nickel",(0,a[0],a[2]),sweep(a,i),sweep(a,i+1))
        tri("dark",(0,b[0],b[2]),sweep(b,i+1),sweep(b,i))
    for j in range(-3,4):
        x=.022*j
        pipe('alloy',[(x,y,z+r*(1-(abs(x)/w)**3.92)**.255) for y,w,z,r in profiles[2:]],.0025,8)
    for s in (-1,1):
        for j in range(5):
            a=-.177+j*.087
            cyl('chrome',.004,.332,.339,s*.098,a,6)
    for i in [-1,0,1]:
        x=.086*i
        axis('chrome',x,.366,.16,.236,.043,28)
        axis('rubber',x,.366,.225,.237,.038,28)
        axis('red',x,.366,.229,.238,.034,28)
        box('brass',x,.238,.363,.07,.004,.006)
        for s in [-1,1]:axis('chrome',x+s*.022,.366,.24,.243,.003,6)
    for s in [-1,1]:
        for i in range(5):
            y=-.14+i*.052
            x=s*(.114+.013*(y+.162)/.274)
            box("dark",x,y,.354,.004,.033,.011)
            box("nickel",x+s*.002,y,.366,.004,.034,.003)
    emit("Scoop")

if __name__=="__main__":
    generate()
    import native400
    native400.build()
    native400.emit()
