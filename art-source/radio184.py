"""Shop radio, 1.8.4. Millimetres, front faces -Y, stands on z 0.
radio184 body, radioLit184 dial light, radioNeedle184 tuning pointer (moved
along X by the game), radioVolume184 knob (turned by the game, own centre).
../render143/runtime/python.exe radio184.py     safe to run again"""
import json
from pathlib import Path
root=Path('mod/art/shapes/shadetree_grant')
p=root/'charger184.main.materials.json';j=json.loads(p.read_text())
j['stg_amber184']={'name':'stg_amber184','mapTo':'stg_amber184','version':1.5,'Stages':[{'baseColorFactor':[1,.62,.2,1],'metallicFactor':0,'roughnessFactor':.4,'emissive':True,'emissiveFactor':[1,.5,.12]},{},{},{}],'class':'Material'}
p.write_text(json.dumps(j,indent=1))
s=open('charger184.py',encoding='utf8').read()
exec(s[:s.index('RELIEF=')])
F=-58
def body():
    for x in(-128,128):
        for y in(-38,38):turn('rubber',(x,y,0),[(0,9),(2,11),(8,10)],Z,16)
    # painted case, rounded all round, with a separate back
    prism('teal807',rrect(0,101,340,186,30,10),52,-52,'y',7)
    prism('dark',rrect(0,101,322,168,24,8),58,50,'y',3)
    for i in range(7):prism('rubber',rrect(-60,62+i*12,130,5,2.4,4),59,57.5,'y')
    for x in(-146,146):
        for z in(32,170):screw((x,58,z),YV,3)
    # chrome band, then the ivory face set into it
    prism('chrome',rrect(0,101,330,176,26,10),-50,-55,'y',2)
    prism('ivory',rrect(0,101,318,164,21,10),-54,F,'y',1.5)
    # speaker: dark cloth behind raised slats, chrome bezel
    c=(-72,98);prism('rubber',rrect(c[0],c[1],152,128,14,8),F,F-.8,'y')
    ringp=[rrect(c[0],c[1],w,h,r,8) for w,h,r in((160,136,18),(160,136,18),(152,128,14),(152,128,14))]
    ys=(F,F-4,F-4,F)
    n=len(ringp[0])
    for q in range(3):
        A=[bm.verts.new((a,ys[q],b)) for a,b in ringp[q]];B=[bm.verts.new((a,ys[q+1],b)) for a,b in ringp[q+1]]
        if 'chrome' not in materials:materials.append('chrome')
        for i in range(n):
            f=bm.faces.new([A[i],A[(i+1)%n],B[(i+1)%n],B[i]]);f.material_index=materials.index('chrome');f.normal_update()
            m=f.calc_center_median();out=V((0,-1,0)) if q==1 else V((m.x-c[0],0,m.z-c[1]))*(1 if q==0 else -1)
            if f.normal.dot(out)<0:f.normal_flip()
    for i in range(11):prism('ivory',rrect(c[0],c[1]-55+i*11,146,5.2,2.5,4),F-.5,F-3.4,'y',1)
    prism('chrome',rrect(c[0]+50,c[1]-46,34,12,3),F-3.2,F-5,'y',.6);label('ALDER',c[0]+50,c[1]-46,6,'rubber',F-5)
    # slide rule dial
    x,z=84,140
    prism('chrome',rrect(x,z,142,58,9),F,F-4,'y',1.4);prism('512_dark',rrect(x,z,132,48,5),F-3.8,F-4.6,'y')
    for k,(t,zz) in enumerate((('AM',z+13),('FM',z-13))):
        label(t,x-59,zz,7,'ember',F-4.6)
        for i,v in enumerate((('54','60','70','90','120','160'),('88','92','96','100','104','108'))[k]):label(v,x-40+i*19.5,zz,6.4,'ivory',F-4.6)
    for i in range(26):
        h=6 if i%5==0 else 3.4;xx=x-40+i*3.9
        prism('ivory',[(xx-.4,z-h/2),(xx+.4,z-h/2),(xx+.4,z+h/2),(xx-.4,z+h/2)],F-4.6,F-4.9,'y')
    # tuning knob, volume seat, band switch
    knob(V((122,F,66)),25)
    turn('chrome',(48,F,66),[(0,22),(1.5,22)],FV,36);label('VOLUME',48,34,6,'rubber',F);label('TUNING',122,34,6,'rubber',F)
    for a in range(-135,136,27):
        r=radians(90-a);p=V((48+25*cos(r),F,66+25*sin(r)));pin('rubber',p,p+FV*.5,1,6)
    prism('rubber',rrect(85,74,9,24,2),F,F-1.2,'y',.4);prism('chrome',rrect(85,80,7,9,1.5),F-1,F-6,'y',.8);label('AM',85,92,5,'rubber',F);label('FM',85,56,5,'rubber',F)
    # folded handle with a wrapped grip, on two pivots
    for sx in(-1,1):
        pin('chrome',(sx*170,0,150),(sx*177,0,150),9,24);pin('dark',(sx*177,0,150),(sx*179,0,150),4,12)
    tube('chrome',[(-175,0,150),(-175,2,196),(-160,3,216),(160,3,216),(175,2,196),(175,0,150)],3.6,12,4)
    pin('rubber',(-74,3,216),(74,3,216),8,20)
    for i in range(13):ring('rubber',(-68+i*11.3,3,216),XV,3,8.8,7.6,18)
    # telescopic aerial, left up and leaning
    b=V((140,36,190));d=V((.36,.12,1)).normalized();turn('chrome',b,[(0,9),(4,9),(9,6)],Z,20)
    at=b+Z*7
    for r,L in((3.1,120),(2.3,110),(1.5,100)):pin('chrome',at,at+d*L,r,12);at=at+d*(L-2)
    ball(at,3.2,'chrome',8)
def knob(k,r):
    turn('chrome',k,[(0,r-1),(3,r-1),(4,r-3)],FV,40);n=48
    loft('dark',[[k+FV*h+V((cos(a),0,sin(a)))*(q*(.95 if i%4==0 else 1)) for i,a in enumerate(around(n))] for h,q in((3,r-3),(5,r-2),(15,r-4),(17,r-6))])
    turn('chrome',k,[(16.5,r-7),(18,r-7.6)],FV,36)
def volume():
    k=V((0,0,0));knob(k,20);prism('ember',[(-1,5),(1,5),(1,12),(-1,12)],-17.9,-18.8,'y')
def lit():
    # warm strip behind the scale and a pilot lamp
    x,z=84,140
    for zz in(z+21.5,z-21.5):prism('amber184',rrect(x,zz,126,2.6,1.2,3),F-4.6,F-5.2,'y')
    turn('amber184',(x-59,F-4.6,z),[(0,2.6),(1.4,2.2)],FV,14)
def needle():prism('ember',[(-.9,-21),(.9,-21),(.9,21),(-.9,21)],0,-1.2,'y')
def fresh():
    global bm
    if not bm.is_valid:bm=bmesh.new()
    materials[:]=[]
for k,f in(('radio184',body),('radioLit184',lit),('radioNeedle184',needle),('radioVolume184',volume)):
    fresh();f();export(k,False,True)
