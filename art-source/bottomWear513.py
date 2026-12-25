"""Run in the Shadetree root after forging250 and cap generation. Units mm.
Wear cues: MAHLE Engine Component Failure Guide (bearing overlay wear,
circumferential scoring), Underhood Service (gear/cover wear).
https://www.mahle-aftermarket.com/media/homepage/facelift/media-center/workshop/schadensbroschuere_englisch_final.pdf#page=52
https://www.underhoodservice.com/oil-pumps-the-engine-s-lubrication-system/
"""
from pathlib import Path
exec(Path('wear510.py').read_text(encoding='utf8').split('def valve(')[0])


def emit513(label):
    # Share identical position/normal pairs. Keep split normals across bevels.
    packed,indices=np.unique(np.hstack((verts,normals)),axis=0,return_inverse=True)
    for k,v in faces.items():
        faces[k]=indices.ravel()[v].tolist()
    verts[:]=packed[:,:3].tolist()
    normals[:]=packed[:,3:].tolist()
    save(label+'513')


def crank(name):
    # Recut only the running strips on the five machined journals. Preserve the
    # thrust shoulders, drilling, counterweights and all four original strokes.
    cut=0
    def keep(m,p):
        nonlocal cut
        if m=='steel807' and abs(np.ptp(p[:,1])-23.6)<.01 and np.all(abs(np.hypot(p[:,0],p[:,2])-30)<.01):
            cut+=1
            return False
        return True
    stock(name,keep)
    assert cut==480,(name,cut)
    for j in range(-2,3):
        # Two deep circumferential scores separated by a burnished land.
        v=j*1.1
        path=[(-11.8,30),(-8.7,30),(-7.8,29.96),(-6.8,30),
              (v-3.8,30),(v-3.3,29.69),(v-2.3,29.68),(v-2,30),
              (v+.7,30),(v+1.1,29.79),(v+1.65,30),
              (5.7,30),(6,29.88),(6.6,30),(11.8,30)]
        mats=('steel807','plated','agedIron','nickel','chrome','oil','phosphate',
              'plated','phosphate','chrome','nickel','agedIron','plated','steel807')
        for i in range(49):
            a=i*2*pi/48
            row=[(r*cos(a),j*137+y,r*sin(a)) for y,r in path]
            if i:
                for k,m in enumerate(mats):
                    quad(m,prev[k],prev[k+1],row[k+1],row[k])
            prev=row
    emit513(name+'Worn')


def shell(sign,worn,z=0,y=0,outer=32):
    # Upper halves have a central oil groove. Wear breaks through the soft
    # lining over a localized arc, leaving bright edges at both split ends.
    for i in range(33):
        a=i*pi/32
        def pt(r,t):
            return (r*cos(a),y+t,z+sign*r*sin(a))
        k=.03+.97*max(0,1-abs(a-1.6)/1.25)**.52
        edge=k*(7.8+.65*sin(23*a+y))
        strip=[(-10.9,30)]
        mats=[]
        def add(m,t,r=30):
            strip.append((t,r))
            mats.append(m)
        if worn:
            add('nickel',-1.4-edge)
            add('plated',-1.4-.9*edge,30.06)
            add('grain',-1.4-.55*edge,30.06)
            add('oil',-1.4-.42*edge,30.19)
            add('patina',-1.4-.35*edge,30.07)
            add('grain',-1.4)
        if sign==1:
            add('nickel',-1.15)
            add('agedIron',-.8,30.35)
            add('oil',.8,30.35)
            add('plated',1.15)
        if worn:
            add('patina' if sign==-1 else 'nickel',1.4)
            add('grain',1.4+.26*edge,30.08)
            add('oil',1.4+.34*edge,30.21)
            add('plated',1.4+.42*edge,30.04)
            add('grain',1.4+.8*edge)
            add('patina',1.4+edge)
        add('nickel',10.9)
        add('nickel',10.9,outer)
        add('nickel',-10.9,outer)
        add('nickel',-10.9)
        row=[pt(r,t) for t,r in strip]
        def face(m,*q):
            quad(m,*(q if sign==1 else q[::-1]))
        if i:
            for j,m in enumerate(mats):
                face(m,prev[j],row[j],row[j+1],prev[j+1])
        if i in (0,32):
            q=(row[0],row[-4],row[-3],row[-2])
            face('nickel',*(q if i==0 else q[::-1]))
        prev=row


def mains():
    for cap in ('mainCapLoose','mainCapWork'):
        stock(cap+'1100',lambda m,p:m!='nickel')
        shell(-1,True)
        emit513(cap+'Worn')
    for worn in (False,True):
        suffix='Worn' if worn else ''
        shell(1,worn,outer=30.56)
        emit513('mainSaddle'+suffix)
        for j in range(-2,3):
            for s in (-1,1):
                shell(s,worn,s*10.8,j*27.28)
        emit513('mainsSet'+suffix)


def disc(m,r,lo,hi,x,y,n=32):
    cyl(m,r*.001,lo*.001,hi*.001,x*.001,y*.001,n)


def scars(x,z,r,phase):
    for j,(m,dr,w) in enumerate((('phosphate',-1.65,.34),('oil',0,.6),('chrome',.85,.15))):
        def pt(a,u):
            return (x+(r+dr+u)*cos(a),30+(r+dr+u)*sin(a),z-.12)
        ribbon(m,pt,(phase+j*.4,phase+5.8-j*.51),w,42)


def gear(x,phase,worn):
    # Opposite gear is half a tooth out of phase. Pitch radius 13 mm.
    disc('phosphate',15.9,-17.38,-17.08,x,30)
    disc('steel807',10.78,-20.6,-17.38,x,30,48)
    for a in around(12,phase):
        def pt(u,r,z):
            return (x+r*cos(a+u),30+r*sin(a+u),z)
        def section(z):
            return [pt(-.163,10,z),pt(-.084,15,z),pt(.084,15,z),pt(.163,10,z)]
        b=section(-20.59)
        t=section(-17.39)
        quad('steel807',*b[::-1])
        quad('steel807',*t)
        for i in range(3):
            quad('plated',b[i],b[i+1],t[i+1],t[i])
    disc('agedIron',4.6,-21,-20.6,x,30,20)
    disc('zinc',3.7,-21.2,-21,x,30,20)
    if worn:scars(x,-20.6,8.4,x*.37)


def pump(worn,opened):
    def keep(m,p):
        if not opened or np.min(p[:,1])<5:return True
        return not (m in ('zinc','phosphate') or (m=='steel807' and np.max(p[:,2])<=-13.99))
    stock('oilPump',keep)
    if opened:
        # Inspection only. Lay the end plate beside the casting so you can
        # compare the wear tracks on the cover with the faces of both gears.
        ox=-72
        box('agedIron',ox*.001,.030,-.020,.064,.043,.004)
        box('nickel',ox*.001,.030,-.02025,.062,.041,.00025)
        for x in (-24,24):
            for y in (14,46):
                disc('phosphate',3.1,-20.42,-20.25,ox+x,y,16)
                disc('oil',2.4,-20.52,-20.42,ox+x,y,16)
        for x in (-13,13):
            gear(x,0 if x<0 else pi/12,worn)
            disc('steel807',12.9,-20.4,-20.25,ox+x,30)
            disc('phosphate',3.8,-20.65,-20.4,ox+x,30)
            if worn:
                scars(ox+x,-20.4,11.6,x*.22)
                scars(ox+x,-20.4,7.3,x*.3)
    if worn:
        # Fine metallic debris in the suction port. Keep the drive pad clean.
        for j,(m,r) in enumerate((('agedIron',10.8),('oil',9.5))):
            start=len(verts)
            disc(m,r,21,21.25+j*.12,0,0,24)
            for i in range(start,len(verts)):
                x,y,z=verts[i]
                verts[i]=(x,-z,y-.027)
                x,y,z=normals[i]
                normals[i]=(x,-z,y)
        for j in range(15):
            t=2*pi*j/15
            r=4.8+2.6*sin(t*8)
            ribbon(('plated','grain','nickel')[j%3],
                   lambda u,w:(r*cos(t)+u,-21.54,r*sin(t)-27+w+.48*u),(-.92,.92),.28,4)
    emit513('oilPump'+('Open' if opened else '')+('Worn' if worn else ''))


if __name__=='__main__':
    pump(True,False)
    pump(False,True)
    pump(True,True)
    mains()
    for s in ('','325','375','400'):
        crank('crankshaft'+s)


