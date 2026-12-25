"""Make the visible wear variants from the final workshop meshes, using their own origins.

Run python wear510.py from the Shadetree root after any machining/art generators.
Source dimensions below in mm. No change to original meshes or materials.

Observed features, all modeled from scratch:
* Hot gas channel across valve margin (Motorservice, Valve damage and causes)
  https://www.ms-motorservice.com/int/en/technipedia/valve-damage-and-causes-305/
* HE lifter loss represented by recess/travel of the plunger, not a universal rust color
  https://charm.li/Ford/2010/Ranger%202WD%20L4-2.3L/Repair%20and%20Diagnosis/Engine%2C%20Cooling%20and%20Exhaust/Engine/Testing%20and%20Inspection/Component%20Tests%20and%20General%20Diagnostics/Valve%20Train%20Analysis%20-%20Hydraulic%20Lash%20Adjusters/
* Fire ring failure opens a path for combustion gas
  https://www.felpro.com/gaskets-101/can-you-drive-your-vehicle-with-a-blown-head-gasket.html
* Scored bearing shells (MAHLE, p52)
  https://www.mahle-aftermarket.com/media/homepage/facelift/media-center/workshop/schadensbroschuere_englisch_final.pdf#page=52
* One-sided seizure on the thrust face, longitudinal transfer of material
  https://www.ms-motorservice.com/MediaAssets/piston-damage-recognising-and-rectifying_51730.pdf#page=17
"""
from pathlib import Path
from xml.etree import ElementTree as ET
from math import atan2, hypot
import json

exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
rng=np.random.default_rng(510)


def stock(name,keep=lambda m,p:True):
    """Reuse the production triangle soup verbatim, including its split normals."""
    doc=ET.parse(out/f'stg_{name}.dae')
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    for group in doc.findall('.//{*}triangles'):
        key=group.attrib['material']
        t=np.fromstring(group.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2)
        for g in t:
            xyz=v[g[:,0]]
            if keep(key[4:],xyz*1000):
                faces.setdefault(key,[]).extend(range(len(verts),len(verts)+3))
                verts.extend(xyz)
                normals.extend(n[g[:,1]])


def quad(m,a,b,c,d):
    a,b,c,d=np.asarray([a,b,c,d])*.001
    tri(m,a,b,c)
    tri(m,a,c,d)


def ribbon(m,path,ab,width,n=10):
    """Small double-sided marks taper to a point at each end."""
    old=None
    for t in np.linspace(0.,1.,n+1):
        length=ab[0]*(1-t)+ab[1]*t
        w=width*sin(pi*t)**.55
        row=[path(length,side*w) for side in (-1,1)]
        if old:
            quad(m,*old,*row[::-1])
            quad(m,*row,*old[::-1])
        old=row


def valve(j=None):
    # Recut the face. The taper and margin physically recede into a channel.
    # The jogged stem path through the engine casting stays exactly as machined.
    if j is None:
        model='valve'
        x=y=0
        r=21.5
        z=-90
        stock(model,lambda m,p:p[:,2].min()>=-74.5001)
    else:
        model=f'valveInstalled250_{j+1}'
        x=-26
        y=(j//2-1.5)*137+13+(-21.5 if j%2==0 else 21.5)-(j-3.5)*68
        r=20.3 if j%2==0 else 17.7
        z=-88
        stock(model,lambda m,p:p[:,2].min()>=-74.0001)
    last=None
    # Cut direction clear of the neighbouring valve. Narrow black track
    # crosses the silver contact band, widening on the underside.
    for i in range(81):
        a=2*pi*i/80
        theta=abs(atan2(sin(a+.76),cos(a+.76)))
        groove=max(0,1-(theta/.36)**1.28)**2
        loss=groove*(7.6+.68*cos(58*a)+.31*sin(90*a))
        def ring(radius,d,depth=1):
            R=radius-loss*depth
            return (x+R*cos(a),y+R*sin(a),z+d)
        row=[ring(0,1,0),ring(r-9.5,1,0),ring(r-7,.72,.35),ring(r-4.5,.21,.71),
             ring(r-2,0,.95),ring(r-.6,0),ring(r,.64),ring(r,3.3),
             ring(r-2.85,6.15,.84),ring(r-5.4,7.5,.68),ring(7,10,.19),ring(5,12,0),
             ring(4.2 if j is None else 4,15.5 if j is None else 15,0)]
        if last:
            for k,mat in enumerate(('phosphate','agedIron','agedIron','patina','steel807',
                                    'plated','steel807','nickel','agedIron','patina','steel807','steel807')):
                if 2<=k<=9:
                    if theta<.28:mat='oil' if k not in (4,5,7) else 'rubber'
                    elif theta<.42: mat='grain' if k%2 else 'patina'
                    elif theta<.61: mat='agedIron'
                quad(mat,last[k],row[k],row[k+1],last[k+1])
        last=row
    save(model+'Worn510')


def lifter(name,sink):
    # Same body and oil band as valve241. The normal, pressed, leaking and
    # leaking-pressed sockets bottom at different heights inside the sleeve.
    def section(m,rings):
        lathe(m,[(r*.001,z*.001) for r,z in rings],count=24)
    section('steel807',[(0,0),(10.35,0),(11,.65),(11,24),(10.25,24.75)])
    section('phosphate',[(10.25,24.75),(10.25,32.25)])
    section('steel807',[(10.25,32.25),(11,33),(11,51.5),(10.5,52)])
    section('nickel',[(10.5,52),(9.1,52),(8.8,51.7)])
    ledge=min(50.6,51.4-sink)
    section('oil',[(8.8,51.7),(8.8,ledge),(7,ledge),(7,52.2-sink)])
    section('zinc',[(7,52.2-sink),(6.2,53-sink),(4.35,53-sink),(3.7,52.35-sink)])
    section('phosphate',[(3.7,52.35-sink),(3.1,50.5-sink),(1.75,49.2-sink),(0,49-sink)])
    save(name)


def gasket():
    # The middle two combustion rings have burnt through to each other.
    # Clip every affected layer so light passes through the gap on both faces.
    def clip(poly,axis,s,limit):
        kept=[]
        a=poly[-1]
        for b in poly:
            da=s*(a[axis]-limit);db=s*(b[axis]-limit)
            if (da<0)!=(db<0):kept.append(a+(b-a)*da/(da-db))
            if db>=0: kept.append(b)
            a=b
        return kept
    def cut(m,pts):
        if pts[:,1].max()<=-10 or pts[:,1].min()>=36 or pts[:,0].min()>=6 or pts[:,0].max()<=-6:return True
        for side in (-1,1):
            part=clip(pts,0,side,side*6)
            for i in range(1,len(part)-1):
                tri(m,part[0]*.001,part[i]*.001,part[i+1]*.001)
        return False
    stock('headSeal',cut)
    for side in [-1,1]:
        # The ragged, carbonized throat of the burn. Wind across the sheet,
        # returning up the cut edge so neither side appears paper-thin.
        last=None
        for j in range(25):
            t=j/24
            y=13+16.06*(2*t-1)
            x=6-(.94+2.9*sin(t*pi)**2+rng.uniform(-.55,.55))
            bands=[(6,-.12),(x,-.12),(x,3.38),(6,3.38)]
            row=[(side*a,y,h) for a,h in bands]
            if last:
                for k,m in enumerate(['oil','agedIron','oil']):
                    q=[last[k],row[k],row[k+1],last[k+1]]
                    quad(m,*(q if side==-1 else q[::-1]))
            last=row
        for z in [-.18,3.45]:
            for k in range(3):
                def mark(y,w):
                    x=side*(6+(1+.09*sin(y*1.1)+.15*sin(y*.27))*[5,3.55,1.8][k]+w)
                    return (x,y,z+(-1 if z<0 else 1)*k*.08)
                ribbon(['patina','agedIron','oil'][k],mark,(-5,31),[5,3.55,1.8][k],26)
    save('headSealWorn510')


def bearing(name):
    # Copper is exposed on the running surface alone. Keep the big-end bore
    # radius and chamfers. The opposite end of the bearing stays bright.
    if name!='bearingPair':
        stock(name,lambda m,p:m!='nickel')
        shells=[(-1,0,25,26.5,10.9)]
    else:
        shells=[(s,s*8,24.5,27.5,9.55) for s in (-1,1)]
    for sign,z0,ri,ro,w in shells:
        def xyz(a,r,y):
            return (r*cos(a),y,z0+sign*r*sin(a))
        # Independently faceted wear bands allow a feathered edge at both
        # shoulders of the loaded area without offset decals on the journal.
        end=None
        for j in range(33):
            a=j*pi/32
            k=max(0,1-abs(a-1.4)/1.25)**.47
            track=k*(w*.82+.67*sin(23*a))
            row=[xyz(a,ri,-w),xyz(a,ro,-w),xyz(a,ro,w),xyz(a,ri,w)]
            if end:
                for i in range(3):
                    q=[end[i],end[i+1],row[i+1],row[i]]
                    quad('nickel',*(q if sign==1 else q[::-1]))
            elif sign==1:quad('nickel',*row[::-1])
            else:quad('nickel',*row)
            if j==32:quad('nickel',*(row if sign==1 else row[::-1]))
            end=row
            # Inside surface, from negative Y to positive Y.
            f=[-w,-track,-.93*track,-.8*track,-.75*track,-.55*track,-.45*track,
               -.27*track,-.24*track,.18*track,.22*track,.31*track,.52*track,
               .63*track,.68*track,.89*track,track,w]
            cur=[xyz(a,ri,y) for y in f]
            if j:
                for i,m in enumerate(('nickel','plated','patina','oil','grain','plated',
                                      'grain','oil','grain','patina','oil','grain','patina',
                                      'steel807','grain','plated','nickel')):
                    q=[prev[i],cur[i],cur[i+1],prev[i+1]]
                    quad(m,*(q if sign==1 else q[::-1]))
            prev=cur
    save(name+'Worn510')


def scores(wall=False):
    if not wall: stock('piston')
    # Parallel tearing on the thrust face, bright lips facing dark scores.
    # Cylinder strips remain clear of the largest fitted piston at all angles.
    for i in range(34):
        a=-.56+.032*i+rng.uniform(-.012,.012)
        r=51.53-rng.uniform(0,.19) if wall else 50.07+rng.uniform(0,.22)
        def streak(z,w):
            return (r*cos(a+w),r*sin(a+w),z)
        start,end=(-rng.uniform(86,132),-rng.uniform(2,27)) if wall else (-rng.uniform(12,26),rng.uniform(5,18))
        if i%3==2:start+=8
        ribbon(rng.choice(['oil','scuff','nickel','phosphate','agedIron']),streak,(start,end),rng.uniform(.006,.023),5)
    if wall:
        save('boreScore510')
        return
    # Fracture leaves a dark branching path past the top ring. The varnish
    # layers in shortblock.lua can still add their own carbon independently.
    breaks=[[(48.7,-5),(45,-4.8),(43,-6),(40,-6.5),(38,-5),(35,-3.7),(31,-4.2),(30,-2),(25,.4),(21,0),(16,1.4),(12,.5)],
            [(38,-5),(35,-7.8),(31,-8.9),(28,-11.5),(22,-13.4)],
            [(25,.4),(24,3.4),(19,5.1),(17,7.5)]]
    for i,path in enumerate(breaks):
        h=40.14+.035*i  # Carbon speckles reach 40.01. Keep the break visible through the film.
        def fracture(t,w):
            j=min(int(t),len(path)-2)
            x,y=np.array(path[j])+(np.array(path[j+1])-path[j])*(t-j)
            return x,y+w,h
        # Exposed aluminium along the lip of the channel catches light on a dirty crown.
        ribbon('aluminium111',lambda t,w:fracture(t,w+.54)[:2]+(h-.07,),(0,len(path)-1),1.16 if i==0 else .62,len(path)-1)
        ribbon('rubber',fracture,(0,len(path)-1),1.07 if i==0 else .61,len(path)-1)
    save('pistonWorn510')


if __name__=='__main__':
    valve()
    for index in range(8): valve(index)
    lifter('lifterPressed510',.32)
    lifter('lifterWorn510',2.65)
    lifter('lifterWornPressed510',6.15)
    gasket()
    for model in ('rodCapLoose1100','rodCapWork1100','bearingPair'):bearing(model)
    scores()
    scores(True)

