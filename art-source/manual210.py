"""The Alder shop book. The worktop is z=0 here. Drawings use the common workshop palette."""
from pathlib import Path
from math import hypot,pi,sin,cos

def build(box,cyl,save,pipe):
    # Millimetres on the existing .35 x .25 m workbench footprint.
    def slab(color,x,y,z,w,h,t):
        box(color,x/1000,y/1000,z/1000,w/1000,h/1000,t/1000)
    def disc(color,x,y,z,r,t):
        cyl(color,r/1000,z/1000,(z+t)/1000,x/1000,y/1000,24)
    def mark(color,x1,y1,x2,y2,r=1.4,z=14.3):
        pipe(color,[(x1/1000,y1/1000,z/1000),(x2/1000,y2/1000,z/1000)],r/1000,6)
    slab('oxblood',0,0,0,350,250,4)
    slab('dark',0,0,1,14,249,6)
    slab('red',-4,-135,6,10,60,1)
    for s in (-1,1):
        # Faded page edges with three stepped signatures and contrasting binding.
        slab('kraft',s*86,0,4,167,237,3)
        slab('faded',s*86,.3,7,165,235,3.1)
        slab('ivory',s*86,.8,10.1,163,233,3.1)
        slab('paper',s*8,.8,13.2,5,233,.6)
        slab('dark',s*87,101,13.2,129,2,.75)
        slab('red',s*87,-101,13.2,129,2,.75)
        slab('dark',s*134,-107,13.2,24,2,.7)
    # Thumb index, tasseled marker, dog-eared corners.
    for i,k in enumerate(['red','blue','paper','denim']):
        slab(k,169,76-i*36,8,12,22,1.5)
    for i in range(8):
        slab('faded',-167+i,107+i,13.2,2,17-2*i,.55)
    # Series logo stacked above the sectional line drawing.
    glyphs={'3':(31,1,1,15,1,1,31),'5':(31,16,16,31,1,1,31),'V':(17,17,17,17,17,10,4),'8':(31,17,17,31,17,17,31)}
    for x,ch in zip([-149,-124,-99,-66,-41],"353V8"):
        for j,bits in enumerate(glyphs[ch]):
            i=0
            while i<5:
                if bits & (16>>i):
                    start=i
                    while i<5 and bits & (16>>i): i+=1
                    slab('red' if x<-70 else 'dark',x+2*(start+i),88-4*j,13.2,4*(i-start),4,1)
                else:i+=1
    for s in (-1,1):
        mark('dark',-86+65*s,23,-86+20*s,-19,2.2)
        mark('dark',-86+33*s,48,-86+3*s,18,2.2)
        mark('dark',-86+65*s,23,-86+33*s,48,2.6)
        mark('red',-86+35*s,17,-86+3*s,-17,2)
        mark('dark',-86+43*s,5,-86+25*s,24,3)
        mark('dark',-86+22*s,-28,-86+14*s,-43,2)
    disc('dark',-86,-17,13.2,18,1.2)
    disc('ivory',-86,-17,14.4,13,.5)
    disc('red',-86,-17,14.9,7,.6)
    slab('dark',-86,-43,13.2,31,3,1.2)
    for j in range(3):
        slab('dark',-86,-63-j*10,13.2,118-j*17,3,.8)
    slab('blue',88,85,13.2,127,14,.7)
    for j in range(4):
        slab('ivory',42+28*j,85,13.9,20,3,.75)
    # Two gears, timing marks, crankshaft journal detail and spec table.
    for y,r in [(45,22),(2,13)]:
        disc('dark',65,y,13.2,r,1)
        disc('ivory',65,y,14.2,r-4,.7)
        disc('dark',65,y,14.9,5,.7)
        for i in range(12):
            a=i*pi/6
            slab('dark',65+r*cos(a),y+r*sin(a),13.2,4,4,.9)
    slab('red',65,18,14.7,3,13,1)
    for i in range(9):
        slab('dark' if i%3 else 'red',128-i%3*4,66-9*i,13.2,48-8*(i%3),3,.9)
    for i in range(5):
        slab('red' if not i else 'dark',88,-27-i*15,13.2,126,3 if not i else 2,.7)
    for x in (26,86,150):
        slab('dark',x,-58,13.2,2,60,.6)
    for j in range(4):
        for x in (55,119):
            slab('blue' if x<70 else 'dark',x,-35-j*15,13.2,35-j%2*14,3,.7)
    save('manual')

if __name__=='__main__':
    # Use only geometry primitives. Do not rebuild unrelated assets.
    src=Path(__file__).with_name("models.py").read_text(encoding="utf8")
    exec(src[:src.index("(out/'main.materials.json')")]+src[src.index("verts=[]"):src.index("box('alloy',0,0,0,.205")]+src[src.index("def pipe("):src.index("def coupling(")])
    build(box,cyl,save,pipe)
