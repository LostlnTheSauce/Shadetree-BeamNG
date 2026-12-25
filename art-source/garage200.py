"""Steel rolling road and workshop fittings. Local metres, +Y to rear wall."""
from math import sin,cos,pi
def build(b,c,pipe,save,ring,lathe,tri):
    alphabet={'D':[30,17,17,17,17,17,30],'Y':[17,17,10,4,4,4,4],'N':[17,25,25,21,19,19,17],'O':[14,17,17,17,17,17,14],
              '1':[4,12,4,4,4,4,14],'2':[14,17,1,2,4,8,31],'0':[14,17,19,21,25,17,14],'V':[17,17,17,17,10,10,4],
              '8':[14,17,17,14,17,17,14],'T':[31,4,4,4,4,4,4],'L':[16,16,16,16,16,16,31],'S':[15,16,16,14,1,1,30]}
    def sign(s,x,y,z,u,k='glow',side=False):
        for i,ch in enumerate(s):
            for j,v in enumerate(alphabet[ch]):
                for m in range(5):
                    if v&(16>>m):
                        q=(i*6+m-(len(s)*6-2)/2)*u
                        if side:b(k,x,y+q,z+(3-j)*u,.008,u*1.001,u*1.001)
                        else:b(k,x+q,y,z+(3-j)*u,u*1.001,.008,u*1.001)
    # Fabricated portal frames. Open entry and exit, aluminum ribs on the outer wall.
    for side in [-1,1]:
        x=side*2.79
        for y in [-4.19,0,4.19]:
            b('dark',x,y,1.84,.17,.17,3.68)
            b('alloy',x,y,.06,.41,.37,.12)
            for a in [-.14,.14]:
                for h in [-.13,.13]:c('chrome',.026,.12,.15,x+a,y+h,6)
            for j in range(7):b('paper' if j%2 else 'rubber',x,y,.24+j*.16,.19,.19,.16)
            pipe('dark',[(x,y,2.62),(x-side*.81,y,3.52)],.066,6)
        b('dark',x,0,3.52,.18,8.82,.26)
        b('ember',x+side*.097,0,3.47,.022,8.82,.085)
        for y in [-2.24,2.24]:
            b('dark',x*.63,y,3.48,.32,2.42,.088)
            for h in [-.075,.075]:b('glow',x*.63+h,y,3.429,.065,2.35,.02)
        for j in range(22):
            b('ivory',side*1.92,-4+j*.382,.006,.038,.24,.008)
    for y in [-4.2,0,4.2]:
        b('dark',0,y,3.6,5.68,.185,.2)
        b('chrome',0,y,3.35,5.57,.065,.048)
        for j in range(14):
            x=-2.8+j*.4
            pipe('alloy',[(x,y,3.35),(x+.2,y,3.56),(x+.4,y,3.35)],.014,6)
    b('alloy',0,0,3.729,5.96,8.85,.06)
    for j in range(29):b('slate',(j-14)*.204,0,3.782,.04,8.84,.052)
    b('dark',0,-4.43,3.49,5.98,.12,.71)
    b('ember',0,-4.51,3.208,5.98,.045,.056)
    sign('DYNO',0,-4.505,3.52,.067)
    for x in [-2.32,2.32]:
        b('ember',x,-4.501,3.53,.91,.025,.49)
        sign('02',x,-4.522,3.53,.044)
    for y in [-2.12,2.12]:
        b('slate',2.87,y,1.75,.075,4.06,3.5)
        for i in range(20):b('ash',2.81,y-1.91+i*.201,1.75,.048,.052,3.45)
        b('ember',2.77,y,1.15,.048,4.14,.17)
        b('ivory',2.77,y,1.29,.048,4.14,.042)
        b('dark',2.77,y,2.31,.05,2.2,.85)
        sign('V8',2.736,y,2.31,.084,'ivory',True)
    for x in [-2.35,2.35]:
        for y in [-3.92,3.92]:
            c('rubber',.19,0,.05,x,y,20)
            c('paper',.085,.05,.82,x,y,16)
            for z in [.22,.50]:c('rubber',.086,z,z+.12,x,y,16)
    # Alignment ladder and load-cell enclosure
    for j in range(31):
        b('paper' if j%5==0 else 'alloy',0,-2.87+.1*j,.01,.36 if j%5==0 else .13,.015,.008)
    b('dark',-2.47,1.77,.63,.52,.72,1.26)
    b('blue',-2.47,1.39,.65,.47,.055,1.14)
    for j in range(12):b('rubber',-2.47,1.35,.29+j*.031,.33,.014,.012)
    for j,k in enumerate(['red','paper','glass']):b(k,-2.61+j*.14,1.35,1.08,.061,.03,.061)
    pipe('rubber',[(-2.47,1.83,.86),(-2.19,1.53,.33),(-2.2,1.1,.039),(-1.69,-1.36,.031),(-1.12,-1.36,.031)],.02)
    save('cellHouse')
    # Dedicated work trolley. Drawer handles, corner rails, cut socket tray and illustrated placard.
    x,y=-2.73,-3.19
    for a in [-.17,.17]:
        for h in [-.41,.41]:
            pipe('rubber',[(x+a-.035,y+h,.07),(x+a+.035,y+h,.07)],.065,14)
            b('chrome',x+a,y+h,.13,.045,.046,.095)
    b('dark',x,y,.53,.47,1.04,.75)
    for i in range(6):
        z=.22+.115*i
        b('blue',x+.24,y,z,.035,.958,.105)
        b('chrome',x+.268,y,z+.027,.026,.81,.018)
    from random import Random
    wear=Random(205)
    # Butcher block, old finish at edges and worn scoring in the top.
    b('walnut',x,y,.925,.56,1.09,.052)
    for j in range(8):
        a=x-.245+.070*j
        b(['grain','oak','wood','oak'][j%4],a,y,.957,.0696,1.09,.012)
        for n in range(9):
            b(wear.choice(['grain','wood','walnut']),a+wear.uniform(-.032,.032),
              y+wear.uniform(-.404,.404),.9633,.0017,wear.uniform(.039,.22),.0005)
    # Recessed driver rail with actual hex cavities, chamfered rims, knurl bands and sizes.
    b('rubber',x+.111,y,.971,.18,.889,.014)
    b('dark',x+.116,y,.979,.157,.872,.005)
    segments=['abcdef','bc','abdeg','abcdg','bcfg','acdfg','acdefg','abc','abcdefg','abcdfg']
    for i,size in enumerate([8,9,10,11,12,13,14,15,16,17,19,22]):
        a=x+.083
        v=y-.371+i*.0675
        r=.0075+size*.00072
        h=.9815+.014+size*.0016+(.026 if i>=8 else 0)
        lathe('nickel',[(r-.002,.9815),(r,.984),(r,h-.010),(r-.0008,h-.009),
                       (r,h-.008),(r,h-.002),(r-.001,h),(r*.76,h)],a,v,18)
        c('rubber',r*.78,h-.014,h-.013,a,v,12)
        lathe('alloy',[(r*.76,h),(r*.71,h-.001),(r*.71,h-.013)],a,v,6)
        lathe('blue' if i<8 else 'oxblood',[(r+.0003,.988),(r+.0003,.993)],a,v,18)
        for j,d in enumerate(str(size)):
            for letter,dx,dy,w,l in [('a',-1,0,.18,.96),('b',-.5,.5,1,.18),('c',.5,.5,1,.18),
                                      ('d',1,0,.18,.96),('e',.5,-.5,1,.18),('f',-.5,-.5,1,.18),('g',0,0,.18,.96)]:
                if letter in segments[int(d)]:
                    b('ivory',x+.157+dx*.013,v+(dy+(j-(len(str(size))-1)*.5)*1.54)*.013,.9821,w*.013,l*.013,.0009)
    # Forged ratchet heads, quick release, direction levers, soft ribbed handles.
    b('rubber',x-.064,y,.968,.16,.872,.009)
    for i,(length,k) in enumerate([(.189,'blue'),(.231,'oxblood'),(.302,'ember')]):
        a=x-.066
        v=y+[-.391,-.159,.103][i]
        r=.019+i*.003
        z=.988
        lathe('nickel',[(0,.973),(r-.002,.973),(r,.975),(r,1.001),(r-.002,1.003),(0,1.003)],a,v,16)
        c('dark',r*.77,1.003,1.005,a,v,16)
        c('chrome',r*.39,1.005,1.008,a,v,12)
        b('rubber',a+.004,v+.013,1.008,.022,.007,.004)
        def shaft(k,lo,hi,radius):
            pipe(k,[(a,v+lo,z),(a,v+hi,z)],radius,12)
        shaft('nickel',.011,length-.008,.008)
        shaft('nickel',.013,.041,.011)
        shaft('rubber',length-.107,length,.014)
        shaft(k,length-.099,length-.011,.0146)
        for j in range(6):shaft('rubber',length-.093+j*.008,length-.090+j*.008,.015)
        shaft('nickel',length-.109,length-.105,.0148)
        c('rubber',.013,z-.013,z+.013,a,v+length,12)
    # Aerosol penetrating oil with nozzle, spray tube and folded blue wipes.
    a,v=x-.066,y-.483
    c('blue',.034,.963,1.123,a,v,16)
    c('paper',.0345,1.009,1.094,a,v,16)
    c('oxblood',.0348,1.063,1.078,a,v,16)
    lathe('chrome',[(.035,1.123),(.024,1.136),(0,1.136)],a,v,16)
    c('red',.009,1.136,1.152,a,v,12)
    pipe('red',[(a,v,1.146),(a+.098,v,1.146)],.0017,6)
    for j in range(3):
        b('denim',x+.116-j*.006,y+.478,.971+j*.014,.214,.079,.014)
        b('ivory',x+.192-j*.006,y+.478,.9784+j*.014,.005,.078,.001)
    b('dark',x-.16,y,1.47,.047,1.03,.84)
    b('blue',x-.13,y,1.47,.018,.96,.76)
    sign('TOOLS',x-.111,y,1.61,.028,'glow',True)
    # Spanner rack in descending sizes beneath the sign.
    for j in range(9):
        v=y-.36+j*.09
        xx=x-.096
        low=1.221-j*.013
        pipe('chrome',[(xx,v,low),(xx,v,1.378)],.009,8)
        pipe('chrome',[(xx,v-.018,1.407),(xx,v-.017,1.382),(xx,v,1.372),(xx,v+.017,1.382),(xx,v+.018,1.407)],.006,8)
        pipe('chrome',[(xx,v+.015*cos(t*pi/6),low+.015*sin(t*pi/6)) for t in range(13)],.005,6)
        pipe('brass',[(xx-.03,v,1.388),(xx+.016,v,1.388)],.006,6)
    # Door wall switch
    b('rubber',2.86,-4.335,1.33,.18,.108,.32)
    for j,k in enumerate(['red','glass']):
        pipe(k,[(2.86,-4.29,1.265+j*.131),(2.86,-4.237,1.265+j*.131)],.049,16)
    # Hoist control, telescopic pump and pivoting stand handle
    pipe('chrome',[(-1.94,2.4,.58),(-2.28,2.18,.62),(-2.37,2.12,1.14)],.023)
    pipe('red',[(-2.37,2.12,.955),(-2.37,2.12,1.14)],.033)
    pipe('chrome',[(-1.95,.40,.85),(-2.42,.29,.85),(-2.42,.29,.989)],.018)
    pipe('red',[(-2.42,.29,.855),(-2.42,.29,1.02)],.027)
    # Overhead power reels and wall conduit
    for a in [-2.15,2.15]:
        b('dark',a,0,3.36,.09,8.1,.095)
        for yy in [-2.5,0,2.5]:
            b('dark',a,yy,3.257,.35,2.12,.1)
            for off in [-.075,.075]:b('glow',a+off,yy,3.193,.058,2.01,.023)
    for z in [2.29,2.36]:pipe('chrome',[(-3.07,-4,z),(-3.07,4.39,z),(4.69,4.39,z),(4.69,-4,z)],.012,8)
    for a in [-1,1]:
        b('faded',a*1.29,-.77,.012,.03,5.94,.004)
        for j in range(14):b('faded',a*1.385,-3.51+j*.408,.012,.152,.018,.004)
    # Low, chamfered central rubber runner masks the Small Grid world-axis line.
    b('scuff',0,-.405,.017,.96,7.82,.012)
    for side in [-1,1]:
        b('dark',side*.454,-.405,.0235,.014,7.82,.002)
        for j in range(20):
            b('ash',side*.401,-4.05+j*.382,.0236,.064,.23,.002)
        # Faded longitudinal tread patches, varying pressure across the contact area.
        for j in range(156):
            w=wear.uniform(.005,.032)
            u=side*.807+wear.uniform(-.103,.103)
            v=wear.uniform(-4.17,1.45)
            b('scuff',u,v,.0121+j*.000006,w,wear.uniform(.03,.34),.0005)
    def spot(k,x,y,z,r):
        pts=[]
        for j in range(14):
            angle=pi*j/7
            dist=r*wear.uniform(.69,1.22)
            pts.append((x+cos(angle)*dist,y+sin(angle)*dist*.82,z))
        for j in range(14):tri(k,(x,y,z),pts[j-1],pts[j])
    for x,y,r in [(-1.92,.43,.205),(-2.41,.73,.093),(-1.64,1.45,.094),
                  (1.52,1.37,.097),(2.18,-.46,.091),(-1.97,-1.19,.08),(.145,1.14,.138)]:
        height=.024 if abs(x)<.48 else .012
        spot('dark',x,y,height,r)
        spot('oil',x+.013,y,height+.0005,r*.68)
        for i in range(14):
            spot('scuff' if i%3 else 'dark',x+wear.gauss(0,r),y+wear.gauss(0,r*1.2),height+.001+.00007*i,r*wear.uniform(.02,.17))
    # Parts boxes and labels, oil can sleeves and safety bands on the tire pile.
    for a,v,z,w,h in [(-2.54,4.21,2.11,.34,.114),(-2.33,4.21,1.31,.38,.19),(-1.38,4.22,1.89,.32,.22)]:
        b('kraft',a,v,z+h*.5,w,.32,h)
        b('paper',a,v,z+h+.001,.044,.319,.003)
        b('paper',a,v-.161,z+h*.5,.044,.003,h)
        b('ivory',a+.077,v-.163,z+h*.58,.086,.003,.052)
        for j in range(8):
            b('dark',a+.045+j*.0085,v-.165,z+h*.58,wear.uniform(.0015,.005),.002,.031)
    for i in range(7):
        a=-2.72+i*.29
        top=.88+.05*(i%2)
        c('ivory' if i%3 else 'paper',.066,.761,top-.033,a,4.2,16)
        c('dark',.0665,.778,.793,a,4.2,16)
        c('nickel',.066,top,top+.006,a,4.2,16)
        c('red',.022,top+.006,top+.022,a+.021,4.2,12)
    for j in range(4):
        for i in range(3):
            c('dark',.312,j*.22+.041+i*.054,j*.22+.05+i*.054,-.35,4.12,28)
    save('workshopKit')
    # On-tool spring compressor and three oil control rings
    pipe('red',[(.024,0,.002),(.058,0,.002),(.058,0,.134),(0,0,.134),(0,0,.112)],.009)
    c('chrome',.005,.031,.168,0,0,12)
    pipe('dark',[(-.045,0,.164),(.045,0,.164)],.006)
    ring('alloy',.011,.024,.022,.033,20)
    save('compressor')
    for i,k in enumerate(['chrome','alloy','brass']):ring(k,.048,.051,i*.012,i*.012+.003,48)
    save('ringPack')

    # Progressive carbon scale on the crowns. Leave clean witness patches.
    from random import Random
    rng=Random(353)
    for layer in [1,2]:
        for i in range(30 if layer==1 else 70):
            a=rng.random()*pi*2
            r=.041*rng.random()**.5
            c(rng.choice(['dark','rubber','walnut','ash']),rng.uniform(.002,.006),.03942,.03955+.000002*i,r*cos(a),r*sin(a),7)
        save('deposits'+str(layer))
    # Split shells at the rod journal and main saddles
    for k,radius,width,count in [('bearingPair',.026,.019,1),('mainsSet',.033,.022,5)]:
        for j in range(count):
            for side in [-1,1]:
                for t in range(26):
                    a=(t+.5)*pi/26
                    y=(j-(count-1)*.5)*width*1.24
                    x=radius*cos(a)
                    z=side*(.008+radius*sin(a))
                    dx,dz=-sin(a),side*cos(a)
                    half=radius*pi/52
                    for row in range(8):
                        yy=y+(row-3.5)*width/8
                        pipe('brass' if row==0 or row==7 else 'chrome',[(x-dx*half,yy,z-dz*half),(x+dx*half,yy,z+dz*half)],width*.078,6)
        save(k)
