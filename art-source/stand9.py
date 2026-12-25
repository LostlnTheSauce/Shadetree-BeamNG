"""Barstow service equipment and original display V8, centred on carb pad."""
def build(box,cyl,save,pipe,tri):
    def rod(mat,a,b,r,n=12):
        pipe(mat,[a,b],r,n)
    def wheel(x,y,z):
        rod('rubber',(x-.023,y,z+.043),(x+.023,y,z+.043),.043,16)
        for sign in (-1,1):
            box('alloy',x+sign*.026,y,z+.071,.009,.053,.082)
        rod('chrome',(x-.035,y,z+.043),(x+.035,y,z+.043),.012)
        cyl('alloy',.036,z+.098,z+.121,x,y,12)
    # Stand. Rear trunnion axis is 0.84 m off the floor.
    for s in (-1,1):
        box('blue',s*.34,.005,-1.04,.068,1.03,.07)
        for y in (-.455,.445):
            wheel(s*.34,y,-1.18)
        rod('blue',(s*.34,-.415,-1.03),(0,-.43,-.64),.024)
        for z in (-.47,-.24):
            rod('dark',(0,-.395,-.34),(s*.17,-.36,z),.028)
            rod('chrome',(s*.17,-.42,z),(s*.17,-.28,z),.015,6)
    box('blue',0,-.42,-1.04,.68,.082,.072)
    box('blue',0,-.435,-.675,.10,.10,.70)
    rod('alloy',(0,-.60,-.34),(0,-.345,-.34),.069)
    rod('dark',(0,-.655,-.34),(0,-.59,-.34),.037)
    rod('chrome',(-.26,-.63,-.34),(.26,-.63,-.34),.014)
    rod('rubber',(.18,-.63,-.34),(.29,-.63,-.34),.022)
    save('engineStand')

    # Folding crane with spread legs, telescoping boom and ram.
    for s in (-1,1):
        x=s*.42
        box('red',x,.31,-1.34,.074,1.54,.075)
        for y in (-.41,1.01):
            wheel(x,y,-1.48)
            box('dark',x,y,-1.30,.084,.10,.014)
            cyl('chrome',.015,-1.294,-1.28,x,y,6)
        rod('red',(x,.88,-1.34),(0,.88,-.58),.028)
        box('brass',x,-.434,-1.34,.08,.06,.08)
    box('red',0,.88,-1.34,.84,.12,.078)
    box('red',0,.88,-.37,.115,.13,1.92)
    box('red',0,.59,.59,.135,.76,.116)
    box('dark',0,.11,.59,.095,.33,.085)
    for y in (.26,.39,.52,.65):
        rod('alloy',(-.075,y,.59),(.075,y,.59),.013)
    rod('dark',(0,.77,-.90),(0,.60,.04),.055)
    rod('chrome',(0,.60,.04),(0,.49,.55),.03)
    rod('red',(0,.78,-.78),(.22,1.14,-.28),.016)
    rod('rubber',(.22,1.14,-.28),(.28,1.24,-.14),.022)
    for i in range(5):
        box('ivory',.068,.63+.04*i,.59,.002,.019,.064)
    cyl('brass',.029,.45,.55,0,0,12)
    save('shopCrane')
    for s in (-1,1):
        for t in (-1,1):
            rod('alloy',(0,0,.47),(s*.21,t*.285,.24),.009)
            rod('alloy',(s*.21,t*.285,.24),(s*.21,t*.285,-.19),.009)
            cyl('brass',.023,-.19,-.14,s*.21,t*.285,8)
    save('liftChains')

    # Open crankcase. The original 353 scene uses flat deck planes, one per bank.
    from math import sin, cos, pi
    def face(mat,a,b,c,d):
        tri(mat,a,b,c);tri(mat,a,c,d)
    def bore(x,y):
        # Radial strips running from the bore lip to a square tile on the deck.
        def section(i):
            a=i*pi/20
            c,s=cos(a),sin(a)
            def pt(r,z):return x+r*c,y+r*s,z
            edge=.0685/max(abs(c),abs(s))
            return (pt(edge,-.207),pt(.054,-.207),pt(.0517,-.209),
                    pt(.0517,-.359),pt(.060,-.359),pt(.060,-.220),pt(edge,-.220))
        for i in range(40):
            p,q=section(i),section(i+1)
            for j,mat in enumerate(('alloy','chrome','dark','alloy','ember','ember','ember')):
                k=(j+1)%len(p)
                face(mat,p[j],q[j],q[k],p[k])
    # Main webs. Leave the sump and lifter valley open.
    for i in range(5):
        y=(i-2)*.137
        box('ember',0,y,-.325,.31,.019,.062)
        for s in (-1,1):
            box('ember',s*.091,y,-.379,.115,.019,.056)
            box('alloy',s*.056,y,-.381,.044,.028,.009)
            cyl('dark',.006,-.382,-.379,s*.060,y,12)
        for j in range(16):
            a,b=pi*j/16,pi*(j+1)/16
            def web(a,t,r):return r*cos(a),y+t,-.379+r*sin(a)
            face('alloy',web(a,-.01,.03),web(b,-.01,.03),web(b,.01,.03),web(a,.01,.03))
            for sign in (-1,1):
                v=[web(a,-.01,.03),web(a,-.01,.059),web(b,-.01,.059),web(b,-.01,.03)]
                if sign>0:v=[(u,y+.01,w) for u,_,w in reversed(v)]
                face('ember',*v)
    for sign in (-1,1):
        x=sign*.225
        box('ember',sign*.145,0,-.472,.029,.613,.29)
        box('ember',sign*.166,0,-.479,.049,.628,.024)
        box('alloy',sign*.175,0,-.484,.036,.65,.006)
        box('ember',0,sign*.311,-.485,.32,.022,.070)
        # A real opening at the cam nose, with a machined seat and timing-cover bolts.
        if sign<0:box('ember',0,-.30,-.348,.315,.022,.224)
        else:
            for side in (-1,1):
                box('ember',side*.10375,.30,-.348,.1075,.022,.224)
                for z in (-.147,-.256,-.314):
                    rod('alloy',(side*.111,.311,z),(side*.111,.313,z),.011,16)
                    rod('rubber',(side*.111,.313,z),(side*.111,.3135,z),.006,16)
                box('ember',side*.074,.312,-.321,.011,.008,.174)
            box('ember',0,.30,-.348,.10,.022,.088)
            box('ember',0,.30,-.160,.10,.022,.036)
            for j in range(48):
                a,b=j*pi/24,(j+1)*pi/24
                def nose(t,r,y):
                    r=r or .05/max(abs(cos(t)),abs(sin(t)))
                    return r*cos(t),y,-.21+r*sin(t)
                for mat,ri,ro,y in [('ember',.041,0,.311),('alloy',.034,.041,.312),('brass',.029,.034,.312)]:
                    face(mat,nose(a,ri,y),nose(b,ri,y),nose(b,ro,y),nose(a,ro,y))
                face('dark',nose(a,.029,.312),nose(a,.029,.264),nose(b,.029,.264),nose(b,.029,.312))
        for k in (-1,1):
            box('ember',x,k*.287,-.35,.147,.025,.139)
            box('alloy',x,k*.287,-.217,.147,.025,.01)
        box('ember',x+sign*.067,0,-.325,.012,.57,.106)
        for i in range(4):
            y=(i-1.5)*.137+sign*.013
            bore(x,y)
            for a in (-1,1):
                cyl('dark',.006,-.2073,-.2066,x+a*.055,y+.034,12)
                cyl('dark',.004,-.2073,-.2065,x+a*.043,y-.043,12)
            rod('ember',(sign*.145,y,-.413),(x,y,-.33),.023)
            rod('brass',(sign*.290,y,-.272),(sign*.300,y,-.272),.019,24)
            rod('dark',(sign*.300,y,-.272),(sign*.301,y,-.272),.015,24)
        for j in range(8):
            y=(j-3.5)*.068
            cyl('ember',.015,-.20,-.158,sign*.13,y,16)
            cyl('dark',.010,-.159,-.157,sign*.13,y,16)

    save('longblock')
