"""353 condition layers. All overlay strokes in mm, relative to the underlying part."""
from pathlib import Path
exec(Path('performance500.py').read_text().split('box("oxblood"')[0])
materials=json.loads((out/'main.materials.json').read_text())
rng=np.random.default_rng(280)
def band(mat,func,start,end,width,n=36):
    a,b=None,None
    for i,t in enumerate(np.linspace(start,end,n+1)):
        k=width*(.04+.96*sin(pi*i/n)**.35)
        c,d=[np.array(func(t,s*k))*.001 for s in [-1,1]]
        if a is not None:
            tri(mat,a,b,d);tri(mat,a,d,c)
            tri(mat,a,d,b);tri(mat,a,c,d)
        a,b=c,d
def pool(mat,x,y,z,w,h,rev=1):
    a=None
    for t in np.linspace(0,2*pi,41):
        r=1+.05*sin(t*3)+.03*cos(t*9)+.02*sin(t*15)
        b=np.array([x+r*w*cos(t),y+r*h*sin(rev*t),z])*.001
        if a is not None:tri(mat,np.array([x,y,z])*.001,a,b)
        a=b
for name,rad,ys in [('cam',26,[-38-136*i for i in range(5)]),('crank',30,range(-274,275,137))]:
    for layer in ['film','score']:
        for y in ys:
            for i in range(4):
                a=rng.uniform(-pi,pi)
                f=layer=='film'
                r=rad+(.16 if f else .31)
                dy=(-6 if i%2 else 6)+rng.uniform(-1.9,1.9)
                band(('oil' if f else ['phosphate','nickel'][i%2]),lambda t,w:(r*sin(t),y+dy+w,r*cos(t)),a,a+rng.uniform(1.4,4.6),2.9 if f else .43)
        save('patina'+name+layer)
# Vertical skirt scoring stays after a wash. Carbon builds on the flat crown.
for side in [0,pi]:
    for j in range(13):
        a=side+rng.uniform(-.44,.44)
        band('scuff' if j%3 else 'nickel',lambda z,w:(50.12*cos(a+w),50.12*sin(a+w),z),rng.uniform(-31,-19),rng.uniform(-2,15),rng.uniform(.006,.025),8)
for i in range(13):
    a=rng.uniform(-pi,pi)
    band('agedIron',lambda t,w:((44+w)*cos(t),(44+w)*sin(t),39.87),a,a+.41,.64,12)
save('patinapistonscore')
for i in range(4):
    y=(i-1.5)*137+13
    # Witness on combustion gasket face outside chamber, inside the fire ring.
    for j in range(2):
        a=(j-.5)*pi
        band('oil',lambda t,w:((43+w)*cos(t),y+(50+w)*sin(t),-.31),a,a+pi,2.9)
    for j in range(2):
        yy=y+(-21.5 if j==0 else 21.5)
        r=18 if j==0 else 15
        # Seat perimeter only. Valve faces travel independently of the head.
        for a in [0,pi]:
            band('oil',lambda t,w:(2+(r+3.6+w)*cos(t),yy+(r+3.6+w)*sin(t),9.71),a,a+2.7,.65)
save('patinaheadfilm')
for i in range(4):
    y=(i-1.5)*137+13
    for sign in (-1,1):
        for r in range(4):
            u=rng.uniform(-.18,.18)+(pi if sign<0 else 0)
            band('phosphate' if r%2 else 'nickel',lambda t,w:((41+r+w)*cos(t),y+49*sin(t),-.52),u-.35,u+.22,.42,10)
save('patinaheadscore')
# Low and high floor of the pressed pan, thin oil tide at the drain.
for x,y,z,w,h in [(12,90,-131.57,99,144),(-38,-209,-64.53,64,34),(82,-188,-64.53,19,23)]:
    pool('oil',x,y,z,w,h)
    pool('rubber',x+5,y+2,z+.3,w*.72,h*.84)
for _ in range(45):
    x,y=rng.uniform(-100,100),rng.uniform(-58,245)
    pool('oil',x,y,-131.2,rng.uniform(1,7),rng.uniform(1,9))
save('patinapanfilm')
for _ in range(58):
    x,y=rng.uniform(-97,103),rng.uniform(-25,212)
    pool('nickel' if _%4 else 'brass',x,y,-130.9,rng.uniform(.7,2.4),rng.uniform(.4,1.25))
save('patinapanmetal')

# Matte, layered carbon, feathered inwards from the quench perimeter.
# Do not use the old red scattered cylinders.
for j in range(2):
    for ring in range(10):
        a=ring*2*pi/10+j*.29
        r=rng.uniform(33,38) if j==0 else rng.uniform(20,29)
        offset=rng.uniform(-.04,.04)
        for layer,(m,w) in enumerate([('agedIron',7.8),('oil',6.5),('phosphate',4.2)]):
            z=39.66+.19*j+.036*layer+.012*(ring%2)
            def edge(t,s):
                R=r+s+1.7*cos(t*9+ring)+1.5*sin(t*23)+.42*sin(t*53)
                return R*cos(t),R*sin(t),z
            band(m,edge,a-.38+offset,a+.39+offset,w,24)
    if j:
        pool('oil',1,0,39.73,20,19)
        pool('phosphate',2,3,39.78,16,13)
    for i in range(39):
        a=rng.uniform(-pi,pi)
        r=rng.uniform(29,44) if not j else rng.uniform(2,26)
        pool('scuff' if i%4==0 else 'oil',r*cos(a),r*sin(a),40.01,rng.uniform(.25,.91),rng.uniform(.25,.97))
    save('deposits'+str(j+1))
# Gasket print on the block deck. Bake both banks to the same origin as longblock.
for s in (-1,1):
    def onDeck(x,y):
        return (s*(162.1+(x+.32)/np.sqrt(2)),s*y,-216.9+(.32-x)/np.sqrt(2))
    for j in range(4):
        y=(j-1.5)*137+13
        for k in range(5):
            a=k*2*pi/5
            band('agedIron' if k%3 else 'oil',lambda t,w:onDeck((54.8+w)*cos(t),y+(54.8+w)*sin(t)),a+.03,a+1.24,1.56,23)
            band('scuff',lambda t,w:onDeck((57+w)*cos(t),y+(57+w)*sin(t)),a+.12,a+1.17,.44,22)
        for i in range(7):
            a=rng.uniform(-pi,pi)
            band('oil',lambda t,w:onDeck((55+w)*cos(t),y+(55+w)*sin(t)),a,a+rng.uniform(.12,.46),rng.uniform(2.1,3.6),10)
    save('patinadeck'+str(1 if s<0 else 2))
