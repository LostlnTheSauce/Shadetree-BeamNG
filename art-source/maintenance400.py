"""Garage oil station, portable cooling and ignition hardware, dimensions in metres."""
from math import pi,sin,cos
def build(save,box,cyl,pipe):
    def out(k):save('m4'+k)
    for x in [-.29,.29]:
        for y in [-.19,.19]:
            box('dark',x,y,-.79,.03,.03,.79)
            cyl('rubber',.032,-.84,-.79,x,y,12)
    for h in [-.734,-.035]:
        box('oxblood',0,0,h,.63,.45,.032)
        box('red',0,0,h+.03,.64,.46,.005)
        box('rubber',0,0,h+.035,.61,.44,.002)
    box('red',0,-.214,-.15,.62,.038,.125)
    box('nickel',0,-.241,-.092,.48,.02,.016)
    for side in [-1,1]:
        box('red',side*.316,0,-.08,.02,.467,.102)
    out('trolley')
    for name,m,b in [('oilJug','dark','ember'),('coolantJug','blue','ivory')]:
        box(m,0,0,0,.16,.11,.18)
        for i in range(6):
            box(m,-.003*i,0,.18+.005*i,.16-i*.006,.109-i*.005,.006)
        for i in [-1,1]:
            box('ivory',0,.055*i,.025,.122,.003,.12)
            box('slate',0,.059*i,.036,.112,.003,.077)
            for j in range(3):
                box(b,-.025+.024*j,.062*i,.05,.014,.003,.019+.012*j)
            box('red',0,.059*i,.117,.12,.003,.02)
        pipe(m,[(0,0,.21),(0,0,.249),(.012,0,.26),(.066,0,.26),(.074,0,.251),(.074,0,.153)],.012)
        cyl(m,.022,.207,.24,-.052,0,20)
        cyl(b,.027,.238,.264,-.052,0,20)
        for j in range(6):box('alloy',.08,0,.04+j*.02,.002,.025,.002)
        out(name)
    cyl('rubber',.198,0,.062,count=32)
    cyl('dark',.209,.062,.076,count=36)
    cyl('oil',.182,.076,.077,count=36)
    box('red',0,.208,.025,.12,.061,.032)
    out('pan')
    cyl('brass',.012,0,.007,count=16)
    cyl('nickel',.016,-.012,0,count=6)
    out('drain')
    pipe('nickel',[(0,0,0),(0,0,-.23),(.045,.01,-.31)],.004)
    pipe('paper',[(.023*cos(i*pi/10),0,.024+.023*sin(i*pi/10)) for i in range(21)],.006)
    out('dipstick')
    for i,m in enumerate(['dark','alloy'],1):
        box(m,0,0,-.18,.71,.046,.34)
        for z in [-.21,.16]:box(m,0,0,z,.72,.073,.05)
        for j in range(-30,31):
            for k in [-1,1]:
                box('ash' if i==1 else 'nickel',j*.011,.024*k,-.164,.004,.003,.324)
        cyl('nickel',.026,.21,.231,.202,0,16)
        box('paper',.202,0,.232,.04,.024,.002)
        out('radiator'+str(i))
        box(m,0,0,-.153,.212,.148,.157)
        box('rubber',0,0,.004,.22,.155,.017)
        box('oxblood' if i==1 else 'blue',0,0,.021,.118,.115,.005)
        for k in [-1,1]:
            cyl('alloy',.014,.02,.04,k*.077,0,12)
            cyl('rubber' if k<0 else 'red',.018,.037,.049,k*.077,0,12)
            box('ivory',k*.077,0,.049,.016,.004,.001)
            if k>0:box('ivory',k*.077,0,.049,.004,.016,.001)
        out('battery'+str(i))
        for k in ['thermostat','fuelFilter','regulator','electricPump']:
            r=.028 if k=='fuelFilter' else .038
            cyl('dark',r,-.049,.01,count=18)
            cyl('alloy' if i==1 else 'blue',r+.001,-.035,.005,count=18)
            cyl('brass',.012,.01,.029,count=6)
            if k=='regulator':
                cyl('ivory',.026,.011,.017,count=24)
                box('red',0,0,.017,.003,.04,.001)
            out(k+str(i))
        pipe('dark',[(.14*cos(j*pi/24),0,.14*sin(j*pi/24)) for j in range(49)],.014)
        for j in range(8):
            a=j*pi/4
            pipe('dark' if i==1 else 'slate',[(0,0,0),(.12*cos(a),0,.12*sin(a))],.017)
        pipe('alloy',[(0,-.017,0),(0,.017,0)],.032)
        out('electricFan'+str(i))
    box('slate',0,0,0,.134,.142,.13)
    box('paper',0,0,.13,.129,.139,.011)
    box('ivory',0,-.072,.068,.1,.006,.042)
    box('red',0,-.074,.077,.068,.006,.007)
    for i in range(6):box('rubber',0,-.074,.009+i*.009,.11,.004,.004)
    out('charger')
    for name,m in [('oil','grain'),('coolant','blue')]:
        cyl(m,.005,0,.134,count=9)
        out(name+'Stream')
    paths={
      'upperHose':[(.06,.29,-.112),(.06,.36,-.066),(.21,.39,-.06),(.25,.49,-.09),(.25,.65,-.12)],
      'lowerHose':[(-.058,.35,-.24),(-.18,.43,-.31),(-.22,.49,-.45),(-.22,.65,-.45)],
      'positive':[(.607,.31,-.011),(.65,.23,-.034),(.65,.125,-.18),(.59,.08,-.24)],
      'ground':[(.453,.31,-.011),(.41,.31,-.04),(.407,.31,-.19),(.31,.29,-.23)],
      'starterCable':[(.59,.08,-.24),(.52,.025,-.31),(.38,-.209,-.32),(.19,-.222,-.39)],
      'chargeCable':[(.607,.31,-.011),(.602,.44,-.109),(.30,.521,-.122),(-.22,.52,-.12),(-.225,.429,-.15)],
      'feed':[(.18,.274,-.29),(.41,.254,-.26),(.462,.108,-.18),(.462,-.068,-.135),(.45,-.18,-.115),(.39,-.33,-.29)]}
    for name,pts in paths.items():
        r=.019 if 'Hose' in name else .007
        pipe('red' if name in ('positive','starterCable') else 'rubber',pts,r)
        for p,n in [(pts[0],pts[1]),(pts[-1],pts[-2])]:
            pipe('nickel',[p,tuple(a+.14*(b-a) for a,b in zip(p,n))],r+.003)
            if 'Hose' in name or name=='feed':
                # Beads behind the crimp and an accessible worm-drive screw.
                def at(f):return tuple(a+f*(b-a) for a,b in zip(p,n))
                for f in (.15,.24):pipe('alloy',[at(f),at(f+.018)],r+.0013,16)
                pipe('chrome',[at(.17),at(.23)],r+.002,18)
                x,y,z=at(.20)
                box('nickel',x,y,z+r-.002,.019,.013,.010)
                pipe('alloy',[(x-.013,y,z+r+.004),(x+.013,y,z+r+.004)],.004,8)
                pipe('brass',[(x+.013,y,z+r+.004),(x+.018,y,z+r+.004)],.005,6)
        out(name)

if __name__=="__main__":
    from pathlib import Path
    src=Path('models.py').read_text(encoding="utf8")
    # Isolate only the mesh writer and tube primitive.
    a=src[:src.index("box('alloy',0,0,0,.205")]
    a=a[:a.index("(out/'main.materials.json')")]+a[a.index("verts=[]"):]
    exec(a+src[src.index("def pipe("):src.index("def coupling(")])
    build(save,box,cyl,pipe)

