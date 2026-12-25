"""Run after drivetrain160. Keep mounted offsets and use close-up internal
assemblies on Alt I only. Worn discs have circumferential scoring, exposed
rivets and glazed patches. Joint wear is concentrated at the trunnions.
"""
from pathlib import Path
exec(Path('bottomWear513.py').read_text(encoding='utf8').split('def crank(')[0])


def wear_arc(m,r,w,z,phase,length):
    def pt(t,v):return ((r+v)*cos(t),(r+v)*sin(t),z)
    ribbon(m,pt,(phase,phase+length),w,max(6,int(28*length)))


def clutch(i):
    name='u5clutch'+str(i)
    stock(name)
    if i==3:
        # Limit the wear to the six separate friction pucks.
        for a in around(6):
            for m,r,w in [('oil',84,2.2),('plated',90,1),('agedIron',92,1.2),
                          ('phosphate',108,3.5),('patina',112,2.4),('chrome',115,.5)]:
                wear_arc(m,r,w,13.27,a-.22,.44)
            radial('phosphate',a,.099,.0132,.014,.027,.00045)
            radial('nickel',a,.099,.01366,.009,.01,.00048)
    else:
        z=.024 if i==4 else .011
        for sign,face in ((-1,0),(1,z)):
            for m,r,w in [('agedIron',84,3.8),('plated',88,1.3),('phosphate',91,1.4),
                          ('oil',94,1.1),('patina',109,3.2),('nickel',113,.9),
                          ('phosphate',116,2.1)]:
                for j in range(3):
                    a=r*.071+j*2*pi/3
                    wear_arc(m,r,w,face*1000+sign*.39,a,1.97)
            for a in around(14):
                start=face+.00012 if sign>0 else face-.00049
                cyl('grain',.0054,start,start+.00042,.103*cos(a),.103*sin(a),12)
    emit513(name+'Worn')


def shaft(i,installed,broken=False):
    name=('u5tube160' if installed else 'u5shaft')+str(i)
    r=(38,44,46)[i-1]
    stock(name,lambda m,p:not broken or np.ptp(p[:,2])<1000)
    # Fretted bearing cups and grease escape at both cross joints.
    for t in ([.055,1.215] if installed else [.055,1.33]):
        for side in (-1,1):
            start=len(verts)
            for m,lo,hi,diam in [('oil',40,45,21),('patina',45,49,20),
                                ('grain',49,50,19.8),('phosphate',50,52,20.4)]:
                ring(m,.017,diam*.001,lo*.001,hi*.001,16)
            for j in range(start,len(verts)):
                x,y,z=verts[j]
                verts[j]=(side*z,y,t-side*x)
                x,y,z=normals[j]
                normals[j]=(side*z,y,-side*x)
    if broken:
        # A jagged split through the tube wall. Leave the flanges on their
        # original axes so the retaining bolts and detach action still line up.
        for s in (-1,1):
            for j in range(25):
                a=j*pi/12
                fracture=891+25*s+14*sin(7*a)+6*cos(11*a)
                z=110 if s<0 else 1151
                def pt(rad,v):return (rad*cos(a),rad*sin(a),v)
                row=[pt(r,z),pt(r,fracture-12*s),pt(r,fracture),pt(r-3,fracture),pt(r-3,z)]
                if j:
                    for k,m in enumerate((('dark','alloy','ash')[i-1],'phosphate','plated','dark')):
                        q=[prev[k],row[k],row[k+1],prev[k+1]]
                        quad(m,*(q if s<0 else q[::-1]))
                prev=row
    emit513(name+('Broken' if broken else 'Worn'))


def joint(worn):
    # Cross with cups drawn back to expose the needle bearing tracks.
    cyl('agedIron',.022,-.016,.016,count=20)
    cyl('brass',.006,.016,.025,count=6)
    for a in around(4):
        start=len(verts)
        cyl('steel807',.013,.011,.044,count=24)
        ring('phosphate',.012,.018,.016,.021,24)
        cyl('ash',.017,.046,.06,count=24)
        ring('nickel',.016,.018,.046,.049,24)
        if worn:
            ring('patina',.012,.0134,.021,.03,24)
            for b in around(14):
                radial('oil',b,.0133,.022,.00065,.002,.018+.002*sin(7.3*b))
                radial('plated',b+.093,.0133,.025,.00055,.00048,.015)
        for j in range(start,len(verts)):
            for v in (verts,normals):
                x,y,z=v[j]
                v[j]=(z*cos(a)-y*sin(a),z*sin(a)+y*cos(a),-x)
    emit513('u5joint'+('Worn' if worn else ''))


def pack(worn):
    # Alternating internally splined frictions and external-tab steels.
    for j in range(4):
        z=-.024+j*.012
        m='agedIron' if worn else 'nickel'
        ring(m,.049,.084,z,z+.004)
        for a in around(12):radial(m,a,.086,z,.007,.01,.004)
        ring('steel807',.047,.079,z+.005,z+.007)
        for a in around(24):radial('steel807',a,.045,z+.005,.006,.005,.002)
        for a in around(24):
            def pt(t,r):return (r*cos(t),r*sin(t),z*1000+9)
            mat='oil' if worn else 'grain'
            quad(mat,pt(a,51),pt(a,79),pt(a+.24,79),pt(a+.24,51))
    if worn:
        for m,r,w in [('agedIron',55,2.9),('nickel',59,.75),('patina',62,1.7),
                      ('phosphate',67,3.1),('plated',71,1),('patina',75,1.8)]:
            wear_arc(m,r,w,21.34,r*.3,5.25)
    emit513('u5autoPack'+('Worn' if worn else ''))


if __name__=='__main__':
    for i in range(1,5):clutch(i)
    for i in range(1,4):
        if i<3:shaft(i,False)
        shaft(i,True)
        shaft(i,True,True)
    for worn in (True,False):
        joint(worn)
        pack(worn)

