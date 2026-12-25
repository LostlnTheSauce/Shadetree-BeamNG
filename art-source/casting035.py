"""Shared 90 degree bank geometry. Deck height 9.025 in from crank axis."""
import numpy as np
from math import cos,sin,pi
def tilt(vertices,normals,start,side):
    a=side*pi/4
    R=np.array([[cos(a),0,sin(a)],[0,1,0],[-sin(a),0,cos(a)]])
    vertices[start:]=list(np.array(vertices[start:])@R.T+[side*.1621,0,-.2169])
    normals[start:]=list(np.array(normals[start:])@R.T)

def build(verts,normals,box,cyl,pipe,tri,lathe,save):
    def quad(m,a,b,c,d):
        tri(m,a,b,c);tri(m,c,d,a)
    for side in (-1,1):
        start=len(verts)
        for i in range(4):
            y=(i-1.5)*.137+side*.013
            def pt(j,r,h):
                a=j*pi/24
                # Cast clearance around both big ends of each shared crankpin.
                # Keep the lower thrust surface full height by the main saddles.
                if h==-.145:
                    delta=abs(side*.013+r*sin(a))
                    h+=.017*max(0,min(1,(.039-delta)/.010))
                return r*cos(a),y+r*sin(a),h
            for j in range(48):
                a,b=[.0685/max(abs(cos(k*pi/24)),abs(sin(k*pi/24))) for k in (j,j+1)]
                for mat,h in [('alloy',0),('ember',-.145)]:
                    ring=[pt(j,.052,h),pt(j,a,h),pt(j+1,b,h),pt(j+1,.052,h)]
                    quad(mat,*(ring if not h else ring[::-1]))
                quad('ember',pt(j,a,-.145),pt(j+1,b,-.145),pt(j+1,b,0),pt(j,a,0))
                quad('ash',pt(j,.052,0),pt(j+1,.052,0),pt(j+1,.052,-.145),pt(j,.052,-.145))
            lathe('nickel',[(.0518,-.009),(.0518,.0003),(.055,.0003),(.055,0)],0,y,48)
            for s in (-1,1):
                for k in (-1,1):
                    cyl('oil',.0055,-.001,.0005,s*.055,y+k*.042,12)
                cyl('dark',.006,-.001,.0004,s*.048,y+.057,12)
            x=side*.069
            for mat,r,l in [('ember',.026,.006),('brass',.021,.008),('grain',.017,.009)]:
                pipe(mat,[(x,y,-.067),(x+side*l,y,-.067)],r,24)
                for j in range(24):
                    def p(k):return x+side*l,y+r*cos(k*pi/12),-.067+r*sin(k*pi/12)
                    tri(mat,(x+side*l,y,-.067),p(j),p(j+side))
            for s in (-1,1):
                box('ember',side*.07,y+s*.057,-.145,.012,.009,.14)
        for s in (-1,1):
            w=.026-s*side*.013
            box('ember',0,s*(.30-w/2),-.145,.137,w,.144)
            box('alloy',0,s*(.30-w/2),-.003,.137,w,.003)
        box('ember',side*.07,0,-.019,.01,.60,.017)
        tilt(verts,normals,start,side)
        # Crankcase, pan flange and ribbed skirts. Leave the underside open.
        # Bevel the upper edge of each skirt along the lower bore.
        # Keep a 55 mm radial clearance at the tangency to the cylinder.
        profile=[(.108,-.483),(.142,-.483),(.142,-.314),(.108,-.349)]
        for j in range(4):
            def P(k,t):return side*profile[k][0],t*.297,profile[k][1]
            ring=[P(j-1,-1),P(j-1,1),P(j,1),P(j,-1)]
            quad('ember',*ring[::side])
        for t in (-1,1):quad('ember',*[P(j,t) for j in range(4)][::-t*side])
        box('ember',side*.151,0,-.49,.069,.607,.016)
        for j in range(5):
            y=(j-2)*.137
            pipe('ember',[(side*.132,y,-.342),(side*.175,y,-.478)],.011,8)
            cyl('dark',.005,-.491,-.49,side*.17,y,12)
        # The paired walls of the actual bores form this span. A second rail would pierce them.
    for s in (-1,1):
        for side in (-1,1):
            box('ember',side*.084,s*.29,-.481,.084,.02,.181)
        for z,r in [(-.379,.039),(-.21,.027)]:
            for j in range(36):
                def end(k,d):
                    return d*cos(k*pi/18),s*.303,z+d*sin(k*pi/18)
                quad('alloy',end(j,r),end(j+s,r),end(j+s,r+.015),end(j,r+.015))
                if r==.039:
                    # Rear seal counterbore extends between housing and flange.
                    a,b=end(j,r),end(j+s,r)
                    quad('agedIron',a,(a[0],s*.284,a[2]),(b[0],s*.284,b[2]),b)
        box('ember',0,s*.287,-.337,.115,.026,.095)
    # Raised timing rail and cored passages, in front of the sand casting.
    def boss(x,z,r,layer,mat,steps=18):
        for k in range(steps):
            def v(i):return x+r*cos(2*pi*i/steps),layer,z+r*sin(2*pi*i/steps)
            tri(mat,(x,layer,z),v(k+1),v(k))
    for s in (-1,1):
        outline=[(.018,-.163),(.087,-.198),(.121,-.263),(.087,-.37),(.081,-.453)]
        for a,b in zip(outline,outline[1:]):
            pipe('alloy',[(s*x,.303,z) for x,z in (a,b)],.008,10)
        for x,h in outline:
            boss(s*x,h,.012,.312,'nickel')
            boss(s*x,h,.005,.3125,'oil')
        for x,h in [(.15,-.26),(.106,-.337),(.093,-.416)]:
            boss(s*x,h,.017,.302,'ember')
            boss(s*x,h,.013,.303,'brass')
            boss(s*x,h,.010,.304,'grain')
        for x,h in [(.071,-.246),(.06,-.293)]:
            boss(s*x,h,.019,.303,'alloy')
            boss(s*x,h,.013,.304,'oil')
        for j in range(5):
            y=(j-2)*.137
            # Taper the bulkhead shoulder between the staggered bores.
            # Leave a full-width saddle below the cylinder windows.
            box('ember',s*.082,y,-.379,.096,.021,.012)
            box('ember',s*.082,y,-.367,.096,.006,.068)
            box('alloy',s*.064,y,-.381,.058,.023,.003)
            cyl('dark',.005,-.382,-.381,s*.06,y,12)
        side=s
        # Bored bulkheads leave a genuine semicircular saddle around the main journals.
        for j in range(5):
            y=(j-2)*.137
            z=-.379
            for k in range(12):
                def saddle(t,r,off):
                    a=t*pi/24
                    return side*r*cos(a),y+off,z+r*sin(a)
                def face(m,a,b,c,d):
                    quad(m,*((a,b,c,d) if side==1 else (a,d,c,b)))
                for l in [-1,1]:
                    A,B=(k,k+1) if l<0 else (k+1,k)
                    face('alloy',saddle(A,.0305,l*.011),saddle(A,.041,l*.011),saddle(B,.041,l*.011),saddle(B,.0305,l*.011))
                    face('ember',saddle(A,.041,l*.011),saddle(A,.082,l*.011),saddle(B,.082,l*.011),saddle(B,.041,l*.011))
                face('nickel',saddle(k,.0305,-.011),saddle(k+1,.0305,-.011),saddle(k+1,.0305,.011),saddle(k,.0305,.011))
            # Triangular gussets follow the load path back into the pan rail.
            for r in [0,.018]:
                pipe('ember',[(side*.056,y,-.352-r),(side*.112,y,-.392-r),(side*.131,y,-.47)],.009,8)
            pipe('ember',[(side*.124,y,-.332),(side*.126,y,-.36)],.008,8)
            for x in [.05,.098]:
                cyl('nickel',.009,-.3821,-.379,x*side,y,16)
                cyl('oil',.005,-.3825,-.382,x*side,y,12)
        # Dowel bosses, paired transfer slots and satin tool tracks on both decks.
        start=len(verts)
        for j in range(4):
            y=(j-1.5)*.137+side*.013
            for r in (.0555,.0567,.058):
                lathe('alloy' if r==.0567 else 'nickel',[(r,.00015),(r+.00032,.00015)],0,y,40)
            for a in (-1,1):
                for b in (-1,1):
                    x=a*.055;cy=y+b*.042
                    lathe('nickel',[(.0056,.0001),(.0076,.0001),(.006,.0007),(.0055,.0007)],x,cy,14)
                    cyl('dark',.0043,.0004,.00075,x,cy,12)
                    cyl('oil',.0033,.00065,.00088,x,cy,12)
                for x in (-.018,.018):
                    cx=x;cy=y+.061*a
                    box('dark',cx,cy,.00012,.012,.006,.00023)
                    for t in [-1,1]:cyl('dark',.003,.0001,.00035,cx+.006*t,cy,10)
                cyl('grain',.0025,.00012,.0004,.06*a,y,12)
            # Widen and round the water jacket. Four cast lobes per bank.

            for k in range(-6,6):
                def wall(t,h,r):
                    a=t*pi/24
                    return side*(.038+cos(a)*r),y+sin(a)*.082,h
                for lo,hi,r0,r1 in [(-.143,-.128,.028,.035),(-.128,-.091,.035,.037),(-.091,-.043,.037,.037),(-.043,-.026,.037,.035),(-.026,-.014,.035,.03)]:
                    points=[wall(k,lo,r0),wall(k+1,lo,r0),wall(k+1,hi,r1),wall(k,hi,r1)]
                    quad('ember',*(points if side>0 else points[::-1]))
            for a in [-1,1]:
                pipe('ember',[(side*.069,y+a*.052,-.14),(side*.072,y+a*.044,-.088),(side*.071,y+a*.044,-.023)],.004,8)
        tilt(verts,normals,start,side)
        # Motor-mount lugs and pan-rail spot faces.
        for x,y,z in [(.145,.027,-.41),(.145,.112,-.419),(.145,.085,-.373)]:
            for m,r,h in [('ember',.022,.161),('alloy',.014,.164),('oil',.007,.165)]:
                pipe(m,[(side*.13,y,z),(side*h,y,z)],r,16)
                for j in range(16):
                    def P(k):return side*h,y+r*cos(k*pi/8),z+r*sin(k*pi/8)
                    tri(m,(side*h,y,z),P(j),P(j+side))
        for j in range(9):
            y=(j-4)*.069
            cyl('alloy',.010,-.4915,-.489,.166*side,y,12)
            cyl('oil',.005,-.492,-.491,.166*side,y,12)
    from valley241 import draw
    draw(tri)
    save('longblock')

