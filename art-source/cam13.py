"""Bevelled cam lobes and colour-coded identification bands. Y is shaft axis."""
from math import pi,sin,cos
def build(tri,save):
    def loft(m,rings,n=36):
        loops=[]
        for y,r in rings:
            layer=[]
            for j in range(n):
                a=j*2*pi/n
                d=r(a) if callable(r) else r
                layer.append((d*cos(a),y,d*sin(a)))
            if loops:
                last=loops[-1]
                for j in range(n):
                    if rings and last[j]!=last[j-1]:tri(m,last[j-1],last[j],layer[j])
                    if layer[j]!=layer[j-1]:tri(m,last[j-1],layer[j],layer[j-1])
            loops.append(layer)
    # Rings progress toward negative Y. End closures stay annular except at the snout.
    for variant,(lift,duration,lsa,band) in enumerate(((.410,194,114,'ivory'),(.448,204,112,'brass'),(.480,218,110,'blue'),(.510,230,108,'red'),(.560,244,106,'ember')),1):
        loft('alloy',[(.004,0),(.004,.018),(.002,.020),(-.024,.020),(-.027,.014),(-.594,.014),(-.597,.019),(-.617,.019),(-.620,.016),(-.620,0)])
        for k in range(5):
            y=(-.038,-.174,-.310,-.446,-.582)[k]
            for side in (-1,1):
                u=y+.006*side
                loft('chrome',[(u+.006,.0138),(u+.006,.0249),(u+.005,.026),(u-.0048,.026),(u-.0057,.0249),(u-.0057,.0138)])
            loft('dark',[(y+.0006,.025),(y-.0006,.025)])
        for k in range(variant):
            y=-.0025-.0034*k
            loft(band,[(y,.02025),(y-.002,.02025)])
        for j in range(16):
            side=-1 if j<8 else 1
            y=-.310+(j%8-3.5)*.068+side*.014
            phase=pi*(90-side*45+((675,225,405,135,45,315,495,585)[j//2]+(250 if j%2 else 465))/2)/180
            dur=duration+(8 if j%2 else 0)
            width=dur+50
            from math import log
            power=log(.05/lift)/log(cos(pi*.5*dur/width))
            def profile(a):
                crank=((a-phase)*360/pi+360)%720-360
                return .017+lift*.0254/1.5*(cos(crank*pi/width)**power if abs(crank)<width*.5 else 0)
            def edge(a):return profile(a)-.0008
            loft('alloy',[(y+.007,.0138),(y+.007,edge)])
            loft('chrome',[(y+.007,edge),(y+.006,profile),(y-.006,profile),(y-.007,edge)])
            loft('alloy',[(y-.007,edge),(y-.007,.0138)])
        def gear(a):return .0215+.002*cos(a*14)
        loft('brass',[(-.598,.0189),(-.599,gear),(-.616,gear),(-.617,.0189)],84)
        for j in range(3):
            a=2*pi*j/3
            p=(.012*cos(a),.0042,.012*sin(a))
            def edge(t):return p[0]+.0033*cos(t),p[1],p[2]+.0033*sin(t)
            for i in range(16):tri('dark',p,edge((i+1)*pi/8),edge(i*pi/8))
        save('camshaft'+(str(variant) if variant>1 else ''))
