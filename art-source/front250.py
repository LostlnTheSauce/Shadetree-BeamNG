
"""353 alternator drive: slotted bracket, V pulleys and textured V-belts. mm unless noted.
Run from the repo root:  python front250.py        (rebuild, verify, roll back on failure)
                         python front250.py --check (verify the files already on disk)
Assumptions and scope
* Run after accessories300, details155, front1100, service2000 and native155; they overwrite these IDs.
* Datums come from Lua: belt plane Y=430, pitch radii 61/52/32, alternator bolts at Y=390.
* The alternator pulley is baked into auxAlternator. Only that pulley is replaced; the casing triangles
  are copied as they are. alt155 and altStud150 are only read. Balancer, timing gears and motion Lua stay put.
* Workshop IDs written: auxPulley auxRace auxAlternator frontBracket1100 auxBelt auxSportBelt.
  Driving IDs: sg4_alt sg4_auxBelt sg4_auxSportBelt. The car has no baked auxPulley/auxRace.
* bounds1000.lua is generated data. Only the six matching rows are refreshed. No materials are written.
* Bolt heads stay separate hex105 parts, so there are no false heads on the bracket.
* The bolt centres leave little room beside the case. The strap may touch the cast ribs, as the old one did.
* The laptop thumbnails in geometry.js keep the old shapes.
Use --check for automated fit verification. Manual player feedback is still needed.
Still open: tests/front1100.py, tests/check240.py engine, and an in-game look with inspection off first
(aim at both alternator bolts, lift and refit the belt, check fan clearance and the running belt).
"""
import os, re, sys
from pathlib import Path
from xml.etree import ElementTree as ET
os.chdir(Path(__file__).resolve().parent)
# Shared helpers only: axial, press, L, C, T, pin, curve, tri, save. Stops before any part is built.
exec(Path('front1100.py').read_text().split('# Drawn-steel cover shell')[0])
import bounds1000

car=Path('mod/vehicles/barstow')
lua=Path('mod/lua/ge/extensions/shadetree')
STAND='auxPulley auxRace auxAlternator frontBracket1100 auxBelt auxSportBelt'.split()
DRIVE='alt auxBelt auxSportBelt'.split()
BELTS=[('auxBelt','auxPulley',61),('auxSportBelt','auxRace',52)]
AX,AZ,CZ,RA=-226,233,-379,32      # alternator from crank, crank height, alternator pitch radius
LIP,FLOOR=5.5875,2.5              # groove half widths at pitch +3 and pitch -6.5
FEET=[(-173,285,-114),(-155,292,-224)]

def mesh(path):
    root=ET.parse(path)
    v,n=[np.array(a.text.split(),float).reshape(-1,3) for a in root.findall('.//{*}float_array')]
    return v,n,{g.get('material')[4:]:np.array(g.find('{*}p').text.split(),int)[::2]
                for g in root.findall('.//{*}triangles')}

def casing(path):
    # Everything except the pulley ahead of the front bearing. The chrome shaft nut is kept.
    v,n,groups=mesh(path)
    kept={}
    for k,ids in groups.items():
        t=v[ids].reshape(-1,3,3)
        rad=np.hypot(t[...,0],t[...,2]).max(1)
        drop=(t[...,1].min(1)>-.0086)&(k in ('dark','chrome','phosphate','steel807'))
        if k=='chrome':drop&=rad>.012
        ids=ids.reshape(-1,3)[~drop].ravel()
        if len(ids):kept[k]=(v[ids],n[ids])
    return kept

def rail(loop,y):
    return [(x*.001,y*.001,z*.001) for x,z in loop]

def sheet(m,o,i,y0,y1):
    # Flat stamping with a real opening. Both loops run counterclockwise in XZ.
    press(m,[rail(o,y0),rail(o,y1),rail(i,y1),rail(i,y0),rail(o,y0)])

def hole(loop,x,z,r):
    return [(x+(a-x)*r/np.hypot(a-x,b-z),z+(b-z)*r/np.hypot(a-x,b-z)) for a,b in loop]

def sheave(m,R,g,front):
    # Closed rim around an open 36 degree groove. The front shoulder hides the moving belt mark.
    axial(m,0,0,[(R+3,g+LIP),(R+3,g+6.6),(R+2,g+7.6),(R+2,front),(R-9.5,front),(R-9.5,g-4.5),
                 (R+1.4,g-7.4),(R+3,g-6.6),(R+3,g-LIP)],64)
    axial('steel807',0,0,[(R+3,g-LIP),(R-6.5,g-FLOOR),(R-6.5,g+FLOOR),(R+3,g+LIP)],64)

def crank(name,R,hr,body,hub):
    # Rear register sits on the balancer hub at Y=414. Six open windows in the web.
    sheave(body,R,-14,-2)
    axial(hub,0,0,[(0,-23),(15,-23),(15,-30),(hr-2,-30),(hr,-28),(hr,-10),(22,-5),(21,10),(20,12),(0,12)],48)
    r0,r1,A=hr-1.5,R-8.5,pi/6
    edge=[(r1,a) for a in np.linspace(-A,A,13)]+[(r,A) for r in np.linspace(r1,r0,8)[1:-1]]
    edge+=[(r0,a) for a in np.linspace(A,-A,13)]+[(r,-A) for r in np.linspace(r0,r1,8)[1:-1]]
    mid=(hr+R-9.5)/2
    for q in around(6):
        o=[(r*cos(a+q),r*sin(a+q)) for r,a in edge]
        sheet(body,o,hole(o,mid*cos(q),mid*sin(q),(R-9.5-hr)/2-3),-17,-14)
    axial('steel807',0,0,[(0,12),(15,12),(15,13.2),(0,13.2)],32)
    axial('zinc',0,0,[(0,13.2),(11.5,13.2),(12,14),(12,19),(11,20),(0,20)],6)
    save(name)

def alternator(kept):
    for k,(v,n) in kept.items():
        faces.setdefault('stg_'+k,[]).extend(range(len(verts),len(verts)+len(v)))
        verts.extend(v);normals.extend(n)
    sheave('phosphate',RA,1,20)
    axial('phosphate',0,0,[(0,-8),(14,-8),(14,-3.5),(23,-3.5),(23,19),(13,19),(13,21),(0,21)],40)
    save('auxAlternator')

def slot(lo,hi,A0=-.20,A1=.31):
    # Lobe on the 148 mm swing about the pivot bolt. lo/hi are the inner and outer margins.
    p=[]
    for end,other,s in ((A1,A0,1),(A0,A1,-1)):
        for f in np.linspace(0,pi,12):
            c=s*cos(f)
            p.append((end+s*max(lo,hi)*sin(f)/148,148+c*(hi if c>0 else lo)))
        p+=[(a,148-lo if s>0 else 148+hi) for a in np.linspace(end,other,16)[1:-1]]
    return [(-152-r*cos(a),-146+r*sin(a)) for a,r in p[::-1]]

def lifted(loop):
    # Rolled outer lip fades out round the ends of the strap.
    return [(x*.001,(389+2*np.clip((np.hypot(x+152,z+146)-150)/9.4,0,1))*.001,z*.001) for x,z in loop]

def channel(m,path,across,w):
    # Folded U section, open side away from the alternator, with closed ends.
    sec=[(-w,0),(w,0),(w,5),(w-2.4,5),(w-2.4,2.4),(2.4-w,2.4),(2.4-w,5),(-w,5)]
    p=curve(path)
    rows=[]
    for i,c in enumerate(p):
        t=p[min(i+1,len(p)-1)]-p[max(i-1,0)]
        t=t/np.linalg.norm(t)
        u=np.array(across,float)
        u-=t*(u@t);u/=np.linalg.norm(u)
        rows.append([(c+a*u+b*np.cross(u,t))*.001 for a,b in sec])
    press(m,rows)
    for q in ((0,1,4,5),(1,2,3,4),(5,6,7,0)):
        a,b,c,d=[rows[0][i] for i in q]
        tri(m,a,b,c);tri(m,a,c,d)
        a,b,c,d=[rows[-1][i] for i in q]
        tri(m,a,c,b);tri(m,a,d,c)

def bracket():
    o,l,s=slot(9,13.4),slot(8.4,11.4),slot(4.4,4.4)
    press('steel807',[rail(o,386.5),lifted(o),lifted(l),rail(l,389),rail(s,389),rail(s,386.5),rail(o,386.5)])
    # Pivot eye is narrow beside the case and wide where the arm joins it.
    eye=[((12.5+3.5*cos(a-.9))*cos(a)-152,(12.5+3.5*cos(a-.9))*sin(a)-146) for a in around(32)]
    sheet('steel807',eye,hole(eye,-152,-146,4.4),386.5,389)
    for x in (-300,-152):
        axial('phosphate',x,-146,[(4.4,358),(9,358),(9,386.5),(4.4,386.5),(4.4,358)],28)
        axial('zinc',x,-146,[(4.4,389),(10.6,389),(10.6,390),(4.4,390),(4.4,389)],28)
    channel('steel807',[(-146,387,-137),(-147,352,-126),(-161,314,-112),FEET[0]],(-.42,0,.9),8)
    channel('phosphate',[(-299,387.5,-186),(-299,318,-186)],(.48,0,-.88),8)
    channel('phosphate',[(-300,326,-146),(-290,320,-197),(-226,310,-231),FEET[1]],(0,1,0),11)
    axial('phosphate',-173,-114,[(0,282),(10,282),(10,285),(0,285)],24)
    save('frontBracket1100')

def belt(name,R):
    # Same pitch line as motion806.lua, sampled evenly so the raised ribs close up at the seam.
    D=np.hypot(AX,AZ);phi=np.arctan2(AZ,AX);th=np.arccos((R-RA)/D)
    wrap,run,small=R*(2*pi-2*th),D*sin(th),RA*2*th
    total=wrap+2*run+small
    count=4*round(total/11)
    rows=[]
    for i in range(count):
        s=total*i/count
        if s<wrap:a,f,arc=phi+th+s/R,0,True
        elif s<wrap+run:a,f,arc=phi-th,(s-wrap)/run,False
        elif s<wrap+run+small:a,f,arc=phi-th+(s-wrap-run)/RA,1,True
        else:a,f,arc=phi+th,1-(s-wrap-run-small)/run,False
        r=R+(RA-R)*f
        h=3.5+(.5 if i%4 in (1,2) else 0)
        # Clockwise in radius/depth. 36 degree flanks, flat back land and transverse ribs.
        rows.append([((AX*f+(r+d)*cos(a))*.001,(430+y)*.001,(CZ+AZ*f+(r+d)*sin(a))*.001) for d,y in
            [(-4.5,3),(3.1,5.47),(3.5,5.1),(3.5,4.2),(h,3.8),(h,-3.8),(3.5,-4.2),(3.5,-5.1),(3.1,-5.47),(-4.5,-3)]])
    press('epdm',rows+rows[:1])
    save(name)

def driving():
    # Canonical native155 mounts. Finer cells and split normals, except on the alternator casing.
    src=Path('native155.py').read_text()
    old='cells=np.rint(v[ix]/step).astype(int)'
    new=("fine=name!='alt' or mat[4:] in ('steel807','phosphate','zinc');"
         "cells=np.rint(np.c_[v[ix]/.0001,n[ix]*16] if fine else v[ix]/step).astype(int)")
    assert old in Path('native400.py').read_text() and 'exec(source,ns)' in src
    ns={'__name__':'front250','OLD':old,'NEW':new}
    exec(src[:src.index('for name in (')].replace('exec(source,ns)','source=source.replace(OLD,NEW)\nexec(source,ns)'),ns)
    exec(src[src.index('import re\n'):src.index("add('sump','sumpLoose1100'")],ns)
    for k in DRIVE[1:]:ns['add'](k,k)
    ns['ns']['emit']()

def refresh():
    path=lua/'bounds1000.lua'
    text=path.read_text(encoding='utf8')
    for k in STAND:
        p=np.array(bounds1000.positions(out/f'stg_{k}.dae'))
        lo,hi=p.min(0),p.max(0)
        vals=[(lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2],*(hi-lo)]
        row='  ["%s"]={%s},'%(k,','.join(a+'='+bounds1000.num(b) for a,b in zip('xyzwlh',vals)))
        text,n=re.subn(r'(?m)^  \["%s"\]=\{.*\},$'%k,lambda _:row,text)
        assert n==1,k
    path.write_text(text,encoding='utf8',newline='\n')

def seated(b,pulley,x,z,R,plane,side):
    # Measure the groove from the saved pulley, then test the saved belt inside it.
    p=mesh(out/f'stg_{pulley}.dae')[0]-[0,plane,0]
    b=b-[x,.430,z]
    pr,rho=np.hypot(p[:,0],p[:,2]),np.hypot(b[:,0],b[:,2])
    at=[R-.0065,R+.003]
    wall=[abs(p[(abs(pr-q)<2e-5)&(abs(p[:,1])<.006),1]).max() for q in at]
    near=rho<at[1]+.0002
    gap=np.interp(rho[near],at,wall)-abs(b[near,1])
    assert .00005<gap.min()<.0003,(pulley,'flank clearance',gap.min())
    far=side*(b[:,0]*AX+b[:,2]*AZ)/np.hypot(AX,AZ)>.5*rho
    assert abs(rho[far].min()-R+.0045)<1e-4 and abs(rho[far].max()-R-.004)<1e-4,(pulley,'belt depth or ribs')

def verify(before=None):
    motion,sockets,front=[(lua/f).read_text(encoding='utf8') for f in ('motion806.lua','accessories.lua','front1100.lua')]
    assert 'belt(.061),belt(.052)' in motion
    assert 'pulley={0,.444,-.379' in sockets and 'alt={-.226,.429,-.146}' in sockets
    for name,pulley,R in BELTS:
        v,_,f=mesh(out/f'stg_{name}.dae')
        seated(v,pulley,0,CZ*.001,R*.001,-.014,-1)
        seated(v,'auxAlternator',AX*.001,(CZ+AZ)*.001,RA*.001,.001,1)
        w,_,g=mesh(car/f'sg4_{name}.dae')
        v=v*[-1,-1,1]+[0,-1.20,.750]
        assert np.allclose([v.min(0),v.max(0)],[w.min(0),w.max(0)],atol=1.1e-4),name+' driving position'
        assert len(f['epdm'])==len(g['epdm']),name+' lost detail in the driving copy'
    b=mesh(out/'stg_frontBracket1100.dae')[0]
    points=re.search(r'alt=\{.*?points=\{(.*?)\}\}',front,re.S)[1]+'}'
    for item in re.findall(r'\{([^}]+)\}',points):
        x,y,z=map(float,item.split(','))
        rho=np.hypot(b[:,0]-x,b[:,2]-z)
        assert abs(b[rho<.0107,1].max()-y)<1e-5,'bolt seat moved'
        assert rho[b[:,1]>y-.013].min()>.0041,'bolt shank blocked'
    for foot in FEET:assert np.linalg.norm(b-np.array(foot)*.001,axis=1).min()<.012,'block attachment moved'
    alt,native=mesh(out/'stg_auxAlternator.dae')[2],mesh(car/'sg4_alt.dae')[2]
    for k in ('alloy','brass','nickel','rubber','red'):assert len(alt[k])==len(native[k]),k+' casing changed in car'
    if before:
        after=casing(out/'stg_auxAlternator.dae')
        assert after.keys()==before.keys()
        for k in before:assert all(np.array_equal(p,q) for p,q in zip(before[k],after[k])),k+' casing changed'
    slots=(car/'stg400_installed.jbeam').read_text()
    assert all(f'"sg4_{k}"' in slots for k in DRIVE)
    print('PASS belt seating and ribs, bolt seats, slot clearance, block mounts, casing, driving copies')

if __name__=='__main__':
    if '--check' in sys.argv:verify();sys.exit()
    palettes=[out/'main.materials.json',car/'sg4.main.materials.json']
    touched=[out/f'stg_{k}.dae' for k in STAND]+[car/f'sg4_{k}.dae' for k in DRIVE]+[lua/'bounds1000.lua']
    saved={p:p.read_bytes() for p in touched+palettes}
    try:
        kept=casing(out/'stg_auxAlternator.dae')
        crank('auxPulley',61,31,'dark','phosphate')
        crank('auxRace',52,24,'nickel','alloy')
        alternator(kept)
        bracket()
        for name,_,R in BELTS:belt(name,R)
        driving()
        refresh()
        verify(kept)
        assert all(p.read_bytes()==saved[p] for p in palettes),'materials changed'
    except BaseException:
        for p,data in saved.items():p.write_bytes(data)
        print('FAILED. Original files restored.')
        raise

