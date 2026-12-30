"""Shadetree 1.8.6. Single turbo kit as separate pieces that are bolted up by hand.
Millimeters in the carb pad frame of boost150.py (x right, y forward, z up).
  ../render143/runtime/python.exe turbo186.py [name ...]
Routes were laid through the free space of the car: 13 mm or more to the frame,
steering, fan, alternator and both exhausts. No bolt heads are baked where the
player turns one. See docs/RealParts186-turbo.md."""
import sys
import json
import re
from math import cos, sin, pi, tau
from pathlib import Path
from xml.etree import ElementTree as ET
sys.path.insert(0,'.')
import boost150 as b
from boost150 import V,X,Y,Z,turn,pin,ring,pad,tube,weld,wheel,label,loft,circular,around,basis,path,screw
import bmesh
import numpy as np

# Where every piece sits when it is carried: its own origin.
MOUNT={'turboHot130':(-.392,.3825,-.091),'turboGasket186':(-.392,.3825,-.090),
 'turbo62130':(-.392,.4365,.002),'turbo76130':(-.392,.4365,.002),'turbo88130':(-.392,.4365,.002),
 'turboFeed186':(-.300,.330,.050),'turboDrain130':(-.330,.440,-.200),'turboDump130':(-.392,.330,.002),
 'turboCool130':(0,0,.120),'turboPipe186':(-.185,.340,.090),'turboValve130':(-.200,.285,.090),
 'turboHose186':(-.200,.150,.070),'turboDial130':(-.370,.007,.058)}
b.MOUNTS.update(MOUNT)
OFF=V((-37,197.5,1))           # boost150 turbo -> the new place ahead of the left bank
T=V((-392,436.5,2))
MAIN=[(285,-420,-600),(285,-330,-600),(270.6,-82.8,-611),(250.3,168.2,-611.6),(205.7,318.8,-551.7),(200,324,-548),
 (89,367.7,-516.7),(-48.8,366.7,-471.3),(-187,367,-385),(-211.7,368.6,-365.9),(-361.5,379.2,-227.7),(-392,382,-170),(-392,382.5,-101)]
CROSS=[(-200,-400,-602),(-100,-398,-602),(100,-375,-602),(230,-355,-602),(279,-300,-602)]
ELBOW={'1x1':[(-305,-379,-407),(-305,-397,-407),(-305,-407,-437),(-305,-405,-520),(-301,-401,-596),(-275,-402,-604),(-200,-400,-602)],
 '1x2':[(-348,-312,-417),(-348,-330,-417),(-348,-340,-447),(-348,-338,-520),(-344,-368,-596),(-318,-402,-604),(-200,-400,-602)],
 '1x3':[(-376,-509,-502),(-376,-527,-502),(-376,-537,-532),(-376,-535,-562),(-372,-515,-596),(-364,-430,-606),(-306,-402,-604),(-200,-400,-602)],
 '2x1':[(305,-379,-407),(305,-397,-407),(305,-407,-437),(305,-435,-520),(299,-470,-592),(292,-462,-603),(285,-420,-600)],
 '2x2':[(348,-312,-417),(348,-330,-417),(348,-340,-447),(348,-368,-520),(342,-470,-592),(292,-462,-603),(285,-420,-600)],
 '2x3':[(376,-509,-502),(376,-527,-502),(376,-537,-532),(374,-535,-567),(364,-531,-597),(321,-505,-606),(288,-475,-602),(285,-420,-600)]}
DOWN=[(-392,347,2),(-392,312,2),(-395.3,298,-11),(-395.9,281,-146.7),(-317.6,304,-285),(-250.6,274.7,-515),(-225.4,217,-585),
 (-213.3,155.7,-606.5),(-210,-189,-595),(-219.5,-294,-567),(-220.2,-305.5,-564),(-237,-445,-503),(-238,-512,-495)]
DRAIN=[(-392,430,-46),(-392,432,-66),(-330.5,507,-284),(-326,503,-307),(-283,385.4,-489),(-275.6,372.4,-500.4),(-222,300,-514),(-206,300,-515.5)]
FEED=[(-392,429.5,58),(-392,429.5,74),(-372,426,91),(-338,413,97),(-168,335,30),(-100,315,-15),(-82,309,-50),(-82,309,-118)]
A,AU=V((-292,469,72)),V((29,-7,2)).normalized()          # compressor outlet
H,HU=V((-107,100,143)),V((52,-84,31)).normalized()         # throttle hat inlet
CHARGE=[A+AU*3,A+AU*48,V((-185,372,84)),V((-150,235,97)),H-HU*34,H-HU*3]
SIGNAL=[(-370,50,46),(-400,90,35),(-480,300,8),(-492,400,-30),(-470,520,-90),(-390,548,-205),(-330,545,-270),(-125,517,-472),(-37,520,-512),(110,500,-440),(163,460,-385),(163,440,-353)]
VALVE=V((-163,285,91))
GATE,GX=V((163,393,-446)),V((0,.45,.89)).normalized()

def band(p,axis,arm,r,w=5):
    """V-band without its nut: rolled band, trunnions and the T-bolt."""
    p=V(p);v=axis.cross(arm).normalized();u=v.cross(axis)
    turn('nickel',p,[(-w,r-1),(-w+1,r+1.5),(-w+2,r+3),(w-2,r+3),(w-1,r+1.5),(w,r-1)],axis,32,True)
    a=p+u*(r+6)
    for s in (-1,1):turn('nickel',a+v*s*8-v*3,[(0,4.4),(6,4.4)],v,12)
    loft('nickel',[[p+u*(r+h)+axis*w*.8*i+v*j for i,j in ((-1,-12),(1,-12),(1,12),(-1,12))] for h in (0,4)])
    pin('plated',a-v*14,a+v*17,2.6,10)
    return a+v*11,v
def worm(p,axis,arm,r):
    """Screw clamp: the band and its housing. The slotted screw is a prop of its own."""
    p=V(p);v=axis.cross(arm).normalized();u=v.cross(axis)
    turn('nickel',p,[(-5.5,r-.2),(-5.5,r+1.2),(5.5,r+1.2),(5.5,r-.2)],axis,32,True)
    a=p+u*(r+5)
    loft('nickel',[[a+u*h+axis*7*i+v*j for i,j in ((-1,-9),(1,-9),(1,7),(-1,7))] for h in (-5,3)])
    return a+v*7,v
FIX={}
def spot(key,p,v):FIX.setdefault(key,[]).append([round(x,1) for x in p]+[round(x,3) for x in v])

def flange_t4(z,h,mat='steel807'):
    pad(mat,-392,382.5,z,130,88,h,11,1.2,opening=(62,43,9))
    for x in (-52,52):
        for y in (-31,31):
            pin('phosphate',(-392+x,382.5+y,z+h),(-392+x,382.5+y,z+h+.25),5.4,14)
            pin('phosphate',(-392+x,382.5+y,z),(-392+x,382.5+y,z-.25),5.4,14)

def hot():
    tube('agedIron',MAIN,24,20,3,2.5)
    tube('agedIron',CROSS,24,20,3,2.5)
    # Slip collars take the pipes that come down from the headers, welded merge.
    ring('steel807',(285,-444,-600),Y,30,27.5,24,24)
    ring('steel807',(-224,-400,-602),X,30,27.5,24,24)
    c=path(MAIN,3)
    for near in ((280,-250,-603),(268,-60,-610),(240,220,-590),(120,352,-526),(-100,366,-440),(-260,370,-320),(-392,382,-150)):
        i=min(range(1,len(c)-1),key=lambda i:(c[i]-V(near)).length);weld(c[i],(c[i+1]-c[i-1]).normalized(),24)
    weld(V((250,-333,-602)),V((49,55,0)).normalized(),24.5)
    # 44 mm gate on its own short branch, ahead of both banks, so it sees all the gas.
    tube('agedIron',[(123,355,-524),(146,366,-512),GATE-GX*42,GATE-GX*14],17,16,2,2)
    weld(V((130,358,-521)),V((23,11,12)).normalized(),17.5)
    turn('steel807',GATE,[(-14,20),(-8,27),(22,27),(26,31),(33,31)],GX,28)
    band(GATE-GX*13,GX,V((1,0,0)),21,4)
    turn('oxide',GATE,[(33,31),(44,30),(54,26),(62,19),(65,14)],GX,28)
    ring('nickel',GATE+GX*31,GX,4,32.5,30,28)
    u,v=basis(GX)
    for a in around(6,.3):
        p=GATE+(u*cos(a)+v*sin(a))*28.5+GX*35;turn('nickel',p,[(0,3.4),(3,3.4),(3.8,2.6)],GX,6)
    turn('brass',GATE,[(64,7),(70,7),(72,4),(88,3.4),(89,4.2),(92,4.2),(94,2.6)],GX,12)
    tube('steel807',[GATE+GX*6+X*22,GATE+GX*6+X*52,GATE+GX*6+X*66-Z*22,GATE+X*68-Z*78],14,16,2,2)
    turn('steel807',GATE+GX*6,[(20,17),(28,17),(28,14.5)],X,20)
    flange_t4(-104,13)
    weld(V((-392,382.5,-106)),Z,24.5)
    b.export('turboHot130')

def elbows():
    for k,p in ELBOW.items():
        tube('agedIron',p,24,20,3,2.5)
        q=V(p[0]);s=-1 if k[0]=='1' else 1
        turn('steel807',q,[(-1,24),(-1,33),(4,33),(8,28),(13,24.6)],-Y,28)
        spot("elbow"+k,*band(q,Y*s,X*-s,33,6))
        weld(V((p[0][0],p[0][1]-22,p[0][2]-8)),V((0,-.7,-.7)),24.5)
        b.export('turboElbow'+k)

def gasket():
    pad('nickel',-392,382.5,-91,129,87,2,11,.4,opening=(63,44,9))
    pad('agedIron',-392,382.5,-91.2,74,55,2.4,11,.2,opening=(63.4,44.4,9))
    for x in (-52,52):
        for y in (-31,31):pin('dark',(-392+x,382.5+y,-91.3),(-392+x,382.5+y,-88.7),5.6,14)
    b.export('turboGasket186')

def turbo(mm):
    r=mm*.5;x,z=-355,1
    finish={62:'teal807',76:'oxide',88:'blue'}[mm]
    # T4 foot with four through holes at the corners, clear of the volute.
    pad('agedIron',x,185,-90,130,88,13,11,1.2,opening=(62,43,9))
    for i in (-52,52):
        for j in (-31,31):
            ring('nickel',(x+i,185+j,-77),Z,.6,10.5,5.5,18)
            pin('phosphate',(x+i,185+j,-77.2),(x+i,185+j,-76.8),5.5,14)
            pin('phosphate',(x+i,185+j,-90.3),(x+i,185+j,-89.8),5.5,14)
    pad('agedIron',x,185,-78,81,56,24,13,3,(59,42,9))
    c=[V((x,185,-70)),V((x-23,185,-63))];rads=[28,28]
    for j in range(35):
        t=j/34;a=-2-t*5.9
        c.append(V((x+54*cos(a),185,z+54*sin(a))));rads.append(27-10*t)
    loft('agedIron',circular(c,rads,20))
    turn('agedIron',(x,0,z),[(153,38),(158,44),(166,55),(193,60),(207,52),(211,42),(211,31),(153,31)],Y,40,True)
    # Machined V-band lip for the downpipe.
    turn('steel807',(x,0,z),[(149,43),(153,43),(157,39),(157,33),(149,33)],Y,40,True)
    wheel((x,184,z),31,-Y,6)
    turn('phosphate',(x,0,z),[(208,47),(218,47),(223,32),(243,32),(249,50),(257,50)],Y,32)
    for i in (212,250):
        ring('nickel',(x,i,z),Y,6,51,43,36)
        pad('zinc',x-50,i+3,0,12,11,24);screw((x-50,i+3,24))
    # Oil in on top, flat drain pad with two tapped ears below.
    pin('phosphate',(x,232,z+26),(x,232,z+45),12,18);ring('brass',(x,232,z+45),Z,3,9.5,6,18)
    pad('phosphate',x,232.5,-37,62,20,12,8,1,(20,12,5.9))
    pin('phosphate',(x,232.5,-27),(x,232.5,-14),13,20)
    for s in (-1,1):pin('dark',(x+s*23,232.5,-25.2),(x+s*23,232.5,-24.7),4.2,12)
    center=r+24;c=[];rads=[]
    for j in range(42):
        t=j/41;a=pi/2+tau*(1-t);radial=center+4*t
        c.append(V((x+radial*cos(a),284,z+radial*sin(a))));rads.append(15+14*t)
    e=A-OFF
    c.extend([V((-324,284,(z+center+4)*.65+e.z*.35)),e-AU*29,e]);rads.extend([29,29,29])
    loft('steel807',circular(c,rads,22),cap=False)
    turn('nickel',e,[(-13,29),(-9,31),(-5,31),(0,29),(0,26),(-31,26),(-31,27)],AU,24,True)
    pin('dark',e-AU*32,e-AU*31,27,20)
    o=(x,0,z)
    turn('steel807',o,[(255,r+25),(260,r+30),(289,r+27),(301,r+22),(309,r+15),(320,r+10),(327,r+10),(327,r+6),(308,r+5),(308,r),(255,r)],Y,52,True)
    ring('nickel',(x,257,z),Y,4,r+31,r+27,48)
    turn('nickel',o,[(312,r+5),(328,r+5),(333,r+9),(334,r+11),(333,r+14),(336,r+15),(340,r+15),(342,r+13),(342,r+8),(338,r+4),(328,r),(312,r)],Y,52,True)
    ring('dark',(x,320,z),Y,4,r+9,r+5,48);ring(finish,(x,326,z),Y,5,r+11,r+8,48)
    wheel((x,305,z),r,Y,{62:6,76:7,88:8}[mm])
    for a in around(7,.33):
        p=V((x+(r+20)*cos(a),299,z+(r+20)*sin(a)));pin('nickel',p,p+Y*12,6.2,12);screw(p+Y*12,Y,3.5,'phosphate')
    h=z-center-4
    pad(finish,x,312,h-9,39,8,18,3,1);label((x,316,h),Y,11,str(mm))
    for k in (-15,15):pin('chrome',(x+k,316,h),(x+k,317,h),1.5,8)
    bmesh.ops.translate(b.bm,vec=OFF,verts=b.bm.verts[:])
    b.export(f'turbo{mm}130')

def dump():
    tube('steel807',DOWN,29,22,3,2)
    c=path(DOWN,3)
    turn('steel807',(-392,345,2),[(0,43),(4,43),(8,38),(12,30)],-Y,36)
    spot('dump',*band((-392,346.5,2),Y,X*-1,43,6))
    for near in ((-395,270,-120),(-270,285,-450),(-212,120,-606),(-215,-240,-580),(-232,-410,-520)):
        i=min(range(1,len(c)-1),key=lambda i:(c[i]-V(near)).length);weld(c[i],(c[i+1]-c[i-1]).normalized(),29)
    # Slip socket and band clamp over the end of the car's own pipe, factory or race size.
    turn('steel807',(-238,-552,-495),[(0,38.6),(0,41),(44,41),(52,32),(52,28.5),(44,38.6)],Y,32,True)
    spot('dump',*band((-238,-532,-495),Y,X*-1,41.5,9))
    b.export('turboDump130')
    # The other pipe of the car is closed off. Its gas goes through the turbo too.
    turn('steel807',(238,-552,-495),[(46,38.6),(0,38.6),(0,41),(46,41),(50,38)],Y,32)
    band((238,-532,-495),Y*-1,X,41.5,6);pin('plated',(286,-532,-486),(286,-532,-478),6,6)
    b.export('turboCap186')

def feed():
    tube('phosphate',FEED,6.5,14,3)
    for p,u in ((FEED[0],Z),(FEED[-1],Z)):
        q=V(p)
        turn('oxide',q,[(2,7.5),(5,9),(14,9),(16,7.2)],Z,14)
        for j in (17,20,23):ring('nickel',q+Z*j,Z,1.6,7.4,6.3,14)
    # Tee where the oil pressure sender screws into the block.
    turn('brass',V(FEED[-1])-Z*22,[(0,5),(0,9),(8,9),(9,7),(14,7)],Z,8)
    turn('brass',V(FEED[-1])-Z*17,[(0,6),(26,6)],X,8)
    b.export('turboFeed186')

def drain():
    pad('plated',-392,430,-47,62,20,9,8,1)
    pad('epdm',-392,430,-38,60,18,1.2,7,0)
    for s in (-1,1):pin('dark',(-392+s*23,430,-38.1),(-392+s*23,430,-37.6),4.2,12)
    turn('plated',(-392,430,-47),[(0,12.5),(8,12.5),(8,10),(14,10),(15,11),(18,11),(20,10)],-Z,18)
    tube('epdm',DRAIN,12.5,18,3)
    worm(V((-392,430.4,-59)),V((0,.03,-1)).normalized(),Y,13)
    # Bulkhead fitting in the side of the pan, washer and lock ring.
    pin('plated',(-222,300,-515),(-186,300,-516),9.5,18)
    turn('plated',(-203,300,-515.7),[(0,15),(7,15)],X,6)
    ring('epdm',(-196,300,-515.8),X,2.5,17,9,22)
    spot('drain',*worm(V((-216,300,-514.9)),X,Y,13))
    b.export('turboDrain130')

def hat():
    ring('epdm',(0,0,119),Z,11,74,63,36);ring('nickel',(0,0,125),Z,5,76,65,36)
    pad('steel807',0,0,128,194,161,51,18,4,(12,12,5))
    pad('epdm',0,0,178,187,155,3,15,0,(12,12,5));pad('nickel',0,0,181,193,160,7,15,1.5,(12,12,5))
    for i in range(-6,7):
        if i:pad('steel807',i*13,0,188,6,134-12*max(0,abs(i)-4),6,2,1)
    for s in (-1,1):
        for y in (-67,67):screw((s*84,y,188),Z,4.5)
        turn('blue',(92,s*42,153),[(0,11),(11,11),(13,9)],X,6);ring('nickel',(105,s*42,153),X,9,8,5,12)
        # Coolant hoses of the core turn down behind the plenum.
        tube('epdm',[(109,s*42,153),(132,s*42,153),(146,s*42,140),(148,s*42,104)],9,14,2,2)
        turn('nickel',(112,s*42,153),[(-3,9.2),(-3,10.4),(4,10.4),(4,9.2)],X,18,True)
    pad('oxide',0,0,193,126,28,4,6,1,(12,12,5));ring('plated',(0,0,197),Z,2,13,4.4,20)
    for s in (-1,1):screw((s*53,0,197),Z,2.8,'nickel')
    tube('steel807',[H+HU*3,H+HU*48,(-56,37,157)],30,22,2,2)
    turn('nickel',H+HU*3,[(0,30),(1,31.3),(5,31.3),(7,30)],HU,24)
    turn('dark',H+HU*30,[(0,28),(1,28)],HU,20)
    b.export('turboCool130')

def pipe():
    tube('steel807',CHARGE,30,24,3,2)
    for p,u in ((CHARGE[0],(CHARGE[1]-CHARGE[0]).normalized()),(CHARGE[-1],HU*-1)):
        turn('nickel',p,[(0,30),(1,31.3),(5,31.3),(7,30)],u,24)
    # One clamp each side of both joints. The screws lie flat and face the fender or the front.
    for p,u in ((A,AU),(H,HU)):
        turn('epdm',p,[(-27,31.5),(-27,35),(27,35),(27,31.5)],u,28,True)
        for h in (-17,17):spot('pipe',*worm(p+u*h,u,Z,35))
    c=path(CHARGE,3)
    for near in ((-230,430,78),(-150,235,97)):
        i=min(range(1,len(c)-1),key=lambda i:(c[i]-V(near)).length);weld(c[i],(c[i+1]-c[i-1]).normalized(),30)
    # Welded pad for the relief valve on the fender side.
    pin('steel807',VALVE,VALVE-X*36,21,24)
    turn('steel807',VALVE-X*32,[(0,24),(6,24)],-X,28)
    for s in (-1,1):pin('steel807',VALVE-X*32+Y*s*30,VALVE-X*38+Y*s*30,9,18)
    pin('dark',VALVE-X*38,VALVE-X*38.3,17,24)
    b.export('turboPipe186')

def valve():
    p=VALVE-X*38.4
    turn('phosphate',p,[(0,24),(5,24),(5,20),(17,20),(17,26),(21,26)],-X,28)
    for s in (-1,1):
        pin('phosphate',p+Y*s*30,p-X*5+Y*s*30,9,18);pin('phosphate',p+Y*s*18-X*2.5,p+Y*s*30-X*2.5,2.4,8)
        pin('dark',p-X*5+Y*s*30,p-X*5.2+Y*s*30,4,12)
    turn('oxide',p,[(21,27),(24,29),(31,29),(39,25),(43,19),(44,12)],-X,28)
    ring('nickel',p-X*21,-X,4,31,27,28)
    for a in around(6,.2):screw(p-X*41+(Y*cos(a)+Z*sin(a))*21-X*-3,-X,2,'nickel')
    turn('brass',p,[(44,6),(48,6),(49,3.2),(60,3.2),(61,4),(63,4),(65,2.6)],-X,12)
    turn('steel807',p-X*11,[(18,12),(30,12),(40,16),(42,16),(42,13.6),(30,9),(18,9)],Z*-1,22,True)
    b.export('turboValve130')

def hose():
    a=VALVE-X*92
    tube('epdm',[a,a-X*18,(-278,262,88),(-268,230,72),(-230,170,52),(-120,80,66),(-86,54,70),(-70,48,70)],5,12,3,1.6)
    for p,u in ((a+X*3,-X),(V((-75,49.6,70)),V((-1,.4,0)).normalized())):turn('nickel',p,[(0,5),(0,6.2),(2,6.2),(2,5)],u,16,True)
    turn('brass',(-78,50.6,70),[(0,3.4),(16,3.4),(16,7),(22,7)],V((1,-.4,0)).normalized(),8)
    b.export('turboHose186')

def dial():
    # Folded steel bracket on the inner fender brace. The box is a closed casting.
    for s in (-1,1):
        pad('zinc',-370+s*41,7,33,26,22,3,4,.4)
        pin('dark',(-370+s*46,7,36),(-370+s*46,7,36.2),3.2,12)
        loft('zinc',[[V((-370+s*52+i,7+j,h)) for i,j in ((-1.5,-11),(1.5,-11),(1.5,11),(-1.5,11))] for h in (4,34)])
    pad('phosphate',-370,7,30,66,72,34,8,2)
    pad('steel807',-370,7,64,63,69,5,7,1)
    # Pressure gauge face with a red limit and a marked ring round the knob.
    turn('chrome',(-370,24,69),[(0,17),(3,17),(3,14.5),(1,14.5)],Z,32)
    pin('ivory',(-370,24,69),(-370,24,70.4),14.4,28)
    for i in range(9):
        a=-pi*.25+i*pi*1.5/8;p=V((-370+11.5*cos(a),24+11.5*sin(a),70.4));q=V((-370+13.6*cos(a),24+13.6*sin(a),70.4))
        pin('oxide' if i<2 else 'dark',p,q,.5,6)
    pin('oxide',(-370,24,70.8),(-378,31,70.8),.6,6);pin('dark',(-370,24,70.4),(-370,24,71.6),1.6,10)
    ring('ivory',(-358,-12,69),Z,.5,15.5,13.5,32)
    for i in range(11):
        a=pi*1.25-i*pi*1.5/10;p=V((-358+16.2*cos(a),-12+16.2*sin(a),69));pin('ivory' if i<7 else 'oxide',p,p+V((2.2*cos(a),2.2*sin(a),0)),.55,6)
    for s in (-1,1):screw((-370+s*26,37,69),Z,2,'nickel')
    turn('brass',(-370,42,46),[(0,5),(3,5),(4,3.2),(12,3.2)],Y,10)
    b.export('turboDial130')
    # Boost line down to the gate. It comes with the box and is drawn once fitted.
    tube('epdm',SIGNAL,4.6,10,3)
    b.export('turboLine186')
    # The knob turns on its own spindle: origin at the panel, axis up.
    turn('dark',(0,0,0),[(0,12.5),(2,12.8),(9,11.2),(13,10.8),(14.5,9.6)],Z,24)
    for a in around(12):pin('dark',(11.6*cos(a),11.6*sin(a),1),(10.7*cos(a),10.7*sin(a),12.5),1.1,6)
    pad('ivory',0,6.4,14.2,1.8,7,.6,.6)
    b.export('turboKnob186',road=False)

def fasteners():
    b.nut((0,0,0),r=7.2,h=8,bore=2.8);b.export('turboNut186',road=False)
    turn('plated',(0,0,0),[(0,4.6),(1,5.4),(5,5.4),(6,4.6)],Z,6)
    for s in (-1,1):pad('plated',s*2.7,0,5.8,3.4,7.4,1.4,1.2)
    pin('phosphate',(0,0,5.7),(0,0,5.95),4.2,12);b.export('turboWorm186',road=False)
    turn('brass',(0,0,-6),[(0,11),(1.5,12),(12,12),(14,10)],Z,6);turn('brass',(0,0,8),[(0,9),(3,8.4)],Z,16)
    b.export('turboUnion186',road=False)
    turn('nickel',(0,0,0),[(0,5.6),(1.6,5.6),(3.4,4.2),(4,2.6)],Z,18)
    for w,d in ((7,1.5),(1.5,7)):pad('dark',0,0,3.95,w,d,.4,.5)
    b.export('turboPan186',road=False)

def exhausts():
    """The car's exhaust without its front pipes: the kit takes their place."""
    ns='{http://www.collada.org/2005/11/COLLADASchema}';ET.register_namespace('',ns[1:-1])
    for n in (1,2):
        for c in ('','_c2','_c3','_c4'):
            f=b.SHOP/f'stg_u5pipes{n}{c}.dae';t=ET.parse(f);gone=0
            for g in t.getroot().iter(ns+'mesh'):
                pos=next(s for s in g.iter(ns+'source') if 'pos' in s.get('id').lower())
                P=np.array(pos.find(ns+'float_array').text.split(),float).reshape(-1,3)
                for s in list(g.iter(ns+'triangles')):
                    ins=s.findall(ns+'input');k=max(int(i.get('offset')) for i in ins)+1;o=next(int(i.get('offset')) for i in ins if i.get('semantic')=='VERTEX')
                    I=np.array(s.find(ns+'p').text.split(),int).reshape(-1,3,k);keep=P[I[:,:,o]][:,:,1].max(1)<.698
                    gone+=(~keep).sum();s.find(ns+'p').text=' '.join(map(str,I[keep].ravel()));s.set('count',str(int(keep.sum())))
            out=b.SHOP/f'stg_u5pipes{n}t186{c}.dae';t.write(out,encoding='utf-8',xml_declaration=True);print(out.name,'front triangles removed',gone)

ALL=dict(hot=hot,elbows=elbows,gasket=gasket,turbo62=lambda:turbo(62),turbo76=lambda:turbo(76),turbo88=lambda:turbo(88),dump=dump,feed=feed,
 drain=drain,hat=hat,pipe=pipe,valve=valve,hose=hose,dial=dial,fasteners=fasteners,exhausts=exhausts)
if __name__=='__main__':
    # Pieces under the slope of the hood share boost150's taper in the driving copy.
    old=b.write
    src=Path('boost150.py').read_text(encoding='utf8')
    body=src[src.index('def write(key'):src.index('def label(p')].replace("('turboCool130','turboValve130')","('turboCool130','turboValve130','turboPipe186','turboHose186')")
    exec(body,b.__dict__)
    # The driving copy has rounder steps in its curves and its fasteners in place.
    # In the workshop they are props of their own that the player turns.
    full,fine=b.export,b.around
    heads={f'turbo{m}130':[((-392+x,382.5+y,-75.4),Z,7) for x in (-52,52) for y in (-31,31)] for m in (62,76,88)}
    heads.update(turboDrain130=[((-392+x,430,-24.5),Z,4) for x in (-23,23)],turboCool130=[((0,0,199),Z,6)],
     turboValve130=[((-207,285+y,91),X*-1,4) for y in (-30,30)],turboDial130=[((-370+x,7,36),Z,3.5) for x in (-46,46)])
    for coarse in (False,True):
        b.around=(lambda n,offset=0:fine(max(10,round(n*.29)*2) if n>=14 else n,offset)) if coarse else fine
        def once(key,road=True,shop=True,join=None):
            if coarse and road:
                for p,axis,r in heads.get(key,[]):screw(p,axis,r)
                full(key,True,False,join)
            elif not coarse and shop:full(key,False,True,join)
            else:b.bm.free();b.materials.clear();b.bm=bmesh.new()
        b.export=once
        for k in sys.argv[1:] or ALL:
            if not (coarse and k in ('fasteners','exhausts')):ALL[k]()
    print(json.dumps(FIX))
