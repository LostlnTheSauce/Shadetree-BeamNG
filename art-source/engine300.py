"""353 family • finish pass on metre-scale components for the stand and rack.
Called by models.py before the three display engines are assembled.
Run this file directly to regenerate only the affected DAEs.
"""
from math import cos,sin,pi
from pathlib import Path
PARTS='conrod spring longblock head1 head2 head3 headSeal piston crankshaft carb sport quad dual iron cover lid yardBlock donorV8 crateV8'.split()

def build(join,save,box,cyl,lathe,pipe,tri):
    def quad(m,a,b,c,d):
        tri(m,a,b,c);tri(m,a,c,d)
    def ring(m,x,y,z,ri,ro,h,n=24):
        lathe(m,[(ri,z),(ro,z),(ro,z+h),(ri,z+h),(ri,z)],x,y,n)
    def arc(m,x,y,z,r1,r2,start,end,n=32):
        def p(i,r):
            t=start+i*(end-start)/n
            return x+cos(t)*r,y+sin(t)*r,z
        for i in range(n):
            quad(m,p(i,r1),p(i,r2),p(i+1,r2),p(i+1,r1))
    def rounded(m,x,y,z,w,d,h,r,b):
        # Rounded corners and bevelled shoulders use one continuous contour.
        def loop(z,inset):
            return [(x+sx*(w/2-r)+(r-inset)*cos(a),y+sy*(d/2-r)+(r-inset)*sin(a),z)
                for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)])
                for a in (i*pi/2+j*pi/8 for j in range(5))]
        rings=[loop(z,b),loop(z+b,0),loop(z+h-b,0),loop(z+h,b)]
        for i in range(20):
            tri(m,(x,y,z),rings[0][i],rings[0][i-1])
            tri(m,(x,y,z+h),rings[-1][i-1],rings[-1][i])
            for u,v in zip(rings,rings[1:]):
                quad(m,u[i-1],u[i],v[i],v[i-1])
    def screw(x,y,z,r=.004):
        cyl('nickel',r,z,z+.002,x,y,12)
        box('dark',x,y,z+.002,r*1.55,r*.28,.0002)
    # Open fire rings. The casting is offset by 13 mm in local coordinates
    # and mirrored by a half turn for bank one, matching shortblock.slider.
    for i in range(4):
        y=(i-1.5)*.137+.013
        def p(j,r,z):
            t=j*pi/24
            return r*cos(t),y+r*sin(t),z
        for j in range(48):
            edges=[.0685/max(abs(cos(a)),abs(sin(a))) for a in (j*pi/24,(j+1)*pi/24)]
            for z in (0,.003):
                points=[p(j,.053,z),p(j,edges[0],z),p(j+1,edges[1],z),p(j+1,.053,z)]
                quad('ash',*(points if z else points[::-1]))
            quad('dark',p(j,edges[0],0),p(j+1,edges[1],0),p(j+1,edges[1],.003),p(j,edges[0],.003))
        ring('nickel',0,y,-.0001,.052,.055,.0034,48)
        ring('brass',0,y,.0031,.056,.057,.00025,48)
        for s in (-1,1):
            for t in (-1,1):
                cyl('rubber',.005,.0029,.0033,.052*s,y+t*.047,12)
            box('ember',s*.064,y,.003,.002,.136,.0003)
    box('ash',0,-.2805,0,.137,.039,.003)
    box('ash',0,.2935,0,.137,.013,.003)
    for j in range(4):
        for s in (-1,1):
            y=(j-1.5)*.137+.013+s*.061
            for x in (-.018,.018):
                rounded('rubber',x,y,.003,.021,.008,.0005,.003,.00012)
                rounded('grain',x,y,.0035,.016,.005,.0002,.002,.00006)
    save('headSeal')

    # The removable valve gear supplies the actual rockers and springs.
    # Keep guides, drain holes and machined pockets on the casting itself.
    for idx,m in enumerate(('dark','alloy','nickel'),1):
        rounded(m,0,0,.004,.132,.6,.067,.012,.004)
        rounded('alloy',0,0,.001,.134,.60,.006,.011,.001)
        for s in (-1,1):
            box(m,.064*s,0,.064,.008,.582,.025)
            box('nickel',.064*s,0,.089,.008,.582,.001)
            box(m,0,s*.294,.065,.126,.010,.024)
            box('nickel',0,s*.294,.089,.126,.010,.001)
            for x in (-.043,.043):
                pipe('dark',[(x,.297*s,.035),(x,.302*s,.035)],.007,12)
                pipe('brass',[(x,.301*s,.035),(x,.303*s,.035)],.005,6)
        for k in range(4):
            y=(k-1.5)*.136
            cyl('oil',.047,0,.0012,0,y+.013,28)
            ring('alloy',0,y+.013,-.0001,.046,.049,.0015,28)
            for s in (-1,1):
                z=.034 if s==1 else .046
                w=.014+.002*idx
                pipe(m,[(.064*s,y,z),(.071*s,y,z)],w+.005,16)
                pipe('rubber',[(.070*s,y,z),(.072*s,y,z)],w,16)
                # closed shadow deep in the port
                for j in range(16):
                    def pt(i):return (.0705*s,y+w*cos(i*pi/8),z+w*sin(i*pi/8))
                    tri('rubber',(.0705*s,y,z),pt(j),pt(j+s))
            for x in (-.053,.053):
                cyl(m,.009,.068,.087,x,y,12)
                cyl('oil',.005,.086,.0875,x,y,10)
            for j in (-1,1):
                a=y+j*.034
                ring('dark',.028,a,.070,.009,.019,.002)
                ring('nickel',.028,a,.072,.007,.017,.003)
                ring('brass',.028,a,.071,.0046,.007,.021,12)
                cyl('oil',.0045,.070,.072,.028,a,12)
                cyl('rubber',.008,.070,.072,-.035,a,14)
                ring('alloy',-.035,a,.071,.008,.010,.005,12)
                cyl(m,.011,.070,.087,0,a,12)
                cyl('dark',.005,.087,.0875,0,a,10)
                cyl(m,.011,.070,.091,.055,a,12)
                ring('nickel',.055,a,.091,.005,.0105,.001,12)
                cyl('dark',.005,.091,.0914,.055,a,10)
        for k in (-1,0,1):
            box(m,0,k*.136,.07,.125,.008,.01)
        box(('oxblood','blue','red')[idx-1],0,.300,.026,.052,.002,.021)
        for j in range(idx):box('ivory',.008*(j-(idx-1)/2),.302,.029,.004,.001,.015)
        # Ground valve faces, plug seats, port flanges and manifold bolt bosses.
        for i in range(4):
            y=(i-1.5)*.137
            for sign,rad in [(-1,.021),(1,.0175)]:
                yv=y+.013+sign*.021
                cyl('alloy',rad,-.00145,.0002,0,yv,24)
                ring('nickel',0,yv,-.0016,rad-.002,rad,.001,24)
                cyl('ash',rad*.52,-.00155,-.001,0,yv,18)
                cyl('nickel',.0025,-.0017,-.001,0,yv,10)
            cyl('brass',.006,-.0015,.0003,.032,y+.013,8)
            cyl('ivory',.004,-.0017,-.001,.032,y+.013,12)
            for a in (-1,1):
                z=.034 if a==1 else .046
                for t in (-1,1):
                    off=y+t*.033
                    pipe(m,[(a*.061,off,z),(a*.071,off,z)],.010,12)
                    pipe('nickel',[(a*.069,off,z),(a*.073,off,z)],.007,12)
                    for k in range(12):
                        def pt(j):return a*.073,off+.005*cos(j*pi/6),z+.005*sin(j*pi/6)
                        tri('dark',(a*.073,off,z),pt(k),pt(k+a))
                pipe('nickel',[(a*.071,y,z),(a*.073,y,z)],.019+.002*idx,24)
                for t in (-1,1):
                    ring('brass',.029,y+t*.034,.071,.006,.009,.002,16)
                    cyl('oil',.005,.071,.073,.029,y+t*.034,16)
        save('head'+str(idx))

    # Smooth machined piston, with actual compression and oil rings.
    lathe('alloy',[(.045,-.034),(.049,-.034),(.050,-.032),(.050,.020),(.046,.021),
        (.046,.024),(.050,.024),(.050,.0275),(.046,.0275),(.046,.029),
        (.050,.029),(.050,.0325),(.046,.0325),(.046,.034),(.050,.034),(.050,.038),
        (.049,.0394),(.040,.0394),(.037,.038),(0,.038),(0,.018),(.044,.018),(.045,-.034)],count=48)
    for z in [.021,.023,.0277,.0327]:
        ring('nickel',0,0,z,.046,.0506,.0011,48)
    for i in range(36):
        a=i*pi/18
        cyl('dark',.0009,.022,.023,.049*cos(a),.049*sin(a),6)
    for s in (-1,1):
        pipe('nickel',[(0,s*.014,0),(0,s*.050,0)],.012,24)
        pipe('dark',[(0,s*.048,0),(0,s*.0505,0)],.0095,24)
        pipe('alloy',[(0,s*.014,0),(0,s*.044,0)],.018,20)
        box('alloy',0,s*.028,0,.024,.02,.02)
        for j in range(24):
            def wrist(i):return .0095*cos(i*pi/12),s*.049,.0095*sin(i*pi/12)
            tri('dark',(0,s*.049,0),wrist(j),wrist(j-s))
        for j in (-1,1):
            cyl('ash',.011,.037,.03815,s*.015,j*.015,24)
            ring('chrome',s*.015,j*.015,.038,.011,.0116,.0002)
    tri('dark',(-.004,.026,.0383),(.004,.026,.0383),(0,.034,.0383))
    for r in [.041,.043,.045,.047]:
        ring('nickel',0,0,.03935,r,r+.0004,.00005,48)
    for j in range(8):
        a=pi*j/4
        cyl('oil',.0011,.038,.0394,.044*cos(a),.044*sin(a),10)
    save('piston')

    join('crankshaft')
    for k,(x,z) in enumerate(((0,1),(1,0),(-1,0),(0,-1))):
        for s in (-1,1):
            y=(k-1.5)*.137+s*.04275
            for j in (-1,1):
                px,pz=-x*.068+z*j*.023,-z*.068+x*j*.023
                pipe('alloy',[(px,y-.014,pz),(px,y+.014,pz)],.010,16)
                pipe('dark',[(px,y-.0143,pz),(px,y+.0143,pz)],.006,12)
    save('crankshaft')

    # Cast 2V body, bowl screws, metering details, shafts and choke.
    box('alloy',0,0,0,.205,.218,.012)
    rounded('oil',0,0,.012,.146,.168,.005,.016,.001)
    rounded('brass',0,0,.017,.134,.161,.057,.019,.004)
    rounded('dark',0,0,.074,.139,.164,.002,.019,.0004)
    rounded('brass',0,0,.076,.14,.166,.007,.019,.001)
    for s in (-1,1):
        x=s*.029
        cyl('dark',.023,.083,.085,x,0)
        lathe('alloy',[(.020,.083),(.023,.083),(.029,.117),(.025,.117),(.019,.092),(.020,.083)],x,0,32)
        ring('brass',x,0,.099,.005,.007,.011)
        pipe('brass',[(x,.005,.106),(x,.037,.106)],.002,8)
        box('nickel',x,0,.092,.042,.004,.002)
        cyl('brass',.004,.083,.118,x,.047,12)
        rounded('brass',s*.078,0,.028,.032,.114,.049,.01,.002)
        rounded('alloy',s*.078,0,.077,.034,.114,.005,.01,.001)
        for j in (-1,1):
            screw(s*.078,j*.046,.082)
            screw(s*.051,j*.068,.083)
        for j in range(-2,3):
            box('brass',s*.094,j*.016,.036,.004,.005,.041)
        pipe('brass',[(s*.045,s*.056,.097),(s*.045,s*.056,.078)],.006,6)
    ring('alloy',0,0,.082,.065,.069,.037,48)
    ring('nickel',0,0,.117,.064,.0695,.003,48)
    cyl('chrome',.003,.082,.209,count=16)
    save('carb')
    for key in ('sport','quad'):
        join(key)
        for s in (-1,1):
            for x in (-.036,.036):
                screw(x,s*.103,.012,.003)
            x=s*.084 if key=='sport' else s*.038
            z=.081 if key=='sport' else .110
            y=.074 if key=='quad' else 0
            for j in (-1,1):
                ring('nickel',x,j*y,z,.003,.007,.001,12)
                cyl('brass',.004,z+.001,z+.004,x,j*y,6)
                if y==0:break
        save(key)
    for key in ('dual','iron'):
        join(key)
        m='alloy' if key=='dual' else 'dark'
        rounded(m,0,0,-.013,.301,.484,.017,.016,.003)
        for s in (-1,1):
            pipe(m,[(-.138,s*.206,.02),(-.09,s*.21,.041),(.09,s*.21,.041),(.138,s*.206,.02)],.019,16)
            rounded(m,0,s*.211,.046,.092,.05,.018,.007,.002)
            for j in (-1,1):
                cyl('nickel',.008,.063,.065,j*.037,s*.211,12)
                cyl('alloy',.006,.065,.069,j*.037,s*.211,6)
            if s==1:
                ring('nickel',0,.211,.064,.018,.024,.005,20)
                cyl('oil',.018,.064,.065,0,.211,20)
                ring('alloy',0,.211,.069,.015,.018,.026,20)
                ring('nickel',0,.211,.091,.018,.020,.004,20)
            else:
                rounded('oxblood',0,-.211,.064,.052,.025,.002,.003,.0004)
                for j in range(4 if key=='dual' else 2):
                    box('ivory',-.018+j*.012,-.211,.066,.006,.016,.0004)
        save(key)
    rounded('rubber',0,0,-.005,.142,.603,.007,.013,.001)
    rounded('nickel',0,0,0,.143,.603,.008,.013,.002)
    rounded('oxblood',0,0,.005,.137,.593,.092,.021,.008)
    rounded('ember',0,0,.086,.124,.575,.015,.016,.005)
    for j in range(-3,4):
        if j:rounded('nickel',j*.014,0,.1,.005,.492,.004,.002,.001)
    for s in (-1,1):
        for j in range(4):
            cyl('dark',.01,.098,.102,s*.055,(j-1.5)*.16,16)
    cyl('dark',.024,.1,.11,0,-.22,24)
    cyl('alloy',.021,.11,.12,0,-.22,12)
    save('cover')

    # Stamped steel air cleaner with fired enamel medallion and twin stripes.
    lathe('ember',[(0,0),(.171,0),(.175,.002),(.175,.005),(.17,.009),(.163,.009),
        (.159,.013),(.14,.016),(.128,.014),(.122,.017),(.078,.02),(.069,.017),(0,.017)],count=96)
    for ri,ro,z in [(.171,.175,.005),(.158,.161,.012),(.122,.125,.016),(.075,.078,.019),(.016,.019,.017)]:
        ring('nickel',0,0,z,ri,ro,.002,96)
    for s in (0,pi):
        for ri,ro,z,m in [(.081,.119,.020,'oil'),(.085,.087,.0203,'brass'),(.112,.116,.0204,'ivory')]:
            arc(m,0,0,z,ri,ro,s-.92,s+.92)
        for j in range(6):
            t=s-.84+j*.07
            arc('ember',0,0,.0205,.09,.109,t,t+.042,2)
    for s in (-1,1):
        rounded('nickel',0,s*.096,.018,.078,.041,.003,.006,.0008)
        rounded('dark',0,s*.096,.021,.074,.037,.002,.005,.0006)
        pipe('ivory',[(-.027,s*.096+.011,.023),(-.017,s*.096-.011,.023),(-.007,s*.096+.011,.023)],.0025,8)
        for j in (-1,1):ring('brass',.015,s*.096+j*.006,.023,.005,.009,.002,16)
    save('lid')

if __name__=='__main__':
    from tempfile import TemporaryDirectory
    import subprocess,sys,shutil
    here=Path(__file__).resolve().parent
    art=Path('mod/art/shapes/shadetree_grant')
    with TemporaryDirectory() as folder:
        root=Path(folder)
        (root/art).mkdir(parents=True)
        for src in here.glob('*.py'):shutil.copyfile(src,root/src.name)
        subprocess.run([sys.executable,'models.py'],cwd=root,check=True)
        for part in PARTS:
            f=art/('stg_'+part+'.dae')
            shutil.copyfile(root/f,here/f)
