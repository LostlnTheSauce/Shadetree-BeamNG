"""Shadetree 1.9.6. Blender source for the second wet plate, 6-71 and 8-71.
../render143/runtime/python.exe nitrous196.py [key ...]   (tree root, millimetres)

The first plate goes under the front carburetor and keeps the solenoids and the
throttle switch: on the rear one the fuel block is in the way. A tube from each
solenoid runs back to the second plate. Everything except the loose plate, studs
and gaskets is drawn in the carb pad frame. Sources in docs/RealParts186-nitrous.md."""
from pathlib import Path
exec(Path('nitrous186.py').read_text(encoding='utf8').split("\nstuds();gasket('p5gasketA186')")[0])
FRONT,REAR,TOP=120,-116,185

def copy(key,source):
    out(key,keep(read(source)))
def second_plate():
    # the first plate without its switch and without the lug that carried it
    outline=[]
    def corner(cx,cy,a,b):outline.extend(arc(cx,cy,14,a,b,5))
    corner(-83,-89,180,270);corner(83,-89,270,360);corner(83,89,0,90);corner(-83,89,90,180)
    cutplate('blue',outline,1.5,14.2,[hole(x,y,4.6) for x,y in STUD]+[box2(0,0,138,160,18)])
    for y,z,m in((7,9.6,'nickel'),(-7,6.4,'brass')):
        pin(m,(-70,y,z),(70,y,z),3.1,12)
        for i in range(9):pin('oil',(-56+14*i,y,z-3.3),(-56+14*i,y,z-2.6),.7,6)
    for s in(-1,1):
        turn('brass',(s*97,22,7.8),[(-1,6.2),(8,6.2)],X*s,6)
        ball((s*108,22,7.8),6.6,'brass',7)
        turn('brass',(s*108,22,8),[(0,5.4),(9,5.4),(9,6.6),(13,6.6),(13,4.6),(22,4.6),(26,2.6)],Z,14)
    out('p5plateB196')
def cross(s,key):
    y=REAR+22;z=TOP
    # stub in the back of the valve body, tube under the carb bowls, down into the rear port
    turn('brass',(s*163,FRONT+44,z+28),[(0,5.6),(5,5.6),(5,4.2),(9,4.2)],-Y,6)
    tube('plated',[(s*163,FRONT+38,z+28),(s*163,FRONT+14,z+28),(s*150,FRONT-26,z+27),(s*142,40,z+26),(s*141,-46,z+27),(s*137,-78,z+38),(s*126,y,z+52),(s*114,y,z+52),(s*108,y,z+44),(s*108,y,z+20)],2.5,10,2)
    turn('brass',(s*108,y,z+22),[(0,3.6),(6,3.6)],Z,10)
    out(key)
def line2():
    a=[(-194,182,212),(-212,178,212),(-252,132,206),(-318,-20,176),(-372,-150,70),(-406,-255,-110),(-436,-390,-292),(-439,-590,-480)]
    tube('blue',a+[(-439,-2930,-480),(-470,-3070,-300),AXLE],5.6,10,1)
    turn('nickel',(-186.4,182,212),[(0,7),(16,7),(18,5.8)],-X,12)
    for y in(-800,-1500,-2250):
        ring('epdm',(-439,y-7,-480),Y,14,8.4,5.4,14)
        prism('zinc',[(-440,-471.5),(-412,-471.5),(-412,-469.5),(-440,-469.5)],y-7,y+7,'y')
        pin('steel807',(-420,y,-474.4),(-420,y,-471.4),4,6)
    out('p5lineTwin196')
def tee2():
    c=V((412,164,-46));d=(V((413,162,-26))-V((408,166,-76))).normalized();w=V((-1,-.15,.35)).normalized()
    turn('brass',c-d*17,[(0,5.4),(5,5.4),(6,8.4),(28,8.4),(29,5.4),(34,5.4)],d,14)
    turn('brass',c,[(6,6.4),(17,6.4),(18,5),(26,5)],w,12)
    tube('epdm',[c+w*20,c+w*34,(352,160,70),(296,176,160),(238,182,208),(204,182,212),(178,182,212)],8,12,1)
    band((184,182,212),X,8,Z);band(c+d*24,d,9.6,(0,-1,0))
    band(c-d*24,d,9.6,(0,-1,0));band(c+w*25,w,8,Y)
    out('p5feedTTwin196')
def loom2():
    z=TOP
    pin('epdm',(-232,-432,z+62),(-232,-424,z+62),16,18);pin('epdm',(-232,-428,z+62),(-232,-416,z+62),11,18)
    tube('oil',[(-232,-424,z+62),(-228,-380,z+58),(-206,-260,z+48),(-176,-160,z+40),(-168,-60,z+36),(-150,-12,z+22)],5.2,10,2)
    # solenoid leg, then the switch leg through the gap between the two plates
    tube('oil',[(-150,-12,z+22),(-128,18,z+28),(-118.4,58,z+37.5)],3.8,8,2)
    tube('oil',[(-150,-12,z+22),(-122,2,z+8),(-90,2,z+5),(90,2,z+5),(116,4,z+12),(122,18,z+30),(118.6,-2,z+42)],3.8,8,2)
    tube('oil',[(122,16,z+26),(134,40,z+38),(139,80,z+38),(134,116,z+42),(132,132,z+48)],2.6,8,2)
    for p,a in(((-206,-260,z+48),(.3,.9,-.1)),((0,2,z+5),(1,0,0)),((139,80,z+38),(0,1,0))):ring('ivory',V(p)-V(a)*2,V(a).normalized(),4,6.4,3,12)
    out('p5loomTwin196')
RISE=15.7
def lifted_rail():
    # block and strap stay on the carb plate, whatever is screwed to a carburetor goes up
    parts=[]
    for m,p,n in read('r6Rail'):
        p=p.copy();x,z=p[:,:,0],p[:,:,2]
        ramp=np.clip((z-246)/6,0,1)
        w=np.where(x<0,1.,np.where(x<156,np.where(z>212,1.,0.),ramp))
        w=np.where((x>=0)&(x<156)&(z<=183),0.,w)
        p[:,:,2]=z+RISE*w;parts.append((m,p,n))
    out('r6Rail196',keep(parts))
def low_filter():
    # the fuel filter hangs 12 mm lower, clear of the fuel solenoid's hose clamp
    def smooth(t):t=np.clip(t,0,1);return t*t*(3-2*t)
    parts=[]
    for m,p,n in read('blowFuelRail'):
        p=p.copy();y=p[:,:,1]+70
        p[:,:,2]-=12*smooth((y-100)/42)*smooth((290-y)/50);parts.append((m,p,n))
    out('blowFuelRail196',keep(parts))
low_filter()
copy('p5studsB196','p5studs186');copy('p5gasketC196','p5gasketA186');copy('p5gasketD196','p5gasketA186')
second_plate();cross(-1,'p5tubeBlue196');cross(1,'p5tubeRed196');line2();tee2();loom2();lifted_rail()
