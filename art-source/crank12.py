import math
def build(box,cyl,save,pipe,tri):
    tau=2*math.pi
    def turned(m,profile,n=72,x=0,z=0):
        # Revolve a section along the crank axis. Include the axial faces,
        # unlike the open pipes used for hoses and wire.
        def point(i,section):
            r,y=section
            a=tau*i/n
            return (x+r*math.cos(a),y,z-r*math.sin(a))
        for i in range(n):
            for start,end in zip(profile,profile[1:]):
                a,b,c,d=point(i,start),point(i+1,start),point(i+1,end),point(i,end)
                if start[0]:tri(m,a,b,c)
                if end[0]:tri(m,a,c,d)
    def Y(m,x,z,y0,y1,r,s=24):
        lo,hi=sorted((y0,y1))
        turned(m,[(0,lo),(r,lo),(r,hi),(0,hi)],s,x,z)
    def ring(m,R,r,y,n=40,s=8):
        for k in range(n):
            a,b=tau*k/n,tau*(k+1)/n
            pipe(m,[(R*math.cos(a),y,R*math.sin(a)),(R*math.cos(b),y,R*math.sin(b))],r,s)
    def lb(m,ux,uz,a,y,p,da,dy,dp):
        if uz:box(m,p,y,a*uz,dp,dy,da)
        else:box(m,a*ux,y,p,da,dy,dp)
    def radial(m,ux,uz,cx,cz,y,r0,r1,r,s=10):
        pipe(m,[(cx+ux*r0,y,cz+uz*r0),(cx+ux*r1,y,cz+uz*r1)],r,s)
    P=.137
    # Change throw, never the 50 mm rod journals or 60 mm mains.
    for stroke,suffix in ((3.51,""),(3.25,"325"),(3.75,"375"),(4.0,"400")):
        radius=.0127*stroke
        T=[(0,radius),(radius,0),(-radius,0),(0,-radius)]
        for i in range(-2,3):
            y=i*P
            Y('chrome',0,0,y-.011,y+.011,.03,40)
            radial('dark',0,1,0,0,y,.0294,.0304,.0035)
            radial('dark',0,-1,0,0,y,.0294,.0304,.0035)
            if i==0:
                for s in(-1,1):Y('alloy',0,0,y+s*.0118,y+s*.0112,.0355,40)
        for i,(px,pz) in enumerate(T):
            yc=(i-1.5)*P;ux,uz=px/radius,pz/radius
            Y('chrome',px,pz,yc-.028,yc+.028,.025,40)
            radial('dark',ux,uz,px,pz,yc,.0244,.0254,.003)
            for s in(-1,1):
                yw=yc+s*.04275;d=.0275
                Y('dark',0,0,yw-d/2,yw+d/2,.041,32)
                Y('dark',px,pz,yw-d/2,yw+d/2,.035,32)
                lb('dark',ux,uz,.031,yw,0,.082,d,.064)
                Y('alloy',px,pz,yw-s*.0141,yw-s*.0136,.0285,32)
                # Swept arc across the balance pad instead of a stack of squared steps.
                for k in range(18):
                    a=(k-8.5)*.0038
                    t=math.sqrt(.093**2-(.03+(k+.5)*.00335)**2)
                    lb('dark',ux,uz,-(.03+(k+.5)*.00335),yw,0,.00339,d,2*t)
                for sgn in (-1,1):
                    Y('nickel',0,0,yw+sgn*.0136,yw+sgn*.014,.031,36)
                    Y('chrome',px,pz,yw+sgn*.0136,yw+sgn*.014,.026,32)
                for k in(-1,1):
                    cx=(-ux*.074)+(uz*k*.03);cz=(-uz*.074)+(ux*k*.03)
                    Y('dark',cx,cz,yw-d/2,yw+d/2,.019,18)
                lb('alloy',ux,uz,-.0975,yw,0,.002,d*.96,.024)
                radial('blue',-ux,-uz,0,0,yw,.0965,.0985,.0045)
        Y('chrome',0,0,.284,.37,.022,40)
        Y('alloy',0,0,.369,.38,.0185,32)
        Y('dark',0,0,.3799,.3806,.0075,16)
        box('dark',0,.343,.0212,.0055,.05,.003)
        Y('brass',0,0,.296,.318,.03,48)
        for k in range(30):
            a=tau*k/30;Y('brass',.031*math.cos(a),.031*math.sin(a),.296,.318,.0026,6)
        box('red',0,.307,.0345,.003,.004,.002)
        Y('chrome',0,0,-.3,-.284,.031,40)
        Y('alloy',0,0,-.315,-.299,.058,48)
        Y('dark',0,0,-.3156,-.3145,.012,20)
        for k in range(6):
            a=tau*(k+.5)/6
            Y('dark',.042*math.cos(a),.042*math.sin(a),-.3156,-.3145,.0045,12)
        save("crankshaft"+suffix)

    # Flywheel, negative Y faces the clutch. A solid web, turned friction
    # surface, pilot boss and a continuous gear rim with 96 individual teeth.
    turned("alloy",[(0,-.009),(.051,-.009),(.057,-.007),(.074,-.007),
                    (.079,-.010),(.144,-.010),(.148,-.008),(.148,.0095),
                    (.143,.012),(.058,.012),(.048,.0165),(0,.0165)],96)
    turned("nickel",[(.079,-.0095),(.079,-.0117),(.080,-.0125),(.142,-.0125),
                     (.143,-.0115),(.143,-.0095)],96)
    for r in (.081,.139,.141):
        turned("chrome",[(r,-.01256),(r+.00045,-.01256)],96)
    turned("dark",[(0,-.020),(.017,-.020),(.021,-.017),(.021,-.009),(0,-.009)],48)
    turned("chrome",[(.011,-.0203),(.0165,-.0203),(.017,-.020),(.011,-.020)],48)
    Y("dark",0,0,.016,.0206,.023,36)
    for i in range(6):
        a=tau*(i+.5)/6
        x,z=.035*math.cos(a),.035*math.sin(a)
        Y("dark",x,z,-.0106,-.0088,.008,20)
        Y("nickel",x,z,-.015,-.0105,.0064,6)
        Y("dark",x,z,-.0153,-.015,.0027,6)
    turned("dark",[(.146,-.008),(.146,-.0125),(.153,-.0125),(.153,.0015),
                   (.146,.0015),(.146,-.008)],192)
    for i in range(96):
        def tooth(u,r,y):
            a=tau*(i+u)/96
            return (r*math.cos(a),y,-r*math.sin(a))
        profile=[(-.32,.1525),(-.21,.159),(.21,.159),(.32,.1525)]
        v=[tooth(u,r,y) for y in (-.01245,.00145) for u,r in profile]
        for a,b,c,d in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
            tri("nickel",v[a],v[b],v[c]);tri("nickel",v[a],v[c],v[d])
    save('flywheel')
    for y in(-.0045,0,.0045):ring('chrome',.041,.003,y,48)
    ring('chrome',.038,.0025,-.0055,48)
    ring('rubber',.0345,.0038,-.002,48)
    ring('rubber',.0325,.003,.0035,48)
    ring('rubber',.0305,.0022,.0065,48)
    ring('brass',.0352,.0014,.0045,48,6)
    save('crankSeal')
